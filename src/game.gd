class_name Game
extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var piece = TetrisPiece.new('L')
	$PlayField.add_child(piece)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
