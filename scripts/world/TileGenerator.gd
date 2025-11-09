extends Object
class_name TileGenerator

const TILE_SIZE:Vector2i = Vector2i(8, 8)

var noise:Noise


func _init(seed:int):
	noise = FastNoiseLite.new()
	noise.seed = seed
	noise.noise_type = FastNoiseLite.TYPE_PERLIN


func generate(size:Vector2, offset:Vector2):
	var r:Array = []
	r.resize(size.x+1)
	for x in range(0, size.x+1):
		r[x] = []
		r[x].resize(size.y+1)
		for y in range(0, size.y+1):
			r[x][y] = get_tile_at(x + offset.x, y + offset.y)
	return r


func get_tile_at(x:int, y:int):
	return noise.get_noise_2d(x, y)
