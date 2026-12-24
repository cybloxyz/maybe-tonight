extends Area2D

@onready var animate: AnimatedSprite2D = $AnimatedSprite2D
@onready var smoke: AnimatedSprite2D = $AnimatedSprite2D2

@export var portal: Area2D 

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

	if portal != null:
		if portal.has_method("buka_portal"):
			portal.buka_portal()
		else:
			portal.visible = true
			portal.set_deferred("monitoring", true)

	if smoke != null:
		smoke.visible = true
		if smoke.sprite_frames != null and smoke.sprite_frames.has_animation("default"):
			smoke.play("default")
		
