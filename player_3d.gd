extends CharacterBody3D

@export_group("Camera")
@export_range(0.0, 1.0) var mouse_sensitivity := 0.25

@export_group("Movement")
@export var move_speed := 8.0
@export var acceleration := 20.0
@export var rotation_speed := 12.0
@export var jump_impulse := 10.0
@export var max_jumps_in_air := 1

@export_group("Sound Effects")
@export var footstep_sounds: Array[AudioStream]
@export var footstep_interval: float = 0.4
@export var jump_sound: AudioStream
@export var land_sound: AudioStream
@export var voice_sounds: Array[AudioStream]
@export var voice_interval_min: float = 8.0
@export var voice_interval_max: float = 15.0

var _jumps_made := 0
var _camera_input_direction := Vector2.ZERO
var _last_movement_direction := Vector3.BACK
var _gravity := 30.0

var _was_on_floor := true
var _footstep_time := 0.0

@onready var _footstep_player: AudioStreamPlayer3D = $FootstepPlayer
@onready var _jump_land_player: AudioStreamPlayer3D = $JumpLandPlayer
@onready var _voice_player: AudioStreamPlayer3D = $VoicePlayer
@onready var _voice_timer: Timer = $VoiceTimer

@onready var _camera_pivot: Node3D = %CameraPivot
@onready var _camera: Camera3D = %Camera3D
@onready var _skin: SophiaSkin = %SophiaSkin


func _ready() -> void:
	# Kunci kursor mouse di tengah layar saat game dimulai.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Setup timer untuk suara acak
	_voice_timer.timeout.connect(_on_voice_timer_timeout)
	_start_voice_timer()


func _input(event: InputEvent) -> void:
	# DIHAPUS: Logika klik kiri tidak lagi relevan karena kursor sudah dikunci dari _ready()
	# if event.is_action_pressed("left_click"):
	# 	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Ganti "cursor_free" dengan "ui_cancel" (Esc) agar lebih standar
	if event.is_action_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	var is_camera_motion := (
		event is InputEventMouseMotion and
		Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	)
	if is_camera_motion:
		_camera_input_direction = event.screen_relative * mouse_sensitivity


func _physics_process(delta: float) -> void:
	# Camera rotation
	_camera_pivot.rotation.x += _camera_input_direction.y * delta
	_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, -PI / 6.0, PI / 3.0)
	_camera_pivot.rotation.y -= _camera_input_direction.x * delta
	_camera_input_direction = Vector2.ZERO

	# Movement calculation
	var raw_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var forward := _camera.global_basis.z
	var right := _camera.global_basis.x
	var move_direction := forward * raw_input.y + right * raw_input.x
	move_direction.y = 0.0
	move_direction = move_direction.normalized()

	# Apply gravity
	if not is_on_floor():
		velocity.y -= _gravity * delta
	
	var y_velocity = velocity.y
	velocity.y = 0
	velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)
	velocity.y = y_velocity

	# -- LOGIKA SUARA & LOMPAT --
	if is_on_floor() and not _was_on_floor:
		play_sound(_jump_land_player, land_sound)

	if is_on_floor():
		_jumps_made = 0
	
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = jump_impulse
			_skin.jump()
			play_sound(_jump_land_player, jump_sound)
		elif _jumps_made < max_jumps_in_air:
			velocity.y = jump_impulse
			_jumps_made += 1
			_skin.jump()
			play_sound(_jump_land_player, jump_sound)
	
	move_and_slide()
	
	# -- LOGIKA SUARA BERJALAN & ANIMASI --
	var ground_speed = Vector2(velocity.x, velocity.z).length()
	
	print("Kecepatan di darat: ", ground_speed)
	
	if is_on_floor():
		if ground_speed > 0.2:
			_skin.move()
			handle_footsteps(delta)
		else:
			_skin.idle()
			_footstep_player.stop()
	elif not is_on_floor() and velocity.y < 0:
		_skin.fall()
	
	_was_on_floor = is_on_floor()

	# Rotation logic
	if move_direction.length() > 0.2:
		_last_movement_direction = move_direction

	var target_angle := Vector3.BACK.signed_angle_to(_last_movement_direction, Vector3.UP)
	_skin.rotation.y = lerp_angle(_skin.rotation.y, target_angle, rotation_speed * delta)


func respawn():
	print("Pemain terjatuh, respawn di checkpoint terakhir...")
	var respawn_position = GameManager.current_checkpoint_position
	global_position = respawn_position
	velocity = Vector3.ZERO


# -- FUNGSI-FUNGSI BARU UNTUK SUARA --
func play_sound(player: AudioStreamPlayer3D, sound: AudioStream):
	if sound and not player.is_playing():
		player.stream = sound
		player.play()

func handle_footsteps(delta: float):
	if footstep_sounds.is_empty(): return
	
	_footstep_time += delta
	if _footstep_time >= footstep_interval:
		_footstep_time = 0.0
		if not _footstep_player.is_playing():
			_footstep_player.stream = footstep_sounds.pick_random()
			_footstep_player.play()

func _start_voice_timer():
	if voice_sounds.is_empty(): return
	_voice_timer.start(randf_range(voice_interval_min, voice_interval_max))

func _on_voice_timer_timeout():
	play_sound(_voice_player, voice_sounds.pick_random())
	_start_voice_timer()
