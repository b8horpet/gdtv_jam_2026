class_name Source
extends Node2D

@onready var tile : TetrisTile = $tile
const CHARGE_COLORS : Array[Color] = [
	Color.MAGENTA,
	Color.CYAN,
]

var charge := 0

func _ready() -> void:
	tile.charge=charge
	var dir := Vector2i.RIGHT
	for i in range(4):
		dir=Common.rotated_v2i(dir, Common.ROT.CCW)
		tile.add_empty_conn(dir)
