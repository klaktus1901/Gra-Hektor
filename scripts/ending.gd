extends Node2D

var teksty = [
	"Ukciekłeś do piwnicy Hektora.",
	"Nie wiesz gdzie twój przyjaciel, czy jeszcze żyje.",
	"Nie wiesz, jak duża jest jego piwnica.",
	"Usłyszałeś za sobą trzask.",
	"On tu przyszedł...",
	"Hektor jest w piwnicy.",
	"Jak bardzo jesteś w stanie się poświęcić...",
	"Aby uratować swojego przyjaciela?",
]

@onready var label: Label = $Label

func _ready() -> void:
	MusicManager.action.volume = 0
	MusicManager.calm.volume = 0
	MusicManager.intense.volume = 0
	$AudioStreamPlayer.play()
	await pisz_teksty()
	await get_tree().create_timer(2.0).timeout
	label.text = "Brawo! Ukończyłeś Demo! Choć nie. Nie brawo. To jest zbyt proste na gratulacje, także nwm. Winszuje sukcesu."

func pisz_teksty() -> void:
	for tekst in teksty:
		label.text = ""
		for litera in tekst:
			label.text += litera
			await get_tree().create_timer(0.05).timeout
		await get_tree().create_timer(2.0).timeout
