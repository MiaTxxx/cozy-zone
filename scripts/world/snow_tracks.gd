extends Node2D

const LIMIT := 128
const LIFETIME := 14.0
var marks: Array[Vector4] = []
var time := 0.0
var refresh := 0.0

func stamp(at: Vector2, angle: float) -> void:
	if marks.size() >= LIMIT:
		marks.pop_front()
	marks.append(Vector4(at.x,at.y,angle,time))
	queue_redraw()

func advance(delta: float, depth: float) -> void:
	time += delta
	if marks.is_empty():
		return
	if depth < 0.15:
		marks.clear()
		queue_redraw()
		return
	modulate.a = minf(depth*1.6,1.0)
	refresh -= delta
	if refresh <= 0:
		refresh = 0.15
		while not marks.is_empty() and time-marks[0].w >= LIFETIME:
			marks.pop_front()
		queue_redraw()

func _draw() -> void:
	for mark in marks:
		var fade := 1.0-smoothstep(3.0,LIFETIME,time-mark.w)
		draw_set_transform(Vector2(mark.x,mark.y),mark.z)
		draw_circle(Vector2(0.8,0.3),1.43,Color(0.98,1,1,fade*0.67))
		draw_rect(Rect2(-1.85,-0.5,1.0,1.85),Color(0.98,1,1,fade*0.6))
		draw_rect(Rect2(-1.9,-1.1,1.1,1.85),Color(0.25,0.36,0.53,fade*0.68))
		draw_circle(Vector2(0.76,-0.12),1.23,Color(0.29,0.41,0.6,fade*0.69))
		draw_circle(Vector2(0.83,0.11),0.80,Color(0.60,0.73,0.84,fade*0.82))

