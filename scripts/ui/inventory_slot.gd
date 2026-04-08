class_name InventorySlot
extends Panel

var stored_object: CosmicObject = null
var icon: TextureRect = null

signal object_stored(slot: InventorySlot)
signal object_retrieved(slot: InventorySlot)

func store(obj: CosmicObject) -> void:
	stored_object = obj
	obj.hide()
	obj.set_physics_process(false)
	obj.remove_from_group("cosmic_objects")
	obj.remove_from_group("draggable")
	_show_icon(obj)
	object_stored.emit(self)

func _show_icon(obj: CosmicObject) -> void:
	# buat TextureRect baru
	icon = TextureRect.new()
	icon.texture = obj.get_node("Sprite2D").texture
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# isi penuh slot
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(icon)

func retrieve() -> CosmicObject:
	if stored_object == null:
		return null
	var obj := stored_object
	stored_object = null
	obj.show()
	obj.set_physics_process(true)
	obj.add_to_group("cosmic_objects")
	obj.add_to_group("draggable")
	# hapus icon
	if icon:
		icon.queue_free()
		icon = null
	object_retrieved.emit(self)
	return obj

func is_empty() -> bool:
	return stored_object == null
