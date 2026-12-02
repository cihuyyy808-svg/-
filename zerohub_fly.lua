--[[
    zerohub.cc
    natural disaster survival edition
    built with windui
--]]

if getgenv()._ZeroHub and type(getgenv()._ZeroHub.Unload) == "function" then
    pcall(getgenv()._ZeroHub.Unload)
end

task.spawn(function()
    pcall(function()
        local rs = game:GetService("RunService")
        for _, sig in ipairs({rs.RenderStepped, rs.Heartbeat, rs.Stepped}) do
            for _, c in ipairs(getconnections(sig)) do
                if c.Function then
                    local src = tostring(debug.info(c.Function, "s"))
                    if src == "" or src == "nil" or src == "@" or src:find("UI") or src:find("Main") or src:find("nullfire") then
                        pcall(function() c:Disable() end)
                    end
                end
            end
        end
    end)
end)

local ZeroHub = {
    Version = "1.0.4",
    Title = "zerohub.cc",
    SubTitle = "自然灾害模拟器",
    Discord = "https://join.zerohub.cc/",
    Connections = {},
    Toggles = {
        Godmode = false,
        Noclip = false,
        InfJump = false,
        Fly = false,
        AntiFling = false,
        NoPlayerCollision = false,
        WaterWalk = false,
        AutoReset = false,
        Bypass = false,
        AntiTeleport = false,
        AntiVoid = false,
        FixBalloon = true,
        IslandCollisions = false,
        AntiEarthquake = false,
        NoFog = false,
        RemoveClouds = false,
        ShowDisaster = false,
        ShowWarning = false,
        ChatAnnounce = false,
        ClearBlizzardUI = false,
        ClearSandstormUI = false,
        TornadoEnabled = false,
        TornadoReverse = false,
        ClickTarget = false,
        PushAura = false,
        ClaimPhysics = false,
    },
    Values = {
        WalkSpeed = 16,
        JumpPower = 50,
        FlySpeed = 60,
        Gravity = 196.2,
        PosSpoof = Vector3.zero,
        RotSpoof = Vector3.zero,
        RotSpoofSpeed = Vector3.zero,
        DisplaySide = "左",
        PushRadius = 25,
        PushPower = 10,
        TornadoSpeed = 10,
        TornadoRadius = 25,
        TornadoLayers = 5,
        TornadoLayerModifier = 1.05,
        TornadoHeightModifier = 2,
    },
    Round = {
        Disaster = "None",
        Warning = "None",
        PrevDisaster = "None",
        Map = "None",
        Respawning = false,
        LastClick = 0,
    },
    CreatedInstances = {},
}
getgenv()._ZeroHub = ZeroHub

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

for _, p in ipairs({CoreGui, (gethui and gethui())}) do
    if p then
        for _, c in ipairs(p:GetChildren()) do
            if c.Name == "WindUI" or c.Name:sub(1, 7) == "WindUI/" or c.Name == "Rayfield" or c.Name:sub(1, 8) == "Rayfield" or c.Name == "ZeroHub_NDS_HUD" then
                pcall(function() c:Destroy() end)
            end
        end
    end
end

local function loadRayfield()
    local cacheFiles = { "zerohub/rayfield_gen2.lua", "rayfield_gen2.lua" }
    if typeof and typeof(isfile) == "function" and typeof(readfile) == "function" then
        for _, path in ipairs(cacheFiles) do
            if isfile(path) then
                local ok, cached = pcall(readfile, path)
                if ok and type(cached) == "string" and #cached > 50000 then
                    local loadOk, lib = pcall(function() return loadstring(cached)() end)
                    if loadOk and lib and type(lib.CreateWindow) == "function" then
                        return lib
                    end
                end
            end
        end
    end

    local endpoints = {
        "https://github.com/SiriusSoftwareLtd/rayfield-gen2/releases/download/1.2.6/bundled.luau",
        "https://github.com/SiriusSoftwareLtd/rayfield-gen2/releases/latest/download/bundled.luau",
        "https://sirius.menu/gen2",
    }

    local req = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        or (type(http) == "table" and type(http.request) == "function" and http.request)

    for _, url in ipairs(endpoints) do
        local src = nil
        local ok, res = pcall(function() return game:HttpGet(url) end)
        if ok and type(res) == "string" and #res > 50000 then
            src = res
        elseif req then
            local ok2, res2 = pcall(req, { Url = url, Method = "GET" })
            if ok2 and type(res2) == "table" and res2.StatusCode == 200 and type(res2.Body) == "string" and #res2.Body > 50000 then
                src = res2.Body
            end
        end

        if src then
            local loadOk, lib = pcall(function() return loadstring(src)() end)
            if loadOk and lib and type(lib.CreateWindow) == "function" then
                if type(writefile) == "function" then
                    task.spawn(function()
                        pcall(function()
                            if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("zerohub") then
                                makefolder("zerohub")
                            end
                            writefile("zerohub/rayfield_gen2.lua", src)
                        end)
                    end)
                end
                return lib
            end
        end
    end

    error("Failed to load Rayfield Gen2 from GitHub release mirrors and sirius.menu.", 0)
end

local Rayfield = loadRayfield()
local Window

local function getZHubLogo()
    local path = "zerohub_logo.png"
    if type(isfile) == "function" and isfile(path) and type(getcustomasset) == "function" then
        local ok, asset = pcall(getcustomasset, path)
        if ok and asset then
            return asset
        end
    end
    if type(writefile) == "function" and type(isfile) == "function" and not isfile(path) then
        task.spawn(function()
            pcall(function()
                writefile(path, game:HttpGet("https://zerohub.cc/zhublogo.png"))
            end)
        end)
    end
    return "https://zerohub.cc/zhublogo.png"
end

Window = Rayfield:CreateWindow({
    Name = "零号中心 zerohub.cc",
    Icon = getZHubLogo(),
    Subtitle = "自然灾害模拟器",
    Theme = "Default",
})

if Window and not Window.Destroy then
    Window.Destroy = function(self)
        if self.Unload then
            self:Unload()
        end
    end
end

