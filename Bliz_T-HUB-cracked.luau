--[[
    Bliz_T-HUB-cracked
    Developer: 0xKun1
    Original hub: Bliz_T HUB (FTAP) — BlizTBr/scripts (author credit preserved; original file is never modified)
    Game: Fling Things and People
    PlaceId: 6961824067
    PlaceVersion: 6005 (live dump, 2026-12-24)
    Executor: Real
    Last verified: 2026-12-25 (KST)

    Protection:
      · Luraph v14.9 VM (2,481,777-byte remote payload)
      · Key gate: the hub fetches and runs https://vss.pandauth.com/virtual/file/75e8b08cce984f82
        during startup and only continues when that chunk returns truthy.

    Crack:
      · Key gate: a temporary game.__namecall wrapper answers the pandauth HttpGet with
        "return true" (chunk returning true), then restores the original metamethod.
      · Premium gate: every premium callback calls env.GetKey() and checks for a valid license.
        With getgenv().d4NKziV93r = "whitelisted" GetKey() returns "Xana" (premium).
        Super premium callbacks additionally call env.GetKeyType("superpremium"); with
        getgenv().d4NKziV94r = "superpremium" that check also passes.
      · Both license values are set as soon as the gate request is answered and are
        re-asserted once the menu is ready, then kept for the whole session so every
        premium toggle callback passes its own gate at call time.
      · Startup compatibility: the original hub repeatedly probes the game's RagdollLimbPart
        child on limbs while the game is still attaching it, then reads its CanCollide.
        A session-lived game.__index guard supplies one cached, harmless unparented
        Part stand-in for that single missing child. This keeps the hub's own
        anti-explosion loop alive without the original startup errors. The guard
        only answers that one missing key and delegates everything else to the
        original metamethod.

    The hub source itself is downloaded unmodified from the original author's raw URL.
]]

local HUB_URL = "https://raw.githubusercontent.com/BlizTBr/scripts/refs/heads/main/FTAP.lua"
local MENU_NAME = "OrionBliz"
local HUB_GUARD = "d84jdnmasjdh43d"

-- License values read by the hub's own GetKey / GetKeyType helpers.
local PREMIUM_FLAG = "d4NKziV93r"
local PREMIUM_VALUE = "whitelisted"
local SUPER_FLAG = "d4NKziV94r"
local SUPER_VALUE = "superpremium"

local G = getgenv()
local CoreGui = game:GetService("CoreGui")

local function setLicense()
	rawset(G, PREMIUM_FLAG, PREMIUM_VALUE)
	rawset(G, SUPER_FLAG, SUPER_VALUE)
end

local state = rawget(G, "__BLIZT_HUB_CRACKED")
if type(state) ~= "table" then
	state = {}
	rawset(G, "__BLIZT_HUB_CRACKED", state)
end
state.version = "1.2"
state.developer = "0xKun1"
state.hubUrl = HUB_URL

-- Already loaded in this session: just re-assert the license values.
local menu = CoreGui:FindFirstChild(MENU_NAME)
if menu then
	setLicense()
	state.loading = false
	state.loaded = true
	state.menu = menu
	state.license = {
		premiumFlag = PREMIUM_FLAG,
		premiumValue = PREMIUM_VALUE,
		superFlag = SUPER_FLAG,
		superValue = SUPER_VALUE,
	}
	print("[Bliz_T HUB] already loaded — premium and super premium enabled")
	return state
end

if state.loading then
	print("[Bliz_T HUB] load already in progress")
	return state
end
state.loading = true
state.loaded = false
state.error = nil

local prevPremium = rawget(G, PREMIUM_FLAG)
local prevSuper = rawget(G, SUPER_FLAG)

local function rollbackLicense()
	rawset(G, PREMIUM_FLAG, prevPremium)
	rawset(G, SUPER_FLAG, prevSuper)
end

local function fail(msg: string)
	rollbackLicense()
	state.loading = false
	state.loaded = false
	state.error = msg
	warn("[Bliz_T HUB] " .. msg)
	return state
end

rawset(G, HUB_GUARD, nil)

-- ---------------------------------------------------------------- key gate bypass
local gatePassed = false
local gateUrl = nil
local gateHits = 0
local gameMt = getrawmetatable(game)
local origNamecall = nil
local origIndex = nil
local hookInstalled = false
local indexGuardInstalled = false
local httpUrls = {}
local hubClock = os.clock()
local indexDummy = nil

local function isGateUrl(url: any): boolean
	if type(url) ~= "string" then
		return false
	end
	local low = string.lower(url)
	return string.find(low, "pandauth.com", 1, true) ~= nil
		or string.find(low, "pandadevelopment", 1, true) ~= nil
end

local function restoreGateHook()
	if not hookInstalled then
		return
	end
	hookInstalled = false
	setreadonly(gameMt, false)
	gameMt.__namecall = origNamecall
	setreadonly(gameMt, true)
end

local function restoreIndexGuard()
	if not indexGuardInstalled then
		return
	end
	indexGuardInstalled = false
	state.indexGuardInstalled = false
	setreadonly(gameMt, false)
	gameMt.__index = origIndex
	setreadonly(gameMt, true)
end

local function restoreHooks()
	restoreGateHook()
	restoreIndexGuard()
