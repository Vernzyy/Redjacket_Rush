extends Control

@onready var color_blind_btn: TextureButton = $"SettingWindow/Color Blind -nappi"
@onready var audio_slider: HSlider = $"SettingWindow/VBoxContainer/Audio-taustakuva/Audio-liukusäädin"
@onready var music_slider: HSlider = $"SettingWindow/VBoxContainer/Music-taustakuva/Music-liukusäädin"
@onready var quit_btn: TextureButton = $SettingWindow/VBoxContainer/Quit

var audio_bus_idx: int
var music_bus_idx: int


func _ready() -> void:
	color_blind_btn.set_pressed_no_signal(Settings.colorblind)
	# Haetaan oikeat ääniväylät ("Audio" ja "Music")
	audio_bus_idx = AudioServer.get_bus_index("Audio")
	music_bus_idx = AudioServer.get_bus_index("Music")
	
	# Asetetaan liukusäätimet vastaamaan nykyistä äänenvoimakkuutta
	if audio_bus_idx != -1:
		audio_slider.value = db_to_linear(AudioServer.get_bus_volume_db(audio_bus_idx))
	if music_bus_idx != -1:
		music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(music_bus_idx))
	
	# Yhdistetään signaalit
	color_blind_btn.toggled.connect(_on_color_blind_toggled)
	audio_slider.value_changed.connect(_on_audio_changed)
	music_slider.value_changed.connect(_on_music_changed)
	quit_btn.pressed.connect(_on_quit_pressed)

func _on_color_blind_toggled(toggled_on: bool) -> void:
	Settings.set_colorblind(toggled_on)
	print("Color blind mode päällä: ", toggled_on)
	

func _on_audio_changed(value: float) -> void:
	if audio_bus_idx != -1:
		AudioServer.set_bus_volume_db(audio_bus_idx, linear_to_db(value))
		AudioServer.set_bus_mute(audio_bus_idx, value < 0.01)

func _on_music_changed(value: float) -> void:
	if music_bus_idx != -1:
		AudioServer.set_bus_volume_db(music_bus_idx, linear_to_db(value))
		AudioServer.set_bus_mute(music_bus_idx, value < 0.01)

func _on_quit_pressed() -> void:
	hide()

func _on_setting_button_pressed() -> void:
	show()
