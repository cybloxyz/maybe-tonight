extends ProgressBar

@export var warna_penuh_tint: Color = Color(0.5, 1.0, 0.7, 1.0)

func _ready() -> void:
	min_value = 0.0
	max_value = CahayaGlobal.max_energi
	value = CahayaGlobal.energi
	CahayaGlobal.cahaya_berubah.connect(_on_cahaya_berubah)
	CahayaGlobal.cahaya_penuh.connect(_on_cahaya_penuh)

func _on_cahaya_berubah(nilai: float, maks: float) -> void:
	max_value = maks
	value = nilai

func _on_cahaya_penuh() -> void:
	modulate = warna_penuh_tint
