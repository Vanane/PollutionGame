extends Object
class_name ChunkGenerator

const TILE_COUNT:Vector2i = Vector2i(10,1)
const TILE_THRESHOLD:float = 0.125

static var CHUNK_TILE_SIZE:Vector2i:
	get:
		return Chunk.CHUNK_SIZE * TileGenerator.TILE_SIZE

var seed:int

var tilegen:TileGenerator

func _init(seed:int):
	self.seed = seed
	self.tilegen = TileGenerator.new(seed)


func generate(chunk_number:Vector2i) -> Array:
	"""Returns an array containing all the data needed for a chunk.
	0: tilemap:Array[Array[float]]
	1: mesh:ArrayMesh
	2: polygons:Array[Array[Vector2]]
	"""
	var tiles = tilegen.generate(Chunk.CHUNK_SIZE, chunk_number * Chunk.CHUNK_SIZE)
	return [
		tiles,
		get_tilemap_mesh(tiles),
		get_tilemap_polygons(tiles)
	]


func get_tilemap_mesh(tiles:Array) -> ArrayMesh:
	var surface:Array = []
	surface.resize(Mesh.ARRAY_MAX)
	var vertices:PackedVector2Array = PackedVector2Array()
	var uvs:PackedVector2Array = PackedVector2Array()

	for x in range(0, len(tiles) - 1):
		for y in range(0, len(tiles[x]) - 1):
			var flag = MarchingSquares.get_flag(tiles[x][y], tiles[x+1][y], tiles[x+1][y+1], tiles[x][y+1], TILE_THRESHOLD)
			var verts = MarchingSquares.Triangles[flag]

			if len(verts):
				var vuv = get_tile_vertices_uvs(tiles, x, y)
				vertices.append_array(vuv[Mesh.ARRAY_VERTEX])
				uvs.append_array(vuv[Mesh.ARRAY_TEX_UV])

	surface[Mesh.ARRAY_VERTEX] = vertices
	surface[Mesh.ARRAY_TEX_UV] = uvs

	var m:ArrayMesh = ArrayMesh.new()
	if len(surface[Mesh.ARRAY_VERTEX]):
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	m.generate_triangle_mesh()

	return m


func get_tilemap_polygons(tiles:Array) -> Array[Array]:
	var polygons:Array[Array] = []
	var visited:Dictionary[Vector2i, bool] = {}
	for x in range(0, len(tiles) - 1):
		for y in range(0, len(tiles[x]) - 1):
			var vec:Vector2i = Vector2i(x, y)
			if not visited.has(vec):
				var vertices:Array[Vector2] = explore_polygon(tiles, x, y, vec, [], visited)
				visited[vec] = true
				if len(vertices):
					polygons.append([])
					polygons[-1] = vertices
	return polygons


func explore_polygon(tiles:Array, x:int, y:int, from:Vector2i, vertices:Array[Vector2], visited:Dictionary[Vector2i, bool]) -> Array[Vector2]:
	if x < 0 or y < 0 or x >= len(tiles) - 1 or y >= len(tiles[x]) - 1 or visited.has(Vector2i(x, y)):
		return vertices
	visited[Vector2i(x, y)] = true
	var flag = MarchingSquares.get_flag(tiles[x][y], tiles[x+1][y], tiles[x+1][y+1], tiles[x][y+1], TILE_THRESHOLD)

	for v in MarchingSquares.Lines[flag]:
		vertices.append(v + Vector2(x, y))
		explore_polygon(tiles, x, y+1, Vector2i(x, y), vertices, visited)
		explore_polygon(tiles, x+1, y, Vector2i(x, y), vertices, visited)
		explore_polygon(tiles, x, y-1, Vector2i(x, y), vertices, visited)
		explore_polygon(tiles, x-1, y, Vector2i(x, y), vertices, visited)

	return vertices

func get_tile_polygon(tiles:Array, x:int, y:int):
	pass


func get_tile_vertices_uvs(tiles:Array, x:int, y:int) -> Dictionary[Mesh.ArrayType, Array]:
	"""
	Returns : 0: vertices, 1: uvs
	"""
	var vertices:PackedVector2Array = []
	var uvs:PackedVector2Array = []
	var flag = MarchingSquares.get_flag(tiles[x][y], tiles[x+1][y], tiles[x+1][y+1], tiles[x][y+1], TILE_THRESHOLD)
	var verts = MarchingSquares.Triangles[flag]
	for v in verts:
			vertices.append(v + Vector2(x, y))
			# TODO : use the coordinates of the current tile instead of using the vertices
			uvs.append((v / Vector2(TILE_COUNT) * (tiles[x][y]*5)).snapped(Vector2(.1,2)))
			print((v / Vector2(TILE_COUNT) * (tiles[x][y]*5)).snapped(Vector2(.1,2.1)))


	return { Mesh.ARRAY_VERTEX:vertices, Mesh.ARRAY_TEX_UV:uvs }
	
