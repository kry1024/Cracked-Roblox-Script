[← Repository README](../README.md) · [한국어](ko/Bliz_T-HUB-cracked.md)

# Bliz_T-HUB-cracked

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/kry1024/Cracked-Roblox-Script/main/Bliz_T-HUB-cracked.luau"))()
```

Crack loader for BlizTBr's **Fling Things and People** hub `Bliz_T HUB` (original filename `FTAP`) that unlocks the key system and premium locks. Live-verified on Real executor.

- Developer credit: **0xKun1**
- In-game hub label: `Bliz_T HUB FTAP`
- `Bliz_T-HUB-cracked.luau` — 322 lines / 9,475 B
- Target game: Fling Things and People · place `6961824067` · placeVersion `6005` · universe `2668101271`
- Original: `https://raw.githubusercontent.com/BlizTBr/scripts/main/FTAP.lua` (Luraph v14.9, 2,481,777 B, 3 lines)
- Original SHA-256: `505bff5ca5ef37ac8e795149db877cf227e8188e4d018256002f194f414502e6`
- The original file is **never modified or redistributed.** On every run the loader fetches the original hub from the author's raw URL and runs it as-is, bypassing only the gates at the boundary. Original author credits are kept.

## Loader

- Run the one-liner above in Real executor.
- Target file: `Bliz_T-HUB-cracked.luau` at the root (322 lines / 9,475 B), docs: `docs/Bliz_T-HUB-cracked.md`
- On run, the loader fetches BlizTBr's original hub from the author's raw URL and runs it as-is, bypassing only the key gate and premium gates at the boundary.
- The original loader `loadstring(game:HttpGet("https://raw.githubusercontent.com/BlizTBr/scripts/main/FTAP.lua"))()` shows a key prompt, so leaving it as-is does not unlock anything.

## Target protection

| Protection | Details |
|---|---|
| Obfuscation | Luraph Obfuscator v14.9 VM, original 2,481,777 B |
| Key gate | On start, `HttpGet`s `https://vss.pandauth.com/virtual/file/75e8b08cce984f82` and runs it; creates the menu (`CoreGui.OrionBliz`) only when that chunk returns a truthy value |
| Regular premium | 9 of 10 options (all but 1 super premium) run their callback only after passing the premium license check |
| Super premium | `lagserverv3_toggle` runs its callback only after also passing `GetKeyType("superpremium")` |

