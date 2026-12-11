extends Node3D
# SPDX-License-Identifier: GPL-3.0-only
const City = preload("res://scripts/city.gd")
const SAVE := "user://pune_rider_v2.json"
const BIKES := [
	{"name":"Katta Scooter","cost":0,"speed":19.0,"accel":7.0,"color":"e9aa42"},
	{"name":"Deccan 150","cost":450,"speed":25.0,"accel":9.0,"color":"62d5c3"},
	{"name":"Sahyadri 350","cost":1000,"speed":31.0,"accel":11.0,"color":"e57665"},
	{"name":"Peths Electric","cost":1800,"speed":35.0,"accel":14.0,"color":"90a8ff"}
]
var city
var rider: CharacterBody3D
var bike: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var env: Environment
var marker: Node3D
var traffic: Array = []
var missions: Array = []
var coins: int = 0
var completed: int = 0
var owned: Array = [0]
var selected: int = 0
var speed: float = 0.0
var fuel: float = 100.0
var health: float = 100.0
var trip: float = 0.0
var wet: bool = false
var night: bool = false
var first_person: bool = false
var paused: bool = false
var menu_open: bool = false
var contact_cooldown: float = 0.0
var save_timer: float = 0.0
var clock: float = 0.0
var mission_index: int = 0
var mission_stage: int = 0 # 0 pickup, 1 delivery, 2 free ride
var mission_time: float = 0.0
var toast_time: float = 0.0
var active_inputs: Dictionary = {}
var hud: Label
var objective: Label
var notice: Label
var garage: PanelContainer
var garage_list: VBoxContainer
var touch_row: HBoxContainer
var help_panel: PanelContainer
var map_view: Control
var ui: Control
var ghost: Node3D
var recording: Array = []
var best_record: Array = []
var trial_time: float = 0.0
var trial_active: bool = false
var trial_sample: float = 0.0
var best_time: float = 0.0
var trial_started: bool = false
var trial_target := Vector3(0,0,-192)
var rain_lines: Control
var is_smoke: bool = false
var touch_buttons: Dictionary = {}
var touch_ids: Dictionary = {}
var lan
var lan_panel: PanelContainer
var lan_status: Label
var engine_audio: AudioStreamPlayer
var audio_enabled: bool = false

func _ready() -> void:
	is_smoke = "--smoke-test" in OS.get_cmdline_user_args()
	setup_inputs()
	load_missions()
	if not is_smoke: load_save()
	city = City.new()
	add_child(city)
	make_environment()
	make_rider()
	city.stream(rider.position)
	make_marker()
	make_traffic()
	lan = preload("res://scripts/lan.gd").new()
	lan.name = "Lan"
	lan.game = self
	add_child(lan)
	make_ui()
	make_audio()
	if missions.size()>0: start_mission(0)
	else: mission_stage = 2
	camera.position = rider.position+Vector3(0,4.0,8.5)
	camera.look_at(rider.position+Vector3(0,1,0))
	if is_smoke: call_deferred("smoke_test")

func setup_inputs() -> void:
	var keys := {"throttle":[KEY_W,KEY_UP],"brake":[KEY_S,KEY_DOWN],"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT]}
	for action in keys:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for key in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action,event)

func make_environment() -> void:
	var world := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a9c8d1")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d7e1e8")
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_light_color = Color("a9c8d1")
	env.fog_density = 0.003
	world.environment = env
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42,-35,0)
	sun.light_energy = 1.05
	sun.shadow_enabled = false
	add_child(sun)

func make_rider() -> void:
	rider = CharacterBody3D.new()
	rider.name = "Player"
	add_child(rider)
	rider.position = Vector3(-2.8,0.72,3.0)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.4
	collision.shape = capsule
	rider.add_child(collision)
	rider.floor_snap_length = 0.35
	bike = Node3D.new()
	rider.add_child(bike)
	build_bike()
	camera = Camera3D.new()
	camera.fov = 74.0
	camera.far = 210.0
	add_child(camera)
	camera.current = true

