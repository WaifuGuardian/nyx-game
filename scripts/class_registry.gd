class_name ClassRegistry

const CLASS_PATHS: Array[String] = [
	"res://data/classes/bard.tres",
]

static var DEFS: Dictionary = _load_defs()


static func _load_defs() -> Dictionary:
	var out: Dictionary = {}
	for path in CLASS_PATHS:
		var def: ClassDef = load(path)
		assert(def != null, "ClassRegistry: missing %s" % path)
		out[def.id] = def
	return out


static func get_def(id: String) -> ClassDef:
	return DEFS.get(id)
