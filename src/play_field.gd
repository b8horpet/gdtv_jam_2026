class_name PlayField
extends Node2D

# CONSTANTS
const spawn_row := 21
const TILESIZE := 40
const WIDTH := 10
const HEIGHT := 20
const TOPLEFT := Vector2(WIDTH,HEIGHT) * (-TILESIZE/2.0)
const UPSTEP := Vector2(0,-TILESIZE)
const DOWNSTEP := Vector2(0,TILESIZE)
const RIGHTSTEP := Vector2(TILESIZE,0)
const LEFTSTEP := Vector2(-TILESIZE,0)

# game speed
var descent_speed := 0.5
var descent_time := descent_speed
var move_speed := 0.1
var move_time := move_speed

#game difficulty
var source_row := 0

# internal
var grid : Dictionary[Vector2i, TetrisTile]
var piece : TetrisPiece
var sources : Dictionary[Vector2i,Source] = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grid = {}
	piece = null
	var imsize : Vector2 = $background.texture.get_size()
	assert(imsize.x*2 == imsize.y)
	$background.scale = Vector2.ONE * (400.0 / imsize.x)
	$background.self_modulate=Color(Color.ROSY_BROWN.darkened(0.6), 0.7)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("restart_game"):
		game_restart.emit()
	var move_x := 0
	var rot_ccw := 0
	var drop := false
	var can_move := false

	if move_time > 0:
		move_time -= delta
	if move_time <= 0:
		can_move=true

	if Input.is_action_pressed("move_left"):
		if can_move:
			move_x-=1
			move_time=move_speed
	if Input.is_action_pressed("move_right"):
		if can_move:
			move_x+=1
			move_time=move_speed
	if Input.is_action_just_pressed("turn_cw"):
		rot_ccw-=1
	if Input.is_action_just_pressed("turn_ccw"):
		rot_ccw+=1
	if Input.is_action_just_pressed("drop_piece"):
		drop=true
	
	if move_x != 0:
		try_movement(move_x)
	if rot_ccw != 0:
		try_rotation(rot_ccw as Common.ROT)
	if drop:
		while not movedown_piece():
			pass
		return
	descent_time -= delta
	if descent_time <= 0:
		descent_time += descent_speed
		movedown_piece()

func add_piece(_piece: TetrisPiece, spawn_offset := Vector2i()) -> void:
	piece = _piece
	piece.position=grid2pos(Vector2i(3, spawn_row)+spawn_offset)
	#spawn_row-=3
	self.add_child(piece)

func movedown_piece() -> bool:
	if piece == null:
		return true
	if self.piece_collides(piece, Vector2i(0,-1)):
		descent_time=descent_speed
		eat_piece()
		return true
	else:
		piece.position += DOWNSTEP
		return false

func try_rotation(dir: Common.ROT) -> bool:
	if piece == null:
		return false
	var shape := piece.get_shape()
	var pos := pos2grid(piece.position)
	shape.rotate_dir(dir)
	var kick_table = piece.kick[piece.rot_state][Common.rot2index(dir)]
	for offset in kick_table:
		if not shape_collides(shape, pos+offset):
			piece.rotate_dir(dir)
			piece.move_grid(RIGHTSTEP*offset.x + UPSTEP*offset.y)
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

func shape_collides(shape: TetrisPiece.TetrisShape, offset: Vector2i) -> bool:
	for t in shape.tiles:
		var tg:=TetrisTile.tileflip(t)+offset
		# colliding with grid
		if tg in grid:
			return true
		# colliding with floor
		if tg.y < 0:
			return true
		if tg.x < 0 or tg.x >= WIDTH:
			return true
	return false

static func grid2pos(gridpos: Vector2i) -> Vector2:
	return TOPLEFT+Vector2(gridpos.x,HEIGHT-1-gridpos.y)*TILESIZE

static func pos2grid(pos: Vector2) -> Vector2i:
	var p = (pos - TOPLEFT) / TILESIZE
	assert(p.is_equal_approx(p.floor()))
	return Vector2i(p.x, HEIGHT-1-p.y)

func eat_piece() -> void:
	print_debug("eat piece")
	assert(piece != null)
	self.remove_child(piece)
	var piece_offset := pos2grid(piece.position)
	print_debug(piece.position,piece_offset)
	var max_h := 0 
	for t in piece.tiles:
		var tg := TetrisTile.tileflip(t) + piece_offset
		max_h = maxi(max_h, tg.y)
		assert(tg not in self.grid)
		var tile := piece.tiles[t]
		piece.remove_child(tile)
		tile.position = grid2pos(tg)
		print_debug(t, tg, tile.position)
		self.grid[tg]=tile
		fixup_tile_conns(tile, tg)
		self.add_child(tile)
	piece=null
	resolve_board()
	var min_h := -1
	for c in range(WIDTH):
		for r in range(max_h,min_h,-1):
			if Vector2i(c,r) in grid:
				min_h=maxi(min_h,r)
				break
	max_h=min_h
	print("max_h=",max_h)
	if max_h >= HEIGHT-1:
		game_lost.emit()
		return
	piece_eaten.emit()

func resolve_board() -> void:
	while check_elimination():
		fixup_grid_conns()

func check_elimination() -> bool:
	var elim := false
	if check_path_elimination():
		elim = true
	if check_row_elimination():
		elim = true
	return elim

