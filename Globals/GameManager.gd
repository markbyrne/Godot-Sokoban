extends Node

const LEVEL : PackedScene = preload("res://Scenes/Level/Level.tscn")
const MAIN : PackedScene = preload("res://Scenes/Main/Main.tscn")

var _level_selected : int = 1
var score_manager : HighScoresResource = HighScoresResource.load_scores()

func get_level_selected() -> int:
	return _level_selected
	

func load_main_scene() -> void:
	get_tree().change_scene_to_packed(MAIN)
	

func load_level_scene(level : int) -> void:
	_level_selected = level
	get_tree().change_scene_to_packed(LEVEL)
	

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit"):
		load_main_scene()
	elif event.is_action_pressed("reload"):
		get_tree().reload_current_scene()
