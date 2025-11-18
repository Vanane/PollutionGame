extends Node2D
class_name WorldManager

const RENDER_DISTANCE:Vector2i = Vector2i(4, 4) # chunks
const CHUNK_SCENE:StringName = "res://scenes/world/Chunk.tscn"


@export
var player:Player

@export
var chunks:Dictionary[Vector2i, Chunk] # Array[Array[Chunk]], where array coordinates are the chunk's number

@export
var active_chunks:Dictionary[Vector2i, Chunk] # Array[Array[Chunk]], where array coordinates are the chunk's number

@export
var seed:int

var chunkgen:ChunkGenerator


func _ready():
	chunkgen = ChunkGenerator.new(seed)
	
	chunks = {}
	active_chunks = {}
	var origin:Vector2i = Vector2(0, 0)
	active_chunks[origin] = generate_chunk(origin)


func _process(delta: float) -> void:
	for number in active_chunks.keys():
		if not is_chunk_renderable(number):
			disable_chunk(number)

	var norm:Vector2i = normalize_position(player.global_position)[1]
	for x in range(-RENDER_DISTANCE.x, RENDER_DISTANCE.x + 1):
		for y in range(-RENDER_DISTANCE.y, RENDER_DISTANCE.y + 1):
			var number:Vector2i = norm + Vector2i(x, y)
			if is_chunk_renderable(number) and not active_chunks.has(number):
				enable_chunk(number)


func is_chunk_renderable(number:Vector2i) -> bool:
	return (Vector2i(player.global_position) - (number * ChunkGenerator.CHUNK_TILE_SIZE)).length() <= (ChunkGenerator.CHUNK_TILE_SIZE * RENDER_DISTANCE).length()


func dig_at(at:Vector2):
	var norm = normalize_position(at)
	var chunk_at:Vector2i = norm[1]
	var tile_at:Vector2i = norm[2]
	var chunk:Chunk = chunks[chunk_at]

	chunk.dig_at(tile_at)
	
	chunk.refresh_meshes(chunkgen.get_tilemap_mesh(chunk.tilemap), chunkgen.get_tilemap_polygons(chunk.tilemap))


static func normalize_position(_position:Vector2):
	"""Returns an array with the following data :
	0: the position normalised to the center of the nearest tile
	1: the chunk number above which is _position
	2: the tile number in that chunk above which is _position
	"""

	var chunk:Vector2i = Vector2i(ceil(_position / Vector2(ChunkGenerator.CHUNK_TILE_SIZE))) - Vector2i.ONE
	
	var tile:Vector2i = abs(Vector2i(ceil(_position - Vector2(chunk * ChunkGenerator.CHUNK_TILE_SIZE))) / TileGenerator.TILE_SIZE)
	var pos:Vector2 = chunk * ChunkGenerator.CHUNK_TILE_SIZE + tile * TileGenerator.TILE_SIZE
	return [pos, chunk, tile]


func enable_chunk(number:Vector2i):
	print("enabling %s" % number)
	active_chunks[number] = get_or_generate_chunk(number)
	active_chunks[number].process_mode = Node.PROCESS_MODE_INHERIT
	active_chunks[number].show()


func disable_chunk(number:Vector2i):
	print("disabling %s" % number)
	active_chunks[number].hide()
	active_chunks[number].process_mode = Node.PROCESS_MODE_DISABLED
	active_chunks.erase(number)


func get_or_generate_chunk(number:Vector2i) -> Chunk:
		if not chunks.has(number):
			generate_chunk(number)
		return chunks[number]


func generate_chunk(number:Vector2i) -> Chunk:
	print("generating %s" % number)

	var c:Chunk = (load(CHUNK_SCENE) as PackedScene).instantiate()
	c.chunk_number = number
	add_child(c)
	c.owner = self
	c.global_position = number * ChunkGenerator.CHUNK_TILE_SIZE
	c.scale = TileGenerator.TILE_SIZE

	var data = chunkgen.generate(number)
	c.refresh_data(data[0], data[1], data[2])

	chunks[number] = c
	return c
