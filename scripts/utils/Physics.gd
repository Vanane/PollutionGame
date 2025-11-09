extends Object
class_name Physics


static func ray3d_to(from:Vector3, to:Vector3, ignore:Array[CollisionObject3D] = [], collisionMask:int = -1) -> CollisionObject3D:
	if collisionMask < 0:
		collisionMask = pow(2, 32) - 1

	var r:RayCast3D = RayCast3D.new()
	for c in ignore:
		r.add_exception(c)
	r.position = from
	r.target_position = to
	r.collision_mask = collisionMask
	r.force_raycast_update()
	return r.get_collider()


static func ray3d_towards(from:Vector3, towards:Vector3, distance:float, ignore:Array[CollisionObject3D] = []) -> CollisionObject3D:
	var to:Vector3 = from + towards * distance
	return ray3d_to(from, to, ignore)


static func screen_to_world2d(canvas:CanvasItem, point:Vector2) -> Vector2:
	return canvas.get_canvas_transform().affine_inverse() * point
