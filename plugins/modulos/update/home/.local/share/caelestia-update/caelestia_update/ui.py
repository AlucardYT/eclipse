"""Janela do Caelestia Update: lista os commits novos, mostra o diff e adiciona no shell."""

import threading
import time
from datetime import datetime

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, Gio, GLib, Gtk, Pango  # noqa: E402

from . import fontes, tema  # noqa: E402

APP_ID = "io.github.alucky.CaelestiaUpdate"
DIFF_LINHAS = 6000

TIPOS = {
    "shell": ("Shell", "Só QML: entra direto no seu shell"),
    "misto": ("Shell + C++", "Mexe no QML e no plugin em C++"),
    "pacote": ("Só C++", "Plugin em C++: chega pelo pacote midnight-shell-git"),
    "nada": ("Sem efeito", "CI, nix ou documentação do repo"),
}
FONTES = {"midnight": "Midnight", "shell": "caelestia-shell", "alucard": "caelestia-alucard"}

CSS = """
.chip { padding: 2px 9px; border-radius: 99px; font-size: 0.85em; font-weight: 600;
        background: alpha(var(--accent-bg-color), 0.18); color: var(--accent-color); }
.chip.misto { background: alpha(var(--destructive-bg-color), 0.18); color: var(--destructive-color); }
.chip.fraco { background: alpha(var(--window-fg-color), 0.08); color: alpha(var(--window-fg-color), 0.7); }
.chip.ok { background: var(--accent-bg-color); color: var(--accent-fg-color); }
.aviso { padding: 10px 14px; border-radius: 12px; background: var(--card-bg-color); }
.aviso.ruim { background: alpha(var(--destructive-bg-color), 0.15); }
textview.diff, textview.diff text { background: var(--view-bg-color); }
row.ignorado { opacity: 0.55; }
"""


def quando(ts):
    return datetime.fromtimestamp(ts).strftime("%d/%m/%Y %H:%M")


def chip(texto, *classes):
    lbl = Gtk.Label(label=texto, valign=Gtk.Align.CENTER)
    lbl.add_css_class("chip")
    for c in classes:
        lbl.add_css_class(c)
    return lbl


