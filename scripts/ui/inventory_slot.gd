class_name InventorySlot
extends Panel

var stored_object: CosmicObject = null
var icon: Node = null

## --- AUDIO SETTINGS ---
@export var store_sfx: AudioStream    # Suara "Srup!" saat masuk kantong
@export var retrieve_sfx: AudioStream # Suara "Pop!" saat dikeluarkan

signal object_stored(slot: InventorySlot)
signal object_retrieved(slot: InventorySlot)

func store(obj: CosmicObject) -> void:
	stored_object = obj
	
	# --- PLAY SFX STORE ---
	_play_ui_sfx(store_sfx)
	
	# 1. Ambil icon DULU
	_show_icon(obj)
	
	# 2. Proses "Nuclear"
	obj.set_active(false)
	
	if obj.get_parent():
		obj.get_parent().remove_child(obj)
	
	add_child(obj)
	object_stored.emit(self)

func retrieve() -> CosmicObject:
	if stored_object == null:
		return null
	
	# --- PLAY SFX RETRIEVE ---
	_play_ui_sfx(retrieve_sfx)
	
	var obj := stored_object
	stored_object = null
	
	remove_child(obj)
	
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

## Fungsi helper agar suara UI stabil dan tidak terpotong manipulasi parent
func _play_ui_sfx(stream: AudioStream) -> void:
	if stream == null: return
	
	var sfx_player = AudioStreamPlayer.new()
	# Pakai root supaya aman dari proses remove_child/add_child di UI
	get_tree().root.add_child(sfx_player) 
	sfx_player.stream = stream
	sfx_player.bus = "SFX" # Atau "Master"
	sfx_player.volume_db = -5.0 # Atur di sini kalau kekecilan/kegedean
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)

# --- FUNGSI SISANYA TETAP SAMA ---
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
		icon = icon_anim
		
	elif static_sprite:
		var icon_rect = TextureRect.new()
		icon_rect.texture = static_sprite.texture
		icon_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		
		add_child(icon_rect)
		icon = icon_rect

func is_empty() -> bool:
	return stored_object == null
