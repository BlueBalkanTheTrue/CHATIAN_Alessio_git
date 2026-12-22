extends Control
@onready var scene_jeu = preload("res://Scenes/scène_de_jeu.tscn")

func _on_start_btn_button_down() -> void:
	# Désactive tous les boutons du menu pour éviter un double clic
	for bouton in $VBoxContainer.get_children():
		bouton.disabled = true
	
	#Pour ajouter un délai d'une seconde après avoir appuyé 
	#(pour permettre des animations/sons)
	await get_tree().create_timer(1).timeout  

	#Permet de charger une scène déjà preload 
	#(grâce à la variable onready au dessus)
	get_tree().change_scene_to_packed(scene_jeu)


func _on_quit_btn_button_down() -> void:
	get_tree().quit() #get_tree() retourne à la racine puis on quittes
