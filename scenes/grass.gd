extends Area2D

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D
var sudah_muncul: bool = false
var mati: bool = false

func _ready() -> void:
	# 1. Awalnya tidak ada (tersembunyi)
	anima.visible = false
	anima.stop()
	
	# Hubungkan sinyal area_entered agar jika kena peluru cahaya Player 2 dari jauh juga langsung turun
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	
func animasi() -> void:
	# Dipanggil saat kena Player 1 (Yellow)
	if not sudah_muncul and not mati:
		sudah_muncul = true
		anima.visible = true
		anima.play("up")
	
func anim() -> void:
	# Dipanggil saat ditembak Player 2 (Ghost)
	if sudah_muncul and not mati:
		mati = true
		anima.play("down")
		# Matikan grup damage setelah turun agar tidak melukai Player 1 lagi
		remove_from_group("grass")
		remove_from_group("grass2")
		remove_from_group("danger")

func _on_area_entered(area: Area2D) -> void:
	# Deteksi jika terkena peluru cahaya dari Player 2 (Ghost)
	if sudah_muncul and not mati:
		if "is_suar" in area or area.is_in_group("peluru") or area.is_in_group("cahaya"):
			anim()
			area.queue_free()
