class_name Game
extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlayField.piece_eaten.connect(_on_piece_eaten)
	_on_piece_eaten()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_piece_eaten() -> void:
	var piece = TetrisPiece.from_letter(TetrisPiece.SHAPE_INDICES.keys().pick_random())
	#var piece = TetrisPiece.from_letter("I")
	#piece.rotate_ccw()
	#piece.rotate_ccw()
	$PlayField.add_piece(piece)
