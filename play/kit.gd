extends RefCounted
## Local drawing primitives. No polling, input handlers or stimulus clocks.
const INK = Color("edf4fa")
const MUTED = Color("afc4d5")
const LINE = Color("395369")
const BLUE = Color("91c6ed")
const MINT = Color("87d9c9")
const PANEL = Color("1b3042")
const LOGO = preload("res://play/mark.svg")
const STEP = preload("res://presentation/level.svg")

static func box(fill := PANEL, edge := LINE, radius := 16, depth := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	if depth:
		s.shadow_color = Color("091722a0")
		s.shadow_size = depth
		s.shadow_offset = Vector2(0,depth/2.0)
	return s

static func layer(parent: Control, height := 0, index := -1) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size.y = height
	parent.add_child(c)
	if index >= 0: parent.move_child(c,index)
	if not height: c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.resized.connect(c.queue_redraw)
	return c

static func text(c: Control, value: String, x: float, y: float, px: int, tint := INK, width := -1.0):
	c.draw_string(c.get_theme_default_font(),Vector2(x,y),value,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,tint)

static func header(parent: Control, title: String, caption: String, index := 0) -> Control:
	var c := layer(parent,60,index)
	c.draw.connect(func():
		c.draw_style_box(box(Color("203e4a"),Color("345d66"),14),Rect2(0,3,54,54))
		c.draw_texture_rect(LOGO,Rect2(6,9,42,42),false,MINT)
		text(c,caption,70,19,13,MINT)
		text(c,title,69,48,25)
	)
	return c
