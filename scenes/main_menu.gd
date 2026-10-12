
extends Control

@onready var start_button: Button = $MenuContainer/StartButton
@onready var credits_button: Button = $MenuContainer/CreditsButton
@onready var settings_button: Button = $SettingsButton

@onready var credits_panel: PanelContainer = $CreditsPanel
@onready var credits_back_button: Button = $CreditsPanel/VBoxContainer/BackButton

@onready var settings_panel: PanelContainer = $SettingsPanel
@onready var settings_back_button: Button = $SettingsPanel/SettingsVBox/SettingsBackButton

@onready var music_slider: HSlider = $SettingsPanel/SettingsVBox/MusicSlider
@onready var sfx_slider: HSlider = $SettingsPanel/SettingsVBox/SfxSlider


func _ready() -> void:
	credits_panel.hide()
	settings_panel.hide()

	start_button.pressed.connect(_on_start_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	settings_button.pressed.connect(_on_settings_pressed)

	credits_back_button.pressed.connect(_on_credits_back_pressed)
	settings_back_button.pressed.connect(_on_settings_back_pressed)

	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)


func _on_start_pressed() -> void:
	print("Iniciando Guardião da Amazônia!")
	# Futuramente carregaremos a cena principal.


func _on_credits_pressed() -> void:
	credits_panel.show()
	settings_panel.hide()


func _on_settings_pressed() -> void:
	settings_panel.show()
	credits_panel.hide()


func _on_credits_back_pressed() -> void:
	credits_panel.hide()


func _on_settings_back_pressed() -> void:
	settings_panel.hide()


func _on_music_changed(value: float) -> void:
	_set_bus_volume("Music", value)


func _on_sfx_changed(value: float) -> void:
	_set_bus_volume("SFX", value)


func _set_bus_volume(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Barramento de áudio não encontrado: " + bus_name)
		return

	var volume := linear_to_db(maxf(value / 100.0, 0.0001))
	AudioServer.set_bus_volume_db(bus_index, volume)
	AudioServer.set_bus_mute(bus_index, value <= 0.0)
