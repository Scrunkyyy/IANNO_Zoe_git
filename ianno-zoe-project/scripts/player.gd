class_name PlayerController
extends CharacterBody2D

# SIGNAL
signal jumped

# ENUM : ETATS DU JOUEUR
enum PlayerState {
	IDLE,
	RUNNING,
	JUMPING,
	FALLING
}

# PARAMETRES MODIFIABLES DANS L'INSPECTEUR
@export var speed: float = 300.0
@export var jump_velocity: float = -475.0

# RECUPERATION DU SPRITE ANIME
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# VARIABLES
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var current_state: PlayerState = PlayerState.IDLE


func _physics_process(delta: float) -> void:

	# 1. GRAVITE
	if not is_on_floor():
		velocity.y += gravity * delta

	# 2. DEPLACEMENT GAUCHE / DROITE
	var direction = Input.get_axis("move_left", "move_right")

	velocity.x = direction * speed

	# 3. ORIENTATION DU PERSONNAGE
	if direction != 0:
		animated_sprite.flip_h = direction < 0

	# 4. SAUT
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		jumped.emit()

	# 5. DEPLACEMENT PHYSIQUE
	move_and_slide()

	# 6. MISE A JOUR DE L'ETAT
	update_state()

	# 7. MISE A JOUR DE L'ANIMATION
	update_animation()


# FONCTION MEMBRE : GESTION DES ETATS
func update_state() -> void:

	if not is_on_floor():

		if velocity.y < 0:
			current_state = PlayerState.JUMPING
		else:
			current_state = PlayerState.FALLING

	elif velocity.x != 0:
		current_state = PlayerState.RUNNING

	else:
		current_state = PlayerState.IDLE


# FONCTION MEMBRE : GESTION DES ANIMATIONS
func update_animation() -> void:

	match current_state:

		PlayerState.IDLE:
			animated_sprite.play("idle")

		PlayerState.RUNNING:
			animated_sprite.play("run")

		PlayerState.JUMPING:
			animated_sprite.play("jump")

		PlayerState.FALLING:
			animated_sprite.play("jump")
