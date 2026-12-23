
-- TEMPOHUB | Premium Key Loader
-- Interface graphique

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "TempoHubLoader"
gui.ResetOnSpawn = false

local parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
gui.Parent = parent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(370, 245)
main.Position = UDim2.new(0.5, -185, 0.5, -122)
main.BackgroundColor3 = Color3.fromRGB(15, 13, 23)
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(125, 70, 220)
stroke.Thickness = 1.5
stroke.Parent = main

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
input.Parent = main

Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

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

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(15, 207)
status.Size = UDim2.new(1, -30, 0, 25)
status.BackgroundTransparency = 1
status.Text = "Waiting for license..."
status.TextColor3 = Color3.fromRGB(150, 140, 165)
status.TextSize = 11
status.Font = Enum.Font.Gotham
status.Parent = main

button.MouseButton1Click:Connect(function()
    if input.Text == "" then
        status.Text = "Please enter your license key."
        status.TextColor3 = Color3.fromRGB(255, 90, 90)
        return
    end

    status.Text = "Verification not connected yet."
    status.TextColor3 = Color3.fromRGB(255, 190, 80)
end)

-- Drag window
local dragging = false
local dragStart, startPos

main.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = i.Position
        startPos = main.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = i.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)
