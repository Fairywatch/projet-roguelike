class_name Items
extends RefCounted

# Objets passifs : chacun est unique (il ne tombe qu'une fois par nuit, voir GameState.items_seen).
# Chaque passif est decrit par ses effets ("mods"), additionnes sur tous les passifs possedes
# (voir GameState.mod()). Ajouter un passif =
# ajouter une ligne ici, sans code, tant qu'il n'utilise que des effets existants :
#   max_hp, damage (entiers) ; speed, dash_cooldown, attack_cooldown, dash_length (fractions,
#   ex. 0.1 = +10 %) ; reach, knockback (pixels) ; heal_on_hit, heal_on_kill, crit, evasion
#   (chances) ; iframes (secondes) ; extra_lives, shield, thorns, active_recharge (entiers) ;
#   slow_on_hit, dash_trail (drapeaux) ; enemy_hp, enemy_speed, enemy_cooldown, telegraph,
#   drop_chance, encounter_rate (fractions) ; feathers (plumes en plus a la rafale),
#   special_cooldown (fraction), feather_pierce, finisher_volley (drapeaux) ; dash_hits (drapeau),
#   guard_sheep (nombre de moutons) ; burn_chance (chance d'enflammer), cradle (Berceau a bascule),
#   shadow_strike (Ombre du reveur), kill_haste (attaque plus rapide par ennemi vaincu), last_breath
#   (Echarpe : a 1 PV), piggy_bank (Tirelire), safe_mystery (Bocal), ariadne (Fil d'Ariane), deja_vu.
# Styles d'attaque : un passif avec "style" remplace le coup de base (estoc, toupie, fronde,
# maillet ; voir PlayerStats.STYLES). Un seul style a la fois : le dernier pris.
# Ensembles : Plumier + Plume de paon = Tempete de plumes (voir PlayerStats.STORM_SET).
# Chaque objet a aussi un tier (S, A, B, C : sa puissance) et une icone (tools/gen_items.py).
enum { COMMUN, RARE, LEGENDAIRE, MAUDIT }
const RARITY_NAMES := ["Commun", "Rare", "Légendaire", "Maudit"]
const RARITY_COLORS := [Color(0.85, 0.88, 1.0), Color(0.45, 0.75, 1.0), Color(1.0, 0.8, 0.3), Color(0.85, 0.3, 0.4)]
# Tier = puissance de l'objet (la rarete, elle, dit s'il est frequent). Couleurs facon "tier list".
# "!" : malediction.
const TIER_COLORS := {"S": Color(1.0, 0.36, 0.4), "A": Color(1.0, 0.64, 0.26), "B": Color(1.0, 0.9, 0.36), "C": Color(0.55, 0.86, 0.52), "!": Color(0.85, 0.3, 0.4)}
# Objet mystere : butin cache (icone "?") jusqu'a ce qu'on le prenne ; objet normal ou malediction.
const MYSTERY := {"id": "mystere", "name": "Objet mystère", "desc": "Qui sait ce qu'il cache ?", "rarity": RARE, "tier": "?"}
# Duree d'une malediction, en etages (celui ou on la prend compris).
const CURSE_FLOORS := 2
const ICON_DIR := "res://assets/sprites/items/"

