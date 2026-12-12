extends CanvasLayer

@onready var time_label: Label = $CenterContainer/VBoxContainer/TimeLabel
@onready var deaths_label: Label = $CenterContainer/VBoxContainer/DeathsLabel
@onready var rolls_label: Label = $CenterContainer/VBoxContainer/RollsLabel

func _ready() -> void:
	hide()

func show_results() -> void:
	var total_seconds := floori(GameData.completion_time / 1000.0)
	var minutes := floori(total_seconds / 60.0)
	var seconds := total_seconds % 60

	time_label.text = "Время прохождения: %02d:%02d" % [minutes, seconds]
	deaths_label.text = "Количество смертей: %d" % GameData.deaths
	rolls_label.text = "Количество круток: %d" % GameData.rolls

	show()

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://TCNS/main_menu.tscn")

func _on_doni_won() -> void:
	show_results()
