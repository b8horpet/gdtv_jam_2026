class_name Tutorial
extends Container

var game : Game = null
var state := 0
var label := Label.new()

func set_game(g: Game) -> void:
	game=g
	connect_signals(game.playfield)
	self.add_child(label)
	label.visible=false
	game.add_child(self)
	var tui := TutorialInputHandler.new()
	tui.tutorial=self
	game.playfield.remove_child(game.playfield.input_handler)
	game.playfield.input_handler=tui
	game.playfield.add_child(tui)

func connect_signals(playfield: PlayField) -> void:
	playfield.game_lost.connect(_on_game_lost)
	playfield.game_restart.connect(_on_game_restart)
	playfield.piece_eaten.connect(_on_piece_eaten)
	playfield.path_eliminated.connect(_on_sources_connected)
	playfield.row_eliminated.connect(_on_rows_cleared)
	_on_sources_connected(0)
	_on_piece_eaten()

func _on_game_lost() -> void:
	pass

func _on_game_restart() -> void:
	pass

func _on_piece_eaten() -> void:
	match state:
		2:
			state+=1
			label.text="When the ends touch, they connect"
			label.position=Vector2(-200,400)
			label.visible=true
		4:
			state+=1
			label.visible=false
			var piece := TetrisPiece.from_letter("L")
			game.playfield.add_piece(piece, Vector2i(1,-18))
		5:
			state+=1
			label.text="Now they form a full connection"
			label.position=Vector2(-200,300)
			label.visible=true




func _on_sources_connected(num: int) -> void:
	pass

func _on_rows_cleared(num: int) -> void:
	pass

func something_pressed(tui: TutorialInputHandler) -> void:
	match state:
		0:
			game._on_sources_connected(0)
			label.text="These are the sources\nthey spawn next to the playfield"
			label.position=Vector2(-200,400)
			label.visible=true
		1:
			var piece := TetrisPiece.from_letter("I")
			game.playfield.add_piece(piece, Vector2i(-3,-18))
			label.text="This is a regular TETRIS piece"
			label.position=Vector2(-200,200)
			label.visible=true
		3:
			var piece := TetrisPiece.from_letter("J")
			game.playfield.add_piece(piece, Vector2i(4,-18))
			label.text="They keep falling into place"
			label.position=Vector2(-200,200)
			label.visible=true
		6:
			game._on_rows_cleared(12)
			label.text="The connected path is cleared, and they are scored"
			label.position=Vector2(-200,-400)
			label.visible=true
		7:
			label.text="Regular TETRIS rules apply\nThis way rows can be cleared for less points\nOr just to make way to the connections"
			label.position=Vector2(-200,0)
			label.visible=true
		8:
			label.text="Tutorial is over\nPress any key to go back to the menu"
			label.position=Vector2(-200,0)
			label.visible=true
		9:
			get_tree().change_scene_to_file("res://src/menu.tscn")
		_:
			
			state-=1
	state+=1

class TutorialInputHandler extends Node:
	var tutorial : Tutorial = null
	var something_pressed := false
	var curr_input := InputHandler.InputState.new()
	func get_input_state() -> InputHandler.InputState:
		var ret = curr_input.clone()
		return ret

	func _process(delta: float) -> void:
		if something_pressed:
			something_pressed=false
			if tutorial != null:
				tutorial.something_pressed(self)

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_type() and event.is_released():
			something_pressed=true
