extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -320.0
const FLOAT_SPEED = 140.0
const FLOAT_DAMPING = 8.0
const DOUBLE_TAP_WINDOW = 0.28
const FOLLOW_DISTANCE = 60.0 # Jarak maksimal sebelum karakter kedua mulai mengejar
const MAX_DISTANCE = 250.0   # Batas jarak darurat jika tersangkut terlalu jauh
const CAHAYA_SCENE = preload("res://scenes/cahaya_peluru.tscn")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var indikator: Polygon2D = get_node_or_null("Indikator")
@onready var indikator2: Polygon2D = $Indikator2
@onready var speech: AnimatedSprite2D = $AnimatedSprite2D2

@export var cahaya_bar: ProgressBar
@export var radius_suar_hantu: float = 140.0
@export var skeleton: bool = false
@export var speaker_names: Array[String] = ["Ghost", "Go-ow"]


var is_active: bool = false
var target_follow: CharacterBody2D = null
var punched: bool = false
var stay_mode: bool = false
var is_floating: bool = false
var _last_accept_time_sec: float = -10.0
var _tog_aktif: Area2D = null
var _killed: Area2D = null
var jumlah_tembak: float = 0.0
var tembak_torch: float = 0.0
var is_talking: bool = false
var is_dead: bool = false

func _ready() -> void:
	CahayaGlobal.daftarkan_pembicara(self, speaker_names)

func _physics_process(delta: float) -> void:
	if indikator != null:
		indikator.visible = is_active
		if is_active:
			indikator.position.y = -25.0 + sin(Time.get_ticks_msec() * 0.008) * 2.5

	if not is_active and Input.is_action_just_pressed("stay"):
		stay_mode = not stay_mode
		
	var tampil_stay := (not is_active) and stay_mode
	if indikator2 != null:
		indikator2.visible = tampil_stay
		if tampil_stay:
			indikator2.position.y = -25.0 + sin(Time.get_ticks_msec() * 0.008) * 2.5
	
	# Di _physics_process():
	if is_active and Input.is_action_just_pressed("tembak_suar"):
		jumlah_tembak += 1
		if _tog_aktif != null and _tog_aktif.has_method("smkoi") and jumlah_tembak >=5:
			_tog_aktif.smkoi()
		
	if is_active and Input.is_action_just_pressed("tembak"):
		if _tog_aktif != null and _tog_aktif.has_method("anim"):
			_tog_aktif.anim()
	
		if has_node("Area2D"):
			for area in $Area2D.get_overlapping_areas():
				if area.is_in_group("grass2") and area.has_method("anim"):
					area.anim()
				
			
	# Gravitasi hanya berlaku saat TIDAK floating
	if not is_floating and not is_on_floor():
		velocity += get_gravity() * delta

	if is_active:
		_gerak_manual(delta)
	else:
		_gerak_mengikuti()

	move_and_slide()
	_update_animasi()

func _gerak_manual(delta: float) -> void:
	# Deteksi double-tap ui_accept untuk toggle mode floating
	if Input.is_action_just_pressed("lompat"):
		var now_sec := Time.get_ticks_msec() / 1000.0
		var is_double_tap := (now_sec - _last_accept_time_sec) <= DOUBLE_TAP_WINDOW
		_last_accept_time_sec = now_sec
		
		if is_floating:
			is_floating = false
		elif is_double_tap:
			is_floating = true
			velocity.y = -80.0 # dorongan kecil ke atas saat mulai melayang
		elif is_on_floor():
			velocity.y = JUMP_VELOCITY
			
	if Input.is_action_just_pressed("ui_focus_next"): # ganti tombol sesuai kebutuhan
		skeleton = not skeleton

	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if is_floating:
		# Gerak naik/turun saat floating (fallback ke W/S atau panah atas/bawah kalau action belum ada)
		var vert := 0.0
		if InputMap.has_action("ui_up") and InputMap.has_action("ui_down"):
			vert = Input.get_axis("ui_up", "ui_down")
		else:
			vert = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))

		if vert != 0.0:
			velocity.y = vert * FLOAT_SPEED
		else:
			# Bobbing halus + damping supaya tidak meluncur terus
			var bob := sin(Time.get_ticks_msec() * 0.006) * 18.0
			velocity.y = lerp(velocity.y, bob, min(FLOAT_DAMPING * delta, 1.0))

	# Tombol E: Tembak cahaya melaju terus
	# Tombol E: tembak cahaya, kecuali sedang berada di tuas sebagai skeleton
	if Input.is_action_just_pressed("tembak") and not (skeleton and _tog_aktif != null):
		_tembak_cahaya(false)

	# Tombol R: Tembak suar penerang yang berhenti di depan
	if Input.is_action_just_pressed("tembak_suar"):
		_tembak_cahaya(true)

