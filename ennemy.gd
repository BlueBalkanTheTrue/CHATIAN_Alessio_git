extends Area2D
class_name enemy

@export var speed = -0.8

#limite à gauche et à droite pour délimiter le déplacement de l'ennemi
@onready var leftLimit = $"../LeftLimit"
@onready var rightLimit = $"../RightLimit"
#Variable afin de pouvoir accéder au sprite pour le retourner horizontalement
@onready var animated_sprite = $AnimatedSprite2D

#Au contact avec l'ennemi, le joueur réapparait au début
func _on_body_entered(body: Node2D) -> void:
	if body is Player :
		body.respawn()

#Gère le déplacement de l'ennemi constant
func _physics_process(delta: float) -> void:
	global_position.x += speed
	
	if global_position.x >= rightLimit.global_position.x :
		speed = - speed
		animated_sprite.flip_h = false
	elif global_position.x <= leftLimit.global_position.x :
		speed = - speed
		animated_sprite.flip_h = true
		 
