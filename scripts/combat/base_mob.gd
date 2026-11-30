extends CharacterBody2D
class_name BaseMob

signal died
signal hp_changed(hp: int)

const HP_BAR_WIDTH := 30.0
const STUN_COLOR := Color(0.55, 0.6, 1.0, 1)
const ANIM_FPS := 3.0
const HurtboxScript := preload("res://scripts/combat/hurtbox.gd")
# Variantes (docs/bestiaire.md) : cauchemar sur les etages cauchemar, elite rare.
const NIGHTMARE_HP := 1.3
const NIGHTMARE_TINT := Color(0.62, 0.5, 0.74)
const ELITE_HP := 1.6
const ELITE_SCALE := 1.35
# Part du palier de difficulte appliquee aux PV des boss (le rythme, lui, suit tout le palier).
const BOSS_HP_SCALING := 0.5
# Somnolence (plumes de la rafale) : l'ennemi se traine et souffle plus longtemps entre deux
# attaques ; deux fois moins chez les boss. Ses annonces d'attaque ne changent pas.
const DROWSY_SPEED := 0.35
const DROWSY_COOLDOWN := 1.8
const DROWSY_BOSS_SPEED := 0.65
const DROWSY_BOSS_COOLDOWN := 1.35
const DROWSY_COLOR := Color(0.82, 0.88, 1.0)
const BURN_COLOR := Color(1.0, 0.55, 0.2)  # Meche de bougie (objet du joueur)

var chase_speed := 70.0
var attack_range := 55.0
var telegraph_duration := 0.6
var attack_duration := 0.2
var cooldown_duration := 0.8

enum State { CHASE, TELEGRAPH, ATTACK, COOLDOWN, DEAD }

@onready var sprite: Sprite2D = $Sprite

var state := State.CHASE
var hp := 3
var max_hp := 3
var base_color: Color
var player: Node2D
var action_id := 0
var bob_time := randf() * TAU
var telegraph_time := 0.0  # temps ecoule depuis le debut de l'annonce d'attaque
var hit_kick := Vector2.ZERO  # recul visuel du sprite quand il est touche (revient tout seul)
var drowsy_timer := 0.0  # somnolence restante (voir drowse)
var burn_timer := 0.0  # brulure restante (voir ignite)
var burn_tick := 0.0
# Facteurs de la somnolence, appliques a l'usage (deplacement, souffle entre deux attaques) sans
# toucher a chase_speed ni cooldown_duration, que certains boss changent en cours de combat.
var drowsy_speed := 1.0
var drowsy_cooldown := 1.0

# Bestiaire par nuit (scripts/combat/mobs/<nuit>/) : nom affiche, boss, variantes.
var display_name := ""
var is_boss := false
var nightmare := false  # variante cauchemar : plus de PV, un coup de plus dans son pattern
var elite := false      # variante elite : plus grosse, aura, plus de PV, meilleur butin
var alt := false        # variante de comportement : autre attaque (voir chaque creature)
var invulnerable := false
var auto_frames := true  # false : le script choisit lui-meme l'image (ex. paupiere ouverte/fermee)
var frames := MobFrames.DEFAULT  # images de la bande du sprite (MobFrames : 4 pour les creatures redessinees)

# Les creatures du bestiaire n'ont pas de scene : on construit sprite, collision et hurtbox ici.
func _enter_tree() -> void:
	if has_node("Sprite"):
		return
	var texture: Texture2D = load(_texture_path())
	frames = MobFrames.count(_texture_path())
	var sprite_node := Sprite2D.new()
	sprite_node.name = "Sprite"
	sprite_node.texture = texture
	sprite_node.scale = Vector2(2, 2)
	add_child(sprite_node)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(texture.get_width() / frames, texture.get_height()) * 2.0 * 0.8
	var body := CollisionShape2D.new()
	body.name = "CollisionShape2D"
	body.shape = shape
	add_child(body)
	var hurtbox := Area2D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.monitoring = false
	hurtbox.set_script(HurtboxScript)
	var hurt_shape := CollisionShape2D.new()
	hurt_shape.name = "CollisionShape2D"
	hurt_shape.shape = shape
	hurtbox.add_child(hurt_shape)
	add_child(hurtbox)

