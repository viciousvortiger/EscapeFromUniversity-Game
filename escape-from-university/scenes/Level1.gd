extends Control

# ---------- Nodes (null-safe) ----------
@onready var bg: TextureRect              = get_node_or_null("Bg")
@onready var dim: ColorRect               = get_node_or_null("Dim")
@onready var hotspots: Control            = get_node_or_null("Hotspots")
@onready var door_btn: Button             = get_node_or_null("Hotspots/DoorBtn")
@onready var desk_btn: Button             = get_node_or_null("Hotspots/DeskBtn")
@onready var poster_btn: Button           = get_node_or_null("Hotspots/PosterBtn")
@onready var note_btn: Button             = get_node_or_null("Hotspots/NoteBtn")

@onready var modal_blocker: ColorRect     = get_node_or_null("ModalBlocker")
@onready var keypad_panel: PanelContainer = get_node_or_null("KeypadPanel")
@onready var code_lbl: Label              = get_node_or_null("KeypadPanel/VBox/CodeBox/CodeLbl")
@onready var keypad_grid: GridContainer   = get_node_or_null("KeypadPanel/VBox/Grid")
@onready var keypad_close: Button         = get_node_or_null("KeypadPanel/VBox/CloseBtn")

@onready var hint_panel: PanelContainer   = get_node_or_null("HintPanel")
@onready var hint_lbl: RichTextLabel      = get_node_or_null("HintPanel/VBox/HintLbl")
@onready var hint_close: Button           = get_node_or_null("HintPanel/VBox/CloseHint")

@onready var toast: Label                 = get_node_or_null("Toast")
@onready var fade: ColorRect              = get_node_or_null("Fade")

# ---------- Gameplay ----------
const NEXT_SCENE := ""             # بعداً راهرو
const CORRECT_CODE := "2513"
const CODE_LEN := 4

var door_unlocked := false
var current_code := ""

# DEBUG: نمایش باکس‌های هات‌اسپات (H برای toggle)
var debug_visible := true

func _ready() -> void:
	_fix_base_layout_black_bg()
	_place_hotspots_rel_centered()
	_style_hotspots_debug(debug_visible)
	_setup_modal_keypad()
	_setup_hint()
	_setup_toast()
	_connect_signals()
	_fade_in()
	set_process_unhandled_input(true)

# ================= BASE LAYOUT =================
func _fix_base_layout_black_bg() -> void:
	anchors_preset = PRESET_FULL_RECT
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH

	if bg: bg.visible = false

	if dim:
		dim.anchors_preset = PRESET_FULL_RECT
		dim.color = Color(0,0,0,1)
		dim.mouse_filter = MOUSE_FILTER_IGNORE

	if hotspots:
		hotspots.anchors_preset = PRESET_FULL_RECT
		hotspots.mouse_filter = MOUSE_FILTER_PASS

	if fade:
		fade.anchors_preset = PRESET_FULL_RECT
		fade.color = Color(0,0,0,1)
		fade.mouse_filter = MOUSE_FILTER_IGNORE

	if modal_blocker:
		modal_blocker.anchors_preset = PRESET_FULL_RECT
		modal_blocker.color = Color(0,0,0,0.5)
		modal_blocker.visible = false
		modal_blocker.mouse_filter = MOUSE_FILTER_STOP

	if keypad_panel:
		keypad_panel.visible = false
		keypad_panel.anchors_preset = PRESET_CENTER
		keypad_panel.custom_minimum_size = Vector2(420, 520)

	if hint_panel:
		hint_panel.visible = false
		hint_panel.anchors_preset = PRESET_BOTTOM_WIDE
		hint_panel.offset_left = 64
		hint_panel.offset_right = -64
		hint_panel.offset_bottom = -32

# ============== RELATIVE HOTSPOTS (Centered) ==============
func _set_hotspot_rect(node: Control, x: float, y: float, w: float, h: float) -> void:
	if node == null: return
	node.anchor_left = clamp(x, 0.0, 1.0)
	node.anchor_top = clamp(y, 0.0, 1.0)
	node.anchor_right = clamp(x + w, 0.0, 1.0)
	node.anchor_bottom = clamp(y + h, 0.0, 1.0)
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0

func _place_hotspots_rel_centered() -> void:
	# همه نزدیک مرکز صفحه تا راحت دیده/کلیک شوند
	_set_hotspot_rect(door_btn,   0.58, 0.22, 0.28, 0.54)  # راستِ مرکز (در)
	_set_hotspot_rect(desk_btn,   0.30, 0.62, 0.40, 0.24)  # پایینِ مرکز (میز)
	_set_hotspot_rect(poster_btn, 0.16, 0.26, 0.22, 0.26)  # چپِ بالا (پوستر)
	_set_hotspot_rect(note_btn,   0.46, 0.70, 0.10, 0.10)  # یادداشت کوچک

