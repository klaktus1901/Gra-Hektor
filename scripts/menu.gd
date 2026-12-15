extends Node3D

var lightning_sounds = [preload("res://sfx/lightning1.mp3"), preload("res://sfx/lightning2.mp3")]

func _ready() -> void:
	$CharacterBody3D.in_menu = true
	$GPUParticles3D.emitting = true
	$AnimationPlayer.play("intro")
	$"map/outside home/meshs/Door1/AnimatableBody3D".open_door(null)
	await get_tree().create_timer(8.0).timeout
	spawn_lightning(true)
	await get_tree().create_timer(8.0).timeout
	$przyciski.show()
	for i in $przyciski.get_children():
		if i is StaticBody3D:
			i.collision_layer = 1
			i.collision_mask = 1
	$CharacterBody3D.hide()
	while true:
		await get_tree().create_timer(randi_range(15, 60)).timeout
		spawn_lightning(false)

func spawn_lightning(first):
	var lightning_sound = AudioStreamPlayer3D.new()
	var lightning_light = OmniLight3D.new()
	lightning_light.omni_range = 200
	lightning_light.light_energy = 4.0
	lightning_light.shadow_enabled = true
	lightning_sound.stream = lightning_sounds.pick_random()
	lightning_sound.max_distance = 200
	get_tree().current_scene.add_child(lightning_sound)
	get_tree().current_scene.add_child(lightning_light)
	if !first:
		lightning_light.position = Vector3(randi_range(-100, 100), randi_range(30, 70), randi_range(-100, 100))
	else:
		lightning_light.position = Vector3(0, 10, randi_range(20, 50))
	print(lightning_light.position)
	lightning_sound.position = lightning_light.position
	lightning_sound.volume_db = 80
	lightning_sound.play()
	while lightning_light.light_energy > 0:
		lightning_light.light_energy -= 0.015
		await get_tree().create_timer(0.015).timeout
	await get_tree().create_timer(13.0).timeout
	lightning_light.queue_free()
	lightning_sound.queue_free()

func _on_button_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("lpm"):
		$AnimationPlayer.play("play")
		await get_tree().create_timer(3.0).timeout
		get_tree().change_scene_to_file("res://scenes/house.scn")


func _on_button_3_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("lpm"):
		$AnimationPlayer.play("music")


func _on_intro_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("lpm"):
		$AudioStreamPlayer3D.stream = preload("res://soundtracks/hektor piano.mp3")
		$AudioStreamPlayer3D.play()


func _on_piwnica_1_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("lpm"):
		$AudioStreamPlayer3D.stream = preload("res://soundtracks/basement_1 (not bank).mp3")
		$AudioStreamPlayer3D.play()


func _on_piwnica_3_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("lpm"):
		$AudioStreamPlayer3D.stream = preload("res://soundtracks/basement_3 (not bank).mp3")
		$AudioStreamPlayer3D.play()


func _on_wroc_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_action_pressed("lpm"):
		$AnimationPlayer.play_backwards("music")
