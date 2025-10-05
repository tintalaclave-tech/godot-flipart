extends Node2D

var areaScrRes: Resource = load("res://scripts/area.gd")

var COLORS: Array[Color] = [
	Color.RED,
	Color.BLUE,
	Color.GREEN,
	Color.YELLOW,
	Color.MAGENTA,
	Color.CYAN,
]

# https://github.com/JosePedroDias/flipart/blob/main/src/generate.mjs

func _ready() -> void:
	# perimeters, centers, sizes, top_lefts
	var o = generate(5, 4, 0.27)
	var perimeters = o[0]
	var centers    = o[1]
	var sizes      = o[2]
	var top_lefts  = o[3]
	print("perimeters")
	print(perimeters)
	print("centers")
	print(centers)
	print("sizes")
	print(sizes)
	print("top_lefts")
	print(top_lefts)
	
	var p1 = add_piece(Color.BLUE)
	p1.position.x = 150
	p1.position.y = 150
	var p2 = add_piece(Color.RED)
	p2.position.x = 100
	p2.position.y = 150

func add_piece(color: Color) -> Area2D:
	var area := Area2D.new()
	area.set_script(areaScrRes)
	area.fillColor = color
	add_child(area)
	return area

func rand_from_array(arr: Array):
	if arr.is_empty(): return null
	return arr[randi() % arr.size()]

func manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)

func neighbors(pos: Vector2i) -> Array[Vector2i]:
	return [
		pos + Vector2i(1, 0),
		pos + Vector2i(-1, 0),
		pos + Vector2i(0, 1),
		pos + Vector2i(0, -1),
	]

func cell_perimeter(p: Vector2i) -> Array:
	var x = p.x
	var y = p.y
	return [
		[Vector2(x,     y),     Vector2(x + 1, y)],     # top
		[Vector2(x + 1, y),     Vector2(x + 1, y + 1)], # right
		[Vector2(x + 1, y + 1), Vector2(x,     y + 1)], # bottom
		[Vector2(x    , y + 1), Vector2(x,     y)],     # left
	]


func generate(w: int, h: int, density: float):
	var m = IntGrid.new(w, h, 0)
	var num_cells: int = floor(w * h * density)
	
	var m_dist = IntGrid.new(w, h);
	m_dist.fill(100000)
	
	# fill m with sparse values
	for i in num_cells:
		# Update distance matrix
		for y in h:
			for x in w:
				var pos = Vector2i(x, y)
				var v = m.get_cell(x, y)

				var least_dist = 100000
				if v != 0:
					least_dist = 0
				else:
					for yy in h:
						for xx in w:
							var v2 = m.get_cell(xx, yy)
							if v2 == 0:
								continue
							var d = manhattan_distance(pos, Vector2i(xx, yy))
							if d < least_dist:
								least_dist = d
				m_dist.set_cell(x, y, least_dist)

		# Find max distance in m_dist
		var max_value := 0
		for y in h:
			for x in w:
				var v = m_dist.get_cell(x, y)
				if v > max_value:
					max_value = v

		# Collect all cells with that max distance
		var candidates: Array[Vector2i] = []
		for y in h:
			for x in w:
				if m_dist.get_cell(x, y) == max_value:
					candidates.append(Vector2i(x, y))

		var chosen = rand_from_array(candidates)
		if chosen:
			m.set_cell(chosen.x, chosen.y, 1)

	# number islands
	var islands: Array[Array] = []
	var island_id := 0
	for y in h:
		for x in w:
			var v = m.get_cell(x, y)
			if v != 0:
				island_id += 1
				var island: Array[Vector2i] = [Vector2i(x, y)]
				islands.append(island)
				m.set_cell(x, y, island_id)

	# grow islands
	while true:
		var is_filled := true
		for v in m.data:  # m.data is the PackedInt32Array
			if v == 0:
				is_filled = false
				break
		if is_filled:
			break

		for i in islands.size():
			var island = islands[i]
			var visited: Array[Vector2i] = island.duplicate(true)
			var candidates: Array[Vector2i] = []

			for pos in island:
				for n in neighbors(pos):
					if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h:
						continue
					if visited.has(n):
						continue
					if m.get_cell(n.x, n.y) != 0:
						continue
					candidates.append(n)
					visited.append(n)
			var nn = rand_from_array(candidates)
			if nn != null:
				island.append(nn)
				m.set_cell(nn.x, nn.y, i + 1)

	# extract islands' perimeters
	var centers: Array[Vector2] = []
	var sizes: Array[Vector2] = []
	var top_lefts: Array[Vector2] = []
	var perimeters: Array = []

	for ii in islands.size():
		var island = islands[ii]
		var perimeter: Array = []

		# Collect all edges
		for p in island:
			perimeter.append_array(cell_perimeter(p))

		# Remove duplicates (edges that appear twice are internal)
		var histogram := {}
		for seg in perimeter:
			var a = seg[0]
			var b = seg[1]
			var key: String
			if (a.x + a.y) < (b.x + b.y):
				key = "%d,%d-%d,%d" % [a.x, a.y, b.x, b.y]
			else:
				key = "%d,%d-%d,%d" % [b.x, b.y, a.x, a.y]
			histogram[key] = (histogram.get(key, 0) + 1)
		
		var perimeter2: Array = []
		for key in histogram.keys():
			if histogram[key] == 1:
				var parts = key.split("-")
				var a = parts[0].split(",")
				var b = parts[1].split(",")
				var p1 = Vector2(a[0].to_float(), a[1].to_float())
				var p2 = Vector2(b[0].to_float(), b[1].to_float())
				perimeter2.append([p1, p2])

		# Order points to make a continuous path
		var perimeter3: Array = []
		var i = 0
		var reverse_seg = false
		while perimeter2.size() > 0:
			var seg = perimeter2[i]
			if reverse_seg:
				seg = [seg[1], seg[0]]
			var b = seg[1]
			perimeter3.append(seg)
			perimeter2.remove_at(i)
			if perimeter2.is_empty():
				break
			i = perimeter2.find_custom(func(s):
				var c = s[0]
				var d = s[1]
				var res = (b == c or b == d)
				if res:
					pass#reverse_seg = (b == d) #TODO
				return res
			)

		# Find bounding box
		var minv = Vector2(INF, INF)
		var maxv = Vector2(-INF, -INF)
		for seg in perimeter3:
			for p in seg:
				if p.x < minv.x: minv.x = p.x
				if p.y < minv.y: minv.y = p.y
				if p.x > maxv.x: maxv.x = p.x
				if p.y > maxv.y: maxv.y = p.y
		top_lefts.append(minv)

		# Center of mass
		var sumv = Vector2.ZERO
		for p in island:
			sumv.x += p.x
			sumv.y += p.y
			#sumv += p
		var center_of_mass = sumv / float(island.size())

		# Pick a random point away from center
		var center: Vector2
		while true:
			center = rand_from_array(island)
			var dist_cm = abs(center.x - center_of_mass.x) + abs(center.y - center_of_mass.y)
			if dist_cm > 0.1:
				break
		center += Vector2(0.5, 0.5)
		centers.append(center)
		sizes.append(maxv - minv)

		# Normalize center and perimeter relative to top-left corner
		center -= minv
		var perimeter4: Array = []
		for seg in perimeter3:
			var a = seg[0] - minv
			var b = seg[1] - minv
			perimeter4.append([a, b])
		
		perimeters.append(perimeter4)

	return [perimeters, centers, sizes, top_lefts]