local function wrapTab(rawTab)
    local wrapped = {}

    function wrapped:Button(props)
        props = props or {}
        local ctrl = rawTab:CreateButton({
            Name = props.Title or props.Name or "Button",
            Description = props.Desc or props.Description,
            Callback = props.Callback,
        })
        return ctrl
    end

    function wrapped:Toggle(props)
        props = props or {}
        local defVal = false
        if props.Value ~= nil then
            defVal = props.Value
        elseif props.Default ~= nil then
            defVal = props.Default
        end
        local ctrl = rawTab:CreateToggle({
            Name = props.Title or props.Name or "Toggle",
            Description = props.Desc or props.Description,
            Value = defVal,
            Callback = props.Callback,
        })
        if ctrl and not ctrl.Set then
            function ctrl:Set(val, skipCallback)
                if typeof(val) ~= "boolean" then
                    val = not not val
                end
                self.value = val
                if self._animateIndicator then
                    pcall(function() self:_animateIndicator() end)
                end
                if not skipCallback and self.callback then
                    pcall(function() self.callback(self.value) end)
                end
                if self.window and self.window._persist then
                    pcall(function() self.window:_persist(self) end)
                end
            end
        end
        if ctrl and not ctrl.SetValue then
            ctrl.SetValue = ctrl.Set
        end
        return ctrl
    end

    function wrapped:Slider(props)
        props = props or {}
        local minVal = (props.Value and props.Value.Min) or (props.Range and props.Range[1]) or 0
        local maxVal = (props.Value and props.Value.Max) or (props.Range and props.Range[2]) or 100
        local defVal = (props.Value and props.Value.Default) or (props.Default ~= nil and props.Default) or (typeof(props.Value) == "number" and props.Value) or minVal
        local stepVal = props.Step or props.Increment or 1
        local ctrl = rawTab:CreateSlider({
            Name = props.Title or props.Name or "Slider",
            Description = props.Desc or props.Description,
            Range = { minVal, maxVal },
            Increment = stepVal,
            Value = defVal,
            Callback = props.Callback,
        })
        if ctrl and not ctrl.SetValue then
            ctrl.SetValue = ctrl.Set
        end
        return ctrl
    end

    function wrapped:Dropdown(props)
        props = props or {}
        local opts = props.Values or props.Options or {}
        local defVal = props.Value
        if defVal == nil then
            defVal = props.Default
        end
        local ctrl = rawTab:CreateDropdown({
            Name = props.Title or props.Name or "Dropdown",
            Description = props.Desc or props.Description,
            Options = opts,
            Value = defVal,
            MultiSelect = props.MultiSelect or false,
            Callback = props.Callback,
        })
        if ctrl then
            if not ctrl.Select then
                ctrl.Select = ctrl.Set
            end
            if not ctrl.SetValue then
                ctrl.SetValue = ctrl.Set
            end
        end
        return ctrl
    end

    function wrapped:Input(props)
        props = props or {}
        local ctrl = rawTab:CreateInput({
            Name = props.Title or props.Name or "Input",
            Placeholder = props.Placeholder or "",
            Numeric = props.Numeric or false,
            Value = props.Value or props.Default or "",
            Callback = props.Callback,
        })
        return ctrl
    end

    function wrapped:Section(props)
        props = props or {}
        return rawTab:CreateSection({
            Name = props.Title or props.Name or "Section",
        })
    end

    function wrapped:Paragraph(props)
        props = props or {}
        local ctrl = rawTab:CreateText({
            Name = props.Title or props.Name or "",
            Text = props.Desc or props.Text or "",
        })
        if ctrl then
            if not ctrl.SetDesc then
                ctrl.SetDesc = function(self, desc)
                    if self.Set then
                        pcall(function() self:Set(tostring(desc or "")) end)
                    end
                end
            end
            if not ctrl.SetTitle then
                ctrl.SetTitle = function(self, title)
                    if self.SetTitle then
                        pcall(function() self:SetTitle(tostring(title or "")) end)
                    end
                end
            end
        end
        return ctrl
    end

    function wrapped:Select()
        if rawTab.Select then
            pcall(function() rawTab:Select() end)
        end
    end

    setmetatable(wrapped, {
        __index = rawTab
    })

    return wrapped
end

local function createTab(props)
    local raw = Window:CreateTab({
        Name = props.Title or props.Name or "Tab",
        Icon = props.Icon or props.icon,
    })
    return wrapTab(raw)
end

Window.Tab = function(self, props)
    return createTab(props)
end

local function notify(title, content, duration)
    pcall(function()
        if Window and Window.Notify and not Window.unloaded then
            Window:Notify({
                Title = title or "zerohub.cc",
                Content = content or "",
                Duration = duration or 2.5,
            })
        end
    end)
end

local realCharacter = LocalPlayer.Character
local realHRP = realCharacter and (realCharacter:FindFirstChild("HumanoidRootPart") or realCharacter:FindFirstChild("Torso"))
local realHum = realCharacter and realCharacter:FindFirstChildOfClass("Humanoid")
local LastPivot = realCharacter and realCharacter:GetPivot() or CFrame.new()

task.spawn(function()
    if not realCharacter then
        realCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    end
    if realCharacter then
        realHRP = realHRP or realCharacter:WaitForChild("HumanoidRootPart", 3) or realCharacter:FindFirstChild("Torso")
        realHum = realHum or realCharacter:WaitForChild("Humanoid", 3)
        LastPivot = realCharacter:GetPivot()
    end
end)

local fakeChar = Instance.new("Model")
fakeChar.Name = LocalPlayer.Name .. "_ZEROHUB_FAKE"
local fakeHrp = Instance.new("Part", fakeChar)
fakeHrp.Size = Vector3.new(2, 2, 1)
fakeHrp.CanCollide = true
fakeHrp.Transparency = 0.8
fakeHrp.Name = "HumanoidRootPart"
if realCharacter then fakeHrp.CFrame = realCharacter:GetPivot() end
local fakeHum = Instance.new("Humanoid", fakeChar)
fakeChar.PrimaryPart = fakeHrp
table.insert(ZeroHub.CreatedInstances, fakeChar)

local function getRealChar()
    if not realCharacter or not realCharacter.Parent or realCharacter == fakeChar then
        local found = Workspace:FindFirstChild(LocalPlayer.Name)
        if found and found ~= fakeChar then
            realCharacter = found
        end
    end
    return realCharacter
end

local function getRealHRP()
    local char = getRealChar()
    if char then
        if not realHRP or not realHRP.Parent or realHRP.Parent ~= char then
            realHRP = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        end
    end
    return realHRP
end

local function getRealHum()
    local char = getRealChar()
    if char then
        if not realHum or not realHum.Parent or realHum.Parent ~= char then
            realHum = char:FindFirstChildOfClass("Humanoid")
        end
    end
    return realHum
end

local isApplyingGodmode = false
local function enableGodmode()
    if isApplyingGodmode then return end
    isApplyingGodmode = true
    local cam = Workspace.CurrentCamera
    local char = getRealChar()
    if not char then isApplyingGodmode = false return end
    -- 关键：同一个角色只重建一次人形，否则每次灾害事件都会重建
    -- 并重设 CameraSubject，导致视角被强制回正、画面闪烁
    if char:GetAttribute("_zeroGodReady") then
        isApplyingGodmode = false
        return
    end
    local human = char:FindFirstChildOfClass("Humanoid")
    if not human then isApplyingGodmode = false return end

    local nHuman = human:Clone()
    nHuman.Parent = char
    LocalPlayer.Character = nil
    nHuman:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    nHuman:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    nHuman:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    nHuman.BreakJointsOnDeath = false
    human:Destroy()
    LocalPlayer.Character = char
    -- 只挂载摄像机主体，不再强行改写 cam.CFrame（那是视角回正的主因）
    if cam then
        cam.CameraSubject = nHuman
    end
    nHuman.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    local animScript = char:FindFirstChild("Animate")
    if animScript then
        animScript.Disabled = true
        task.wait()
        animScript.Disabled = false
    end
    nHuman.Health = nHuman.MaxHealth
    realHum = nHuman
    local fall = char:FindFirstChild("FallDamageScript")
    if fall then pcall(function() fall:Destroy() end) end
    char:SetAttribute("_zeroGodReady", true)
    isApplyingGodmode = false
end

local function applyGravity()
    local target = ZeroHub.Values.Gravity
    local char = getRealChar()
    if ZeroHub.Toggles.FixBalloon and char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool and tool.Name:lower():find("balloon") then
            target = target * 0.306122
        end
    end
    Workspace.Gravity = target
end
applyGravity()

local function teleportTo(cf)
    local oldAntiTp = ZeroHub.Toggles.AntiTeleport
    ZeroHub.Toggles.AntiTeleport = false
    local char = getRealChar()
    if char then
        char:PivotTo(typeof(cf) == "Vector3" and CFrame.new(cf) or cf)
        local hrp = getRealHRP()
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end
    if fakeChar and fakeChar.Parent then
        fakeChar:PivotTo(typeof(cf) == "Vector3" and CFrame.new(cf) or cf)
        fakeHrp.AssemblyLinearVelocity = Vector3.zero
        fakeHrp.AssemblyAngularVelocity = Vector3.zero
    end
    task.wait(0.08)
    ZeroHub.Toggles.AntiTeleport = oldAntiTp
end

local function announceDisaster(msg)
    pcall(function()
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local textChannels = TextChatService:FindFirstChild("TextChannels")
            local general = textChannels and textChannels:FindFirstChild("RBXGeneral")
            if general then
                general:SendAsync(msg)
                return
            end
        end
        local rstorage = game:GetService("ReplicatedStorage")
        local defaultChat = rstorage:FindFirstChild("DefaultChatSystemChatEvents")
        if defaultChat then
            local say = defaultChat:FindFirstChild("SayMessageRequest")
            if say then
                say:FireServer(msg, "All")
                return
            end
        end
    end)
end

local ScreenHUD = nil
local HUDLabels = {}

