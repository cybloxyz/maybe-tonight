extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -320.0
const FOLLOW_DISTANCE = 50.0  # Jarak maksimal sebelum karakter kedua mulai mengejar
const MAX_DISTANCE = 250.0   # Batas jarak darurat jika tersangkut terlalu jauh

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var indikator: Polygon2D = $Indikator


var is_active: bool = false
var target_follow: CharacterBody2D = null
var stay_mode: bool = false
var punch: bool = false
var got_hit: bool = false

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
		
	if Input.is_action_just_pressed("dar") and not punch:
		punch = true
		anim.play("hit")
		await get_tree().create_timer(0.45).timeout
		punch = false
		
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
		var arah : float = sign(jarak_x)
		velocity.x = arah * (SPEED * 0.95)

		# Otomatis lompat jika mentok tembok atau target berada jauh di atas
		if is_on_floor() and (is_on_wall() or target_follow.global_position.y < global_position.y - 35.0):
			velocity.y = JUMP_VELOCITY
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	

func _update_animasi() -> void:
	if velocity.x != 0.0:
		anim.flip_h = velocity.x < 0.0
	if punch or got_hit:
		return
	if is_on_floor():
		if velocity.x != 0.0:
			anim.play("run")
		else:
			anim.play("idle")
	if not is_on_floor():
		anim.play("jump")

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("die"):
		await Diesign.munculkan(0.5)
		get_tree().call_deferred("reload_current_scene")
	if area.is_in_group("grass"):
		got_hit = true
		if area.has_method("animasi"):
			area.animasi()
		anim.play("got")
		await get_tree().create_timer(0.5).timeout
		got_hit = false

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("hantu"):
		if body.has_method("punchd"):
			body.punchd()
