from eclipse import tweaks
from eclipse.parser import parse_args
from eclipse.utils.io import log
from eclipse.utils.version import print_version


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
