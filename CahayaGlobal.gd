extends Node

signal cahaya_berubah(nilai: float, maks: float)
signal cahaya_penuh
signal cahaya_habis
signal status_gelap_berubah(aktif: bool)
signal gelap_menyiksa

@export var max_energi: float = 100.0
@export var batas_suar_hantu: float = 95.0
@export var energi_awal: float = 20.0
@export var laju_turun_per_detik: float = 5.0
@export var tambah_per_suar: float = 20.0
@export var interval_hit_gelap: float = 1.5

var energi: float = 20.0
var aktif: bool = true
var sudah_penuh: bool = false
var dialog_aktif: bool = false
var modulate_aktif: bool = true
var cutscene_aktif: bool = false

var _timer_hit_gelap: float = 0.0
var _speaker_map: Dictionary = {} # String (lowercase) -> Node

func _ready() -> void:
	_hubungkan_dialogue_manager.call_deferred()
	reset_cahaya(energi_awal)

func _ada_torch_menyala() -> bool:
	for t in get_tree().get_nodes_in_group("torch"):
		var sprite := t.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if sprite != null and sprite.is_visible_in_tree() and sprite.animation == "idle" and sprite.is_playing():
			return true
	return false

func _ada_cahaya() -> bool:
	for t in get_tree().get_nodes_in_group("onlight"):
		# 1. Cek langsung lewat variabel 'hitam' yang ada di skrip lampu
		if "hitam" in t and t.hitam != null and t.hitam.is_visible_in_tree():
			return true
		
		# 2. Cadangan: cari node PointLight2D di dalam area lampu tersebut
		for child in t.get_children():
			if child is PointLight2D and child.is_visible_in_tree():
				return true
	return false

	
func _hubungkan_dialogue_manager() -> void:
	if not DialogueManager.got_dialogue.is_connected(_on_got_dialogue):
		DialogueManager.got_dialogue.connect(_on_got_dialogue)
	if not DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	print("DialogueManager tersambung")

func _on_got_dialogue(line: Variant) -> void:
	set_dialog_aktif(true)
	var pembicara := ""
	if line != null and ("character" in line):
		pembicara = str(line.character)
	_update_speech_karakter(pembicara)

func _on_dialogue_ended(_resource: Variant) -> void:
	set_dialog_aktif(false)

func daftarkan_pembicara(node: Node, aliases: Array[String] = []) -> void:
	if node == null:
		return
	var nama_keys: Array[String] = [str(node.name).to_lower()]
	for a in aliases:
		var bersih := a.strip_edges().to_lower()
		if bersih != "" and not nama_keys.has(bersih):
			nama_keys.append(bersih)
	for k in nama_keys:
		_speaker_map[k] = node

func bersihkan_pembicara_hilang() -> void:
	var hapus: Array[String] = []
	for k in _speaker_map.keys():
		var n = _speaker_map[k]
		if n == null or not is_instance_valid(n) or not n.is_inside_tree():
			hapus.append(k)
	for k in hapus:
		_speaker_map.erase(k)

func _update_speech_karakter(pembicara: String) -> void:
	if not is_inside_tree():
		return
	bersihkan_pembicara_hilang()
	var root := get_tree().current_scene
	if root == null:
		return

	if not dialog_aktif:
		_matikan_semua_speech_rekursif(root)
		return

	var key := pembicara.strip_edges().to_lower()
	var target: Node = null

	if key != "" and _speaker_map.has(key):
		var kandidat = _speaker_map[key]
		if is_instance_valid(kandidat) and kandidat.is_inside_tree():
			target = kandidat

	_apply_speech_rekursif(root, key, target)

func _matikan_semua_speech_rekursif(node: Node) -> void:
	if node.has_method("set_talking"):
		node.call("set_talking", false)
	for child in node.get_children():
		_matikan_semua_speech_rekursif(child)

func _apply_speech_rekursif(node: Node, key: String, target: Node) -> void:
	if node.has_method("set_talking"):
		var nyala := false
		if target != null:
			nyala = (node == target)
		elif key != "" and node.has_method("matches_speaker"):
			nyala = bool(node.call("matches_speaker", key))
		node.call("set_talking", nyala)

	for child in node.get_children():
		_apply_speech_rekursif(child, key, target)

func set_modulate_aktif(aktif_modulate: bool) -> void:
	var berubah := modulate_aktif != aktif_modulate
	modulate_aktif = aktif_modulate
	if not modulate_aktif:
		_timer_hit_gelap = 0.0
	if berubah:
		status_gelap_berubah.emit(modulate_aktif)

func set_dialog_aktif(aktif_dialog: bool) -> void:
	dialog_aktif = aktif_dialog
	if not dialog_aktif:
		_update_speech_karakter("")

func reset_cahaya(nilai_awal: float = -1.0) -> void:
	sudah_penuh = false
	dialog_aktif = false
	aktif = true
	_timer_hit_gelap = 0.0
	energi = clampf(energi_awal if nilai_awal < 0.0 else nilai_awal, 0.0, max_energi)
	cahaya_berubah.emit(energi, max_energi)
	_update_speech_karakter("")

func _process(delta: float) -> void:
	if not aktif or sudah_penuh or dialog_aktif or cutscene_aktif or not modulate_aktif:
		return
		
	if _ada_torch_menyala():
		return
	
	if _ada_cahaya():
		return

	energi = maxf(energi - laju_turun_per_detik * delta, 0.0)
	cahaya_berubah.emit(energi, max_energi)

	if energi <= 0.0:
		cahaya_habis.emit()
		_timer_hit_gelap -= delta
		if _timer_hit_gelap <= 0.0:
			_timer_hit_gelap = interval_hit_gelap
			gelap_menyiksa.emit()
	else:
		_timer_hit_gelap = 0.0

func tambah_suar_hantu(jumlah: float = -1.0) -> void:
	if sudah_penuh or not modulate_aktif:
		return
	var naik: float = tambah_per_suar if jumlah < 0.0 else jumlah
	var cap: float = minf(max_energi, batas_suar_hantu)
	energi = minf(energi + naik, cap)
	aktif = true
	cahaya_berubah.emit(energi, max_energi)

func matikan_gelap_permanen() -> void:
	sudah_penuh = true
	aktif = false
	energi = max_energi
	cahaya_berubah.emit(energi, max_energi)
	cahaya_penuh.emit()
