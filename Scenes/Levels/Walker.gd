extends Node2D
class_name Walker

const DIRECTIONS = [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN]
var pos = Vector2.ZERO
var direction = Vector2.RIGHT
var borders = Rect2()
var step_history = [] # record the steps
var step_since_turn = 0 # avoid super long hallways
var chance_to_change_pos = 0.75
var steps_to_change_pos = 2
var rooms = []

func _init(starting_pos, new_borders):
	# the starting position must be inside the borders
	assert(new_borders.has_point(starting_pos))
	pos = starting_pos
	step_history.append(pos)
	borders = new_borders

func walk(steps):
	place_room(pos)
	for s in steps:
		# avoid long hallways
		if randf() <= chance_to_change_pos or step_since_turn >= steps_to_change_pos:
			change_direction()
			
		if step():
			step_history.append(pos) # add the new position to the history
		else:
			change_direction()
	return step_history
			
	
func step():
	var target_pos = pos + direction
	if borders.has_point(target_pos):
		step_since_turn += 1
		pos = target_pos
		return true
	else:
		return false
	
func change_direction():
	place_room(pos)
	step_since_turn = 0
	var directions = DIRECTIONS.duplicate()
	directions.erase(direction) # remove the current direction
	directions.shuffle()
	direction = directions.pop_front() # grab the first direction of the list
	while not borders.has_point(pos + direction):
		direction = directions.pop_front()

func create_room(pos, size):
	return {pos = pos, size = size}

func place_room(pos):
	var size = Vector2(randi() % 2 + 1, randi() % 2 + 1)
	var top_left_corner = (pos - size /2).ceil()
	rooms.append(create_room(pos, size))
	for y in size.y:
		for x in size.x:
			var new_step = top_left_corner + Vector2(x,y)
			if borders.has_point(new_step):
				step_history.append(new_step)
