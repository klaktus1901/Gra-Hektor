extends CharacterBody3D

var is_looking = true
var speed = 0.5
var turn_speed = 5.0
var chase = true

var is_walking = false

@onready var ray = $RayCast3D
@onready var navigation_region = $"../map/NavigationRegion3D"
@onready var navigation_agent = $NavigationAgent3D


func _ready() -> void:
	randomize()
	await get_tree().physics_frame
	ai()

func ai():
	while is_looking:
		var random_point = NavigationServer3D.region_get_random_point(navigation_region.get_rid(), navigation_region.navigation_layers, true)
		navigation_agent.target_position = random_point
		var time_limit = randf_range(15.0, 30.0)
		var elapsed = 0.0
		await get_tree().physics_frame
		while elapsed < time_limit and not navigation_agent.is_navigation_finished():
			await get_tree().physics_frame
			elapsed += get_physics_process_delta_time()
		if navigation_agent.is_navigation_finished():
			await get_tree().create_timer(randf_range(3.0, 6.0)).timeout

func _physics_process(delta: float) -> void:
	if navigation_agent.is_navigation_finished():
		velocity = Vector3.ZERO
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
