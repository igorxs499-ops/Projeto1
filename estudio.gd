extends Node3D
const DISPLAY_FONT = preload("res://interface/Cinzel.ttf")
const STONE = preload("res://pedra.gdshader")
const VERSIONS := ["verdrak","verdrak_lod1","verdrak_lod2","verdrak_lod3","verdrak_mobile"]
const POSES := ["Repouso","Respiração","Caminhada","Corrida","Rugido","Mordida","Garras",
    "Cauda","Sopro de fogo","Abrir asas","Decolagem","Voo","Planar","Mergulho","Pouso","Dano","Morte"]
const CYCLES := [0,1,2,3,11,12]
const GOLD := Color("#d2b47c")
const IVORY := Color("#f2ead8")
const MUTED := Color("#abb5aa")
var anim: AnimationPlayer
var asset: Node3D
var cam := Camera3D.new()
var view_world := WorldEnvironment.new()
var stage := MeshInstance3D.new()
var key_light: DirectionalLight3D
var rim_light: DirectionalLight3D
var glow_light: DirectionalLight3D
var camera_pivot := Vector3(0,2.47,-.96)
var current_pivot := camera_pivot
var yaw := -.81
var elevation := .20
var zoom := 10.9
var current_zoom := zoom
var drag := false
var in_head := false
var play_index := 0
var playing := true
var menu: OptionButton
var badge: Label
var pause: Button
var fire: GPUParticles3D
var scene_mode := false

func _ready() -> void:
    setup_3d()
    setup_controls()
    set_asset(0)
    update_camera(1.0)
    var args := OS.get_cmdline_user_args()
    if args.size() >= 2 and args[0] == "--captura":
        if args.size() >= 3 and args[2] == "cabeca":
            toggle_focus()
            update_camera(1.0)
        await get_tree().process_frame
        await RenderingServer.frame_post_draw
        get_tree().quit(get_viewport().get_texture().get_image().save_png(args[1]))

func make_light(direction: Vector3, tint: Color, power: float, shadow := false) -> DirectionalLight3D:
    var light := DirectionalLight3D.new()
    add_child(light)
    light.rotation_degrees = direction
    light.light_color = tint
    light.light_energy = power
    light.shadow_enabled = shadow
    light.directional_shadow_max_distance = 37.0
    return light

func setup_3d() -> void:
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color("#92a298")
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.tonemap_exposure = .73
    e.adjustment_enabled = true
    e.adjustment_contrast = 1.075
    e.adjustment_saturation = .86
    view_world.environment = e
    add_child(view_world)
    stage.mesh = PlaneMesh.new()
    stage.mesh.size = Vector2(160,160)
    var rock := ShaderMaterial.new()
    rock.shader = STONE
    stage.material_override = rock
    add_child(stage)
    stage.position.y = -.075
    add_child(cam)
    cam.projection = Camera3D.PROJECTION_ORTHOGONAL
    cam.current = true
    cam.far = 110
    key_light = make_light(Vector3(-44,35,-12), Color("#ffe2b6"),1.26,true)
    rim_light = make_light(Vector3(-21,-159,0), Color("#9fbd9f"),.93)
    glow_light = make_light(Vector3(-23,-42,3), Color("#d2e1e5"),.49)
    light_profile()

func light_profile() -> void:
    var e := view_world.environment
    e.background_color = Color("#242825") if scene_mode else Color("#0b1416")
    e.ambient_light_energy = .78 if scene_mode else .63
    e.fog_enabled = not scene_mode
    e.fog_light_color = Color("#39403c")
    e.fog_density = .011
    e.fog_height = -.38
    e.fog_height_density = .17
    rim_light.light_energy = .59 if scene_mode else .98

