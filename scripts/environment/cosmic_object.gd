class_name CosmicObject
extends AnimatableBody2D

## --- SETTINGS ---
@export var gravity_strength: float = 300.0
@export var impact_sfx: AudioStream
@export var is_static: bool = false # JIKA TRUE: Objek ini tidak bisa di-drag & drop

## --- STATE ---
var is_active: bool = true
var can_play_impact: bool = true 

func _ready() -> void:
	sync_to_physics = true
	add_to_group("cosmic_objects")
	
	# Hanya masukkan ke grup draggable jika is_static bernilai false
	if not is_static:
		add_to_group("draggable")
	
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play()
	
	if has_node("ImpactArea"):
		$ImpactArea.body_entered.connect(_on_impact_area_body_entered)

func get_gravity_force(target_pos: Vector2) -> Vector2:
	if not is_active:
		return Vector2.ZERO
		
	var direction := global_position - target_pos
	var distance := direction.length()
	
	if distance < 1.0:
		return Vector2.ZERO
	
	var magnitude := gravity_strength / (distance * distance) * 10000
	return direction.normalized() * magnitude

## --- SISTEM TABRAKAN (SFX) ---
func _on_impact_area_body_entered(body: Node2D) -> void:
	if is_active and body != self and can_play_impact:
		if body is RigidBody2D: 
			_play_impact_sfx()

func _play_impact_sfx() -> void:
	if impact_sfx == null: return
	
	can_play_impact = false
	
	var sfx_player = AudioStreamPlayer2D.new()
	add_child(sfx_player)
	sfx_player.stream = impact_sfx
	sfx_player.bus = "SFX" 
	sfx_player.play()
	sfx_player.volume_db = 10.0
	
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.05)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.05)
	
	sfx_player.finished.connect(sfx_player.queue_free)
	
	await get_tree().create_timer(0.2).timeout
	can_play_impact = true

## --- KONTROL AKTIF/NONAKTIF ---
func set_active(active: bool) -> void:
	is_active = active
	visible = active
	set_physics_process(active)
	
	if has_node("CollisionShape2D"):
		$CollisionShape2D.call_deferred("set_disabled", !active)
	
	if has_node("ImpactArea/CollisionShape2D"):
		$ImpactArea/CollisionShape2D.call_deferred("set_disabled", !active)
	
	if active:
		add_to_group("cosmic_objects")
		# Tetap cek is_static saat diaktifkan kembali
		if not is_static:
			add_to_group("draggable")
			
		if has_node("AnimatedSprite2D"):
			$AnimatedSprite2D.play()
	else:
		remove_from_group("cosmic_objects")
		remove_from_group("draggable")
