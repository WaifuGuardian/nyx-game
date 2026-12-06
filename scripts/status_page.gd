extends Control
## Live status page. Builds its own labels; refresh() fills them.
## No editor children required — the script is self-contained.

var _vitals: Label
var _survival: Label
var _world: Label
var _wealth: Label


func _ready() -> void:
	var stack := VBoxContainer.new()
	stack.set_anchors_preset(Control.PRESET_FULL_RECT)
	stack.offset_left = 16
	stack.offset_top = 16
	stack.offset_right = -16
	stack.offset_bottom = -16
	stack.add_theme_constant_override("separation", 6)
	add_child(stack)

	_vitals = Label.new()
	_survival = Label.new()
	_world = Label.new()
	_wealth = Label.new()
	for l in [_vitals, _survival, _world, _wealth]:
		stack.add_child(l)

	Game.inventory_changed.connect(refresh)
	Game.equipment_changed.connect(refresh)
	Game.stats_changed.connect(refresh)
	Game.time_passed.connect(refresh)


func refresh(_source: Variant = null) -> void:
	if not is_instance_valid(Game.player):
		return
	var p: Player = Game.player
	_vitals.text = "HP  %d / %d\nMana  %d / %d\nStamina  %d / 100\nAC  %d" % [
		p.hp, p.max_hp(), int(p.mana), int(p.max_mana()), int(p.stamina), p.armor_class()]
	_survival.text = "Hunger  %d  (%s)\nCarry weight  %d / %d%s" % [
		int(p.hunger), p.hunger_stage(), int(p.carry_weight()), p.carry_capacity(),
		"\nENCUMBERED — accuracy and evasion reduced!" if p.encumbered() else ""]
	_world.text = "Day  %d   Time  %s\nDepth  %d" % [
		Game.day, Game.clock_text(), Game.current_depth]
	_wealth.text = "Gold  %d\nXP  %d / %d   (Level %d)" % [
		p.gold, p.xp, p.xp_to_next(), p.level]
