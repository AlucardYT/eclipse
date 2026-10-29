"""Janela do Eclipse: assistente de instalação (primeira vez) e Eclipse Central depois
(plugins, atualizações do Eclipse e os outros projetos do Alucard)."""

import threading
import time
from datetime import datetime

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, Gio, GLib, GObject, Gtk  # noqa: E402

from . import plugins, sistema, tema  # noqa: E402

APP_ID = "io.github.alucky.EclipseCentral"

CSS = """
.chip { padding: 2px 9px; border-radius: 99px; font-size: 0.85em; font-weight: 600;
        background: alpha(var(--accent-bg-color), 0.18); color: var(--accent-color); }
.chip.fraco { background: alpha(var(--window-fg-color), 0.08); color: alpha(var(--window-fg-color), 0.7); }
.aviso { padding: 10px 14px; border-radius: 12px; background: var(--card-bg-color); }
"""


def chip(texto, *classes):
    lbl = Gtk.Label(label=texto, valign=Gtk.Align.CENTER, css_classes=["chip", *classes])
    return lbl


def esc(texto):
    return GLib.markup_escape_text(texto or "")


def pagina_rolavel(*filhos, largura=760):
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=18,
                  margin_top=24, margin_bottom=24, margin_start=18, margin_end=18)
    for f in filhos:
        box.append(f)
    clamp = Adw.Clamp(maximum_size=largura, child=box)
    return Gtk.ScrolledWindow(hscrollbar_policy=Gtk.PolicyType.NEVER, vexpand=True, child=clamp)


class SeletorPlugins:
    """Grupos de SwitchRow com os plugins; ligar puxa as dependências, desligar
    desliga quem depende. `ao_mudar(plugin, ligado)` é chamado só quando o usuário mexe."""

    def __init__(self, marcados, ao_mudar=None):
        self.todos = plugins.listar()
        self.linhas = {}
        self.ao_mudar = ao_mudar
        self._mexendo = False
        self.grupos = []
        for tipo, titulo, desc in (
                ("shell", "Recursos do shell", "Partes do shell que dá pra ligar e desligar"),
                ("sistema", "Sistema", "Programas, serviços e configurações que acompanham o shell")):
            grupo = Adw.PreferencesGroup(title=titulo, description=desc)
            for p in self.todos.values():
                if p.tipo != tipo:
                    continue
                if p.obrigatorio:
                    row = Adw.ActionRow(title=esc(p.nome), subtitle=esc(p.descricao), subtitle_lines=3)
                    row.add_suffix(chip("Sempre", "fraco"))
                    grupo.add(row)
                    continue
                row = Adw.SwitchRow(title=esc(p.nome), subtitle=esc(p.descricao), subtitle_lines=3,
                                    active=p.id in marcados)
                row.connect("notify::active", self._mudou, p)
                self.linhas[p.id] = row
                grupo.add(row)
            self.grupos.append(grupo)

    def marcados(self):
        return [pid for pid, row in self.linhas.items() if row.get_active()]

    def _mudou(self, row, _pspec, p):
        if self._mexendo:
            return
        self._mexendo = True
        desligados = [p]
        try:
            if row.get_active():
                for dep in plugins.resolver([p.id], self.todos):
                    if dep.id in self.linhas:
                        self.linhas[dep.id].set_active(True)
            else:
                for outro in self.todos.values():
                    if outro.id in self.linhas and outro.id != p.id and \
                            p.id in {d.id for d in plugins.resolver([outro.id], self.todos)}:
                        if self.linhas[outro.id].get_active():
                            self.linhas[outro.id].set_active(False)
                            desligados.append(outro)
        finally:
            self._mexendo = False
        if not self.ao_mudar:
            return
        if row.get_active():
            self.ao_mudar(p, True)  # as dependências entram no mesmo plano
        else:
            for q in desligados:
                self.ao_mudar(q, False)


