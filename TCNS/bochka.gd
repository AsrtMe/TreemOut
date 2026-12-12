extends Area2D
@export var victory_texture: Texture2D

func _on_body_entered(body: Node2D) -> void:
	if body is Doni:
		if body.state_machine.current_state.name == "Dead":
			return

		$Sprite2D.texture = victory_texture
		body.win()
