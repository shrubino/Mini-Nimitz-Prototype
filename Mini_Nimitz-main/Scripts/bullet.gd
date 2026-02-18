extends Area2D

@onready var cannon = get_parent()
@export var bulletspeed = 15
@onready var bearing = cannon.bearing
@onready var movement
@onready var damage = 1
@onready var wobble = Vector2(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5))

func _ready():
	movement = Vector2.RIGHT.rotated(bearing) * bulletspeed + wobble
	set_as_top_level(true)
	start_countdown()

func _physics_process(delta):
	global_position += movement

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()

func _on_area_shape_entered(area_rid, area, area_shape_index, local_shape_index):
	area.get_parent().take_damage(1) #there's gotta be a better way than this
	queue_free()

func start_countdown():
	await get_tree().create_timer(0.1).timeout
	queue_free()
