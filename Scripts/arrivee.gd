extends Area2D

@onready var message: Label = $"../HUD/Victoire"

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		# Affiche le message de victoire
		message.visible = true
		# Petite pause avant de retourner au menu
		await get_tree().create_timer(2).timeout
		get_tree().change_scene_to_file("res://Scenes/MenuPrincipal.tscn")
