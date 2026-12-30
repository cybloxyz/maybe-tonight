extends StaticBody2D

signal hp_berubah(sisa_hp: int, max_hp: int)
signal sudah_mati

@onready var anim: AnimatedSprite2D = $Area2D/AnimatedSprite2D
@onready var area_hit: Area2D = $Area2D
@export var smoke: AnimatedSprite2D
@export var namaanim: String

@export var kecepatan_jalan: float = 50.0
@export var jarak_patroli: float = 80.0 

var max_hp: int = 12
var hp: int = max_hp

var posisi_awal_x: float
var sedang_jalan: bool = false
var arah_jalan: float = 1.0 

func _ready():
	posisi_awal_x = global_position.x
	remove_from_group("enemy")
	anim.sprite_frames.set_animation_loop("hit", false)
	area_hit.remove_from_group("enemyhit")
	siklus_animasi_acak()

func _physics_process(delta: float) -> void:
	if hp <= 0 or not sedang_jalan:
		return
		
	global_position.x += arah_jalan * kecepatan_jalan * delta
	anim.flip_h = arah_jalan < 0.0
	
	if global_position.x >= posisi_awal_x + jarak_patroli:
		arah_jalan = -1.0
	elif global_position.x <= posisi_awal_x - jarak_patroli:
		arah_jalan = 1.0

func terima_damage(jumlah: int = 1):
	if hp <= 0:
		return
		
	hp = max(hp - jumlah, 0)
	hp_berubah.emit(hp, max_hp)
	print("Sisa HP Enemy: ", hp)
	
	anim.modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.1).timeout
	if is_inside_tree():
		anim.modulate = Color(1, 1, 1)
	
	if hp <= 0:
		sedang_jalan = false
		area_hit.remove_from_group("enemyhit")
		visible = false
		$CollisionShape2D.set_deferred("disabled", true)
		
		if smoke != null:
			smoke.reparent(get_parent())
			smoke.global_position = global_position
			smoke.visible = true
			if smoke.sprite_frames != null and smoke.sprite_frames.has_animation(namaanim):
				smoke.play(namaanim)
				await smoke.animation_finished
				smoke.queue_free()
				
		sudah_mati.emit() # <-- Dipancarkan tepat setelah smoke selesai & fungsi berakhir
		queue_free()

func siklus_animasi_acak():
	while is_inside_tree() and hp > 0:
		if randf() < 0.5:
			sedang_jalan = false
			anim.play("default")
		else:
			sedang_jalan = true
			arah_jalan = -1.0 if randf() < 0.5 else 1.0 
			anim.play("walk")
		
		var jeda = randf_range(2.0, 4.0)
		await get_tree().create_timer(jeda).timeout
		
		if not is_inside_tree() or hp <= 0:
			break
		
		sedang_jalan = false
		area_hit.add_to_group("enemyhit")
		anim.play("hit")
		
		await anim.animation_finished
		
		area_hit.remove_from_group("enemyhit")
