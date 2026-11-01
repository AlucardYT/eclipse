// eclipse-osk: ponte entre o teclado virtual do Eclipse (QML) e o Hyprland.
//
// - É o "input method" do seat (zwp_input_method_v2): fica sabendo quando um campo de
//   texto ganha ou perde o foco (activate/deactivate), o tipo do campo e o texto em volta
//   do cursor, e digita com commit_string (unicode direto, sem trocar o keymap do app).
// - Teclas especiais (BackSpace, Return, setas...) vão por um teclado virtual próprio.
// - Sem campo ativo (app sem text-input-v3), o texto cai no wtype.
// - Recebe os botões do controle (controle-xbox) num socket datagrama e repassa pro shell
//   enquanto o teclado está aberto.
//
// Entrada (stdin, uma linha por comando):
//   open 0|1                 teclado aberto/fechado (cria/apaga $XDG_RUNTIME_DIR/eclipse-osk.aberto)
//   text <texto>             digita
//   replace <bytes> <chars> <texto>   apaga antes do cursor e digita (sugestão de palavra)
//   key <keysym>             aperta e solta uma tecla (BackSpace, Return, Left...)
// Saída (stdout, JSON por linha):
//   {"ev":"ativo","v":true,"purpose":0,"hint":0,"pad":12.3}
//   {"ev":"texto","antes":"...","sensivel":false}
//   {"ev":"pad","b":"A","v":1}
//   {"ev":"mover","x":5,"y":-3}       analógico direito arrastando o teclado
//   {"ev":"erro","msg":"..."}
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <spawn.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#include <wayland-client.h>
#include <xkbcommon/xkbcommon.h>

#include "input-method-unstable-v2-client-protocol.h"
#include "virtual-keyboard-unstable-v1-client-protocol.h"

extern char **environ;

static struct wl_display *display;
static struct wl_seat *seat;
static struct zwp_input_method_manager_v2 *im_manager;
static struct zwp_virtual_keyboard_manager_v1 *vk_manager;
static struct zwp_input_method_v2 *im;
static struct zwp_virtual_keyboard_v1 *vk;
static struct xkb_keymap *keymap;

static uint32_t serial;
static bool im_unavailable;

// estado aplicado (no done) e pendente
static bool active, pending_active;
static uint32_t purpose, hint, pending_purpose, pending_hint;
static char *surrounding, *pending_surrounding;
static uint32_t cursor_pos, pending_cursor;
static bool surrounding_changed;
static bool emitted_active;
static uint32_t emitted_purpose = UINT32_MAX, emitted_hint = UINT32_MAX;

static bool osk_open;
static double last_pad = -1;

static char flag_path[256], sock_path[256];

static double now_s(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}

static uint32_t now_ms(void) {
    return (uint32_t)(now_s() * 1000.0);
}

static void json_str(FILE *f, const char *s) {
    fputc('"', f);
    for (const unsigned char *p = (const unsigned char *)s; *p; p++) {
        if (*p == '"' || *p == '\\')
            fprintf(f, "\\%c", *p);
        else if (*p == '\n')
            fputs("\\n", f);
        else if (*p == '\t')
            fputs("\\t", f);
        else if (*p < 0x20)
            fprintf(f, "\\u%04x", *p);
        else
            fputc(*p, f);
    }
    fputc('"', f);
}

static bool sensitive(void) {
    return (hint & 0x80) /* sensitive_data */ || purpose == 8 || purpose == 9;
}

static void emit_active(void) {
    printf("{\"ev\":\"ativo\",\"v\":%s,\"purpose\":%u,\"hint\":%u,\"pad\":%.1f}\n", active ? "true" : "false", purpose, hint,
           last_pad < 0 ? -1.0 : now_s() - last_pad);
    fflush(stdout);
    emitted_active = active;
    emitted_purpose = purpose;
    emitted_hint = hint;
}

