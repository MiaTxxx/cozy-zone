extends Node2D

const FABRIC = preload("res://assets/sprites/props/umbrellas.png")
var actor: Node2D
var body: AnimatedSprite2D
var canopy := Sprite2D.new()
var raised := 0.0
var last: Vector2
var stride := 0.0
var side := 1
var clock := 0.0
var hand: Vector2
var elbow: Vector2
var labels := {}
var local_hero := false

func attach(walker: Node2D, hero: bool) -> void:
	actor = walker
	local_hero = hero
	body = actor.get_node("AnimatedSprite2D")
	name = "Umbrella"
	actor.add_child(self)
	last = actor.global_position
	visible = false
	canopy.texture = FABRIC
	canopy.hframes = 2
	canopy.vframes = 2
	canopy.frame = 0 if hero else 1 + str(actor.name).hash()%3
	canopy.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(canopy)
	for key in ["MarkerLabel","PromptLabel","NameLabel","ChatBubble"]:
		var label := actor.get_node_or_null(key) as Label
		if label:
			labels[label] = label.position.y

func advance(delta: float, rain: bool, depth: float, trail: Node2D, immediate: bool) -> void:
	var motion := actor.global_position-last
	last = actor.global_position
	var distance := motion.length()
	var anim := str(body.animation)
	var unavailable := not actor.visible or not body.visible or anim.begins_with("ski_") or anim.begins_with("row_") or anim.begins_with("sleep_") or anim == "work"
	if local_hero:
		unavailable = unavailable or actor.is_boating or actor.is_skiing or actor.is_lying_in_bed or actor._is_performing_action
	elif actor.has_node("BoatSprite"):
		unavailable = unavailable or actor.get_node("BoatSprite").visible
	if unavailable or depth < 0.15 or distance > 20 or anim.begins_with("sit_") or immediate:
		stride = 0
	elif distance > 0.01:
		var dir := motion/distance
		stride += distance
		while stride >= 7.0:
			stride -= 7.0
			side = -side
			trail.stamp(last-dir*stride+dir.orthogonal()*side*1.65,dir.angle()-side*0.105)
	var target := 1.0 if rain and not unavailable else 0.0
	if raised == 0 and target == 0:
		return
	raised = target if immediate or unavailable else move_toward(raised,target,delta*3.4)
	visible = raised > 0
	for label in labels:
		label.position.y = labels[label]-raised*19
	if not visible:
		return
	clock += delta
	var sign_x := -1 if body.flip_h or anim.ends_with("left") or anim.ends_with("up") else 1
	var sway := sin(clock*3.1)*0.35 + sin(clock*13.0)*clampf(distance/maxf(delta*40,0.001),0,1)*0.45
	var spread := smoothstep(0.24,1.0,raised)
	scale = Vector2.ONE*body.scale.y/0.4
	position = body.position
	var lift := 2.0 if anim.begins_with("sit_") else 0.0
	if actor.name=="CityStrollingBoy":
		lift = 0.0
		scale *= 0.91
	hand = Vector2(5.8*sign_x,-6-3*raised+lift+sway*0.35)
	elbow = Vector2(2.7*sign_x,-7+lift)
	canopy.position = Vector2(sign_x*lerpf(9,1.8,spread)+sway,-19-6*raised+lift+sway)
	canopy.rotation = -sign_x*(1.0-spread)*0.34+sway*0.035
	canopy.scale = Vector2(lerpf(0.009,0.044,spread),0.043)
	modulate.a = minf(raised*5,1)
	queue_redraw()

func _draw() -> void:
	var rim := Vector2(hand.x,canopy.position.y+5)
	var ink := Color("402733")
	draw_line(hand+Vector2(0,2),rim,ink,1.45)
	draw_line(rim,canopy.position,ink,1.45)
	draw_line(hand+Vector2(0,2),rim,Color("e9b868"),0.55)
	draw_line(elbow,hand,ink,3.0)
	draw_line(elbow,hand,Color("d08b56"),1.9)
	draw_circle(hand,1.55,ink)
	draw_circle(hand,1.05,Color("ffce94"))

