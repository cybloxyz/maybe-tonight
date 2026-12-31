extends Node2D

@onready var player1: CharacterBody2D = $Player1
@onready var player2: CharacterBody2D = $Player2
@onready var camera: Camera2D = $Camera2D
@onready var gelap: CanvasModulate = $xtragelap
@onready var lampu: PointLight2D = $PointLight2D
@onready var animat: AnimationPlayer = $AnimationPlayer
@export var RESOUCE: DialogueResource
@onready var judul: String = "start"

var active_index: int = 0
var sudah_aktif: bool = false

func _ready() -> void:
	gelap.visible = true
	lampu.visible = true
	player1.target_follow = null
	player2.target_follow = null
	_set_karakter_aktif(0)

	hidupin()

func hidupin() -> void:
	if not sudah_aktif:
		sudah_aktif = true
		animat.play("grad")
		await animat.animation_finished
		gelap.visible = false
		lampu.visible = false
		
		await get_tree().create_timer(1.0).timeout
		if RESOUCE != null:
			buka_dialog(RESOUCE, judul)
		

func buka_dialog(resource: Resource, title: String = "start") -> void:
	CahayaGlobal.set_dialog_aktif(true)
	var balloon := DialogueManager.show_dialogue_balloon(resource, title)
	if balloon != null:
		await balloon.tree_exited
	else:
		await DialogueManager.dialogue_ended
	CahayaGlobal.set_dialog_aktif(false)


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ganti_karakter"):
		active_index = 1 if active_index == 0 else 0
		_set_karakter_aktif(active_index)

	var target_cam := player1 if active_index == 0 else player2
	camera.global_position = camera.global_position.lerp(target_cam.global_position, 10.0 * delta)

func _set_karakter_aktif(index: int) -> void:
	player1.set_active(index == 0)
	player2.set_active(index == 1)
