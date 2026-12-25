extends ProgressBar

@export var label_hp: Label
@export var warna_penuh: Color = Color(0.2, 0.9, 0.45, 1.0)     # hijau
@export var warna_menengah: Color = Color(1.0, 0.85, 0.15, 1.0) # kuning
@export var warna_kritis: Color = Color(0.95, 0.25, 0.25, 1.0)  # merah
@export var tampilkan_angka: bool = true
@export var pakai_tween: bool = true

var _fill_style: StyleBoxFlat
var _hp_tween: Tween
var _target_player: Node

func _ready() -> void:
	min_value = 0.0
	show_percentage = false
	_siapkan_fill_style()

	if label_hp == null:
		label_hp = get_node_or_null("Label") as Label

	# Coba hubungkan otomatis ke player yang ada di scene aktif
	call_deferred("_hubungkan_ke_player")

func _process(_delta: float) -> void:
	# Kalau player lama sudah hilang, cari player yang baru
	if not is_instance_valid(_target_player):
		_hubungkan_ke_player()
		
func _siapkan_fill_style() -> void:
	var sb := get_theme_stylebox("fill")
	if sb is StyleBoxFlat:
		_fill_style = sb.duplicate() as StyleBoxFlat
		add_theme_stylebox_override("fill", _fill_style)

func _hubungkan_ke_player() -> void:
	var root := get_tree().current_scene
	if root == null:
		return

	# Cari node yang punya signal hp_changed (bisa player aktif atau controller)
	var kandidat := _cari_node_hp(root)
	if kandidat != null:
		hubungkan_player(kandidat)

func _cari_node_hp(node: Node) -> Node:
	if node.has_signal("hp_changed"):
		return node
	for child in node.get_children():
		var hasil := _cari_node_hp(child)
		if hasil != null:
			return hasil
	return null

func hubungkan_player(player: Node) -> void:
	if player == null:
		return
	if _target_player != null and is_instance_valid(_target_player) and _target_player.hp_changed.is_connected(_on_hp_changed):
		_target_player.hp_changed.disconnect(_on_hp_changed)

	_target_player = player
	if not _target_player.hp_changed.is_connected(_on_hp_changed):
		_target_player.hp_changed.connect(_on_hp_changed)

	if "max_hp" in _target_player and "hp" in _target_player:
		_on_hp_changed(int(_target_player.hp), int(_target_player.max_hp))

func _on_hp_changed(current_hp: int, max_hp: int) -> void:
	var maks := maxf(float(max_hp), 1.0)
	var sekarang := clampf(float(current_hp), 0.0, maks)
	max_value = maks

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
