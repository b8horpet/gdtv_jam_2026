class_name TetrisTile
extends Node2D


var connections : Dictionary[Vector2i, TetrisTile]= {}


func _init() -> void:
	print_debug("TetrisTile init")
	var dummy := Vector2(1,0) # x

func set_color(color: Color) -> void:
	$background.self_modulate=color

func rotate_cw() -> void:
	self.rotate_dir(Common.ROT.CW)

func rotate_ccw() -> void:
	self.rotate_dir(Common.ROT.CCW)

func rotate_dir(dir: Common.ROT) -> void:
	# TODO
	pass
