extends SceneTree

## Headless rule tests: levels, movement, pushing, doors, every weapon, the
## shield, hazards, pickups, special cells and a scripted match turn.
## Run: godot --headless --path . --script tests/test_gundiced.gd

const TIME_LIMIT := 60
const DICE := 1

var _failures := 0
var _actions := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: " + msg)
	else:
		_failures += 1
		print("FAIL: " + msg)


func _initialize() -> void:
	# A script error would leave a test waiting forever.
	create_timer(TIME_LIMIT).timeout.connect(func() -> void:
		print("FAIL: not done after %d s" % TIME_LIMIT)
		quit(1))
	_run()


func _run() -> void:
	await process_frame
	await _test_levels()
	await _test_move_and_walls()
	await _test_push()
	await _test_doors()
	await _test_revolver_and_shield()
	await _test_sniper()
	await _test_rpg()
	await _test_thrown()
	await _test_pickups()
	await _test_mud()
	await _test_rails()
	await _test_explosive_barrel()
	await _test_gates()
	await _test_shotgun()
	await _test_lasso()
	_test_who_plays_with_what()
	_test_sticks()
	await _test_own_controls()
	await _test_match_turn()
	print("RESULT: %d failures" % _failures)
	quit(1 if _failures > 0 else 0)


func _wait(t: float) -> void:
	await create_timer(t).timeout


func _board(layout: String) -> Board:
	var b := Board.new()
	LevelText.paint(b, layout)
	root.add_child(b)
	await process_frame
	return b


func _player(b: Board, c: Vector2i, i := 0, face := Vector2i.RIGHT) -> Player:
	var p := Player.new()
	p.index = i
	p.texture = load("res://assets/players/player%d.png" % (i + 1))
	p.board = b
	b.props.add_child(p)
	p.place(c, face)
	p.action_performed.connect(func(_cost: int) -> void: _actions += 1)
	return p


func _done(b: Board) -> void:
	b.queue_free()
	await process_frame
	await process_frame


func _test_levels() -> void:
	for lvl in Match.LEVELS:
		var b: Board = (load(lvl["path"]) as PackedScene).instantiate()
		root.add_child(b)
		await process_frame
		check(b.spawns.size() == 2, "%s: two spawns" % lvl["name"])
		check(b.is_floor(b.spawns[0]) and b.is_floor(b.spawns[1]), "%s: spawns on floor" % lvl["name"])
		check(b.used_rect().size.x > 0, "%s: has a footprint" % lvl["name"])
		check(b.get_tree().get_nodes_in_group("pickup").size() >= 2, "%s: has pickups" % lvl["name"])
		await _done(b)


func _test_move_and_walls() -> void:
	var b := await _board("#####\n#...#\n#####")
	var p := _player(b, Vector2i(1, 1))
	_actions = 0
	check(not await p.try_move(Vector2i.UP), "move into wall refused")
	check(_actions == 0, "refused move costs no AP")
	check(await p.try_move(Vector2i.RIGHT), "move onto floor")
	check(p.cell == Vector2i(2, 1) and _actions == 1, "moved one cell, one action")
	var q := _player(b, Vector2i(3, 1), 1)
	check(not await p.try_move(Vector2i.RIGHT), "can't walk into another player")
	q.queue_free()
	await _done(b)


func _test_push() -> void:
	var b := await _board("#######\n#.BB..#\n#######")
	var p := _player(b, Vector2i(1, 1))
	check(await p.try_move(Vector2i.RIGHT), "push chain of two crates")
	check(b.occupant_at(Vector2i(4, 1)) is Crate and b.occupant_at(Vector2i(3, 1)) is Crate, "both crates moved")
	await _wait(0.2)
	check(await p.try_move(Vector2i.RIGHT), "push chain again")
	check(not await p.try_move(Vector2i.RIGHT), "chain against wall refused")
	check(p.cell == Vector2i(3, 1), "player stayed put")
	await _done(b)


