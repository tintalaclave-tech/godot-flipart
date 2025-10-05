extends Node2D

var pieceScrRes: Resource = load("res://scripts/piece.gd")

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var W = 10
var H = 7
var density = 0.2
var SCL = 60

var COLORS: Array[Color] = [
	Color.RED,
	Color.GREEN,
	Color.BLUE,
	Color.YELLOW,
	Color.MAGENTA,
	Color.CYAN,
	Color.CHOCOLATE,
	Color.CORNFLOWER_BLUE,
	Color.DARK_SALMON,
	Color.DARK_SLATE_BLUE,
	Color.OLIVE,
	Color.ORANGE_RED,
]

func _ready() -> void:
	#rng.seed = 12345
	var o = generate(W, H, density) # perimeters, centers, top_lefts
	var perimeters = o[0]
	var centers    = o[1]
	var top_lefts  = o[2]
	
	for i in len(perimeters):
		#print("\n#", i + 1)
		var per: Array = perimeters[i]
		var ctr = centers[i]
		var tl = top_lefts[i]
		var delta = Vector2(tl.x-ctr.x, tl.y-ctr.y)
		var per2: Array[Vector2] = perimeter_to_arr(per, delta)
		#print("per2:\n", per2)
		#print("tl:\n", tl)
		#print("ctr:\n", ctr)
		#print("delta:\n", delta)
		var p = add_piece(COLORS[i % len(COLORS)], per2)
		p.position = Vector2(ctr.x, ctr.y)
		add_nail(ctr)
	
	scale = Vector2(SCL, SCL)
	position = Vector2(SCL, SCL)

func add_piece(color: Color, points: Array[Vector2]) -> Area2D:
	var piece := Area2D.new()
	piece.set_script(pieceScrRes)
	piece.fillColor = color
	piece._points = points
	add_child(piece)
	return piece

func add_nail(p: Vector2) -> void:
	var arr = []
	for i in 16:
		var rad:float = PI * 2 * (i / 16.0)
		arr.push_back(Vector2(
			0.25 * cos(rad) + p.x,
			0.25 * sin(rad) + p.y,
		))
	var poly = Polygon2D.new()
	poly.polygon = PackedVector2Array(arr)
	poly.color = Color(0, 0, 0, 0.5)
	add_child(poly)	

func rand_from_array(arr: Array):
	if arr.is_empty(): return null
	return arr[rng.randi() % arr.size()]

func manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)

func neighbors(pos: Vector2i) -> Array[Vector2i]:
	return [
		pos + Vector2i( 1,  0),
		pos + Vector2i(-1,  0),
		pos + Vector2i( 0,  1),
		pos + Vector2i( 0, -1),
	]

func perimeter_to_arr(per: Array, delta: Vector2) -> Array[Vector2]:
	var arr: Array[Vector2] = []
	for pair in per:
		var v0 = Vector2(pair[0])
		v0 += delta
		arr.push_back(v0)
	return arr

func cell_perimeter(p: Vector2i) -> Array:
	var x = p.x
	var y = p.y
	return [
		[Vector2(x,     y),     Vector2(x + 1, y)],     # top
		[Vector2(x + 1, y),     Vector2(x + 1, y + 1)], # right
		[Vector2(x + 1, y + 1), Vector2(x,     y + 1)], # bottom
		[Vector2(x    , y + 1), Vector2(x,     y)],     # left
	]

# Helper: order perimeter segments into a continuous chain,
# reversing segments as needed. If there are multiple disjoint loops,
# this will start a new chain when it can't continue the current one.
func order_segments(perimeter2: Array) -> Array:
	var ordered: Array = []
	if perimeter2.is_empty():
		return ordered

	# Start from the first segment
	ordered.append(perimeter2[0])
	var curr_end: Vector2 = ordered[0][1]
	perimeter2.remove_at(0)

	while not perimeter2.is_empty():
		var matched := false

		# Find a segment that connects to the current end
		for i in perimeter2.size():
			var seg = perimeter2[i]
			var a: Vector2 = seg[0]
			var b: Vector2 = seg[1]

			if a == curr_end:
				# Already oriented correctly
				ordered.append(seg)
				curr_end = b
				perimeter2.remove_at(i)
				matched = true
				break
			elif b == curr_end:
				# Reverse this segment to connect
				ordered.append([b, a])
				curr_end = a
				perimeter2.remove_at(i)
				matched = true
				break

		if not matched:
			# Could not continue the current chain -> start a new loop
			var seg0 = perimeter2[0]
			ordered.append(seg0)
			curr_end = seg0[1]
			perimeter2.remove_at(0)

	return ordered


func generate(w: int, h: int, density_: float):
	var m = IntGrid.new(w, h, 0)
	var num_cells: int = floor(w * h * density_)
	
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

	#m.debug_print()

	# extract islands' perimeters
	var centers: Array[Vector2] = []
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
		var perimeter3: Array = order_segments(perimeter2)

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

		# Normalize center and perimeter relative to top-left corner
		center -= minv
		var perimeter4: Array = []
		for seg in perimeter3:
			var a = seg[0] - minv
			var b = seg[1] - minv
			perimeter4.append([a, b])
		
		perimeters.append(perimeter4)

	return [perimeters, centers, top_lefts]

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().quit()
