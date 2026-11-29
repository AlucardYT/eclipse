import threading
import time
from datetime import datetime

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, Gio, GLib, GObject, Gtk  # noqa: E402

from . import plugins, system, theme  # noqa: E402
from .i18n import tr  # noqa: E402

APP_ID = "io.github.alucky.EclipseCentral"

CSS = """
.chip { padding: 2px 9px; border-radius: 99px; font-size: 0.85em; font-weight: 600;
        background: alpha(var(--accent-bg-color), 0.18); color: var(--accent-color); }
.chip.dim { background: alpha(var(--window-fg-color), 0.08); color: alpha(var(--window-fg-color), 0.7); }
.notice { padding: 10px 14px; border-radius: 12px; background: var(--card-bg-color); }
"""


def chip(text, *classes):
    return Gtk.Label(label=text, valign=Gtk.Align.CENTER, css_classes=["chip", *classes])


def esc(text):
    return GLib.markup_escape_text(text or "")


def scroll_page(*children, width=760):
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=18,
                  margin_top=24, margin_bottom=24, margin_start=18, margin_end=18)
    for c in children:
        box.append(c)
    clamp = Adw.Clamp(maximum_size=width, child=box)
    return Gtk.ScrolledWindow(hscrollbar_policy=Gtk.PolicyType.NEVER, vexpand=True, child=clamp)


class PluginPicker:
    def __init__(self, checked, on_change=None):
        self.plugins = plugins.all_plugins()
        self.rows = {}
        self.on_change = on_change
        self._syncing = False
        self.groups = []
        for kind, title, desc in (
                (plugins.SHELL, tr("Shell features"), tr("Parts of the shell you can turn on and off")),
                (plugins.SYSTEM, tr("System"), tr("Apps, services and settings that come with the shell"))):
            group = Adw.PreferencesGroup(title=title, description=desc)
            for p in self.plugins.values():
                if p.kind != kind:
                    continue
                if p.required:
                    row = Adw.ActionRow(title=esc(p.name), subtitle=esc(p.description), subtitle_lines=3)
                    row.add_suffix(chip(tr("Always"), "dim"))
                    group.add(row)
                    continue
                row = Adw.SwitchRow(title=esc(p.name), subtitle=esc(p.description), subtitle_lines=3,
                                    active=p.id in checked)
                row.connect("notify::active", self._changed, p)
                self.rows[p.id] = row
                group.add(row)
            self.groups.append(group)

    def checked(self):
        return [pid for pid, row in self.rows.items() if row.get_active()]

    def _changed(self, row, _pspec, p):
        if self._syncing:
            return
        self._syncing = True
        turned_off = [p]
        try:
            if row.get_active():
                for dep in plugins.resolve([p.id], self.plugins):
                    if dep.id in self.rows:
                        self.rows[dep.id].set_active(True)
            else:
                for other in self.plugins.values():
                    if other.id in self.rows and other.id != p.id and \
                            p.id in {d.id for d in plugins.resolve([other.id], self.plugins)}:
                        if self.rows[other.id].get_active():
                            self.rows[other.id].set_active(False)
                            turned_off.append(other)
        finally:
            self._syncing = False
        if not self.on_change:
            return
        if row.get_active():
            self.on_change(p, True)
        else:
            for q in turned_off:
                self.on_change(q, False)


