class_name ItemDef
extends Resource

@export var id: String
@export var display_name: String
@export_enum("head", "face", "ears", "neck", "chest", "arms",
			 "hands", "belt", "legs", "feet",
			 "mainhand", "offhand", "ring") var slot := "chest"
@export var doll_layer := 0
@export var doll_texture: Texture2D
@export var weight := 0.0
@export var renders_on_doll := true