func _test_doors() -> void:
	# Door on the left edge of (2,2), hinged at its top end (corner between rows 1 and 2).
	var b := await _board("#####\n#...#\n#.|.#\n#####")
	var d: Door = b.get_tree().get_nodes_in_group("door")[0]
	check(d.cell_a == Vector2i(1, 2) and d.cell_b == Vector2i(2, 2), "door spans the right edge")
	check(d.position == Vector2(128, 128), "door pivots on the hinge corner")
	check(b.door_between(Vector2i(1, 1), Vector2i(2, 1)) == null, "closed door leaves the edge above it free")
	var p := _player(b, Vector2i(1, 2))
	check(b.trace(Vector2i(1, 2), Vector2i.RIGHT)["stop"] == d, "closed door stops shots across its edge")
	check(await p.try_move(Vector2i.RIGHT), "push the door open walking right")
	check(d.rotation_state == 90, "door swung a quarter turn into cell_b")
	check(d.spans(Vector2i(2, 2), Vector2i(2, 1)), "open door now lies on cell_b's top edge")
	check(b.door_between(Vector2i(1, 2), Vector2i(2, 2)) == null, "doorway edge is free once open")
	check(b.trace(Vector2i(1, 2), Vector2i.RIGHT)["stop"] == p, "shots pass the open doorway (and hit whoever stands in it)")
	check(b.trace(Vector2i(2, 1), Vector2i.DOWN)["stop"] == d, "open door blocks shots across its new edge")
	check(not await p.try_move(Vector2i.UP), "can't push the door past +90")
	check(d.rotation_state == 90 and p.cell == Vector2i(2, 2), "refused push changes nothing")
	await p.try_move(Vector2i.RIGHT)
	await p.try_move(Vector2i.UP)
	await p.try_move(Vector2i.LEFT)
	check(p.cell == Vector2i(2, 1), "walked around to the far side")
	check(await p.try_move(Vector2i.DOWN), "push the door back from above")
	check(d.rotation_state == 0 and d.spans(Vector2i(1, 2), Vector2i(2, 2)), "door swung back closed")
	await _done(b)

	# Opening the other way, and a door hinged at its far end.
	var b2 := await _board("#####\n#...#\n#.!.#\n#...#\n#####")
	var d2: Door = b2.get_tree().get_nodes_in_group("door")[0]
	check(d2.position == Vector2(128, 192), "'!' door hinges at the bottom end")
	var q := _player(b2, Vector2i(3, 2))
	await q.try_move(Vector2i.LEFT)
	await q.try_move(Vector2i.LEFT)
	check(d2.rotation_state == -90 and d2.spans(Vector2i(1, 2), Vector2i(1, 3)), "swung into cell_a, onto its bottom edge")
	check(not await q.try_move(Vector2i.DOWN), "blocked by the swung door")
	await _done(b2)


func _test_revolver_and_shield() -> void:
	var b := await _board("#########\n#.....B.#\n#########")
	var a := _player(b, Vector2i(1, 1), 0)
	var v := _player(b, Vector2i(4, 1), 1, Vector2i.LEFT)
	a.enter_aim()
	a.aim(Vector2i.RIGHT)
	await a.fire()
	check(v.is_dead(), "revolver kills the first thing in line")
	var c := b.occupant_at(Vector2i(6, 1))
	check(c is Crate, "crate behind the target untouched")
	v.queue_free()
	await process_frame

	var w := _player(b, Vector2i(3, 1), 1, Vector2i.LEFT)
	w.has_shield = true
	w.shield_dir = Vector2i.LEFT
	a.enter_aim()
	a.aim(Vector2i.RIGHT)
	await a.fire()
	check(not w.is_dead() and not w.has_shield, "front shield absorbs one shot and breaks")
	a.enter_aim()
	a.aim(Vector2i.RIGHT)
	await a.fire()
	check(w.is_dead(), "second shot kills")

	var z := _player(b, Vector2i(5, 1), 1)
	z.has_shield = true
	z.shield_dir = Vector2i.RIGHT
	z.take_hit(Vector2i.RIGHT)
	check(z.is_dead(), "shield facing away does not help")
	await _done(b)


