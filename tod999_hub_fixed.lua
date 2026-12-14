local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local okWindow, Window = pcall(function()
    return WindUI:CreateWindow({
        Title = "tod999 Hub",
        Icon = "rbxassetid://100123404165551",
        Author = "by tod",
        Folder = "tod999",
    })
end)

if not okWindow or not Window then
    warn("[tod999 Hub] WindUI:CreateWindow failed, using safe fallback")
    local dummyTab = {
        Toggle = function() end,
        Slider = function() end,
        Section = function() end,
        Input = function() return { Set = function() end } end,
        Button = function() end,
        Dropdown = function() end,
        Keybind = function() end,
        Paragraph = function() return { SetTitle = function() end, SetDesc = function() end } end,
    }
    Window = {
        Tab = function() return dummyTab end,
        Destroy = function() end,
        EditOpenButton = function() end,
    }
end

pcall(function()
    if Window and Window.EditOpenButton then
        Window:EditOpenButton({
            Title = "Open tod999 Hub",
            Icon = "rbxassetid://100123404165551",
            Color = ColorSequence.new(Color3.fromRGB(255, 15, 123), Color3.fromRGB(248, 155, 41)),
            Enabled = true,
            Draggable = true,
        })
    end
end)

local function SafeNotify(title, content, duration)
    pcall(function()
        if WindUI and WindUI.Notify then
            WindUI:Notify({
                Title = title,
                Content = content,
                Duration = duration or 3
            })
        end
    end)
end

-- [[ GLOBAL CONFIG ]] --
getgenv().TungTungConfig = {
    Enabled = false,
    TargetName = "",
    FlySmoothness = 0.2,
    UnderDist = -5,
    AutoSkill = true,
    AutoClick = true,
    ClickSpeed = 0.05,
    AutoJump = true,
    SafeMode = true,
    LowHealthPercent = 20,
    SafeHeight = 600,
    AutoClickPos = Vector2.new(
        math.floor(Camera.ViewportSize.X / 2),
        math.floor(Camera.ViewportSize.Y / 2)
    ),
    ShowClickPoint = true,
}

-- // จุดแสดงตำแหน่งพิกัดออโต้คลิกบนหน้าจอ
local ClickScreenGui = Instance.new("ScreenGui")
ClickScreenGui.Name = "TOD999_AutoClickPointUI"
ClickScreenGui.ResetOnSpawn = false
ClickScreenGui.IgnoreGuiInset = true

local parentSuccess = pcall(function()
    ClickScreenGui.Parent = game:GetService("CoreGui")
end)
if not parentSuccess then
    ClickScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local AutoClickDot = Instance.new("Frame")
AutoClickDot.Name = "AutoClickPosDot"
AutoClickDot.Parent = ClickScreenGui
AutoClickDot.AnchorPoint = Vector2.new(0.5, 0.5)
AutoClickDot.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
AutoClickDot.BorderSizePixel = 0
AutoClickDot.Size = UDim2.new(0, 10, 0, 10)
AutoClickDot.Position = UDim2.fromOffset(
    getgenv().TungTungConfig.AutoClickPos.X,
    getgenv().TungTungConfig.AutoClickPos.Y
)
AutoClickDot.Visible = false

local DotCorner = Instance.new("UICorner")
DotCorner.CornerRadius = UDim.new(1, 0)
DotCorner.Parent = AutoClickDot

local DotStroke = Instance.new("UIStroke")
DotStroke.Color = Color3.new(1, 1, 1)
DotStroke.Thickness = 1.5
DotStroke.Parent = AutoClickDot

local isPickingClickPos = false
local isUpdatingInputs = false
local ClickXInput, ClickYInput, PickClickPosBtn

local function RefreshAutoClickDot()
    local cfg = getgenv().TungTungConfig
    AutoClickDot.Position = UDim2.fromOffset(cfg.AutoClickPos.X, cfg.AutoClickPos.Y)
    AutoClickDot.Visible = isPickingClickPos or (cfg.ShowClickPoint and (cfg.Enabled and cfg.AutoClick))
