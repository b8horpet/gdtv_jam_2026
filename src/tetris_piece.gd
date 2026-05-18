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

var tiles : Dictionary[Vector2i, TetrisTile] = {}
var SHAPES : Array[TetrisShape] = [
	TetrisShape.new(DIR.RIGHT, DIR.RIGHT, DIR.RIGHT), # I
	TetrisShape.new(DIR.RIGHT, DIR.RIGHT, DIR.UP), # L
	TetrisShape.new(DIR.RIGHT, DIR.RIGHT, DIR.DOWN), # J
	TetrisShape.new(DIR.RIGHT, DIR.UP, DIR.RIGHT), # S
	TetrisShape.new(DIR.RIGHT, DIR.DOWN, DIR.RIGHT), # Z
	TetrisShape.new(DIR.RIGHT, DIR.RIGHT, DIR.LEFT+DIR.DOWN), # T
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
	print_debug("TetrisPiece ", SHAPE_NAMES_DEBUG[shapeIdx], " init")
	var s = SHAPES[shapeIdx].tiles
	for t in s:
		print_debug(t)
		var tile:=tile_scene.instantiate()
		self.tiles[t]=tile
		tile.position=t*40
		self.add_child(tile)
	assert(tiles.size() == 4)
	
