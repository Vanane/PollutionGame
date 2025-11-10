extends Weapon
class_name Multitool

@export
var cooldown:float

var _next_use:float

func _ready():
	super._ready()
	weapon_name = "Multitool"
	sprite.animation = "idle"
	cooldown = .01
	_next_use = 0.


func main_action():
	if _next_use <= Time.get_unix_time_from_system():
		world.dig_at(get_global_mouse_position())
		_next_use = Time.get_unix_time_from_system() + cooldown


func side_action():
	pass

func third_action():
	pass
