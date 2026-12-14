extends Node2D

var states = {
	"calm": true,
	"intense": false,
	"action": false,
}

@onready var calm: FmodEventEmitter2D = $calm
@onready var intense: FmodEventEmitter2D = $intense
@onready var action: FmodEventEmitter2D = $action

var start = false
var fade_ids = {}
var end = false

func _ready() -> void:
	calm.volume = 0.0
	intense.volume = 0.0
	action.volume = 0.0
	update_music()
	Console.add_command("change_state", change_state_console, ["state"])

func start_soundtrack():
	if !start:
		calm.play()
		intense.play()
		action.play()
		calm.volume = 1.0
		start = true

func end_soundtrack():
	end = true
	music_transition(update_music(), false)

func change_state_console(state):
	start_soundtrack()
	match int(state):
		1: change_state("calm")
		2: change_state("intense")
		3: change_state("action")

func change_state(state):
	if end:
		return
	start_soundtrack()
	if states.get(str(state), false):
		return
	music_transition(update_music(), false)
	for i in states.keys():
		states[i] = false
	states[str(state)] = true
	music_transition(update_music(), true)

func music_transition(event, louder):
	var id = (fade_ids.get(event, 0) as int) + 1
	fade_ids[event] = id
	if !louder:
		while event.volume > 0:
			event.volume -= 0.01
			await get_tree().create_timer(0.05).timeout
			if fade_ids[event] != id:
				return
		event.volume = 0
	else:
		while event.volume < 1:
			if end:
				event.volume = 0
				break
			event.volume += 0.01
			await get_tree().create_timer(0.05).timeout
			if fade_ids[event] != id:
				return
		event.volume = 1

func update_music():
	if states["calm"]:
		return calm
	elif states["intense"]:
		return intense
	elif states["action"]:
		return action
