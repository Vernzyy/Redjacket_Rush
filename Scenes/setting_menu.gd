extends Control

@onready var color_blind_btn: TextureButton = $"SettingWindow/VBoxContainer/Color Blind -nappi"
@onready var audio_slider: HSlider = $"SettingWindow/VBoxContainer/Audio-taustakuva/Audio-liukusäädin"
@onready var music_slider: HSlider = $"SettingWindow/VBoxContainer/Music-taustakuva/Music-liukusäädin"
@onready var quit_btn: TextureButton = $SettingWindow/VBoxContainer/Quit

var master_bus_idx: int
var music_bus_idx: int

func _ready() -> void:
	# Haetaan ääniväylät
	master_bus_idx = AudioServer.get_bus_index("Master")
	music_bus_idx = AudioServer.get_bus_index("Music")
	
	# Yhdistetään napit ja liukusäätimet koodiin
	color_blind_btn.toggled.connect(_on_color_blind_toggled)
	audio_slider.value_changed.connect(_on_audio_changed)
	music_slider.value_changed.connect(_on_music_changed)
	quit_btn.pressed.connect(_on_quit_pressed)

func _on_color_blind_toggled(toggled_on: bool) -> void:
	# Tähän lisätään myöhemmin värisokeustilan logiikka
	print("Color blind mode päällä: ", toggled_on)

func _on_audio_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(master_bus_idx, linear_to_db(value))
	AudioServer.set_bus_mute(master_bus_idx, value == 0.0)

func _on_music_changed(value: float) -> void:
	if music_bus_idx != -1:
		AudioServer.set_bus_volume_db(music_bus_idx, linear_to_db(value))
		AudioServer.set_bus_mute(music_bus_idx, value == 0.0)

func _on_quit_pressed() -> void:
	hide() # Piilottaa asetusvalikon, kun Quit-nappia painetaan


func _on_setting_button_pressed() -> void:
	show()
