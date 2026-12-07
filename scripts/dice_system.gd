class_name DiceSystem
extends RefCounted
## Deterministic d20/dice engine. Pure math — callers pass numbers, never actors.
## Seed once at game start for reproducible runs.

const ADV := 1
const NORMAL := 0
const DIS := -1

static var rng := RandomNumberGenerator.new()
static var debug := false

static func set_seed(seed_value: int) -> void:
	rng.seed = seed_value


static func d(sides: int) -> int:
	return rng.randi_range(1, sides)


static func d20() -> int:
	return d(20)


## Roll `dice_count` dice of `sides`, plus flat bonus. 2d4+2 = roll(2, 4, 2)
static func roll(dice_count: int, sides: int, flat := 0) -> int:
	var total := flat
	for i in dice_count:
		total += d(sides)
	return total


## 5e ability modifier: floor((score - 10) / 2). 8 -> -1, 10 -> 0, 20 -> +5.
static func ability_mod(score: int) -> int:
	return floori((score - 10) / 2.0)


## Attack roll vs AC. Nat 20: always hit + crit. Nat 1: always miss.
static func attack_roll(attack_bonus: int, target_ac: int, adv_state := NORMAL, crit_from := 20) -> Dictionary:
	var die := _d20_with(adv_state)
	var total := die + attack_bonus
	var crit := die >= crit_from
	var auto_fail := die == 1
	var hit: bool = crit or (not auto_fail and total >= target_ac)
	if debug:
		print("d20: %d %s%d = %d vs AC %d %s" % [die,
			["(dis) ", "", "(adv) "][adv_state + 1],
			attack_bonus, total, target_ac,
			"CRIT!" if crit else ("AUTOFAIL" if auto_fail else ("HIT" if hit else "MISS"))])
	return {"die": die, "total": total, "crit": crit, "auto_fail": auto_fail, "hit": hit}


## Saving throw vs DC. Nat 1: auto-fail. Nat 20: auto-success.
## Returns {"die", "total", "auto_fail", "success"}.
static func save_roll(save_bonus: int, dc: int, adv_state := NORMAL) -> Dictionary:
	var die := _d20_with(adv_state)
	var total := die + save_bonus
	var auto_fail := die == 1
	var success: bool = die == 20 or (not auto_fail and total >= dc)
	if debug:
		print("d20: %d %s%d = %d vs DC %d %s" % [die,
			["(dis) ", "", "(adv) "][adv_state + 1],
			save_bonus, total, dc,
			"SUCCESS" if die == 20 else ("AUTOFAIL" if auto_fail else ("SUCCESS" if success else "FAIL"))])
	return {"die": die, "total": total, "auto_fail": auto_fail, "success": success}


static func _d20_with(adv_state: int) -> int:
	if adv_state == NORMAL:
		return d20()
	var a := d20()
	var b := d20()
	return maxi(a, b) if adv_state == ADV else mini(a, b)


## Human-readable formula: describe(2, 4, 2) -> "2d4+2", describe(1, 8, 0, "STR") -> "1d8+STR"
static func describe(dice_count: int, sides: int, flat := 0, stat_label := "") -> String:
	var parts: Array[String] = []
	if dice_count > 0 and sides > 0:
		parts.append("%dd%d" % [dice_count, sides])
	if flat != 0:
		parts.append("%+d" % flat)
	if stat_label != "":
		parts.append("+%s" % stat_label)
	return "".join(parts)
