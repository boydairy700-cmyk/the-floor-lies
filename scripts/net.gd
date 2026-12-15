extends RefCounted
# Room client for online co-op. One WebSocketPeer per player, joined to a room
# code on the relay in tools/relay/. The relay forwards frames verbatim, so the
# game keeps its own message format.

const PROTO: = 1

var ws: = WebSocketPeer.new()
var seat: = -1
var peer_joined: = false
var open: = false
var failed: = false
var inbox: Array = []
var url: = ""

func join(base: String, code: String) -> void :
	url = "%s/room/%s" % [base.trim_suffix("/"), code.to_upper()]
	failed = false
	var err: = ws.connect_to_url(url)
	if err != OK:
		failed = true

func poll() -> void :
	if failed:
		return
	ws.poll()
	match ws.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			open = true
			while ws.get_available_packet_count() > 0:
				var raw: = ws.get_packet().get_string_from_utf8()
				var msg = JSON.parse_string(raw)
				if typeof(msg) != TYPE_DICTIONARY:
					continue
				var kind: String = String(msg.get("t", ""))
				if kind == "hello":
					seat = int(msg.get("seat", -1))
					peer_joined = bool(msg.get("peer", false))
				elif kind == "peer":
					peer_joined = bool(msg.get("joined", false))
				elif kind == "full":
					failed = true
					ws.close()
				else:
					inbox.append(msg)
		WebSocketPeer.STATE_CLOSED:
			open = false
			failed = true

func send(d: Dictionary) -> void :
	if not open:
		return
	if ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	ws.send_text(JSON.stringify(d))

func close() -> void :
	open = false
	ws.close()

func take() -> Array:
	var out: = inbox
	inbox = []
	return out
