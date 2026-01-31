extends Area2D

func _on_Hurtbox_area_entered(_area):
	if  get_parent().name == "Player":
		pass
