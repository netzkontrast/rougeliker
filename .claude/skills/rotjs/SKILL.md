---
name: rotjs
description: >
  rot.js 2.x Spickzettel für die Prototypen in diesem Repo: Display, Map-Generatoren, FOV,
  Pathfinding, RNG mit Seeds, Scheduler, Noise. Nutzen, wenn Code in prototypes/*/index.html
  rot.js-APIs verwendet oder eine Mechanik (Karte, Sicht, KI-Bewegung, Zugreihenfolge) gebaut wird.
---

# rot.js im Projekt

Eingebunden als Browser-Bundle mit globalem `ROT`:
`<script src="https://cdn.jsdelivr.net/npm/rot-js@2.2.1/dist/rot.min.js"></script>`.
Version gepinnt. Bei Upgrade: Changelog prüfen und das Template smoke-testen.

Bei Unsicherheit über Signaturen: Context7 `/ondras/rot.js` abfragen statt raten.

## Determinismus

- `ROT.RNG.setSeed(seed)` **vor** jeder Generierung. Danach nur `ROT.RNG.*` nutzen, nie
  `Math.random()` in Spiellogik, sonst ist der Seed wertlos.
- `ROT.RNG.getUniform()` → [0,1), `ROT.RNG.getUniformInt(lo, hi)` inklusive,
  `ROT.RNG.getItem(arr)`, `ROT.RNG.shuffle(arr)`, `ROT.RNG.getWeightedValue({a: 3, b: 1})`.
- Seed steht in der URL (`?seed=`). So ist jeder Bug und jeder gute Run teilbar.

## Karten

```js
const digger = new ROT.Map.Digger(w, h, { roomWidth: [3, 9], roomHeight: [3, 5], dugPercentage: 0.2 });
digger.create((x, y, wall) => { if (!wall) floor.add(x + "," + y); }); // value 0 = floor
const rooms = digger.getRooms();         // room.getCenter(), getLeft/Top/Right/Bottom(), getDoors(cb)
```

Weitere Generatoren mit gleicher `create(cb)`-Form: `ROT.Map.Uniform`, `ROT.Map.Rogue`,
`ROT.Map.Cellular` (Höhlen: `randomize(p)`, mehrfach `create()`, `connect(cb, 1)`),
`ROT.Map.Arena`, `ROT.Map.DividedMaze`, `ROT.Map.EllerMaze`, `ROT.Map.IceyMaze`.

## Sicht (FOV)

```js
const fov = new ROT.FOV.PreciseShadowcasting((x, y) => isTransparent(x, y));
fov.compute(px, py, radius, (x, y, r, visibility) => { visible.add(x + "," + y); });
```

Blockierende Zellen (Wände) werden mit gemeldet, deshalb sind sie sichtbar. Symmetrie-Regel
aus dem Skill `roguelike`: Was der Spieler sieht, sieht ihn.

## Pfade

```js
const astar = new ROT.Path.AStar(toX, toY, (x, y) => passable(x, y), { topology: 8 });
astar.compute(fromX, fromY, (x, y) => path.push([x, y]));   // path[0] = Start, path[1] = nächster Schritt
```

`ROT.Path.Dijkstra` gleiche Form. Für viele Gegner zum selben Ziel lohnt sich eine
Dijkstra-Map, die einmal pro Zug berechnet wird, statt A* pro Gegner.

## Zugreihenfolge

Das Template nutzt die einfachste Form (Spieler handelt, dann alle Gegner). Für
unterschiedliche Geschwindigkeiten:

```js
const scheduler = new ROT.Scheduler.Speed();   // actors brauchen getSpeed()
scheduler.add(actor, true);
const next = scheduler.next();
```

Mit `ROT.Engine` + `lock()/unlock()` für asynchrone Spielereingabe.

## Darstellung

`new ROT.Display({ width, height, fontSize, forceSquareRatio: true })`, `display.draw(x, y, ch, fg, bg)`,
`display.clear()`. Für Tiles: `layout: "tile"` mit `tileSet` und `tileMap`, erst wenn die Mechanik steht.

## Noise

`new ROT.Noise.Simplex()` → `noise.get(x / scale, y / scale)` in [-1, 1]. Gut für Overworld/Biome.
