class_name InputHandler
extends Node

class InputState:
	var restart := false
	var move_x := 0
	var rot_ccw := 0
	var drop := false
	func clone() -> InputState:
		var ret := InputState.new()
		ret.restart = self.restart
		ret.move_x = self.move_x
		ret.rot_ccw = self.rot_ccw
		ret.drop = self.drop
		return ret

var move_speed := 0.1
var move_time := 0.0

func _process(delta: float) -> void:
	if move_time > 0:
		move_time -= delta

func get_input_state() -> InputState:
	var ret := InputState.new()
	if Input.is_action_just_pressed("restart_game"):
		ret.restart=true
	if Input.is_action_pressed("move_left"):
		if move_time <= 0:
			ret.move_x-=1
			move_time=move_speed
	if Input.is_action_pressed("move_right"):
		if move_time <= 0:
			ret.move_x+=1
			move_time=move_speed
	if Input.is_action_just_pressed("turn_cw"):
		ret.rot_ccw-=1
	if Input.is_action_just_pressed("turn_ccw"):
		ret.rot_ccw+=1
	if Input.is_action_just_pressed("drop_piece"):
		ret.drop=true
	return ret
