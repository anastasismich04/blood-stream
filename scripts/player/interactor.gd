class_name Interactor
extends Area2D
## Derrick's reach. Sits in front of him, picks the nearest Interactable,
## shows its prompt, and triggers it when Interact is pressed.

@export var reach := 12.0
@export var radius := 9.0

var target: Interactable = null
var _player: Player
var _prompt: Control
var _prompt_label: Label


func _ready() -> void:
	_player = get_parent() as Player
	collision_layer = 0
	collision_mask = 4
	monitorable = false
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)

	# Own layer so room lighting doesn't darken the prompt.
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_prompt = Control.new()
	_prompt.visible = false
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_prompt)
	var bg := ColorRect.new()
	bg.color = Color(Palette.VOID, 0.85)
	bg.name = "Bg"
	_prompt.add_child(bg)
	_prompt_label = Fonts.ui("", Palette.FLESH_LIT)
	_prompt_label.position = Vector2(2, -2)  # the font sits low in its line
	_prompt.add_child(_prompt_label)


func _physics_process(_delta: float) -> void:
	position = _player.facing * reach + Vector2(0, -6)
	var best: Interactable = null
	var best_d := INF
	if GameState.can_move():
		for a in get_overlapping_areas():
			if a is Interactable and a.enabled:
				var d := global_position.distance_squared_to(a.global_position)
				if d < best_d:
					best_d = d
					best = a
	target = best
	_update_prompt()


func _update_prompt() -> void:
	_prompt.visible = target != null
	if target == null:
		return
	var key := InputManager.key_name(InputManager.get_keys("interact")[0]).to_upper()
	_prompt_label.text = "%s %s" % [key, target.prompt.to_upper()]
	var w := _prompt_label.get_minimum_size().x + 4
	var bg: ColorRect = _prompt.get_node("Bg")
	bg.size = Vector2(w, 9)
	var p := target.global_position + target.prompt_offset - Vector2(floorf(w / 2.0), 9)
	p = get_viewport().get_canvas_transform() * p
	p.x = clampf(p.x, 2, 318 - w)
	_prompt.position = p.floor()


func _unhandled_input(event: InputEvent) -> void:
	if target and GameState.can_move() and event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		target.interact(_player)
