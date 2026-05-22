class_name KeyMap
extends Node

enum Action {
	MoveLeft,
	MoveRight,
	RotateCW,
	RotateCCW,
	Drop,
}

var key2action : Dictionary[Key,Action] = {} # 1-to-1 mapping
var action2key : Dictionary[Action,Array] = {} # 1-to-many mapping

func map_action_to_key(action: Action, key: Key) -> void:
	if key in key2action:
		action2key[key2action[key]].erase(key)
		if action2key[key2action[key]].is_empty():
			action2key.erase(key2action[key])
	key2action[key]=action
	if action not in action2key:
		action2key[action]=[]
	action2key[action].append(key)

func _init() -> void:
	map_action_to_key(Action.MoveLeft,Key.KEY_LEFT)
	map_action_to_key(Action.MoveRight,Key.KEY_RIGHT)
	map_action_to_key(Action.RotateCW,Key.KEY_D)
	map_action_to_key(Action.RotateCCW,Key.KEY_A)
	map_action_to_key(Action.Drop, Key.KEY_SPACE)
	debug_print_keymap()

func debug_print_keymap() -> void:
	for a in action2key:
		print_debug(a, ": ", action2key[a])
	for k in key2action:
		print_debug(k, ": ", key2action[k])
