extends Object
class_name ColorUtils


const ZERO:Color = Color(0,0,0,0)


static func get_color_avg(colors:Array[Color], alpha:float = -1.0, strength:float = 1.0):
	var color:Vector4 = Vector4.ZERO
	for c in colors:
		color.x += c.r
		color.y += c.g
		color.z += c.b
		color.w += c.a
	color /= float(len(colors))
	color *= strength
	return Color(color.x, color.y, color.z, alpha if alpha != -1 else color.w)