const PASSIVES := [
	{"id": "plume_de_reve", "name": "Plume de rêve", "desc": "+1 PV max", "mods": {"max_hp": 1}, "rarity": COMMUN, "tier": "B"},
	{"id": "sablier_fele", "name": "Sablier fêlé", "desc": "Dash recharge 15 % plus vite", "mods": {"dash_cooldown": -0.15}, "rarity": COMMUN, "tier": "B"},
	{"id": "larme_de_crocodile", "name": "Larme de crocodile", "desc": "15 % de chance de soin en frappant", "mods": {"heal_on_hit": 0.15}, "rarity": RARE, "tier": "A"},
	{"id": "coup_de_barre", "name": "Coup de barre", "desc": "Le dash laisse une traînée blessante", "mods": {"dash_trail": 1}, "rarity": RARE, "tier": "B"},
	{"id": "grelot_du_sommeil", "name": "Grelot du sommeil", "desc": "Les ennemis touchés sont ralentis", "mods": {"slow_on_hit": 1}, "rarity": COMMUN, "tier": "C"},
	{"id": "oeil_qui_traine", "name": "Œil qui traîne", "desc": "Télégraphes ennemis 25 % plus longs", "mods": {"telegraph": 0.25}, "rarity": COMMUN, "tier": "C"},
	{"id": "croque_mort_au_chomage", "name": "Croque-mort au chômage", "desc": "Survit à un coup fatal par combat", "mods": {"extra_lives": 1}, "rarity": LEGENDAIRE, "tier": "S"},
	{"id": "pacte_dombre", "name": "Pacte d'ombre", "desc": "+1 dégât, -1 PV max", "mods": {"damage": 1, "max_hp": -1}, "rarity": RARE, "tier": "B"},
	{"id": "chaussons_de_velours", "name": "Chaussons de velours", "desc": "+12 % de vitesse", "mods": {"speed": 0.12}, "rarity": COMMUN, "tier": "B"},
	{"id": "oreiller_de_plumes", "name": "Oreiller de plumes", "desc": "+2 PV max, -8 % de vitesse", "mods": {"max_hp": 2, "speed": -0.08}, "rarity": RARE, "tier": "A"},
	{"id": "doudou_protecteur", "name": "Doudou protecteur", "desc": "Bloque le premier coup de chaque combat", "mods": {"shield": 1}, "rarity": RARE, "tier": "A"},
	{"id": "cafe_serre", "name": "Café serré", "desc": "Attaque 20 % plus rapide", "mods": {"attack_cooldown": -0.2}, "rarity": RARE, "tier": "A"},
	{"id": "bras_de_morphee", "name": "Bras de Morphée", "desc": "Attaque plus longue", "mods": {"reach": 10}, "rarity": COMMUN, "tier": "C"},
	{"id": "coup_de_foudre", "name": "Coup de foudre", "desc": "15 % de coups critiques (dégâts x2)", "mods": {"crit": 0.15}, "rarity": RARE, "tier": "A"},
	{"id": "mouton_compteur", "name": "Mouton compteur", "desc": "+15 % de chance de butin", "mods": {"drop_chance": 0.15}, "rarity": COMMUN, "tier": "C"},
	{"id": "veilleuse", "name": "Veilleuse", "desc": "25 % de rencontres en moins", "mods": {"encounter_rate": -0.25}, "rarity": COMMUN, "tier": "C"},
	{"id": "ronflement_sonore", "name": "Ronflement sonore", "desc": "Les coups repoussent les ennemis", "mods": {"knockback": 22}, "rarity": COMMUN, "tier": "C"},
	{"id": "somnambule", "name": "Somnambule", "desc": "Dash 30 % plus long", "mods": {"dash_length": 0.3}, "rarity": COMMUN, "tier": "C"},
	{"id": "couverture_lestee", "name": "Couverture lestée", "desc": "Invincibilité plus longue après un coup", "mods": {"iframes": 0.4}, "rarity": COMMUN, "tier": "B"},
	{"id": "marchand_de_sable", "name": "Marchand de sable", "desc": "Ennemis 15 % moins résistants", "mods": {"enemy_hp": -0.15}, "rarity": LEGENDAIRE, "tier": "A"},
	{"id": "berceuse_inversee", "name": "Berceuse inversée", "desc": "Ennemis 10 % plus lents", "mods": {"enemy_speed": -0.1}, "rarity": RARE, "tier": "B"},
	{"id": "reve_lucide", "name": "Rêve lucide", "desc": "15 % de chance de soin en tuant", "mods": {"heal_on_kill": 0.15}, "rarity": RARE, "tier": "A"},
	{"id": "cauchemar_apprivoise", "name": "Cauchemar apprivoisé", "desc": "+1 dégât, ennemis 10 % plus rapides", "mods": {"damage": 1, "enemy_speed": 0.1}, "rarity": RARE, "tier": "A"},
	{"id": "pile_rechargeable", "name": "Pile rechargeable", "desc": "L'objet actif regagne une charge de plus", "mods": {"active_recharge": 1}, "rarity": RARE, "tier": "B"},
	{"id": "tisane_de_camomille", "name": "Tisane de camomille", "desc": "+1 PV max, 5 % de soin en frappant", "mods": {"max_hp": 1, "heal_on_hit": 0.05}, "rarity": COMMUN, "tier": "A"},
	{"id": "poussiere_detoile", "name": "Poussière d'étoile", "desc": "+10 % de critiques, +5 % de vitesse", "mods": {"crit": 0.1, "speed": 0.05}, "rarity": COMMUN, "tier": "B"},
	{"id": "pyjama_en_soie", "name": "Pyjama en soie", "desc": "+5 % de vitesse, dash 10 % plus rapide", "mods": {"speed": 0.05, "dash_cooldown": -0.1}, "rarity": COMMUN, "tier": "B"},
	{"id": "pyjama_a_epines", "name": "Pyjama à épines", "desc": "Blesse les ennemis proches quand on est touché", "mods": {"thorns": 1}, "rarity": RARE, "tier": "B"},
	{"id": "miroir_de_poche", "name": "Miroir de poche", "desc": "15 % de chance d'esquiver un coup", "mods": {"evasion": 0.15}, "rarity": RARE, "tier": "A"},
	{"id": "attrape_reves", "name": "Attrape-rêves", "desc": "8 % d'esquive, +10 % de butin", "mods": {"evasion": 0.08, "drop_chance": 0.1}, "rarity": COMMUN, "tier": "B"},
	{"id": "billes_perdues", "name": "Billes perdues", "desc": "Attaque 10 % plus rapide et plus longue", "mods": {"attack_cooldown": -0.1, "reach": 5}, "rarity": COMMUN, "tier": "B"},
	{"id": "coeur_de_lune", "name": "Cœur de lune", "desc": "+2 PV max, +1 dégât", "mods": {"max_hp": 2, "damage": 1}, "rarity": LEGENDAIRE, "tier": "S"},
	{"id": "reve_eveille", "name": "Rêve éveillé", "desc": "+20 % de vitesse, dash 25 % plus rapide, 10 % d'esquive", "mods": {"speed": 0.2, "dash_cooldown": -0.25, "evasion": 0.1}, "rarity": LEGENDAIRE, "tier": "S"},
	{"id": "etoile_du_berger", "name": "Étoile du berger", "desc": "25 % de critiques, attaque bien plus longue", "mods": {"crit": 0.25, "reach": 15}, "rarity": LEGENDAIRE, "tier": "S"},
	{"id": "sommeil_de_plomb", "name": "Sommeil de plomb", "desc": "Bloque les deux premiers coups de chaque combat", "mods": {"shield": 2}, "rarity": LEGENDAIRE, "tier": "S"},
	{"id": "montre_a_gousset", "name": "Montre à gousset", "desc": "Ennemis attaquent 15 % moins souvent", "mods": {"enemy_cooldown": 0.15}, "rarity": RARE, "tier": "B"},
	# Rafale de plumes : objets qui changent l'attaque speciale, et un ensemble.
	{"id": "plumier", "name": "Plumier", "desc": "+2 plumes à la rafale (ensemble avec la Plume de paon)", "mods": {"feathers": 2}, "rarity": RARE, "tier": "A"},
	{"id": "plume_de_paon", "name": "Plume de paon", "desc": "Les plumes traversent les ennemis (ensemble avec le Plumier)", "mods": {"feather_pierce": 1}, "rarity": RARE, "tier": "A"},
	{"id": "oreiller_eventre", "name": "Oreiller éventré", "desc": "La rafale recharge 35 % plus vite", "mods": {"special_cooldown": -0.35}, "rarity": COMMUN, "tier": "C"},
	{"id": "bouquet_final", "name": "Bouquet final", "desc": "Le 3e coup de l'enchaînement lance aussi une rafale", "mods": {"finisher_volley": 1}, "rarity": LEGENDAIRE, "tier": "S"},
	# Styles d'attaque : une autre facon de se battre (un seul a la fois, le dernier pris). Leur
	# lenteur est dans PlayerStats.STYLES : elle ne compte que pour le style actif.
	{"id": "aiguille_a_tricoter", "name": "Aiguille à tricoter", "desc": "Style estoc : coups longs et droits qui transpercent toute une ligne (un peu plus lents)", "mods": {}, "style": "estoc", "rarity": RARE, "tier": "A"},
	{"id": "toupie", "name": "Toupie", "desc": "Style toupie : l'attaque tourne tout autour de toi, plus courte et plus lente", "mods": {}, "style": "toupie", "rarity": RARE, "tier": "B"},
	{"id": "lance_pierre", "name": "Lance-pierre", "desc": "Style fronde : l'attaque lance un petit oreiller de loin, le 3e coup trois oreillers (plus lent, pas de corps à corps)", "mods": {}, "style": "fronde", "rarity": RARE, "tier": "A"},
	{"id": "maillet_de_morphee", "name": "Maillet de Morphée", "desc": "Style maillet : un seul coup lourd et large, double dégâts, assomme (bien plus lent, pas d'enchaînement)", "mods": {}, "style": "maillet", "rarity": RARE, "tier": "B"},
	# Deplacement et defense autrement.
	{"id": "pantoufles_fusees", "name": "Pantoufles-fusées", "desc": "Le dash blesse les ennemis qu'il touche, et toucher le recharge (recharge de base 25 % plus lente)", "mods": {"dash_hits": 1, "dash_cooldown": 0.25}, "rarity": RARE, "tier": "A"},
	{"id": "moutons_gardiens", "name": "Moutons gardiens", "desc": "Deux moutons tournent autour de toi : ils mordent et arrêtent un tir (puis restent étourdis)", "mods": {"guard_sheep": 2}, "rarity": RARE, "tier": "A"},
	# Objets a particularite : un de chaque rarete pour le combat, le risque et les regles de la nuit.
	{"id": "meche_de_bougie", "name": "Mèche de bougie", "desc": "1 coup sur 4 enflamme l'ennemi : 2 dégâts en 2 s", "mods": {"burn_chance": 0.25}, "rarity": COMMUN, "tier": "C"},
	{"id": "berceau_a_bascule", "name": "Berceau à bascule", "desc": "Rester immobile 1 s charge ton prochain coup : dégâts doublés, il repousse", "mods": {"cradle": 1}, "rarity": RARE, "tier": "B"},
	{"id": "ombre_du_reveur", "name": "Ombre du rêveur", "desc": "Une ombre refait chacun de tes coups 0,4 s plus tard, là où tu étais (1 dégât)", "mods": {"shadow_strike": 1}, "rarity": LEGENDAIRE, "tier": "S"},
	{"id": "comptine", "name": "Comptine", "desc": "Chaque ennemi vaincu accélère tes attaques de 6 % jusqu'à la fin du combat (5 fois au plus)", "mods": {"kill_haste": 0.06}, "rarity": COMMUN, "tier": "C"},
	{"id": "echarpe_de_grand_mere", "name": "Écharpe de grand-mère", "desc": "À 1 PV : dégâts doublés et +15 % de vitesse", "mods": {"last_breath": 1}, "rarity": RARE, "tier": "B"},
	{"id": "tirelire_cochon", "name": "Tirelire cochon", "desc": "+1 dégât par tranche de 60 pièces que tu as (au plus +2)", "mods": {"piggy_bank": 1}, "rarity": LEGENDAIRE, "tier": "A"},
	{"id": "bocal_a_cauchemars", "name": "Bocal à cauchemars", "desc": "Les objets mystères ne sont plus jamais maudits", "mods": {"safe_mystery": 1}, "rarity": COMMUN, "tier": "C"},
	{"id": "fil_d_ariane", "name": "Fil d'Ariane", "desc": "Une flèche montre toujours le portail ; tous les deux étages, il rend 1 PV", "mods": {"ariadne": 1}, "rarity": RARE, "tier": "B"},
	{"id": "deja_vu", "name": "Déjà-vu", "desc": "Une fois par tour : si tu meurs, le combat recommence avec tous tes PV", "mods": {"deja_vu": 1}, "rarity": LEGENDAIRE, "tier": "S"},
]

