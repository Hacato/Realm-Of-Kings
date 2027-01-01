# Chemicalize Rush-to-TCG adaptation
Original artwork and converted card designs were supplied through Leshun's Astra Mail System and preserved. The custom cards are not official TCG releases. Card IDs and set references in the supplied images were placeholders and have been reassigned for Realm of Kings.

Membership decisions: Chemicalize setcode 0x1a05; Assistant 0x1a06 reserved for source-supplied Assistant members, not generic name matches. All ten wave-one monsters are FIRE; their individual Pyro/Aqua/Thunder Types are preserved.

Wave 1 targeted rules/balance changes:
- Analyze Phlogiston explicitly needs 1–3 other FIRE monsters of different applicable Types for its inherent Special Summon.
- Nitro Hound's revival is limited to FIRE Pyro/Aqua/Thunder and applies its FIRE-only Special Summon lock after resolution, protecting the archetype against a generic unrestricted revival engine while keeping the source Fusion search.
- James's Fusion Spell setting is optional after a successful revive, not a requirement that would otherwise make it unusable until a Spell is in the GY.
- Finalize Phoenix's GY revival is proportional to the number of applicable monsters recycled as cost.
- GY protection and reactive trigger scope clarified, and temporary banished targets must be face-up.
- Pet inherent Summons and activated effects are hard once per turn; their future Assistant dependency is not fulfilled with invented cards.

Wave 2 plus final named-material dependency (12 cards):
- Chemicalize Red's GY equip is hard once per turn; Structure Force and Volshield only promote the supported Chemicalize on-field ignition effects, using explicit engine implementations shared with the original ignition's once-per-turn limit.
- Volcalize Compound is a Quick-Play Spell, with two separately limited modes.
- Chromatographagas revives itself when a FIRE Fusion leaves the field, and is banished when it subsequently leaves the field.
- Chemicalize Wing's additional mass destruction/revival requires all three distinct FIRE Types to be recycled.
- Chemicalize Salamander and Ember the Super Assistant are real supplied cards; the former satisfies Salamandra's named material. The latter is a Normal Monster and needs no script.
- Wave 2 passed 164 focused native tests, including the three earlier Pet script patches. The two final dependency cards passed 15 tests. These are targeted engine scenarios, not full matchup duels.

Wave 3 final ten:
- Salamandeus permits a Level 9 or 10 FIRE Fusion material with the actual named Salamander (owner-approved); the actual Salamandra-to-Salamandeus climb and external Level 10 route both work.
- Maximum Flare Fusion's Deck materials require selection of a controlled Level 7+ FIRE Pyro as actual material; this Spell is also a native Fusion member (0x46).
- Icelyn Hyper can search native Fusion Spells, and copies only the tested Polymerization and Maximum Flare Fusion, respecting shared restrictions and once-per-turn usage.
- Super Assistant swarming, Ember Ultra companion attributes, and Ember Hyper revival are bounded to the intended FIRE types. Other source mechanics, stats and original art are retained.
- Final batch: 183 native assertion-checked scenarios, including 23 Maximum and whole-roster checks, 52 Fusion checks and 108 Assistant checks. Across the four waves, 501 targeted native gameplay/initialization scenario runs passed with no Lua errors. These are not complete competitive matchup duels.
- All 32 cards are real supplied records, 31 actual scripts and one Normal Monster. No test fixtures or fabricated dependency cards are in the production database.
