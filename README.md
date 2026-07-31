# Animal Game

A small Roblox farming/tycoon game. You hatch eggs into animals, let them roam your plot, and sell them to buyers who wander in and make offers. Built in Luau with [Rojo](https://rojo.space/), so the whole game tree lives here as files instead of inside a `.rbxl`.

I'm building this to learn how a full server-authoritative game fits together — plots, an economy, spawning, physics ownership, all the little systems that have to talk to each other without trusting the client. It's a work in progress, not a finished game.

## The loop

1. You join and get handed a plot. You start with **50 Coins**.
2. Buy an egg from the shop — **Dogg (25)**, **Penguin (75)**, or **Lion (200)**.
3. Carry the egg to your incubator and hold the prompt. It slowly grows over a few seconds.
4. Once it's ready, hatch it. You get the animal as a tool.
5. Place the animal down somewhere on your plot. It starts wandering around.
6. Every so often a buyer walks up to your farm and offers to buy one of your animals.
7. Accept and you get paid; the price depends on the animal's weight and how generous that particular buyer is. Decline (or ignore them long enough) and they leave, your animal goes back to grazing.
8. Spend the coins on more eggs, ideally rarer ones. Repeat.

## How it's put together

The server owns everything that matters. Plot ownership, coin balances, whether an egg is done incubating, what an animal is worth — all decided server-side. The client sends requests (buy this egg, place here, I accept this offer) and the server validates them before anything happens. Placing an animal, for example, re-checks that the click was inside your plot and that you're under capacity, because the client's word isn't enough.

A lot of state rides on **instance attributes** and **CollectionService tags** rather than a central data table. A plot part carries `OwnerUserId`, `CurrentAnimals`, `MaxAnimals`. An animal carries `Player`, `AnimalType`, `Weight`. An egg mid-incubation is tagged `IncubatingItem`; an animal being haggled over gets swapped from the `Animal` tag to `Offer` so the wander loop leaves it alone. Systems find what they care about by querying tags, which keeps them from having to know about each other directly.

## The pieces

**Plots** (`Farm/`). On join, `PlotManager` grabs a free plot from `workspace.Farms`, stamps your UserId on it, and renames the folder to your name so other scripts can find "your" farm by name. `PlayerSpawnManager` drops a spawn point at the plot's gate so you respawn on your own land. When you leave, the plot gets wiped and released back into the pool.

**Currency** (`Currency/`). Plain `leaderstats` with a `Coins` IntValue. `CurrencyState` is the little module everything else goes through to add, deduct, or check a balance — deducting refuses and returns false if you can't afford it, so callers can't accidentally push you negative.

**Shop** (`Economy/ShopManager`). Listens for a buy request, looks the egg up in `EggConfig`, deducts the price, and hands you the egg tool. If the tool template is somehow missing it refunds you, so you never pay for nothing.

**Incubator** (`Incubator/`). Hold the prompt while holding an egg you own and it plants the egg on the incubator, then scales it up over its incubation time. When it's done a "Hatch" prompt appears; hatching gives you the animal tool and cleans up the egg. Ownership is checked at every step so you can't incubate or hatch on someone else's setup.

**Animals** (`Animal/` + `AnimalSpawner`). Placement validates the plot and capacity, destroys the tool, then spawns the animal with a randomized weight and network ownership handed to you for smooth movement. `AnimalMovement` walks each animal to random points inside its plot — and quietly pauses animals whose owner has wandered too far away, so we're not simulating pathfinding nobody's watching.

**Buyers** (`Economy/Buyer`). On a timer, there's a chance a buyer spawns on your plot and walks up to a random animal. Buyers have personalities from `FarmConfig` — Generous George pays 1.2×, Cheap Charlie pays 0.8×. The offer price is `BasePrice + PricePerWeight × weight`, times that multiplier. You get a UI prompt to accept or decline, with a timeout if you don't answer.

## Config

Tunable data lives in `ReplicatedStorage/Configs`:

- `AnimalConfig` — per-species weight range and pricing. The single source of truth I'm migrating everything toward (it replaces a hardcoded weight range and a scattered animation table).
- `EggConfig` — egg display name, price, rarity, color.
- `FarmConfig` — plot capacity and buyer personalities.

Adding a species is meant to be mostly a config edit plus a model in `ReplicatedStorage/Animals`.

## Running it

You need [Rojo](https://rojo.space/) and Roblox Studio.

```bash
rojo serve
```

Then connect from the Rojo Studio plugin and the tree in `default.project.json` gets synced in. Linting is [selene](https://kampfkarren.github.io/selene/) (`selene src`).

## Known rough edges / TODO

This is mid-build, so a few things are honest placeholders:

- **No saving.** Everything resets when you leave — no DataStore yet, so coins and animals don't persist. This is the big one.
- **Weight is a stand-in.** Animals get a random weight on spawn; there's no growth-over-time or feeding system behind it yet.
- **Missing animation IDs.** Most species in `AnimalConfig` still have empty `WalkAnimationId` fields — only Penguin is filled in.
- **Prices are rough.** Several `BasePrice` / `PricePerWeight` values are tagged TODO and need real balancing.
- **Species coverage is uneven.** Cat and Cow exist in config but don't have eggs or models wired up yet; Lion has an egg but the model/animation isn't finished.

If something in here looks half-wired, it probably is — that's the current state, not a bug I'm hiding.