end

local indexGuard = newcclosure(function(self, key)
	if key == "RagdollLimbPart" then
		local ok, v = pcall(origIndex, self, key)
		if not ok then
			local now = os.clock() - hubClock
			local count = (state.indexRecoveries or 0) + 1
			state.indexRecoveries = count
			if not state.indexFirstRecoveryAt then
				state.indexFirstRecoveryAt = now
				pcall(function()
					state.indexFirstRecoveryPath = self:GetFullName()
				end)
			end
			state.indexLastRecoveryAt = now
			-- The game adds RagdollLimbPart to limbs a moment after ragdolling. During that
			-- race the hub indexes the missing child and immediately reads .CanCollide, so
			-- hand back one cached, harmless unparented stand-in instead of nil.
			if not indexDummy then
				local okNew, dummy = pcall(Instance.new, "Part")
				if okNew and dummy then
					dummy.Name = "RagdollLimbPart"
					dummy.Anchored = true
					dummy.CanCollide = false
					dummy.CanTouch = false
					dummy.CanQuery = false
					dummy.Transparency = 1
					indexDummy = dummy
				end
			end
			return indexDummy
		end
		return v
	end
	return origIndex(self, key)
end)

local gateHook = newcclosure(function(self, ...)
	local method = getnamecallmethod()
	if method == "HttpGet" or method == "HttpGetAsync" then
		local url = ...
		if type(url) == "string" and #httpUrls < 24 then
			table.insert(httpUrls, url:sub(1, 200))
		end
		if not gatePassed and isGateUrl(url) then
			gatePassed = true
			gateHits += 1
			gateUrl = url
			setLicense()
			return "return true"
		end
	end
	return origNamecall(self, ...)
end)

local hookOk, hookErr = pcall(function()
	origNamecall = gameMt.__namecall
	origIndex = gameMt.__index
	setreadonly(gameMt, false)
	gameMt.__namecall = gateHook
	gameMt.__index = indexGuard
	setreadonly(gameMt, true)
end)
if not hookOk then
	pcall(function()
		setreadonly(gameMt, false)
		gameMt.__namecall = origNamecall
		gameMt.__index = origIndex
		setreadonly(gameMt, true)
	end)
	return fail("could not install key-gate hook: " .. tostring(hookErr))
end
hookInstalled = true
indexGuardInstalled = true
state.hookInstalled = true
state.indexGuardInstalled = true
state.indexRecoveries = 0
state.indexFirstRecoveryAt = nil
state.indexFirstRecoveryPath = nil
state.indexLastRecoveryAt = nil

-- ---------------------------------------------------------------- load original hub
local fetchOk, src = pcall(function()
	return game:HttpGet(HUB_URL)
end)
if not fetchOk then
	restoreHooks()
	return fail("hub download failed: " .. tostring(src))
end
if type(src) ~= "string" or #src == 0 then
	restoreHooks()
	return fail("hub download returned no source")
end

local hub, compileErr = loadstring(src, "=FTAP")
if not hub then
	restoreHooks()
	return fail("hub compile failed: " .. tostring(compileErr))
end

-- The hub starts its key check from code scheduled inside the chunk, so keep the
-- hook alive in this thread while waiting for the gate request and the menu.
local hubFinished = false
local hubOk = nil
local hubErr = nil
task.spawn(function()
	local ok, err = pcall(hub)
	hubFinished = true
	hubOk = ok
	hubErr = err
end)

local t0 = os.clock()
menu = CoreGui:FindFirstChild(MENU_NAME)
while os.clock() - t0 < 15 do
	if gatePassed and menu then
		break
	end
	if hubFinished and not hubOk then
		break
	end
	task.wait(0.1)
	menu = CoreGui:FindFirstChild(MENU_NAME)
end
restoreGateHook()
state.hookInstalled = false

if hubFinished and not hubOk then
	restoreIndexGuard()
	return fail("hub runtime error: " .. tostring(hubErr))
end
if not gatePassed then
	restoreIndexGuard()
	local detail = #httpUrls > 0 and (" (HttpGet seen: " .. table.concat(httpUrls, ", "):sub(1, 300) .. ")") or " (no HttpGet observed)"
	return fail("key gate URL was never requested" .. detail)
end

-- The hub must not have overwritten the license values during startup.
setLicense()
state.gatePassed = true
state.gateUrl = gateUrl
state.gateHits = gateHits
state.hubLoaded = true

if not menu then
	restoreIndexGuard()
	return fail("menu did not appear after hub load")
end

-- The original hub's anti-explosion loop keeps probing RagdollLimbPart children on
-- the local limbs even before the game attaches them. Leave the one-key guard in
-- place for the session so that loop keeps working without throwing original errors.
state.indexGuardLifetime = "session"

state.loading = false
state.loaded = true
state.menu = menu
state.loadedAt = os.time()
state.license = {
	premiumFlag = PREMIUM_FLAG,
	premiumValue = PREMIUM_VALUE,
	superFlag = SUPER_FLAG,
	superValue = SUPER_VALUE,
}

print(string.format("[Bliz_T HUB] loaded — key gate bypassed, menu ready in %.2fs, premium + super premium enabled", os.clock() - t0))
return state
