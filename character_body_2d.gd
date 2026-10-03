extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
#Nombre de saut maximum que peut effectuer le personnage 
const MAX_JUMP = 3

#Variable pour compter le nombre de saut qu'effectue le personnage
var nb_jumps = 1
# Variable pour mémoriser la dernière plateforme solide touchée
var last_safe_position: Vector2

@onready var sprite = $SpritePerso


func _physics_process(delta: float) -> void:
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		# Réinitialiser la possibilité du x saut quand on touche le sol
		nb_jumps = 1

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			#On sauvegarde la dernière position au sol pour retéléporter
			#Si on tombe
			last_safe_position = global_position
		elif (nb_jumps <MAX_JUMP):
			# x saut en l'air
			velocity.y = JUMP_VELOCITY
			nb_jumps +=1
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		# Inverse le sprite selon si on va à gauche (<0) ou à droite (>0)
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
