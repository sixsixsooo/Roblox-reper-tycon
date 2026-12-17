# Roblox Rapper Tycoon

This folder is the local source project. The Roblox experience and its published place remain in Roblox Creator Hub.

## Connect to Roblox Studio

1. For normal development, open the private staging Start Place `129107090284026` (Universe `10787527407`) in Roblox Studio. The production Start Place is `94522988971929` (Universe `10787510723`).
2. The Rojo 7.7.1 CLI is installed at `%LOCALAPPDATA%/Programs/Rojo/rojo.exe`.
3. If the staging Rojo server is stopped, run `rojo serve default.project.json` from this directory. Leave the terminal open while connected to `localhost:34872`. Stop it with Ctrl+C.
4. Open the Rojo plugin in Studio and select Connect. The plugin should be version 7.x.

Rojo manages scripts in `src/shared`, `src/server`, and `src/client`. Other objects in the place are preserved during sync. `default.project.json` permits sync only to staging Place `129107090284026`. Use `production.project.json` explicitly for a reviewed production release; its `servePlaceIds` permits only production Place `94522988971929`. Keep these two experience windows clearly distinguished before connecting or publishing.

## Playing the game

- The city is generated on Play. The synced place can show a baseplate in edit mode. The packaged local copy also includes an editable preview, replaced during Play.
- Press Play, then use Build to reach the next pad. Walk over the pad or press E. Collect money from the vault. Each of the eight plots has 48 purchases over eight stages. Set the server capacity to eight in Creator Hub.
- Open Studio to make a 16-step beat with 4–48 hits, then release it to Charts. Players can vote once after eight seconds of playback, up to three tracks per artist. Four and five stars grant one and two HYPE respectively. HYPE caps the income multiplier at 3×. Top Artists aggregates the current top 24 tracks.
- Promotion costs 2,500 in-game cash for one hour. Eligible listeners receive 150 for any rating. Inventory shows the current free drop odds. Time rewards unlock every ten minutes. Building milestones have fixed rewards.
- Live studio performances: an owner can play a published beat for nearby players. Eligible players can use Roblox's built-in proximity voice chat to rap together. The game does not record or store microphone audio.
- Production offers the optional VIP Studio pass (+25% cash income) and 10,000 Cash developer product. The server handles fulfillment. See Studio testing for the separate Staging configuration.

## Sunset Records District

Start at the crown fountain. Open **Tycoon → District** for Talent Hub, Records, Event Stage or Shop. The latter three destinations place you within interaction range. Press E or tap the prompt. Talent Hub reserves five empty positions for future artists.

The purchased floor determines the five outdoor stages. The optional Garden pad opens at stage 2 and sells four permanent cosmetic upgrades in order. Existing career and income rules stay the same. Stages 3–5 add one, two or three artist positions and an outdoor beat station.

Keep the imported DistrictKit in ServerStorage alongside ResidenceKit. No extra import is needed for this revision. Standalone builds use the verified references in `src/server/DistrictKit.rbxmx`. For a future art revision, run Blender in background mode with `tools/district/generate_assets.py` and then `tools/district/preview.py`. Check the renders before copying DistrictCatalog.luau and MapConfig.luau from `assets/district` to `src/server`. If mesh data changed, import the updated GLB in Staging, download a place copy and run `lune run tools/residence/import.luau "copy.rbxl" district`. Check the revision against the district entry in ASSET_MANIFEST.json before building.

## Player residences

The 48 existing purchases raise twelve categories from level 1 to 5. The third, thirteenth, twenty-fifth and thirty-seventh purchases expand the house. The eight career levels still determine rewards. Use E by the entrance, workstation or penthouse lift. The lift connects the gallery to the roof.

Staging already has the imported `ServerStorage/ResidenceKit`. Leave it there. Code changes sync through Rojo. Stop and restart Play to rebuild the houses. The local build includes the same mesh and PBR references through `src/server/ResidenceKit.rbxmx`. No new uploads are needed to play. Publishing a place is a separate step.

For a new art revision only, run Blender from the repository root with `--background --factory-startup --python tools/residence/generate_assets.py`, then repeat with `tools/residence/preview.py`. Keep the cache. Review the changed renders. Import the verified GLB with its materials as one model named `ResidenceKit` in a private Studio copy. Keep a single active source kit in ServerStorage. Download a copy and run `lune run tools/residence/import.luau "copy.rbxl"` to extract verified asset references. Confirm scale, orientation, materials and access in Staging before distribution.

For QA only, temporarily sync **one** of `tools/residence/studio-check.luau` or `tools/residence/walkthrough.luau` as `src/server/ResidenceQA.server.luau`. The first uses a synthetic profile. The second requires a solo Studio session with a saved Sky Penthouse. Click Play in the game and use E at each stop. Stop Play and remove the temporary copy before building.

## Audio setup

Four original WAV samples are in `assets/audio`. They are generated by `node tools/generate-samples.mjs` and were uploaded to the experience owner's Creator Hub account. Their asset IDs are in `src/shared/SoundLibrary.luau`.

## Build and verification

Run these commands from the project directory with Rojo, Luau and Lune on PATH.

```sh
luau-compile --null src tools/check.luau
rojo build default.project.json -o tycoon-source.rbxl
lune run tools/check.luau tycoon-source.rbxl "Rapper Tycoon.rbxl"
```

The offline checks exercise map construction, all upgrades, plot permissions, receipts, ratings, promotion, HYPE, drop odds and UI construction. They use simulated services. Run a multiplayer test in Studio for real physics, audio permissions, network behavior and device performance.

## Studio testing

Studio uses temporary profiles and charts outside [Rapper Tycoon (Staging)](https://create.roblox.com/dashboard/creations/experiences/10787527407/overview). Live servers use the experience's DataStores. The profile upgrade keeps existing cash, fame, owned IDs, releases and receipts. Studio tests in staging can change staging data. In-memory practice sessions disable Robux prompts.

Staging uses product `3745979160` for cash. Its VIP button stays disabled until a valid staging pass exists. Configure the pass in [Monetization / Passes](https://create.roblox.com/dashboard/creations/experiences/10787527407/monetization/passes) and use its asset ID in GameConfig. Production uses pass `2120725656` and cash product `3745753219`. Additional offers with ID zero are disabled.
