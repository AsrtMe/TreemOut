extends Area2D
@export_file("*.tscn") var target_scene: String = "res://TCNS/lvl_2d.tscn"

func _on_body_entered(body: Node2D) -> void:
	if body is Doni:
		get_tree().call_deferred(
			"change_scene_to_file",
			target_scene
		)
