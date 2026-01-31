extends CharacterBody2D

class_name PlayerCharacter
 
# smooth movement of camera
const SMOOTH := 0.1         
const FRICTION: float = 0.15

# preloads
@export_category("preloads") 
@export var ghost: PackedScene = preload("res://Scenes/Player/ghost.tscn")
@export var machine_gun: PackedScene = preload("res://Scenes/Player/Weapons/MachineGun.tscn")
@export var blaster: PackedScene = preload("res://Scenes/Player/Weapons/Blaster.tscn")

# player stats
@export_category("player stats") 
@export var hp_max: int = 100: set = set_hp_max
@export var speed: int = 40                             
@export var max_speed: int = 100                        
@export var knockback_modifier: float = 0.1

var hp: int = hp_max: get = get_hp, set = set_hp
var is_knockback: bool = true
var is_alive : bool = true
var is_dashing = false
var is_safe_to_dash = true
var move_direction: Vector2 = Vector2.ZERO  # movement vector
var current_weapon = 0
var tween: Tween

@onready var camera = $Camera2D/Camera2D
@onready var animated_sprite: AnimatedSprite2D = get_node("AnimatedSprite2D")
@onready var anim_player = $AnimationPlayer
@onready var coll_shape = $CollisionShape2D
@onready var ghost_timer = $GhostTimer
@onready var particles = $GPUParticles2D
@onready var weapon = $Weapon


func _ready():
	Globals.is_alive = true
	
	# equip the first gun in our inventory:
	change_weapon(0)

func _process(_delta: float):
	var mouse_direction: Vector2 = (get_global_mouse_position() - global_position).normalized()
	
	if is_alive:
		# Animations
		if mouse_direction.x > 0 and animated_sprite.flip_h:
			animated_sprite.flip_h = false
		elif mouse_direction.x < 0 and not animated_sprite.flip_h:
			animated_sprite.flip_h = true
		
		# player is moving
		if move_direction != Vector2.ZERO:
			if Globals.character == "fish":
				anim_player.play("run_fish")
			elif Globals.character == "crystal":
				anim_player.play("run_crystal")
			elif Globals.character == "eyes":
				anim_player.play("run_eyes")
		else:
			# player is idle
			if Globals.character == "fish":
				anim_player.play("idle_fish") 
			elif Globals.character == "crystal":
				anim_player.play("idle_crystal") 
			elif Globals.character == "eyes":
				anim_player.play("idle_eyes") 
			$Shadow.global_position.x = global_position.x
			
		# Shadow position
		if animated_sprite.flip_h and move_direction != Vector2.ZERO:
			$Shadow.global_position.x = global_position.x + 1
		if not animated_sprite.flip_h and move_direction != Vector2.ZERO:
			$Shadow.global_position.x = global_position.x - 1
				
		handle_camera()
		get_input()

func _physics_process(_delta):
	set_velocity(velocity)
	move_and_slide()
	velocity = velocity
	velocity = lerp(velocity, Vector2.ZERO, FRICTION)
	move()
	
	if tween and !is_safe_to_dash:
		is_dashing = false
		particles.emitting = false
		ghost_timer.stop()
		tween.kill()

func get_input():
	if is_alive:
		move_direction = Vector2.ZERO
		# Movement
		if Input.is_action_pressed("ui_down"):
			move_direction += Vector2.DOWN
		if Input.is_action_pressed("ui_up"):
			move_direction += Vector2.UP
		if Input.is_action_pressed("ui_left"):
			move_direction += Vector2.LEFT
		if Input.is_action_pressed("ui_right"):
			move_direction += Vector2.RIGHT
		
		# Dash
		if Input.is_action_just_pressed("dash") and !is_dashing and is_safe_to_dash:
			dash()
			
		# Change Weapon
		if Input.is_action_just_released("next_weapon"):
			if len(Globals.carried_weapons) == 1:
				return
			current_weapon += 1
			if current_weapon > len(Globals.carried_weapons) -1:
				current_weapon = 0
			change_weapon(current_weapon)
			
		elif Input.is_action_just_released("prev_weapon"):
			if len(Globals.carried_weapons) == 1:
				return
			current_weapon -= 1
			if current_weapon < 0:
				current_weapon = len(Globals.carried_weapons) -1
			change_weapon(current_weapon)


func move():
	move_direction = move_direction.normalized()  # normalize vector
	velocity += move_direction * speed 
	velocity = velocity.limit_length(max_speed)   # clamp speed	