func _texture_path() -> String:
	return ""

# Fait apparaitre un allie du bestiaire (ex. "mardi/trotteuse") ; ajout differe, sans danger
# pendant un _ready ou un signal.
func spawn_ally(path: String, pos: Vector2, props: Dictionary = {}) -> BaseMob:
	var ally: BaseMob = load("res://scripts/combat/mobs/" + path + ".gd").new()
	for key in props:
		ally.set(key, props[key])
	ally.position = pos.clamp(Vector2(60, 60), Vector2(840, 480))
	get_parent().add_child.call_deferred(ally)
	return ally

# Affiche le sprite a une autre echelle (gros boss) en gardant les collisions a la bonne taille.
func set_display_scale(factor: float) -> void:
	sprite.scale = Vector2.ONE * factor
	var shape := RectangleShape2D.new()
	shape.size = Vector2(sprite.texture.get_width() / frames, sprite.texture.get_height()) * factor * 0.8
	$CollisionShape2D.shape = shape
	$Hurtbox/CollisionShape2D.shape = shape

# Direction de fuite face au joueur. Pres d'un bord, elle tourne vers le centre : l'ennemi longe
# le mur au lieu de se coller dans un coin (ou il devenait intouchable, cache derriere un boss).
const FLEE_EDGE := 90.0

func flee_direction(threat: Vector2) -> Vector2:
	var away := (global_position - threat).normalized()
	var arena := Rect2(50, 50, 800, 440)  # Hazards.ARENA
	var edge := minf(minf(global_position.x - arena.position.x, arena.end.x - global_position.x), minf(global_position.y - arena.position.y, arena.end.y - global_position.y))
	if edge < FLEE_EDGE:
		var to_center := (arena.get_center() - global_position).normalized()
		away = (away + to_center * (1.0 - edge / FLEE_EDGE) * 1.6).normalized()
	return away

# Boss qui ne marchent pas : glisse vers un autre point de l'arene, loin du joueur (far_spot).
const RELOCATE_MARGIN := 70.0
const HUD_CORNER := Vector2(230, 90)  # coins du haut, sous les panneaux du HUD : on n'y va pas

func relocate(duration: float = 0.5, min_distance: float = 220.0) -> void:
	if state == State.DEAD or not is_inside_tree():
		return
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "global_position", far_spot(min_distance), duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# Disparait en fondu et reapparait ailleurs (porte qui claque, page qui tourne...).
func vanish_to(min_distance: float = 220.0, fade: float = 0.22) -> void:
	if state == State.DEAD or not is_inside_tree():
		return
	var spot := far_spot(min_distance)
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate:a", 0.0, fade)
	tween.tween_callback(func():
		if state != State.DEAD:
			global_position = spot
			Fx.puff(get_parent(), spot, base_color.lerp(Color.WHITE, 0.4), 10))
	tween.tween_property(sprite, "self_modulate:a", 1.0, fade)

# Point de l'arene a distance du joueur, hors des bords et des coins du haut (caches par le HUD).
func far_spot(min_distance: float) -> Vector2:
	var area := Rect2(Hazards.ARENA.position + Vector2.ONE * RELOCATE_MARGIN, Hazards.ARENA.size - Vector2.ONE * RELOCATE_MARGIN * 2.0)
	var threat := player.global_position if player else global_position
	var best := area.get_center()
	var best_distance := -1.0
	for i in 16:
		var spot := Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		if in_hud_corner(spot) or spot.distance_to(global_position) < 100.0:
			continue
		var distance := spot.distance_to(threat)
		if distance >= min_distance:
			return spot
		if distance > best_distance:
			best = spot
			best_distance = distance
	return best

static func in_hud_corner(spot: Vector2) -> bool:
	var top := spot.y < Hazards.ARENA.position.y + HUD_CORNER.y
	return top and (spot.x < Hazards.ARENA.position.x + HUD_CORNER.x or spot.x > Hazards.ARENA.end.x - HUD_CORNER.x)

# Nombre d'ennemis vivants portant ce nom (pour limiter les invocations).
func alive_count(mob_name: String) -> int:
	return get_tree().get_nodes_in_group("mobs").filter(func(m): return m.display_name == mob_name and m.state != State.DEAD).size()

