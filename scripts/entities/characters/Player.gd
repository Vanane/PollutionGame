extends CharacterEntity2D
class_name Player

var jump_force:float = 2./5.
var walk_speed:float = 5000
var ground_friction:float = .5
var air_friction:float = .9

var _walk_direction:float

@export
var equipped_weapon:Weapon


func _physics_process(_delta:float) -> void:
	_process_gravity(_delta)
	_process_controls(_delta)
	move_and_slide()


func _process_controls(_delta:float):
	if is_on_floor():
		velocity.x *= ground_friction
		velocity.x += _walk_direction * walk_speed * _delta
	else:
		velocity.x *= air_friction
		velocity.x += _walk_direction * walk_speed * _delta * (1 - air_friction) * 2
	_walk_direction = 0


func jump():
	if self.is_on_floor():
		self.velocity -= get_gravity() * jump_force


func move(direction:float):
	_walk_direction = direction


func main_action():
	if not equipped_weapon == null:
		equipped_weapon.main_action()


func main_action_held():
	if equipped_weapon != null:
		equipped_weapon.main_action()


func side_action():
	if not equipped_weapon == null:
		equipped_weapon.side_action()


func third_action():
	if not equipped_weapon == null:
		equipped_weapon.third_action()


func look_to(point:Vector2):
	if not equipped_weapon == null:
		equipped_weapon.look_at(Physics.screen_to_world2d(self, point))


func next_weapon():
	if equipped_weapon == null:
		var scene:PackedScene = load("res://scenes/items/Multitool.tscn")
		var multitool:Multitool = scene.instantiate()
		self.add_child(multitool)
		multitool.owner = self
		multitool.global_position = global_position 

		equip_weapon(multitool)

func previous_weapon():
	pass


func equip_weapon(weapon:Weapon):
	equipped_weapon = weapon
	equipped_weapon.world = world
