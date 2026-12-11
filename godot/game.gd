extends Node3D

const PORT := 2456
const MAX_PLAYERS := 6
var player: CharacterBody3D
var camera: Camera3D
var hud: Label
var status: Label
var coins := 0
var speed_level := 0
var eggs := 0
var robots := 0
var touch_vector := Vector2.ZERO
var touch_origin := Vector2.ZERO
var active_touch := -1
var peer: ENetMultiplayerPeer
var egg_nodes: Array[Node3D] = []
var remote_players: Dictionary = {}
var net_timer := 0.0
var server_address: LineEdit

func _ready() -> void:
	_add_inputs()
	_build_environment()
	_build_map()
	_build_player()
	_build_hud()
	_spawn_eggs()
	multiplayer.peer_connected.connect(_peer_joined)
	multiplayer.peer_disconnected.connect(_peer_left)
	multiplayer.connected_to_server.connect(func(): status.text = "Connected to server")
	multiplayer.connection_failed.connect(func(): status.text = "Connection failed")
	multiplayer.server_disconnected.connect(func(): status.text = "Server disconnected")

func _add_inputs() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back", "jump"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var keys := {
		"move_left": KEY_A, "move_right": KEY_D,
		"move_forward": KEY_W, "move_back": KEY_S, "jump": KEY_SPACE
	}
	for action in keys:
		var e := InputEventKey.new()
		e.physical_keycode = keys[action]
		InputMap.action_add_event(action, e)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.65, 0.85)
	env.ambient_light_energy = 0.85
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.4
	add_child(sun)