func _ready() -> void:
	add_to_group("mobs")
	# Vue de dessus : sinon Godot traite le joueur comme un sol et le mob pose dessus le suit.
	motion_mode = MOTION_MODE_FLOATING
	base_color = sprite.modulate
	sprite.hframes = frames
	sprite.material = Fx.make_flash_material()
	player = get_tree().get_first_node_in_group("player")
	_on_ready()
	max_hp = hp
	# Il apparait en fondu au lieu de surgir d'un coup.
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)

func _on_ready() -> void:
	pass

# A appeler une fois dans l'arene, apres apply_difficulty.
func apply_variant() -> void:
	if nightmare:
		hp = ceili(hp * NIGHTMARE_HP)
		base_color = NIGHTMARE_TINT
		sprite.modulate = base_color
	if elite:
		hp = ceili(hp * ELITE_HP)
		sprite.scale *= ELITE_SCALE
		add_child(DreamTheme.make_light(Color(1, 0.85, 0.4), 70.0, 1.2))
	max_hp = hp

# Les telegraphes ne sont pas touches : la lisibilite reste la meme a tous les paliers.
func apply_difficulty(mult: float) -> void:
	hp = ceili(hp * (1.0 + (mult - 1.0) * BOSS_HP_SCALING if is_boss else mult))
	max_hp = hp
	var tempo := sqrt(mult)
	chase_speed *= tempo
	cooldown_duration /= tempo

func _sprite_half_height() -> float:
	return sprite.texture.get_height() * sprite.scale.y / 2.0

func _process(delta: float) -> void:
	_burn(delta)
	if drowsy_timer > 0.0:
		drowsy_timer -= delta
		if drowsy_timer <= 0.0:
			_wake()
	bob_time += delta * (0.4 if drowsy_timer > 0.0 else 1.0)  # il dodeline au ralenti
	if state == State.TELEGRAPH:
		telegraph_time += delta
	# Le recul retombe vite, mais pas pendant l'arret sur image (delta presque nul) : le coup se lit.
	hit_kick = hit_kick.lerp(Vector2.ZERO, 1.0 - exp(-16.0 * delta))
	sprite.position = Vector2(round(hit_kick.x), round(sin(bob_time * 5.0) * 1.5 + hit_kick.y))
	if auto_frames:
		sprite.frame = int(bob_time * MobFrames.fps(frames)) % frames
	queue_redraw()

func _draw() -> void:
	var half := _sprite_half_height()
	var body_width := sprite.texture.get_width() / frames * sprite.scale.x * 0.8
	Fx.draw_shadow(self, half, body_width)
	if state == State.TELEGRAPH:
		_draw_telegraph(half, body_width)
	if drowsy_timer > 0.0 and state != State.DEAD:
		_draw_sleep(half)
	if burn_timer > 0.0 and state != State.DEAD:
		_draw_flames(half, body_width)
	if hp < max_hp and state != State.DEAD:
		var ratio := clampf(float(hp) / max_hp, 0.0, 1.0)
		var top := -half - 10.0
		draw_rect(Rect2(-HP_BAR_WIDTH / 2 - 1, top - 1, HP_BAR_WIDTH + 2, 5), Color(0.05, 0.03, 0.08))
		draw_rect(Rect2(-HP_BAR_WIDTH / 2, top, HP_BAR_WIDTH * ratio, 3), Color(0.95, 0.3, 0.35))

