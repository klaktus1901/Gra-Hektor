extends Node2D

var states = {
	"calm": true,
	"intense": false,
	"action": false,
}

@onready var calm: FmodEventEmitter2D = $calm
@onready var intense: FmodEventEmitter2D = $intense
@onready var action: FmodEventEmitter2D = $action

func _ready() -> void:
	update_music()
	calm.play()
	intense.play()
	action.play()
	Console.add_command("change_state", change_state_console, ["state"])

func change_state_console(state):
	match int(state):
		1: change_state(calm)
		2: change_state(intense)
		3: change_state(action)

func change_state(state):
	music_transition(update_music(), false)
	for i in states.keys():
		i = false
	states[str(state)] = true
	music_transition(update_music(), true)

func music_transition(event, louder):
	if !louder:
		while event.volume > 0:
			event.volume -= 0.01
			await get_tree().create_timer(0.05).timeout
	else:
		while event.volume < 1:
			event.volume += 0.01
			await get_tree().create_timer(0.05).timeout

func update_music():
	calm.volume = 0.0
	intense.volume = 0.0
	action.volume = 0.0
	if states["calm"]:
		#calm.volume = 1.0
		return calm
	elif states["intense"]:
		#intense.volume = 1.0
		return intense
	elif states["action"]:
		#action.volume = 1.0
		return action
