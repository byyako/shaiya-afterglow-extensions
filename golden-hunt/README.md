# Golden monster hunt

A script extension (`docs/server/scripts.md`). Every `every_minutes` (when at least `min_players` are online) one monster of `mobs`
appears at a random spot of `spots` and stays `minutes`. The world is told roughly where (a 400-unit square), a third of the way in more
closely (100 units), two thirds of the way in exactly. The first player to kill it (the kill's player of most damage) gets `gold` and
`item_count` of `item`, and the world hears who. If nobody does, it escapes and the world is told. A spot where the monster cannot be
placed is skipped for the next one.

| command | does |
|---|---|
| `!golden` | the hunt running (the last hint and the time left) and your golden finds |
| `!golden start` | staff of levels 1 to 3: start a hunt now |
| `!golden stop` | staff of levels 1 to 3: take the monster away and call the hunt off |

Options (`[ext.golden-hunt]` in `config/game.toml`, or the data editor's `ext.golden-hunt.<key>`; `console <id> reload` puts them in
force):

- `spots`: `map,x,z` strings. The defaults are six spawn areas of Reikeuseu (map 2), in the levels 5 to 13.
- `mobs`: `id=Name` strings; the name is what the notices say (the server's own monster names are the original's Chinese text). The
  defaults are Jardo (2110, level 11) and Asina (2112, level 21), the rare named monsters of map 2.
- `map_names`: `id=Name` strings for the notices; a map not listed is "map <id>".
- `every_minutes` (30), `minutes` (10), `min_players` (1), `gold` (500,000), `item` (`type/type_id`, empty for none), `item_count` (1).

A malformed `spots`, `mobs`, `map_names` or `item` entry fails the load, so `reload` names it and changes nothing.

Stored values: per character `finds`; the extension's own `total`. Removing the extension drops them. The monster is spawned with
`game.spawn`, so it gives experience and drops as any monster of its kind; a `reload` or a restart ends a hunt (the monster goes at its
lifetime; no "escaped" notice).

    target/release/data-editor ext install ../shaiya-afterglow-extensions/golden-hunt
    target/release/console 1 reload