class Pagina(Gtk.Paned):
    """Lista de commits à esquerda, detalhe + diff à direita."""

    def __init__(self, win, fonte):
        super().__init__(orientation=Gtk.Orientation.HORIZONTAL, position=400,
                         shrink_start_child=False, shrink_end_child=False)
        self.win = win
        self.fonte = fonte      # midnight | alucard
        self.commits = []
        self.atual = None

        # -- lista
        esq = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8,
                      margin_top=10, margin_bottom=10, margin_start=10, margin_end=6)
        if fonte == "midnight":
            self.filtro = Gtk.DropDown.new_from_strings(
                ["Dá pra adicionar", "Todos os novos", "Tudo (com aplicados e ignorados)"])
            self.filtro.connect("notify::selected", lambda *_: self.preencher())
            esq.append(self.filtro)
        else:
            self.filtro = None
        self.resumo = Gtk.Label(xalign=0, wrap=True, css_classes=["dim-label"])
        esq.append(self.resumo)
        self.lista = Gtk.ListBox(css_classes=["navigation-sidebar"])
        self.lista.connect("row-selected", self._selecionou)
        rol = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER)
        rol.set_child(self.lista)
        esq.append(rol)
        self.deps = []
        self.btn_deps = Gtk.Button(css_classes=["pill"], visible=False)
        self.btn_deps.connect("clicked", lambda _b: self.win.instalar_deps())
        esq.append(self.btn_deps)
        self.envio = None
        if fonte == "alucard" and fontes.DONO:
            self.envio = Gtk.Label(xalign=0, wrap=True, css_classes=["aviso"])
            esq.append(self.envio)
        self.btn_todos = Gtk.Button(css_classes=["pill"])
        if fonte == "alucard":
            self.btn_todos.add_css_class("suggested-action")
        self.btn_todos.connect("clicked", lambda _b: self.adicionar_todos())
        esq.append(self.btn_todos)
        self.set_start_child(esq)

        # -- detalhe
        self.direita = Gtk.Stack(transition_type=Gtk.StackTransitionType.CROSSFADE)
        self.vazio = Adw.StatusPage(icon_name="software-update-available-symbolic",
                                    title="Carregando…")
        self.direita.add_named(self.vazio, "vazio")
        self.direita.add_named(self._detalhe(), "commit")
        self.set_end_child(self.direita)

    def _detalhe(self):
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10,
                      margin_top=14, margin_bottom=10, margin_start=10, margin_end=14)
        self.d_titulo = Gtk.Label(xalign=0, wrap=True, selectable=True, css_classes=["title-2"])
        self.d_meta = Gtk.Label(xalign=0, wrap=True, selectable=True, css_classes=["dim-label"])
        self.d_chips = Gtk.Box(spacing=6)
        self.d_aviso = Gtk.Label(xalign=0, wrap=True, css_classes=["aviso"])
        self.d_corpo = Gtk.Label(xalign=0, wrap=True, selectable=True)

        botoes = Gtk.Box(spacing=8)
        self.btn_add = Gtk.Button(label="Adicionar", css_classes=["suggested-action", "pill"])
        self.btn_add.connect("clicked", lambda _b: self.adicionar(self.atual))
        self.btn_ign = Gtk.Button(css_classes=["pill"])
        self.btn_ign.connect("clicked", lambda _b: self._ignorar())
        web = Gtk.Button(label="Ver no GitHub", css_classes=["pill", "flat"])
        web.connect("clicked", lambda _b: self.atual and Gtk.UriLauncher(
            uri=fontes.link(self.atual)).launch(self.win, None, None))
        for b in (self.btn_add, self.btn_ign, web):
            botoes.append(b)

        self.d_arquivos = Gtk.Label(xalign=0, wrap=True, selectable=True,
                                    css_classes=["monospace"])
        self.d_exp = Gtk.Expander()
        self.d_exp.set_child(self.d_arquivos)

        self.buffer = Gtk.TextBuffer()
        for nome in ("add", "del", "hunk", "arquivo", "nota"):
            self.buffer.create_tag(nome)
        self.cores_diff()
        texto = Gtk.TextView(buffer=self.buffer, editable=False, monospace=True,
                             cursor_visible=False, wrap_mode=Gtk.WrapMode.NONE,
                             top_margin=8, bottom_margin=8, left_margin=10, right_margin=10,
                             css_classes=["diff"])
        rol = Gtk.ScrolledWindow(vexpand=True, css_classes=["card"])
        rol.set_child(texto)

        for w in (self.d_titulo, self.d_meta, self.d_chips, self.d_aviso, self.d_corpo,
                  botoes, self.d_exp, rol):
            box.append(w)
        return box

    def cores_diff(self):
        c = tema.scheme()
        tab = self.buffer.get_tag_table()
        tab.lookup("add").set_property("foreground", f"#{c['primary']}")
        tab.lookup("del").set_property("foreground", f"#{c['error']}")
        tab.lookup("hunk").set_property("foreground", f"#{c['tertiary']}")
        arq = tab.lookup("arquivo")
        arq.set_property("weight", Pango.Weight.BOLD)
        arq.set_property("foreground", f"#{c['onSurface']}")
        arq.set_property("paragraph-background", f"#{c['surfaceContainerHigh']}")
        tab.lookup("nota").set_property("foreground", f"#{c['onSurfaceVariant']}")

    # -- lista ---------------------------------------------------------------

    def carregar(self, commits, extra=None, deps=None):
        self.commits = commits
        if deps is not None:
            self.deps = deps
            self.btn_deps.set_label(f"Instalar dependências que faltam ({len(deps)})")
            self.btn_deps.set_tooltip_text(" ".join(deps))
            self.btn_deps.set_visible(bool(deps))
        if self.envio is not None and extra is not None:
            linhas = []
            for f, (n, sujos) in extra.items():
                if n or sujos:
                    linhas.append(f"• {FONTES[f]}: {n} commit(s) e {sujos} arquivo(s) mexido(s)")
            self.envio.set_label(
                "Esperando o <b>caelestia-enviar</b>:\n" + "\n".join(linhas) if linhas
                else "Tudo daqui já está no GitHub.")
            self.envio.set_use_markup(True)
        self.preencher()

    def visiveis(self):
        if self.filtro is None:
            return self.commits
        sel = self.filtro.get_selected()
        if sel == 0:
            return [c for c in self.commits if c.aplicavel]
        if sel == 1:
            return [c for c in self.commits if c.estado == "novo"]
        return self.commits

    def preencher(self):
        atual = self.atual.sha if self.atual else None
        self.lista.remove_all()
        vis = self.visiveis()
        alvo = None
        for c in vis:
            row = Adw.ActionRow(title=GLib.markup_escape_text(c.titulo),
                                subtitle=f"{GLib.markup_escape_text(c.autor)} · {quando(c.data)}",
                                title_lines=2)
            row.commit = c
            if self.fonte == "midnight":
                nome = TIPOS[c.tipo][0]
                row.add_suffix(chip(nome, *(["misto"] if c.tipo == "misto" else
                                            ["fraco"] if c.tipo in ("pacote", "nada") else [])))
            else:
                row.add_suffix(chip(FONTES[c.fonte], "fraco"))
            if c.estado == "aplicado":
                row.add_suffix(chip("Adicionado", "ok"))
            elif c.estado == "ignorado":
                row.add_css_class("ignorado")
            self.lista.append(row)
            if c.sha == atual:
                alvo = row
        novos = [c for c in self.commits if c.estado == "novo"]
        if self.fonte == "midnight":
            aplic = [c for c in self.commits if c.aplicavel]
            self.resumo.set_label(f"{len(novos)} commits novos no Midnight desde a sua base · "
                                  f"{len(aplic)} dá pra adicionar")
            so_shell = [c for c in aplic if c.tipo == "shell"]
            self.btn_todos.set_label(f"Adicionar todos os \"Shell\" ({len(so_shell)})")
            self.botoes()
        else:
            self.resumo.set_label(f"{len(novos)} atualização(ões) do Alucard que você ainda não tem"
                                  if novos else "Nenhuma atualização nova")
            self.btn_todos.set_label(f"Atualizar tudo ({len(novos)})" if novos else "Tudo em dia")
            self.botoes()
        if not vis:
            if self.fonte == "alucard":
                self.vazio.set_title("Você está em dia")
                self.vazio.set_description("Quando o Alucard mandar alguma mudança, ela aparece aqui.")
            else:
                self.vazio.set_title("Nada novo" if self.commits else "Nada aqui")
                self.vazio.set_description(
                    "Troque o filtro pra ver os outros." if self.commits else
                    "Quando aparecer commit novo, ele vem pra cá.")
            self.direita.set_visible_child_name("vazio")
            self.atual = None
            return
        self.lista.select_row(alvo or self.lista.get_row_at_index(0))

    def _selecionou(self, _lista, row):
        if row is None:
            return
        self.atual = row.commit
        self.mostrar(row.commit)

    # -- detalhe -------------------------------------------------------------

    def mostrar(self, c):
        self.direita.set_visible_child_name("commit")
        self.d_titulo.set_label(c.titulo)
        self.d_meta.set_label(f"{c.autor} · {quando(c.data)} · {FONTES[c.fonte]} {c.curto}")
        while (filho := self.d_chips.get_first_child()):
            self.d_chips.remove(filho)
        if c.fonte == "midnight":
            nome, desc = TIPOS[c.tipo]
            ch = chip(nome, *(["misto"] if c.tipo == "misto" else []))
            ch.set_tooltip_text(desc)
            self.d_chips.append(ch)
        if c.estado != "novo":
            self.d_chips.append(chip("Adicionado" if c.estado == "aplicado" else "Ignorado",
                                     "ok" if c.estado == "aplicado" else "fraco"))
        self.d_corpo.set_label(c.corpo)
        self.d_corpo.set_visible(bool(c.corpo))
        self._aviso(c)

        self.botoes()
        self.btn_add.set_label("Adicionar")
        self.btn_ign.set_visible(c.fonte == "midnight" and c.estado != "aplicado")
        self.btn_ign.set_label("Desfazer ignorar" if c.estado == "ignorado" else "Ignorar")

        linhas = []
        for a in c.arquivos:
            marca = {"shell": "", "pacote": "  (C++)", "nada": "  (repo)",
                     "modulo": "", "etc": "  (/etc)", "repo": "  (repo)"}.get(a.tipo, "")
            linhas.append(f"{a.status}  {a.caminho}{marca}")
        self.d_arquivos.set_label("\n".join(linhas))
        self.d_exp.set_label(f"Arquivos ({len(c.arquivos)})")
        self.buffer.set_text("")
        self.win.rodar(lambda: fontes.diff(c), lambda txt: self._diff(c, txt), silencioso=True)

    def botoes(self):
        livre = not self.win.ocupado
        self.btn_deps.set_sensitive(livre)
        c = self.atual
        if c:
            self.btn_add.set_sensitive(livre and (
                c.aplicavel if c.fonte == "midnight" else c.estado == "novo"))
            self.btn_ign.set_sensitive(livre)
        if self.fonte == "midnight":
            self.btn_todos.set_sensitive(livre and any(
                x.aplicavel and x.tipo == "shell" for x in self.commits))
        else:
            self.btn_todos.set_sensitive(livre and any(x.estado == "novo" for x in self.commits))

    def _aviso(self, c, erro=None):
        ruim = False
        if erro:
            txt, ruim = erro, True
        elif c.fonte != "midnight":
            txt = ("Já está no seu PC." if c.estado == "aplicado" else
                   "Mudança que o Alucard mandou pro GitHub. \"Adicionar\" traz esta e as "
                   f"anteriores do {FONTES[c.fonte]}.")
            if c.fonte == "alucard" and c.estado != "aplicado":
                txt += (" Os arquivos das mods que você instalou são copiados pra sua home "
                        "(os de módulos que você não instalou ficam de fora).")
        elif c.estado == "aplicado":
            txt = "Já está no seu shell."
        elif c.tipo == "misto":
            if c.pacote_ok:
                txt = ("Também mexe no plugin em C++, mas essa parte já está no pacote "
                       "instalado. Pode adicionar.")
            else:
                ruim = True
                txt = ("Também mexe no plugin em C++, que vem pelo pacote midnight-shell-git "
                       f"(o seu é o {fontes.pacote_midnight() or '?'}). A parte do shell pode "
                       "depender dele: adicionar sem atualizar o pacote pode quebrar o shell.")
        elif c.tipo == "pacote":
            txt = ("Nada pra adicionar no shell: a mudança é no plugin em C++ e chega quando "
                   "você atualizar o pacote midnight-shell-git.")
            if c.pacote_ok:
                txt += " Já está no pacote instalado."
        elif c.tipo == "nada":
            txt = "Só mexe em CI, nix ou documentação do repo. Não muda nada no seu PC."
        else:
            txt = "Só QML: entra direto no seu shell (as suas mudanças são mantidas)."
        self.d_aviso.set_label(txt)
        (self.d_aviso.add_css_class if ruim else self.d_aviso.remove_css_class)("ruim")

    def _diff(self, c, txt):
        if self.atual is not c:
            return
        buf = self.buffer
        buf.set_text("")
        fim = buf.get_end_iter()
        linhas = txt.splitlines()
        for linha in linhas[:DIFF_LINHAS]:
            if linha.startswith("diff --git"):
                tag = "arquivo"
            elif linha.startswith(("+++", "---", "index ", "new file", "deleted file",
                                   "Binary files", "similarity", "rename ")):
                tag = "nota"
            elif linha.startswith("@@"):
                tag = "hunk"
            elif linha.startswith("+"):
                tag = "add"
            elif linha.startswith("-"):
                tag = "del"
            else:
                tag = None
            if tag:
                buf.insert_with_tags_by_name(fim, linha + "\n", tag)
            else:
                buf.insert(fim, linha + "\n")
        if len(linhas) > DIFF_LINHAS:
            buf.insert_with_tags_by_name(fim, f"\n… mais {len(linhas) - DIFF_LINHAS} linhas "
                                         "(veja no GitHub)\n", "nota")

    # -- ações ---------------------------------------------------------------

    def _ignorar(self):
        c = self.atual
        fontes.ignorar(c, c.estado != "ignorado")
        self.preencher()
        if self.atual is c:
            self.mostrar(c)

    def adicionar(self, c):
        if c is None:
            return
        fn = fontes.aplicar_midnight if c.fonte == "midnight" else fontes.aplicar_alucard

        def feito(avisos):
            if c.fonte != "midnight":
                c.estado = "aplicado"
            msg = f"\"{c.titulo[:50]}\" adicionado"
            if avisos:
                msg += " · " + "; ".join(avisos)
            self.win.avisar(msg, reiniciar=True)
            self.win.recarregar(buscar=False)

        def falhou(e):
            arq = getattr(e, "arquivos", [])
            txt = f"Não deu pra adicionar: {e}"
            if arq:
                txt += ":\n" + "\n".join(f"• {a}" for a in arq)
                txt += "\nNada foi mudado. Dá pra trazer esse na mão ou ignorar."
            if self.atual is c:
                self._aviso(c, txt)
            self.win.avisar("Não deu pra adicionar (conflito)" if arq else str(e))

        self.win.rodar(lambda: fn(c), feito, falhou)

    def adicionar_todos(self):
        if self.fonte == "alucard":
            def tudo_alucard():
                avisos = fontes.atualizar_tudo(self.commits)
                # atualização que pede pacote novo já instala (o terminal pede a senha)
                deps = fontes.pacotes_modulos()
                if deps and fontes.instalar_pacotes(deps) != 0:
                    avisos.append("faltam pacotes: " + " ".join(deps))
                return avisos

            def feito_alucard(avisos):
                msg = "Tudo atualizado"
                if avisos:
                    msg += " · " + "; ".join(avisos)
                self.win.avisar(msg, reiniciar=True)
                self.win.recarregar(buscar=False)
            self.win.rodar(tudo_alucard, feito_alucard)
            return
        fila = sorted((c for c in self.commits if c.aplicavel and c.tipo == "shell"),
                      key=lambda c: c.data)

        def tudo():
            feitos = 0
            for c in fila:
                try:
                    fontes.aplicar_midnight(c)
                except fontes.ErroGit as e:
                    return feitos, c, e
                feitos += 1
            return feitos, None, None

        def feito(res):
            feitos, parou, erro = res
            msg = f"{feitos} commit(s) adicionado(s)"
            if parou:
                msg += f"; parou em \"{parou.titulo[:40]}\" ({erro})"
            self.win.avisar(msg, reiniciar=feitos > 0)
            self.win.recarregar(buscar=False)

        self.win.rodar(tudo, feito)


