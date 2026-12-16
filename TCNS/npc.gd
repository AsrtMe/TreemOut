extends Area2D

var player: Doni
var dialogue_active := false
var current_line := 0

@onready var interact_label: Label = $InteractLabel
@onready var dialogue_label: Label = $DialogueLabel

var tutorial_lines: Array[String] = [
	"Эй, девчонка! Погоди-ка!",
	"Я Джонатур Бронзобордый, мастер пивоварения!",
	"И... по совместительству виновник небольшой катастрофы.",
	"Мы с Братаном решили сварить самое убойное пиво в мире.",
	"Ну... с убойностью слегка переборщили.",
	"Одной бочки хватило, чтобы отравить воздух во всей округе!",
	"Теперь там и пары секунд не протянешь.",
	"Мне нужно, чтобы ты поднялась наверх и заткнула эту проклятую бочку!",
	"Видишь тот автомат? Сам собрал!",
	"Он поможет тебе дольше продержаться в отравленном воздухе.",
	"Правда, сколько времени он добавит... даже я не знаю.",
	"И работает эта железяка исключительно на золоте.",
	"Благо мои братья так быстро удирали, что растеряли все свои монеты.",
	"Собирай их, крути автомат и пробуй снова!",
	"И ради всего святого...",
	"НЕ ПРОБУЙ ПИВО!"
]

var random_lines: Array[String] = [
	"Ну что, уже заткнула? А, вижу, что нет.",
	"Я ведь говорил им, что десять мешков хмеля хватит...",
	"Технически рецепт удался.",
	"Моя борода и то дольше тебя продержалась бы!",
	"Не смотри так на автомат. Он почти безопасен.",
	"Золото возврату не подлежит!",
	"Хорошее пиво должно сбивать с ног. Но мы явно перестарались.",
	"Чего стоим? Бочка сама себя не заткнёт!"
]

func _ready() -> void:
	interact_label.hide()
	dialogue_label.hide()

func _on_body_entered(body: Node2D) -> void:
	if body is Doni:
		player = body

		if not GameData.tutorial_completed:
			dialogue_active = true
			current_line = 0
			player.start_dialogue()
			dialogue_label.text = tutorial_lines[current_line]
			dialogue_label.show()
		else:
			interact_label.show()

func _unhandled_input(event: InputEvent) -> void:
	if player == null:
		return

	if event.is_action_pressed("gamble"):
		get_viewport().set_input_as_handled()

		if dialogue_active:
			next_line()
		else:
			start_random_dialogue()
			
func next_line() -> void:
	if GameData.tutorial_completed:
		finish_dialogue()
		return

	current_line += 1

	if current_line < tutorial_lines.size():
		dialogue_label.text = tutorial_lines[current_line]
	else:
		GameData.tutorial_completed = true
		finish_dialogue()

func finish_dialogue() -> void:
	dialogue_active = false
	dialogue_label.hide()
	interact_label.show()
	player.end_dialogue()
	
func start_random_dialogue() -> void:
	dialogue_active = true
	interact_label.hide()
	player.start_dialogue()

	dialogue_label.text = random_lines.pick_random()
	dialogue_label.show()
	
func _on_body_exited(body: Node2D) -> void:
	if body == player:
		if dialogue_active:
			finish_dialogue()

		interact_label.hide()
		player = null
