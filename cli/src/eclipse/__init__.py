from eclipse import tweaks

# Os ajustes (tema, gravação, lançamento do shell) entram quando o módulo é importado;
# o parser importa os subcomandos logo abaixo, então o finder tem que estar instalado
# antes disso. Instalado só no main() (como era), shell/theme/record já tinham sido
# importados e ficavam sem ajuste: qs com THP e Qt em "Sans Serif 12" desde o corte.
tweaks.install()

from eclipse.parser import parse_args  # noqa: E402
from eclipse.utils.io import log  # noqa: E402
from eclipse.utils.version import print_version  # noqa: E402


def main() -> None:
    tweaks.install()
    try:
        parser, args = parse_args()
        if args.version:
            print_version()
        elif "cls" in args:
            args.cls(args).run()
        else:
            parser.print_help()
    except KeyboardInterrupt:
        log("Exiting...")
