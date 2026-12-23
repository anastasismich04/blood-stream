extends Control
## Title screen: Continue / Start New Game / Settings / Quit.
## On launch MenuIntro plays first; any key or click skips it.

enum Item { CONTINUE, NEW_GAME, SETTINGS, QUIT }

const TITLE := "BLOOD STREAM"
const TITLE_Y := 30
const TITLE_BOX_H := 32
const TITLE_FONT := preload("res://assets/fonts/Silkscreen-Bold.ttf")
const TITLE_SIZE := 24  # Silkscreen is crisp at multiples of 8

var _title: Label
var _menu: MenuList
var _info: Label
var _hint: Label
var _confirm_box: Control
var _confirm_menu: MenuList
var _background: FleshBackground
var _drip: BloodDrip
var _intro: MenuIntro


func _ready() -> void:
	GameState.mode = GameState.Mode.MENU
	_background = FleshBackground.new()
	add_child(_background)
	_build_title()
	_build_menu()
	_build_footer()
	_build_confirm()
	_refresh_info()
	if MenuIntro.seen:
		AudioManager.play_music("menu")
	else:
		_play_intro()


func _build_title() -> void:
	_title = Label.new()
	_title.text = TITLE
	_title.add_theme_font_override("font", TITLE_FONT)
	_title.add_theme_font_size_override("font_size", TITLE_SIZE)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.position = Vector2(0, TITLE_Y)
	_title.size = Vector2(320, TITLE_BOX_H)
	# Cut off at the foot of the letters, so they can rise out of the stream.
	var clip := Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.size = Vector2(320, TITLE_Y + _title_baseline() + 1)
	add_child(clip)
	clip.add_child(_title)

	# Drops fall from the bottom of real letters.
	var text_w := TITLE_FONT.get_string_size(TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
	var left := floorf((320.0 - text_w) / 2.0)
	var cols := PackedInt32Array()
	for i in TITLE.length():
		if TITLE[i] == " ":
			continue
		var before := TITLE_FONT.get_string_size(TITLE.substr(0, i), HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
		var cw := TITLE_FONT.get_char_size(TITLE.unicode_at(i), TITLE_SIZE).x
		cols.append(int(left + before + floorf(cw / 2.0)))
	_drip = BloodDrip.new()
	_drip.drip_columns = cols
	_drip.position = Vector2(0, TITLE_Y + _title_baseline())
	_drip.size = Vector2(320, 180)
	add_child(_drip)


## Pixel offset from the label top to the bottom of the letters.
func _title_baseline() -> float:
	var line_h := TITLE_FONT.get_height(TITLE_SIZE)
	var top_pad := floorf((TITLE_BOX_H - line_h) / 2.0)  # Label centres the line vertically
	return top_pad + TITLE_FONT.get_ascent(TITLE_SIZE)


func _build_menu() -> void:
	_menu = MenuList.new()
	_menu.line_height = 20
	_menu.font_size = 16
	_menu.position = Vector2(0, 80)
	_menu.size = Vector2(320, 80)
	add_child(_menu)
	_menu.set_items([
		{ "text": "CONTINUE GAME", "enabled": SaveManager.has_save() and not SaveManager.get_save_info().is_empty() },
		{ "text": "START NEW GAME", "enabled": true },
		{ "text": "SETTINGS", "enabled": true },
		{ "text": "QUIT", "enabled": true },
	])
	_menu.activated.connect(_on_activated)
	_menu.selection_changed.connect(func(_i): _refresh_info())


func _build_footer() -> void:
	# Save info replaces the key hint while Continue is selected.
	_info = _small_label(Vector2(0, 166), Palette.FLESH)
	_hint = _small_label(Vector2(0, 166), Color("4a2a28"))
	var up := InputManager.key_name(InputManager.get_keys("dialogue_up")[0])
	var down := InputManager.key_name(InputManager.get_keys("dialogue_down")[0])
	var ok := InputManager.key_name(InputManager.get_keys("dialogue_confirm")[0])
	_hint.text = "%s/%s  CHOOSE      %s  CONFIRM" % [up, down, ok]


func _small_label(pos: Vector2, col: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = Vector2(320, 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", col)
	add_child(l)
	return l


func _process(_delta: float) -> void:
	# Title throbs with the heartbeat.
	_title.add_theme_color_override("font_color", Palette.BLOOD.lerp(Palette.BLOOD_LIT, Heartbeat.intensity()))
	if _intro:
		_show_intro()


# --- the opening ----------------------------------------------------------

func _play_intro() -> void:
	_intro = MenuIntro.new()
	_intro.line_y = TITLE_Y + _title_baseline() + 1
	_intro.landed.connect(func():
		AudioManager.sfx("impact", 1.0, 0.0)
		AudioManager.play_music("menu", 0.0))
	_intro.finished.connect(_end_intro)
	add_child(_intro)
	_menu.active = false
	_drip.visible = false
	_drip.set_process(false)
	_show_intro()


func _show_intro() -> void:
	_title.position.y = TITLE_Y + roundf((1.0 - _intro.title_rise()) * 34.0)
	_background.reach = _intro.vein_reach()
	for part: Control in [_menu, _info, _hint]:
		part.modulate.a = _intro.menu_alpha()


func _end_intro() -> void:
	_intro = null
	_title.position.y = TITLE_Y
	_background.reach = INF
	for part: Control in [_menu, _info, _hint]:
		part.modulate.a = 1.0
	_menu.active = true
	_drip.visible = true
	_drip.set_process(true)


func _refresh_info() -> void:
	if _menu.selected == Item.CONTINUE:
		var info := SaveManager.get_save_info()
		_info.text = "LAST SAVE  -  %s PLAYED" % _format_time(float(info.get("playtime_seconds", 0)))
	else:
		_info.text = ""
	_hint.visible = _info.text == ""


func _format_time(seconds: float) -> String:
	var m := int(seconds) / 60
	if m < 60:
		return "%dM" % m
	return "%dH %02dM" % [m / 60, m % 60]


func _on_activated(index: int) -> void:
	match index:
		Item.CONTINUE:
			_continue_game()
		Item.NEW_GAME:
			if SaveManager.has_save():
				_show_confirm(true)
			else:
				_start_new_game()
		Item.SETTINGS:
			_menu.active = false
			SceneRouter.change_scene(ScenePaths.SETTINGS)
		Item.QUIT:
			get_tree().quit()


func _continue_game() -> void:
	if not SaveManager.load_game():
		_menu.set_item_enabled(Item.CONTINUE, false)
		_info.text = "SAVE COULD NOT BE READ"
		return
	var path := GameState.current_scene
	if not ResourceLoader.exists(path):
		path = ScenePaths.OPENING
	_menu.active = false
	SceneRouter.change_scene(path)
	GameUI.recap_on_arrival()


func _start_new_game() -> void:
	_menu.active = false
	GameState.reset()
	SceneRouter.change_scene(ScenePaths.OPENING)


# --- "Start over?" prompt -------------------------------------------------

func _build_confirm() -> void:
	_confirm_box = Control.new()
	_confirm_box.visible = false
	_confirm_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_confirm_box)

	var shade := ColorRect.new()
	shade.color = Color(Palette.VOID, 0.85)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_box.add_child(shade)

	var q := Label.new()
	q.text = "START OVER?\n\nYOUR OLD SAVE WILL BE REPLACED\nTHE NEXT TIME THE GAME SAVES."
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q.add_theme_color_override("font_color", Palette.FLESH_LIT)
	q.position = Vector2(0, 58)
	q.size = Vector2(320, 40)
	_confirm_box.add_child(q)

	_confirm_menu = MenuList.new()
	_confirm_menu.line_height = 20
	_confirm_menu.font_size = 16
	_confirm_menu.position = Vector2(0, 106)
	_confirm_menu.size = Vector2(320, 44)
	_confirm_box.add_child(_confirm_menu)
	_confirm_menu.set_items([
		{ "text": "BEGIN AGAIN", "enabled": true },
		{ "text": "GO BACK", "enabled": true },
	])
	_confirm_menu.select(1)  # safe default
	_confirm_menu.activated.connect(func(i):
		_show_confirm(false)
		if i == 0:
			_start_new_game())


func _show_confirm(show: bool) -> void:
	_confirm_box.visible = show
	_confirm_menu.active = show
	_menu.active = not show
	if show:
		_confirm_menu.select(1)


func _input(event: InputEvent) -> void:
	if _intro:
		var key: bool = event is InputEventKey and event.pressed and event.physical_keycode != KEY_F11
		if key or (event is InputEventMouseButton and event.pressed):
			_intro.skip()
			get_viewport().set_input_as_handled()
		return
	if _confirm_box.visible and Overlay.is_right_click(event):
		_show_confirm(false)
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _confirm_box.visible and Overlay.is_close_event(event):
		_show_confirm(false)
		get_viewport().set_input_as_handled()
