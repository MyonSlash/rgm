# REACTOR GRANDMASTERS ~ Powerful Pulse
<img width="864" height="538" alt="Screenshot 2026-12-26 181306" src="https://github.com/user-attachments/assets/19f7a2bb-4c90-4d22-9aab-78d56802fe51" />

REACTOR GRANDMASTERS ~ Powerful Pulse is a concept that combines elements of ARIKA's TGM series... with REACTOR CORE GAMES.

## why I made it
I've had the idea in the back of my head for a long while now. It originated as a joke I had with some other members of the reactor core game community, but now, thanks to Taiyaki, I've had the incentive to bring it to life. This isn't actually the first reactor core game I've worked on with in-depth movement, but it's the one that leans the most into movement, to the point the reactor core is just the setting. The movement system was inspired by the concept of a Limiter Cut in Crazy Taxi.

## controls
- WASD - move
- LCTRL - fast fall (invincible during fastfall)
- LSHIFT - dash (invincible during dash)
- LALT - lock camera
- M2 - (Hold) Stride Stance, (Release) End Stride

<img width="153" height="153" alt="Screenshot 2026-12-28 160047 - Copy" src="https://github.com/user-attachments/assets/2586a531-eeb5-44a6-aac8-99e91d81ec1d" />

## Stride Stance
Stride Stance makes you drift around and maintain speed when held.
When not holding movement keys while in Stride Stance, you will charge a Stride.
When holding the key to move BACKWARD while in Stride Stance, you will charge a Full Stride, but lose speed.
Stride is available when a yellow ring flashes on your character. Full Stride is available when a cyan ring flashes on your character.
Release M2 to execute a Stride or Full Stride. The Full Stride is faster.

## Dashing / Fast Falling
Attacks with a BLUE FLASH beforehand can be **parried**. Dash into them to do so.
Unparryable attacks will simply be dodged if you dash into them.
There is **NO PARRY BUTTON.**

Using these abilities costs Flow, the blue bar below your health on the bottom left. You can still dash without Flow, but you won't be intangible during it.
Dashing and fast falling also **attack** nearby enemies. Combine your abilities to take care of any raiders in the facility.

## how to play
Go to https://www.roblox.com/games/72701298736394/Reactor-Grandmasters-Powerful-Pulse to access the game, press the blue play button on that page, and install Roblox if need be.
From there, follow ingame instructions, and good luck!
**Note that Master Tests and the Deathwish gamemode are being delayed to a later version.**

## how it works
This game was built entirely within Roblox Studio, using Luau as its coding language.

When you start a run, you'll notice a few things.
- **Power**: How much power the reactor has generated. Reach the goal to complete a shift!
- **Integrity**: How stable the reactor is. When it reaches 0... KABOOM.
- **Rank Points**: Your score. Go for Grandmaster!
- **Intensity**: How difficult the game is at this moment. More on that later.
- The indicators with tools on them.
Those indicators show where **repairable hazards** are. Go up to them, and- even while you're moving- press the key on the prompt to repair them!
If you don't repair these, they'll eventually eat away at your Integrity.
Once you've repaired a group of repairable hazards, another group will spawn close by.
<img width="959" height="599" alt="Screenshot 2026-12-28 140414" src="https://github.com/user-attachments/assets/10174494-7ca9-4418-8b69-f5e7d6b07f39" />

Also, a Versus mode exists, where you send enemies at your opponent until one of you slips up and hits 0 Integrity (or Health).

