extends Door

var open = false
var can_open = true
var blocked = false

func open_door(player, fast = false):
	if can_open:
		if blocked:
			if player != null:
				if player.main_door_key:
					blocked = false
					open_door(player, fast)
					return
				else:
					player.show_info("Drzwi są zamknięte")
					return
		can_open = false
		if fast:
			$"../AnimationPlayer".speed_scale = 3.0
		else:
			$"../AnimationPlayer".speed_scale = 1.0
		if !open:
			$"../AnimationPlayer".play("open")
		else:
			$"../AnimationPlayer".play_backwards("open")
		open = !open
		await get_tree().create_timer(1.5).timeout
		$"../AnimationPlayer".speed_scale = 1.0
		can_open = true