static void emit_text(void) {
    // só o que vem antes do cursor (as últimas ~200 bytes, sem cortar um caractere ao meio)
    const char *s = surrounding ? surrounding : "";
    size_t len = strlen(s);
    size_t end = cursor_pos <= len ? cursor_pos : len;
    size_t start = end > 200 ? end - 200 : 0;
    while (start < end && (s[start] & 0xC0) == 0x80)
        start++;
    char *before = strndup(s + start, end - start);
    printf("{\"ev\":\"texto\",\"antes\":");
    json_str(stdout, sensitive() ? "" : before);
    printf(",\"sensivel\":%s,\"conhecido\":%s}\n", sensitive() ? "true" : "false", surrounding ? "true" : "false");
    fflush(stdout);
    free(before);
}

static void emit_error(const char *msg) {
    printf("{\"ev\":\"erro\",\"msg\":");
    json_str(stdout, msg);
    printf("}\n");
    fflush(stdout);
}

// ---- input method -------------------------------------------------------

static void im_activate(void *data, struct zwp_input_method_v2 *m) {
    (void)data; (void)m;
    pending_active = true;
    // activate zera o estado anterior
    free(pending_surrounding);
    pending_surrounding = NULL;
    pending_cursor = 0;
    pending_purpose = 0;
    pending_hint = 0;
}

static void im_deactivate(void *data, struct zwp_input_method_v2 *m) {
    (void)data; (void)m;
    pending_active = false;
}

static void im_surrounding_text(void *data, struct zwp_input_method_v2 *m, const char *text, uint32_t cursor, uint32_t anchor) {
    (void)data; (void)m; (void)anchor;
    free(pending_surrounding);
    pending_surrounding = strdup(text ? text : "");
    pending_cursor = cursor;
}

static void im_text_change_cause(void *data, struct zwp_input_method_v2 *m, uint32_t cause) {
    (void)data; (void)m; (void)cause;
}

static void im_content_type(void *data, struct zwp_input_method_v2 *m, uint32_t h, uint32_t p) {
    (void)data; (void)m;
    pending_hint = h;
    pending_purpose = p;
}

static void im_done(void *data, struct zwp_input_method_v2 *m) {
    (void)data; (void)m;
    serial++;
    bool was_active = active;
    active = pending_active;
    purpose = pending_purpose;
    hint = pending_hint;
    bool text_changed = (pending_surrounding == NULL) != (surrounding == NULL) ||
                        (pending_surrounding && surrounding && (strcmp(pending_surrounding, surrounding) || pending_cursor != cursor_pos));
    free(surrounding);
    surrounding = pending_surrounding ? strdup(pending_surrounding) : NULL;
    cursor_pos = pending_cursor;
    if (!active) {
        free(surrounding);
        surrounding = NULL;
    }
    if (active != emitted_active || purpose != emitted_purpose || hint != emitted_hint || (active && !was_active))
        emit_active();
    if (active && (text_changed || !was_active))
        emit_text();
    surrounding_changed = false;
}

static void im_unavailable_ev(void *data, struct zwp_input_method_v2 *m) {
    (void)data; (void)m;
    im_unavailable = true;
    active = false;
    emit_error("outro método de entrada (fcitx/ibus?) já está ativo: sem detectar campos de texto");
}

static const struct zwp_input_method_v2_listener im_listener = {
    .activate = im_activate,
    .deactivate = im_deactivate,
    .surrounding_text = im_surrounding_text,
    .text_change_cause = im_text_change_cause,
    .content_type = im_content_type,
    .done = im_done,
    .unavailable = im_unavailable_ev,
};

// ---- registry -----------------------------------------------------------

