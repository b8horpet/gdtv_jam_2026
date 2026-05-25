class_name Game
extends Control

const src_scene := preload("res://src/source.tscn")

@onready var playfield : PlayField = $PlayField
var bag : Array[String] = []

var tutorial = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if tutorial == null:
		playfield.game_lost.connect(_on_game_lost)
		playfield.game_restart.connect(_on_game_restart)
		playfield.piece_eaten.connect(_on_piece_eaten)
		playfield.path_eliminated.connect(_on_sources_connected)
		playfield.row_eliminated.connect(_on_rows_cleared)
		_on_sources_connected(0)
		_on_piece_eaten()
		return
	print("TUTORIAL MODE")
	tutorial.connect_signals(playfield)
	add_child(tutorial)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_released("ui_cancel"):
		get_tree().change_scene_to_file("res://src/menu.tscn")


func _on_piece_eaten() -> void:
	if bag.size() < 2:
		var next_bag := TetrisPiece.SHAPE_INDICES.keys()
		next_bag.shuffle()
		bag.append_array(next_bag)
	var letter := bag.pop_front() as String
	var piece = TetrisPiece.from_letter(letter)
	#var piece = TetrisPiece.from_letter("O")
	playfield.add_piece(piece, TetrisPiece.SPAWN_OFFSET[letter])
	$Preview.display_piece(bag[0])

func _on_sources_connected(num: int) -> void:
	if num >= 10:
		$Score.add_score((((num-10)**2)+10)*100*playfield.source_row)
	for i in range(2):
		var src : Source = src_scene.instantiate()
		src.charge=i+1
		playfield.add_source(src)
	playfield.source_row+=1

func _on_game_lost() -> void:
	print("GAME LOST")
	$GameOver.visible=true
	var t := Timer.new()
	t.ignore_time_scale=true
	t.timeout.connect(get_tree().reload_current_scene)
	add_child(t)
	t.start(3.0)

func _on_game_restart() -> void:
	get_tree().reload_current_scene()

func _on_rows_cleared(num: int) -> void:
	if num > 0:
		$Score.add_score(((num**2))*10)