func _test_sniper() -> void:
	var b := await _board("##########\n#..B.|..#.\n##########")
	var a := _player(b, Vector2i(1, 1))
	var v := _player(b, Vector2i(7, 1), 1)
	a.weapon = Weapons.Kind.SNIPER
	a.ammo = 2
	a.enter_aim()
	a.aim(Vector2i.RIGHT)
	await a.fire()
	await _wait(0.1)
	check(v.is_dead(), "sniper pierces crate and door")
	check(b.occupant_at(Vector2i(3, 1)) == null, "pierced crate destroyed")
	check(a.ammo == 1, "sniper used one round")
	a.enter_aim()
	await a.fire()
	check(a.weapon == Weapons.Kind.REVOLVER and a.ammo < 0, "empty special falls back to revolver")
	await _done(b)


func _test_rpg() -> void:
	var b := await _board("#########\n#.......#\n#.......#\n#.......#\n#########")
	var a := _player(b, Vector2i(1, 2))
	var v := _player(b, Vector2i(6, 2), 1, Vector2i.LEFT)
	v.has_shield = true
	v.shield_dir = Vector2i.LEFT
	var crate := Crate.new()
	crate.place(Vector2i(6, 1))
	b.props.add_child(crate)
	await process_frame
	a.weapon = Weapons.Kind.RPG
	a.ammo = 1
	a.enter_aim()
	a.aim(Vector2i.RIGHT)
	await a.fire()
	await _wait(0.1)
	check(not v.is_dead() and not v.has_shield, "shield blocks a direct RPG hit")
	check(b.occupant_at(Vector2i(6, 1)) == null, "RPG splash breaks adjacent crate")
	b.explode(Vector2i(5, 2), Vector2i.ZERO)
	check(v.is_dead(), "unshielded splash kills")
	await _done(b)


func _test_thrown() -> void:
	var b := await _board("#########\n#.......#\n#.......#\n#.......#\n#########")
	var a := _player(b, Vector2i(1, 2))
	var v := _player(b, Vector2i(6, 1), 1)
	a.weapon = Weapons.Kind.GRENADE
	a.ammo = 1
	a.enter_aim()
	for i in 3:
		a.aim(Vector2i.RIGHT)
	await a.fire()
	var hz := b.get_tree().get_nodes_in_group("hazard")
	check(hz.size() == 1 and hz[0].cells[0] == Vector2i(5, 2), "grenade lands where aimed")
	hz[0].on_turn_started(v)
	check(not v.is_dead(), "grenade waits through the opponent's turn")
	hz[0].on_turn_started(a)
	check(not v.is_dead(), "diagonal cell is outside the +")
	await _wait(0.1)

	a.weapon = Weapons.Kind.MOLOTOV
	a.ammo = 1
	a.enter_aim()
	for i in 3:
		a.aim(Vector2i.RIGHT)
	await a.fire()
	check(b.is_deadly(Vector2i(5, 1)), "molotov fire covers the +")
	_actions = 0
	await v.try_move(Vector2i.LEFT)
	check(v.is_dead(), "walking into fire kills")
	await _done(b)


func _test_pickups() -> void:
	var b := await _board("######\n#.SD.#\n######")
	var p := _player(b, Vector2i(1, 1))
	await p.try_move(Vector2i.RIGHT)
	check(p.weapon == Weapons.Kind.SNIPER and p.ammo == 2, "step on sniper pickup")
	await p.try_move(Vector2i.RIGHT)
	check(p.has_shield and p.shield_dir == Vector2i.RIGHT, "step on shield pickup, faces walk direction")
	p.enter_shield_aim()
	check(p.state == Player.State.SHIELD_AIM, "shield aim mode")
	await _done(b)


func _test_mud() -> void:
	var b := await _board("#####\n#.m.#\n#####")
	var p := _player(b, Vector2i(1, 1))
	var costs := []
	p.action_performed.connect(func(cost: int) -> void: costs.append(cost))
	p.points = 1
	check(not await p.try_move(Vector2i.RIGHT) and costs.is_empty(), "mud can't be entered with 1 AP")
	p.points = 2
	check(await p.try_move(Vector2i.RIGHT) and costs == [2], "mud costs 2 AP to enter")
	check(await p.try_move(Vector2i.RIGHT) and costs == [2, 1], "leaving it costs 1")
	await _done(b)


