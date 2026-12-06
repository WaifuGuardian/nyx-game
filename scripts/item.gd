class_name Item
extends RefCounted

var id := ""
var def: ItemDef = null
var quality := 2   # index into ItemDB.QUALITY_NAMES
var count := 1


func display_name() -> String:
	if def.kind == "weapon" or def.kind == "armor":
		return "%s %s" % [ItemDB.QUALITY_NAMES[quality], def.display_name]
	return def.display_name


func tooltip_text() -> String:
	var lines: Array[String] = []
	lines.append(display_name())
	lines.append("Quality: %s" % ItemDB.QUALITY_NAMES[quality])
	match def.kind:
		"potion":
			lines.append("Heals %d HP on drink." % def.heal)
		"food":
			lines.append("Restores %d nutrition." % def.nutrition)
		"weapon":
			lines.append("Attack +%d" % scaled_atk())
		"armor":
			lines.append("Defense +%d" % scaled_armor())
		"scroll":
			lines.append("Cast power %d." % scaled_power())
		"supply":
			lines.append("Consumed by resting.")
		"material":
			lines.append("Raw material. Sell or craft.")
	lines.append("Weight: %.1f   Value: %d g" % [weight(), value()])
	return "\n".join(lines)


func scaled_atk() -> int:
	return int(def.atk * ItemDB.QUALITY_MULT[quality])


func scaled_armor() -> int:
	return int(def.armor * ItemDB.QUALITY_MULT[quality])


func scaled_power() -> int:
	return int(def.power * ItemDB.QUALITY_MULT[quality])


func value() -> int:
	return int(def.value * ItemDB.QUALITY_MULT[quality])


func weight() -> float:
	return def.weight * count


func stackable() -> bool:
	return def.stackable


func color() -> Color:
	return def.color
