
class_name SelectionBasket
extends PanelContainer

signal food_dropped(food: FoodData, source: FoodOptionButton)

@onready var selection_slots: HBoxContainer = $SelectionSlots

var can_receive: bool = true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	selection_slots.mouse_filter = Control.MOUSE_FILTER_IGNORE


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


# Recebe o alimento arrastado.
func _drop_data(at_position: Vector2, data: Variant) -> void:
	if not _can_drop_data(at_position, data):
		return

	var food: FoodData = data["food"]
	var source: FoodOptionButton = data["source"]

	food_dropped.emit(food, source)


# Atualiza os slots visuais da cesta.
func update_slots(items: Array[FoodData], capacity: int) -> void:
	for child in selection_slots.get_children():
		selection_slots.remove_child(child)
		child.queue_free()

	for i in range(capacity):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(76, 76)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE

		selection_slots.add_child(slot)

		if i < items.size():
			var food: FoodData = items[i]

			if food != null and food.icon != null:
				var icon := TextureRect.new()
				icon.texture = food.icon
				icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE

				slot.add_child(icon)
