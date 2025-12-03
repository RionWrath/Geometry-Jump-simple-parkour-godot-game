# TrapPlatform3D.gd
extends StaticBody3D

@export_group("Durasi")
@export var break_delay: float = 0.5
@export var respawn_delay: float = 3.0

@export_group("Efek Kedip")
@export var blink_interval: float = 0.2
@export var blink_alpha: float = 0.4

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var detection_area: Area3D = $DetectionArea
@onready var break_timer: Timer = $BreakTimer
@onready var blink_timer: Timer = $BlinkTimer
@onready var respawn_timer: Timer = $RespawnTimer

var _is_blinking: bool = false
var _is_blink_visible: bool = true
var _active_material: StandardMaterial3D

func _ready() -> void:
	# Persiapkan timer
	break_timer.wait_time = break_delay
	break_timer.one_shot = true
	
	respawn_timer.wait_time = respawn_delay
	respawn_timer.one_shot = true
	
	blink_timer.wait_time = blink_interval
	blink_timer.one_shot = false

	# Hubungkan sinyal
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	break_timer.timeout.connect(_on_break_timer_timeout)
	blink_timer.timeout.connect(_on_blink_timer_timeout)
	respawn_timer.timeout.connect(_on_respawn_timer_timeout)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		# Buat salinan material baru setiap kali diinjak untuk reset
		# Ini memastikan tidak ada state 'nyangkut' dari interaksi sebelumnya
		var original_material = mesh.get_active_material(0)
		if original_material:
			_active_material = original_material.duplicate()
			_active_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mesh.material_override = _active_material
		
		break_timer.start()
		blink_timer.start()
		_is_blinking = true

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		break_timer.stop()
		blink_timer.stop()
		_is_blinking = false
		# Kembalikan platform ke kondisi solid
		if _active_material:
			_active_material.albedo_color.a = 1.0

func _on_blink_timer_timeout() -> void:
	if not _is_blinking or not _active_material: return
	
	if _is_blink_visible:
		_active_material.albedo_color.a = blink_alpha
	else:
		_active_material.albedo_color.a = 1.0
	_is_blink_visible = not _is_blink_visible

func _on_break_timer_timeout() -> void:
	_is_blinking = false
	blink_timer.stop()
	
	# Hilangkan collision dan visual
	collision_shape.disabled = true
	visible = false
	
	respawn_timer.start()

func _on_respawn_timer_timeout() -> void:
	visible = true
	collision_shape.disabled = false
	# Hapus material override agar kembali ke material semula yang solid
	mesh.material_override = null
