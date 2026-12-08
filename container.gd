extends GridContainer


@export var levels: Dictionary[String, PackedScene] = {}
@export var button_texture: Texture2D
@export var button_focused_texture: Texture2D
@export var starting_level_name: String

func _ready() -> void:
	
	for level_name in levels:
		var btn = TextureButton.new()
		btn.texture_normal = button_texture
		btn.texture_focused = button_focused_texture
		var label = Label.new()
		label.text = level_name
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_child(label)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var level_scene = levels[level_name]
		btn.pressed.connect(_on_level_button_pressed.bind(level_scene))
		
		add_child(btn)
		if level_name == starting_level_name:
			btn.grab_focus()
func _on_level_button_pressed(scene: PackedScene) -> void:
		if scene:
			var tween = create_tween()
		
			# 2. Smoothly animate the opacity (modulate:a) of the parent node to 0 over 0.5 seconds
			tween.tween_property($"..", "modulate:a", 0.0, 0.5)
			await tween.finished
			SM.cutSceneToLevel(scene.resource_path,"")
