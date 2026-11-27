class_name TimingIndicator
extends Control

signal new_timings

var euh = Color(1.0, 1.0, 1.0, 1.0)

var old_timings = []
@export var timing_colors : Array[Color]
@export var timings : Array[float]
@export var total_timing = 0.0
@export var cursor_time := 0.0 : set = _set_cursor_pos
@export var important_index := -1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if old_timings != timings:
		old_timings = timings
		new_timings.emit()
		reset_timings()

func _set_cursor_pos(v : float):	
	if timings.size() > 0:
		cursor_time = clampf(v, timings[0], timings[-1])
	else:
		cursor_time = v
	
	if Engine.is_editor_hint():
		return
	
	if total_timing > 0:
		$Control/Cursor.position.x = lerp($Control/PanelContainer.get_rect().position.x,$Control/PanelContainer.get_rect().end.x, cursor_time / max(total_timing,0.001))
		$Control/Cursor.position.y = $Control/PanelContainer.position.y - 10
		
func reset_timings():
	for c in $Control/PanelContainer/HBoxContainer.get_children():
		c.queue_free()
	
	if timings.size() > 0:
		total_timing = timings[-1] - timings[0]
	
	for idx in range(len(timings)-1):
		var t1 = timings[idx]
		var t2 = timings[idx+1]
		var p = Panel.new()
		
		if timing_colors.size() > 0:
			p.modulate = timing_colors[wrapi(idx,0,int(timings.size())) % timing_colors.size()]
		else:
			p.modulate = Color.from_hsv(randf(),0.5,1.0)

		$Control/PanelContainer/HBoxContainer.add_child(p)
		p.add_theme_stylebox_override(&"panel", preload("res://Assets/flat_style_white_box.tres"))
		
		if important_index == idx and important_index < timings.size():
			p.offset_transform_enabled = true
			p.offset_transform_scale = Vector2(1.0, 1.5)

		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_stretch_ratio = abs(t1 - t2) / total_timing