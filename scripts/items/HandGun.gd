extends Weapon


func _ready():
	weapon_name = "Hand gun"
	sprite.animation = "idle"


func main_action():
	print(global_position)

func side_action():
	pass

func third_action():
	pass
