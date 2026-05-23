class_name Source
extends Node2D

func setup(grid_pos: Vector2i) -> void:
	var dir := Vector2i.RIGHT
	for i in range(4):
		$tile.add_empty_conn(dir)
		dir=Common.rotated_v2i(dir, Common.ROT.CCW)
