extends Area2D

# Portail de changement d'etage : toujours garde par un boss (voir GameState.start_guardian_fight).

const COLOR := Color(1, 0.85, 0.45)

@onready var visual: Sprite2D = $Visual

var time := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	visual.modulate = COLOR
	add_child(DreamTheme.make_light(COLOR, 120.0, 1.2))

func _process(delta: float) -> void:
	time += delta
	visual.scale = Vector2.ONE * 2.0 * (1.0 + sin(time * 3.0) * 0.08)
	visual.rotation = time * 1.5

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or body.frozen:
		return
	body.frozen = true
	Sound.play("portal")
	GameState.start_guardian_fight()
	# Fuite du combat (debug) : retour au debut de l'etage plutot que sur le portail.
	GameState.return_position = Vector2.ZERO
	SceneTransition.change_scene("res://scenes/combat/CombatArena.tscn", SceneTransition.style_for_family(GameState.current_floor()["family"]))
