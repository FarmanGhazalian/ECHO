extends Control

@onready var player := $"../../Player"
const ICE := Color("56ceff")
const GOLD := Color("ffb632")
const INK := Color(0.01, 0.026, 0.05, 0.83)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var base := Vector2(28, size.y - 38)
	draw_rect(Rect2(base - Vector2(6,22), Vector2(172,36)), INK)
	draw_string(font, base, "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, ICE)
	draw_rect(Rect2(base + Vector2(23,-9), Vector2(134,7)), Color("374452"))
	draw_rect(Rect2(base + Vector2(23,-9), Vector2(1.34 * player.health,7)), ICE)
	draw_polyline(PackedVector2Array([Vector2(31,27),Vector2(42,38),Vector2(31,49),Vector2(20,38),Vector2(31,27)]), GOLD, 2, true)
	draw_circle(Vector2(31,38),3,GOLD)
	var center := Vector2(size.x - 76,76)
	draw_circle(center,51,INK)
	for radius in [24,48]:
		draw_arc(center,radius,0,TAU,64,Color("53647a"),1,true)
	var yaw: float = player.pivot.rotation.y
	draw_set_transform(center,yaw)
	var boss := get_node_or_null("../../Choir")
	if not boss:
		boss = get_node_or_null("../../Aegis")
	var arena := get_node_or_null("../../Access/North")
	var depth := 30 if arena or has_node("../../Access/Bulkhead") or boss else 24
	var width := 16 if arena or boss else 12
	var zoom := 45.0 / depth
	draw_rect(Rect2((Vector2(-width*0.5,-12) - Vector2(player.position.x,player.position.z)) * zoom, Vector2(width,depth) * zoom), Color("53647a"),false,1)
	if arena:
		var director := arena.get_parent()
		for enemy in director.enemies:
			_blip(enemy,zoom)
		if boss and boss.guard_health() > 0:
			_blip(boss.minion,zoom)
	draw_set_transform(center,0)
	draw_colored_polygon(PackedVector2Array([Vector2(0,-7),Vector2(5,5),Vector2(0,2),Vector2(-5,5)]), ICE)
	draw_set_transform(Vector2.ZERO,0)

	if player.hurt > 0:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.9,0.02,0.01,player.hurt * 0.58))
	if boss:
		_draw_choir(boss)
		return
	if arena:
		_draw_wave(arena.get_parent())
		return
	var bot := get_node_or_null("../../Sentinel")
	var scout := get_node_or_null("../../Scout")
	if scout and (not bot or not bot.exposed or scout.state == scout.State.CHARGE):
		bot = scout
	var creature := false
	for path in ["../../Stalker","../../Matron","../../Pulse","../../Lance","../../Flicker","../../Custodian","../../Bastion","../../Prism"]:
		var unit := get_node_or_null(path)
		if unit and (unit.exposed or unit.health == 0) and (not bot or unit.state == unit.State.CHARGE):
			bot = unit
			creature = path in ["../../Stalker","../../Matron"]
	if bot and (bot.exposed or bot.health == 0):
		var pos := Vector2(size.x * 0.5 - 128,86)
		var title: String = bot.designation + "    /    SECURITY ALERT"
		if creature:
			title = bot.designation + "    /    HUNTING"
		if bot.designation == "PRISM" and bot.repeat_delay > 0:
			title = "PRISM    /    SECOND SHOT"
		if bot.health == 0:
			title = bot.designation + "    /    DESTROYED"
		elif bot.state == bot.State.CHARGE:
			title = bot.designation + "    /    MOVE TO EVADE"
			if bot.radial:
				title = bot.designation + "    /    EXIT RING"
			elif bot.tracking_seconds > 0 and bot.clock > bot.charge_time - bot.tracking_seconds:
				title = bot.designation + "    /    TRACKING"
				if bot.designation == "CUSTODIAN":
					title = "CUSTODIAN    /    SHIELDED"
		draw_rect(Rect2(pos - Vector2(10,22),Vector2(276,43)), INK)
		draw_string(font,pos,title,HORIZONTAL_ALIGNMENT_CENTER,256,17,Color("ff8064"))
		draw_rect(Rect2(pos + Vector2(0,8),Vector2(256.0 * bot.health / bot.max_health,5)),Color("ff4336"))

func _draw_choir(boss: Node) -> void:
	if boss.health == 0 or boss.state == boss.State.DORMANT:
		return
	var font := ThemeDB.fallback_font
	var p := Vector2(size.x/2-221,76)
	var title := "THE CHOIR    /    II" if boss.health <= boss.HALF else "THE CHOIR    /    I"
	var hint := "Aim for the heart"
	var maximum: int = boss.MAX_HP
	if boss.name == "Aegis":
		title = "AEGIS    /    %d of 3" % boss.stage()
		hint = "Target the core"
		maximum = boss.TOTAL
	if boss.state == boss.State.WINDUP:
		hint = "LEAVE THE CIRCLE" if boss.circle else "SIDESTEP"
		if boss.name == "Aegis" and boss.crossing:
			hint = "DODGE DIAGONALLY"
		if boss.in_danger():
			draw_arc(size*0.5,39,-1.57,-1.57+TAU*boss.remaining/boss.duration,48,Color("ff6336"),4,true)
		else:
			hint = "CLEAR"
		hint += "    %.1f" % boss.remaining
	elif boss.state == boss.State.BREAK:
		hint = "SHIELDED   /   Reload"
	draw_rect(Rect2(p-Vector2(10,21),Vector2(462,47)),INK)
	draw_string(font,p,title,HORIZONTAL_ALIGNMENT_LEFT,442,17)
	draw_string(font,p,hint,HORIZONTAL_ALIGNMENT_RIGHT,442,17,GOLD)
	draw_rect(Rect2(p+Vector2(0,9),Vector2(442,7)),Color("4a2c32"))
	draw_rect(Rect2(p+Vector2(0,9),Vector2(442.0*boss.health/maximum,7)),Color("ff4237"))
	if boss.guard_health() > 0:
		var unit = boss.minion
		var alert: String = unit.designation+"   /   "+("DODGE" if unit.state == unit.State.CHARGE else "HOSTILE")
		draw_rect(Rect2(22,137,200,30),INK)
		draw_string(font,Vector2(32,158),alert,HORIZONTAL_ALIGNMENT_LEFT,190,16,Color("ff9a74"))

func _blip(unit: Node3D, zoom: float) -> void:
	var offset: Vector3 = unit.position-player.position
	draw_circle(Vector2(offset.x,offset.z)*zoom,3.5,Color("ff6146"))

func _draw_wave(director: Node) -> void:
	var row := 0
	for enemy in director.enemies:
		var pos := Vector2(30,120+row*46)
		var title: String = enemy.designation
		if enemy.state == enemy.State.CHARGE:
			title += "    /    EXIT RING" if enemy.radial else "    /    EVADE"
			if enemy.designation == "CUSTODIAN" and enemy.protected_now():
				title = "CUSTODIAN    /    SHIELDED"
		elif enemy.designation == "PRISM" and enemy.repeat_delay > 0:
			title = "PRISM    /    SECOND SHOT"
		draw_rect(Rect2(pos-Vector2(8,19),Vector2(237,37)),INK)
		draw_string(ThemeDB.fallback_font,pos,title,HORIZONTAL_ALIGNMENT_LEFT,222,15,Color("ff9867"))
		draw_rect(Rect2(pos+Vector2(0,6),Vector2(220.0*enemy.health/enemy.max_health,4)),Color("ff4939"))
		row += 1
