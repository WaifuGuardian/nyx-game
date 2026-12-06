class_name AbilitySystem
extends RefCounted
## Generic ability resolver. Reads AbilityDef, rolls DiceSystem, applies effects.
## One resolver for maneuvers, cantrips, spells — data decides shape.

static func can_pay(game: GameState, user: Entity, def: AbilityDef) -> bool:
	if def.mana_cost > 0 and user.mana < def.mana_cost:
		game.post_message("Not enough mana for %s." % def.display_name)
		return false
	if def.stamina_cost > 0 and user.stamina < def.stamina_cost:
		game.post_message("Not enough stamina for %s." % def.display_name)
		return false
	return true


static func pay(user: Entity, def: AbilityDef) -> void:
	user.mana -= def.mana_cost
	user.stamina -= def.stamina_cost


static func resolve(game: GameState, user: Entity, def: AbilityDef) -> void:
	match def.delivery:
		"melee":
			var t := game.entity_at(user.grid_pos + user.facing)
			if t != null and t.hostile:
				for i in def.attacks:
					_attack_with(game, user, t, def)
			else:
				game.post_message("%s strikes the air!" % def.display_name)
		"aoe_adjacent":
			for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT,
					Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				var t := game.entity_at(user.grid_pos + d)
				if t != null and t.hostile:
					_attack_with(game, user, t, def)
		"ranged":
			for i in def.range_tiles:
				var cell: Vector2i = user.grid_pos + user.facing * (i + 1)
				if not game.is_walkable(cell):
					game.post_message("The bolt splashes against a wall.")
					return
				var t := game.entity_at(cell)
				if t != null and t.hostile:
					_attack_with(game, user, t, def)
					return
			game.post_message("The bolt flies into the dark.")
		"heal":
			var amount := _damage_for(user, def, false)
			user.hp = mini(user.hp + amount, user.max_hp())
			game.post_message("%s knits %s's wounds. (+%d HP)" % [def.display_name, user.display_name, amount])
		"self":
			if def.applies_status != "":
				var mag := 0
				if def.status_dice_count > 0:
					mag = DiceSystem.roll(def.status_dice_count, def.status_die_size, 0)
					if def.status_scaling_stat != "":
						mag += DiceSystem.ability_mod(user.attributes.get(def.status_scaling_stat, 10))
				user.apply_status(def.applies_status, mag, def.status_turns)
				game.post_message("%s uses %s." % [user.display_name, def.display_name])


static func _attack_with(game: GameState, user: Entity, target: Entity, def: AbilityDef) -> void:
	var to_hit: int = user.proficiency() + DiceSystem.ability_mod(user.attributes.get(def.attack_stat, 10))
	var adv: int = DiceSystem.DIS if user.has_status("disadvantage") else DiceSystem.NORMAL
	var r := DiceSystem.attack_roll(to_hit, target.armor_class(), adv, user.crit_from())
	if not r.hit:
		game.post_message("%s's %s misses the %s." % [user.display_name, def.display_name, target.display_name])
		return
	var dmg: int = _damage_for(user, def, r.crit)
	var crit_line := "CRITICAL! " if r.crit else ""
	game.post_message("%s%s %s hits %s for %d." % [crit_line, user.display_name, def.display_name, target.display_name, dmg])
	if target.guarding:
		dmg = int(dmg / 2.0)
		target.guarding = false
		game.post_message("%s's guard softens the blow!" % target.display_name)
	if target.has_status("weapon_resist"):
		dmg = int(dmg / 2.0)
	if def.applies_status != "":
		var mag := 0
		if def.status_dice_count > 0:
			mag = DiceSystem.roll(def.status_dice_count, def.status_die_size, 0)
			if def.status_scaling_stat != "":
				mag += DiceSystem.ability_mod(user.attributes.get(def.status_scaling_stat, 10))
		var bearer: Entity = user if def.status_on_self else target
		bearer.apply_status(def.applies_status, mag, def.status_turns)
	target.take_damage(dmg)


static func _damage_for(user: Entity, def: AbilityDef, crit: bool) -> int:
	var dmg := 0
	if def.damage_source == "weapon":
		dmg += user.roll_damage(user.damage_dice(), crit)
	elif def.dice_count > 0 and def.die_size > 0:
		dmg += DiceSystem.roll(def.dice_count * (2 if crit else 1), def.die_size, def.flat_bonus)
	if def.scaling_stat != "":
		dmg += DiceSystem.ability_mod(user.attributes.get(def.scaling_stat, 10))
	if def.bonus_dice_count > 0:
		dmg += DiceSystem.roll(def.bonus_dice_count * (2 if crit else 1), def.bonus_die_size, 0)
		if def.bonus_stat != "":
			dmg += DiceSystem.ability_mod(user.attributes.get(def.bonus_stat, 10))
	return maxi(1, dmg)
