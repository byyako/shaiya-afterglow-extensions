# Monster taming: growing the pets extension (suggested plan)

**A suggestion, not a decision (written 2026-11-10).** Nothing here is scheduled or specified. It sketches how the pets extension
(`docs/plans/ext-4-pets.md`, `docs/server/pets.md`) could grow into a monster-collecting game of its own: pets that level, evolve and
are worth hunting, with the bosses as the rare catches. Each phase would get its own spec before any build, and any phase may be
dropped. The names, items and art stay Shaiya's and ours; this borrows the genre, not another game's names or creatures.

## 1. What exists today

- **Catching** (`zone/capture.rs`): a Capture Net (100/227) on the weakest monster fighting the user, at 30% HP or less, within 15; the
  chance 10% at 30% HP rising to 60% near death. A catch takes the monster away with nothing a death gives.
- **The egg** (100/228): one item row per monster, the monster in its craft name (`P00123.6731A2F0.00`: monster, time of the catch,
  a counter), which travels with the item through trades, the warehouse, the guild bank, the market and the ground.
- **The pet**: the client's record `base + m` (3001 to 5473 are copies of monsters 1 to 2473 at about 40% size, Size 0 so nobody can
  target it). It follows its owner, never fights, fetches the owner's drops. One out per player (`character_pets` holds which egg).
- **What cannot be caught** (`can_catch`): anything not from a spawn area, Lua and state-machine monsters, unbeatable and script-spawned
  ones, bosses of the 25 boss groups and their followers and chests, quest-item droppers, monsters the egg has no record for.
- **Elements**: about 870 monster records carry an element in `defs.mobs.attrib` (1 to 4: fire, water, earth, wind); the game's own
  element advantages apply to them. That is a type system already.
- **What the client cannot do**: show anything per egg. Every egg reads "Pet Egg" (client research entry 28); a pet window is DLL work.

## 2. The phases, smallest first

The first four need no client change. Together they would give most of the feel; phases 5 to 7 are much larger and are a separate
decision.

### Phase 1. Pet levels and experience

