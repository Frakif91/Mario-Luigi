@abstract
class_name EnemyBehavior extends Resource

var players : Dictionary[String, BrotherCB3]

## Référence vers l'instance Actions (manual_animations.gd) du combat en cours.
## Injectée par game.gd juste avant l'appel à attack(), pour réutiliser wait(),
## do_in_sec(), les sons, etc. sans dupliquer de code.
var actions : Actions

## Rempli par attack() : la cible réellement visée par cette attaque.
## game.gd le lit juste après avoir appelé attack() pour savoir qui doit se défendre.
var current_target : BrotherCB3

@abstract
func player_choosing_behavior() -> BrotherCB3

## Bouton que le joueur doit presser pour se défendre contre CETTE attaque.
## Réutilise Globals.ACTIONS_BLOCKS (JUMP ou HAMMER) plutôt qu'un nouvel enum,
## puisque ce sont les deux seules défenses possibles côté Mario & Luigi.
@abstract
func get_defense_type() -> Globals.ACTIONS_BLOCKS

## Choisit la cible (via player_choosing_behavior, à stocker dans current_target),
## joue l'animation d'attaque de `enemy`, et retourne les dégâts BRUTS
## (avant réduction par la défense du joueur).
@abstract
func attack(enemy) -> int