func handle_camera():
	var new_camera_position = global_position + (get_global_mouse_position() - global_position) * SMOOTH
	$Camera2D/Camera2D.global_position = new_camera_position

		
func get_machinegun_ammo(ammo):
	$SFXAmmo.play()
	if Globals.ammo_machinegun + ammo <= Globals.max_ammo_machinegun:
		Globals.ammo_machinegun  += ammo
	else:
		Globals.ammo_machinegun  = Globals.max_ammo_machinegun
	SignalManager.emit_signal("ammo_changed")
	
func get_blaster_ammo(ammo):
	$SFXAmmo.play()
	if Globals.ammo_blaster + ammo <= Globals.max_ammo_blaster:
		Globals.ammo_blaster  += ammo
	else:
		Globals.ammo_blaster = Globals.max_ammo_blaster
	SignalManager.emit_signal("ammo_changed")
		
func heal(value):
	$SFXHeal.play()
	hp += value
	hp = clamp(hp, 0, hp_max)
	SignalManager.emit_signal("hp_changed", hp * 100/hp_max)

func die():
	camera.apply_shake(1.2,0.75)
	$SFXDied.play()
	move_direction = Vector2.ZERO
	$Shadow.visible = false
	coll_shape.set_deferred("disabled", true)
	$Hurtbox/CollisionShape2D.set_deferred("disabled", true)
	if Globals.character == "fish":
		anim_player.play("death_fish")
	elif Globals.character == "crystal":
		anim_player.play("death_crystal")
	elif Globals.character == "eyes":
		anim_player.play("death_eyes")
	Globals.is_alive = false
	is_alive = false
	

func _on_Player_hp_changed(_new_hp):
	if hp > 0:
		$SFXScream.play()

func _on_AnimationPlayer_animation_finished(anim_name):
	if anim_name == "death_fish" or anim_name == "death_crystal" or anim_name == "death_eyes":
		SignalManager.emit_signal("player_die")

func set_hp(value):
	if value != hp:
		hp = clamp(value, 0, hp_max) # clamp health
		SignalManager.emit_signal("hp_changed", hp)
		if hp <= 0 and is_alive:
			die()

func get_hp():
	return hp
	
func set_hp_max(value):
	if value != hp_max:
		hp_max = max(0, value)

func receive_damage(damage):
	hp -= damage
	# blink
	animated_sprite.material.set("shader_parameter/active",true)
	await get_tree().create_timer(0.1).timeout
	animated_sprite.material.set("shader_parameter/active",false)
	await get_tree().create_timer(0.1).timeout
	animated_sprite.material.set("shader_parameter/active",true)
	await get_tree().create_timer(0.1).timeout
	animated_sprite.material.set("shader_parameter/active",false)
	await get_tree().create_timer(0.1).timeout

	SignalManager.emit_signal("hp_changed", hp)

	
func knockback_force(damage_pos: Vector2, damage: int):
	if is_knockback:
		var knockback_direction = damage_pos.direction_to(self.global_position)  # direction
		var knockback_strength = damage * knockback_modifier                     # strenght
		var knockback = knockback_direction * knockback_strength                 # vector
		global_position += knockback # new position

func dash():
	is_dashing = true
	particles.emitting = true
	ghost_timer.start()
	tween = get_tree().create_tween()
	tween.tween_property(self, "position", position + velocity * 1.45, 0.85)
	await  tween.finished
	ghost_timer.stop()
	is_dashing = false
	particles.emitting = false

func add_ghost():
	# dash effect
	var ghost_instance = ghost.instantiate()
	ghost_instance.set_property(position, $AnimatedSprite2D.scale)
	if animated_sprite.flip_h == true:
		ghost_instance.flip_h = true
	else:
		ghost_instance.flip_h = false
	get_tree().current_scene.add_child(ghost_instance)

func _on_ghost_timer_timeout():
	add_ghost()

func change_weapon(weapon):
	$SFXAmmo.play()
	$CurrentWeapon.get_child(0).queue_free()
	var new_weapon = Globals.carried_weapons[weapon].instantiate()
	Globals.current_weapon = str(new_weapon.name)
	print(Globals.current_weapon )
	$CurrentWeapon.add_child(new_weapon)
	SignalManager.emit_signal("weapon_changed")


# check if there is a collision, so we can stop de dashing effect
func _on_dash_area_area_entered(area):
	is_safe_to_dash = false

func _on_dash_area_body_entered(body):
	is_safe_to_dash = false

func _on_dash_area_area_exited(area):
	is_safe_to_dash = true

func _on_dash_area_body_exited(body):
	is_safe_to_dash = true
