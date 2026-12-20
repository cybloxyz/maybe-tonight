extends Area2D

@export var portal_tujuan: Area2D

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	# Pastikan scene cahaya_peluru.tscn diberi grup "cahaya"
	if area.is_in_group("cahaya"):
		if portal_tujuan != null:
			portal_tujuan.buka_portal()
		# Tambahkan efek obor menyala di sini (misal: $PointLight2D.visible = true)
