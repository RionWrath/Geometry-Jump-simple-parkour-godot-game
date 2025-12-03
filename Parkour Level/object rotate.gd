# rotator.gd
extends Node3D

## Kecepatan putaran dalam derajat per detik.
## Nilai positif akan berputar ke satu arah, nilai negatif ke arah sebaliknya.
@export var rotation_speed: float = 90.0

## Sumbu putaran yang diinginkan.
## (0, 1, 0) untuk berputar seperti gasing (sumbu Y).
## (1, 0, 0) untuk berputar seperti roda (sumbu X).
@export var rotation_axis: Vector3 = Vector3.UP


func _process(delta: float) -> void:
	# Fungsi rotate() akan memutar node di sekitar sumbu yang diberikan.
	# Kita normalisasi sumbu agar panjang vektornya tidak mempengaruhi kecepatan.
	# Kita ubah kecepatan dari derajat ke radian karena fungsi rotate() menggunakan radian.
	rotate(rotation_axis.normalized(), deg_to_rad(rotation_speed * delta))
