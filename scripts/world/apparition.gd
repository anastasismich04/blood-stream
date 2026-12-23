class_name Apparition
extends NPC
## Somebody only Derrick can see: no collision, nothing to press. Gone as
## soon as he gets close, or once `gone_flag` is set.

## 0 = doesn't mind being approached.
@export var near := 0.0

var _leaving := false


func _ready() -> void:
	super()
	if is_queued_for_deletion() or Engine.is_editor_hint():
		return
	collision_layer = 0
	interactable.enabled = false


func _process(delta: float) -> void:
	super(delta)
	if Engine.is_editor_hint() or _leaving:
		return
	var here := get_tree().current_scene as Location
	var close := near > 0.0 and here != null and here.player != null \
		and here.player.global_position.distance_to(global_position) < near
	if close or not is_here():
		_leaving = true
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.25)
		tw.tween_callback(queue_free)
