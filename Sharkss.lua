local cloneref = cloneref or function(x) return x end
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local Workspace = cloneref(game:GetService("Workspace"))
local UIS = cloneref(game:GetService("UserInputService"))
local lp = Players.LocalPlayer

pcall(function()
    if getgenv().MilkPanel then getgenv().MilkPanel.stop() end
end)

local alive = true
local conns = {}
local state = {
    nocd = false, bearcd = false, ammo = false,
    hitbox = false, hitboxSize = 8, hitboxPlayers = false, hitboxPart = "Auto",
    handle = false, handleSize = 6,
    kill = false, killRange = 50,
    melee = false, meleeRange = 14,
    speed = false, speedValue = 40,
    esp = false,
}

-- ================= GUI PRIMEIRO =================
local gui = Instance.new("ScreenGui")
gui.Name = "MilkPanelGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = false
local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 10)
if pg then
    parented = pcall(function() gui.Parent = pg end) and gui.Parent ~= nil
end
if not parented then
    pcall(function() gui.Parent = (gethui and gethui()) or cloneref(game:GetService("CoreGui")) end)
end

local C_BG = Color3.fromRGB(28, 8, 8)
local C_TOP = Color3.fromRGB(150, 20, 20)
local C_ROW = Color3.fromRGB(55, 14, 14)
local C_ON = Color3.fromRGB(225, 40, 40)
local C_TXT = Color3.fromRGB(255, 235, 235)

local function round(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
end

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 250, 0, 340)
main.Position = UDim2.new(0, 70, 0, 60)
main.BackgroundColor3 = C_BG
main.BorderSizePixel = 0
main.Parent = gui
round(main, 16)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(200, 30, 30)
stroke.Thickness = 1.5
stroke.Parent = main

local top = Instance.new("TextLabel")
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = C_TOP
top.BorderSizePixel = 0
top.Text = "Milk Panel"
top.TextColor3 = C_TXT
top.Font = Enum.Font.GothamBold
top.TextSize = 15
top.Parent = main
round(top, 16)

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.new(0, 8, 0, 40)
scroll.Size = UDim2.new(1, -16, 1, -70)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = C_ON
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = main
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -16, 0, 24)
statusLbl.Position = UDim2.new(0, 8, 1, -28)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "milk ok"
statusLbl.TextColor3 = Color3.fromRGB(255, 150, 150)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextWrapped = true
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Parent = main

local function setStatus(t)
    statusLbl.Text = tostring(t):sub(1, 90)
end

local order = 0
local function nextOrder() order = order + 1 return order end

local function section(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -4, 0, 18)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(255, 120, 120)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.LayoutOrder = nextOrder()
    l.Parent = scroll
end

local function toggle(text, key, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 30)
    b.BackgroundColor3 = C_ROW
    b.BorderSizePixel = 0
    b.TextColor3 = C_TXT
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.AutoButtonColor = false
    b.LayoutOrder = nextOrder()
    b.Parent = scroll
    round(b, 10)
    local function paint()
        local on = state[key]
        b.Text = text .. ":  " .. (on and "ON" or "OFF")
        b.BackgroundColor3 = on and C_ON or C_ROW
    end
    paint()
    b.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        paint()
        if cb then
            local ok, err = pcall(cb, state[key])
            if not ok then setStatus(text .. ": " .. tostring(err)) end
        end
    end)
end

local function stepper(text, key, minV, maxV, step)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -4, 0, 30)
    f.BackgroundColor3 = C_ROW
    f.BorderSizePixel = 0
    f.LayoutOrder = nextOrder()
    f.Parent = scroll
    round(f, 10)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = C_TXT
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f
    local function paint() lbl.Text = text .. ": " .. tostring(state[key]) end
    paint()
    local function mk(sym, xoff, delta)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 26, 0, 22)
        b.Position = UDim2.new(1, xoff, 0.5, -11)
        b.BackgroundColor3 = C_ON
        b.BorderSizePixel = 0
        b.Text = sym
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.Parent = f
        round(b, 8)
        b.MouseButton1Click:Connect(function()
            state[key] = math.clamp(state[key] + delta, minV, maxV)
            paint()
        end)
    end
    mk("-", -64, -step)
    mk("+", -34, step)
