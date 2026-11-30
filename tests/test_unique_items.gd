# Lancer : godot --headless --path . --script res://tests/test_unique_items.gd
# Objets a particularite : Meche de bougie, Berceau a bascule, Ombre du reveur, Comptine, Echarpe
# de grand-mere, Tirelire cochon, Bocal a cauchemars, Fil d'Ariane et Deja-vu.
extends SceneTree

var gs
var bestiary

func _arena() -> Node:
	gs.new_run(0)
	gs.floor_index = 1
	gs.guardian_fight = false
	change_scene_to_file("res://scenes/combat/CombatArena.tscn")
	for i in 10:
		await process_frame
	for m in get_nodes_in_group("mobs"):
		m.free()
	current_scene.combat_over = true  # le test pilote les ennemis lui-meme
	current_scene.player.invincible = true
	current_scene.player.global_position = Vector2(450, 270)
	return current_scene

# Mouton d'entrainement immobile, plein de PV, a `offset` du joueur.
func _dummy(a: Node, offset: Vector2) -> Node:
	var mob = bestiary.make("lundi/mouton")
	a._spawn_mob(mob)
	mob.set_physics_process(false)
	mob.hp = 99
	mob.max_hp = 99
	mob.global_position = a.player.global_position + offset
	return mob

func _take(a: Node, id: String) -> void:
	gs.take_item(id)
	a.player.apply_items()

# Un coup simple (pas d'enchainement ni de coup plongeant), dans la direction donnee.
func _swing(a: Node, direction: Vector2, frames: int = 6) -> void:
	var p = a.player
	p.facing = direction
	p.attack_cooldown_timer = 0.0
	p.combo_timer = 0.0
	p.dash_strike_timer = 99.0
	p._try_attack()
	for i in frames:
		await physics_frame

