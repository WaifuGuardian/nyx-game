extends Control
## The character sheet window. Opens on C, closes on C/Esc.
## Lives inside a CanvasLayer (provided by the HUD) so it renders above the hotbar.

var is_open := false

func _ready() -> void:
	visible = false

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

func close() -> void:
	is_open = false
	Game.inventory_open = false
	visible = false