static void reg_global(void *data, struct wl_registry *reg, uint32_t name, const char *iface, uint32_t version) {
    (void)data; (void)version;
    if (!strcmp(iface, wl_seat_interface.name) && !seat)
        seat = wl_registry_bind(reg, name, &wl_seat_interface, 1);
    else if (!strcmp(iface, zwp_input_method_manager_v2_interface.name))
        im_manager = wl_registry_bind(reg, name, &zwp_input_method_manager_v2_interface, 1);
    else if (!strcmp(iface, zwp_virtual_keyboard_manager_v1_interface.name))
        vk_manager = wl_registry_bind(reg, name, &zwp_virtual_keyboard_manager_v1_interface, 1);
}

static void reg_remove(void *data, struct wl_registry *reg, uint32_t name) {
    (void)data; (void)reg; (void)name;
}

static const struct wl_registry_listener reg_listener = {reg_global, reg_remove};

// ---- teclado virtual ----------------------------------------------------

static bool setup_vk(void) {
    if (!vk_manager)
        return false;
    struct xkb_context *ctx = xkb_context_new(XKB_CONTEXT_NO_FLAGS);
    const char *layout = getenv("ECLIPSE_OSK_LAYOUT");
    struct xkb_rule_names names = {.layout = layout && *layout ? layout : "us"};
    keymap = xkb_keymap_new_from_names(ctx, &names, XKB_KEYMAP_COMPILE_NO_FLAGS);
    xkb_context_unref(ctx);
    if (!keymap)
        return false;
    char *str = xkb_keymap_get_as_string(keymap, XKB_KEYMAP_FORMAT_TEXT_V1);
    size_t size = strlen(str) + 1;
    int fd = memfd_create("eclipse-osk-keymap", MFD_CLOEXEC);
    if (fd < 0 || ftruncate(fd, (off_t)size) < 0) {
        free(str);
        return false;
    }
    char *map = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    memcpy(map, str, size);
    munmap(map, size);
    free(str);
    vk = zwp_virtual_keyboard_manager_v1_create_virtual_keyboard(vk_manager, seat);
    zwp_virtual_keyboard_v1_keymap(vk, WL_KEYBOARD_KEYMAP_FORMAT_XKB_V1, fd, (uint32_t)size);
    close(fd);
    return true;
}

static xkb_keycode_t find_keycode(xkb_keysym_t sym) {
    xkb_keycode_t min = xkb_keymap_min_keycode(keymap), max = xkb_keymap_max_keycode(keymap);
    for (xkb_keycode_t kc = min; kc <= max; kc++) {
        const xkb_keysym_t *syms;
        int n = xkb_keymap_key_get_syms_by_level(keymap, kc, 0, 0, &syms);
        for (int i = 0; i < n; i++)
            if (syms[i] == sym)
                return kc;
    }
    return 0;
}

static void run_wtype(char *const argv[]) {
    pid_t pid;
    if (posix_spawnp(&pid, "wtype", NULL, NULL, argv, environ) == 0)
        waitpid(pid, NULL, 0); // em ordem: o próximo comando só depois deste
}

// "BackSpace" ou com modificador: "ctrl+BackSpace"
static void press_key(const char *spec) {
    bool ctrl = false;
    if (!strncmp(spec, "ctrl+", 5)) {
        ctrl = true;
        spec += 5;
    }
    xkb_keysym_t sym = xkb_keysym_from_name(spec, XKB_KEYSYM_CASE_INSENSITIVE);
    if (sym == XKB_KEY_NoSymbol)
        return;
    xkb_keycode_t kc = vk ? find_keycode(sym) : 0;
    if (!kc) {
        char *argv[] = {"wtype", ctrl ? "-M" : "-k", ctrl ? "ctrl" : (char *)spec, ctrl ? "-k" : NULL, (char *)spec, NULL};
        run_wtype(argv);
        return;
    }
    uint32_t ctrl_mask = 0;
    if (ctrl) {
        xkb_mod_index_t idx = xkb_keymap_mod_get_index(keymap, XKB_MOD_NAME_CTRL);
        if (idx != XKB_MOD_INVALID)
            ctrl_mask = 1u << idx;
        zwp_virtual_keyboard_v1_modifiers(vk, ctrl_mask, 0, 0, 0);
    }
    uint32_t t = now_ms();
    zwp_virtual_keyboard_v1_key(vk, t, kc - 8, WL_KEYBOARD_KEY_STATE_PRESSED);
    zwp_virtual_keyboard_v1_key(vk, t + 1, kc - 8, WL_KEYBOARD_KEY_STATE_RELEASED);
    if (ctrl)
        zwp_virtual_keyboard_v1_modifiers(vk, 0, 0, 0, 0);
    wl_display_flush(display);
}

