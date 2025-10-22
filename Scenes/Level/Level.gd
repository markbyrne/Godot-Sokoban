extends Node2D

const ATLAS_SOURCE : int = 0

@onready var tile_layers: Node2D = $TileLayers
@onready var floor_tiles: TileMapLayer = $TileLayers/Floor
@onready var walls_tiles: TileMapLayer = $TileLayers/Walls
@onready var targets_tiles: TileMapLayer = $TileLayers/Targets
@onready var boxes_tiles: TileMapLayer = $TileLayers/Boxes
@onready var camera: Camera2D = $Camera
@onready var player: AnimatedSprite2D = $Player
@onready var hud: Control = $GameUILayer/HUD



var _tile_size : int
var _player_tile : Vector2i
var _game_over : bool = false
var _moves : int = 0

#region built-ins
func _ready() -> void:
	print("Level Loaded: %d" % GameManager.get_level_selected())
	_tile_size = floor_tiles.tile_set.tile_size.x
	_level_setup()
	
	
func _unhandled_input(_event: InputEvent) -> void:
	if !_game_over:
		var move_requested : Vector2i = _get_input_direction()
		if move_requested != Vector2i.ZERO:
			_moves += 1
			_move_player(move_requested)
#endregion

#region actions
func _move_player(move_requested:Vector2i) -> void:
	var destination : Vector2i = _player_tile + move_requested
	
	if !_is_wall(destination):
		if _is_box(destination):
			if _try_move_box(destination, move_requested):
				_place_player_on_tile(destination)
		else:
			_place_player_on_tile(destination)
	
	_check_game_state()
	hud.set_moves_label(_moves)
	
	
func _try_move_box(box_loc:Vector2i, move_requested:Vector2i) -> bool:
	var destination : Vector2i = box_loc + move_requested
	if _is_wall(destination) or _is_box(destination):
		return false
	else:
		boxes_tiles.erase_cell(box_loc)
		if _is_target(destination):
			boxes_tiles.set_cell(destination, ATLAS_SOURCE, _get_atlas_coord(TileLayers.LayerType.TargetBoxes))
		else:
			boxes_tiles.set_cell(destination, ATLAS_SOURCE, _get_atlas_coord(TileLayers.LayerType.Boxes))
		return true
#endregion

#region helper-functions
func _get_input_direction() -> Vector2i:
	var move_direction = Vector2i.ZERO
	if Input.is_action_just_pressed("ui_down"):
		move_direction = Vector2i.DOWN
	elif Input.is_action_just_pressed("ui_up"):
		move_direction = Vector2i.UP
	elif Input.is_action_just_pressed("ui_left"):
		move_direction = Vector2i.LEFT
		player.flip_h = true
	elif Input.is_action_just_pressed("ui_right"):
		move_direction = Vector2i.RIGHT
		player.flip_h = false
		
	return move_direction


func _check_game_state() -> void:
	if !_game_over and targets_tiles.get_used_cells().all(boxes_tiles.get_used_cells().has):
		_game_over = true
		_log_completed()
		await get_tree().create_timer(0.2).timeout
		hud.show_gameover()


func _log_completed() -> void:
	hud.show_highscore(GameManager.score_manager.add_score(str(GameManager.get_level_selected()), _moves))
	

func _is_wall(tile_coord:Vector2i) -> bool:
	return walls_tiles.get_used_cells().has(tile_coord)


func _is_box(tile_coord:Vector2i) -> bool:
	return boxes_tiles.get_used_cells().has(tile_coord)


func _is_target(tile_coord:Vector2i) -> bool:
	return targets_tiles.get_used_cells().has(tile_coord)
#endregion


#region setup
func _get_atlas_coord(layer_type: TileLayers.LayerType) -> Vector2i:
	match layer_type:
		TileLayers.LayerType.TargetBoxes:
			return Vector2i(0,0)
		TileLayers.LayerType.Boxes:
			return Vector2i(1,0)
		TileLayers.LayerType.Walls:
			return Vector2i(2,0)
		TileLayers.LayerType.Targets:
			return Vector2i(9,0)
		TileLayers.LayerType.Floor:
			return Vector2i(randi_range(3, 8), 0)
		_: 
			push_error("Layer Type %s was not found." % layer_type)
			return Vector2i.ZERO


func _add_tile(layer_type: TileLayers.LayerType, tile_coord: Vector2i, layer_map:TileMapLayer) -> void:
	var atlas_coord : Vector2i =_get_atlas_coord(layer_type)
	layer_map.set_cell(tile_coord, ATLAS_SOURCE, atlas_coord)
	
	
func _setup_layer(layer_type: TileLayers.LayerType, layer_map:TileMapLayer, layout:LevelLayout) -> void:
	var tiles : Array[Vector2i] = layout.get_tiles_for_layer(layer_type)
	for tile_coord in tiles:
		_add_tile(layer_type, tile_coord, layer_map)


func _level_setup() -> void:
	var level_numer : String = str(GameManager.get_level_selected())
	var level_layout : LevelLayout = LevelData.get_level_data(level_numer)
	_clear_layers()
	
	_setup_layer(TileLayers.LayerType.Floor, floor_tiles, level_layout)
	_setup_layer(TileLayers.LayerType.Walls, walls_tiles, level_layout)
	_setup_layer(TileLayers.LayerType.Targets, targets_tiles, level_layout)
	_setup_layer(TileLayers.LayerType.Boxes, boxes_tiles, level_layout)
	
	_setup_player(level_layout)
	_center_camera()
	
	
func _place_player_on_tile(tile_coord:Vector2i) -> void:
	player.position = tile_coord * _tile_size
	_player_tile = tile_coord


func _center_camera() -> void:
	camera.position = walls_tiles.get_used_rect().get_center() * _tile_size
	

func _setup_player(level_layout:LevelLayout) -> void:
	_place_player_on_tile(level_layout.get_player_start()) 
	

func _clear_layers() -> void:
	for layer:TileMapLayer in tile_layers.get_children():
		layer.clear()
#endregion
