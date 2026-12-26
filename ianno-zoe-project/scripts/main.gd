extends Node2D
var score: int = 0
@onready var coin_label: Label = $CanvasLayer/CoinLabel
var is_paused=false
var temps_ecoule: float = 0.0
var niveau_termine: bool = false
@onready var timer_label: Label = $CanvasLayer/TimerLabel
@export var nombre_total_pieces: int = 30

func _process(delta: float) -> void:
	if not niveau_termine:
		temps_ecoule += delta
		
	var minutes = int(temps_ecoule) / 60
	var secondes = int(temps_ecoule) % 60
	timer_label.text = "Temps : %02d:%02d" % [minutes, secondes]

func _ready() -> void:
	$GameMusic.volume_db=-40
	$GameMusic.play()
	$VictoryScreen/ColorRect/ScoresPanel.hide()
	
	var tween=create_tween()
	tween.tween_property(
		$GameMusic,
		"volume_db",
		-10,
		3
	)

	var coins = get_tree().get_nodes_in_group("coins")

	for coin in coins:
		coin.collected.connect(_on_coin_collected)
	update_score()

func _on_coin_collected() -> void:
	if niveau_termine:
		return

	score += 1
	update_score()

	if score >= nombre_total_pieces:
		victoire()

	
func victoire() -> void:
	niveau_termine = true
	var minutes = int(temps_ecoule) / 60
	var secondes = int(temps_ecoule) % 60
	$VictoryScreen/ColorRect/TimeLabel.text = "Temps : %02d:%02d" % [minutes, secondes]
	sauvegarder_temps()
	$VictoryScreen.show()
	$VictoryScreen/ColorRect/TimeLabel.show()
	$VictoryScreen/ColorRect/ScoresPanel.hide()
	$VictoryScreen/ColorRect/VictoryButtons.show()
	$VictoryScreen.show()
	get_tree().paused = true

func update_score() -> void:

	coin_label.text = "Pièces : " + str(score)

func _on_options_button_pressed() -> void:
	$PauseMenu/PausePanel/PauseButtons.hide()
	$PauseMenu/PausePanel/OptionsPanel.show()
	$PauseMenu/PausePanel/RetourButton.show()
	$PauseMenu/PausePanel/VolumeContainer.show()
	
func _on_volume_button_pressed() -> void:
	$PauseMenu/PausePanel/VolumeContainer.show()
	$PauseMenu/PausePanel/ControlsContainer.hide()

func _on_controls_button_pressed() -> void:
	$PauseMenu/PausePanel/ControlsContainer.show()
	$PauseMenu/PausePanel/VolumeContainer.hide()

func _on_retour_button_pressed() -> void:
	$PauseMenu/PausePanel/VolumeContainer.hide()
	$PauseMenu/PausePanel/ControlsContainer.hide()
	$PauseMenu/PausePanel/OptionsPanel.hide()
	$PauseMenu/PausePanel/RetourButton.hide()
	$PauseMenu/PausePanel/PauseButtons.show()


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_replay_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_scores_button_pressed() -> void:
	afficher_scores()
	$VictoryScreen/ColorRect/ScoresPanel.show()
	$VictoryScreen/ColorRect/VictoryButtons.hide()


func _on_main_menu_button_2_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/main_menu.tscn")


func _on_quit_button_2_pressed() -> void:
	get_tree().quit()

func _on_back_button_pressed() -> void:
	$VictoryScreen/ColorRect/ScoresPanel.hide()
	$VictoryScreen/ColorRect/VictoryButtons.show()
	
func sauvegarder_temps() -> void:
	var config = ConfigFile.new()
	var temps = []

	config.load("user://scores.cfg")

	temps = config.get_value("scores", "temps", [])

	temps.append(temps_ecoule)
	temps.sort()

	if temps.size() > 5:
		temps.resize(5)

	config.set_value("scores", "temps", temps)
	config.save("user://scores.cfg")


func afficher_scores() -> void:
	var config = ConfigFile.new()
	config.load("user://scores.cfg")

	var temps = config.get_value("scores", "temps", [])

	var liste = $VictoryScreen/ColorRect/ScoresPanel/ScoresList

	for enfant in liste.get_children():
		enfant.queue_free()

	for i in range(temps.size()):
		var minutes = int(temps[i]) / 60
		var secondes = int(temps[i]) % 60

		var label = Label.new()
		label.text = "%d. %02d:%02d" % [i + 1, minutes, secondes]
		label.add_theme_font_override("font", preload("res://Fonts/Pixel Game.otf"))
		label.add_theme_font_size_override("font_size", 50)
		liste.add_child(label)
