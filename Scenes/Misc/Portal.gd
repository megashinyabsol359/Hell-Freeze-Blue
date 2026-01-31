extends Area2D

func _ready():
	$AnimationPlayer.play("open")

func _on_animation_player_animation_finished(anim_name):
	if anim_name == "open":
		$AnimationPlayer.play("idle")

func _on_body_entered(body):
	print(body.name)
	if body.name == "Player":
		if get_tree().current_scene.name != "Level2":
			Globals.load_next_stage()
			SignalManager.emit_signal("load_next_level")
		else:
			SignalManager.emit_signal("show_end_screen")
