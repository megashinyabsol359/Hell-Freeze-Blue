extends Control

func _on_timer_timeout():
	#get_tree().change_scene_to_file("res://Scenes/Levels/Level1.tscn")
	get_tree().change_scene_to_file("res://Scenes/Levels/Level" + str(Globals.current_stage) + ".tscn")
