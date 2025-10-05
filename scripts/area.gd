extends Area2D

var polygon: Polygon2D
var collider: CollisionPolygon2D
var fillColor: Color
var _points: Array[Vector2]
var boardIndex: int

func _ready() -> void:
	#print("area._ready()")
	#print(_points)
	var points = PackedVector2Array(_points)
	
	polygon = Polygon2D.new()
	polygon.polygon = points
	polygon.color = fillColor
	add_child(polygon)
	
	collider = CollisionPolygon2D.new()
	collider.polygon = points
	add_child(collider)
	
	input_event.connect(_on_input_event)

# TODO: can't consume the event so multiple items can trigger rotation in the same click
func _on_input_event(_vp: Node, ev: InputEvent, _shape_idx: int) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		rotation_degrees += 90
