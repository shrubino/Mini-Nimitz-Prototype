extends Sprite2D

@onready var bullet = load("res://Scenes/bullet.tscn")
@onready var firing_sound = $"Firing Noise" #CURRENTLY EMPTY
@onready var boat = get_parent()
@onready var bearing = deg_to_rad(boat.bearing)
@onready var timer = $ReloadTimer
@onready var target 
@onready var max_distance = 150
@export var reload_time = 0.25
@onready var loaded = true

func _ready():
	await(get_tree().process_frame)
	timer.wait_time = reload_time

func _process(delta):
	target = find_target()[1] # because find_target() returns an array with a distance and a node, we pull the node with [1]
	if target != null:
		var to_target = target.global_position - global_position #this returns a Vector2 from where I am to the target... or maybe the reverse of that. Then that's saved as "to_target"
		var distance = to_target.length() #this reads out the distance of that last vector, saves that as "distance"
		var angle = to_target.angle() #and the money maker -- finds the angle at which "to_target" sits and saves that for the cannon rotations
		global_rotation = angle
		bearing = angle
		if distance <= max_distance:
			if loaded == true:
				fire_bullet()
	else:
		rotation = 0
		bearing = 0
	pass
	
func fire_bullet():
	var newbullet = bullet.instantiate()
	add_child(newbullet)
	firing_sound.play()
	newbullet.bearing = global_rotation
	newbullet.global_position = global_position
	newbullet.global_rotation = global_rotation
	loaded = false
	timer.start()

func find_target(): #first this finds an array of all the towers
	var target_list = null
	if get_tree().has_group("Enemies"):
		target_list = get_tree().get_nodes_in_group("Enemies")
	var closest_target_array = select_nearest_target(target_list) #this line creates an array with the distance and the node for that distance
	return closest_target_array

func select_nearest_target(target_list):
	var distances = []
	if target_list:
		for target in target_list:
			var to_target = target.global_position - global_position #this returns a Vector2 from where I am to the target... or maybe the reverse of that. Then that's saved as "to_target"
			var distance = to_target.length() #this reads out the distance of that last vector, saves that as "distance"
			var distance_towers_array = [] #this is an empty array that combines a distance and then the node for that distance
			distance_towers_array.append(distance)
			distance_towers_array.append(target)
			distances.append(distance_towers_array)
		distances.sort() #the all-important function: sorting the array by distance. This is an array of arrays
		return distances[0] #we only need the first array in the list, the closest tower
	else:
		return [null,null] #this prevents craashing when there are no remaining towers

func _on_reload_timer_timeout():
	timer.wait_time = randf_range(0.15, 0.2)
	loaded = true
