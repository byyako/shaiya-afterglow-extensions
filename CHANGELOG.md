# Changelog

Each extension keeps its own version (`version` in its `extension.toml`); a release of this repository is all of them, for one minor
version of the server.

## 0.4.0 (unreleased): for server 0.4

- The repository: the extensions moved here from the server repository (its `docs/plans/extensions-split.md`).
- Every extension says `server = ">=0.4.0, <0.5.0"` and gets a patch version for it (nothing else changed): boss-rewards, kill-streak,
  monster-madness, welcome, level-stones, perfect-lapisia, stat-runes 1.0.1; kill-boost 1.1.1.
- **pets** 1.0.1: catch, egg, summon, follow and auto-loot (server 0.4's pets engine; the client data patch for its items and monster
  records).
- **golden-hunt** 1.0.1 (new): a rare monster of `mobs` at one of `spots` every `every_minutes`, with hints that narrow over its
  `minutes`, gold and an item for the first to kill it, `!golden` and staff `!golden start` / `!golden stop`.
