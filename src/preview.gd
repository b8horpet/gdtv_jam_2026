class_name Preview
extends Control

var piece : TetrisPiece = null

const PIECE_DISPLAY_OFF : Dictionary[String, Vector2] = {
	'I': Vector2(10,80),
	'S': Vector2(10,80),
	'Z': Vector2(10,80),
	'L': Vector2(10,80),
	'J': Vector2(10,80),
	'T': Vector2(10,80),
	'O': Vector2(30,80),
}

func display_piece(letter: String) -> void:
	if piece != null:
		$center.remove_child(piece)
		piece.queue_free()
	piece = TetrisPiece.from_letter(letter)
	piece.rotate_dir(Common.ROT.CW)
	piece.position = PIECE_DISPLAY_OFF[letter] + piece.rot_point * -TetrisTile.TILE_SIZE
	$center.add_child(piece)