end

local function ApplyAutoClickPos(xVal, yVal, syncInputs)
    local currentPos = getgenv().TungTungConfig.AutoClickPos
    local numX = tonumber(xVal)
    local numY = tonumber(yVal)

    local roundedX = numX and math.floor(numX + 0.5) or currentPos.X
    local roundedY = numY and math.floor(numY + 0.5) or currentPos.Y

    getgenv().TungTungConfig.AutoClickPos = Vector2.new(roundedX, roundedY)
    RefreshAutoClickDot()

    if syncInputs and not isUpdatingInputs then
        isUpdatingInputs = true
        pcall(function()
            if ClickXInput and ClickXInput.Set then
                ClickXInput:Set(tostring(roundedX))
            end
            if ClickYInput and ClickYInput.Set then
                ClickYInput:Set(tostring(roundedY))
            end
        end)
        task.defer(function()
            isUpdatingInputs = false
        end)
    end
end

---------------------------------------------------------
-- [ TAB: ออโต้ ] --
---------------------------------------------------------
local AutoTab = Window:Tab({ Title = "ออโต้ฟาร์ม", Icon = "bird" })

AutoTab:Toggle({
    Title = "เปิดออโต้ฟาร์มคน (ตัวเดิม)",
    Value = false,
    Callback = function(state)
        getgenv().TungTungConfig.Enabled = state
        RefreshAutoClickDot()
    end
})

AutoTab:Toggle({
    Title = "ออโต้คลิก (ตามพิกัด X, Y)",
    Value = getgenv().TungTungConfig.AutoClick,
    Callback = function(state)
        getgenv().TungTungConfig.AutoClick = state
        RefreshAutoClickDot()
    end
})

AutoTab:Toggle({
    Title = "ออโต้สกิล (1,2,3,4,G)",
    Value = true,
    Callback = function(state) getgenv().TungTungConfig.AutoSkill = state end
})

AutoTab:Slider({
    Title = "ระยะห่างจากตัวศัตรู",
    Step = 1,
    Value = { Min = -20, Max = 20, Default = -5 },
    Callback = function(v) getgenv().TungTungConfig.UnderDist = v end
})

AutoTab:Section({ Title = "ตั้งค่าพิกัดออโต้คลิก (X, Y)" })

ClickXInput = AutoTab:Input({
    Title = "พิกัด X ออโต้คลิก",
    Placeholder = tostring(getgenv().TungTungConfig.AutoClickPos.X),
    Value = tostring(getgenv().TungTungConfig.AutoClickPos.X),
    Callback = function(text)
        if isUpdatingInputs then return end
        local num = tonumber(text)
        if num then
            ApplyAutoClickPos(num, getgenv().TungTungConfig.AutoClickPos.Y, false)
        end
    end
})

ClickYInput = AutoTab:Input({
    Title = "พิกัด Y ออโต้คลิก",
    Placeholder = tostring(getgenv().TungTungConfig.AutoClickPos.Y),
    Value = tostring(getgenv().TungTungConfig.AutoClickPos.Y),
    Callback = function(text)
        if isUpdatingInputs then return end
        local num = tonumber(text)
        if num then
            ApplyAutoClickPos(getgenv().TungTungConfig.AutoClickPos.X, num, false)
        end
    end
})

