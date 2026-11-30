class_name ShadowStrike
extends Node2D

# Ombre du reveur (objet legendaire) : DELAY secondes apres un coup du joueur, une ombre le refait
# la ou il etait, dans la meme direction, pour DAMAGE degat (sans critique ni soin). Elle suit le
# style d'attaque : arc devant soi, lance (estoc), tout autour (toupie) ou un oreiller (fronde).

const DELAY := 0.4
const FADE := 0.25
const DAMAGE := 1
const COLOR := Color(0.42, 0.26, 0.66)

var facing := Vector2.RIGHT
var reach := 30.0
var style := ""
var age := 0.0
var struck := false

func _process(delta: float) -> void:
	age += delta
	if not struck and age >= DELAY:
		struck = true
		_strike()
	if age >= DELAY + FADE:
		queue_free()
	queue_redraw()

func _strike() -> void:
	if style == "fronde":  # l'ombre lance son propre oreiller, sombre
		var pellet := Pellet.new()
		pellet.direction = facing
		pellet.damage = DAMAGE
		pellet.position = position + facing * 16.0
		pellet.modulate = COLOR.lightened(0.35)
		get_parent().add_child(pellet)
		return
	for mob in get_tree().get_nodes_in_group("mobs"):
		if mob.state == BaseMob.State.DEAD or not covers(mob.global_position - global_position):
			continue
		var hurtbox: Node = mob.get_node_or_null("Hurtbox")
		if hurtbox and hurtbox.has_method("register_hit"):
			hurtbox.register_hit(DAMAGE)
	Sound.play("slash", -8.0)

# Vrai si un ennemi a cette position (par rapport a l'ombre) est pris dans son coup.
func covers(rel: Vector2) -> bool:
	match style:
		"toupie":
			return rel.length() <= reach + 24.0
		"estoc":
			var along := rel.dot(facing)
			return along >= 0.0 and along <= reach * 2.0 + 12.0 and absf(rel.cross(facing)) <= 20.0
		_:
			return rel.length() <= 14.0 or (rel.length() <= reach + 26.0 and absf(facing.angle_to(rel)) <= 1.3)

# Avant le coup : la silhouette de l'ombre, pale ; au coup : son arc, qui s'efface.
func _draw() -> void:
	var before := clampf(age / DELAY, 0.0, 1.0)
	draw_set_transform(Vector2(0, 22), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 12.0, Color(COLOR, 0.35 * before))
	draw_set_transform(Vector2.ZERO)
	if not struck or style == "fronde":
		return
	var fade := 1.0 - clampf((age - DELAY) / FADE, 0.0, 1.0)
	var col := Color(COLOR, 0.8 * fade)
	match style:
		"toupie":
			draw_arc(Vector2.ZERO, reach + 14.0, 0.0, TAU, 32, col, 6.0)
		"estoc":
			draw_line(facing * 8.0, facing * (reach * 2.0), col, 7.0)
		_:
			var angle := facing.angle()
			draw_arc(Vector2.ZERO, reach + 8.0, angle - 1.1, angle + 1.1, 16, col, 7.0)
