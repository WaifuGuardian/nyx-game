extends Control
## The character sheet window: tabbed pages, opens on C, closes on C/Esc.

var is_open := false
var current := 0

@onready var _pages: Array[Control] = [$EquipmentPage, $StatusPage, $StatsPage, $SkillsPage]
@onready var _tabs := [$TabBar/TabEquipment, $TabBar/TabStatus, $TabBar/TabStats, $TabBar/TabSkills]


func _ready() -> void:
	visible = false
	for i in _tabs.size():
		_tabs[i].pressed.connect(_show_page.bind(i))
	_show_page(0)


func _show_page(i: int) -> void:
	current = i
	for p in _pages:
		p.visible = false
	_pages[i].visible = true
	if _pages[i].has_method("refresh"):
		_pages[i].refresh()
	for t in _tabs:
		t.modulate = Color(0.55, 0.55, 0.55)
	_tabs[i].modulate = Color(1, 1, 1)


func _unhandled_input(event: InputEvent) -> void:
	if Game.dialogue_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			if is_open:
				close()
			elif not Game.inventory_open:
				open()
		elif is_open and event.keycode == KEY_ESCAPE:
			close()


func open() -> void:
	is_open = true
	Game.inventory_open = true
	visible = true
	_show_page(current)


func close() -> void:
	is_open = false
	Game.inventory_open = false
	visible = false