static void type_text(const char *text, unsigned del_bytes, unsigned del_chars) {
    if (active && im) {
        if (del_bytes)
            zwp_input_method_v2_delete_surrounding_text(im, del_bytes, 0);
        if (*text)
            zwp_input_method_v2_commit_string(im, text);
        zwp_input_method_v2_commit(im, serial);
        wl_display_flush(display);
        return;
    }
    // sem campo ativo: tudo pelo wtype, numa chamada só (mantém a ordem)
    char **argv = calloc(del_chars * 2 + 4, sizeof(char *));
    int n = 0;
    argv[n++] = "wtype";
    for (unsigned i = 0; i < del_chars; i++) {
        argv[n++] = "-k";
        argv[n++] = "BackSpace";
    }
    if (*text) {
        argv[n++] = "--";
        argv[n++] = (char *)text;
    }
    argv[n] = NULL;
    if (n > 1)
        run_wtype(argv);
    free(argv);
}

// ---- comandos do shell --------------------------------------------------

static void set_open(bool is_open) {
    osk_open = is_open;
    if (is_open) {
        int fd = open(flag_path, O_WRONLY | O_CREAT | O_CLOEXEC, 0600);
        if (fd >= 0)
            close(fd);
    } else {
        unlink(flag_path);
    }
}

static void handle_line(char *line) {
    size_t len = strlen(line);
    if (len && line[len - 1] == '\n')
        line[--len] = 0;
    if (!strncmp(line, "open ", 5)) {
        set_open(line[5] == '1');
    } else if (!strncmp(line, "text ", 5)) {
        type_text(line + 5, 0, 0);
    } else if (!strncmp(line, "replace ", 8)) {
        char *p = line + 8, *end;
        unsigned long bytes = strtoul(p, &end, 10);
        unsigned long chars = strtoul(end, &end, 10);
        if (*end == ' ')
            end++;
        if (chars > 64)
            chars = 64;
        type_text(end, (unsigned)bytes, (unsigned)chars);
    } else if (!strncmp(line, "key ", 4)) {
        press_key(line + 4);
    } else if (!strcmp(line, "estado")) {
        emit_active();
        if (active)
            emit_text();
    }
}

static void cleanup(void) {
    unlink(flag_path);
    unlink(sock_path);
}

static void on_signal(int sig) {
    (void)sig;
    unlink(flag_path);
    unlink(sock_path);
    _exit(0);
}

