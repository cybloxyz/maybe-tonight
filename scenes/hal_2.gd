extends Control

# Daftar tampilan detail bagian atas (p1 sampai p5)
@onready var detail_list: Array[Control] = [
	$p1,
	$p2,
	$p3,
	$p4,
	$p5
]

# Daftar tombol pilihan di dalam ScrollContainer -> VBoxContainer
@onready var pilihan_list: Array[TextureButton] = [
	$ScrollContainer/VBoxContainer/p1,
	$ScrollContainer/VBoxContainer/p2,
	$ScrollContainer/VBoxContainer/p3,
	$ScrollContainer/VBoxContainer/p4,
	$ScrollContainer/VBoxContainer/p5
]

var index_aktif: int = -1

func _ready() -> void:
	# Tetap berjalan meskipun buku sedang dalam mode pause
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	for i in range(pilihan_list.size()):
		var btn := pilihan_list[i]
		if btn != null:
			# Set titik pusat ke tengah tombol supaya efek bounce simetris
			btn.pivot_offset = btn.size / 2.0
			if not btn.pressed.is_connected(_on_pilihan_diklik.bind(i)):
				btn.pressed.connect(_on_pilihan_diklik.bind(i))
				
	# Munculkan p1 secara default saat halaman pertama kali dibuka
	tampilkan_detail(0)

func _on_pilihan_diklik(index: int) -> void:
	var btn := pilihan_list[index]
	if btn != null:
		btn.pivot_offset = btn.size / 2.0
		# Efek bounce pada tombol yang ditekan
		var tween_btn := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween_btn.tween_property(btn, "scale", Vector2(0.85, 0.85), 0.07).set_trans(Tween.TRANS_SINE)
		tween_btn.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	tampilkan_detail(index)

func tampilkan_detail(index: int) -> void:
	if index == index_aktif:
		return
	index_aktif = index
	
	# 1. Langsung tampilkan detail p yang dipilih tanpa animasi
	for i in range(detail_list.size()):
		var panel := detail_list[i]
		if panel != null:
			panel.visible = (i == index)
				
	# 2. Highlight tombol yang aktif di daftar Vicinity
	for i in range(pilihan_list.size()):
		if pilihan_list[i] != null:
			pilihan_list[i].modulate = Color(1.0, 1.0, 1.0, 1.0) if i == index else Color(0.75, 0.75, 0.75, 1.0)
