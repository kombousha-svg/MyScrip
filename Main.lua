-- Lua, Roblox client (executor: Drawing, hookmetamethod, mouse1press), Biggy.exe v2.1
-- menu key: RightShift
-- v2.1: infinite jump corrige (forcage continu), auto-fire ne tire que si une arme est en main. v2.0 ci-dessous.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

---------------------------------------------------------------- systeme de cle
-- Verification SIMPLE et LOCALE: une liste de cles valides, codee ici en dur.
-- Ca empeche quelqu'un d'ouvrir le fichier et de le faire tourner sans la bonne cle,
-- mais ca ne protege pas le fichier lui-meme: qui a le fichier peut lire VALID_KEYS
-- et voir les cles. Pour une vraie protection (cles a usage unique, renouvelables,
-- revocables a distance), il faut un serveur qui les valide, que je ne peux pas
-- heberger pour toi depuis cet environnement.
local VALID_KEYS = {
    ["CHANGE-MOI-123"] = true,
    -- ["AUTRE-CLE"] = true,
}

local function key_system()
    local ok = false
    local kg = Instance.new("ScreenGui")
    kg.Name = "BiggyKey"
    kg.ResetOnSpawn = false
    kg.IgnoreGuiInset = true
    if not pcall(function() kg.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) then
        kg.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end

    local box = Instance.new("Frame", kg)
    box.Size = UDim2.fromOffset(300, 150)
    box.Position = UDim2.new(0.5, -150, 0.5, -75)
    box.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
    box.BorderSizePixel = 0
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
    local stroke = Instance.new("UIStroke", box)
    stroke.Color = Color3.fromRGB(26, 26, 32)

    local title = Instance.new("TextLabel", box)
    title.Text = "Biggy.exe"
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.fromOffset(0, 14)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(235, 235, 238)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 18

    local input = Instance.new("TextBox", box)
    input.Size = UDim2.new(1, -32, 0, 34)
    input.Position = UDim2.fromOffset(16, 56)
    input.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    input.BorderSizePixel = 0
    input.PlaceholderText = "entre ta cle"
    input.PlaceholderColor3 = Color3.fromRGB(120, 120, 128)
    input.TextColor3 = Color3.fromRGB(235, 235, 238)
    input.Font = Enum.Font.Gotham
    input.TextSize = 13
    input.ClearTextOnFocus = false
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

    local status = Instance.new("TextLabel", box)
    status.Text = ""
    status.Size = UDim2.new(1, -32, 0, 16)
    status.Position = UDim2.fromOffset(16, 96)
    status.BackgroundTransparency = 1
    status.TextColor3 = Color3.fromRGB(200, 40, 40)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11

    local btn = Instance.new("TextButton", box)
    btn.Text = "VALIDER"
    btn.Size = UDim2.new(1, -32, 0, 32)
    btn.Position = UDim2.fromOffset(16, 116)
    btn.BackgroundColor3 = Color3.fromRGB(235, 235, 240)
    btn.TextColor3 = Color3.fromRGB(10, 10, 10)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local function check()
        if VALID_KEYS[input.Text] then
            ok = true
            status.Text = ""
        else
            status.Text = "cle invalide"
        end
    end
    btn.MouseButton1Click:Connect(check)
    input.FocusLost:Connect(function(enter) if enter then check() end end)

    -- bloque TOUT le reste du script tant que la cle n'est pas validee
    repeat task.wait(0.1) until ok
    kg:Destroy()
end
key_system()

---------------------------------------------------------------- menu & cheat
local COL = {
    police = Color3.fromRGB(70, 140, 255),
    criminal = Color3.fromRGB(255, 70, 70),
}

local Config = {
    -- ESP
    EspEnabled = true, ShowPlayers = true, ShowNpcs = true, ShowAllies = true,
    Box = true, Skeleton = true, Name = true, Distance = true, Health = true, Tracers = false, Chams = false,
    MaxDistance = 1500, NpcFilter = "",
    EspEvery = 1, SkeletonDist = 250,
    AutoFireMode = "Hold",
    -- ESP drones
    DroneEsp = true, DroneKeywords = "drone,uav",
    -- ESP turrets (never targetable, display only)
    ShowPoliceTurrets = true, ShowCriminalTurrets = true,
    -- teams
    PoliceKeywords = "fbi,police,swat,cop,agent,sheriff,officer,law",
    NpcDefaultPolice = true, TargetMode = "Enemies",
    -- aim assist
    AimEnabled = false, AimFov = 150, AimSpeed = 0.25, AimPart = "Head", ShowFov = true,
    -- wall check
    WallCheck = true, WallMultiPoint = true, WallIgnoreGlass = false,
    -- silent aim
    SilentEnabled = false, SilentFov = 200, SilentHitChance = 100, SilentHead = true, SilentWall = true,
    SilentRaycast = true, SilentMouse = true, ShowSilentFov = true,
    -- auto fire
    AutoFire = false, AutoFireFov = 40, AutoFireDelay = 0.08,
    -- no recoil / no spread (separate toggles, same mechanism)
    NoRecoil = false, RecoilStrength = 100,
    NoRecoilModules = false, NoSpread = false,
    -- move
    SpeedEnabled = false, Speed = 32, SpeedMode = "CFrame", JumpEnabled = false, JumpPower = 70,
    InfJump = false, Noclip = false, Fly = false, FlySpeed = 60,
    -- rapid fire
    RapidFire = false, RapidMode = "Both", RapidCps = 15, RapidMult = 3,
    -- world
    Fullbright = false, FovEnabled = false, Fov = 90, AntiAfk = true,
    AntiSmoke = false, AntiSmokeKeywords = "smoke,teargas",
    -- kill counter
    -- keybinds (KeyCode name, "Unknown" = none)
    BindFly = "Unknown", BindNoclip = "Unknown", BindSilent = "Unknown",
    BindAim = "Unknown", BindEsp = "Unknown", BindAutoFire = "Unknown",
    BindSpeed = "Unknown", BindNoRecoil = "Unknown", BindRapid = "Unknown",
    -- menu
    MenuScale = 1,
}