func make_label(parent: Control, string: String, px: int, tint: Color, display := false) -> Label:
    var label := Label.new()
    label.text = string
    label.add_theme_font_size_override("font_size",px)
    label.add_theme_color_override("font_color",tint)
    label.add_theme_color_override("font_shadow_color",Color("#101515"))
    label.add_theme_constant_override("shadow_offset_y",2)
    if display:
        label.add_theme_font_override("font",DISPLAY_FONT)
    parent.add_child(label)
    return label

func style(fill: Color, outline: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = fill
    s.border_color = outline
    s.set_border_width_all(1)
    s.set_corner_radius_all(4)
    s.content_margin_left = 12
    s.content_margin_right = 12
    s.content_margin_top = 8
    s.content_margin_bottom = 8
    return s

func theme_for(control: Control) -> void:
    control.add_theme_stylebox_override("normal",style(Color("#101915ec"),Color("#485447")))
    control.add_theme_stylebox_override("hover",style(Color("#203127"),GOLD))
    control.add_theme_stylebox_override("pressed",style(Color("#25352c"),GOLD))
    control.add_theme_stylebox_override("focus",style(Color("#182520"),GOLD))
    control.add_theme_color_override("font_color",IVORY)
    control.add_theme_font_size_override("font_size",15)

func setup_controls() -> void:
    var canvas := CanvasLayer.new()
    add_child(canvas)
    var heading := VBoxContainer.new()
    canvas.add_child(heading)
    heading.position = Vector2(33,24)
    heading.add_theme_constant_override("separation",0)
    make_label(heading,"VERDRAK",57,IVORY,true)
    make_label(heading,"Dragão Esmeralda",17,GOLD,true)
    var footer := VBoxContainer.new()
    canvas.add_child(footer)
    footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    footer.offset_top=-134
    footer.offset_left=34
    footer.offset_right=1216
    footer.add_theme_constant_override("separation",9)
    badge=make_label(footer,"",17,GOLD,true)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation",8)
    footer.add_child(actions)

    menu=OptionButton.new()
    menu.custom_minimum_size.x=208
    for motion in POSES:
        menu.add_item(motion)
    theme_for(menu)
    actions.add_child(menu)
    menu.item_selected.connect(set_motion)
    pause=Button.new()
    pause.text="Pausar"
    pause.pressed.connect(toggle_play)
    theme_for(pause)
    actions.add_child(pause)
    make_option(actions, ["LOD 0","LOD 1","LOD 2","LOD 3","Mobile"],set_asset)
    make_option(actions, ["Corpo","Cabeça","Frente","Perfil","Topo","Costas"],set_view)
    var lights := Button.new()
    lights.text="Trocar luz"
    lights.pressed.connect(func(): scene_mode=not scene_mode; light_profile())
    theme_for(lights)
    actions.add_child(lights)
    make_label(footer,"Arraste para girar   ·   Role para aproximar   ·   Espaço para pausar",14,MUTED)

func make_option(parent: Control, labels: Array, callback: Callable) -> void:
    var select := OptionButton.new()
    for label in labels:
        select.add_item(label)
    select.item_selected.connect(callback)
    theme_for(select)
    parent.add_child(select)

func set_asset(index: int) -> void:
    var packed := load("res://assets/%s.glb" % VERSIONS[index]) as PackedScene
    if not packed:
        return
    if is_instance_valid(asset):
        remove_child(asset)
        asset.queue_free()
    asset=packed.instantiate()
    add_child(asset)
    anim=asset.find_children("*","AnimationPlayer",true,false).front() as AnimationPlayer
    for i in anim.get_animation_list().size():
        var clip := anim.get_animation_list()[i]
        if i in CYCLES:
            anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
    var mesh := asset.find_children("*","MeshInstance3D",true,false).front() as MeshInstance3D
    var surface := mesh.mesh.surface_get_material(0).duplicate() as BaseMaterial3D
    surface.metallic_specular = .26
    surface.emission_energy_multiplier = .56
    mesh.set_surface_override_material(0,surface)
    badge.text = ["LOD 0","LOD 1","LOD 2","LOD 3","Mobile"][index]
    setup_fire()
    set_motion(play_index)

func set_motion(index: int) -> void:
    play_index=index
    if anim:
        var clips := anim.get_animation_list()
        if index < clips.size():
            anim.play(clips[index])
            anim.seek(0.0,true)
            playing=true
            pause.text="Pausar"

func toggle_play() -> void:
    if not anim:
        return
    if playing:
        anim.pause()
    else:
        anim.play()
    playing=not playing
    pause.text="Pausar" if playing else "Reproduzir"

func setup_fire() -> void:
    var skeleton := asset.find_children("*","Skeleton3D",true,false).front() as Skeleton3D
    var socket := BoneAttachment3D.new()
    skeleton.add_child(socket)
    socket.bone_name="Head"
    fire=GPUParticles3D.new()
    socket.add_child(fire)
    fire.position=Vector3(0,.92,0)
    fire.emitting=false
    fire.amount=96
    fire.lifetime=.62
    var p := ParticleProcessMaterial.new()
    p.direction=Vector3(0,1,0)
    p.spread=10.0
    p.gravity=Vector3(0,.30,0)
    p.initial_velocity_min=9.0
    p.initial_velocity_max=14.0
    p.scale_min=.13
    p.scale_max=.62
    var colors := Gradient.new()
    colors.set_color(0,Color("#ffe0a0"))
    colors.set_color(1,Color(1,.42,.06,0.0))
    colors.add_point(.42,Color("#ea702e"))
    var gradient := GradientTexture1D.new()
    gradient.gradient=colors
    p.color_ramp=gradient
    fire.process_material=p
    var q := QuadMesh.new()
    var mat := StandardMaterial3D.new()
    mat.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
    mat.vertex_color_use_as_albedo=true
    q.material=mat
    fire.draw_pass_1=q

func set_view(index: int) -> void:
    in_head=index==1
    camera_pivot=Vector3(0,4.03,2.22) if in_head else Vector3(0,2.47,-.96)
    if index in [0,1]:
        yaw=-.81 if index==0 else -.56
        elevation=.20 if index==0 else .19
        zoom=10.9 if index==0 else 3.5
    elif index==4:
        yaw=0.0
        elevation=1.54
        zoom=12.5
    else:
        yaw=[0.0,0.0,0.0,-PI*.5,0.0,PI][index]
        elevation=.08
        zoom=12.8

func toggle_focus() -> void:
    set_view(0 if in_head else 1)

func update_camera(dt: float) -> void:
    current_pivot=current_pivot.lerp(camera_pivot,minf(1,dt*8))
    current_zoom=lerpf(current_zoom,zoom,minf(1,dt*9))
    var ray := Vector3(sin(yaw)*cos(elevation),sin(elevation),cos(yaw)*cos(elevation))
    cam.position=current_pivot+ray*21
    cam.look_at(current_pivot)
    cam.size=current_zoom

func _process(dt: float) -> void:
    update_camera(dt)
    if is_instance_valid(fire) and anim:
        var onset := anim.current_animation_position
        fire.emitting=play_index==8 and playing and onset>.94 and onset<2.37

func _unhandled_input(e: InputEvent) -> void:
    if e is InputEventMouseButton:
        if e.button_index==MOUSE_BUTTON_LEFT:
            drag=e.pressed
        elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            zoom=clampf(zoom*(.91 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.10),1.9,24.0)
    if e is InputEventMouseMotion and drag:
        yaw-=e.relative.x*.008
        elevation=clampf(elevation+e.relative.y*.008,-.54,1.54)
    if e is InputEventScreenDrag:
        yaw-=e.relative.x*.008
        elevation=clampf(elevation+e.relative.y*.008,-.54,1.54)
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_SPACE:
            toggle_play()
        if e.keycode==KEY_F:
            toggle_focus()
