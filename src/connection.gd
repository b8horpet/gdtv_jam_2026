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
	print_debug("cs setup: ", self.parent.debug_id, ": ", self.dir, ", ", rot)
	($img as Sprite2D).rotation = rot

func rotate_dir(r: Common.ROT) -> void:
	self.dir=Common.rotated_v2i(self.dir, -r)
	var rot := (TetrisTile.tileflip(self.dir) as Vector2).angle()
	print_debug("cs rotate: ", self.parent.debug_id, ": ", self.dir, ", ", rot)
	($img as Sprite2D).rotation = rot
