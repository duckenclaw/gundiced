extends Node
## Two games, one duel (registered as "Online"). One player hosts and is player 1,
## the other joins. Both run the whole duel; what travels is the level, the seed of
## the dice and every action. Each action carries a check of the sender's board, so
## two games that have drifted apart are noticed instead of played on.
##
## Only host() and join() know about addresses. Any other MultiplayerPeer will do.

## Connected, or back from a duel.
signal lobby_changed
signal rematch_changed
## The connection is over. Everything is closed already.
signal lost(reason: String)

const MATCH_SCENE := "res://src/match/match.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"
const PORT := 24610
## Raise it when what is sent changes.
const PROTOCOL := 1
const JOIN_TIMEOUT := 8.0
## A connection that says nothing for this long is not another game.
const HELLO_TIMEOUT := 5.0
## Longest silence before a player counts as gone (ms).
const SILENCE := 10000
const ALLOWED: Array[String] = ["move", "shoot", "cancel", "shield", "end_turn"]

const GONE := "The other player left, or the connection was lost."
const NO_ANSWER := "Nobody answered at that address."
const DIFFERENT := "The other player has a different version of the game."
const OUT_OF_STEP := "The two games no longer matched, so the duel was stopped."

## Which player is on this side: 0 hosts, 1 joined, -1 is offline.
var me := -1
var connected := false
var in_duel := false
var duel_seed := 0
var level := 0
var wants_rematch: Array[bool] = [false, false]
var levels: Array[String] = []

var _other := 0  ## the other side's peer id
var _actions: Array[Dictionary] = []
var _attempt := 0
var _stopping := false  ## out of step: the other side is being told


func _ready() -> void:
	for entry: Dictionary in Match.LEVELS:
		levels.append(entry["path"])
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(func() -> void: _hello.rpc_id(1, rules()))
	multiplayer.connection_failed.connect(func() -> void: _end(NO_ANSWER))


func _exit_tree() -> void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()


# --- Connecting ----------------------------------------------------------------

func host(port := PORT) -> Error:
	close()
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(port, 1)
	if error == OK:
		_use(peer, 0)
	return error


## `address` can end in ":port".
func join(address: String) -> Error:
	close()
	var parts := address.strip_edges().split(":")
	var port := PORT
	if parts.size() == 2 and parts[1].is_valid_int():
		port = clampi(parts[1].to_int(), 1, 65535)
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(parts[0], port)
	if error != OK:
		return error
	_use(peer, 1)
	var attempt := _attempt
	get_tree().create_timer(JOIN_TIMEOUT, true, false, true).timeout.connect(func() -> void:
		if attempt == _attempt and not connected:
			_end(NO_ANSWER))
	return OK


func _use(peer: MultiplayerPeer, player: int) -> void:
	multiplayer.multiplayer_peer = peer
	me = player


func close() -> void:
	_attempt += 1
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	me = -1
	_other = 0
	connected = false
	in_duel = false
	_actions.clear()
	_settings().set_online_player(-1)


func _end(reason: String) -> void:
	if me < 0:
		return
	close.call_deferred()
	me = -1
	lost.emit.call_deferred(OUT_OF_STEP if _stopping else reason)
	_stopping = false


## This computer's addresses in the local network.
static func local_addresses() -> PackedStringArray:
	var out: PackedStringArray = []
	for address in IP.get_local_addresses():
		if address.begins_with("192.168.") or address.begins_with("10."):
			out.append(address)
		elif address.begins_with("172.") and int(address.get_slice(".", 1)) in range(16, 32):
			out.append(address)
	return out


## Same number, same levels, weapons and messages.
func rules() -> int:
	var text := str(PROTOCOL, Weapons.DATA, Match.BONUS_AP, Match.DRAIN_AP, Board.MUD_COST)
	for path in levels:
		var scene := (load(path) as PackedScene).instantiate()
		text += "\n".join(LevelText.read(scene))
		scene.free()
	return text.hash()


func _on_peer_connected(id: int) -> void:
	var enet := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if enet:
		enet.get_peer(id).set_timeout(32, SILENCE / 2, SILENCE)
	if multiplayer.is_server():
		await get_tree().create_timer(HELLO_TIMEOUT, true, false, true).timeout
		_kick(id)


