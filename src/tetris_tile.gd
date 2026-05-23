class_name TetrisTile
extends Node2D

const TILE_SIZE : int = 40
const conn_scene := preload("res://src/connection.tscn")

var debug_id = null

var connections : Dictionary[Vector2i, Connection] = {}

func set_color(color: Color) -> void:
	$background.self_modulate=color

func rotate_dir(dir: Common.ROT) -> void:
	var new_connections : Dictionary[Vector2i, Connection] = {}
	for c in connections:
		var nc := Common.rotated_v2i(c, dir)
		var conn = connections[c]
		conn.rotate_dir(dir)
		new_connections[nc]=conn
	connections=new_connections

func add_empty_conn(dir: Vector2i) -> void:
	assert(dir.length_squared() == 1)
	dir = tileflip(dir)
	assert(dir not in connections)
	var cs: Connection = conn_scene.instantiate()
	cs.setup(self, dir)
	connections[dir]=cs
	(cs.get_node("img") as Sprite2D).self_modulate=Color.DARK_GRAY
	$conns.add_child(cs)

func create_link_tile(other: TetrisTile) -> void:
	var ps := self.position
	var po := other.position
	var diff := (po-ps)/TILE_SIZE
	assert(diff.is_equal_approx(diff.floor()))
	var diff_i : Vector2i = tileflip(diff as Vector2i)
	assert(diff_i.length_squared() == 1)
	#if diff_i.length_squared() != 1:
	#	return
	var cs : Connection = null
	if diff_i in connections:
		cs = connections[diff_i]
		assert(cs.dir == diff_i)
		assert(cs.parent == self)
		if cs.link != null:
			assert(cs.link.parent == other)
			if cs.link.link != null:
				assert(cs.link.link == cs)
	else:
		cs = conn_scene.instantiate()
		cs.setup(self, diff_i)
		connections[diff_i] = cs
		other.create_link_tile(self)
		cs.link=other.connections[-diff_i]
		$conns.add_child(cs)

func link_tile(other: TetrisTile) -> void:
	pass

static func tileflip(tilepos: Vector2i) -> Vector2i:
	return Vector2i(tilepos.x,-tilepos.y)
