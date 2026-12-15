extends Item

var can_use = true

func use(player):
	if can_use:
		$SoundSource3D.play_sound()
		can_use = false
		await get_tree().create_timer(15.0).timeout
		can_use = true
