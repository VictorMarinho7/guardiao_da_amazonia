class_name SelectionBasket
extends PanelContainer

signal food_dropped(food: FoodData, source: FoodOptionButton)

const SLOT_SIZE := Vector2(72.0, 72.0)
const SLOT_SPACING: int = 8
const SLOT_PADDING: float = 8.0

@onready var selection_slots: HBoxContainer = $SelectionSlots

var can_receive: bool = true


func _ready() -> void:
	# O painel principal recebe os alimentos arrastados.
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Os elementos visuais internos não bloqueiam o drag and drop.
	selection_slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection_slots.alignment = BoxContainer.ALIGNMENT_CENTER
	selection_slots.add_theme_constant_override("separation", SLOT_SPACING)


# Verifica se o alimento pode ser solto na cesta.
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not can_receive:
		return false

	if not data is Dictionary:
		return false

	if data.get("type", "") != "food":
		return false

	if not data.get("food") is FoodData:
		return false

	var source = data.get("source")

	if not is_instance_valid(source):
		return false

	if not source is FoodOptionButton:
		return false

	return source.available


# Recebe o alimento arrastado; a barraca realiza a coleta.
func _drop_data(at_position: Vector2, data: Variant) -> void:
	if not _can_drop_data(at_position, data):
		return

	var food: FoodData = data["food"]
	var source: FoodOptionButton = data["source"]

	food_dropped.emit(food, source)


# Atualiza a aparência dos slots conforme os alimentos da mochila.
func update_slots(items: Array[FoodData], capacity: int) -> void:
	for child in selection_slots.get_children():
		selection_slots.remove_child(child)
		child.queue_free()

	for index in range(capacity):
		var slot := PanelContainer.new()
		slot.name = "BasketSlot%d" % (index + 1)
		slot.custom_minimum_size = SLOT_SIZE
		slot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var food: FoodData = null
		if index < items.size():
			food = items[index]

		var has_icon: bool = food != null and food.icon != null
		slot.add_theme_stylebox_override("panel", _make_slot_style(has_icon))
		selection_slots.add_child(slot)

		if has_icon:
			var icon := TextureRect.new()
			icon.name = "FoodIcon"
			icon.texture = food.icon
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(icon)


# Define fundo, borda e respiro interno de cada slot.
func _make_slot_style(filled: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#2D463E") if filled else Color("#233630")
	style.border_color = Color("#C7A16C") if filled else Color("#5E7568")
	style.set_border_width_all(2 if filled else 1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(SLOT_PADDING)
	return style
