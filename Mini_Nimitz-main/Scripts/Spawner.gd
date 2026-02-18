extends Node2D

@export_category("Sprites and Scenes")
@onready var sprite = $Sprite2D
@onready var EnemyPlane = load("res://Scenes/Enemy1.tscn")

func _ready():
	spawn_plane()

func spawn_plane():
	var newplane = EnemyPlane.instantiate()
	add_child(newplane)
	newplane.mothership = self
	
