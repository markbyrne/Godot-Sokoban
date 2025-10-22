extends Control

@onready var game_over_vb: VBoxContainer = $GameOverVB
@onready var high_score_label: Label = $GameOverVB/HighScoreLabel
@onready var level_actual_label: Label = $MarginContainer/LevelDataVB/LevelHB/LevelActualLabel
@onready var moves_actual_label: Label = $MarginContainer/LevelDataVB/MovesHB/MovesActualLabel
@onready var best_actual_label: Label = $MarginContainer/LevelDataVB/BestHB/BestActualLabel

func _ready() -> void:
	level_actual_label.text = str(GameManager.get_level_selected())
	best_actual_label.text = str(GameManager.score_manager.get_best_score(str(GameManager.get_level_selected())))


func set_moves_label(moves:int) -> void:
	moves_actual_label.text = str(moves)


func show_gameover() -> void:
	game_over_vb.show()

func show_highscore(on:bool) -> void:
	high_score_label.visible = on
