extends CharacterBody2D
class_name moving_plateform

@onready var sprite = $Sprite2D

#La vitesse va définir qu'il va avancer de 80 pixel par déplacement.
@export var vitesse = 80.0
@export var direction = -1.0


func _process(delta: float) -> void:
	# La plateform monte ou descend
	position.y += direction * vitesse * delta


func _on_zone_vide_ciel_body_entered(body: Node2D) -> void:
	if (body == self):
		# La plateform redescend
		direction = 1.0
		


func _on_zone_vide_body_entered(body: Node2D) -> void:
	if (body == self):
		# La plateform remonte
		direction = -1.0
		
