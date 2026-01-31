extends "res://Scenes/Entity/overlap/Hitbox.gd"

@export var bullet_speed: int = 100
@export var hit_effect: PackedScene = preload("res://Scenes/Bullets/HitEffect.tscn")
@onready var hit_effect_pos = $hit_pos

func _ready():
	pass

func _physics_process(delta):
	var direction = Vector2.RIGHT.rotated(rotation)
	global_position += bullet_speed * direction

func destroy():
	var hit_effect_instance = hit_effect.instantiate()
	get_tree().current_scene.add_child(hit_effect_instance)
	hit_effect_instance.position = hit_effect_pos.global_position
	hit_effect_instance.rotation_degrees = self.rotation_degrees
	queue_free()

func _on_AlienBullet_body_entered(body: Node):
	destroy()

func _on_VisibilityNotifier2D_screen_exited():
	queue_free()