func cylinder(parent: Node3D,pos: Vector3,radius: float,height: float,color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = city.mat(color)
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(item)
	item.position = pos
	return item

func build_bike() -> void:
	for child in bike.get_children():
		bike.remove_child(child)
		child.queue_free()
	var color := Color(str(BIKES[selected]["color"]))
	for z in [-0.83,0.83]:
		var wheel := cylinder(bike,Vector3(0,-0.35,z),0.32,0.19,Color("1d252b"))
		wheel.rotation.z = PI/2.0
		var hub := cylinder(bike,Vector3(0,-0.35,z),0.19,0.21,Color("a3b0b5"))
		hub.rotation.z = PI/2.0
	city.box(bike,Vector3(0,0.03,0),Vector3(0.36,0.46,1.26),color)
	city.box(bike,Vector3(0,0.28,-0.35),Vector3(0.46,0.40,0.60),color)
	city.box(bike,Vector3(0,0.33,0.35),Vector3(0.44,0.13,0.71),Color("222b34"))
	city.box(bike,Vector3(0,0.35,-0.84),Vector3(0.33,0.26,0.19),Color("fff4bb"))
	city.box(bike,Vector3(0,0.36,0.89),Vector3(0.28,0.14,0.12),Color("fa433c"))
	city.box(bike,Vector3(0,0.58,-0.58),Vector3(0.82,0.10,0.10),Color("263742"))
	city.box(bike,Vector3(0,0.70,0.10),Vector3(0.49,0.62,0.33),Color("394f68"))
	var helmet := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.23
	sphere.height = 0.46
	sphere.radial_segments = 12
	sphere.rings = 6
	helmet.mesh = sphere
	helmet.material_override = city.mat(Color("202e38"))
	bike.add_child(helmet)
	helmet.position = Vector3(0,1.19,0.06)
	city.box(bike,Vector3(0,1.19,-0.16),Vector3(0.31,0.10,0.06),Color("9adad7"))

func make_marker() -> void:
	marker = Node3D.new()
	add_child(marker)
	var ring := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = 3.0
	mesh.outer_radius = 3.3
	mesh.rings = 24
	mesh.ring_segments = 12
	ring.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("ffce63")
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = m
	marker.add_child(ring)
	ring.position.y = 0.15
	city.add_signboard(marker,Vector3(0,4.0,0),"CHECKPOINT",Color("ffdc7a"))
	city.box(marker,Vector3(0,2.0,0),Vector3(0.12,3.6,0.12),Color("ffcf65"))

func make_traffic() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in range(16):
		var v := Node3D.new()
		add_child(v)
		var kind: int = i%3
		var color: Color = [Color("d7b94c"),Color("dce6dd"),Color("a65343")][kind]
		var width: float = 1.3 if kind==0 else 1.8
		var length: float = 2.4 if kind==0 else (4.0 if kind==1 else 6.5)
		city.box(v,Vector3(0,0.7,0),Vector3(width,1.2,length),color)
		city.box(v,Vector3(0,1.4,0.1),Vector3(width*0.92,0.7,length*0.64),Color("283b42") if kind==0 else Color("64818d"))
		for x in [-1,1]:
			for z in [-1,1]:
				var wheel := cylinder(v,Vector3(x*width*0.48,0.37,z*length*0.31),0.34,0.23,Color("232a2c"))
				wheel.rotation.z = PI/2
			city.box(v,Vector3(x*width*0.28,0.73,-length/2-0.02),Vector3(0.32,0.18,0.08),Color("fff4c6"))
			city.box(v,Vector3(x*width*0.28,0.73,length/2+0.02),Vector3(0.32,0.18,0.08),Color("e04c3d"))
		# Closed four-road loop, left-hand driving. Spawn spread deterministically.
		var cx: float = rng.randi_range(-3,2)*64.0
		var cz: float = rng.randi_range(-3,2)*64.0
		if i<4:
			cx = (-1 if i%2==0 else 0)*64.0
			cz = (-1 if i<2 else 0)*64.0
		var lane := 2.8
		var route := [Vector3(cx-lane,0,cz-lane),Vector3(cx+64+lane,0,cz-lane),Vector3(cx+64+lane,0,cz+64+lane),Vector3(cx-lane,0,cz+64+lane)]
		v.position = route[0].lerp(route[1],rng.randf())
		traffic.append({"node":v,"route":route,"next":1,"speed":rng.randf_range(5.0,9.5)})

func load_missions() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/missions.json"))
	if raw is Array: missions = validate_missions(raw)
	# Optional local mod file; only coordinates on the existing road grid are accepted.
	if FileAccess.file_exists("user://missions.json"):
		var mods: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://missions.json"))
		if mods is Array: missions.append_array(validate_missions(mods))

func validate_missions(raw: Array) -> Array:
	var result: Array = []
	for entry in raw:
		if not entry is Dictionary: continue
		if not entry.has_all(["title","pickup","drop","reward","seconds"]): continue
		if not entry.title is String: continue
		var valid := true
		for key in ["pickup","drop"]:
			if not entry[key] is Array or entry[key].size()!=2:
				valid = false
				break
			for v in entry[key]:
				if not (v is float or v is int) or absf(float(v))>256.0 or fposmod(float(v),64.0)!=0.0:
					valid = false
		if not valid or not (entry.reward is float or entry.reward is int) or not (entry.seconds is float or entry.seconds is int): continue
		result.append({"title":str(entry.title).left(72),"pickup":entry.pickup,"drop":entry.drop,"reward":clampi(int(entry.reward),1,1000),"seconds":clampf(float(entry.seconds),20.0,600.0)})
		if result.size()>=100: break
	return result

func load_save() -> void:
	if not FileAccess.file_exists(SAVE): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not d is Dictionary: return
	coins = clampi(int(d.get("coins",0)),0,9999999)
	completed = clampi(int(d.get("completed",0)),0,999999)
	owned = [0]
	var items: Variant = d.get("owned",[])
	if items is Array:
		for item in items:
			var index := int(item)
			if index>=0 and index<BIKES.size() and not owned.has(index): owned.append(index)
	selected = int(d.get("selected",0))
	if not owned.has(selected): selected = 0
	best_time = maxf(0.0,float(d.get("best_time",0.0)))
	var records: Variant = d.get("ghost",[])
	if records is Array:
		for row in records.slice(0,2400):
			if row is Array and row.size()==4:
				best_record.append(row)

func save_game() -> void:
	if is_smoke: return
	var f := FileAccess.open(SAVE,FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"coins":coins,"completed":completed,"owned":owned,"selected":selected,"best_time":best_time,"ghost":best_record}))

