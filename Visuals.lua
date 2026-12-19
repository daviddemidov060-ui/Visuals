-- [[ DELTA v4.6 | PART 1: CORE, RADAR & CAM CFG ]] --
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Camera, LocalPlayer = Workspace.CurrentCamera, Players.LocalPlayer

if getgenv().DV46_Cleanup then pcall(getgenv().DV46_Cleanup) end

getgenv().DV46 = {
    CFG = {
        Radar = { Enabled = true, Warn = 22, Danger = 11, Vel = 60, Rate = 0.08, SafeOnly = false },
        AntiSpin = { Enabled = true, VelTrigger = 140, Snap = 6, RestoreType = true },
        Colors = { Safe = Color3.fromRGB(160, 255, 220), Near = Color3.fromRGB(255, 210, 110), Alert = Color3.fromRGB(255, 110, 170) }
    },
    Settings = {
        ShaderMode = "Закат", BloomPreset = "Яркий", WeatherMode = "Искры",
        NeonAura = true, FloatingSparks = true, TornadoRing = true,
        CrystalChar = false, RainbowRGB = false, HighlightPlayers = true,
        HighlightProps = false, MotionBlur = true, DynamicFOV = true, ShowHUD = true,
        ThirdPerson = true, CameraDistance = 12, ChineseHat = true, HatRGB = true,
        Wings = true, JumpVortex = true, PvPDot = false, PvPClarity = false, PvPFOV = 95,
        PvPSafeMode = false, RadarAlert = true, AntiSpinCam = true
    },
    DefaultFOV = Camera.FieldOfView, DefaultMinZoom = LocalPlayer.CameraMinZoomDistance,
    DefaultMaxZoom = LocalPlayer.CameraMaxZoomDistance, DefaultCamMode = LocalPlayer.CameraMode,
    BaseFOV = 95, IsClosing = false, Minimized = false, WingPhase = 0, LastJump = 0,
    SavedMaterials = {}, SafeSaved = nil, Connections = {}
}
local D, S, CFG = getgenv().DV46, getgenv().DV46.Settings, getgenv().DV46.CFG
function D.Track(c) table.insert(D.Connections, c) return c end

local WP = Workspace:FindFirstChild("Delta_WeatherPart") or Instance.new("Part")
WP.Name, WP.Anchored, WP.CanCollide, WP.Transparency, WP.Size, WP.Parent = "Delta_WeatherPart", true, false, 1, Vector3.new(1, 1, 1), Workspace
local WE = WP:FindFirstChild("Delta_WeatherEmitter") or Instance.new("ParticleEmitter", WP)
WE.Name, WE.LockedToPart, D.WP = "Delta_WeatherEmitter", false, WP

function D.ApplyWeather(mode)
    WE.Enabled = (mode ~= "Выкл")
    if mode == "Снег" then
        WE.Texture, WE.LightEmission, WE.Size = "rbxassetid://241685484", 0.35, NumberSequence.new(0.45)
        WE.Color, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(235, 245, 255)), 70, Vector3.new(0, -6, 0)
    elseif mode == "Дождь" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 0.9
        WE.Color, WE.Size, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(110, 220, 255), Color3.fromRGB(210, 110, 255)), NumberSequence.new(0.25), 110, Vector3.new(0, -45, 0)
    elseif mode == "Искры" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 1
        WE.Color, WE.Size, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(0, 235, 255), Color3.fromRGB(255, 95, 210)), NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)}), 38, Vector3.new(0, 2.5, 0)
    end
end

function D.ApplyShaders(mode)
    for _, v in ipairs(Lighting:GetChildren()) do if v.Name:match("^Delta_") then v:Destroy() end end
    if mode == "Выкл" then Lighting.ClockTime, Lighting.Brightness = 14, 2 return end
    local bl, cc, at, sr = Instance.new("BloomEffect", Lighting), Instance.new("ColorCorrectionEffect", Lighting), Instance.new("Atmosphere", Lighting), Instance.new("SunRaysEffect", Lighting)
    bl.Name, cc.Name, at.Name, sr.Name = "Delta_Bloom", "Delta_Color", "Delta_Atmo", "Delta_SunRays"
    bl.Intensity = S.BloomPreset == "Мягкий" and 0.4 or S.BloomPreset == "Ультра" and 1.15 or 0.72
    bl.Size, bl.Threshold = S.BloomPreset == "Ультра" and 38 or 24, S.BloomPreset == "Мягкий" and 1.3 or 1.0
    Lighting.GlobalShadows, Lighting.ClockTime, Lighting.Brightness = true, (mode == "Киберпанк" and 0.5 or mode == "Космос" and 23.2 or 17.6), 2.1
    cc.Saturation, cc.Contrast, at.Density, at.Haze, sr.Intensity = 0.35, 0.14, 0.28, 1.5, 0.2
