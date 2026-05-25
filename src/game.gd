class_name Game
extends Control

const src_scene := preload("res://src/source.tscn")

@onready var playfield : PlayField = $PlayField
var bag : Array[String] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	playfield.piece_eaten.connect(_on_piece_eaten)
	playfield.game_lost.connect(_on_game_lost)
	playfield.path_eliminated.connect(_on_sources_connected)
	_on_sources_connected()
	_on_piece_eaten()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_piece_eaten() -> void:
	if bag.is_empty():
		bag.append_array(TetrisPiece.SHAPE_INDICES.keys())
		bag.shuffle()
	var piece = TetrisPiece.from_letter(bag.pop_back())
	#var piece = TetrisPiece.from_letter("O")
	playfield.add_piece(piece)

func _on_sources_connected() -> void:
	for i in range(2):
		var src : Source = src_scene.instantiate()
		src.charge=i+1
		playfield.add_source(src)
	playfield.source_row+=1

func _on_game_lost() -> void:
	print("GAME LOST")
	var t := Timer.new()
	t.ignore_time_scale=true
	t.timeout.connect(get_tree().quit)
	add_child(t)
	t.start(3.0)
