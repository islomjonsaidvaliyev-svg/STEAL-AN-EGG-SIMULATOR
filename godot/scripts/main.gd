extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
var player: CharacterBody3D
var hud: Label
var status_label: Label
var joystick_origin := Vector2.ZERO
var joystick_touch := -1
var joystick := Vector2.ZERO
var egg_nodes: Array[Area3D] = []
var robot_income_timer := 0.0
var coins := 100
var eggs := 0
var speed_points := 0
var robot_count := 0

func _ready() -> void:
    _build_world()
    _spawn_player()
    _build_ui()
    _refresh_ui()

func _material(color: Color, metallic := 0.0, roughness := 0.65) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = roughness
    return m

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    n.mesh = mesh
    n.position = pos
    n.material_override = _material(color, 0.15)
    parent.add_child(n)
    return n

func _cylinder(parent: Node3D, name: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.name = name
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    n.mesh = mesh
    n.position = pos
    n.material_override = _material(color, 0.1)
    parent.add_child(n)
    return n

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.65, 0.9)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.25
    add_child(sun)

    _box(self, "OceanFloor", Vector3(0, -1.1, 0), Vector3(180, 1, 180), Color(0.025, 0.16, 0.24))
    _cylinder(self, "CentralHub", Vector3.ZERO, 18, 1.0, Color(0.12, 0.2, 0.32))
    _cylinder(self, "HubNeonRing", Vector3(0, 0.54, 0), 18.4, 0.12, Color(0.1, 0.85, 1.0))
    _box(self, "ArenaFloor", Vector3(0, 0.65, -9), Vector3(9, 0.3, 6), Color(0.22, 0.12, 0.3))
    _box(self, "EggConveyor", Vector3(0, 0.85, 9), Vector3(13, 0.4, 2.4), Color(0.14, 0.2, 0.28))
    for i in range(10):
        var x := -5.5 + float(i) * 1.22
        _cylinder(self, "ConveyorRoller", Vector3(x, 0.82, 9), 0.42, 0.22, Color(0.1, 0.75, 0.95))
    for i in range(6):
        var angle := TAU * float(i) / 6.0
        var p := Vector3(cos(angle) * 29, 0, sin(angle) * 29)
        _build_base(i + 1, p, angle)
    for i in range(5):
        var p := Vector3(-8 + i * 4, 1.6, 3.0)
        _spawn_egg(p, i)
    for i in range(6):
        var angle := TAU * float(i) / 6.0
        var p := Vector3(cos(angle) * 47, 0, sin(angle) * 47)
        _cylinder(self, "WorldIsland_%02d" % i, p, 8.5, 1.1, [Color(0.2,0.55,0.32),Color(0.3,0.48,0.7),Color(0.55,0.34,0.2)][i % 3])
        _cylinder(self, "WorldPortal_%02d" % i, p + Vector3(0,1.5,0), 2.2, 0.18, Color(0.25,0.85,1.0))
    for i in range(6):
        var p := Vector3(-13 + i * 5.2, 0.2, -20)
        _box(self, "Treadmill_%d" % i, p, Vector3(4.2,0.35,6.5), Color(0.15,0.2,0.3))
        _box(self, "TreadmillBelt_%d" % i, p + Vector3(0,0.22,0), Vector3(3.7,0.08,5.8), Color(0.05,0.8,0.95))

func _build_base(index: int, p: Vector3, angle: float) -> void:
    var base := Node3D.new()
    base.name = "PlayerBase_%d" % index
    base.position = p
    base.rotation.y = -angle
    add_child(base)
    _box(base, "BasePlatform", Vector3(0,0.1,0), Vector3(12,0.5,10), Color(0.12,0.2,0.3))
    _box(base, "BackWall", Vector3(0,3,-4.7), Vector3(12,6,0.25), Color(0.15,0.65,0.85))
    _box(base, "LeftGlassWall", Vector3(-5.85,2.2,0), Vector3(0.18,4.4,9.5), Color(0.2,0.65,0.85))
    _box(base, "RightGlassWall", Vector3(5.85,2.2,0), Vector3(0.18,4.4,9.5), Color(0.2,0.65,0.85))
    for slot in range(8):
        var sx := -4.2 + float(slot % 4) * 2.8
        var sz := -2.3 + float(slot / 4) * 4.0
        _cylinder(base, "RobotStand_%d" % slot, Vector3(sx,0.55,sz), 0.85, 0.65, Color(0.3,0.42,0.55))