PickClickPosBtn = AutoTab:Button({
    Title = "ตั้งพิกัดออโต้คลิก (รอ 3 วิ -> แตะหน้าจอ)",
    Desc = "กดปุ่ม รอ 3 วินาที แล้วแตะหรือคลิกจุดที่ต้องการให้ออโต้คลิก",
    Callback = function()
        if isPickingClickPos then return end
        isPickingClickPos = true

        task.spawn(function()
            AutoClickDot.Visible = true
            AutoClickDot.BackgroundColor3 = Color3.fromRGB(255, 220, 0)

            for remaining = 3, 1, -1 do
                SafeNotify("ตั้งพิกัดออโต้คลิก", string.format("รอ %d วินาที...", remaining), 1)
                task.wait(1)
            end

            SafeNotify("ตั้งพิกัดออโต้คลิก", "แตะหรือคลิกบนหน้าจอเพื่อเลือกพิกัดเลย!", 3)

            local pickedPos = nil
            local conn
            conn = UserInputService.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                    pickedPos = Vector2.new(input.Position.X, input.Position.Y)
                    if conn then
                        conn:Disconnect()
                        conn = nil
                    end
                end
            end)

            local deadline = os.clock() + 8
            while not pickedPos and os.clock() < deadline do
                task.wait(0.05)
            end

            if conn then
                conn:Disconnect()
                conn = nil
            end

            AutoClickDot.BackgroundColor3 = Color3.fromRGB(255, 50, 50)

            if pickedPos then
                ApplyAutoClickPos(pickedPos.X, pickedPos.Y, true)
                SafeNotify(
                    "บันทึกพิกัดสำเร็จ",
                    string.format(
                        "พิกัดออโต้คลิก: X = %d, Y = %d",
                        getgenv().TungTungConfig.AutoClickPos.X,
                        getgenv().TungTungConfig.AutoClickPos.Y
                    ),
                    3
                )
            else
                SafeNotify("หมดเวลา", "ไม่ได้แตะหน้าจอภายใน 8 วินาที ลองใหม่อีกครั้ง", 3)
            end

            isPickingClickPos = false
            RefreshAutoClickDot()
        end)
    end
})

AutoTab:Button({
    Title = "รีเซ็ตพิกัดเป็นกลางจอ",
    Desc = "ตั้งพิกัด X, Y กลับไปที่กึ่งกลางหน้าจอ",
    Callback = function()
        ApplyAutoClickPos(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2, true)
        SafeNotify(
            "รีเซ็ตพิกัดแล้ว",
            string.format(
                "X = %d, Y = %d",
                getgenv().TungTungConfig.AutoClickPos.X,
                getgenv().TungTungConfig.AutoClickPos.Y
            ),
            2.5
        )
    end
})

AutoTab:Toggle({
    Title = "แสดงจุดตำแหน่งออโต้คลิก",
    Value = getgenv().TungTungConfig.ShowClickPoint,
    Callback = function(state)
        getgenv().TungTungConfig.ShowClickPoint = state
        RefreshAutoClickDot()
    end
})

-- Logic ฟาร์ม (คงเดิม + คลิกตามพิกัด X, Y)
local function getTarget()
    local target, minHealth = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 and hum.Health < minHealth then
                minHealth = hum.Health
                target = p
            end
        end
    end
    return target
end

RunService.RenderStepped:Connect(function()
    if not getgenv().TungTungConfig.Enabled then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if root and hum then
        if getgenv().TungTungConfig.SafeMode and (hum.Health / hum.MaxHealth) * 100 <= getgenv().TungTungConfig.LowHealthPercent then
            root.CFrame = root.CFrame:Lerp(CFrame.new(root.Position.X, getgenv().TungTungConfig.SafeHeight, root.Position.Z), 0.15)
        else
            local target = getTarget()
            if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                local tRoot = target.Character.HumanoidRootPart
                root.CFrame = root.CFrame:Lerp(tRoot.CFrame * CFrame.new(0, getgenv().TungTungConfig.UnderDist, 0), getgenv().TungTungConfig.FlySmoothness)
                root.CFrame = CFrame.new(root.Position, tRoot.Position)
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.05) do
        if getgenv().TungTungConfig.Enabled then
            if getgenv().TungTungConfig.AutoClick then
                local clickPos = getgenv().TungTungConfig.AutoClickPos
                VIM:SendMouseButtonEvent(clickPos.X, clickPos.Y, 0, true, game, 1)
                task.wait(0.01)
                VIM:SendMouseButtonEvent(clickPos.X, clickPos.Y, 0, false, game, 1)
            end
            if getgenv().TungTungConfig.AutoSkill then
                for _, key in ipairs({Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.G}) do
                    VIM:SendKeyEvent(true, key, false, game)
                    task.wait()
                    VIM:SendKeyEvent(false, key, false, game)
                end
            end
        end
    end
