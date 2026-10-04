extends Area2D

var speed = 2


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x += speed
	


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	#à la sortie de l'écran du joueur, on supprime le projectile
	queue_free()