func target() -> Vector3:
	if trial_active: return trial_target
	if missions.is_empty() or mission_stage==2: return rider.position
	var a: Array = missions[mission_index]["pickup" if mission_stage==0 else "drop"]
	return Vector3(float(a[0]),0,float(a[1]))

func start_mission(index: int) -> void:
	if missions.is_empty(): return
	trial_active = false
	if is_instance_valid(ghost): ghost.hide()
	mission_index = posmod(index,missions.size())
	mission_stage = 0
	mission_time = float(missions[mission_index]["seconds"])
	marker.position = target()
	marker.show()
	message("NEW JOB: "+str(missions[mission_index]["title"]))

func process_mission(delta: float) -> void:
	if trial_active:
		update_trial(delta)
		return
	if mission_stage==2 or missions.is_empty(): return
	mission_time -= delta
	if mission_time <= 0.0:
		mission_stage = 2
		marker.hide()
		message("TIME UP · Press M for another job")
		return
	if flat_distance(rider.position,target())<4.6 and absf(speed)<7.0:
		if mission_stage==0:
			mission_stage = 1
			marker.position = target()
			message("PARCEL COLLECTED · Deliver it safely")
		else:
			coins += int(missions[mission_index]["reward"])+int(maxf(mission_time,0.0)*0.5)
			completed += 1
			mission_stage = 2
			marker.hide()
			message("DELIVERED! · Press M for next job or G for garage")
			save_game()

