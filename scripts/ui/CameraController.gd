extends Camera2D

@export
var target:Node2D

@export
var zoom_step:float
@export
var zoom_limit:int
@export
var zoom_level:int

var zoom_base:Vector2


func _ready() -> void:
	zoom_base = self.zoom


func _process(_delta:float):
	self.global_position = target.global_position
	self.zoom = self.zoom.lerp(zoom_base * float(zoom_level), pow(_delta, .5))


func zoom_to(direction:float):
	zoom_level = clamp(zoom_level + sign(direction), 1, zoom_limit)
