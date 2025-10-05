# A reusable 2D int grid backed by a 1D PackedInt32Array for efficiency
class_name IntGrid
extends RefCounted

var width: int
var height: int
var data: PackedInt32Array

# Constructor
func _init(w: int, h: int, default_value: int = 0):
	width = w
	height = h
	data = PackedInt32Array()
	data.resize(width * height)
	if default_value != 0:
		for i in data.size():
			data[i] = default_value

# Convert (x, y) to linear index
func _index(x: int, y: int) -> int:
	return y * width + x

# Bounds checking (optional)
func _in_bounds(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < width and y < height

# Get the value at (x, y)
func get_cell(x: int, y: int) -> int:
	if !_in_bounds(x, y):
		push_error("IntGrid: get_cell out of bounds (%d, %d)" % [x, y])
		return 0
	return data[_index(x, y)]

# Set the value at (x, y)
func set_cell(x: int, y: int, value: int) -> void:
	if !_in_bounds(x, y):
		push_error("IntGrid: set_cell out of bounds (%d, %d)" % [x, y])
		return
	data[_index(x, y)] = value

# Optional: fill the entire grid with a value
func fill(value: int) -> void:
	for i in data.size():
		data[i] = value

# Optional: print the grid nicely (for debugging)
func debug_print() -> void:
	for y in height:
		var row := ""
		for x in width:
			row += str(get_cell(x, y)) + " "
		print(row)