If you want to see a Versus duel, here it is: [https://www.youtube.com/watch?v=wc_CD83TZE0](https://www.youtube.com/watch?v=wc_CD83TZE0)

## ai disclaimer
- The ONLY AI used for code was Roblox Studio Script Editor's built-in autocomplete. AI was never used to generate entire sections of code or to generate specific functions, algorithms, or logic. No more than 1-2 lines were generated at a time, and the only approved suggestions were from when the AI suggested exactly what I had been thinking, character for character. It was used infrequently and only for minor purposes such as the following:
```lua
local tempTweens = {
	ts:Create(sScreen.Cool, infoIn, {Position = UDim2.fromScale(0, 0)}),
	-- AI suggested the following line
	ts:Create(sScreen.Cool, infoOut, {Position = UDim2.fromScale(-1, 0)}),
}
```
- This was not marked as AI by hackatime, but I am putting it here JUST TO BE SAFE.
- Outside of code, AI was only used to find bugs, propose solutions to problems that were truly too difficult for me to solve in a timely manner, and to double-check my logic. No code was directly added by AI to fix said bugs.
- When recovering my missing commit history, Claude Sonnet 5.6 was used to report what it thought happened. I then double-checked with the actual commits and then wrote commit notes based on that, not copypasted from the actual AI report.
## asset reuse notice
The following was reused from an older project. Some AI code (<5%) was mixed in during that older project. Collaborators on the older project were contacted for permission to use the assets they worked on, if any.
Copypasting these in did not count any Hackatime minutes, as far as I know. 10 seconds each, at most.
These were later modified to add features and values relevant to this game. Modifications were what took 99% of the time spent in Hackatime on these scripts.
- All of CharacterHandler
- ReplicatedStorage.DataStoreHandler
- ValueInit and CharInitiation and CollectionsHandler in ServerScriptService.Globals
- Everything in GlobalPScripts
- Settings, Cutscenes, Popups, and Music GUI (scripts only)
- ReplicatedStorage.CombatItems (for hitboxes and stuff)
- Buffers, ValueTables, part of Databases.CombatInfo (ReplicatedStorage.Modules)
- Audio in game.Workspace and the sounds used there (not counting sounds for Stride kicks)
- BallOS UI for "server" (ONE laptop)
- Persistent hazards (Floor Pipe, Ceiling Pipe, Jump Seal, etc.)
## non-first party assets
This game uses Adonis. It is not shown in the repo for commits after 12/24, 12:05PM.
Sound effects were sourced from the Roblox Creator Store. Sources include, but are not limited to:
- Team Fortress 2
- Half-Life 1/2
- Pro Sound Effects
- pixabay
- freesound
- Bandlab Samples (Free)
- Metal Gear Rising: Revengeance
- The Battle Bricks
- Escape From Tarkov
- FNAF ("I always come back")
- Samsung
- Wii Crash Sound
- FlightReacts
Textures for VFX, UI, and other things (such as the job application jumpscare) were also sourced from the Roblox Creator Store. Sources here are even more unclear, but include the images from:
- Better Particles (Plugin)
- Lucide
## commit time notice
(For reviewers)
I didn't know that all code had to be put into GitHub until ~20 hours in, and this was my first Hack Club project.
Some of the first 20 hours was building the walls, floors, and ceilings of the facility, as well as the Stride movement ability. The other half was setting up the actual systems behind the game, like the scorer. Aside from datastore, I had to make these from (relatively) scratch, with some code copypasted from older projects with similar systems.

The file "first20HoursCommitMessages.md" contains a list of "commit messages" for those first 20 hours.
Alternatively, check the branch "first-20-hours-versions" for a view of the source code during those commits. It has retroactively timestamped commits showing what happened during those hours.
**These commits DO NOT HAVE DESCRIPTIONS!** Go to **first20HoursCommitMessages.md** to see the descriptions!
### Place Creation Date
The place shows its creation date on Roblox as 12/7/2025.
However, this is because it was pretty much just a baseplate and the main UI (NO code was functional) until I heard about Taiyaki, and that gave me an excuse to actually do this project.
I can show version history on demand for this place.

### Irregular Time Distribution
Furthermore, Hackatime would often not count full minutes during the process of placing all of the hazards and lights around the facility. However, it would often overcount full minutes when designing more detailed models.
According to my estimations, these two phenomena ended up canceling each other out. I took every step possible to avoid overstating my hours on Hackatime.

Some coding time may also seem inflated. But this project was never meant to be a one-and-done. I made the code such that, months or even years in the future, I won't go back to this project and have a spaghetti codebase to look at. Every safeguard and every redundancy I put in was so I wouldn't do triple the work in three months. This is a habit I've built over three years of serious coding.
### Ownership of BCI
MyonSlash is my dev account on Roblox, while brianxu is my account for playing games. I keep them separate so that I can easily access games I built on MyonSlash and keep my main progress on brianxu. Also, it's good for testing multiplayer.
I own Ball Core Incorporated, through the MyonSlash account.
