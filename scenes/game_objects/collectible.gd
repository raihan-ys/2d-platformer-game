extends Area2D


@onready var game_manager: Node = %GameManager
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collected_sound: AudioStreamPlayer = $CollectedSound

func _on_body_entered(body: Node2D) -> void:
	if (body.name == "Player"):
		animated_sprite_2d.animation = "collected"
		collected_sound.play()
		await get_tree().create_timer(0.4).timeout
		queue_free()
		game_manager.add_point()
