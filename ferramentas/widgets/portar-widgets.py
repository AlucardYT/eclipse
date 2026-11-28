#!/usr/bin/env python3
"""Porta os widgets de área de trabalho do ii para o Eclipse 2.0.

Copia modules/ii/background/widgets/<categoria>/ → shell/modules/widgets/tipos/<categoria>/
e os componentes comuns que eles usam → shell/modules/widgets/ii/ (camada de compatibilidade),
trocando os imports do ii por `import qs.modules.widgets.ii` (sempre o último import, para
que as versões da camada ganhem dos serviços do Eclipse com o mesmo nome).
Rodar de novo sobrescreve as cópias (não mexa nelas à mão; ajuste a camada ou este script).
"""
import os
import re
import shutil
import sys
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii"
SHELL = Path(__file__).resolve().parent.parent.parent / "shell"
DEST_TIPOS = SHELL / "modules/widgets/tipos"
DEST_II = SHELL / "modules/widgets/ii"

COMUNS = ["StyledText", "MaterialSymbol", "MaterialShape", "StyledDropShadow", "StyledRectangularShadow",
          "RippleButton", "FadeLoader", "StyledToolTip", "TouchpadScrollHandler", "CustomIcon",
          "MaterialShapeWrappedMaterialSymbol", "StyledProgressBar", "StyledSlider", "ResizeGrip", "SineCookie",
          "MaterialCookie", "StyledImage", "RadialWaveVisualizer"]
FUNCOES = ["ColorUtils", "StringUtils", "DateUtils", "ObjectUtils", "FileUtils"]
# arquivos da camada escritos à mão: nunca sobrescrever
MANUAIS = set()

RE_IMPORT_II = re.compile(r"^import qs(\.modules\.common(\.[\w.]+)?|\.modules\.ii\.background\.widgets|\.modules\.ii\.[\w.]+)?\s*$", re.M)
RE_SUBPASTA = re.compile(r"^import qs\.modules\.ii\.background\.widgets\.([\w.]+)\s*$", re.M)
# componentes avulsos de outras partes do ii que alguns widgets usam: vão para a camada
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
RE_JS_FORA = re.compile(r"""^import "((?:\.\./)+)(?:[\w]+/)*(\w+\.js)" as (\w+)\s*$""", re.M)


def reescrever(texto: str, destino: Path = None) -> str:
    # subpastas dos próprios widgets: apontam para o lugar novo
    texto = RE_SUBPASTA.sub(lambda m: f"import qs.modules.widgets.tipos.{m.group(1)}", texto)
    # .js de fora da pasta dos widgets: a cópia fica na camada
    if destino is not None:
        rel = os.path.relpath(DEST_II, destino.parent)
        texto = RE_JS_FORA.sub(lambda m: f'import "{rel}/{m.group(2)}" as {m.group(3)}', texto)
    texto = RE_IMPORT_II.sub("", texto)
    linhas = texto.split("\n")
    ultimo = max((i for i, l in enumerate(linhas) if l.startswith("import ")), default=-1)
    linhas.insert(ultimo + 1, "import qs.modules.widgets.ii")
    texto = "\n".join(linhas)
    texto = re.sub(r"\n{3,}", "\n\n", texto)
    return texto


def assets_relativos(texto: str, destino: Path) -> str:
    """"../../assets/x" do ii → caminho relativo até shell/modules/widgets/ii/assets/x"""
    rel = os.path.relpath(DEST_II / "assets", destino.parent)
    # pasta de ícones do ii (no Eclipse, shell/assets/icons não tem os dele)
    texto = texto.replace('Qt.resolvedUrl(Quickshell.shellPath("assets/icons"))', f'Qt.resolvedUrl("{rel}/icons")')
    return re.sub(r"""(["'])(?:\.\./)+assets/""", lambda m: f"{m.group(1)}{rel}/", texto)


def copiar(origem: Path, destino: Path):
    destino.parent.mkdir(parents=True, exist_ok=True)
    if origem.suffix == ".qml":
        destino.write_text(assets_relativos(reescrever(origem.read_text(), destino), destino))
    else:
        shutil.copy2(origem, destino)


