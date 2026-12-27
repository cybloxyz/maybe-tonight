extends Area2D

signal dimatikan
signal hittorch

@onready var torch: AnimatedSprite2D = $AnimatedSprite2D
@export var smoke: AnimatedSprite2D 
@export var light: PointLight2D
@export var file_dialog: DialogueResource
@export var awal_dialog: String = "start"

var mati: bool = false

func _ready() -> void:
	add_to_group("torch")
	torch.play("idle")
	area_entered.connect(_cek_peluru)
	body_entered.connect(_cek_peluru)

func _cek_peluru(node: Node) -> void:
	var peluru := node if "is_suar" in node else node.get_parent()
	if "is_suar" in peluru:
		peluru.queue_free()
		matikan_torch()

func matikan_torch() -> void:
	if mati:
		return
	mati = true
	torch.play("die")
	await get_tree().create_timer(0.5).timeout
	if light != null:
		light.visible = false
	dimatikan.emit()
	DialogueManager.show_dialogue_balloon(file_dialog, awal_dialog)
	
func hentikan_torch() -> void:
	if smoke != null:
		smoke.visible = true
		if smoke.sprite_frames != null and smoke.sprite_frames.has_animation("default"):
			smoke.play("default")
	hittorch.emit()
	
