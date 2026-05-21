class_name TetrisTile
extends Node2D


var connections : Dictionary[Vector2i, TetrisTile]= {}


func _init() -> void:
	print_debug("TetrisTile init")
	var dummy := Vector2(1,0) # x

func rotate_cw() -> void:
	pass

func rotate_ccw() -> void:
	pass