def main():
    global MANUAIS
    DEST_II.mkdir(parents=True, exist_ok=True)
    MANUAIS = {p.name for p in DEST_II.glob("*.qml") if "// camada Eclipse" in p.read_text()[:400]}
    base_w = II / "modules/common/widgets"
    n = 0
    vistos, fila = set(), list(COMUNS)
    while fila:
        t = fila.pop()
        if t in vistos or not (base_w / f"{t}.qml").exists():
            continue
        vistos.add(t)
        src = (base_w / f"{t}.qml").read_text()
        for u in re.findall(r"\b([A-Z]\w+)\s*\{", src):
            if (base_w / f"{u}.qml").exists():
                fila.append(u)
    for t in sorted(vistos):
        if f"{t}.qml" not in MANUAIS:
            copiar(base_w / f"{t}.qml", DEST_II / f"{t}.qml")
            n += 1
    for f in FUNCOES:
        if f"{f}.qml" not in MANUAIS:
            copiar(II / f"modules/common/functions/{f}.qml", DEST_II / f"{f}.qml")
            n += 1
    for rel in EXTRAS:
        nome = Path(rel).name
        if nome not in MANUAIS:
            copiar(II / rel, DEST_II / nome)
            n += 1
    # singletons do ii que vêm inteiros (só os imports trocados)
    for rel in ("services/WidgetColorScheme.qml", "modules/common/WeatherIcons.qml", "services/TimerService.qml",
                "services/CoverArt.qml", "services/WaterReminderService.qml", "modules/ii/clock/components/ClockStyle.qml"):
        nome = Path(rel).name
        if nome not in MANUAIS:
            copiar(II / rel, DEST_II / nome)
            n += 1
    for js in base_w.glob("*.js"):
        shutil.copy2(js, DEST_II / js.name)
    if (DEST_II / "shapes").exists():
        shutil.rmtree(DEST_II / "shapes")
    shutil.copytree(base_w / "shapes", DEST_II / "shapes", ignore=shutil.ignore_patterns(".git*"))
    for js in (II / "modules/common/functions").glob("*.js"):
        shutil.copy2(js, DEST_II / js.name)
    for pasta in ("fonts", "icons", "images"):
        alvo = DEST_II / "assets" / pasta
        if alvo.exists():
            shutil.rmtree(alvo)
        shutil.copytree(II / "assets" / pasta, alvo)
    print(f"camada: {n} arquivos do ii (manuais preservados: {sorted(MANUAIS)})")

    origem = II / "modules/ii/background/widgets"
    if DEST_TIPOS.exists():
        shutil.rmtree(DEST_TIPOS)
    total = 0
    for cat in sorted(p for p in origem.iterdir() if p.is_dir()):
        for f in cat.rglob("*"):
            # dependem de partes grandes do ii que não vieram (overlay de notas, editor do EasyEffectsPreset)
            if f.stem in ("NotesWidget", "NotesWidget2x1", "EasyEffectsPresetWidget"):
                continue
            if f.is_file() and f.name != "qmldir":
                copiar(f, DEST_TIPOS / cat.name / f.relative_to(cat))
                total += f.suffix == ".qml"
    # utilitários do próprio diretório de widgets que os tipos usam
    for nome in ("WidgetButton.qml", "WidgetTextEntry.qml", "ExpressiveCardWidget.qml", "Supersampled.qml", "MissingWidgetPlaceholder.qml", "WidgetDragMath.js"):
        if (origem / nome).exists() and nome not in MANUAIS:
            copiar(origem / nome, DEST_II / nome)
    print(f"tipos: {total} arquivos QML em {DEST_TIPOS}")
    ajustes()


# correções pequenas nos arquivos portados (refeitas a cada port)
AJUSTES = [
    # botões anterior/próximo dos widgets de mídia: o ícone (onSecondaryContainer misturado
    # com a cor da capa) sumia no fundo; usa a cor do título, que sempre tem contraste
    # botões tonais (anterior/próximo): fundo com um toque da cor da capa e o ícone na cor
    # de destaque da capa (antes, container secundário escuro com ícone quase da mesma cor)
    ("media/MediaPlayerSource.qml",
     "readonly property color colTonal: root.useAlbumColors ? root.albumScheme.colSecondaryContainer : WidgetColorScheme.pillFillColor",
     "readonly property color colTonal: root.useAlbumColors ? ColorUtils.mix(root.albumScheme.colPrimary, root.colCard, 0.22) : WidgetColorScheme.pillFillColor"),
    ("media/MediaPlayerSource.qml",
     "readonly property color colOnTonal: root.useAlbumColors ? root.albumScheme.colOnSecondaryContainer : WidgetColorScheme.textColorOnPillFill",
     "readonly property color colOnTonal: root.useAlbumColors ? root.albumScheme.colPrimary : WidgetColorScheme.textColorOnPillFill"),
]
# anterior/próximo apagados (40 %) quando o player não diz que pode: ficavam quase invisíveis;
# o botão fica sempre aceso (sem efeito se o player não suportar)
for _w in ("DeckMediaWidget", "PosterMediaWidget", "CoverMediaWidget"):
    AJUSTES += [
        (f"media/{_w}.qml", "enabled: media.player?.canGoPrevious ?? false", "enabled: media.hasPlayer"),
        (f"media/{_w}.qml", "enabled: media.player?.canGoNext ?? false", "enabled: media.hasPlayer"),
    ]


def ajustes():
    for rel, antes, depois in AJUSTES:
        f = DEST_TIPOS / rel
        t = f.read_text()
        if antes in t:
            f.write_text(t.replace(antes, depois))
            continue
        elif depois not in t:
            print(f"AVISO: ajuste não aplicado em {rel}")


if __name__ == "__main__":
    main()