# ============== DEBUG STYLES FOR HOTSPOTS ==============
func _make_style(bg_color: Color, border_color: Color, border_px: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.border_width_top = border_px
	sb.border_width_bottom = border_px
	sb.border_width_left = border_px
	sb.border_width_right = border_px
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	return sb

func _apply_debug_style(btn: Button, show: bool, title: String) -> void:
	if btn == null: return
	btn.text = title if show else ""
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	if show:
		var base  := _make_style(Color(1,1,1,0.16), Color(1,1,1,0.6), 2)
		var hover := _make_style(Color(1,1,1,0.28), Color(1,1,1,0.9), 2)
		var press := _make_style(Color(1,1,1,0.36), Color(1,1,1,1.0), 2)
		btn.add_theme_stylebox_override("normal", base)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", press)
		btn.add_theme_color_override("font_color", Color(0,0,0,0.95))
		btn.add_theme_font_size_override("font_size", 18)
		

	else:
		# پاک کردن استایل‌ها
		btn.remove_theme_stylebox_override("normal")
		btn.remove_theme_stylebox_override("hover")
		btn.remove_theme_stylebox_override("pressed")
		btn.remove_theme_color_override("font_color")
		btn.remove_theme_font_size_override("font_size")
		btn.text = ""

func _style_hotspots_debug(show: bool) -> void:
	_apply_debug_style(door_btn,   show, "Door")
	_apply_debug_style(desk_btn,   show, "Desk")
	_apply_debug_style(poster_btn, show, "Poster")
	_apply_debug_style(note_btn,   show, "Note")

# ============== KEYPAD =================
func _setup_modal_keypad() -> void:
	if keypad_panel == null:
		return
	var title := keypad_panel.get_node_or_null("VBox/Title") as Label
	if title:
		title.text = "قفل عددی"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	if code_lbl:
		code_lbl.text = "— — — —"
		code_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		code_lbl.add_theme_font_size_override("font_size", 24)

	if keypad_grid and keypad_grid.get_child_count() == 0:
		keypad_grid.columns = 3
		var buttons := [
			"1","2","3",
			"4","5","6",
			"7","8","9",
			"پاک","0","تایید",
		]
		for t in buttons:
			var b := Button.new()
			b.text = t
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.size_flags_vertical = SIZE_EXPAND_FILL
			b.pressed.connect(func(): _on_keypad_button(t))
			keypad_grid.add_child(b)

	if keypad_close:
		keypad_close.pressed.connect(func():
			keypad_panel.visible = false
			if modal_blocker: modal_blocker.visible = false
		)

# ============== HINT =================
func _setup_hint() -> void:
	if hint_lbl:
		hint_lbl.bbcode_enabled = true
		hint_lbl.text_direction = TEXT_DIRECTION_RTL
		hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		hint_lbl.text = "[b]سرنخ:[/b] ترتیب اعداد روی پوستر: [b]۲ ۵ ۱ ۳[/b]"
	if hint_close:
		hint_close.pressed.connect(func():
			if hint_panel: hint_panel.visible = false
		)

# ============== TOAST =================
func _setup_toast() -> void:
	if toast:
		toast.visible = false
		toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		toast.text_direction = TEXT_DIRECTION_RTL
		toast.add_theme_font_size_override("font_size", 20)
		toast.modulate.a = 0.0

# ============== SIGNALS & FX =================
func _connect_signals() -> void:
	if door_btn:  door_btn.pressed.connect(_on_door_pressed)
	if desk_btn:  desk_btn.pressed.connect(_on_desk_pressed)
	if poster_btn:poster_btn.pressed.connect(_on_poster_pressed)
	if note_btn:  note_btn.pressed.connect(_on_note_pressed)

func _fade_in() -> void:
	if fade == null: return
	var tw := get_tree().create_tween()
	tw.tween_property(fade, "modulate:a", 0.0, 0.35)

# ============== INPUT: toggle debug with H ==============
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_H:
			debug_visible = not debug_visible
			_style_hotspots_debug(debug_visible)
			_show_toast("Debug ON (H)" if debug_visible else "Debug OFF (H)", 0.8)
# ================= GAMEPLAY =================
func _on_door_pressed() -> void:
	if door_unlocked:
		_show_toast("در باز است — برویم بیرون!")
		await get_tree().create_timer(0.35).timeout
		_leave_room()
	else:
		if modal_blocker: modal_blocker.visible = true
		if keypad_panel:  keypad_panel.visible = true

func _on_desk_pressed() -> void:
	_show_toast("میز به‌هم‌ریخته‌ست...")

func _on_poster_pressed() -> void:
	if hint_panel: hint_panel.visible = true

func _on_note_pressed() -> void:
	_show_toast("روی کاغذ ردّی از اعداد هست.")

func _on_keypad_button(label: String) -> void:
	if label == "پاک":
		if current_code.length() > 0:
			current_code = current_code.substr(0, current_code.length()-1)
	elif label == "تایید":
		if current_code.length() == CODE_LEN:
			if current_code == CORRECT_CODE:
				door_unlocked = true
				if keypad_panel: keypad_panel.visible = false
				if modal_blocker: modal_blocker.visible = false
				_show_toast("تق! قفل باز شد.")
			else:
				_show_toast("کد اشتباهه!")
				current_code = ""
	else:
		if current_code.length() < CODE_LEN and label.is_valid_int():
			current_code += label
	_update_code_label()

func _update_code_label() -> void:
	if code_lbl == null: return
	if current_code.length() == 0:
		code_lbl.text = "— — — —"
	else:
		var out := PackedStringArray()
		for i in range(CODE_LEN):
			if i < current_code.length():
				out.append(str(current_code[i]))
			else:
				out.append("—")
		code_lbl.text = " ".join(out)

func _show_toast(msg: String, dur := 1.2) -> void:
	if toast == null:
		return
	toast.text = msg
	toast.visible = true
	toast.modulate.a = 0.0
	var tw := get_tree().create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.15)
	tw.tween_interval(dur)
	tw.tween_property(toast, "modulate:a", 0.0, 0.25)
	tw.finished.connect(func():
		toast.visible = false
	)

func _leave_room() -> void:
	if fade == null:
		return
	var tw := get_tree().create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, 0.3)
	tw.finished.connect(func():
		if NEXT_SCENE != "" and ResourceLoader.exists(NEXT_SCENE):
			get_tree().change_scene_to_file(NEXT_SCENE)
		else:
			OS.alert("صحنهٔ بعدی (راهرو) هنوز تنظیم نشده.", "Level1")
	)
