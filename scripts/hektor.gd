
extends CharacterBody3D

var is_looking = true
var speed = 0.5

@onready var navigation_region = $"../map/NavigationRegion3D"
@onready var navigation_agent = $NavigationAgent3D


func _ready() -> void:
	randomize()
	await get_tree().physics_frame
	ai()

func ai():
	while is_looking:
		var random_point = NavigationServer3D.region_get_random_point(navigation_region.get_rid(), navigation_region.navigation_layers, true)
		print(random_point)
		navigation_agent.target_position = random_point

		while not navigation_agent.is_navigation_finished():
			await get_tree().physics_frame

		await get_tree().create_timer(randi_range(10, 25)).timeout


func _physics_process(delta: float) -> void:
	if navigation_agent.is_navigation_finished():
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	var next_point = navigation_agent.get_next_path_position()
	var direction = global_position.direction_to(next_point)

	direction.y = 0.0
	direction = direction.normalized()

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = 0.0

	move_and_slide()
