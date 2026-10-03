extends CharacterBody2D

@onready var sprite = $Sprite2D

#La vitesse va définir qu'il va avancer de 80 pixel par déplacement.
var vitesse = 80.0
var direction = -1.0


func _process(delta: float) -> void:
	# Le vaisseau monte ou descend
	position.y += direction * vitesse * delta


func _on_zone_vide_ciel_body_entered(body: Node2D) -> void:
	if (body == self):
		# Le vaisseau redescend
		direction = 1.0
		sprite.flip_v = true


func _on_zone_vide_body_entered(body: Node2D) -> void:
	if (body == self):
		# Le vaisseau remonte
		direction = -1.0
		sprite.flip_v = false
