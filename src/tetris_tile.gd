class_name TetrisTile
extends Node2D

var connections :Array[TetrisTile]= []

func _init() -> void:
	print_debug("TetrisTile init")
