extends CharacterBody2D

@onready var anim = $AnimationPlayer
@onready var animated_sprite = $AnimatedSprite2D
@onready var dead_snd = $DeadSnd
@onready var muzzle = $Weapon/Muzzle
@onready var weapon = $Weapon
@onready var parent = get_parent()
@onready var ray = $Weapon/RayCast2D

@export_subgroup("Stats")
@export var speed = 0.1
@export var hp = 50
@export var bullet: PackedScene = preload("res://Scenes/Bullets/EnemyBullet.tscn")


var state = "patrol"
var can_shoot = true
var is_alive = true
var target = null
var last_pos
	
func _ready():
	state = "patrol"
	last_pos = global_position
	
func _process(delta):
	if hp <= 0 and is_alive:
		last_pos = global_position
		state = "die"
		dead_snd.play()
		Globals.enemy_killed(last_pos)
		anim.play("die")
		$CollisionShape2D.disabled = true
		is_alive = false
	
	# lock target
	if hp > 0 and target:
		var target_dir = (target.global_position - global_position).normalized()
		var current_dir = Vector2(1,0).rotated(weapon.global_rotation)
		var target_angle = current_dir.lerp(target_dir, 50 * delta).angle()
		weapon.global_rotation = target_angle
				
		# look at the target
		if target.global_position.x < global_position.x:
			weapon.flip_v = true
			animated_sprite.flip_h = true
		else:
			weapon.flip_v = false
			animated_sprite.flip_h = false
		

func _physics_process(delta):
	if is_alive:
		if ray.is_colliding():
			if ray.get_collider().name == "Player":
				if can_shoot:
					shoot()
		if state == "patrol":
			speed = 0.1
			anim.play("move")
		else:
			speed = 0.0
			anim.play("idle")
		
	# patrol following the path
	if parent is PathFollow2D:
		parent.progress_ratio += delta * speed


func blink():
	# blink when hit by player bullet
	animated_sprite.material.set("shader_parameter/active",true)
	await get_tree().create_timer(0.1).timeout
	animated_sprite.material.set("shader_parameter/active",false)
	await get_tree().create_timer(0.1).timeout
	animated_sprite.material.set("shader_parameter/active",true)
	await get_tree().create_timer(0.1).timeout
	animated_sprite.material.set("shader_parameter/active",false)
	await get_tree().create_timer(0.1).timeout

func _on_animation_player_animation_finished(anim_name):
	if anim_name == "die":
		$PointLight2D.visible = false
		$Weapon.visible = false


func _on_hurt_area_area_entered(area):
	if area.name == "PlayerBullet" and is_alive:
		blink()
		hp -= area.damage
		area.destroy()

func _on_detect_area_area_entered(_area):
	pass # Replace with function body.


func _on_detect_area_body_entered(body):
	# The player enters the detect area
	if body.is_in_group("Player"):
		target = body
		state = "idle"

func _on_detect_area_body_exited(body):
	# the player exits the detect area
	if body == target:
		target = null
	state = "patrol"

func shoot():
	# instantiate the bullets
	if bullet:
		var bullet_instance = bullet.instantiate()
		get_tree().current_scene.add_child(bullet_instance)
		bullet_instance.global_position = muzzle.global_position
		bullet_instance.global_rotation  = weapon.global_rotation
		can_shoot = false
	$ReloadTimer.start()


func _on_reload_timer_timeout():
	can_shoot = true
