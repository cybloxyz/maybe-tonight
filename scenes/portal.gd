extends Area2D

@export var aktif_dari_awal: bool = false
@export_file("*.tscn") var target_scene: String = ""       # 1. Prioritas utama: Pindah ke scene lain
@export var portal_tujuan_node: Area2D = null             # 2. Teleport langsung ke node Portal lain
@export var target_posisi: Vector2 = Vector2.ZERO          # 3. Teleport ke koordinat manual (x, y)
@export var pasangan_hantu: CharacterBody2D = null
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	anim.play("default")
	set_portal_aktif(aktif_dari_awal)
	body_entered.connect(_on_body_entered)

func buka_portal() -> void:
	set_portal_aktif(true)

func set_portal_aktif(status: bool) -> void:
	visible = status
	monitoring = status

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player2":
		# Mode 1: Pindah Scene
		if target_scene != "":
			get_tree().call_deferred("change_scene_to_file", target_scene)
		
		# Mode 2: Pindah ke posisi node Portal lain di map yang sama
		elif portal_tujuan_node != null:
			var tujuan := portal_tujuan_node.global_position
			body.global_position = tujuan
			if pasangan_hantu != null:
				pasangan_hantu.global_position = tujuan + Vector2(-25.0, -20.0)
				
		# Mode 3: Pindah ke koordinat manual
		else:
			body.global_position = target_posisi
			if pasangan_hantu != null:
				pasangan_hantu.global_position = target_posisi + Vector2(-25.0, -20.0)