# Objets actifs : un seul a la fois, utilise en combat (touche de l'objet actif).
const ACTIVES := [
	{"id": "sept_ans_de_malheur", "name": "Sept Ans de Malheur", "desc": "Invincibilité brève + leurre", "rarity": RARE, "tier": "B"},
	{"id": "mouchoir_usage", "name": "Mouchoir usagé", "desc": "Soigne 1 PV", "rarity": LEGENDAIRE, "tier": "S"},  # legendaire : se soigner a volonte est tres fort
	{"id": "reveil_strident", "name": "Réveil strident", "desc": "Étourdit les ennemis proches", "rarity": COMMUN, "tier": "B"},
	{"id": "oreiller_volant", "name": "Oreiller volant", "desc": "Double coup à tous les ennemis proches", "rarity": RARE, "tier": "A"},
	{"id": "tasse_de_cafe", "name": "Tasse de café", "desc": "Dash recharge et +50 % de vitesse 4 s", "rarity": COMMUN, "tier": "C"},
]

# Maledictions : objets maudits, deguises en objets mysteres parmi le butin. Elles ne durent que
# CURSE_FLOORS etages, mais leurs effets se cumulent avec ceux des passifs (voir GameState.mod()) :
#   enemy_count (ennemis en plus par combat), enemy_damage (degats en plus par coup recu),
#   no_loot (plus aucun objet), et les effets des passifs, ici en negatif.
const CURSES := [
	{"id": "ombre_jumelle", "name": "Ombre jumelle", "desc": "Un ennemi de plus à chaque combat", "mods": {"enemy_count": 1}, "rarity": MAUDIT, "tier": "!"},
	{"id": "coeur_fele", "name": "Cœur fêlé", "desc": "Les coups ennemis font 2 dégâts", "mods": {"enemy_damage": 1}, "rarity": MAUDIT, "tier": "!"},
	{"id": "cauchemar_tenace", "name": "Cauchemar tenace", "desc": "Ennemis deux fois plus résistants", "mods": {"enemy_hp": 1.0}, "rarity": MAUDIT, "tier": "!"},
	{"id": "poches_trouees", "name": "Poches trouées", "desc": "Plus aucun objet à trouver", "mods": {"no_loot": 1}, "rarity": MAUDIT, "tier": "!"},
	{"id": "pieds_de_plomb", "name": "Pieds de plomb", "desc": "-20 % de vitesse, dash 40 % plus lent", "mods": {"speed": -0.2, "dash_cooldown": 0.4}, "rarity": MAUDIT, "tier": "!"},
]

