class_name SoundSource
extends AudioStreamPlayer3D

signal heard_by(listener: Node3D, sound_position: Vector3, priority: int)

@export var priority: int = 1
@export_flags_3d_physics var detect_mask: int = 1 # warstwa, na której jest Hektor
@export var fallback_radius: float = 20.0 # gdy max_distance = 0 (bez limitu)

var _area: Area3D
var _sphere: SphereShape3D

func _ready() -> void:
	_area = Area3D.new()
	_area.collision_layer = 0
	_area.collision_mask = detect_mask
	_area.monitorable = false

	_sphere = SphereShape3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = _sphere

	_area.add_child(shape)
	add_child(_area)
	_update_area()

func _update_area() -> void:
	_sphere.radius = max_distance if max_distance > 0.0 else fallback_radius

func play_sound(from_position: float = 0.0) -> void:
	_update_area()
	play(from_position)
	await get_tree().physics_frame
	for body in _area.get_overlapping_bodies():
		if body.has_method("hear_sound"):
			heard_by.emit(body, global_position, priority)
			body.hear_sound(global_position, priority, self)
