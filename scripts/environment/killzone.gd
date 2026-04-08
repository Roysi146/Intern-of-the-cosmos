extends Node2D

func _on_body_entered(body: Node2D) -> void:
	# Cek apakah objek yang masuk (body) memiliki fungsi die()
	# Jika ya, itu pasti si Manusia, panggil fungsinya.
	if body.has_method("die"):
		body.die()
