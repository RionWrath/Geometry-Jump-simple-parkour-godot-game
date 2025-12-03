
extends Node



func _ready() -> void:
	# Temukan node MainMenu di root tree
	var main_menu = get_tree().get_root().get_node("MainMenu")
	if main_menu:
		# Hubungkan sinyal 'game_started' dari menu ke fungsi di script ini
		main_menu.game_started.connect(on_game_started)

# Fungsi ini akan dipanggil saat sinyal game_started diterima
func on_game_started() -> void:
	print("Game dimulai! Animasi dipercepat.")
	# Contoh aksi: percepat animasi putaran
	

	# Di game sungguhan, di sinilah Anda akan mengaktifkan input pemain:
	# set_process_input(true)
