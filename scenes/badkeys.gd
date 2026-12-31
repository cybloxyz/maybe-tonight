extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
static var sudah_diambil: bool = false

func _ready() -> void:
	anim.play("default")

func pudar(durasi: float = 1.0) -> void:
	if sudah_diambil:
		return
	sudah_diambil = true
	
	var scene_utama := get_tree().current_scene
	if scene_utama != null and scene_utama.has_method("fokus_kamera_ke"):
		scene_utama.fokus_kamera_ke(global_position)
		
	await get_tree().create_timer(2.0).timeout
	
	anim.self_modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(anim, "self_modulate:a", 0.0, durasi)
	await tween.finished
	
	if scene_utama != null and scene_utama.has_method("kembalikan_kamera"):
		scene_utama.kembalikan_kamera()
		
	queue_free() 
