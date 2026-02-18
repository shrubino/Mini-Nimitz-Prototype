extends CharacterBody2D

@export_category("Main Movement Controls")
@export var currentspeed = randi_range(68,73)
@export var maxspeed = 150
@export var minspeed = 0
@export var turnspeed  = 1
@onready var bearing_offset = randi_range(-200, 200)
@export var bearing = 0 
@onready var target_position : Vector2
@onready var centerpoint : Vector2

@export_category("Sprites and Scenes")
@onready var sprite = $Sprite2D
@onready var mothership : Node2D

@export_category("Stats")
@export var follow_radius = randi_range(90, 110)
@onready var on_patrol = false
@onready var is_attacking = false
@onready var base_attack_distance = 150
@onready var patrol_attack_distance = 200 #I still haven't used this yet in the script
@onready var health = 50

func _ready():
	add_to_group("Allied Boats")
	add_to_group("Allies")
	await(get_tree().process_frame)
	#set_as_top_level(true)
	centerpoint = mothership.global_position
	global_position = mothership.global_position + Vector2(follow_radius, follow_radius)

func speed_and_bearing_corrections():
	if currentspeed >= maxspeed:
		currentspeed = maxspeed
	if currentspeed <= minspeed:
		currentspeed = minspeed
	if bearing >= 360:
		bearing = 0
	if bearing <= -360:
		bearing = 0

func _process(delta):
	if on_patrol == false:
		centerpoint = mothership.global_position
	var new_bearing = bearing + randi_range(0, 1) * turnspeed * delta
	bearing = lerp_angle(bearing, new_bearing, 0.1)
	target_position = lerp(global_position, find_target_position(), 0.1)

func find_target_position():
	var angle = deg_to_rad(bearing + bearing_offset)
	return centerpoint + (follow_radius * Vector2(cos(angle), sin(angle)))

func _physics_process(delta):
	var direction_vector = (target_position - global_position)
	velocity = currentspeed * direction_vector
	global_rotation = direction_vector.angle() - PI/2
	move_and_slide()
		
func take_damage(damage):
	health -= damage
	if health <= 0:
		queue_free()
