# Rougeliker

Ein Roguelike-Projekt im Konzept-Stadium. Ideen werden als Wegwerf-Prototypen im Browser getestet
(HTML + [rot.js](https://ondras.github.io/rot.js/hp/)), jeder mit genau einer Frage und einer
keep/kill/retune-Entscheidung.

## Spielen

`prototypes/<slug>/index.html` im Browser öffnen. Seed über `?seed=123` teilen.
Steuerung: Pfeile / WASD / hjklyubn / Numpad, `.` warten, `R` Neustart gleicher Seed, `N` neuer Seed, `` ` `` Debug.

## Mit Claude Code arbeiten

```bash
claude
> /proto stealth-light Gegner sehen dich nur in beleuchteten Feldern
# … spielen …
> /playtest stealth-light zweiter Run sofort gestartet, Licht war aber schwer zu lesen
```

### Einmalige Einrichtung pro Rechner

```bash
bash tools/setup.sh           # prüft und installiert Playwright, Chromium, Plugins; testet das Template
bash tools/setup.sh --check   # nur prüfen
```

Oder in Claude Code einfach: „Richte die Umgebung ein". Die Anleitung dafür steht in `CLAUDE.md` unter „Installation".

Später, nach der Engine-Entscheidung für Godot, in `.claude/settings.json` auf `true` setzen und installieren:

```bash
claude plugin install godot@awesome-gamedev-agent-skills --scope project
claude plugin install godot-prompter@godot-prompter-marketplace --scope project
```

## Aufbau

Siehe `CLAUDE.md`. Fremd-Skills und Lizenzen: `third_party/README.md`.
