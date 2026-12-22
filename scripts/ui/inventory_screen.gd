class_name InventoryScreen
extends Overlay
## Lists what Derrick carries. Documents can be reread from here.

signal read_requested(document_id: String)

var _list: MenuList
var _icon: TextureRect
var _name: Label
var _desc: Label
var _tag: Label
var _hint: Label
var _money: Label
var _ids: Array = []


func _ready() -> void:
	add_child(Overlay.dim_rect(0.7))
	add_child(Overlay.panel(Rect2(8, 8, 304, 164)))

	var title := Fonts.label("INVENTORY", Fonts.UI_BOLD, 16, Palette.BLOOD)
	title.position = Vector2(16, 12)
	add_child(title)

	_money = Fonts.ui("", Palette.BONE)
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_money.position = Vector2(200, 18)
	_money.size = Vector2(104, 10)
	add_child(_money)

	var divider := ColorRect.new()
	divider.color = Color("3a1c1c")
	divider.position = Vector2(124, 36)
	divider.size = Vector2(1, 116)
	add_child(divider)

	_list = MenuList.new()
	_list.align_left = true
	_list.font = Fonts.BODY
	_list.position = Vector2(14, 36)
	_list.size = Vector2(108, 116)
	add_child(_list)
	_list.selection_changed.connect(func(_i): _show_selected())
	_list.activated.connect(_on_activated)

	_icon = TextureRect.new()
	_icon.position = Vector2(134, 38)
	_icon.size = Vector2(32, 32)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_icon)

	_name = Fonts.body("")
	_name.position = Vector2(172, 42)
	_name.size = Vector2(136, 24)
	add_child(_name)

	_tag = Fonts.ui("EQUIPPED", Palette.BLOOD_LIT)
	_tag.position = Vector2(172, 60)
	add_child(_tag)

	_desc = Fonts.body("", Palette.FLESH)
	_desc.position = Vector2(134, 76)
	_desc.size = Vector2(172, 76)
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_desc)

	_hint = Fonts.ui("", Palette.FLESH)
	_hint.position = Vector2(16, 158)
	add_child(_hint)


func _on_open(_args: Dictionary) -> void:
	_list.font_size = Fonts.body_size
	_list.line_height = Fonts.body_line_h() + 2
	Fonts.restyle_body(_name)
	Fonts.restyle_body(_desc)
	_ids = Inventory.items()
	_money.text = Investigation.money_text().to_upper()
	var entries: Array = []
	for id in _ids:
		entries.append({ "text": str(Inventory.get_item(id).get("name", id)), "enabled": true })
	_list.set_items(entries)
	var ok := InputManager.key_name(InputManager.get_keys("dialogue_confirm")[0]).to_upper()
	var inv := InputManager.key_name(InputManager.get_keys("inventory")[0]).to_upper()
	_hint.text = "%s  READ        %s / ESC  CLOSE" % [ok, inv]
	_show_selected()


func set_top(is_top: bool) -> void:
	_list.active = is_top


func _show_selected() -> void:
	if _ids.is_empty() or _list.selected < 0:
		_icon.texture = null
		_name.text = ""
		_desc.text = "Empty pockets. Emptier wallet."
		_tag.visible = false
		return
	var item := Inventory.get_item(_ids[_list.selected])
	_icon.texture = load(item.icon) if item.has("icon") and ResourceLoader.exists(item.icon) else null
	_name.text = str(item.get("name", ""))
	_desc.text = str(item.get("description", ""))
	_tag.visible = bool(item.get("equip", false))


func _on_activated(index: int) -> void:
	var item := Inventory.get_item(_ids[index])
	if item.has("document"):
		read_requested.emit(str(item.document))


func handle_input(event: InputEvent) -> bool:
	if Overlay.is_close_event(event) or event.is_action_pressed("inventory"):
		close()
		return true
	return false
