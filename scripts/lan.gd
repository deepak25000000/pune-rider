extends Node
# Experimental native LAN pose sharing. No public server, accounts or economy sync.
var game
var status: String = "Offline"
var avatars: Dictionary = {}
var tick: float = 0.0
const PORT: int = 24789

func _ready() -> void:
	multiplayer.peer_disconnected.connect(remove_avatar)
	multiplayer.connected_to_server.connect(func(): status = "Connected to LAN host")
	multiplayer.connection_failed.connect(func():
		leave()
		status = "Connection failed"
	)
	multiplayer.server_disconnected.connect(func():
		leave()
		status = "Host disconnected"
	)

func host() -> void:
	leave()
	if OS.has_feature("web"):
		status = "LAN unavailable in browser build"
		return
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(PORT,4)
	if error!=OK:
		status = "Cannot host (UDP port %d)" % PORT
		return
	multiplayer.multiplayer_peer = peer
	status = "Hosting · UDP %d · share your local IP" % PORT

func join(address: String) -> void:
	leave()
	if OS.has_feature("web"):
		status = "LAN unavailable in browser build"
		return
	if not address.is_valid_ip_address():
		status = "Enter host's local IP address"
		return
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(address,PORT)!=OK:
		status = "Cannot connect"
		return
	multiplayer.multiplayer_peer = peer
	status = "Connecting…"

func leave() -> void:
	var peer := multiplayer.multiplayer_peer
	if peer is ENetMultiplayerPeer: peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	for id in avatars.keys(): remove_avatar(id)
	status = "Offline"

func remove_avatar(id: int) -> void:
	if avatars.has(id):
		avatars[id].queue_free()
		avatars.erase(id)

func _process(delta: float) -> void:
	if not is_instance_valid(game): return
	var peer := multiplayer.multiplayer_peer
	if not peer is ENetMultiplayerPeer or peer.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED: return
	tick += delta
	if tick<0.12: return
	tick = 0.0
	if multiplayer.is_server():
		if multiplayer.get_peers().size()>0: relay_pose.rpc(1,game.rider.position,game.rider.rotation.y)
	else: submit_pose.rpc_id(1,game.rider.position,game.rider.rotation.y)

@rpc("any_peer","call_remote","unreliable_ordered")
func submit_pose(p: Vector3, yaw: float) -> void:
	if not multiplayer.is_server(): return
	if not p.is_finite() or not is_finite(yaw) or absf(p.x)>285 or absf(p.z)>285 or absf(p.y)>10: return
	var id := multiplayer.get_remote_sender_id()
	show_pose(id,p,yaw)
	relay_pose.rpc(id,p,yaw)

@rpc("authority","call_remote","unreliable_ordered")
func relay_pose(id: int,p: Vector3,yaw: float) -> void:
	if id!=multiplayer.get_unique_id(): show_pose(id,p,yaw)

func show_pose(id: int,p: Vector3,yaw: float) -> void:
	if not avatars.has(id):
		var new_avatar := Node3D.new()
		game.add_child(new_avatar)
		game.city.box(new_avatar,Vector3(0,0.1,0),Vector3(0.6,0.7,1.7),Color("64aaf0"))
		game.city.box(new_avatar,Vector3(0,0.8,0),Vector3(0.45,0.7,0.4),Color("e7d9a9"))
		game.city.add_signboard(new_avatar,Vector3(0,1.8,0),"LAN RIDER",Color("a2d6ff"))
		avatars[id] = new_avatar
	var avatar: Node3D = avatars[id]
	avatar.position = p
	avatar.rotation.y = yaw
