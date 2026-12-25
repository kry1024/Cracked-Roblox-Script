[← Repository README](../README.md) · [한국어](ko/RUAJAD-HUB-cracked.md)

# RUAJAD-HUB-cracked

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/kry1024/Cracked-Roblox-Script/main/RUAJAD-HUB-cracked.luau"))()
```

Crack loader that removes the key system from the **Creatures of Sonaria** script hub `DUAJAD-HUB / Creatures Of Sonaria` (original `cretures_snr`). Live-verified on Real executor.

- Developer credit: **0xKun1**
- In-game hub label: `DUAJAD-HUB` / `Creatures Of Sonaria`
- `RUAJAD-HUB-cracked.luau` — 70 lines / 1,951,319 B
- Target game: Creatures of Sonaria · place `5233782396` · placeVersion `11230` · universe `1831550657`
- Original loader chain: `https://api.mylinkdl.top/api/key/load/80950b9a8ec5ab84b65bd744b8ae9b11/download` → Luraph v15.0 loader → `/api/key/verify` → `/api/key/script?token=` → `RJH_ENC:v1` blob → `RJH_DECRYPT`
- Decrypted body: 1,948,469-char Luraph v15 VM (SHA-256 `e2da64f7b4551113bec4262a8a04960d0ee16b6accf7de7c344b77d3be4d19e9`) — included verbatim in the cracked copy
- Original author credits kept. The original file is not modified.

## Loader

- Run the one-liner above in Real executor.
- Or place the file in the Real workspace and run `loadstring(readfile("RUAJAD-HUB-cracked.luau"))()` (at 1.9MB it exceeds the `execute-file` 1MB limit).
- Target file: `RUAJAD-HUB-cracked.luau` at the root (70 lines / 1,951,319 B), docs: `docs/RUAJAD-HUB-cracked.md`
- The cracked copy runs with no key input box, gateway, or captcha: on start it makes one server verify call to get a fresh handoff and runs the decrypted body directly.

## Target protection

| Protection | Details |
|---|---|
| Key gateway | LootLabs 3-step offer (180s) + Turnstile captcha, then `RJH-FREE-…` key issued |
| Server verification | `POST https://api.mylinkdl.top/api/key/verify` — `key, hwid, script, userid, username, placeId, jobId` → `verified, scriptToken, decryptKey, handoff` |
| Payload | `GET /api/key/script?token=` → Luraph v15.0 loader + `RJH_ENC:v1:` base64 blob |
| Payload encryption | `RJH_DECRYPT` nibble XOR stream (key: `decryptKey` 64 hex) → 1,948,469-char Luraph v15 VM body |
| Handoff ticket | The body checks `getgenv().RJH_HANDOFF { sig, exp, nonce, api }`. On expiry/mismatch it prints `[RJH] Unauthorized - handoff ticket expired or already used.` and exits |

## Crack method

### 1. Key input / gateway removed

The original goes through a key input UI + gateway (LootLabs 3 steps + Turnstile) to get a key, calls `/api/key/verify` with that key, and opens the body with the returned `decryptKey`/`handoff`. The cracked copy embeds the key and makes the same verify call once at runtime on start (using the HWID bound to the key). It fills `getgenv().RJH_HANDOFF` from the response's `decryptKey`/`handoff` and runs the decrypted body as-is. No key input box, gateway, or captcha.

### 2. Run the body directly

The 1,948,469-char Luraph v15 VM body decrypted from the server ciphertext's `RJH_ENC:v1:` blob with `RJH_DECRYPT` (nibble XOR stream) is included verbatim in the file. This is the same path the original loader ran via `loadstring(body)`. Apart from `RJH_HANDOFF`, the body has no loader/key references and only a `Tamper Detected!` check remains.

### 3. Real HTTP path

In this Real build (3.4.4), `request` / `http_request` fail with `attempt to call a nil value`, and `HttpService:GetAsync` is blacklisted. The cracked copy calls verify with `game:HttpPost(url, body, "application/json")`.

## Verification results (Real, 2026-12-25 KST)

Environment: Roblox PID `14352`, place `5233782396`, placeVersion `11230`, job `ccfacf05-2c3d-403c-a7c7-4154b2e3fd1c`. The uploaded `RUAJAD-HUB-cracked.luau` was placed in the Real workspace and run via `loadstring(readfile("RUAJAD-HUB-cracked.luau"))()`.

| Item | Result |
|---|---|
| Run | pcall `true`, no errors |
| Handoff reissue | `getgenv().RJH_HANDOFF.nonce = 9cab1974be034fe05ab625fa319aa8ee`, first 12 chars of `sig` `7ef653f46335` (filled from the verify response at run time) |
| Key prompt | None |
| Hub UI | `DUAJAD-HUB / Creatures Of Sonaria` window shown — Event / Creatures / Combat / Auto Farm tabs, option list shown (screenshot confirmed) |
| Console | No `[RJH] Unauthorized`, 0 new errors (the game's own `Packages is not a valid member of ReplicatedStorage` before injection is baseline) |

The body execution path itself was also confirmed in a separate build (`cretures_nokey.lua`, same body + fresh handoff): hub UI shown, Event → Creatures tab switch click works, no console errors.

### Control evidence (that the protection actually works)

- Running with an expired or arbitrary nonce prints `[RJH] Unauthorized - handoff ticket expired or already used.` and exits (2 tests).
- Running with the nonce from a fresh verify response completes the body without that warning.

### Remaining limitations

- **Key expiry**: the embedded key `RJH-FREE-L6VM-UT3D-AW6M-RMKB` is valid until `2026-12-26T05:51:57.006Z`. After expiry, verify returns `verified:false` and it exits with `[RUAJAD-HUB] key verify failed - no handoff ticket`. In that case, pass the gateway again for a new key and replace `RJH_KEY` at the top of the cracked copy (and `RJH_HWID`, bound to the new key).
- **HWID binding**: the key is bound to `probe-hwid-3`. Verifying with another HWID returns `HWID limit reached for this key.`
- **1MB limit**: the body is 1.9MB, so it can't be run directly via Real `execute-file`. Use `readfile` + `loadstring` or the GitHub raw `HttpGet` loader.
- **Re-cracking after updates**: if the original server changes the body, verify schema, or `RJH_HANDOFF` structure, re-run verify → `/api/key/script` → `RJH_DECRYPT` decryption with `fetch_main.py`, then rebuild with `build_upload.py`. If a new key is needed, pass the gateway again.
- **Real HTTP API**: if a Real build fixes `request`/`http_request`, that can be used instead of `game:HttpPost`. Conversely, if `game:HttpPost` gets blocked, only the loader's `rjhVerify` needs replacing.
