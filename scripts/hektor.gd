extends CharacterBody3D

var is_looking = true
var speed = 0.5
var turn_speed = 5.0
var chase = false

var in_menu = false
var is_walking = false
var rooms_to_ping = null
var sound_priority = 0
var investigating_sound = false

var searching = false
var search_id = 0
var search_center = Vector3.ZERO
var search_radius = 6.0

@onready var ray = $RayCast3D
@onready var navigation_region = $"../map/NavigationRegion3D"
@onready var navigation_agent = $NavigationAgent3D


func _ready() -> void:
	randomize()
	await get_tree().create_timer(0.1).timeout
	if in_menu:
		return
	ai()

func ai():
	while is_looking:
		while investigating_sound:
			await get_tree().physics_frame
		var random_point = get_target_point()
		navigation_agent.target_position = random_point
		var time_limit = randf_range(15.0, 30.0)
		var elapsed = 0.0
		await get_tree().physics_frame
		while elapsed < time_limit and not navigation_agent.is_navigation_finished():
			await get_tree().physics_frame
			elapsed += get_physics_process_delta_time()
		if navigation_agent.is_navigation_finished():
			await get_tree().create_timer(randf_range(3.0, 6.0)).timeout

func get_target_point() -> Vector3:
	if rooms_to_ping != null and not rooms_to_ping.is_empty() and randf() < 0.25:
		return get_random_point_in_room(rooms_to_ping.pick_random())
	return NavigationServer3D.region_get_random_point(navigation_region.get_rid(), navigation_region.navigation_layers, true)

func hear_sound(sound_position: Vector3, priority: int) -> void:
	if in_menu or priority < sound_priority:
		return
	sound_priority = priority
	investigating_sound = true
	searching = false
	search_id += 1
	var map = navigation_agent.get_navigation_map()
	search_center = NavigationServer3D.map_get_closest_point(map, sound_position)
	navigation_agent.target_position = search_center
	if priority >= 3:
		if not chase:
			chase = true
			is_walking = false
		MusicManager.change_state("action")
	else:
		MusicManager.change_state("intense")

func search_area() -> void:
	searching = true
	search_id += 1
	var id = search_id
	var map = navigation_agent.get_navigation_map()
	for i in randi_range(2, 4):
		var offset = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * randf_range(2.0, search_radius)
		navigation_agent.target_position = NavigationServer3D.map_get_closest_point(map, search_center + offset)
		await get_tree().physics_frame
		if id != search_id:
			return
		var elapsed = 0.0
		while not navigation_agent.is_navigation_finished() and elapsed < 8.0:
			await get_tree().physics_frame
			if id != search_id:
				return
			elapsed += get_physics_process_delta_time()
		# rozglądanie się w miejscu
		create_tween().tween_property(self, "rotation:y", rotation.y + randf_range(-PI, PI), 1.5)
		await get_tree().create_timer(randf_range(1.5, 3.0)).timeout
		if id != search_id:
			return
	searching = false
	end_sound_investigation()

func end_sound_investigation() -> void:
	investigating_sound = false
	sound_priority = 0
	if chase:
		chase = false
		is_walking = false
	MusicManager.change_state("calm")

func get_random_point_in_room(room: Area3D) -> Vector3:
	var map = navigation_agent.get_navigation_map()
	for child in room.get_children():
		if child is CollisionShape3D and child.shape is BoxShape3D:
			var half: Vector3 = child.shape.size / 2.0
			for i in 30:
				var local_point = Vector3(
					randf_range(-half.x, half.x),
					randf_range(-half.y, half.y),
					randf_range(-half.z, half.z)
				)
				var nav_point = NavigationServer3D.map_get_closest_point(map, child.to_global(local_point))
				var l = child.to_local(nav_point)
				if abs(l.x) <= half.x and abs(l.y) <= half.y and abs(l.z) <= half.z:
					return nav_point
	return NavigationServer3D.region_get_random_point(navigation_region.get_rid(), navigation_region.navigation_layers, true)

func _physics_process(delta: float) -> void:
	if navigation_agent.is_navigation_finished():
		velocity = Vector3.ZERO
		if investigating_sound:
			end_sound_investigation()
	else:
		var next_point = navigation_agent.get_next_path_position()
		var direction = global_position.direction_to(next_point)
		direction.y = 0.0
		direction = direction.normalized()

		velocity = direction * speed

		if direction.length() > 0.01:
			var target_angle = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)

	var collider = ray.get_collider()
	if collider is Door and !collider.open:
		collider.open_door()
	move_and_slide()

	if velocity.is_zero_approx():
		if is_walking:
			is_walking = false
			$AnimationPlayer.play("walk")
			$AnimationPlayer.stop()
	elif !is_walking and !chase:
		is_walking = true
		speed = 0.5
		$AnimationPlayer.speed_scale = 0.3
		$AnimationPlayer.play("walk")
	elif !is_walking and chase:
		is_walking = true
		speed = 1.25
		$AnimationPlayer.speed_scale = 0.7
		$AnimationPlayer.play("chase")
	if investigating_sound and not searching:
		search_area()
