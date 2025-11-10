extends StaticBody2D
class_name Chunk

const CHUNK_SIZE:Vector2i = Vector2i(32, 32)

@onready
var mesh_instance:MeshInstance2D = $"./MeshInstance"

var chunk_number:Vector2i
var tilemap:Array


var collision_polygons:Array[CollisionPolygon2D]

func _ready() -> void:
	name = "Chunk%s_%s" % [chunk_number.x, chunk_number.y]


func dig_at(at:Vector2):
	var norm_at:Vector2i = normalize_position(at)
	tilemap[norm_at.x][norm_at.y] = -1.0


static func normalize_position(_position:Vector2):
	"""Returns a position aligned with the tile grid from a given position vector"""
	return Vector2i(_position) / TileGenerator.TILE_SIZE % CHUNK_SIZE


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