end

function D.UpdateBlur()
    local old = Lighting:FindFirstChild("Delta_DOF") if old then old:Destroy() end
    if S.MotionBlur then
        local dof = Instance.new("DepthOfFieldEffect", Lighting)
        dof.Name, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius = "Delta_DOF", 0.14, 48, 62
    end
end

function D.ApplyCamera()
    if S.ThirdPerson then
        LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance = Enum.CameraMode.Classic, S.CameraDistance
        LocalPlayer.CameraMaxZoomDistance = math.max(S.CameraDistance + 8, 25)
    else
        LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance = D.DefaultCamMode, D.DefaultMinZoom, D.DefaultMaxZoom
    end
end

function D.ApplyChineseHat(char)
    if not char then return end
    local old = char:FindFirstChild("Delta_ChineseHat") if old then old:Destroy() end
    if not S.ChineseHat then return end
    local head = char:WaitForChild("Head", 5) if not head then return end
    local hat = Instance.new("Part", char)
    hat.Name, hat.Size, hat.CanCollide, hat.Massless, hat.Material, hat.Color = "Delta_ChineseHat", Vector3.new(1, 1, 1), false, true, Enum.Material.Wood, Color3.fromRGB(225, 190, 125)
    local mesh = Instance.new("SpecialMesh", hat) mesh.MeshType, mesh.MeshId, mesh.Scale = Enum.MeshType.FileMesh, "rbxassetid://1033714", Vector3.new(2.2, 0.9, 2.2)
    local weld = Instance.new("Weld", hat) weld.Part0, weld.Part1, weld.C0 = head, hat, CFrame.new(0, 0.82, 0)
    local ring = Instance.new("Part", hat) ring.Name, ring.Shape, ring.Size, ring.CanCollide, ring.Massless, ring.Material, ring.Color = "Delta_HatRim", Enum.PartType.Cylinder, Vector3.new(0.08, 3.8, 3.8), false, true, Enum.Material.Neon, Color3.fromRGB(0, 225, 255)
    local rw = Instance.new("Weld", ring) rw.Part0, rw.Part1, rw.C0 = hat, ring, CFrame.new(0, -0.32, 0) * CFrame.Angles(0, 0, math.rad(90))
end

function D.GetNearestDist(root)
    local best = math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then local d = (hrp.Position - root.Position).Magnitude if d < best then best = d end end
        end
    end
    return best ~= math.huge and best or nil
end

function D.StepRadarAndCam(dt, badge, lbl, stroke)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then if badge then badge.Visible = false end return end
    local vel = root.AssemblyLinearVelocity.Magnitude
    local hum = char:FindFirstChildOfClass("Humanoid")
    local air = hum and (hum:GetState() == Enum.HumanoidStateType.Freefall or hum:GetState() == Enum.HumanoidStateType.Ragdoll)
    local show = CFG.Radar.SafeOnly and S.PvPSafeMode or (S.RadarAlert or S.PvPSafeMode)
    if badge and lbl and stroke then
        badge.Visible = show
        if show then
            local dist = D.GetNearestDist(root)
            local dtStr = dist and string.format("%.0f", dist) or "-"
            local col, txt = CFG.Colors.Safe, "ЧИСТО | " .. dtStr .. " ст."
            if air or vel >= CFG.Radar.Vel then col, txt = CFG.Colors.Alert, string.format("РЫВОК %.0f | %s ст.", vel, dtStr)
            elseif dist and dist <= CFG.Radar.Danger then col, txt = CFG.Colors.Alert, "В УПОР: " .. dtStr .. " ст."
            elseif dist and dist <= CFG.Radar.Warn then col, txt = CFG.Colors.Near, "РЯДОМ: " .. dtStr .. " ст." end
            lbl.Text, lbl.TextColor3, stroke.Color = txt, col, col
        end
    end
    if S.AntiSpinCam and CFG.AntiSpin.Enabled then
        if CFG.AntiSpin.RestoreType and Camera.CameraType ~= Enum.CameraType.Custom then Camera.CameraType = Enum.CameraType.Custom end
        if vel >= CFG.AntiSpin.VelTrigger then
            Camera.FieldOfView += (D.DefaultFOV - Camera.FieldOfView) * math.clamp(dt * CFG.AntiSpin.Snap, 0, 1)
        end
    end
