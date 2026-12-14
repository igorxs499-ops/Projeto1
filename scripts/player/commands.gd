extends RefCounted
const KEYS={KEY_E:"use",KEY_SPACE:"roll",KEY_F:"cast",KEY_R:"drink",KEY_Q:"lock",KEY_SHIFT:"sprint",KEY_C:"crouch",KEY_ESCAPE:"pause",KEY_TAB:"pause",KEY_I:"bag",KEY_M:"map",KEY_J:"book",KEY_V:"jump",KEY_T:"next",KEY_B:"guard",KEY_H:"heavy",KEY_K:"hit"}
const PAD={JOY_BUTTON_A:"use",JOY_BUTTON_X:"hit",JOY_BUTTON_Y:"heavy",JOY_BUTTON_B:"roll",JOY_BUTTON_RIGHT_SHOULDER:"cast",JOY_BUTTON_LEFT_SHOULDER:"guard",JOY_BUTTON_RIGHT_STICK:"lock",JOY_BUTTON_LEFT_STICK:"sprint",JOY_BUTTON_START:"pause",JOY_BUTTON_DPAD_UP:"drink",JOY_BUTTON_DPAD_RIGHT:"next",JOY_BUTTON_DPAD_DOWN:"jump",JOY_BUTTON_DPAD_LEFT:"bag"}
var pressed={}
var taps={}
var actions={}
var joystick=-1
var eye=-1
var stick=Vector2.ZERO
var turn=Vector2.ZERO
var touches={}
var origin=Vector2(152,554)
var charge=0.0
var queued_charge=0.0
var held=0.0
func reset():
    touches.clear()
    pressed.clear()
    taps.clear()
    turn=Vector2.ZERO
    stick=Vector2.ZERO
    eye=-1
    joystick=-1
    charge=0
    held=0
func send(k,down):
    if k=="":return
    if down:
        pressed[k]=true
        if k!="heavy":taps[k]=true
        else:charge=0
    else:
        if k=="heavy" and pressed.has(k):
            queued_charge=minf(charge/1.05,1)
            taps[k]=true
            charge=0
        pressed.erase(k)
func event(e,can_touch):
    if e is InputEventKey and not e.echo:
        send(KEYS.get(e.physical_keycode,KEYS.get(e.keycode,"")),e.pressed)
    if e is InputEventJoypadButton:send(PAD.get(e.button_index,""),e.pressed)
    if e is InputEventMouseButton and e.device!=-1:
        send({1:"hit",2:"guard",3:"lock",4:"next",5:"next"}.get(e.button_index,""),e.pressed)
    if e is InputEventMouseMotion and e.device!=-1:turn+=e.relative*.003
    if can_touch and e is InputEventScreenTouch:
        if e.pressed:
            for key in actions:
                var a=actions[key]
                if e.position.distance_to(a[0])<a[1]+9:
                    touches[e.index]=key
                    send(key,true)
                    return
            if e.position.x<410 and joystick<0:
                joystick=e.index
                origin=e.position
                stick=Vector2.ZERO
            elif eye<0:eye=e.index
        else:
            if touches.has(e.index):
                send(touches[e.index],false)
                touches.erase(e.index)
            if e.index==joystick:
                joystick=-1
                stick=Vector2.ZERO
            if e.index==eye:eye=-1
    if can_touch and e is InputEventScreenDrag:
        if joystick==e.index:stick=((e.position-origin)/82.0).limit_length()
        if eye==e.index:turn+=e.relative*.0042
func down(key):return pressed.has(key)
func tap(key):return taps.has(key)
func axis(index):
    var v=Input.get_joy_axis(0,index)
    return v if abs(v)>.19 else 0.0
func movement():
    var h=int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
    var v=int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))
    return (stick+Vector2(h,v)+Vector2(axis(JOY_AXIS_LEFT_X),axis(JOY_AXIS_LEFT_Y))).limit_length()
func update(delta):
    if down("heavy"):charge+=delta
    turn+=Vector2(axis(JOY_AXIS_RIGHT_X),axis(JOY_AXIS_RIGHT_Y))*delta*2.85
    if down("hit"):
        held-=delta
        if held<=0:
            taps.hit=true
            held=.24
    else:held=0
func clear():
    turn=Vector2.ZERO
    taps.clear()