func flat_distance(a: Vector3,b: Vector3) -> float:
	return Vector2(a.x-b.x,a.z-b.z).length()

func pressed(action: String) -> bool:
	return Input.is_action_pressed(action) or bool(active_inputs.get(action,false))

func _physics_process(delta: float) -> void:
	if paused or menu_open or lan_panel.visible: return
	clock += delta
	var accel: float = float(BIKES[selected]["accel"])
	var max_speed: float = float(BIKES[selected]["speed"])
	if fuel<=0.0: max_speed = 5.0
	if health<=0.0: max_speed = minf(max_speed,7.0)
	if wet: max_speed *= 0.87
	if pressed("throttle"):
		speed = move_toward(speed,max_speed,accel*delta)
	elif pressed("brake"):
		speed = move_toward(speed,-4.0,15.0*delta)
	else:
		speed = move_toward(speed,0.0,3.2*delta)
	var steer: float = float(pressed("left"))-float(pressed("right"))
	if absf(speed)>0.3:
		rider.rotate_y(steer*clampf(absf(speed)/4.0,0.0,1.0)*(1.75 if not wet else 1.28)*delta*signf(speed))
	bike.rotation.z = lerpf(bike.rotation.z,-steer*clampf(absf(speed)/20.0,0.0,1.0)*0.36,minf(1.0,delta*7.0))
	var forward := -rider.transform.basis.z
	rider.velocity.x = forward.x*speed
	rider.velocity.z = forward.z*speed
	rider.velocity.y -= 16.0*delta
	var old := rider.position
	rider.move_and_slide()
	if rider.get_slide_collision_count()>0:
		for i in range(rider.get_slide_collision_count()):
			if absf(rider.get_slide_collision(i).get_normal().y)<0.6 and absf(speed)>3.0:
				hit()
				break
	if absf(rider.position.x)>278.0 or absf(rider.position.z)>278.0 or rider.position.y < -5.0:
		reset_rider()
	var travelled := flat_distance(old,rider.position)
	if travelled<10.0:
		trip += travelled
		fuel = maxf(0.0,fuel-travelled*0.014)
	city.stream(rider.position)
	contact_cooldown = maxf(0.0,contact_cooldown-delta)
	update_traffic(delta)
	process_mission(delta)
	if flat_distance(rider.position,Vector3.ZERO)<6.5 and absf(speed)<1.0 and not trial_active:
		fuel = minf(100.0,fuel+delta*24.0)
		health = minf(100.0,health+delta*24.0)
	var desired := rider.position+rider.transform.basis*Vector3(0,4.0,8.3)
	var aim := rider.position+forward*4.5+Vector3(0,0.9,0)
	if first_person:
		desired = rider.position+rider.transform.basis*Vector3(0,1.25,-0.32)
		aim = desired+forward*10.0
	camera.position = camera.position.lerp(desired,minf(1.0,delta*9.0))
	if camera.position.distance_to(aim)>0.05: camera.look_at(aim)
	save_timer += delta
	if save_timer>15.0:
		save_timer = 0.0
		save_game()

func hit() -> void:
	if contact_cooldown>0.0: return
	health = maxf(0.0,health-absf(speed)*0.6)
	speed *= 0.28
	contact_cooldown = 0.8
	message("WATCH THE ROAD · Bike condition reduced")

func update_traffic(delta: float) -> void:
	for t in traffic:
		var v: Node3D = t.node
		var to: Vector3 = t.route[t.next]
		var offset := to-v.position
		if offset.length()<0.3:
			t.next = (int(t.next)+1)%t.route.size()
			to = t.route[t.next]
			offset = to-v.position
		if offset.length()>0.01:
			v.position = v.position.move_toward(to,float(t.speed)*delta)
			v.rotation.y = atan2(-offset.x,-offset.z)
		var distance := flat_distance(v.position,rider.position)
		v.visible = distance<105.0
		if distance<2.0 and absf(speed)>2.0: hit()

