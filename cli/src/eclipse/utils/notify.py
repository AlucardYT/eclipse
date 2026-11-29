import subprocess


ACTION_TIMEOUT = 30 * 60


def notify(*args: str, timeout: float | None = None) -> str:
    """Mostra uma notificação. Com ações, devolve a escolhida ou "" se ninguém clicar em `timeout` s."""
    try:
        return subprocess.run(
            ["notify-send", "-a", "eclipse-cli", *args], stdout=subprocess.PIPE, text=True, check=True, timeout=timeout
        ).stdout.strip()
    except subprocess.TimeoutExpired:
        return ""


def close_notification(id: str) -> None:
    subprocess.run(
        [
            "gdbus",
            "call",
            "--session",
            "--dest=org.freedesktop.Notifications",
            "--object-path=/org/freedesktop/Notifications",
            "--method=org.freedesktop.Notifications.CloseNotification",
            id,
        ],
        stdout=subprocess.DEVNULL,
    )
