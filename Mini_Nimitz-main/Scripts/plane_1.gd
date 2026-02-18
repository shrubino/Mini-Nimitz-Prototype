extends CharacterBody2D

@export_category("Main Movement Controls")
@export var currentspeed = randi_range(68,73)
@export var maxspeed = 150
@export var minspeed = 0
@export var turnrate  = 1
@export var counter_flyer = randi_range(0,1)
@export var bearing = 0
@onready var target_position : Vector2
@onready var centerpoint : Vector2

@export_category("Sprites and Scenes")
@onready var sprite = $Sprite2D
@onready var patrol_timer = $PatrolTimer
@onready var mothership : Node2D

@export_category("Stats")
@export var follow_radius = randi_range(40, 60)
@onready var on_patrol = false
@onready var is_attacking = false
@onready var base_attack_distance = 150
@onready var patrol_attack_distance = 200 #I still haven't used this yet in the script
@onready var health = 50

func _ready():
	add_to_group("Allied Planes")
	add_to_group("Allies")
	await(get_tree().process_frame)
	set_as_top_level(true)
	centerpoint = mothership.global_position
	global_position = centerpoint
	sprite.play("default")

func _process(delta):
	search_for_targets()
	if on_patrol == false and is_attacking == false:
		centerpoint = mothership.global_position
		fly_in_circles()
	if on_patrol == true:
		fly_in_circles()
	speed_and_bearing_corrections()
	
func speed_and_bearing_corrections():
	if currentspeed >= maxspeed:
		currentspeed = maxspeed
	if currentspeed <= minspeed:
		currentspeed = minspeed
	if bearing >= 360:
		bearing = 0
	if bearing <= -360:
		bearing = 0

func search_for_targets():
	var nearest_target = find_targets()[1]
	if nearest_target != null:
		var to_target = nearest_target.global_position - global_position #this returns a Vector2 from where I am to the target... or maybe the reverse of that. Then that's saved as "to_target"
		var distance = to_target.length() #this reads out the distance of that last vector, saves that as "distance"
		if distance <= base_attack_distance:
			is_attacking = true
			centerpoint = nearest_target.global_position
			fly_in_circles()
		else:
			is_attacking = false
	

func fly_in_circles():
	if counter_flyer == 0:
		bearing += turnrate
	if counter_flyer == 1:
		bearing -= turnrate
	target_position = centerpoint + (follow_radius * Vector2(cos(deg_to_rad(bearing)), sin(deg_to_rad(bearing))))
	
	
func _physics_process(delta):
	var direction_vector = (target_position - global_position)
	velocity = currentspeed * direction_vector.normalized()
	global_rotation = direction_vector.angle()
	move_and_slide()

func find_targets(): #first this finds an array of all the towers
	var target_list = null
	if get_tree().has_group("Enemies"):
		target_list = get_tree().get_nodes_in_group("Enemies")
	var closest_target_array = select_nearest_target(target_list) #this line creates an array with the distance and the node for that distance
	return closest_target_array #returned array is a list of targets, in order of distance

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
		return [null,null] #this prevents crashing when there are no remaining towers
		
func take_damage(damage):
	health -= damage
	if health <= 0:
		queue_free()
