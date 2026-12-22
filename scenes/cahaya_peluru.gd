extends Area2D

@export var speed: float = 350.0
var arah: Vector2 = Vector2.RIGHT
var is_suar: bool = false
var jarak_maksimal: float = 140.0 # Jarak berhenti untuk mode R (suar)

var posisi_awal: Vector2
var sudah_berhenti: bool = false

func _ready() -> void:
	posisi_awal = global_position
	
	# Menghilang otomatis setelah 5 detik (baik mode E maupun R)
	await get_tree().create_timer(5.0).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	if sudah_berhenti:
		return

	position += arah * speed * delta

	# Jika mode suar (R), berhenti setelah menempuh jarak_maksimal
	if is_suar and global_position.distance_to(posisi_awal) >= jarak_maksimal:
		sudah_berhenti = true
