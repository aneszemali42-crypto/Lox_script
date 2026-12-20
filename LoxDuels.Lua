-- Removed Logger By Weekly
do

    local okGenv, strikeEnv = pcall(function()
        return type(getgenv) == "function" and getgenv() or nil
    end)
    if not okGenv or type(strikeEnv) ~= "table" then
        strikeEnv = _G
    end
    if strikeEnv._StrikeSourceExecuted or _G._StrikeSourceExecuted or _G._StrikeGen ~= nil then
        warn("[LOX] El script ya fue ejecutado una vez. No se volvera a ejecutar.")
        return
    end
    strikeEnv._StrikeSourceExecuted = true
    _G._StrikeSourceExecuted = true
end
_G._StrikeRuntimeErrors = {}
local function strikeRunModule(name, callback)
    local ok, result = pcall(callback)
    if not ok then
        _G._StrikeRuntimeErrors[name] = tostring(result)
        warn("[LOX runtime] " .. tostring(name) .. " failed: " .. tostring(result))
    else
        _G._StrikeRuntimeErrors[name] = nil
    end
    return ok, result
end
local function tween(instance, duration, properties)
    local ok, result = pcall(function()
        return game:GetService("TweenService"):Create(instance, TweenInfo.new(duration), properties)
    end)
    if ok and result then
        result:Play()
        return result
    end
    return nil
