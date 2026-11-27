extends Node

#region Signals
@warning_ignore("unused_signal")
signal item_have_been_choosed
@warning_ignore("unused_signal")
signal eat_inventory_item(tex : Texture2D, _item : Item_Quantity)
@warning_ignore("unused_signal")
signal finish_eating
@warning_ignore("unused_signal")
signal heal_mario(hp : int)
@warning_ignore("unused_signal")
signal hurt_mario(damage : int)
#endregion


#region Combat Actions / State
#From Chooseblocks -> ["HAMMER","BROS.","FLEE","ITEM","JUMP"]
enum ACTIONS_BLOCKS {NONE = -1, HAMMER, JUMP, ITEM, FLEE, BROS}
var cur_action : ACTIONS_BLOCKS

var cur_brother : BrotherCB3
var RPG = RPG_System.new()

## État de la machine à états de combat, piloté par TurnManager + game.gd.
## Étendu avec ENEMY_TELEGRAPH / PLAYER_DEFENDING pour le flux de défense
## (Jump ou Hammer selon l'attaque, cf. manual_animations.gd:defend_check
## et double_jump_attack).
class RPG_System:
	enum combat_turn {
		PLAYER_CHOOSING, PLAYER_MENU, PLAYER_SELECTING, PLAYER_ACTION,
		ENEMY_TELEGRAPH,  # L'ennemi charge/feinte son attaque
		PLAYER_DEFENDING, # Fenêtre de timing où le joueur peut défendre
		ENEMY_ACTION,
		INTERRUPTION
	}
	var combat_state : combat_turn = combat_turn.PLAYER_CHOOSING
#endregion


#region Bros & Inventory
var Bros : Dictionary
var is_itemlist_opened : bool = false
var chooseblocks_visible = true

class Inventory:
	pass

var default_empty_texture = preload("res://Godot/Assets/placeholder.tres")
#endregion


#region Misc Constants
var trans_ready_time = 1

const DIRECTION : Dictionary = {UP = &"N", DOWN = &"S", LEFT = &"W", RIGHT = &"E",
								UPLEFT = &"NW", UPRIGHT = &"NE", DOWNLEFT = &"SW", DOWNRIGHT = &"SE"}
#endregion


#region Lifecycle
func _ready():
	var mario_inst : Brother = CharacterDefaultStats.new().create_character(CharacterDefaultStats.available.MARIO)
	var luigi_inst : Brother = CharacterDefaultStats.new().create_character(CharacterDefaultStats.available.LUIGI)

	Bros.merge({"Mario" = mario_inst, "Luigi" = luigi_inst})
	print("Bros :", Bros)
#endregion


#region Utility
func wait(seconds : float):
	await get_tree().create_timer(seconds).timeout

func next_frame():
	await get_tree().create_timer(0).timeout
#endregion


#region Damage Formula
static var attack_constants = {
	"Jump" : {
		"OK" = 1.00,
		"GOOD" = 1.5,
		"GREAT" = 1.75,
		"EXCELLENT" = 2.0
	},
	"Hammer" : {
		"OK" = 1.00,
		"GOOD" = 1.5,
		"GREAT" = 1.75,
		"EXCELLENT" = 2.0
	}
}

## Comme dans Partners in Time, la formule est simple :
## Dégâts = (Attaque du frappeur * Niveau du frappeur / Défense du défenseur) * Constante d'attaque
## Un coup Chanceux/Critique vaut 1.5x un coup normal.
##
## NOTE : cette fonction n'était pas encore appelée nulle part (calulate_damage()
## était vide, ce qui empêchait Globals de compiler). Je l'ai implémentée avec la
## formule que tu avais déjà commentée, et renommée sans la faute de frappe
## (calulate_damage -> calculate_damage). Aucun appelant existant à casser.
func calculate_damage(attacker_power : int, attacker_level : int, defender_defense : int, attack_constant : float = 1.0, is_critical : bool = false) -> int:
	var raw_damage : float = (float(attacker_power) * attacker_level) / maxf(1.0, defender_defense) * attack_constant
	if is_critical:
		raw_damage *= 1.5
	return maxi(1, roundi(raw_damage))
#endregion