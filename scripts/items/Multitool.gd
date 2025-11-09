extends Weapon
class_name Multitool


func _ready():
	super._ready()
	weapon_name = "Multitool"
	sprite.animation = "idle"


func main_action():
	world.dig_at(get_global_mouse_position(), 1)

func side_action():
	pass

func third_action():
	pass
