extends Object
class_name CollisionResult3D


var collided:bool
var collisionPoint:Vector3
var collider:CollisionObject3D


func _init(_collided:bool, _collisionPoint:Vector3, _collider:CollisionObject3D):
	collided = _collided
	collisionPoint = _collisionPoint
	collider = _collider
