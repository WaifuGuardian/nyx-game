extends Node
## Dev-only dice verification. Run with F6, read the Output panel.
## Distribution should be roughly ~500 per face; hit rate ~650/1000.

func _ready() -> void:
	DiceSystem.rng.seed = 12345

	print("=== d20 distribution, 10,000 rolls (expect ~500 each) ===")
	var counts := {}
	for face in range(1, 21):
		counts[face] = 0
	for i in 10000:
		counts[DiceSystem.d20()] += 1
	for face in range(1, 21):
		print("  %2d: %5d" % [face, counts[face]])

	print("=== attack: +5 vs AC 13, 1,000 rolls (expect ~650 hits) ===")
	var hits := 0
	var crits := 0
	var fails := 0
	for i in 1000:
		var r := DiceSystem.attack_roll(5, 13)
		if r.hit:
			hits += 1
		if r.crit:
			crits += 1
		if r.auto_fail:
			fails += 1
	print("  hits %d, crits %d, nat-1 fails %d" % [hits, crits, fails])

	print("=== advantage/disadvantage: +5 vs AC 13, 1,000 each ===")
	var adv := 0
	var dis := 0
	for i in 1000:
		if DiceSystem.attack_roll(5, 13, DiceSystem.ADV).hit:
			adv += 1
		if DiceSystem.attack_roll(5, 13, DiceSystem.DIS).hit:
			dis += 1
	print("  adv %d, dis %d, normal was %d" % [adv, dis, hits])

	print("=== formulas ===")
	print("  ", DiceSystem.describe(2, 4, 2))          # 2d4+2
	print("  ", DiceSystem.describe(1, 8, 0, "STR"))   # 1d8+STR
	print("  ability_mod: 8->", DiceSystem.ability_mod(8), "  10->", DiceSystem.ability_mod(10), "  20->", DiceSystem.ability_mod(20))

	print("=== roll(2,4,2) twenty times ===")
	var rolls := []
	for i in 20:
		rolls.append(DiceSystem.roll(2, 4, 2))
	print("  ", rolls)
	
	print("=== crit window: +3 bonus vs AC 99, crit_from 18 ===")
	var crits18 := 0
	for i in 1000:
		if DiceSystem.attack_roll(3, 99, DiceSystem.NORMAL, 18).crit:
			crits18 += 1
	print("  crits %d / 1000 (expect ~150)" % crits18)
