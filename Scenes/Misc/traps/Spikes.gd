extends "res://Scenes/Entity/overlap/Hitbox.gd"

@export var knockback_modifier: float = 0.1
@export var is_knockback: bool = true

@onready var animation_player: AnimationPlayer = get_node("AnimationPlayer")

func _ready():
	animation_player.play("pierce")

func _on_body_entered(body):
	# hurt player
	if body.name == "Player":
		body.receive_damage(damage)
		# knockback
		body.knockback_force(global_position, damage * 2)
