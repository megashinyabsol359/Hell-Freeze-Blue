# ****************************************************
# Random generation levels by Heartbeast
# https://github.com/uheartbeast/walker-level-gen
# ****************************************************

extends Node2D

@onready var tile_map = $RandomTileMap
@export var room_size = 500 #Tweak this number to your needs

@export var player_scene: PackedScene = preload("res://Scenes/Player/Player.tscn")
@export var slime_scene: PackedScene = preload("res://Scenes/Enemy/Slime/slime.tscn")
@export var portal_scene: PackedScene = preload("res://Scenes/Misc/Portal.tscn")

var borders = Rect2(1,1,38,21) # Grid size of the world (39 x 21)

func _ready():
	randomize()
	generate_level()

func generate_level():
	var walker = Walker.new(Vector2(19,11), borders) # starting pos, borders
	var map = walker.walk(room_size) # walk "room_size" steps
	
	# add player to the map
	var player = player_scene.instantiate()
	add_child(player)
	player.position = map.front()*32
	
	# add exit door to the map to the last room created
	var portal = portal_scene.instantiate()
	add_child(portal)
	portal.position = walker.rooms.back().pos * 32
	
	tile_map.clear()
	walker.queue_free()
	
	var used_tiles : Array = []
	
	for cell in map:
		used_tiles.append(cell)
	
	for x in borders.size.x + 2:
		for y in borders.size.y + 2:
			var point = Vector2(x, y)
			tile_map.set_cell(0, point, 0, Vector2i(3, 3))
			
	for tile in used_tiles:
		tile_map.erase_cell(0, tile)
		
	var used_cells = tile_map.get_used_cells(0)
	tile_map.set_cells_terrain_connect(0, used_cells, 0, 0)
		
func _input(event):
	if event.is_action_pressed("ui_accept"):
		get_tree().reload_current_scene()
