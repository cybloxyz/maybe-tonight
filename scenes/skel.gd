extends Area2D

@onready var animate: AnimatedSprite2D = $AnimatedSprite2D
@onready var smoke: AnimatedSprite2D = $AnimatedSprite2D2

var muncul: bool = false

func _ready() -> void:
	if smoke != null:
		smoke.visible = false

func anim() -> void:
	if muncul or animate == null:
		return
	muncul = true
	animate.play("default")

	await animate.animation_finished
	
	get_tree().call_group("light", "hide")
	get_tree().call_group("gelap", "hide")
	get_tree().call_group("portal", "show")

	if smoke != null:
		smoke.visible = true
		if smoke.sprite_frames != null and smoke.sprite_frames.has_animation("default"):
			smoke.play("default")
		
