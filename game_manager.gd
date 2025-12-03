# game_manager.gd
extends Node


var current_checkpoint_position: Vector3 = Vector3(16, 0.3, 10)

# Fungsi untuk di panggil oleh scene Checkpoint untuk update posisi.
func set_new_checkpoint(new_position: Vector3):
	print("Checkpoint baru diatur ke: ", new_position)
	current_checkpoint_position = new_position