end
local Players, RunService, UserInputService, TweenService, Lighting, HttpService, localPlayer, fn26, scale
local tbl17, strikeIsGamepadInput, strikeIsBindableInput, tbl18, tbl19, tbl20, tbl21, tbl22, tbl23, strikeSpd
local flag14, flag15, flag16, flag18, n31, v77, v78, v79
local v80, v81, v82, vezyEnableInfJump, vezyDisableInfJump, fn27, fn28, v83, v84, v85
local v86, v87, v88, v91, v92, v93
local fn31, color
do
	local fn32, flag19, strikeDeviceScale, fn33, baseNormal, baseCarry, laggerSpeed, fovValue
	do
		do
			local TextService
			do
				repeat
					task.wait()
				until game:IsLoaded()
				Players = game:GetService("Players")
				RunService = game:GetService("RunService")
				UserInputService = game:GetService("UserInputService")
				TweenService = game:GetService("TweenService")
				TextService = game:GetService("TextService")
				game:GetService("SoundService")
				Lighting = game:GetService("Lighting")
				HttpService = game:GetService("HttpService")
				localPlayer = Players.LocalPlayer
				_G._StrikeGen = (_G._StrikeGen or 0) + 1
				do
					local strikeGen = _G._StrikeGen
					fn26 = function()
						return _G._StrikeGen ~= strikeGen
					end
				end
			end
			for _, v94 in ipairs({
				"_StrikeCompatibilityRuntime",
				"_StrikeSpeedESPRuntime",
				"_StrikeVisualESPRuntime",
				"_StrikeAutoSpeedRuntime",
				"_StrikeAntiRagdollRuntime",
				"_StrikeAutoStealRuntime",
				"_StrikeAnimPackRuntime",
				"_StrikeBatAimbotRuntime",
				"_StrikeTPBatRuntime",
				"_StrikeDropRuntime",
				"_StrikeTPDownRuntime",
				"_StrikeGuardsRuntime",
				"_StrikeAutoPathRuntime",
				"_StrikeVisualRuntime",
				"_StrikeAutoSaveRuntime",
				"_StrikeAvatarESPRuntime",
				"_StrikeRagdollCDRuntime",
				"_StrikeCosmeticsRuntime",
				"_StrikeWeaponSkinsRuntime",
				"_StrikeSkinGalleryRuntime",
				"_StrikeAntiTpEspRuntime",
				"_StrikeLockEnemyRuntime",
				"_StrikeCountersRuntime",
			}) do
				local v95 = _G[v94]
				if type(v95) == "table" and type(v95.Destroy) == "function" then
					pcall(v95.Destroy)
				end
			end
			if _G._StrikeResetPanels then
				pcall(_G._StrikeResetPanels)
			end
			do
				local tbl24 = {}
				pcall(function()
					if type(gethui) == "function" then
						tbl24[#tbl24 + 1] = gethui()
					end
				end)
				pcall(function()
					tbl24[#tbl24 + 1] = game:GetService("CoreGui")
				end)
				pcall(function()
					tbl24[#tbl24 + 1] = localPlayer:FindFirstChild("PlayerGui")
				end)
				local tbl25 = {
					StrikeHubGUI = true,
					StrikeCustomIntro = true,
					StrikeAvatarESP = true,
					StrikePanel_duelLagger = true,
					StrikePanel_pingLagger = true,
					StrikePanel_speedBypass = true,
					StrikePanel_antiAnti = true,
					StrikeMobileButtons = true,
					StrikeWordmarkBanner = true,
					StrikeAvatarCatalog = true,
					StrikeSpatialMusicUI = true,
				}
				for _, v94 in ipairs(tbl24) do
					if v94 then
						for _, child in ipairs(v94:GetChildren()) do
							if tbl25[child.Name] or child.Name:sub(1, 11) == "StrikePanel" then
								pcall(function()
									child:Destroy()
								end)
							end
						end
					end
				end
			end
			pcall(function()
				local introBlur = Lighting:FindFirstChild("StrikeCustomIntroBlur")
				if introBlur then
					introBlur:Destroy()
				end
			end)
			if _G._StrikeIntroCleanup then
				pcall(_G._StrikeIntroCleanup)
			end
			if _G._StrikeStopIntroSong then
				pcall(_G._StrikeStopIntroSong)
			end
			_G._StrikeIntroCleanup = nil
			_G._StrikeIntroSound = nil
			_G._StrikeIntroSongToken = (_G._StrikeIntroSongToken or 0) + 1
			pcall(function()
				_G._StrikeMusicCtrl = nil
				local ss = game:GetService("SoundService")
				for _, ch in ipairs(ss:GetChildren()) do
					if ch:IsA("Sound") and (
						ch.Name == "StrikeCompactMusicSound"
						or ch.Name == "StrikeIntroMusic"
						or ch.Name == "StrikeIntroPreview"
						or ch:GetAttribute("StrikeIntroAudio") == true
					) then
						ch:Stop()
						ch:Destroy()
					end
				end
			end)
			_G._StrikeNormalizeIntroSong = function(val)
				if type(val) ~= "string" then
					if type(val) == "number" then
						val = "Song " .. tostring(math.floor(val))
					else
						return nil
					end
				end
				local trimmed = val:match("^%s*(.-)%s*$") or ""
				local lower = trimmed:lower()
				if lower == "" then
					return nil
				end
				if lower == "off" or lower == "none" then
					return "None"
				end
				local introNum = lower:match("^intro%s*(%d+)$")
				if introNum and tonumber(introNum) == 1 then
					return "Song 1"
				end
				if lower == "viper" then
					return "Song 1"
				end
				local num = lower:match("^song%s*(%d+)$") or lower:match("^(%d+)$")
				if num then
					local idx = tonumber(num)
					if idx and idx >= 1 and idx <= 12 then
						return "Song " .. tostring(idx)
					end
				end
				return nil
			end
			_G._StrikeIntroSong = _G._StrikeNormalizeIntroSong(_G._StrikeIntroSong) or "Song 1"
			pcall(function()
				if isfile and readfile and isfile("StrikeHub_Auto.json") then
					local data = HttpService:JSONDecode(readfile("StrikeHub_Auto.json"))
					if type(data) == "table" and type(data.globals) == "table" then
						if data.globals._StrikeIntroSong ~= nil then
							local norm = _G._StrikeNormalizeIntroSong(data.globals._StrikeIntroSong)
							if norm then
								_G._StrikeIntroSong = norm
							end
						end
						if type(data.globals._StrikeSkipIntro) == "boolean" then
							_G._StrikeSkipIntro = data.globals._StrikeSkipIntro
						end
					end
				end
			end)
			fn32 = function(arg, arg2, arg3)
				local ok, result = pcall(function()
					return TextService:GetTextSize(arg, arg2, arg3, Vector2.new(10000, 100)).X
				end)
				if ok and result and result > 0 then
					return math.ceil(result)
				end
				return math.ceil(#arg * arg2 * 0.5) + 2
			end
		end
		do
			local n32, n33
			do
				local currentCamera = workspace.CurrentCamera
				currentCamera = currentCamera and currentCamera.ViewportSize or Vector2.new(1280, 720)
				n32 = math.min(currentCamera.X, currentCamera.Y)
				n33 = math.max(currentCamera.X, currentCamera.Y)
			end
			flag19 = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
			do
				local flag20 = flag19 and (n32 >= 700 or n33 >= 1100)
				strikeDeviceScale = 1
				if flag19 then
					strikeDeviceScale = flag20 and 0.7 or 0.8
				end
				_G._StrikeDeviceScale = strikeDeviceScale
				fn33 = function(arg, arg2)
					if flag19 and not flag20 then
						return arg2
					end
					return arg
				end
			end
		end
		do
			baseNormal = 60
			baseCarry = 29
			laggerSpeed = 50
			fovValue = 100
			scale = 0.85
			_G._BASE_NORMAL = baseNormal
			_G._BASE_CARRY = baseCarry
			tbl17 = {
				AutoBat = Enum.KeyCode.Unknown,
				BatBypass = Enum.KeyCode.Unknown,
				SpeedToggle = Enum.KeyCode.Unknown,
				LaggerToggle = Enum.KeyCode.Unknown,
				InfiniteJump = Enum.KeyCode.Unknown,
				UIToggle = Enum.KeyCode.Unknown,
				DropBrainrot = Enum.KeyCode.Unknown,
				TPDown = Enum.KeyCode.Unknown,
				TPBat = Enum.KeyCode.Unknown,
				AntiDie = Enum.KeyCode.Unknown,
				InstaReset = Enum.KeyCode.Unknown,
				LaggerSpeed = Enum.KeyCode.Unknown,
				DesyncSpeed = Enum.KeyCode.Unknown,
				NormalSpeed = Enum.KeyCode.Unknown,
				AutoLeft = Enum.KeyCode.Unknown,
				AutoRight = Enum.KeyCode.Unknown,
			}
			do
				local function fn34(arg)
					return ({
						AutoBat = "Aimbot",
						BatBypass = "Bat Bypass",
						SpeedToggle = "Carry Mode",
						LaggerToggle = "Lagger Mode",
						InfiniteJump = "Infinite Jump",
						UIToggle = "UI Toggle",
						DropBrainrot = "Drop Brainrot",
						TPDown = "TP Down",
						LaggerSpeed = "Lagger Speed",
						DesyncSpeed = "Custom Speed",
						NormalSpeed = "Normal Speed",
						TPBat = "TP Bat",
						AntiDie = "Anti Die",
						InstaReset = "Insta Reset",
						AutoLeft = "Auto Left",
						AutoRight = "Auto Right",
					})[arg] or arg
				end
				_G._AdaptKeybindConflict = function(arg, arg2)
					if not arg or arg == Enum.KeyCode.Unknown then
						return nil
					end
					for k, v94 in pairs(tbl17) do
						if k ~= arg2 and v94 == arg then
							return fn34(k)
						end
					end
					local adaptAPKeybinds = _G._AdaptAPKeybinds
					if type(adaptAPKeybinds) == "table" then
						for k, adaptAPKeybind in pairs(adaptAPKeybinds) do
							if k ~= arg2 and adaptAPKeybind == arg then
								return fn34(k)
							end
						end
					end
					if arg2 ~= "InstaReset" and _G._StrikeInstaResetKey == arg.Name then
						return fn34("InstaReset")
					end
					return nil
				end
			end
		end
		do
			local tbl24 = {
				[Enum.UserInputType.Gamepad1] = true,
				[Enum.UserInputType.Gamepad2] = true,
				[Enum.UserInputType.Gamepad3] = true,
				[Enum.UserInputType.Gamepad4] = true,
				[Enum.UserInputType.Gamepad5] = true,
				[Enum.UserInputType.Gamepad6] = true,
				[Enum.UserInputType.Gamepad7] = true,
				[Enum.UserInputType.Gamepad8] = true,
			}
			strikeIsGamepadInput = function(arg)
				return arg ~= nil and tbl24[arg.UserInputType] == true
			end
		end
		strikeIsBindableInput = function(arg)
			if arg == nil then
				return false
			end
			return arg.UserInputType == Enum.UserInputType.Keyboard or strikeIsGamepadInput(arg)
		end
		_G._StrikeIsGamepadInput = strikeIsGamepadInput
		_G._StrikeIsBindableInput = strikeIsBindableInput
		do
			local strikeGamepadLabels = {
				ButtonA = "A (X)",
				ButtonB = "B (O)",
				ButtonX = "X (SQ)",
				ButtonY = "Y (TRI)",
				ButtonL1 = "LB (L1)",
				ButtonR1 = "RB (R1)",
				ButtonL2 = "LT (L2)",
				ButtonR2 = "RT (R2)",
				ButtonL3 = "LS (L3)",
				ButtonR3 = "RS (R3)",
				ButtonStart = "Start",
				ButtonSelect = "Select",
				DPadLeft = "D-Left",
				DPadRight = "D-Right",
				DPadUp = "D-Up",
				DPadDown = "D-Down",
				ButtonCross = "X (A)",
				ButtonCircle = "O (B)",
				ButtonSquare = "SQ (X)",
				ButtonTriangle = "TRI (Y)",
				Thumbstick1 = "LS",
				Thumbstick2 = "RS",
			}
			_G._StrikeKeyName = function(arg)
				if typeof(arg) ~= "EnumItem" or arg == Enum.KeyCode.Unknown then
					return "None"
				end
				return strikeGamepadLabels[arg.Name] or arg.Name
			end
			_G._StrikeGamepadLabels = strikeGamepadLabels
		end
	end
	local flag20, flag21, fastestSteal, flag22, flag23, tpAutoEnabled, str9, fn34, v94
	local frame, v95, v96, v97
	do
		tbl18 = { AutoStealEnabled = false, StealRadius = 61, StealDuration = 1.3, TriggerRadius = 14, StealDelay = 0.25 }
		tbl19 = { STEAL_RADIUS = 61, STEAL_DURATION = 1.3, TRIGGER_RADIUS = 14 }
		tbl20 = {
			AntiRagdoll = false,
			AutoSteal = false,
			InfiniteJump = false,
			ShinyGraphics = false,
			Optimizer = false,
			Unwalk = false,
			RemoveAccessories = false,
		}
		tbl21 = {}
		tbl22 = { enabled = false, followMode = false }
		tbl23 = {}
		_G._StrikeKeyCaptureUntil = 0
		_G._StrikeBeginKeyCapture = function()
			_G._StrikeKeyCapture = true
			local v98 = 1
			_G._StrikeKeyCaptureUntil = tick() + v98
		end
		_G._StrikeEndKeyCapture = function()
			_G._StrikeKeyCapture = false
			_G._StrikeKeyCaptureUntil = tick() + 0.25
		end
		_G._StrikeKeyCaptureActive = function()
			local flag25 = _G._StrikeKeyCapture == true
			local flag26
			if flag25 then
				flag26 = flag25
			else
				flag26 = (tonumber(_G._StrikeKeyCaptureUntil) or 0) > tick()
			end
			return flag26
		end
		strikeSpd = { family = "normal", carry = false }
		_G._StrikeSpd = strikeSpd
		strikeSpd.Refresh = function() end
		strikeSpd.Method = function()
			return _G._StrikeSpeedMethod == "V2" and "V2" or "V1"
		end
		local strikeSpeedMethodKeys = {
			"NormalSpeed_Normal",
			"NormalSpeed_Carry",
			"LaggerSpeed_Normal",
			"LaggerSpeed_Carry",
			"DesyncSpeed_Normal",
			"DesyncSpeed_Carry",
		}
		local strikeSpeedDefaults = {
			NormalSpeed_Normal = 60,
			NormalSpeed_Carry = 29,
			LaggerSpeed_Normal = 50,
			LaggerSpeed_Carry = 25,
			DesyncSpeed_Normal = 65,
			DesyncSpeed_Carry = 33,
		}
		local function strikeEnsureSpeedByMethod()
			_G._StrikeSpeedByMethod = _G._StrikeSpeedByMethod or {}
			for _, m in ipairs({ "V1", "V2" }) do
				if type(_G._StrikeSpeedByMethod[m]) ~= "table" then
					_G._StrikeSpeedByMethod[m] = {}
				end
				for _, k in ipairs(strikeSpeedMethodKeys) do
					local savedVal = tonumber(_G[k .. "_" .. m])
					if savedVal ~= nil then
						_G._StrikeSpeedByMethod[m][k] = savedVal
					elseif tonumber(_G._StrikeSpeedByMethod[m][k]) == nil then
						_G._StrikeSpeedByMethod[m][k] = strikeSpeedDefaults[k]
					end
					_G[k .. "_" .. m] = _G._StrikeSpeedByMethod[m][k]
				end
			end
			return _G._StrikeSpeedByMethod
		end
		strikeSpd.SyncFromMethod = function(method)
			local m = (method == "V2") and "V2" or "V1"
			local store = strikeEnsureSpeedByMethod()
			local profile = store[m]
			for _, k in ipairs(strikeSpeedMethodKeys) do
				_G[k] = tonumber(profile[k]) or strikeSpeedDefaults[k]
			end
			if type(_G._StrikeRefreshSpeedInputs) == "function" then
				pcall(_G._StrikeRefreshSpeedInputs)
			end
		end
		strikeSpd.SetMethodValue = function(key, val)
			local m = strikeSpd.Method()
			local store = strikeEnsureSpeedByMethod()
			store[m][key] = val
			_G[key .. "_" .. m] = val
			_G[key] = val
		end
		strikeSpd.LoadSavedMethodTables = function()
			strikeEnsureSpeedByMethod()
			strikeSpd.SyncFromMethod(strikeSpd.Method())
		end
		strikeSpd.ResetMethodTables = function()
			_G._StrikeSpeedByMethod = { V1 = {}, V2 = {} }
			for _, m in ipairs({ "V1", "V2" }) do
				for _, k in ipairs(strikeSpeedMethodKeys) do
					_G._StrikeSpeedByMethod[m][k] = strikeSpeedDefaults[k]
					_G[k .. "_" .. m] = strikeSpeedDefaults[k]
				end
			end
			strikeSpd.SyncFromMethod(strikeSpd.Method())
		end
		strikeSpd.Values = function()
			if strikeSpd.family == "lagger" then
				return tonumber(_G.LaggerSpeed_Normal) or 50, tonumber(_G.LaggerSpeed_Carry) or 25
			end
			if strikeSpd.family == "custom" then
				return tonumber(_G.DesyncSpeed_Normal) or 65, tonumber(_G.DesyncSpeed_Carry) or 33
			end
			return tonumber(_G.NormalSpeed_Normal) or 60, tonumber(_G.NormalSpeed_Carry) or 29
		end
		strikeSpd.SetProfile = function(arg, arg2)
			if arg == "desync" then
				arg = "custom"
			end
			strikeSpd.family = (arg == "lagger" or arg == "custom") and arg or "normal"
			strikeSpd.carry = arg2 and true or false
			local character = localPlayer and localPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			character = character and character:FindFirstChild("HumanoidRootPart")
			if humanoid then
				humanoid.PlatformStand = false
				humanoid.AutoRotate = true
			end
			if character then
				character.AssemblyAngularVelocity = Vector3.zero
			end
			strikeSpd.Refresh()
			if _G.KRIXSaveNow then
				pcall(_G.KRIXSaveNow)
			end
		end
		strikeSpd.Carry = function()
			_G._StrikeCarryUserOverride = true
			if strikeSpd.Method() == "V2" then
				return strikeSpd.SetProfile(strikeSpd.family, not strikeSpd.carry)
			end
			if strikeSpd.family ~= "normal" then
				return strikeSpd.SetProfile("normal", true)
			end
			return strikeSpd.SetProfile("normal", not strikeSpd.carry)
		end
		strikeSpd.Family = function(arg)
			_G._StrikeCarryUserOverride = true
			if strikeSpd.Method() == "V2" then
				if strikeSpd.family == arg then
					return strikeSpd.SetProfile("normal", false)
				end
				return strikeSpd.SetProfile(arg, false)
			end
			if strikeSpd.family ~= arg then
				return strikeSpd.SetProfile(arg, strikeSpd.carry)
			end
			return strikeSpd.SetProfile(arg, not strikeSpd.carry)
		end
		strikeSpd.Lagger = function() return strikeSpd.Family("lagger") end
		strikeSpd.Custom = function() return strikeSpd.Family("custom") end
		strikeSpd.Normal = function()
			_G._StrikeCarryUserOverride = true
			if strikeSpd.Method() == "V2" then
				return strikeSpd.SetProfile(strikeSpd.family, not strikeSpd.carry)
			end
			if strikeSpd.family ~= "normal" then
				return strikeSpd.SetProfile("normal", strikeSpd.carry)
			end
			return strikeSpd.SetProfile("normal", not strikeSpd.carry)
		end
		strikeSpd.Button = function(arg, arg2)
			_G._StrikeCarryUserOverride = true
			if arg == "desync" then arg = "custom" end
			arg2 = arg2 and true or false
			local flag25 = strikeSpd.family == arg and strikeSpd.carry == arg2
			if flag25 then flag25 = not (arg == "normal" and not arg2) end
			if flag25 then return strikeSpd.SetProfile("normal", false) end
			return strikeSpd.SetProfile(arg, arg2)
		end
		_G._StrikeSetSpeedProfile = strikeSpd.SetProfile
		_G._StrikeToggleCarry = strikeSpd.Carry
		_G._StrikeToggleLagger = strikeSpd.Lagger
		_G._StrikeToggleCustom = strikeSpd.Custom
		_G._StrikeToggleDesync = strikeSpd.Custom
		_G._StrikeToggleNormal = strikeSpd.Normal
		_G._StrikeSpeedButton = strikeSpd.Button
		flag14, flag15, flag20, flag16, flag21, flag18, fastestSteal, flag22, flag23 = false, true, false, false, false, false, false, false, false
		_G._StrikeGetSpeed = function()
			local strikeGetAimbotSpeed = _G._StrikeGetAimbotSpeed and _G._StrikeGetAimbotSpeed()
			if strikeGetAimbotSpeed then return strikeGetAimbotSpeed end
			local v98, v99 = strikeSpd.Values()
			return strikeSpd.carry and v99 or v98
		end
		_G._StrikeAutoPathActive = function() return false end
		tpAutoEnabled, str9, n31, fn34, v77, v94, frame, v95, v96, v78 = false, "Manuel", 0.1, nil, nil, nil, nil, nil, nil, nil
		do
			local function vezyStartBatAimbot() end
			v79, v80, v81, v82, vezyEnableInfJump, vezyDisableInfJump, fn27, fn28, v83, v84, v85, v86, v87, v88, v91, v97, v92, v93 =
				vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot,
				vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot,
				vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot
			_G.VezyStartBatAimbot, _G.VezyStopBatAimbot, _G.VezyStartBatAimbotDispatch, _G.VezyEnableInfJump, _G.VezyDisableInfJump,
			_G.VezyEnableFOV, _G.VezyDisableFOV, _G.VezyEnableCustomFont, _G.VezyDisableCustomFont, _G.VezyApplyCustomSky,
			_G._StrikeEnableStretchRez, _G._StrikeDisableStretchRez, _G._StrikeApplyDesync, _G._StrikeRunTPDown,
			_G.StrikeEmergencyUnlock, _G.VezySetupRagdollTimer =
				vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot,
				vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot,
				vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot
			_G._VezyBatAimbotSpeed, _G._VezyBatAimbotSpeedLagger, _G._VezyBatAimbotMode = 60, 40, "V1"
			if _G._StrikeAntiDie == nil then _G._StrikeAntiDie = true end
			_G._VezyBatAimbotOn = false
			if _G._VezyAutoSwingEnabled == nil then _G._VezyAutoSwingEnabled = true end
			_G._StrikeBatBypassOn = false
			_G._StrikeBatBypassMode = _G._StrikeBatBypassMode or "V1"
			_G._StrikeBatBypassSpeed = tonumber(_G._StrikeBatBypassSpeed) or 60
			_G._StrikeBatBypassHitDist = tonumber(_G._StrikeBatBypassHitDist) or 13
			_G._VezyCustomFOV, _G._StrikeStretchAmount, _G._VezyStretchFOV, _G._VezyCustomSkyMode = 70, 0, 120, "None"
			_G._VezyJumpMode, _G._VezyRotateLockRange, _G._StrikeDropType = "Hold", 50, "Jump Drop"
			_G._StrikeRagdollMode, _G._StrikeAutoStealMode = "V2", "V1"
			_G._StrikeChupaStealRadius = tonumber(_G._StrikeChupaStealRadius) or 61
			_G._StrikeChupaTriggerRadius = tonumber(_G._StrikeChupaTriggerRadius) or 14
			_G._StrikeSpeedMethod = _G._StrikeSpeedMethod == "V2" and "V2" or "V1"
			_G._StrikeMirrorTPDown, _G._StrikeAutoTPDownEnabled, _G._StrikeAutoTPDownHeightTrigger = true, false, 20
			_G._StrikeSwordSkin = "Off"
			_G._StrikeMobileBtnScale = math.clamp(tonumber(_G._StrikeMobileBtnScale) or 1, 0.7, 2)
			_G._StrikeInstaResetKey = nil
			_G.NormalSpeed_Normal, _G.NormalSpeed_Carry = 60, 29
			_G.LaggerSpeed_Normal, _G.LaggerSpeed_Carry = 50, 25
			_G.DesyncSpeed_Normal, _G.DesyncSpeed_Carry = 65, 33
			strikeSpd.ResetMethodTables()
			_G.NormalSpeedActive, _G.LaggerSpeedActive, _G.DesyncSpeedActive = false, false, false
			fn31 = function() end
			_G.KRIXSaveNow, _G.KRIXSaveNowInstant, _G.VezyResetAllToDefaults, _G.VezySaveUserConfigs, _G.VezyLoadUserConfigs =
				vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot, vezyStartBatAimbot
		end
	end
	color = Color3.fromRGB(0, 140, 255)
	do
		local function fn35()
			local color2, color3, color4, color5, color6, color7, screenGui, frame2, frame3
			do
				local color8 = Color3.fromRGB(10, 14, 22)
				color2 = Color3.fromRGB(14, 22, 36)
				color3 = Color3.fromRGB(13, 19, 30)
				color4 = Color3.fromRGB(20, 32, 50)
				color = Color3.fromRGB(0, 140, 255)
				color5 = Color3.fromRGB(36, 68, 106)
				color6 = Color3.fromRGB(235, 245, 255)
				color7 = Color3.fromRGB(140, 185, 225)
				local function strikeMountOnTop(arg, displayOrder)
					arg.ResetOnSpawn = false
					arg.DisplayOrder = displayOrder or 1000000
					arg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
					pcall(function() arg.OnTopOfCoreBlur = true end)
					pcall(function() if type(gethui) == "function" then arg.Parent = gethui() end end)
					if not arg.Parent then pcall(function() arg.Parent = game:GetService("CoreGui") end) end
					if not arg.Parent then arg.Parent = localPlayer:WaitForChild("PlayerGui") end
					return arg
				end
				_G._StrikeMountOnTop = strikeMountOnTop
				screenGui = Instance.new("ScreenGui")
				screenGui.Name = "StrikeHubGUI"
				strikeMountOnTop(screenGui, 1000000)
				frame2 = Instance.new("Frame", screenGui)
				frame2.Name = "Outer"
				frame2.Size = UDim2.new(0, 320, 0, 470)
				frame2.Position = UDim2.new(0, 20, 0, 110)
				frame2.BackgroundTransparency = 1
				frame2.BorderSizePixel = 0
				frame2.Active = true
				frame2.ClipsDescendants = false
				frame2.Visible = false
				_G.StrikeOuterRef = frame2
				frame3 = Instance.new("Frame", frame2)
				frame3.Name = "Inner"
				frame3.Size = UDim2.new(1, 0, 1, 0)
				frame3.AnchorPoint = Vector2.new(0.5, 0.5)
				frame3.Position = UDim2.new(0.5, 0, 0.5, 0)
				frame3.BackgroundColor3 = color8
			end
			frame3.BackgroundTransparency = 1
			frame3.BorderSizePixel = 0
			frame3.ClipsDescendants = true
			frame3.ZIndex = 1
			Instance.new("UICorner", frame3).CornerRadius = UDim.new(0, 22)
			local innerBorder = Instance.new("UIStroke", frame3)
			innerBorder.Color = Color3.fromRGB(0, 140, 255)
			innerBorder.Thickness = 1
			innerBorder.Transparency = 0.25
			local flag25, textButton, strikeSetHubVisible
			do
				local uiScale = Instance.new("UIScale", frame3)
				uiScale.Name = "PanelPop"
				uiScale.Scale = 1
				local n32 = 0
				flag25 = false
				textButton = nil
				strikeSetHubVisible = function(arg)
					n32 += 1
					local v98 = n32
					arg = arg and true or false
					flag25 = arg
					if textButton and textButton.Parent then
						textButton.TextColor3 = _G._StrikeAccent or color
						textButton.Visible = not arg
					end
					if arg then
						frame2.Visible = true
						uiScale.Scale = 0.92
						TweenService:Create(uiScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
					else
						TweenService:Create(uiScale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.92 }):Play()
						task.delay(0.13, function()
							if v98 == n32 then frame2.Visible = false end
						end)
					end
				end
			end
			_G._StrikeSetHubVisible = strikeSetHubVisible
			_G._StrikeHubShown = function() return flag25 end
			_G._VezyBgOpacity = _G._VezyBgOpacity or 1
			_G._VezyBtnOpacity = _G._VezyBtnOpacity or 0.5
			_G._VezyBgImageId = _G._VezyBgImageId or ""
			do
				local frame4 = Instance.new("Frame", frame3)
				frame4.Name = "BgGradient"
				frame4.Size = UDim2.new(1, 0, 1, 0)
				frame4.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
				frame4.BorderSizePixel = 0
				frame4.ZIndex = 0
				Instance.new("UICorner", frame4).CornerRadius = UDim.new(0, 22)
				local uiGradient = Instance.new("UIGradient", frame4)
				uiGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 18, 34)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 14, 22)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 28, 52)),
				})
				uiGradient.Rotation = 135
			end
			local imageLabel = Instance.new("ImageLabel", frame3)
			imageLabel.Name = "BackgroundImage"
			imageLabel.Size = UDim2.new(1, 0, 1, 0)
			imageLabel.Position = UDim2.new(0, 0, 0, 0)
			imageLabel.BackgroundColor3 = Color3.fromRGB(10, 18, 34)
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = ""
			imageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
			imageLabel.ScaleType = Enum.ScaleType.Stretch
			imageLabel.ImageTransparency = 1 - _G._VezyBgOpacity
			imageLabel.Visible = false
			imageLabel.ZIndex = 2
			Instance.new("UICorner", imageLabel).CornerRadius = UDim.new(0, 24)
			_G._VezyBgImageRef = imageLabel
			_G._StrikeBgTextureCache = _G._StrikeBgTextureCache or {}
			_G._StrikeBgTexturePending = _G._StrikeBgTexturePending or {}
			_G._StrikeApplyBgFocusRect = function(imgObj, bgId, isSquareThumb)
				if typeof(imgObj) ~= "Instance" or not (imgObj:IsA("ImageLabel") or imgObj:IsA("ImageButton")) then return end
				local cleanId = tostring(bgId or ""):match("(%d+)") or ""
				local isPortraitMain = (not isSquareThumb) and (imgObj == _G._VezyBgImageRef)
				imgObj.ImageRectOffset = Vector2.new(0, 0)
				imgObj.ImageRectSize = Vector2.new(0, 0)
				if cleanId == "85695271150518" then
					imgObj.ScaleType = Enum.ScaleType.Crop
				elseif isPortraitMain then
					imgObj.ScaleType = Enum.ScaleType.Stretch
				end
				if cleanId == "" then
					pcall(function() imgObj:SetAttribute("StrikeBgAssetId", "") end)
					return
				end
				pcall(function() imgObj:SetAttribute("StrikeBgAssetId", cleanId) end)
				local cachedTex = _G._StrikeBgTextureCache[cleanId]
				if type(cachedTex) == "string" and cachedTex ~= "" then
					if imgObj.Image ~= cachedTex then imgObj.Image = cachedTex end
					return
				elseif cachedTex == false then
					return
				end
				local pending = _G._StrikeBgTexturePending[cleanId]
				if pending then pending[#pending + 1] = imgObj; return end
				_G._StrikeBgTexturePending[cleanId] = { imgObj }
				task.spawn(function()
					local resolvedTex = nil
					local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. cleanId) end)
					if ok and type(objs) == "table" then
						for _, obj in ipairs(objs) do
							if (obj:IsA("Decal") or obj:IsA("Texture")) and obj.Texture ~= "" then resolvedTex = obj.Texture
							elseif (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and obj.Image ~= "" then resolvedTex = obj.Image end
							pcall(function() obj:Destroy() end)
							if resolvedTex then break end
						end
					end
					if not resolvedTex then
						local ok2, model = pcall(function() return game:GetService("InsertService"):LoadAsset(tonumber(cleanId)) end)
						if ok2 and model then
							for _, desc in ipairs(model:GetDescendants()) do
								if (desc:IsA("Decal") or desc:IsA("Texture")) and desc.Texture ~= "" then resolvedTex = desc.Texture; break end
							end
							pcall(function() model:Destroy() end)
						end
					end
					local waiters = _G._StrikeBgTexturePending[cleanId]
					_G._StrikeBgTexturePending[cleanId] = nil
					if resolvedTex and resolvedTex ~= "" then
						_G._StrikeBgTextureCache[cleanId] = resolvedTex
						if type(waiters) == "table" then
							for _, targetImg in ipairs(waiters) do
								if typeof(targetImg) == "Instance" and targetImg.Parent then
									local okAttr, currentAttr = pcall(function() return targetImg:GetAttribute("StrikeBgAssetId") end)
									if (not okAttr) or currentAttr == cleanId then targetImg.Image = resolvedTex end
								end
							end
						end
					else
						_G._StrikeBgTextureCache[cleanId] = false
					end
				end)
			end
			_G.VezySetBgOpacity = function(arg)
				local vezyBgOpacity = math.clamp(arg, 0, 1)
				_G._VezyBgOpacity = vezyBgOpacity
				if _G._VezyBgImageRef then _G._VezyBgImageRef.ImageTransparency = 1 - vezyBgOpacity end
				if type(_G._StrikeRefreshPanelBackgrounds) == "function" then pcall(_G._StrikeRefreshPanelBackgrounds) end
			end
			_G.VezySetBgImage = function(arg)
				if not _G._VezyBgImageRef then warn("[LOX] No _VezyBgImageRef"); return end
				if arg == nil or arg == "" then
					_G._VezyBgImageRef.Visible = false
					_G._VezyBgImageRef.Image = ""
					_G._VezyBgImageId = ""
					if type(_G._StrikeApplyBgFocusRect) == "function" then pcall(_G._StrikeApplyBgFocusRect, _G._VezyBgImageRef, "", false) end
					if type(_G._StrikeRefreshPanelBackgrounds) == "function" then pcall(_G._StrikeRefreshPanelBackgrounds) end
					if type(_G._StrikeSyncAccentToBg) == "function" then pcall(_G._StrikeSyncAccentToBg) end
					print("[LOX] BG image cleared")
					return
				end
				local vezyBgImageId = tostring(arg):gsub("rbxassetid://", ""):gsub("rbxasset://", ""):gsub("%s+", "")
				if vezyBgImageId == "" or not tonumber(vezyBgImageId) then _G._VezyBgImageRef.Visible = false; return end
				_G._VezyBgImageId = vezyBgImageId
				_G._VezyBgImageRef.Image = "rbxthumb://type=Asset&id=" .. vezyBgImageId .. "&w=420&h=420"
				if type(_G._StrikeApplyBgFocusRect) == "function" then pcall(_G._StrikeApplyBgFocusRect, _G._VezyBgImageRef, vezyBgImageId, false) end
				_G._VezyBgImageRef.Visible = true
				_G._VezyBgImageRef.ImageTransparency = 1 - math.clamp(tonumber(_G._VezyBgOpacity) or 1, 0, 1)
				if type(_G._StrikeRefreshPanelBackgrounds) == "function" then pcall(_G._StrikeRefreshPanelBackgrounds) end
				if type(_G._StrikeSyncAccentToBg) == "function" then pcall(_G._StrikeSyncAccentToBg) end
				print("[LOX] BG image set: " .. vezyBgImageId)
			end
			do
				local tbl24 = {}
				local tbl25 = {
					BackgroundImage = true, BgBacking = true, BgTint = true, BgGradient = true,
					SliderKnob = true, SkySwatch = true, SkyOffBtn = true, StrikeResetActionBtn = true,
					StrikeSpeedSpine = true, StrikeSpeedChip = true, StrikeSpeedChipBar = true,
				}
				local tbl26 = {}
				_G._VezyBtnColor = _G._VezyBtnColor or Color3.fromRGB(16, 26, 44)
				_G.VezySetBtnOpacity = function(arg)
					local vezyBtnOpacity = math.clamp(arg or 1, 0, 1)
					_G._VezyBtnOpacity = vezyBtnOpacity
					if not frame3 then return end
					for _, descendant in ipairs(frame3:GetDescendants()) do
						local flag26 = not tbl25[descendant.Name]
						if flag26 then flag26 = descendant:IsA("Frame") or descendant:IsA("TextButton") or descendant:IsA("ImageButton") end
						if flag26 then
							if tbl24[descendant] == nil then tbl24[descendant] = descendant.BackgroundTransparency end
							local v98 = tbl24[descendant]
							if v98 < 0.95 then descendant.BackgroundTransparency = v98 + (1 - v98) * (1 - vezyBtnOpacity) end
						end
					end
				end
				_G.VezySetBtnColor = function(vezyBtnColor)
					_G._VezyBtnColor = vezyBtnColor
					if not frame3 then return end
					for _, descendant in ipairs(frame3:GetDescendants()) do
						if not tbl25[descendant.Name] and descendant:IsA("Frame") and not descendant:IsA("ScrollingFrame") and descendant.Parent ~= frame3 then
							if tbl26[descendant] == nil then tbl26[descendant] = descendant.BackgroundColor3 end
							local v98 = tbl26[descendant]
							if (v98.R + v98.G + v98.B) / 3 < 0.25 then descendant.BackgroundColor3 = vezyBtnColor end
						end
					end
				end
			end
			do
				local flag26, position, position2 = false, nil, nil
				frame2.InputBegan:Connect(function(input)
					if _G._StrikeUILocked then flag26 = false; return end
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						flag26 = true; position = input.Position; position2 = frame2.Position
						input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then flag26 = false end end)
					end
				end)
				UserInputService.InputChanged:Connect(function(input)
					if _G._StrikeUILocked then flag26 = false; return end
					if flag26 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						local n32 = input.Position - position
						frame2.Position = UDim2.new(position2.X.Scale, position2.X.Offset + n32.X, position2.Y.Scale, position2.Y.Offset + n32.Y)
					end
				end)
			end
			local v98 = fn33(62, 54)
			local tbl24, instance
			do
				local frame4 = Instance.new("Frame", frame3)
				frame4.Size = UDim2.new(1, 0, 0, v98)
				frame4.Position = UDim2.new(0, 0, 0, 0)
				frame4.BackgroundTransparency = 1
				frame4.BorderSizePixel = 0
				frame4.ZIndex = 5
				local instance2 = Instance.new("Frame", frame3)
				instance2.Name = "HeaderSeparator"
				instance2.Visible = false
				instance2.Size = UDim2.new(1, -28, 0, 1)
				instance2.Position = UDim2.new(0, 14, 0, v98)
				instance2.BackgroundTransparency = 1
				local headerTitle = Instance.new("TextLabel", frame4)
				headerTitle.Name = "StrikeTitle"
				headerTitle.AnchorPoint = Vector2.new(0.5, 0.5)
				headerTitle.Size = UDim2.new(1, -86, 0, fn33(58, 50))
				headerTitle.Position = UDim2.new(0.5, -4, 0.5, 0)
				headerTitle.BackgroundTransparency = 1
				headerTitle.BorderSizePixel = 0
				headerTitle.Text = "LOX"
				headerTitle.Font = Enum.Font.GothamBlack
				headerTitle.TextSize = fn33(28, 24)
				headerTitle.TextColor3 = typeof(_G._StrikeAccent) == "Color3" and _G._StrikeAccent or color or Color3.fromRGB(0, 140, 255)
				headerTitle.ZIndex = 7
				tbl24 = { headerTitle }
				instance = Instance.new("TextButton", frame4)
				instance.Size = UDim2.new(0, 28, 0, 28)
				instance.Position = UDim2.new(1, -40, 0.5, -14)
				instance.BackgroundColor3 = Color3.fromRGB(16, 26, 44)
				instance.BorderSizePixel = 0
				instance.AutoButtonColor = false
				instance.Text = "-"
				instance.TextColor3 = Color3.fromRGB(220, 240, 255)
				instance.Font = Enum.Font.GothamBlack
				instance.TextSize = 18
				instance.ZIndex = 6
				Instance.new("UICorner", instance).CornerRadius = UDim.new(0, 10)
				local closeStroke = Instance.new("UIStroke", instance)
				closeStroke.Color = Color3.fromRGB(0, 140, 255)
				closeStroke.Thickness = 1
				local instance4 = Instance.new("TextButton", frame4)
				instance4.Name = "HdrLock"
				instance4.Visible = false
				instance4.Size = UDim2.new(0, 28, 0, 28)
				instance4.Position = UDim2.new(1, -80, 0.5, -14)
				instance4.BackgroundColor3 = Color3.fromRGB(16, 26, 44)
				instance4.BorderSizePixel = 0
				instance4.AutoButtonColor = false
				instance4.Text = ""
				instance4.ZIndex = 6
				_G._StrikeRefreshHdrLockIcon = function()
					if instance4 and instance4.Parent then
						instance4.Text = _G._StrikeUILocked == true and utf8.char(128274) or utf8.char(128275)
					end
				end
				_G._StrikeRefreshHdrLockIcon()
			end
			local createFrame, fn36, fn37, fn38, fn39, fn40, adaptMakeDropdown, fn41, fn42, v99
			local fn43, tbl25, v100, fn44, createFrame2, fn45, fn46, fn47, Steal, Movement
			local v101, Visual, Settings, v102, v103, v104, v105, v106, v107, v108
			local v109, v110
			local strikeAccentToggles = {}
			_G._StrikeAccentToggles = strikeAccentToggles
			local strikeAccentDropdowns = {}
			_G._StrikeAccentDropdowns = strikeAccentDropdowns
			local function strikeIsNeutralWhite(acc)
				if typeof(acc) ~= "Color3" then return true end
				local maxC = math.max(acc.R, acc.G, acc.B)
				local minC = math.min(acc.R, acc.G, acc.B)
				local lum = (acc.R + acc.G + acc.B) / 3
				return lum > 0.85 and (maxC - minC) < 0.08
			end
			local function strikeGetToggleColors(acc)
				local c = typeof(acc) == "Color3" and acc or (typeof(_G._StrikeAccent) == "Color3" and _G._StrikeAccent) or color
				if typeof(c) ~= "Color3" or strikeIsNeutralWhite(c) then
					return Color3.fromRGB(0, 120, 235), Color3.fromRGB(90, 190, 255)
				end
				return c:Lerp(Color3.fromRGB(10, 20, 38), 0.16), c:Lerp(Color3.fromRGB(255, 255, 255), 0.28)
			end
			do
				local scrollingFrame = Instance.new("ScrollingFrame", frame3)
				scrollingFrame.Name = "BottomTabBar"
				scrollingFrame.Visible = true
				scrollingFrame.Size = UDim2.new(1, -12, 0, 34)
				scrollingFrame.Position = UDim2.new(0, 6, 1, -37)
				scrollingFrame.BackgroundTransparency = 1
				scrollingFrame.BorderSizePixel = 0
				scrollingFrame.ZIndex = 6
				scrollingFrame.ScrollBarThickness = 0
				scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.X
				scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.X
				scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
				scrollingFrame.ClipsDescendants = true
				scrollingFrame.ElasticBehavior = Enum.ElasticBehavior.Never
				local frame4 = Instance.new("Frame", frame3)
				frame4.Name = "BottomDivider"
				frame4.Visible = true
				frame4.Size = UDim2.new(1, -24, 0, 1)
				frame4.Position = UDim2.new(0, 12, 1, -40)
				frame4.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
				frame4.BackgroundTransparency = 0.12
				frame4.BorderSizePixel = 0
				frame4.ZIndex = 6
				pcall(function() frame4:SetAttribute("StrikeAccentDivider", true) end)
				local tbl27, tbl28, str10 = {}, {}, "Speed"
				local uiListLayout = Instance.new("UIListLayout", scrollingFrame)
				uiListLayout.FillDirection = Enum.FillDirection.Horizontal
				uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
				uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
				uiListLayout.Padding = UDim.new(0, 4)
				local function fn48(text, layoutOrder)
					local tabFontSize = fn33(10, 9)
					local pillWidth = math.max(fn33(54, 46), fn32(text, tabFontSize, Enum.Font.GothamBold) + fn33(12, 10))
					local instance2 = Instance.new("TextButton", scrollingFrame)
					instance2.Size = UDim2.new(0, pillWidth, 0, 26)
					instance2.BackgroundColor3 = Color3.fromRGB(14, 22, 36)
					instance2.BorderSizePixel = 0
					instance2.Text = ""
					instance2.AutoButtonColor = false
					instance2.LayoutOrder = layoutOrder
					instance2.ZIndex = 7
					Instance.new("UICorner", instance2).CornerRadius = UDim.new(0, 8)
					local tabStroke = Instance.new("UIStroke", instance2)
					tabStroke.Name = "TabStroke"
					tabStroke.Color = Color3.fromRGB(0, 110, 210)
					tabStroke.Thickness = 1
					local instance3 = Instance.new("TextLabel", instance2)
					instance3.Size = UDim2.new(1, -4, 1, 0)
					instance3.Position = UDim2.new(0, 2, 0, 0)
					instance3.BackgroundTransparency = 1
					instance3.Text = text
					instance3.TextColor3 = Color3.fromRGB(140, 195, 245)
					instance3.Font = Enum.Font.GothamBold
					instance3.TextSize = tabFontSize
					instance3.ZIndex = 8
					instance3.Name = "Label"
					tbl27[text] = instance2
					return instance2
				end
				local function strikeGetTabStyle(isSel)
					local acc = typeof(_G._StrikeAccent) == "Color3" and _G._StrikeAccent or color
					if not isSel then
						return Color3.fromRGB(14, 22, 36), Color3.fromRGB(0, 110, 210), Color3.fromRGB(140, 195, 245)
					end
					return Color3.fromRGB(18, 46, 86):Lerp(acc, 0.22), acc:Lerp(Color3.fromRGB(255, 255, 255), 0.18), Color3.fromRGB(255, 255, 255)
				end
				_G._StrikeRepaintTabs = function()
					for k, v116 in pairs(tbl27) do
						local label = v116:FindFirstChild("Label")
						local stroke = v116:FindFirstChild("TabStroke")
						local bgCol, strokeCol, txtCol = strikeGetTabStyle(k == str10)
						v116.BackgroundColor3 = bgCol
						if stroke then stroke.Color = strokeCol end
						if label then label.TextColor3 = txtCol end
					end
				end
				local scrollingFrame2 = Instance.new("ScrollingFrame", frame3)
				scrollingFrame2.Size = UDim2.new(1, 0, 1, -v98 - 43)
				scrollingFrame2.Position = UDim2.new(0, 0, 0, v98)
				scrollingFrame2.BackgroundTransparency = 1
				scrollingFrame2.BorderSizePixel = 0
				scrollingFrame2.ClipsDescendants = true
				scrollingFrame2.ZIndex = 3
				scrollingFrame2.ScrollBarThickness = 2
				scrollingFrame2.ScrollBarImageColor3 = Color3.fromRGB(0, 140, 255)
				scrollingFrame2.ScrollBarImageTransparency = 0.25
				pcall(function() scrollingFrame2:SetAttribute("StrikeAccentScroll", true) end)
				scrollingFrame2.AutomaticCanvasSize = Enum.AutomaticSize.Y
				scrollingFrame2.CanvasSize = UDim2.new(0, 0, 0, 0)
				local uiListLayout2 = Instance.new("UIListLayout", scrollingFrame2)
				uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
				uiListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Center
				local n32 = 0
				local function fn49(arg)
					n32 += 1
					local instance2 = Instance.new("Frame", scrollingFrame2)
					instance2.Name = "Page_" .. arg
					instance2.Size = UDim2.new(1, 0, 0, 0)
					instance2.AutomaticSize = Enum.AutomaticSize.Y
					instance2.BackgroundTransparency = 1
					instance2.Visible = (arg == str10)
					instance2.LayoutOrder = n32 * 10 + 1
					local uiListLayout3 = Instance.new("UIListLayout", instance2)
					uiListLayout3.Padding = UDim.new(0, 5)
					uiListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
					local uiPadding3 = Instance.new("UIPadding", instance2)
					uiPadding3.PaddingLeft = UDim.new(0, 10)
					uiPadding3.PaddingRight = UDim.new(0, 10)
					tbl28[arg] = instance2
					return instance2
				end
				local function fn50(arg)
					arg = arg or str10 or "Speed"
					str10 = arg
					for k, v116 in pairs(tbl28) do v116.Visible = (k == arg) end
					scrollingFrame2.CanvasPosition = Vector2.new(0, 0)
					_G._StrikeRepaintTabs()
				end
				createFrame = function(arg, arg2, layoutOrder)
					local frame6 = Instance.new("Frame", arg)
					frame6.Size = UDim2.new(1, 0, 0, 20)
					frame6.BackgroundTransparency = 1
					frame6.LayoutOrder = layoutOrder or 1
					local textLabel = Instance.new("TextLabel", frame6)
					textLabel.Size = UDim2.new(1, 0, 0, 14)
					textLabel.Position = UDim2.new(0, 2, 0, 4)
					textLabel.BackgroundTransparency = 1
					textLabel.Text = arg2:upper()
					textLabel.TextColor3 = Color3.fromRGB(90, 175, 255)
					textLabel.Font = Enum.Font.GothamBold
					textLabel.TextSize = fn33(10, 9)
					textLabel.TextXAlignment = Enum.TextXAlignment.Left
					return frame6
				end
				fn36 = function(arg, arg2)
					if not arg or not arg2 then return end
					local uiScale = arg:FindFirstChild("PressPop") or Instance.new("UIScale", arg)
					uiScale.Name = "PressPop"
					arg2.MouseButton1Down:Connect(function() TweenService:Create(uiScale, TweenInfo.new(0.08), { Scale = 0.98 }):Play() end)
					local function fn51() TweenService:Create(uiScale, TweenInfo.new(0.2), { Scale = 1 }):Play() end
					arg2.MouseButton1Up:Connect(fn51); arg2.MouseLeave:Connect(fn51)
				end
				fn37 = function(arg, layoutOrder)
					local frame6 = Instance.new("Frame", arg)
					frame6.Size = UDim2.new(1, 0, 0, fn33(34, 30))
					frame6.BackgroundColor3 = color3
					frame6.LayoutOrder = layoutOrder or 1
					Instance.new("UICorner", frame6).CornerRadius = UDim.new(0, 10)
					local uiStroke = Instance.new("UIStroke", frame6)
					uiStroke.Color = Color3.fromRGB(0, 110, 210)
					uiStroke.Thickness = 1
					uiStroke.Transparency = 0.35
					return frame6, uiStroke
				end
				fn38 = function(arg, text)
					local textLabel = Instance.new("TextLabel", arg)
					textLabel.Size = UDim2.new(0.54, 0, 0, 16)
					textLabel.Position = UDim2.new(0, 11, 0.5, -8)
					textLabel.BackgroundTransparency = 1
					textLabel.Text = text
					textLabel.TextColor3 = color6
					textLabel.Font = Enum.Font.GothamBold
					textLabel.TextSize = fn33(11, 10)
					textLabel.TextXAlignment = Enum.TextXAlignment.Left
					return textLabel
				end
				fn39 = function(arg)
					local st = arg:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", arg)
					st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					st.Thickness = 1
					st.Color = Color3.fromRGB(0, 140, 255)
					st.Transparency = 0.25
				end
				fn40 = function(arg, arg2)
					local baseBg = arg.BackgroundColor3
					local baseTxt = arg2 and arg2.TextColor3
					local function setHover(on)
						local acc = _G._StrikeAccent or color
						TweenService:Create(arg, TweenInfo.new(0.14), { BackgroundColor3 = on and acc or baseBg }):Play()
						if arg2 then arg2.TextColor3 = on and Color3.fromRGB(255, 255, 255) or baseTxt end
					end
					arg.MouseEnter:Connect(function() setHover(true) end)
					arg.MouseLeave:Connect(function() if not arg:GetAttribute("Held") and not arg:GetAttribute("Open") then setHover(false) end end)
					return setHover
				end
				Movement = fn49("Combat")
				local Combat = Instance.new("Frame"); Combat.Visible = false
				Steal = fn49("Steal")
				local Speed = fn49("Speed")
				Visual = fn49("Visual")
				v101 = Speed
				Settings = fn49("Settings")
				for _, tabName in ipairs({ "Speed", "Steal", "Combat", "Visual", "Settings" }) do
					local b = fn48(tabName, #tbl27 + 1)
					b.MouseButton1Click:Connect(function() fn50(tabName) end)
				end
				_G._StrikeRepaintTabs()
				v100, tbl25 = nil, {}
				v99 = fn33(38, 34)
				local v117, v118 = fn33(20, 18), fn33(16, 14)
				fn43 = function(arg, arg2)
					local isOn = arg2 and true or false
					local trackOn, strokeOn = strikeGetToggleColors()
					local trackOff = Color3.fromRGB(24, 38, 60)
					local frame6 = Instance.new("Frame", arg)
					frame6.Size = UDim2.new(0, v99, 0, v117)
					frame6.Position = UDim2.new(1, -(v99 + 10), 0.5, -v117 / 2)
					frame6.BackgroundColor3 = isOn and trackOn or trackOff
					Instance.new("UICorner", frame6).CornerRadius = UDim.new(1, 0)
					local uiStroke = Instance.new("UIStroke", frame6)
					uiStroke.Color = isOn and strokeOn or Color3.fromRGB(0, 110, 210)
					uiStroke.Thickness = 1
					local knob = Instance.new("Frame", frame6)
					knob.Size = UDim2.new(0, v118, 0, v118)
					knob.Position = isOn and UDim2.new(0, v99 - v118 - 2, 0.5, -v118 / 2) or UDim2.new(0, 2, 0.5, -v118 / 2)
					knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
					strikeAccentToggles[#strikeAccentToggles + 1] = { frame = frame6, stroke = uiStroke, getOn = function() return isOn end }
					return function(nextOn)
						isOn = nextOn and true or false
						local curOn, curStrokeOn = strikeGetToggleColors()
						frame6.BackgroundColor3 = isOn and curOn or trackOff
						uiStroke.Color = isOn and curStrokeOn or Color3.fromRGB(0, 110, 210)
						knob.Position = isOn and UDim2.new(0, v99 - v118 - 2, 0.5, -v118 / 2) or UDim2.new(0, 2, 0.5, -v118 / 2)
					end
				end
				fn44 = function(arg, layoutOrder, text, keybind, storeKey, initVal, cb)
					local row = fn37(arg, layoutOrder)
					fn38(row, text)
					local setter = fn43(row, initVal)
					local state = initVal or false
					local btn = Instance.new("TextButton", row)
					btn.Size = UDim2.new(1, 0, 1, 0)
					btn.BackgroundTransparency = 1
					btn.Text = ""
					btn.MouseButton1Click:Connect(function()
						state = not state
						if storeKey then tbl20[storeKey] = state end
						setter(state)
						if cb then pcall(cb, state) end
					end)
					if storeKey then tbl21[storeKey] = setter end
					return setter, row
				end
				createFrame2 = function(arg, layoutOrder, text)
					local row = fn37(arg, layoutOrder)
					fn38(row, text)
					return row
				end
				fn45 = function(arg, layoutOrder, text, key, w)
					local row = fn37(arg, layoutOrder)
					fn38(row, text)
					local pill = Instance.new("TextButton", row)
					pill.Size = UDim2.new(0, w or 76, 0, 24)
					pill.Position = UDim2.new(1, -(w or 76) - 10, 0.5, -12)
					pill.BackgroundColor3 = color2
					pill.Text = tbl17[key] and tbl17[key] ~= Enum.KeyCode.Unknown and _G._StrikeKeyName(tbl17[key]) or "None"
					pill.TextColor3 = color6
					pill.Font = Enum.Font.GothamBold
					pill.TextSize = 11
					Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)
					fn39(pill)
					return row
				end
				fn46 = function(arg, layoutOrder, text, initVal, cb)
					local row = fn37(arg, layoutOrder)
					fn38(row, text)
					local box = Instance.new("TextBox", row)
					box.Size = UDim2.new(0, 56, 0, 24)
					box.Position = UDim2.new(1, -66, 0.5, -12)
					box.BackgroundColor3 = color2
					box.Text = tostring(initVal)
					box.TextColor3 = color6
					box.Font = Enum.Font.GothamBold
					box.TextSize = 11
					Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
					fn39(box)
					box.FocusLost:Connect(function() if cb then cb(box.Text, box) end end)
					return box, row
				end
				fn47 = function(arg, layoutOrder, text, cur, list, cb)
					local row = fn37(arg, layoutOrder)
					fn38(row, text)
					local idx = table.find(list, cur) or 1
					local pill = Instance.new("TextButton", row)
					pill.Size = UDim2.new(0, 100, 0, 24)
					pill.Position = UDim2.new(1, -110, 0.5, -12)
					pill.BackgroundColor3 = color2
					pill.Text = tostring(list[idx])
					pill.TextColor3 = color6
					pill.Font = Enum.Font.GothamBold
					pill.TextSize = 10
					Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)
					fn39(pill)
					pill.MouseButton1Click:Connect(function()
						idx = (idx % #list) + 1
						pill.Text = tostring(list[idx])
						if cb then cb(list[idx]) end
					end)
					return pill
				end
				createFrame(Speed, "SPEED CONFIGURATION", 8)
				fn44(Speed, 10, "Normal Speed", "NormalSpeed", "NormalSpeed", false, function(on) _G.NormalSpeedActive = on end)
				fn44(Speed, 12, "Lagger Speed", "LaggerSpeed", "LaggerSpeed", false, function(on) _G.LaggerSpeedActive = on end)
				fn44(Speed, 16, "Auto Speed", "", nil, false, function(on) _G._StrikeAutoSpeedOn = on end)
				createFrame(Movement, "DISPLACEMENT", 1)
				fn44(Movement, 10, "Infinite Jump", "InfiniteJump", "InfiniteJump", false, function(on) tbl20.InfiniteJump = on end)
				fn44(Movement, 12, "Anti Ragdoll", "", "AntiRagdoll", false, function(on) tbl20.AntiRagdoll = on end)
				fn44(Movement, 15, "Bat Bypass", "BatBypass", "BatBypass", false, function(on) _G._StrikeBatBypassOn = on end)
				createFrame(Movement, "AIMBOT", 20)
				fn44(Movement, 21, "Aimbot", "AutoBat", "AutoBat", false, function(on) _G._VezyBatAimbotOn = on end)
				createFrame(Movement, "TP BAT", 30)
				fn44(Movement, 31, "TP Bat", "TPBat", "TPBat", false, function(on) _G._StrikeTPBatOn = on end)
				createFrame(Steal, "AUTO STEAL", 1)
				fn44(Steal, 10, "Auto Steal", "", "AutoSteal", false, function(on) tbl20.AutoSteal = on end)
				createFrame(Visual, "VISUAL", 20)
				fn44(Visual, 32, "ESP", "", "ESPMain", false, function(on) _G._StrikeESPOn = on end)
				createFrame(Settings, "INTERFACE", 3)
				fn44(Settings, 4, "Lock UI", "", "LockUI", false, function(on) _G._StrikeUILocked = on end)
				fn47(Settings, 5, "Intro Song", _G._StrikeIntroSong, { "None", "Song 1", "Song 2", "Song 3" }, function(s) _G._StrikeIntroSong = s end)
			end
			do
				local v116 = fn33(152, 134)
				local v117 = fn33(44, 38)
				textButton = Instance.new("TextButton", screenGui)
				textButton.Name = "StrikeReopen"
				textButton.Size = UDim2.new(0, v116, 0, v117)
			end
			textButton.AnchorPoint = Vector2.new(0.5, 0)
			textButton.Position = UDim2.new(0, 144, 0, 8)
			textButton.BackgroundColor3 = Color3.fromRGB(10, 18, 34)
			textButton.BackgroundTransparency = 0
			textButton.BorderSizePixel = 0
			textButton.AutoButtonColor = false
			textButton.Text = "LOX"
			textButton.TextColor3 = typeof(_G._StrikeAccent) == "Color3" and _G._StrikeAccent or color or Color3.fromRGB(0, 140, 255)
			textButton.Font = Enum.Font.GothamBlack
			textButton.TextSize = fn33(16, 14)
			textButton.Active = true
			textButton.Visible = false
			textButton.ZIndex = 40
			Instance.new("UICorner", textButton).CornerRadius = UDim.new(0, fn33(16, 14))
			local reopenStroke = Instance.new("UIStroke", textButton)
			reopenStroke.Color = Color3.fromRGB(0, 140, 255)
			reopenStroke.Thickness = 1.2
			textButton.MouseButton1Click:Connect(function()
				if textButton:GetAttribute("_Moved") then return end
				strikeSetHubVisible(true)
			end)
			instance.MouseButton1Click:Connect(function()
				strikeSetHubVisible(false)
			end)
			_G._StrikeSetMinimized = function(arg) strikeSetHubVisible(not arg) end
			local frame4 = Instance.new("Frame", screenGui)
			frame4.Name = "StealBar"
			frame4:SetAttribute("StrikeStealBarFill", true)
			frame4.Size = UDim2.new(0, fn33(450, 376), 0, fn33(62, 54))
			frame4.AnchorPoint = Vector2.new(0.5, 1)
			frame4.Position = UDim2.new(0.5, 0, 1, -24)
			frame4.BackgroundColor3 = Color3.fromRGB(10, 18, 34)
			frame4.BorderSizePixel = 0
			frame4.ZIndex = 50
			Instance.new("UICorner", frame4).CornerRadius = UDim.new(1, 0)
			local barStroke = Instance.new("UIStroke", frame4)
			barStroke.Color = Color3.fromRGB(0, 140, 255)
			barStroke.Thickness = 1.2
			local frame6 = Instance.new("Frame", frame4)
			frame6.Name = "StealBarTrack"
			frame6.Size = UDim2.new(0.68, -6, 1, -6)
			frame6.Position = UDim2.new(0, 3, 0, 3)
			frame6.BackgroundColor3 = Color3.fromRGB(8, 14, 26)
			frame6.ZIndex = 51
			Instance.new("UICorner", frame6).CornerRadius = UDim.new(1, 0)
			frame = Instance.new("Frame", frame6)
			frame.Name = "Fill"
			frame:SetAttribute("StrikeStealBarFill", true)
			frame.Size = UDim2.fromScale(0, 1)
			frame.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
			frame.ZIndex = 52
			local stealTitleLabel = Instance.new("TextLabel", frame6)
			stealTitleLabel.Size = UDim2.new(0, 130, 1, 0)
			stealTitleLabel.Position = UDim2.new(0, 22, 0, 0)
			stealTitleLabel.BackgroundTransparency = 1
			stealTitleLabel.Text = "LOX STEAL"
			stealTitleLabel.TextColor3 = Color3.fromRGB(220, 240, 255)
			stealTitleLabel.Font = Enum.Font.GothamBlack
			stealTitleLabel.TextSize = fn33(13, 11)
			stealTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
			stealTitleLabel.ZIndex = 55
			local textLabel = Instance.new("TextLabel", frame6)
			textLabel.Size = UDim2.new(0, 62, 1, 0)
			textLabel.Position = UDim2.new(1, -82, 0, 0)
			textLabel.BackgroundTransparency = 1
			textLabel.Text = "0%"
			textLabel.TextColor3 = Color3.fromRGB(115, 200, 255)
			textLabel.Font = Enum.Font.GothamBlack
			textLabel.TextSize = fn33(14, 12)
			textLabel.ZIndex = 55
			local statsLbl = Instance.new("TextLabel", frame4)
			statsLbl.Size = UDim2.new(0.32, -10, 1, 0)
			statsLbl.Position = UDim2.new(0.68, 4, 0, 0)
			statsLbl.BackgroundTransparency = 1
			statsLbl.Text = "FPS 60 PING 0ms"
			statsLbl.TextColor3 = Color3.fromRGB(160, 210, 255)
			statsLbl.Font = Enum.Font.GothamBold
			statsLbl.TextSize = fn33(11, 10)
			statsLbl.ZIndex = 54
			_G.StealBar = {
				SetProgress = function(arg)
					local n32 = math.clamp(tonumber(arg) or 0, 0, 1)
					frame.Size = UDim2.fromScale(n32, 1)
					frame.BackgroundColor3 = _G._StrikeAccent or Color3.fromRGB(0, 140, 255)
					textLabel.Text = math.floor(n32 * 100 + 0.5) .. "%"
				end,
				SetState = function() end,
				Reset = function()
					frame.Size = UDim2.fromScale(0, 1)
					textLabel.Text = "0%"
				end,
			}
			strikeSetHubVisible(true)
			print("LOX loaded")
		end
		fn35()
	end
end
do
	local function fn32()
		local flag19 = false
		local function fn33(arg) flag19 = arg and true or false end
		local y = Enum.KeyCode.Y
		local udim2 = UDim2.new(0, 20, 1, -195)
		local function fn34()
			pcall(function()
				local tbl24 = {}
				for k, v95 in pairs({
					hotkey = y.Name,
					winX = udim2.X.Offset,
					winY = udim2.Y.Offset,
					winXS = udim2.X.Scale,
					winYS = udim2.Y.Scale,
				}) do
					table.insert(tbl24, "\"" .. k .. "\":" .. (type(v95) == "string" and "\"" .. v95 .. "\"" or tostring(v95)))
				end
				if type(writefile) == "function" then
					writefile("LOXDesync_settings.json", "{" .. table.concat(tbl24, ",") .. "}")
				end
			end)
		end
		_G._LOXDesyncSave = fn34
		_G._LOXDesyncSetEnabled = fn33
	end
	pcall(fn32)
end
