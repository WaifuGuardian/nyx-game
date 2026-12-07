class_name AbilityDef
extends Resource
## One row per ability: maneuvers, cantrips, spells. Data only — the resolver reads this.

@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export_enum("maneuver", "spell") var ability_type := "maneuver"
@export var classes: Array[String] = []       # [] = anyone; ["bard"] etc.
@export var spell_level := 0                  # 0 = cantrip (spells only)

@export_group("Presentation")
@export var icon: Texture2D
@export var color := Color.WHITE 

@export_group("Costs")
@export var mana_cost := 0
@export var stamina_cost := 0
@export var cooldown := 0                     # turns

@export_group("Delivery")
@export_enum("melee", "ranged", "aoe_adjacent", "heal", "self") var delivery := "melee"
@export var range_tiles := 1                  # ranged line length
@export var attacks := 1                      # multi-attack (flurry-style)
@export_enum("STR", "DEX", "PER", "WIL", "MAG", "LUCK", "CHA", "CON") var attack_stat := "STR"
@export_enum("weapon", "ability") var damage_source := "ability"

@export_group("Damage")
@export var dice_count := 0
@export var die_size := 0
@export var flat_bonus := 0
@export var scaling_stat := ""                # "" = no extra scaling; else "STR"/"CHA"/...
@export var bonus_dice_count := 0             # the rider: spellblade's elemental bite
@export var bonus_die_size := 0
@export var bonus_stat := ""
@export var damage_type := "physical"

@export_group("Saving throws")
@export var save_dc_stat := ""              # caster's stat for the DC ("" = no save, attack-based)
@export var save_target_stat := ""          # defender's stat rolled against the DC
@export var save_half := true 

@export_group("Status (dormant until the status-effects session)")
@export var applies_status := ""
@export var status_turns := 0
@export var status_dice_count := 0
@export var status_die_size := 6
@export var status_scaling_stat := ""
@export var status_on_self := false
@export var status_flat := 0