local function createHUD()
    local targetGui = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    ScreenHUD = Instance.new("ScreenGui")
    ScreenHUD.Name = "ZeroHub_NDS_HUD"
    ScreenHUD.ResetOnSpawn = false
    ScreenHUD.DisplayOrder = 999999
    ScreenHUD.Parent = targetGui
    table.insert(ZeroHub.CreatedInstances, ScreenHUD)

    local function makeLabel(name, anchor, pos, xAlign)
        local lbl = Instance.new("TextLabel")
        lbl.Name = name
        lbl.Size = UDim2.new(0.95, 0, 0, 50)
        lbl.AnchorPoint = anchor
        lbl.Position = pos
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 16
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        lbl.TextStrokeTransparency = 0.2
        lbl.TextXAlignment = xAlign
        lbl.TextYAlignment = Enum.TextYAlignment.Center
        lbl.Text = ""
        lbl.Visible = true
        lbl.Parent = ScreenHUD
        return lbl
    end

    HUDLabels["左"] = makeLabel("左", Vector2.new(0, 0.5), UDim2.new(0.02, 0, 0.5, 0), Enum.TextXAlignment.Left)
    HUDLabels["右"] = makeLabel("右", Vector2.new(1, 0.5), UDim2.new(0.98, 0, 0.5, 0), Enum.TextXAlignment.Right)
    HUDLabels["上"] = makeLabel("上", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0.02, 0), Enum.TextXAlignment.Center)
    HUDLabels["下"] = makeLabel("下", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.96, 0), Enum.TextXAlignment.Center)
end
createHUD()

local function updateHUDText()
    for _, lbl in pairs(HUDLabels) do
        lbl.Text = ""
    end

    local activeLabel = HUDLabels[ZeroHub.Values.DisplaySide] or HUDLabels["左"]
    local lines = {}

    if ZeroHub.Toggles.ShowDisaster and ZeroHub.Round.Disaster ~= "None" then
        table.insert(lines, "灾害：" .. ZeroHub.Round.Disaster)
    end
    if ZeroHub.Toggles.ShowWarning and ZeroHub.Round.Warning ~= "None" then
        table.insert(lines, "预警：" .. ZeroHub.Round.Warning)
    end

    if #lines > 0 then
        activeLabel.Text = table.concat(lines, "\n")
    else
        activeLabel.Text = ""
    end
end

local waterPlatform = Instance.new("Part")
waterPlatform.Name = "ZeroHub_WaterPlatform"
waterPlatform.Size = Vector3.new(2048, 4, 2048)
waterPlatform.Transparency = 1
waterPlatform.Anchored = true
waterPlatform.CanCollide = false
waterPlatform.Parent = Workspace
table.insert(ZeroHub.CreatedInstances, waterPlatform)

local pushAura = Instance.new("Part")
pushAura.Name = "ZeroHub_PushAura"
pushAura.Shape = Enum.PartType.Ball
pushAura.Material = Enum.Material.ForceField
pushAura.Massless = true
pushAura.CastShadow = false
pushAura.Color = Color3.fromRGB(0, 170, 255)
pushAura.Size = Vector3.new(ZeroHub.Values.PushRadius, ZeroHub.Values.PushRadius, ZeroHub.Values.PushRadius)
pushAura.Transparency = 1
pushAura.CanCollide = false
pushAura.Anchored = false
pushAura.Parent = Workspace
table.insert(ZeroHub.CreatedInstances, pushAura)

local pushInsideParts = {}
pushAura.Touched:Connect(function(hit)
    if not hit or not hit.Parent or not hit:IsA("BasePart") or hit.Anchored then return end
    if realCharacter and hit:IsDescendantOf(realCharacter) then return end
    if fakeChar and hit:IsDescendantOf(fakeChar) then return end
    if hit.Parent:FindFirstChildOfClass("Humanoid") then return end
    if not table.find(pushInsideParts, hit) then
        table.insert(pushInsideParts, hit)
    end
end)

pushAura.TouchEnded:Connect(function(hit)
    local idx = table.find(pushInsideParts, hit)
    if idx then
        table.remove(pushInsideParts, idx)
    end
end)

local Tornado = {
    PartList = {},
    OldCollisions = {},
    RotationPowers = {},
    TargetLocation = nil,
}

local function isPartTornadoSafe(part)
    if not part or not part.Parent or not part:IsA("BasePart") or part.Anchored then return false end
    if realCharacter and part:IsDescendantOf(realCharacter) then return false end
    if fakeChar and part:IsDescendantOf(fakeChar) then return false end
    if part.Parent:FindFirstChildOfClass("Humanoid") then return false end
    if part.Name:lower() == "handle" then return false end
    return true
end

local function clearPartMovers(part)
    for _, v in ipairs(part:GetDescendants()) do
        if v:IsA("BodyAngularVelocity") or v:IsA("BodyForce") or v:IsA("BodyGyro") or
           v:IsA("BodyPosition") or v:IsA("BodyThrust") or v:IsA("BodyVelocity") or
           v:IsA("RocketPropulsion") or v:IsA("Attachment") or v:IsA("AlignPosition") or
           v:IsA("Torque") then
            pcall(function() v:Destroy() end)
        end
    end
end

local function addTornadoPart(part)
    if not isPartTornadoSafe(part) or table.find(Tornado.PartList, part) then return end
    table.insert(Tornado.PartList, part)

    task.spawn(function()
        while isPartTornadoSafe(part) and part:IsGrounded() do
            task.wait(1.5)
        end
        if part and part.Parent then
            Tornado.OldCollisions[part] = part.CanCollide
            clearPartMovers(part)
        end
    end)
end

Workspace.DescendantAdded:Connect(function(child)
    if ZeroHub.Toggles.TornadoEnabled and child:IsA("BasePart") then
        addTornadoPart(child)
    end
end)

Mouse.Button1Down:Connect(function()
    local now = tick()
    if (now - ZeroHub.Round.LastClick) < 0.4 and ZeroHub.Toggles.ClickTarget then
        if Tornado.TargetLocation then
            Tornado.TargetLocation = nil
            notify("目标", "Reset tornado orbit to character")
        else
            Tornado.TargetLocation = Mouse.Hit.Position
            notify("目标", "Orbit targeted to click point")
        end
    end
    ZeroHub.Round.LastClick = now
end)

task.spawn(function()
    pcall(function()
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
        local roundRemote = remotes and remotes:WaitForChild("Round", 10)
        if roundRemote then
            roundRemote.OnClientEvent:Connect(function(action, msg)
                if action == "Warn Disaster" and typeof(msg) == "string" then
                    local splitHint = msg:split("! ")
                    if #splitHint >= 2 then
                        ZeroHub.Round.Warning = table.concat(splitHint, "! ", 2)
                    else
                        ZeroHub.Round.Warning = msg
                    end
                    updateHUDText()
                end
            end)
        end
    end)
end)

local function bindCharacter(char)
    if isApplyingGodmode then return end
    if char ~= fakeChar and not char.Name:find("FAKE") then
        realCharacter = char
        realHRP = char:WaitForChild("HumanoidRootPart", 10) or char:FindFirstChild("Torso")
        realHum = char:WaitForChild("Humanoid", 10)
        ZeroHub.Round.Respawning = true

        if realHum then
            realHum.Died:Connect(function()
                ZeroHub.Round.Respawning = true
            end)
        end

        char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") and child.Name:lower():find("balloon") then
                applyGravity()
            end
            if ZeroHub.Toggles.Godmode and child.Name == "FallDamageScript" then
                pcall(function() child:Destroy() end)
            end
        end)

        char.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") and child.Name:lower():find("balloon") then
                applyGravity()
            end
        end)

        task.wait(0.2)
        ZeroHub.Round.Respawning = false
        applyGravity()
        fakeChar:PivotTo(char:GetPivot())

        if ZeroHub.Toggles.Godmode then
            task.spawn(enableGodmode)
        end
    end
end

LocalPlayer.CharacterAdded:Connect(bindCharacter)
if LocalPlayer.Character and LocalPlayer.Character ~= fakeChar then
    bindCharacter(LocalPlayer.Character)
end

local sethidden = sethiddenproperty or sethiddenprop
local setsimradius = setsimulationradius