## Unless it is the other player.
func _kick(id: int) -> void:
	if me == 0 and id != _other and id in multiplayer.get_peers():
		multiplayer.multiplayer_peer.disconnect_peer(id)


func _on_peer_disconnected(id: int) -> void:
	if id == _other or me == 1:
		_end(GONE)


@rpc("any_peer", "reliable")
func _hello(their_rules: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if me != 0 or _other != 0:
		return
	if their_rules != rules():
		_refuse.rpc_id(id)
		await get_tree().create_timer(0.5, true, false, true).timeout
		_kick(id)
		return
	multiplayer.multiplayer_peer.refuse_new_connections = true
	_welcome.rpc_id(id)
	_meet(id)


@rpc("authority", "reliable")
func _refuse() -> void:
	_end(DIFFERENT)


@rpc("authority", "reliable")
func _welcome() -> void:
	_meet(1)


func _meet(id: int) -> void:
	_other = id
	connected = true
	_settings().set_online_player(me)
	lobby_changed.emit()


# --- The duel ------------------------------------------------------------------

## The host picks. Both games open the level.
func start_duel(which: int) -> void:
	if me == 0 and connected:
		_start.rpc_id(_other, which, randi())


@rpc("authority", "reliable")
func _start(which: int, dice_seed: int) -> void:
	if which < 0 or which >= levels.size():
		return
	_begin(which, dice_seed)
	_started.rpc_id(1, which, dice_seed)


## Answered by the one who joined, so the host never starts alone.
@rpc("any_peer", "reliable")
func _started(which: int, dice_seed: int) -> void:
	if me == 0 and multiplayer.get_remote_sender_id() == _other:
		_begin(clampi(which, 0, levels.size() - 1), dice_seed)


func _begin(which: int, dice_seed: int) -> void:
	level = which
	duel_seed = dice_seed
	wants_rematch = [false, false]
	_actions.clear()
	in_duel = true
	Match.level_path = levels[which]
	_go(MATCH_SCENE)


## Back to picking a level, still connected.
func pick_again() -> void:
	if me == 0 and connected:
		_lobby.rpc_id(_other)
		_lobby()


@rpc("authority", "reliable")
func _lobby() -> void:
	in_duel = false
	_go(MENU_SCENE)


func ask_rematch() -> void:
	if connected and not wants_rematch[me]:
		_rematch.rpc_id(_other)
		_want(me)


@rpc("any_peer", "reliable")
func _rematch() -> void:
	if multiplayer.get_remote_sender_id() == _other:
		_want(1 - me)


func _want(player: int) -> void:
	wants_rematch[player] = true
	rematch_changed.emit()
	if me == 0 and wants_rematch[0] and wants_rematch[1]:
		start_duel(level)


## `check` is the board as it was before the action.
func send(what: StringName, dir: Vector2i, check: int) -> void:
	if connected:
		_action.rpc_id(_other, String(what), dir, check)


@rpc("any_peer", "reliable")
func _action(what: String, dir: Vector2i, check: int) -> void:
	if not in_duel or multiplayer.get_remote_sender_id() != _other or not what in ALLOWED:
		return
	if what == "move" and not dir in Grid.DIRS:
		return
	_actions.append({"what": StringName(what), "dir": dir, "check": check})


## The other player's next action, or {}.
func next_action() -> Dictionary:
	return {} if _actions.is_empty() else _actions.pop_front()


func out_of_step() -> void:
	if connected:
		_stop.rpc_id(_other)
		connected = false
		_stopping = true
		await get_tree().create_timer(0.3, true, false, true).timeout
		_end(OUT_OF_STEP)


@rpc("any_peer", "reliable")
func _stop() -> void:
	if multiplayer.get_remote_sender_id() == _other:
		_end(OUT_OF_STEP)


## A fade may still be running, and the scene manager drops what is asked meanwhile.
func _go(path: String) -> void:
	var scenes := get_node("/root/SceneManager")
	while scenes._is_transitioning:
		await get_tree().process_frame
	scenes.change_scene(path)


func _settings() -> Node:
	return get_node("/root/GameSettings")
