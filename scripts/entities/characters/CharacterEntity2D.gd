extends CharacterBody2D
class_name CharacterEntity2D


@export
var world:WorldManager


func _physics_process(_delta:float) -> void:
	_process_gravity(_delta)
	move_and_slide()


func _process_gravity(_delta:float):
	self.velocity += get_gravity() * _delta