local function applyPhysicsClaim()
    if not ZeroHub.Toggles.ClaimPhysics then return end

    settings().Physics.AllowSleep = false
    LocalPlayer.ReplicationFocus = Workspace

    pcall(function()
        LocalPlayer.MaximumSimulationRadius = math.huge
    end)

    if sethidden then
        pcall(sethidden, LocalPlayer, "MaxSimulationRadius", math.huge)
        pcall(sethidden, LocalPlayer, "SimulationRadius", math.huge)
    end

    if setsimradius then
        pcall(setsimradius, 9e8, 9e9)
    end

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= LocalPlayer then
            pcall(function() other.MaximumSimulationRadius = 0 end)
            if sethidden then
                pcall(sethidden, other, "MaxSimulationRadius", 0)
                pcall(sethidden, other, "SimulationRadius", 0)
            end
        end
    end
end

ZeroHub.Connections.Heartbeat = RunService.RenderStepped:Connect(function(delta)
    local char = getRealChar()
    local hrp = getRealHRP()
    local hum = getRealHum()

    local structure = Workspace:FindFirstChild("Structure")
    if structure then
        local mapModel = structure:FindFirstChildOfClass("Model")
        ZeroHub.Round.Map = mapModel and mapModel.Name or "Intermission / Lobby"
    else
        ZeroHub.Round.Map = "Lobby"
    end

    if ZeroHub.Toggles.NoFog then
        Lighting.FogEnd = 50000
        Lighting.FogStart = 5000
        Lighting.Brightness = 2
        Lighting.FogColor = Color3.fromRGB(205, 235, 245)
    end

    if structure and structure:FindFirstChild("Cloud") then
        structure.Cloud.Transparency = ZeroHub.Toggles.RemoveClouds and 1 or 0
    end

    local expectedGrav = ZeroHub.Values.Gravity
    if ZeroHub.Toggles.FixBalloon and char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool and tool.Name:lower():find("balloon") then
            expectedGrav = expectedGrav * 0.306122
        end
    end
    if math.abs(Workspace.Gravity - expectedGrav) > 0.05 then
        Workspace.Gravity = expectedGrav
    end

    if ZeroHub.Toggles.Godmode and char then
        local fall = char:FindFirstChild("FallDamageScript")
        if fall then
            pcall(function() fall:Destroy() end)
        end
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum.BreakJointsOnDeath = false
            -- 每帧直接回血，不重建人形，摄像机就不会被重置
            if hum.Health < hum.MaxHealth then
                pcall(function() hum.Health = hum.MaxHealth end)
            end
        end
    end

    if waterPlatform and waterPlatform.Parent then
        local pos = hrp and hrp.Position or Vector3.zero
        local flood = structure and structure:FindFirstChild("FloodLevel")
        local water = Workspace:FindFirstChild("WaterLevel")
        local surfaceY = water and (water.Position.Y - 2.5) or 0
        if flood then
            surfaceY = math.max(surfaceY, flood.Position.Y - 2.5)
        end
        waterPlatform.Position = Vector3.new(pos.X, surfaceY, pos.Z)
        waterPlatform.CanCollide = ZeroHub.Toggles.WaterWalk
    end

    if ZeroHub.Toggles.AntiVoid or ZeroHub.Toggles.Bypass then
        Workspace.FallenPartsDestroyHeight = 0/0
    else
        Workspace.FallenPartsDestroyHeight = -500
    end

    if hum then
        hum.WalkSpeed = ZeroHub.Values.WalkSpeed
        hum.JumpPower = ZeroHub.Values.JumpPower
    end

    if char then
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                if ZeroHub.Toggles.Noclip then
                    part.CanCollide = false
                elseif not ZeroHub.Toggles.Bypass and part.Name == "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end

    if char and hrp and hum and not ZeroHub.Round.Respawning then
        if ZeroHub.Toggles.Bypass then
            if not fakeChar.Parent then
                fakeHrp.CFrame = hrp.CFrame
                fakeChar.Parent = Workspace
            end

            fakeHum.WalkSpeed = ZeroHub.Values.WalkSpeed
            fakeHum.JumpPower = ZeroHub.Values.JumpPower
            fakeHum.HipHeight = hum.HipHeight
            fakeHum.RigType = hum.RigType
            fakeHum.Health = math.clamp(hum.Health, 1, 100)
            fakeHrp.Size = hrp.Size
            fakeHrp.CanCollide = not ZeroHub.Toggles.Noclip

            hum.PlatformStand = true
            hum:MoveTo(fakeHrp.Position + (fakeHum.MoveDirection * 50))

            if LocalPlayer.Character ~= fakeChar then
                LocalPlayer.Character = fakeChar
            end

            if Camera and not ZeroHub.Round.Respawning then
                Camera.CameraSubject = fakeHum
            end

            if fakeHrp.Position.Y <= -25 then
                fakeHrp.AssemblyLinearVelocity = Vector3.new(fakeHrp.AssemblyLinearVelocity.X, math.abs(fakeHrp.AssemblyLinearVelocity.Y) * 0.9 + 20, fakeHrp.AssemblyLinearVelocity.Z)
                fakeChar:PivotTo(fakeHrp.CFrame + Vector3.new(0, 10, 0))
            end

            local spoofOffset = (fakeHrp.CFrame.RightVector * ZeroHub.Values.PosSpoof.X) +
                                (fakeHrp.CFrame.UpVector * ZeroHub.Values.PosSpoof.Y) +
                                (fakeHrp.CFrame.LookVector * ZeroHub.Values.PosSpoof.Z)
            local spoofRot = CFrame.Angles(
                math.rad(ZeroHub.Values.RotSpoof.X),
                math.rad(ZeroHub.Values.RotSpoof.Y),
                math.rad(ZeroHub.Values.RotSpoof.Z)
            )
            char:PivotTo((fakeChar:GetPivot() + spoofOffset) * spoofRot)

            for _, bp in ipairs(char:GetChildren()) do
                if bp:IsA("BasePart") then
                    bp.CanCollide = false
                    bp.AssemblyLinearVelocity = Vector3.new(
                        math.clamp(bp.AssemblyLinearVelocity.X, -1, 1),
                        3,
                        math.clamp(bp.AssemblyLinearVelocity.Z, -1, 1)
                    )
                end
            end
        else
            if LocalPlayer.Character == fakeChar then
                char:PivotTo(fakeChar:GetPivot())
                LocalPlayer.Character = char
                hum.PlatformStand = false
                if Camera then Camera.CameraSubject = hum end
                fakeChar.Parent = nil
            else
                fakeChar:PivotTo(char:GetPivot())
                if fakeChar.Parent then fakeChar.Parent = nil end
            end

            if hrp.AssemblyLinearVelocity.Y < -55 then
                local ray = Workspace:Raycast(hrp.Position, Vector3.new(0, -18, 0))
                if ray then
                    hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -10, hrp.AssemblyLinearVelocity.Z)
                end
            end
        end
    end

    if char and hrp and not ZeroHub.Round.Respawning then
        local currentPiv = char:GetPivot()
        if LastPivot and (currentPiv.Position - LastPivot.Position).Magnitude >= 120 and ZeroHub.Toggles.AntiTeleport then
            char:PivotTo(LastPivot)
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        else
            LastPivot = currentPiv
        end
    end

    if ZeroHub.Toggles.AntiFling or ZeroHub.Toggles.NoPlayerCollision then
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= LocalPlayer and other.Character then
                for _, part in ipairs(other.Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        if ZeroHub.Toggles.AntiFling then
                            part.AssemblyLinearVelocity = Vector3.zero
                            part.AssemblyAngularVelocity = Vector3.zero
                        end
                        if ZeroHub.Toggles.NoPlayerCollision then
                            part.CanCollide = false
                        end
                    end
                end
            end
        end
    end

    local foundDisaster = "None"
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("SurvivalTag") then
            local tagVal = p.Character.SurvivalTag.Value
            if tagVal and tagVal ~= "" then
                foundDisaster = tagVal
                break
            end
        end
    end
    ZeroHub.Round.Disaster = foundDisaster

    if ZeroHub.Round.PrevDisaster ~= ZeroHub.Round.Disaster then
        if ZeroHub.Round.Disaster ~= "None" then
            ZeroHub.Round.PrevDisaster = ZeroHub.Round.Disaster
            if ZeroHub.Toggles.ChatAnnounce then
                announceDisaster(ZeroHub.Round.Disaster .. "!")
            end
        else
            if ZeroHub.Toggles.AutoReset and hum and hum.Health < 99 and not ZeroHub.Round.Respawning then
                hum.Health = -100
            end
            ZeroHub.Round.PrevDisaster = "None"
            ZeroHub.Round.Warning = "None"
        end
        updateHUDText()
    end

    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        local bGui = pGui:FindFirstChild("BlizzardGui")
        if bGui then bGui.Enabled = not ZeroHub.Toggles.ClearBlizzardUI end
        local sGui = pGui:FindFirstChild("SandStormGui")
        if sGui then sGui.Enabled = not ZeroHub.Toggles.ClearSandstormUI end
    end

    local trackChar = (ZeroHub.Toggles.Bypass and fakeChar.Parent and fakeChar) or char
    if trackChar and ZeroHub.Toggles.PushAura then
        pushAura.Size = Vector3.new(ZeroHub.Values.PushRadius, ZeroHub.Values.PushRadius, ZeroHub.Values.PushRadius)
        pushAura:PivotTo(trackChar:GetPivot())
        local trackHRP = (ZeroHub.Toggles.Bypass and fakeHrp) or hrp
        if trackHRP then
            pushAura.AssemblyLinearVelocity = trackHRP.AssemblyLinearVelocity
        end

        local centerPos = trackChar:GetPivot().Position
        for i = #pushInsideParts, 1, -1 do
            local part = pushInsideParts[i]
            if part and part.Parent and not part.Anchored and not part:IsGrounded() then
                local partPos = part:GetPivot().Position
                local dist = (centerPos - partPos).Magnitude
                if dist <= ZeroHub.Values.PushRadius / 2 then
                    local pushDir = CFrame.lookAt(centerPos, partPos).LookVector
                    part.AssemblyLinearVelocity = part.AssemblyLinearVelocity + (pushDir * ZeroHub.Values.PushPower)
                end
            else
                table.remove(pushInsideParts, i)
            end
        end
    end

    if trackChar and ZeroHub.Toggles.TornadoEnabled then
        local center = Tornado.TargetLocation or trackChar:GetPivot().Position
        local i = 1
        while i <= #Tornado.PartList do
            local part = Tornado.PartList[i]
            if part and part.Parent and part:IsDescendantOf(Workspace) and not part.Anchored then
                i = i + 1
                if not part:IsGrounded() then
                    part.CanCollide = false
                    Tornado.RotationPowers[part] = Tornado.RotationPowers[part] or Vector3.new(
                        math.random(-2500, 2500),
                        math.random(-2500, 2500),
                        math.random(-2500, 2500)
                    )

                    if not Tornado.TargetLocation then
                        local layer = math.min(math.floor((part.Size.Magnitude / 15) * ZeroHub.Values.TornadoLayers), ZeroHub.Values.TornadoLayers) - 1
                        if ZeroHub.Toggles.TornadoReverse then
                            layer = ZeroHub.Values.TornadoLayers - layer + 1
                        end

                        local pos = part.Position
                        local dist = (Vector3.new(pos.X, center.Y, pos.Z) - center).Magnitude
                        local newAngle = math.atan2(pos.Z - center.Z, pos.X - center.X) + math.rad(ZeroHub.Values.TornadoSpeed)

                        local orbitRadius = math.min(ZeroHub.Values.TornadoRadius, dist) * math.max(layer * ZeroHub.Values.TornadoLayerModifier, 1)
                        local targetPos = Vector3.new(
                            center.X + math.cos(newAngle) * orbitRadius,
                            center.Y + math.abs(math.sin(pos.Y - center.Y + (layer * ZeroHub.Values.TornadoHeightModifier))),
                            center.Z + math.sin(newAngle) * orbitRadius
                        )
                        part.AssemblyLinearVelocity = (targetPos - part.Position).Unit * ((ZeroHub.Values.TornadoSpeed * ZeroHub.Values.TornadoRadius) * (math.max(layer, 2) / 2))
                    else
                        part.AssemblyLinearVelocity = CFrame.lookAt(part.Position, Tornado.TargetLocation).LookVector * (ZeroHub.Values.TornadoSpeed * 10)
                    end

                    part.AssemblyAngularVelocity = part.AssemblyAngularVelocity + (Tornado.RotationPowers[part] / 100)
                end
            else
                table.remove(Tornado.PartList, i)
            end
        end
    end

    applyPhysicsClaim()
end)

