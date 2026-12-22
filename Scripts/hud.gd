extends CanvasLayer

@onready var joueur: Player = $"../Player"
@onready var label: Label = $Label

func _ready() -> void:
	# Connexion du signal du joueur à notre fonction
	joueur.gravite_change.connect(_on_gravite_changee)

func _on_gravite_changee(inversee: bool) -> void:
	if inversee:
		label.text = "Gravité : inversée"
	else:
		label.text = "Gravité : normale"
