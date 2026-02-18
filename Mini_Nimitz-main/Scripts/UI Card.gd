extends Sprite2D

@export_category("Sprites and Scenes")
@onready var boat = $BoatSprite
@onready var plane1 = $Plane1Sprite
@onready var plane2 = $Plane2Sprite
@onready var label = $Label
@onready var counter = $counter
@export var label_text : String

func _ready():
	label.text = label_text
	if label.text == "A":
		boat.visible = true
	if label.text == "S":
		plane1.visible = true
	if label.text == "D":
		plane2.visible = true

func _process(delta):
	pass
