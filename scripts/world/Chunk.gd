extends StaticBody2D
class_name Chunk

@onready
var polygon:CollisionPolygon2D = $"./CollisionPolygon"

@onready
var mesh_instance:MeshInstance2D = $"./MeshInstance"

var chunk_number:Vector2i

var init_mesh:Mesh
var init_collision_mesh:Mesh

func _ready() -> void:
	name = "Chunk%s_%s" % [chunk_number.x, chunk_number.y]
	refresh_meshes()


func refresh_meshes():
	mesh_instance.set_mesh(init_mesh)
	
	if init_mesh.get_surface_count() and len(init_mesh.surface_get_arrays(0)) and len(init_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]):
		var plgn:ConcavePolygonShape2D = ConcavePolygonShape2D.new()
		plgn.segments =  init_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