task.spawn(function()
    local island = Workspace:WaitForChild("Island", 10)
    if island then
        for _, part in ipairs(island:GetChildren()) do
            if part:IsA("BasePart") then
                part.Changed:Connect(function()
                    if ZeroHub.Toggles.AntiEarthquake then
                        part.AssemblyLinearVelocity = Vector3.zero
                        part.AssemblyAngularVelocity = Vector3.zero
                    end
                end)
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.02) do
        if ZeroHub.Toggles.Bypass and ZeroHub.Values.RotSpoofSpeed ~= Vector3.zero then
            local current = ZeroHub.Values.RotSpoof
            local speed = ZeroHub.Values.RotSpoofSpeed
            ZeroHub.Values.RotSpoof = Vector3.new(
                (current.X + speed.X) % 360,
                (current.Y + speed.Y) % 360,
                (current.Z + speed.Z) % 360
            )
        end
    end
end)

local Tabs = {
    Home = Window:Tab({ Title = "主页", Icon = "home" }),
    Character = Window:Tab({ Title = "角色", Icon = "user" }),
    World = Window:Tab({ Title = "世界", Icon = "globe" }),
    Disaster = Window:Tab({ Title = "灾害", Icon = "cloud-lightning" }),
    Auras = Window:Tab({ Title = "特效", Icon = "zap" }),
    Teleports = Window:Tab({ Title = "传送", Icon = "map-pin" }),
    Settings = Window:Tab({ Title = "设置", Icon = "settings" }),
}

local function selectHome()
    pcall(function()
        if Tabs.Home and Tabs.Home.Select then
            Tabs.Home:Select()
        elseif Window and Window.Navigate then
            Window:Navigate("Home")
        end
    end)
end
selectHome()

Tabs.Home:Button({
    Title = "复制 Discord 链接",
    Desc = "把邀请链接复制到剪贴板",
    Callback = function()
        local clip = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set)
        if clip then
            pcall(clip, "https://join.zerohub.cc/")
            notify("Discord", "已复制邀请链接")
        else
            notify("剪贴板", "当前执行器不支持剪贴板")
        end
    end
})

Tabs.Home:Section({ Title = "实时状态" })

local StatusCard = Tabs.Home:Paragraph({
    Title = "游戏与服务器信息",
    Desc = "正在加载本局统计..."
})

task.spawn(function()
    while task.wait(1.5) do
        if not Window or Window.Destroyed then break end
        local ping = 0
        pcall(function()
            ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString():match("%d+") or 0)
        end)
        local fps = math.floor(Workspace:GetRealPhysicsFPS())
        local totalPlrs = #Players:GetPlayers()
        local activeDisaster = ZeroHub.Round.Disaster ~= "None" and ZeroHub.Round.Disaster or "Intermission / None"
        local activeWarning = ZeroHub.Round.Warning ~= "None" and ZeroHub.Round.Warning or "None"
        local activeMap = ZeroHub.Round.Map or "None"

        StatusCard:SetDesc(string.format(
            "灾害：%s\n预警：%s\n地图：%s\n玩家：%d/32  |  延迟：%d ms  |  帧率：%d",
            activeDisaster,
            activeWarning,
            activeMap,
            totalPlrs,
            ping,
            fps
        ))
    end
end)

Tabs.Home:Section({ Title = "快捷操作" })

