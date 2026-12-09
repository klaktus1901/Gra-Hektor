extends Door

var open = false
var can_open = true

func open_door(fast = false):
	if can_open:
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
		can_open = true
