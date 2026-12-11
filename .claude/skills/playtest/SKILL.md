---
name: playtest
description: >
  Hält einen Playtest eines Prototyps fest und trifft die keep/kill/retune-Entscheidung gegen
  den BRIEF. Für „/playtest <slug>", „ich hab's gespielt", „hier mein Feedback zum Prototyp".
argument-hint: "<slug> [notizen]"
disable-model-invocation: true
---

# /playtest — Feedback festhalten, entscheiden

Argumente: `$ARGUMENTS` (erstes Wort = Slug, Rest = Notizen des Users, falls schon mitgegeben).

## Schritte

1. `prototypes/<slug>/BRIEF.md` lesen: QUESTION, KEEP IF, KILL IF.
2. Fehlt Feedback, kurz nachfragen (eine Frage-Runde, max. 4 Fragen), gezielt auf die Signale
   aus dem Brief:
   - Hat der Spieler das Core Verb ohne Erklärung genutzt?
   - Wollte er sofort noch einen Run? (stärkstes Keep-Signal)
   - Welcher Seed, wie weit gekommen (Ebene, Züge, Kills aus dem HUD)?
   - Was fühlte sich falsch an? Ein Satz genügt.
3. Unter `## Playtests` einen Eintrag anhängen:
   `- <YYYY-MM-DD> · Seed <n> · Ebene/Züge/Kills · <Beobachtung> · Tester: <wer>`
4. **Entscheiden** nach den Regeln aus `prototype-fast` (Pattern 3) und unter `## RESULT`
   eintragen:
   - **keep** → Eintrag in `docs/plan/HANDOVER.md` unter „Bestätigte Mechaniken".
     Kein Copy-Paste in ein späteres Spiel, sondern ein Neubau.
   - **kill** → ein Satz, was gelernt wurde. Ordner bleibt als Archiv.
   - **retune** → genau einen Wert in `T` ändern, Wert und Begründung notieren, neu spielen lassen.
5. Bei Zufall-/Balance-Fragen optional die Plugin-Skills `game-design:randomness-review`
   oder `game-design:balance-review` heranziehen (falls installiert).
6. Commit: `docs(proto/<slug>): playtest <datum> — <keep|kill|retune>`.

Nicht schönreden: Wenn die Signale auf KILL zeigen, ist KILL das Ergebnis.
