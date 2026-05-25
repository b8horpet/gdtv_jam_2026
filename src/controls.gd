class_name Controls
extends Container

var input_map : Dictionary = {}
const actions : Array[String] = [
	"move_left",
	"move_right",
	"turn_cw",
	"turn_ccw",
	"drop_piece",
	"restart_game",
]
const human_readable : Dictionary[String, String] = {
	"move_left": "Move Left",
	"move_right": "Move Right",
	"turn_cw": "Turn Clockwise",
	"turn_ccw": "Turn Counter-Clockwise",
	"drop_piece": "Drop Piece",
	"restart_game": "Restart Level",
}

func _ready() -> void:
	for a in actions:
		var events := InputMap.action_get_events(a)
		input_map[a] = events 
		var label := Label.new()
		label.text=human_readable[a]+':'
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		$grid.add_child(label)
		var ev1 := Label.new()
		ev1.text = events[0].as_text().replace(" - Physical","") if events.size() > 0 else "<UNASSIGNED>"
		ev1.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		$grid.add_child(ev1)
		var ev2 := Label.new()
		ev2.text = events[1].as_text().replace(" - Physical","") if events.size() > 1 else "<UNASSIGNED>"
		ev2.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		$grid.add_child(ev2)

func _on_back() -> void:
	get_tree().change_scene_to_file("res://src/menu.tscn")
