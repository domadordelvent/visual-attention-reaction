extends Control
## Self-contained session cover. The host owns the exercise and all clocks.
const FONT = preload("res://presentation/DejaVuSans.ttf")
const ART = preload("res://presentation/exercise.svg")
const BRAIN = preload("res://presentation/brain.svg")
const ARROW = preload("res://presentation/arrow.svg")
const PLAY = preload("res://presentation/play.svg")
const LEVEL = preload("res://presentation/level.svg")
const ICONS = [preload("res://presentation/check.svg"),preload("res://presentation/error.svg"),
	preload("res://presentation/score.svg"),preload("res://presentation/clock.svg")]
const MINT = Color("83ddc8")
const WHITE = Color("f1f6fc")
const MUTED = Color("adc1d2")
const BG = Color("14202b")
var launch := Button.new()
var more := Button.new()
var selector := OptionButton.new()
var heading: String
var guide: String
var steps: Array
var catalan: bool
var totals := []
var stage := ProgressBar.new()

static func box(fill: Color, edge: Color, radius := 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	return style

static func decorate(b: Button, primary := false):
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_constant_override("h_separation",10)
	b.add_theme_constant_override("arrow_margin",14)
	for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
		var fill := Color("334657") if state == "normal" else Color("40576b")
		if primary: fill = MINT if state == "normal" else Color("a1ead9")
		if state == "disabled": fill = Color("283947")
		var style := box(fill,fill if primary else Color("526779"))
		if state == "focus": style = box(Color.TRANSPARENT,WHITE)
		style.content_margin_left = 16
		style.content_margin_right = 16
		b.add_theme_stylebox_override(state,style)
		var key: String = "font_color" if state == "normal" else "font_" + state + "_color"
		b.add_theme_color_override(key,BG if primary else WHITE)

static func track(bar: ProgressBar):
	for state in ["background","fill"]:
		var color := MINT if state == "fill" else Color("33495c")
		bar.add_theme_stylebox_override(state,box(color,color,2))
	bar.show_percentage = false

func setup(host: Control, title: String, description: String, phases: Array, begin: Callable,
		levels: Array = [], ca := false, secondary := ""):
	heading = title
	guide = description
	steps = phases
	catalan = ca
	host.add_child(stage)
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	stage.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	stage.offset_left = 20
	stage.offset_right = -20
	stage.offset_top = 8
	stage.offset_bottom = 13
	stage.hide()
	track(stage)
	host.add_child(self)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for b in [selector,more,launch]:
		add_child(b)
		decorate(b,b == launch)
	for item in levels: selector.add_icon_item(LEVEL,item)
	selector.visible = not levels.is_empty()
	selector.tooltip_text = "Dificultat" if ca else "Difficulty"
	more.visible = secondary != ""
	more.text = secondary
	more.icon = LEVEL
	more.pressed.connect(close)
	launch.icon = PLAY
	launch.text = "Comença" if ca else "Start"
	launch.pressed.connect(func():
		close()
		begin.call()
	)
	resized.connect(_layout)
	_layout()
	launch.grab_focus()

func _layout():
	var factor := minf(1.13,minf((size.x-36)/640.0,(size.y-24)/460.0))
	factor = maxf(0.1,factor)
	var origin := (size-Vector2(640,460)*factor)/2
	var left := selector.visible or more.visible
	for b in [selector,more,launch]:
		b.scale = Vector2.ONE*factor
		b.position = origin + Vector2(328 if left and b == launch else 0,395)*factor
		b.size = Vector2(312 if left else 640,54)
		if selector.visible and more.visible:
			b.size.x = 204
			b.position.x = origin.x + [selector,more,launch].find(b)*218*factor
	queue_redraw()

func close():
	hide()
	stage.hide()

func progress(value: int, maximum: int):
	stage.visible = maximum > 0 and not visible
	stage.max_value = maxi(1,maximum)
	stage.value = value

func summary(right: int, wrong: int, points: Variant, mean: Variant = null):
	totals.clear()
	if right+wrong > 0: totals = [right,wrong,points,mean]
	stage.hide()
	show()
	_layout()
	launch.grab_focus()

func line(value: String, x: float, y: float, px: int, tint := WHITE, width := -1):
	var alignment := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(FONT,Vector2(x,y),value,alignment,width,px,tint)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),BG)
	var factor := launch.scale.x
	draw_set_transform((size-Vector2(640,460)*factor)/2,0,Vector2.ONE*factor)
	draw_texture(BRAIN,Vector2(0,12),MINT)
	line("Entrenament cognitiu" if catalan else "Cognitive training",32,30,17,MINT)
	if not totals.is_empty():
		_results()
		return
	draw_texture_rect(ART,Rect2(427,22,214,166),false)
	draw_multiline_string(FONT,Vector2(0,86),heading,HORIZONTAL_ALIGNMENT_LEFT,420,37)
	draw_multiline_string(FONT,Vector2(1,151 if FONT.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,37).x < 420 else 180),guide,HORIZONTAL_ALIGNMENT_LEFT,420,18,-1,MUTED)
	draw_style_box(box(Color("1c3041"),Color("354c5f")),Rect2(0,256,640,110))
	for i in 3:
		var x := 12+i*212
		draw_circle(Vector2(x+96,291),16,Color("28494f"))
		line(str(i+1),x,297,16,MINT,192)
		line(steps[i],x,338,16,WHITE,192)
		if i<2: draw_texture(ARROW,Vector2(x+191,301),MINT)

func _results():
	line("Sessió acabada" if catalan else "Session complete",0,89,38)
	line(heading.replace("\n"," "),0,128,19,MUTED)
	draw_style_box(box(Color("1c3041"),Color("354c5f")),Rect2(0,163,640,202))
	var percent: float = float(totals[0])/(totals[0]+totals[1])
	var center := Vector2(102,264)
	draw_arc(center,73,0,TAU,128,Color("3a5164"),7,true)
	if percent>0: draw_arc(center,73,-PI/2,-PI/2+TAU*percent,128,MINT,7,true)
	line("%.1f %%" % (percent*100),2,264,25,WHITE,200)
	line("Precisió" if catalan else "Accuracy",2,290,16,MUTED,200)
	var names := ["Encerts","Errors","Punts","Temps mitjà"] if catalan else ["Correct","Errors","Hits","Mean time"]

	for i in 4:
		var x := 211+(i%2)*206
		var y := 189+floori(i/2.0)*84
		var value := str(totals[i])
		if i == 3: value = "%.0f ms" % totals[i] if totals[i] != null else "—"
		draw_texture(ICONS[i],Vector2(x,y),[MINT,Color("f1aca8"),Color("ead199"),Color("75b9f1")][i])
		line(names[i],x+30,y+17,16,MUTED)
		line(value,x+30,y+54,24)
