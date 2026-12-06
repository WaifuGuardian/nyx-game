extends Control
## Generic container window. v1 binds to player.inventory (the base pack).
## The container milestone will bind it to backpack Items via set_container().
## Draggable by the top strip. I opens, I/Esc closes.

var is_open := false
var _dragging := false
var _drag_offset := Vector2.ZERO

@onready var _title: Label = $Title
@onready var _meta: Label = $Meta
@onready var _grid: GridContainer = $Grid


func _ready() -> void:
	visible = false
	while _grid.get_child_count() < Player.MAX_INVENTORY:
		_grid.add_child(PackItemView.new())
	_make_drag_bar()
	Game.inventory_changed.connect(_refresh)
	Game.hotbar_changed.connect(_refresh)
	_refresh()


## Container milestone: pass any container Item here and the window
## shows ITS contents instead of the base pack. Placeholder for now.
func set_container(_item: Item) -> void:
	pass


func open() -> void:
	is_open = true
	Game.inventory_open = true
	visible = true
	_refresh()


func close() -> void:
	is_open = false
	Game.inventory_open = false
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if Game.dialogue_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_I:
			if is_open:
				close()
			elif not Game.inventory_open:
				open()
		elif is_open and event.keycode == KEY_ESCAPE:
			close()


func _refresh() -> void:
	if not is_instance_valid(Game.player):
		return
	_title.text = "== PACK =="
	_meta.text = "Wt %d / %d   Gold %d" % [
		int(Game.player.carry_weight()), Game.player.carry_capacity(), Game.player.gold]
	var views := _grid.get_children()
	for i in views.size():
		views[i].set_entry(
			Game.player.inventory[i] if i < Game.player.inventory.size() else null, i)


# --- Drag by the top strip -------------------------------------------------

func _make_drag_bar() -> void:
	var bar := Control.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 44.0
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.gui_input.connect(_on_bar_input)
	add_child(bar)
	move_child(bar, get_child_count() - 1)   # draw on top


func _on_bar_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			_drag_offset = get_global_mouse_position() - global_position
	elif event is InputEventMouseMotion and _dragging:
		position = get_global_mouse_position() - _drag_offset
