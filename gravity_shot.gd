extends Area2D

var speed = 2
var direction = 1 #1 = droite, -1 = gauche

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x += speed * direction
	


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	#à la sortie de l'écran du joueur, on supprime le projectile
	queue_free()





func _on_body_entered(body: Node2D) -> void:
	if body.has_method("_gravity_on"):
		body._gravity_on()
		#détruire à l'impact
		queue_free()
