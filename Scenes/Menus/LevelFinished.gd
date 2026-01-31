extends Control



func _ready():
	var new_pause_state = not get_tree().paused
	get_tree().paused = new_pause_state
	visible = new_pause_state

func _on_go_pressed():
	var new_pause_state = not get_tree().paused
	get_tree().paused = new_pause_state
	visible = new_pause_state
	get_tree().change_scene_to_file("res://Scenes/Menus/tunnel_screen.tscn")
	#get_tree().change_scene_to_file("res://Scenes/Levels/Level" + str(Globals.current_stage) + ".tscn")


func _on_menu_pressed():
	var new_pause_state = not get_tree().paused
	get_tree().paused = new_pause_state
	visible = new_pause_state
	get_tree().change_scene_to_file("res://Scenes/Menus/titleScreen/TitleScreen.tscn")
