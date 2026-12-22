extends Control
## Placeholder. Derrick's opening monologue goes here in the next step.

func _ready() -> void:
	GameState.current_scene = ScenePaths.INTRO
	GameState.mode = GameState.Mode.CUTSCENE

	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var l := Label.new()
	l.text = "INTRODUCTION\n\nDERRICK'S MONOLOGUE COMES NEXT\n\n\nESC  BACK TO MENU"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Palette.FLESH)
	l.position = Vector2(0, 60)
	l.size = Vector2(320, 60)
	add_child(l)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneRouter.change_scene(ScenePaths.MAIN_MENU)
