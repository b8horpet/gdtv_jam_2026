class_name TetrisTile
extends Node2D


var connections : Dictionary[Vector2i, TetrisTile]= {}

func _init() -> void:
	print_debug("TetrisTile init")