# -- assistente ----------------------------------------------------------------------

class Assistente:
    """Passos da primeira instalação (o AdwNavigationView não deixa herdar)."""

    def __init__(self, win):
        self.nav = Adw.NavigationView()
        self.win = win
        self.seletor = SeletorPlugins({p.id for p in plugins.listar().values() if p.padrao})
        self.dots_linhas = {}
        self.push(self._boas_vindas())

    def push(self, pagina):
        self.nav.push(pagina)

    def pop(self):
        self.nav.pop()

    def _botao(self, rotulo, fn, estilo="suggested-action"):
        b = Gtk.Button(label=rotulo, halign=Gtk.Align.CENTER, css_classes=["pill", estilo])
        b.connect("clicked", lambda _b: fn())
        return b

    def _pagina(self, titulo, conteudo):
        view = Adw.ToolbarView(content=conteudo)
        view.add_top_bar(Adw.HeaderBar())
        return Adw.NavigationPage(title=titulo, child=view)

    def _boas_vindas(self):
        status = Adw.StatusPage(icon_name="weather-clear-night-symbolic", title="Eclipse",
                                description="Shell para Hyprland, com os plugins que você escolher.\n"
                                            "Baseado no Caelestia e no MiDnight.")
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12, halign=Gtk.Align.CENTER)
        if plugins.migracao_pendente():
            box.append(Gtk.Label(label="Achamos uma instalação do Caelestia: as suas configurações\n"
                                       "vão junto (~/.config/caelestia → ~/.config/eclipse).",
                                 justify=Gtk.Justification.CENTER, css_classes=["aviso"]))
        box.append(self._botao("Começar", lambda: self.push(self._pg_plugins())))
        status.set_child(box)
        return self._pagina("Bem-vindo", status)

    def _pg_plugins(self):
        botao = self._botao("Continuar", lambda: self.push(self._pg_dots()))
        return self._pagina("Plugins", pagina_rolavel(*self.seletor.grupos, botao))

    def _pg_dots(self):
        ja_tem = plugins.dots_instalados()
        aplicar = Adw.SwitchRow(
            title="Aplicar a configuração do sistema",
            subtitle="Hyprland, fish, foot, temas GTK/Qt e apps (os arquivos atuais vão para backup)",
            active=ja_tem is None and not plugins.migracao_pendente())
        grupo = Adw.PreferencesGroup(
            title="Configuração do sistema",
            description="Se você já tem seu Hyprland configurado (ou está vindo do Caelestia), "
                        "pode deixar desligado.")
        grupo.add(aplicar)
        comps = Adw.ExpanderRow(title="Componentes", subtitle="O que entra quando aplicar")
        marcados = set(ja_tem or [])
        for c in plugins.componentes_dots():
            row = Adw.SwitchRow(title=c.id, subtitle=" ".join(c.pacotes[:6]) or None,
                                active=c.id in marcados if ja_tem is not None else c.padrao)
            self.dots_linhas[c.id] = row
            comps.add_row(row)
        aplicar.bind_property("active", comps, "sensitive", GObject.BindingFlags.SYNC_CREATE)
        grupo.add(comps)
        self.aplicar_dots = aplicar
        botao = self._botao("Ver o que vai ser feito", lambda: self._resumo())
        return self._pagina("Sistema", pagina_rolavel(grupo, botao))

    def _resumo(self):
        dots = [c for c, row in self.dots_linhas.items() if row.get_active()] \
            if self.aplicar_dots.get_active() else None
        ids = self.seletor.marcados()
        self.win.rodar(lambda: plugins.plano(ids, dots), lambda pl: self.push(self._pg_resumo(pl)))

    def _pg_resumo(self, pl):
        grupo = Adw.PreferencesGroup(title="Vai ser feito", description=", ".join(p.nome for p in pl.plugins))
        if pl.pacote_eclipse:
            grupo.add(Adw.ActionRow(title="Compilar e instalar o pacote eclipse-git",
                                    subtitle="Plugin do shell em C++ e a CLI eclipse (alguns minutos)"))
        if pl.migrar:
            grupo.add(Adw.ActionRow(title="Trazer a instalação do Caelestia",
                                    subtitle="Pastas, atalhos do Hyprland, senhas guardadas e o pacote antigo"))
        arquivos = Adw.ExpanderRow(title=f"{len(pl.arquivos)} arquivo(s) na sua pasta pessoal",
                                   subtitle="O que for substituído vai para ~/.cache/eclipse/backup-…")
        for rel, estado in pl.arquivos[:400]:
            arquivos.add_row(Adw.ActionRow(title=esc("~/" + rel), subtitle=estado))
        grupo.add(arquivos)
        if pl.etc:
            etc = Adw.ExpanderRow(title=f"{len(pl.etc)} arquivo(s) em /etc", subtitle="Pede a senha (sudo)")
            for _p, rel in pl.etc:
                etc.add_row(Adw.ActionRow(title=esc("/etc/" + rel)))
            grupo.add(etc)
        if pl.pacotes:
            grupo.add(Adw.ActionRow(title=f"Instalar {len(pl.pacotes)} pacote(s)", subtitle=esc(" ".join(pl.pacotes)),
                                    subtitle_lines=3))
        if pl.servicos:
            grupo.add(Adw.ActionRow(title="Ligar serviços", subtitle=esc(" ".join(pl.servicos)), subtitle_lines=2))
        for p in pl.pos:
            grupo.add(Adw.ActionRow(title=esc(f"{p.nome}: passos extras"), subtitle=esc(p.extra or None),
                                    subtitle_lines=3))
        if pl.dots is not None:
            grupo.add(Adw.ActionRow(title="Aplicar a configuração do sistema",
                                    subtitle=esc(", ".join(pl.dots) or "nenhum componente")))
        if pl.desligados:
            grupo.add(Adw.ActionRow(title="Plugins do shell desligados", subtitle=esc(", ".join(pl.desligados))))
        aviso = Gtk.Label(label="A instalação abre um terminal; se pedir, digite sua senha lá.",
                          wrap=True, css_classes=["dim-label"])
        botao = self._botao("Instalar", lambda: self._instalar(pl))
        return self._pagina("Resumo", pagina_rolavel(grupo, aviso, botao))

    def _instalar(self, pl):
        roteiro = plugins.script(pl)

        def feito(st):
            self.push(self._pg_fim(st))

        self.win.rodar(lambda: sistema.no_terminal("Instalando o Eclipse", roteiro), feito)

    def _pg_fim(self, st):
        ok = st == 0
        status = Adw.StatusPage(
            icon_name="emblem-ok-symbolic" if ok else "dialog-warning-symbolic",
            title="Pronto!" if ok else "A instalação não terminou",
            description="O Eclipse está instalado. Reinicie o shell para usar." if ok else
            ("O terminal foi fechado antes do fim." if st is None else f"Deu erro (código {st}). "
             "Dá pra tentar de novo: o que já foi feito não é refeito."))
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12, halign=Gtk.Align.CENTER)
        if ok:
            box.append(self._botao("Iniciar o shell", self.win.reiniciar))
            box.append(self._botao("Abrir o Eclipse Central", self.win.mostrar_central, "flat"))
        else:
            box.append(self._botao("Voltar ao resumo", lambda: self.pop()))
        status.set_child(box)
        return self._pagina("Fim", status)


