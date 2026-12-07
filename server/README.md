# Nutria FMV voting server

Lets an audience vote on a story's answers from their phones. The Player
opens a room on it; phones join the room by its code (or a QR code) on the
page this server serves, and vote. Nothing is stored: rooms live in memory
and end when their Player has been gone for ten minutes.

It's free software (GPLv3), like the rest of Nutria FMV, and anyone can run
their own copy.

## What it serves

- `/` and `/<CODE>`: the phone page (`web/`), in English, Greek and French.
- `/ws`: the WebSocket the Player and the phones connect to. The messages
  are the protocol package's `VoteMessage`s
  (`packages/nutria_fmv_protocol/lib/src/voting.dart`); `web/app.js` writes
  and reads the same.
- `/health`: answers `ok`.

## Running it

```sh
cd server
dart pub get
dart run bin/server.dart          # http://localhost:8080
dart test
```

Settings, as environment variables: `PORT` (8080) and `WEB_DIR` (`web`).

As a container, from the repository's root:

```sh
docker build -f server/Dockerfile -t nutria-fmv-voting .
docker run -p 8080:8080 nutria-fmv-voting
```

It needs HTTPS in front of it (phones expect it, and the Player connects
with `wss://`). Hosts such as Render provide it.

To point the Player at your own server, start it with the environment
variable `NUTRIA_VOTING_SERVER` set to your server's address, for example
`https://vote.example.org`.

## On Render (how Nutria FMV's own server runs)

`render.yaml` at the repository's root describes the service.

1. Sign in to Render with GitHub and give it access to this repository.
2. New > Blueprint, pick the repository. Render reads `render.yaml`, builds
   `server/Dockerfile` and runs it on the free plan. Pushes to `main` that
   change `server/` or the protocol deploy it again.
3. Settings > Custom Domains: add the server's name (the Player's default
   is `join.nutria.rigascg.com`, `kDefaultVotingServer` in the playback
   package). At the domain's registrar, add the CNAME record Render shows
   (`join.nutria` → `<service>.onrender.com`). Render sets up HTTPS.

On the free plan the server sleeps after 15 minutes without visitors and
takes about a minute to wake. The Player wakes it when someone opens a room
("Starting the voting server…"), so it's awake before phones join.
