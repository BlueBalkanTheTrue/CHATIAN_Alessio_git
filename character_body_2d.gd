extends CharacterBody2D

# Gravity variables
var gravitySwitchPressed = false
var shift_was_pressed = false
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_sign = 1.0 # 1 pour normale, -1 pour inversée

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
#Nombre de saut maximum que peut effectuer le personnage 
const MAX_JUMP = 1
const MAX_CHANGE_GRAVITY = 1

#Variable pour compter le nombre de saut qu'effectue le personnage
var nb_jumps = 1
#Variable pour compter le nombre de changement de gravité
var nb_change_gravity = 0

# Variable pour retourner au début du niveau à la chute.
var last_safe_position:= Vector2(0.0 , 0.0)

@onready var sprite = $SpritePerso

func _physics_process(delta: float) -> void:
	# Gravité
	velocity.y += gravity * gravity_sign * delta
	
	if is_on_floor():
		nb_jumps = 1
		nb_change_gravity = 0
		
	# Détecter uniquement le moment où Shift est pressé
	var shift_pressed = Input.is_key_pressed(KEY_SHIFT)

	if shift_pressed and not shift_was_pressed and not gravitySwitchPressed and nb_change_gravity < MAX_CHANGE_GRAVITY:
		switch_gravity()
		nb_change_gravity +=1
		

	shift_was_pressed = shift_pressed
			
	# Handle jump
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY * gravity_sign
		elif nb_jumps < MAX_JUMP:
			velocity.y = JUMP_VELOCITY * gravity_sign
			nb_jumps += 1

	# Déplacement
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction:
		velocity.x = direction * SPEED
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
				
	move_and_slide()
	
# Fonction appelée lors de la chute dans le vide
func respawn_on_last_platform() -> void:
	global_position = last_safe_position
	velocity = Vector2.ZERO # Annule l'élan de la chute


func _on_zone_vide_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.respawn_on_last_platform()
		#Remettre la gravité à la normale à la mort
		#+ retourner le sprite
		gravity_sign = 1
		sprite.flip_v = gravity_sign < 0
		up_direction = Vector2.UP * gravity_sign
		
func switch_gravity():
		
		gravitySwitchPressed = true # Verrouiller le changement de gravité
		
		gravity_sign *= -1 # Inversement gravité
		
		sprite.flip_v = gravity_sign < 0 # Inversement sprite
		
		# inverse pour godot pour que le ciel devienne le sol et en vice versa
		up_direction = Vector2.UP * gravity_sign
		gravitySwitchPressed = false # Ne plus lock le changement de gravité
		
