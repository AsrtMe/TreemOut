extends State

@export var player: Doni

func Enter() -> void:
	player.velocity = Vector2.ZERO
	GameData.completion_time = Time.get_ticks_msec() - GameData.start_time
	player.won.emit()
	print("Победа!")
