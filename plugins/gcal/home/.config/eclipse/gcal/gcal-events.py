#!/usr/bin/env python3
"""Baixa agendas do Google (endereço secreto iCal) e imprime os eventos por dia em JSON.

Config: ~/.config/eclipse/google-calendar.json
    {"calendars": ["https://calendar.google.com/calendar/ical/.../basic.ics", ...]}

Saída: [{"day": "yyyy-MM-dd", "subject": "09:00 Reunião\\nAniversário da Ana",
          "events": [{"start": "2026-11-24T09:00:00-03:00", "end": "...", "title": "Reunião"}],
          "allDay": ["Aniversário da Ana"]}, ...]
(events/allDay alimentam os lembretes do shell; subject é o texto do calendário)
Se uma agenda falhar (sem internet), usa a última cópia em ~/.cache/eclipse/gcal/.
"""
import datetime as dt
import hashlib
import json
import sys
import urllib.request
from pathlib import Path

import icalendar
import recurring_ical_events

CONFIG = Path.home() / ".config/eclipse/google-calendar.json"
CACHE = Path.home() / ".cache/eclipse/gcal"


def fetch(url: str) -> bytes | None:
    cache_file = CACHE / (hashlib.sha1(url.encode()).hexdigest() + ".ics")
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "eclipse-gcal"})
        with urllib.request.urlopen(req, timeout=20) as resp:
            data = resp.read()
        CACHE.mkdir(parents=True, exist_ok=True)
        cache_file.write_bytes(data)
        return data
    except Exception as e:
        print(f"gcal: falha ao baixar agenda: {e}", file=sys.stderr)
        return cache_file.read_bytes() if cache_file.exists() else None


def main() -> None:
    try:
        urls = json.loads(CONFIG.read_text()).get("calendars", [])
    except FileNotFoundError:
        urls = []

    today = dt.date.today()
    start = today.replace(day=1) - dt.timedelta(days=62)
    end = today + dt.timedelta(days=400)

    days: dict[str, list[tuple[str, str]]] = {}
    timed: dict[str, set[tuple[str, str, str]]] = {}
    allday: dict[str, set[str]] = {}
    for url in urls:
        data = fetch(url)
        if not data:
            continue
        cal = icalendar.Calendar.from_ical(data)
        for ev in recurring_ical_events.of(cal).between(start, end):
            summary = str(ev.get("SUMMARY", "(sem título)")).strip()
            dtstart = ev.get("DTSTART").dt
            dtend = ev.get("DTEND").dt if ev.get("DTEND") else dtstart

            if isinstance(dtstart, dt.datetime):
                local = dtstart.astimezone() if dtstart.tzinfo else dtstart
                key = local.strftime("%H:%M")
                days.setdefault(local.date().isoformat(), []).append((key, f"{key} {summary}"))
                fim = dtend.astimezone() if isinstance(dtend, dt.datetime) and dtend.tzinfo else dtend
                timed.setdefault(local.date().isoformat(), set()).add(
                    (local.isoformat(), fim.isoformat() if isinstance(fim, dt.datetime) else local.isoformat(), summary))
            else:
                # Evento de dia inteiro: DTEND é exclusivo; marca todos os dias que ele cobre
                d = dtstart
                last = max(dtstart, dtend - dt.timedelta(days=1))
                while d <= last:
                    days.setdefault(d.isoformat(), []).append(("", summary))
                    allday.setdefault(d.isoformat(), set()).add(summary)
                    d += dt.timedelta(days=1)

    out = []
    for day in sorted(days):
        lines = [text for _, text in sorted(set(days[day]))]
        out.append({
            "day": day,
            "subject": "\n".join(lines),
            "events": [{"start": a, "end": b, "title": t} for a, b, t in sorted(timed.get(day, ()))],
            "allDay": sorted(allday.get(day, ())),
        })
    print(json.dumps(out, ensure_ascii=False))


if __name__ == "__main__":
    main()
