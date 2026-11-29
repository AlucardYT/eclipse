#!/usr/bin/env python3
import os
import re
import shutil
import sys
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii"
SHELL = Path(__file__).resolve().parent.parent.parent / "shell"
DEST_TYPES = SHELL / "modules/widgets/types"
DEST_II = SHELL / "modules/widgets/ii"

COMMON = ["StyledText", "MaterialSymbol", "MaterialShape", "StyledDropShadow", "StyledRectangularShadow",
          "RippleButton", "FadeLoader", "StyledToolTip", "TouchpadScrollHandler", "CustomIcon",
          "MaterialShapeWrappedMaterialSymbol", "StyledProgressBar", "StyledSlider", "ResizeGrip", "SineCookie",
          "MaterialCookie", "StyledImage", "RadialWaveVisualizer"]
FUNCTIONS = ["ColorUtils", "StringUtils", "DateUtils", "ObjectUtils", "FileUtils"]
MANUAL = {f"{n}.qml" for n in (
    "AbstractBackgroundWidget", "Ai", "Appearance", "Audio", "BarInteraction", "BarPlacement", "Battery",
    "BirthdaysService", "BluetoothDeviceImages", "BluetoothStatus", "BrowserSites", "CalendarService", "Config",
    "DateTime", "Directories", "EclipseFonts", "GlobalStates", "Holidays", "HyprlandData", "KdeConnectService",
    "LyricsService", "MprisController", "Network", "Persistent", "PhoneContactsService", "PhoneScrcpyService",
    "ResourceUsage", "SearchPanelRegistry", "SongRec", "SoundService", "StyledTextContextMenuLoader", "SystemInfo",
    "Todo", "Translation", "Weather",
)}

RE_IMPORT_II = re.compile(r"^import qs(\.modules\.common(\.[\w.]+)?|\.modules\.ii\.background\.widgets|\.modules\.ii\.[\w.]+)?\s*$", re.M)
RE_SUBDIR = re.compile(r"^import qs\.modules\.ii\.background\.widgets\.([\w.]+)\s*$", re.M)
EXTRAS = [
    "modules/common/models/AdaptedMaterialScheme.qml",
    "modules/common/media/AndroidMediaArtwork.qml",
    "modules/ii/clock/components/ClockProgressRing.qml",
    "modules/ii/dock/utilities/SiteIcon.qml",
    "modules/ii/dock/utilities/FileThumb.qml",
    "modules/ii/dock/utilities/UtilityFiles.js",
    "modules/ii/dock/utilities/UnitConverter.js",
    "modules/ii/background/overview/ProgressiveBlur.qml",
    "modules/ii/background/overview/EdgeFadeMask.qml",
    "modules/ii/sidebarPolicies/translator/TranslatorSession.qml",
    "modules/common/widgets/StyledBlurEffect.qml",
    "modules/common/widgets/StyledTextArea.qml",
    "modules/ii/dock/utilities/TileSymbol.qml",
    "modules/ii/dock/utilities/TileText.qml",
    "modules/ii/dock/utilities/FileDragArea.qml",
    "modules/common/media/AndroidMediaBackdrop.qml",
    "modules/common/widgets/StyledTextInput.qml",
    "modules/common/widgets/StyledTextContextMenuLoader.qml",
]
RE_OUTER_JS = re.compile(r"""^import "((?:\.\./)+)(?:[\w]+/)*(\w+\.js)" as (\w+)\s*$""", re.M)


def rewrite(text: str, dest: Path = None) -> str:
    text = RE_SUBDIR.sub(lambda m: f"import qs.modules.widgets.types.{m.group(1)}", text)
    if dest is not None:
        rel = os.path.relpath(DEST_II, dest.parent)
        text = RE_OUTER_JS.sub(lambda m: f'import "{rel}/{m.group(2)}" as {m.group(3)}', text)
    text = RE_IMPORT_II.sub("", text)
    lines = text.split("\n")
    last = max((i for i, l in enumerate(lines) if l.startswith("import ")), default=-1)
    lines.insert(last + 1, "import qs.modules.widgets.ii")
    text = "\n".join(lines)
    return re.sub(r"\n{3,}", "\n\n", text)


def relative_assets(text: str, dest: Path) -> str:
    rel = os.path.relpath(DEST_II / "assets", dest.parent)
    text = text.replace('Qt.resolvedUrl(Quickshell.shellPath("assets/icons"))', f'Qt.resolvedUrl("{rel}/icons")')
    return re.sub(r"""(["'])(?:\.\./)+assets/""", lambda m: f"{m.group(1)}{rel}/", text)


def copy(src: Path, dest: Path):
    dest.parent.mkdir(parents=True, exist_ok=True)
    if src.suffix == ".qml":
        dest.write_text(relative_assets(rewrite(src.read_text(), dest), dest))
    else:
        shutil.copy2(src, dest)


