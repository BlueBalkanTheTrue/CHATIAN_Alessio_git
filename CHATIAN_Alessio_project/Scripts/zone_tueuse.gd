extends Area2D

#Fonction pour tuer le joueur au contact de l'ennemi
func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.respawn()
