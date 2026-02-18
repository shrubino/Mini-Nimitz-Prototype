extends Sprite2D

@export_category("Main Stats")
@export var health = 100
@onready var bearing = -90
@onready var bullet_buffer = -30
@export var scan_time = 1
@export var reload_time = 1
@export var max_distance = 150
@onready var loaded = true
@onready var score = 100

@export_category("Sprites and Scenes")
@onready var cannon = $Cannon
@onready var shell = load("res://Scenes/tower_shell.tscn")
@onready var scan_timer = $"Scan Timer"
@onready var reload_timer = $"Reload Timer"
@onready var firing_noise = $FiringNoise

@onready var target : Node2D


func _ready():
	await(get_tree().process_frame)
	add_to_group("Enemies")
	target = find_target()[1]

func take_damage(damage):
	health -= damage
	if health <= 0:
		Globals.score += score
		queue_free()

func _process(delta):
	target = find_target()[1]
	if target != null:
		var to_target = target.global_position - global_position 
		var distance = to_target.length() #this reads out the distance of that last vector, saves that as "distance"
		var angle = to_target.angle() #and the money maker -- finds the angle at which "to_target" sits and saves that for the cannon rotations
		cannon.global_rotation = angle - PI/2
		bearing = angle
		if distance <= max_distance:
			if loaded == true:
				fire_bullet()

func fire_bullet():
	var newbullet = shell.instantiate()
	add_child(newbullet)
	firing_noise.play()
	newbullet.global_position = global_position # - bullet_buffer*Vector2(sin(bearing), cos(bearing))
	loaded = false
	reload_timer.start()

func find_target(): #first this finds an array of all the towers
	var target_list = null
	if get_tree().has_group("Allied Boats"):
		target_list = get_tree().get_nodes_in_group("Allied Boats")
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
		return [null,null] #this prevents craashing when there are no remaining targets


func _on_scan_timer_timeout():
	pass


func _on_reload_timer_timeout():
	loaded = true

func _on_area_2d_area_entered(area):
	pass # Replace with function body.
