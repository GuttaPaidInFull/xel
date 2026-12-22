-- XEL framework (https://github.com/xel-framework/xel). Copyright (c) the XEL authors. LGPL-3.0-or-later: see LICENSE.
-- Settings of xel_character. `restart xel_character` after a change. Players never receive this file.

Config = {
	locale = nil, -- nil: the language of xel_core. Or a table of Config.text below: "en", "fr"

	-- A new character whose look is "Your own face" (xel_core/config/models.luau) starts here.
	-- false: only staff open it, with /face.
	onCreate = true,

	-- true: everyone makes their own face. A new character can only choose "Your own face", and one that has another look comes
	-- here the next time it plays, once. false: only who chooses it.
	everyone = false,

	-- What a barber and a tattoo parlour change, and what each new piece costs (0: free). A part left out isn't offered there.
	-- Taking off is free. Open one with /place add barber <name>, or /place add tattoo <name>.
	shops = {
		barber = { hair = 40, haircolor = 30, brows = 10, browscolor = 10, beard = 20, beardcolor = 15, lips = 15, liner = 15, shadow = 15, blush = 15,
			nails = 25, toenails = 25 },
		tattoo = { tattooneck = 250, tattooleft = 300, tattooright = 300, tattoohandl = 150, tattoohandr = 150, tattoochest = 400, tattooback = 500,
			tattoolegl = 300, tattoolegr = 300 },
	},

	-- What people wear on duty, by job (xel_core/config/jobs.luau), man and woman: the part of the outfit and its piece, "hash" or
	-- "hash:state". It takes the place of their top, jacket, one-piece, trousers, shoes, gloves and hat; what it leaves out of
	-- top, trousers and shoes stays their own. Their own clothes are back off duty. {}: no uniforms.
	uniforms = {
		police = {
			m = { top = "24323a74", legs = "7714ce5e", shoes = "e928138c", belt = "03b49e0f" },
			f = { top = "91e61f50", legs = "70f67eb2", shoes = "1d5192cc", belt = "31b30392", vest = "cba8f54a" },
		},
	},

	drop = {}, -- pieces nobody may choose, by their hash: { ["c83bab95"] = true }
}

Config.text = {
	en = {
		title = "New character", ready = "Enter the city", keep = "Keep this face", old = "Your version of FasterMP can't make faces yet.",
		leave = "Leave", pay = "Pay {price}", bought = "Clothes", poor = "You don't have enough money.", saved = "It's you.", failed = "That didn't work. Try again in a moment.", command = "Opens the character screen for a player",
		face = "Face", skin = "Skin", hair = "Hair", haircolor = "Hair colour", brows = "Eyebrows", browscolor = "Eyebrow colour", beard = "Beard", beardcolor = "Beard colour",
		makeup = "Make-up", lips = "Lips", liner = "Eyeliner", shadow = "Eyeshadow", blush = "Blush", body = "Body", weight = "Weight", muscle = "Muscle", shoulders = "Shoulders", chest = "Chest", lift = "Chest height", belly = "Belly", arms = "Arms", forearms = "Forearms", hips = "Hips", butt = "Bottom", thighs = "Thighs", calves = "Calves",
		tattoos = "Tattoos", tattooneck = "Neck", tattooleft = "Left arm", tattooright = "Right arm", tattoohandl = "Left hand", tattoohandr = "Right hand", tattoochest = "Chest", tattooback = "Back", tattoolegl = "Left leg", tattoolegr = "Right leg",
		outfit = "Outfit", top = "Top", jacket = "Jacket", dress = "One-piece", legs = "Trousers", socks = "Socks", shoes = "Shoes", gloves = "Gloves",
		extras = "Extras", hat = "Hat", glasses = "Glasses", mask = "Mask", neck = "Necklace", piercing = "Piercing", watch = "Watch", bracelet = "Bracelet", ring = "Ring", nails = "Nails", toenails = "Toenails",
		barber = "Barber", barberPrompt = "Have your hair done", barberBought = "Barber",
		tattoo = "Tattoo parlour", tattooPrompt = "Get a tattoo", tattooBought = "Tattoos",
		uniform = "Put the uniform on or take it off", uniformOn = "In uniform.", uniformOff = "In your own clothes.",
		notOurs = "They can only do this for someone with a face of their own. Choose Change look in the list of characters.",
		page = {},
	},
	fr = {
		title = "Nouveau personnage", ready = "Entrer en ville", keep = "Garder ce visage", old = "Ta version de FasterMP ne sait pas encore faire de visages.",
		leave = "Sortir", pay = "Payer {price}", bought = "Vêtements", poor = "Tu n'as pas assez d'argent.", saved = "C'est bien toi.", failed = "Ça n'a pas marché. Réessaie dans un instant.", command = "Ouvre l'écran du personnage pour un joueur",
		face = "Visage", skin = "Peau", hair = "Cheveux", haircolor = "Couleur des cheveux", brows = "Sourcils", browscolor = "Couleur des sourcils", beard = "Barbe", beardcolor = "Couleur de la barbe",
		makeup = "Maquillage", lips = "Lèvres", liner = "Eye-liner", shadow = "Fard à paupières", blush = "Blush", body = "Corps", weight = "Poids", muscle = "Muscles", shoulders = "Épaules", chest = "Poitrine", lift = "Hauteur de poitrine", belly = "Ventre", arms = "Bras", forearms = "Avant-bras", hips = "Hanches", butt = "Fessier", thighs = "Cuisses", calves = "Mollets",
		tattoos = "Tatouages", tattooneck = "Cou", tattooleft = "Bras gauche", tattooright = "Bras droit", tattoohandl = "Main gauche", tattoohandr = "Main droite", tattoochest = "Torse", tattooback = "Dos", tattoolegl = "Jambe gauche", tattoolegr = "Jambe droite",
		outfit = "Tenue", top = "Haut", jacket = "Veste", dress = "Une pièce", legs = "Bas", socks = "Chaussettes", shoes = "Chaussures", gloves = "Gants",
		extras = "Accessoires", hat = "Chapeau", glasses = "Lunettes", mask = "Masque", neck = "Collier", piercing = "Piercing", watch = "Montre", bracelet = "Bracelet", ring = "Bague", nails = "Ongles", toenails = "Ongles des pieds",
		barber = "Coiffeur", barberPrompt = "Se faire coiffer", barberBought = "Coiffeur",
		tattoo = "Salon de tatouage", tattooPrompt = "Se faire tatouer", tattooBought = "Tatouages",
		uniform = "Mettre ou enlever l'uniforme", uniformOn = "En uniforme.", uniformOff = "Dans tes propres habits.",
		notOurs = "Il faut un visage à toi pour ça. Choisis Changer d'apparence dans la liste des personnages.",
		page = {
			all = "Tous", none = "Aucun", undo = "Annuler", random = "Au hasard", before = "Avant", turn = "Tourner", zoom = "Zoomer", drag = "Glisser", wheel = "Molette",
			shaping = "Le visage prend forme", coloring = "La couleur prend", step = "{n} sur {max}", variant = "Coloris", natural = "Naturel", less = "Moins", more = "Plus", tag_young = "Jeune", tag_adult = "Adulte", tag_old = "Âgé",
		},
	},
}
