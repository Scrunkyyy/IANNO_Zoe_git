extends CanvasLayer

var is_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$PausePanel.hide()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		if is_paused:
			resume_game()
		else:
			pause_game()
		get_viewport().set_input_as_handled()


func pause_game() -> void:
	is_paused = true
	$PausePanel.show()
	$PausePanel/PauseButtons.show()
	get_tree().paused = true


func resume_game() -> void:
	is_paused = false
	get_tree().paused = false
	$PausePanel.hide()

func _on_resume_button_pressed() -> void:
	is_paused = false
	get_tree().paused = false
	$PausePanel.hide()

func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")
