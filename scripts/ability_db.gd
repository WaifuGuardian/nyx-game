class_name AbilityDB

const ABILITY_PATHS: Array[String] = [
	"res://data/abilities/power_strike.tres",
	"res://data/abilities/cleave.tres",
	"res://data/abilities/firebolt.tres",
	"res://data/abilities/mend.tres",
]

static var DEFS: Dictionary = _load_defs()


static func _load_defs() -> Dictionary:
	var out: Dictionary = {}
	for path in ABILITY_PATHS:
		var def: AbilityDef = load(path)
		assert(def != null, "AbilityDB: missing resource %s" % path)
		assert(not out.has(def.id), "AbilityDB: duplicate id '%s' (%s)" % [def.id, path])
		out[def.id] = def
	return out


static func make_placeholder() -> void:
	pass   # abilities need no instance layer — defs are the whole identity
