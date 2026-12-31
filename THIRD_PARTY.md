## Workshop

The hive, blender, runes and beequips feature modules and beequip names in src/utils/constants are adapted from [MadbukScripts/BSSX](https://github.com/MadbukScripts/BSSX/tree/016449142c12dd073605eef35e5f8073e55f3399/src) under the GNU AGPL v3. See LICENSE. Universe uses its own task scheduler integration, spending checks, user interface and session queues. The original source files have been modified for this distribution.

The progression module adapts the field thresholds, equipment order and ownership checks from [Kaitun Farm Atlas](https://github.com/nguyenqu4ng2008-wq/kaitun-farm-atlas/blob/86a8bb4f293c48e7c636a99033643e915dbb750e/kaitun/src/kaitun_progression.luau) under AGPL v3. Universe uses an explicit equipment selection and a per-run honey budget.

## Combat

The terrain and movement logic in src/features/battle.luau and src/tasks/main/21.bosses.luau adapts NearestField, KiteStep and territory lookup from [MadbukScripts/BSSX](https://github.com/MadbukScripts/BSSX/tree/016449142c12dd073605eef35e5f8073e55f3399/src) under AGPL v3. Universe combines those checks with its own horizontal clearance, landing prediction, target tracking and combat scheduler. Arena tactics also use behavioral references from Atlas Clean and Fiberglass.

## Events, rewards and diagnostics

Adapted from [MadbukScripts/BSSX at 0164491](https://github.com/MadbukScripts/BSSX/tree/016449142c12dd073605eef35e5f8073e55f3399/src) under GNU AGPL v3 (see LICENSE). The source includes contributions from [amer6767's Atlas PR 46](https://github.com/Chris12089/atlasbss/pull/46) for field rotation and planter reward tracking.

The port covers the anomalies, Robo Party, Sticker-Seeker, pickups and presents tasks, the list modal, the requirements check, field rotation, quest field checks, anomaly state, steering, climbing, arena, reach, tools, collection, token watch, token state, loot, codes, recorder, planter recipes and storage. Adaptations include the Universe scheduler, movement, token format, separate local storage and an AI mark-weight comparison. Universe uses its own quest ordering and combat geometry.

## Discord webhook artwork

Bee and honey pot PNGs from [Twemoji 14.0.2](https://github.com/twitter/twemoji/tree/v14.0.2/assets/72x72), © Twitter and other contributors, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The original PNGs are linked without modification.

## Fireflies

The night hold, landing memory and Moon Charm retry behavior follow [Fekallovers fireflies.lua at d00e885](https://github.com/Lukaaasloll/fekallovers/blob/d00e885aec82758bf55a4d376ab9d239512c8b26/fireflies.lua). Universe implements these behaviors with its own scheduler, token listener and flight controller.
