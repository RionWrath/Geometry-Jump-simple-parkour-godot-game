# checkpoint.gd
extends Area3D

@export var is_active = true

func _ready() -> void:
	# Hubungkan sinyal saat ada body yang masuk ke area ini.
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	# Cek jika checkpoint masih aktif dan yang masuk adalah pemain.
	if is_active and body.is_in_group("player"):
		# Panggil fungsi di GameManager untuk update posisi.
		GameManager.set_new_checkpoint(self.global_position)

		# Nonaktifkan checkpoint ini agar tidak terpicu berulang kali.
		is_active = false

		# Opsi: Beri feedback visual, misal ganti warna atau mainkan suara.
		# get_node("MeshInstance3D").get_active_material(0).albedo_color = Color.GREEN
		print("Checkpoint diaktifkan!")