func _test_rails() -> void:
	var b := await _board("########\n#>>>...#\n#>|..v.#\n#....S.#\n########")
	var p := _player(b, Vector2i(1, 1))
	var crate := _crate(b, Vector2i(2, 1))
	var held := _crate(b, Vector2i(1, 2))
	var rider := _player(b, Vector2i(5, 2), 1)
	check(b.run_rails(), "rails carry what stands on them")
	check(p.cell == Vector2i(2, 1) and crate.cell == Vector2i(3, 1), "a row moves together, one cell")
	check(held.cell == Vector2i(1, 2), "a door stops a rail")
	check(rider.cell == Vector2i(5, 3) and rider.weapon == Weapons.Kind.SNIPER, "carried onto a pickup takes it")
	var wall := _crate(b, Vector2i(4, 1))
	b.run_rails()
	check(crate.cell == Vector2i(3, 1) and p.cell == Vector2i(2, 1), "nothing moves into something solid")
	wall.queue_free()
	await _done(b)
	b = await _board("####\n#>v#\n#^<#\n####")
	var ring := [_crate(b, Vector2i(1, 1)), _crate(b, Vector2i(2, 1)), _crate(b, Vector2i(2, 2))]
	b.run_rails()
	check(ring.map(func(c: Crate) -> Vector2i: return c.cell) == [Vector2i(2, 1), Vector2i(2, 2), Vector2i(1, 2)], "a ring with a gap turns")
	await _done(b)


func _test_explosive_barrel() -> void:
	var b := await _board("#########\n#...KK..#\n#.......#\n#########")
	var p := _player(b, Vector2i(1, 1))
	var near := _player(b, Vector2i(5, 2), 1)
	var far := _player(b, Vector2i(7, 1), 1)
	p.enter_aim()
	p.aim(Vector2i.RIGHT)
	await p.fire()
	check(b.occupant_at(Vector2i(4, 1)) == null and b.occupant_at(Vector2i(5, 1)) == null, "one barrel sets off the next")
	check(near.is_dead(), "standing next to one kills")
	check(not far.is_dead() and not p.is_dead(), "outside the + is safe")
	await _done(b)
	b = await _board("######\n#.K..#\n######")
	var q := _player(b, Vector2i(1, 1))
	check(await q.try_move(Vector2i.RIGHT) and b.occupant_at(Vector2i(3, 1)) is ExplosiveBarrel, "it can be pushed")
	await _done(b)


func _test_gates() -> void:
	var b := await _board("########\n#.Bx.X.#\n#..y.Y.#\n########")
	var p := _player(b, Vector2i(1, 1))
	var red := Vector2i(5, 1)
	check(b.occupant_at(red) is Gate and b.trace(Vector2i(4, 1), Vector2i.RIGHT)["stop"] is Gate, "closed gate blocks")
	await p.try_move(Vector2i.RIGHT)
	check(b.occupant_at(red) == null, "a crate on the button opens it")
	check(b.occupant_at(Vector2i(5, 2)) is Gate, "a gate of another color stays closed")
	var guest := _player(b, red, 1)
	await p.try_move(Vector2i.RIGHT)
	check(p.cell == Vector2i(3, 1) and b.occupant_at(red) == guest, "a player holds the button")
	await p.try_move(Vector2i.LEFT)
	check(b.occupant_at(red) == guest, "it doesn't close on a player")
	await guest.try_move(Vector2i.RIGHT)
	check(b.occupant_at(red) is Gate, "it closes once they are out")
	await _done(b)


func _test_shotgun() -> void:
	var b := await _board("########\n#......#\n#......#\n#......#\n########")
	var p := _player(b, Vector2i(1, 2))
	var side := _player(b, Vector2i(3, 1), 1)
	var crate := _crate(b, Vector2i(2, 3))
	var behind := _player(b, Vector2i(3, 3), 1)
	var far := _player(b, Vector2i(4, 2), 1)
	p.weapon = Weapons.Kind.SHOTGUN
	p.ammo = 2
	p.enter_aim()
	p.aim(Vector2i.RIGHT)
	await p.fire()
	check(side.is_dead(), "shotgun reaches two cells on the side")
	check(not is_instance_valid(crate) or crate.is_queued_for_deletion(), "each line stops at the first thing")
	check(not behind.is_dead(), "a crate shields whoever is behind it")
	check(not far.is_dead(), "three cells away is out of range")
	await _done(b)


