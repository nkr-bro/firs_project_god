# first_project_godot

My first game in Godot: a small 2D survival game where you fight skeletons and try to make it through the night.

## About the game

During the day it's pretty calm, with just a few skeletons wandering around. Once night falls, a random number of new skeletons spawn and come after you. The longer you survive, the bigger the groups can get.

You regain health every 4 seconds and stamina every second. Attacking and blocking both use stamina, so you can't just spam buttons. Sometimes you have to back off and catch your breath before jumping back in.

The hardest parts for me were finding assets that fit together and fixing the animations when the player and a skeleton hit each other at the same moment. That one took a while.

### Screenshot

<img width="1470" height="956" alt="Снимок экрана — 2026-12-09 в 19 42 31" src="https://github.com/user-attachments/assets/59d2a21f-ef23-4734-aa63-715122f17327" />


## How to play

### In your browser

The easiest way is to open the [game on itch.io](https://nkr-bro.itch.io/first-project-god) and click **Run game**.

### From source

1. Download the repo as a ZIP and unzip it, or clone it with Git.
2. Open Godot **4.7.2** and import `project.godot`.
3. Press **F5** to start the game.

## Controls

| Key | Action |
| --- | --- |
| **A** / **←** | Move left |
| **D** / **→** | Move right |
| **S** / **↓** | Block |
| **Space** | Attack |
| **Space** again during an attack | Combo |
| **Esc** | Pause |
| **Q** | Dash |
| **E** | Open the shop when nearby |
| **F** | Cast Meteor (40 gold) |
| **G** | Cast Frost Bolt |
| **R** | Pick up a nearby relic |
| **T** | Place an Arcane Recall mark or return to it |
