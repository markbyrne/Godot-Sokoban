extends NinePatchRect

class_name LevelButton

@onready var level_label: Label = $LevelLabel
@onready var checkmark: TextureRect = $Checkmark

var _level : int
var _completed : bool



func _ready() -> void:
	level_label.text = "%d" % _level
	checkmark.visible = _completed


func initialize(level:int, completed:bool):
	_level = level
	_completed = completed


func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("select"):
		GameManager.load_level_scene(_level)
