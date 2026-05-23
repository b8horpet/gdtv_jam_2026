class_name Game
extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlayField.piece_eaten.connect(_on_piece_eaten)
	$PlayField.game_lost.connect(_on_game_lost)
	_on_piece_eaten()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_piece_eaten() -> void:
	var piece = TetrisPiece.from_letter(TetrisPiece.SHAPE_INDICES.keys().pick_random())
	#var piece = TetrisPiece.from_letter("L")
	$PlayField.add_piece(piece)

func _on_game_lost() -> void:
	print("GAME LOST")
	var t := Timer.new()
	t.ignore_time_scale=true
	t.timeout.connect(get_tree().quit)
	add_child(t)
	t.start(3.0)
