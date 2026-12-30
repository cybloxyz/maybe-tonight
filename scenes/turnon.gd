extends Area2D

@export var hitam: PointLight2D

var sudah_hidup = false

func _ready() -> void:
	hitam.visible = false

func hidup() -> void:
	if not sudah_hidup:
		hitam.visible = true
		sudah_hidup = true
	
	
