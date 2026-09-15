# FS25 Forage Wagon Hay Lock

A Farming Simulator 25 script mod by **Boy Meets Farming**.

## What it does

Forage Wagon Hay Lock locks the first supported grass or hay fill type collected by a forage wagon until it is emptied.

Once a supported fill type is in the wagon:

- More of the **same fill type** can still be collected normally.
- Hay cannot overwrite collected grass.
- Grass cannot overwrite collected hay.
- Fresh and dry Clover or Alfalfa variants remain separate on compatible modded maps.

When the wagon is empty, or contains an unsupported material, normal collection behaviour is unchanged.

## Supported fill types

- Grass (`GRASS_WINDROW`)
- Hay (`DRYGRASS_WINDROW`)
- Clover and Clover Hay (`CLOVER_WINDROW`, `DRYCLOVER_WINDROW`) — on compatible modded maps
- Alfalfa and Alfalfa Hay (`ALFALFA_WINDROW`, `DRYALFALFA_WINDROW`) — on compatible modded maps

## Installation

1. Download `FS25_ForageWagon_HayLock.zip` from the GitHub Releases page.
2. Place the ZIP in your Farming Simulator 25 `mods` folder.
3. Enable **Forage Wagon Hay Lock** when loading your save.

Do not unzip the downloaded release file before placing it in the FS25 mods folder.

## Version

Current version: **0.1.0.5**

## Changelog

### 0.1.0.5

- Fixed registration for standard and custom forage-wagon vehicle types.
- Grass already loaded can no longer be overwritten by hay.
- Hay already loaded can no longer be overwritten by grass.
- Keeps supported Clover and Alfalfa variants separate.

## Author

**Boy Meets Farming**
