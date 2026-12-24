extends ProgressBar

@export var label_safe: Label
@export var warna_normal: Color = Color.WHITE
@export var warna_safe: Color = Color(1.0, 0.85, 0.15, 1.0) # kuning
@export var teks_safe: String = "SAFE"

var _warna_bar_awal: Color = Color.WHITE
var _fill_style: StyleBoxFlat
var _fill_warna_awal: Color
var _punya_fill_awal: bool = false
var _nilai_sebelum_safe: float = -1.0

func _ready() -> void:
	min_value = 0.0
	max_value = CahayaGlobal.max_energi
	value = CahayaGlobal.energi
	_warna_bar_awal = self_modulate

	_siapkan_fill_style()

	if label_safe == null:
		label_safe = get_node_or_null("Label") as Label

	CahayaGlobal.cahaya_berubah.connect(_on_cahaya_berubah)
	CahayaGlobal.status_gelap_berubah.connect(_on_status_gelap_berubah)
	_on_status_gelap_berubah(CahayaGlobal.modulate_aktif)

func _siapkan_fill_style() -> void:
	var sb := get_theme_stylebox("fill")
	if sb is StyleBoxFlat:
		_fill_style = sb.duplicate() as StyleBoxFlat
		_fill_warna_awal = _fill_style.bg_color
		_punya_fill_awal = true
		add_theme_stylebox_override("fill", _fill_style)

func _on_cahaya_berubah(nilai: float, maks: float) -> void:
	max_value = maks
	if not CahayaGlobal.modulate_aktif:
		# Tetap simpan nilai aslinya di latar belakang biar pas keluar SAFE tidak lompat aneh
		_nilai_sebelum_safe = nilai
		return
	value = nilai

func _on_status_gelap_berubah(aktif: bool) -> void:
	if aktif:
		show_percentage = true
		self_modulate = _warna_bar_awal
		modulate = warna_normal
		if _punya_fill_awal and _fill_style != null:
			_fill_style.bg_color = _fill_warna_awal
		if _nilai_sebelum_safe >= 0.0:
			value = _nilai_sebelum_safe
			_nilai_sebelum_safe = -1.0
		else:
			value = CahayaGlobal.energi
		if label_safe != null:
			label_safe.visible = false
	else:
		if _nilai_sebelum_safe < 0.0:
			_nilai_sebelum_safe = value
		show_percentage = false
		self_modulate = warna_normal
		if _fill_style != null:
			_fill_style.bg_color = warna_safe
		else:
			self_modulate = warna_safe
		value = max_value
		if label_safe != null:
			label_safe.text = teks_safe
			label_safe.visible = true
