extends Node

signal player_main_action()
signal player_side_action()
signal player_third_action()
signal player_jump()
signal player_move(direction:float)
signal player_zoom(direction:float)
signal player_mouse(position:Vector2)
signal player_next_weapon()
signal player_previous_weapon()

func _physics_process(_delta:float):
	_process_controls(_delta)
	_process_mouse(_delta)


func _process_controls(_delta:float):
	for a in ["player_main_action", "player_side_action", "player_third_action", "player_jump", "player_next_weapon", "player_previous_weapon"]:
		if Input.is_action_just_pressed(a, true):
			print("emitting %s" % a)
			self.get(a).emit()

	var walk_direction:float = Input.get_axis("player_left", "player_right")
	if walk_direction != 0.0:
		print("emitting walk_direction")
		player_move.emit(walk_direction)

	var zoom_direction:float = 1. * float(Input.is_action_just_pressed("player_zoom")) - 1. * float(Input.is_action_just_pressed("player_dezoom"))
	if zoom_direction != 0.0:
		print("emitting zoom_direction")
		player_zoom.emit(zoom_direction)
	

	pass


func _process_mouse(_delta:float):
	pass


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		player_mouse.emit(event.position)