func _test_lasso() -> void:
	var b := await _board("##########\n#........#\n#...S....#\n##########")
	var p := _player(b, Vector2i(1, 1))
	var v := _player(b, Vector2i(5, 1), 1)
	p.weapon = Weapons.Kind.LASSO
	p.ammo = 2
	p.enter_aim()
	p.aim(Vector2i.RIGHT)
	await p.fire()
	check(v.cell == Vector2i(2, 1) and not v.is_dead(), "lasso pulls a player next to you, unhurt")
	v.place(Vector2i(8, 1), Vector2i.LEFT)
	p.enter_aim()
	await p.fire()
	check(v.cell == Vector2i(8, 1) and p.weapon == Weapons.Kind.REVOLVER, "out of reach it catches nothing but is used up")
	var crate := _crate(b, Vector2i(4, 1))
	p.weapon = Weapons.Kind.LASSO
	p.ammo = 1
	p.enter_aim()
	await p.fire()
	check(crate.cell == Vector2i(2, 1), "it pulls crates too")
	crate.queue_free()
	await process_frame
	v.place(Vector2i(5, 1), Vector2i.LEFT)
	var fire := Hazard.new()
	fire.board = b
	fire.thrower = p
	fire.cells = [Vector2i(3, 1)] as Array[Vector2i]
	b.ground.add_child(fire)
	p.weapon = Weapons.Kind.LASSO
	p.ammo = 1
	p.enter_aim()
	await p.fire()
	check(v.is_dead() and v.cell == Vector2i(3, 1), "pulled through fire burns")
	await _done(b)


func _crate(b: Board, c: Vector2i) -> Crate:
	var crate := Crate.new()
	crate.place(c)
	b.props.add_child(crate)
	return crate


func _test_who_plays_with_what() -> void:
	Controls.refresh([] as Array[int], true)
	check(Controls.shared, "no gamepad: the keyboard is shared")
	check(Controls.may_play(0, _key(KEY_W)) and Controls.may_play(1, _key(KEY_W)), "both play on it")
	check(Controls.refresh([3] as Array[int]), "a new gamepad is noticed")
	check(not Controls.shared and Controls.devices == [-1, 3], "one gamepad: player 2 has it, player 1 the keyboard")
	check(not Controls.may_play(0, _pad(3, JOY_BUTTON_A)) and Controls.may_play(1, _pad(3, JOY_BUTTON_A)), "only its owner plays with it")
	Controls.refresh([0, 3] as Array[int])
	check(Controls.devices == [0, 3], "a second one goes to player 1; player 2 keeps theirs")
	check(not Controls.may_play(0, _key(KEY_W)), "then nobody plays on the keyboard")
	Controls.refresh([0] as Array[int])
	check(Controls.devices == [0, -1], "unplugged: that player gets the keyboard")
	check(not Controls.refresh([0] as Array[int]), "nothing changed, nothing reported")
	Controls.swapped = true
	Controls.refresh([0, 3] as Array[int], true)
	check(Controls.devices == [3, 0], "swapped with two gamepads")
	Controls.refresh([5] as Array[int], true)
	check(Controls.devices == [5, -1], "swapped with one")
	Controls.swapped = false
	Controls.always_share = true
	Controls.refresh([0, 3] as Array[int])
	check(Controls.shared and Controls.may_play(0, _pad(3, JOY_BUTTON_A)), "always share: any gamepad plays")
	Controls.always_share = false
	Controls.refresh([] as Array[int], true)


