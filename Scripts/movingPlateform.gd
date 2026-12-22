extends AnimatableBody2D
class_name moving_plateform

# Vitesse de la plateforme en pixels par seconde
@export var vitesse := 80.0
# Sens de départ : -1 = monte, 1 = descend
@export var direction := -1.0
# Distance maximale au-dessus et en dessous de la position de départ
@export var amplitude := 120.0

# Hauteur de départ, mémorisée au lancement
@onready var depart_y := position.y

func _physics_process(delta: float) -> void:
	# La plateforme monte ou descend
	position.y += direction * vitesse * delta
	
	# Trop haut -> on redescend
	if position.y <= depart_y - amplitude:
		direction = 1.0
	# Trop bas -> on remonte
	elif position.y >= depart_y + amplitude:
		direction = -1.0
