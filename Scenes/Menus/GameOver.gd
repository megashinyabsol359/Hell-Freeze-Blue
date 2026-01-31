extends Control

func _on_Retry_pressed():
	Globals.restart_game()

func _on_menu_pressed():
	get_tree().change_scene_to_file("res://Scenes/Menus/titleScreen/TitleScreen.tscn")
