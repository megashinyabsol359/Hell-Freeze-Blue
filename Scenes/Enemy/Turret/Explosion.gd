extends Node2D

@onready var camera_shake: Node = get_tree().current_scene.get_node("Player/Camera2D/Camera2D")
@onready var explosion_snd = $ExplosionSnd
@onready var anim = $AnimationPlayer

func _ready():
	camera_shake.apply_shake(2,0.7)
	anim.play("explode")
	explosion_snd.play()
	
func _on_AnimationPlayer_animation_finished(_anim_name):
	queue_free()
