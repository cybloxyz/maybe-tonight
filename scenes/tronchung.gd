extends StaticBody2D

@onready var anim: AnimatedSprite2D = $Area2D/AnimatedSprite2D
@onready var area_hit: Area2D = $Area2D
@export var die_anim: AnimationPlayer

# Pengaturan HP Enemy
var max_hp: int = 6
var hp: int = max_hp

func _ready():
	anim.sprite_frames.set_animation_loop("hit", false)
	area_hit.remove_from_group("enemyhit")
	siklus_animasi_acak()

# Panggil fungsi ini saat serangan player mengenai enemy
func terima_damage(jumlah: int = 1):
	hp -= jumlah
	print("Sisa HP Enemy: ", hp)
	
	# (Opsional) Efek kedip merah sebentar saat kena hit
	anim.play("ugh")
	await get_tree().create_timer(1.5).timeout
	anim.modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.1).timeout
	if is_inside_tree():
		anim.modulate = Color(1, 1, 1)
	
	if hp <= 0:
		anim.play("aaaagh")
		await get_tree().create_timer(3.0).timeout
		queue_free() # Hapus enemy saat HP habis

func siklus_animasi_acak():
	while is_inside_tree():
		anim.play("default")
		
		var jeda = randf_range(3.0, 8.0)
		await get_tree().create_timer(jeda).timeout
		
		if not is_inside_tree():
			break
		
		area_hit.add_to_group("enemyhit")
		anim.play("hit")
		
		await anim.animation_finished
		
		area_hit.remove_from_group("enemyhit")
