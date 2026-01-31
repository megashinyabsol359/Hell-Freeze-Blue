extends Sprite2D

@onready var muzzle = $Muzzle
@onready var sight = $Sight
@onready var flash = $Flash
@onready var fire_rate = $FireRate
@onready var anim_player = $AnimationPlayer
@onready var camera: Node = get_tree().current_scene.get_node("Player/Camera2D/Camera2D")

@export var bullet: PackedScene = preload("res://Scenes/Player/Bullets/MachineGunBullet.tscn")

func _ready():
	SignalManager.emit_signal("ammo_changed")


func _process(delta):
	# Shoot
	if Globals.is_alive:
		if Input.is_action_pressed("ui_fire") and fire_rate.is_stopped() and Globals.ammo_machinegun > 0:
			$SFXShoot.play()
			shoot()
		
		# Weapon rotation
		look_at(get_global_mouse_position())
		if get_global_mouse_position().x < position.x:
			flip_v = true
		else:
			flip_v = false	
	else:
		visible = false

	
func shoot():
	if bullet:
		Globals.ammo_machinegun -= 1
		SignalManager.emit_signal("ammo_changed")
		anim_player.play("muzzle_flash")
		camera.apply_shake(1,0.2) # strength, fade_time
		var bullet_instance = bullet.instantiate()
		get_tree().current_scene.add_child(bullet_instance)
		bullet_instance.global_position = muzzle.global_position
		bullet_instance.rotation_degrees = rotation_degrees
		fire_rate.start()


func _on_fire_rate_timeout():
	flash.visible = false
