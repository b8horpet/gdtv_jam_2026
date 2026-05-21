class_name TetrisPiece
extends Node2D

const tile_scene := preload("res://src/tetris_tile.tscn")

class DIR:
	const LEFT  := Vector2i(-1,0)
	const RIGHT := Vector2i(1,0)
	const UP    := Vector2i(0,-1)
	const DOWN  := Vector2i(0,1)
	static func valid(d: Vector2i) -> bool:
		var d0 = absi(d[0])
		var d1 = absi(d[1])
		return (d0 in [0,1]) and (d1 in [0,1]) and (d0+d1 == 1)

class TetrisShape:
	var tiles : Array[Vector2i]
	var rot_point: Vector2
	func _init(
			d1: Vector2i,
			d2: Vector2i,
			d3: Vector2i,
		) -> void:
		#assert(DIR.valid(d1))
		#assert(DIR.valid(d2))
		#assert(DIR.valid(d3))
		var s0:=Vector2i(0,0)
		var s1:=s0+d1
		var s2:=s1+d2
		var s3:=s2+d3
		tiles=[s0,s1,s2,s3]
		self.rot_point = Vector2()

var tiles : Dictionary[Vector2i, TetrisTile] = {}
var SHAPES : Array[TetrisShape] = [
	TetrisShape.new(DIR.RIGHT, DIR.RIGHT, DIR.RIGHT), # I
	TetrisShape.new(DIR.RIGHT, DIR.RIGHT, DIR.UP), # L
	TetrisShape.new(DIR.DOWN, DIR.RIGHT, DIR.RIGHT), # J
	TetrisShape.new(DIR.RIGHT, DIR.UP, DIR.RIGHT), # S
	TetrisShape.new(DIR.RIGHT, DIR.DOWN, DIR.RIGHT), # Z
	TetrisShape.new(DIR.RIGHT, DIR.RIGHT, DIR.LEFT+DIR.UP), # T
	TetrisShape.new(DIR.RIGHT, DIR.DOWN, DIR.LEFT), # O
]
const SHAPE_NAMES_DEBUG : Array[String] = [
	'I', 'L', 'J', 'S', 'Z', 'T', 'O',
]

const SHAPE_INDICES : Dictionary[String, int] = {
	'I': 0,
	'L': 1,
	'J': 2,
	'S': 3,
	'Z': 4,
	'T': 5,
	'O': 6,
}

func _init(shape: String) -> void:
	assert(shape in SHAPE_INDICES)
	var shapeIdx := SHAPE_INDICES[shape]
	assert(shapeIdx >= 0 and shapeIdx < SHAPES.size())
	print_debug("TetrisPiece ", shape, " init")
	var s = SHAPES[shapeIdx].tiles
	for t in s:
		var tile:=tile_scene.instantiate()
		self.tiles[t]=tile
		self.add_child(tile)
		set_tile_pos(t)
	assert(tiles.size() == 4)

func set_tile_pos(t: Vector2i) -> void:
	assert(t in self.tiles)
	self.tiles[t].position=t*40

func fix_tiles() -> void:
	for t in self.tiles:
		set_tile_pos(t)

func rotate_cw() -> void:
	var new_tiles : Dictionary[Vector2i, TetrisTile]= {}
	for t in self.tiles:
		var tr=Common.rotate_v2i_cw(t)
		new_tiles[tr] = self.tiles[t]
	self.tiles=new_tiles
	self.fix_tiles()

func rotate_ccw() -> void:
	pass