func _test_sticks() -> void:
	check(Controls.read(_stick(JOY_AXIS_LEFT_X, 0.3)) == &"", "a small push does nothing")
	check(Controls.read(_stick(JOY_AXIS_LEFT_X, 0.8)) == &"move_right", "a full push is one step")
	check(Controls.read(_stick(JOY_AXIS_LEFT_X, 1.0)) == &"", "holding it doesn't repeat")
	check(Controls.read(_stick(JOY_AXIS_LEFT_Y, 0.9)) == &"", "a diagonal isn't a second step")
	Controls.read(_stick(JOY_AXIS_LEFT_X, 0.0))
	check(Controls.read(_stick(JOY_AXIS_LEFT_Y, 1.0)) == &"", "not before it is back in the middle")
	Controls.read(_stick(JOY_AXIS_LEFT_Y, 0.0))
	check(Controls.read(_stick(JOY_AXIS_LEFT_Y, -1.0)) == &"move_up", "back in the middle it works again")
	Controls.read(_stick(JOY_AXIS_LEFT_Y, 0.0))
	check(Controls.read(_stick(JOY_AXIS_LEFT_Y, -1.0)) == &"move_up", "and again")
	Controls.read(_stick(JOY_AXIS_LEFT_Y, 0.0))


func _test_own_controls() -> void:
	Match.level_path = "res://src/levels/saloon.tscn"
	var m: Match = (load("res://src/match/match.tscn") as PackedScene).instantiate()
	root.add_child(m)
	m._dice_rng.seed = DICE  # no ties, which could outlast the wait
	Controls.refresh([0, 1] as Array[int], true)
	var t := 0.0
	while m.phase != Match.Phase.ACTIVE and t < 10.0:
		await _wait(0.1)
		t += 0.1
	var p: Player = m.players[m.current]
	await _press(_pad(1 - m.current, JOY_BUTTON_A))
	await _press(_key(KEY_SPACE))
	check(p.state == Player.State.IDLE, "out of turn, a gamepad and the keyboard do nothing")
	await _press(_pad(m.current, JOY_BUTTON_A))
	check(p.state == Player.State.AIMING, "the player's own gamepad works")
	await _press(_pad(1 - m.current, JOY_BUTTON_START))
	check(m._menu.visible, "either player can open the menu")
	await _press(_pad(m.current, JOY_BUTTON_B))
	check(not m._menu.visible and p.state == Player.State.AIMING, "closing it doesn't act in the duel")
	await _press(_pad(m.current, JOY_BUTTON_B))
	check(p.state == Player.State.IDLE, "after that the button acts again")
	Controls.refresh([] as Array[int], true)
	await _press(_key(KEY_SPACE))
	check(p.state == Player.State.AIMING, "without gamepads the keyboard takes over mid-turn")
	m.queue_free()
	await process_frame


func _press(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await process_frame
	var up := event.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()
	await process_frame


func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = true
	return e


func _pad(device: int, button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.device = device
	e.button_index = button
	e.pressed = true
	return e


func _stick(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	return e


func _test_match_turn() -> void:
	Match.level_path = "res://src/levels/saloon.tscn"
	var m: Match = (load("res://src/match/match.tscn") as PackedScene).instantiate()
	root.add_child(m)
	m._dice_rng.seed = DICE  # no ties, which could outlast the wait
	var t := 0.0
	while m.phase != Match.Phase.ACTIVE and t < 10.0:
		await _wait(0.1)
		t += 0.1
	check(m.phase == Match.Phase.ACTIVE, "match reaches an active turn after the rolls")
	check(m.ap >= 1 and m.ap <= 6, "turn AP comes from a D6")
	var p: Player = m.players[m.current]
	check(p.controllable, "active player has control")
	var before := m.ap
	for d in Grid.DIRS:
		if await p.try_move(d):
			break
	await _wait(0.05)
	check(m.ap == before - 1 or m.current != p.index, "a move spends one AP")
	if m.phase == Match.Phase.ACTIVE and m.current == p.index:
		var who := m.current
		p.end_turn_requested.emit()
		await _wait(0.6)
		check(m.current != who, "end-turn key passes to the next player")
		check(not p.controllable, "passing removes control")
		check(not m.board.ghost._path.is_empty(), "next turn shows the previous player's path")
	m.queue_free()
	await process_frame
