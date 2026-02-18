"""
THIS IS THE CODE GRAVEYARD FOR MAKING SURE I DON'T DELETE SOMETHING I NEEDED FROM EARLIER

FROM the cannon code, the original tracker for targets used a raycast to find the angle and distance to target:
THese were in the _process() func:
		
		var angle_to_target: float = global_position.direction_to(target.global_position).angle() #this gets the angle to target from find_target()
		raycast.target_position = raycast.to_local(target.global_position).limit_length(max_distance) #this sets the target position 

Here's the cannon target finder for one node:
func find_target():
	var new_target: Node2D = null
	if get_tree().has_group("Towers"):
		print(get_tree().get_nodes_in_group("Towers"))
		new_target = get_tree().get_nodes_in_group("Towers")[0]
	return new_target


# This was a UI element that popped out a card from the side 
#func pop_out_card(unit):
#	var tween = get_tree().create_tween()
#	tween.tween_property(card1, "position", Vector2(95, 494), 0.5)

#func fly_in_circles():
#	if counter_flyer == 0:
#		bearing += turnrate
#	if counter_flyer == 1:
#		bearing -= turnrate
#	target_position = centerpoint #+ (follow_radius * Vector2(cos(deg_to_rad(bearing)), sin(deg_to_rad(bearing))))







ALL PATROL BOAT CODE: 
extends CharacterBody2D

@export var maxspeed = 150
@export var currentspeed = 40
@export var turnspeed = 200
@export var bearing = 0
@onready var sprite = $Sprite2D
@onready var mothership : Node2D
@onready var target_position : Vector2
@export var follow_radius = randi_range(80, 110)
@onready var centerpoint : Vector2
@onready var on_patrol = false

func _ready():
	await(get_tree().process_frame)
	set_as_top_level(true)
	centerpoint = mothership.global_position

func _process(delta):
	if on_patrol == false:
		centerpoint = mothership.global_position
	var new_bearing = bearing + randi_range(0, 1) * turnspeed * delta
	bearing = lerp_angle(bearing, new_bearing, 0.1)
	target_position = lerp(global_position, find_target_position(), 0.1)

func find_target_position():
	var target_pos = centerpoint + (follow_radius * Vector2(cos(deg_to_rad(bearing)), sin(deg_to_rad(bearing))))
	return target_pos
	
func _physics_process(delta):
	var direction_vector = (target_position - global_position)
	velocity = currentspeed * direction_vector.normalized()
	global_rotation = direction_vector.angle()
	move_and_slide()









"""
