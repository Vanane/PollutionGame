extends Object
class_name ChunkGenerator

const CHUNK_SCENE:StringName = "res://scenes/world/Chunk.tscn"
const CHUNK_SIZE:Vector2i = Vector2i(32, 32)
const TILE_COUNT:Vector2i = Vector2i(10, 10)

static var CHUNK_TILE_SIZE:Vector2i:
	get:
		return CHUNK_SIZE * TileGenerator.TILE_SIZE

var seed:int

var tilegen:TileGenerator

func _init(seed:int):
	self.seed = seed
	self.tilegen = TileGenerator.new(seed)


func generate(chunk_number:Vector2i) -> Chunk:
	var c:Chunk = (load(CHUNK_SCENE) as PackedScene).instantiate()
	c.chunk_number = chunk_number	
	var tiles = tilegen.generate(CHUNK_SIZE, chunk_number * CHUNK_SIZE)
	c.init_mesh = get_tilemap_mesh(tiles, 0.0)
	c.init_collision_mesh = c.init_mesh
	return c


func get_tilemap_mesh(tiles:Array, threshold:float):
	var surface:Array = []
	surface.resize(Mesh.ARRAY_MAX)
	var vertices:PackedVector2Array = PackedVector2Array()
	var uvs:PackedVector2Array = PackedVector2Array()

	for x in range(0, len(tiles) - 1):
		for y in range(0, len(tiles[x]) - 1):
			var flag = MarchingSquares.get_flag(tiles[x][y], tiles[x+1][y], tiles[x+1][y+1], tiles[x][y+1], threshold)
			var verts = MarchingSquares.Triangles[flag]
			for v in verts:
				vertices.append(v + Vector2(x, y))

				# TODO : use the coordinates of the current tile instead of using the vertices
				uvs.append(v / Vector2(TILE_COUNT))

	surface[Mesh.ARRAY_VERTEX] = vertices
	surface[Mesh.ARRAY_TEX_UV] = uvs

	var m:ArrayMesh = ArrayMesh.new()
	if len(surface[Mesh.ARRAY_VERTEX]):
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	m.generate_triangle_mesh()

	return m


static func generate_tile_uvs(x:int, y:int):
	return PackedVector2Array([
		Vector2(.0, .0)
	]);
