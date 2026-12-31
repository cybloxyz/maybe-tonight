extends Node2D

@onready var player1: CharacterBody2D = $Player1
@onready var player2: CharacterBody2D = $Player2
@onready var camera: Camera2D = $Camera2D
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var tile1: TileMapLayer = $TileMapLayer
@onready var tile2: TileMapLayer = $TileMapLayer2
@onready var tile3: TileMapLayer = $TileMapLayer3
@onready var tile4: TileMapLayer = $TileMapLayer4
@onready var colshape: CollisionShape2D = $areaubah/CollisionShape2D

var WAKTU_TUNGGU: float = 1.2
static var sudah: bool = false

const DIALOG_OTOMATIS = preload("res://dialogue/scene2.dialogue")

var active_index: int = 0

func _ready() -> void:
	
	# Saling menargetkan satu sama lain
	player1.target_follow = player2
	player2.target_follow = player1

	_atur_tile(false)
	$StaticBody2D4/Torch.dimatikan.connect(_atur_tile.bind(true), CONNECT_DEFERRED)
	$StaticBody2D4/Torch.hittorch.connect(_atur_tile2.bind(true), CONNECT_DEFERRED)
	
	await get_tree().create_timer(WAKTU_TUNGGU).timeout
	if not sudah:
		sudah = true
		buka_dialog(DIALOG_OTOMATIS, "start")
	_set_karakter_aktif(0)

func buka_dialog(resource: Resource, title: String = "start") -> void:
	CahayaGlobal.set_dialog_aktif(true)
	var balloon := DialogueManager.show_dialogue_balloon(resource, title)
	if balloon != null:
		await balloon.tree_exited
		CahayaGlobal.cutscene_aktif = true
		await get_tree().create_timer(0.5).timeout
		anim.play("see")
		await anim.animation_finished
		CahayaGlobal.cutscene_aktif = false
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
	
func _atur_tile(torch_mati: bool) -> void:
	tile1.visible = not torch_mati
	tile1.collision_enabled = not torch_mati
	for t in [tile2, tile3]:
		t.visible = torch_mati
		t.collision_enabled = torch_mati
		
func _atur_tile2(torch_hit: bool) -> void:
	for t in [tile2, tile4]:
		t.visible = torch_hit
		t.collision_enabled = torch_hit

	tile3.visible = not torch_hit
	tile3.collision_enabled = not torch_hit

	colshape.disabled = torch_hit
