extends CharacterBody2D

signal hp_changed(current_hp: int, max_hp: int)
signal died

const SPEED = 200.0
const JUMP_VELOCITY = -320.0
const FOLLOW_DISTANCE = 60.0  # Jarak maksimal sebelum karakter kedua mulai mengejar
const MAX_DISTANCE = 250.0   # Batas jarak darurat jika tersangkut terlalu jauh
const MAX_STAY = 500.0
const DAMAGE_GROUPS: Array[String] = ["enemy", "enemyhit", "grass", "danger"]

@export var max_hp: int = 3
@export var invuln_time: float = 0.8
@export var speaker_names: Array[String] = ["Yellow", "Yell-ow"]

@onready var speech: AnimatedSprite2D = $AnimatedSprite2D2
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var indikator: Polygon2D = $Indikator
@onready var indikator2: Polygon2D = $Indikator2

var is_active: bool = false
var target_follow: CharacterBody2D = null
var stay_mode: bool = false
var punch: bool = false
var got_hit: bool = false
var is_invulnerable: bool = false
var is_dead: bool = false
var is_talking: bool = false
var hp: int
var terkunci: bool = false # true setelah kena trigger

func kunci_diam() -> void:
	terkunci = true
	stay_mode = true

func _ready() -> void:
	hp = max_hp
	hp_changed.emit(hp, max_hp)
	CahayaGlobal.gelap_menyiksa.connect(_on_gelap_menyiksa)
	CahayaGlobal.daftarkan_pembicara(self, speaker_names)
	
func _on_gelap_menyiksa() -> void:
	if not CahayaGlobal.modulate_aktif:
		return
	if not is_active or is_dead or is_invulnerable:
		return

	hp = max(hp - 1, 0)
	hp_changed.emit(hp, max_hp)

	if hp <= 0:
		_mati()
		return

	is_invulnerable = true
	got_hit = true
	if anim != null and anim.sprite_frames != null and anim.sprite_frames.has_animation("got"):
		anim.play("got")
	_blink_invuln()
	await get_tree().create_timer(invuln_time).timeout
	got_hit = false
	is_invulnerable = false

func _physics_process(delta: float) -> void:
	if is_dead:
		move_and_slide()
		return
		
	if not is_active and Input.is_action_just_pressed("stay"):
		stay_mode = not stay_mode

	var tampil_stay := (not is_active) and (stay_mode or terkunci)
	if indikator2 != null:
		indikator2.visible = tampil_stay
		if tampil_stay:
			indikator2.position.y = -25.0 + sin(Time.get_ticks_msec() * 0.008) * 2.5

	if indikator != null:
		indikator.visible = is_active
		if is_active:
			indikator.position.y = -25.0 + sin(Time.get_ticks_msec() * 0.008) * 2.5

	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_active:
		_gerak_manual()
	else:
		_gerak_mengikuti()

	move_and_slide()
	_cek_area_bahaya_berkelanjutan()
	_update_animasi()

func _cek_area_bahaya_berkelanjutan() -> void:
	if is_dead or is_invulnerable or $Area2D == null:
		return
	for area in $Area2D.get_overlapping_areas():
		if _punya_group_damage(area):
			_coba_kena_damage(area, 1)
			break

func _gerak_manual() -> void:
	if Input.is_action_just_pressed("lompat") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if Input.is_action_just_pressed("dar") and not punch:
		punch = true
		anim.play("hit")
		
		# Cek Area2D (seperti torch)
		for area in $Area2D.get_overlapping_areas():
			if area.has_method("hentikan_torch"):
				area.hentikan_torch()
		
		# Cek StaticBody2D / Enemy di dalam area pukulan
		for body in $Area2D.get_overlapping_bodies():
			if body.has_method("terima_damage"):
				body.terima_damage(1)
				
		await get_tree().create_timer(0.45).timeout
		punch = false

func set_stay_mode(aktif: bool) -> void:
	stay_mode = aktif
	if aktif:
		velocity.x = 0.0

func _gerak_mengikuti() -> void:
	if terkunci or target_follow == null:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		return

	var jarak_x := target_follow.global_position.x - global_position.x
	var jarak_total := global_position.distance_to(target_follow.global_position)

	if stay_mode:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if jarak_total <= MAX_STAY:
			return
		stay_mode = false

	if jarak_total > MAX_DISTANCE:
		global_position = target_follow.global_position + Vector2(-sign(jarak_x) * 30.0, -10.0)
		velocity = Vector2.ZERO
		return

	if abs(jarak_x) > FOLLOW_DISTANCE:
		var arah : float = sign(jarak_x)
		velocity.x = arah * (SPEED * 0.95)

		if is_on_floor() and (is_on_wall() or target_follow.global_position.y < global_position.y - 35.0):
			velocity.y = JUMP_VELOCITY
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

func _update_animasi() -> void:
	if velocity.x != 0.0:
		anim.flip_h = velocity.x < 0.0
	if punch or got_hit or is_dead:
		return
	if is_on_floor():
		if velocity.x != 0.0:
			anim.play("run")
		else:
			anim.play("idle")
	if not is_on_floor():
		anim.play("jump")

func _punya_group_damage(node: Node) -> bool:
	for grp in DAMAGE_GROUPS:
		if node.is_in_group(grp):
			return true
	return false

func _coba_kena_damage(sumber: Node, amount: int = 1) -> void:
	if is_dead or is_invulnerable:
		return
	if not _punya_group_damage(sumber):
		return

	hp = max(hp - amount, 0)
	hp_changed.emit(hp, max_hp)

	if hp <= 0:
		_mati()
		return

	is_invulnerable = true
	got_hit = true
	anim.play("got")
	_blink_invuln()
	await get_tree().create_timer(invuln_time).timeout
	got_hit = false
	is_invulnerable = false

func _blink_invuln() -> void:
	var tween := create_tween()
	tween.set_loops(4)
	tween.tween_property(self, "modulate:a", 0.35, 0.08)
	tween.tween_property(self, "modulate:a", 1.0, 0.08)

func _mati() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	died.emit()
	await Diesign.munculkan(0.5)
	get_tree().call_deferred("reload_current_scene")

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("key"):
		if area.has_method("pudar"):
			area.pudar()
	if area.is_in_group("say"):
		if area.has_method("mamma"):
			area.mamma()
	if area.is_in_group("onlight") and area.has_method("hidup"):
		area.hidup()
	if area.is_in_group("die"):
		hp = 0
		hp_changed.emit(hp, max_hp)
		_mati()
		return
	if area.is_in_group("plant"):
		if area.has_method("hidup"):
			area.hidup()

	if area.is_in_group("grass") and area.has_method("animasi"):
		area.animasi() 
	if area.is_in_group("grass2"):
		area.animasi()
		
	if area.is_in_group("torch"):
		if Input.is_action_just_pressed("dar"):
			if area.has_method("hentikan_torch"):
				area.hentikan_torch()

	_coba_kena_damage(area, 1)
	
	if area.is_in_group("trigger") and area.has_method("_on_body_entered"):
		area._on_body_entered(self)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("hantu"):
		if body.has_method("punchd"):
			body.punchd()
	_coba_kena_damage(body)

func set_active(active: bool) -> void:
	is_active = active
	if is_active:
		stay_mode = false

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


func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.is_in_group("plant"):
		if area.has_method("mati"):
			area.mati()
