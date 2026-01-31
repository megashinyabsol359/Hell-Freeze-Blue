extends Node

# This script is an autoload (singleton) to handle the global variables

@export var MachineGun: PackedScene = preload("res://Scenes/Player/Weapons/MachineGun.tscn")
@export var Blaster: PackedScene = preload("res://Scenes/Player/Weapons/Blaster.tscn")

var enemies_killed = 0
var enemies_total = 0
var current_stage = 1
var next_stage = current_stage + 1

var carried_weapons = [Blaster, MachineGun]
var current_weapon = "MachineGun"
var ammo_blaster = 15
var max_ammo_blaster = 25
var ammo_machinegun = 100
var max_ammo_machinegun = 250

var character = "fish"
var portal_spawn_pos
var is_alive = true

func restart_game():
	enemies_killed = 0
	enemies_total = 0
	current_stage = 1
	ammo_blaster = 15
	ammo_machinegun = 100
	get_tree().reload_current_scene()
	
func load_next_stage():
	enemies_killed = 0
	current_stage += 1
	
func enemy_killed(pos):
	enemies_killed += 1
	portal_spawn_pos = pos
	SignalManager.enemy_killed.emit()