func reset_rider() -> void:
	rider.position = Vector3(-2.8,0.72,3.0)
	rider.rotation = Vector3.ZERO
	rider.velocity = Vector3.ZERO
	speed = 0.0
	fuel = maxf(fuel,15.0)
	health = maxf(health,20.0)
	if trial_active:
		trial_active = false
		mission_stage = 2
		marker.hide()
		if is_instance_valid(ghost): ghost.hide()
	city.stream(rider.position)
	message("BACK AT DECCAN GARAGE · Stop at the junction to repair")

func toggle_weather() -> void:
	wet = not wet
	apply_weather()

func apply_weather() -> void:
	var sky := Color("1e304e") if night else (Color("778e9a") if wet else Color("a9c8d1"))
	env.background_color = sky
	env.fog_light_color = sky
	env.fog_density = 0.009 if wet else 0.003
	sun.light_energy = 0.18 if night else (0.63 if wet else 1.05)
	env.ambient_light_energy = 0.48 if night else 0.75
	if is_instance_valid(rain_lines): rain_lines.visible = wet

func buy_or_select(index: int) -> void:
	if not owned.has(index):
		if coins<int(BIKES[index]["cost"]):
			message("NOT ENOUGH CREDITS · Complete more deliveries")
			return
		coins -= int(BIKES[index]["cost"])
		owned.append(index)
	selected = index
	build_bike()
	save_game()
	refresh_garage()

func start_trial() -> void:
	if menu_open: toggle_garage()
	reset_rider()
	mission_stage = 2
	trial_active = true
	trial_time = 0.0
	trial_sample = 0.0
	trial_started = false
	recording.clear()
	marker.position = trial_target
	marker.show()
	if not is_instance_valid(ghost):
		ghost = Node3D.new()
		add_child(ghost)
		city.box(ghost,Vector3(0,0.25,0),Vector3(0.5,0.8,1.5),Color("63c6cf"))
		city.add_signboard(ghost,Vector3(0,1.7,0),"BEST GHOST",Color("9effee"))
	ghost.visible = not best_record.is_empty()
	ghost.position = rider.position
	message("TIME TRIAL · Race north to the finish. Timer starts on throttle.")

func update_trial(delta: float) -> void:
	if not trial_started:
		if not pressed("throttle"): return
		trial_started = true
	trial_time += delta
	trial_sample += delta
	if trial_sample>=0.1:
		trial_sample -= 0.1
		if recording.size()<2400: recording.append([rider.position.x,rider.position.y,rider.position.z,rider.rotation.y])
	if ghost.visible and not best_record.is_empty():
		var index := mini(int(trial_time*10.0),best_record.size()-1)
		var p: Array = best_record[index]
		ghost.position = Vector3(float(p[0]),float(p[1]),float(p[2]))
		ghost.rotation.y = float(p[3])
	if flat_distance(rider.position,trial_target)<4.6:
		if best_time<=0.0 or trial_time<best_time:
			best_time = trial_time
			best_record = recording.duplicate(true)
			message("NEW PERSONAL BEST · %.2f sec" % trial_time)
		else: message("TRIAL COMPLETE · %.2f sec" % trial_time)
		trial_active = false
		ghost.hide()
		marker.hide()
		save_game()
	elif trial_time>=240.0:
		trial_active = false
		ghost.hide()
		marker.hide()
		message("TRIAL TIME LIMIT · Press T to retry")

func panel(parent: Control) -> PanelContainer:
	var p := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045,0.085,0.12,0.93)
	style.border_color = Color("405761")
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel",style)
	parent.add_child(p)
	return p

