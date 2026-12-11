extends Control
var game
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _process(_delta: float) -> void:
	queue_redraw()
func _draw() -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.rider): return
	var area := Rect2(Vector2.ZERO,size)
	draw_rect(area,Color(0.04,0.10,0.15,0.92))
	var center := size*0.5
	var scale_factor := size.x/600.0
	for n in range(-4,5):
		var v: float = n*64.0*scale_factor
		draw_line(center+Vector2(v,-256*scale_factor),center+Vector2(v,256*scale_factor),Color("52666c"),2.5)
		draw_line(center+Vector2(-256*scale_factor,v),center+Vector2(256*scale_factor,v),Color("52666c"),2.5)
	if game.marker.visible:
		var t: Vector3 = game.target()
		draw_circle(center+Vector2(t.x,t.z)*scale_factor,5.5,Color("ffcb67"))
	var p: Vector3 = game.rider.position
	var pos := center+Vector2(p.x,p.z)*scale_factor
	var heading := Vector2(-sin(game.rider.rotation.y),-cos(game.rider.rotation.y))
	draw_colored_polygon(PackedVector2Array([pos+heading*8,pos+heading.rotated(2.4)*6,pos+heading.rotated(-2.4)*6]),Color("65e7cd"))
	draw_rect(area,Color("67808a"),false,1.0)
	draw_string(ThemeDB.fallback_font,Vector2(size.x-19,17),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("dde6e5"))