Tabs.Home:Button({
    Title = "传送到主岛",
    Desc = "直接传送到主生存岛",
    Callback = function()
        teleportTo(CFrame.new(-125, 50, 0))
        notify("传送", "已传送到主岛")
    end
})

Tabs.Home:Button({
    Title = "传送到大厅",
    Desc = "安全传送回出生塔楼",
    Callback = function()
        teleportTo(CFrame.new(-250, 200, 300))
        notify("传送", "已传送到大厅")
    end
})

Tabs.Home:Button({
    Title = "强制重生",
    Desc = "立即把角色重置回出生点",
    Callback = function()
        local hum = getRealHum()
        if hum then hum.Health = -100 end
    end
})


------------------------------------------------------------------ 飞行
local FlyCtl = { bv = nil, bg = nil, hud = nil, up = false, down = false }

local function flyDestroyHud()
    if FlyCtl.hud then
        pcall(function() FlyCtl.hud:Destroy() end)
        FlyCtl.hud = nil
    end
end

local function stopFly()
    if FlyCtl.bv then pcall(function() FlyCtl.bv:Destroy() end) FlyCtl.bv = nil end
    if FlyCtl.bg then pcall(function() FlyCtl.bg:Destroy() end) FlyCtl.bg = nil end
    FlyCtl.up = false
    FlyCtl.down = false
    flyDestroyHud()
end

local function flyPad(parent, text, yOffset)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 58, 0, 58)
    b.Position = UDim2.new(1, -70, 1, yOffset)
    b.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
    b.BackgroundTransparency = 0.12
    b.Text = text
    b.TextColor3 = Color3.fromRGB(150, 220, 255)
    b.TextSize = 22
    b.Font = Enum.Font.GothamBold
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = b
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(70, 140, 200)
    s.Transparency = 0.45
    s.Parent = b
    return b
end

local function buildFlyPad()
    flyDestroyHud()
    local target = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "ZeroHub_FlyPad"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999998
    sg.Parent = target
    table.insert(ZeroHub.CreatedInstances, sg)
    FlyCtl.hud = sg

    local function hold(btn, key)
        btn.MouseButton1Down:Connect(function() FlyCtl[key] = true end)
        btn.MouseButton1Up:Connect(function() FlyCtl[key] = false end)
        btn.MouseLeave:Connect(function() FlyCtl[key] = false end)
        btn.MouseButton1Click:Connect(function() FlyCtl[key] = false end)
    end

    hold(flyPad(sg, "▲", -156), "up")
    hold(flyPad(sg, "▼", -90), "down")
end

local function startFly()
    local hrp = getRealHRP()
    local hum = getRealHum()
    if not (hrp and hum) then return end
    if FlyCtl.bv and FlyCtl.bv.Parent == hrp then return end

    stopFly()

    local bg = Instance.new("BodyGyro")
    bg.Name = "ZeroHub_FlyGyro"
    bg.P = 9e4
    bg.D = 500
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp
    FlyCtl.bg = bg

    local bv = Instance.new("BodyVelocity")
    bv.Name = "ZeroHub_FlyVelocity"
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp
    FlyCtl.bv = bv

    buildFlyPad()
end

ZeroHub.Connections.FlyLoop = RunService.RenderStepped:Connect(function()
    if not ZeroHub.Toggles.Fly then
        if FlyCtl.bv or FlyCtl.hud then stopFly() end
        return
    end

    local hrp = getRealHRP()
    local hum = getRealHum()
    if not (hrp and hum) then return end

    -- 重生后 BodyMover 会随角色销毁，自动重建
    if not FlyCtl.bv or FlyCtl.bv.Parent ~= hrp then
        startFly()
        hrp = getRealHRP()
        if not (hrp and FlyCtl.bv) then return end
    end

    local speed = ZeroHub.Values.FlySpeed
    local dir = hum.MoveDirection
    local vel = dir.Magnitude > 0 and dir.Unit * speed or Vector3.zero

    local vert = 0
    if FlyCtl.up or UserInputService:IsKeyDown(Enum.KeyCode.Space) then vert = vert + 1 end
    if FlyCtl.down or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vert = vert - 1 end
    vel = vel + Vector3.new(0, vert * speed, 0)

    FlyCtl.bv.Velocity = vel

    -- 朝向跟随镜头，位置跟随角色，不直接改摄像机
    if FlyCtl.bg and FlyCtl.bg.Parent == hrp then
        local cam = Workspace.CurrentCamera
        local rot = cam and cam.CFrame.Rotation or hrp.CFrame.Rotation
        FlyCtl.bg.CFrame = CFrame.new(hrp.Position) * rot
    end
end)

Tabs.Character:Section({ Title = "移动" })

Tabs.Character:Slider({
    Title = "移动速度",
    Desc = "调整角色行走速度",
    Value = { Min = 16, Max = 250, Default = 16 },
    Callback = function(val)
        ZeroHub.Values.WalkSpeed = val
        local hum = getRealHum()
        if hum then hum.WalkSpeed = val end
        if fakeHum then fakeHum.WalkSpeed = val end
    end
})

Tabs.Character:Slider({
    Title = "跳跃力",
    Desc = "调整角色跳跃力",
    Value = { Min = 50, Max = 375, Default = 50 },
    Callback = function(val)
        ZeroHub.Values.JumpPower = val
        local hum = getRealHum()
        if hum then hum.JumpPower = val end
        if fakeHum then fakeHum.JumpPower = val end
    end
})

Tabs.Character:Toggle({
    Title = "穿墙",
    Desc = "可以穿过墙壁和障碍物",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.Noclip = state
    end
})

Tabs.Character:Toggle({
    Title = "无限跳跃",
    Desc = "可以在空中连续跳跃",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.InfJump = state
        if state then
            ZeroHub.Connections.InfJump = UserInputService.JumpRequest:Connect(function()
                if ZeroHub.Toggles.InfJump then
                    local hum = (ZeroHub.Toggles.Bypass and fakeHum) or getRealHum()
                    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end
            end)
        else
            if ZeroHub.Connections.InfJump then
                ZeroHub.Connections.InfJump:Disconnect()
                ZeroHub.Connections.InfJump = nil
            end
        end
    end
})

Tabs.Character:Toggle({
    Title = "飞行",
    Desc = "开启后可自由飞行，摇杆控制平移，右下角按钮控制升降",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.Fly = state
        if state then
            startFly()
        else
            stopFly()
        end
        notify("飞行", state and "飞行已开启" or "飞行已关闭")
    end
})

Tabs.Character:Slider({
    Title = "飞行速度",
    Desc = "调整飞行时的移动速度",
    Value = { Min = 10, Max = 200, Default = 60 },
    Callback = function(val)
        ZeroHub.Values.FlySpeed = val
    end
})

Tabs.Character:Section({ Title = "防御与安全" })

Tabs.Character:Toggle({
    Title = "无敌模式",
    Desc = "角色免疫灾害、危险物与坠落伤害",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.Godmode = state
        if state then
            task.spawn(enableGodmode)
            notify("无敌", "无敌已开启")
        else
            local hum = getRealHum()
            if hum then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                    hum.BreakJointsOnDeath = true
                end)
            end
            notify("无敌", "无敌已关闭（下次重生后复位）")
        end
    end
})

Tabs.Character:Toggle({
    Title = "防甩飞",
    Desc = "防止其他玩家推动或甩飞你",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.AntiFling = state
    end
})

Tabs.Character:Toggle({
    Title = "玩家碰撞",
    Desc = "穿透其他玩家，消除碰撞",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.NoPlayerCollision = state
    end
})

Tabs.Character:Toggle({
    Title = "水上行走",
    Desc = "可在水面与上涨的洪水上行走",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.WaterWalk = state
        if waterPlatform then
            waterPlatform.CanCollide = state
        end
    end
})

Tabs.Character:Toggle({
    Title = "自动重生",
    Desc = "回合结束若受伤则自动重置角色",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.AutoReset = state
    end
})

Tabs.Character:Toggle({
    Title = "防掉出地图",
    Desc = "防止掉出地图导致的死亡判定",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.AntiVoid = state
    end
})

