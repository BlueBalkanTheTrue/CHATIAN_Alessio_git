extends CharacterBody2D
class_name Player

# Gravity variables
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
var last_safe_position:= Vector2(22.0 , 622.0)
#Variable pour gérer l'endroit où regarde le joueur
var facing := 1.0   # 1 = regarde à droite, -1 = à gauche

# Frame de l'animation "shoot" au moment de laquelle le projectile part
# (0 = première frame, 7 = dernière). À ajuster selon le sprite.
const SHOOT_FRAME = 6
# Vrai pendant toute la durée de l'animation "shoot" : bloque un nouveau tir
var is_shooting := false
# Pour ne tirer le projectile qu'une seule fois par animation
var shot_fired := false



@onready var sprite = $AnimatedSprite2D
@onready var gravityshot = preload("res://gravity_shot.tscn")
@onready var shootingPoint = $shootingPoint
#Shoot_offset se base sur l'endroit d'où est tiré le projectile 
#à la base dans l'éditeur
@onready var shoot_offset = shootingPoint.position.x - sprite.position.x
#Décalage vertical du point de tir par rapport au centre du sprite
#(sert à le retourner quand la gravité s'inverse)
@onready var shoot_offset_y = shootingPoint.position.y - sprite.position.y

func _ready() -> void:
	# Fin de l'animation "shoot" -> on libère le tir
	sprite.animation_finished.connect(_on_animation_finished)
	# Changement de frame -> on tire le projectile à la bonne frame
	sprite.frame_changed.connect(_on_frame_changed)

func _physics_process(delta: float) -> void:
	# Gravité
	velocity.y += gravity * gravity_sign * delta
	
	if is_on_floor():
		nb_jumps = 1
		nb_change_gravity = 0
		
	# Détecter uniquement le moment où Shift est pressé
	var shift_pressed = Input.is_key_pressed(KEY_SHIFT)

	if shift_pressed and nb_change_gravity < MAX_CHANGE_GRAVITY:
		switch_gravity()
		nb_change_gravity +=1
			
	# Handle jump
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY * gravity_sign
		elif nb_jumps < MAX_JUMP:
			velocity.y = JUMP_VELOCITY * gravity_sign
			nb_jumps += 1
	
	#Gestion du tir de gravité
	#On ne peut tirer que si l'animation précédente est terminée
	if Input.is_action_just_pressed("GravityShot") and not is_shooting:
		start_shoot()
		
	# Déplacement
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction:
		velocity.x = direction * SPEED
		sprite.flip_h = direction < 0
		#renvoie -1 si la valeur est négative
		#renvoie 1 si la valeur est positive
		facing = sign(direction)
		#On met à jour le tir au moment où on tourne
		update_shooting_point()
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	update_animation(direction)
	move_and_slide()
	
# Fonction appelée lors de la chute dans le vide
func respawn() -> void:
	global_position = last_safe_position
	velocity = Vector2.ZERO # Annule l'élan de la chute
	is_shooting = false
	#Remettre la gravité à la normale à la mort et retourner le sprite
	gravity_sign = 1
	sprite.flip_v = gravity_sign < 0
	up_direction = Vector2.UP * gravity_sign
	update_shooting_point()


func _on_zone_vide_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.respawn()
		
func update_animation(direction):
	#Pendant le tir, on laisse l'animation "shoot" se jouer jusqu'au bout
	if is_shooting:
		return
	if not is_on_floor():
		sprite.play("jump")
	elif direction != 0:
		sprite.play("walk")
	else:
		sprite.play("idle")

func start_shoot() -> void:
	is_shooting = true
	shot_fired = false
	sprite.play("shoot")

#Le projectile part à la frame SHOOT_FRAME de l'animation
func _on_frame_changed() -> void:
	if is_shooting and not shot_fired and sprite.animation == "shoot" and sprite.frame >= SHOOT_FRAME:
		shot_fired = true
		fire_gravity_shot()

func fire_gravity_shot() -> void:
	var gravityshot_instance = gravityshot.instantiate()
	#pour tirer là où on regarde
	gravityshot_instance.direction = facing
	#Va apparaître au marker2D placé près du joueur
	gravityshot_instance.global_position = shootingPoint.global_position
	owner.add_child(gravityshot_instance)

#Fin de l'animation : on peut de nouveau tirer
func _on_animation_finished() -> void:
	if sprite.animation == "shoot":
		is_shooting = false

func switch_gravity():
		
		gravity_sign *= -1 # Inversement gravité
		
		sprite.flip_v = gravity_sign < 0 # Inversement sprite
		
		# inverse pour godot pour que le ciel devienne le sol et en vice versa
		up_direction = Vector2.UP * gravity_sign
		
		#Le point de tir suit le sprite retourné (plafond <-> sol)
		update_shooting_point()

#Place le point de tir selon le sens du regard (x) et de la gravité (y)
func update_shooting_point() -> void:
	shootingPoint.position.x = sprite.position.x + shoot_offset * facing
	shootingPoint.position.y = sprite.position.y + shoot_offset_y * gravity_sign
