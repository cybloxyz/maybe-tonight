extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var smoke: AnimatedSprite2D = $AnimatedSprite2D2

@export var jarak_deteksi: float = 80.0
@export var batas_tengah: float = 12.0
@export var default_hadap_kanan: bool = true # ubah ke false kalau sprite aslinya menghadap kiri
@export var pakai_player_aktif_saja: bool = false

func _ready() -> void:
	if anim != null and anim.sprite_frames != null and anim.sprite_frames.has_animation("idle"):
		anim.play("idle")
	if smoke != null:
		smoke.visible = false

func _physics_process(_delta: float) -> void:
	if anim == null or anim.sprite_frames == null:
		return

		var target := _cari_player_target()
		if target == null or global_position.distance_to(target.global_position) > jarak_deteksi:
			_putar_anim("idle")
			return

		var selisih_x := target.global_position.x - global_position.x
		if abs(selisih_x) < batas_tengah:
			var hadap_kiri := selisih_x < 0.0
			anim.flip_h = hadap_kiri if default_hadap_kanan else not hadap_kiri

	_putar_anim("direction")

func _putar_anim(nama: String) -> void:
	if anim.animation != nama and anim.sprite_frames.has_animation(nama):
		anim.play(nama)

func _cari_player_target() -> Node2D:
	var kandidat := get_tree().get_nodes_in_group("player")
	var terdekat: Node2D = null
	var jarak_terdekat := INF

	for p in kandidat:
		if p is not Node2D:
			continue
		if pakai_player_aktif_saja and not bool(p.get("is_active")):
			continue
		var d := global_position.distance_to(p.global_position)
		if d < jarak_terdekat:
			jarak_terdekat = d
			terdekat = p

	return terdekat
	
var _sudah_smoke: bool = false

func smkoi() -> void:
	if _sudah_smoke:
		return
	_sudah_smoke = true

	if anim != null and is_instance_valid(anim):
		anim.queue_free()
		anim = null

	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	if smoke != null and is_instance_valid(smoke):
		smoke.visible = true
		if smoke.sprite_frames != null and smoke.sprite_frames.has_animation("default"):
			smoke.play("default")
