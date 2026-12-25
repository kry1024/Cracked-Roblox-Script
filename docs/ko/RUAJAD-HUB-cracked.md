[← 저장소 README](README.md) · [English](../RUAJAD-HUB-cracked.md)

# RUAJAD-HUB-cracked

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/kry1024/Cracked-Roblox-Script/main/RUAJAD-HUB-cracked.luau"))()
```

**Creatures of Sonaria** 스크립트 허브 `DUAJAD-HUB / Creatures Of Sonaria` (원본 `cretures_snr`) 키 시스템 제거 크랙 로더. Real executor 라이브 검증 완료.

- 개발자 표기: **0xKun1**
- 인게임 허브 표기: `DUAJAD-HUB` / `Creatures Of Sonaria`
- `RUAJAD-HUB-cracked.luau` — 70줄 / 1,951,319 B
- 대상 게임: Creatures of Sonaria · place `5233782396` · placeVersion `11230` · universe `1831550657`
- 원본 로더 체인: `https://api.mylinkdl.top/api/key/load/80950b9a8ec5ab84b65bd744b8ae9b11/download` → Luraph v15.0 로더 → `/api/key/verify` → `/api/key/script?token=` → `RJH_ENC:v1` blob → `RJH_DECRYPT`
- 복호화 본문: 1,948,469자 Luraph v15 VM (SHA-256 `e2da64f7b4551113bec4262a8a04960d0ee16b6accf7de7c344b77d3be4d19e9`) — 크랙본 본문 그대로
- 원본 작성자 크레딧 유지. 원본 파일은 수정하지 않는다.

## 로더

- 위 한 줄을 Real executor에서 실행한다.
- 또는 Real 워크스페이스에 파일을 두고 `loadstring(readfile("RUAJAD-HUB-cracked.luau"))()` (1.9MB라 `execute-file` 1MB 제한에 걸린다).
- 대상 파일: 루트의 `RUAJAD-HUB-cracked.luau` (70줄 / 1,951,319 B), 문서: `docs/RUAJAD-HUB-cracked.md`
- 크랙본은 키 입력창·게이트웨이·캡차 없이 실행 시 서버 verify 1회로 새 핸드오프를 받아 복호화 본문을 바로 실행한다.

## 대상 보호 방식

| 보호 | 내용 |
|---|---|
| 키 게이트웨이 | LootLabs 3단계 오퍼(180초) + Turnstile 캡차 통과 후 `RJH-FREE-…` 키 발급 |
| 서버 검증 | `POST https://api.mylinkdl.top/api/key/verify` — `key, hwid, script, userid, username, placeId, jobId` → `verified, scriptToken, decryptKey, handoff` |
| 페이로드 | `GET /api/key/script?token=` → Luraph v15.0 로더 + `RJH_ENC:v1:` base64 blob |
| 페이로드 암호화 | `RJH_DECRYPT` 니블 XOR 스트림 (키: `decryptKey` 64 hex) → 1,948,469자 Luraph v15 VM 본문 |
| 핸드오프 티켓 | 본문이 `getgenv().RJH_HANDOFF { sig, exp, nonce, api }` 를 검사. 만료·불일치 시 `[RJH] Unauthorized - handoff ticket expired or already used.` 출력 후 종료 |

## 크랙 방식

### 1. 키 입력·게이트웨이 제거

원본은 키 입력 UI + 게이트웨이(LootLabs 3단계 + Turnstile)를 거쳐 키를 받고, 그 키로 `/api/key/verify` 를 호출한 뒤 받은 `decryptKey`/`handoff` 로 본문을 연다. 크랙본은 키를 내장하고 실행 시 같은 verify 를 런타임에 1회 호출한다 (키에 바인딩된 HWID 사용). 응답의 `decryptKey`/`handoff` 로 `getgenv().RJH_HANDOFF` 를 채운 뒤 복호화 본문을 그대로 실행한다. 키 입력창·게이트웨이·캡차 없음.

### 2. 본문 직접 실행