# Annonce d'attaque, la meme pour tout le bestiaire : un anneau a ses pieds qui se referme jusqu'a
# la frappe (on lit le temps qu'il reste), et un "!" au-dessus de lui.
func _draw_telegraph(half: float, body_width: float) -> void:
	var p := clampf(telegraph_time / maxf(telegraph_duration, 0.01), 0.0, 1.0)
	var warn := Color(1, 0.86, 0.25)
	var ring := body_width * 0.62 + 4.0
	draw_set_transform(Vector2(0, half), 0.0, Vector2(1.0, 0.35))
	draw_arc(Vector2.ZERO, ring, 0.0, TAU, 28, Color(0.1, 0.06, 0.12, 0.5), 5.0)
	draw_arc(Vector2.ZERO, ring, -PI / 2.0, -PI / 2.0 + TAU * p, 28, warn if p < 0.75 or int(telegraph_time * 16.0) % 2 == 0 else Color(1, 1, 1), 3.0)
	draw_set_transform(Vector2.ZERO)
	var pop := 1.0 + 0.35 * maxf(0.0, 1.0 - telegraph_time / 0.12)  # il surgit, puis se pose
	var top := Vector2(0, -half - 26.0 - 2.0 * sin(telegraph_time * 14.0))
	draw_set_transform(top, 0.0, Vector2(pop, pop))
	draw_rect(Rect2(-4, -9, 8, 18), Color(0.1, 0.06, 0.12, 0.85))
	draw_rect(Rect2(-2, -7, 4, 8), warn)
	draw_rect(Rect2(-2, 3, 4, 4), warn)
	draw_set_transform(Vector2.ZERO)

func _physics_process(_delta: float) -> void:
	if state == State.DEAD or player == null:
		return
	if state == State.CHASE:
		var to_player := player.global_position - global_position
		if to_player.length() <= attack_range:
			velocity = Vector2.ZERO
			_start_telegraph()
		else:
			velocity = _chase_velocity(to_player) * drowsy_speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()

func _chase_velocity(to_player: Vector2) -> Vector2:
	return to_player.normalized() * chase_speed

# Attend ; renvoie false si le mob est mort ou n'est plus dans l'arene entre-temps (fin du
# combat, changement de scene). A utiliser pour toute attente dans un pattern.
func pause(seconds: float) -> bool:
	if not is_inside_tree():
		return false
	await get_tree().create_timer(seconds, false).timeout
	return is_inside_tree() and state != State.DEAD

# Attend puis renvoie false si l'action a ete interrompue entre-temps (mort, etourdissement).
func _wait(duration: float) -> bool:
	action_id += 1
	var id := action_id
	return await pause(duration) and id == action_id

func _start_telegraph() -> void:
	state = State.TELEGRAPH
	telegraph_time = 0.0
	sprite.modulate = Color(1, 0.85, 0.2, 1)
	_on_telegraph_begin()
	if await _wait(telegraph_duration):
		_start_attack()

func _on_telegraph_begin() -> void:
	pass

func _start_attack() -> void:
	state = State.ATTACK
	sprite.modulate = Color(0.9, 0.1, 0.1, 1)
	_on_attack_begin()
	if not await _wait(attack_duration):
		return
	_on_attack_end()
	_start_cooldown()

func _on_attack_begin() -> void:
	pass

func _on_attack_end() -> void:
	pass

func _start_cooldown() -> void:
	state = State.COOLDOWN
	sprite.modulate = base_color
	if await _wait(cooldown_duration * drowsy_cooldown):
		state = State.CHASE

func take_hit(damage: int = 1) -> void:
	if state == State.DEAD:
		return
	if invulnerable:
		Fx.flash(sprite, Color(0.6, 0.7, 1.0), 0.08)
		return
	hp -= damage
	hp_changed.emit(hp)
	_show_hit(damage)
	if hp <= 0:
		_die()
		return
	Fx.flash(sprite)

# Chiffre de degats et recul du sprite, a l'oppose du joueur. Coup fort : plus que l'attaque de base.
func _show_hit(damage: int) -> void:
	var base_damage: int = player.get("attack_damage") if player != null and player.get("attack_damage") != null else 1
	var strong := damage > base_damage
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -_sprite_half_height() - 22.0), damage, strong)  # au-dessus de sa barre de vie
	if player != null:
		hit_kick = (global_position - player.global_position).normalized() * (7.0 if strong else 4.0)

