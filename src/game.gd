class_name Game
extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#for letter in TetrisPiece.SHAPE_NAMES_DEBUG:
	#	var piece = TetrisPiece.new(letter)
	#	$PlayField.add_piece(piece)
	for i in range(3,4):
		var piece = TetrisPiece.new("L")
		for j in range(i):
			piece.rotate_cw()
		$PlayField.add_piece(piece)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
