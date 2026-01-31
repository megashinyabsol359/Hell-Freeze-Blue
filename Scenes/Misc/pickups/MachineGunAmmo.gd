extends Area2D

@export var ammo_value = 50

func _ready():
	$AnimationPlayer.play("idle")

func _on_body_entered(body):
	print(body.name)
	if body.is_in_group("Player"):
		body.get_machinegun_ammo(ammo_value)
		queue_free()