func _initialize() -> void:
	gs = root.get_node("GameState")
	await process_frame
	gs.save_path = "user://test_run.save"
	gs.meta_path = "user://test_meta.save"
	gs.upgrades = {}
	gs.week = 1
	gs.start_bag.clear()
	bestiary = load("res://scripts/combat/bestiary.gd")
	var stats = load("res://scripts/combat/player_stats.gd")  # charge a l'execution : il lit GameState

	# Tous les objets ont une icone, et les nouveaux effets sont bien declares.
	for item in Items.PASSIVES + Items.ACTIVES:
		assert(ResourceLoader.exists(Items.ICON_DIR + item["id"] + ".png"))

	# Meche de bougie : 1 degat par seconde pendant 2 s, une seconde flamme ne cumule pas.
	var a = await _arena()
	var burnt = _dummy(a, Vector2(200, 0))
	burnt.ignite(2.0)
	burnt.ignite(2.0)
	await create_timer(2.4).timeout
	assert(burnt.hp == 97 and burnt.burn_timer == 0.0)
	_take(a, "meche_de_bougie")
	a.player.burn_chance = 1.0  # a coup sur : le test ne compte pas sur le hasard
	var lit = _dummy(a, Vector2(40, 0))
	await _swing(a, Vector2.RIGHT)
	assert(lit.burn_timer > 0.0)

	# Berceau a bascule : immobile 1 s, le prochain coup est charge (double) puis se decharge.
	a = await _arena()
	_take(a, "berceau_a_bascule")
	var rocked = _dummy(a, Vector2(40, 0))
	await create_timer(1.3).timeout
	assert(a.player.cradle_charged)
	await _swing(a, Vector2.RIGHT)
	assert(rocked.hp == 97 and not a.player.cradle_charged)
	rocked.global_position = a.player.global_position + Vector2(40, 0)
	await _swing(a, Vector2.RIGHT)
	assert(rocked.hp == 96)

	# Ombre du reveur : le coup est refait 0,4 s plus tard, la ou il a ete donne (1 degat).
	a = await _arena()
	_take(a, "ombre_du_reveur")
	var shadowed = _dummy(a, Vector2(40, 0))
	var behind = _dummy(a, Vector2(-40, 0))
	await _swing(a, Vector2.RIGHT)
	assert(shadowed.hp == 98)
	await create_timer(0.6).timeout
	assert(shadowed.hp == 97 and behind.hp == 99)

	# Comptine : chaque ennemi vaincu accelere l'attaque de 6 %, 5 fois au plus, le temps du combat.
	_take(a, "comptine")
	for i in 7:
		a.player.on_enemy_killed()
	assert(a.player.kill_stacks == 5)
	a.player.attack_cooldown_timer = 0.0
	a.player.combo_timer = 0.0
	a.player._try_attack()
	assert(is_equal_approx(a.player.attack_cooldown_timer, a.player.attack_cooldown_effective * 0.7))
	a = await _arena()
	gs.take_item("comptine")
	a.player.apply_items()
	assert(a.player.kill_stacks == 0)  # chaque combat repart de zero

	# Echarpe de grand-mere : a 1 PV, degats doubles et plus de vitesse ; sinon rien.
	a = await _arena()
	_take(a, "echarpe_de_grand_mere")
	var scarfed = _dummy(a, Vector2(40, 0))
	a.player.hp = 2
	await _swing(a, Vector2.RIGHT)
	assert(scarfed.hp == 98 and not a.player.at_last_breath())
	await create_timer(0.2).timeout  # la zone du premier coup s'est refermee
	a.player.hp = 1
	scarfed.global_position = a.player.global_position + Vector2(40, 0)
	await _swing(a, Vector2.RIGHT)
	assert(scarfed.hp == 96 and a.player.at_last_breath())

	# Tirelire cochon : +1 degat par tranche de 60 pieces, +2 au plus.
	gs.new_run(0)
	gs.take_item("tirelire_cochon")
	for pair in [[59, 1], [61, 2], [130, 3], [999, 3]]:
		gs.coins = pair[0]
		assert(stats.damage() == pair[1])
	gs.coins = 0

	# Bocal a cauchemars : un objet mystere n'est jamais une malediction.
	gs.new_run(0)
	gs.take_item("bocal_a_cauchemars")
	var hidden := 0
	for i in 2000:
		gs.items_seen.clear()
		var drop: Dictionary = gs.roll_drop()
		assert(not drop.is_empty() and not Items.is_curse(drop["id"]))
		hidden += int(drop["hidden"])
	assert(hidden > 250)

	# Fil d'Ariane : +1 PV tous les deux etages (pas au-dela du max).
	gs.new_run(0)
	gs.take_item("fil_d_ariane")
	gs.hp_lost = 2
	gs.advance_floor()
	assert(gs.floor_index == 1 and gs.hp_lost == 2)
	gs.advance_floor()
	assert(gs.floor_index == 2 and gs.hp_lost == 1 and gs.pending_message.contains("Ariane"))
	gs.pending_message = ""

	# Deja-vu : une fois par tour, mourir relance le combat avec tous les PV ; la seconde fois,
	# c'est la mort habituelle.
	gs.new_run(0)
	assert(not gs.try_deja_vu())  # pas sans l'objet
	a = await _arena()
	_take(a, "deja_vu")
	gs.hp_lost = 2
	var first_arena: int = a.get_instance_id()
	a.player.invincible = false
	a.player.hp = 1
	a.player.take_damage()
	await create_timer(2.5).timeout
	assert(gs.deja_vu_used and gs.run_started and gs.floor_index == 1 and gs.hp_lost == 0)
	assert(current_scene.name == "CombatArena" and current_scene.get_instance_id() != first_arena)
	# (tous les PV au depart du combat rejoue : hp_lost remis a zero ci-dessus ; les ennemis du
	# nouveau combat ont deja pu toucher le joueur)
	a = current_scene
	for m in get_nodes_in_group("mobs"):
		m.free()
	a.player.invincible = false
	a.player.hp = 1
	a.player.take_damage()
	await create_timer(1.6).timeout
	# Mort habituelle : recul de deux etages (le menu a deja affiche puis efface son message).
	assert(gs.floor_index == 0 and gs.deja_vu_used and not gs.in_combat)
	gs.new_run(0)
	assert(not gs.deja_vu_used)
	gs.run_started = false
	gs.save_run()

	print("test_unique_items OK")
	quit()
