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
static var suda_baca: bool = false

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
		if RESOUCE != null and not suda_baca:
			suda_baca = true
			buka_dialog(RESOUCE, judul)
		

func buka_dialog(resource: Resource, title: String = "start") -> void:
	CahayaGlobal.set_dialog_aktif(true)
	var balloon := DialogueManager.show_dialogue_balloon(resource, title)
	if balloon != null:
		await balloon.tree_exited
	else:
		await DialogueManager.dialogue_ended
	CahayaGlobal.set_dialog_aktif(false)


# Tambahkan variabel ini di bagian atas scene_4.gd bersama variabel lainnya:
var pakai_kamera_khusus: bool = false
var posisi_kamera_khusus: Vector2 = Vector2.ZERO

# Ganti fungsi _process(delta) menjadi seperti ini:
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ganti_karakter"):
		active_index = 1 if active_index == 0 else 0
		_set_karakter_aktif(active_index)

	if not is_instance_valid(camera):
		return

	# Jika sedang fokus ke objek khusus (seperti key), arahkan kamera ke sana
	if pakai_kamera_khusus:
		camera.global_position = camera.global_position.lerp(posisi_kamera_khusus, 8.0 * delta)
	else:
		var target_cam := player1 if active_index == 0 else player2
		if is_instance_valid(target_cam):
			camera.global_position = camera.global_position.lerp(target_cam.global_position, 10.0 * delta)

# Tambahkan 2 fungsi ini di bagian bawah scene_4.gd:
func fokus_kamera_ke(posisi: Vector2) -> void:
	posisi_kamera_khusus = posisi
	pakai_kamera_khusus = true

func kembalikan_kamera() -> void:
	pakai_kamera_khusus = false

func _set_karakter_aktif(index: int) -> void:
	if is_instance_valid(player1):
		player1.set_active(index == 0)
	if is_instance_valid(player2):
		player2.set_active(index == 1)
