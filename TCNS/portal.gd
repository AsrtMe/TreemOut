extends Area2D
@export_file("*.tscn") var target_scene: String = "res://TCNS/lvl_2d.tscn"
@export var run_timer: Timer

func _on_body_entered(body: Node2D) -> void:
	if body is Doni:
		if body.state_machine.current_state.name == "Dead":
			return

		if run_timer:
			if run_timer.time_left <= 0:
				return
			GameData.time_left = run_timer.time_left
			run_timer.stop()
		else:
			GameData.time_left = GameData.time_limit

		get_tree().call_deferred(
			"change_scene_to_file",
			target_scene
		)
