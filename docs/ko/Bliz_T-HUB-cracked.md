[← 저장소 README](README.md) · [English](../Bliz_T-HUB-cracked.md)

# Bliz_T-HUB-cracked

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/kry1024/Cracked-Roblox-Script/main/Bliz_T-HUB-cracked.luau"))()
```

BlizTBr의 **Fling Things and People** 허브 `Bliz_T HUB` (원본 파일명 `FTAP`) 키 시스템·프리미엄 잠금 해제 크랙 로더. Real executor 라이브 검증 완료.

- 개발자 표기: **0xKun1**
- 인게임 허브 표기: `Bliz_T HUB FTAP`
- `Bliz_T-HUB-cracked.luau` — 322줄 / 9,475 B
- 대상 게임: Fling Things and People · place `6961824067` · placeVersion `6005` · universe `2668101271`
- 원본: `https://raw.githubusercontent.com/BlizTBr/scripts/main/FTAP.lua` (Luraph v14.9, 2,481,777 B, 3줄)
- 원본 SHA-256: `505bff5ca5ef37ac8e795149db877cf227e8188e4d018256002f194f414502e6`
- 원본 파일은 **수정·재배포하지 않는다.** 로더가 매 실행 시 원본 허브를 작성자 raw URL에서 그대로 내려받아 실행하고, 경계에서 게이트만 우회한다. 원본 작성자 크레딧은 유지한다.

## 로더

- 위 한 줄을 Real executor에서 실행한다.
- 대상 파일: 루트의 `Bliz_T-HUB-cracked.luau` (322줄 / 9,475 B), 문서: `docs/Bliz_T-HUB-cracked.md`
- 로더는 실행 시 BlizTBr의 원본 허브를 작성자 raw URL에서 그대로 내려받아 실행하고, 경계에서 키 게이트와 프리미엄 게이트만 우회한다.
- 기존 원본 로더 `loadstring(game:HttpGet("https://raw.githubusercontent.com/BlizTBr/scripts/main/FTAP.lua"))()` 는 키 프롬프트를 띄우므로 그대로 두면 잠금이 해제되지 않는다.

## 대상 보호 방식

| 보호 | 내용 |
|---|---|
| 난독화 | Luraph Obfuscator v14.9 VM, 원본 2,481,777 B |
| 키 게이트 | 시작 시 `https://vss.pandauth.com/virtual/file/75e8b08cce984f82` 를 `HttpGet` 으로 받아 실행하고, 그 청크가 truthy 값을 반환할 때만 메뉴(`CoreGui.OrionBliz`)를 생성 |
| 일반 프리미엄 | 10개 옵션 중 9개(슈퍼 프리미엄 1개 제외)가 프리미엄 라이선스 확인을 통과해야 콜백 실행 |
| 슈퍼 프리미엄 | `lagserverv3_toggle` 은 `GetKeyType("superpremium")` 확인까지 통과해야 콜백 실행 |

프리미엄 토글 목록(원본 라이브 옵션 테이블 132개 중 10개):

| 옵션 키 | 표시 이름 | 게이트 |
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

## 크랙 방식

### 1. 키 게이트 우회

`Bliz_T-HUB-cracked.luau` 는 원본 허브를 실행하기 전에 `game` 의 `__namecall` 을 `newcclosure` 래퍼로 잠시 교체한다.

- `HttpGet` / `HttpGetAsync` 호출 URL에 `pandauth.com` 또는 `pandadevelopment` 가 포함되면 실제 요청을 보내지 않고 문자열 `"return true"` 를 반환한다.
- 허브는 키 청크를 `loadstring` 으로 감싸 실행하므로 이 문자열은 **truthy 를 반환하는 키 청크**가 되어 키 게이트를 통과한다.
- 키 서버(`vss.pandauth.com`)의 키 청크는 다운로드·실행되지 않는다. 키 입력창도 뜨지 않는다.
- 허브 소스 다운로드와 일반 `HttpGet`(아이콘 등)은 원래 `__namecall` 로 그대로 전달한다.
- 메뉴가 뜨면 래퍼를 제거해 원래 `__namecall` 로 복원한다. 최종 검증에서 `check-hook` 의 `mcpNamecall.installed=false`.

관련 위치: `Bliz_T-HUB-cracked.luau` 의 `isGateUrl` / `gateHook` / `restoreGateHook`, 121–208행 부근.

### 2. 프리미엄·슈퍼 프리미엄 해제

원본 허브의 `GetKey` / `GetKeyType` 은 전역 라이선스 값을 읽는다.

| `getgenv()` 키 | 설정값 | 효과 |
|---|---|---|
| `d4NKziV93r` | `"whitelisted"` | `GetKey()` 가 `"Xana"` 반환 → 일반 프리미엄 콜백 통과 |
| `d4NKziV94r` | `"superpremium"` | `GetKeyType("superpremium")` 통과 → 슈퍼 프리미엄 콜백 통과 |

