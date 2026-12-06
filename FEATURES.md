# FEATURE CHECKLIST
*Verify these exist after every full-file replacement. Ctrl+F is your friend.*

## Autoload: game.gd (class_name GameState) — the state owner:
- state: player, entities, current_map/depth, layer_stack, ground_items,
  quests/quests_done, affinity, dungeon_cache/instance, world_minutes/day,
  dialogue_ui, shop_ui, busy/inventory_open/dialogue_open, _fast, boot_mode
- signals: message_posted(text), time_passed(minutes), inventory_changed,
  equipment_changed, hotbar_changed
- delegates: TimeSystem, SaveSystem (v2: version field + legacy id resolve),
  TurnEngine, SpawnSystem, InventorySystem (gain/drop/equip/unequip)

## Registries (static classes):
- ItemDB: loads data/items/*.tres ItemDef resources into DEFS (keyed by
  def.id), QUALITY_NAMES/MULT, resolve_id() for legacy ids, make() factory
- EnemyDB (roles, morale, drops, boss warchief, make() with token wiring)
- NpcDB (elder/Bram/townsperson/bone_merchant; root dialogue nodes, stock)
- QuestDB (hungry_souls fetch, goblin_cull kill; rewards as data)
- SkillDB (power_strike/cleave/firebolt/mend; costs, cooldowns, kinds)
- DungeonGenerator (shape rooms: rect/ellipse/L; corridors; room features;
  merchant/vault placement; fallback blob)

## Items (two-layer model):
- ItemDef (Resource, data/items/*.tres): id, display_name, kind, slot,
  value, weight, stackable, color, combat stats (atk/armor/heal/power/
  nutrition), doll_layer: Texture2D, icon, description
- Item (RefCounted instance): id, def: ItemDef, quality (QUALITY index),
  count; display_name(), tooltip_text(), scaled_atk/armor/power, value(),
  weight(), stackable(), color()
- KNOWN: ItemDB.DEFS still dictionary-based in places — migration to load
  .tres registry is NEXT item; do not add new items to the old dictionaries

## Drag convention (drag.gd):
- Every payload: {"src": Drag.PACK|HOTBAR|EQUIP|SHOP, "index": int}
- Drop targets self-highlight (modulate gold) in _can_drop_data and clear
  on NOTIFICATION_DRAG_END
- Drag previews: colored square (Drag.preview_color) until icons exist

## Scenes (scene-based UI — no new script-built UI, no exceptions):
- character_sheet.tscn: root Control + character_sheet.gd (open/close, C
  toggles, Esc close, mutual exclusion via Game.inventory_open)
  - TabBar (HBox, bottom): TabEquipment/TabStatus/TabStats/TabSkills,
	script switches pages, active tab full-bright, others dimmed
  - EquipmentPage instance (equipment_page.gd): doll layers (DollLayer10/
	DollLayer30 under DollZone), 14 EquipSlot panels (slot auto-type from
	name), InvGrid (PackItemView x MAX_INVENTORY, built in code), MiniStats
  - StatusPage instance (status_page.gd, self-building labels)
  - StatsPage instance (stats_page.gd, ATTR_HELP tooltips, derived block)
  - SkillsPage: placeholder label
- pack_window.tscn (pack_window.gd): draggable top strip, Title/Meta/
  Grid(6 col)/Hint, I opens, I/Esc closes, MAX_INVENTORY PackItemViews
- HUD (hud.gd, CanvasLayer) instantiates: DialogueUi, ShopUi, hotbar,
  pause, sheet (CanvasLayer wrapper layer 20), pack (CanvasLayer wrapper
  layer 20)
- Layer map: world < HUD/CanvasLayer(1) < hotbar(15) < sheet(20) < pack(20)

## entity.gd must have:
- token vars (face_path, face, token_size, ring_color, show_ring, _move_tween)
- set_face(): get_used_rect crop + generate_mipmaps()
- snap()/slide(): tile-center anchor (grid_pos*TILE + TILE/2), tween-kill
- _draw(): shadow, face/ring or color fallback, meditate dot, hp bar

## player.gd must have:
- display_name "Nyx", token_size 1.5, show_ring false, set_face(nyx.png)
- equipped = {chest: nyx_top, legs: nyx_legs} via ItemDB.make
- hotbar: power_strike/cleave/firebolt/mend in slots 1-4, 10 slots total
- hunger/starve fields, gold, facing
- use_item(): weapon/armor branch routes through InventorySystem.equip
- _consume(): emits Game.inventory_changed

## Maps:
- overworld.txt: @ spawn, D entrance (DUNGEON_CHARS -> woods_dungeon), T town
- woods_threshold.txt: threshold (is_threshold set in code), D door, @ spawn
- neverwinter.txt: V elder, S shopkeep, P townsperson, < south gate
- woods_dungeon.txt: < exit, B warchief, = chest
- item ids in ITEM_CHARS / pools / stocks: canonical d20 names (see ItemDB)

## Loader (map_loader_ascii.gd):
- TILE_CHARS (NO "D" — it lives in DUNGEON_CHARS, elif order matters!)
- ENEMY/NPC/ITEM/DUNGEON_CHARS tables; ragged-line wall padding
- KNOWN: outdoor tile coords are placeholders (see ROADMAP known issues)

## Draw order (2D/UI):
- Children draw in tree order; LATER children draw ON TOP
- Background images: add_child BEFORE the UI elements that sit on them
- CanvasLayer stacking: hotbar 15 < sheet 20 = pack 20 < dialogue/shop 30
- One modal layer open at a time (enforced via Game.inventory_open /
  Game.dialogue_open flags)

## Keys (player.gd):
- Arrows 8-dir, 1-9 hotbar, G guard, X wait, R rest, M meditate,
  Enter interact, I pack, C character, Ctrl+S save, Ctrl+L load,
  Ctrl+N new game, F1 grid (debug_grid.gd on Main.tscn)

## UI guard order (LOCKED RULE):
- In _unhandled_input: the OPEN/TOGGLE key is checked BEFORE any
  "if not is_open: return" guard — the open-key must never be
  eaten by the closed-state guard. Esc/close only works when open.

## Art pipeline (doll layering — confirmed):
- Canonical doll canvas: 760x1616, transparent PNG, full-uncropped export
- doll base = layer 0, gitignored, private
- CHEST items may include sleeves covering the arms slot; ARMS slot is for
  standalone arm pieces only
- doll_layer z-order: 0 base, 10 legs, 20 feet, 30 chest, 40 arms, 50 hands,
  60 belt, 70 neck, 80 head, 90 face, 100 ears
- Known future ask: hair/horns baked into base — earrings render over hair,
  helms need horn handling; splitting base into body/hair/horns is the fix
- Icons: auto-crop from doll layers first; hand-drawn icons only if crops
  look bad