end
-- [[ DELTA v4.6 | PART 2: WINGS, VORTEX, FX & ESP ]] --
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local D, S = getgenv().DV46, getgenv().DV46.Settings

local WingLayers = {
    { name = "Main",  dx = 1.9,  dy = 0.9,  dz = 0.78, sz = Vector3.new(3.8, 1.35, 0.14), yaw = -24, roll = 28,  tr = 0.22, col = Color3.fromRGB(0, 225, 255) },
    { name = "Mid",   dx = 1.55, dy = 0.35, dz = 0.86, sz = Vector3.new(3.0, 1.0,  0.12), yaw = -16, roll = 10,  tr = 0.32, col = Color3.fromRGB(155, 85, 255) },
    { name = "Inner", dx = 1.15, dy = -0.2, dz = 0.94, sz = Vector3.new(2.1, 0.72, 0.10), yaw = -8,  roll = -10, tr = 0.42, col = Color3.fromRGB(255, 105, 215) },
    { name = "Tip",   dx = 3.55, dy = 1.85, dz = 0.72, sz = Vector3.new(1.35, 0.42, 0.10), yaw = -32, roll = 46,  tr = 0.08, col = Color3.fromRGB(210, 250, 255) },
}

function D.ApplyWings(char)
    if not char then return end
    local old = char:FindFirstChild("Delta_Wings") if old then old:Destroy() end
    if not S.Wings then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    if not torso then return end
    local folder = Instance.new("Folder", char) folder.Name = "Delta_Wings"
    for _, side in ipairs({-1, 1}) do
        local pivot = Instance.new("Part", folder)
        pivot.Name, pivot.Size, pivot.Transparency, pivot.CanCollide, pivot.Massless = side == -1 and "Delta_WingPivotL" or "Delta_WingPivotR", Vector3.new(0.2, 0.2, 0.2), 1, false, true
        local rw = Instance.new("Weld", pivot) rw.Part0, rw.Part1, rw.C0 = torso, pivot, CFrame.new(side * 0.45, 0.45, 0.58)
        for _, L in ipairs(WingLayers) do
            local f = Instance.new("Part", pivot)
            f.Name = (side == -1 and "Delta_WingL_" or "Delta_WingR_") .. L.name
            f.Size, f.Color, f.Transparency = L.sz, L.col, L.tr
            f.Material = L.name == "Tip" and Enum.Material.Neon or Enum.Material.ForceField
            f.CanCollide, f.Massless, f.CastShadow = false, true, false
            Instance.new("SpecialMesh", f).MeshType = Enum.MeshType.Wedge
            local w = Instance.new("Weld", f) w.Part0, w.Part1 = pivot, f
            w.C0 = CFrame.new(side * L.dx, L.dy, L.dz - 0.58) * CFrame.Angles(0, math.rad(side * L.yaw), math.rad(side * L.roll))
        end
    end
end

function D.SpawnJumpVortex(char)
    if not S.JumpVortex or not char then return end
    local now = os.clock() if now - D.LastJump < 0.25 then return end D.LastJump = now
    local root = char:FindFirstChild("HumanoidRootPart") if not root then return end
    local base = root.Position - Vector3.new(0, 2.75, 0)
    local anchor = Instance.new("Part", Workspace)
    anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.Transparency, anchor.Size, anchor.CFrame = "Delta_VortexAnchor", true, false, 1, Vector3.new(1, 1, 1), CFrame.new(base)
    local swirl = Instance.new("ParticleEmitter", Instance.new("Attachment", anchor))
    swirl.Texture, swirl.LightEmission = "rbxassetid://243098098", 1
    swirl.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 235, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(185, 80, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 210))})
    swirl.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.5, 3.8), NumberSequenceKeypoint.new(1, 0)})
    swirl.Lifetime, swirl.Speed, swirl.RotSpeed = NumberRange.new(0.45, 0.7), NumberRange.new(1, 3), NumberRange.new(420, 680)
    swirl.EmissionDirection = Enum.NormalId.Top
    swirl:Emit(24)
    for i = 1, 2 do
        local ring = Instance.new("Part", Workspace)
        ring.Name, ring.Anchored, ring.CanCollide, ring.Shape, ring.Material = "Delta_VortexRing", true, false, Enum.PartType.Cylinder, Enum.Material.Neon
        ring.Color, ring.Transparency, ring.Size = i == 1 and Color3.fromRGB(0, 230, 255) or Color3.fromRGB(205, 95, 255), 0.25, Vector3.new(0.14, 2.0, 2.0)
        ring.CFrame = CFrame.new(base + Vector3.new(0, (i - 1) * 0.45, 0)) * CFrame.Angles(0, 0, math.rad(90))
        local dur, tgt = 0.35 + i * 0.12, i == 1 and 12.5 or 8.5
        TweenService:Create(ring, TweenInfo.new(dur, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Size = Vector3.new(0.03, tgt, tgt), Transparency = 1}):Play()
        Debris:AddItem(ring, dur + 0.08)
    end
    Debris:AddItem(anchor, 1.0)
