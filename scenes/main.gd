extends Node2D

@onready var player1: CharacterBody2D = $Player1
@onready var player2: CharacterBody2D = $Player2
@onready var camera: Camera2D = $Camera2D

var active_index: int = 0

func _ready() -> void:
	# Saling menargetkan satu sama lain
	player1.target_follow = player2
	player2.target_follow = player1
	_set_karakter_aktif(0)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ganti_karakter"):
		active_index = 1 if active_index == 0 else 0
		_set_karakter_aktif(active_index)

	# Kamera mengikuti karakter yang aktif secara halus
	var target_cam := player1 if active_index == 0 else player2
	camera.global_position = camera.global_position.lerp(target_cam.global_position, 10.0 * delta)

func _set_karakter_aktif(index: int) -> void:
	player1.is_active = (index == 0)
	player2.is_active = (index == 1)
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	# Jika yang jatuh adalah cewek kuning -> ulang scene (keduanya hilang/reset)
	if body.is_in_group("cewek") or body == player2:
		get_tree().call_deferred("reload_current_scene")
		
	# Jika yang jatuh adalah hantu -> hantu langsung muncul lagi di dekat cewek kuning
	elif body.is_in_group("hantu") or body == player1:
		_respawn_hantu()

func _respawn_hantu() -> void:
	player1.velocity = Vector2.ZERO
	player1.global_position = player2.global_position + Vector2(-25.0, -20.0)
	
	# Opsional: otomatis kembalikan kendali kamera & indikator ke cewek kuning jika sedang memakai hantu
	if active_index == 0:
		active_index = 1
		_set_karakter_aktif(1)

func _game_over_p1() -> void:
	await Diesign.munculkan(1.5)
	get_tree().call_deferred("reload_current_scene")
	

	