class PaginaProjetos(Gtk.ScrolledWindow):
    """Os outros projetos do Alucard: baixar, instalar e atualizar cada um."""

    def __init__(self, win):
        super().__init__(hscrollbar_policy=Gtk.PolicyType.NEVER, vexpand=True)
        self.win = win
        self.projetos = []
        self.botoes_acao = []
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12,
                      margin_top=18, margin_bottom=18, margin_start=18, margin_end=18)
        self.resumo = Gtk.Label(xalign=0, wrap=True, css_classes=["dim-label"])
        box.append(self.resumo)
        self.lista = Gtk.ListBox(css_classes=["boxed-list"], selection_mode=Gtk.SelectionMode.NONE)
        box.append(self.lista)
        clamp = Adw.Clamp(maximum_size=820)
        clamp.set_child(box)
        self.set_child(clamp)

    def carregar(self, projetos):
        self.projetos = projetos
        self.lista.remove_all()
        self.botoes_acao = []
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
        self.botoes()

    def _linha(self, p):
        row = Adw.ActionRow(title=GLib.markup_escape_text(p.nome),
                            subtitle=GLib.markup_escape_text(p.descricao or "Sem descrição"),
                            subtitle_lines=2)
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
            rotulo, dica = "Instalar", "Baixa em ~/Projetos, instala os pacotes e roda o instalador"
        elif p.atras:
            rotulo, dica = "Atualizar", "Traz o que é novo e roda o instalador de novo"
        else:
            rotulo, dica = "Reinstalar", "Roda o instalador de novo (pacotes que faltarem também)"
        if p.baixado and not p.instalador:
            if not p.atras:
                return row  # sem instalador e em dia: não tem o que fazer
            dica = "Sem instalador: só traz os arquivos novos (veja o README)"
        acao = Gtk.Button(label=rotulo, valign=Gtk.Align.CENTER, tooltip_text=dica,
                          css_classes=["suggested-action"] if rotulo != "Reinstalar" else [])
        acao.connect("clicked", lambda _b: self.instalar(p))
        row.add_suffix(acao)
        self.botoes_acao.append(acao)
        return row

    def botoes(self):
        for b in self.botoes_acao:
            b.set_sensitive(not self.win.ocupado)

    def instalar(self, p):
        def feito(st):
            if st is None and not p.instalador:
                msg = f"{p.nome} baixado em ~/Projetos (sem instalador, veja o README)"
            elif st is None:
                msg = f"{p.nome}: o terminal fechou antes de terminar"
            elif st == 0:
                msg = f"{p.nome} instalado"
            else:
                msg = f"{p.nome}: a instalação deu erro (código {st})"
            self.win.avisar(msg)
            self.win.recarregar_projetos(buscar=False)

        self.win.rodar(lambda: fontes.instalar_projeto(p), feito)