# Recul physique, etale sur quelques images (au lieu d'une teleportation) ; les murs l'arretent.
func knock(push: Vector2, duration: float = 0.14) -> void:
	if state == State.DEAD or push == Vector2.ZERO:
		return
	var done := {"t": 0.0}
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(func(t: float):
		if state != State.DEAD:
			move_and_collide(push * (t - done["t"]))
		done["t"] = t, 0.0, 1.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _die() -> void:
	Sound.play("mob_die")
	if state == State.ATTACK:
		_on_attack_end()
	state = State.DEAD
	_on_death()
	Fx.puff(get_parent(), global_position, base_color.lerp(Color.WHITE, 0.3), 20)
	Fx.ghost(sprite, Color(1.9, 1.9, 1.9, 0.9), 0.3, 1.5)  # il eclate en blanc
	if player != null and player.has_method("add_trauma"):
		player.add_trauma(0.3 if is_boss else 0.18)
	died.emit()
	queue_free()

func _on_death() -> void:
	pass

# Brulure (Meche de bougie) : 1 degat par seconde pendant `duration` ; une nouvelle flamme la
# prolonge, sans cumuler.
func ignite(duration: float) -> void:
	if state == State.DEAD:
		return
	if burn_timer <= 0.0:
		burn_tick = 1.0
	burn_timer = maxf(burn_timer, duration)

func _burn(delta: float) -> void:
	if burn_timer <= 0.0 or state == State.DEAD:
		return
	burn_timer -= delta
	burn_tick -= delta
	if burn_tick <= 0.0:
		burn_tick += 1.0
		take_hit(1)
	if burn_timer <= 0.0:
		burn_timer = 0.0

# Petites flammes qui dansent sur lui, sur la grille des pixels d'art.
func _draw_flames(half: float, body_width: float) -> void:
	for k in 3:
		var t := fposmod(bob_time * 1.7 + k * 0.33, 1.0)
		var at := (Vector2((k - 1) * body_width * 0.3, half * 0.2 - t * half * 0.9) / 2.0).round() * 2.0
		var size := 6.0 * (1.0 - t) + 2.0
		draw_rect(Rect2(at - Vector2.ONE * size / 2.0, Vector2.ONE * size), Color(BURN_COLOR, 0.85 * (1.0 - t)))
		draw_rect(Rect2(at - Vector2.ONE * size / 4.0, Vector2.ONE * size / 2.0), Color(1, 0.9, 0.5, 0.9 * (1.0 - t)))

# Somnolence : ralenti pour `duration` secondes ; un nouveau coup prolonge, sans cumuler.
func drowse(duration: float) -> void:
	if state == State.DEAD:
		return
	drowsy_speed = DROWSY_BOSS_SPEED if is_boss else DROWSY_SPEED
	drowsy_cooldown = DROWSY_BOSS_COOLDOWN if is_boss else DROWSY_COOLDOWN
	drowsy_timer = maxf(drowsy_timer, duration)

func _wake() -> void:
	drowsy_timer = 0.0
	drowsy_speed = 1.0
	drowsy_cooldown = 1.0

# Deux "z" qui montent au-dessus de sa tete et s'effacent, sur la grille des pixels d'art.
func _draw_sleep(half: float) -> void:
	for k in 2:
		var t := fposmod(bob_time * 0.9 + k * 0.5, 1.0)
		# a droite de la tete : le "!" d'une annonce d'attaque reste lisible au centre
		var at := (Vector2(16.0 + k * 8.0 + 3.0 * sin(t * TAU), -half - 4.0 - t * 26.0) / 2.0).round() * 2.0
		var a := sin(t * PI)
		var s := 3.0 if k == 0 else 2.0
		var strokes := [[Vector2(-2, -2), Vector2(2, -2)], [Vector2(2, -2), Vector2(-2, 2)], [Vector2(-2, 2), Vector2(2, 2)]]
		for line in strokes:
			draw_line(at + line[0] * s, at + line[1] * s, Color(0.1, 0.06, 0.18, a * 0.8), 6.0)
		for line in strokes:
			draw_line(at + line[0] * s, at + line[1] * s, Color(DROWSY_COLOR, a), 3.0)

func apply_slow(duration: float, factor: float) -> void:
	if state == State.DEAD:
		return
	chase_speed *= factor
	if await pause(duration):
		chase_speed /= factor

func stun(duration: float) -> void:
	if state == State.DEAD:
		return
	if state == State.ATTACK:
		_on_attack_end()
	state = State.COOLDOWN
	sprite.modulate = STUN_COLOR
	if await _wait(duration):
		sprite.modulate = base_color
		state = State.CHASE
