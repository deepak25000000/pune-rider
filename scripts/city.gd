extends Node3D
# Original procedural geometry. The district grid is fictional, not a survey.
const CELL: float = 64.0
const LIMIT: int = 4
var chunks: Dictionary = {}
var materials: Dictionary = {}
var radius: int = 1
var last_cell := Vector2i(999,999)

func mat(color: Color) -> StandardMaterial3D:
	if not materials.has(color):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.92
		materials[color] = m
	return materials[color]

func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = mat(color)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	instance.position = pos
	if solid:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = size
		shape.shape = bounds
		body.add_child(shape)
		parent.add_child(body)
		body.position = pos
	return instance

func district(p: Vector3) -> String:
	if p.z < -100.0 and p.x < -50.0: return "HINJAWADI / IT PARK"
	if p.z < -35.0 and p.x > 60.0: return "KOREGAON PARK"
	if p.z > 100.0: return "KATRAJ / SOUTH PUNE"
	if p.x < -35.0: return "DECCAN / FC ROAD"
	if p.x > 100.0: return "CAMP / MG ROAD"
	return "OLD PUNE / PETHS"

func stream(p: Vector3) -> void:
	var cell := Vector2i(roundi(p.x / CELL), roundi(p.z / CELL))
	if cell == last_cell: return
	last_cell = cell
	for key in chunks.keys():
		if absi(key.x-cell.x)>radius or absi(key.y-cell.y)>radius:
			chunks[key].queue_free()
			chunks.erase(key)
	for x in range(cell.x-radius,cell.x+radius+1):
		for z in range(cell.y-radius,cell.y+radius+1):
			var key := Vector2i(x,z)
			if not chunks.has(key) and absi(x)<=LIMIT and absi(z)<=LIMIT:
				chunks[key] = generate(key)

func add_signboard(parent: Node3D, pos: Vector3, text: String, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 48
	label.pixel_size = 0.035
	label.modulate = color
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)
	label.position = pos

func generate(key: Vector2i) -> Node3D:
	var root := Node3D.new()
	root.name = "Block_%d_%d" % [key.x,key.y]
	add_child(root)
	root.position = Vector3(key.x*CELL,0,key.y*CELL)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7391 + (key.x+20)*1777 + (key.y+20)*211
	var asphalt := Color("333e46")
	var ground := Color("717f58")
	if key.y < -1: ground = Color("678765")
	box(root,Vector3(0,-0.32,0),Vector3(64,0.5,64),ground,true)
	box(root,Vector3(0,-0.06,0),Vector3(64,0.12,12),asphalt)
	for s in [-1,1]:
		box(root,Vector3(0,-0.06,s*19.0),Vector3(12,0.12,26),asphalt)
		for side in [-1,1]:
			box(root,Vector3(s*7.0,0.06,side*19.6),Vector3(1.2,0.12,24.8),Color("b9b5a0"))
			box(root,Vector3(side*19.6,0.06,s*7.0),Vector3(24.8,0.12,1.2),Color("b9b5a0"))
		for k in range(3):
			box(root,Vector3(0,0.012,s*(10+k*8)),Vector3(0.16,0.025,3.6),Color("ead8a1"))
			box(root,Vector3(s*(10+k*8),0.012,0),Vector3(3.6,0.025,0.16),Color("ead8a1"))
		for k in range(5):
			box(root,Vector3(-2.4+k*1.2,0.018,s*5.0),Vector3(0.65,0.03,1.8),Color("dfddd0"))
			box(root,Vector3(s*5.0,0.018,-2.4+k*1.2),Vector3(1.8,0.03,0.65),Color("dfddd0"))
	var colors := [Color("ddad70"),Color("b76f51"),Color("d8d2b8"),Color("809caa"),Color("b8a4a0")]
	var names := ["AMRUT CHAI", "MISAL HOUSE", "PUNE BOOKS", "CYCLE WORKS", "DECCAN BAKERY", "KATTA CAFE"]
	for sx in [-1,1]:
		for sz in [-1,1]:
			var x: float = sx*19.0
			var z: float = sz*19.0
			if key == Vector2i(1,1) and sx==1 and sz==1:
				fort(root,Vector3(x,0,z))
				continue
			var h: float = rng.randf_range(5.0,12.0)
			if key.x < -1 and key.y < -1: h += 8.0
			var color: Color = colors[rng.randi_range(0,colors.size()-1)]
			box(root,Vector3(x,h/2.0,z),Vector3(16,h,16),color,true)
			box(root,Vector3(x,h+0.25,z),Vector3(16.5,0.5,16.5),color.darkened(0.28))
			for f in range(1,mini(int(h/2.8),4)):
				box(root,Vector3(x,2.8*f,z-sz*8.03),Vector3(12,0.95,0.08),Color("455b68"))
			box(root,Vector3(x,1.65,z-sz*8.06),Vector3(5.8,3.3,0.12),Color("50483d"))
			box(root,Vector3(x,3.5,z-sz*8.8),Vector3(8,0.24,2.0),Color("bd563d"))
			if sx == 1 and sz == 1:
				add_signboard(root,Vector3(x,4.1,z-sz*9.0),names[rng.randi_range(0,names.size()-1)],Color("fff2b5"))
			var tree := Vector3(sx*9.4,0,sz*27.0)
			box(root,tree+Vector3(0,1.1,0),Vector3(0.5,2.2,0.5),Color("6c4a31"))
			box(root,tree+Vector3(0,3.1,0),Vector3(3.5,3.0,3.5),Color("42765a"))
			box(root,Vector3(sx*8.1,2.8,sz*10.5),Vector3(0.18,5.6,0.18),Color("39494c"))
			box(root,Vector3(sx*7.4,5.5,sz*10.5),Vector3(1.5,0.24,0.45),Color("f6e5b0"))
	if key == Vector2i.ZERO:
		add_signboard(root,Vector3(10,4,7),"PUNE // RIDER",Color("ffd065"))
	if key == Vector2i(1,1):
		add_signboard(root,Vector3(9,5,9),"SHANIWAR WADA DISTRICT",Color("ffd065"))
	if key == Vector2i(-2,-2):
		add_signboard(root,Vector3(9,5,9),"RAJIV GANDHI IT PARK",Color("8ce6e1"))
	return root

func fort(root: Node3D, p: Vector3) -> void:
	# Original stylized wada gate, not an architectural reconstruction.
	var stone := Color("9e7655")
	var trim := Color("664d3d")
	box(root,p+Vector3(0,2.6,5.5),Vector3(15,5.2,1.0),stone,true)
	for sx in [-1,1]:
		box(root,p+Vector3(sx*7.0,2.6,0),Vector3(1,5.2,12),stone,true)
		for sz in [-1,1]:
			var tower := p+Vector3(sx*6.3,3.1,sz*5.5)
			box(root,tower,Vector3(3.6,6.2,3.6),stone,true)
			box(root,tower+Vector3(0,3.3,0),Vector3(4.1,0.65,4.1),trim)
			for i in [-1,0,1]:
				box(root,tower+Vector3(i*1.2,3.9,-1.65),Vector3(0.7,0.8,0.7),stone)
		box(root,p+Vector3(sx*4.6,2.45,-5.5),Vector3(5.0,4.9,1.0),stone,true)
	box(root,p+Vector3(0,4.6,-5.5),Vector3(5.4,1.4,1.4),trim,true)
	box(root,p+Vector3(0,2.0,-5.65),Vector3(3.8,4.0,0.3),Color("493525"),true)
	add_signboard(root,p+Vector3(0,6.0,-6.2),"WADA GATE",Color("ffdf9c"))