- **A row per egg**: a new table (say `pet_eggs`: the egg's tag, the monster, level, experience, a name the owner gives it) keyed by
  the egg's craft name, since that is what travels with the item. The craft name's time and counter would need to be unique server-wide
  (open question 1).
- **Experience**: the pet out earns a share of its owner's experience from kills (an option in `rows.toml`, e.g. 10%), up to a level cap.
- **What a level does**: without fighting (phase 5), a level needs a reason. Candidates: it unlocks evolution (phase 2); a small owner
  buff per level band (pets give no buffs today); a longer `loot_range`. Open question 2.
- **Seeing it**: a whisper on a level up, and a chat command (`!pet`: name, monster, level, experience to the next) from a script, since
  the egg itself cannot show it.

### Phase 2. Evolution

- **A table in `rows.toml`**: `[[evolve]]` entries of from-monster, to-monster and level (a goblin into a goblin chief at 20). Every
  monster 1 to 2473 already has a pet record, so any monster's look is available with no new client data.
- **The change**: at the level, the egg's craft name takes the new monster's id, the pet out is called back and sent out again with the
  new look, and the owner gets a whisper. The item update goes to the client as any craft-name change.
- **Choices to make**: whether evolving is automatic or the owner's choice (an item, a stone, as the level stones); whether a monster
  may have two evolutions to choose between.

### Phase 3. Legendaries: catching bosses

The boss groups' bosses become the rare catches. The boss chain code already handles a boss taken away rather than killed:
`boss_death(.., removed = true)` (`zone/boss.rs`) removes its followers and moves the chain on, and after the last stage the portal
opens and the chests are due, as for a kill; a removed boss has no body, so the chain's next boss is due after the boss's own respawn
time. So a catch would go through that path instead of the plain `capture_take` removal.

- **Which bosses**: the 25 boss groups' bosses (`world.boss_groups`). **Not** the Lua bosses of the Cailum Sacra instance (AI 100 and up)
  or the state-machine monsters (AI 10 to 99): taking them cuts their scripts mid-fight and the instance's progress depends on them.
  They could be looked at again later.
- **A net of its own**: a new item (a "Legend Net" or similar, grade 999 so nothing drops it; from the mall, a quest, a script reward)
  with a much lower chance, e.g. 1% at 10% HP rising to 10% near death. The ordinary net still refuses bosses.
- **Unique per server (optional)**: a server-wide table of the legendaries held. While one is held, that boss still spawns and can be
  fought (the chain and its portal must keep working) but cannot be caught again; releasing the egg (a command, or the egg destroyed)
  frees it. This is cheap to build and is what makes them feel legendary.
- **Size**: 40% of a big boss can still be large; the boss pets may want their own scale in the pet records.
- **The chain's wait**: a removed last stage skips the chain's usual wait (the header's respawn time ± 1 hour, `BossGroup::chain_wait`);
  the chain comes back after the boss's own respawn time (`boss.rs`, the `removed` flag). A catch should probably wait as a kill does,
  which is one flag for "caught" beside "removed".
- **Choices to make**: whether a caught last stage still opens the portal and drops the chests (it does by the current code: `destroy`
  sets `chests_due` whether the boss was killed or removed; it could give them to nobody, or to the catcher's party); whether a catch is
  announced server-wide.

### Phase 4. A collection log

- **A script event for catches** (a capture event was already noted as "a later API version" of the scripts, `ext-4-pets.md`):
  `capture(p, monster)`, then a script keeps each character's caught monsters in its stored values.
- **`!dex`-style commands**: how many of the catchable monsters you have caught, which ones, per map. Rewards for milestones (gold,
  nets, a title through a notice).
- **Names**: the server's monster names are the original's Chinese text (`defs.mobs.mobname`); the English names are the client's.
  The log needs the English ones in the server's reach (open question 3).

### Phase 5. Pets that fight (large; decide separately)

The pet fights beside its owner: its own HP, picking a target, damage from the normal combat formulas with its monster's attacks and
element, monsters able to hit it back, out of every PvP and faction rule. The client already has the attack animations (the pet is a
monster record), so this is mostly server work, but it reaches into the core combat code and the monster passes, which the pet is kept
out of today by construction. About the size of the whole pets extension so far. Phase 1's levels would then raise its stats.

### Phase 6. Pet battles between players (large; after phase 5)

Duels of two players' pets, an arena map, wagers or a ladder. Needs phase 5's combat and its own spec.

### Phase 7. A pet window (client; separate project)

Per-egg names and levels in the tooltip, a pet window with stats and the collection, evolution previews: the DLL overlay
(`docs/client/research-extension-features.md`, "A DLL overlay: design facts") and client research entry 28.

## 3. Open questions

1. **Egg identity**: is the craft name's time and counter unique enough to key a table on across the server's life (the counter is a
   byte per server run), or should a catch make an id of its own?
2. **What levels are for** before phase 5: evolution only, owner buffs, loot range, or nothing until pets fight.
3. **English monster names** on the server: from the client's `Monster.SData` (the importer already reads it into `client.monsters`), a
   column of our own, or the operator's file.
4. **Balance**: legendaries in the market. A unique boss egg can be traded like any egg; that may be the point, or it may want to be bound.
5. **Released and lost eggs**: what happens to a level-40 pet whose egg is sold to an NPC or dropped and lost.

## 4. Rough sizes

| phase | client change | size |
|---|---|---|
| 1 levels | none | small to medium |
| 2 evolution | none | small, once phase 1 exists |
| 3 legendaries | none (an item row for the net) | medium |
| 4 collection log | none | small (the script event is most of it) |
| 5 pets that fight | none needed | large |
| 6 pet battles | none needed | large |
| 7 pet window | DLL | separate project |
