extends CharacterBody2D

@export_subgroup("Stats")
@export var speed = 20
@export var hp = 40
@export var damage = 25


@onready var nav_agent = $Navigation/NavigationAgent2D
@onready var anim = $AnimationPlayer
@onready var animated_sprite = $AnimatedSprite2D
@onready var dead_snd = $DeadSnd

var target_node = null
var home_pos = Vector2.ZERO
var is_alive = true
var last_pos = Vector2.ZERO

func _ready():
	anim.play("move")
	
	# position were the enemy goes when the player is off target distance
	home_pos = global_position
	
	nav_agent.path_desired_distance = 4
	nav_agent.target_desired_distance = 4
	
	last_pos = global_position
	
func _process(_delta):
	if hp <= 0 and is_alive:
		dead_snd.play()
		last_pos = global_position
		Globals.enemy_killed(last_pos)
		anim.play("die")
		$CollisionShape2D.disabled = true
		is_alive = false
		
	
	
func _physics_process(_delta):
	if nav_agent.is_navigation_finished() or !is_alive:
		return
		
	var axis = to_local(nav_agent.get_next_path_position()).normalized()
	var desired_velocity = axis * speed
	nav_agent.set_velocity(desired_velocity)

	
func recalc_path():
	# if target: chase, otherwise: go back home
	if target_node:
		nav_agent.target_position = target_node.global_position
	else:
		nav_agent.target_position = home_pos

func _on_calculate_path_timer_timeout():
	recalc_path()

func _on_navigation_agent_2d_velocity_computed(safe_velocity):
	# this is used to allow multiple enemies chase the player and at the 
	# same time avoid each other
	if is_alive:
		velocity = safe_velocity
		move_and_slide()
	else:
		velocity = Vector2.ZERO

func _on_agresive_range_area_entered(area):
	# the player has entered the chase area
	target_node = area.owner

func _on_de_agresive_range_area_exited(area):
	# the player has exited the chase area
	if area.owner == target_node:
		target_node = null


func _on_animation_player_animation_finished(anim_name):
	if anim_name == "die":
		$PointLight2D.visible = false


func _on_hurt_area_area_entered(area):
	if area.name == "PlayerBullet" and is_alive:
		blink()
		hp -= area.damage
		area.destroy()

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


func _on_hurt_area_body_entered(body):
	# hurt player
	if body.name == "Player" and is_alive:
		body.receive_damage(damage)
		# knockback
		body.knockback_force(global_position, damage * 0.5)
