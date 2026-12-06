class_name ItemDB

## Quality ladder: index into these arrays. Common = default.
const QUALITY_NAMES: Array[String] = [
	"Broken", "Shoddy", "Common", "Fine", "Superior", "Masterwork", "Legendary",
]
const QUALITY_MULT: Array[float] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0]

## Registry of ItemDef resources. New item = new .tres in data/items/ + a path here.
const ITEM_PATHS: Array[String] = [
	"res://data/items/camp_supplies.tres",
	"res://data/items/chest_leather.tres",
	"res://data/items/fire_scroll.tres",
	"res://data/items/meat.tres",
	"res://data/items/nyx_legs.tres",
	"res://data/items/nyx_top.tres",
	"res://data/items/potion_of_greater_healing.tres",
	"res://data/items/potion_of_healing.tres",
	"res://data/items/shortsword_mundane.tres",
	"res://data/items/vault_key.tres",
]

## Legacy ids from before the resource migration. Only save loading needs these —
## all new code uses canonical ids. Resolving a canonical id returns it unchanged.
const LEGACY_IDS: Dictionary = {
	"potion": "potion_of_healing",
	"potion_major": "potion_of_greater_healing",
	"scroll_flames": "fire_scroll",
	"sword": "shortsword_mundane",
	"armor_leather": "chest_leather",
	"cloth_top": "nyx_top",
	"cloth_legs": "nyx_legs",
}

static var DEFS: Dictionary = _load_defs()


static func _load_defs() -> Dictionary:
	var out: Dictionary = {}
	for path in ITEM_PATHS:
		var def: ItemDef = load(path)
		assert(def != null, "ItemDB: missing resource %s" % path)
		assert(not out.has(def.id), "ItemDB: duplicate id '%s' (%s)" % [def.id, path])
		out[def.id] = def
	return out


static func resolve_id(id: String) -> String:
	return LEGACY_IDS.get(id, id)


static func make(id: String, quality := 2, count := 1) -> Item:
	var canon: String = resolve_id(id)
	assert(DEFS.has(canon), "ItemDB: unknown item id '%s'" % id)
	var it := Item.new()
	it.id = canon
	it.def = DEFS[canon]
	it.quality = clampi(quality, 0, QUALITY_NAMES.size() - 1)
	it.count = maxi(count, 1)
	return it
