extends CanvasLayer

@onready var tombol_buku: TextureButton = $TextureButton
@onready var buku_ui: CanvasLayer = $UI
@onready var konten_buku: Control = $UI/halamanUI

var sedang_animasi: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if buku_ui != null:
		buku_ui.visible = false
		
	if tombol_buku != null:
		tombol_buku.pivot_offset = tombol_buku.size / 2.0
		if not tombol_buku.pressed.is_connected(_on_tombol_buku_pressed):
			tombol_buku.pressed.connect(_on_tombol_buku_pressed)
			
	if konten_buku != null:
		konten_buku.pivot_offset = konten_buku.size / 2.0
		# Sambungkan sinyal tombol keluar yang ada di dalam UI buku
		if konten_buku.has_signal("tutup_diminta") and not konten_buku.tutup_diminta.is_connected(tutup_buku):
			konten_buku.tutup_diminta.connect(tutup_buku)

func _on_tombol_buku_pressed() -> void:
	if sedang_animasi or buku_ui == null or konten_buku == null:
		return
		
	tombol_buku.pivot_offset = tombol_buku.size / 2.0
	var tween_btn := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_btn.tween_property(tombol_buku, "scale", Vector2(0.8, 0.8), 0.08).set_trans(Tween.TRANS_SINE)
	tween_btn.tween_property(tombol_buku, "scale", Vector2(1.0, 1.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	if not buku_ui.visible:
		buka_buku()
	else:
		tutup_buku()

func buka_buku() -> void:
	if sedang_animasi or buku_ui.visible:
		return
	sedang_animasi = true
	
	konten_buku.pivot_offset = konten_buku.size / 2.0
	get_tree().paused = true
	
	konten_buku.scale = Vector2(0.5, 0.5)
	konten_buku.modulate.a = 0.0
	buku_ui.visible = true
	
	var tween_ui := create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_ui.tween_property(konten_buku, "scale", Vector2(1.0, 1.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween_ui.tween_property(konten_buku, "modulate:a", 1.0, 0.2)
	await tween_ui.finished
	
	sedang_animasi = false

func tutup_buku() -> void:
	if sedang_animasi or not buku_ui.visible:
		return
	sedang_animasi = true
	
	konten_buku.pivot_offset = konten_buku.size / 2.0
	var tween_ui := create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_ui.tween_property(konten_buku, "scale", Vector2(0.6, 0.6), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween_ui.tween_property(konten_buku, "modulate:a", 0.0, 0.15)
	await tween_ui.finished
	
	buku_ui.visible = false
	get_tree().paused = false
	sedang_animasi = false