func _tembak_cahaya(mode_suar: bool) -> void:
	var peluru := CAHAYA_SCENE.instantiate()
	var arah_tembak := Vector2.LEFT if anim.flip_h else Vector2.RIGHT

	peluru.arah = arah_tembak
	peluru.is_suar = mode_suar
	peluru.global_position = global_position + (arah_tembak * 16.0)

	if mode_suar:
		var light := peluru.get_node_or_null("PointLight2D")
		if light:
			light.texture_scale = 1.6
			light.energy = 1.4
		_beri_suar_ke_hantu()


	get_parent().add_child(peluru)

func set_stay_mode(aktif: bool) -> void:
	stay_mode = aktif
	if aktif:
		velocity.x = 0.0
		
func _gerak_mengikuti() -> void:
	if target_follow == null:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		return

	var jarak_x := target_follow.global_position.x - global_position.x
	var jarak_total := global_position.distance_to(target_follow.global_position)

	if stay_mode:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if jarak_total <= MAX_DISTANCE:
			return
		stay_mode = false

	# Teleportasi dekat jika benar-benar tertinggal jauh/nyangkut
	if jarak_total > MAX_DISTANCE:
		global_position = target_follow.global_position + Vector2(-sign(jarak_x) * 30.0, -10.0)
		velocity = Vector2.ZERO
		return
		

	# Kejar jika jarak horizontal melebihi batas FOLLOW_DISTANCE
	if abs(jarak_x) > FOLLOW_DISTANCE:
		var arah: float = sign(jarak_x)
		velocity.x = arah * (SPEED * 0.95)

		# Otomatis lompat jika mentok tembok atau target berada jauh di atas
		if is_on_floor() and (is_on_wall() or target_follow.global_position.y < global_position.y - 35.0):
			velocity.y = JUMP_VELOCITY
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

func _update_animasi() -> void:
	if velocity.x != 0.0:
		anim.flip_h = velocity.x < 0.0

	if punched:
		return

	if is_floating and anim.sprite_frames != null and anim.sprite_frames.has_animation("float"):
		anim.play("float")
		return

	if is_on_floor():
		if velocity.x != 0.0:
			anim.play("run")
		else:
			anim.play("idle")
	elif anim.sprite_frames != null and anim.sprite_frames.has_animation("jump"):
		anim.play("jump")

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("die") and target_follow != null:
		is_floating = false
		global_position = target_follow.global_position + Vector2(-25.0, -20.0)
	if area.is_in_group("tog"):
		_tog_aktif = area
	if area.is_in_group("grass2"):
		_tog_aktif = area
	if area.is_in_group("trigger"):
		pass
			
	if area.is_in_group("torch"):
		if Input.is_action_just_pressed("tembak") and tembak_torch != 1:
			tembak_torch += 1
			if tembak_torch == 1:
				if area.has_method("matikan_torch"):
					area.matikan_torch()
				else:
					return
#	if area.is_in_group("danger"):
#		if is_active and Input.is_action_just_pressed("tembak_suar"):
#			jumlah_tembak += 1
#			if jumlah_tembak >= 5.0:
#				area.queue_free()
		

func punchd() -> void:
	punched = true
	anim.play("vanish")

	if target_follow != null:
		var arah_mental := (global_position - target_follow.global_position).normalized()
		velocity = arah_mental * 350.0

	await get_tree().create_timer(1).timeout
	punched = false

func set_active(active: bool) -> void:
	is_active = active
	if is_active:
		stay_mode = false
	else:
		is_floating = false


func _on_area_2d_area_exited(area: Area2D) -> void:
	if area == _tog_aktif:
		_tog_aktif = null
		
func _beri_suar_ke_hantu() -> void:
	for hantu in get_tree().get_nodes_in_group("hantu"):
		if hantu is Node2D and global_position.distance_to(hantu.global_position) <= 140.0:
			CahayaGlobal.tambah_suar_hantu()
			break

func set_talking(active: bool) -> void:
	if is_dead or not CahayaGlobal.dialog_aktif:
		active = false

	is_talking = active
	if speech == null:
		return

	speech.visible = active
	if active:
		speech.play("default")
	else:
		speech.stop()

func matches_speaker(speaker_name: String) -> bool:
	var bersih := speaker_name.strip_edges().to_lower()
	if bersih == "":
		return false
	if str(name).to_lower() == bersih:
		return true
	for alias in speaker_names:
		if alias.strip_edges().to_lower() == bersih:
			return true
	return false
