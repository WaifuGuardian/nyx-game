extends Control
## Attributes with help tooltips + derived combat stats.

const ATTR_ORDER: Array[String] = ["STR", "CON", "DEX", "PER", "WIL", "MAG", "LUCK", "CHA"]
const ATTR_NAMES := {"STR": "Strength", "CON": "Constitution", "DEX": "Dexterity",
	"PER": "Perception", "WIL": "Will", "MAG": "Magic", "LUCK": "Luck", "CHA": "Charisma"}
const ATTR_HELP := {
	"STR": "Strength — melee damage and carry capacity. Every 4 points: +1 attack power.",
	"CON": "Constitution — health, stamina, and toughness. Every point: +2 max HP. Every 5: +1 defense.",
	"DEX": "Dexterity — accuracy, evasion, and turn speed. Faster hands, harder to hit.",
	"PER": "Perception — sight radius, spotting, and ranged aim (when ranged arrives).",
	"WIL": "Will — mana pool and resistance to mental effects. Every point: +2 max mana.",
	"MAG": "Magic — spell power and what spells you can cast. (Spells coming soon.)",
	"LUCK": "Luck — critical hit chance and loot fortune. Every 3 points: +1% crit.",
	"CHA": "Charisma — flirting, bartering, recruitment, and first impressions.",
}

@onready var _attr_box: VBoxContainer = $HBox/AttrBox
@onready var _derived: Label = $HBox/DerivedBox/DerivedLabel
var _rows: Array[Label] = []


func _ready() -> void:
	_build_attr_rows()
	Game.inventory_changed.connect(refresh)
	Game.equipment_changed.connect(refresh)
	Game.stats_changed.connect(refresh)


func _build_attr_rows() -> void:
	for key in ATTR_ORDER:
		var row := Label.new()
		row.text = "%s  —" % ATTR_NAMES[key]      # placeholder until first refresh
		row.tooltip_text = ATTR_HELP[key]
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		_attr_box.add_child(row)
		_rows.append(row)


func refresh(_source: Variant = null) -> void:
	if not is_instance_valid(Game.player):
		return
	for i in ATTR_ORDER.size():
		_rows[i].text = "%s  %d" % [ATTR_NAMES[ATTR_ORDER[i]], Game.player.attributes[ATTR_ORDER[i]]]
	_derived.text = "ATK  %d\nAC  %d\nProf  %d\nCrit  %d-20\nCarry  %d / %d\nGold  %d" % [
		Game.player.attack_bonus(), Game.player.armor_class(), Game.player.proficiency(),
		Game.player.crit_from(), int(Game.player.carry_weight()),
		Game.player.carry_capacity(), Game.player.gold]
