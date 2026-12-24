extends CanvasModulate

@export var warna_gelap: Color = Color(0.01, 0.013, 0.037, 1.0)
@export var warna_terang: Color = Color.WHITE
@export var kurva_terang: float = 2.4

func _ready() -> void:
	CahayaGlobal.cahaya_berubah.connect(_on_cahaya_berubah)
	CahayaGlobal.cahaya_penuh.connect(_on_cahaya_penuh)
	CahayaGlobal.set_modulate_aktif(is_visible_in_tree())
	_on_cahaya_berubah(CahayaGlobal.energi, CahayaGlobal.max_energi)

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		CahayaGlobal.set_modulate_aktif(is_visible_in_tree())

func _on_cahaya_berubah(nilai: float, maks: float) -> void:
	if not is_visible_in_tree():
		return
	var rasio: float = 0.0 if maks <= 0.0 else clampf(nilai / maks, 0.0, 1.0)
	var kurva: float = pow(rasio, kurva_terang)
	color = warna_gelap.lerp(warna_terang, kurva)

func _on_cahaya_penuh() -> void:
	if not is_visible_in_tree():
		return
	var tween := create_tween()
	tween.tween_property(self, "color", warna_terang, 0.4)
