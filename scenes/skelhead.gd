extends Area2D


@export var speaker_aliases: Array[String] = []
@onready var speech: AnimatedSprite2D = $AnimatedSprite2D2

func _ready() -> void:
	CahayaGlobal.daftarkan_pembicara(self, speaker_aliases)

func set_talking(active: bool) -> void:
	if speech == null:
		return
	speech.visible = active
	if active and speech.sprite_frames != null and speech.sprite_frames.has_animation("default"):
		speech.play("default")
	elif not active:
		speech.stop()
