# q3-goliath

A game mode for Quake III Arena: one player is the **Goliath**, everybody else
hunts him. The Goliath is half again as big, and as easy to hit, glows green,
has far more health and a stronger arsenal, and grows with the number of
players. Whoever kills him makes room for the next one.

![The Goliath, seen from behind: big, glowing green, his three levels on the left](docs/screenshots/goliath.jpg)

Inspired by Reactive Software's Hulk mod from 2000, which only runs on the
long-gone Quake III 1.17. Goliath is a new implementation of that idea on the
[ioquake3](https://github.com/ioquake/ioq3) game code, so it runs on current
engines, on the 1.32 game data, in the browser and with bots. No code of the
original was used; its source was never published.

| | |
|---|---|
| ![A hunter's view: the Goliath, with quad damage, comes round the corner](docs/screenshots/hunter.jpg) | ![The Goliath at the end of a corridor, the smoke of his rockets in the air](docs/screenshots/corridor.jpg) |
| A hunter's view: the Goliath's name and health at the top of the screen | The Goliath is easy to spot from far away |

## Contents

- [How it plays](#how-it-plays)
- [Requirements](#requirements)
- [Installation](#installation)
- [Settings](#settings)
- [Admin command](#admin-command)
- [Troubleshooting](#troubleshooting)
- [Changing the code](#changing-the-code)
- [Licence](#licence)

## How it plays

- When at least two players are in the game, one of them becomes the Goliath,
  announced by a siren and a message on every screen. The draw favours players
  who have waited longest, rank lowest or killed the last Goliath.
- The Goliath gets 200 health plus 100 for every other player (at most 1200),
  at least 100 armor, every weapon including the BFG, and three levels shown on
  the left of his HUD:
  - **Power** (rocket icon): damage, and shots per trigger pull
  - **Speed** (haste icon): from a heavy 85 % up to 115 % of normal speed
  - **Pickup** (regeneration icon): each level adds half to every health,
    armor and ammo pickup

  The levels grow with the number of players, and are higher for a player who
  ranks low or has not been the Goliath for a while.
- The Goliath's box is as big as he looks: one and a half times as wide and
  tall, standing on the same floor, with his eyes higher up. He is easier to
  hit and does not fit everywhere a hunter does. A player only becomes the
  Goliath where that box fits.
- Hunters do not hurt each other (unless `g_friendlyFire 1`) and score one
  frag for every 150 points of damage they deal to the Goliath. The Goliath
  scores one frag per kill. Bots hunt the Goliath together.
- The top of every screen shows who the Goliath is and how much health he has
  left.
- The medkit restores the Goliath to full health. Only the Goliath can carry
  the BFG. Knockback moves the heavy Goliath half as far.
- **Goliath killers**: when a Goliath lives too long, a random hunter gets
  quad damage for 20 seconds. Nobody else can see it. The wait starts at 45
  seconds and shrinks with every Goliath killer, down to 10 seconds.

| Weapon | As the Goliath |
|---|---|
| Machinegun | 8 + 2 × power damage per bullet |
| Shotgun | quad barrel: 25 + 4 × power pellets, fires every 1.4 s |
| Grenade launcher | three grenades in a spread, 100 + 25 × power damage, wider blast, twice as fast |
| Rocket launcher | power 0: one rocket with double damage; 1–4: three rockets, 5 and up: five, flying as a spiral around the line of fire (or as a fan, with `g_goliathSpiral 0`) |
| Railgun | a burst of power / 2 + 2 rails, 0.1 s apart, 150 damage each, reloads in 1 s |
| BFG | 100 + 35 × power damage |
| Gauntlet, lightning gun, plasma gun | 15 % more damage per power level |

## Requirements

| | |
|---|---|
| To build | Docker with BuildKit (tested with Docker 29; the `Dockerfile` uses `ADD --checksum`), and an internet connection for the base image and the ioquake3 source. About 1 GB of disk while building, about a minute. |
| To run a server | A Quake III Arena server on the 1.32 game code: [ioquake3](https://ioquake3.org)'s `ioq3ded`, or the browser server [quakejs-rootless-gold](https://github.com/jjochum-code/quakejs-rootless-gold), which comes with Goliath built in. Any OS: the game code is QVM bytecode. |
| Game data | Quake III Arena with the 1.32 point release (`baseq3/pak0.pk3` to `pak8.pk3`; the Steam and GOG versions already have them), or just the demo with quakejs-rootless-gold. |
| Players | The same engine family as the server (ioquake3, or the browser client of quakejs-rootless-gold). They need no separate install: servers with `sv_allowDownload 1` send them the mod. |
| Game type | Free for all (`g_gametype 0`). In other game types Goliath stays off. |

## Installation

### In the browser, with quakejs-rootless-gold

Nothing to install: [quakejs-rootless-gold](https://github.com/jjochum-code/quakejs-rootless-gold)
builds this mode into its image. Start it with `FS_GAME=goliath`; it even
works with the demo, without your own game data:

```bash
docker run -d --name quakejs -p 8080:8080 -e FS_GAME=goliath quakejs-rootless-gold
```

Open `http://<server>:8080`, agree to the licence and play. To change the
settings, mount your own `goliath.cfg` at `/etc/quakejs/goliath.cfg` (start
from [`config/goliath.cfg`](config/goliath.cfg)).

### With ioquake3

1. **Build the mod**:

   ```bash
   git clone https://github.com/jjochum-code/q3-goliath.git
   cd q3-goliath
   docker build --output type=local,dest=dist .
   ```

   `dist/goliath/` is the mod folder: `goliath.pk3` (the game and client code
   plus the green glow shader), `description.txt` for the game's mod menu,
   and `goliath.cfg`, an example server configuration.

2. **Install it**: copy `dist/goliath/` next to `baseq3` in the server's
   Quake III directory:

   ```
   quake3/
   ├── baseq3/      pak0.pk3 … pak8.pk3
   └── goliath/     goliath.pk3, description.txt, goliath.cfg
   ```

3. **Start the server** with the mod and its settings:

   ```bash
   ioq3ded +set fs_game goliath +set dedicated 1 +exec goliath.cfg
   ```

   Set an `rconpassword` in `goliath.cfg` if you want to use the
   [admin command](#admin-command) from a client.

4. **Join**: players start ioquake3 and connect to the server
   (`/connect <server>`); with `sv_allowDownload 1` and `cl_allowDownload 1`
   their game fetches the mod. Or they copy `goliath/` next to their own
   `baseq3` and pick Goliath in the game's mod menu.

To add bots, set `bot_minplayers` in `goliath.cfg` or use `/addbot <name>`.

## Settings

| Cvar | Default | |
|---|---|---|
| `g_goliath` | 1 | 0 plays plain free for all; takes effect on the next map |
| `g_goliathFragDamage` | 150 | damage to the Goliath that earns a hunter one frag |
| `g_goliathKillerDelay` | 45 | seconds until the first Goliath killer, 0 for none |
| `g_goliathSpiral` | 1 | 0 fires the Goliath's rockets as a fan instead of a spiral |
| `g_friendlyFire` | 0 | 1 lets hunters hurt each other |

Goliath hunters score often, so keep the `fraglimit` high (the example uses
150).

## Admin command

`goliath <player>` (by name or client number) makes that player the Goliath
now, from the server console or with `rcon`:

```
/rcon <password> goliath Sarge
```

It does nothing if the player is dead, spectating, or standing where the
Goliath's bigger box does not fit.

## Troubleshooting

- **"Client/Server game mismatch", or the game stops with "unknown trType"**:
  the client runs other game code than the server. Players need the same
  `goliath.pk3`; let the server send it (`sv_allowDownload 1`) and remove old
  copies from their `goliath` folder.
- **Nobody becomes the Goliath**: at least two players must be in the game,
  and `g_gametype` must be 0. With `g_goliath 0` the mode is off.
- **The Goliath is too strong or too weak**: raise or lower
  `g_goliathFragDamage` (hunters score more or less often) and
  `g_goliathKillerDelay` (the hidden quad damage comes sooner or later).

## Changing the code

[`goliath.patch`](goliath.patch) holds every change to the ioquake3 game
code: the new `code/game/g_goliath.c`, and short hooks in the existing files,
each marked with a `Goliath:` comment. The build takes the ioquake3 source
from the commit pinned in the [`Dockerfile`](Dockerfile), checks it against
its checksum and applies the patch.

To work on it, apply the patch to a checkout of that commit, make your
changes, stage new files, and write the patch again:

```bash
git clone https://github.com/ioquake/ioq3.git && cd ioq3
git checkout 52088b9eae247d8e321c8dc1fb49a879652854f9
git apply ../q3-goliath/goliath.patch
# … edit …
git add -A && git diff --cached 52088b9eae247d8e321c8dc1fb49a879652854f9 > ../q3-goliath/goliath.patch
```

## Licence

GNU General Public License, version 2 or later ([`COPYING`](COPYING)), like
the Quake III Arena source code it changes. The glow shader uses a texture from
the game's own `pak0.pk3`, which is not part of this project; bring your own
copy of the game. The screenshots show id Software's game.
