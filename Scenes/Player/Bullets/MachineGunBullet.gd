extends Area2D

@export var bullet_speed: int = 100
@export var hit_effect: PackedScene = preload("res://Scenes/Bullets/HitEffect2.tscn")
@onready var hit_effect_pos = $hit_pos
@export var damage: int = 20

func _ready():
	pass

func _physics_process(_delta):
	var direction = Vector2.RIGHT.rotated(rotation)
	global_position += bullet_speed * direction	

func destroy():
	var hit_effect_instance = hit_effect.instantiate()
	get_tree().current_scene.add_child(hit_effect_instance)
	hit_effect_instance.global_position = hit_effect_pos.global_position
	hit_effect_instance.rotation_degrees = self.rotation_degrees	
	queue_free()

func _on_PlayerBullet_body_entered(_body: Node):
	destroy()

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