end

function D.ApplyCrystal(char, enabled)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and not p.Name:match("^Delta_") then
            if enabled then
                D.SavedMaterials[p] = D.SavedMaterials[p] or {p.Material, p.Transparency}
                p.Material, p.Transparency = Enum.Material.Glass, math.clamp(D.SavedMaterials[p][2] + 0.22, 0.22, 0.75)
            elseif D.SavedMaterials[p] then p.Material, p.Transparency = D.SavedMaterials[p][1], D.SavedMaterials[p][2] end
        end
    end
end

function D.ApplyCharacterVisuals(char)
    local hrp = char and char:WaitForChild("HumanoidRootPart", 5) if not hrp then return end
    for _, o in ipairs(char:GetDescendants()) do if o.Name:match("^DeltaVis_") then o:Destroy() end end
    if S.NeonAura then
        local a0, a1 = Instance.new("Attachment", hrp), Instance.new("Attachment", hrp)
        a0.Name, a0.Position, a1.Name, a1.Position = "DeltaVis_A0", Vector3.new(0, 1.6, 0), "DeltaVis_A1", Vector3.new(0, -1.6, 0)
        local tr = Instance.new("Trail", hrp) tr.Name, tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.FaceCamera, tr.LightEmission = "DeltaVis_Trail", a0, a1, 0.7, true, 1
        local pl = Instance.new("PointLight", hrp) pl.Name, pl.Color, pl.Brightness, pl.Range = "DeltaVis_Light", Color3.fromRGB(120, 200, 255), S.PvPClarity and 1.1 or 2.8, S.PvPClarity and 9 or 17
    end
    if S.FloatingSparks then
        local pe = Instance.new("ParticleEmitter", hrp) pe.Name, pe.Texture, pe.LightEmission, pe.Rate = "DeltaVis_Sparks", "rbxassetid://243660364", 1, 22
        pe.Size, pe.Speed, pe.SpreadAngle = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(1, 0)}), NumberRange.new(2, 5.5), Vector2.new(360, 360)
    end
    if S.TornadoRing then
        local ring = Instance.new("Part", char) ring.Name, ring.Size, ring.Transparency, ring.CanCollide, ring.Massless, ring.CFrame = "DeltaVis_Tornado", Vector3.new(6, 0.15, 6), 1, false, true, hrp.CFrame * CFrame.new(0, -2.5, 0)
        local w = Instance.new("WeldConstraint", ring) w.Part0, w.Part1 = hrp, ring
        local vx = Instance.new("ParticleEmitter", Instance.new("Attachment", ring)) vx.Name, vx.Texture, vx.LightEmission, vx.Rate = "DeltaVis_Vortex", "rbxassetid://243098098", 1, 30
        vx.Size, vx.RotSpeed, vx.SpreadAngle = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 2.3)}), NumberRange.new(140, 280), Vector2.new(360, 20)
    end
    D.ApplyCrystal(char, S.CrystalChar) D.ApplyChineseHat(char) D.ApplyWings(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local last = hum:GetState()
        D.Track(hum.StateChanged:Connect(function(_, ns)
            if ns == Enum.HumanoidStateType.Jumping or (last == Enum.HumanoidStateType.Running and ns == Enum.HumanoidStateType.Freefall) then D.SpawnJumpVortex(char) end
            last = ns
        end))
    end
end

function D.UpdateHighlights()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = plr.Character:FindFirstChild("DeltaVis_HL")
            if S.HighlightPlayers and not hl then hl = Instance.new("Highlight", plr.Character) hl.Name, hl.FillTransparency, hl.OutlineTransparency = "DeltaVis_HL", 0.8, 0.15
            elseif not S.HighlightPlayers and hl then hl:Destroy() end
        end
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart") and not Players:GetPlayerFromCharacter(obj) then
            local hl = obj:FindFirstChild("DeltaVis_PropHL")
            local pn = obj.Parent and obj.Parent.Name:lower() or ""
            local isProp = pn:find("toy") or pn:find("prop") or obj.Name:lower():find("box")
            if S.HighlightProps and isProp and not hl then hl = Instance.new("Highlight", obj) hl.Name, hl.FillTransparency, hl.OutlineTransparency = "DeltaVis_PropHL", 0.88, 0.25
            elseif (not S.HighlightProps or not isProp) and hl then hl:Destroy() end
        end
    end
end
-- [[ DELTA v4.6 | PART 3: UI, SAFE MODE & LOOP ]] --
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Camera, LocalPlayer = Workspace.CurrentCamera, Players.LocalPlayer
local D, S, CFG = getgenv().DV46, getgenv().DV46.Settings, getgenv().DV46.CFG

local GuiParent = LocalPlayer:WaitForChild("PlayerGui")
if GuiParent:FindFirstChild("DeltaVisualsUI") then GuiParent.DeltaVisualsUI:Destroy() end
local Gui = Instance.new("ScreenGui", GuiParent) Gui.Name, Gui.ResetOnSpawn, Gui.IgnoreGuiInset = "DeltaVisualsUI", false, true

local Hud = Instance.new("Frame", Gui) Hud.Size, Hud.Position, Hud.BackgroundColor3, Hud.BackgroundTransparency = UDim2.new(0, 210, 0, 32), UDim2.new(0, 16, 0, 16), Color3.fromRGB(16, 14, 28), 0.25
Instance.new("UICorner", Hud).CornerRadius = UDim.new(0, 10)
local HudLbl = Instance.new("TextLabel", Hud) HudLbl.Size, HudLbl.Position, HudLbl.BackgroundTransparency = UDim2.new(1, -14, 1, 0), UDim2.new(0, 8, 0, 0), 1
HudLbl.Text, HudLbl.TextColor3, HudLbl.Font, HudLbl.TextSize, HudLbl.TextXAlignment = "FPS: 60 | Закат", Color3.fromRGB(220, 240, 255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left

local SafeBadge = Instance.new("Frame", Gui) SafeBadge.Name, SafeBadge.AnchorPoint, SafeBadge.Position, SafeBadge.Size = "Delta_SafeBanner", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14), UDim2.new(0, 240, 0, 28)
SafeBadge.BackgroundColor3, SafeBadge.BackgroundTransparency, SafeBadge.Visible = Color3.fromRGB(24, 18, 36), 0.2, false
Instance.new("UICorner", SafeBadge).CornerRadius = UDim.new(0, 9)
local SafeStroke = Instance.new("UIStroke", SafeBadge) SafeStroke.Thickness, SafeStroke.Color = 1.5, CFG.Colors.Safe
local SafeLbl = Instance.new("TextLabel", SafeBadge) SafeLbl.Size, SafeLbl.BackgroundTransparency, SafeLbl.Font, SafeLbl.TextSize = UDim2.new(1, 0, 1, 0), 1, Enum.Font.GothamBold, 12

local Dot = Instance.new("Frame", Gui) Dot.AnchorPoint, Dot.Position, Dot.Size, Dot.BackgroundColor3, Dot.BorderSizePixel, Dot.Visible = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0, 6, 0, 6), Color3.fromRGB(0, 235, 255), 0, false
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

