extends Area2D

signal collected
@export var float_amplitude: float = 6.0
@export var float_speed: float = 2.0

var start_y: float
var elapsed_time: float = 0.0

func _ready() -> void:
	start_y = position.y
	add_to_group("coins")
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	elapsed_time += delta
	position.y = start_y + sin(elapsed_time * float_speed) * float_amplitude

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		collected.emit()
		queue_free()
