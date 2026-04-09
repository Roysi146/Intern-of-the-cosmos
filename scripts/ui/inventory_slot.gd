class_name InventorySlot
extends Panel

var stored_object: CosmicObject = null
var icon: Node = null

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
	if icon: 
		icon.queue_free()
		icon = null

	var anim_sprite = obj.get_node_or_null("AnimatedSprite2D")
	var static_sprite = obj.get_node_or_null("Sprite2D")

	if anim_sprite:
		var icon_anim = AnimatedSprite2D.new()
		icon_anim.sprite_frames = anim_sprite.sprite_frames
		icon_anim.animation = anim_sprite.animation
		icon_anim.position = size / 2
		icon_anim.scale = Vector2(0.3, 0.3) 
		
		add_child(icon_anim)
		icon_anim.play()
		icon = icon_anim # Sekarang aman karena tipe 'icon' sudah umum
		
	elif static_sprite:
		var icon_rect = TextureRect.new()
		icon_rect.texture = static_sprite.texture
		icon_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		
		add_child(icon_rect)
		icon = icon_rect # Aman juga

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
