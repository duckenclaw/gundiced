extends SceneTree
## Two copies of the game play online duels against each other with random actions, at
## different speeds, and must end up with the same board every time.
##   godot --headless --path . --script tests/test_online.gd
## This copy hosts and starts the other one itself.

const DUELS := 5
const TIME_LIMIT := 90.0
const LEVELS: Array[String] = ["res://src/levels/templates/showcase.tscn", "res://src/levels/saloon.tscn", "res://src/levels/corral.tscn"]
const ENDS := "user://test_online_%s.txt"

var _port := 24611  ## another one as the last argument, to run several at once
var _failures := 0
var _online: Node
var _me := "host"
var _rng := RandomNumberGenerator.new()
var _lost := ""
var _match: Match
var _steps := 0


func check(ok: bool, what: String) -> void:
	print("%s: %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		_failures += 1


func _initialize() -> void:
	create_timer(TIME_LIMIT, true, false, true).timeout.connect(func() -> void:
		print("FAIL: %s not done after %d s%s" % [_me, TIME_LIMIT, "" if _match == null or not is_instance_valid(_match)
			else ", turn of %d, phase %d, state %d" % [_match.current, _match.phase, _match.players[_match.current].state]])
		quit(1))
	_run.call_deferred()


func _run() -> void:
	_online = root.get_node("Online")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and args[-1].is_valid_int():
		_port = args[-1].to_int()
	_online.levels = LEVELS
	_online.lost.connect(func(reason: String) -> void: _lost = reason)
	if "join" in args:
		_me = "join"
		Engine.time_scale = 7.0
		Engine.max_fps = 45
		await _join_side()
	else:
		Engine.time_scale = 10.0
		await _host_side()
	quit(1 if _failures else 0)


func _host_side() -> void:
	DirAccess.remove_absolute(ENDS % _port)
	check(_online.host(_port) == OK, "hosting")
	var other := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "tests/test_online.gd", "--", "join", str(_port)])
	await _until(func() -> bool: return _online.connected)
	check(_online.connected, "the other game joined, after one with other rules was refused")
	_online.start_duel(0)
	var ends := await _play_duels()
	check(_lost == "", "the games stayed in step (%d actions)" % _steps)
	check(ends.size() == DUELS, "%d duels, with rematches and new levels" % DUELS)
	await _until(func() -> bool: return _lost != "")
	check(_lost == _online.GONE, "told that the other player left")
	check(not _online.connected and Controls.online_player == -1, "offline again")
	await _until(func() -> bool: return not OS.is_process_running(other))
	var theirs := FileAccess.get_file_as_string(ENDS % _port)
	check(theirs == "\n".join(ends) and theirs != "", "every duel ended with the same board on both sides")
	print("RESULT: %d failures" % _failures)


func _join_side() -> void:
	# First as a game with other rules.
	_online.levels = LEVELS.slice(1)
	_online.join("127.0.0.1:%d" % _port)
	await _until(func() -> bool: return _lost != "")
	check(_lost == _online.DIFFERENT, "join: refused with other rules")
	_online.levels = LEVELS
	_lost = ""
	await create_timer(0.8, true, false, true).timeout
	_online.join("127.0.0.1:%d" % _port)
	await _until(func() -> bool: return _online.connected)
	var ends := await _play_duels()
	var file := FileAccess.open(ENDS % _port, FileAccess.WRITE)
	file.store_string("\n".join(ends))
	file.close()
	check(_lost == "", "join: in step")
	_online.close()
	await create_timer(0.3, true, false, true).timeout


## Plays until every duel is over; returns the final boards.
func _play_duels() -> PackedStringArray:
	var ends: PackedStringArray = []
	while ends.size() < DUELS and _lost == "":
		await _until(func() -> bool: return current_scene is Match and current_scene != _match and current_scene.is_node_ready() or _lost != "")
		if _lost != "":
			break
		_match = current_scene
		_arm(_match)
		var n := 0
		while _match.phase != Match.Phase.OVER:
			await process_frame
			var p: Player = _match.players[_match.current]
			if _match.phase == Match.Phase.ACTIVE and _match.current == _online.me and p.can_act():
				_random_action(p, n)
				n += 1
		_steps += n
		if _lost != "":
			break
		await _until(func() -> bool: return _match._over_shown)
		ends.append(str(_match.fingerprint()))
		print("%s: duel %d over after %.1f s, %d actions here" % [_me, ends.size(), Time.get_ticks_msec() / 1000.0, n])
		if ends.size() == DUELS:
			break
		if ends.size() % 2 == 1:
			_online.ask_rematch()
		elif _online.me == 0:
			await create_timer(0.5, true, false, true).timeout
			_online.pick_again()
			await _until(func() -> bool: return current_scene != null and not current_scene is Match)
			_online.start_duel(ends.size() / 2)
	return ends


## Close together and well armed, so duels are short. The same on both sides.
func _arm(m: Match) -> void:
	var same := RandomNumberGenerator.new()
	same.seed = _online.duel_seed
	var free := m.board.floor_cells().filter(func(c: Vector2i) -> bool: return m.board.occupant_at(c) == null)
	var a: Vector2i = free[same.randi() % free.size()]
	var near := free.filter(func(c: Vector2i) -> bool: return c != a and absi(c.x - a.x) + absi(c.y - a.y) <= 4)
	while near.is_empty():
		a = free[same.randi() % free.size()]
		near = free.filter(func(c: Vector2i) -> bool: return c != a and absi(c.x - a.x) + absi(c.y - a.y) <= 4)
	m.players[0].place(a, Vector2i.RIGHT)
	m.players[1].place(near[same.randi() % near.size()], Vector2i.LEFT)
	for p in m.players:
		p.weapon = same.randi_range(1, Weapons.Kind.size() - 1)
		p.ammo = 2 if p.weapon == Weapons.Kind.LASSO else -1
		p.has_shield = same.randf() < 0.5
	m.board.update_gates()


func _random_action(p: Player, n: int) -> void:
	var dir: Vector2i = Grid.DIRS[_rng.randi() % 4]
	if _rng.randf() < 0.6:  # towards the other one, so duels end
		var way: Vector2i = _match.players[1 - p.index].cell - p.cell
		dir = Vector2i(signi(way.x), 0) if absi(way.x) > absi(way.y) else Vector2i(0, signi(way.y))
	var roll := _rng.randf()
	if p.state != Player.State.IDLE:
		_match.play(&"move" if roll < 0.4 else (&"cancel" if roll < 0.45 else &"shoot"), dir)
	elif roll < 0.65:
		_match.play(&"move", dir)
	elif roll < 0.92:
		_match.play(&"shoot")
	elif roll < 0.96:
		_match.play(&"shield")
	else:
		_match.play(&"end_turn")


func _until(done: Callable) -> void:
	while not done.call():
		await process_frame