end)

---------------------------------------------------------
-- [ TAB: วาร์ป ] --
---------------------------------------------------------
local Tab = Window:Tab({
    Title = "วาร์ป",
    Icon = "door-open",
    Locked = false,
})

Tab:Button({
    Title = "ไปกลางแมพ",
    Desc = "วาร์ปไปกลางแมพ",
    Callback = function()
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local root = character:WaitForChild("HumanoidRootPart")
        root.CFrame = CFrame.new(144, 440, 15)
    end
})

Tab:Button({
    Title = "ไปบนกำแพง",
    Desc = "วาร์ปไปบนกำแพง",
    Callback = function()
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local root = character:WaitForChild("HumanoidRootPart")
        root.CFrame = CFrame.new(344, 694, 480)
    end
})

---------------------------------------------------------
-- [ TAB: เว็บฮุก (แจ้งเตือน) ] --
---------------------------------------------------------
local WebhookTab = Window:Tab({ Title = "เว็บฮุก", Icon = "webhook" })

local WebhookConfig = {
    Url = "",
    Enabled = false,
    Interval = 60,
    IncludeStats = true,
    IncludeServerInfo = true,
}

local isSendingWebhook = false

local function CleanWebhookUrl(rawText)
    if type(rawText) ~= "string" then return "" end
    return rawText:match("^%s*(.-)%s*$") or ""
end

local function IsValidDiscordWebhook(url)
    if url == "" then return false, "ยังไม่ได้วางลิ้งค์ Discord Webhook" end
    if not url:match("^https?://") then
        return false, "ลิ้งค์ต้องขึ้นต้นด้วย https://"
    end
    if not (url:find("discord.com/api/webhooks/", 1, true) or url:find("discordapp.com/api/webhooks/", 1, true)) then
        return false, "รูปแบบลิ้งค์ Discord Webhook ไม่ถูกต้อง"
    end
    return true, nil
end

local function GetHttpRequestFunction()
    return (syn and syn.request)
        or (http and http.request)
        or http_request
        or request
end

local function GetLeaderstatValue(statsFolder, namesList)
    if not statsFolder then return nil end
    for _, statName in ipairs(namesList) do
        local obj = statsFolder:FindFirstChild(statName)
        if obj and obj:IsA("ValueBase") then
            return tostring(obj.Value)
        end
    end
    return nil
end

