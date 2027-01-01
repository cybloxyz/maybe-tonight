extends Control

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
	for i in range(tombol_list.size()):
		if tombol_list[i] != null:
			tombol_list[i].pressed.connect(_on_bookmark_ditekan.bind(i))
		else:
			posisi_awal_x.append(0.0)
			
	# Tampilkan halaman pertama saat dibuka
	ganti_halaman(0)

func _on_bookmark_ditekan(index: int) -> void:
	ganti_halaman(index)

func ganti_halaman(index: int) -> void:
	# 1. Tampilkan hanya halaman yang dipilih, sembunyikan halaman lainnya
	for i in range(halaman_list.size()):
		if halaman_list[i] != null:
			halaman_list[i].visible = (i == index)
			
	# 2. Efek visual pada tombol bookmark di sebelah kiri:
	# Tombol aktif terang penuh & bergeser sedikit ke kiri (-8 px), sisanya agak redup
	for i in range(tombol_list.size()):
		if tombol_list[i] != null:
			if i == index:
				tombol_list[i].modulate = Color(1.0, 1.0, 1.0, 1.0)
			else:
				tombol_list[i].modulate = Color(0.75, 0.75, 0.75, 1.0)
