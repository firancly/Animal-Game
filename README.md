# Animal Game

Hatch eggs into animals, raise them on your own plot, and sell them to buyers who wander in to haggle.

This is a small Roblox farming/tycoon game I'm building in Luau with [Rojo](https://rojo.space/). I started it to learn how a full server-authoritative game actually fits together: plots, an economy, spawning, physics ownership, and all the little systems that have to talk to each other without trusting the client. It's a work in progress, not a finished game, so expect some rough edges.

## Demo

https://github.com/user-attachments/assets/f0708f75-9538-4fba-8758-7dc8c0a704ad

Screenshots coming soon.

## What you do

You join and get handed a plot, and you start with 50 Coins. From there:

1. Buy an egg from the shop. Right now that's a Dogg (25), a Penguin (75), or a Lion (200).
2. Carry the egg to your incubator and hold the prompt. It slowly grows over a few seconds.
3. Once it's ready, hatch it. You get the animal as a tool.
4. Place the animal down somewhere on your plot and it starts wandering around.
5. Every so often a buyer walks up and offers to buy one of your animals.
6. Accept and get paid, or decline and let the animal keep grazing. The price depends on the animal's weight and how generous that particular buyer is.
7. Spend the coins on more eggs, ideally rarer ones, and repeat.

## Features

* Per-player plots. You're assigned a farm when you join, you spawn on your own land, and it gets cleaned up and recycled when you leave.
* An egg shop and incubator. Buy eggs, incubate them in real time (the egg visibly grows), then hatch them into animals.
* Wandering animals. Placed animals roam their plot, and they quietly pause when their owner walks too far away, so we're not simulating pathfinding nobody's watching.
* Buyers with personalities. Generous George pays 1.2x, Cheap Charlie pays 0.8x, and offers are priced off each animal's weight.
* A working economy. Coins live in leaderstats, you spend them on eggs and earn them from sales, and it's all validated on the server.

## Built with

* [Luau](https://luau.org/), Roblox's scripting language
* [Rojo](https://rojo.space/), which syncs the game tree from these files into Studio
* [Selene](https://kampfkarren.github.io/selene/) for linting
* Roblox Studio for the actual editor and playtesting

## Running it

You'll need Rojo and Roblox Studio. From the project root:

```bash
rojo serve
