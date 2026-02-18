extends CharacterBody2D

@export_category("Main Boat Controls")
@export var maxspeed = 150
@export var minspeed = -100
@export var currentspeed = 10
@export var acceleration = 20
@export var deceleration = 17
@export var turnspeed = 17
@export var bearing = 0
@onready var patrol_group = []
@onready var compass_mode = false
@onready var patrol_length = Vector2(0, -300)
@onready var dispatch_angle = 0
@export var health = 100

@export_category("Sprites and Scenes")
@onready var sprite = $Sprite2D
@onready var camera = $Camera2D
@onready var compass = $Sprite2D2
@onready var card1 = $CanvasLayer/Card1
@onready var card2 = $CanvasLayer/Card2
@onready var card3 = $CanvasLayer/Card3
@onready var patrol_boat = load("res://Scenes/patrol_boat.tscn")
@onready var plane1 = load("res://Scenes/plane_1.tscn")
@onready var plane2 = load("res://Scenes/plane_2.tscn")

@export_category("Slot A Controllers")
@export var A_count = 4
@export var A_lauch_time = 100
@onready var action_slot_A : float = 0 #these variables could be done internally within the function to launch
@onready var A_launched = false
@onready var A_slot_count = 0 #I'll need a limit on how many can be launched  also...

@export_category("Slot S Controllers")
@export var S_count = 5
@export var S_lauch_time = 100
@onready var action_slot_S : float = 0
@onready var S_launched = false
@onready var S_slot_count = 0

@export_category("Slot D Controllers")
@export var D_count = 2
@export var D_lauch_time = 100
@onready var action_slot_D : float = 0
@onready var D_launched = false
@onready var D_slot_count = 0

@export_category("Embarassing Patrol Group List") #I know this ain't the best solution but here's what we have for now
@onready var patrol_number = 1
@onready var patrol_groups = []




func _ready():
	compass.visible = false
	velocity = currentspeed * Vector2(cos(deg_to_rad(bearing)), sin(deg_to_rad(bearing)))
	add_to_group("Allied Units")
	add_to_group("Allied Boats")

func _physics_process(delta): #this is all just movement stuff basically
	if not Input.is_action_pressed("Launch + Return"): #No movement while you're directing dispatch groups (ideally this would be "no movement while launching")
		if Input.is_action_just_pressed("Speed Up"):
			currentspeed += acceleration
		if Input.is_action_just_pressed("Slow Down"):
			currentspeed -= deceleration
		if Input.is_action_just_pressed("Left Turn"):
			bearing -= turnspeed
		if Input.is_action_just_pressed("Right Turn"):
			bearing += turnspeed
	velocity = currentspeed * Vector2(cos(deg_to_rad(bearing)), sin(deg_to_rad(bearing)))
	self.rotation = deg_to_rad(bearing)
	speed_and_bearing_corrections()

func speed_and_bearing_corrections():
	if currentspeed >= maxspeed:
		currentspeed = maxspeed
	if currentspeed <= minspeed:
		currentspeed = minspeed
	if bearing == 360:
		bearing = 0
	if bearing == -360:
		bearing = 0
	move_and_slide()
	if cos(deg_to_rad(bearing)) < 0:
		sprite.flip_v = true
	else:
		sprite.flip_v = false
	card1.counter.text = str(A_count)
	card2.counter.text = str(S_count)
	card3.counter.text = str(D_count)

