extends Node

const SAVE_PATH = "user://save_data.json"

# Data default
var save_data = {
	"unlocked_levels": 1,
	"has_seen_intro": false
}

func _ready():
	load_game()

# Fungsi untuk membuka level selanjutnya
func complete_level(level_number: int):
	if level_number >= save_data["unlocked_levels"]:
		save_data["unlocked_levels"] = level_number + 1
		save_game()

# Fungsi untuk menandai intro sudah ditonton
func set_intro_seen(status: bool):
	save_data["has_seen_intro"] = status
	save_game()

func save_game():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(save_data)
		file.store_string(json_string)
		file.close() # Biasakan ditutup setelah dipakai

func load_game():
	if not FileAccess.file_exists(SAVE_PATH):
		return
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			# Gunakan merge/assign agar jika ada key baru di script tidak error
			var loaded_data = json.get_data()
			for key in loaded_data:
				save_data[key] = loaded_data[key]
