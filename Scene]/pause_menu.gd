# pause_menu.gd
extends CanvasLayer

var main_menu_scene_path = "res://main_menu.tscn"

@onready var resume_button: Button = $MainMargin/MenuButtons/ResumeButton
@onready var quit_button: Button = $MainMargin/MenuButtons/QuitButton

func _ready() -> void:
	resume_button.pressed.connect(resume_game)
	quit_button.pressed.connect(quit)

func _unhandled_input(event: InputEvent) -> void:
	# Cek jika tombol 'ui_cancel' (biasanya Esc) ditekan
	if event.is_action_pressed("ui_cancel"):
		# Toggle (nyalakan/matikan) pause
		if get_tree().paused:
			resume_game()
		else:
			pause_game()

func pause_game() -> void:
	get_tree().paused = true
	self.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func resume_game() -> void:
	get_tree().paused = false
	self.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func quit() -> void:
	get_tree().quit()
