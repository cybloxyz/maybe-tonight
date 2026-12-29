extends StaticBody2D

signal hp_berubah(sisa_hp: int, max_hp: int)

@onready var anim: AnimatedSprite2D = $Area2D/AnimatedSprite2D
@onready var area_hit: Area2D = $Area2D
@export var smoke: AnimatedSprite2D
@export var namaanim: String

var max_hp: int = 6
var hp: int = max_hp

func _ready():
	# Pastikan StaticBody2D tidak masuk grup damage agar disentuh tidak melukai player
	remove_from_group("enemy")
	
	# Matikan loop animasi "hit" agar hanya jalan 1 kali per serangan
	anim.sprite_frames.set_animation_loop("hit", false)
	
	# Pastikan grup enemyhit mati di awal
	area_hit.remove_from_group("enemyhit")
	
	siklus_animasi_acak()

func terima_damage(jumlah: int = 1):
	hp = max(hp - jumlah, 0)
	hp_berubah.emit(hp, max_hp) 

	hp -= jumlah
	print("Sisa HP Enemy: ", hp)
	
	anim.modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.1).timeout
	if is_inside_tree():
		anim.modulate = Color(1, 1, 1)
	
	if hp <= 0:
		# Matikan hitbox & sembunyikan enemy segera agar tidak bisa dipukul lagi
		area_hit.remove_from_group("enemyhit")
		visible = false
		$CollisionShape2D.set_deferred("disabled", true)
		
		if smoke != null:
			# Pindahkan smoke ke induk scene (misal Level/World) agar tidak ikut terhapus saat enemy dihapus
			smoke.reparent(get_parent())
			smoke.global_position = global_position
			smoke.visible = true
			if smoke.sprite_frames != null and smoke.sprite_frames.has_animation(namaanim):
				smoke.play(namaanim)
				# Tunggu sampai animasi smoke selesai, baru hapus smoke
				await smoke.animation_finished
				smoke.queue_free()
				
		queue_free()


func siklus_animasi_acak():
	while is_inside_tree():
		anim.play("default")
		
		var jeda = randf_range(3.0, 8.0)
		await get_tree().create_timer(jeda).timeout
		
		if not is_inside_tree():
			break
		
		# Aktifkan bahaya langsung saat animasi "hit" dimulai
		area_hit.add_to_group("enemyhit")
		anim.play("hit")
		
		await anim.animation_finished
		
		# Matikan bahaya setelah animasi "hit" selesai
		area_hit.remove_from_group("enemyhit")
