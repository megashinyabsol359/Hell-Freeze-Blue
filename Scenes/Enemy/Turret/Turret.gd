extends StaticBody2D

@export var bullet: PackedScene = preload("res://Scenes/Bullets/EnemyBullet.tscn")
@export var explosion: PackedScene = preload("res://Scenes/Enemy/Turret/Explosion.tscn")

var target: Node2D = null
@export var turret_speed = 100
@export var turret_hp = 50

@onready var gun = $Gun
@onready var cannon1 = $Gun/Cannon1
@onready var cannon2 = $Gun/Cannon2
@onready var ray_cast = $RayCast2D
@onready var reload_timer = $RayCast2D/ReloadTimer
@onready var player: CharacterBody2D = get_tree().current_scene.get_node("Player")
@onready var anim_player = $AnimationPlayer
@onready var coll_shape = $CollisionShape2D

var is_alive = true
var last_pos

func _ready():
	target = find_target()
	last_pos = global_position

func _process(delta):
	if target != null and target.hp > 0:
		# rotation of raycast
		var angle_to_target: float = global_position.direction_to(target.global_position).angle()
		ray_cast.global_rotation = angle_to_target
		
		# turn turret
		var target_dir = (target.global_position - global_position).normalized()
		var current_dir = Vector2(1 ,0).rotated(gun.global_rotation)
		gun.global_rotation = current_dir.lerp(target_dir, turret_speed * delta).angle()  
		
		# if there the ray detects the player, then shoot
		if ray_cast.is_colliding():         
			if reload_timer.is_stopped(): 
				anim_player.play("shoot")
				$SFXShoot.play()
				shoot()
	else: 
		return
	
	if turret_hp <= 0 and is_alive:
		explode()
		coll_shape.disabled = true
		last_pos = global_position
		Globals.enemy_killed(last_pos)
		is_alive = false
		queue_free()

func shoot():
	ray_cast.enabled = false
	
	# instantiate the bullets
	if bullet: 
		var bullet_instance1: Node2D = bullet.instantiate()
		var bullet_instance2: Node2D = bullet.instantiate()
		get_tree().current_scene.add_child(bullet_instance1)
		get_tree().current_scene.add_child(bullet_instance2)
		bullet_instance1.global_position = cannon1.global_position
		bullet_instance1.global_rotation  = ray_cast.global_rotation
		bullet_instance2.global_position = cannon2.global_position
		bullet_instance2.global_rotation  = ray_cast.global_rotation
	
	reload_timer.start()

func find_target(): 
	# looking for player
	var new_target: Node2D = null
	
	if player:
		new_target = player
	
	return new_target

func _on_ReloadTimer_timeout():
	ray_cast.enabled = true
		
func explode():
	# instantiate an explosion
	var explosion_instance: Node2D = explosion.instantiate()
	get_tree().current_scene.add_child(explosion_instance)
	explosion_instance.global_position = global_position


func _on_area_2d_area_entered(area):
	# the turret receives damage
	if area.name == "PlayerBullet":
		turret_hp -= area.damage
		print(turret_hp)
		area.destroy()