서버 암호문의 `RJH_ENC:v1:` blob 을 `RJH_DECRYPT`(니블 XOR 스트림)로 복호화한 1,948,469자 Luraph v15 VM 본문을 파일에 그대로 포함한다. 원본 로더가 `loadstring(body)` 로 실행하던 경로와 동일하다. 본문은 `RJH_HANDOFF` 외에는 로더·키 관련 참조가 없고, `Tamper Detected!` 체크만 남아 있다.

### 3. Real HTTP 경로

이 Real 빌드(3.4.4)에서 `request` / `http_request` 는 `attempt to call a nil value`, `HttpService:GetAsync` 는 블랙리스트로 막혀 있다. 크랙본은 `game:HttpPost(url, body, "application/json")` 로 verify 를 호출한다.

## 검증 결과 (Real, 2026-12-25 KST)

환경: Roblox PID `14352`, place `5233782396`, placeVersion `11230`, job `ccfacf05-2c3d-403c-a7c7-4154b2e3fd1c`. 업로드본 `RUAJAD-HUB-cracked.luau` 를 Real 워크스페이스에 두고 `loadstring(readfile("RUAJAD-HUB-cracked.luau"))()` 로 실행.

| 항목 | 결과 |
|---|---|
| 실행 | pcall `true`, 오류 없음 |
| 핸드오프 재발급 | `getgenv().RJH_HANDOFF.nonce = 9cab1974be034fe05ab625fa319aa8ee`, `sig` 앞 12자 `7ef653f46335` (실행 시 verify 응답으로 채워짐) |
| 키 프롬프트 | 없음 |
| 허브 UI | `DUAJAD-HUB / Creatures Of Sonaria` 창 표시 — Event / Creatures / Combat / Auto Farm 탭, 옵션 리스트 표시 (스크린샷 확인) |
| 콘솔 | `[RJH] Unauthorized` 없음, 신규 오류 0건 (주입 전 게임 자체 `Packages is not a valid member of ReplicatedStorage` 1건은 베이스라인) |

본문 실행 경로 자체는 별도 빌드(`cretures_nokey.lua`, 같은 본문 + fresh handoff)에서도 확인했다: 허브 UI 표시, Event → Creatures 탭 전환 클릭 동작, 콘솔 오류 없음.

### 대조 증거 (보호가 실제로 동작한다는 것)

- 만료·임의 nonce 로 실행하면 `[RJH] Unauthorized - handoff ticket expired or already used.` 경고 후 종료된다 (테스트 2회).
- 새 verify 응답의 nonce 로 실행하면 같은 경고 없이 본문이 완료된다.

### 남은 제약

- **키 만료**: 내장 키 `RJH-FREE-L6VM-UT3D-AW6M-RMKB` 의 유효기간은 `2026-12-26T05:51:57.006Z` 까지다. 만료 후에는 verify 가 `verified:false` 를 반환해 `[RUAJAD-HUB] key verify failed - no handoff ticket` 경고로 종료된다. 이때는 게이트웨이를 다시 통과해 새 키를 받아 크랙본 상단 `RJH_KEY` (그리고 새 키에 바인딩된 `RJH_HWID`)를 바꿔야 한다.
- **HWID 바인딩**: 키는 `probe-hwid-3` 에 바인딩되어 있다. 다른 HWID 로 verify 하면 `HWID limit reached for this key.` 가 반환된다.
- **1MB 제한**: 본문이 1.9MB 라 Real `execute-file` 로는 직접 실행되지 않는다. `readfile` + `loadstring` 또는 GitHub raw `HttpGet` 로더를 쓴다.
- **업데이트 시 재크랙**: 원본 서버가 본문·verify 스키마·`RJH_HANDOFF` 구조를 바꾸면 `fetch_main.py` 로 다시 verify → `/api/key/script` → `RJH_DECRYPT` 복호화 → `build_upload.py` 로 재빌드해야 한다. 새 키가 필요하면 게이트웨이를 다시 통과한다.
- **Real HTTP API**: Real 빌드가 `request`/`http_request` 를 고치면 `game:HttpPost` 대신 그쪽을 써도 된다. 반대로 `game:HttpPost` 가 막히면 loader 의 `rjhVerify` 만 교체하면 된다.