class Wizard:
    def __init__(self, win):
        self.nav = Adw.NavigationView()
        self.win = win
        self.picker = PluginPicker({p.id for p in plugins.all_plugins().values() if p.default})
        self.dots_rows = {}
        self.push(self._welcome())

    def push(self, page):
        self.nav.push(page)

    def pop(self):
        self.nav.pop()

    def _button(self, label, fn, style="suggested-action"):
        b = Gtk.Button(label=label, halign=Gtk.Align.CENTER, css_classes=["pill", style])
        b.connect("clicked", lambda _b: fn())
        return b

    def _page(self, title, content):
        view = Adw.ToolbarView(content=content)
        view.add_top_bar(Adw.HeaderBar())
        return Adw.NavigationPage(title=title, child=view)

    def _welcome(self):
        status = Adw.StatusPage(icon_name="weather-clear-night-symbolic", title="Eclipse",
                                description=tr("A Hyprland shell with the plugins you pick.\n"
                                               "Based on Caelestia and MiDnight."))
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12, halign=Gtk.Align.CENTER)
        if plugins.migration_pending():
            box.append(Gtk.Label(label=tr("Found a Caelestia install: your settings come along\n"
                                          "(~/.config/caelestia → ~/.config/eclipse)."),
                                 justify=Gtk.Justification.CENTER, css_classes=["notice"]))
        box.append(self._button(tr("Get started"), lambda: self.push(self._plugins_page())))
        status.set_child(box)
        return self._page(tr("Welcome"), status)

    def _plugins_page(self):
        button = self._button(tr("Continue"), lambda: self.push(self._dots_page()))
        return self._page(tr("Plugins"), scroll_page(*self.picker.groups, button))

    def _dots_page(self):
        current = plugins.installed_dots()
        apply = Adw.SwitchRow(
            title=tr("Apply the system config"),
            subtitle=tr("Hyprland, fish, foot, GTK/Qt themes and apps (current files are backed up)"),
            active=current is None and not plugins.migration_pending())
        group = Adw.PreferencesGroup(
            title=tr("System config"),
            description=tr("Leave it off if your Hyprland is already set up or you're coming from Caelestia."))
        group.add(apply)
        components = Adw.ExpanderRow(title=tr("Components"), subtitle=tr("What gets applied"))
        checked = set(current or [])
        for c in plugins.dots_components():
            row = Adw.SwitchRow(title=c.id, subtitle=" ".join(c.packages[:6]) or None,
                                active=c.id in checked if current is not None else c.default)
            self.dots_rows[c.id] = row
            components.add_row(row)
        apply.bind_property("active", components, "sensitive", GObject.BindingFlags.SYNC_CREATE)
        group.add(components)
        self.apply_dots = apply
        button = self._button(tr("Review"), lambda: self._review())
        return self._page(tr("System"), scroll_page(group, button))

    def _review(self):
        dots = [c for c, row in self.dots_rows.items() if row.get_active()] \
            if self.apply_dots.get_active() else None
        ids = self.picker.checked()
        self.win.run(lambda: plugins.plan(ids, dots), lambda pl: self.push(self._review_page(pl)))

    def _review_page(self, pl):
        group = Adw.PreferencesGroup(title=tr("To do"), description=", ".join(p.name for p in pl.plugins))
        if pl.build_package:
            group.add(Adw.ActionRow(title=tr("Build and install the eclipse-git package"),
                                    subtitle=tr("Shell plugin and the eclipse CLI (takes a few minutes)")))
        if pl.migrate:
            group.add(Adw.ActionRow(title=tr("Bring over the Caelestia install"),
                                    subtitle=tr("Folders, Hyprland binds, saved passwords and the old package")))
        files = Adw.ExpanderRow(title=tr("{count} file(s) in your home folder", count=len(pl.files)),
                                subtitle=tr("Replaced files go to ~/.cache/eclipse/backup-…"))
        for rel, status in pl.files[:400]:
            files.add_row(Adw.ActionRow(title=esc("~/" + rel), subtitle=tr(status)))
        group.add(files)
        if pl.etc:
            etc = Adw.ExpanderRow(title=tr("{count} file(s) in /etc", count=len(pl.etc)),
                                  subtitle=tr("Asks for your password (sudo)"))
            for _p, rel in pl.etc:
                etc.add_row(Adw.ActionRow(title=esc("/etc/" + rel)))
            group.add(etc)
        if pl.packages:
            group.add(Adw.ActionRow(title=tr("Install {count} package(s)", count=len(pl.packages)),
                                    subtitle=esc(" ".join(pl.packages)), subtitle_lines=3))
        if pl.services:
            group.add(Adw.ActionRow(title=tr("Enable services"), subtitle=esc(" ".join(pl.services)),
                                    subtitle_lines=2))
        for p in pl.post:
            group.add(Adw.ActionRow(title=esc(tr("{name}: extra steps", name=p.name)), subtitle=esc(p.extra or None),
                                    subtitle_lines=3))
        if pl.dots is not None:
            group.add(Adw.ActionRow(title=tr("Apply the system config"),
                                    subtitle=esc(", ".join(pl.dots) or tr("no components"))))
        if pl.disabled:
            group.add(Adw.ActionRow(title=tr("Shell plugins turned off"), subtitle=esc(", ".join(pl.disabled))))
        hint = Gtk.Label(label=tr("The install opens a terminal; type your password there if asked."),
                         wrap=True, css_classes=["dim-label"])
        button = self._button(tr("Install"), lambda: self._install(pl))
        return self._page(tr("Review"), scroll_page(group, hint, button))

    def _install(self, pl):
        run = plugins.script(pl)
        self.win.run(lambda: system.in_terminal(tr("Installing Eclipse"), run),
                     lambda status: self.push(self._done_page(status)))

    def _done_page(self, status):
        ok = status == 0
        if ok:
            desc = tr("Eclipse is installed. Restart the shell to use it.")
        elif status is None:
            desc = tr("The terminal was closed before the end.")
        else:
            desc = tr("Failed (exit code {code}). You can try again: finished steps aren't redone.", code=status)
        page = Adw.StatusPage(
            icon_name="emblem-ok-symbolic" if ok else "dialog-warning-symbolic",
            title=tr("All set!") if ok else tr("The install didn't finish"),
            description=desc)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12, halign=Gtk.Align.CENTER)
        if ok:
            box.append(self._button(tr("Start the shell"), self.win.restart))
            box.append(self._button(tr("Open Eclipse Central"), self.win.show_central, "flat"))
        else:
            box.append(self._button(tr("Back to review"), lambda: self.pop()))
        page.set_child(box)
        return self._page(tr("Done"), page)


