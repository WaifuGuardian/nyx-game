class_name ItemDef
extends Resource

@export var id := ""
@export var display_name := ""
@export_enum("potion", "weapon", "armor", "scroll", "material",
	"food", "supply", "key") var kind: String = "material"
@export var slot := ""             # "" = not equippable; else "weapon"/"chest"/"legs"/...
@export var value := 0
@export var weight := 0.0
@export var stackable := false
@export var color := Color.WHITE

@export_group("Combat")
@export var atk := 0
@export var armor := 0             # was def["def"] — renamed
@export var heal := 0
@export var power := 0
@export var nutrition := 0

@export_group("Presentation")
@export var doll_layer: Texture2D  # real texture, not a path string
@export var icon: Texture2D
@export_multiline var description := ""
