extends Item
class_name Key

@export var player_variable_name = ""

func use(player):
	player.set(player_variable_name, true)
	hide()
	collision_layer = 0
	collision_mask = 0
	if player_variable_name == "basement_key":
		player.show_info("Znalazłeś klucz od piwnicy")
	if player_variable_name == "main_door_key":
		player.show_info("Znalazłeś klucz od drzwi głównych")
