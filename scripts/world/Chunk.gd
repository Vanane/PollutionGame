extends StaticBody2D
class_name Chunk

const CHUNK_SIZE:Vector2i = Vector2i(16, 16)

@onready
var mesh_instance:MeshInstance2D = $"./MeshInstance"

var chunk_number:Vector2i
var tilemap:Array
var neighbours:Dictionary[Vector2i, Chunk]

var collision_polygons:Array[CollisionPolygon2D]

func _ready() -> void:
	name = "Chunk%s_%s" % [chunk_number.x, chunk_number.y]


func dig_at(at:Vector2i):
	for x in range(0,2):
		for y in range(0,2):
			#tilemap[at.x+x][at.y+y] = -1.0
			tilemap[at.x][at.y] = -1.0



func refresh_data(_tilemap:Array, _mesh:Mesh, _polygons:Array):
	tilemap = _tilemap
	refresh_meshes(_mesh, _polygons)


func refresh_meshes(_mesh:Mesh, _polygons:Array):
	"""Updates then refreshes the rendering of a chunk, based on the given data.
	"""
	print("refreshing %s " % chunk_number)
	mesh_instance.set_mesh(_mesh)

	for p in collision_polygons:
		remove_child(p)
		p.queue_free()

	collision_polygons = []
	for p in _polygons:
		var c:CollisionPolygon2D = CollisionPolygon2D.new()
		collision_polygons.append(c)
		add_child(c)
		c.owner = self
		c.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
		c.polygon = p
