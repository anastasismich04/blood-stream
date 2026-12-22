extends Node2D
## Derrick's office: first playable room.
## First visit: he walks in, talks to himself, then the player takes over.
## Goal: read the contract on the desk. It goes into the inventory for good.

const ENTRY_FROM := Vector2(274, 61)
const ENTRY_TO := Vector2(274, 88)
const CONTRACT_ID := "contract_harlequin"

@onready var player: Player = $World/Derrick
@onready var door_open: Sprite2D = $DoorOpen
@onready var contract_sprite: Sprite2D = $World/Desk/Contract
@onready var desk_spot: Interactable = $Interactables/Desk


func _ready() -> void:
	GameState.current_scene = ScenePaths.OFFICE
	SaveManager.about_to_save.connect(_store_position)
	desk_spot.interacted.connect(_on_desk)
	_refresh_desk()
	if GameState.get_flag("office_entered"):
		if GameState.player_position != Vector2.ZERO:
			player.global_position = GameState.player_position
		GameState.mode = GameState.Mode.EXPLORE
	else:
		_enter()


func _exit_tree() -> void:
	if SaveManager.about_to_save.is_connected(_store_position):
		SaveManager.about_to_save.disconnect(_store_position)


func _enter() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.global_position = ENTRY_FROM
	player.face(Vector2.DOWN)
	door_open.visible = true
	await get_tree().create_timer(1.2).timeout  # let the fade-in finish
	if not is_inside_tree():
		return
	await player.walk_to(ENTRY_TO)
	door_open.visible = false
	await get_tree().create_timer(0.5).timeout
	if not is_inside_tree():
		return
	DialogueManager.start("office_arrive")
	await DialogueManager.dialogue_ended
	GameState.set_flag("office_entered")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _on_desk(_by: Node) -> void:
	if GameState.get_flag("contract_read"):
		DialogueManager.start("office_desk_after")
		return
	GameUI.open_document(CONTRACT_ID)
	await GameUI.document_closed
	Inventory.add(CONTRACT_ID)
	GameState.set_flag("contract_read")
	_refresh_desk()
	DialogueManager.start("office_contract_reaction")
	await DialogueManager.dialogue_ended
	var key := InputManager.key_name(InputManager.get_keys("inventory")[0]).to_upper()
	GameUI.show_toast("Contract added. Press %s to view it." % key)
	SaveManager.save_game()


func _refresh_desk() -> void:
	var read: bool = GameState.get_flag("contract_read") == true
	contract_sprite.visible = not read
	desk_spot.prompt = "Examine" if read else "Read"


func _store_position() -> void:
	GameState.player_position = player.global_position