class PluginsPage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.reload()

    def reload(self):
        while (child := self.get_first_child()):
            self.remove(child)
        installed = plugins.installed() or set()
        off = plugins.disabled()
        checked = {pid for pid in installed
                   if not (set(plugins.all_plugins()[pid].shell) & off)} if installed else set()
        self.picker = PluginPicker(checked, self._changed)
        hint = Gtk.Label(label=tr("Shell plugins apply right away (some after a shell restart). "
                                  "System plugins open a terminal to install."),
                         wrap=True, xalign=0, css_classes=["dim-label"])
        self.append(scroll_page(hint, *self.picker.groups))

    def _changed(self, p, enabled):
        if p.kind == plugins.SHELL and enabled and p.id in (plugins.installed() or set()):
            plugins.set_shell_enabled(p, True)
            self.win.toast(tr("{name} on", name=p.name), restart=p.id in ("emojikb", "cheatsheet"))
            return
        if not enabled:
            try:
                plugins.uninstall(p)
            except plugins.PluginError as e:
                self.win.toast(str(e))
            else:
                self.win.toast(tr("{name} off", name=p.name))
            return
        ids = sorted((plugins.installed() or set()) | {p.id})

        def done(status):
            self.win.toast(tr("{name} installed", name=p.name) if status == 0 else
                           tr("{name}: the install didn't finish", name=p.name), restart=status == 0)
            self.reload()

        self.win.run(lambda: system.in_terminal(tr("Installing {name}", name=p.name),
                                                plugins.script(plugins.plan(ids))), done)


class UpdatesPage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.commits = []
        self.summary = Gtk.Label(xalign=0, wrap=True, css_classes=["dim-label"])
        self.list = Gtk.ListBox(css_classes=["boxed-list"], selection_mode=Gtk.SelectionMode.NONE)
        self.button = Gtk.Button(label=tr("Update Eclipse"), halign=Gtk.Align.CENTER,
                                 css_classes=["pill", "suggested-action"], visible=False)
        self.button.connect("clicked", lambda _b: self.update())
        self.append(scroll_page(self.summary, self.list, self.button))

    def load(self, commits):
        self.commits = commits
        self.list.remove_all()
        if not system.has_remote():
            self.summary.set_label(tr("This Eclipse repo has no GitHub remote: nothing to fetch."))
        elif not commits:
            self.summary.set_label(tr("Eclipse is up to date."))
        else:
            extra = (" " + tr("Includes C++ plugin or CLI changes: the eclipse-git package will be "
                              "rebuilt (opens a terminal).")) if system.needs_rebuild(commits) else ""
            self.summary.set_label(tr("{count} update(s) on GitHub.", count=len(commits)) + extra)
        for c in commits:
            when = datetime.fromtimestamp(c.date).strftime("%d/%m/%Y %H:%M")
            row = Adw.ActionRow(title=esc(c.title), subtitle=esc(
                f"{c.author} · {when} · " + tr("{count} file(s)", count=len(c.files))))
            self.list.append(row)
        self.list.set_visible(bool(commits))
        self.button.set_visible(bool(commits))

    def update(self):
        rebuild = system.needs_rebuild(self.commits)

        def work():
            system.pull_eclipse()
            status = system.in_terminal(tr("Rebuilding Eclipse"), system.package_script()) if rebuild else 0
            installed = plugins.installed()
            if installed:
                plugins.copy(sorted(installed), log=lambda _m: None)
            return status

        def done(status):
            self.win.toast(tr("Eclipse updated") if status == 0 else
                           tr("Files updated, but the eclipse-git package wasn't rebuilt"), restart=True)
            self.win.reload()

        self.win.run(work, done)


