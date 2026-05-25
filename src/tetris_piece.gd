class_name TetrisPiece
extends Node2D

const tile_scene := preload("res://src/tetris_tile.tscn")

class TetrisShape:
	var tiles : Array[Vector2i]
	var rot_point: Vector2
	var color: Color = Color.WHITE
	static func from_dirs(
			d1: Vector2i,
			d2: Vector2i,
			d3: Vector2i,
			center: Vector2,
		) -> TetrisShape:
		var shape = TetrisShape.new()
		#assert(DIR.valid(d1))
		#assert(DIR.valid(d2))
		#assert(DIR.valid(d3))
		var s0:=Vector2i(0,0)
		var s1:=s0+d1
		var s2:=s1+d2
		var s3:=s2+d3
		shape.tiles = [s0,s1,s2,s3] as Array[Vector2i]
		shape.rot_point = center
		return shape
	func rotate_dir(dir: Common.ROT) -> void:
		var new_tiles : Array[Vector2i] = []
		var new_rot_point := Common.rotated_v2(rot_point,dir)
		var shift : Vector2 = self.rot_point-new_rot_point
		assert(shift.is_equal_approx(shift.floor()))
		var shift_i := shift as Vector2i
		for t in self.tiles:
			var t_r := Common.rotated_v2i(t, dir)+shift_i
			new_tiles.append(t_r)
		self.tiles=new_tiles


var tiles : Dictionary[Vector2i, TetrisTile] = {}
var rot_point : Vector2
var rot_state := 0
var kick : Array[Array]

