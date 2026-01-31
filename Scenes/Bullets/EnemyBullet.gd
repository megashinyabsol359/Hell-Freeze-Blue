extends Area2D

@export var bullet_speed: int = 100
@export var hit_effect: PackedScene = preload("res://Scenes/Bullets/HitEffect2.tscn")
@onready var hit_effect_pos = $hit_pos
@onready var anim = $AnimationPlayer

@export var damage = 10


func _ready():
	anim.play("bullet")
	
func _physics_process(_delta):
	var direction = Vector2.RIGHT.rotated(rotation)
	global_position += bullet_speed * direction

func destroy():
	var hit_effect_instance = hit_effect.instantiate()
	get_tree().current_scene.add_child(hit_effect_instance)
	hit_effect_instance.position = hit_effect_pos.global_position
	hit_effect_instance.rotation_degrees = self.rotation_degrees
	queue_free()

func _on_EnemyBullet_area_entered(_area):
	pass

func _on_EnemyBullet_body_entered(body: Node):
	destroy()
	# hurt player
	if body.name == "Player":
		body.receive_damage(damage)
		# knockback
		body.knockback_force(global_position, damage * 2)

func _on_visible_on_screen_notifier_2d_2_screen_exited():
	queue_free()
