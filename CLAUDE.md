# Rougeliker

Solo-Roguelike-Projekt von Michael. Phase: **Konzepte schnell testen**. Noch keine Engine-Entscheidung.
Prototypen sind Wegwerf-HTML mit rot.js. Godot kommt erst, wenn eine Mechanik ein KEEP hat.

Sprache: Prosa und Doku auf Deutsch, Code und Bezeichner auf Englisch.

## Arbeitsweise

1. **Eine Frage pro Prototyp.** Kein Code ohne `BRIEF.md` (QUESTION, CORE VERB, KEEP IF, KILL IF).
2. **Nur das Verb ist echt.** ASCII, keine Assets, kein Sound, keine Menüs, bis die Frage beantwortet ist.
3. **Der User entscheidet über Spaß**, nicht Claude. Claude baut, misst, testet technisch und hält fest.
4. **Ergebnis ist eine Entscheidung** (keep / kill / retune) in `BRIEF.md`, kein Feature.

Slash-Commands: `/proto <slug> <idee>` → bauen · `/playtest <slug>` → Feedback + Entscheidung.

## Installation

**Zu Beginn jeder Session in einer neuen Umgebung** (neuer Rechner, Cloud-Session, frischer Clone)
zuerst prüfen, dann bei Bedarf installieren:

```bash
bash tools/setup.sh --check   # nur prüfen, Exit 1 wenn etwas fehlt
bash tools/setup.sh           # fehlende Teile installieren, danach Smoke-Test des Templates
```

Das Script ist idempotent und installiert nur, was fehlt:

| Schritt | Was | Manuell, falls das Script scheitert |
|---|---|---|
| 1 | Python ≥ 3.10 | nicht automatisch, User fragen (`brew install python` / `apt install python3`) |
| 2 | Playwright (Python) | `python3 -m pip install --user playwright` |
| 3 | Chromium für Playwright | `python3 -m playwright install chromium` (Linux ohne Libs: `--with-deps`, braucht sudo → User fragen) |
| 4 | Plugin `game-design@claude-game-studiokit` | `claude plugin marketplace add tielur/claude-game-studiokit` dann `claude plugin install game-design@claude-game-studiokit --scope project` |
| 5 | Smoke-Test `prototypes/_template` | ohne Netz: `python3 tools/smoke_test.py prototypes/_template --rot <pfad>/rot.min.js` |

Regeln dafür:

- Nichts mit `sudo` ausführen, ohne zu fragen. Kein globales `pip install` außerhalb von `--user`.
- Nach einer Plugin-Installation braucht die laufende Session `/reload-plugins`, sonst sind die
  `game-design:*`-Skills erst in der nächsten Session da.
- In Cloud-Sessions werden lokal installierte Plugins nicht übernommen. Dort fehlt das Plugin ggf.,
  das ist kein Fehler: die gevendorten Skills unter `.claude/skills/` reichen für die Arbeit.
- Godot-Plugins erst installieren, wenn die Engine-Entscheidung gefallen ist (siehe README).
- Ein neues Plugin oder Tool wird in **drei** Stellen eingetragen: `.claude/settings.json`,
  `PLUGINS` in `tools/setup.sh` und die Tabelle oben.

## Struktur

```
prototypes/_template/   rot.js-Grundgerüst: Digger-Dungeon, FOV, Bump-Kampf, Gegner mit A*,
                        Tränke, Treppen, Seed in der URL, Run-Log, Debug-Taste `, Test-Hook window.__game
prototypes/<slug>/      ein Prototyp = BRIEF.md + index.html, importiert nichts von anderen
docs/plan/HANDOVER.md   Stand für die nächste Session, neuester Eintrag oben
docs/                   GDD erst, wenn es etwas zu dokumentieren gibt (Skill: game-docs)
tools/smoke_test.py     Headless-Test: Fehler, Determinismus, Random-Walk, Screenshot
third_party/            Lizenzen gevendorter Skills, nicht editieren
```

## Prüfen, bevor etwas als fertig gilt

- `python3 tools/smoke_test.py prototypes/<slug> --shot /tmp/<slug>.png` → keine Errors, `"deterministic": true`
- Screenshot ansehen
- `git status`: nur `prototypes/<slug>/` (und ggf. HANDOVER) geändert

Fehlt etwas davon: `bash tools/setup.sh` (siehe Installation).

## Code-Regeln für Prototypen

- Alle Stellschrauben im `T`-Objekt oben. Ein Retune ist eine geänderte Zeile.
- Zufall nur über `ROT.RNG` nach `setSeed`, nie `Math.random()` in Spiellogik.
- `window.__game` (state, act, newRun) nicht entfernen, Tests und der Agent `fresh-player` brauchen ihn.
- rot.js bleibt auf der gepinnten Version im Template. API-Fragen: Skill `rotjs`, sonst Context7 `/ondras/rot.js`.

## Skills in diesem Repo

| Skill | Wofür | Herkunft |
|---|---|---|
| `proto`, `playtest`, `rotjs` | Projekt-Workflow, rot.js-Spickzettel | eigen |
| `prototype-fast` | Brief → Greybox → Playtest → Entscheidung | vendored ¹ |
| `roguelike` | Run-Struktur, Permadeath, Seeds, Meta-Progression, FOV-Symmetrie | vendored ¹ |
| `procedural-gen` | Dungeon-Layouts, WFC, Noise, Loot-Tables | vendored ¹ |
| `game-ai` | Gegner-KI: FSM, Wahrnehmung, Pathfinding | vendored ¹ |
| `game-feel` | Juice: erst **nach** einem KEEP | vendored ¹ |
| `save-systems` | Run- vs. Meta-Saves | vendored ¹ |
| `game-docs` | Einseitiges GDD + Feature-Notizen, `scripts/check_docs.py` | vendored ¹ |

¹ aus `gamedev-skills/awesome-gamedev-agent-skills` (Apache-2.0), unverändert, siehe `third_party/`.

Plugins (über `.claude/settings.json`, einmal pro Rechner installieren, siehe README):
`game-design@claude-game-studiokit` ist aktiv (fun-, balance-, randomness-, economy-review, idea-validation, playtest-plan).
Godot-Plugins sind eingetragen, aber aus. Erst nach der Engine-Entscheidung einschalten.

## Git

Branch pro Prototyp: `proto/<slug>`. Conventional Commits (`feat(proto/<slug>): …`, `docs(…)`, `chore(…)`).
Nie direkt auf `main` pushen ohne Rückfrage, nie force-push.