static var SHAPES : Array[TetrisShape] = [
	TetrisShape.from_dirs(Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2(1.5, 0.5)), # I
	TetrisShape.from_dirs(Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2(1,0)), # L
	TetrisShape.from_dirs(Vector2i.DOWN, Vector2i.RIGHT, Vector2i.RIGHT, Vector2(1,1)), # J
	TetrisShape.from_dirs(Vector2i.RIGHT, Vector2i.UP, Vector2i.RIGHT, Vector2(1,0)), # S
	TetrisShape.from_dirs(Vector2i.RIGHT, Vector2i.DOWN, Vector2i.RIGHT, Vector2(1,1)), # Z
	TetrisShape.from_dirs(Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.LEFT+Vector2i.UP, Vector2(1,0)), # T
	TetrisShape.from_dirs(Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2(0.5, 0.5)), # O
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

const SPAWN_OFFSET : Dictionary[String, Vector2i] = {
	'I': Vector2i(0,0),
	'L': Vector2i(0,0),
	'J': Vector2i(0,0),
	'S': Vector2i(0,0),
	'Z': Vector2i(0,0),
	'T': Vector2i(0,0),
	'O': Vector2i(1,0),
}


const COLOR_MAP : Dictionary[String, Color] = {
	'I': Color.CYAN,
	'L': Color.DARK_ORANGE,
	'J': Color.MEDIUM_BLUE,
	'S': Color.LAWN_GREEN,
	'Z': Color.RED,
	'T': Color.WEB_PURPLE,
	'O': Color.YELLOW,
}

# wallkick layout:
#[state][rot][test]
const WALLKICK_BASIC : Array[Array] = [
	[ # original
		[Vector2i( 0, 0), Vector2i(-1, 0), Vector2i(-1,+1), Vector2i( 0,-2), Vector2i(-1,-2)], # CW / O->R
		[Vector2i( 0, 0), Vector2i(+1, 0), Vector2i(+1,+1), Vector2i( 0,-2), Vector2i(+1,-2)], # CCW / O->L
	],
	[ # after CW
		[Vector2i( 0, 0), Vector2i(+1, 0), Vector2i(+1,-1), Vector2i( 0,+2), Vector2i(+1,+2)], # CW / R->2
		[Vector2i( 0, 0), Vector2i(+1, 0), Vector2i(+1,-1), Vector2i( 0,+2), Vector2i(+1,+2)], # CCW / R->O
	],
	[ # after 2CW
		[Vector2i( 0, 0), Vector2i(+1, 0), Vector2i(+1,+1), Vector2i( 0,-2), Vector2i(+1,-2)], # CW / 2->L
		[Vector2i( 0, 0), Vector2i(-1, 0), Vector2i(-1,+1), Vector2i( 0,-2), Vector2i(-1,-2)], # CCW / 2->R
	],
	[ # after 3 CW == CCW
		[Vector2i( 0, 0), Vector2i(-1, 0), Vector2i(-1,-1), Vector2i( 0,+2), Vector2i(-1,+2)], # CW / L->O
		[Vector2i( 0, 0), Vector2i(-1, 0), Vector2i(-1,-1), Vector2i( 0,+2), Vector2i(-1,+2)], # CCW / L->2
	],
]
const WALLKICK_LINE : Array[Array] = [
	[ # original
		[Vector2i( 0, 0), Vector2i(-2, 0), Vector2i(+1, 0), Vector2i(-1,-1), Vector2i(+1,+2)], # CW / O->R
		[Vector2i( 0, 0), Vector2i(-1, 0), Vector2i(+2, 0), Vector2i(-1,+2), Vector2i(+2,-1)], # CCW / O->L
	],
	[ # after CW
		[Vector2i( 0, 0), Vector2i(-1, 0), Vector2i(+2, 0), Vector2i(-1,+2), Vector2i(+2,-1)], # CW / R->2
		[Vector2i( 0, 0), Vector2i(+2, 0), Vector2i(-1, 0), Vector2i(+2,+1), Vector2i(-1,-2)], # CCW / R->O
	],
	[ # after 2CW
		[Vector2i( 0, 0), Vector2i(+2, 0), Vector2i(-1, 0), Vector2i(+2,+1), Vector2i(-1,-2)], # CW / 2->L
		[Vector2i( 0, 0), Vector2i(+1, 0), Vector2i(-2, 0), Vector2i(+1,-2), Vector2i(-2,+1)], # CCW / 2->R
	],
	[ # after 3 CW == CCW
		[Vector2i( 0, 0), Vector2i(+1, 0), Vector2i(-2, 0), Vector2i(+1,-2), Vector2i(-2,+1)], # CW / L->O
		[Vector2i( 0, 0), Vector2i(-2, 0), Vector2i(+1, 0), Vector2i(-2,-1), Vector2i(+1,+2)], # CCW / L->2
	],
]
const WALLKICK_SQUARE : Array[Array] = [
	[ # original
		[Vector2i( 0, 0)], # CW / O->R
		[Vector2i( 0, 0)], # CCW / O->L
	],
	[ # after CW
		[Vector2i( 0, 0)], # CW / R->2
		[Vector2i( 0, 0)], # CCW / R->O
	],
	[ # after 2CW
		[Vector2i( 0, 0)], # CW / 2->L
		[Vector2i( 0, 0)], # CCW / 2->R
	],
	[ # after 3 CW == CCW
		[Vector2i( 0, 0)], # CW / L->O
		[Vector2i( 0, 0)], # CCW / L->2
	],
]

const WALLKICK : Dictionary[String, Array] = {
	'I': WALLKICK_LINE,
	'L': WALLKICK_BASIC,
	'J': WALLKICK_BASIC,
	'S': WALLKICK_BASIC,
	'Z': WALLKICK_BASIC,
	'T': WALLKICK_BASIC,
	'O': WALLKICK_SQUARE,
}

static func from_letter(letter: String) -> TetrisPiece:
	assert(letter in SHAPE_INDICES)
	var shapeIdx := SHAPE_INDICES[letter]
	assert(shapeIdx >= 0 and shapeIdx < SHAPES.size())
	print_debug("TetrisPiece ", letter, " init")
	var shape = SHAPES[shapeIdx]
	return TetrisPiece.new(shape, WALLKICK[letter], COLOR_MAP[letter])

func _init(shape: TetrisShape, wk: Array[Array], color: Color = Color.WHITE) -> void:
	var prev_t : TetrisTile = null
	for t in shape.tiles:
		var tile : TetrisTile = tile_scene.instantiate()
		tile.set_color(color)
		self.tiles[t]=tile
		tile.debug_id = t
		set_tile_pos(t)
		if GAMECFG.tile_connections_fromprev and prev_t != null:
			tile.create_link_tile(prev_t)
		self.add_child(tile)
		prev_t = tile
	self.rot_point = shape.rot_point
	self.kick=wk
	assert(tiles.size() == 4)
	if not GAMECFG.tile_connections_fromprev:
		connect_piece_tiles()

func connect_piece_tiles() -> void:
	#print_debug("connect_piece_tiles", tiles.keys())
	for t in tiles:
		var tile := tiles[t]
		#print_debug("tile: ", t)
		var dir := Vector2i.RIGHT
		var cnt := 0
		for i in range(4):
			dir = Common.rotated_v2i(dir, Common.ROT.CCW)
			var tn := t+dir
			if tn in tiles:
				#print_debug("link => ", tn)
				tile.create_link_tile(tiles[tn])
				cnt+=1
		if cnt == 1:
			for i in range(4):
				dir = Common.rotated_v2i(dir, Common.ROT.CCW)
				#ONLY DEBUG!!!
				#if dir != Vector2i.UP:
				#	continue
				var tn := t+dir
				if tn not in tiles:
					tile.add_empty_conn(dir)


func set_tile_pos(t: Vector2i) -> void:
	assert(t in self.tiles)
	#print_debug("set_tile_pos(", t, ") -> ", t*TetrisTile.TILE_SIZE)
	self.tiles[t].position=t*TetrisTile.TILE_SIZE

func fix_tiles() -> void:
	for t in self.tiles:
		set_tile_pos(t)

func rotate_dir(dir: Common.ROT) -> void:
	var new_tiles : Dictionary[Vector2i, TetrisTile]= {}
	var new_rot_point := Common.rotated_v2(rot_point,dir)
	var shift : Vector2 = self.rot_point-new_rot_point
	assert(shift.is_equal_approx(shift.floor()))
	var shift_i := shift as Vector2i
	for t in self.tiles:
		var t_r := Common.rotated_v2i(t, dir)+shift_i
		var tile := self.tiles[t]
		new_tiles[t_r] = tile
		tile.rotate_dir(dir)
	self.tiles=new_tiles
	self.rot_state = (rot_state - dir + 4) % 4
	self.fix_tiles()

func get_shape() -> TetrisShape:
	var shape = TetrisShape.new()
	shape.tiles=tiles.keys()
	shape.rot_point=self.rot_point
	return shape

func move_grid(shift: Vector2) -> void:
	self.position+=shift
