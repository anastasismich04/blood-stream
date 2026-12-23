extends "res://tests/capture_world.gd"
## Dev tool: the title screen's opening, frame by frame, then the settings.
##   godot --path . res://tests/capture_menu.tscn -- <output_dir>


func _shots() -> void:
	MenuIntro.seen = false
	await _load(ScenePaths.MAIN_MENU)
	var menu: Control = get_tree().current_scene
	for t in [1.45, 1.85, 2.4, 3.5, 4.3, 5.7]:
		await _until_time(menu, t)
		await _shot("60_intro_%d" % int(t * 100))
	while menu._intro:
		await get_tree().process_frame
	await _wait(0.3)
	await _shot("61_menu")
	await _load(ScenePaths.SETTINGS)
	for i in 3:
		get_tree().current_scene.open_tab(i)
		await _wait(0.2)
		await _shot("62_settings_%d" % i)
	await _load(ScenePaths.MOTEL_ROOM)
	GameUI.open_pause()
	await _wait(0.2)
	await _shot("63_pause")
	GameUI.pause_menu.sound_requested.emit()
	await _wait(0.2)
	await _shot("64_sound")
	GameUI.close_all()


func _until_time(menu: Control, t: float) -> void:
	while menu._intro and menu._intro._t < t:
		await get_tree().process_frame
