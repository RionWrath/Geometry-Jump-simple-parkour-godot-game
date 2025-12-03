# main_menu.gd (Versi Final yang Disederhanakan)
extends Control

# Path ke scene gameplay utama Anda
var game_scene_path = "res://main.tscn"

func _ready() -> void:
	# Hubungkan tombol seperti biasa
	$UI/MainMargin/MenuButtons/StartButton.pressed.connect(_on_start_button_pressed)
	$UI/MainMargin/MenuButtons/QuitButton.pressed.connect(_on_quit_button_pressed)
	
	# Pastikan kursor terlihat di main menu
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_start_button_pressed() -> void:
	# Cukup panggil fungsi untuk berpindah scene. Ini akan membuang scene menu
	# dan memuat scene gameplay yang bersih.
	get_tree().change_scene_to_file(game_scene_path)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
