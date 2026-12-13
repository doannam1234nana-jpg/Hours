-- Cross Guild | PlaceId 5732973455 | based on the CoreScript dump of 2026-12-13
local PLACE_ID = 5732973455

assert(game.PlaceId == PLACE_ID, "Cross Guild: wrong game")
assert(type(getrenv) == "function", "Cross Guild: executor has no getrenv")

local G = getrenv()._G
local shared_env = getgenv and getgenv() or _G
assert(type(G) == "table" and G.Unlocks and G.AllGui and G.AllGui:FindFirstChild("Menu"),
    "Cross Guild: game not loaded yet, run again")

if shared_env.CrossGuildStop then
    shared_env.CrossGuildStop()
end

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local menu = G.AllGui.Menu
local connections = {}
local flags = {
    GodMode = false,
    NoCooldowns = false,
    FastTempo = false,
    Premium = true, -- Mở khóa Gamepass Hands of Time (Client-Side)
}

local function make(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local screen = make("ScreenGui", { Name = "CrossGuild", ResetOnSpawn = false, DisplayOrder = 999 },
    gethui and gethui() or game:GetService("CoreGui"))

-- Hộp thoại cảnh báo "Use at your own risk"
local warnBox = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, 300, 0, 165),
    BackgroundColor3 = Color3.fromRGB(22, 22, 28),
    BorderColor3 = Color3.fromRGB(160, 40, 50),
    BorderSizePixel = 2,
    Active = true,
}, screen)

make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = Color3.fromRGB(120, 30, 40),
    BorderSizePixel = 0,
    Text = "WARNING - CROSS GUILD",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 15,
}, warnBox)

make("TextLabel", {
    Position = UDim2.new(0, 12, 0, 40),
    Size = UDim2.new(1, -24, 0, 72),
    BackgroundTransparency = 1,
    Text = "Use at your own risk.\n\nUnlock Gamepass is Client-Side only\n(Out game = Reset Gamepass).",
    TextColor3 = Color3.fromRGB(230, 230, 235),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextWrapped = true,
}, warnBox)

local acceptBtn = make("TextButton", {
    Position = UDim2.new(0, 14, 1, -40),
    Size = UDim2.new(0.5, -20, 0, 28),
    BackgroundColor3 = Color3.fromRGB(40, 120, 70),
    BorderSizePixel = 0,
    Text = "I Agree (Accept)",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
}, warnBox)

local declineBtn = make("TextButton", {
    Position = UDim2.new(0.5, 6, 1, -40),
    Size = UDim2.new(0.5, -20, 0, 28),
    BackgroundColor3 = Color3.fromRGB(120, 35, 45),
    BorderSizePixel = 0,
    Text = "Decline",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
}, warnBox)

