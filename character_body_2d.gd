extends CharacterBody2D

# Gravity variables
var gravitySwitchPressed = false
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_sign = 1.0 # 1 pour normale, -1 pour inversée

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
#Nombre de saut maximum que peut effectuer le personnage 
const MAX_JUMP = 3

#Variable pour compter le nombre de saut qu'effectue le personnage
var nb_jumps = 1
# Variable pour retourner au début du niveau à la chute.
var last_safe_position:= Vector2(0.0 , 100.0)

@onready var sprite = $SpritePerso

func _physics_process(delta: float) -> void:
	# gravity_sign design la gravity maintenent donc plus de get_gravity
	# Add the gravity.
	velocity.y += gravity * gravity_sign * delta
	
	if is_on_floor():
		# Réinitialiser la possibilité du x saut quand on touche le sol
		nb_jumps = 1
		gravitySwitchPressed = false
		
	# Lock le changement de gravité quand le joueur n'est pas sur le sol
	if Input.is_key_pressed(KEY_SHIFT):
		if not gravitySwitchPressed:
			switch_gravity()
			
			
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY * gravity_sign
		elif (nb_jumps <MAX_JUMP):
			# x saut en l'air
			velocity.y = JUMP_VELOCITY * gravity_sign
			nb_jumps +=1
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		# Inverse le sprite selon si on va à gauche (-1) ou à droite (1)
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
				
	move_and_slide()
	
# Fonction appelée lors de la chute dans le vide
func respawn_on_last_platform() -> void:
	global_position = last_safe_position
	velocity = Vector2.ZERO # Annule l'élan de la chute
	#Empêcher de resauter lors du respawn
	nb_jumps = MAX_JUMP


func _on_zone_vide_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.respawn_on_last_platform()
		
func switch_gravity():
		
		gravitySwitchPressed = true # Verrouiller le changement de gravité
		
		gravity_sign *= -1 # Inversement gravité
		
		sprite.flip_v = gravity_sign < 0 # Inversement sprite
		
		# inverse pour godot que le ciel deviens le sol et en vice versa
		up_direction = Vector2.UP * gravity_sign 
		await get_tree().create_timer(5).timeout
		gravitySwitchPressed = false # Ne plus lock le changement de gravité
