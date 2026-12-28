# Changelog

## 1.8.32

- `stance_targets` and `carcass_vs_units` default to false for every unit; a projectile file
  turns them on per profile. The game's cow order is looked up only when a profile uses
  `carcass_vs_units`.

## 1.8.31

- `carcass_vs_units` (per unit profile): Default true for Catapult and Trebuchet, no effect on other units. True: an engine that chose a person or an animal as its target by itself throws a cow instead of stones while its owner has one. Each costs one cow from the owner's farms, as the game's own cow order does, and no stone. Siege engines, buildings and attack orders still get stones.

## 1.8.29

- An engine drops a unit it chose itself once that unit is out of range (two tiles of slack).
  Before it kept shooting at the same unit across the whole map for as long as it lived.
- A human's catapults and trebuchets put on stand ground also drop the unit or building they had
  chosen themselves before. Orders given by the player stay.

## 1.8.28

- Catapults and trebuchets without stones stay at rest. With animation sync on they kept turning,
  reloading and swinging at targets without throwing anything. Cow orders still work, and an AI's
  empty engine still takes stone from its owner's stock.

## 1.8.27

- `stance_targets` (per unit profile, default true for Catapult and Trebuchet): a human
  player's engine on stand ground shoots only what it is ordered to, on defensive picks enemy
  units by itself, on aggressive enemy buildings (fortifications, then other buildings). In
  1.8.26 catapults and trebuchets still picked units on stand ground, because
  `hold_on_stand_ground` defaults to false.

## 1.8.26

Brings in Monsterfish's local 1.8.24 and 1.8.25.

