class_name ClassDef
extends Resource
## A playable class: identity + the knobs that flavor its abilities.

@export var id := ""
@export var display_name := ""
@export var hit_die := 8                    # flavor/HP curve
@export var casting_stat := ""              # "" = not a caster; else "CHA"/"MAG"/...
@export_multiline var description := ""

@export_group("Progression (dormant until the subclass tree)")
@export var points_per_level := 1           # class points granted per level
@export var subclass_branches: Array[String] = []
