extends StaticBody2D

signal hp_berubah(sisa_hp: int, max_hp: int)

@onready var anim: AnimatedSprite2D = $Area2D/AnimatedSprite2D
@onready var area_hit: Area2D = $Area2D
@export var smoke: AnimatedSprite2D
@export var namaanim: String

var max_hp: int = 12
var hp: int = max_hp

func _ready():
	remove_from_group("enemy")
	anim.sprite_frames.set_animation_loop("hit", false)
	area_hit.remove_from_group("enemyhit")
	siklus_animasi_acak()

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
				
		queue_free()

func siklus_animasi_acak():
	while is_inside_tree():
		anim.play("default")
		
		var jeda = randf_range(3.0, 5.0)
		await get_tree().create_timer(jeda).timeout
		
		if not is_inside_tree():
			break
		
		area_hit.add_to_group("enemyhit")
		anim.play("hit")
		
		await anim.animation_finished
		
		area_hit.remove_from_group("enemyhit")
