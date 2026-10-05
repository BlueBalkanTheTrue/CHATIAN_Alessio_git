extends CharacterBody2D
class_name Enemy

@export var speed := 50.0          # maintenant toujours positif
var direction := -1.0              # -1 = gauche, 1 = droite

@onready var animated_sprite = $AnimatedSprite2D
@onready var floor_check: RayCast2D = $FloorCheck

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_sign := 1.0

func _ready() -> void:
	# Place le rayon du bon côté dès le départ
	floor_check.position.x = abs(floor_check.position.x) * direction

func _physics_process(delta: float) -> void:
	velocity.y += gravity * gravity_sign * delta
	velocity.x = direction * speed

	# Demi-tour : seulement si l'ennemi est posé sur une surface
	#Is_colliding est une méthode du RayCast2D
	if is_on_floor() and (is_on_wall() or not floor_check.is_colliding()):
		turn_around()

	move_and_slide()

func turn_around() -> void:
	direction *= -1
	animated_sprite.flip_h = direction > 0   
	# Le rayon passe de l'autre côté de l'ennemi
	floor_check.position.x = abs(floor_check.position.x) * direction

#Techniquement la même méthode que pour le joueur presque
func _gravity_on() -> void:
	gravity_sign *= -1
	animated_sprite.flip_v = gravity_sign < 0
	#Pour le décalage du sprite
	animated_sprite.position.y *= -1
	up_direction = Vector2.UP * gravity_sign
	# Le rayon doit pointer vers le "nouveau sol"
	floor_check.target_position.y = abs(floor_check.target_position.y) * gravity_sign
	
