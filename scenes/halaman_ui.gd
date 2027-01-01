extends Control

signal tutup_diminta

@onready var tombol_keluar: TextureButton = $keluar

@onready var halaman_list: Array[Control] = [
	$hal1,
	$hal2,
	$hal3,
	$hal4,
	$hal5,
	$hal6,
	$hal7
]

@onready var tombol_list: Array[TextureButton] = [
	$ButtonArray/hal1,
	$ButtonArray/hal2,
	$ButtonArray/hal3,
	$ButtonArray/hal4,
	$ButtonArray/hal5,
	$ButtonArray/hal6,
	$ButtonArray/hal7
]

# Menyimpan posisi X awal tiap tombol bookmark supaya saat digeser tetap akurat
var posisi_awal_x: Array[float] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if tombol_keluar != null:
		tombol_keluar.pivot_offset = tombol_keluar.size / 2.0
		if not tombol_keluar.pressed.is_connected(_on_tombol_keluar_pressed):
			tombol_keluar.pressed.connect(_on_tombol_keluar_pressed)
			
	for i in range(tombol_list.size()):
		if tombol_list[i] != null:
			tombol_list[i].pressed.connect(_on_bookmark_ditekan.bind(i))
		else:
			posisi_awal_x.append(0.0)
			
	ganti_halaman(0)

func _on_bookmark_ditekan(index: int) -> void:
	ganti_halaman(index)

func ganti_halaman(index: int) -> void:
	for i in range(halaman_list.size()):
		if halaman_list[i] != null:
			halaman_list[i].visible = (i == index)
			
	for i in range(tombol_list.size()):
		if tombol_list[i] != null:
			if i == index:
				tombol_list[i].modulate = Color(1.0, 1.0, 1.0, 1.0)
			else:
				tombol_list[i].modulate = Color(0.75, 0.75, 0.75, 1.0)

func _on_tombol_keluar_pressed() -> void:
	# Efek bounce kecil pada tombol keluar saat diklik
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(tombol_keluar, "scale", Vector2(0.8, 0.8), 0.08)
	tween.tween_property(tombol_keluar, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	tutup_diminta.emit()