func label(parent: Control,text: String,font_size: int,color: Color = Color("e9efee")) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func button(parent: Control,text: String,action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(72,40)
	b.add_theme_font_size_override("font_size",15)
	parent.add_child(b)
	b.pressed.connect(action)
	return b

func place(c: Control,anchors: Vector4,offsets: Vector4) -> void:
	c.anchor_left = anchors.x
	c.anchor_top = anchors.y
	c.anchor_right = anchors.z
	c.anchor_bottom = anchors.w
	c.offset_left = offsets.x
	c.offset_top = offsets.y
	c.offset_right = offsets.z
	c.offset_bottom = offsets.w

func make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme := Theme.new()
	theme.default_font_size = 17
	ui.theme = theme
	rain_lines = preload("res://scripts/rain.gd").new()
	ui.add_child(rain_lines)
	rain_lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rain_lines.hide()
	var top := panel(ui)
	place(top,Vector4(0,0,0,0),Vector4(16,16,420,125))
	var top_col := VBoxContainer.new()
	top.add_child(top_col)
	label(top_col,"PUNE // RIDER   ·   DECCAN STREETS",19,Color("ffce73"))
	hud = label(top_col,"",17)
	objective = label(top_col,"",15,Color("9ee8d5"))
	var map := panel(ui)
	place(map,Vector4(1,0,1,0),Vector4(-204,16,-16,204))
	map_view = preload("res://scripts/minimap.gd").new()
	map.add_child(map_view)
	map_view.set("game",self)
	map_view.custom_minimum_size = Vector2(160,160)
	var lan_button := button(ui,"LAN / J",toggle_lan)
	place(lan_button,Vector4(1,0,1,0),Vector4(-204,213,-16,253))
	var audio_button := button(ui,"SOUND / B",toggle_audio)
	place(audio_button,Vector4(1,0,1,0),Vector4(-204,260,-16,300))
	var notes := panel(ui)
	place(notes,Vector4(0.5,0,0.5,0),Vector4(-265,150,265,193))
	notice = label(notes,"",16,Color("ffdb89"))
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var actions := panel(ui)
	place(actions,Vector4(0.5,1,0.5,1),Vector4(-370,-64,370,-10))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_child(row)
	button(row,"JOB M",next_job)
	button(row,"GARAGE G",toggle_garage)
	button(row,"TRIAL T",start_trial)
	button(row,"RAIN N",toggle_weather)
	button(row,"NIGHT L",toggle_night)
	button(row,"CAM C",toggle_camera)
	button(row,"HELP H",toggle_help)
	button(row,"PAUSE P",toggle_pause)
	var drive_left := HBoxContainer.new()
	ui.add_child(drive_left)
	place(drive_left,Vector4(0,1,0,1),Vector4(16,-139,202,-75))
	make_touch(drive_left,"◀","left")
	make_touch(drive_left,"▶","right")
	var drive_right := HBoxContainer.new()
	ui.add_child(drive_right)
	place(drive_right,Vector4(1,1,1,1),Vector4(-202,-139,-16,-75))
	make_touch(drive_right,"BRAKE","brake")
	make_touch(drive_right,"GO","throttle")
	garage = panel(ui)
	place(garage,Vector4(0.5,0.5,0.5,0.5),Vector4(-260,-225,260,225))
	garage_list = VBoxContainer.new()
	garage.add_child(garage_list)
	garage.hide()
	help_panel = panel(ui)
	place(help_panel,Vector4(0.5,0.5,0.5,0.5),Vector4(-285,-175,285,175))
	var h := VBoxContainer.new()
	help_panel.add_child(h)
	label(h,"WELCOME TO PUNE // RIDER",25,Color("ffce73"))
	label(h,"W / UP: accelerate     S / DOWN: brake / reverse\nA / D or arrows: steer     R: return to garage\nM: next delivery     G: bike garage     T: time trial\nN: monsoon     L: night     C: camera     P: pause\nStop in the gold rings to collect and deliver.\nStop at the central junction to refuel and repair.\nGold dot = objective. Teal arrow = you.\nAll districts are stylized fictional layouts.",17)
	button(h,"RESUME RIDING",toggle_help)
	help_panel.hide()
	make_lan_panel()
	message("START RIDING · W/A/S/D or touch buttons · H for help")

func make_touch(parent: HBoxContainer,text: String,action: String) -> void:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(88,62)
	parent.add_child(b)
	touch_buttons[action] = b
	b.button_down.connect(func(): active_inputs[action]=true)
	b.button_up.connect(func(): active_inputs[action]=false)

func next_job() -> void:
	if missions.is_empty(): return
	if menu_open: return
	if trial_active: start_mission(mission_index)
	else: start_mission(mission_index+1)

func toggle_night() -> void:
	night = not night
	apply_weather()

func toggle_camera() -> void:
	first_person = not first_person
	bike.visible = not first_person

func toggle_pause() -> void:
	paused = not paused
	active_inputs.clear()
	touch_ids.clear()
	message("PAUSED · Press P or PAUSE to resume" if paused else "BACK ON THE ROAD")

func toggle_help() -> void:
	if menu_open or lan_panel.visible: return
	help_panel.visible = not help_panel.visible
	paused = help_panel.visible
	active_inputs.clear()
	touch_ids.clear()

func toggle_garage() -> void:
	if help_panel.visible or lan_panel.visible: return
	menu_open = not menu_open
	garage.visible = menu_open
	active_inputs.clear()
	touch_ids.clear()
	if menu_open: refresh_garage()

func refresh_garage() -> void:
	for child in garage_list.get_children():
		garage_list.remove_child(child)
		child.queue_free()
	label(garage_list,"DECCAN GARAGE  /  %d CR" % coins,23,Color("ffce73"))
	label(garage_list,"Own your ride. Every delivery counts.",16)
	for i in range(BIKES.size()):
		var data: Dictionary = BIKES[i]
		var line := HBoxContainer.new()
		garage_list.add_child(line)
		var details := label(line,"%s\n%d km/h · %d CR" % [data.name,int(float(data.speed)*3.6),data.cost],17)
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var caption := "ACTIVE" if selected==i else ("SELECT" if owned.has(i) else "BUY")
		var b := button(line,caption,buy_or_select.bind(i))
		b.disabled = selected==i or (not owned.has(i) and coins<int(data.cost))
	button(garage_list,"CLOSE / G",toggle_garage)

func message(s: String) -> void:
	if is_instance_valid(notice):
		notice.text = s
		(notice.get_parent() as Control).show()
	toast_time = 4.0

func _process(delta: float) -> void:
	if not is_instance_valid(hud): return
	lan_status.text = lan.status
	if audio_enabled:
		engine_audio.pitch_scale = 0.75+absf(speed)*0.045
		engine_audio.volume_db = -30.0 if paused or menu_open or lan_panel.visible else (-22.0+minf(absf(speed)*0.35,8.0))
	if toast_time>0.0 and not paused:
		toast_time -= delta
		if toast_time<=0.0: (notice.get_parent() as Control).hide()
	hud.text = "%s  ·  %s\n%03d km/h  |  %d CR  |  %d jobs\nFUEL %d%%  ·  CONDITION %d%%  ·  %.2f km" % [city.district(rider.position),"MONSOON" if wet else ("NIGHT" if night else "DAY"),int(absf(speed)*3.6),coins,completed,int(fuel),int(health),trip/1000.0]
	if paused: objective.text = "PAUSED — press P to continue"
	elif trial_active:
		objective.text = "NORTH SPRINT · %.1fs · %dm · PB %s" % [trial_time,int(flat_distance(rider.position,target())),("%.2fs" % best_time) if best_time>0.0 else "—"]
	elif mission_stage!=2 and not missions.is_empty():
		var direction := target()-rider.position
		var heading := "N" if absf(direction.z)>=absf(direction.x) and direction.z<0 else ("S" if absf(direction.z)>=absf(direction.x) else ("E" if direction.x>0 else "W"))
		objective.text = "%s: %s\n%d m %s · %ds remaining" % ["PICKUP" if mission_stage==0 else "DELIVER",missions[mission_index].title,int(flat_distance(rider.position,target())),heading,int(maxf(mission_time,0.0))]
	else: objective.text = "FREE RIDE · M for a new job · T for time trial"

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.physical_keycode:
		KEY_G: toggle_garage()
		KEY_M: next_job()
		KEY_N: toggle_weather()
		KEY_L: toggle_night()
		KEY_C: toggle_camera()
		KEY_R: reset_rider()
		KEY_T: start_trial()
		KEY_P: toggle_pause()
		KEY_H: toggle_help()
		KEY_J: toggle_lan()
		KEY_B: toggle_audio()
		KEY_ESCAPE:
			if lan_panel.visible: toggle_lan()
			elif menu_open: toggle_garage()
			elif help_panel.visible: toggle_help()
			else: toggle_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		active_inputs.clear()
		touch_ids.clear()
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func smoke_test() -> void:
	# Headless integration checks; normal player progress is never touched.
	assert(missions.size()>=8,"mission definitions")
	assert(city.chunks.size()==9,"initial streamed chunks")
	assert(traffic.size()==16,"traffic creation")
	start_mission(0)
	rider.position = target()+Vector3(0,0.72,0)
	speed = 0.0
	process_mission(0.01)
	assert(mission_stage==1,"pickup transition")
	rider.position = target()+Vector3(0,0.72,0)
	process_mission(0.01)
	assert(mission_stage==2 and coins>0 and completed==1,"delivery transition")
	coins = 500
	buy_or_select(1)
	assert(selected==1 and owned.has(1) and coins==50,"purchase")
	toggle_weather()
	assert(wet,"weather")
	city.stream(Vector3(192,0,192))
	assert(city.chunks.size()==9,"chunk streaming")
	start_trial()
	assert(trial_active and marker.visible,"time trial")
	print("PUNE_RIDER_SMOKE_OK")
	get_tree().quit(0)

func _input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch: return
	if event.pressed:
		if paused or menu_open or lan_panel.visible: return
		for action in touch_buttons:
			var b: Button = touch_buttons[action]
			if b.get_global_rect().has_point(event.position):
				touch_ids[event.index] = action
				active_inputs[action] = true
				get_viewport().set_input_as_handled()
				return
	elif touch_ids.has(event.index):
		var action: String = touch_ids[event.index]
		touch_ids.erase(event.index)
		active_inputs[action] = touch_ids.values().has(action)
		get_viewport().set_input_as_handled()

func make_lan_panel() -> void:
	lan_panel = panel(ui)
	place(lan_panel,Vector4(0.5,0.5,0.5,0.5),Vector4(-270,-170,270,170))
	var col := VBoxContainer.new()
	lan_panel.add_child(col)
	label(col,"RIDE TOGETHER · LAN ALPHA",23,Color("ffce73"))
	label(col,"Native desktop only · Same Wi-Fi / trusted LAN.\nNo account, internet server, or shared economy.",16)
	var ip := LineEdit.new()
	ip.placeholder_text = "Host IP (example: 192.168.1.10)"
	col.add_child(ip)
	lan_status = label(col,"Offline",16,Color("9ee8d5"))
	button(col,"HOST ON THIS COMPUTER",lan.host)
	button(col,"JOIN HOST",func(): lan.join(ip.text.strip_edges()))
	button(col,"DISCONNECT",lan.leave)
	button(col,"CLOSE",toggle_lan)
	lan_panel.hide()

func toggle_lan() -> void:
	if menu_open or help_panel.visible: return
	lan_panel.visible = not lan_panel.visible
	active_inputs.clear()
	touch_ids.clear()

func make_audio() -> void:
	engine_audio = AudioStreamPlayer.new()
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = 22050
	var bytes := PackedByteArray()
	bytes.resize(44100)
	for i in range(22050):
		var t := float(i)/22050.0
		var wave := sin(TAU*55.0*t)*0.48+sin(TAU*110.0*t)*0.26+sin(TAU*165.0*t)*0.12
		bytes.encode_s16(i*2,int(wave*15000.0))
	stream.data = bytes
	engine_audio.stream = stream
	engine_audio.volume_db = -23.0
	add_child(engine_audio)

func toggle_audio() -> void:
	audio_enabled = not audio_enabled
	if audio_enabled: engine_audio.play()
	else: engine_audio.stop()
	message("ENGINE SOUND ON" if audio_enabled else "ENGINE SOUND OFF")
