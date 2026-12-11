#!/usr/bin/env python3
"""Headless smoke test for a prototype page.

Loads prototypes/<slug>/index.html in Chromium, checks the seed is deterministic,
random-walks up to N turns through the window.__game hook, prints the run summary
and fails on any page or console error. Optionally saves a screenshot.

Usage:
  python3 tools/smoke_test.py prototypes/<slug> [--seed 42] [--turns 3000]
                              [--rot path/to/rot.min.js] [--shot out.png]

Needs: pip install playwright && playwright install chromium
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

WALK = """(turns) => {
  const dirs = [[0,-1],[0,1],[-1,0],[1,0],[-1,-1],[1,-1],[-1,1],[1,1]];
  let i = 0;
  while (!__game.state.over && i < turns) { const d = dirs[(Math.random()*8)|0]; __game.act(d[0], d[1]); i++; }
  const S = __game.state;
  return { over: S.over, depth: S.depth, turn: S.turn, kills: S.kills, hp: S.player.hp, log: S.log.slice(-3) };
}"""
SNAP = "({x: __game.state.player.x, y: __game.state.player.y, depth: __game.state.depth, floor: __game.state.map.size})"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("proto", type=Path)
    ap.add_argument("--seed", type=int, default=42)
    ap.add_argument("--turns", type=int, default=3000)
    ap.add_argument("--rot", type=Path, help="serve this local rot.min.js instead of the CDN copy")
    ap.add_argument("--shot", type=Path)
    a = ap.parse_args()

    html = (a.proto / "index.html" if a.proto.is_dir() else a.proto).resolve()
    errors: list[str] = []
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page()
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
        if a.rot:
            body = a.rot.read_text()
            page.route("**/rot.min.js", lambda r: r.fulfill(body=body, content_type="application/javascript"))

        page.goto(f"{html.as_uri()}?seed={a.seed}")
        page.wait_for_function("window.__game !== undefined", timeout=10_000)
        first = page.evaluate(SNAP)
        result = page.evaluate(WALK, a.turns)
        page.evaluate(f"__game.newRun({a.seed})")
        again = page.evaluate(SNAP)
        if a.shot:
            page.screenshot(path=str(a.shot))
        browser.close()

    report = {"seed": a.seed, "start": first, "walk": result, "deterministic": first == again, "errors": errors}
    print(json.dumps(report, indent=2, ensure_ascii=False))
    return 0 if not errors and first == again else 1


if __name__ == "__main__":
    sys.exit(main())
