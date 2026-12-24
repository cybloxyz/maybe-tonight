extends Node2D
## Free Pixel Loops demo. Open demo.tscn and press F6 (Run Current Scene).
## Left: all 20 loops one at a time, with the file name.
##   Space, Enter or a click: next. Left and Right: back and forth.
## Right, at 3x: a campfire on its logs, smoke on a chimney top and an
##   aura under a hero's feet, each placed with the README's Offset.

const SIZE := 4.0  # the gallery is 4x; the stage on the right is 3x

var pack_dir := ""
var effects: PackedStringArray = []
var index := 0
var current: AnimatedSprite2D
var name_label := Label.new()
var stage := Node2D.new()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pack_dir = get_script().resource_path.get_base_dir().get_base_dir()
	for folder in ["flames", "smoke", "auras"]:
		for file in DirAccess.get_files_at(pack_dir + "/" + folder):
			file = file.trim_suffix(".remap")
			if file.ends_with(".tres"):
				effects.append(folder + "/" + file)

	_rect(Color("15161d"), Vector2.ZERO, Vector2(1152, 648), self)
	_rect(Color("33343f"), Vector2(0, 470), Vector2(1152, 4), self)
	name_label.position = Vector2(60, 520)
	add_child(name_label)
	_label("Space or click: next loop    Left / Right: back and forth", Vector2(60, 560))
	_label("Placed with the README's Offsets: campfire, chimney, aura", Vector2(640, 520))

	# The stage: 3x, its origin on the floor line, in the pack's own pixels.
	stage.position = Vector2(660, 470)
	stage.scale = Vector2(3, 3)
	add_child(stage)

	# A campfire: two logs, and the flames stand on them.
	_rect(Color("6b4a32"), Vector2(4, -4), Vector2(20, 4), stage)
	_loop("flames/flame-fire-48.tres", Vector2(14, -4), -22, stage)

	# A chimney, and smoke standing on its top.
	_rect(Color("4a4558"), Vector2(44, -56), Vector2(14, 56), stage)
	_loop("smoke/smoke-gray-48.tres", Vector2(51, -56), -20, stage)

	# A hero, with an aura under the feet, drawn behind them.
	var hero := _rect(Color("8a8fa8"), Vector2(84, -24), Vector2(12, 24), stage)
	var aura := _loop("auras/aura-arcane-48.tres", Vector2(6, 24), -10, hero)
	aura.show_behind_parent = true

	_show(0)


func _rect(color: Color, at: Vector2, size: Vector2, parent: Node) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.position = at
	r.size = size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


func _label(text: String, at: Vector2) -> void:
	var l := Label.new()
	l.text = text
	l.position = at
	l.modulate = Color(1, 1, 1, 0.6)
	add_child(l)


# The README's pattern: Offset y from the table, and the position is the spot.
func _loop(file: String, spot: Vector2, offset_y: float, parent: Node) -> AnimatedSprite2D:
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load(pack_dir + "/" + file)
	fx.offset.y = offset_y
	fx.position = spot
	parent.add_child(fx)
	fx.play()
	return fx


func _show(i: int) -> void:
	if effects.is_empty():
		name_label.text = "No .tres files found next to demo/. Keep demo/ inside the pack folder."
		return
	index = wrapi(i, 0, effects.size())
	if is_instance_valid(current):
		current.queue_free()
	current = AnimatedSprite2D.new()
	current.sprite_frames = load(pack_dir + "/" + effects[index])
	current.scale = Vector2(SIZE, SIZE)
	current.position = Vector2(300, 300)
	add_child(current)
	current.play("default")
	name_label.text = "%s   (%d of %d)" % [effects[index].trim_suffix(".tres"), index + 1, effects.size()]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_show(index + 1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_right"):
		_show(index + 1)
	elif event.is_action_pressed("ui_left"):
		_show(index - 1)
