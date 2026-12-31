extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var sudah: bool = false

func _ready() -> void:
	pass
	
func hidup() -> void:
	if not sudah:
		anim.play("up")
func mati():
	anim.play("down")
	
