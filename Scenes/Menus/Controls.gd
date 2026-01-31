extends Control

var ui

func _ready():
	ui = get_tree().get_nodes_in_group("ui")[0]
	ui.visible = false
	var new_pause_state = not get_tree().paused
	get_tree().paused = new_pause_state
	visible = new_pause_state
	
func _on_Go_pressed():
	ui.visible = true
	var new_pause_state = not get_tree().paused
	get_tree().paused = new_pause_state
	visible = new_pause_state
