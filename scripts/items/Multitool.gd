extends Weapon
class_name Multitool


func _ready():
	super._ready()
	weapon_name = "Multitool"
	sprite.animation = "idle"


func main_action():
	print(global_position)

func side_action():
	pass

func third_action():
	pass