local Main = Instance.new("Frame", Gui) Main.Size, Main.Position, Main.BackgroundColor3, Main.BackgroundTransparency, Main.Active, Main.Draggable, Main.ClipsDescendants = UDim2.new(0, 286, 0, 445), UDim2.new(1, -302, 0.5, -222), Color3.fromRGB(16, 14, 28), 0.14, true, true, true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local Stroke = Instance.new("UIStroke", Main) Stroke.Thickness, Stroke.Color = 2, Color3.fromRGB(0, 225, 255)
local Title = Instance.new("TextLabel", Main) Title.Size, Title.Position, Title.BackgroundTransparency, Title.Text, Title.TextColor3, Title.Font, Title.TextSize, Title.TextXAlignment = UDim2.new(1, -96, 0, 38), UDim2.new(0, 14, 0, 6), 1, "DELTA v4.6 PvP", Color3.fromRGB(255, 255, 255), Enum.Font.GothamBlack, 15, Enum.TextXAlignment.Left

local Min = Instance.new("TextButton", Main) Min.Size, Min.Position, Min.BackgroundColor3, Min.Text, Min.TextColor3, Min.TextSize = UDim2.new(0, 28, 0, 28), UDim2.new(1, -68, 0, 10), Color3.fromRGB(36, 30, 62), "-", Color3.fromRGB(220, 235, 255), 20
Instance.new("UICorner", Min).CornerRadius = UDim.new(0, 8)
local Close = Instance.new("TextButton", Main) Close.Size, Close.Position, Close.BackgroundColor3, Close.Text, Close.TextColor3, Close.TextSize = UDim2.new(0, 28, 0, 28), UDim2.new(1, -36, 0, 10), Color3.fromRGB(68, 26, 56), "x", Color3.fromRGB(255, 185, 230), 20
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)

