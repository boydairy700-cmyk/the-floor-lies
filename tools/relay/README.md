# floorlies-relay

Room relay for The Floor Lies online co-op. Not deployed, nothing in the APK
depends on it yet.

## Why a relay and not WebRTC

The co-op state is two characters and a handful of gate booleans. A plain
WebSocket relay carries that on any phone network, needs no TURN relay and no
NAT traversal, and a room that nobody is playing in costs nothing.

## Shape

- One Worker route: `wss://<worker>/room/<CODE>`, CODE is 4-8 characters the
  two players agree on in chat.
- One Durable Object per room. Two seats. The first connection gets seat 0, the
  second seat 1, a third is refused with `full`.
- The relay never reads game state: it forwards each frame to the other seat.
  Frames are the game's own format, so the transport can change without
  touching gameplay.
- Server frames: `{"t":"hello","seat":0,"peer":false}`, `{"t":"peer","joined":true}`,
  `{"t":"full"}`.

## Free-tier maths (checked against the live Cloudflare docs, Dec 2026)

- Workers Free: 100,000 requests/day.
- Durable Objects on Workers Free (SQLite backend only): 100,000 requests/day,
  13,000 GB-s/day duration, 5 GB stored.
- WebSocket messages are billed at a 20:1 ratio, and a connection costs one
  request. At 20 frames/second per player (40 messages/second in a room) that
  is about 2 billed requests/second, so roughly 13 hours of play per day before
  the free request allowance matters. Hibernating sockets accrue no duration
  while idle.
- Workers Paid is $5/month with 1M requests included, then $0.15/M.

Metered TURN is not needed for this design. Their free tier is 500 MB/month
(20 GB via Open Relay) and the first paid tier is $99/month, which is why the
relay route is the one to take.

## Deploy (only with Wessam's explicit go-ahead)

1. A Cloudflare API token scoped to this account only, with Workers Scripts
   Edit. Do not reuse the Star Raid token.
2. `wrangler deploy` from this folder with that token in the environment.
3. Confirm `https://<worker>/health` answers `ok` and one room accepts two
   sockets before the game is pointed at it.

## Game side, when it is switched on

`scripts/game.gd` already keeps both characters and the puzzle state in plain
dictionaries. Online co-op needs: a lobby screen with the room code, a
transport that opens the socket, and a `net_step` that sends
`{x, y, face, anim, gates}` about 15-20 times a second and applies the peer's
frame to the second character instead of reading local input. The co-op stages
need no changes: they already treat the second character as remote-capable.
