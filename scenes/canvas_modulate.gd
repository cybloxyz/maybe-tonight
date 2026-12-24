extends CanvasModulate

@export var warna_gelap: Color = Color(0.14, 0.16, 0.28, 1.0)
@export var warna_terang: Color = Color.WHITE

func _ready() -> void:
	CahayaGlobal.cahaya_berubah.connect(_on_cahaya_berubah)
	CahayaGlobal.cahaya_penuh.connect(_on_cahaya_penuh)
	_on_cahaya_berubah(CahayaGlobal.energi, CahayaGlobal.max_energi)

func _on_cahaya_berubah(nilai: float, maks: float) -> void:
	if not visible or CahayaGlobal.sudah_penuh:
		return
	var rasio: float = 0.0 if maks <= 0.0 else clampf(nilai / maks, 0.0, 1.0)
	color = warna_gelap.lerp(warna_terang, rasio)

func _on_cahaya_penuh() -> void:
	var tween := create_tween()
	tween.tween_property(self, "color", warna_terang, 0.4)
	await tween.finished
	visible = false