local function initMainUI()
    warnBox:Destroy()
    G.Premium = true

    local window = make("Frame", {
        Position = UDim2.new(0, 60, 0, 40), Size = UDim2.new(0, 250, 0, 315),
        BackgroundColor3 = Color3.fromRGB(22, 22, 28), BorderSizePixel = 0, Active = true,
    }, screen)

    local title = make("TextLabel", {
        Size = UDim2.new(1, -34, 0, 32), BackgroundColor3 = Color3.fromRGB(120, 30, 40),
        BorderSizePixel = 0, Text = "Cross Guild", TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold, TextSize = 16, Active = true,
    }, window)

    local hide = make("TextButton", {
        Position = UDim2.new(1, -34, 0, 0), Size = UDim2.new(0, 34, 0, 32),
        BackgroundColor3 = Color3.fromRGB(90, 20, 30), BorderSizePixel = 0, Text = "-",
        TextColor3 = Color3.new(1, 1, 1), TextSize = 22,
    }, window)

    local reopen = make("TextButton", {
        Position = UDim2.new(0, 60, 0, 40), Size = UDim2.new(0, 40, 0, 40), Visible = false,
        BackgroundColor3 = Color3.fromRGB(120, 30, 40), Text = "CG",
        TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 16,
    }, screen)

    local function page(visible)
        local frame = make("ScrollingFrame", {
            Position = UDim2.new(0, 6, 0, 70), Size = UDim2.new(1, -12, 1, -98), Visible = visible,
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, window)
        make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
        return frame
    end

    local list, unlockPage, talentPage = page(true), page(false), page(false)

    local status = make("TextLabel", {
        Position = UDim2.new(0, 6, 1, -24), Size = UDim2.new(1, -12, 0, 20),
        BackgroundTransparency = 1, Text = "GP: Client-Side (Out = Reset)", TextColor3 = Color3.fromRGB(180, 180, 190),
        Font = Enum.Font.Gotham, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
    }, window)

    local order = 0
    local function control(class, text, parent)
        order = order + 1
        return make(class, {
            Size = UDim2.new(1, -6, 0, 30), LayoutOrder = order, BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(45, 45, 55), Text = text,
            TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.Gotham, TextSize = 13,
        }, parent or list)
    end

    local function button(text, action, parent)
        local b = control("TextButton", text, parent)
        b.Activated:Connect(function()
            local ok, err = pcall(action, b)
            if not ok then
                status.Text = "Error, check F9"
                warn("Cross Guild:", err)
            end
        end)
        return b
    end

    local function toggle(label, key)
        local b = button(label .. (flags[key] and ": ON" or ": OFF"), function(btn)
            flags[key] = not flags[key]
            G[key] = flags[key]
            btn.Text = label .. (flags[key] and ": ON" or ": OFF")
            btn.BackgroundColor3 = flags[key] and Color3.fromRGB(40, 120, 70) or Color3.fromRGB(45, 45, 55)
        end)
        if flags[key] then
            b.BackgroundColor3 = Color3.fromRGB(40, 120, 70)
        end
    end

    local function unmark()
        G.Cheated = false
        local color = Color3.new(1, 1, 1)
        if G.SpeedrunMode == 2 then
            color = Color3.fromHSV(0.4444444444444444, 1, 1)
        end
        G.AllGui.AllFrame.Speedrun.TextColor3 = color
    end

    local function runAdmin(buttonName, text)
        assert(type(firesignal) == "function", "executor has no firesignal")
        local wasCheated = G.Cheated
        local label = G.AllGui.AllFrame.Speedrun
        local oldColor = label.TextColor3
        G.Cheats = true
        menu.CheatLeft.TextBox.Text = text
        firesignal(menu.CheatLeft[buttonName].Activated)
        task.wait()
        G.Cheated = wasCheated
        label.TextColor3 = oldColor
    end

    button("Show/Hide Admin Menu", function()
        local show = not menu.CheatLeft.Visible
        G.Cheats = true
        menu.CheatLeft.Visible = show
        menu.CheatRight.Visible = show
        status.Text = show and "Open the game Menu (M)" or "Admin menu hidden"
    end)

    toggle("God Mode", "GodMode")
    toggle("No Cooldown", "NoCooldowns")
    toggle("Fast Tempo", "FastTempo")

    button("Kill All", function()
        local count = 0
        for _, entity in pairs(G.Entities) do
            local team = entity.DamageTeam
            local hostile = (team and team ~= 1) or entity.Multiplayer
            if hostile and entity.WorldId == 1 and entity.Resources then
                entity.Resources.Health = 0
                count = count + 1
            end
        end
        status.Text = "Killed " .. count
    end)

    button("Unmark Cheated", function()
        unmark()
        status.Text = "Cheated mark removed"
    end)

    local input = control("TextBox", "")
    input.PlaceholderText = "command / boss name / talent #"
    input.ClearTextOnFocus = false

    local confirmWipe = -math.huge
    button("Run Admin Command", function()
        local text = input.Text
        if text == "" then
            status.Text = "Type a command first"
            return
        end
        if text == "wipedata" and os.clock() - confirmWipe > 4 then
            confirmWipe = os.clock()
            status.Text = "WIPES SAVE! Tap again"
            return
        end
        runAdmin("Talent", text)
        status.Text = "Sent: " .. text
    end)

    local GAMEPASS_ONLY = {
        Class8 = true, Time3 = true, Time4 = true, Time7 = true, Time8 = true, Time11 = true,
        Time12 = true, Time15 = true, Time16 = true, Time19 = true, Time20 = true, Time21 = true,
        Time22 = true, Time23 = true, Time24 = true,
    }

    local function clear(frame)
        for _, child in ipairs(frame:GetChildren()) do
            if not child:IsA("UIListLayout") then
                child:Destroy()
            end
        end
    end

    local function unlockables()
        local result = {}
        for _, folder in ipairs({ "Classes", "Classes2", "Times", "Times2" }) do
            local names = {}
            for _, child in ipairs(G.AllGui.MainScreen[folder]:GetChildren()) do
                if child:IsA("ImageButton") and child.Name ~= "Class0Unlock" then
                    table.insert(names, child.Name)
                end
            end
            table.sort(names, function(a, b)
                return (tonumber(a:match("%d+")) or 0) < (tonumber(b:match("%d+")) or 0)
            end)
            for _, name in ipairs(names) do
                table.insert(result, name)
            end
        end
        return result
    end

    local function needsGamepass(name)
        return GAMEPASS_ONLY[name] and not G.Premium
    end

    local function setUnlocked(name, unlocked)
        G.Unlocks[name] = unlocked
        local b = G.Buttons[name]
        if not b then
            return
        end
        local color = Color3.new(0.5, 0.5, 0.5)
        if unlocked then
            if G.TimeHues[name] then
                local sat = (name == "Class8" and 0) or (name == "Class01" and 0.5) or 1
                color = Color3.fromHSV(G.TimeHues[name], sat, 1)
            else
                color = G.Buttons[G.Class].BorderColor3
            end
        end
        b.BorderColor3 = color
        b.ImageColor3 = color
    end

    local function displayName(name)
        return (G.MenuConfig.Title[name] or name) .. " (" .. name .. ")"
    end

    local confirmAll = -math.huge
    local function buildUnlocks()
        clear(unlockPage)

        -- Nút Gamepass kèm ghi chú Only Client-Side (Out = Reset)
        local gpBtn = button("GP (Client-Side | Out=Reset): " .. (flags.Premium and "ON" or "OFF"), function(b)
            flags.Premium = not flags.Premium
            G.Premium = flags.Premium
            b.Text = "GP (Client-Side | Out=Reset): " .. (flags.Premium and "ON" or "OFF")
            b.BackgroundColor3 = flags.Premium and Color3.fromRGB(40, 120, 70) or Color3.fromRGB(45, 45, 55)
            buildUnlocks()
            status.Text = flags.Premium and "GP: Client-Side (Out = Reset)" or "Gamepass locked"
        end, unlockPage)
        gpBtn.TextSize = 12
        gpBtn.BackgroundColor3 = flags.Premium and Color3.fromRGB(40, 120, 70) or Color3.fromRGB(45, 45, 55)

        button("UNLOCK ALL (saves)", function()
            if os.clock() - confirmAll > 4 then
                confirmAll = os.clock()
                status.Text = "Permanent! Tap again"
                return
            end
            flags.Premium = true
            G.Premium = true

            local count = 0
            for _, name in ipairs(unlockables()) do
                if not needsGamepass(name) and not G.Unlocks[name] then
                    setUnlocked(name, true)
                    count = count + 1
                end
            end
            if count > 0 then
                G.SaveRequest()
            end
            buildUnlocks()
            status.Text = "Unlocked " .. count .. " (GP=Client)"
        end, unlockPage)

        for _, name in ipairs(unlockables()) do
            local function caption()
                if needsGamepass(name) then
                    return displayName(name) .. " - gamepass"
                end
                local gpTag = GAMEPASS_ONLY[name] and " [GP]" or ""
                return (G.Unlocks[name] and "[x] " or "[ ] ") .. displayName(name) .. gpTag
            end
            button(caption(), function(b)
                if needsGamepass(name) then
                    status.Text = "Enable GP button above"
                    return
                end
                setUnlocked(name, not G.Unlocks[name])
                G.SaveRequest()
                b.Text = caption()
                status.Text = name .. (G.Unlocks[name] and " unlocked" or " locked")
            end, unlockPage)
        end
    end

    local function currentHost()
        if G.GameState == "MainScreen" then
            return nil
        end
        return G.Entities[1]
    end

    local function talentIds(config)
        local ids = {}
        for id in pairs(config) do
            if type(id) == "number" then
                table.insert(ids, id)
            end
        end
        table.sort(ids)
        return ids
    end

    local function buildTalents()
        clear(talentPage)
        local host = currentHost()
        local config = host and G.TalentConfig[G.Class]
        button("Refresh list", buildTalents, talentPage)
        if not config then
            status.Text = "Start a run first"
            return
        end

        button("ADD ALL TALENTS", function()
            assert(currentHost(), "no active run")
            for _, id in ipairs(talentIds(config)) do
                G.AddTalent(id, true)
            end
            buildTalents()
            status.Text = "All talents added"
        end, talentPage)

        for _, id in ipairs(talentIds(config)) do
            local name = id .. ". " .. tostring(config[id].Title)
            button((host.Talents[id] and "[x] " or "[ ] ") .. name, function(b)
                assert(currentHost(), "no active run")
                G.AddTalent(id, true)
                b.Text = "[x] " .. name
                status.Text = "Added " .. tostring(config[id].Title)
            end, talentPage)
        end
    end

    local tabs = {
        { "Main", list },
        { "Unlocks", unlockPage, buildUnlocks },
        { "Talents", talentPage, buildTalents },
    }
    for index, tab in ipairs(tabs) do
        local b = make("TextButton", {
            Position = UDim2.new((index - 1) / 3, 4, 0, 36), Size = UDim2.new(1 / 3, -8, 0, 28),
            BackgroundColor3 = Color3.fromRGB(70, 30, 40), BorderSizePixel = 0, Text = tab[1],
            TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 13,
        }, window)
        b.Activated:Connect(function()
            for _, other in ipairs(tabs) do
                other[2].Visible = other == tab
            end
            if tab[3] then
                local ok, err = pcall(tab[3])
                if not ok then
                    status.Text = "Error, check F9"
                    warn("Cross Guild:", err)
                end
            end
        end)
    end

    table.insert(connections, RunService.Heartbeat:Connect(function()
        for key, enabled in pairs(flags) do
            if enabled then
                G[key] = true
            end
        end
    end))

    local dragInput, dragStart, startPosition
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragInput, dragStart, startPosition = i, i.Position, window.Position
        end
    end)
    table.insert(connections, UserInputService.InputChanged:Connect(function(i)
        if not dragInput then
            return
        end
        local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
            and i.UserInputType == Enum.UserInputType.MouseMovement
        if i == dragInput or isMouse then
            local delta = i.Position - dragStart
            window.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(i)
        if dragInput and (i == dragInput or i.UserInputType == dragInput.UserInputType) then
            dragInput = nil
        end
    end))

    hide.Activated:Connect(function()
        reopen.Position = window.Position
        window.Visible, reopen.Visible = false, true
    end)
    reopen.Activated:Connect(function()
        window.Visible, reopen.Visible = true, false
    end)

    shared_env.CrossGuildStop = function()
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        for key, enabled in pairs(flags) do
            if enabled then
                G[key] = false
            end
        end
        screen:Destroy()
        shared_env.CrossGuildStop = nil
    end
end

acceptBtn.Activated:Connect(initMainUI)

declineBtn.Activated:Connect(function()
    screen:Destroy()
    shared_env.CrossGuildStop = nil
end)