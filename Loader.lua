
-- TEMPOHUB PREMIUM LOADER
-- Version 1.1

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- CONFIG
local API_URL = "https://tempohub-api.kombousha.workers.dev/verify"
local MAIN_URL = "https://raw.githubusercontent.com/kombousha-svg/MyScrip/main/Main.lua"

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "TempoHubLoader"
gui.ResetOnSpawn = false

local parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
gui.Parent = parent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(370, 245)
main.Position = UDim2.new(0.5, -185, 0.5, -122)
main.BackgroundColor3 = Color3.fromRGB(15, 13, 23)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(125, 70, 220)
stroke.Thickness = 1.5
stroke.Parent = main

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 48)
title.BackgroundTransparency = 1
title.Text = "TEMPOHUB"
title.TextColor3 = Color3.fromRGB(185, 130, 255)
title.TextSize = 25
title.Font = Enum.Font.GothamBold
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Position = UDim2.fromOffset(0, 48)
subtitle.Size = UDim2.new(1, 0, 0, 25)
subtitle.BackgroundTransparency = 1
subtitle.Text = "PREMIUM ACCESS"
subtitle.TextColor3 = Color3.fromRGB(145, 135, 160)
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.Parent = main

-- KEY INPUT
local input = Instance.new("TextBox")
input.Position = UDim2.fromOffset(25, 100)
input.Size = UDim2.new(1, -50, 0, 43)
input.BackgroundColor3 = Color3.fromRGB(29, 25, 39)
input.PlaceholderText = "Enter your license key..."
input.PlaceholderColor3 = Color3.fromRGB(130, 120, 145)
input.Text = ""
input.TextColor3 = Color3.new(1, 1, 1)
input.TextSize = 13
input.Font = Enum.Font.Gotham
input.ClearTextOnFocus = false
input.Parent = main

Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

-- VERIFY BUTTON
local button = Instance.new("TextButton")
button.Position = UDim2.fromOffset(25, 158)
button.Size = UDim2.new(1, -50, 0, 42)
button.BackgroundColor3 = Color3.fromRGB(115, 65, 205)
button.Text = "VERIFY LICENSE"
button.TextColor3 = Color3.new(1, 1, 1)
button.TextSize = 13
button.Font = Enum.Font.GothamBold
button.Parent = main

Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

-- STATUS
local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(15, 207)
status.Size = UDim2.new(1, -30, 0, 25)
status.BackgroundTransparency = 1
status.Text = "Waiting for license..."
status.TextColor3 = Color3.fromRGB(150, 140, 165)
status.TextSize = 11
status.Font = Enum.Font.Gotham
status.Parent = main

-- HELPERS
local function setStatus(message, color)
    status.Text = message
    status.TextColor3 = color
end

local function resetButton()
    button.Text = "VERIFY LICENSE"
    button.BackgroundColor3 = Color3.fromRGB(115, 65, 205)
end

local RED = Color3.fromRGB(255, 90, 90)
local PURPLE = Color3.fromRGB(180, 150, 255)
local GREEN = Color3.fromRGB(80, 230, 130)

-- VERIFY
local busy = false

button.MouseButton1Click:Connect(function()
    if busy then return end

    local key = input.Text:match("^%s*(.-)%s*$")

    if key == "" then
        setStatus("Please enter your license key.", RED)
        return
    end

    busy = true
    button.Text = "VERIFYING..."
    button.BackgroundColor3 = Color3.fromRGB(85, 50, 155)
    setStatus("Checking your license...", PURPLE)

    task.spawn(function()
        local http = request or http_request or
            (syn and syn.request)

        if not http then
            setStatus("HTTP not supported.", RED)
            resetButton()
            busy = false
            return
        end

        -- SEND LICENSE TO CLOUDFLARE
        local ok, response = pcall(function()
            return http({
                Url = API_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json"
                },
                Body = HttpService:JSONEncode({
                    key = key
                })
            })
        end)

        if not ok or not response or not response.Body then
            setStatus("Connection error.", RED)
            resetButton()
            busy = false
            return
        end

        -- DECODE RESPONSE
        local decodedOk, data = pcall(function()
            return HttpService:JSONDecode(response.Body)
        end)

        if not decodedOk or type(data) ~= "table" then
            setStatus("Invalid server response.", RED)
            resetButton()
            busy = false
            return
        end

        if data.success ~= true then
            local message = data.message or "Invalid license."
            setStatus(message, RED)
            resetButton()
            busy = false
            return
        end

        -- LICENSE ACCEPTED
        setStatus("License accepted!", GREEN)
        button.Text = "ACCESS GRANTED"
        button.BackgroundColor3 = Color3.fromRGB(45, 150, 85)

        task.wait(1)

        gui:Destroy()

        -- LOAD MAIN SCRIPT
        local loaded, err = pcall(function()
            local source = game:HttpGet(MAIN_URL)

            assert(
                type(source) == "string" and #source > 0,
                "Main.lua is empty or unavailable"
            )

            local scriptFunction = loadstring(source)

            assert(
                scriptFunction,
                "Main.lua compilation failed"
            )

            scriptFunction()
        end)

        if not loaded then
            warn("TempoHub loading error:", err)
        end
    end)
end)

-- DRAG WINDOW
local dragging = false
local dragStart
local startPos

main.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = i.Position
        startPos = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = i.Position - dragStart

        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)
