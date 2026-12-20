extends Node
## Звуки живут между сценами. Игровые узлы и их коллизии остаются без изменений.

const MENU := "res://TCNS/main_menu.tscn"
const HUB := "res://TCNS/hub.tscn"
const COURSE := "res://TCNS/lvl_2d.tscn"
const CAVE := "res://TCNS/lvl_3.tscn"
const STEP_DISTANCE := 140.0

var _scene_path := ""
var _player: Doni
var _grounded := false
var _has_landed := false
var _has_bonus := false
var _step_distance := 0.0
var _last_coin_frame := -1
var _death_frame := -1


func _ready() -> void:
	# После физики Дони. Загружаем записи только в запущенной игре.
	process_physics_priority = 100
	var sounds: PackedScene = load("res://audio/Sounds.tscn")
	add_child(sounds.instantiate())
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node.get_parent() == get_tree().root:
		_enter_scene(node.scene_file_path)
	if node is Doni:
		_player = node
		_grounded = false
		_has_landed = false
		_has_bonus = false
		_step_distance = 0.0
		node.died.connect(_on_death)
		node.won.connect(_on_victory)
	elif node is Area2D:
		match node.scene_file_path:
			"res://TCNS/coin.tscn":
				var sprite := node.get_node("AnimatedSprite2D") as AnimatedSprite2D
				sprite.animation_changed.connect(_on_coin.bind(sprite))
			"res://TCNS/bonus_area.tscn":
				node.body_entered.connect(_on_bonus)
			"res://TCNS/spikes.tscn":
				node.body_entered.connect(_on_spikes)
	elif node is Button:
		node.mouse_entered.connect(_on_hover)
		if node.name == &"PlayButton":
			node.pressed.connect(_on_start)


# Озвучиваем состоявшийся переход, даже если предыдущая сцена уже выгружена.
func _enter_scene(path: String) -> void:
	if _scene_path == CAVE:
		$Sounds/Cave.stop()
	if path == CAVE:
		$Sounds/Cave.play()
	if (path == COURSE and _scene_path == HUB) or (path == CAVE and _scene_path == COURSE):
		$Sounds/Portal.play()
	elif path == MENU and _scene_path != "":
		$Sounds/Back.play()
	elif path == HUB and _scene_path in [COURSE, CAVE]:
		$Sounds/Click.play()
	_scene_path = path


func _on_hover() -> void:
	$Sounds/Hover.play()


func _on_start() -> void:
	$Sounds/Click.play()
	$Sounds/Start.play()


func _on_coin(sprite: AnimatedSprite2D) -> void:
	# Повторный вход в зону исчезающей монеты не является новым сбором.
	if sprite.animation != &"collect":
		return
	# Несколько монет в одной точке дают один звук за такт физики.
	var frame := Engine.get_physics_frames()
	if frame != _last_coin_frame:
		_last_coin_frame = frame
		$Sounds/Coin.play()


func _on_bonus(body: Node2D) -> void:
	if body == _player:
		_has_bonus = true
		$Sounds/Bonus.play()


func _on_spikes(body: Node2D) -> void:
	if body == _player and _death_frame == Engine.get_physics_frames():
		$Sounds/Spikes.play()


func _on_death() -> void:
	_death_frame = Engine.get_physics_frames()
	$Sounds/Death.play()


func _on_victory() -> void:
	$Sounds/Barrel.play()
	$Sounds/Victory.play()


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_player) or not _player.is_inside_tree():
		return
	var state := _player.state_machine.current_state.name
	if state not in [&"Air", &"Idle", &"Run"]:
		_step_distance = 0.0
		return

	var on_floor := _player.is_on_floor()
	# Анимация Jump включается и при падении. Проверяем фактический толчок.
	if Input.is_action_just_pressed("jump") and is_equal_approx(_player.velocity.y, -float(_player.jump_speed)):
		if _has_bonus and not _grounded:
			$Sounds/DoubleJump.play()
			_has_bonus = false
		else:
			$Sounds/Jump.play()

	if on_floor and not _grounded:
		if _has_landed:
			$Sounds/Land.play()
		_has_landed = true
		_has_bonus = false
		_step_distance = 0.0
	elif on_floor and state == &"Run":
		_step_distance += absf(_player.get_position_delta().x)
		if _step_distance >= STEP_DISTANCE:
			_step_distance -= STEP_DISTANCE
			$Sounds/Step.play()
	else:
		_step_distance = 0.0
	_grounded = on_floor
