class_name PlayField
extends Node2D

var spawn_row := 22
const TILESIZE := 40
const WIDTH := 10
const HEIGHT := 20
const TOPLEFT := Vector2(WIDTH,HEIGHT) * (-TILESIZE/2)

var descent_speed := 0.2
var descent_time := descent_speed
var grid : Dictionary[Vector2i, TetrisTile]
var piece : TetrisPiece
const DOWNSTEP = Vector2(0,TILESIZE)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grid = {}
	piece = null

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	descent_time -= delta
	if descent_time <= 0:
		descent_time += descent_speed
		movedown_piece()

func add_piece(_piece: TetrisPiece) -> void:
	piece = _piece
	piece.position=grid2pos(Vector2i(3, spawn_row))
	#spawn_row-=3
	self.add_child(piece)

func movedown_piece() -> void:
	if piece == null:
		return
	if self.piece_collides(piece, Vector2i(0,-1)):
		#todo get tiles from piece and add to the grid
		eat_piece()
	else:
		piece.position += DOWNSTEP

func piece_collides(p: TetrisPiece, offset: Vector2i = Vector2i()) -> bool:
	if p == null:
		return false
	var piece_offset := pos2grid(p.position) + offset
	for t in p.tiles:
		var tg:=tileflip(t)+piece_offset
		#todo check grid overlap
		if tg in grid:
			return true
		if tg.y <= 0:
			return true
	return false

static func tileflip(tilepos: Vector2i) -> Vector2i:
	return Vector2i(tilepos.x,-tilepos.y)

static func grid2pos(gridpos: Vector2i) -> Vector2:
	return TOPLEFT+Vector2(gridpos.x,HEIGHT-gridpos.y)*TILESIZE

static func pos2grid(pos: Vector2) -> Vector2i:
	var p = (pos - TOPLEFT) / TILESIZE
	assert(p.is_equal_approx(p.floor()))
	return Vector2i(p.x, HEIGHT-p.y)

func eat_piece() -> void:
	print_debug("eat piece")
	if piece == null:
		return
	self.remove_child(piece)
	var piece_offset := pos2grid(piece.position)
	print_debug(piece.position,piece_offset)
	for t in piece.tiles:
		var tg := tileflip(t) + piece_offset
		assert(tg not in self.grid)
		var tile := piece.tiles[t]
		piece.remove_child(tile)
		tile.position = grid2pos(tg)
		print_debug(t, tg, tile.position)
		self.grid[tg]=tile
		self.add_child(tile)
	piece=null
	piece_eaten.emit()

signal piece_eaten
