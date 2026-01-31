extends Camera2D

const SCREEN_SIZE = Vector2(320,180)
var current_screen = Vector2.ZERO

var rng = RandomNumberGenerator.new()

#@export var random_strength = 30
var shake_fade = 0
var shake_strength = 0

var strength = 0
var fade_time = 0

func _ready():
	set_as_top_level(true)
	global_position = get_parent().global_position
	update_screen(current_screen)
	
func _physics_process(delta):
	var parent_screen = (get_parent().global_position / SCREEN_SIZE).floor()
	
	if not parent_screen.is_equal_approx(current_screen):
		update_screen(parent_screen)
		pass
	
	# debug
	#if Input.is_action_just_pressed("shake"):
		#apply_shake(strength, fade_time)
		
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0 , shake_fade * delta)
		offset = random_offset()

func update_screen(new_screen):
	current_screen = new_screen
	global_position = current_screen * SCREEN_SIZE + SCREEN_SIZE * 0.5

func apply_shake(force, fadetime):
	shake_strength = force
	shake_fade = pow(fadetime, -1)
	
func random_offset() -> Vector2:
	return Vector2(rng.randf_range(-shake_strength, shake_strength), rng.randf_range(-shake_strength, shake_strength))