func check_path_elimination() -> bool:
	if not propagate_charges():
		return false
	var srcs := sources.keys()
	assert(srcs.size() == 2)
	var path := get_path_between(srcs[0], srcs[1])
	var elims : Dictionary[int,Array] = {}
	for p in path:
		if p in sources:
			var src := sources[p]
			sources.erase(p)
			grid.erase(p)
			remove_child(src)
			src.queue_free()
			continue
		if p.y not in elims:
			elims[p.y]=[]
		elims[p.y].append(p.x)
	var num := path.size()-2
	remove_elim_and_fixup(elims)
	#TODO add params?
	path_eliminated.emit(num)
	return true

func check_row_elimination() -> bool:
	var elim_rows : Array[int] = []
	for row in range(HEIGHT):
		var full := true
		for col in range(WIDTH):
			if Vector2i(col,row) not in grid:
				full=false
				break
		if full:
			elim_rows.append(row)
	if elim_rows.is_empty():
		return false
	var elims : Dictionary[int,Array] = {}
	for row in elim_rows:
		elims[row]=[]
		for col in range(WIDTH):
			elims[row].append(col)
	remove_elim_and_fixup(elims)
	row_eliminated.emit(elim_rows.size())
	return true

func remove_elim_and_fixup(elim: Dictionary[int, Array]) -> void:
	var rs = elim.keys()
	rs.sort()
	rs.reverse()
	for r in rs:
		var cs = elim[r]
		cs.sort()
		for c in cs:
			#grid[Vector2i(c,r)].get_node("background").self_modulate=Color.RED
			var k := Vector2i(c,r)
			var t := grid[k]
			t.unlink_all_conns()
			remove_child(t)
			t.queue_free()
			grid.erase(k)
			shift_grid_down(k)
	fixup_grid_conns()

func shift_grid_down(k: Vector2i) -> void:
	assert(k not in grid)
	for up in range(k.y+1,HEIGHT):
		var kup := Vector2i(k.x,up)
		var kcurr := Vector2i(k.x,up-1)
		if kup in grid:
			var t := grid[kup]
			t.unlink_all_conns()
			grid[kcurr]=t
			grid.erase(kup)
			t.position+=DOWNSTEP
			t.debug_id=kcurr

func fixup_grid_conns() -> void:
	clear_charges()
	for tg in grid:
		fixup_tile_conns(grid[tg], tg)

func fixup_tile_conns(tile: TetrisTile, tg: Vector2i) -> void:
	assert(tg in grid)
	assert(grid[tg] == tile)
	print("fixup ", tg)
	var probe_dir := Vector2i.RIGHT
	for i in range(4):
		probe_dir = Common.rotated_v2i(probe_dir, Common.ROT.CCW)
		if probe_dir not in tile.connections:
			print(probe_dir, " no conn")
			continue
		if tile.connections[probe_dir].link != null:
			print(probe_dir, " already conn")
			continue
		var probe_t := tg + probe_dir
		if probe_t not in grid:
			print(probe_dir, " no tile")
			continue
		var probe_tile := grid[probe_t]
		if -probe_dir not in probe_tile.connections:
			print(probe_dir, " no rev conn")
			continue
		if probe_tile.connections[-probe_dir].link != null:
			print(probe_dir, " already rev conn")
			continue
		tile.link_tile(probe_tile, probe_dir)

func add_source(src: Source) -> void:
	#TODO: add src.tile grid?
	for x in [-1,WIDTH]:
		var posi := Vector2i(x,source_row)
		if posi not in sources:
			sources[posi]=src
			src.position=grid2pos(posi)
			self.add_child(src)
			grid[posi]=src.tile
			src.tile.debug_id=posi
			resolve_board()
			return

func propagate_charges() -> bool:
	for s in sources:
		var seen : Dictionary[Vector2i,bool] = {}
		var edge : Dictionary[Vector2i,TetrisTile] = {s : grid[s]}
		while not edge.is_empty():
			var k :Vector2i= edge.keys()[0]
			var curr := edge[k]
			seen[k]=true
			edge.erase(k)
			var prop := curr.propagate_charge()
			#assert(prop != Connection.CHARGE.CLASH)
			if prop == Connection.CHARGE.CLASH:
			#	#TODO: what if clash?
			#	game_lost.emit()
				return true
			for dir in curr.get_active_connections():
				var nk := k+dir
				if nk not in grid:
					continue
				if nk in edge:
					continue
				if nk in seen:
					continue
				edge[nk]=grid[nk]
	return false

func clear_charges() -> void:
	for t in grid:
		if t in sources:
			continue
		grid[t].set_charge(0,true)

func get_path_between(src: Vector2i, target: Vector2i) -> Array[Vector2i]:
	var idlut : Dictionary[Vector2i, int] = {}
	var astar := AStar2D.new()
	astar.reserve_space(grid.size())
	var idx := 0
	for t in grid:
		idlut[t]=idx
		astar.add_point(idx, t as Vector2)
		idx+=1
	for t in grid:
		var tile := grid[t]
		var conns := tile.get_active_connections()
		for c in conns:
			astar.connect_points(idlut[t], idlut[t+c])
	var ret : Array[Vector2i] = []
	for p in astar.get_point_path(idlut[src], idlut[target]):
		ret.append(p as Vector2i)
	return ret

signal piece_eaten
signal row_eliminated
signal path_eliminated
signal game_lost
signal game_restart