Tabs.Character:Section({ Title = "绕过与伪装" })

Tabs.Character:Toggle({
    Title = "速度与坠落绕过",
    Desc = "双角色控制，绕过速度限制与坠落伤害",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.Bypass = state
        local char = getRealChar()
        local hrp = getRealHRP()
        local hum = getRealHum()
        if state then
            if char and hrp then
                fakeHrp.CFrame = hrp.CFrame
                fakeChar.Parent = Workspace
                fakeHum.WalkSpeed = ZeroHub.Values.WalkSpeed
                fakeHum.JumpPower = ZeroHub.Values.JumpPower
                fakeHrp.CanCollide = not ZeroHub.Toggles.Noclip
                LocalPlayer.Character = fakeChar
                if Camera then Camera.CameraSubject = fakeHum end
                if hum then hum.PlatformStand = true end
            end
        else
            if LocalPlayer.Character == fakeChar and char then
                char:PivotTo(fakeChar:GetPivot())
                LocalPlayer.Character = char
                if hum then hum.PlatformStand = false end
                if Camera and hum then Camera.CameraSubject = hum end
                fakeChar.Parent = nil
            end
        end
    end
})

Tabs.Character:Input({
    Title = "位置偏移",
    Desc = "绕过状态下应用的坐标偏移（X, Y, Z）",
    Placeholder = "0, 0, 0",
    Value = "0, 0, 0",
    Callback = function(txt)
        local s = txt:gsub(";", ","):gsub(" ", ""):split(",")
        local x, y, z = tonumber(s[1]) or 0, tonumber(s[2]) or 0, tonumber(s[3]) or 0
        ZeroHub.Values.PosSpoof = Vector3.new(x, y, z)
    end
})

Tabs.Character:Input({
    Title = "旋转偏移",
    Desc = "绕过状态下应用的俯仰/偏航/翻滚角度",
    Placeholder = "0, 0, 0",
    Value = "0, 0, 0",
    Callback = function(txt)
        local s = txt:gsub(";", ","):gsub(" ", ""):split(",")
        local x, y, z = tonumber(s[1]) or 0, tonumber(s[2]) or 0, tonumber(s[3]) or 0
        ZeroHub.Values.RotSpoof = Vector3.new(x, y, z)
    end
})

Tabs.Character:Input({
    Title = "旋转速度",
    Desc = "持续旋转速度向量",
    Placeholder = "0, 0, 0",
    Value = "0, 0, 0",
    Callback = function(txt)
        local s = txt:gsub(";", ","):gsub(" ", ""):split(",")
        local x, y, z = tonumber(s[1]) or 0, tonumber(s[2]) or 0, tonumber(s[3]) or 0
        ZeroHub.Values.RotSpoofSpeed = Vector3.new(x, y, z)
    end
})

Tabs.Character:Toggle({
    Title = "防强制传送",
    Desc = "锁定位置，抵抗服务器强制传送",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.AntiTeleport = state
    end
})

Tabs.World:Section({ Title = "重力修改" })

local GravSlider = Tabs.World:Slider({
    Title = "重力",
    Desc = "自定义场景重力",
    Value = { Min = 0, Max = 5500, Default = 196 },
    Callback = function(val)
        ZeroHub.Values.Gravity = tonumber(val) or 196.2
        applyGravity()
    end
})

local GRAV_PRESETS = {
    ["正常 [196]"] = 196.2,
    ["气球 [75]"] = 75,
    ["天王星 [175]"] = 175,
    ["海王星 [225]"] = 225,
    ["月球 [30]"] = 30,
    ["土星 [210]"] = 210,
    ["木星 [495]"] = 495,
    ["金星 [180]"] = 180,
    ["火星 [75]"] = 75,
    ["太阳 [5488]"] = 5488,
    ["零重力 [0]"] = 0,
    ["低重力 [10]"] = 10,
    ["超低重力 [3]"] = 3,
}

local gravOrder = {
    "正常 [196]", "零重力 [0]", "超低重力 [3]", "低重力 [10]", "月球 [30]",
    "气球 [75]", "火星 [75]", "天王星 [175]", "金星 [180]", "土星 [210]",
    "海王星 [225]", "木星 [495]", "太阳 [5488]"
}

Tabs.World:Dropdown({
    Title = "重力预设",
    Values = gravOrder,
    Value = "正常 [196]",
    Callback = function(name)
        local val = GRAV_PRESETS[name]
        if val then
            ZeroHub.Values.Gravity = val
            applyGravity()
            pcall(function()
                if GravSlider.Set then GravSlider:Set(math.floor(val)) end
            end)
            notify("重力", "已应用预设：" .. name)
        end
    end
})

Tabs.World:Button({
    Title = "恢复默认重力",
    Desc = "恢复 Roblox 默认重力（196.2）",
    Callback = function()
        ZeroHub.Values.Gravity = 196.2
        applyGravity()
        pcall(function()
            if GravSlider.Set then GravSlider:Set(196) end
        end)
        notify("重力", "已恢复默认重力（196.2）")
    end
})

Tabs.World:Toggle({
    Title = "修正气球重力",
    Desc = "拿绿色气球时自动套用正确的低重力（0.306 倍）",
    Value = true,
    Callback = function(state)
        ZeroHub.Toggles.FixBalloon = state
        applyGravity()
    end
})

Tabs.World:Section({ Title = "环境" })

Tabs.World:Toggle({
    Title = "岛屿碰撞",
    Desc = "让崖壁岩石变成实体，可以从岛下行走",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.IslandCollisions = state
        local island = Workspace:FindFirstChild("Island")
        if island then
            for _, part in ipairs(island:GetChildren()) do
                if part:IsA("BasePart") and part.Name == "LowerRocks" then
                    part.CanCollide = state
                end
            end
        end
    end
})

Tabs.World:Toggle({
    Title = "防地震",
    Desc = "抵消地震时的地面晃动",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.AntiEarthquake = state
    end
})

Tabs.World:Toggle({
    Title = "去除雾气",
    Desc = "清除大气雾，视野拉到最远",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.NoFog = state
        if not state then
            Lighting.FogEnd = 1000
            Lighting.FogStart = 0
        end
    end
})

Tabs.World:Toggle({
    Title = "去除云层",
    Desc = "隐藏风暴与灾害云层",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.RemoveClouds = state
    end
})

Tabs.Disaster:Section({ Title = "灾害提示" })

Tabs.Disaster:Toggle({
    Title = "屏幕灾害显示",
    Desc = "在屏幕 HUD 上显示当前灾害",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.ShowDisaster = state
        updateHUDText()
    end
})

Tabs.Disaster:Toggle({
    Title = "屏幕预警显示",
    Desc = "在 HUD 上显示即将到来的灾害预警",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.ShowWarning = state
        updateHUDText()
    end
})

Tabs.Disaster:Dropdown({
    Title = "HUD 位置",
    Values = { "左", "右", "上", "下" },
    Value = "左",
    Callback = function(pos)
        ZeroHub.Values.DisplaySide = pos
        updateHUDText()
    end
})

Tabs.Disaster:Toggle({
    Title = "聊天播报",
    Desc = "把检测到的灾害播报到服务器聊天",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.ChatAnnounce = state
    end
})

Tabs.Disaster:Section({ Title = "画面清理" })

Tabs.Disaster:Toggle({
    Title = "清除暴风雪界面",
    Desc = "移除冰冻时的屏幕边缘特效",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.ClearBlizzardUI = state
    end
})

Tabs.Disaster:Toggle({
    Title = "清除沙尘暴界面",
    Desc = "移除沙尘暴的刺眼遮罩",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.ClearSandstormUI = state
    end
})

Tabs.Auras:Section({ Title = "零件龙卷风" })

Tabs.Auras:Toggle({
    Title = "启用龙卷风",
    Desc = "让未锚定的岛屿零件绕角色旋转",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.TornadoEnabled = state
        if state then
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("BasePart") then
                    addTornadoPart(v)
                end
            end
        else
            for part, oldCan in pairs(Tornado.OldCollisions) do
                if part and part.Parent then
                    part.CanCollide = oldCan
                end
            end
            table.clear(Tornado.PartList)
            table.clear(Tornado.OldCollisions)
        end
    end
})

