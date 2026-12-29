## Workshop

The hive, blender, runes and beequips feature modules and beequip names in src/utils/constants are adapted from [MadbukScripts/BSSX](https://github.com/MadbukScripts/BSSX/tree/016449142c12dd073605eef35e5f8073e55f3399/src) under the GNU AGPL v3. See LICENSE. Universe uses its own task scheduler integration, spending checks, user interface and session queues. The original source files have been modified for this distribution.

The progression module adapts the field thresholds, equipment order and ownership checks from [Kaitun Farm Atlas](https://github.com/nguyenqu4ng2008-wq/kaitun-farm-atlas/blob/86a8bb4f293c48e7c636a99033643e915dbb750e/kaitun/src/kaitun_progression.luau) under AGPL v3. Universe uses an explicit equipment selection and a per-run honey budget.

## Combat

The terrain and movement logic in src/features/battle.luau and src/tasks/main/21.bosses.luau adapts NearestField, KiteStep and territory lookup from [MadbukScripts/BSSX](https://github.com/MadbukScripts/BSSX/tree/016449142c12dd073605eef35e5f8073e55f3399/src) under AGPL v3. Universe combines those checks with its own horizontal clearance, landing prediction, target tracking and combat scheduler. Arena tactics also use behavioral references from Atlas Clean and Fiberglass.
