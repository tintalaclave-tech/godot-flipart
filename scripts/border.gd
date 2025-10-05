extends Line2D

class_name Border

var w: int
var h: int

func _ready():
	var _points = [
		Vector2(0, 0),
		Vector2(w, 0),
		Vector2(w, h),
		Vector2(0, h),
	]
	for p in _points: self.add_point(p)
	self.add_point(_points[0])
	self.width = 0.1
	self.default_color = Color(0, 0, 0, 0.5) #Color.BLACK
