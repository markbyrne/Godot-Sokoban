extends Control

@export var max_levels : int = 30


const LEVEL_BUTTON = preload("res://Scenes/LevelButton/LevelButton.tscn")


@onready var level_grid_container: GridContainer = $MarginContainer/VBContainer/LevelGridContainer



func _ready() -> void:
	for level in range(1, max_levels+1):
		var lb : LevelButton = LEVEL_BUTTON.instantiate()
		lb.initialize(level, GameManager.score_manager.has_level_score(str(level)))
		level_grid_container.add_child(lb)