- Catapult, Trebuchet and Fire ballista profiles without a `range` use the game's range for that
  engine (Rebalancer's when it set one) instead of 20 tiles. Player attack orders on targets
  further than 20 tiles were dropped before.
- `hold_on_stand_ground` (per unit profile, default false): a player's unit on
  stand ground picks no target by itself; only targets the player orders.

## 1.8.24 (provisional test candidate)

Brings in Monsterfish's 1.8.23.

- Catapults and trebuchets fire this module's own volleys only while they
  have stones, and each such volley uses one stone. Releases the game makes
  itself are paid by the game as before.
- `getUnitRanges` returns the ranges (tiles) set in the projectile file by
  unit type, so other modules that pick targets for these units stay within
  them. Improved Siegeengines uses it.

## 1.8.22 (provisional test candidate)

- Other modules add code at the entity update with `hookEntityUpdate`, in
  either load order. Improved Siegeengines' oil uses it.
- `nativeRangeTable` returns the game's projectile range table while
  `threat_priority` settings redirect the instruction that reads it.

## 1.8.21 (provisional test candidate)

- Custom sprite sheets load through gmResourceModifier's `LoadGm1Resource`;
  `ReserveGm` checks their image count and type against the base sheet.

## 1.8.20 (provisional test candidate)

Brings in Monsterfish's 1.8.17 and 1.8.18 changes with save checks that stay
as strict as before for damaged data.

- Start alongside Smarter Walls, Improved Siegeengines, the ghost-object fix
  and Improved Tunnelers when one of them already redirects the unit update
  loop, the entity update or the toolbar handler: this module's handler runs
  first and continues into theirs, so the original instructions still run
  once. A redirect that leads back into the game is refused before anything
  is written. Load those extensions before Custom Projectiles (Improved
  Siegeengines also when you use range, interval or accuracy settings
  without custom graphics).
- Changing the projectile file no longer stops saves from loading. After a
  graphics change, projectiles in flight take their default look, and placed
  decorations keep their kind by name; a decoration whose kind was removed
  becomes an ordinary brazier. The game's own entity records get their
  native graphics ID back; if they cannot be found, the save is refused.
  Saves and maps from the other
  edition (2500 vs 10000 unit slots) move their unit timers to this game's
  limit. Saves from the 1.3.2–1.7.x test builds start this module's timers
  fresh. Each step is logged as a warning.
- New saved state format 6 records the unit capacity, the decoration names
  and each custom projectile's native graphics ID. Format 5 saves load unchanged; with placed custom decorations their
  definitions must stay as they were. 1.8.19 and older cannot read format 6.
- Damaged data is still refused: missing or wrongly sized blocks, out-of-range
  values (including graphics IDs outside the native sheets), invalid or
  non-canonical capacities, incomplete format 6 metadata, duplicate or
  out-of-range decoration names, undefined variant IDs and unknown formats.
  Graphics IDs are only written back into live entities of the saved kind.
  `allow_config_changes_on_load: false` keeps all earlier exact-match rules.
- Custom Projectiles is Krarilotus' module. Monsterfish's original module,
  ideas and code contributions are credited in CREDITS.md and are covered by
  the same license as the rest of the module.

## 1.8.19 (provisional test candidate)

- Fix the game stopping at startup with `error in script: -121` when the
  selected projectile file changes units, for example with any of the guide's
  examples. An unused siege-engine rest check was passed
  to the assembler as -1, which the framework writes as a 64-bit number. Every assembler constant is
  now passed as an unsigned 32-bit value, and the tests format constants and
  assemble twice exactly like framework 3.0.7 and 3.0.8.
- Keep the file picker empty by default and ship the full vanilla reference plus
  standalone examples for individual features.
  Reconquista settings will come as its own plugin.
- If you selected one of the earlier tester's examples, copy that YAML into
  your game's `ucp/resources/custom-projectiles/` folder and select the copy
  before updating.
- Add a shorter setup guide and tooltip. Keep the full setting reference,
  dependencies, and plugin file-selection examples in the README.

## 1.8.16 (provisional test candidate)

- Enforce an explicit range on supported native shooters' manual acquisition
  independently of a custom reload interval or animation synchronization.
  Reuse the existing native acquisition hook, exact range helper and profile
  flag table. Respect AI-only profiles; strict_range false retains native behavior.
- Include Monsterfish's supplied Reconquista settings with duplicate keys
  consolidated, preserving the last supplied values and all timing/spread values.
  Explain selected-target range versus scattered impacts in the schema, guide
  and short preview help in all nine GUI languages.
- Native-code checks on both 1.41 families reject a target one eighth-tile past
  the 30-tile boundary. The supplied eight-pebble volley reaches each scattered
  aim using native speed solving; spread 48 can land beyond the selected radius.
  No projectile solver, velocity override, native dispatcher or extra hook added.

## 1.8.15 (provisional test candidate)

- Add optional root `projectile_physics` using existing Rebalancer
  `apply_rebalance` and framework `afterInit` APIs. Fixed speed uses the native
  angle solver; fixed/adaptive angle use the native launch-speed solver. This
  lets non-stone replacements reach siege distances with explicit flight tuning.
- Require an active Rebalancer balance configuration only for this feature;
  unchanged configurations do not activate its unrelated balance hooks. Flight
  settings are global per native type, including inherited sprite variants.
- Include nine canonical native physics entries as explicit `native` in the
  inert vanilla reference, schema completions, short help in nine preview
  languages and `examples/long-range-replacements.yml`. Physics participates in
  the existing saved configuration identity; gameplay retuning rules still apply.
- No new native hook, fixed address, private table resolver or trajectory solver.

## 1.8.14 (provisional test candidate)

- Allow gameplay config edits when loading format-5 saves. Reset obsolete module
  firing timers/queues while retaining the saved random seed and visual identities.
  Root `allow_config_changes_on_load: false` preserves strict configuration matching.
  Custom graphics definitions and slots must still match; older custom-graphics
  saves need one unchanged load/resave before gameplay retuning.
- Reuse native acquisition and the existing exact range check to reject
  out-of-range native-timed manual shots before wind-up. Let an already started
  rejected swing finish without firing, instead of freezing at its release frame.
  `strict_range: false` disables this correction. Keep native scatter, targeting,
  projectile dispatch and cow controls with their existing owners.
- Update the schema, full vanilla reference, Reconquista example and nine preview
  languages without adding GUI controls or another hook site.

## 1.8.13 (provisional test candidate)

- Add optional `ammo_by_target.units` and `ammo_by_target.groups`, with reusable
  top-level `unit_groups`. Exact unit rules win; conflicting overlapping groups
  require an exact rule. Compile once into the existing ammunition selector.
- Keep existing ammunition behavior for unmatched targets and native manual/cow
  orders. Regular/cow slots retain their own counts and custom sprites. Random
  volleys choose ammunition per actual victim without resizing the volley.
- Ship the Reconquista example: catapults/trebuchets use regular ammunition
  against the named siege group and retain AIC cow behavior against troops.
  Opt into individual-unit fallback after clusters, including isolated troops.
- Extend the VS Code schema, full inert vanilla reference, guide and all nine
  GUI preview languages. No new GUI control, hook, binding or targeting system.

## 1.8.12 (provisional test candidate)

- Rename the preset-facing automatic unit score setting to
  `target_bias_tiles`. The name describes its effect: each point removes one
  tile-equivalent from the native distance-and-attention score. It does not
  extend range or guarantee target selection. The old `threat_priority` key
  remains accepted, including wall and decoration overrides; both names
  normalize to the same runtime/save configuration.
- Use the clearer name in the VS Code schema, full vanilla reference, examples
  and all nine launcher locales. Reject both aliases in the same unit/profile.

## 1.8.11 (provisional test candidate)

- Replace the superseded 1.8.10 flat-rank prototype with a distance-equivalent
  bonus inside the game's native automatic target scorer. Configured non-random
  unit shots use the native candidate list and target preparation; explicit
  configured range is applied inside native candidate selection. Manual orders,
  cluster and random targeting keep their existing paths.
- Preserve the original native range load and Catapult/Trebuchet acquisition gate
  outside the module's scheduled opt-in call. No extra world scan is introduced.

## 1.8.10 (superseded provisional test candidate)

- Added opt-in `threat_priority` ranks to each unit's existing configured automatic
  unit-target search. Eligible higher-ranked types win; equal ranks retain
  distance and unit-ID ordering. Native/manual, cluster and random choices remain
  unchanged, and presets without ranks compile the previous search path.
- Accept the mapping in the VS Code schema and full vanilla reference. Wall and
  decoration overrides may replace or clear inherited ranks with `native`.

## 1.8.9 (provisional test candidate)

- Visit only active custom projectiles and decorations during entity updates.
  Rebuild temporary indices on new world/load and decoration placement using
  existing hooks; save format, native projectile behavior and YAML stay the same.
- Clear only occupied decoration-grid cells each update, retaining the native
  entity-ID order for equal-priority proximity rules.
- Resolve the visual entity-state pointer from a verified UCP AOB call site,
  checking its decoded target against the native spawner before loading art.

## 1.8.8 (provisional test candidate)

- Load and validate complete GM1 sheets once through gmResourceModifier 0.3.1.
  The owner returns the loaded resource ID and SHA-256 content identity; the
  projectile module no longer parses, hashes or rereads sprite files itself.
- Keep the 1.8.7 simulation behavior and configuration syntax unchanged.

## 1.8.7 (provisional test candidate)

- Add the explicit vanilla YAML reference and matching editor schema. Dynamic
  game rules use `native`; automatic attack can be disabled per unit type.
- Keep an accepted siege aim through its loaded release, then return to native
  aiming if the target dies or its unit slot is reused. Restore AI cow choice
  and refresh candidates only for explicitly random volleys, restoring the
  accepted target identity after damage attribution for each shot.
- Correct automatic range tests using eighth-tile coordinates. Include a
  regression for priest and monk selection with a firethrower projectile.
- Reserve inherited GM artwork through gmResourceModifier 0.3.0's owner API.
  The owner PR and rendered-game acceptance are still pending.

## 1.8.6 (test candidate)

- Move the catapult cooldown pause from the raised pre-release frame to the
  final native reload pose, with the arm lowered. Resume early enough to run
  the complete swing and retain the configured shot-to-shot interval.
- Validate the original reload scripts and firing speed before installing hooks.
  Native turning, cow shots, ammunition accounting and save format are unchanged.

## 1.8.5 (test candidate)

- Restore native aiming before siege reload. Configured catapults, trebuchets,
  mangonels and both ballistas enter the original aiming state instead of skipping
  directly into reload. The original handlers own turning, facing and frame timing.
- Keep configured automatic target coordinates available to that native state;
  preserve explicit human orders and avoid acquiring their accepted target twice.
- No new hooks, rotation implementation, configuration fields or saved tables.
  Shot intervals still include the native minimum aiming/reload/firing cycle.

## 1.8.4 (test candidate)

- Preserve the game's accepted human shot at native projectile dispatch. Do not
  reacquire after the native catapult/trebuchet has consumed its last stone:
  that rejected the shot and cleared wall, ground and building attack orders.
- Human explicit orders take precedence over every automatic search policy,
  including the default units policy. Native targeting, animation and stone
  consumption remain in place; configured volleys use the native shot coordinates.
- Finish staggered manual volleys with the accepted native aim, including after
  save/load. No new configuration fields or persistent state are introduced.

## 1.8.3 (test candidate)

- Apply cluster-density targeting restrictions only to AI owners. Human native
  shooters with a cluster policy retain their chosen unit, building, ground or
  wall target, with native acquisition and configured range checks. Without an
  order, human units use ordinary unit targeting instead of a density threshold.
- Keep human manual volleys on the chosen target even with random targeting
  enabled. Preserve AI search priorities, crew, ammunition and reload timing.
- Document the targeting distinction in the schema, template and all nine GUI
  previews. The projectile preset must contain only units/projectiles/decorations;
  GitHub workflow fields such as name and on are not valid preset sections.

## 1.8.2 (test candidate)

- Fix trebuchets waiting mid-swing during a configured reload interval. Wait
  in the final loaded pose of the reload phase and reserve the native swing
  time, retaining shot-to-shot intervals and the minimum complete cycle.
- Resolve and validate the loaded pose and firing speed from the executable.
  Preserve late release checks, stone accounting and independent native cows.
- Add both-executable regressions for loaded waits and uninterrupted swings,
  plus save/load and missing-crew recovery. No configuration changes required.

## 1.8.1 (unreleased test candidate)

- Require UI 1.0.1, which fixes the menu-array overrun observed at game startup.
- Compare native opcode signatures by their bit patterns. UCP's signed integer
  reads previously caused decoration initialization to reject a valid executable.
- Match signed UCP memory reads in the native regression harness.
- Consume the decoration modal's closing click through the native mouse reset,
  preventing the same click from reaching the map after selecting a build variant.
- Clarify valid wall/tower placement in all nine localized previews; the native
  manor house cannot hold braziers. Record live placement/removal/save-load checks.

## 1.8.0 (unreleased test candidate)

- Complete native reload timing for horse archers and hunters. Mounted weapon
  timing leaves the horse's movement animation running; hunter firing retains
  the native bow script, facing and unrelated work states.
- Add named projectiles inheriting native damage/flight behavior with independent
  complete GM1 sheets. Validate formats, image tokens and shared graphics capacity;
  keep pixel allocation/conversion owned by gmResourceModifier.
- Add build-menu decoration variants using the standard UCP modal and native
  brazier placement. Synchronize selection through a dedicated lockstep command;
  preserve native cost, wall/tower ownership, placement validity and removal.
- Add ordered near_decorations overrides with native brazier distance/height
  semantics, a bounded spatial index, separate ordinary braziers and save/load.
- Save format 5 preserves mounted clocks and projectile/decoration identities,
  verifies sprite hashes and slot bindings, and rejects incompatible old state.
- Ship an inert all-unit template, editor schema, runnable sprite/decorations
  example and short instructions in all nine GUI locales. The customization tab
  still contains only the standard file picker under Legacy's Balance Changes.

Implementation is complete for the requested feature list. Rendered gameplay,
paired multiplayer/replay and long-session acceptance remain required before
release. No licensed graphics are distributed.

## 1.7.0 (unreleased test candidate)

- Extend native reload timing to European/Arabian foot archers, crossbowmen,
  slingers and firethrowers. Keep the native firing frame and full cycle minimum.
- Hand configured infantry targets to native wind-up and release checks,
  including buildings, replacement targets and fortification profiles.
- Prevent pending archer retries from bypassing the cooldown.
- Keep native cooldowns running during stance/crew holds; only release is held.
- Resolve release scripts only for unit types needing native timing, so an
  unrelated animation modification does not prevent installation.
- Save format 4 rejects earlier scheduler semantics. Update short timing
  instructions in all nine locales; no additional customization controls.

Mounted/hunter native timing, custom GM1 projectiles and build-menu decorations
remain unfinished. Named custom projectiles will inherit a native base's damage
and flight behavior and use independent sprites; no separate physics is planned.

## 1.6.0 (unreleased test candidate)

- Drive catapult, trebuchet, mangonel and both ballista intervals through their
  native reload/release animations. Long intervals wait before the firing frame;
  short intervals retain the full native cycle. No stone charges while waiting.
- Integrate crew/state/target gating, staggered volleys, separate cow ammunition
  and saved continuation. Keep seven mangonel shots when count is omitted.
- Bound failed target scans with the configured preload polling policy.
- Preserve normal crew requirements unless explicitly overridden. Prepare reload
  during long staggered volleys without releasing before the previous one ends.
- Keep `sync_to_animation: false` as the independent timer compatibility mode.
  Only install the animation hook when a supported engine actually needs it.
- Save format 3 rejects earlier timing state. Update setup hints in all nine
  languages; the GUI remains a single file picker.

Infantry/mounted/hunter native timing, custom GM1 projectiles and build-menu
decorations remain unfinished. Live rendering and multiplayer checks are pending.

## 1.5.0 (unreleased, work in progress)

- Rename the module identifier to `custom-projectiles`.
- Make stance intervals independently enable firing and use `interval` only as
  a fallback. Add separate regular/cow ammunition and fortification overrides.
- Correct `firethrower_pot` to entity 34 and extend the verified projectile catalog.
- Make explicit `inaccuracy_tiles: 0` / `inaccuracy: 0` remove native ground and
  height-dependent aim error. Omission keeps native error; unchanged cow orders
  retain their original behavior.
- Interpret inaccuracy as a bounded circular radius, with 8 micro units per tile,
  instead of additional square scatter. Keep volley `spread` independent.
- Update the schema, reference and all nine localized previews for accuracy.
- Use native coordinate units in the examples: `inaccuracy: 1` is an eighth-tile
  radius, `inaccuracy: 8` is one tile. Keep older whole-tile aliases compatible.

Reload-animation timing, custom sprites and placeable decoration triggers remain
in development. This entry does not announce a finished release.

## 1.4.0

- Replace every per-unit customization control with one standard FileInput.
- Make the selected YAML file authoritative; remove the legacy GUI merge code.
  Reject old hidden customizations/inline UCP unit settings with a migration error.
- Ship an inert vanilla template containing all 77 units and a commented reference
  to every one of the 30 supported settings. Omitted units/fields remain valid.
- Follow UCP's normal required-value/suggested-value and omitted sparse-setting
  semantics on the file selection; include standard plugin configuration examples.
- Replace long preview text with short localized instructions in all nine languages.
- Retain native hooks, scheduling, save-state format and projectile settings syntax.


## 1.3.2

- Fix untranslated `{{...}}` labels in installed ZIP modules: include the explicit
  `locale/` directory entry required by UCP's locale discovery, matching Legacy.
- Validate directory entries during packaging. Add archive integration tests
  through the launcher's ZIP handle, locale discovery and localization code;
  reproduce the broken archive and verify every supported language against the
  packaged Legacy reference. Earlier component tests bypassed ZIP discovery.
- No changes to runtime Lua, settings, native hooks or translation keys.


## 1.3.1

- Complete all nine GUI languages, including 121 customization strings per
  language, all unit names, dropdown choices, help and module descriptions.
- Merge into Legacy's exact Balance Changes category; use one collapsed section,
  five unit families, native dropdowns and optional sword-checkbox sliders.
- Reduce the visible form to six common controls per unit plus relevant crew
  counts. Keep specialist settings in the optional YAML file and add an editor
  schema. Native configuration parsing still accepts older advanced overrides.
- Document the Rebalancer ownership decision and GUI audit. No native hook,
  scheduler, save-state or configuration parser changes in this release.


- Add per-unit GUI controls in Balance Changes, using UCP's existing widgets;
  include complete English and German option strings.
- Retain YAML presets and allow enabled GUI controls to override them.
- Reject unknown keys, unsafe IDs, non-integers, out-of-range values and conflicting
  settings before native code is patched. Keep unused configurations inert.
- Fix scratch variables overwriting the first candidate entries.
- Bound unit scans to 2500 slots in Crusader and 10000 in Extreme instead of
  interpreting adjacent Crusader memory as extra units. Size per-unit storage
  accordingly and verify the native capacity before installation.
- Restore target coordinates and native targeting fields after automatic shots,
  failed searches, failed acquisition and boarding vetoes.
- Exclude neutral/allied/dead/transitioning candidates; only living, owned units
  receive automatic attacks. Verify placed-tower type, ID bounds and UID.
- Use current manned-engineer count, not engineers dispatched or stale references.
- Reset reused unit slots by UID, owner and type. Initialize stationary units
  correctly instead of treating their initial coordinates as movement.
- Preserve pending volleys through animation waits and missing targets. Count
  down the main interval while a staggered volley is firing.
- Make configured counts replace native mangonel volleys instead of multiplying
  each of the seven native projectile calls.
- Default timed attacks to suppress native shots, avoiding accidental double
  fire; keep the native projectile when an interval alone is selected.
- Apply height/inaccuracy-only native settings. Preserve native cow mode for
  count-only changes; make explicit projectile choices take precedence over it.
- Save timers, pending shots, movement, identity and deterministic random state
  with map-extensions; validate saved sizes, ranges and configuration before writes.
- Resolve bounded, unique signatures on demand and verify the unit-array base.
  Compile every injected routine before installing the entry hooks; reject repeat
  enable/hot reconfiguration. Split routines to fit the framework assembler budget.
- Add original-executable x86 tests, real GUI component tests and reproducible
  packaging. Live multiplayer and broad gameplay acceptance remain outstanding.

## Migration from 1.2.0

Unknown/misspelled settings now stop startup instead of being skipped or clamped.
Numeric values must be integers within the documented bounds. Do not set both
micro-unit and tile aliases for one setting. A timed attack suppresses native
shots unless `suppress_default: false` is explicit. This prevents an unexpected
second firing schedule. The mangonel's configured count is now its total volley.
The old module had no custom save state; old saves start with fresh firing timers.
