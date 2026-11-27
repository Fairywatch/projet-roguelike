extends BaseMob

# Le Choeur des Baillements (boss du lundi) : trois tetes qui aspirent le joueur chacune a son
# tour ; la tete active s'illumine pendant le telegraphe, et sa bouche mord pendant l'aspiration.
# Une aspiration sur deux, les tetes actives relachent ensuite un baillement : une onde qui
# s'elargit, avec deux trous ou passer.
# Variante : deux tetes aspirent en meme temps. Cauchemar : aspiration plus forte.

# Position des bouches par rapport au centre (le sprite fait 3 tetes cote a cote, affiche x2).
const MOUTHS := [Vector2(-28, 12), Vector2(0, 0), Vector2(28, 12)]
const PULL_RANGE := 300.0
const PULL_SPEED := 130.0
const BITE_RANGE := 30.0

var active: Array = []
var cycle := 0
const YAWN_COLOR := Color(1, 0.85, 0.55)

func _texture_path() -> String:
	return "res://assets/sprites/mobs/lundi/choeur_baillements.png"

func _on_ready() -> void:
	display_name = "Le Chœur des Bâillements"
	is_boss = true
	hp = 18
	chase_speed = 0.0
	attack_range = 2000.0
	telegraph_duration = 0.7
	attack_duration = 1.4
	cooldown_duration = 0.9

func _on_telegraph_begin() -> void:
	var heads := [0, 1, 2]
	heads.shuffle()
	active = heads.slice(0, 2 if alt else 1)

# Apres l'aspiration, une fois sur deux : le baillement part de chaque bouche active.
func _on_attack_end() -> void:
	cycle += 1
	if cycle % 2 != 0 or player == null:
		return
	for head in active:
		var mouth: Vector2 = global_position + MOUTHS[head]
		var gap := (player.global_position - mouth).angle() + PI * 0.5
		Hazards.ring(mouth, 115.0, [[gap, 0.6], [gap + PI, 0.6]], YAWN_COLOR)

func _physics_process(delta: float) -> void:
	super(delta)
	var p := Hazards.player()
	if state != State.ATTACK or p == null:
		return
	for head in active:
		var to_mouth: Vector2 = global_position + MOUTHS[head] - p.global_position
		if to_mouth.length() < PULL_RANGE:
			p.add_external_velocity(to_mouth.normalized() * PULL_SPEED * (1.35 if nightmare else 1.0))
		if to_mouth.length() < BITE_RANGE:
			p.take_damage()

func _draw() -> void:
	super()
	if state == State.TELEGRAPH or state == State.ATTACK:
		for head in active:
			draw_circle(MOUTHS[head], 22.0, Color(1, 0.85, 0.3, 0.25 if state == State.TELEGRAPH else 0.45))
	var p := Hazards.player()
	if state == State.ATTACK and p:  # l'air file vers chaque bouche qui aspire
		for head in active:
			if (global_position + MOUTHS[head]).distance_to(p.global_position) < PULL_RANGE:
				Fx.draw_suction(self, MOUTHS[head], to_local(p.global_position), YAWN_COLOR)
