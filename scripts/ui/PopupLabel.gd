extends Label
class_name PopupLabel

@export
var camera:Camera3D
@export
var inWorldTarget:Node3D
@export
var motionCurve:Curve
@export
var motionCurveMultiplier:float
@export
var worldToUIFactor:float

@export
var duration:float

var _origin:Vector2
var _totalDelta:float

func _ready():
	if not can_track_target():
		printerr("PopupLabel needs motionCurve (%s), inWorldTarget (%s) and camera (%s) to work." % [motionCurve, inWorldTarget, camera])
	else:
		self.position = get_target_screen_position()
		_origin = self.position
		_totalDelta = 0
		
		if duration > 0:
			var t = get_tree().create_timer(duration)
			t.timeout.connect(queue_free)
		
		if not can_track_target():
			printerr("PopupLabel needs motionCurve (%s), inWorldTarget (%s) and camera (%s) to work." % [motionCurve, inWorldTarget, camera])
		
		_physics_process(0)


func _physics_process(delta: float) -> void:
	if can_track_target():
		_process_motion_curve(delta)
	_totalDelta += delta


func _process_motion(delta:float):
	self.position += self.motion * delta


func _process_motion_curve(_delta:float):
	var t:float = _totalDelta / duration
	var m = motionCurve.sample_baked(t)
	# "-m" cuz the label's origin is top left corner
	self.position = get_target_screen_position() + Vector2(t * motionCurveMultiplier, -m * min(1, abs(motionCurveMultiplier))) * worldToUIFactor


func can_track_target() -> bool:
	return motionCurve != null && inWorldTarget != null && camera != null


func get_target_screen_position() -> Vector2:
	return camera.unproject_position(inWorldTarget.global_position + Vector3.UP)