func _spawn_egg(pos: Vector3, index: int) -> void:
    var egg := Area3D.new()
    egg.name = "EggPickup_%d" % index
    egg.position = pos
    egg.collision_layer = 0
    egg.collision_mask = 1
    var shape_node := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.15
    shape_node.shape = shape
    egg.add_child(shape_node)
    var body := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.78
    sphere.height = 1.55
    body.mesh = sphere
    body.material_override = _material([Color(1,0.75,0.2),Color(0.4,0.85,1),Color(0.85,0.45,1)][index % 3], 0.1)
    egg.add_child(body)
    var label := Label3D.new()
    label.text = "EGG"
    label.position.y = 1.25
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    egg.add_child(label)
    egg.body_entered.connect(_on_egg_body_entered.bind(egg))
    add_child(egg)
    egg_nodes.append(egg)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PlayerScript)
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.55
    capsule.height = 1.9
    var visual := MeshInstance3D.new()
    visual.mesh = capsule
    visual.position.y = 0.95
    visual.material_override = _material(Color(0.2,0.75,1.0), 0.15)
    player.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.55
    shape.height = 1.9
    collision.shape = shape
    collision.position.y = 0.95
    player.add_child(collision)
    player.position = Vector3(0,1.1,0)
    add_child(player)
    var camera := Camera3D.new()
    camera.position = Vector3(0,7,11)
    camera.rotation_degrees = Vector3(-28,0,0)
    camera.current = true
    player.add_child(camera)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18,18)
    panel.size = Vector2(330,116)
    layer.add_child(panel)
    var col := VBoxContainer.new()
    panel.add_child(col)
    hud = Label.new()
    hud.add_theme_font_size_override("font_size", 22)
    col.add_child(hud)
    status_label = Label.new()
    status_label.text = "Tuxumlar yoniga boring va yig'ing!"
    status_label.add_theme_font_size_override("font_size", 16)
    col.add_child(status_label)
    var hatch := Button.new()
    hatch.text = "🥚  ROBOT OCHISH"
    hatch.custom_minimum_size = Vector2(230,58)
    hatch.position = Vector2(18,145)
    hatch.pressed.connect(_hatch_egg)
    layer.add_child(hatch)
    var pad := Control.new()
    pad.name = "TouchPad"
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.position = Vector2(28,-205)
    pad.size = Vector2(180,180)
    layer.add_child(pad)
    var ring := ColorRect.new()
    ring.position = Vector2(0,0)
    ring.size = Vector2(170,170)
    ring.color = Color(0.1,0.25,0.4,0.35)
    pad.add_child(ring)
    var knob := ColorRect.new()
    knob.name = "Knob"
    knob.position = Vector2(57,57)
    knob.size = Vector2(56,56)
    knob.color = Color(0.25,0.8,1,0.8)
    pad.add_child(knob)
    pad.gui_input.connect(_on_pad_input.bind(pad, knob))

func _on_pad_input(event: InputEvent, pad: Control, knob: ColorRect) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            joystick_touch = event.index
            joystick_origin = pad.global_position + pad.size * 0.5
            _set_joystick(event.position, knob)
        elif event.index == joystick_touch:
            joystick_touch = -1
            joystick = Vector2.ZERO
            knob.position = Vector2(57,57)
    elif event is InputEventScreenDrag and event.index == joystick_touch:
        _set_joystick(event.position, knob)

func _set_joystick(point: Vector2, knob: ColorRect) -> void:
    var delta := point - joystick_origin
    if delta.length() > 58:
        delta = delta.normalized() * 58
    joystick = Vector2(delta.x / 58.0, delta.y / 58.0)
    knob.position = Vector2(57,57) + delta

func _on_egg_body_entered(body: Node3D, egg: Area3D) -> void:
    if body != player:
        return
    eggs += 1
    egg.queue_free()
    egg_nodes.erase(egg)
    status_label.text = "+1 tuxum olindi!"
    _refresh_ui()

func _hatch_egg() -> void:
    if eggs < 1:
        status_label.text = "Avval tuxum yig'ing!"
        return
    eggs -= 1
    robot_count += 1
    var rarity := "COMMON"
    var roll := randf()
    if roll > 0.96:
        rarity = "LEGENDARY"
    elif roll > 0.78:
        rarity = "RARE"
    var robot := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.65
    mesh.height = 1.3
    robot.mesh = mesh
    robot.material_override = _material(Color(1,0.65,0.2) if rarity == "LEGENDARY" else Color(0.35,0.85,1))
    robot.position = player.global_position + Vector3(2,1,0)
    add_child(robot)
    coins += 15
    status_label.text = "%s robot chiqdi! +15 Coin" % rarity
    _refresh_ui()

func _refresh_ui() -> void:
    if hud:
        hud.text = "🪙 %d Coins     ⚡ %d Speed     🥚 %d Eggs     🤖 %d Robots" % [coins, speed_points, eggs, robot_count]

func _process(delta: float) -> void:
    if player and player.has_method("set"):
        player.set("joystick_vector", joystick)
        if player.global_position.distance_to(Vector3(0, player.global_position.y, -20)) < 5:
            speed_points += int(delta * 2.0)
            coins += int(delta)
    robot_income_timer += delta
    if robot_income_timer >= 5.0:
        robot_income_timer = 0.0
        coins += robot_count * 2
        _refresh_ui()