- 두 값은 **키 게이트 요청을 가로채는 순간** 먼저 설정하고, 메뉴가 뜬 뒤 다시 한 번 덮어쓴다.
- 콜백은 토글을 켤 때마다 `GetKey`/`GetKeyType` 을 다시 호출하므로 두 값을 **세션 내내 유지**한다. 중간에 지우면 다음 토글부터 프리미엄 안내가 뜬다.
- 로더를 다시 실행해 메뉴가 이미 있으면 두 라이선스 값만 다시 설정하고 종료한다.
- 실패 시 `rollbackLicense()` 로 로더 실행 전 값을 복원한다.

관련 위치: `setLicense` / `PREMIUM_FLAG` / `SUPER_FLAG`, 41–53행, 203행, 293행.

### 3. 원본 허브 `RagdollLimbPart` 시작 오류 호환 가드

원본 허브는 시작 직후 로컬 캐릭터 팔다리에 아직 게임이 붙이지 않은 `RagdollLimbPart` 자식을 반복 조회하고 바로 `.CanCollide` 를 읽는다. 원본만 실행하면 Real 콘솔에 다음 오류가 반복된다.

```
RagdollLimbPart is not a valid member of Part "Workspace.awugyawghuiawg.Right Arm"
    Script 'FTAP', Line 3
```

이 오류가 나면 허브 내부 안티 익스플로전 루프가 중단된다. 크랙 로더는 `game.__index` 에 한 키 전용 가드를 둔다.

- `key == "RagdollLimbPart"` 이고 원래 인덱싱이 실패할 때만, 캐시한 **부모 없는 더미 `Part` 1개**(`Anchored=true`, `CanCollide=false`, `CanTouch=false`, `CanQuery=false`, `Transparency=1`)를 반환한다.
- 그 외 모든 키는 원래 `__index` 로 그대로 전달한다.
- 가드 수명은 세션 전체다. 검증 중 가드가 없으면 원본 루프가 오류 2건을 내고 멈췄고, 가드가 있으면 2분 이상 오류 0건으로 계속 동작했다.
- 원본 허브나 게임 인스턴스 트리를 수정하지 않는다. 반환되는 더미는 부모가 없어 게임 월드에 나타나지 않는다.

관련 위치: `indexGuard` / `restoreIndexGuard`, 140–190행, 304–307행.

### 4. 로더 상태·안전장치

- `getgenv().__BLIZT_HUB_CRACKED` 에 `loaded`, `gateUrl`, `gatePassed`, `license`, `indexRecoveries`, `indexGuardInstalled` 등 검증용 상태를 남긴다.
- `getgenv().d84jdnmasjdh43d` 단일 인스턴스 가드를 지워 재실행을 허용한다.
- 키 게이트/메뉴 대기는 최대 15초. 실패하면 라이선스 롤백, 훅 복원, `[Bliz_T HUB] ...` 경고를 남긴다.
- 메뉴 `CoreGui.OrionBliz` 가 0.35초(최종 클린 실행)에 생성된다.

## 검증 결과 (Real, 2026-12-25 KST)

환경: Roblox 클라이언트 PID `388`, place `6961824067`, placeVersion `6005`, job `efaa6418-1987-4cb9-b8af-6d0b9ed2cfee`, 캐릭터 체력 100. 클린 클라이언트(신규 실행)에 명칭 변경 최종본 `Bliz_T-HUB-cracked.luau` 를 `execute-file` 로 주입. 초기 최종본(PID `10812`)에서도 동일 항목을 검증했다.

### 로더·게이트

| 항목 | 결과 |
|---|---|
| `check-script` | `clean=true`, 오류 0, 경고 0 |
| 키 프롬프트 | 없음. `gateHits=1`, `gateUrl=https://vss.pandauth.com/virtual/file/75e8b08cce984f82` |
| 메뉴 | `CoreGui.OrionBliz` 존재, 로더 로그 `[Bliz_T HUB] loaded — key gate bypassed, menu ready in 0.87s, premium + super premium enabled` (초기 빌드는 0.35s) |
| 키 훅 복원 | `state.hookInstalled=false`, `check-hook` → `mcpNamecall.installed=false` |
| 라이선스 유지 | `d4NKziV93r="whitelisted"`, `d4NKziV94r="superpremium"`, `GetKey()="Xana"`, `GetKeyType("superpremium")="superpremium"` |
| 재실행 | `live-reload` 시 `[Bliz_T HUB] already loaded — premium and super premium enabled`, 라이선스 재설정 |
| 콘솔 오류 | 로더 실행 후 신규 오류 0건. 주입 전 게임 자체의 seq 0 `Packages is not a valid member of ReplicatedStorage` 1건은 베이스라인이며 크랙과 무관 |
| 시작 오류 가드 | `RagdollLimbPart` 오류 0건. 가드 복구 호출 213,624회(약 82초 시점까지) 동안 루프 생존, 캐릭터 체력 100, 클라이언트 FPS 250~274 |

