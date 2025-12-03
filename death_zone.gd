# death_zone.gd
extends Area3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	# Cek jika yang masuk adalah pemain.
	if body.is_in_group("player"):
		# Panggil fungsi respawn yang ada di script player.
		# Ini adalah cara yang bersih, DeathZone tidak perlu tahu cara respawn,
		# ia hanya memberi tahu Player untuk respawn.
		if body.has_method("respawn"):
			body.respawn()
