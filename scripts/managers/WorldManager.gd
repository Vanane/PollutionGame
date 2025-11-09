extends Node2D
class_name WorldManager

const RENDER_DISTANCE:Vector2i = Vector2i(6, 4) # chunks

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

	for x in range(-RENDER_DISTANCE.x, RENDER_DISTANCE.x + 1):
		for y in range(-RENDER_DISTANCE.y, RENDER_DISTANCE.y + 1):
			var norm:Vector2i = normalize_position(player.global_position)
			var number:Vector2i = norm + Vector2i(x, y)
			if is_chunk_renderable(number) and not active_chunks.has(number):
				enable_chunk(number)


func is_chunk_renderable(number:Vector2i) -> bool:
	return (Vector2i(player.global_position) - (number * ChunkGenerator.CHUNK_TILE_SIZE)).length() <= (ChunkGenerator.CHUNK_TILE_SIZE * RENDER_DISTANCE).length()


func dig_at(at:Vector2, radius:float):
	pass


func normalize_position(position:Vector2):
	"""Returns a position aligned with the chunk grid from a given position vector"""
	return Vector2i(position) / (ChunkGenerator.CHUNK_TILE_SIZE)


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
	chunks[number] = chunkgen.generate(number)
	add_child(chunks[number])
	chunks[number].owner = self
	chunks[number].global_position = number * ChunkGenerator.CHUNK_TILE_SIZE - ChunkGenerator.CHUNK_TILE_SIZE/2
	chunks[number].scale = TileGenerator.TILE_SIZE

	return chunks[number]