Tabs.Auras:Slider({
    Title = "旋转速度",
    Desc = "龙卷风环绕速度倍数",
    Step = 0.5,
    Value = { Min = 0, Max = 100, Default = 10 },
    Callback = function(val)
        ZeroHub.Values.TornadoSpeed = val
    end
})

Tabs.Auras:Slider({
    Title = "环绕半径",
    Desc = "距角色中心的最大距离",
    Step = 1,
    Value = { Min = 10, Max = 100, Default = 25 },
    Callback = function(val)
        ZeroHub.Values.TornadoRadius = val
    end
})

Tabs.Auras:Slider({
    Title = "环绕层数",
    Desc = "旋转零件的同心底层数",
    Step = 1,
    Value = { Min = 1, Max = 25, Default = 5 },
    Callback = function(val)
        ZeroHub.Values.TornadoLayers = val
    end
})

Tabs.Auras:Slider({
    Title = "层间距",
    Desc = "每层的径向扩散倍数",
    Step = 0.05,
    Value = { Min = 0.05, Max = 10, Default = 1.05 },
    Callback = function(val)
        ZeroHub.Values.TornadoLayerModifier = val
    end
})

Tabs.Auras:Slider({
    Title = "层高度",
    Desc = "层与层之间的垂直高度差",
    Step = 0.1,
    Value = { Min = 0, Max = 25, Default = 2 },
    Callback = function(val)
        ZeroHub.Values.TornadoHeightModifier = val
    end
})

Tabs.Auras:Toggle({
    Title = "反转层顺序",
    Desc = "反转内层/外层的分布",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.TornadoReverse = state
    end
})

Tabs.Auras:Toggle({
    Title = "双击定位目标",
    Desc = "双击任意位置，把龙卷风环绕中心定在那里",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.ClickTarget = state
        Tornado.TargetLocation = nil
    end
})

Tabs.Auras:Section({ Title = "推斥光环" })

Tabs.Auras:Toggle({
    Title = "启用推斥光环",
    Desc = "把未锚定零件从角色周围弹开",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.PushAura = state
        if pushAura then
            pushAura.Transparency = state and 0.65 or 1
        end
    end
})

Tabs.Auras:Slider({
    Title = "推斥半径",
    Desc = "防护力场球的大小",
    Step = 1,
    Value = { Min = 5, Max = 100, Default = 25 },
    Callback = function(val)
        ZeroHub.Values.PushRadius = val
    end
})

Tabs.Auras:Slider({
    Title = "推斥力度",
    Desc = "施加到迎面零件的冲量速度",
    Step = 1,
    Value = { Min = 1, Max = 250, Default = 10 },
    Callback = function(val)
        ZeroHub.Values.PushPower = val
    end
})

Tabs.Auras:Section({ Title = "物理所有权" })

Tabs.Auras:Toggle({
    Title = "夺取物理控制",
    Desc = "把模拟半径开到最大，夺取未锚定零件的物理控制",
    Value = false,
    Callback = function(state)
        ZeroHub.Toggles.ClaimPhysics = state
        if not state then
            settings().Physics.AllowSleep = true
            LocalPlayer.ReplicationFocus = nil
        end
    end
})

Tabs.Teleports:Section({ Title = "目的地" })

local TELEPORT_LOCATIONS = {
    ["主岛（游戏内）"] = CFrame.new(-125, 50, 0),
    ["塔楼大厅"] = CFrame.new(-250, 200, 300),
    ["火箭发射架"] = CFrame.new(-5, 115, 25),
    ["安全空中平台"] = CFrame.new(-125, 140, 0),
    ["高空气球架"] = CFrame.new(-5, 80, 25),
}

local tpNames = {}
for name in pairs(TELEPORT_LOCATIONS) do table.insert(tpNames, name) end
table.sort(tpNames)

local selectedTP = tpNames[1]
Tabs.Teleports:Dropdown({
    Title = "选择目的地",
    Values = tpNames,
    Value = selectedTP,
    Callback = function(val)
        selectedTP = val
    end
})

Tabs.Teleports:Button({
    Title = "传送到目的地",
    Desc = "把角色安全传送到所选地点",
    Callback = function()
        local cf = TELEPORT_LOCATIONS[selectedTP]
        if cf then
            teleportTo(cf)
            notify("传送", "已传送到 " .. selectedTP)
        end
    end
})

Tabs.Teleports:Section({ Title = "快速传送" })

Tabs.Teleports:Button({
    Title = "主岛（游戏内）",
    Desc = "立刻传送到主岛",
    Callback = function()
        teleportTo(CFrame.new(-125, 50, 0))
        notify("传送", "已传送到主岛")
    end
})

Tabs.Teleports:Button({
    Title = "塔楼大厅",
    Desc = "立刻传送到大厅出生塔",
    Callback = function()
        teleportTo(CFrame.new(-250, 200, 300))
        notify("传送", "已传送到大厅")
    end
})

Tabs.Teleports:Button({
    Title = "火箭发射架",
    Desc = "立刻传送到发射火箭",
    Callback = function()
        teleportTo(CFrame.new(-5, 115, 25))
        notify("传送", "已传送到火箭")
    end
})

Tabs.Teleports:Button({
    Title = "安全空中平台",
    Desc = "立刻传送到灾害上方的高空",
    Callback = function()
        teleportTo(CFrame.new(-125, 140, 0))
        notify("传送", "已传送到空中平台")
    end
})

Tabs.Settings:Section({ Title = "界面主题" })

Tabs.Settings:Dropdown({
    Title = "主题",
    Values = { "Default", "Rose", "Ember", "Amethyst", "Cobalt", "Frost" },
    Value = "Default",
    Callback = function(theme)
        pcall(function()
            if Window and Window.ChangeTheme then
                Window:ChangeTheme(theme)
            end
            notify("主题", "主题已切换为 " .. theme)
        end)
    end
})

Tabs.Settings:Toggle({
    Title = "毛玻璃模糊",
    Desc = "玻璃背景模糊效果",
    Value = false,
    Callback = function(state)
        -- Managed natively in Rayfield Gen2
    end
})

Tabs.Settings:Section({ Title = "脚本会话" })

local function unloadScript()
    pcall(stopFly)
    for _, conn in pairs(ZeroHub.Connections) do
        pcall(function() conn:Disconnect() end)
    end

    for _, inst in ipairs(ZeroHub.CreatedInstances) do
        pcall(function() inst:Destroy() end)
    end

    pcall(function()
        if LocalPlayer.Character == fakeChar then
            LocalPlayer.Character = realCharacter
            if realHum then realHum.PlatformStand = false end
            if Camera and realHum then Camera.CameraSubject = realHum end
        end
    end)

    pcall(function()
        if realHum then
            realHum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            realHum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            realHum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            realHum.BreakJointsOnDeath = true
        end
    end)

    pcall(function()
        Workspace.Gravity = 196.2
        Workspace.FallenPartsDestroyHeight = -500
        Lighting.FogEnd = 1000
        Lighting.FogStart = 0
        settings().Physics.AllowSleep = true
        LocalPlayer.ReplicationFocus = nil
    end)

    pcall(function()
        local island = Workspace:FindFirstChild("Island")
        if island then
            for _, part in ipairs(island:GetChildren()) do
                if part:IsA("BasePart") and part.Name == "LowerRocks" then
                    part.CanCollide = false
                end
            end
        end
    end)

    pcall(function()
        if Window then
            if Window.Unload then
                Window:Unload()
            elseif Window.Destroy then
                Window:Destroy()
            end
        end
    end)
    getgenv()._ZeroHub = nil
end

ZeroHub.Unload = unloadScript

Tabs.Settings:Button({
    Title = "卸载 zerohub",
    Desc = "恢复角色、断开所有循环并关闭界面",
    Callback = function()
        unloadScript()
        notify("zerohub.cc", "已卸载")
    end
})

selectHome()
notify("zerohub.cc", "自然灾害模拟器脚本已加载！", 3)