class Janela(Adw.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title="Caelestia Update",
                         default_width=1150, default_height=760,
                         icon_name="software-update-available")
        self.ocupado = 0
        self._tema_v = None
        self._providers = None
        self.aplicar_tema()

        self.toasts = Adw.ToastOverlay()
        self.stack = Adw.ViewStack()
        # A aba do Midnight é só pra quem mantém as mods; os amigos veem só as atualizações
        self.midnight = Pagina(self, "midnight") if fontes.DONO else None
        self.alucard = Pagina(self, "alucard")
        self.projetos = PaginaProjetos(self)
        self.paginas = [p for p in (self.midnight, self.alucard, self.projetos) if p]
        if self.midnight:
            self.stack.add_titled_with_icon(self.midnight, "midnight", "Midnight",
                                            "weather-clear-night-symbolic")
        self.stack.add_titled_with_icon(self.alucard, "alucard", "Alucard",
                                        "user-home-symbolic")
        self.stack.add_titled_with_icon(self.projetos, "projetos", "Projetos",
                                        "folder-symbolic")

        header = Adw.HeaderBar()
        header.set_title_widget(Adw.ViewSwitcher(stack=self.stack, policy=Adw.ViewSwitcherPolicy.WIDE))
        atualizar = Gtk.Button(icon_name="view-refresh-symbolic",
                               tooltip_text="Buscar commits novos")
        atualizar.connect("clicked", lambda _b: self.recarregar())
        header.pack_start(atualizar)
        self.spinner = Adw.Spinner(visible=False)
        header.pack_start(self.spinner)
        reiniciar = Gtk.Button(icon_name="system-reboot-symbolic",
                               tooltip_text="Reiniciar o shell (Caelestia)")
        reiniciar.connect("clicked", lambda _b: self.reiniciar())
        header.pack_end(reiniciar)

        view = Adw.ToolbarView()
        view.add_top_bar(header)
        view.set_content(self.stack)
        self.toasts.set_child(view)
        self.set_content(self.toasts)
        GLib.timeout_add_seconds(3, self._vigiar_tema)
        self.recarregar()

    # -- tema ----------------------------------------------------------------

    def aplicar_tema(self):
        self._tema_v = tema.version()
        self._providers = tema.apply(self._providers, CSS)

    def _vigiar_tema(self):
        if tema.version() != self._tema_v:
            self.aplicar_tema()
            for p in (self.midnight, self.alucard):
                if p:
                    p.cores_diff()
        return GLib.SOURCE_CONTINUE

    # -- trabalho em segundo plano --------------------------------------------

    def rodar(self, fn, feito, falhou=None, silencioso=False):
        if not silencioso:
            self._ocupar(1)

        def thread():
            try:
                res, err = fn(), None
            except Exception as e:  # noqa: BLE001
                res, err = None, e
            GLib.idle_add(fim, res, err)

        def fim(res, err):
            if not silencioso:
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
        for p in self.paginas:
            p.botoes()

    def avisar(self, texto, reiniciar=False):
        t = Adw.Toast(title=GLib.markup_escape_text(texto), timeout=6 if reiniciar else 4)
        if reiniciar:
            t.set_button_label("Reiniciar shell")
            t.connect("button-clicked", lambda _t: self.reiniciar())
        self.toasts.add_toast(t)

    def recarregar(self, buscar=True):
        def trabalho():
            erros = []
            if buscar:
                buscas = [("GitHub do Alucard", fontes.buscar_alucard)]
                if self.midnight:
                    buscas.insert(0, ("Midnight", fontes.buscar_midnight))
                for nome, fn in buscas:
                    try:
                        fn()
                    except fontes.ErroGit as e:
                        erros.append(f"{nome}: {e}")
            mid = fontes.listar_midnight() if self.midnight else None
            return mid, fontes.listar_alucard(), fontes.pendentes_envio(), fontes.pacotes_modulos(), erros

        def feito(res):
            mid, alu, envio, deps, erros = res
            if self.midnight:
                self.midnight.carregar(mid)
            self.alucard.carregar(alu, envio, deps)
            for e in erros:
                self.avisar(e)

        self.rodar(trabalho, feito)
        self.recarregar_projetos(buscar)

    def recarregar_projetos(self, buscar=True):
        self.rodar(lambda: fontes.listar_projetos(buscar), self.projetos.carregar,
                   lambda e: self.avisar(f"Projetos: {e}"))

    def instalar_deps(self):
        deps = self.alucard.deps

        def feito(st):
            self.avisar("Dependências instaladas" if st == 0 else
                        "As dependências não foram instaladas" if st is None else
                        f"Erro ao instalar as dependências (código {st})", reiniciar=st == 0)
            self.recarregar(buscar=False)

        self.rodar(lambda: fontes.instalar_pacotes(deps), feito)

    def reiniciar(self):
        self.avisar("Reiniciando o shell…")
        self.rodar(fontes.reiniciar_shell,
                   lambda ok: self.avisar("Shell reiniciado" if ok else
                                          "O shell não voltou: aperte Ctrl+Super+Alt+R"))


class App(Adw.Application):
    def __init__(self):
        super().__init__(application_id=APP_ID)

    def do_activate(self):
        win = self.get_active_window() or Janela(self)
        win.present()


def main(argv):
    time.tzset()
    return App().run(argv)
