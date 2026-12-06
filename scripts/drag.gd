class_name Drag
extends RefCounted
## Unified drag payload convention: every drag is {"src": Drag.X, "index": int}.
## New drag surfaces (shop, spellbook, party) add a constant here and nothing else.

const PACK := "pack"        # index into player.inventory
const HOTBAR := "hotbar"    # index into player.hotbar
const EQUIP := "equip"      # future: dragging equipped gear
const SHOP := "shop"        # future: shop drag

## Colored square preview for drags until real icons exist.
static func preview_color(c: Color) -> Control:
	var r := ColorRect.new()
	r.color = c
	r.custom_minimum_size = Vector2(40, 40)
	return r
