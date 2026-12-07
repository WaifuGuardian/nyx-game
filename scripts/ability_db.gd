class_name AbilityDB

const ABILITY_DIR := "res://data/abilities"


static var DEFS: Dictionary = _load_defs()


static func _load_defs() -> Dictionary:
	var out: Dictionary = {}
	_scan_dir(ABILITY_DIR, out)
	return out


static func _scan_dir(path: String, out: Dictionary) -> void:
	var dir := DirAccess.open(path)
	assert(dir != null, "AbilityDB: missing folder %s" % path)
	dir.list_dir_begin()
	var file := dir.get_next()
	while file != "":
		if dir.current_is_dir() and not file.begins_with("."):
			_scan_dir(path + "/" + file, out)          # subfolders recurse
		elif file.ends_with(".tres"):
			var def: AbilityDef = load(path + "/" + file)
			assert(def != null, "AbilityDB: failed to load %s" % file)
			assert(not out.has(def.id), "AbilityDB: duplicate id '%s' (%s)" % [def.id, file])
			out[def.id] = def
		file = dir.get_next()
	dir.list_dir_end()
