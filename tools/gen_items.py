"""Icones des objets (une par objet de scripts/items/items.gd).

Lancer depuis la racine du projet : python tools/gen_items.py
Ecrit assets/sprites/items/<id>.png (pixel art, contour sombre automatique).
"""
from gen_pixel_art import from_ascii, rgba, save

# Couleurs partagees
WHITE, LILAC, GOLD, GOLD_D = rgba(250, 248, 255), rgba(196, 186, 236), rgba(255, 214, 96), rgba(206, 150, 60)
GREY, GREY_D, DARK, RED = rgba(176, 176, 196), rgba(116, 116, 140), rgba(40, 32, 52), rgba(226, 70, 84)
BROWN, SKIN, PURPLE, BLUE = rgba(168, 116, 70), rgba(244, 196, 160), rgba(150, 96, 206), rgba(110, 160, 240)

ICONS = {
    "plume_de_reve": ([
        "........WW", "......WWWw", ".....WWWw.", "....WWWw..", "...WWWw...",
        "..WWWw....", ".WWw......", "Ww........", "q.........",
    ], {"W": WHITE, "w": LILAC, "q": BROWN}),
    "sablier_fele": ([
        "GGGGGGGG", ".gSSSSg.", "..gSSg..", "...gS...", "...kg...", "..gssg..", ".gsSSSg.", "GGGGGGGG",
    ], {"G": BROWN, "g": rgba(200, 230, 255), "S": rgba(240, 210, 120), "s": rgba(160, 200, 230), "k": DARK}),
    "larme_de_crocodile": ([
        "...C...", "..CCC..", ".CCWCC.", ".CWCCC.", "CCCCCCC", "CCCCCCc", ".CCCCc.", "..ccc..",
    ], {"C": rgba(110, 210, 150), "W": WHITE, "c": rgba(50, 140, 90)}),
    "coup_de_barre": ([
        "..........RR", "........RRRr", "......RRRr..", "....RRRr....", "..RRRr......",
        "RRRr........", "rr..........", ".y.y.y......",
    ], {"R": PURPLE, "r": rgba(96, 56, 150), "y": GOLD}),
    "grelot_du_sommeil": ([
        "....k....", "...GGG...", "..GGWGG..", ".GGGWGGG.", ".GGGGGGG.", "GGGGGGGGG", "ggggggggg", "....k....",
    ], {"G": GOLD, "W": WHITE, "g": GOLD_D, "k": DARK}),
    "oeil_qui_traine": ([
        "..wwwwww..", ".wWWWWWWw.", "wWWBBBBWWw", "wWBBkkBBWw", "wWBBkkBBWw", ".wWBBBBWw.", "..wwwwww..", "....rr....",
    ], {"w": rgba(120, 90, 150), "W": WHITE, "B": BLUE, "k": DARK, "r": RED}),
    "croque_mort_au_chomage": ([
        "..KKKKKK..", "..KKKKKK..", "..KKKKKK..", "..PPPPPP..", "KKKKKKKKKK",
        "...SSSS...", "..SkSSkS..", "..SSSSSS..", "...SkkS...",
    ], {"K": rgba(44, 40, 56), "P": PURPLE, "S": WHITE, "k": DARK}),
    "pacte_dombre": ([
        ".PPPPPPPP.", "PppppppppP", ".pkkkkkkp.", ".pppppppp.", ".pkkkkkp..", ".pppppppp.", ".ppppRRp..", "PPPPPRRPPP",
    ], {"P": rgba(70, 50, 90), "p": rgba(120, 96, 140), "k": DARK, "R": RED}),
    "chaussons_de_velours": ([
        "......VVV...", "....VVVVVV..", "..VVVWWWVVV.", ".VVVVVVVVVVV", "VVVVVVVVVVVV", "ssssssssssss",
    ], {"V": rgba(150, 90, 190), "W": WHITE, "s": rgba(90, 60, 70)}),
    "oreiller_de_plumes": ([
        "W..........W", "WWWWWWWWWWWW", ".WWWWWWWWWW.", ".WWWwWWwWWW.", ".WWWWWWWWWW.", "WWWWWWWWWWWW", "W..........W",
    ], {"W": WHITE, "w": LILAC}),
    "doudou_protecteur": ([
        ".BB....BB.", "BbBBBBBBbB", ".BBBBBBBB.", ".BkBBBBkB.", ".BBBnnBBB.", "..BBBBBB..", ".BBBBBBBB.", "BBB.BB.BBB",
    ], {"B": rgba(196, 140, 96), "b": rgba(240, 170, 170), "k": DARK, "n": rgba(90, 60, 50)}),
    "cafe_serre": ([
        "..s.s....", "...s.s...", "WWWWWWW..", "WCCCCCWWW", "WCCCCCW.W", "WWWWWWWWW", ".WWWWW...", "ggggggggg",
    ], {"W": WHITE, "C": rgba(110, 66, 40), "s": GREY, "g": GREY_D}),
    "bras_de_morphee": ([
        "..........hh", "........hhhh", ".......Shhh.", ".....SSS....", "...SSS......", ".SSS........", "SS..........",
    ], {"S": rgba(90, 90, 170), "h": SKIN}),
    "coup_de_foudre": ([
        "....YYYY", "...YYYY.", "..YYYY..", ".YYYYYYY", "....YYY.", "...YYY..", "..YYY...", ".YY.....", "YY......",
    ], {"Y": rgba(255, 230, 90)}),
    "mouton_compteur": ([
        "..WWWW....", ".WWWWWWW..", "WWWWWWWWkk", "WWWWWWWWkK", ".WWWWWWWkk", "..k..k....",
    ], {"W": WHITE, "k": GREY_D, "K": DARK}),
    "veilleuse": ([
        "...YYY...", "..YYWYY..", "..YWWWY..", "..YYWYY..", "...YYY...", "....g....", "..ggggg..",
    ], {"Y": GOLD, "W": rgba(255, 250, 220), "g": GREY}),
    "ronflement_sonore": ([
        "ZZZZ......", "..Z.......", ".Z..zzz...", "ZZZZ..z...", ".....z..zz", "....zzz..z", "........z.", ".......zzz",
    ], {"Z": WHITE, "z": LILAC}),
    "somnambule": ([
        "...GG....", "..GGGG...", "..GGGGGGG", "..GGGG...", "..GGGG...", "..GG.GG..", ".GG...GG.",
    ], {"G": rgba(200, 210, 240)}),
    "couverture_lestee": ([
        "BBBBBBBBBBBB", "BbBbBbBbBbBB", "BBBBBBBBBBBB", "cccccccccccc",
        "BBBBBBBBBBBB", "BbBbBbBbBbBB", "BBBBBBBBBBBB", "cccccccccccc",
    ], {"B": BLUE, "b": rgba(70, 110, 200), "c": rgba(60, 80, 140)}),
    "marchand_de_sable": ([
        "...TT.....", "..TTTT....", "..kTTk..y.", ".SSSSSS...", "SSSSSSSS.y", "SSSySSSS..", "SSSSSSSS..", ".SSSSSS...",
    ], {"S": rgba(220, 190, 130), "T": BROWN, "k": DARK, "y": rgba(255, 245, 190)}),
    "berceuse_inversee": ([  # deux croches la tete en bas
        ".NN...NN.", "NNNN.NNNN", ".NNN..NNN", "..N....N.", "..N....N.", "..N....N.", "..NNNNNN.", "..NNNNNN.",
    ], {"N": PURPLE}),
    "reve_lucide": ([
        "..pppppp..", ".pWWWWWWp.", "pWWYYYYWWp", "pWYYWWYYWp", "pWWYYYYWWp", ".pWWWWWWp.", "..pppppp..",
    ], {"p": PURPLE, "W": WHITE, "Y": GOLD}),
    "cauchemar_apprivoise": ([
        "R........R", "RR.DDDD.RR", ".RDDDDDDR.", ".DDkDDkDD.", ".DDDDDDDD.", ".DDwDwDDD.", "..DDDDDD..", "..D....D..",
    ], {"D": rgba(90, 60, 130), "R": RED, "k": rgba(255, 230, 90), "w": WHITE}),
    "pile_rechargeable": ([
        "...gg...", ".GGGGGG.", ".GyyyyG.", ".GyyyyG.", ".GGGGGG.", ".GyyyyG.", ".GyyyyG.", ".GGGGGG.",
    ], {"g": GREY_D, "G": GREY, "y": rgba(120, 230, 120)}),
    "tisane_de_camomille": ([
        ".....YY..", "....YWWY.", "WWWWWYY..", "WttttW...", "WttttWWW.", "WttttW.W.", "WWWWWWWW.", ".gggggg..",
    ], {"Y": GOLD, "W": WHITE, "t": rgba(230, 180, 90), "g": GREY_D}),
    "poussiere_detoile": ([
        "..Y.......", ".YWY...y..", "..Y...yWy.", ".......y..", "...y......", "..yWy..Y..", "...y..YWY.", ".......Y..",
    ], {"Y": GOLD, "y": rgba(255, 190, 230), "W": WHITE}),
    "pyjama_en_soie": ([
        "PP.PPPP.PP", "PPPPWWPPPP", "PPPPWPPPPP", ".PPPWPPPP.", ".PPPWPPPP.", ".PPPWPPPP.", ".PPPPPPPP.",
    ], {"P": rgba(244, 170, 200), "W": WHITE}),
    "pyjama_a_epines": ([
        "k.k.k.k.k.", "PPkPPPPkPP", "PPPPWWPPPP", "kPPPWPPPPk", ".PPPWPPPP.", "kPPPWPPPPk", ".PPPPPPPP.",
    ], {"P": rgba(120, 170, 130), "W": WHITE, "k": DARK}),
    "miroir_de_poche": ([
        "..FFFF..", ".FMMMMF.", "FMWMMMMF", "FMMWMMMF", "FMMMMMMF", ".FMMMMF.", "..FFFF..", "...FF...", "...FF...",
    ], {"F": GOLD_D, "M": rgba(170, 210, 240), "W": WHITE}),
    "attrape_reves": ([
        "..RRRR..", ".R.W.WR.", "R.W.W.WR", "RW.WW.WR", ".RW..WR.", "..RRRR..", ".F..F..F", ".F..F..F",
    ], {"R": BROWN, "W": WHITE, "F": LILAC}),
    "billes_perdues": ([
        "..BB......", ".BWBB.....", ".BBBB.RR..", "..BB.RWRR.", ".....RRRR.", "..GG..RR..", ".GWGG.....", "..GG......",
    ], {"B": BLUE, "R": RED, "G": rgba(110, 210, 150), "W": WHITE}),
    "coeur_de_lune": ([
        ".RR...RR.", "RRRR.RRRR", "RRYYRRRRR", "RYYRRRRRR", ".YYRRRRR.", "..RRRRR..", "...RRR...", "....R....",
    ], {"R": RED, "Y": rgba(255, 240, 180)}),
    "reve_eveille": ([
        "W.......W", "WW..Y..WW", ".WWYYYWW.", "..YYWYY..", "YYYWWWYYY", "..YYYYY..", "..Y...Y..",
    ], {"W": WHITE, "Y": GOLD}),
    "etoile_du_berger": ([
        "....B....", "....B....", "...BWB...", "BBBWWWBBB", "..BWWWB..", "..BB.BB..", ".BB...BB.",
    ], {"B": rgba(150, 200, 255), "W": WHITE}),
    "sommeil_de_plomb": ([
        "...LL....", "..L..L...", ".LLLLLL..", "LLLLLLLL.", "LLlLLLLL.", "LLLLLLLL.", "llllllll.",
    ], {"L": GREY, "l": GREY_D}),
    "montre_a_gousset": ([
        "...GG...", "..G..G..", ".GGGGGG.", "GWWkWWWG", "GWWkWWWG", "GWWkkWWG", "GWWWWWWG", ".GGGGGG.",
    ], {"G": GOLD, "W": WHITE, "k": DARK}),
    # Rafale de plumes : objets de l'attaque speciale
    "plumier": ([
        "..W.W.W..", "..WwWwW..", "..WwWwW..", ".BBBBBBB.", ".BbbbbbB.", ".BbbbbbB.", ".BBBBBBB.",
    ], {"W": WHITE, "w": LILAC, "B": BROWN, "b": rgba(206, 156, 104)}),
    "plume_de_paon": ([
        "...GGG...", "..GBBBG..", "..GBYBG..", "..GBBBG..", "...GgG...", "....g....", "....g....", "....g....",
    ], {"G": rgba(70, 170, 130), "B": BLUE, "Y": GOLD, "g": rgba(50, 120, 90)}),
    "oreiller_eventre": ([
        "W.w....w.", ".PPPPPP..", "PPPPPPPP.", "PPpPPkPPW", "PPPPPPPP.", ".PPPPPP.w",
    ], {"P": LILAC, "p": PURPLE, "k": DARK, "W": WHITE, "w": WHITE}),
    "bouquet_final": ([
        "y..W..y", ".y.W.y.", "..WWW..", "WWWYWWW", "..WWW..", ".y.W.y.", "y..W..y",
    ], {"W": WHITE, "Y": GOLD, "y": GOLD_D}),
    # Styles d'attaque et objets qui changent la facon de jouer
    "aiguille_a_tricoter": ([
        ".........W", "........Wg", ".......Wg.", "......Wg..", ".....Wg...", "..RRWg....",
        ".RRRRr....", "RRrRRr....", "RRRRRr....", ".rrrr.....",
    ], {"W": WHITE, "g": GREY, "R": rgba(226, 110, 150), "r": rgba(170, 70, 110)}),
    "toupie": ([
        "....k....", "...RRR...", "..RYYYR..", ".RRRRRRR.", "BBBBBBBBB", ".BBBBBBB.", "..BBBBB..", "...BBB...", "....k....",
    ], {"k": DARK, "R": RED, "Y": GOLD, "B": BLUE}),
    "lance_pierre": ([
        "B.......B", "Bb.....bB", ".Bb...bB.", "..BbWbB..", "...BBB...", "....B....", "....B....", "....B....", "...BBB...",
    ], {"B": BROWN, "b": rgba(206, 156, 104), "W": WHITE}),
    "maillet_de_morphee": ([
        "PPPPPPP..", "PpPPPPP..", "PPPPPPP..", "PPPPPPP..", "...B.....", "...B.....", "...B.....", "...B.....", "...B.....",
    ], {"P": LILAC, "p": WHITE, "B": BROWN}),
    "pantoufles_fusees": ([
        "......PPP.", ".....PPPPP", "y...PPWPPP", "yY.PPPPPPP", "YyPPPPPPPP", "yYpppppppp", "y.........",
    ], {"P": PURPLE, "p": rgba(96, 56, 150), "W": WHITE, "Y": GOLD, "y": rgba(255, 140, 70)}),
    "moutons_gardiens": ([
        ".WWW......", "WWWWW.WWW.", "WkWWWWWWWW", ".WWWWWkWWW", ".k.k.WWWWW", "......k.k.",
    ], {"W": WHITE, "k": DARK}),
    # Objets a particularite (un de chaque rarete : combat, risque, regles de la nuit)
    "meche_de_bougie": ([  # une bougie allumee dans son bougeoir
        "....y.....", "...yYy....", "...YoY....", "....o.....", "...WWW....", "...WwW....", "...WwW....", "...WwW....", "..GGGGG...",
    ], {"y": rgba(255, 240, 150), "Y": GOLD, "o": rgba(255, 140, 60), "W": WHITE, "w": LILAC, "G": GOLD_D}),
    "berceau_a_bascule": ([  # un berceau de bois sur ses patins
        "BB........", "BbB.......", "BbbBBBBBB.", "BbWWWWWbB.", "BbbbbbbbB.", ".BBBBBBB..", "B.......B.", ".BBBBBBB..",
    ], {"B": BROWN, "b": rgba(214, 162, 110), "W": WHITE}),
    "ombre_du_reveur": ([  # la silhouette sombre du reveur, bonnet compris, aux yeux dores
        "....PP....", "...PPPPp..", "..PPPPPP..", "..PkPPkP..", "..PPPPPP..", "...PPPP...", "..PPPPPP..", ".PPPPPPPP.", ".PP.PP.PP.",
    ], {"P": rgba(70, 48, 110), "p": LILAC, "k": GOLD}),
    "comptine": ([  # deux croches liees
        "....NNNNNN", "....N....N", "....N....N", "..NNN..NNN", ".NNNN.NNNN", "..NN...NN.",
    ], {"N": BLUE}),
    "echarpe_de_grand_mere": ([  # une echarpe tricotee a rayures, ses franges
        "RRRRRRRR..", "rRrRrRrRR.", "RRRRRRRRR.", "......RRr.", "......rRR.", "......RRr.", ".....RrRR.", ".....y.y.y",
    ], {"R": RED, "r": rgba(150, 40, 60), "y": GOLD}),
    "tirelire_cochon": ([  # un cochon rose, une piece qui tombe dans la fente
        "......GG..", "......GG..", "..PPPPPP..", ".PPPkPPPPp", "PPPPPPPPPP", "PPPPPPPPPn", ".PPPPPPPP.", "..P.P.P.P.",
    ], {"P": rgba(246, 170, 190), "p": rgba(220, 120, 150), "k": DARK, "n": rgba(220, 120, 150), "G": GOLD}),
    "bocal_a_cauchemars": ([  # un bocal ferme, un tourbillon de cauchemar dedans
        "..GGGGGG..", "...WWWW...", "..W....W..", ".W.kkk..W.", ".W.k.kk.W.", ".W.kk.k.W.", ".W..kkk.W.", "..WWWWWW..",
    ], {"G": BROWN, "W": rgba(170, 210, 240), "k": PURPLE}),
    "fil_d_ariane": ([  # une pelote rouge et son fil qui file
        "..RRRR....", ".RrRRrR...", "RRrRRrRR..", "RrRRrRRr..", ".RRrRRR...", "..RRRR....", "....r.....", ".....rrrrr",
    ], {"R": RED, "r": rgba(150, 40, 60)}),
    "deja_vu": ([  # un cadran et la fleche qui revient en arriere
        "..LLLLL...", ".L.....L..", "L...k...L.", "L...k...L.", "L...kkk.L.", "L.......L.", ".L.....LA.", "..LLLLLAA.",
    ], {"L": LILAC, "k": DARK, "A": GOLD}),
    # Objets actifs
    "sept_ans_de_malheur": ([
        ".MMMMM..", "MMWMMk..", "MMMMk.M.", "MMMk.MMM", "MMk.MMWM", ".k.MMMM.",
    ], {"M": rgba(170, 210, 240), "W": WHITE, "k": DARK}),
    "mouchoir_usage": ([
        "..WWWW....", ".WWwWWWW..", "WWWWWwWWW.", "WwWWWWWWWW", ".WWWWwWWW.", "..WWWWW...",
    ], {"W": WHITE, "w": GREY}),
    "reveil_strident": ([
        "y.RR...RR.y", ".RRRGGGRRR.", "..GWWWWWG..", ".GWWWkWWWG.", ".GWWWkWWWG.",
        ".GWWWkkWWG.", "..GWWWWWG..", "y..GGGGG..y", "..G.....G..",
    ], {"R": RED, "G": rgba(200, 60, 70), "W": WHITE, "k": DARK, "y": GOLD}),
    "oreiller_volant": ([
        "W.........W", "WW.PPPPP.WW", ".WPPPPPPPW.", "..PPpPPpP..", "..PPPPPPP..", "...PPPPP...",
    ], {"W": WHITE, "P": LILAC, "p": PURPLE}),
    "tasse_de_cafe": ([
        "..s.s...", "...s.s..", ".MMMMMM.", ".MCCCCMMM", ".MCCCCM.M", ".MMMMMMMM", "..MMMM...",
    ], {"M": rgba(220, 120, 90), "C": rgba(110, 66, 40), "s": GREY}),
    # Objet mystere : butin cache (objet normal ou malediction) jusqu'a ce qu'on le prenne.
    "mystere": ([
        "..PPPPP..", ".PPWWWPP.", ".PW...WP.", "......WP.", ".....WP..", "....WP...", "....WP...", ".........", "....WP...",
    ], {"P": PURPLE, "W": LILAC}),
    # Maledictions (objets maudits deguises) : teintes sombres, une touche de rouge.
    "ombre_jumelle": ([
        ".KK...KK.", "KKKK.KKKK", "KRKK.KRKK", "KKKK.KKKK", ".KK...KK.", "KKKK.KKKK", "KKKK.KKKK", "K..K.K..K",
    ], {"K": rgba(56, 44, 72), "R": RED}),
    "coeur_fele": ([
        ".RR...RR.", "RRRR.RRRR", "RRRkRRRRR", "RRRRkRRRR", ".RRRkRRR.", "..RRkRR..", "...RRR...", "....R....",
    ], {"R": rgba(150, 40, 60), "k": DARK}),
    "cauchemar_tenace": ([
        "...KKKK...", ".KKKKKKKK.", "KKRKKKKRKK", "KKKKKKKKKK", "KKkkkkkkKK", "KKKKKKKKKK", ".KK.KK.KK.", "K..K..K..K",
    ], {"K": rgba(70, 40, 90), "R": RED, "k": WHITE}),
    "poches_trouees": ([
        "..BBBBBB..", ".B......B.", "BBBBBBBBBB", "BbbbbbbbbB", "Bbbbbbbbbb", "Bbbbbb..bB", "Bbbbb...bB", ".BBBB..BB.",
    ], {"B": rgba(110, 76, 50), "b": rgba(150, 108, 72)}),
    "pieds_de_plomb": ([
        "...gg...", "..g..g..", ".GGGGGG.", "GGGGGGGG", "GGgggGGG", "GGGGGGGG", "GGGGGGGG", ".gggggg.",
    ], {"G": GREY_D, "g": DARK}),
}

if __name__ == "__main__":
    for item_id, (rows, palette) in ICONS.items():
        save(from_ascii(rows, palette), "items", f"{item_id}.png")
    print(len(ICONS), "icones")