class ProjectsPage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.summary = Gtk.Label(xalign=0, wrap=True, css_classes=["dim-label"])
        self.list = Gtk.ListBox(css_classes=["boxed-list"], selection_mode=Gtk.SelectionMode.NONE)
        self.append(scroll_page(self.summary, self.list, width=820))

    def load(self, projects):
        self.list.remove_all()
        behind = [p for p in projects if p.behind]
        missing = [p for p in projects if not p.cloned]
        parts = [tr("{count} project(s)", count=len(projects))]
        if behind:
            parts.append(tr("{count} with updates", count=len(behind)))
        if missing:
            parts.append(tr("{count} not installed yet", count=len(missing)))
        self.summary.set_label(" · ".join(parts) + ". " + tr("They live in ~/Projetos."))
        for p in projects:
            self.list.append(self._row(p))

    def _row(self, p):
        row = Adw.ActionRow(title=esc(p.name), subtitle=esc(p.description or tr("No description")),
                            subtitle_lines=2)
        if p.behind:
            row.add_suffix(chip(tr("{count} new", count=p.behind)))
        elif p.cloned:
            row.add_suffix(chip(tr("Up to date"), "dim"))
        if p.cloned:
            folder = Gtk.Button(icon_name="folder-open-symbolic", valign=Gtk.Align.CENTER,
                                tooltip_text=tr("Open folder"), css_classes=["flat"])
            folder.connect("clicked", lambda _b: Gtk.FileLauncher(
                file=Gio.File.new_for_path(p.path)).launch(self.win, None, None))
            row.add_suffix(folder)
        web = Gtk.Button(icon_name="web-browser-symbolic", valign=Gtk.Align.CENTER,
                         tooltip_text=tr("View on GitHub"), css_classes=["flat"])
        web.connect("clicked", lambda _b: Gtk.UriLauncher(uri=p.url).launch(self.win, None, None))
        row.add_suffix(web)
        if p.cloned and not p.installer and not p.behind:
            return row
        if not p.cloned:
            label, style = tr("Install"), ["suggested-action"]
        elif p.behind:
            label, style = tr("Update"), ["suggested-action"]
        else:
            label, style = tr("Reinstall"), []
        action = Gtk.Button(label=label, valign=Gtk.Align.CENTER, css_classes=style)
        action.connect("clicked", lambda _b: self.install(p))
        row.add_suffix(action)
        return row

    def install(self, p):
        def done(status):
            if status == 0:
                msg = tr("{name} installed", name=p.name)
            elif status is None and not p.installer:
                msg = tr("{name} downloaded to ~/Projetos", name=p.name)
            else:
                msg = tr("{name}: the install didn't finish", name=p.name)
            self.win.toast(msg)
            self.win.reload_projects(fetch=False)

        self.win.run(lambda: system.install_project(p), done)


