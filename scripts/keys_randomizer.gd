extends Node3D

@onready var basement_keys = [$BasementKey, $BasementKey2, $BasementKey3]
@onready var main_door_keys = [$MainDoorKey, $MainDoorKey2, $MainDoorKey3]

func _ready() -> void:
	randomize_keys(basement_keys)
	randomize_keys(main_door_keys)
	hide_all_keys(basement_keys)
	hide_all_keys(main_door_keys)

func randomize_keys(table: Array) -> void:
	var random_index = randi_range(0, table.size() - 1)
	table[random_index] = null

func hide_all_keys(table: Array) -> void:
	for i in table:
		if i == null:
			continue
		i.queue_free()
