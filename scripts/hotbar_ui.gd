class_name HotbarUi
extends CanvasLayer

var slots: Array = []   # of Button


func _ready() -> void:
	print("hotbar ui ready")
	layer = 15
	var bar := HBoxContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -76.0
	bar.offset_left = 8.0
	bar.offset_right = -8.0
	bar.offset_bottom = -8.0
	bar.add_theme_constant_override("separation", 6)
	add_child(bar)
	for i in 10:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(64, 64)
		btn.focus_mode = Control.FOCUS_NONE
		btn.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed \
					and ev.button_index == MOUSE_BUTTON_LEFT and ev.shift_pressed:
				Game.hotbar_clear_slot(i))
		var idx := i
		btn.set_drag_forwarding(
			func(_pos: Vector2) -> Variant:
				var slot: Dictionary = Game.player.hotbar[idx]
				if slot["kind"] == "none":
					return null
				var preview := Label.new()
				preview.text = "%d" % (idx + 1) if idx < 9 else "0"
				btn.set_drag_preview(preview)
				return {"src": Drag.HOTBAR, "index": idx},
			func(_pos: Vector2, data: Variant) -> bool:
				return _can_drop(data),
			func(_pos: Vector2, data: Variant) -> void:
				_drop(idx, data))
		btn.pressed.connect(func() -> void: Game.use_hotbar(idx))
		bar.add_child(btn)
		slots.append(btn)
	Game.hotbar_changed.connect(_refresh)
	Game.inventory_changed.connect(_refresh)
	_refresh()
	print("bar at ", bar.position, " size ", bar.size)


func _can_drop(data: Variant) -> bool:
	if not (data is Dictionary):
		return false
	var src: String = String(data.get("src", ""))
	if src == Drag.PACK:
		return int(data.get("index", -1)) < Game.player.inventory.size()
	return src == Drag.HOTBAR


func _drop(i: int, data: Variant) -> void:
	var src: String = String(data.get("src", ""))
	if src == Drag.PACK:
		Game.hotbar_bind_item(int(data["index"]), i)
	elif src == Drag.HOTBAR:
		Game.hotbar_move(int(data["index"]), i)


func _refresh() -> void:
	if not is_instance_valid(Game.player):
		return
	var p := Game.player
	for i in slots.size():
		var slot: Dictionary = p.hotbar[i]
		var btn: Button = slots[i]
		var key_label := "%d" % (i + 1) if i < 9 else "0"
		match slot["kind"]:
			"skill":
				var def: AbilityDef = AbilityDB.DEFS[slot["id"]]
				print("slot %d: '%s' icon=%s" % [i, def.id, def.icon])
				var label: String = def.display_name
				var cd: int = p.skill_cooldowns.get(slot["id"], 0)
				if cd > 0:
					label += " (%d)" % cd
				btn.text = "%s\n%s" % [key_label, label]
				var costs := []
				if def.stamina_cost > 0:
					costs.append("%d stamina" % def.stamina_cost)
				if def.mana_cost > 0:
					costs.append("%d mana" % def.mana_cost)
				btn.tooltip_text = "%s\nCosts %s, %d turn cooldown." % [
					def.display_name, ", ".join(costs) if costs.size() > 0 else "nothing", int(def.cooldown)]
				btn.icon = def.icon
				btn.expand_icon = true
				btn.add_theme_constant_override("icon_max_width", 36)
			"item":
				btn.icon = null
				var shown := ""
				for it in p.inventory:
					if it.id == slot["id"]:
						shown = it.display_name() + (" x%d" % it.count if it.stackable() else "")
						btn.tooltip_text = it.tooltip_text()
						break
				btn.text = "%s\n%s" % [key_label, shown if shown != "" else "(none)"]
			_:
				btn.icon = null
				btn.text = "%s\n--" % key_label
				btn.tooltip_text = "Empty slot. Drag an item here from the pack."
