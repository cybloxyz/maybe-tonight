extends Area2D

@export var file_dialog: DialogueResource
@export var file_dialog2: DialogueResource
@export var judul_dialog: String = "start"

@export var anim: AnimationPlayer

var sudah_dipicu: bool = false
var sudah_dipicu2: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player1" and not sudah_dipicu:
		sudah_dipicu = true
		body.kunci_diam()

		if file_dialog != null:
			DialogueManager.show_dialogue_balloon(file_dialog, judul_dialog)
		return

	if body.name == "Player2" and not sudah_dipicu2:
		sudah_dipicu2 = true
		if body.has_method("set_stay_mode"):
			body.set_stay_mode(true)
		if file_dialog2 != null:
			DialogueManager.show_dialogue_balloon(file_dialog2, judul_dialog)
