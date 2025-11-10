extends Object
class_name MarchingSquares

enum Corners {
	None = 0,
	TL = 1,
	TR = 2,
	BR = 4,
	BL = 8
}

'''
Lookup table for the marching squares algorithm
Key : bitflag representing the corners of the squares that are enabled.
Value : Array of tripair of vertices that compose the triangles of the shape for this bitflag

'''
static var Triangles:Dictionary[int, PackedVector2Array] = {
	0: [],
	1: PackedVector2Array([Vector2(.0, 1.), Vector2(.0, .5), Vector2(.5, 1.), ]),
	2: PackedVector2Array([Vector2(1., 1.), Vector2(.5, 1.), Vector2(1., .5), ]),
	3: PackedVector2Array([Vector2(.0, 1.), Vector2(.0, .5), Vector2(1., .5), Vector2(.0, 1.), Vector2(1., .5), Vector2(1., 1.), ]),
	4: PackedVector2Array([Vector2(1., .0), Vector2(1., .5), Vector2(.5, .0), ]),
	5: PackedVector2Array([Vector2(.0, 1.), Vector2(.0, .5), Vector2(.5, .0), Vector2(.0, 1.), Vector2(.5, .0), Vector2(1., .0), Vector2(.0, 1.), Vector2(1., .0), Vector2(.5, 1.), Vector2(.0, 1.), Vector2(.5, 1.), Vector2(.5, 1.), ]),
	6: PackedVector2Array([Vector2(1., 1.), Vector2(.5, 1.), Vector2(.5, .0), Vector2(1., 1.), Vector2(.5, .0), Vector2(1., .0), ]),
	7: PackedVector2Array([Vector2(1., 1.), Vector2(.0, 1.), Vector2(.0, .5), Vector2(1., 1.), Vector2(.0, .5), Vector2(.5, .0), Vector2(1., 1.), Vector2(.5, .0), Vector2(1., .0), ]),
	8: PackedVector2Array([Vector2(.0, .0), Vector2(.5, .0), Vector2(.0, .5), ]),
	9: PackedVector2Array([Vector2(.0, 1.), Vector2(.0, .0), Vector2(.5, .0), Vector2(.0, 1.), Vector2(.5, .0), Vector2(.5, 1.), ]),
	10:PackedVector2Array([Vector2(.0, .0), Vector2(.5, .0), Vector2(1., .5), Vector2(.0, .0), Vector2(1., .5), Vector2(1., 1.), Vector2(.0, .0), Vector2(1., 1.), Vector2(.5, 1.), Vector2(.0, .0), Vector2(.5, 1.), Vector2(.0, .5), ]),
	11:PackedVector2Array([Vector2(.0, 1.), Vector2(.0, .0), Vector2(.5, .0), Vector2(.0, 1.), Vector2(.5, .0), Vector2(1., .5), Vector2(.0, 1.), Vector2(1., .5), Vector2(1., 1.), ]),
	12:PackedVector2Array([Vector2(.0, .0), Vector2(1., .0), Vector2(1., .5), Vector2(.0, .0), Vector2(1., .5), Vector2(.0, .5), ]),
	13:PackedVector2Array([Vector2(.0, .0), Vector2(1., .0), Vector2(1., .5), Vector2(.0, .0), Vector2(1., .5), Vector2(.5, 1.), Vector2(.0, .0), Vector2(.5, 1.), Vector2(.0, 1.), ]),
	14:PackedVector2Array([Vector2(1., .0), Vector2(1., 1.), Vector2(.5, 1.), Vector2(1., .0), Vector2(.5, 1.), Vector2(.0, .5), Vector2(1., .0), Vector2(.0, .5), Vector2(.0, .0), ]),
	15:PackedVector2Array([Vector2(.0, .0), Vector2(1., .0), Vector2(1., 1.), Vector2(.0, .0), Vector2(1., 1.), Vector2(.0, 1.), ]),
}

static var Lines:Dictionary[int, PackedVector2Array] = {
	0: [],
	1: PackedVector2Array([Vector2(.0, .5), Vector2(.5, 1.), ]),
	2: PackedVector2Array([Vector2(.5, 1.), Vector2(1., .5), ]),
	3: PackedVector2Array([Vector2(.0, .5), Vector2(1., .5), ]),
	4: PackedVector2Array([Vector2(1., .5), Vector2(.5, .0), ]),
	5: PackedVector2Array([Vector2(.5, .0), Vector2(.0, .5), Vector2(1., .5), Vector2(.5, 1.), ]),
	6: PackedVector2Array([Vector2(.5, 1.), Vector2(.5, .0), ]),
	7: PackedVector2Array([Vector2(.0, .5), Vector2(.5, .0)]),
	8: PackedVector2Array([Vector2(.0, .5), Vector2(.5, .0), ]),
	9: PackedVector2Array([Vector2(.5, .0), Vector2(.5, 1.), ]),
	10:PackedVector2Array([Vector2(.5, .0), Vector2(1., .5), Vector2(.5, 1.), Vector2(.0, .5), ]),
	11:PackedVector2Array([Vector2(.5, .0), Vector2(1., .5), ]),
	12:PackedVector2Array([Vector2(1., .5), Vector2(.0, .5), ]),
	13:PackedVector2Array([Vector2(1., .5), Vector2(.5, 1.), ]),
	14:PackedVector2Array([Vector2(.5, 1.), Vector2(.0, .5), ]),
	15:PackedVector2Array([]),
}


static var EdgeLines:Dictionary[int, PackedVector2Array] = {
	
}

"""
Returns a Corners bitflag corresponding to which corners of the marching square forme by those are enabled.
"""
static func get_flag(tl:float, tr:float, br:float,bl:float, threshold:float) -> Corners:
	var corners = [bl, br, tr, tl]
	var f:Corners = Corners.None
	for i in range(0, 4):
		if corners[i] >= threshold:
			f |= 1<<i as Corners
	return f
	
