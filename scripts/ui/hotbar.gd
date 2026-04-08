class_name Hotbar
extends HBoxContainer

@onready var slots: Array[InventorySlot] = [
	$Slot1, $Slot2, $Slot3
]

func get_slot_at_mouse() -> InventorySlot:
	for slot in slots:
		if slot.get_global_rect().has_point(get_global_mouse_position()):
			return slot
	return null

func get_empty_slot() -> InventorySlot:
	for slot in slots:
		if slot.is_empty():
			return slot
	return null
	
