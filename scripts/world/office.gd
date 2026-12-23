extends Location
## Derrick's office: first playable room.
## First visit: he walks in, talks to himself, then the player takes over.
## Goal: read the contract on the desk (it goes into the inventory for good),
## then gear up before leaving: forged papers from the coat on the rack,
## the golden revolver from the desk drawer. The door won't let him go
## without both.

const ENTRY_FROM := Vector2(274, 61)
const ENTRY_TO := Vector2(274, 88)
const CONTRACT_ID := "contract_harlequin"
const FAKE_ID := "fake_id"
const REVOLVER := "golden_revolver"

@onready var door_open: Sprite2D = $DoorOpen
@onready var contract_sprite: Sprite2D = $World/Desk/Contract
@onready var desk_spot: Interactable = $Interactables/Desk
@onready var coat_spot: Interactable = $Interactables/CoatRack
@onready var door_spot: Interactable = $Interactables/Door


func _ready() -> void:
	desk_spot.interacted.connect(_on_desk)
	coat_spot.interacted.connect(_on_coat_rack)
	door_spot.interacted.connect(_on_door)
	_refresh_desk()
	super()


func _arrive(_from_save: bool, spawn: String) -> void:
	if not GameState.get_flag("office_entered"):
		_enter()
	elif spawn == "street":
		_back_from_street()
	else:
		GameState.mode = GameState.Mode.EXPLORE


## Coming back in from the street: through the door, a step inside.
func _back_from_street() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.global_position = ENTRY_FROM
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	await walk(ENTRY_TO + Vector2(0, -12), 1.5)
	door_open.visible = false
	GameState.mode = GameState.Mode.EXPLORE


func _enter() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	player.global_position = ENTRY_FROM
	player.face(Vector2.DOWN)
	door_open.visible = true
	AudioManager.sfx("door")
	if not await pause(1.2):  # let the fade-in finish
		return
	await walk(ENTRY_TO)
	door_open.visible = false
	if not await pause(0.5):
		return
	await talk("office_arrive")
	GameState.set_flag("office_entered")
	GameState.mode = GameState.Mode.EXPLORE
	SaveManager.save_game()


func _on_desk(_by: Node) -> void:
	if GameState.get_flag("contract_read"):
		if Inventory.has(REVOLVER):
			DialogueManager.start("office_desk_after")
		else:
			_take(REVOLVER, "office_take_revolver", "has_revolver")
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


func _on_coat_rack(_by: Node) -> void:
	if Inventory.has(FAKE_ID):
		DialogueManager.start("office_coat_rack")
	else:
		_take(FAKE_ID, "office_take_id", "has_fake_id")


## Derrick talks about the item, then puts it on. Saved straight away.
func _take(item: String, dialogue: String, flag: String) -> void:
	DialogueManager.start(dialogue)
	await DialogueManager.dialogue_ended
	if not is_inside_tree() or Inventory.has(item):
		return
	Inventory.add(item)
	GameState.set_flag(flag)
	_refresh_desk()
	GameUI.show_toast("Equipped: %s" % Inventory.get_item(item).get("name", item))
	SaveManager.save_game()


func ready_to_leave() -> bool:
	return GameState.get_flag("contract_read") == true and Inventory.has(FAKE_ID) and Inventory.has(REVOLVER)


func _on_door(_by: Node) -> void:
	if not ready_to_leave():
		return  # the door dialogue says what's missing
	await DialogueManager.dialogue_ended
	if is_inside_tree():
		_leave()


## Out through the door, down to the street.
func _leave() -> void:
	GameState.mode = GameState.Mode.CUTSCENE
	door_open.visible = true
	AudioManager.sfx("door")
	player.face(Vector2.UP)
	await walk(ENTRY_TO + Vector2(0, -12), 1.5)
	await walk(ENTRY_FROM, 1.5)
	if not is_inside_tree():
		return
	player.visible = false
	leave_to(ScenePaths.STREET, "office_door")


func _refresh_desk() -> void:
	var read: bool = GameState.get_flag("contract_read") == true
	contract_sprite.visible = not read
	if not read:
		desk_spot.prompt = "Read"
	elif not Inventory.has(REVOLVER):
		desk_spot.prompt = "Search"
	else:
		desk_spot.prompt = "Examine"
	coat_spot.prompt = "Examine" if Inventory.has(FAKE_ID) else "Search"

