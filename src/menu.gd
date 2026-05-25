class_name Menu
extends Control

const game_scene := preload("res://src/game.tscn")

func _on_start() -> void:
	var the_game := game_scene.instantiate()
	get_tree().change_scene_to_node(the_game)

func _on_exit() -> void:
	get_tree().quit()
