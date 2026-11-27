class_name GoombaBehavior extends EnemyBehavior

func player_choosing_behavior() -> BrotherCB3:
	var list_of_available_players : Array[BrotherCB3] = []
	for player in players:
		if players[player].is_alive():
			list_of_available_players.append(players[player])
	return list_of_available_players.pick_random()

func get_defense_type() -> Globals.ACTIONS_BLOCKS:
	# Un Goomba saute sur sa cible : ça s'esquive en sautant par-dessus au bon moment,
	# donc défense de type JUMP.
	return Globals.ACTIONS_BLOCKS.JUMP

func attack(enemy) -> int:
	current_target = player_choosing_behavior()

	# TODO : ta vraie anim de saut du Goomba vers current_target.position.
	#        Ton ancien stub `_jump_manual_animation(position, animated_sprite)`
	#        avait la bonne idée (jouer "jump" sur le sprite de l'ennemi) mais
	#        retournait un résultat de timing qui n'a pas sa place ici : la réussite/
	#        échec du timing, c'est le JOUEUR qui la détermine en se défendant,
	#        pas l'ennemi qui attaque. Cette fonction ne doit renvoyer QUE les
	#        dégâts bruts, à jouer l'anim d'approche du Goomba.
	(enemy as EnemyUnit).animated_sprite.play(&"jump")
	await actions.do_in_sec(func(): pass, [], 0.6)
	(enemy as EnemyUnit).animated_sprite.play(&"idle")

	return (enemy as EnemyUnit).stats.attack