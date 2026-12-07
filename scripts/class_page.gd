extends Control
## The class page: Nyx's class and her known abilities.

@onready var _list: Label = $List


func _ready() -> void:
	refresh()


func refresh() -> void:
	if not is_instance_valid(Game.player):
		return
	var cls: ClassDef = ClassRegistry.get_def(Game.player.char_class)
	var lines := "%s — Level %d\n" % [cls.display_name, Game.player.level]
	lines += "%s\n\n" % cls.description
	for ability_id in Game.player.known:
		var def: AbilityDef = AbilityDB.DEFS.get(ability_id)
		if def == null:
			continue
		var costs := []
		if def.stamina_cost > 0:
			costs.append("%d stamina" % def.stamina_cost)
		if def.mana_cost > 0:
			costs.append("%d mana" % def.mana_cost)
		if def.cooldown > 0:
			costs.append("%d turn cooldown" % def.cooldown)
		lines += "%s\n   %s\n" % [
			def.display_name, ", ".join(costs) if costs.size() > 0 else "free"]
	_list.text = lines
