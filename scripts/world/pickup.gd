class_name Pickup
extends Interactable
## A small thing lying about. Can be picked up while `wanted_flag` is set;
## sets `flag` and disappears. A "nightly_" flag brings it back tomorrow.

@export var texture: Texture2D
@export var flag := ""
@export var wanted_flag := ""

var _sprite: Sprite2D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_sprite = Sprite2D.new()
	_sprite.texture = texture
	add_child(_sprite)
	interacted.connect(func(_by): GameState.set_flag(flag))
	GameState.flag_changed.connect(func(_f, _v): _refresh())
	_refresh()


func _refresh() -> void:
	var here: bool = GameState.get_flag(flag) != true
	_sprite.visible = here
	enabled = here and (wanted_flag == "" or GameState.get_flag(wanted_flag) == true)
