extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
var sudah_muncul: bool = false

func _ready() -> void:
	pass
	
func animasi() -> void:
	if not sudah_muncul:
		anim.play("up")
		sudah_muncul = true
	