### 프리미엄 토글 10종 (최종 로더 + 원본 허브)

`final_verify.luau` 로 각 토글을 `Set(true)` → 대기 → `Set(false)` 하고, `env.notify` 호출 수와 `_G` 변경을 기록했다. 전체 `notices=0`, `setErr=nil`, `offErr=nil`, 라이선스 값 유지.

| 토글 | Value on/off | 프리미엄 안내 | 실제 동작 증거 |
|---|---|---|---|
| `BringAll_toggle` | `false → true → false` | 0 | `_G.BringAll false → true` |
| `FireAll_toggle` | `false → true → false` | 0 | `_G.FireAllPlayers false → true` |
| `lkickowner_toggle` | `false → true → false` | 0 | `_G.LoopKickOwnership false → true` |
| `NggerAll_toggle` | `false → true → false` | 0 | `_G.BlackAllPlayers false → true` |
| `RagdollAll_toggle` | `false → true → false` | 0 | `_G.AnnoyAllPlayers false → true` |
| `RemoveAllSeat_toggle` | `false → true → false` | 0 | `_G.RAB false → true` |
| `KickAllO_toggle` | `false → true → false` | 0 | `_G.KickAll false → true` |
| `KillAllOwnership_toggle` | `false → true → false` | 0 | `_G.KillAll false → true` |
| `BPlotArea` | `false → true → false` | 0 | `env.AutoBreakPlotAreaValue false → true → false`, 원본 콜백의 `PlotsAreasToBreak` 순회·정리 경로 진입 |
| `lagserverv3_toggle` | `false → true → false` | 0 | 슈퍼 프리미엄 게이트 통과 후 원본 콜백 작업 경로(`stickyPart_laggy`, `PutShuriken`, `math.random`, `task.wait`) 진입 |

검증 후 모든 토글 `Value=false`, `_G.BringAll` / `FireAllPlayers` / `LoopKickOwnership` / `BlackAllPlayers` / `AnnoyAllPlayers` / `RAB` / `KickAll` / `KillAll` 모두 `false` 로 복귀.

### 게이트가 실제로 동작한다는 대조 증거

- `d4NKziV94r` 없이 `lagserverv3_toggle` 을 켜면 `"You are a premium user, but unfortunately, you do not have Super Premium. Purchase a premium plan worth more than $30 to get it!"` 안내가 뜨고 `Value=false` 유지. `d4NKziV94r="superpremium"` 설정 시 같은 토글이 안내 없이 켜지고 원본 콜백 본문이 실행됨.
- 라이선스 값을 지우면 다음 콜백부터 `"Only for premium users! Buy premium in my discord server!"` 계열 안내가 뜸. 값이 유지되는 동안 10종 모두 안내 0건.

### 남은 제약

- **`BPlotArea` 의 실제 플롯 파괴**: 게이트 통과와 `AutoBreakPlotAreaValue` 토글, 원본 콜백의 대상 순회 진입은 확인했지만, 검증 서버 상태에서 `env.PlotsAreasToBreak` 가 비어 있어(항목 0) 실제 플롯이 부서지는 장면은 관찰하지 못했다. 대상 플롯이 큐에 들어오면 같은 콜백이 그대로 실행된다. 서버가 소유한 플롯 상태·권한에 따라 결과가 달라질 수 있다.
- **`lagserverv3_toggle`**: 슈퍼 프리미엄 게이트 통과와 콜백 작업 경로 진입은 확인했다. 서버 부하 정도·지속 시간은 게임 서버 처리량과 네트워크에 좌우되며 클라이언트에서 강제할 수 없다.
- **권한 기반 기능**: `Bring All`, `Fire All`, `Kick All`, `Kill All` 등은 원본 콜백이 `_G` 플래그를 켜는 것까지 확인했다. 실제 다른 플레이어에게 적용되는 범위는 게임 서버의 소유권·권한 규칙을 따른다.
- **업데이트 시 재크랙**: 로더는 원본을 실시간으로 내려받는다. BlizTBr이 게이트 URL·라이선스 전역 키 이름·GetKey 로직을 바꾸면 로더가 `key gate URL was never requested` 같은 오류로 실패할 수 있다. 그때는 새 원본을 다시 분석해 `isGateUrl` 또는 라이선스 키를 갱신해야 한다. 원본 자체는 수정하지 않으므로, 허브가 정상 업데이트되어 키 게이트 구조가 그대로면 로더 수정 없이 계속 동작한다.
- **원본 UI 경고**: 시작 시 `Orion Library - Failed to load Feather Icons. Error code: Can't parse JSON` 경고 1건은 원본 허브 UI 라이브러리의 아이콘 로드 실패로, 크랙/기능 동작과 무관한 경고다.
