# Shaiya Afterglow extensions

Extensions for the [Shaiya Afterglow](https://github.com/byyako/shaiya-afterglow) server: new items and skills, rules, Lua scripts and
pets, each in its own folder. None is installed by the server's setup; you choose which ones to install. The server repository holds the
extension system itself; its pages say how extensions work: `docs/server/effects.md` (item effects and skill abilities),
`docs/server/rules.md`, `docs/server/scripts.md` (Lua) and `docs/server/pets.md`.

## Which release

This repository is released for each minor version of the server: take the release with the same minor version as your server
(`v0.4.x` here for a 0.4 server). Each extension's `extension.toml` says which server versions it was written for (`server`), and the
server's data editor refuses one that does not fit.

## Installing one

The commands run from your server checkout, with this repository cloned next to it (the server's docs assume
`../shaiya-afterglow-extensions`). Paths in the READMEs such as `docs/server/...`, `tools/...` and `target/release/...` are the server
repository's.

```bash
cd shaiya-afterglow                                                   # the server checkout
git clone https://github.com/byyako/shaiya-afterglow-extensions.git ../shaiya-afterglow-extensions
target/release/data-editor ext check ../shaiya-afterglow-extensions/welcome      # what an install would do, writing nothing
target/release/data-editor ext install ../shaiya-afterglow-extensions/welcome    # then restart the game server, or `console 1 reload` for scripts
```

## The extensions

| folder | what it adds | kind |
|---|---|---|
| `kill-boost` | three Kill Boost Stones: an hour in which each player kill counts 2, 5 or 10 times | items, skill abilities |
| `level-stones` | stones that raise the user's level | items, the `level_up` effect |
| `perfect-lapisia` | Lapisias that always succeed | items, the `enchant` effect |
| `stat-runes` | runes that redraw one of an item's numbers | items, the `recreate` effect |
| `pets` | catch a weakened monster in a net and call it as a small pet that fetches your drops | items, effects, client monster records |
| `welcome` | a login text, adverts, `!help`, `!online`, `!time` | Lua |
| `kill-streak` | streak announcements and bounties | Lua |
| `boss-rewards` | rewards for a boss group's boss and for player kills | Lua |
| `golden-hunt` | a rare monster on a timer, with hints where it is and a prize for the first to kill it | Lua |
| `monster-madness` | `!madness` for staff: a wave of monsters | Lua |

Each folder has a `README.md` with its options and commands. Items and pets also need a client data patch for their names and looks
(`tools/sdata/client_patch.py` in the server repository).

## Writing one

Copy the folder closest to what you want (`kill-boost` for rows, `welcome` for a script), give it a new `name`, ids your other
extensions do not use, and a `server` range; `data-editor ext lint <folder>` checks it without a database and `ext check <folder>` against
your server's. A new extension is welcome as a pull request; `ideas/` holds designs not built yet.

## Where it came from

The folders were in the server repository until its 0.4.0 (`extensions/` at commit `accbb9f`); their history is there.
