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
const DOWNSTEP := Vector2(0,TILESIZE)
const RIGHTSTEP := Vector2(TILESIZE,0)
const LEFTSTEP := Vector2(-TILESIZE,0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grid = {}
	piece = null

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var r = [-1,0,1].pick_random()
	if r > 0:
		try_movement([-1,1].pick_random())
	elif r < 0:
		try_rotation([Common.ROT.CW, Common.ROT.CCW].pick_random())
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

func try_rotation(dir: Common.ROT) -> bool:
	if piece == null:
		return false
	var shape := piece.get_shape()
	var pos := pos2grid(piece.position)
	var offset := Vector2i(0,0)
	shape.rotate_dir(dir)
	if not shape_collides(shape, pos+offset):
		piece.rotate_dir(dir)
		return true
	return false

func try_movement(dir_x: int) -> bool:
	assert(dir_x in [1,-1])
	if piece == null:
		return false
	var shape := piece.get_shape()
	var pos := pos2grid(piece.position)
	var offset := Vector2i(dir_x, 0)
	if not shape_collides(shape, pos+offset):
		piece.move_grid(RIGHTSTEP*dir_x)
		return true
	return false


func piece_collides(p: TetrisPiece, offset: Vector2i = Vector2i()) -> bool:
	if p == null:
		return false
	var piece_offset := pos2grid(p.position) + offset
	return shape_collides(piece.get_shape(), piece_offset)
	#for t in p.tiles:
		#var tg:=tileflip(t)+piece_offset
		##todo check grid overlap
		#if tg in grid:
			#return true
		#if tg.y <= 0:
			#return true
	#return false

func shape_collides(shape: TetrisPiece.TetrisShape, offset: Vector2i) -> bool:
	for t in shape.tiles:
		var tg:=tileflip(t)+offset
		# colliding with grid
		if tg in grid:
			return true
		# colliding with floor
		if tg.y <= 0:
			return true
		if tg.x <= 0 or tg.x >= WIDTH:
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
