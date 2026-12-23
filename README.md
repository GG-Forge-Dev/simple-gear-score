# SimpleGearScore

[Español](README.es.md)

Addon for WoW Forever (client 1.60, Interface 16001), made by [GG Forge](https://gg-forge.com/en/?ref=simplegearscore). In English, Spanish and Portuguese.

Your GearScore and average item level in the character window, and other players' when you point at them. Nothing else: no windows, sounds or announcements.

## Usage
- Open your character window: the line sits at your character's feet and never covers the stats. Point at it to see which number is good for your level.
- Point at a nearby player for a moment, out of combat, to see theirs.
- `/sgs` opens the options: turn off either part or the minimap button.

## What the color means
It compares with wearing pieces of your own level in every slot: green (normal), blue (good) or purple (excellent). Gray is below all green. At level 60: normal from 588, good from 742 and excellent from 831.

The number uses the usual formula, so it matches other GearScore addons that use it. It does not measure how well someone plays, nor whether the stats suit them.

## Lightweight
It keeps no item lists and does nothing until you open the character window or point at someone. It waits for the mouse to stay still before asking for gear, never competes with the inspect window and remembers each player for 5 minutes.

## Credits
Formula: GearScore and GearScoreLite, by Mirrikat45. Forever weights checked against iLevelPeek Forever, by Efymer (MIT).

## Development
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Releases are published to CurseForge and Wago by pushing a `vX.Y.Z` tag (see `docs/publicar.md`).
