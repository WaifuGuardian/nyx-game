class_name PackItemView
extends Panel
## One pack slot. Shows the item color swatch + stack count.
## Left-click: use/equip. Right-click: drop. Drag: to hotbar or equipment slots.

var entry: Item = null
var index := -1
var _count: Label = null


func _ready() -> void:
	custom_minimum_size = Vector2(36, 36)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_count = Label.new()
	_count.position = Vector2(3, 2)
	_count.add_theme_font_size_override("font_size", 11)
	add_child(_count)


func set_entry(it: Item, i: int) -> void:
	entry = it
	index = i
	_refresh()


func _refresh() -> void:
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(6)
	if entry != null:
		sb.bg_color = entry.color().darkened(0.35)
		sb.border_color = Color(0.9, 0.8, 0.4).lerp(Color(0.5, 0.5, 0.55), float(6 - entry.quality) / 6.0)
		tooltip_text = entry.tooltip_text()
		_count.text = "x%d" % entry.count if entry.stackable() else ""
	else:
		sb.bg_color = Color(0.12, 0.12, 0.14)
		tooltip_text = ""
		_count.text = ""
	sb.set_border_width_all(2)
	add_theme_stylebox_override("panel", sb)


# --- Drag out ---
func _get_drag_data(_pos: Vector2) -> Variant:
	if entry == null:
		return null
	set_drag_preview(Drag.preview_color(entry.color()))
	return {"src": Drag.PACK, "index": index}


func _gui_input(event: InputEvent) -> void:
	if entry == null:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Game.player_use_item(index)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			InventorySystem.drop(Game, index)
