class_name TetrisTile
extends Node2D


var connections : Dictionary[int, TetrisTile]= {}

func _init() -> void:
	print_debug("TetrisTile init")
