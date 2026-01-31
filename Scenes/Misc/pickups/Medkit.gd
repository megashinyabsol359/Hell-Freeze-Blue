extends Area2D

@export var health_value = 25

func _ready():
	$AnimationPlayer.play("idle")

func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.heal(health_value)
		queue_free()