def main():
    DEST_II.mkdir(parents=True, exist_ok=True)
    base_w = II / "modules/common/widgets"
    n = 0
    seen, queue = set(), list(COMMON)
    while queue:
        t = queue.pop()
        if t in seen or not (base_w / f"{t}.qml").exists():
            continue
        seen.add(t)
        src = (base_w / f"{t}.qml").read_text()
        for u in re.findall(r"\b([A-Z]\w+)\s*\{", src):
            if (base_w / f"{u}.qml").exists():
                queue.append(u)
    for t in sorted(seen):
        if f"{t}.qml" not in MANUAL:
            copy(base_w / f"{t}.qml", DEST_II / f"{t}.qml")
            n += 1
    for f in FUNCTIONS:
        if f"{f}.qml" not in MANUAL:
            copy(II / f"modules/common/functions/{f}.qml", DEST_II / f"{f}.qml")
            n += 1
    for rel in EXTRAS:
        name = Path(rel).name
        if name not in MANUAL:
            copy(II / rel, DEST_II / name)
            n += 1
    for rel in ("services/WidgetColorScheme.qml", "modules/common/WeatherIcons.qml", "services/TimerService.qml",
                "services/CoverArt.qml", "services/WaterReminderService.qml", "modules/ii/clock/components/ClockStyle.qml"):
        name = Path(rel).name
        if name not in MANUAL:
            copy(II / rel, DEST_II / name)
            n += 1
    for js in base_w.glob("*.js"):
        shutil.copy2(js, DEST_II / js.name)
    if (DEST_II / "shapes").exists():
        shutil.rmtree(DEST_II / "shapes")
    shutil.copytree(base_w / "shapes", DEST_II / "shapes", ignore=shutil.ignore_patterns(".git*"))
    for js in (II / "modules/common/functions").glob("*.js"):
        shutil.copy2(js, DEST_II / js.name)
    for sub in ("fonts", "icons", "images"):
        target = DEST_II / "assets" / sub
        if target.exists():
            shutil.rmtree(target)
        shutil.copytree(II / "assets" / sub, target)
    print(f"layer: {n} files from ii ({len(MANUAL)} hand-kept)")

    src = II / "modules/ii/background/widgets"
    total = 0
    for cat in sorted(p for p in src.iterdir() if p.is_dir()):
        if (DEST_TYPES / cat.name).exists():
            shutil.rmtree(DEST_TYPES / cat.name)
        for f in cat.rglob("*"):
            if f.stem in ("NotesWidget", "NotesWidget2x1", "EasyEffectsPresetWidget"):
                continue
            if f.is_file() and f.name != "qmldir":
                copy(f, DEST_TYPES / cat.name / f.relative_to(cat))
                total += f.suffix == ".qml"
    for name in ("WidgetButton.qml", "WidgetTextEntry.qml", "ExpressiveCardWidget.qml", "Supersampled.qml", "MissingWidgetPlaceholder.qml", "WidgetDragMath.js"):
        if (src / name).exists() and name not in MANUAL:
            copy(src / name, DEST_II / name)
    print(f"types: {total} QML files in {DEST_TYPES}")
    patch()


PATCHES = [
    ("media/MediaPlayerSource.qml",
     "readonly property color colTonal: root.useAlbumColors ? root.albumScheme.colSecondaryContainer : WidgetColorScheme.pillFillColor",
     "readonly property color colTonal: root.useAlbumColors ? ColorUtils.mix(root.albumScheme.colPrimary, root.colCard, 0.22) : WidgetColorScheme.pillFillColor"),
    ("media/MediaPlayerSource.qml",
     "readonly property color colOnTonal: root.useAlbumColors ? root.albumScheme.colOnSecondaryContainer : WidgetColorScheme.textColorOnPillFill",
     "readonly property color colOnTonal: root.useAlbumColors ? root.albumScheme.colPrimary : WidgetColorScheme.textColorOnPillFill"),
]
for _w in ("DeckMediaWidget", "PosterMediaWidget", "CoverMediaWidget"):
    PATCHES += [
        (f"media/{_w}.qml", "enabled: media.player?.canGoPrevious ?? false", "enabled: media.hasPlayer"),
        (f"media/{_w}.qml", "enabled: media.player?.canGoNext ?? false", "enabled: media.hasPlayer"),
    ]


def patch():
    for rel, before, after in PATCHES:
        f = DEST_TYPES / rel
        t = f.read_text()
        if before in t:
            f.write_text(t.replace(before, after))
        elif after not in t:
            print(f"warning: patch not applied to {rel}")


if __name__ == "__main__":
    main()