end

local function button(text, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 30)
    b.BackgroundColor3 = C_TOP
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = C_TXT
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.LayoutOrder = nextOrder()
    b.Parent = scroll
    round(b, 10)
    b.MouseButton1Click:Connect(function()
        local ok, res = pcall(cb)
        if not ok then setStatus(text .. ": " .. tostring(res))
        elseif res then b.Text = res end
    end)
end

-- arrastar
local dragging, dStart, dPos = false, nil, nil
top.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dStart = i.Position
        dPos = main.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
table.insert(conns, UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dStart
        main.Position = UDim2.new(dPos.X.Scale, dPos.X.Offset + d.X, dPos.Y.Scale, dPos.Y.Offset + d.Y)
    end
end))

-- botão M
local mini = Instance.new("TextButton")
mini.Size = UDim2.new(0, 42, 0, 42)
mini.Position = UDim2.new(0, 10, 0, 60)
mini.BackgroundColor3 = C_TOP
mini.BorderSizePixel = 0
mini.Text = "M"
mini.TextColor3 = Color3.new(1, 1, 1)
mini.Font = Enum.Font.GothamBold
mini.TextSize = 20
mini.Parent = gui
round(mini, 21)
mini.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

-- ================= UTIL =================
local function loop(t, name, fn)
    task.spawn(function()
        while alive do
            local ok, err = pcall(fn)
            if not ok then setStatus(name .. ": " .. tostring(err)) end
            task.wait(t)
        end
    end)
end

local function equippedTool()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Tool") or nil
end

local function eachDesc(root, fn)
    fn(root)
    for _, d in ipairs(root:GetDescendants()) do fn(d) end
end

-- ================= COOLDOWN ARMA =================
local FLOOR = 0.05
local cdKeys = {"cooldown", "debounce", "reload", "firerate"}
local function cdMatch(name)
    local n = string.lower(name)
    if n == "cd" then return true end
    for _, k in ipairs(cdKeys) do
        if string.find(n, k, 1, true) then return true end
    end
    return false
end
local function wipe(inst)
    if (inst:IsA("NumberValue") or inst:IsA("IntValue")) and cdMatch(inst.Name) and inst.Value > FLOOR then
        pcall(function() inst.Value = FLOOR end)
    end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok then
        for name, val in pairs(attrs) do
            if type(val) == "number" and val > FLOOR and cdMatch(name) then
                pcall(function() inst:SetAttribute(name, FLOOR) end)
            end
        end
    end
end
loop(0.15, "cd arma", function()
    if not state.nocd then return end
    local t = equippedTool()
    if t then eachDesc(t, wipe) end
end)

-- ================= COOLDOWN URSO =================
local bearDur = {"cooldown", "cd", "debounce", "delay", "interval", "attackspeed"}
local bearStamp = {"lastattack", "lastuse", "lastclaw", "lastswing", "lastclick", "lastactivated", "lastfire", "lastskill", "lastability"}
local bearCache = {}
local scanning = false

local function keyIn(name, list, exact)
    local n = string.lower(name)
    for _, k in ipairs(list) do
        if n == k or ((not exact) and string.find(n, k, 1, true)) then return true end
    end
    return false
end

local function scanBear()
    if scanning or not getgc then return 0 end
    scanning = true
    table.clear(bearCache)
    local found = 0
    for _, t in ipairs(getgc(true)) do
        if found >= 300 then break end
        if type(t) == "table" and not (isreadonly and isreadonly(t)) then
            pcall(function()
                for k, v in pairs(t) do
                    if type(k) == "string" and type(v) == "number" then
                        if keyIn(k, bearStamp, true) then
                            table.insert(bearCache, { t = t, k = k, kind = "stamp" })
                            found = found + 1
                        elseif v > FLOOR and v < 60 and keyIn(k, bearDur, false) then
                            table.insert(bearCache, { t = t, k = k, kind = "dur" })
                            found = found + 1
                        end
                    end
                end
            end)
        end
    end
    scanning = false
    return found
