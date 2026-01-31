extends Node2D

@onready var enemies = $Enemies
@onready var music = $Music

@export var game_over_screen: PackedScene = preload("res://Scenes/Menus/GameOverScreen.tscn")
@export var portal: PackedScene = preload("res://Scenes/Misc/Portal.tscn")
@export var end_game_scene: PackedScene = preload("res://Scenes/Menus/TheEnd.tscn")
@export var end_level_scene: PackedScene = preload("res://Scenes/Menus/LevelFinished.tscn")

var is_level_over = false


func _ready():
	SignalManager.connect("player_die", _on_player_die)
	SignalManager.connect("enemy_killed", _on_enemy_killed)
	SignalManager.connect("show_end_screen", _on_show_end_screen)
	SignalManager.connect("load_next_level", _on_load_next_level)
	Globals.enemies_total= enemies.get_child_count()
	if !music.is_playing():
		music.play()

func _on_player_die():
	var game_over_instance = game_over_screen.instantiate()
	add_child(game_over_instance)

func _on_enemy_killed():
	if Globals.enemies_killed == Globals.enemies_total:
		var portal_instance = portal.instantiate()
		portal_instance.global_position = Globals.portal_spawn_pos
		add_child(portal_instance)
		is_level_over = true

func _on_show_end_screen():
	if is_level_over:
		var end_game_instance = end_game_scene.instantiate()
		add_child(end_game_instance)
		is_level_over = false

func _on_load_next_level():
	if is_level_over:
		var end_level_instance = end_level_scene.instantiate()
		add_child(end_level_instance)
		is_level_over = false
