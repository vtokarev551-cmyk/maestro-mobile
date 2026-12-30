extends Node3D
const RADIUS := 12
var mats: Array[StandardMaterial3D] = []
var blocks := {}
var player: CharacterBody3D
var status: Label
var ip: LineEdit
var selected := 0
var names := ["Трава","Земля","Камень","Песок"]

func _ready() -> void:
    player = $Player
    for c in [Color("#4d9b55"),Color("#8b6748"),Color("#777d85"),Color("#d0b36b")]:
        var m := StandardMaterial3D.new()
        m.albedo_color = c
        mats.append(m)
    for x in range(-RADIUS,RADIUS+1):
        for z in range(-RADIUS,RADIUS+1):
            add_block(Vector3i(x,0,z),0)
            add_block(Vector3i(x,-1,z),1)
    build_ui()
    Network.status_changed.connect(func(s): status.text=s)

func add_block(cell: Vector3i, kind: int) -> void:
    if blocks.has(cell): return
    var b := StaticBody3D.new()
    b.position = Vector3(cell)
    var mesh := MeshInstance3D.new()
    mesh.mesh = BoxMesh.new()
    mesh.material_override = mats[kind]
    b.add_child(mesh)
    var shape := CollisionShape3D.new()
    shape.shape = BoxShape3D.new()
    b.add_child(shape)
    add_child(b)
    blocks[cell]=b

func target_cell() -> Vector3i:
    var cam: Camera3D = player.get_node("Head/Camera3D")
    var start := cam.global_position
    var finish := start - cam.global_transform.basis.z * 6.0
    var query := PhysicsRayQueryParameters3D.create(start,finish)
    query.exclude=[player.get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty(): return Vector3i(99999,99999,99999)
    return Vector3i((hit.position + hit.normal * 0.1).floor())

func place_block() -> void:
    var cell := target_cell()
    if cell.x != 99999: add_block(cell,names.size()-1 if selected >= mats.size() else selected)

func break_block() -> void:
    var cell := target_cell()
    if blocks.has(cell):
        blocks[cell].queue_free()
        blocks.erase(cell)

func build_ui() -> void:
    var layer: CanvasLayer = $UI
    var panel := VBoxContainer.new()
    panel.position=Vector2(12,10)
    layer.add_child(panel)
    var title := Label.new()
    title.text="MAESTRO MISHA  •  SURVIVAL"
    title.add_theme_font_size_override("font_size",22)
    panel.add_child(title)
    status=Label.new()
    status.text="Мир готов"
    panel.add_child(status)
    var net := HBoxContainer.new()
    panel.add_child(net)
    ip=LineEdit.new()
    ip.placeholder_text="IP сервера"
    ip.text="127.0.0.1"
    net.add_child(ip)
    button(net,"Создать мир",func(): Network.host_game())
    button(net,"Подключиться",func(): Network.join_game(ip.text))
    var bottom := HBoxContainer.new()
    bottom.position=Vector2(12,660)
    layer.add_child(bottom)
    button(bottom,"Поставить",place_block)
    button(bottom,"Сломать",break_block)
    button(bottom,"Админка",func(): status.text="Админ-команды требуют серверной авторизации")
    button(bottom,"Системы",func(): status.text="Мини-игры: "+", ".join(GameSystems.MINI_GAMES))
    var pad := GridContainer.new()
    pad.columns=3
    pad.position=Vector2(18,480)
    layer.add_child(pad)
    var blank := Control.new()
    blank.custom_minimum_size=Vector2(48,48)
    pad.add_child(blank)
    touch_button(pad,"▲","forward")
    blank=Control.new()
    blank.custom_minimum_size=Vector2(48,48)
    pad.add_child(blank)
    touch_button(pad,"◀","left")
    touch_button(pad,"▼","back")
    touch_button(pad,"▶","right")
    var jump := Button.new()
    jump.text="ПРЫЖОК"
    jump.position=Vector2(1100,550)
    layer.add_child(jump)
    jump.pressed.connect(player.request_jump)
    var palette := HBoxContainer.new()
    palette.position=Vector2(420,600)
    layer.add_child(palette)
    for i in range(names.size()):
        button(palette,names[i],func(): selected=i)

func button(parent: Node, caption: String, action: Callable) -> void:
    var b := Button.new()
    b.text=caption
    b.pressed.connect(action)
    parent.add_child(b)

func touch_button(parent: Node, caption: String, axis: String) -> void:
    var b := Button.new()
    b.text=caption
    b.custom_minimum_size=Vector2(48,48)
    b.button_down.connect(func(): player.set_touch_axis(axis,true))
    b.button_up.connect(func(): player.set_touch_axis(axis,false))
    parent.add_child(b)