local function BuildWebhookPayload()
    local fields = {
        {
            ["name"] = "👤 ผู้เล่น",
            ["value"] = "```" .. LocalPlayer.Name .. " (" .. LocalPlayer.DisplayName .. ")```",
            ["inline"] = true
        }
    }

    if WebhookConfig.IncludeStats then
        local stats = LocalPlayer:FindFirstChild("leaderstats")
        local kills = GetLeaderstatValue(stats, { "Kills", "Kill", "KO", "KOs" }) or "0"
        local deaths = GetLeaderstatValue(stats, { "Deaths", "Death", "Wipe", "Wipes" }) or "0"

        table.insert(fields, {
            ["name"] = "💀 Kills",
            ["value"] = "**" .. kills .. "**",
            ["inline"] = true
        })
        table.insert(fields, {
            ["name"] = "⚰️ Deaths",
            ["value"] = "**" .. deaths .. "**",
            ["inline"] = true
        })
    end

    if WebhookConfig.IncludeServerInfo then
        local pingVal = 0
        pcall(function()
            pingVal = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)

        local fpsVal = 0
        pcall(function()
            local dt = RunService.RenderStepped:Wait()
            if dt and dt > 0 then
                fpsVal = math.floor(1 / dt)
            end
        end)

        table.insert(fields, {
            ["name"] = "📡 Ping / FPS",
            ["value"] = string.format("**%dms** | **%d FPS**", pingVal, fpsVal),
            ["inline"] = true
        })
        table.insert(fields, {
            ["name"] = "👥 ผู้เล่นในเซิร์ฟ",
            ["value"] = string.format("**%d/%d**", #Players:GetPlayers(), Players.MaxPlayers),
            ["inline"] = true
        })
        table.insert(fields, {
            ["name"] = "🎮 Place ID",
            ["value"] = "```" .. tostring(game.PlaceId) .. "```",
            ["inline"] = true
        })
        table.insert(fields, {
            ["name"] = "🔑 Job ID",
            ["value"] = "```" .. tostring(game.JobId) .. "```",
            ["inline"] = false
        })
    end

    return {
        ["username"] = "tod999 Hub Logger",
        ["embeds"] = {{
            ["title"] = "📊 รายงานสถานะการฟาร์ม (tod999 Hub)",
            ["color"] = 0xff0f7b,
            ["fields"] = fields,
            ["footer"] = { ["text"] = "tod999 Hub | แจ้งเตือนอัตโนมัติ" },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }
end

local function sendFullWebhook(showSuccessNotify)
    if isSendingWebhook then return false end

    local cleanUrl = CleanWebhookUrl(WebhookConfig.Url)
    WebhookConfig.Url = cleanUrl

    local okUrl, urlErr = IsValidDiscordWebhook(cleanUrl)
    if not okUrl then
        SafeNotify("Webhook ผิดพลาด", urlErr, 3.5)
        return false
    end

    local requestFunc = GetHttpRequestFunction()
    if not requestFunc then
        SafeNotify("Webhook ไม่รองรับ", "Executor นี้ไม่รองรับฟังก์ชันส่ง HTTP request", 4)
        return false
    end

    isSendingWebhook = true
    local payload = BuildWebhookPayload()
    local encodeOk, encodedBody = pcall(function()
        return HttpService:JSONEncode(payload)
    end)

    if not encodeOk or not encodedBody then
        isSendingWebhook = false
        SafeNotify("Webhook ผิดพลาด", "แปลงข้อมูล JSON ไม่สำเร็จ", 3)
        return false
    end

    local reqOk, response = pcall(function()
        return requestFunc({
            Url = cleanUrl,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = encodedBody
        })
    end)

    isSendingWebhook = false

    if not reqOk then
        SafeNotify("ส่ง Webhook ไม่สำเร็จ", tostring(response), 4)
        return false
    end

    local statusCode = (type(response) == "table" and (response.StatusCode or response.Status or response.status_code)) or nil
    if statusCode and statusCode ~= 200 and statusCode ~= 204 then
        SafeNotify("Discord ตอบกลับผิดปกติ", "Status Code: " .. tostring(statusCode), 4)
        return false
    end

    if showSuccessNotify then
        SafeNotify("Webhook สำเร็จ", "ส่งรายงานไปยัง Discord เรียบร้อยแล้ว", 3)
    end

    return true
end

WebhookTab:Input({
    Title = "Discord Webhook URL",
    Placeholder = "วางลิ้งค์ https://discord.com/api/webhooks/...",
    Callback = function(text)
        WebhookConfig.Url = CleanWebhookUrl(text)
    end
})

WebhookTab:Slider({
    Title = "ความถี่ในการส่ง (วินาที)",
    Step = 5,
    Value = { Min = 15, Max = 300, Default = 60 },
    Callback = function(v)
        WebhookConfig.Interval = tonumber(v) or 60
    end
})

WebhookTab:Toggle({
    Title = "รวมข้อมูล Kills / Deaths",
    Value = true,
    Callback = function(state)
        WebhookConfig.IncludeStats = state
    end
})

WebhookTab:Toggle({
    Title = "รวมข้อมูล Ping / FPS / เซิร์ฟเวอร์",
    Value = true,
    Callback = function(state)
        WebhookConfig.IncludeServerInfo = state
    end
})

WebhookTab:Toggle({
    Title = "เปิดส่งข้อมูลอัตโนมัติ",
    Value = false,
    Callback = function(state)
        WebhookConfig.Enabled = state
        if state then
            local okUrl, urlErr = IsValidDiscordWebhook(CleanWebhookUrl(WebhookConfig.Url))
            if not okUrl then
                SafeNotify("แจ้งเตือน Webhook", urlErr .. " (ระบบจะเริ่มส่งเมื่อใส่ลิ้งค์ถูกต้อง)", 3.5)
            else
                SafeNotify("Webhook", string.format("เริ่มส่งข้อมูลทุก %d วินาที", WebhookConfig.Interval), 3)
            end
        else
            SafeNotify("Webhook", "หยุดการส่งข้อมูลอัตโนมัติแล้ว", 2.5)
        end
    end
})

WebhookTab:Button({
    Title = "ทดลองส่งตอนนี้",
    Desc = "ทดสอบส่งรายงานเข้า Discord ทันทีและเช็กสถานะ",
    Callback = function()
        sendFullWebhook(true)
    end
})

task.spawn(function()
    local elapsed = 0
    while task.wait(1) do
        if WebhookConfig.Enabled then
            elapsed += 1
            if elapsed >= WebhookConfig.Interval then
                elapsed = 0
                sendFullWebhook(false)
            end
        else
            elapsed = 0
        end
    end
end)

---------------------------------------------------------
-- [ TAB: เกี่ยวกับ (Credits) ] --
---------------------------------------------------------
local AboutTab = Window:Tab({ Title = "เกี่ยวกับ", Icon = "info" })

AboutTab:Paragraph({ Title = "tod999 Hub", Desc = "เวอร์ชัน: 1.1.0 (Full)\nสถานะ: พร้อมใช้งาน ✅" })
AboutTab:Button({
    Title = "ติดตาม YouTube: Todv2Hud",
    Callback = function() pcall(function() setclipboard("https://www.youtube.com/@Todv2Hud") end) SafeNotify("คัดลอกแล้ว", "คัดลอกลิงก์ YouTube แล้ว", 2) end
})
AboutTab:Button({
    Title = "เข้าร่วม Discord",
    Callback = function() pcall(function() setclipboard("https://discord.gg/nvyjrBwZSE") end) SafeNotify("คัดลอกแล้ว", "คัดลอกลิงก์ Discord แล้ว", 2) end
})

local RunTimeLabel = AboutTab:Paragraph({ Title = "คุณใช้งานมาแล้ว:", Desc = "0 นาที" })
task.spawn(function()
    local startTime = tick()
    while task.wait(60) do
        local elapsed = math.floor((tick() - startTime) / 60)
        RunTimeLabel:SetDesc(elapsed .. " นาที")
    end
end)

AboutTab:Button({
    Title = "ปิดสคริปต์ (Unload)",
    Callback = function()
        getgenv().TungTungConfig.Enabled = false
        if ClickScreenGui then ClickScreenGui:Destroy() end
        Window:Destroy()
    end
})

-- [[ SERVER INFORMATION TAB ]] --
local ServerTab = Window:Tab({
    Title = "เซิร์ฟเวอร์",
    Icon = "server",
})

local PingLabel = ServerTab:Paragraph({ Title = "Ping: ...", Desc = "กำลังโหลด" })
local FPSLabel = ServerTab:Paragraph({ Title = "FPS: ...", Desc = "กำลังโหลด" })
local PlayerCountLabel = ServerTab:Paragraph({ Title = "ผู้เล่น: ...", Desc = "กำลังโหลด" })
local ServerTimeLabel = ServerTab:Paragraph({ Title = "เวลาเซิร์ฟ: ...", Desc = "กำลังโหลด" })

ServerTab:Button({
    Title = "คัดลอก Job ID",
    Callback = function()
        pcall(function() setclipboard(game.JobId) end)
        SafeNotify("สำเร็จ", "คัดลอก Job ID แล้ว", 3)
    end
})

ServerTab:Button({
    Title = "เปลี่ยนเซิร์ฟ (Server Hop)",
    Callback = function()
        local TeleportService = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"
        local success, res = pcall(function() return game:HttpGet(Api) end)
        if success then
            local data = HttpService:JSONDecode(res)
            for _, v in pairs(data.data) do
                if v.playing < v.maxPlayers and v.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, v.id, Players.LocalPlayer)
                    break
                end
            end
        end
    end
})

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local ping = 0
            pcall(function()
                ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            PingLabel:SetTitle("Ping: " .. ping .. " ms")

            local fps = math.floor(1 / RunService.RenderStepped:Wait())
            FPSLabel:SetTitle("FPS: " .. fps)

            local p = #Players:GetPlayers()
            local max = Players.MaxPlayers
            PlayerCountLabel:SetTitle("ผู้เล่น: " .. p .. "/" .. max)

            local t = math.floor(workspace.DistributedGameTime)
            local h = math.floor(t / 3600)
            local m = math.floor((t % 3600) / 60)
            local sec = t % 60
            ServerTimeLabel:SetTitle(string.format("เวลาเซิร์ฟ: %02d:%02d:%02d", h, m, sec))
        end)
    end
end)

-- [[ GAMER MODE TAB ]] --
local GamerTab = Window:Tab({
    Title = "โหมดเกมเมอร์",
    Icon = "zap",
})

local GamerConfig = {
    FPSBoost = false,
    LowGraphics = false,
    HideEffects = false,
    FullBright = false
}

GamerTab:Toggle({
    Title = "FPS Boost (ลบเงา + ลดแลค)",
    Value = false,
    Callback = function(state)
        GamerConfig.FPSBoost = state
        if state then
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            game:GetService("Lighting").GlobalShadows = false
            game:GetService("Lighting").FogEnd = 9e9
        else
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
            game:GetService("Lighting").GlobalShadows = true
        end
    end
})

GamerTab:Toggle({
    Title = "Low Graphics (ลดรายละเอียดแมพ)",
    Value = false,
    Callback = function(state)
        GamerConfig.LowGraphics = state
        if state then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.Material = Enum.Material.Plastic
                    v.Reflectance = 0
                end
            end
        end
    end
})

GamerTab:Toggle({
    Title = "ปิดเอฟเฟค (Particles/Fire)",
    Value = false,
    Callback = function(state)
        GamerConfig.HideEffects = state
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") then
                v.Enabled = not state
            end
        end
    end
})

GamerTab:Toggle({
    Title = "FullBright (สว่างทั้งแมพ)",
    Value = false,
    Callback = function(state)
        GamerConfig.FullBright = state
        if state then
            local Lighting = game:GetService("Lighting")
            Lighting.Brightness = 5
            Lighting.ClockTime = 14
            Lighting.FogEnd = 9e9
        end
    end
})

GamerTab:Button({
    Title = "ลบของรกแมพ (Extreme Boost)",
    Callback = function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Decal") or v:IsA("Texture") then
                v:Destroy()
            end
        end
    end
})

local GamerFPSLabel = GamerTab:Paragraph({
    Title = "FPS: กำลังคำนวณ...",
    Desc = "สถานะความลื่น"
})

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local fps = math.floor(1 / RunService.RenderStepped:Wait())
            GamerFPSLabel:SetTitle("FPS: " .. fps)
            if fps > 50 then
                GamerFPSLabel:SetDesc("🟢 ลื่นจัด")
            elseif fps > 30 then
                GamerFPSLabel:SetDesc("🟡 พอใช้")
            else
                GamerFPSLabel:SetDesc("🔴 กระตุก")
            end
        end)
    end
end)
