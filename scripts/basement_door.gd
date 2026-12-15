extends Door

var open = false
var can_open = true
var blocked = true

func open_door(player, fast = false):
	if can_open:
		if blocked:
			if player != null:
				if player.basement_key:
					blocked = false
					get_tree().change_scene_to_file("res://scenes/ending.tscn")
					return
				else:
					player.show_info("Drzwi są zamknięte")
					return
