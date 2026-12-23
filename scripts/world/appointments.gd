class_name AppointmentsOffice
extends Interior
## The Appointments Office. An ordinary Interior on every visit but one:
## the last hour (flag "pell_night", until "pell_dead"), which is a scene.
## The words are in data/dialogue/pell_called, _inside, _back and _shot.

const STAND := Vector2(160, 128)     # Derrick, in front of the desk
const AT_DOOR := Vector2(160, 62)    # Pell, on the threshold

@onready var pell: NPC = get_node_or_null("World/Pell")
@onready var oak_open: Sprite2D = $OakOpen
@onready var tracks: Sprite2D = $Tracks
@onready var flash: ColorRect = $Overlay/Flash


func _ready() -> void:
	tracks.visible = GameState.get_flag("pell_dead") == true
	if GameState.get_flag("nightly_key") and not GameState.get_flag("lair_done"):
		$World/SecretaryRook.queue_free()  # gone home, without his key
	if GameState.get_flag("woman_gone") and has_node("World/PetitionerB"):
		$World/PetitionerB.queue_free()
	super()


func _arrive(from_save: bool, spawn: String) -> void:
	if GameState.get_flag("pell_night") and not GameState.get_flag("pell_dead"):
		_last_hour()
	elif spawn == "waited" or spawn == "oak":
		GameState.mode = GameState.Mode.CUTSCENE
		player.face(Vector2.DOWN if spawn == "waited" else Vector2.RIGHT)
		if not await pause(0.8):
			return
		await talk("office_waited" if spawn == "waited" else "rook_news")
		if is_inside_tree():
			GameState.mode = GameState.Mode.EXPLORE
			SaveManager.save_game()
	else:
		super(from_save, spawn)


func _on_talk_ended(id: String) -> void:
	super(id)
	if GameState.get_flag("lair_wait"):     # sits until everybody has gone
		GameState.flags.erase("lair_wait")
		GameState.set_flag("nightly_key")
		GameState.set_flag("office_empty")
		leave_to(ScenePaths.APPOINTMENTS, "waited", 1.2)
	elif GameState.get_flag("go_down"):
		GameState.flags.erase("go_down")
		_go_down()


func _go_down() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	_oak(true)
	await walk(AT_DOOR, 1.5)
	if is_inside_tree():
		player.visible = false
		leave_to(ScenePaths.LAIR, "", 1.2)


func _last_hour() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	AudioManager.play_music("", 2.5)
	pell.interactable.enabled = false
	player.global_position = entry_from
	player.face(Vector2.DOWN)
	if not await pause(0.6):
		return
	await walk(Vector2(entry_to.x, STAND.y), 2.5)
	await walk(STAND, 4.0)
	if not is_inside_tree():
		return
	player.face(Vector2.UP)
	await talk("pell_called")
	if not await pause(0.5):
		return

	_oak(true)
	await _move_pell(AT_DOOR, 2.6)
	if not is_inside_tree():
		return
	await _fade_pell(0.0, 0.8)
	_oak(false, false)
	if not await pause(1.4):
		return
	await talk("pell_inside")
	if not await pause(2.6):
		return

	_oak(true)
	await _fade_pell(1.0, 0.5)
	await talk("pell_back")
	if not is_inside_tree():
		return
	await _shot()
	if not is_inside_tree():
		return
	await talk("pell_shot")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


## The bell first, then the shot under it. What happens is left in the dark.
func _shot() -> void:
	AudioManager.sfx("bell")
	if not await pause(0.12):
		return
	AudioManager.sfx("shot")
	flash.color = Color("f4e8c8")
	flash.visible = true
	if not await pause(0.07):
		return
	flash.color = Color.BLACK
	pell.queue_free()
	_oak(false, false)
	tracks.visible = true
	if not await pause(2.2):
		return
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.0, 1.6)
	await tw.finished
	flash.visible = false


func _oak(open: bool, sound := true) -> void:
	oak_open.visible = open
	if sound:
		AudioManager.sfx("door")


func _move_pell(to: Vector2, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(at: Vector2): pell.global_position = at.round(), pell.global_position, to, seconds)
	await tw.finished


func _fade_pell(alpha: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(pell, "modulate:a", alpha, seconds)
	await tw.finished
