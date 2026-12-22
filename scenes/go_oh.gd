extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -320.0
const FOLLOW_DISTANCE = 45.0 # Jarak maksimal sebelum karakter kedua mulai mengejar
const MAX_DISTANCE = 250.0   # Batas jarak darurat jika tersangkut terlalu jauh
const CAHAYA_SCENE = preload("res://scenes/cahaya_peluru.tscn")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var indikator: Polygon2D = get_node_or_null("Indikator")

var is_active: bool = false
var target_follow: CharacterBody2D = null
var punched: bool = false
var stay_mode: bool = false

func _physics_process(delta: float) -> void:
	if indikator != null:
		indikator.visible = is_active
		if is_active:
			indikator.position.y = -25.0 + sin(Time.get_ticks_msec() * 0.008) * 2.5

	# Gravitasi tetap berlaku untuk keduanya
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_active:
		_gerak_manual()
	else:
		_gerak_mengikuti()

	move_and_slide()
	_update_animasi()

func _gerak_manual() -> void:
	if Input.is_action_just_pressed("stay"):
		stay_mode = not stay_mode
		
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Tombol E: Tembak cahaya melaju terus
	if Input.is_action_just_pressed("tembak"):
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

	get_parent().add_child(peluru)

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

	if is_on_floor():
		if velocity.x != 0.0:
			anim.play("run")
		else:
			anim.play("idle")


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("die"):
		global_position = target_follow.global_position + Vector2(-25.0, -20.0)

func punchd() -> void:
	punched = true
	anim.play("vanish")
	
	if target_follow != null :	# Contoh: hantu terpental menjauh dari cewek kuning
		var arah_mental := (global_position - target_follow.global_position).normalized()
		velocity = arah_mental * 350.0
		
	await get_tree().create_timer(1).timeout
	punched = false
		
		