class Central(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.stack = Adw.ViewStack()
        self.plugins = PluginsPage(win)
        self.updates = UpdatesPage(win)
        self.projects = ProjectsPage(win)
        self.stack.add_titled_with_icon(self.plugins, "plugins", tr("Plugins"), "application-x-addon-symbolic")
        self.stack.add_titled_with_icon(self.updates, "updates", tr("Updates"),
                                        "software-update-available-symbolic")
        self.stack.add_titled_with_icon(self.projects, "projects", tr("Projects"), "folder-symbolic")
        header = Adw.HeaderBar(title_widget=Adw.ViewSwitcher(stack=self.stack,
                                                             policy=Adw.ViewSwitcherPolicy.WIDE))
        refresh = Gtk.Button(icon_name="view-refresh-symbolic", tooltip_text=tr("Check for updates"))
        refresh.connect("clicked", lambda _b: win.reload())
        header.pack_start(refresh)
        header.pack_start(win.spinner)
        restart = Gtk.Button(icon_name="system-reboot-symbolic", tooltip_text=tr("Restart shell"))
        restart.connect("clicked", lambda _b: win.restart())
        header.pack_end(restart)
        view = Adw.ToolbarView(content=self.stack, vexpand=True)
        view.add_top_bar(header)
        self.append(view)


class Window(Adw.ApplicationWindow):
    def __init__(self, app, wizard=False):
        super().__init__(application=app, title="Eclipse", default_width=980, default_height=760,
                         icon_name="weather-clear-night-symbolic")
        self.busy = 0
        self._theme_version = None
        self._providers = None
        self.apply_theme()
        self.spinner = Adw.Spinner(visible=False)
        self.toasts = Adw.ToastOverlay()
        self.set_content(self.toasts)
        self.central = None
        if wizard or plugins.installed() is None:
            self.wizard = Wizard(self)
            self.toasts.set_child(self.wizard.nav)
        else:
            self.show_central()
        GLib.timeout_add_seconds(3, self._watch_theme)

    def show_central(self):
        self.central = Central(self)
        self.toasts.set_child(self.central)
        self.reload()

    def apply_theme(self):
        self._theme_version = theme.version()
        self._providers = theme.apply(self._providers, CSS)

    def _watch_theme(self):
        if theme.version() != self._theme_version:
            self.apply_theme()
        return GLib.SOURCE_CONTINUE

    def run(self, fn, done, failed=None):
        self._set_busy(1)

        def thread():
            try:
                res, err = fn(), None
            except Exception as e:  # noqa: BLE001
                res, err = None, e
            GLib.idle_add(finish, res, err)

        def finish(res, err):
            self._set_busy(-1)
            if err is None:
                done(res)
            elif failed:
                failed(err)
            else:
                self.toast(tr("Error: {error}", error=err))
            return GLib.SOURCE_REMOVE

        threading.Thread(target=thread, daemon=True).start()

    def _set_busy(self, d):
        self.busy = max(0, self.busy + d)
        self.spinner.set_visible(self.busy > 0)
        self.set_sensitive(self.busy == 0)

    def toast(self, text, restart=False):
        t = Adw.Toast(title=esc(text), timeout=6 if restart else 4)
        if restart:
            t.set_button_label(tr("Restart shell"))
            t.connect("button-clicked", lambda _t: self.restart())
        self.toasts.add_toast(t)

    def reload(self):
        if not self.central:
            return

        def work():
            if system.has_remote():
                system.fetch_eclipse()
            return system.new_commits()

        self.run(work, self.central.updates.load,
                 lambda e: self.toast(tr("Updates: {error}", error=e)))
        self.reload_projects()

    def reload_projects(self, fetch=True):
        self.run(lambda: system.list_projects(fetch), self.central.projects.load,
                 lambda e: self.toast(tr("Projects: {error}", error=e)))

    def restart(self):
        self.toast(tr("Restarting the shell…"))
        self.run(system.restart_shell,
                 lambda ok: self.toast(tr("Shell restarted") if ok else
                                       tr("The shell didn't come back: press Ctrl+Super+Alt+R")))


class App(Adw.Application):
    def __init__(self, test=False, wizard=False):
        flags = Gio.ApplicationFlags.NON_UNIQUE if test else Gio.ApplicationFlags.DEFAULT_FLAGS
        super().__init__(application_id=APP_ID + (".Test" if test else ""), flags=flags)
        self.wizard = wizard

    def do_activate(self):
        win = self.get_active_window() or Window(self, self.wizard)
        win.present()


TEST_FLAGS = ("--test", "--teste")
WIZARD_FLAGS = ("--wizard", "--assistente")


def main(argv):
    time.tzset()
    test = any(a in TEST_FLAGS for a in argv)
    wizard = any(a in WIZARD_FLAGS for a in argv)
    argv = [a for a in argv if a not in TEST_FLAGS + WIZARD_FLAGS]
    return App(test, wizard).run(argv)