# -- Eclipse Central -------------------------------------------------------------------

class PaginaPlugins(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.recarregar()

    def recarregar(self):
        while (filho := self.get_first_child()):
            self.remove(filho)
        inst = plugins.instalados() or set()
        deslig = plugins.desligados()
        marcados = {pid for pid in inst
                    if not (set(plugins.listar()[pid].shell) & deslig)} if inst else set()
        self.seletor = SeletorPlugins(marcados, self._mudou)
        dica = Gtk.Label(label="Plugins do shell mudam na hora (alguns só ao reiniciar o shell). "
                               "Os de sistema abrem um terminal para instalar.",
                         wrap=True, xalign=0, css_classes=["dim-label"])
        self.append(pagina_rolavel(dica, *self.seletor.grupos))

    def _mudou(self, p, ligado):
        if p.tipo == "shell" and ligado and p.id in (plugins.instalados() or set()):
            plugins.ligar_shell(p, True)
            self.win.avisar(f"{p.nome} ligado", reiniciar=p.id in ("emojikb", "cheatsheet"))
            return
        if not ligado:
            try:
                plugins.desinstalar(p)
            except plugins.ErroPlugin as e:
                self.win.avisar(str(e))
            else:
                self.win.avisar(f"{p.nome} desligado")
            return
        ids = sorted((plugins.instalados() or set()) | {p.id})

        def feito(st):
            self.win.avisar(f"{p.nome} instalado" if st == 0 else f"{p.nome}: a instalação não terminou",
                            reiniciar=st == 0)
            self.recarregar()

        self.win.rodar(lambda: sistema.no_terminal(f"Instalando {p.nome}",
                                                   plugins.script(plugins.plano(ids))), feito)


class PaginaAtualizacoes(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.commits = []
        self.resumo = Gtk.Label(xalign=0, wrap=True, css_classes=["dim-label"])
        self.lista = Gtk.ListBox(css_classes=["boxed-list"], selection_mode=Gtk.SelectionMode.NONE)
        self.botao = Gtk.Button(label="Atualizar o Eclipse", halign=Gtk.Align.CENTER,
                                css_classes=["pill", "suggested-action"], visible=False)
        self.botao.connect("clicked", lambda _b: self.atualizar())
        self.append(pagina_rolavel(self.resumo, self.lista, self.botao))

    def carregar(self, commits):
        self.commits = commits
        self.lista.remove_all()
        if not sistema.tem_remoto():
            self.resumo.set_label("Este repo do Eclipse não tem GitHub configurado: nada para buscar.")
        elif not commits:
            self.resumo.set_label("O Eclipse está em dia.")
        else:
            extra = " Inclui mudanças no plugin em C++ ou na CLI: o pacote eclipse-git vai ser " \
                    "recompilado (abre um terminal)." if sistema.precisa_recompilar(commits) else ""
            self.resumo.set_label(f"{len(commits)} atualização(ões) no GitHub.{extra}")
        for c in commits:
            quando = datetime.fromtimestamp(c.data).strftime("%d/%m/%Y %H:%M")
            row = Adw.ActionRow(title=esc(c.titulo), subtitle=esc(f"{c.autor} · {quando} · "
                                                                  f"{len(c.arquivos)} arquivo(s)"))
            self.lista.append(row)
        self.lista.set_visible(bool(commits))
        self.botao.set_visible(bool(commits))

    def atualizar(self):
        recompilar = sistema.precisa_recompilar(self.commits)

        def trabalho():
            sistema.trazer_eclipse()
            st = sistema.no_terminal("Recompilando o Eclipse", sistema.script_pacote()) if recompilar else 0
            inst = plugins.instalados()
            if inst:
                plugins.copiar(sorted(inst), log=lambda _m: None)
            return st

        def feito(st):
            self.win.avisar("Eclipse atualizado" if st == 0 else "Arquivos atualizados, mas o pacote "
                            "eclipse-git não foi recompilado", reiniciar=True)
            self.win.recarregar()

        self.win.rodar(trabalho, feito)


class PaginaProjetos(Gtk.Box):
    """Os outros projetos do Alucard: baixar, instalar e atualizar cada um."""

    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.resumo = Gtk.Label(xalign=0, wrap=True, css_classes=["dim-label"])
        self.lista = Gtk.ListBox(css_classes=["boxed-list"], selection_mode=Gtk.SelectionMode.NONE)
        self.append(pagina_rolavel(self.resumo, self.lista, largura=820))

    def carregar(self, projetos):
        self.lista.remove_all()
        novos = [p for p in projetos if p.atras]
        fora = [p for p in projetos if not p.baixado]
        partes = [f"{len(projetos)} projeto(s)"]
        if novos:
            partes.append(f"{len(novos)} com atualização")
        if fora:
            partes.append(f"{len(fora)} ainda não instalado(s)")
        self.resumo.set_label(" · ".join(partes) + ". Ficam em ~/Projetos.")
        for p in projetos:
            self.lista.append(self._linha(p))

    def _linha(self, p):
        row = Adw.ActionRow(title=esc(p.nome), subtitle=esc(p.descricao or "Sem descrição"), subtitle_lines=2)
        if p.atras:
            row.add_suffix(chip(f"{p.atras} novo(s)"))
        elif p.baixado:
            row.add_suffix(chip("Em dia", "fraco"))
        if p.baixado:
            pasta = Gtk.Button(icon_name="folder-open-symbolic", valign=Gtk.Align.CENTER,
                               tooltip_text="Abrir a pasta", css_classes=["flat"])
            pasta.connect("clicked", lambda _b: Gtk.FileLauncher(
                file=Gio.File.new_for_path(p.pasta)).launch(self.win, None, None))
            row.add_suffix(pasta)
        web = Gtk.Button(icon_name="web-browser-symbolic", valign=Gtk.Align.CENTER,
                         tooltip_text="Ver no GitHub", css_classes=["flat"])
        web.connect("clicked", lambda _b: Gtk.UriLauncher(uri=p.url).launch(self.win, None, None))
        row.add_suffix(web)
        if not p.baixado:
            rotulo = "Instalar"
        elif p.atras:
            rotulo = "Atualizar"
        else:
            rotulo = "Reinstalar"
        if p.baixado and not p.instalador and not p.atras:
            return row
        acao = Gtk.Button(label=rotulo, valign=Gtk.Align.CENTER,
                          css_classes=["suggested-action"] if rotulo != "Reinstalar" else [])
        acao.connect("clicked", lambda _b: self.instalar(p))
        row.add_suffix(acao)
        return row

    def instalar(self, p):
        def feito(st):
            msg = (f"{p.nome} instalado" if st == 0 else
                   f"{p.nome} baixado em ~/Projetos" if st is None and not p.instalador else
                   f"{p.nome}: a instalação não terminou")
            self.win.avisar(msg)
            self.win.recarregar_projetos(buscar=False)

        self.win.rodar(lambda: sistema.instalar_projeto(p), feito)


class Central(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.stack = Adw.ViewStack()
        self.plugins = PaginaPlugins(win)
        self.atualizacoes = PaginaAtualizacoes(win)
        self.projetos = PaginaProjetos(win)
        self.stack.add_titled_with_icon(self.plugins, "plugins", "Plugins", "application-x-addon-symbolic")
        self.stack.add_titled_with_icon(self.atualizacoes, "atualizacoes", "Atualizações",
                                        "software-update-available-symbolic")
        self.stack.add_titled_with_icon(self.projetos, "projetos", "Projetos", "folder-symbolic")
        header = Adw.HeaderBar(title_widget=Adw.ViewSwitcher(stack=self.stack,
                                                             policy=Adw.ViewSwitcherPolicy.WIDE))
        buscar = Gtk.Button(icon_name="view-refresh-symbolic", tooltip_text="Buscar atualizações")
        buscar.connect("clicked", lambda _b: win.recarregar())
        header.pack_start(buscar)
        header.pack_start(win.spinner)
        reiniciar = Gtk.Button(icon_name="system-reboot-symbolic", tooltip_text="Reiniciar o shell")
        reiniciar.connect("clicked", lambda _b: win.reiniciar())
        header.pack_end(reiniciar)
        view = Adw.ToolbarView(content=self.stack, vexpand=True)
        view.add_top_bar(header)
        self.append(view)


class Janela(Adw.ApplicationWindow):
    def __init__(self, app, assistente=False):
        super().__init__(application=app, title="Eclipse", default_width=980, default_height=760,
                         icon_name="weather-clear-night-symbolic")
        self.ocupado = 0
        self._tema_v = None
        self._providers = None
        self.aplicar_tema()
        self.spinner = Adw.Spinner(visible=False)
        self.toasts = Adw.ToastOverlay()
        self.set_content(self.toasts)
        self.central = None
        if assistente or plugins.instalados() is None:
            self.assistente = Assistente(self)
            self.toasts.set_child(self.assistente.nav)
        else:
            self.mostrar_central()
        GLib.timeout_add_seconds(3, self._vigiar_tema)

    def mostrar_central(self):
        self.central = Central(self)
        self.toasts.set_child(self.central)
        self.recarregar()

    def aplicar_tema(self):
        self._tema_v = tema.version()
        self._providers = tema.apply(self._providers, CSS)

    def _vigiar_tema(self):
        if tema.version() != self._tema_v:
            self.aplicar_tema()
        return GLib.SOURCE_CONTINUE

    def rodar(self, fn, feito, falhou=None):
        self._ocupar(1)

        def thread():
            try:
                res, err = fn(), None
            except Exception as e:  # noqa: BLE001
                res, err = None, e
            GLib.idle_add(fim, res, err)

        def fim(res, err):
            self._ocupar(-1)
            if err is None:
                feito(res)
            elif falhou:
                falhou(err)
            else:
                self.avisar(f"Erro: {err}")
            return GLib.SOURCE_REMOVE

        threading.Thread(target=thread, daemon=True).start()

    def _ocupar(self, d):
        self.ocupado = max(0, self.ocupado + d)
        self.spinner.set_visible(self.ocupado > 0)
        self.set_sensitive(self.ocupado == 0)

    def avisar(self, texto, reiniciar=False):
        t = Adw.Toast(title=esc(texto), timeout=6 if reiniciar else 4)
        if reiniciar:
            t.set_button_label("Reiniciar shell")
            t.connect("button-clicked", lambda _t: self.reiniciar())
        self.toasts.add_toast(t)

    def recarregar(self):
        if not self.central:
            return

        def trabalho():
            if sistema.tem_remoto():
                sistema.buscar_eclipse()
            return sistema.commits_novos()

        self.rodar(trabalho, self.central.atualizacoes.carregar,
                   lambda e: self.avisar(f"Atualizações: {e}"))
        self.recarregar_projetos()

    def recarregar_projetos(self, buscar=True):
        self.rodar(lambda: sistema.listar_projetos(buscar), self.central.projetos.carregar,
                   lambda e: self.avisar(f"Projetos: {e}"))

    def reiniciar(self):
        self.avisar("Reiniciando o shell…")
        self.rodar(sistema.reiniciar_shell,
                   lambda ok: self.avisar("Shell reiniciado" if ok else
                                          "O shell não voltou: aperte Ctrl+Super+Alt+R"))


class App(Adw.Application):
    def __init__(self, teste=False, assistente=False):
        flags = Gio.ApplicationFlags.NON_UNIQUE if teste else Gio.ApplicationFlags.DEFAULT_FLAGS
        super().__init__(application_id=APP_ID + (".Teste" if teste else ""), flags=flags)
        self.assistente = assistente

    def do_activate(self):
        win = self.get_active_window() or Janela(self, self.assistente)
        win.present()


def main(argv):
    time.tzset()
    teste = "--teste" in argv
    assistente = "--assistente" in argv
    argv = [a for a in argv if a not in ("--teste", "--assistente")]
    return App(teste, assistente).run(argv)
