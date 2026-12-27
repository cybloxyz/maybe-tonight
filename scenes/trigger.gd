extends Area2D

@export var file_dialog: DialogueResource
@export var file_dialog2: DialogueResource
@export var judul_dialog: String = "start"

@export var anim: AnimationPlayer
@export var nama_animasi: String = "see"
@export var nama_animasi2: String = ""

var sudah_dipicu: bool = false
var sudah_dipicu2: bool = false

func _ready() -> void:
	if anim == null:
		anim = get_tree().current_scene.get_node_or_null("AnimationPlayer")
	body_entered.connect(_on_body_entered)
	print("trigger siap, anim: ", anim, " daftar: ", anim.get_animation_list() if anim != null else [])

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player1" and not sudah_dipicu:
		sudah_dipicu = true
		body.kunci_diam()
		_jalankan(file_dialog, nama_animasi)

	elif body.name == "Player2" and not sudah_dipicu2:
		sudah_dipicu2 = true
		body.set_stay_mode(true)
		_mulai(file_dialog2)

func _jalankan(dialog: DialogueResource, animasi: String) -> void:
	if dialog != null:
		var balloon := DialogueManager.show_dialogue_balloon(dialog, judul_dialog)
		await balloon.tree_exited

	if anim != null and anim.has_animation(animasi):
		CahayaGlobal.cutscene_aktif = true
		anim.play(animasi)
		await anim.animation_finished
		CahayaGlobal.cutscene_aktif = false

func _mulai(dialog: DialogueResource) -> void:
	if dialog != null:
		var balloon := DialogueManager.show_dialogue_balloon(dialog, judul_dialog)
		await balloon.tree_exited
