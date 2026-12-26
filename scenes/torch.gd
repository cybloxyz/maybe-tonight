extends Area2D

@onready var torch: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	torch.play("idle")
