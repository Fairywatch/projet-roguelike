# Lancer : godot --headless --path . --script res://tests/test_quest.gd
extends SceneTree

func _initialize() -> void:
	var gs = root.get_node("GameState")
	await process_frame  # laisse GameState._ready (chargement de la sauvegarde) passer avant la mise en place
	gs.save_path = "user://test_run.save"
	gs.meta_path = "user://test_meta.save"
	gs.upgrades = {}  # la vraie sauvegarde est deja chargee : pas d'ameliorations ni de semaine 2 ici
	gs.week = 1
	gs.new_run()

	# Les PNJ ont une salle a eux et un objet perdu loin d'eux, sur les grands comme les petits etages.
	var with_npc := 0
	for seed in 30:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed
		var data := FloorGenerator.generate(seed % 2, 0, rng, float(seed % 3) / 2.0)
		if data.npc_cell == FloorGenerator.NONE:
			continue
		with_npc += 1
		assert(data.floor_cells.has(data.npc_cell) and data.floor_cells.has(data.quest_cell))
		assert(data.npc_cell not in [data.spawn_cell, data.exit_cell, data.secondary_cell] + data.chest_cells)
		assert(data.quest_cell != data.npc_cell)
	assert(with_npc > 15)

	# Quete de chasse : acceptee, puis terminee apres N victoires, recompense au sol.
	var quest := {"npc": 0, "kind": "chasse", "target": 2, "state": "offered", "start_wins": 0, "carried": false}
	gs.current_floor()["wins"] = 1
	var npc = load("res://scripts/exploration/npc.gd").new()  # charge apres les autoloads
	npc.quest = quest
	root.add_child(npc)
	await process_frame
	npc.talk()  # premier echange : la replique de l'habitant (scripts/story.gd)
	npc.talk()
	assert(quest["state"] == "active" and quest["start_wins"] == 1 and not npc.is_complete())
	gs.current_floor()["wins"] = 3
	assert(npc.is_complete())
	var coins: int = gs.coins
	npc.talk()
	assert(quest["state"] == "done" and gs.coins == coins + gs.COINS_PER_QUEST)
	# Recompense : deux passifs au choix, differents, au moins rares, ni maudits ni mysteres.
	var rewards: Array = gs.current_floor()["ground_items"]
	assert(rewards.size() == gs.QUEST_CHOICES and rewards[0]["id"] != rewards[1]["id"])
	for entry in rewards:
		var item: Dictionary = Items.find_passive(entry["id"])
		assert(not item.is_empty() and item["rarity"] >= Items.RARE and item["rarity"] != Items.MAUDIT)
		assert(not entry["hidden"] and entry["choice"] == rewards[0]["choice"])
	assert(Items.find_passive(rewards[0]["id"])["rarity"] == Items.find_passive(rewards[1]["id"])["rarity"])
	# Sur beaucoup de tirages : jamais de commun, toujours deux objets de meme rarete, et une paire
	# de legendaires de temps en temps (5 a 13 % des fois).
	var legendary_pairs := 0
	for i in 200:
		var picks: Array = gs.roll_quest_rewards()
		var rarities: Array = picks.map(func(id): return Items.find_passive(id)["rarity"])
		assert(picks.size() == gs.QUEST_CHOICES and picks[0] != picks[1] and rarities[0] == rarities[1])
		assert(rarities[0] == Items.RARE or rarities[0] == Items.LEGENDAIRE)
		legendary_pairs += 1 if rarities[0] == Items.LEGENDAIRE else 0
		gs.items_seen.clear()
	assert(legendary_pairs >= 3 and legendary_pairs <= 60)
	# Un seul legendaire encore a tomber : la paire est faite de deux rares.
	var legendary_ids: Array = Items.PASSIVES.filter(func(item): return item["rarity"] == Items.LEGENDAIRE).map(func(item): return item["id"])
	for i in 100:
		gs.items_seen = legendary_ids.slice(1)
		var picks: Array = gs.roll_quest_rewards()
		assert(picks.all(func(id): return Items.find_passive(id)["rarity"] == Items.RARE))
	# Objets uniques : les recompenses deja sorties ne reviennent pas ; a la fin, il n'en reste
	# qu'une (ou aucune).
	gs.items_seen.clear()
	var given := {}
	for i in 60:
		for id in gs.roll_quest_rewards():
			assert(not given.has(id))
			given[id] = true
	assert(gs.roll_quest_rewards().size() <= 1)
	gs.items_seen.clear()

	# Objet perdu : termine des que l'objet est porte.
	var lost := {"npc": 1, "kind": "objet_perdu", "target": 2, "state": "active", "start_wins": 0, "carried": false}
	npc.quest = lost
	assert(not npc.is_complete())
	lost["carried"] = true
	assert(npc.is_complete())

	print("test_quest OK")
	quit()