end

loop(0.3, "cd urso", function()
    if not state.bearcd then return end
    local backpack = lp:FindFirstChildOfClass("Backpack")
    for _, r in ipairs({ lp.Character, lp, backpack }) do
        if r then eachDesc(r, wipe) end
    end
end)
loop(0.05, "tabelas urso", function()
    if not state.bearcd then return end
    for _, e in ipairs(bearCache) do
        pcall(rawset, e.t, e.k, e.kind == "dur" and FLOOR or 0)
    end
end)

-- ================= MUNIÇÃO =================
local ammoKeys = {"ammo", "clip", "magazine", "bullets", "rounds", "reserve"}
local valueMax = setmetatable({}, { __mode = "k" })
local attrMax = setmetatable({}, { __mode = "k" })
local function ammoMatch(name)
    local n = string.lower(name)
    if n == "mag" then return true end
    for _, k in ipairs(ammoKeys) do
        if string.find(n, k, 1, true) then return true end
    end
    return false
end
local function refill(inst)
    if (inst:IsA("NumberValue") or inst:IsA("IntValue")) and ammoMatch(inst.Name) then
        local m = valueMax[inst]
        if not m or inst.Value > m then valueMax[inst] = inst.Value
        elseif inst.Value < m then pcall(function() inst.Value = m end) end
    end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok then
        local store = attrMax[inst]
        if not store then store = {}; attrMax[inst] = store end
        for name, val in pairs(attrs) do
            if type(val) == "number" and ammoMatch(name) then
                local m = store[name]
                if not m or val > m then store[name] = val
                elseif val < m then pcall(function() inst:SetAttribute(name, m) end) end
            end
        end
    end
end
loop(0.1, "municao", function()
    if not state.ammo then return end
    local t = equippedTool()
    if t then eachDesc(t, refill) end
end)

-- ================= HITBOX =================
local origParts, origHandles = {}, {}
local function expandPart(part, size)
    if not origParts[part] then
        origParts[part] = {
            size = part.Size, transparency = part.Transparency,
            cancollide = part.CanCollide, canquery = part.CanQuery,
            cantouch = part.CanTouch, massless = part.Massless,
        }
    end
    pcall(function()
        part.Size = Vector3.new(size, size, size)
        part.Transparency = 0.8
        part.CanCollide = false
        part.CanQuery = true
        part.CanTouch = true
        part.Massless = true
    end)
end
local function restoreHitboxes()
    for part, o in pairs(origParts) do
        if part and part.Parent then
            pcall(function()
                part.Size = o.size
                part.Transparency = o.transparency
                part.CanCollide = o.cancollide
                part.CanQuery = o.canquery
                part.CanTouch = o.cantouch
                part.Massless = o.massless
            end)
        end
        origParts[part] = nil
    end
end
local function restoreHandles()
    for h, s in pairs(origHandles) do
        if h and h.Parent then pcall(function() h.Size = s end) end
        origHandles[h] = nil
    end
end
local function targetParts(model)
    local list = {}
    local mode = state.hitboxPart
    local head = model:FindFirstChild("Head")
    local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
    if mode == "Cabeça" then
        if head and head:IsA("BasePart") then table.insert(list, head) end
    elseif mode == "Corpo" then
        if hrp and hrp:IsA("BasePart") then table.insert(list, hrp) end
        if torso and torso:IsA("BasePart") then table.insert(list, torso) end
    elseif mode == "Tudo" then
        for _, p in ipairs(model:GetChildren()) do
            if p:IsA("BasePart") then table.insert(list, p) end
        end
    else
        if head and head:IsA("BasePart") then table.insert(list, head) end
        if hrp and hrp:IsA("BasePart") then table.insert(list, hrp) end
        if #list == 0 then
            for _, p in ipairs(model:GetChildren()) do
                if p:IsA("BasePart") then
                    table.insert(list, p)
                    break
                end
            end
        end
    end
    return list
