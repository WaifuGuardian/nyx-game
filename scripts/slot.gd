class_name EquipSlot
extends Panel
## One equipment slot. Click to unequip, drop pack items to equip.
## slot_type auto-derives from the node name (SlotChest -> "chest").

@export var slot_type := ""

var item: Item = null
var _swatch: ColorRect = null

const _AUTO := {
	"head": "head", "face": "face", "ears": "ears", "neck": "neck",
	"chest": "chest", "arms": "arms", "hands": "hands", "belt": "belt",
	"legs": "legs", "feet": "feet", "main": "weapon", "off": "offhand",
	"ring1": "ring", "ring2": "ring",
}


func _ready() -> void:
	if slot_type == "":
		slot_type = _AUTO.get(String(name).trim_prefix("Slot").to_lower(),
				String(name).trim_prefix("Slot").to_lower())


func refresh() -> void:
	item = Game.player.equipped.get(slot_type) if is_instance_valid(Game.player) else null
	if _swatch == null:
		_swatch = ColorRect.new()
		_swatch.set_anchors_preset(Control.PRESET_FULL_RECT)
		_swatch.offset_left = 8
		_swatch.offset_top = 8
		_swatch.offset_right = -8
		_swatch.offset_bottom = -8
		_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_swatch)
	_swatch.color = item.color() if item != null else Color(0, 0, 0, 0)
	tooltip_text = item.tooltip_text() if item != null \
			else "%s — empty. Drag gear here, click to unequip." % slot_type


# --- Drop target: gold highlight while a valid pack item hovers ---

func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	var ok := false
	if data is Dictionary and String(data.get("src", "")) == Drag.PACK \
			and is_instance_valid(Game.player):
		var i: int = int(data["index"])
		if i >= 0 and i < Game.player.inventory.size():
			ok = String(Game.player.inventory[i].def.slot) == slot_type
	modulate = Color(1.4, 1.4, 0.7) if ok else Color(1, 1, 1)
	return ok


func _drop_data(_pos: Vector2, data: Variant) -> void:
	modulate = Color(1, 1, 1)
	InventorySystem.equip(Game, int(data["index"]), slot_type)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		modulate = Color(1, 1, 1)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT and item != null:
		InventorySystem.unequip(Game, slot_type)
