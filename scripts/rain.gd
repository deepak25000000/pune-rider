extends Control
var phase: float = 0.0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _process(delta: float) -> void:
	if not visible: return
	phase += delta*380.0
	queue_redraw()
func _draw() -> void:
	for i in range(56):
		var x := fposmod(i*179.3+phase*0.28,maxf(size.x,1.0))
		var y := fposmod(i*91.7+phase,maxf(size.y,1.0))
		draw_line(Vector2(x,y),Vector2(x-7,y+22),Color(0.76,0.91,1.0,0.24),1.0)