static func find_curse(id: String) -> Dictionary:
	for item in CURSES:
		if item["id"] == id:
			return item
	return {}

static func is_curse(id: String) -> bool:
	return not find_curse(id).is_empty()

static func rarity(id: String) -> int:
	return find(id).get("rarity", COMMUN)

static func rarity_color(id: String) -> Color:
	return RARITY_COLORS[rarity(id)]

# Meme rarete, a l'encre : lisible sur le papier du carnet (fiches, inventaire, banniere).
const RARITY_INKS := [Color(0.3, 0.27, 0.4), Color(0.2, 0.38, 0.72), Color(0.68, 0.42, 0.05), Color(0.62, 0.14, 0.22)]

static func rarity_ink(id: String) -> Color:
	return RARITY_INKS[rarity(id)]

static func tier(id: String) -> String:
	return find(id).get("tier", "C")

static func tier_color(id: String) -> Color:
	return TIER_COLORS.get(tier(id), Color(0.75, 0.6, 1.0))

# Icone propre a l'objet (tools/gen_items.py).
static func icon(id: String) -> Texture2D:
	return load(ICON_DIR + id + ".png")

static func find_passive(id: String) -> Dictionary:
	for item in PASSIVES:
		if item["id"] == id:
			return item
	return {}

static func find_active(id: String) -> Dictionary:
	for item in ACTIVES:
		if item["id"] == id:
			return item
	return {}

static func is_active(id: String) -> bool:
	return not find_active(id).is_empty()

static func find(id: String) -> Dictionary:
	var passive := find_passive(id)
	if not passive.is_empty():
		return passive
	var curse := find_curse(id)
	if not curse.is_empty():
		return curse
	if id == MYSTERY["id"]:
		return MYSTERY
	return find_active(id)