int main(void) {
    prctl(PR_SET_PDEATHSIG, SIGTERM);
    signal(SIGTERM, on_signal);
    signal(SIGINT, on_signal);
    signal(SIGHUP, on_signal);
    signal(SIGPIPE, SIG_IGN);

    const char *rt = getenv("XDG_RUNTIME_DIR");
    if (!rt)
        rt = "/tmp";
    snprintf(flag_path, sizeof flag_path, "%s/eclipse-osk.aberto", rt);
    snprintf(sock_path, sizeof sock_path, "%s/eclipse-osk.sock", rt);
    unlink(flag_path);
    atexit(cleanup);

    display = wl_display_connect(NULL);
    if (!display) {
        emit_error("sem conexão com o Wayland");
        return 1;
    }
    struct wl_registry *reg = wl_display_get_registry(display);
    wl_registry_add_listener(reg, &reg_listener, NULL);
    wl_display_roundtrip(display);
    if (!seat) {
        emit_error("sem wl_seat");
        return 1;
    }
    if (im_manager) {
        im = zwp_input_method_manager_v2_get_input_method(im_manager, seat);
        zwp_input_method_v2_add_listener(im, &im_listener, NULL);
    } else {
        emit_error("o compositor não tem zwp_input_method_manager_v2: sem detectar campos de texto");
    }
    if (!setup_vk())
        emit_error("sem teclado virtual: teclas especiais vão pelo wtype");
    wl_display_roundtrip(display);

    // socket do controle
    int sock = socket(AF_UNIX, SOCK_DGRAM | SOCK_CLOEXEC | SOCK_NONBLOCK, 0);
    struct sockaddr_un addr = {.sun_family = AF_UNIX};
    snprintf(addr.sun_path, sizeof addr.sun_path, "%s", sock_path);
    unlink(sock_path);
    if (sock < 0 || bind(sock, (struct sockaddr *)&addr, sizeof addr) < 0) {
        emit_error("não deu pra abrir o socket do controle");
        if (sock >= 0)
            close(sock);
        sock = -1;
    } else {
        chmod(sock_path, 0600);
    }

    emit_active();

    char *inbuf = NULL;
    size_t inlen = 0, incap = 0;
    struct pollfd fds[3] = {
        {.fd = wl_display_get_fd(display), .events = POLLIN},
        {.fd = STDIN_FILENO, .events = POLLIN},
        {.fd = sock, .events = POLLIN},
    };
    for (;;) {
        while (wl_display_prepare_read(display) != 0)
            wl_display_dispatch_pending(display);
        wl_display_flush(display);
        if (poll(fds, sock >= 0 ? 3 : 2, -1) < 0) {
            wl_display_cancel_read(display);
            if (errno == EINTR)
                continue;
            break;
        }
        if (fds[0].revents & POLLIN) {
            if (wl_display_read_events(display) < 0)
                break;
        } else {
            wl_display_cancel_read(display);
        }
        if (fds[0].revents & (POLLERR | POLLHUP))
            break;
        if (wl_display_dispatch_pending(display) < 0)
            break;

        if (fds[1].revents & (POLLIN | POLLHUP)) {
            if (inlen + 4096 > incap) {
                incap = (inlen + 4096) * 2;
                inbuf = realloc(inbuf, incap);
            }
            ssize_t n = read(STDIN_FILENO, inbuf + inlen, incap - inlen - 1);
            if (n <= 0)
                break; // shell fechou: sai junto
            inlen += (size_t)n;
            inbuf[inlen] = 0;
            char *start = inbuf, *nl;
            while ((nl = memchr(start, '\n', inlen - (size_t)(start - inbuf)))) {
                *nl = 0;
                handle_line(start);
                start = nl + 1;
            }
            inlen -= (size_t)(start - inbuf);
            memmove(inbuf, start, inlen);
        }

        if (sock >= 0 && (fds[2].revents & POLLIN)) {
            char buf[64];
            ssize_t n;
            while ((n = recv(sock, buf, sizeof buf - 1, 0)) > 0) {
                buf[n] = 0;
                last_pad = now_s();
                char name[32];
                int v = 0, v2 = 0;
                if (osk_open && sscanf(buf, "mover %d %d", &v, &v2) == 2) {
                    printf("{\"ev\":\"mover\",\"x\":%d,\"y\":%d}\n", v, v2);
                    fflush(stdout);
                } else if (osk_open && sscanf(buf, "%31s %d", name, &v) == 2) {
                    printf("{\"ev\":\"pad\",\"b\":");
                    json_str(stdout, name);
                    printf(",\"v\":%d}\n", v);
                    fflush(stdout);
                }
            }
        }
    }
    return 0;
}
