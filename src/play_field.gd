class_name PlayField
extends Node2D

var spawn_row := 22
const TILESIZE := 40
const WIDTH := 10
const HEIGHT := 20
const TOPLEFT := Vector2(WIDTH,HEIGHT) * (-TILESIZE/2)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_row=15
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_piece(piece: TetrisPiece) -> void:
	piece.position=rowcol2pos(3, spawn_row)
	#spawn_row-=3
	self.add_child(piece)

static func rowcol2pos(col: int, row: int) -> Vector2:
	return TOPLEFT+Vector2(col,HEIGHT-row)*TILESIZE