end
local lastScan = 0
loop(0.1, "hitbox", function()
    local tool = equippedTool()
    if state.hitbox and tool then
        local now = os.clock()
        if now - lastScan > 1 then
            lastScan = now
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA("Humanoid") and d.Health > 0 then
                    local m = d.Parent
                    if m and m:IsA("Model") and m ~= lp.Character then
                        local isPlayer = Players:GetPlayerFromCharacter(m) ~= nil
                        if (not isPlayer) or state.hitboxPlayers then
                            for _, p in ipairs(targetParts(m)) do expandPart(p, state.hitboxSize) end
                        end
                    end
                end
            end
        else
            for part in pairs(origParts) do
                if part and part.Parent and part.Size.X ~= state.hitboxSize then
                    pcall(function()
                        part.Size = Vector3.new(state.hitboxSize, state.hitboxSize, state.hitboxSize)
                    end)
                end
            end
        end
    elseif next(origParts) then
        restoreHitboxes()
    end

    if state.handle and tool then
        local h = tool:FindFirstChild("Handle")
        if h and h:IsA("BasePart") then
            if not origHandles[h] then origHandles[h] = h.Size end
            h.Size = Vector3.new(state.handleSize, state.handleSize, state.handleSize)
        end
    elseif next(origHandles) then
        restoreHandles()
    end
end)

-- ================= KILL + MACHADO =================
local npcCache, lastCache = {}, 0
loop(0.2, "kill/machado", function()
    if not (state.kill or state.melee) then return end
    local now = os.clock()
    if now - lastCache > 1 then
        lastCache = now
        table.clear(npcCache)
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("Humanoid") and d.Health > 0 then
                local m = d.Parent
                if m and m:IsA("Model") and m ~= lp.Character and not Players:GetPlayerFromCharacter(m) then
                    table.insert(npcCache, { hum = d, model = m })
                end
            end
        end
    end
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local tool = equippedTool()
    local handle = tool and tool:FindFirstChild("Handle")
    local swung = false
    for _, n in ipairs(npcCache) do
        if n.hum.Parent and n.hum.Health > 0 then
            local part = n.model:FindFirstChild("HumanoidRootPart") or n.model.PrimaryPart
            if part then
                local dist = (part.Position - root.Position).Magnitude
                if state.kill and dist <= state.killRange then
                    pcall(function() n.hum.Health = 0 end)
                end
                if state.melee and tool and dist <= state.meleeRange then
                    swung = true
                    if handle and handle:IsA("BasePart") and firetouchinterest then
                        pcall(function()
                            firetouchinterest(handle, part, 0)
                            firetouchinterest(handle, part, 1)
                        end)
                    end
                end
            end
        end
    end
    if swung then pcall(function() tool:Activate() end) end
end)

-- ================= SPEED =================
table.insert(conns, RunService.Heartbeat:Connect(function(dt)
    if not alive or not state.speed then return end
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.MoveDirection.Magnitude > 0 then
        local extra = math.max(state.speedValue - hum.WalkSpeed, 0)
        hrp.CFrame = hrp.CFrame + hum.MoveDirection * extra * dt
    end
end))

-- ================= ESP =================
local RED = Color3.fromRGB(255, 40, 40)
local BLUE = Color3.fromRGB(40, 120, 255)
local tracked = {}
local espFolder = Instance.new("Folder")
espFolder.Name = "MilkESP"
espFolder.Parent = gui
local function clearESP()
    for m, hl in pairs(tracked) do
        pcall(function() hl:Destroy() end)
        tracked[m] = nil
    end
end
loop(1.5, "esp", function()
    if not state.esp then return end
    for m, hl in pairs(tracked) do
        local hum = m.Parent and m:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            pcall(function() hl:Destroy() end)
            tracked[m] = nil
        end
    end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Humanoid") and d.Health > 0 then
            local m = d.Parent
            if m and m:IsA("Model") and m ~= lp.Character and not tracked[m] then
                local color = Players:GetPlayerFromCharacter(m) and BLUE or RED
                local hl = Instance.new("Highlight")
                hl.Adornee = m
                hl.FillColor = color
                hl.OutlineColor = color
                hl.FillTransparency = 0.5
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h
