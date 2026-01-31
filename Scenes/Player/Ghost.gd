extends AnimatedSprite2D

func _ready():
	if Globals.character == "fish":
		$Fish.visible = true
		$Eyes.visible = false
		$Crystal.visible = false
	elif Globals.character == "crystal":
		$Crystal.visible = true
		$Eyes.visible = false
		$Fish.visible = false
	elif Globals.character == "eyes":
		$Eyes.visible = true
		$Crystal.visible = false
		$Fish.visible = false
		
	ghosting()

func set_property(tx_pos, tx_scale):
	position = tx_pos
	scale = tx_scale
	
func ghosting():
	var tween_fade = get_tree().create_tween()
	tween_fade.tween_property(self, "self_modulate", Color(1,1,1,0), 0.75)
	await  tween_fade.finished
	queue_free()
