extends Node
const PIXELS_PER_METER: float = 20.0

var coins: int = 0
var time_limit: float = 5.0
var best_height: int = 0
var deaths: int = 0
var rolls: int = 0
var start_time: int = 0
var completion_time: int = 0
var time_left: float = 0.0
var tutorial_completed: bool = false

func pixels_to_meters(pixels: float) -> float:
	return pixels / PIXELS_PER_METER

func start_game() -> void:
	deaths = 0
	rolls = 0
	start_time = Time.get_ticks_msec()
	completion_time = 0
