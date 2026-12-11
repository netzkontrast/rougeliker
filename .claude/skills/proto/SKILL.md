---
name: proto
description: >
  Startet einen neuen Roguelike-Prototyp in prototypes/<slug>/ aus dem rot.js-Template:
  BRIEF.md mit einer Frage, dann die kleinste spielbare Änderung, Smoke-Test, Übergabe zum Spielen.
  Für „/proto <idee>", „bau mir einen Prototyp für …", „teste die Mechanik …".
argument-hint: "<slug> <idee in einem Satz>"
disable-model-invocation: true
---

# /proto — neuer Prototyp

Folgt dem Ablauf aus dem Skill `prototype-fast`. Dieser Skill ergänzt nur, was für dieses
Repo spezifisch ist: Template, Ort, Test.

Argumente: `$ARGUMENTS` (erstes Wort = Slug in kebab-case, Rest = Idee).

## Schritte

1. **Brief zuerst.** `prototypes/_template/` nach `prototypes/<slug>/` kopieren und
   `BRIEF.md` ausfüllen: genau eine QUESTION, ein CORE VERB, KEEP IF / KILL IF als beobachtbare
   Signale, die TUNABLES. Brief dem User zeigen und bestätigen lassen, bevor Code entsteht.
   Zwei Fragen = zwei Prototypen.
2. **Nur das Verb bauen.** In `index.html` ausschließlich das ändern, was die Frage beantwortet.
   Alles andere bleibt Template (ASCII, keine Assets, kein Sound). Neue Stellschrauben kommen
   in das `T`-Objekt oben in der Datei. Für rot.js-APIs den Skill `rotjs` lesen.
3. **Instrumentieren.** Was die Frage misst (z. B. Züge bis zum ersten Kill, HP-Verlauf),
   kommt in den HUD oder in die `debug`-Zeile.
4. **Selbst prüfen.** `python3 tools/smoke_test.py prototypes/<slug> --shot /tmp/<slug>.png`
   muss fehlerfrei durchlaufen und `"deterministic": true` melden. Screenshot ansehen.
   `window.__game` muss erhalten bleiben, er ist der Test-Hook.
5. **Übergeben.** Dem User sagen, wie er spielt (Datei im Browser öffnen, `?seed=` teilbar)
   und worauf er achten soll. Nicht selbst urteilen, ob es Spaß macht.
6. Danach: `/playtest <slug>`.

## Regeln

- Ein Prototyp importiert nie aus einem anderen. Kopieren statt teilen.
- Template-Verbesserungen, die für alle gelten, gehören in `prototypes/_template/` und werden
  separat committet.
- Commit: `feat(proto/<slug>): <frage in kurz>`.
