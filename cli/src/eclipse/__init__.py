from eclipse import tweaks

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