local Search = Instance.new("TextBox", Main) Search.Size, Search.Position, Search.BackgroundColor3, Search.TextColor3, Search.Font, Search.TextSize, Search.PlaceholderText, Search.ClearTextOnFocus = UDim2.new(1, -24, 0, 30), UDim2.new(0, 12, 0, 48), Color3.fromRGB(28, 23, 48), Color3.fromRGB(240, 245, 255), Enum.Font.GothamMedium, 12, "Поиск функции...", false
Instance.new("UICorner", Search).CornerRadius = UDim.new(0, 8)

local Scroll = Instance.new("ScrollingFrame", Main) Scroll.Size, Scroll.Position, Scroll.BackgroundTransparency, Scroll.ScrollBarThickness, Scroll.AutomaticCanvasSize = UDim2.new(1, -20, 1, -134), UDim2.new(0, 10, 0, 86), 1, 3, Enum.AutomaticSize.Y
Instance.new("UIListLayout", Scroll).Padding = UDim.new(0, 6)

local Items, Controls = {}, {}
local function AddCycle(txt, opts, key, fn)
    local b = Instance.new("TextButton", Scroll) b.Size, b.BackgroundColor3, b.Text = UDim2.new(1, -6, 0, 32), Color3.fromRGB(32, 26, 56), ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", b) l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextColor3, l.Font, l.TextSize, l.TextXAlignment = UDim2.new(0.54, 0, 1, 0), UDim2.new(0, 12, 0, 0), 1, txt, Color3.fromRGB(240, 240, 255), Enum.Font.GothamMedium, 12, Enum.TextXAlignment.Left
    local v = Instance.new("TextLabel", b) v.Size, v.Position, v.BackgroundTransparency, v.Text, v.TextColor3, v.Font, v.TextSize, v.TextXAlignment = UDim2.new(0.42, 0, 1, 0), UDim2.new(0.56, -8, 0, 0), 1, tostring(S[key]), Color3.fromRGB(0, 230, 255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Right
    local i = table.find(opts, S[key]) or 1
    b.MouseButton1Click:Connect(function() i = (i % #opts) + 1 S[key] = opts[i] v.Text = tostring(opts[i]) if fn then fn(opts[i]) end end)
    Controls[key] = function() i = table.find(opts, S[key]) or 1 v.Text = tostring(S[key]) end
    table.insert(Items, {btn = b, key = txt:lower()})
end
local function AddToggle(txt, key, fn)
    local b = Instance.new("TextButton", Scroll) b.Size, b.BackgroundColor3, b.Text = UDim2.new(1, -6, 0, 32), Color3.fromRGB(28, 24, 48), ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", b) l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextColor3, l.Font, l.TextSize, l.TextXAlignment = UDim2.new(0.74, 0, 1, 0), UDim2.new(0, 12, 0, 0), 1, txt, Color3.fromRGB(240, 240, 255), Enum.Font.GothamMedium, 12, Enum.TextXAlignment.Left
    local st = Instance.new("Frame", b) st.Size, st.Position, st.BackgroundColor3 = UDim2.new(0, 36, 0, 18), UDim2.new(1, -46, 0.5, -9), S[key] and Color3.fromRGB(0, 210, 255) or Color3.fromRGB(60, 58, 80)
    Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
    local function Sync() TweenService:Create(st, TweenInfo.new(0.2), {BackgroundColor3 = S[key] and Color3.fromRGB(0, 210, 255) or Color3.fromRGB(60, 58, 80)}):Play() end
    b.MouseButton1Click:Connect(function() S[key] = not S[key] Sync() if fn then fn(S[key]) end end)
    Controls[key] = Sync
    table.insert(Items, {btn = b, key = txt:lower()})
end

AddToggle("Safe Mode (избегание)", "PvPSafeMode", function(v)
    if v then
        D.SafeSaved = {ChineseHat = S.ChineseHat, Wings = S.Wings, RainbowRGB = S.RainbowRGB, FloatingSparks = S.FloatingSparks, TornadoRing = S.TornadoRing, WeatherMode = S.WeatherMode, PvPClarity = S.PvPClarity, PvPFOV = S.PvPFOV, CameraDistance = S.CameraDistance}
        S.ChineseHat, S.Wings, S.RainbowRGB, S.FloatingSparks, S.TornadoRing, S.WeatherMode, S.PvPClarity = false, false, false, false, false, "Выкл", true
        S.ThirdPerson, S.CameraDistance, S.PvPFOV = true, math.max(S.CameraDistance, 16), math.max(S.PvPFOV, 102)
        D.BaseFOV = S.PvPFOV
    elseif D.SafeSaved then
        for k, val in pairs(D.SafeSaved) do S[k] = val end
        D.SafeSaved, D.BaseFOV = nil, S.PvPFOV
    end
    D.ApplyWeather(S.WeatherMode) D.ApplyCamera() D.ApplyCharacterVisuals(LocalPlayer.Character)
    for _, f in pairs(Controls) do f() end
end)
AddToggle("Радар угрозы", "RadarAlert")
AddToggle("Анти-тряска камеры", "AntiSpinCam")
AddToggle("Прицел-точка", "PvPDot", function(v) Dot.Visible = v end)
AddCycle("FOV PvP", {88, 95, 102, 108}, "PvPFOV", function(v) D.BaseFOV = v if not S.DynamicFOV then Camera.FieldOfView = v end end)
AddToggle("PvP Clarity", "PvPClarity", function(v) S.MotionBlur, S.FloatingSparks = not v, not v if v then S.BloomPreset = "Мягкий" D.ApplyShaders(S.ShaderMode) end D.UpdateBlur() D.ApplyCharacterVisuals(LocalPlayer.Character) for _, k in ipairs({"MotionBlur", "FloatingSparks", "BloomPreset"}) do if Controls[k] then Controls[k]() end end end)
AddCycle("Небо", {"Закат", "Киберпанк", "Космос", "Выкл"}, "ShaderMode", D.ApplyShaders)
AddCycle("Bloom", {"Мягкий", "Яркий", "Ультра"}, "BloomPreset", function() D.ApplyShaders(S.ShaderMode) end)
AddCycle("Погода", {"Искры", "Снег", "Дождь", "Выкл"}, "WeatherMode", D.ApplyWeather)
AddToggle("3-е лицо", "ThirdPerson", D.ApplyCamera)
AddCycle("Дистанция", {8, 12, 16, 22}, "CameraDistance", D.ApplyCamera)
AddToggle("Китайская шляпа", "ChineseHat", function() D.ApplyChineseHat(LocalPlayer.Character) end)
AddToggle("RGB ободок шляпы", "HatRGB")
AddToggle("Крылья", "Wings", function() D.ApplyWings(LocalPlayer.Character) end)
AddToggle("Вихрь прыжка", "JumpVortex")
AddToggle("Шлейф и свет", "NeonAura", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Искры", "FloatingSparks", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Торнадо", "TornadoRing", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Кристалл", "CrystalChar", function(v) D.ApplyCrystal(LocalPlayer.Character, v) end)
AddToggle("RGB аура", "RainbowRGB")
AddToggle("ESP игроков", "HighlightPlayers", D.UpdateHighlights)
AddToggle("ESP вещей", "HighlightProps", D.UpdateHighlights)
AddToggle("Blur", "MotionBlur", D.UpdateBlur)
AddToggle("Динамик FOV", "DynamicFOV", function(v) if not v then Camera.FieldOfView = D.DefaultFOV end end)
AddToggle("HUD FPS", "ShowHUD", function(v) Hud.Visible = v end)

Search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = Search.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
    for _, it in ipairs(Items) do it.btn.Visible = (q == "" or it.key:find(q, 1, true) ~= nil) end
end)

local FixCam = Instance.new("TextButton", Main) FixCam.Size, FixCam.Position, FixCam.BackgroundColor3, FixCam.Text, FixCam.TextColor3, FixCam.Font, FixCam.TextSize = UDim2.new(1, -24, 0, 32), UDim2.new(0, 12, 1, -40), Color3.fromRGB(48, 28, 66), "Сброс камеры / FOV", Color3.fromRGB(255, 215, 255), Enum.Font.GothamBold, 12
Instance.new("UICorner", FixCam).CornerRadius = UDim.new(0, 8)
FixCam.MouseButton1Click:Connect(function()
    Camera.CameraType, Camera.FieldOfView = Enum.CameraType.Custom, S.DynamicFOV and D.BaseFOV or D.DefaultFOV
    D.ApplyCamera()
end)

Min.MouseButton1Click:Connect(function()
    D.Minimized = not D.Minimized
    Search.Visible, Scroll.Visible, FixCam.Visible = not D.Minimized, not D.Minimized, not D.Minimized
    TweenService:Create(Main, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {Size = D.Minimized and UDim2.new(0, 286, 0, 48) or UDim2.new(0, 286, 0, 445)}):Play()
end)

local function Cleanup()
    if D.IsClosing then return end D.IsClosing = true
    for _, c in ipairs(D.Connections) do pcall(function() c:Disconnect() end) end
    Camera.FieldOfView, LocalPlayer.CameraMode = D.DefaultFOV, D.DefaultCamMode
    LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance = D.DefaultMinZoom, D.DefaultMaxZoom
    if D.WP then D.WP:Destroy() end
    if Gui then Gui:Destroy() end
    for _, v in ipairs(Lighting:GetChildren()) do if v.Name:match("^Delta_") then v:Destroy() end end
end
getgenv().DV46_Cleanup = Cleanup
Close.MouseButton1Click:Connect(Cleanup)

local hue, acc, frames, rAcc = 0, 0, 0, 0
D.Track(RunService.RenderStepped:Connect(function(dt)
    if D.IsClosing then return end
    if D.WP then D.WP.Position = Camera.CFrame.Position + Vector3.new(0, 14, 0) end
    acc += dt frames += 1 rAcc += dt
    if acc >= 0.4 then HudLbl.Text = string.format("FPS: %d | %s", math.round(frames / acc), S.ShaderMode) acc, frames = 0, 0 end
    if rAcc >= CFG.Radar.Rate then D.StepRadarAndCam(rAcc, SafeBadge, SafeLbl, SafeStroke) rAcc = 0 end
    local char = LocalPlayer.Character
    if S.DynamicFOV and char and char:FindFirstChild("HumanoidRootPart") then
        local t = math.clamp(D.BaseFOV + char.HumanoidRootPart.AssemblyLinearVelocity.Magnitude * 0.22, D.BaseFOV, 114)
        Camera.FieldOfView += (t - Camera.FieldOfView) * math.clamp(dt * 7, 0, 1)
    end
    hue = (hue + dt * 0.25) % 1
    local c = Color3.fromHSV(hue, 0.85, 1) Stroke.Color = c
    if char and S.Wings then
        D.WingPhase += dt * 3.6
        local flap = math.sin(D.WingPhase) * 0.16
        local lp, rp = char:FindFirstChild("Delta_WingPivotL"), char:FindFirstChild("Delta_WingPivotR")
        if lp and lp:FindFirstChild("Weld") then lp.Weld.C0 = CFrame.new(-0.45, 0.45, 0.58) * CFrame.Angles(0, math.rad(flap * 55), math.rad(flap * 22)) end
        if rp and rp:FindFirstChild("Weld") then rp.Weld.C0 = CFrame.new(0.45, 0.45, 0.58) * CFrame.Angles(0, math.rad(-flap * 55), math.rad(-flap * 22)) end
    end
    if char and S.HatRGB then local rim = char:FindFirstChild("Delta_HatRim", true) if rim then rim.Color = c end end
    if char and S.RainbowRGB then
        local pl, tr = char:FindFirstChild("DeltaVis_Light", true), char:FindFirstChild("DeltaVis_Trail", true)
        if pl then pl.Color = c end if tr then tr.Color = ColorSequence.new(c) end
    end
end))

D.ApplyShaders(S.ShaderMode) D.UpdateBlur() D.ApplyWeather(S.WeatherMode) D.ApplyCamera() D.ApplyCharacterVisuals(LocalPlayer.Character) D.UpdateHighlights()
D.Track(LocalPlayer.CharacterAdded:Connect(function(c) task.wait(0.8) D.ApplyCamera() D.ApplyCharacterVisuals(c) end))
D.Track(Players.PlayerAdded:Connect(function(p) D.Track(p.CharacterAdded:Connect(function() task.wait(0.8) D.UpdateHighlights() end)) end))
