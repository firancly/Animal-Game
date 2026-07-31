# 🐾 Animal Game

> Hatch eggs into animals, raise them on your own plot, and sell them to buyers who wander in to haggle.

A small Roblox farming/tycoon game built in Luau with [Rojo](https://rojo.space/). I'm making it to learn how a full server-authoritative game fits together — plots, an economy, spawning, physics ownership, and all the little systems that have to talk to each other without trusting the client. It's a work in progress, not a finished game.

## 📸 Demo

<!-- TODO: drop a GIF or a couple of screenshots here — it's the first thing people look at.
     Record a short clip of the buy → incubate → hatch → place → sell loop and add it like:
     ![Gameplay demo](docs/demo.gif)
     A hatch and a buyer offer make for the best 5-second clips. -->

_Screenshots coming soon._

## 🎮 What you do

1. Join and get handed a plot. You start with **50 Coins**.
2. Buy an egg from the shop — **Dogg (25)**, **Penguin (75)**, or **Lion (200)**.
3. Carry the egg to your incubator and hold the prompt. It slowly grows over a few seconds.
4. Once it's ready, hatch it — you get the animal as a tool.
5. Place the animal down on your plot. It starts wandering around.
6. Every so often a buyer walks up and offers to buy one of your animals.
7. Accept and get paid (the price depends on the animal's weight and how generous that buyer is), or decline and let it keep grazing.
8. Spend the coins on more eggs, ideally rarer ones. Repeat.

## ✨ Features

- **Per-player plots** — you're assigned a farm on join, spawn on your own land, and it's cleaned up and recycled when you leave.
- **An egg shop + incubator** — buy eggs, incubate them in real time (the egg visibly grows), then hatch them into animals.
- **Wandering animals** — placed animals roam their plot, and quietly pause when their owner walks too far away so we're not simulating pathfinding nobody's watching.
- **Buyers with personalities** — Generous George pays 1.2×, Cheap Charlie pays 0.8×; offers are priced off each animal's weight.
- **A working economy** — `Coins` in `leaderstats`, spent on eggs and earned from sales, all validated server-side.

## 🛠️ Built with

- **[Luau](https://luau.org/)** — Roblox's scripting language
- **[Rojo](https://rojo.space/)** — syncs the game tree from these files into Studio
- **[Selene](https://kampfkarren.github.io/selene/)** — Luau linter
- **Roblox Studio** — for the actual editor/playtest

## 🚀 Running it

You'll need [Rojo](https://rojo.space/) and Roblox Studio.

```bash
# from the project root
rojo serve
```

Then connect from the Rojo plugin inside Studio and the tree defined in `default.project.json` syncs in. Lint with:

```bash
selene src
```

## 🧩 How it's put together

The server owns everything that matters — plot ownership, coin balances, whether an egg is done incubating, what an animal is worth. The client sends requests (buy this egg, place here, I accept this offer) and the server validates them before anything happens. Placing an animal, for example, re-checks that the click landed inside your plot and that you're under capacity, because the client's word isn't enough.

A lot of state rides on **instance attributes** and **CollectionService tags** instead of one central table. A plot carries `OwnerUserId`, `CurrentAnimals`, `MaxAnimals`; an animal carries `Player`, `AnimalType`, `Weight`; an animal being haggled over gets swapped from the `Animal` tag to `Offer` so the wander loop leaves it alone. Systems find what they care about by querying tags, which keeps them from having to know about each other directly.

The main subsystems, by folder:

| Folder | What it does |
| --- | --- |
| `Farm/` | Assigns, spawns you on, and recycles plots |
| `Currency/` | `Coins` leaderstat + the module everything spends/earns through |
| `Economy/ShopManager` | Sells eggs, refunds if the template's missing |
| `Incubator/` | Incubates and hatches eggs, with ownership checks at every step |
| `Animal/` + `AnimalSpawner` | Validates placement, spawns animals, drives their wandering |
| `Economy/Buyer` | Spawns buyers, prices offers, handles accept/decline |

Tunable data lives in `ReplicatedStorage/Configs` — `AnimalConfig` (weight range + pricing), `EggConfig` (name, price, rarity, color), and `FarmConfig` (plot capacity + buyer personalities). Adding a species is meant to be mostly a config edit plus a model in `ReplicatedStorage/Animals`.

## 🚧 Known rough edges / TODO

This is mid-build, so a few things are honest placeholders:

- **No saving** — everything resets when you leave (no DataStore yet). This is the big one.
- **Weight is a stand-in** — animals get a random weight on spawn; no growth or feeding behind it yet.
- **Missing animation IDs** — most species in `AnimalConfig` still have empty `WalkAnimationId` fields; only Penguin is filled in.
- **Prices need balancing** — several `BasePrice` / `PricePerWeight` values are tagged TODO.
- **Uneven species coverage** — Cat and Cow exist in config but have no eggs/models yet; Lion has an egg but an unfinished model.

If something in here looks half-wired, it probably is — that's the current state, not a bug I'm hiding.
