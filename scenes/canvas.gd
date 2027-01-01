extends CanvasLayer

@onready var tombol_buku: TextureButton = $TextureButton
@onready var buku_ui: CanvasLayer = $UI
# Ambil node Control "halamanUI" di dalam UI.tscn karena CanvasLayer tidak bisa di-scale
@onready var konten_buku: Control = $UI/halamanUI

var sedang_animasi: bool = false

func _ready() -> void:
	if buku_ui != null:
		buku_ui.visible = false
		
	# Atur titik pusat (pivot) tombol ke tengah agar membal simetris dari tengah
	if tombol_buku != null:
		tombol_buku.pivot_offset = tombol_buku.size / 2.0
		if not tombol_buku.pressed.is_connected(_on_tombol_buku_pressed):
			tombol_buku.pressed.connect(_on_tombol_buku_pressed)
			
	# Atur titik pusat buku ke tengah layar
	if konten_buku != null:
		konten_buku.pivot_offset = konten_buku.size / 2.0

func _on_tombol_buku_pressed() -> void:
	if sedang_animasi or buku_ui == null or konten_buku == null:
		return
	sedang_animasi = true
	
	# Pastikan pivot selalu di tengah ukuran terbaru
	tombol_buku.pivot_offset = tombol_buku.size / 2.0
	konten_buku.pivot_offset = konten_buku.size / 2.0
	
	# 1. Efek Bounce pada TextureButton (mengecil cepat lalu membal kembali)
	var tween_btn := create_tween()
	tween_btn.tween_property(tombol_buku, "scale", Vector2(0.8, 0.8), 0.08).set_trans(Tween.TRANS_SINE)
	tween_btn.tween_property(tombol_buku, "scale", Vector2(1.0, 1.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# 2. Efek Bounce saat Buku Muncul atau Ditutup
	if not buku_ui.visible:
		# BUKA BUKU: mulai dari skala kecil (0.5) lalu membal ke ukuran penuh (1.0)
		konten_buku.scale = Vector2(0.5, 0.5)
		konten_buku.modulate.a = 0.0
		buku_ui.visible = true
		
		var tween_ui := create_tween().set_parallel(true)
		tween_ui.tween_property(konten_buku, "scale", Vector2(1.0, 1.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween_ui.tween_property(konten_buku, "modulate:a", 1.0, 0.2)
		await tween_ui.finished
	else:
		# TUTUP BUKU: mengecil cepat lalu sembunyikan
		var tween_ui := create_tween().set_parallel(true)
		tween_ui.tween_property(konten_buku, "scale", Vector2(0.6, 0.6), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween_ui.tween_property(konten_buku, "modulate:a", 0.0, 0.15)
		await tween_ui.finished
		buku_ui.visible = false
		
	sedang_animasi = false