local running = true
local connections = {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    connections[#connections + 1] = c
    return c
end

local function new_drawing(class, props)
    local d = Drawing.new(class)
    for k, v in pairs(props) do d[k] = v end
    return d
end

---------------------------------------------------------------- teams
local kw_list, kw_src = {}, nil

local function matches_csv(text, csv)
    text = text:lower()
    for w in csv:lower():gmatch("[^,%s]+") do
        if text:find(w, 1, true) then return true end
    end
    return false
end

local function matches_police(text)
    if kw_src ~= Config.PoliceKeywords then
        kw_src = Config.PoliceKeywords
        kw_list = {}
        for w in kw_src:lower():gmatch("[^,%s]+") do kw_list[#kw_list + 1] = w end
    end
    text = text:lower()
    for _, w in ipairs(kw_list) do
        if text:find(w, 1, true) then return true end
    end
    return false
end

local function get_side(model, player)
    if player then
        local team = player.Team
        if team and matches_police(team.Name) then return "police" end
        return "criminal"
    end
    if model and (matches_police(model.Name) or (model.Parent and matches_police(model.Parent.Name))) then
        return "police"
    end
    return Config.NpcDefaultPolice and "police" or "criminal"
end

local my_side = "criminal"

local function is_target(side)
    local m = Config.TargetMode
    if m == "Police" then return side == "police" end
    if m == "Criminals" then return side == "criminal" end
    if m == "All" then return true end
    return side ~= my_side
end

---------------------------------------------------------------- targets
local tracked = {}
local drone_set = {}

local function track(humanoid)
    local model = humanoid.Parent
    if model and model:IsA("Model") then tracked[model] = true end
end

-- mots-cles des drones en cache (evite de re-decouper le texte a chaque test)
local drone_root = {}
local drone_kw, drone_kw_src = {}, nil

local function name_is_drone(inst)
    if drone_kw_src ~= Config.DroneKeywords then
        drone_kw_src = Config.DroneKeywords
        drone_kw = {}
        for w in drone_kw_src:lower():gmatch("[^,%s]+") do drone_kw[#drone_kw + 1] = w end
    end
    local n = inst.Name:lower()
    for _, w in ipairs(drone_kw) do
        if n:find(w, 1, true) then return true end
    end
    return false
end

-- drones: Model OU BasePart dont le nom contient un mot-cle, sans Humanoid.
-- Les enfants dun drone deja suivi sont ignores.
local function track_drone(d)
    if not (d:IsA("Model") or d:IsA("BasePart")) then return end
    if d:FindFirstChildOfClass("Humanoid") then return end
    if not name_is_drone(d) then return end
    local anc = d.Parent
    while anc and anc ~= workspace do
        if drone_set[anc] then return end
        anc = anc.Parent
    end
    tracked[d] = true
    drone_set[d] = true
end

local function track_turret(d)
    if d:IsA("Model") and not d:FindFirstChildOfClass("Humanoid")
        and (d:FindFirstChild("VehicleSeat") or d.Name:lower():find("turret", 1, true)) then
        tracked[d] = true
    end
end

-- UNE seule connexion DescendantAdded pour tout. Avant: 3 connexions qui planifiaient une tache
-- pour chaque objet cree dans le workspace (douilles, effets, balles...), tres couteux.
local function on_descendant(d)
    if d:IsA("Humanoid") then
        task.defer(track, d)
    elseif d:IsA("Model") then
        task.defer(function()
            track_drone(d)
            track_turret(d)
        end)
    elseif d:IsA("BasePart") then
        local par = d.Parent
        if par and not par:IsA("Model") and name_is_drone(d) then task.defer(track_drone, d) end
    end
end

for _, d in ipairs(workspace:GetDescendants()) do
    if d:IsA("Humanoid") then
        track(d)
    elseif d:IsA("Model") then
        track_drone(d)
        track_turret(d)
    elseif d:IsA("BasePart") then
        local par = d.Parent
        if par and not par:IsA("Model") and name_is_drone(d) then track_drone(d) end
    end
end
connect(workspace.DescendantAdded, on_descendant)

-- infos statiques des cibles gardees en cache 0.5 s (avant: recalculees a chaque appel et a chaque frame)
local info_cache = setmetatable({}, {__mode = "k"})
local INFO_TTL = 0.5

local function find_root(model)
    return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
end

local function target_info(model)
    if not model.Parent or model == LocalPlayer.Character then return nil end
    local now = os.clock()
    local c = info_cache[model]
    if not c then
        c = {t = -1}
        info_cache[model] = c
    end
    if now - c.t > INFO_TTL then
        c.t = now
        c.pc = {}
        local hum = model:FindFirstChildOfClass("Humanoid")
        local root = hum and find_root(model)
        if hum and root then
            c.valid = true
            c.hum, c.root = hum, root
            c.turret = model:FindFirstChild("VehicleSeat") ~= nil or model.Name:lower():find("turret", 1, true) ~= nil
            c.player = Players:GetPlayerFromCharacter(model)
            c.side = get_side(model, c.player)
            c.name_l = model.Name:lower()
            local head = model:FindFirstChild("Head")
            c.head = (head and head:IsA("BasePart")) and head or nil
        else
            c.valid = false
        end
    end
    if not c.valid or c.hum.Health <= 0 then return nil end
    if c.player then
        if not Config.ShowPlayers then return nil end
    else
        if not Config.ShowNpcs then return nil end
        local f = Config.NpcFilter
        if f ~= "" and not c.name_l:find(f:lower(), 1, true) then return nil end
    end
    return c
end

local function best_root(model)
    local r = drone_root[model]
    if r and r.Parent then return r end
    r = nil
    if model:IsA("BasePart") then
        r = model
    else
        r = model.PrimaryPart
        if not r then
            local vol = -1
            for _, p in ipairs(model:GetDescendants()) do
                if p:IsA("BasePart") then
                    local v = p.Size.X * p.Size.Y * p.Size.Z
                    if v > vol then r, vol = p, v end
                end
            end
        end
    end
    drone_root[model] = r
    return r
end

local drone_cache = setmetatable({}, {__mode = "k"})
local function drone_info(model)
    if not Config.DroneEsp or not drone_set[model] or not model.Parent then return nil end
    local c = drone_cache[model]
    if c and c.root.Parent then return c end
    local root = best_root(model)
    if not root then return nil end
    c = {hum = nil, root = root, player = nil, side = "police", drone = true}
    drone_cache[model] = c
    return c
end

local turret_cache = setmetatable({}, {__mode = "k"})
local function turret_info(model)
    if not (Config.ShowPoliceTurrets or Config.ShowCriminalTurrets) then return nil end
    local c = turret_cache[model]
    if c == nil then
        c = false
        if not model:FindFirstChildOfClass("Humanoid")
            and (model:FindFirstChild("VehicleSeat") or model.Name:lower():find("turret", 1, true)) then
            local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            -- cote determine par mot-cle (comme pour un NPC); une tourelle sans mot-cle reconnu
            -- suit NpcDefaultPolice, donc change de camp si tu changes ce reglage
            if root then c = {hum = nil, root = root, player = nil, side = get_side(model, nil), turret = true} end
        end
        turret_cache[model] = c
    end
    if c == false then return nil end
    if not c.root.Parent then
        turret_cache[model] = nil
        return nil
    end
    if (c.side == "police" and not Config.ShowPoliceTurrets) or (c.side == "criminal" and not Config.ShowCriminalTurrets) then
        return nil
    end
    return c
end

---------------------------------------------------------------- wall check
local los_params = RaycastParams.new()
los_params.FilterType = Enum.RaycastFilterType.Exclude
los_params.RespectCanCollide = false

-- caches indexes par "strict" (false = aim/silent, true = autofire)
local los_cache = {[false] = {}, [true] = {}}
local head_cache = {[false] = {}, [true] = {}}

-- strict = true: les parts non-collidables mais visibles (carrosserie de voiture, etc.) comptent comme un mur
local function can_see(part, model, strict)
    local origin = Camera.CFrame.Position
    local ignore = {Camera}
    if LocalPlayer.Character then ignore[#ignore + 1] = LocalPlayer.Character end
    for _ = 1, 10 do
        los_params.FilterDescendantsInstances = ignore
        local result = workspace:Raycast(origin, part.Position - origin, los_params)
        if not result then return true end
        local hit = result.Instance
        if hit:IsDescendantOf(model) then return true end
        local other = hit:FindFirstAncestorOfClass("Model")
        if other and other:FindFirstChildOfClass("Humanoid") then
            ignore[#ignore + 1] = other
        elseif hit.Transparency >= 0.95 then
            ignore[#ignore + 1] = hit -- hitbox / trigger invisible
        elseif Config.WallIgnoreGlass and hit.Transparency >= 0.4 then
            ignore[#ignore + 1] = hit -- vitre
        elseif not strict and not hit.CanCollide then
            ignore[#ignore + 1] = hit
        else
            return false
        end
    end
    return false
end

local function aim_parts(model, root)
    local list = {}
    local pref
    if Config.AimPart == "Torso" then
        pref = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
    else
        pref = model:FindFirstChild(Config.AimPart)
    end
    if pref and pref:IsA("BasePart") then list[1] = pref end
    if Config.WallMultiPoint or not list[1] then
        local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
        if torso and torso:IsA("BasePart") and torso ~= list[1] then list[#list + 1] = torso end
        if root ~= list[1] and root ~= torso then list[#list + 1] = root end
    end
    if #list == 0 then list[1] = root end
    return list
end

local function head_part(model, root)
    local h = model:FindFirstChild("Head")
    if h and h:IsA("BasePart") then return h end
    return root
end

-- premiere partie visee (selon AimPart), gardee en cache dans info.pc
local function aim_first(model, info)
    local key = Config.AimPart
    local pc = info.pc
    local p = pc and pc[key]
    if p == nil then
        if key == "Torso" then
            p = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
        else
            p = model:FindFirstChild(key)
        end
        if not (p and p:IsA("BasePart")) then
            local t = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
            p = (t and t:IsA("BasePart")) and t or false
        end
        if pc then pc[key] = p end
    end
    return p or info.root
end

local function visible_part(model, info, wall, strict)
    local cache = los_cache[strict]
    local cached = cache[model]
    if cached ~= nil then return cached or nil end
    local found = false
    local parts = aim_parts(model, info.root)
    if strict then parts = {parts[1]} end -- autofire: un seul point, celui qu'on vise vraiment
    for _, part in ipairs(parts) do
        if not wall or can_see(part, model, strict) then
            found = part
            break
        end
    end
    cache[model] = found
    return found or nil
end

local function visible_head(model, info, wall, strict)
    local cache = head_cache[strict]
    local cached = cache[model]
    if cached ~= nil then return cached or nil end
    local head = info.head or info.root
    local ok = (not wall) or can_see(head, model, strict)
    cache[model] = ok and head or false
    return ok and head or nil
end

-- o = {fov, head_only, drones, wall, strict, sticky}
local function pick_target(o)
    local center = Camera.ViewportSize / 2
    local cands = {}
    for model in pairs(tracked) do
        local info = target_info(model)
        if not info and o.drones then info = drone_info(model) end
        if info and not info.turret and (info.drone or is_target(info.side)) then
            local first
            if info.drone then
                first = info.root
            elseif o.head_only and info.hum then
                first = info.head or info.root
            else
                first = aim_first(model, info)
            end
            local sp, on_screen = Camera:WorldToViewportPoint(first.Position)
            if on_screen then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d <= o.fov then
                    if o.sticky == model then d = d * 0.6 end -- garde la cible courante
                    cands[#cands + 1] = {d = d, model = model, info = info}
                end
            end
        end
    end
    if #cands > 1 then table.sort(cands, function(a, b) return a.d < b.d end) end
    for _, c in ipairs(cands) do
        local part
        if c.info.drone then
            if not o.wall then
                part = c.info.root
            else
                local cache = los_cache[o.strict]
                local v = cache[c.model]
                if v == nil then
                    v = can_see(c.info.root, c.model, o.strict) and c.info.root or false
                    cache[c.model] = v
                end
                part = v or nil
            end
        elseif o.head_only then
            part = visible_head(c.model, c.info, o.wall, o.strict)
        else
            part = visible_part(c.model, c.info, o.wall, o.strict)
        end
        if part then return part, c.model end
    end
    return nil
end

---------------------------------------------------------------- ESP
local gui -- defined in the UI section
local esp = {}

local BONES_R15 = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}
local BONES_R6 = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function get_bounds(obj)
    if obj:IsA("Model") then return obj:GetBoundingBox() end
    return obj.CFrame, obj.Size
end

local function create_esp(model)
    esp[model] = {
        d = {
            box = new_drawing("Square", {Thickness = 1, Filled = false, Visible = false}),
            name = new_drawing("Text", {Size = 13, Center = true, Outline = true, Visible = false}),
            dist = new_drawing("Text", {Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(210, 210, 210), Visible = false}),
            hp_bg = new_drawing("Line", {Thickness = 3, Color = Color3.new(0, 0, 0), Visible = false}),
            hp = new_drawing("Line", {Thickness = 1, Visible = false}),
            tracer = new_drawing("Line", {Thickness = 1, Visible = false}),
        },
        bones = {},
        hl = nil,
        v = {}, hidden = true, size_t = 0, dm = -1, nbones = 0,
    }
end

local function hide_bones(o, from)
    for i = from, #o.bones do o.bones[i].Visible = false end
end

-- cache des etats de visibilite: on ne reecrit une propriete Drawing que si elle change
local function hide_draw(o)
    if o.hidden then return end
    o.hidden = true
    for _, d in pairs(o.d) do d.Visible = false end
    for k in pairs(o.v) do o.v[k] = false end
    hide_bones(o, 1)
    o.nbones = 0
end

local function hide_esp(o)
    hide_draw(o)
    if o.hl and o.hl.Enabled then o.hl.Enabled = false end
end

local function show(o, name, flag)
    if o.v[name] ~= flag then
        o.v[name] = flag
        o.d[name].Visible = flag
    end
end

local function remove_esp(model)
    local o = esp[model]
    if not o then return end
    for _, d in pairs(o.d) do d:Remove() end
    for _, l in ipairs(o.bones) do l:Remove() end
    if o.hl then o.hl:Destroy() end
    esp[model] = nil
end

-- re-scan des drones quand les mots-cles changent (textbox ou config chargee)
do
    local seen = Config.DroneKeywords
    task.spawn(function()
        while running do
            task.wait(1)
            if Config.DroneKeywords ~= seen then
                seen = Config.DroneKeywords
                for m in pairs(drone_set) do
                    tracked[m] = nil
                    drone_set[m] = nil
                    drone_root[m] = nil
                    remove_esp(m)
                end
                for _, d in ipairs(workspace:GetDescendants()) do track_drone(d) end
            end
        end
    end)
end

local HP_LOW, HP_HIGH = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0)

-- squelette: paires de parts mises en cache 1 s (avant: FindFirstChild x28 par cible et par frame)
local function draw_skeleton(o, model, color)
    local now = os.clock()
    if not o.bone_list or now - (o.bone_t or 0) > 1 then
        o.bone_t = now
        local set = model:FindFirstChild("UpperTorso") and BONES_R15 or (model:FindFirstChild("Torso") and BONES_R6) or nil
        local list = {}
        if set then
            for _, pair in ipairs(set) do
                local a, b = model:FindFirstChild(pair[1]), model:FindFirstChild(pair[2])
                if a and b and a:IsA("BasePart") and b:IsA("BasePart") then list[#list + 1] = {a, b} end
            end
        end
        o.bone_list = list
    end
    local recolor = o.bone_color ~= color
    if recolor then o.bone_color = color end
    local n = 0
    for _, pr in ipairs(o.bone_list) do
        local pa = Camera:WorldToViewportPoint(pr[1].Position)
        local pb = Camera:WorldToViewportPoint(pr[2].Position)
        if pa.Z > 0 and pb.Z > 0 then
            n += 1
            local l = o.bones[n]
            if not l then
                l = new_drawing("Line", {Thickness = 1, Color = color})
                o.bones[n] = l
            elseif recolor then
                l.Color = color
            end
            l.From = Vector2.new(pa.X, pa.Y)
            l.To = Vector2.new(pb.X, pb.Y)
            if n > o.nbones then l.Visible = true end
        end
    end
    if o.nbones > n then hide_bones(o, n + 1) end
    o.nbones = n
end

local esp_tick, esp_clean_t = 0, 0

local function update_esp()
    esp_tick += 1
    if esp_tick % math.max(math.floor(Config.EspEvery), 1) ~= 0 then return end
    local now = os.clock()

    -- menage des modeles disparus: une fois par seconde (avant: a chaque frame)
    if now - esp_clean_t > 1 then
        esp_clean_t = now
        for model in pairs(tracked) do
            if not model.Parent then
                tracked[model] = nil
                drone_set[model] = nil
                drone_root[model] = nil
            end
        end
        for model in pairs(esp) do
            if not tracked[model] then remove_esp(model) end
        end
    end

    local enabled = Config.EspEnabled
    local cam_pos = Camera.CFrame.Position
    local viewport = Camera.ViewportSize
    local fov_scale = viewport.Y / (2 * math.tan(math.rad(Camera.FieldOfView) / 2))
    local max_dist = Config.MaxDistance
    local skel_dist = Config.SkeletonDist

    for model in pairs(tracked) do
        local o = esp[model]
        local info = enabled and model.Parent and (target_info(model) or drone_info(model) or turret_info(model))
        if not info or (not info.turret and not info.drone and not Config.ShowAllies and not is_target(info.side)) then
            if o then hide_esp(o) end
            continue
        end

        -- cibles humaines: position du root (pas de GetBoundingBox a chaque frame)
        local is_hum = info.hum ~= nil
        local world_pos, size
        if is_hum then
            world_pos = info.root.Position
        else
            local cf, sz = get_bounds(model)
            world_pos, size = cf.Position, sz
        end
        local distance = (cam_pos - world_pos).Magnitude
        if distance > max_dist then
            if o then hide_esp(o) end
            continue
        end

        -- objets Drawing crees seulement pour les cibles a portee (avant: pour toutes les cibles du workspace)
        if not o then
            create_esp(model)
            o = esp[model]
        end
        if is_hum then
            if not o.size or now - o.size_t > 1 then
                o.size = model:GetExtentsSize()
                o.size_t = now
            end
            size = o.size
        end
        local color = COL[info.side]

        if Config.Chams then
            if not o.hl then
                o.hl = Instance.new("Highlight")
                o.hl.Adornee = model
                o.hl.FillTransparency = 0.65
                o.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                o.hl.Parent = gui
            end
            if o.hl_color ~= color then
                o.hl_color = color
                o.hl.FillColor = color
                o.hl.OutlineColor = color
            end
            if not o.hl.Enabled then o.hl.Enabled = true end
        elseif o.hl and o.hl.Enabled then
            o.hl.Enabled = false
        end

        local center, on_screen = Camera:WorldToViewportPoint(world_pos)
        if not on_screen then
            hide_draw(o)
            continue
        end
        o.hidden = false

        -- hauteur en pixels calculee avec la profondeur (avant: 2 WorldToViewportPoint de plus par cible)
        local height = size.Y * fov_scale / math.max(center.Z, 0.1)
        local width = height * math.clamp(size.X / math.max(size.Y, 0.1), 0.35, 1)
        local x, y = center.X - width / 2, center.Y - height / 2
        local d = o.d

        if o.color ~= color then
            o.color = color
            d.box.Color = color
            d.name.Color = color
            d.tracer.Color = color
        end

        show(o, "box", Config.Box)
        if Config.Box then
            d.box.Position = Vector2.new(x, y)
            d.box.Size = Vector2.new(width, height)
        end

        local label
        if info.player then
            label = info.player.DisplayName
        elseif info.turret then
            label = "TURRET"
        elseif info.drone then
            label = "DRONE"
        else
            label = model.Name
        end
        show(o, "name", Config.Name)
        if Config.Name then
            if o.label ~= label then
                o.label = label
                d.name.Text = label
            end
            d.name.Position = Vector2.new(center.X, y - 16)
        end

        show(o, "dist", Config.Distance)
        if Config.Distance then
            local dm = math.floor(distance)
            if o.dm ~= dm then
                o.dm = dm
                d.dist.Text = "[" .. dm .. "m]"
            end
            d.dist.Position = Vector2.new(center.X, y + height + 2)
        end

        local hp_on = Config.Health and is_hum
        show(o, "hp_bg", hp_on)
        show(o, "hp", hp_on)
        if hp_on then
            local ratio = math.clamp(info.hum.Health / math.max(info.hum.MaxHealth, 1), 0, 1)
            local bx = x - 5
            d.hp_bg.From = Vector2.new(bx, y + height)
            d.hp_bg.To = Vector2.new(bx, y)
            d.hp.From = Vector2.new(bx, y + height)
            d.hp.To = Vector2.new(bx, y + height - height * ratio)
            if o.ratio ~= ratio then
                o.ratio = ratio
                d.hp.Color = HP_LOW:Lerp(HP_HIGH, ratio)
            end
        end

        show(o, "tracer", Config.Tracers)
        if Config.Tracers then
            d.tracer.From = Vector2.new(viewport.X / 2, viewport.Y)
            d.tracer.To = Vector2.new(center.X, y + height)
        end

        -- squelette: seulement a courte distance
        if is_hum and Config.Skeleton and distance <= skel_dist then
            draw_skeleton(o, model, color)
        elseif o.nbones > 0 then
            hide_bones(o, 1)
            o.nbones = 0
        end
    end
end

---------------------------------------------------------------- FOV circles
local fov_circle = new_drawing("Circle", {Thickness = 1, NumSides = 64, Filled = false, Color = Color3.new(1, 1, 1), Visible = false})
local silent_circle = new_drawing("Circle", {Thickness = 1, NumSides = 64, Filled = false, Color = Color3.fromRGB(255, 200, 0), Visible = false})
local fov_state, silent_circle_on = false, false

---------------------------------------------------------------- camera (single writer)
local last_cf = nil
local side_t = 0

local function camera_step()
    Camera = workspace.CurrentCamera
    if not Camera then return end

    table.clear(los_cache[false]); table.clear(los_cache[true])
    table.clear(head_cache[false]); table.clear(head_cache[true])
    local now_t = os.clock()
    if now_t - side_t > 0.5 then
        side_t = now_t
        my_side = get_side(nil, LocalPlayer)
    end

    local cf = Camera.CFrame
    local pos = cf.Position
    local changed = false

    if Config.NoRecoil and last_cf
        and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        and UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default
        and UserInputService:GetMouseDelta().Magnitude < 0.01 then
        local k = 1 - math.clamp(Config.RecoilStrength, 0, 100) / 100
        cf = CFrame.new(pos) * last_cf.Rotation:Lerp(cf.Rotation, k)
        changed = true
    end

    if Config.AimEnabled
        and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        and not UserInputService:GetFocusedTextBox() then
        local part = pick_target({fov = Config.AimFov, head_only = false, drones = false, wall = Config.WallCheck, strict = false})
        if part then
            cf = cf:Lerp(CFrame.lookAt(pos, part.Position), math.clamp(Config.AimSpeed, 0.01, 1))
            changed = true
        end
    end

    if changed then Camera.CFrame = cf end
    last_cf = Camera.CFrame
end

---------------------------------------------------------------- silent aim
local silent_part, silent_model, silent_t = nil, nil, 0
local mouse = LocalPlayer:GetMouse()

local function compute_silent()
    silent_t = os.clock()
    if not Config.SilentEnabled then
        silent_part, silent_model = nil, nil
        return
    end
    local part, model = pick_target({
        fov = Config.SilentFov, head_only = Config.SilentHead, drones = true,
        wall = Config.SilentWall, strict = false, sticky = silent_model,
    })
    silent_part, silent_model = part, model
end

-- recalcule au moment du tir si la cible a plus de ~8 ms
local function get_silent()
    if os.clock() - silent_t > 0.010 then pcall(compute_silent) end
    return silent_part
end

local function update_silent()
    local show_circle = (Config.SilentEnabled and Config.ShowSilentFov) and true or false
    if show_circle then
        silent_circle.Radius = Config.SilentFov
        silent_circle.Position = Camera.ViewportSize / 2
    end
    if show_circle ~= silent_circle_on then
        silent_circle_on = show_circle
        silent_circle.Visible = show_circle
    end
    if Config.SilentEnabled then
        pcall(compute_silent)
    elseif silent_part then
        silent_part, silent_model = nil, nil
    end
end

local has_hooks = hookmetamethod and getnamecallmethod and checkcaller and newcclosure
if has_hooks then
    local function roll_hit() return math.random(1, 100) <= Config.SilentHitChance end
    local function redirect(part, origin, length)
        local to = part.Position - origin
        if to.Magnitude < 0.001 then return nil end
        return to.Unit * math.max(length, to.Magnitude + 2)
    end

    local RAY_METHODS = {
        Raycast = true, FindPartOnRay = true,
        FindPartOnRayWithIgnoreList = true, FindPartOnRayWithWhitelist = true,
    }

    local old_namecall
    old_namecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        if self == workspace and running and Config.SilentEnabled and Config.SilentRaycast and not checkcaller() then
            local method = getnamecallmethod()
            if RAY_METHODS[method] then
                local part = get_silent()
                if part and roll_hit() then
                    local args = table.pack(...)
                    local ok = false
                    if method == "Raycast" then
                        if typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
                            local dir = redirect(part, args[1], args[2].Magnitude)
                            if dir then args[2] = dir ok = true end
                        end
                    elseif typeof(args[1]) == "Ray" then
                        local ray = args[1]
                        local dir = redirect(part, ray.Origin, ray.Direction.Magnitude)
                        if dir then args[1] = Ray.new(ray.Origin, dir) ok = true end
                    end
                    if ok then
                        if setnamecallmethod then setnamecallmethod(method) end
                        return old_namecall(self, table.unpack(args, 1, args.n))
                    end
                end
                if setnamecallmethod then setnamecallmethod(method) end
            end
        end
        return old_namecall(self, ...)
    end))

    local old_index
    old_index = hookmetamethod(game, "__index", newcclosure(function(self, key)
        if self == mouse and running and Config.SilentEnabled and Config.SilentMouse and silent_part
            and (key == "Hit" or key == "Target") and not checkcaller() and roll_hit() then
            if key == "Hit" then return silent_part.CFrame end
            return silent_part
        end
        return old_index(self, key)
    end))
end

---------------------------------------------------------------- auto fire
local fire_last = 0
local af_down, af_busy = false, false -- af_down: etat reel (maintenu ou non). af_busy: un pulse est en cours (mode Pulse)

local function mouse_button(down)
    if down and mouse1press then mouse1press() return end
    if not down and mouse1release then mouse1release() return end
    pcall(function()
        local loc = UserInputService:GetMouseLocation()
        game:GetService("VirtualInputManager"):SendMouseButtonEvent(loc.X, loc.Y, 0, down, game, 0)
    end)
end

local menu_open = true

-- bug corrige (v1.9 -> v2.0): un verrou a 30 im/s en plus du delai entre coups pouvait,
-- combine au relachement differe, desynchroniser le cycle et bloquer le tir apres un moment.
-- Il n'y a plus qu'une seule horloge, et un garde anti-chevauchement (af_busy) en mode Pulse.
-- arme en main: n'importe quel Tool equipe. Si ton arme n'est pas un Tool (ex: juste tenue en
-- main via animation sans objet Tool), dis-moi comment elle s'appelle/comment elle est equipee
-- et j'adapte cette fonction.
local function has_weapon()
    local char = LocalPlayer.Character
    return char ~= nil and char:FindFirstChildOfClass("Tool") ~= nil
end

local function update_autofire()
    if not Config.AutoFire or menu_open or UserInputService:GetFocusedTextBox() or not has_weapon() then
        if af_down then af_down = false mouse_button(false) end
        return
    end
    local has_target = pick_target({fov = Config.AutoFireFov, head_only = false, drones = false, wall = true, strict = true}) ~= nil

    if Config.AutoFireMode == "Hold" then
        -- maintien du clic tant qu'une cible est visible: pour les armes automatiques.
        if has_target and not af_down then
            af_down = true
            mouse_button(true)
        elseif not has_target and af_down then
            af_down = false
            mouse_button(false)
        end
        return
    end

    -- mode Pulse: un clic net par cycle, pour les armes semi-automatiques.
    if af_busy or not has_target then return end
    if os.clock() - fire_last < Config.AutoFireDelay then return end
    fire_last = os.clock()
    af_busy = true
    mouse_button(true)
    task.delay(math.min(0.03, Config.AutoFireDelay * 0.5), function()
        mouse_button(false)
        af_busy = false
    end)
end

---------------------------------------------------------------- no recoil / no spread: weapon modules
local recoil_saved, spread_saved, patched_tools = {}, {}, {}
local RECOIL_KEYS = {"recoil", "kick", "camshake"}
local SPREAD_KEYS = {"spread", "bloom", "inaccuracy", "deviation"}

local function matches_any(name, list)
    name = name:lower()
    for _, w in ipairs(list) do
        if name:find(w, 1, true) then return true end
    end
    return false
end

local function patch_table(t, depth, seen)
    if depth > 3 or seen[t] then return end
    seen[t] = true
    for k, v in pairs(t) do
        if type(k) == "string" and type(v) == "number" then
            if matches_any(k, RECOIL_KEYS) then
                recoil_saved[#recoil_saved + 1] = {t, k, v}
                t[k] = 0
            elseif matches_any(k, SPREAD_KEYS) then
                spread_saved[#spread_saved + 1] = {t, k, v}
                t[k] = 0
            end
        elseif type(v) == "table" then
            patch_table(v, depth + 1, seen)
        end
    end
end

local function patch_tool(tool)
    if patched_tools[tool] then return end
    patched_tools[tool] = true
    for _, inst in ipairs(tool:GetDescendants()) do
        if inst:IsA("ModuleScript") then
            local ok, t = pcall(require, inst)
            if ok and type(t) == "table" then pcall(patch_table, t, 0, {}) end
        elseif inst:IsA("NumberValue") or inst:IsA("IntValue") then
            if matches_any(inst.Name, RECOIL_KEYS) then
                recoil_saved[#recoil_saved + 1] = {inst, "Value", inst.Value}
                inst.Value = 0
            elseif matches_any(inst.Name, SPREAD_KEYS) then
                spread_saved[#spread_saved + 1] = {inst, "Value", inst.Value}
                inst.Value = 0
            end
        end
    end
    for name, v in pairs(tool:GetAttributes()) do
        if type(v) == "number" then
            if matches_any(name, RECOIL_KEYS) then
                recoil_saved[#recoil_saved + 1] = {tool, name, v, true}
                tool:SetAttribute(name, 0)
            elseif matches_any(name, SPREAD_KEYS) then
                spread_saved[#spread_saved + 1] = {tool, name, v, true}
                tool:SetAttribute(name, 0)
            end
        end
    end
end

local function patch_all_tools()
    local char = LocalPlayer.Character
    for _, holder in ipairs({char, LocalPlayer:FindFirstChildOfClass("Backpack")}) do
        if holder then
            for _, c in ipairs(holder:GetChildren()) do
                if c:IsA("Tool") then patch_tool(c) end
            end
        end
    end
end

local function restore_from(list)
    for _, e in ipairs(list) do
        if e[4] then
            pcall(function() e[1]:SetAttribute(e[2], e[3]) end)
        else
            pcall(function() e[1][e[2]] = e[3] end)
        end
    end
end

local function restore_recoil()
    restore_from(recoil_saved)
    recoil_saved = {}
    if not Config.NoSpread then patched_tools = {} end
end

local function restore_spread()
    restore_from(spread_saved)
    spread_saved = {}
    if not Config.NoRecoilModules then patched_tools = {} end
end

task.spawn(function()
    while running do
        if Config.NoRecoilModules or Config.NoSpread then pcall(patch_all_tools) end
        task.wait(1)
    end
end)

---------------------------------------------------------------- movement
local function get_char()
    local char = LocalPlayer.Character
    return char, char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
end

local hooked_hum = setmetatable({}, {__mode = "k"})
local fly_active = false
local noclip_parts, noclip_char, noclip_t = {}, nil, 0

-- Heartbeat: vitesse, saut, fly
local function update_move(dt)
    if not (Config.SpeedEnabled or Config.JumpEnabled or Config.Fly or fly_active) then return end
    local char, hum, root = get_char()
    if not (char and hum and root) then return end

    if Config.SpeedEnabled then
        if Config.SpeedMode == "WalkSpeed" then
            if hum.WalkSpeed ~= Config.Speed then hum.WalkSpeed = Config.Speed end
            if not hooked_hum[hum] then
                hooked_hum[hum] = true
                -- si le jeu remet la vitesse, on la reapplique tout de suite
                connect(hum:GetPropertyChangedSignal("WalkSpeed"), function()
                    if running and Config.SpeedEnabled and Config.SpeedMode == "WalkSpeed" and hum.WalkSpeed ~= Config.Speed then
                        hum.WalkSpeed = Config.Speed
                    end
                end)
            end
        elseif not hum.Sit then
            -- mode CFrame: marche meme si le jeu verrouille WalkSpeed
            local dir = hum.MoveDirection
            local extra = Config.Speed - hum.WalkSpeed
            if dir.Magnitude > 0.01 and extra > 0 then
                root.CFrame = root.CFrame + dir.Unit * extra * dt
            end
        end
    end

    if Config.JumpEnabled then
        if not hum.UseJumpPower then hum.UseJumpPower = true end
        if hum.JumpPower ~= Config.JumpPower then hum.JumpPower = Config.JumpPower end
    end

    if Config.Fly then
        fly_active = true
        if not hum.PlatformStand then hum.PlatformStand = true end
        local dir, cf = Vector3.zero, Camera.CFrame
        if not UserInputService:GetFocusedTextBox() then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if dir.Magnitude > 0 then
            root.CFrame = root.CFrame + dir.Unit * Config.FlySpeed * dt
        end
    elseif fly_active then
        fly_active = false
        hum.PlatformStand = false
    end
end

-- Stepped: noclip (doit passer avant la physique)
local function update_noclip()
    if not Config.Noclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    if noclip_char ~= char or os.clock() - noclip_t > 0.5 then
        noclip_char, noclip_t = char, os.clock()
        noclip_parts = {}
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then noclip_parts[#noclip_parts + 1] = p end
        end
    end
    for _, p in ipairs(noclip_parts) do
        if p.CanCollide then p.CanCollide = false end
    end
end

local function reset_move()
    local _, hum = get_char()
    if hum then
        if not (Config.SpeedEnabled and Config.SpeedMode == "WalkSpeed") then hum.WalkSpeed = 16 end -- 16/50 = Roblox defaults, may differ per game
        if not Config.JumpEnabled then hum.JumpPower = 50 end
    end
end

-- bug corrige: JumpRequest seul ne redeclenche pas toujours l'etat Jumping (ca depend du
-- jeu et de l'etat courant du Humanoid). On force l'etat en plus a chaque physic step tant
-- que la touche de saut est maintenue, ce qui marche meme si JumpRequest ne suffit pas.
connect(UserInputService.JumpRequest, function()
    if not Config.InfJump then return end
    local _, hum = get_char()
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

connect(RunService.Stepped, function()
    if not Config.InfJump or UserInputService:GetFocusedTextBox() then return end
    if not UserInputService:IsKeyDown(Enum.KeyCode.Space) then return end
    local _, hum = get_char()
    if hum then
        hum.Jump = true
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

---------------------------------------------------------------- weapon stats (rapid fire)
-- Client-side uniquement: cherche dans les Tools equipes (modules, Values, attributs)
-- les champs numeriques dont le nom ressemble a ammo/clip/reload.
local FIRE_KEYS = {"firerate", "fire_rate", "rpm", "firedelay", "fire_delay", "cooldown", "shootdelay", "shotdelay", "timebetween", "firespeed"}
local stat_tools = {}
local fire_refs = {}
local stat_seen = setmetatable({}, {__mode = "k"})

local function ref_get(r)
    if r.kind == "v" then return r.obj.Value end
    if r.kind == "a" then return r.obj:GetAttribute(r.key) end
    return r.obj[r.key]
end

local function ref_set(r, v)
    if r.kind == "v" then r.obj.Value = v
    elseif r.kind == "a" then r.obj:SetAttribute(r.key, v)
    else r.obj[r.key] = v end
end

local function ref_alive(r)
    return r.kind == "t" or (r.obj ~= nil and r.obj.Parent ~= nil)
end

local function add_stat(obj, key, value, kind)
    local lk = key:lower()
    if not lk:find("reload", 1, true) and matches_any(lk, FIRE_KEYS) then
        fire_refs[#fire_refs + 1] = {obj = obj, key = key, kind = kind, orig = value, factor = nil}
    end
end

local function scan_stat_table(t, depth)
    if depth > 3 or stat_seen[t] then return end
    stat_seen[t] = true
    for k, v in pairs(t) do
        if type(k) == "string" and type(v) == "number" then
            add_stat(t, k, v, "t")
        elseif type(v) == "table" then
            scan_stat_table(v, depth + 1)
        end
    end
end

local function scan_stat_tool(tool)
    if stat_tools[tool] then return end
    stat_tools[tool] = true
    for _, inst in ipairs(tool:GetDescendants()) do
        if inst:IsA("ModuleScript") then
            local ok, t = pcall(require, inst)
            if ok and type(t) == "table" then pcall(scan_stat_table, t, 0) end
        elseif inst:IsA("NumberValue") or inst:IsA("IntValue") then
            add_stat(inst, inst.Name, inst.Value, "v")
        end
    end
    for name, v in pairs(tool:GetAttributes()) do
        if type(v) == "number" then add_stat(tool, name, v, "a") end
    end
end

local function scan_stat_all()
    local char = LocalPlayer.Character
    for _, holder in ipairs({char, LocalPlayer:FindFirstChildOfClass("Backpack")}) do
        if holder then
            for _, c in ipairs(holder:GetChildren()) do
                if c:IsA("Tool") then scan_stat_tool(c) end
            end
        end
    end
end

-- cadence de tir (modules): delai / cooldown divise par RapidMult, rpm / speed multiplie.
-- "firerate" est ambigu: valeur <= 1 = delai en secondes (divise), sinon cadence (multiplie).
local function fire_new_value(r)
    local lk = r.key:lower()
    local m = Config.RapidMult
    if lk:find("rpm", 1, true) or lk:find("speed", 1, true) then return r.orig * m end
    if lk:find("delay", 1, true) or lk:find("cooldown", 1, true) or lk:find("timebetween", 1, true) then
        return r.orig / m
    end
    if r.orig <= 1 then return r.orig / m end
    return r.orig * m
end

local function update_fire_stats()
    local on = Config.RapidFire and Config.RapidMode ~= "Click"
    for i = #fire_refs, 1, -1 do
        local r = fire_refs[i]
        if not ref_alive(r) then
            table.remove(fire_refs, i)
        elseif on then
            if r.factor ~= Config.RapidMult then
                pcall(ref_set, r, fire_new_value(r))
                r.factor = Config.RapidMult
            end
        elseif r.factor then
            pcall(ref_set, r, r.orig)
            r.factor = nil
        end
    end
end

-- tir rapide par clics: tant que tu maintiens le clic gauche, on renvoie release+press
-- a RapidCps coups/seconde (marche pour les armes semi-auto controlees cote client)
-- suivi du clic gauche REEL, independant des clics synthetiques qu'on envoie nous-memes
local m1_held, m1_guard = false, false
connect(UserInputService.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 and not m1_guard then m1_held = true end
end)
connect(UserInputService.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 and not m1_guard then m1_held = false end
end)

-- boucle a part (et non plus "une fois par frame sans attendre"), pour laisser un vrai intervalle
-- entre le relachement et le re-clic: le jeu a besoin de voir deux evenements distincts.
local function update_rapid() end -- conserve pour compat d'appel ailleurs dans le fichier; ne fait rien
task.spawn(function()
    while running do
        if Config.RapidFire and Config.RapidMode ~= "Module" and m1_held
            and not menu_open and not UserInputService:GetFocusedTextBox() then
            m1_guard = true
            mouse_button(false)
            task.wait()
            mouse_button(true)
            task.wait()
            m1_guard = false
            task.wait(1 / math.max(Config.RapidCps, 1))
        else
            task.wait(0.05)
        end
    end
end)

task.spawn(function()
    while running do
        if Config.RapidFire then pcall(scan_stat_all) end
        pcall(update_fire_stats)
        task.wait(0.5)
    end
end)

---------------------------------------------------------------- anti smoke
-- Desactive les emetteurs de particules / Smoke / parts dont le nom (ou celui d'un parent proche)
-- contient un mot-cle. Tout est restaure quand on coupe l'option.
local smoke_saved = setmetatable({}, {__mode = "k"})
local smoke_kw_seen = Config.AntiSmokeKeywords

local smoke_kw, smoke_kw_src = {}, nil
local function smoke_match(name)
    if smoke_kw_src ~= Config.AntiSmokeKeywords then
        smoke_kw_src = Config.AntiSmokeKeywords
        smoke_kw = {}
        for w in smoke_kw_src:lower():gmatch("[^,%s]+") do smoke_kw[#smoke_kw + 1] = w end
    end
    name = name:lower()
    for _, w in ipairs(smoke_kw) do
        if name:find(w, 1, true) then return true end
    end
    return false
end

local function smoke_chain_match(inst)
    local cur = inst
    for _ = 1, 3 do
        if not cur or cur == workspace then return false end
        if smoke_match(cur.Name) then return true end
        cur = cur.Parent
    end
    return false
end

local function smoke_apply(inst)
    if not Config.AntiSmoke or smoke_saved[inst] then return end
    if inst:IsA("ParticleEmitter") then
        if smoke_chain_match(inst) then
            smoke_saved[inst] = {Enabled = inst.Enabled, Transparency = inst.Transparency}
            inst.Enabled = false
            inst.Transparency = NumberSequence.new(1) -- couvre aussi :Emit()
        end
    elseif inst:IsA("Smoke") then
        if smoke_chain_match(inst) then
            smoke_saved[inst] = {Enabled = inst.Enabled, Opacity = inst.Opacity}
            inst.Enabled = false
            inst.Opacity = 0
        end
    elseif inst:IsA("BasePart") then
        if smoke_match(inst.Name) then
            smoke_saved[inst] = {LocalTransparencyModifier = inst.LocalTransparencyModifier}
            inst.LocalTransparencyModifier = 1
        end
    elseif inst:IsA("PostEffect") then
        if smoke_match(inst.Name) then
            smoke_saved[inst] = {Enabled = inst.Enabled}
            inst.Enabled = false
        end
    end
end

local function smoke_restore()
    for inst, props in pairs(smoke_saved) do
        for k, v in pairs(props) do
            pcall(function() inst[k] = v end)
        end
    end
    table.clear(smoke_saved)
end

local function smoke_scan_all()
    local n = 0
    for _, root in ipairs({workspace, Lighting}) do
        for _, d in ipairs(root:GetDescendants()) do
            pcall(smoke_apply, d)
            n += 1
            if n % 1500 == 0 then task.wait() end
        end
    end
end

local function smoke_on_added(d)
    if not Config.AntiSmoke then return end
    if d:IsA("ParticleEmitter") or d:IsA("Smoke") or d:IsA("PostEffect") or d:IsA("BasePart") then
        pcall(smoke_apply, d)
    end
end
connect(workspace.DescendantAdded, smoke_on_added)
connect(Lighting.DescendantAdded, smoke_on_added)

task.spawn(function()
    local was_on = false
    while running do
        if Config.AntiSmoke then
            if not was_on or Config.AntiSmokeKeywords ~= smoke_kw_seen then
                smoke_kw_seen = Config.AntiSmokeKeywords
                smoke_restore()
                was_on = true
                smoke_scan_all()
            end
            -- si le jeu rallume l'emetteur, on le recoupe
            for inst, props in pairs(smoke_saved) do
                if props.Enabled ~= nil and inst.Parent and inst.Enabled then
                    pcall(function() inst.Enabled = false end)
                end
            end
        elseif was_on then
            was_on = false
            smoke_restore()
        end
        task.wait(0.5)
    end
end)

---------------------------------------------------------------- world
---------------------------------------------------------------- world
local saved_light = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
}
local base_fov = Camera.FieldOfView

local function apply_fullbright()
    if Config.Fullbright then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1)
    else
        for k, v in pairs(saved_light) do Lighting[k] = v end
    end
end

local fb_t = 0
local function update_world()
    if Config.Fullbright then
        local now = os.clock()
        if now - fb_t > 0.25 then
            fb_t = now
            apply_fullbright()
        end
    end
    if Config.FovEnabled and Camera.FieldOfView ~= Config.Fov then Camera.FieldOfView = Config.Fov end
end

connect(LocalPlayer.Idled, function()
    if not Config.AntiAfk then return end
    local vu = game:GetService("VirtualUser")
    vu:CaptureController()
    vu:ClickButton2(Vector2.new())
end)

---------------------------------------------------------------- keybinds
local BIND_TARGETS = {
    {key = "BindFly", toggle = "Fly"},
    {key = "BindNoclip", toggle = "Noclip"},
    {key = "BindSilent", toggle = "SilentEnabled"},
    {key = "BindAim", toggle = "AimEnabled"},
    {key = "BindEsp", toggle = "EspEnabled"},
    {key = "BindAutoFire", toggle = "AutoFire"},
    {key = "BindSpeed", toggle = "SpeedEnabled", after = function() reset_move() end},
    {key = "BindNoRecoil", toggle = "NoRecoil"},
    {key = "BindRapid", toggle = "RapidFire", after = function() update_fire_stats() end},
}

local waiting_bind = nil
local refreshers = {} -- rempli par l'UI (toggles, sliders, binds...)

local function refresh_all()
    for _, r in ipairs(refreshers) do pcall(r) end
end

-- valeur d'un bind: nom de touche clavier ("F", "Q"...) ou "MouseButton2" / "MouseButton3".
-- Roblox n'expose que clic gauche / droit / milieu; les boutons lateraux (pouce) sont lus plus bas via iskeypressed.
local function bind_name(key)
    local v = Config[key]
    if v == nil or v == "Unknown" then return "none" end
    if v == "MouseButton3" then return "Mouse: middle" end
    if v == "MouseButton2" then return "Mouse: right" end
    if v == "XButton1" then return "Mouse: side 1" end
    if v == "XButton2" then return "Mouse: side 2" end
    return v
end

local function input_bind_value(i)
    if i.UserInputType == Enum.UserInputType.Keyboard then return i.KeyCode.Name end
    if i.UserInputType == Enum.UserInputType.MouseButton2 then return "MouseButton2" end
    if i.UserInputType == Enum.UserInputType.MouseButton3 then return "MouseButton3" end
    return nil
end

local function trigger_bind(v)
    for _, b in ipairs(BIND_TARGETS) do
        if Config[b.key] == v then
            Config[b.toggle] = not Config[b.toggle]
            if b.after then pcall(b.after) end
            refresh_all() -- met a jour les interrupteurs du menu
        end
    end
end

-- boutons lateraux (pouce): Roblox ne les expose pas. On les lit avec iskeypressed de l'executor
-- (codes de touches Windows: 0x05 = bouton lateral 1 "precedent", 0x06 = bouton lateral 2 "suivant").
-- Ca depend de l'executor: le bouton TEST du menu dit si ca marche chez toi.
local THUMB = {XButton1 = 0x05, XButton2 = 0x06}
local thumb_down = {XButton1 = false, XButton2 = false}
local is_active = isrbxactive or iswindowactive

local function thumb_state(vk)
    if not iskeypressed then return nil end
    local ok, v = pcall(iskeypressed, vk)
    if ok and type(v) == "boolean" then return v end
    return nil
end

local thumb_use, thumb_use_t = false, 0
local function thumb_needed()
    for _, b in ipairs(BIND_TARGETS) do
        local v = Config[b.key]
        if v == "XButton1" or v == "XButton2" then return true end
    end
    return false
end

local function poll_thumb()
    if not iskeypressed then return end
    local now = os.clock()
    if now - thumb_use_t > 0.25 then
        thumb_use_t = now
        thumb_use = thumb_needed()
    end
    if not (waiting_bind or thumb_use) then return end -- pas de bouton lateral assigne: on ne lit rien
    if is_active and not is_active() then
        thumb_down.XButton1, thumb_down.XButton2 = false, false -- fenetre Roblox pas au premier plan
        return
    end
    for name, vk in pairs(THUMB) do
        local st = thumb_state(vk)
        if st == true and not thumb_down[name] then
            thumb_down[name] = true -- front montant = un appui
            if waiting_bind then
                Config[waiting_bind] = name
                waiting_bind = nil
                refresh_all()
            elseif not UserInputService:GetFocusedTextBox() then
                trigger_bind(name)
            end
        elseif st == false then
            thumb_down[name] = false
        end
    end
end

local function test_thumb()
    if not iskeypressed then return "NO iskeypressed" end
    local a, b = thumb_state(0x05), thumb_state(0x06)
    if a == nil and b == nil then return "iskeypressed: not supported" end
    return "side1=" .. (a and "DOWN" or "up") .. "  side2=" .. (b and "DOWN" or "up")
end

connect(UserInputService.InputBegan, function(i, processed)
    if waiting_bind then
        local v = input_bind_value(i)
        if v then
            if v == "Escape" then Config[waiting_bind] = "Unknown" else Config[waiting_bind] = v end
            waiting_bind = nil
            refresh_all() -- met a jour le texte du bouton
        end
        return
    end
    if UserInputService:GetFocusedTextBox() then return end
    local v = input_bind_value(i)
    if not v then return end
    -- clavier: on ignore "processed" (beaucoup de jeux consomment les touches);
    -- souris: on ignore les clics deja pris par une interface
    if i.UserInputType ~= Enum.UserInputType.Keyboard and processed then return end
    trigger_bind(v)
end)

---------------------------------------------------------------- UI (ground-up redesign: top pill tabs, cyan/coral)
-- Biggy.exe: theme noir
local T = {
    bg = Color3.fromRGB(6, 6, 8),
    panel = Color3.fromRGB(10, 10, 13),
    card = Color3.fromRGB(14, 14, 18),
    hover = Color3.fromRGB(22, 22, 27),
    cyan = Color3.fromRGB(235, 235, 240),   -- accent clair (remplace le cyan)
    coral = Color3.fromRGB(200, 40, 40),    -- accent rouge
    text = Color3.fromRGB(235, 235, 238),
    muted = Color3.fromRGB(120, 120, 128),
    track = Color3.fromRGB(24, 24, 30),
    off = Color3.fromRGB(30, 30, 36),
    line = Color3.fromRGB(26, 26, 32),
}

local function tween(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function round(o, r)
    make("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o)
end

gui = make("ScreenGui", {Name = "BiggyMenu", ResetOnSpawn = false, DisplayOrder = 999, IgnoreGuiInset = true})
if not pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local main = make("CanvasGroup", {
    Size = UDim2.fromOffset(680, 450), Position = UDim2.new(0.5, -340, 0.5, -225),
    BackgroundColor3 = T.bg, BackgroundTransparency = 0.3, BorderSizePixel = 0, GroupTransparency = 1,
}, gui)
round(main, 14)
make("UIStroke", {Color = T.line, Thickness = 1}, main)
local ui_scale = make("UIScale", {Scale = Config.MenuScale * 0.95}, main)

-- header: title left, status pills right
local header = make("Frame", {Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = T.panel, BackgroundTransparency = 0.2, BorderSizePixel = 0}, main)
local badge = make("Frame", {Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(14, 11), BackgroundColor3 = T.cyan, BorderSizePixel = 0}, header)
round(badge, 10)
make("UIGradient", {Color = ColorSequence.new(T.cyan, T.coral), Rotation = 60}, badge)
make("TextLabel", {
    Text = "B", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBlack, TextSize = 18,
}, badge)
make("TextLabel", {
    Text = "Biggy.exe", Position = UDim2.fromOffset(58, 9), Size = UDim2.fromOffset(240, 22), BackgroundTransparency = 1,
    TextColor3 = T.text, Font = Enum.Font.GothamBlack, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
}, header)
make("TextLabel", {
    Text = "v2.1", Position = UDim2.fromOffset(58, 30), Size = UDim2.fromOffset(100, 16), BackgroundTransparency = 1,
    TextColor3 = T.muted, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local fps_label = make("TextLabel", {
    Text = "-- FPS", Position = UDim2.new(1, -176, 0, 0), Size = UDim2.fromOffset(80, 56), BackgroundTransparency = 1,
    TextColor3 = T.cyan, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right,
}, header)
local keycap = make("Frame", {Size = UDim2.fromOffset(90, 26), Position = UDim2.new(1, -104, 0.5, -13), BackgroundColor3 = T.track, BorderSizePixel = 0}, header)
round(keycap, 13)
make("TextLabel", {
    Text = "RightShift", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    TextColor3 = T.muted, Font = Enum.Font.GothamMedium, TextSize = 11,
}, keycap)

do
    local dragging, start, origin
    connect(header.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, i.Position, main.Position
        end
    end)
    connect(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            main.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
    connect(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

-- horizontal pill tab bar
local tab_bar = make("Frame", {Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 64), BackgroundTransparency = 1}, main)
local tab_layout = make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}, tab_bar)

local content = make("Frame", {Size = UDim2.new(1, -24, 1, -112), Position = UDim2.fromOffset(12, 108), BackgroundTransparency = 1}, main)

local tabs = {}

local function select_tab(name)
    for n, t in pairs(tabs) do
        local on = n == name
        t.page.Visible = on
        tween(t.btn, {BackgroundColor3 = on and T.cyan or T.card, TextColor3 = on and Color3.new(0.05, 0.05, 0.08) or T.muted})
    end
end

local function add_tab(name)
    local btn = make("TextButton", {
        Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.card,
        BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.muted, AutoButtonColor = false,
    }, tab_bar)
    make("UIPadding", {PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16)}, btn)
    btn.Text = name:upper()
    round(btn, 18)

    local page = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = T.cyan, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false,
    }, content)
    local left = make("Frame", {Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, page)
    make("UIListLayout", {Padding = UDim.new(0, 10)}, left)
    local right = make("Frame", {Size = UDim2.new(0.5, -6, 0, 0), Position = UDim2.new(0.5, 6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, page)
    make("UIListLayout", {Padding = UDim.new(0, 10)}, right)
    tabs[name] = {btn = btn, page = page}
    connect(btn.MouseButton1Click, function() select_tab(name) end)
    return {l = left, r = right}
end

local function add_card(p, title, side)
    local card = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.card, BackgroundTransparency = 0.35, BorderSizePixel = 0,
    }, side == "r" and p.r or p.l)
    round(card, 12)
    make("UIStroke", {Color = T.line, Thickness = 1}, card)
    make("UIListLayout", {Padding = UDim.new(0, 4)}, card)
    make("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, card)
    local head = make("Frame", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1}, card)
    local bullet = make("Frame", {Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(0, 6), BackgroundColor3 = T.coral, BorderSizePixel = 0}, head)
    round(bullet, 3)
    make("TextLabel", {
        Text = title:upper(), Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -14, 1, 0), BackgroundTransparency = 1, TextColor3 = T.cyan,
        Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    }, head)
    return card
end

local function make_row(card, h)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, h or 34), BackgroundColor3 = T.hover, BackgroundTransparency = 1, BorderSizePixel = 0}, card)
    round(row, 8)
    return row
end

local function row_label(row, text, width_off)
    return make("TextLabel", {
        Text = text, Size = UDim2.new(1, width_off or -60, 0, 34), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
        TextColor3 = T.text, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
end

local function hover(target, row)
    connect(target.MouseEnter, function() tween(row, {BackgroundTransparency = 0.4}, 0.1) end)
    connect(target.MouseLeave, function() tween(row, {BackgroundTransparency = 1}, 0.1) end)
end

local function add_info(card, rich, h)
    local row = make_row(card, h or 44)
    make("TextLabel", {
        Text = rich, RichText = true, TextWrapped = true, Size = UDim2.new(1, -18, 1, 0), Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, TextColor3 = T.muted, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
end

local function add_toggle(card, text, key, on_change)
    local row = make_row(card, 34)
    row_label(row, text)
    local click = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 2}, row)
    local sw = make("Frame", {Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -46, 0.5, -10), BackgroundColor3 = T.off, BorderSizePixel = 0}, row)
    round(sw, 10)
    local knob = make("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, sw)
    round(knob, 7)
    local function refresh()
        local on = Config[key]
        tween(sw, {BackgroundColor3 = on and T.cyan or T.off})
        tween(knob, {Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)})
    end
    refresh()
    refreshers[#refreshers + 1] = refresh
    hover(click, row)
    connect(click.MouseButton1Click, function()
        Config[key] = not Config[key]
        refresh()
        if on_change then on_change(Config[key]) end
    end)
end

local function add_cycle(card, text, key, options, on_change)
    local row = make_row(card, 34)
    row_label(row, text, -124)
    local click = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 2}, row)
    local pill = make("Frame", {Size = UDim2.fromOffset(112, 22), Position = UDim2.new(1, -120, 0.5, -11), BackgroundColor3 = T.track, BorderSizePixel = 0}, row)
    round(pill, 11)
    local val = make("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = tostring(Config[key]),
        TextColor3 = T.cyan, Font = Enum.Font.GothamBold, TextSize = 12,
    }, pill)
    refreshers[#refreshers + 1] = function() val.Text = tostring(Config[key]) end
    hover(click, row)
    connect(click.MouseButton1Click, function()
        local idx = table.find(options, Config[key]) or 0
        Config[key] = options[idx % #options + 1]
        val.Text = Config[key]
        if on_change then on_change(Config[key]) end
    end)
end

local function add_slider(card, text, key, min, max, step, on_change)
    local row = make_row(card, 48)
    make("TextLabel", {
        Text = text, Size = UDim2.new(1, -80, 0, 24), Position = UDim2.fromOffset(10, 2), BackgroundTransparency = 1,
        TextColor3 = T.text, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local val = make("TextLabel", {
        Size = UDim2.fromOffset(64, 24), Position = UDim2.new(1, -72, 0, 2), BackgroundTransparency = 1,
        TextColor3 = T.cyan, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local hit = make("TextButton", {Size = UDim2.new(1, -18, 0, 18), Position = UDim2.fromOffset(10, 26), BackgroundTransparency = 1, Text = ""}, row)
    local bar = make("Frame", {Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 6), BackgroundColor3 = T.track, BorderSizePixel = 0}, hit)
    round(bar, 3)
    local fill = make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.cyan, BorderSizePixel = 0}, bar)
    round(fill, 3)
    make("UIGradient", {Color = ColorSequence.new(T.cyan, T.coral)}, fill)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(13, 13), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, bar)
    round(knob, 7)

    local function show(v)
        local a = (v - min) / (max - min)
        val.Text = step < 1 and string.format("%.2f", v) or tostring(v)
        tween(fill, {Size = UDim2.fromScale(a, 1)}, 0.06)
        tween(knob, {Position = UDim2.fromScale(a, 0.5)}, 0.06)
    end
    local function set(v)
        v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
        v = tonumber(string.format("%.4f", v))
        Config[key] = v
        show(v)
        if on_change then on_change(v) end
    end
    show(Config[key])
    refreshers[#refreshers + 1] = function() show(Config[key]) end

    local dragging = false
    local function from_x(x)
        set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1))
    end
    hover(hit, row)
    connect(hit.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            from_x(i.Position.X)
        end
    end)
    connect(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            from_x(i.Position.X)
        end
    end)
    connect(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

local function add_textbox(card, text, key)
    local row = make_row(card, 34)
    row_label(row, text, -134)
    local box = make("TextBox", {
        Size = UDim2.fromOffset(114, 24), Position = UDim2.new(1, -122, 0.5, -12), BackgroundColor3 = T.track, BorderSizePixel = 0,
        TextColor3 = T.text, PlaceholderText = "...", PlaceholderColor3 = T.muted, Text = Config[key], Font = Enum.Font.Gotham,
        TextSize = 12, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    round(box, 7)
    make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, box)
    connect(box.Focused, function() tween(box, {BackgroundColor3 = T.hover}, 0.1) end)
    connect(box.FocusLost, function()
        Config[key] = box.Text
        tween(box, {BackgroundColor3 = T.track}, 0.1)
    end)
    refreshers[#refreshers + 1] = function() box.Text = Config[key] end
end

local function add_button(card, text, fn, danger)
    local b = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = danger and T.coral or T.cyan, BorderSizePixel = 0,
        Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(0.05, 0.05, 0.08), AutoButtonColor = false,
    }, card)
    round(b, 9)
    connect(b.MouseEnter, function() tween(b, {BackgroundTransparency = 0.18}, 0.1) end)
    connect(b.MouseLeave, function() tween(b, {BackgroundTransparency = 0}, 0.1) end)
    connect(b.MouseButton1Click, function()
        local msg = fn()
        if msg then
            b.Text = msg
            task.delay(1.3, function() if b.Parent then b.Text = text end end)
        end
    end)
end

---------------------------------------------------------------- config on disk
local CONFIG_FILE = "biggy_config.json"

local function save_config()
    if not writefile then return "writefile unavailable" end
    local ok = pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(Config)) end)
    return ok and "SAVED" or "ERROR"
end

local function load_config()
    if not (isfile and readfile and isfile(CONFIG_FILE)) then return "NO FILE" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
    if not ok or type(data) ~= "table" then return "ERROR" end
    for k, v in pairs(data) do
        if Config[k] ~= nil and type(Config[k]) == type(v) then Config[k] = v end
    end
    refresh_all()
    ui_scale.Scale = Config.MenuScale
    apply_fullbright()
    reset_move()
    if not Config.NoRecoilModules then restore_recoil() end
    if not Config.NoSpread then restore_spread() end
    return "LOADED"
end

---------------------------------------------------------------- tabs
local p, c

p = add_tab("ESP")
c = add_card(p, "Display", "l")
add_toggle(c, "ESP", "EspEnabled")
add_toggle(c, "Players", "ShowPlayers")
add_toggle(c, "NPCs / AI", "ShowNpcs")
add_toggle(c, "Show allies", "ShowAllies")
add_slider(c, "Max distance", "MaxDistance", 100, 5000, 50)
add_textbox(c, "NPC name filter", "NpcFilter")
add_toggle(c, "Drone ESP (silent-aim targetable)", "DroneEsp")
add_textbox(c, "Drone keywords", "DroneKeywords")
add_toggle(c, "Show police turrets (ESP only, never targeted)", "ShowPoliceTurrets")
add_toggle(c, "Show criminal turrets (ESP only, never targeted)", "ShowCriminalTurrets")
c = add_card(p, "Elements", "r")
add_toggle(c, "Boxes", "Box")
add_toggle(c, "Skeleton", "Skeleton")
add_toggle(c, "Names", "Name")
add_toggle(c, "Distance", "Distance")
add_toggle(c, "Health bar", "Health")
add_toggle(c, "Tracers", "Tracers")
add_toggle(c, "Chams (max ~30 characters)", "Chams")
add_slider(c, "Skeleton distance", "SkeletonDist", 50, 1000, 10)
add_slider(c, "ESP update (every N frames)", "EspEvery", 1, 4, 1)

p = add_tab("AIM")
c = add_card(p, "Aim assist (right click)", "l")
add_toggle(c, "Aim assist", "AimEnabled")
add_toggle(c, "Show FOV", "ShowFov")
add_slider(c, "FOV (px)", "AimFov", 30, 600, 5)
add_slider(c, "Aim speed", "AimSpeed", 0.05, 1, 0.01)
add_cycle(c, "Aim part", "AimPart", {"Head", "Torso", "HumanoidRootPart"})
c = add_card(p, "Wall check", "r")
add_toggle(c, "Wall check", "WallCheck")
add_toggle(c, "Multi-point (head, torso, root)", "WallMultiPoint")
add_toggle(c, "See through glass", "WallIgnoreGlass")

p = add_tab("WEAPON")
c = add_card(p, "Silent aim", "l")
add_toggle(c, "Silent aim", "SilentEnabled")
add_toggle(c, "Always head", "SilentHead")
add_toggle(c, "Silent: wall check", "SilentWall")
add_toggle(c, "Hook Raycast / FindPartOnRay", "SilentRaycast")
add_toggle(c, "Hook Mouse.Hit / Target", "SilentMouse")
add_toggle(c, "Show silent FOV", "ShowSilentFov")
add_slider(c, "Silent FOV (px)", "SilentFov", 30, 800, 5)
add_slider(c, "Hit chance (%)", "SilentHitChance", 1, 100, 1)
add_info(c, "Silent aim also targets drones. Turrets are never targeted by any mode.", 36)
c = add_card(p, "Rapid fire", "l")
add_toggle(c, "Rapid fire", "RapidFire", function() update_fire_stats() end)
add_cycle(c, "Method", "RapidMode", {"Both", "Click", "Module"}, function() update_fire_stats() end)
add_slider(c, "Click rate (shots/s)", "RapidCps", 5, 40, 1)
add_slider(c, "Fire rate multiplier (x)", "RapidMult", 1, 10, 1)
add_info(c, "Click: hold left click, it re-clicks fast. Module: patches the weapon's fire rate / cooldown values. A server-side cooldown can still limit you.", 60)
c = add_card(p, "Auto fire", "r")
add_toggle(c, "Auto fire (menu closed)", "AutoFire")
add_cycle(c, "Mode", "AutoFireMode", {"Hold", "Pulse"})
add_slider(c, "Fire zone (px)", "AutoFireFov", 5, 200, 1)
add_slider(c, "Delay between shots (s, Pulse only)", "AutoFireDelay", 0.03, 0.5, 0.01)
add_info(c, "Hold: maintains left click while a target is visible (full-auto weapons). Pulse: one clean click per delay (semi-auto).", 48)
c = add_card(p, "Recoil & spread", "r")
add_toggle(c, "Camera no recoil", "NoRecoil")
add_slider(c, "Anti-recoil strength (%)", "RecoilStrength", 0, 100, 5)
add_toggle(c, "No recoil (weapon modules)", "NoRecoilModules", function(on)
    if on then pcall(patch_all_tools) else restore_recoil() end
end)
add_toggle(c, "No spread (weapon modules)", "NoSpread", function(on)
    if on then pcall(patch_all_tools) else restore_spread() end
end)
add_info(c, "Both scan the equipped tool's modules/attributes for matching numeric fields. Server-side recoil or spread cannot be patched this way.", 48)

p = add_tab("TEAMS")
c = add_card(p, "Detection", "l")
add_info(c, '<font color="#46dcd2">Police = blue</font>   <font color="#ff6e6e">Criminals = red</font>', 24)
add_cycle(c, "Target", "TargetMode", {"Enemies", "Police", "Criminals", "All"})
add_toggle(c, "NPC without keyword = police", "NpcDefaultPolice")
c = add_card(p, "Keywords", "r")
add_textbox(c, "Police", "PoliceKeywords")

p = add_tab("MOVE")
c = add_card(p, "Speed / jump", "l")
add_toggle(c, "Speed", "SpeedEnabled", reset_move)
add_cycle(c, "Speed method", "SpeedMode", {"CFrame", "WalkSpeed"}, function() reset_move() end)
add_slider(c, "Speed value", "Speed", 16, 200, 2)
add_toggle(c, "Modified jump", "JumpEnabled", reset_move)
add_slider(c, "Jump power", "JumpPower", 50, 300, 5)
c = add_card(p, "Movement", "r")
add_toggle(c, "Infinite jump", "InfJump")
add_toggle(c, "Noclip", "Noclip")
add_toggle(c, "Fly (WASD / Space / Ctrl)", "Fly")
add_slider(c, "Fly speed", "FlySpeed", 10, 250, 5)

p = add_tab("WORLD")
c = add_card(p, "Environment", "l")
add_toggle(c, "Fullbright", "Fullbright", apply_fullbright)
add_toggle(c, "Camera FOV", "FovEnabled", function(on)
    if not on then Camera.FieldOfView = base_fov end
end)
add_slider(c, "FOV value", "Fov", 40, 120, 1)
add_toggle(c, "Anti smoke", "AntiSmoke")
add_textbox(c, "Smoke keywords", "AntiSmokeKeywords")
c = add_card(p, "Misc", "r")
add_toggle(c, "Anti-AFK", "AntiAfk")

p = add_tab("CONFIG")
c = add_card(p, "Menu", "l")
add_slider(c, "Menu size", "MenuScale", 0.7, 1.3, 0.05, function(v) tween(ui_scale, {Scale = v}, 0.1) end)
c = add_card(p, "Config", "r")
add_button(c, "SAVE", save_config)
add_button(c, "LOAD", load_config)
c = add_card(p, "Keybinds", "r")
local function add_bind(card, text, key)
    local row = make_row(card, 34)
    row_label(row, text, -124)
    local btn = make("TextButton", {
        Size = UDim2.fromOffset(112, 24), Position = UDim2.new(1, -120, 0.5, -12), BackgroundColor3 = T.track,
        BorderSizePixel = 0, TextColor3 = T.cyan, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
    }, row)
    round(btn, 7)
    local function refresh() btn.Text = waiting_bind == key and "press key..." or bind_name(key) end
    refreshers[#refreshers + 1] = refresh
    refresh()
    connect(btn.MouseButton1Click, function()
        waiting_bind = key
        refresh_all() -- remet les autres boutons a leur nom si une attente etait en cours
    end)
end
add_bind(c, "Fly", "BindFly")
add_bind(c, "Noclip", "BindNoclip")
add_bind(c, "Silent aim", "BindSilent")
add_bind(c, "Aim assist", "BindAim")
add_bind(c, "ESP", "BindEsp")
add_bind(c, "Auto fire", "BindAutoFire")
add_bind(c, "Speed", "BindSpeed")
add_bind(c, "No recoil (camera)", "BindNoRecoil")
add_bind(c, "Rapid fire", "BindRapid")
add_info(c, "Click a row, then press a key, the right / middle mouse button, or a thumb (side) button. Esc = none. Thumb buttons need executor support: hold one, then click TEST.", 72)
add_button(c, "TEST SIDE BUTTONS", test_thumb)
local unload_card = add_card(p, "Script", "r")

---------------------------------------------------------------- open / close
local function set_menu(open)
    menu_open = open
    if open then
        main.Visible = true
        tween(main, {GroupTransparency = 0}, 0.18)
        tween(ui_scale, {Scale = Config.MenuScale}, 0.18)
    else
        tween(main, {GroupTransparency = 1}, 0.15)
        tween(ui_scale, {Scale = Config.MenuScale * 0.95}, 0.15)
        task.delay(0.16, function() if not menu_open and main.Parent then main.Visible = false end end)
    end
end

connect(UserInputService.InputBegan, function(i, processed)
    if not processed and i.KeyCode == Enum.KeyCode.RightShift then set_menu(not menu_open) end
end)

---------------------------------------------------------------- loop + unload
local frames, fps_t = 0, os.clock()

RunService:BindToRenderStep("RM_cam", Enum.RenderPriority.Camera.Value + 1, camera_step)

RunService:BindToRenderStep("RM_post", Enum.RenderPriority.Camera.Value + 3, function()
    local show_fov = Config.AimEnabled and Config.ShowFov
    if show_fov then
        fov_circle.Radius = Config.AimFov
        fov_circle.Position = Camera.ViewportSize / 2
    end
    if show_fov ~= fov_state then
        fov_state = show_fov
        fov_circle.Visible = show_fov
    end
    update_esp()
    update_silent()
    update_autofire()
    update_world()

    frames += 1
    local now = os.clock()
    if now - fps_t >= 0.5 then
        fps_label.Text = math.floor(frames / (now - fps_t)) .. " FPS"
        frames, fps_t = 0, now
    end
end)

connect(RunService.Stepped, update_noclip)
connect(RunService.Heartbeat, function(dt)
    update_move(dt)
    update_rapid()
    poll_thumb()
    -- cible silent rafraichie aussi entre deux frames de rendu
    if Config.SilentEnabled and os.clock() - silent_t > 0.012 then pcall(compute_silent) end
end)

local function unload()
    if not running then return end
    running = false
    Config.SilentEnabled, Config.AutoFire, Config.NoRecoil, Config.Fly, Config.Noclip = false, false, false, false, false
    Config.SpeedEnabled, Config.JumpEnabled = false, false
    for _, cn in ipairs(connections) do cn:Disconnect() end
    for _, n in ipairs({"RM_cam", "RM_post"}) do
        pcall(function() RunService:UnbindFromRenderStep(n) end)
    end
    for model in pairs(esp) do remove_esp(model) end
    fov_circle:Remove()
    silent_circle:Remove()
    restore_recoil()
    restore_spread()
    Config.AntiSmoke = false
    Config.RapidFire = false
    pcall(update_fire_stats)
    pcall(smoke_restore)
    pcall(function()
        local _, hum = get_char()
        if hum then hum.PlatformStand = false end
        reset_move()
    end)
    Config.Fullbright = false
    apply_fullbright()
    Camera.FieldOfView = base_fov
    mouse_button(false)
    gui:Destroy()
end

add_button(unload_card, "UNLOAD SCRIPT", unload, true)

select_tab("ESP")
set_menu(true)
