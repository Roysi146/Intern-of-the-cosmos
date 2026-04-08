class_name InventorySlot
extends Panel

var stored_object: CosmicObject = null
var icon: TextureRect = null

signal object_stored(slot: InventorySlot)
signal object_retrieved(slot: InventorySlot)

func store(obj: CosmicObject) -> void:
	stored_object = obj
	
	# 1. Ambil icon DULU sebelum objek dimatikan/dipindah
	_show_icon(obj)
	
	# 2. Baru lakukan proses "Nuclear"
	obj.set_active(false)
	
	# Safe check: pastikan punya parent sebelum remove
	if obj.get_parent():
		obj.get_parent().remove_child(obj)
	
	add_child(obj) 
	# Sekarang obj ada di dalam Slot tapi hidden, 
	# sedangkan TextureRect (icon) ada di dalam Slot dan visible.

func _show_icon(obj: CosmicObject) -> void:
	if icon: return # Jangan buat double icon
	
	var sprite = obj.get_node_or_null("Sprite2D")
	if not sprite:
		return

	icon = TextureRect.new()
	icon.texture = sprite.texture # Ambil referensi teksturnya saja
	
	# Pengaturan Visual
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Tambahkan ke Slot (Panel), bukan ke obj!
	add_child(icon)

func retrieve() -> CosmicObject:
	if stored_object == null:
		return null
	
	var obj := stored_object
	stored_object = null
	
	# Cabut dari UI
	remove_child(obj)
	
	# Kembalikan ke Arena (Cari node tempat semua planet berada)
	# Kamu bisa pakai grup atau export variable untuk node 'World'
	var world = get_tree().get_first_node_in_group("world_layer")
	if world:
		world.add_child(obj)
	else:
		get_tree().current_scene.add_child(obj)
	
	obj.set_active(true)
	
	if icon:
		icon.queue_free()
		icon = null
		
	object_retrieved.emit(self)
	return obj

func is_empty() -> bool:
	return stored_object == null
