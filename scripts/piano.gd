extends Item

var can_use = true

func use():
	if can_use:
		$AudioStreamPlayer3D.play()
		can_use = false
		await get_tree().create_timer(15.0).timeout
		can_use = true
