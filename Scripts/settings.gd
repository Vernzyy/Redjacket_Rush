extends Node

signal colorblind_changed(enabled: bool)

var colorblind := false

func set_colorblind(enabled: bool) -> void:
	colorblind = enabled
	colorblind_changed.emit(enabled)
