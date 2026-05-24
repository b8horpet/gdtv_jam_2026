class_name Connection
extends Node2D

var parent: TetrisTile
var link: Connection = null
var dir: Vector2i
var charge := 0

func setup(p: TetrisTile, d: Vector2i = Vector2i.RIGHT) -> void:
	self.parent=p
	self.dir=d
	var rot := (TetrisTile.tileflip(self.dir) as Vector2).angle()
	#print_debug("cs setup: ", self.parent.debug_id, ": ", self.dir, ", ", rot)
	($img as Sprite2D).rotation = rot
	unlink_conn()

func rotate_dir(r: Common.ROT) -> void:
	self.dir=Common.rotated_v2i(self.dir, -r)
	var rot := (TetrisTile.tileflip(self.dir) as Vector2).angle()
	print_debug("cs rotate: ", self.parent.debug_id, ": ", self.dir, ", ", rot)
	($img as Sprite2D).rotation = rot

func link_conn(other: Connection) -> void:
	if link == other:
		return
	assert(link == null)
	link=other
	($img as Sprite2D).self_modulate=Color.WHITE
	other.link_conn(self)

func unlink_conn() -> void:
	($img as Sprite2D).self_modulate=Color.LIGHT_GRAY
	if link != null:
		var other := link
		link=null
		other.unlink_conn()

enum CHARGE {
	NOP,
	PROP,
	CLASH,
}

func set_charge(ch: int) -> void:
	charge=ch
	if charge == 0:
		($img as Sprite2D).modulate=Color.WHITE
	else:
		($img as Sprite2D).modulate=Source.CHARGE_COLORS[charge-1]


func propagate_charge() -> CHARGE:
	if charge == 0:
		return CHARGE.NOP
	if link == null:
		return CHARGE.NOP
	if link.charge == charge:
		return CHARGE.PROP
	if link.charge != 0:
		return CHARGE.CLASH
	link.set_charge(charge)
	return CHARGE.PROP