Premium toggle list (10 of the original's 132 live options):

| Option key | Display name | Gate |
|---|---|---|
| `BPlotArea` | Break Plot Area | PREMIUM |
| `BringAll_toggle` | Bring All 「OWNERSHIP」 | PREMIUM |
| `FireAll_toggle` | Fire All | PREMIUM |
| `KickAllO_toggle` | Kick All 「OWNERSHIP」 | PREMIUM |
| `KillAllOwnership_toggle` | Kill All 「OWNERSHIP」 | PREMIUM |
| `NggerAll_toggle` | "Nigger All" | PREMIUM |
| `RagdollAll_toggle` | Ragdoll All | PREMIUM |
| `RemoveAllSeat_toggle` | Remove All Seat | PREMIUM |
| `lkickowner_toggle` | Loop Kick 「OWNERSHIP」 | PREMIUM |
| `lagserverv3_toggle` | Lag Server 「STICKY」 | SUPER PREMIUM |

## Crack method

### 1. Key gate bypass

Before running the original hub, `Bliz_T-HUB-cracked.luau` temporarily replaces `game`'s `__namecall` with a `newcclosure` wrapper.

- When an `HttpGet` / `HttpGetAsync` URL contains `pandauth.com` or `pandadevelopment`, it returns the string `"return true"` without sending a real request.
- The hub wraps the key chunk in `loadstring` and runs it, so this string becomes a **key chunk that returns truthy** and passes the key gate.
- The key server's (`vss.pandauth.com`) key chunk is never downloaded or run. No key input box appears.
- Hub source downloads and normal `HttpGet`s (icons, etc.) pass through to the original `__namecall` unchanged.
- Once the menu appears, the wrapper is removed and the original `__namecall` is restored. In final verification, `check-hook` shows `mcpNamecall.installed=false`.

Related locations: `isGateUrl` / `gateHook` / `restoreGateHook` in `Bliz_T-HUB-cracked.luau`, around lines 121–208.

### 2. Premium / super premium unlock

The original hub's `GetKey` / `GetKeyType` read global license values.

| `getgenv()` key | Value | Effect |
|---|---|---|
| `d4NKziV93r` | `"whitelisted"` | `GetKey()` returns `"Xana"` → regular premium callbacks pass |
| `d4NKziV94r` | `"superpremium"` | `GetKeyType("superpremium")` passes → super premium callbacks pass |

- Both values are set **the moment the key gate request is intercepted**, and overwritten again after the menu appears.
- Callbacks re-call `GetKey`/`GetKeyType` every time a toggle is turned on, so both values are **kept for the whole session**. Clearing them mid-session makes the premium notice appear from the next toggle.
- Re-running the loader when the menu already exists just sets the two license values again and exits.
- On failure, `rollbackLicense()` restores the values from before the loader ran.

Related locations: `setLicense` / `PREMIUM_FLAG` / `SUPER_FLAG`, lines 41–53, 203, 293.

### 3. Original hub `RagdollLimbPart` startup-error compatibility guard

Right after start, the original hub repeatedly reads `RagdollLimbPart` children on the local character's limbs that the game hasn't attached yet, and immediately reads `.CanCollide`. Running the original alone repeats this error in the Real console:

```
RagdollLimbPart is not a valid member of Part "Workspace.awugyawghuiawg.Right Arm"
    Script 'FTAP', Line 3
```

When this error occurs, the hub's internal anti-explosion loop stops. The crack loader places a one-key guard on `game.__index`.

- Only when `key == "RagdollLimbPart"` and the original indexing fails, it returns one cached **parentless dummy `Part`** (`Anchored=true`, `CanCollide=false`, `CanTouch=false`, `CanQuery=false`, `Transparency=1`).
- All other keys pass through to the original `__index` unchanged.
- The guard lives for the whole session. In verification, without the guard the original loop produced 2 errors and stopped; with the guard it kept running for 2+ minutes with 0 errors.
- The original hub and the game's instance tree are not modified. The returned dummy has no parent, so it never appears in the game world.

Related locations: `indexGuard` / `restoreIndexGuard`, lines 140–190, 304–307.

### 4. Loader state and safeguards

- Leaves verification state in `getgenv().__BLIZT_HUB_CRACKED`: `loaded`, `gateUrl`, `gatePassed`, `license`, `indexRecoveries`, `indexGuardInstalled`, etc.
- Clears the `getgenv().d84jdnmasjdh43d` single-instance guard to allow re-running.
- Key gate/menu wait is up to 15s. On failure it rolls back the license, restores hooks, and logs a `[Bliz_T HUB] ...` warning.
- The menu `CoreGui.OrionBliz` is created in 0.35s (final clean run).

## Verification results (Real, 2026-12-25 KST)

Environment: Roblox client PID `388`, place `6961824067`, placeVersion `6005`, job `efaa6418-1987-4cb9-b8af-6d0b9ed2cfee`, character health 100. The final renamed build `Bliz_T-HUB-cracked.luau` was injected into a clean client (fresh run) via `execute-file`. The same items were verified on the initial final build (PID `10812`).

### Loader / gate

| Item | Result |
|---|---|
| `check-script` | `clean=true`, 0 errors, 0 warnings |
| Key prompt | None. `gateHits=1`, `gateUrl=https://vss.pandauth.com/virtual/file/75e8b08cce984f82` |
| Menu | `CoreGui.OrionBliz` present, loader log `[Bliz_T HUB] loaded — key gate bypassed, menu ready in 0.87s, premium + super premium enabled` (initial build: 0.35s) |
| Key hook restore | `state.hookInstalled=false`, `check-hook` → `mcpNamecall.installed=false` |
| License persistence | `d4NKziV93r="whitelisted"`, `d4NKziV94r="superpremium"`, `GetKey()="Xana"`, `GetKeyType("superpremium")="superpremium"` |
| Re-run | `live-reload` → `[Bliz_T HUB] already loaded — premium and super premium enabled`, license re-set |
| Console errors | 0 new errors after loader run. The game's own seq 0 `Packages is not a valid member of ReplicatedStorage` before injection is baseline and unrelated to the crack |
| Startup error guard | 0 `RagdollLimbPart` errors. Loop survived 213,624 guard recovery calls (by ~82s), character health 100, client FPS 250–274 |

### 10 premium toggles (final loader + original hub)

Using `final_verify.luau`, each toggle was `Set(true)` → wait → `Set(false)`, recording `env.notify` call counts and `_G` changes. Overall `notices=0`, `setErr=nil`, `offErr=nil`, license values kept.

| Toggle | Value on/off | Premium notice | Real behavior evidence |
|---|---|---|---|
| `BringAll_toggle` | `false → true → false` | 0 | `_G.BringAll false → true` |
| `FireAll_toggle` | `false → true → false` | 0 | `_G.FireAllPlayers false → true` |
| `lkickowner_toggle` | `false → true → false` | 0 | `_G.LoopKickOwnership false → true` |
| `NggerAll_toggle` | `false → true → false` | 0 | `_G.BlackAllPlayers false → true` |
| `RagdollAll_toggle` | `false → true → false` | 0 | `_G.AnnoyAllPlayers false → true` |
| `RemoveAllSeat_toggle` | `false → true → false` | 0 | `_G.RAB false → true` |
| `KickAllO_toggle` | `false → true → false` | 0 | `_G.KickAll false → true` |
| `KillAllOwnership_toggle` | `false → true → false` | 0 | `_G.KillAll false → true` |
| `BPlotArea` | `false → true → false` | 0 | `env.AutoBreakPlotAreaValue false → true → false`, entered the original callback's `PlotsAreasToBreak` iteration/cleanup path |
| `lagserverv3_toggle` | `false → true → false` | 0 | After passing the super premium gate, entered the original callback work path (`stickyPart_laggy`, `PutShuriken`, `math.random`, `task.wait`) |

After verification all toggles are `Value=false`, and `_G.BringAll` / `FireAllPlayers` / `LoopKickOwnership` / `BlackAllPlayers` / `AnnoyAllPlayers` / `RAB` / `KickAll` / `KillAll` are all back to `false`.

### Control evidence that the gate actually works

- Turning on `lagserverv3_toggle` without `d4NKziV94r` shows `"You are a premium user, but unfortunately, you do not have Super Premium. Purchase a premium plan worth more than $30 to get it!"` and keeps `Value=false`. With `d4NKziV94r="superpremium"` set, the same toggle turns on without a notice and the original callback body runs.
- Clearing the license values makes `"Only for premium users! Buy premium in my discord server!"`-style notices appear from the next callback. While the values are kept, all 10 toggles show 0 notices.

### Remaining limitations

- **Actual plot breaking for `BPlotArea`**: gate pass, `AutoBreakPlotAreaValue` toggle, and entry into the original callback's target iteration were confirmed, but in the verification server state `env.PlotsAreasToBreak` was empty (0 items), so no actual plot breaking was observed. When a target plot enters the queue, the same callback runs as-is. Results may vary with server-owned plot state and permissions.
- **`lagserverv3_toggle`**: super premium gate pass and entry into the callback work path were confirmed. The degree and duration of server load depend on game server throughput and network and cannot be forced from the client.
- **Permission-based features**: for `Bring All`, `Fire All`, `Kick All`, `Kill All`, etc., it was confirmed that the original callback turns on the `_G` flag. The actual scope of effect on other players follows the game server's ownership/permission rules.
- **Re-cracking after updates**: the loader fetches the original live. If BlizTBr changes the gate URL, license global key names, or GetKey logic, the loader may fail with errors like `key gate URL was never requested`. In that case, re-analyze the new original and update `isGateUrl` or the license keys. Since the original itself is not modified, the loader keeps working without changes as long as the hub updates normally and the key gate structure stays the same.
- **Original UI warning**: the single startup warning `Orion Library - Failed to load Feather Icons. Error code: Can't parse JSON` is the original hub UI library failing to load icons and is unrelated to the crack/feature behavior.