func _process(delta):
	if A_count > 0:
		if Input.is_action_pressed("Action Slot 1"):
			action_slot_A += 2
			var a_ratio : float = action_slot_A/A_lauch_time
			card1.material.set_shader_parameter("cooldown_progress", a_ratio)
		else:
			card1.material.set_shader_parameter("cooldown_progress", 1)
		action_slot_A -= 1
		if action_slot_A <= 0:
			action_slot_A = 0
		if action_slot_A == A_lauch_time:
			launch_A()
			action_slot_A = 0
	if S_count > 0:
		if Input.is_action_pressed("Action Slot 2"):
			action_slot_S += 2
			var s_ratio : float = action_slot_S/S_lauch_time
			card2.material.set_shader_parameter("cooldown_progress", s_ratio)
		else:
			card2.material.set_shader_parameter("cooldown_progress", 1)
		action_slot_S -= 1
		if action_slot_S <= 0:
			action_slot_S = 0
		if action_slot_S == S_lauch_time:
			launch_S()
			action_slot_S = 0
	if D_count > 0:
		if Input.is_action_pressed("Action Slot 3"):
			action_slot_D += 2
			var d_ratio : float = action_slot_D/D_lauch_time
			card3.material.set_shader_parameter("cooldown_progress", d_ratio)
		else:
			card3.material.set_shader_parameter("cooldown_progress", 1)
		action_slot_D -= 1
		if action_slot_D <= 0:
			action_slot_D = 0
		if action_slot_D == D_lauch_time:
			launch_D()
			action_slot_D = 0
	if compass_mode == true:
		compass.visible = true
		dispatch_bearing()
	if compass_mode == false:
		compass.visible = false

func _unhandled_input(event):
	if event.is_action_pressed("Camera Zoom"):
		camera.zoom = Vector2(2,2)
	if event.is_action_released("Camera Zoom"):
		camera.zoom = Vector2(3,3)
	if event.is_action_pressed("Launch + Return"):
		if patrol_group != []:
			compass_mode = true
	if event.is_action_released("Launch + Return") and dispatch_bearing()[1] != 0: #this launches only if you've picked a direction
		compass_mode = false
		dispatch()
	if event.is_action_released("Launch + Return") and dispatch_bearing()[1] == 0: #if you haven't picked one, it just goes away
		compass_mode = false

func dispatch_bearing():
	var newrotation = 0 
	var buttonspressed = 0
	if Input.is_action_pressed("Right Turn"):
		newrotation += 90
		buttonspressed += 1
		if Input.is_action_pressed("Speed Up"):
			newrotation = 45
			buttonspressed -= 1 #this is ugly but it basically just outputs the right thing, which is the bearing of 45 degrees
	if Input.is_action_pressed("Left Turn"):
		newrotation += 270
		buttonspressed += 1
	if Input.is_action_pressed("Slow Down"):
		newrotation += 180
		buttonspressed += 1
	if Input.is_action_pressed("Speed Up"):
		newrotation += 360
		buttonspressed += 1
	if buttonspressed > 0:
		compass.global_rotation = deg_to_rad(newrotation/buttonspressed)
	dispatch_angle = compass.global_rotation
	return [dispatch_angle, buttonspressed]

func dispatch():
	for unit in patrol_group:
		unit.on_patrol = true
		unit.centerpoint = global_position + patrol_length.rotated(dispatch_angle)
	patrol_groups.append(patrol_group)
	patrol_group = []
	patrol_number += 1

func launch_A():
	var newboat = patrol_boat.instantiate()
	get_tree().current_scene.add_child(newboat)
	newboat.mothership = self
	A_slot_count += 1
	A_count -= 1
	patrol_group.append(newboat)

func launch_S():
	var newplane = plane1.instantiate()
	add_child(newplane)
	newplane.mothership = self
	S_slot_count += 1
	S_count -= 1
	patrol_group.append(newplane)

func launch_D(): #boy these sure could be just one function lol
	var newplane = plane2.instantiate()
	add_child(newplane)
	newplane.mothership = self
	D_slot_count += 1
	D_count -= 1
	patrol_group.append(newplane)
	
func take_damage(damage):
	health -= damage
	flash_self()
	if health <= 0:
		queue_free()

func flash_self():
	sprite.material.set_shader_parameter("is_enabled", 1.0)
	await get_tree().create_timer(0.1).timeout
	sprite.material.set_shader_parameter("is_enabled", 0.0)
