extends Node

const LEVEL_DATA : String = "res://Data/level_data.json"

var _level_data : Dictionary = {}



func _enter_tree() -> void:
	_load_level_data()
	
	
func _add_tiles_for_layer(layout:LevelLayout, layer_type:TileLayers.LayerType, tile_coords:Array) -> void:
	for tc in tile_coords:
		layout.add_tile_to_layer(tc.x, tc.y, layer_type)
	
	
func _setup_level(raw_level_data:Dictionary) -> LevelLayout:
	var layout : LevelLayout = LevelLayout.new()
	var raw_tiles : Dictionary = raw_level_data.tiles
	var player_start : Dictionary = raw_level_data.player_start
	
	_add_tiles_for_layer(layout, TileLayers.LayerType.Floor, raw_tiles.Floor)
	_add_tiles_for_layer(layout, TileLayers.LayerType.Walls, raw_tiles.Walls)
	_add_tiles_for_layer(layout, TileLayers.LayerType.Targets, raw_tiles.Targets)
	_add_tiles_for_layer(layout, TileLayers.LayerType.Boxes, raw_tiles.Boxes)
	_add_tiles_for_layer(layout, TileLayers.LayerType.TargetBoxes, raw_tiles.TargetBoxes)
	
	layout.set_player_start(player_start.x, player_start.y)
	
	return layout


func _load_level_data() -> void:
	var file : FileAccess = FileAccess.open(LEVEL_DATA, FileAccess.READ)
	if file:
		var json_data : Dictionary = JSON.parse_string(file.get_as_text())
		for ln in json_data:
			var raw_level_data = json_data[ln]
			_level_data[ln] = _setup_level(raw_level_data)
	else:
		push_error("%s does not exist! Unable to load level data :(" % LEVEL_DATA)
		
		
func get_level_data(ln: String) -> LevelLayout:
	return _level_data[ln]
