# q3-goliath

A game mode for Quake III Arena: one player is the **Goliath**, everybody else
hunts him. The Goliath is half again as big, and as easy to hit, glows green, has far more health
and a stronger arsenal, and grows with the number of players. Whoever kills
him makes room for the next one.

Inspired by Reactive Software's Hulk mod from 2000, which only runs on the
long-gone Quake III 1.17. Goliath is a new implementation of that idea on the
[ioquake3](https://github.com/ioquake/ioq3) game code, so it runs on current
engines, on the 1.32 game data, and with bots. No code of the original was
used; its source was never published.

## How it plays

- When at least two players are in the game, one of them becomes the Goliath.
  The draw favours players who have waited longest, rank lowest or killed the
  last Goliath.
- The Goliath gets 200 health plus 100 for every other player (at most 1200),
  every weapon including the BFG, and three levels shown on the left of his
  HUD:
  - **Power** (rocket): damage, and shots per trigger pull
  - **Speed** (haste): from a heavy 85 % up to 115 % of normal speed
  - **Pickup** (regeneration): each level adds half to every health, armor
    and ammo pickup
- Hunters do not hurt each other (unless `g_friendlyFire 1`) and score one
  frag for every 150 points of damage they deal to the Goliath. The Goliath
  scores one frag per kill. The top of the screen shows who the Goliath is and
  how much health he has left.
- The Goliath's box is as big as he looks: one and a half times as wide and
  tall, standing on the same floor, with his eyes higher up. He is easier to
  hit and does not fit everywhere a hunter does. A player only becomes the
  Goliath where that box fits.
- The medkit restores the Goliath to full health. Only the Goliath can carry
  the BFG.
- **Goliath killers**: when a Goliath lives too long, a random hunter gets
  quad damage for 20 seconds. Nobody else can see it. The wait starts at 45
  seconds and shrinks with every Goliath killer.

| Weapon | As the Goliath |
|---|---|
| Machinegun | 8 + 2 × power damage per bullet |
| Shotgun | quad barrel: 25 + 4 × power pellets, fires every 1.4 s |
| Grenade launcher | three grenades in a spread, 100 + 25 × power damage, wider blast, twice as fast |
| Rocket launcher | power 0: one rocket with double damage; 1–4: three rockets, 5 and up: five, flying as a spiral around the line of fire (or as a fan, with `g_goliathSpiral 0`) |
| Railgun | a burst of power / 2 + 2 rails, 150 damage each, reloads in 1 s |
| BFG | 100 + 35 × power damage |
| Gauntlet, lightning gun, plasma gun | 15 % more damage per power level |

## Build

The build needs Docker (or Podman) and nothing else:

```bash
docker build --output type=local,dest=dist .
```

`dist/goliath/` is the mod folder: `goliath.pk3` (the game and client code
plus the green glow shader), `description.txt` for the game's mod menu, and
`goliath.cfg`, an example server configuration. The build takes the ioquake3
source from the commit pinned in the [`Dockerfile`](Dockerfile), checks it
against its checksum, applies [`goliath.patch`](goliath.patch) and compiles
the QVMs, which run on every platform.

## Run

Put `dist/goliath/` next to `baseq3` in a Quake III Arena installation (1.32
point release) and start the server with the mod:

```bash
ioq3ded +set fs_game goliath +exec goliath.cfg
```

Players need the same mod; servers that allow downloads (`sv_allowDownload 1`)
send it to them. Goliath only plays in free for all (`g_gametype 0`).

In the browser, with
[quakejs-rootless-gold](https://github.com/jjochum-code/quakejs-rootless-gold):
put the folder under `/data/goliath/`, the server settings at
`/etc/quakejs/goliath.cfg`, and start the container with `FS_GAME=goliath`.

### Admin command

`goliath <player>` (by name or client number) makes that player the Goliath
now, from the server console or with `rcon`. It does nothing if the player is
dead, spectating, or standing where the Goliath's bigger box does not fit.

### Settings

| Cvar | Default | |
|---|---|---|
| `g_goliath` | 1 | 0 plays plain free for all; takes effect on the next map |
| `g_goliathFragDamage` | 150 | damage to the Goliath that earns a hunter one frag |
| `g_goliathKillerDelay` | 45 | seconds until the first Goliath killer, 0 for none |
| `g_goliathSpiral` | 1 | 0 fires the Goliath's rockets as a fan instead of a spiral |
| `g_friendlyFire` | 0 | 1 lets hunters hurt each other |

## Changing the code

`goliath.patch` holds every change to the ioquake3 game code: the new
`code/game/g_goliath.c`, and short hooks in the existing files, each marked
with a `Goliath:` comment. To work on it, apply the patch to a checkout of the
pinned commit, make your changes and write the patch again with
`git diff <commit>` (new files staged first).

## Licence

GNU General Public License, version 2 or later ([`COPYING`](COPYING)), like
the Quake III Arena source code it changes. The glow shader uses a texture from
the game's own `pak0.pk3`, which is not part of this project; bring your own
copy of the game.
