extends CharacterBody2D
class_name Enemy      

@export var speed = -50.0 

# Limite à gauche et à droite pour délimiter le déplacement de l'ennemi
@onready var leftLimit = $"../LeftLimit"
@onready var rightLimit = $"../RightLimit"
# Variable afin de pouvoir accéder au sprite pour le retourner
@onready var animated_sprite = $AnimatedSprite2D

# Gravity variables
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_sign = 1.0 # 1 pour normale, -1 pour inversée
var gravity_on : bool = false

# Gère le déplacement de l'ennemi constant
func _physics_process(delta: float) -> void:
		# --- COMPORTEMENT NORMAL (Patrouille) ---
		velocity.x = speed
		# Inversion du sens aux limites
		if global_position.x >= rightLimit.global_position.x:
			speed = -speed
			animated_sprite.flip_h = false
		elif global_position.x <= leftLimit.global_position.x:
			speed = -speed
			animated_sprite.flip_h = true
		# move_and_slide() déplace le CharacterBody2D en gérant les collisions avec le sol et les murs
		move_and_slide()

func _gravity_on() -> void:
	gravity_sign *= -1 # Inversement gravité
	animated_sprite.flip_v = true 
	# inverse pour godot pour que le ciel devienne le sol et en vice versa
	up_direction = Vector2.UP * gravity_sign
	
