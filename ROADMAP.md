# NYX RPG — ROADMAP
*Reread this whenever scope creeps. If a feature doesn't serve a pillar, it waits.*

## GENRE & RULES (see PILLARS.md)
- Elin/Elona sandbox layer (open world, survival, freedom) + LMA-style party tactics.
- Rules engine: d20 core from SRD 5.2 (2024 rules, CC-BY 4.0). Homebrew layer on top
  (hunger/supplies, LUCK crits) stays.

## DONE
- M1 RPG spine: attributes, energy scheduler, accuracy/evasion, XP/levels,
  data-driven enemies (roles + morale), message log
- M2 Items 2.0: ItemDB registry, quality ladder, weight/encumbrance,
  equipment slots, stacking, armor mitigation, scrolls, materials
- M3 UI v1: modal inventory, character sheet, HUD, debug grid (F1)
- M4 World: MapData + ASCII loader, woods dungeon, procedural floors, stairs,
  overworld with biomes + travel time, ambush maps (fight or flee), layer stack
- M5 Survival: hunger stages + starvation, eating, rest, save-on-rest,
  full save/load
- M6.1 Town: Neverwinter, NPC dialogue (VN box), shop buy/sell, gold economy,
  loot drops, boss (Warchief) with special drops, chests, skills + hotbar, crits
- M6.2 Dialogue choices + affinity; dungeon gen v2 (room types, boss placement);
  quest system (fetch/kill, timers, markers, rewards-as-data)
- M7.0 UI future-proofing pass (scene-based UI replaces script-built):
  - character_sheet.tscn — themed framed window; C opens, C/Esc closes;
    bottom tab bar: Equipment / Status / Stats / Skills
  - equipment_page.tscn — paper doll (DollZone, layers 0/10/30 native-res stack),
    14 EquipSlot panels (head..feet + mainhand/offhand/ring x2),
    MiniStats panel (live), inventory grid (live)
  - pack_window.tscn — replaces old InventoryUi; draggable top strip;
    I opens, I/Esc closes; generic container binding (set_container stub)
  - scripts: character_sheet.gd (tab switching, mutual-exclusion flags),
    equipment_page.gd (signal-driven refresh), pack_window.gd, slot.gd
    (EquipSlot: auto slot_type from node name, drag/drop, click-unequip,
    gold hover highlight), item.view.gd (PackItemView: swatch + count +
    tooltip + use/drop/drag)
- M7.0.1 Inventory & drag architecture:
  - inventory_system.gd — the mutation doorman: gain/drop/equip/unequip
    + hotbar binding; weight/stack/capacity rules live here ONLY
  - signals on Game: inventory_changed, equipment_changed, hotbar_changed
    (UI is signal-driven; no polling)
  - drag.gd — unified payload convention {"src": Drag.PACK/HOTBAR, "index": int}
  - hotbar_ui.gd migrated onto the convention; polling _refresh removed
- M7.0.2 Item content as resources:
  - item_def.gd (ItemDef Resource: kind/slot/value/weight/stackable/color,
    Combat group, Presentation group incl. doll_layer: Texture2D)
  - data/items/*.tres — canonical ids (see FEATURES.md id table)
  - item_db.gd — registry loads .tres; ItemDB.make() API unchanged;
    LEGACY_IDS alias map for old saves; assert on duplicate/missing ids
  - item.gd — def: ItemDef (typed); scaled_atk/scaled_armor/scaled_power helpers
  - save_system.gd — SAVE_VERSION 2; legacy id resolution on load
    (inventory, equipped, hotbar, ground items)

## IN PROGRESS
- (nothing — milestone boundary)

## NEXT (in recommended order)
1. Warm-up sweep:
   - Outdoor TILE_MAP coords: real coords from the OGA sheet, or fail-soft
     tileset creation (6 tileset errors per map load today; dungeons fine)
   - Glance _flirt_success_line for a stray character (scrape looked garbled)
   - Note: MAG/CHA default 10 (never set in Player._init) — intended? decide
2. M7 d20 core:
   - DiceSystem autoload: d20 roll, advantage/disadvantage, attack_roll(),
     save(), dice fields (dice_count/die_size/flat_bonus/scaling_stat)
     — add the four dice exports to ItemDef in the same commit
3. M8 Actor stats swap → STR/DEX/CON/INT/WIS/CHA + mods; save version bump
4. M9 Turn engine: _attack/_strike/_ranged_attack as d20 vs AC;
   party command mode (Nyx + 1 follower) proves the controller pattern
5. M10 Spells: SpellDB as .tres resources (born resource-backed);
   magic missile first, then attack-roll spell, bonus-action spell,
   then concentration
6. M11 Monsters: EnemyDB → SRD stat blocks as resources (EnemyDef pattern)

## LATER (specced — see DECISIONS)
- M12 Party: recruitment/market, wages, per-member manual/auto controllers,
  affinity-driven AI personalities, charisma rescue mechanic
- Containers: backpacks as CARRIED items (not equipped) with contents
  (nested Array[Item]), one open container at a time, recursive weight,
  nested save (version bump), BACK slot reserved for MANTLES (dormant)
- Loot tables: LootTableDef/LootEntryDef resources (weighted entries,
  quality ranges, counts) — deferred until there is loot worth weighting
- Minimap: overworld = zoomed-out camera view; dungeons = data-drawn
  fog-of-war minimap (depends on reveal system)
- HUD rebuild as themed scene: CharacterBar sub-scene (HP/Mana/Stamina,
  reused per party member later), hunger as stage icon, log window
  (absorbs message_log + message_posted — plumbing exists)
- Theme part 2: fonts, buttons, scrollbars, hotbar scene-ization, unify
  slot visuals across doll/pack/hotbar
- Tooltips: rich item cards (quality border, stat lines, green/red
  equip-compare deltas)
- Dialogue + Shop scene rebuilds (last two script-built screens)
- Elin layer expansion: crafting, home plots, karma/crime/fame, cooking
  (ingredient inheritance), faith
