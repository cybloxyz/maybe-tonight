extends CanvasLayer

@onready var tengkorak: TextureRect = $Tengkorak
@onready var label: Label = $Tengkorak/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tengkorak.visible = false
	label.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func munculkan(durasi: float = 1.5) -> void:
	tengkorak.visible = true
	label.visible = true
	await get_tree().create_timer(durasi).timeout
	tengkorak.visible = false
	label.visible = false
