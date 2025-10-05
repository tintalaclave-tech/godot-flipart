extends Area2D

var polygon: Polygon2D
var collider: CollisionPolygon2D
var fillColor: Color
var _points: Array[Vector2]
var boardIndex: int
var isRotating: bool = false

func _ready() -> void:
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

# TODO: can't consume the event so multiple items can trigger rotation in the same click
func _on_input_event(_vp: Node, ev: InputEvent, _shape_idx: int) -> void:
	if isRotating: return
	if ev is InputEventMouseButton and ev.pressed:
		var angle = 90 if ev.button_index == MOUSE_BUTTON_LEFT else -90
		var tween = create_tween()
		isRotating = true
		tween.tween_property(self, "rotation_degrees", rotation_degrees + angle, 0.5)
		tween.finished.connect(func(): isRotating = false)