func _mat(color: Color, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = 0.55
	return m

func _box(parent: Node, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	n.mesh = mesh
	n.position = pos
	n.material_override = _mat(color, 0.15)
	parent.add_child(n)
	return n

func _cylinder(parent: Node, label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	n.mesh = mesh
	n.position = pos
	n.material_override = _mat(color, 0.2)
	parent.add_child(n)
	return n

func _build_map() -> void:
	_box(self, "Island", Vector3(0, -0.6, 0), Vector3(66, 1, 66), Color(0.10, 0.25, 0.24))
	_cylinder(self, "CentralSpawn", Vector3(0, 0.05, 0), 8.0, 0.3, Color(0.08, 0.38, 0.72))
	_cylinder(self, "FightZone", Vector3(0, 0.25, 0), 4.8, 0.2, Color(0.72, 0.16, 0.16))
	_cylinder(self, "FightFloor", Vector3(0, 0.37, 0), 3.7, 0.08, Color(0.15, 0.18, 0.25))
	for i in range(6):
		var a := TAU * float(i) / 6.0
		var p := Vector3(cos(a) * 22.0, 0, sin(a) * 22.0)
		var c := Color.from_hsv(float(i) / 6.0, 0.65, 0.85)
		_box(self, "PlayerBase_%d" % i, p, Vector3(7, 0.55, 7), c)
		_box(self, "Treadmill_%d" % i, p + Vector3(0, 0.48, 3.7), Vector3(3.2, 0.28, 1.5), Color(0.1, 0.82, 0.7))
		var sign := Label3D.new()
		sign.text = "BASE %d" % (i + 1)
		sign.position = p + Vector3(0, 1.4, 0)
		sign.font_size = 42
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(sign)
	for i in range(10):
		var a := TAU * float(i) / 10.0
		var p := Vector3(cos(a) * 15.0, 0.15, sin(a) * 15.0)
		_cylinder(self, "RobotZone_%d" % i, p, 2.25, 0.25, Color(0.28, 0.24, 0.68))

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "LocalPlayer"
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	player.add_child(shape)
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.48
	mesh.height = 1.8
	body.mesh = mesh
	body.position.y = 0.9
	body.material_override = _mat(Color(0.12, 0.72, 1.0), 0.25)
	player.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.32
	head.mesh = head_mesh
	head.position = Vector3(0, 1.9, 0)
	head.material_override = _mat(Color(0.16, 0.82, 1.0), 0.25)
	player.add_child(head)
	camera = Camera3D.new()
	camera.position = Vector3(0, 4.2, 7.2)
	camera.rotation_degrees.x = -22
	camera.current = true
	player.add_child(camera)
	player.position = Vector3(0, 1, 10)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(14, 14)
	panel.custom_minimum_size = Vector2(340, 180)
	layer.add_child(panel)
	var col := VBoxContainer.new()
	panel.add_child(col)
	hud = Label.new()
	hud.add_theme_font_size_override("font_size", 19)
	col.add_child(hud)
	status = Label.new()
	status.text = "OFFLINE • HOST or JOIN on local network"
	col.add_child(status)
	var row := HBoxContainer.new()
	col.add_child(row)
	var host := Button.new()
	host.text = "HOST"
	host.pressed.connect(_host)
	row.add_child(host)
	server_address = LineEdit.new()
	server_address.placeholder_text = "Server IP"
	server_address.text = "127.0.0.1"
	server_address.custom_minimum_size.x = 125
	row.add_child(server_address)
	var join := Button.new()
	join.text = "JOIN"
	join.pressed.connect(func(): _join(server_address.text.strip_edges()))
	row.add_child(join)
	var upgrade := Button.new()
	upgrade.text = "SPEED + (10 COINS)"
	upgrade.pressed.connect(_upgrade_speed)
	col.add_child(upgrade)
	var fight := Button.new()
	fight.text = "FIGHT ZONE"
	fight.pressed.connect(_fight)
	col.add_child(fight)
	var jump := Button.new()
	jump.text = "JUMP"
	jump.position = Vector2(1100, 600)
	jump.size = Vector2(145, 85)
	jump.pressed.connect(func(): player.velocity.y = 7.0)
	layer.add_child(jump)
	var hint := Label.new()
	hint.text = "Touch left side to move • WASD on PC"
	hint.position = Vector2(25, 660)
	layer.add_child(hint)
	_update_hud()

func _spawn_eggs() -> void:
	for i in range(10):
		var a := TAU * float(i) / 10.0 + 0.2
		var p := Vector3(cos(a) * 15.0, 1.15, sin(a) * 15.0)
		var egg := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.62
		sphere.height = 1.05
		egg.mesh = sphere
		egg.position = p
		egg.material_override = _mat([Color(1, 0.7, 0.1), Color(0.1, 0.65, 1), Color(0.65, 0.25, 0.9)][i % 3], 0.35)
		egg.set_meta("egg_id", i)
		add_child(egg)
		egg_nodes.append(egg)

func _physics_process(delta: float) -> void:
	var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	move += touch_vector
	move = move.limit_length(1.0)
	var dir := Vector3(move.x, 0, move.y)
	if dir.length() > 0.05:
		dir = dir.normalized()
		player.velocity.x = dir.x * (7.0 + speed_level * 0.6)
		player.velocity.z = dir.z * (7.0 + speed_level * 0.6)
		player.look_at(player.global_position + dir, Vector3.UP)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, 24.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0, 24.0 * delta)
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	elif Input.is_action_just_pressed("jump"):
		player.velocity.y = 7.0
	player.move_and_slide()
	_collect_nearby()
	if multiplayer.multiplayer_peer != null:
		net_timer += delta
		if net_timer > 0.08:
			net_timer = 0.0
			if multiplayer.is_server():
				rpc("sync_player", multiplayer.get_unique_id(), player.global_position, player.rotation.y)
			else:
				rpc_id(1, "send_player", player.global_position, player.rotation.y)

func _collect_nearby() -> void:
	for egg in egg_nodes.duplicate():
		if is_instance_valid(egg) and player.global_position.distance_to(egg.global_position) < 1.8:
			egg_nodes.erase(egg)
			egg.queue_free()
			eggs += 1
			coins += 25
			robots += 1
			_update_hud()
			status.text = "EGG HATCHED • Robot #%d added to your collection" % robots

func _upgrade_speed() -> void:
	if coins < 10:
		status.text = "Collect eggs to earn more coins"
		return
	coins -= 10
	speed_level += 1
	_update_hud()
	status.text = "Speed upgraded!"

func _fight() -> void:
	if player.global_position.length() > 8.0:
		status.text = "Go to the central red Fight Zone first"
	else:
		status.text = "Fight Zone ready • Find another player to battle"

func _update_hud() -> void:
	hud.text = "SPEED %d     COINS %d\nEGGS %d       ROBOTS %d" % [speed_level, coins, eggs, robots]

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_touch == -1 and event.position.x < get_viewport().get_visible_rect().size.x * 0.55:
			active_touch = event.index
			touch_origin = event.position
			touch_vector = Vector2.ZERO
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			touch_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == active_touch:
		touch_vector = ((event.position - touch_origin) / 75.0).limit_length(1.0)

func _host() -> void:
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT, MAX_PLAYERS - 1)
	if err != OK:
		status.text = "Host failed: " + error_string(err)
		return
	multiplayer.multiplayer_peer = peer
	status.text = "HOSTING UDP %d • share your LAN IP" % PORT

func _join(ip: String) -> void:
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, PORT)
	if err != OK:
		status.text = "Join failed: " + error_string(err)
		return
	multiplayer.multiplayer_peer = peer
	status.text = "Connecting to " + ip

func _peer_joined(id: int) -> void:
	if not multiplayer.is_server():
		return
	rpc("spawn_remote", id, Vector3(randf_range(-3, 3), 1, randf_range(-7, -4)))

@rpc("authority", "reliable")
func spawn_remote(id: int, pos: Vector3) -> void:
	if id == multiplayer.get_unique_id() or remote_players.has(id):
		return
	var avatar := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	avatar.mesh = capsule
	avatar.material_override = _mat(Color(1, 0.5, 0.12))
	avatar.position = pos + Vector3(0, 0.9, 0)
	add_child(avatar)
	remote_players[id] = avatar

@rpc("any_peer", "unreliable")
func send_player(pos: Vector3, yaw: float) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	rpc("sync_player", sender, pos, yaw)

@rpc("authority", "call_local", "unreliable")
func sync_player(id: int, pos: Vector3, yaw: float) -> void:
	if remote_players.has(id):
		remote_players[id].position = pos + Vector3(0, 0.9, 0)
		remote_players[id].rotation.y = yaw

func _peer_left(id: int) -> void:
	if remote_players.has(id):
		remote_players[id].queue_free()
		remote_players.erase(id)
