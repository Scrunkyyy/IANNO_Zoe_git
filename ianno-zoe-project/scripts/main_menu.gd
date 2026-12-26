extends Control

func _ready() -> void:
	$AnimationPlayer.play("Intro")
	$MusicMenu.volume_db=-40
	$MusicMenu.play()
	music_tween=create_tween()
	music_tween.tween_property(
		$MusicMenu,
		"volume_db",
		-10,
		3
	)
var music_tween : Tween


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/main.tscn")
	var tween = create_tween()
	tween.tween_property(
		$MenuMusic,
		"volume_db",
		-40.0,
		1.5
	)
	await tween.finished
	$MenuMusic.stop()
	get_tree().change_scene_to_file("res://scene/main.tscn")

func _on_options_button_pressed() -> void:
	$OptionsPanel.visible = true
	$MenuContainer.visible = false
	$DiscordButton.visible = false
	$OptionsPanel/VolumeContainer.visible = true
	$OptionsPanel/ControlsContainer.visible = false
	$AnimationPlayer.play("OptionsOpen")

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_discord_button_pressed() -> void:
	OS.shell_open("https://discord.com")

func _on_h_slider_value_changed(value: float) -> void:
	var master_bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_linear(master_bus, value/100)

func _on_retour_button_pressed() -> void:
	$OptionsPanel.visible = false
	$MenuContainer.visible = true
	$DiscordButton.visible = true

func _on_volume_button_pressed() -> void:
	$OptionsPanel/VolumeContainer.visible = true
	$OptionsPanel/ControlsContainer.visible = false

func _on_controls_button_pressed() -> void:
	$OptionsPanel/VolumeContainer.visible = false
	$OptionsPanel/ControlsContainer.visible = true

var waiting_action: String = ""

func start_rebinding(action: String) -> void:
	waiting_action = action
	update_key_buttons()
	
func update_key_buttons() -> void:
	if waiting_action == "":
		return

	var button = null

	match waiting_action:
		"move_left":
			button = $OptionsPanel/ControlsContainer/LeftKeyButton
		"move_right":
			button = $OptionsPanel/ControlsContainer/RightKeyButton
		"jump":
			button = $OptionsPanel/ControlsContainer/JumpKeyButton
	if button:
		button.text = "Appuyez sur une touche..."

func _input(event: InputEvent) -> void:
	if waiting_action == "":
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := InputEventKey.new()

		var keycode = event.physical_keycode
		if keycode == 0:
			keycode = event.keycode

		if keycode == 0:
			return

		key_event.physical_keycode = keycode

		InputMap.action_erase_events(waiting_action)
		InputMap.action_add_event(waiting_action, key_event)

		save_keybinds()

		var key_name = OS.get_keycode_string(keycode)

		match waiting_action:
			"move_left":
				$OptionsPanel/ControlsContainer/LeftKeyButton.text = "Gauche                                                                           " + key_name
			"move_right":
				$OptionsPanel/ControlsContainer/RightKeyButton.text = "Droite                                                                            " + key_name
			"jump":
				$OptionsPanel/ControlsContainer/JumpKeyButton.text = "Saut                                                                           " + key_name

		waiting_action = ""
		get_viewport().set_input_as_handled()

func save_keybinds()->void:
	var config=ConfigFile.new()
	
	for action in ["move_left","move_right","jump"]:
		var events=InputMap.action_get_events(action)
		for event in events:
			if event is InputEventKey:
				config.set_value("keybinds",action,event.physical_keycode)
				
	config.save("user://keybinds.cfg")


func _on_gauche_pressed() -> void:
	start_rebinding("move_left")


func _on_droite_pressed() -> void:
	start_rebinding("move_right")


func _on_saut_pressed() -> void:
	start_rebinding("jump")
