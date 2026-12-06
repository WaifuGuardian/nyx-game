extends Control
## Live view: doll layers mirror equipped state; inventory grid mirrors the pack.
## Reacts to state signals — never reads UI, never mutates state.

const LAYER_SLOTS := {10: "legs", 30: "chest"}   # doll layer number -> slot id

@onready var _layers := {
	10: $Row/DollZone/DollLayer10,
	30: $Row/DollZone/DollLayer30,
}
@onready var _grid: GridContainer = $Row/RightCol/InvGrid
@onready var _mini: PanelContainer = $Row/RightCol/MiniStats

func _ready() -> void:
	Game.inventory_changed.connect(_refresh)
	Game.equipment_changed.connect(_refresh)
	while _grid.get_child_count() < Player.MAX_INVENTORY:
		_grid.add_child(PackItemView.new())
	_refresh()
	Game.stats_changed.connect(_refresh_ministats)
	Game.time_passed.connect(_refresh_ministats)


func _refresh() -> void:
	if not is_instance_valid(Game.player):
		return
	# doll layers
	for layer_num in LAYER_SLOTS:
		var it: Item = Game.player.equipped.get(LAYER_SLOTS[layer_num])
		_layers[layer_num].texture = it.def.doll_layer if it != null else null
	# slots
	for slot_view in find_children("*", "EquipSlot", true, false):
		slot_view.refresh()
	# inventory
	var views := _grid.get_children()
	for i in views.size():
		views[i].set_entry(Game.player.inventory[i] if i < Game.player.inventory.size() else null, i)
	_refresh_ministats()

func _refresh_ministats(_minutes := 0) -> void:
	if not is_instance_valid(Game.player):
		return
	var p: Player = Game.player
	var lines := [
		"%s — HP %d/%d" % [p.display_name, p.hp, p.max_hp()],
		"Hunger %d (%s)" % [int(p.hunger), p.hunger_stage()],
		"AC %d" % p.armor_class(),
		"Day %d, %s" % [Game.day, Game.clock_text()],
		"Gold %d" % p.gold,
	]
	var labels := _mini.find_children("*", "Label", true, false)
	for i in mini(labels.size(), lines.size()):
		labels[i].text = lines[i]
