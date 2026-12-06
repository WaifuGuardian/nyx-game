class_name InventorySystem
extends RefCounted
## The doorman: ALL inventory & equipment mutation flows through here.
## Emits game.inventory_changed / equipment_changed / hotbar_changed.

static func gain(game: GameState, item: Item) -> bool:
	var p := game.player
	if item.stackable():
		for it in p.inventory:
			if it.id == item.id and it.quality == item.quality:
				it.count += item.count
				game.post_message("You pick up the %s. (x%d)" % [item.display_name(), it.count])
				_bind(game, item.id)
				game.inventory_changed.emit()
				return true
	if p.carry_weight() + item.weight() > p.carry_capacity():
		game.post_message("Too heavy to carry the %s." % item.display_name())
		return false
	if p.inventory.size() >= Player.MAX_INVENTORY:
		game.post_message("Your pack is full.")
		return false
	p.inventory.append(item)
	game.post_message("You pick up the %s." % item.display_name())
	_bind(game, item.id)
	game.inventory_changed.emit()
	return true


static func drop(game: GameState, pack_index: int) -> void:
	var p := game.player
	if not is_instance_valid(p) or not p.alive:
		return
	if pack_index < 0 or pack_index >= p.inventory.size():
		return
	if game.ground_items.has(p.grid_pos):
		game.post_message("No room to drop that here.")
		return
	var item: Item = p.inventory[pack_index]
	var g := GroundItem.new()
	g.item = item
	g.grid_pos = p.grid_pos
	game.ground_items[p.grid_pos] = g
	game.add_child(g)
	p.inventory.remove_at(pack_index)
	game.post_message("You drop the %s." % item.display_name())
	game.inventory_changed.emit()


static func equip(game: GameState, pack_index: int, slot: String) -> void:
	var p := game.player
	if pack_index < 0 or pack_index >= p.inventory.size():
		return
	var item: Item = p.inventory[pack_index]
	if String(item.def.slot) != slot:
		game.post_message("That doesn't go in the %s slot." % slot)
		return
	var old: Item = p.equipped.get(slot)
	p.equipped[slot] = item
	if old != null:
		p.inventory[pack_index] = old
	else:
		p.inventory.remove_at(pack_index)
	game.post_message("You equip the %s." % item.display_name())
	_bind(game, item.id)
	game.equipment_changed.emit()
	game.inventory_changed.emit()


static func unequip(game: GameState, slot: String) -> void:
	var p := game.player
	var it: Item = p.equipped.get(slot)
	if it == null:
		return
	if p.inventory.size() >= Player.MAX_INVENTORY:
		game.post_message("Your pack is full — can't unequip.")
		return
	p.equipped.erase(slot)
	p.inventory.append(it)
	game.post_message("You unequip the %s." % it.display_name())
	_bind(game, it.id)
	game.equipment_changed.emit()
	game.inventory_changed.emit()


## Auto-bind an item id to the first empty hotbar slot.
static func _bind(game: GameState, id: String) -> void:
	for slot in game.player.hotbar:
		if slot["kind"] == "item" and slot["id"] == id:
			return
	for i in game.player.hotbar.size():
		if game.player.hotbar[i]["kind"] == "none":
			game.player.hotbar[i] = {"kind": "item", "id": id}
			game.hotbar_changed.emit()
			return
