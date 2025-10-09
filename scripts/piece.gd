extends Area2D

class_name Piece

var polygon: Polygon2D
var collider: CollisionPolygon2D
var fillColor: Color
var _points: Array[Vector2]
var boardIndex: int
var isRotating: bool = false
var rotStep: int = 0
var board: Board

# Constructor method to initialize the piece with all required parameters
func initialize(board_ref: Board, fill_color: Color, points: Array[Vector2], board_index: int) -> void:
	board = board_ref
	fillColor = fill_color
	_points = points
	boardIndex = board_index
	_setup_piece()

func _setup_piece() -> void:
	var points = PackedVector2Array(_points)

	var mat := CanvasItemMaterial.new()
	#mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_SUB
	#mat.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL

	polygon = Polygon2D.new()
	polygon.polygon = points
	polygon.color = fillColor
	polygon.material = mat
	add_child(polygon)

	var line := Line2D.new()
	for p in _points: line.add_point(p)
	line.add_point(_points[0])
	line.width = 0.05
	line.default_color = Color(0, 0, 0, 0.5) #Color.BLACK
	add_child(line)

	collider = CollisionPolygon2D.new()
	collider.polygon = points
	add_child(collider)

	input_event.connect(_on_input_event)

func _ready() -> void:
	if _points.is_empty():
		push_warning("Piece created without proper initialization. Use initialize() method instead.")
		return

func _on_input_event(_vp: Node, ev: InputEvent, _shape_idx: int) -> void:
	if isRotating: return
	if ev is InputEventMouseButton and ev.pressed:
		# Consume the event to prevent other overlapping pieces from responding
		# This ensures only the first piece that receives the event will rotate
		get_viewport().set_input_as_handled()

		var delta = 1 if ev.button_index == MOUSE_BUTTON_LEFT else -1
		var angle = delta * 90
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_IN_OUT)
		isRotating = true
		tween.tween_property(self, "rotation_degrees", rotation_degrees + angle, 0.35)
		tween.finished.connect(func():
			isRotating = false
			rotStep = (rotStep + delta + 4) % 4
			#print(boardIndex, '->', rotStep)
			var solved = board.isSolved()
			print(solved)
			if solved:
				board.reset()
		)
