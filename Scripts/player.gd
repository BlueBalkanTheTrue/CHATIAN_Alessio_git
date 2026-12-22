extends CharacterBody2D
class_name Player

# Les différents états possibles du joueur
enum State { IDLE, MARCHE, SAUT, TIR }

# Signal émis à chaque changement de gravité afin d'en changer
# le texte en haut de l'écran
signal gravite_change(inversee: bool)

# Gravity variables
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_sign = 1.0 # 1 pour normale, -1 pour inversée

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
# Nombre de saut maximum que peut effectuer le personnage 
const MAX_JUMP = 1
const MAX_CHANGE_GRAVITY = 1

# Variable pour compter le nombre de saut qu'effectue le personnage
var nb_jumps = 1
# Variable pour compter le nombre de changement de gravité
var nb_change_gravity = 0
# Variable pour gérer l'endroit où regarde le joueur
var facing := 1.0   # 1 = regarde à droite, -1 = à gauche

# Frame de l'animation "shoot" au moment de laquelle le projectile part
# (0 = première frame, 7 = dernière). À ajuster selon le sprite.
const SHOOT_FRAME = 6
# État actuel du joueur (TIR bloque un nouveau tir)
var state: State = State.IDLE
# Pour ne tirer le projectile qu'une seule fois par animation
var shot_fired := false

@onready var sprite = $AnimatedSprite2D
@onready var gravityshot = preload("res://Scenes/gravity_shot.tscn")
@onready var shootingPoint = $shootingPoint
# Shoot_offset se base sur l'endroit d'où est tiré le projectile 
# à la base dans l'éditeur
@onready var shoot_offset = shootingPoint.position.x - sprite.position.x
# Décalage vertical du point de tir par rapport au centre du sprite
# (sert à le retourner quand la gravité s'inverse)
@onready var shoot_offset_y = shootingPoint.position.y - sprite.position.y
@onready var son_tir: AudioStreamPlayer2D = $"../SonTir"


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
		
	# Détecter uniquement le moment où la touche est pressée
	if Input.is_action_just_pressed("ChangeGravity") and nb_change_gravity < MAX_CHANGE_GRAVITY:
		switch_gravity()
		nb_change_gravity +=1
			
	# Handle jump
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY * gravity_sign
		elif nb_jumps < MAX_JUMP:
			velocity.y = JUMP_VELOCITY * gravity_sign
			nb_jumps += 1
	
	# Gestion du tir de gravité
	# On ne peut tirer que si l'animation précédente est terminée
	if Input.is_action_just_pressed("GravityShot") and state != State.TIR:
		start_shoot()
		
	# Déplacement
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction:
		velocity.x = direction * SPEED
		sprite.flip_h = direction < 0
		# renvoie -1 si la valeur est négative
		# renvoie 1 si la valeur est positive
		facing = sign(direction)
		# On met à jour le tir au moment où on tourne
		update_shooting_point()
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	update_animation(direction)
	move_and_slide()
	
# Fonction appelée lors de la mort du joueur
func respawn() -> void:
	# Recharge la scène en entière à la mort
	# call_deferred règle un problème en console qui s'affiche à chaque respawn
	get_tree().reload_current_scene.call_deferred()


func _on_zone_vide_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.respawn()
		
func update_animation(direction):
	# Pendant le tir, on laisse l'animation "shoot" se jouer jusqu'au bout
	if state == State.TIR:
		return
	if not is_on_floor():
		state = State.SAUT
	elif direction != 0:
		state = State.MARCHE
	else:
		state = State.IDLE
	
	match state:
		State.SAUT:
			sprite.play("jump")
		State.MARCHE:
			sprite.play("walk")
		State.IDLE:
			sprite.play("idle")

func start_shoot() -> void:
	state = State.TIR
	shot_fired = false
	sprite.play("shoot")

#Le projectile part à la frame SHOOT_FRAME de l'animation
func _on_frame_changed() -> void:
	if state == State.TIR and not shot_fired and sprite.animation == "shoot" and sprite.frame >= SHOOT_FRAME:
		shot_fired = true
		fire_gravity_shot()

func fire_gravity_shot() -> void:
	# Lancement du son de tir
	son_tir.play()
	var gravityshot_instance = gravityshot.instantiate()
	# pour tirer là où on regarde
	gravityshot_instance.direction = facing
	# Va apparaître au marker2D placé près du joueur
	gravityshot_instance.global_position = shootingPoint.global_position
	owner.add_child(gravityshot_instance)

# Fin de l'animation : on peut de nouveau tirer
func _on_animation_finished() -> void:
	if sprite.animation == "shoot":
		state = State.IDLE
		

func switch_gravity():
		
		gravity_sign *= -1 # Inversement gravité
		
		sprite.flip_v = gravity_sign < 0 # Inversement sprite
		
		# inverse pour godot pour que le ciel devienne le sol et en vice versa
		up_direction = Vector2.UP * gravity_sign
		
		# Le point de tir suit le sprite retourné (plafond <-> sol)
		update_shooting_point()
		
		# On prévient l'hud
		gravite_change.emit(gravity_sign < 0)

# Place le point de tir selon le sens du regard (x) et de la gravité (y)
func update_shooting_point() -> void:
	shootingPoint.position.x = sprite.position.x + shoot_offset * facing
	shootingPoint.position.y = sprite.position.y + shoot_offset_y * gravity_sign
