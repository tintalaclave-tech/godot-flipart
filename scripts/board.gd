extends Node2D

var areaScrRes: Resource = load("res://scripts/area.gd")

func _ready() -> void:
	var grid := IntGrid.new(4, 3, 0)
	grid.set_cell(2, 1, 42)
	assert(grid.get_cell(2, 1) == 42)
	assert(grid.get_cell(1, 1) == 0)
	grid.debug_print()
	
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
