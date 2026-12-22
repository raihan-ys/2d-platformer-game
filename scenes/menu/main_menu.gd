extends Node

@onready var click_sound: AudioStreamPlayer = $AudioStreamPlayer

func _on_level_1_pressed() -> void:
	click_sound.play()
	get_tree().change_scene_to_file("res://scenes/levels/level1.tscn")

func _on_level_2_pressed() -> void:
	click_sound.play()
	get_tree().change_scene_to_file("res://scenes/levels/level2.tscn")

func _on_level_3_pressed() -> void:
	click_sound.play()
	get_tree().change_scene_to_file("res://scenes/levels/level3.tscn")
