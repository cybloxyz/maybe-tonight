extends ProgressBar

@export var target_enemy: StaticBody2D # Opsional: Tarik node Enemy ke sini di Inspector
@export var label_hp: Label
@export var sembunyikan_saat_penuh: bool = false # Ubah ke true jika bar cuma muncul setelah enemy dipukul
@export var sembunyikan_saat_mati: bool = true

@export var warna_penuh: Color = Color(0.9, 0.25, 0.25, 1.0)    # merah (standar bar musuh)
@export var warna_menengah: Color = Color(1.0, 0.55, 0.15, 1.0) # oranye
@export var warna_kritis: Color = Color(0.6, 0.1, 0.1, 1.0)     # merah tua
@export var tampilkan_angka: bool = true
@export var pakai_tween: bool = true

var _fill_style: StyleBoxFlat
var _hp_tween: Tween

func _ready() -> void:
	min_value = 0.0
	show_percentage = false
	_siapkan_fill_style()

	if label_hp == null:
		label_hp = get_node_or_null("Label") as Label

	# Jika target_enemy belum diisi di Inspector, otomatis ambil induknya (jika ditaruh di dalam Enemy)
	if target_enemy == null and get_parent() is StaticBody2D:
		target_enemy = get_parent() as StaticBody2D

	if target_enemy != null:
		hubungkan_enemy(target_enemy)

func _siapkan_fill_style() -> void:
	var sb := get_theme_stylebox("fill")
	if sb is StyleBoxFlat:
		_fill_style = sb.duplicate() as StyleBoxFlat
		add_theme_stylebox_override("fill", _fill_style)

func hubungkan_enemy(enemy: StaticBody2D) -> void:
	if enemy == null:
		return
	target_enemy = enemy
	
	if target_enemy.has_signal("hp_berubah"):
		if not target_enemy.hp_berubah.is_connected(_on_hp_berubah):
			target_enemy.hp_berubah.connect(_on_hp_berubah)

	if "max_hp" in target_enemy and "hp" in target_enemy:
		_on_hp_berubah(int(target_enemy.hp), int(target_enemy.max_hp))

func _on_hp_berubah(sisa_hp: int, max_hp: int) -> void:
	var maks := maxf(float(max_hp), 1.0)
	var sekarang := clampf(float(sisa_hp), 0.0, maks)
	max_value = maks

	if sembunyikan_saat_mati and sekarang <= 0.0:
		visible = false
	elif sembunyikan_saat_penuh and sekarang >= maks:
		visible = false
	else:
		visible = true

	if pakai_tween:
		if _hp_tween != null and _hp_tween.is_valid():
			_hp_tween.kill()
		_hp_tween = create_tween()
		_hp_tween.tween_property(self, "value", sekarang, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		value = sekarang

	var rasio := sekarang / maks
	var warna_aktif := _warna_dari_rasio(rasio)
	if _fill_style != null:
		_fill_style.bg_color = warna_aktif
	else:
		modulate = warna_aktif

	if label_hp != null:
		if tampilkan_angka:
			label_hp.text = "%d / %d" % [int(sekarang), int(maks)]
			label_hp.visible = true
		else:
			label_hp.visible = false

func _warna_dari_rasio(rasio: float) -> Color:
	if rasio <= 0.34:
		return warna_kritis
	if rasio <= 0.67:
		return warna_menengah
	return warna_penuh
