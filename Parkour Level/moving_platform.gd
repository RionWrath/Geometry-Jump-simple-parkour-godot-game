# MovingPlatform.gd
extends AnimatableBody3D

@export_group("Durasi Gerak")
## Waktu tempuh MINIMAL dari satu titik ke titik lain.
@export var min_travel_duration: float = 3.0
## Waktu tempuh MAKSIMAL dari satu titik ke titik lain.
@export var max_travel_duration: float = 6.0

@export_group("Durasi Jeda")
## Waktu (detik) untuk berhenti sejenak di setiap titik.
@export var wait_duration: float = 1.0

# Variabel internal untuk menyimpan durasi yang sudah diacak.
var _actual_travel_duration: float

# Referensi ke node penanda posisi.
@onready var start_point: Node3D = $StartPoint
@onready var end_point: Node3D = $EndPoint


func _ready() -> void:
	# 1. Inisialisasi generator angka acak.
	# Penting untuk dipanggil agar nilai random berbeda setiap kali game dijalankan.
	randomize()

	# 2. Acak durasi gerak untuk platform ini.
	_actual_travel_duration = randf_range(min_travel_duration, max_travel_duration)
	
	# Posisikan platform di titik awal saat game dimulai.
	global_position = start_point.global_position
	# Mulai proses pergerakan.
	_start_movement_tween()


func _start_movement_tween() -> void:
	var tween = create_tween()
	tween.set_loops()
	
	# 3. Tambahkan JEDA AWAL yang acak.
	# Ini adalah kunci utama untuk membuat platform tidak sinkron.
	# Setiap platform akan menunggu sesaat (antara 0 hingga 2 detik) sebelum bergerak.
	tween.tween_interval(randf_range(0.0, 2.0))
	
	# Langkah 1: Bergerak dari posisi Awal ke Akhir dengan durasi yang sudah diacak.
	tween.tween_property(self, "global_position", end_point.global_position, _actual_travel_duration)
	
	# Langkah 2: Berhenti sejenak di posisi Akhir.
	tween.tween_interval(wait_duration)
	
	# Langkah 3: Bergerak kembali dari posisi Akhir ke Awal.
	tween.tween_property(self, "global_position", start_point.global_position, _actual_travel_duration)

	# Langkah 4: Berhenti sejenak di posisi Awal.
	tween.tween_interval(wait_duration)
