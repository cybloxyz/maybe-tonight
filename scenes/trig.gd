extends Area2D

@export var dial: DialogueResource
@onready var jud: String = "start"

var hantu: bool = false

func mamma():
	if not hantu:
		hantu = true
		DialogueManager.show_dialogue_balloon(dial, jud)
