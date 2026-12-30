extends Node2D

@onready var player1: CharacterBody2D = $Player1
@onready var player2: CharacterBody2D = $Player2
@onready var camera: Camera2D = $Camera2D
@onready var gelap: CanvasModulate = $xtragelap
@export var enemy: StaticBody2D
@export var animation: AnimationPlayer

var active_index: int = 0
var ending: bool = false

func _ready() -> void:
	gelap.visible = false
	player1.target_follow = player2
	player2.target_follow = player1
	_set_karakter_aktif(0)
	if enemy != null:
		enemy.sudah_mati.connect(_on_enemy_sudah_mati)
		
func _on_enemy_sudah_mati() -> void:
	if ending:
		return
	await get_tree().create_timer(3.0).timeout
	if not ending:
		ending = true
		
		gelap.visible = true
		animation.play("grad")
		await animation.animation_finished
		if ending:
			get_tree().change_scene_to_file("res://scenes/scene_4.tscn")
		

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

	# Kamera mengikuti karakter yang aktif secara halus
	var target_cam := player1 if active_index == 0 else player2
	camera.global_position = camera.global_position.lerp(target_cam.global_position, 10.0 * delta)

func _set_karakter_aktif(index: int) -> void:
	player1.set_active(index == 0)
	player2.set_active(index == 1)
