

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local runService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local camera = workspace.CurrentCamera
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local connection
connection = RunService.RenderStepped:Connect(function(dt)
	rotation = (rotation + dt * 220) % 360
	spinner.Rotation = rotation

	local color = Color3.fromRGB(255, 255, 255)
	stroke.Color = color
	neonRing.ImageColor3 = color
	pulse.BackgroundColor3 = color
	label.TextColor3 = color
	subLabel.TextColor3 = color

	-- Partikülleri yukarı kaydır
	for _, p in pairs(particles) do
		local pos = p.Position
		local newY = pos.Y.Scale - dt * particleSpeed
		if newY < 0 then
			newY = 1
			p.Position = UDim2.new(math.random(), 0, newY, 0)
		else
			p.Position = UDim2.new(pos.X.Scale, 0, newY, 0)
		end
	end
end)

-- === WELCOME GUI (Başlangıçta gizli) ===
local welcomeGui = Instance.new("ScreenGui")
welcomeGui.Name = "WelcomeGui"
welcomeGui.IgnoreGuiInset = true
welcomeGui.ResetOnSpawn = false
welcomeGui.Enabled = false
welcomeGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local finalText = Instance.new("TextLabel")
finalText.Size = UDim2.new(1, 0, 1, 0)
finalText.Position = UDim2.new(0, 0, 0, 0)
finalText.BackgroundTransparency = 1
finalText.Text = "HOŞ GELDİNİZ!"
finalText.TextColor3 = Color3.fromRGB(245, 245, 245)
finalText.Font = Enum.Font.GothamBlack
finalText.TextSize = 90
finalText.TextStrokeColor3 = Color3.fromRGB(180, 180, 180)
finalText.TextStrokeTransparency = 0
finalText.AnchorPoint = Vector2.new(0.5, 0.5)
finalText.Position = UDim2.new(0.5, 0, 0.5, 0)
finalText.ZIndex = 20
finalText.TextTransparency = 1
finalText.Parent = welcomeGui

-- Kapanış animasyonu
task.delay(5, function()
	local tween1 = TweenService:Create(frame, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
	})
	local tween2 = TweenService:Create(bg, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
	local tweenMusic = TweenService:Create(music, TweenInfo.new(2), {Volume = 0})

	tween1:Play()
	tween2:Play()
	tweenMusic:Play()

	task.wait(1.4)

	-- Loading GUI tamamen kapandıktan sonra Welcome GUI'yi aç
	loadingGui:Destroy()
	welcomeGui.Enabled = true

	-- HOŞ GELDİNİZ animasyonu
	TweenService:Create(finalText, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
	TweenService:Create(finalText, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextSize = 160}):Play()
end)

-- Welcome GUI 3 saniye açık kalıp kapanacak
task.delay(8, function()
	local fadeOutTween = TweenService:Create(finalText, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 1})
	fadeOutTween:Play()
	fadeOutTween.Completed:Wait()
	welcomeGui:Destroy()
end)


local Players = game:GetService("Players")
local player = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local camera = workspace.CurrentCamera



-- Bildirim GUI'si oluştur
local notificationGui = Instance.new("ScreenGui")
notificationGui.Name = "NotificationGui"
notificationGui.Parent = player:WaitForChild("PlayerGui")
notificationGui.ResetOnSpawn = false
notificationGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function showNotification(text, color)
    -- Önceki bildirimi kaldır
    for _, child in pairs(notificationGui:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    local notification = Instance.new("TextLabel")
    notification.Size = UDim2.new(0, 300, 0, 50)
    notification.Position = UDim2.new(0.5, -150, 0.15, 0)
    notification.BackgroundColor3 = color or Color3.new(0, 0, 0)
    notification.BackgroundTransparency = 0.7
    notification.TextColor3 = Color3.new(1, 1, 1)
    notification.Font = Enum.Font.GothamBold
    notification.TextSize = 24
    notification.Text = text or "Bildirim"
    notification.TextStrokeTransparency = 0.7
    notification.Parent = notificationGui

    delay(3, function()
        if notification then
            notification:Destroy()
        end
    end)
end

local aimbotEnabled = false
local lockedTarget = nil
local fovValue = 90

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.E then
        aimbotEnabled = not aimbotEnabled

        if aimbotEnabled then
            if not lockedTarget then
                local shortestDistance = math.huge
                local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
                local localChar = player.Character
                if localChar and localChar:FindFirstChild("HumanoidRootPart") then
                    for _, p in pairs(Players:GetPlayers()) do
                        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Head") then
                            local headPos, onScreen = camera:WorldToViewportPoint(p.Character.Head.Position)
                            if onScreen then
                                local distFromCenter = (Vector2.new(headPos.X, headPos.Y) - screenCenter).Magnitude
                                if distFromCenter < fovValue and distFromCenter < shortestDistance then
                                    shortestDistance = distFromCenter
                                    lockedTarget = p
                                end
                            end
                        end
                    end
                end
            end
            showNotification("Aimbot Açıldı", Color3.fromRGB(0, 255, 0))
        else
            lockedTarget = nil
            showNotification("Aimbot Kapandı", Color3.fromRGB(255, 0, 0))
        end
    end
end)



local notificationLabel = Instance.new("TextLabel", player.PlayerGui)
notificationLabel.Size = UDim2.new(0, 250, 0, 40)
notificationLabel.Position = UDim2.new(0.5, -125, 0.15, 0) -- Ekranın üst orta kısmı
notificationLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
notificationLabel.BackgroundTransparency = 0.5
notificationLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
notificationLabel.Font = Enum.Font.GothamBold
notificationLabel.TextSize = 20
notificationLabel.TextTransparency = 1 -- Başta görünmez
notificationLabel.BorderSizePixel = 0
notificationLabel.AnchorPoint = Vector2.new(0.5, 0)
notificationLabel.ZIndex = 9999

-- Bildirim için ses objesi (bip sesi)
local notificationSound = Instance.new("Sound", player.PlayerGui)
notificationSound.SoundId = "rbxassetid://911882243" -- Roblox bip sesi id'si
notificationSound.Volume = 0.5

-- Bildirim gösterme fonksiyonu
local function showNotification(text)
    notificationLabel.Text = text
    -- Görünür yap
    TweenService:Create(notificationLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0, BackgroundTransparency = 0.3}):Play()
    wait(1.5) -- 1.5 saniye bekle
    -- Kaybolmasını sağla
    TweenService:Create(notificationLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 1, BackgroundTransparency = 0.5}):Play()
end

-- Bildirim sesi oynatma fonksiyonu
local function playNotificationSound()
    notificationSound:Play()
end

local ScreenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
ScreenGui.ResetOnSpawn = false
ScreenGui.Enabled = true

-- Ana Frame ve Çerçeve
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 500, 0, 500)
MainFrame.Position = UDim2.new(0.3, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.BackgroundTransparency = 0.7
MainFrame.BorderSizePixel = 0
local mainCorner = Instance.new("UICorner", MainFrame)
mainCorner.CornerRadius = UDim.new(0, 12)

local BorderFrame = Instance.new("Frame", ScreenGui)
BorderFrame.Size = UDim2.new(0, 506, 0, 506)
BorderFrame.Position = UDim2.new(MainFrame.Position.X.Scale, MainFrame.Position.X.Offset - 3, MainFrame.Position.Y.Scale, MainFrame.Position.Y.Offset - 3)
BorderFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
BorderFrame.BorderSizePixel = 0
local borderCorner = Instance.new("UICorner", BorderFrame)
borderCorner.CornerRadius = UDim.new(0, 14)
BorderFrame.ZIndex = MainFrame.ZIndex - 1

-- "Yapan_Batu" Yazısı
local labelBatu = Instance.new("TextLabel", ScreenGui)
labelBatu.Size = UDim2.new(0, 100, 0, 25)
labelBatu.Position = UDim2.new(BorderFrame.Position.X.Scale, BorderFrame.Position.X.Offset + 5, BorderFrame.Position.Y.Scale, BorderFrame.Position.Y.Offset - 28)
labelBatu.BackgroundTransparency = 1
labelBatu.Text = "Yapan_Batu"
labelBatu.Font = Enum.Font.GothamBold
labelBatu.TextSize = 20
labelBatu.TextColor3 = Color3.fromRGB(230, 230, 230)
labelBatu.ZIndex = BorderFrame.ZIndex + 1

-- Kategori Barı
local categoryBar = Instance.new("Frame", MainFrame)
categoryBar.Size = UDim2.new(1, 0, 0, 40)
categoryBar.Position = UDim2.new(0, 0, 0, 0)
categoryBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
categoryBar.BackgroundTransparency = 0.5
categoryBar.BorderSizePixel = 0
local categoryCorner = Instance.new("UICorner", categoryBar)
categoryCorner.CornerRadius = UDim.new(0, 10)

local function createCategoryButton(name, posX)
	local btn = Instance.new("TextButton", categoryBar)
	btn.Size = UDim2.new(0, 110, 1, 0)
	btn.Position = UDim2.new(0, posX, 0, 0)
	btn.Text = name
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 18
	btn.TextColor3 = Color3.fromRGB(230, 230, 230)
	btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	btn.AutoButtonColor = true
	btn.BorderSizePixel = 0
	local corner = Instance.new("UICorner", btn)
	corner.CornerRadius = UDim.new(0, 8)
	
	-- Hover animasyonu
	btn.MouseEnter:Connect(function()
		btn:TweenSize(UDim2.new(0, 115, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.15, true)
		btn.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	end)
	btn.MouseLeave:Connect(function()
		btn:TweenSize(UDim2.new(0, 110, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.15, true)
		btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	end)

	return btn
end

local tpButton = createCategoryButton("-TP-", 0)
local whButton = createCategoryButton("-WH-", 115)
local aimButton = createCategoryButton("-AİM-", 230)
local flyButton = createCategoryButton("-FLY-", 345)

-- Paneller oluşturma
local function createPanel()
	local pnl = Instance.new("Frame", MainFrame)
	pnl.Size = UDim2.new(1, 0, 1, -40)
	pnl.Position = UDim2.new(1, 0, 0, 40) -- Başta gizli, sağda
	pnl.BackgroundTransparency = 0.7
	pnl.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	pnl.Visible = false
	local corner = Instance.new("UICorner", pnl)
	corner.CornerRadius = UDim.new(0, 10)
	return pnl
end

local tpPanel = createPanel()
local whPanel = createPanel()
local aimPanel = createPanel()
local flyPanel = createPanel()

-- Slider ve label oluşturma
local fovValue = 90

local sliderFrame = Instance.new("Frame", aimPanel)
sliderFrame.Size = UDim2.new(0.8, 0, 0, 60)
sliderFrame.Position = UDim2.new(0.1, 0, 0.3, 0)
sliderFrame.BackgroundTransparency = 0.3
sliderFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
sliderFrame.BorderSizePixel = 0
local sliderCorner = Instance.new("UICorner", sliderFrame)
sliderCorner.CornerRadius = UDim.new(0, 8)

local sliderLabel = Instance.new("TextLabel", sliderFrame)
sliderLabel.Size = UDim2.new(1, 0, 0.4, 0)
sliderLabel.Position = UDim2.new(0, 0, 0, 0)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Text = "Aimbot FOV: "..fovValue
sliderLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
sliderLabel.Font = Enum.Font.GothamBold
sliderLabel.TextSize = 20
sliderLabel.TextXAlignment = Enum.TextXAlignment.Center
sliderLabel.TextYAlignment = Enum.TextYAlignment.Center

local sliderBar = Instance.new("Frame", sliderFrame)
sliderBar.Size = UDim2.new(1, -20, 0, 10)
sliderBar.Position = UDim2.new(0, 10, 0, 35)
sliderBar.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
sliderBar.BorderSizePixel = 0
local sliderBarCorner = Instance.new("UICorner", sliderBar)
sliderBarCorner.CornerRadius = UDim.new(0, 5)

local sliderFill = Instance.new("Frame", sliderBar)
sliderFill.Size = UDim2.new(fovValue / 180, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(230, 130, 0)
sliderFill.BorderSizePixel = 0
local sliderFillCorner = Instance.new("UICorner", sliderFill)
sliderFillCorner.CornerRadius = UDim.new(0, 5)

local sliderHandle = Instance.new("TextButton", sliderBar)
sliderHandle.Size = UDim2.new(0, 20, 1, 0)
sliderHandle.Position = UDim2.new(fovValue / 180 - (20 / sliderBar.AbsoluteSize.X), 0, 0, 0)
sliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderHandle.BorderSizePixel = 0
local handleCorner = Instance.new("UICorner", sliderHandle)
handleCorner.CornerRadius = UDim.new(0, 10)
sliderHandle.Text = ""
sliderHandle.AutoButtonColor = false

local dragging = false

sliderHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
	end
end)

sliderHandle.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local mouseX = input.Position.X
		local barPos = sliderBar.AbsolutePosition.X
		local barSize = sliderBar.AbsoluteSize.X

		local relativeX = math.clamp(mouseX - barPos, 0, barSize)
		local newFov = math.floor((relativeX / barSize) * 180)

		fovValue = newFov
		sliderLabel.Text = "Aimbot FOV: " .. tostring(fovValue)
		sliderFill.Size = UDim2.new(relativeX / barSize, 0, 1, 0)
		sliderHandle.Position = UDim2.new(relativeX / barSize - (sliderHandle.AbsoluteSize.X / barSize), 0, 0, 0)
	end
end)
local infoLabel = Instance.new("TextLabel", aimPanel)
infoLabel.Size = UDim2.new(0.8, 0, 0, 40)
infoLabel.Position = UDim2.new(sliderFrame.Position.X.Scale, sliderFrame.Position.X.Offset, sliderFrame.Position.Y.Scale, sliderFrame.Position.Y.Offset + sliderFrame.Size.Y.Offset + 5)
infoLabel.BackgroundTransparency = 1
infoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
infoLabel.Font = Enum.Font.GothamBold
infoLabel.TextSize = 16
infoLabel.TextWrapped = true
infoLabel.Text = [[AimBot'u açmak için "E" Tuşuna Basınız
Kapatmak için ise "E" Tuşuna basınız]]
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.TextXAlignment = Enum.TextXAlignment.Center




-- TP Panel İçeriği
local dropdownFrame = Instance.new("Frame", tpPanel)
dropdownFrame.Size = UDim2.new(0, 200, 1, 0)
dropdownFrame.Position = UDim2.new(0, 0, 0, 0)
dropdownFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
local dropdownCorner = Instance.new("UICorner", dropdownFrame)
dropdownCorner.CornerRadius = UDim.new(0, 8)

local selectedLabel = Instance.new("TextLabel", dropdownFrame)
selectedLabel.Size = UDim2.new(1, -10, 0, 30)
selectedLabel.Position = UDim2.new(0, 5, 0, 5)
selectedLabel.BackgroundTransparency = 1
selectedLabel.Text = "Oyuncu seçilmedi"
selectedLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
selectedLabel.Font = Enum.Font.Gotham
selectedLabel.TextSize = 18
selectedLabel.TextXAlignment = Enum.TextXAlignment.Left

local listFrame = Instance.new("ScrollingFrame", dropdownFrame)
listFrame.Size = UDim2.new(1, -10, 1, -45)
listFrame.Position = UDim2.new(0, 5, 0, 40)
listFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
listFrame.BorderSizePixel = 0
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.ScrollBarThickness = 6
local listCorner = Instance.new("UICorner", listFrame)
listCorner.CornerRadius = UDim.new(0, 8)

local selectedPlayer = nil

local function updateList()
	for _, child in pairs(listFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local yPos = 0
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= player then
			local btn = Instance.new("TextButton")
			btn.Parent = listFrame
			btn.Size = UDim2.new(1, 0, 0, 30)
			btn.Position = UDim2.new(0, 0, 0, yPos)
			btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
			btn.TextColor3 = Color3.fromRGB(230, 230, 230)
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 18
			btn.Text = p.Name
			btn.AutoButtonColor = true
			btn.BorderSizePixel = 0
			local btnCorner = Instance.new("UICorner", btn)
			btnCorner.CornerRadius = UDim.new(0, 6)

			btn.MouseEnter:Connect(function()
				btn.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
			end)
			btn.MouseLeave:Connect(function()
				btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
			end)

			btn.MouseButton1Click:Connect(function()
				selectedPlayer = p
				selectedLabel.Text = "Seçildi: " .. p.Name
			end)

			yPos = yPos + 35
		end
	end

	listFrame.CanvasSize = UDim2.new(0, 0, 0, yPos)
end

updateList()

local teleportButton = Instance.new("TextButton", tpPanel)
teleportButton.Size = UDim2.new(0, 200, 0, 40)
teleportButton.Position = UDim2.new(0, 210, 0, 10)
teleportButton.Text = "Işınlan / İptal"
teleportButton.BackgroundColor3 = Color3.fromRGB(70, 130, 230)
teleportButton.TextColor3 = Color3.fromRGB(255, 255, 255)
teleportButton.Font = Enum.Font.GothamBold
teleportButton.TextSize = 20
teleportButton.AutoButtonColor = true
teleportButton.BorderSizePixel = 0
local tpBtnCorner = Instance.new("UICorner", teleportButton)
tpBtnCorner.CornerRadius = UDim.new(0, 8)

local isTeleporting = false
local teleportConnection

teleportButton.MouseButton1Click:Connect(function()
	if not selectedPlayer then
		warn("Oyuncu seçilmedi!")
		return
	end

	if isTeleporting then
		isTeleporting = false
		teleportButton.Text = "Işınlan / İptal"
		if teleportConnection then
			teleportConnection:Disconnect()
			teleportConnection = nil
		end
	else
		isTeleporting = true
		teleportButton.Text = "Işınlama Aktif (İptal etmek için tıklayın)"

		local function teleportBehind()
			local localChar = player.Character
			local targetChar = selectedPlayer.Character
			if localChar and targetChar then
				local localHRP = localChar:FindFirstChild("HumanoidRootPart")
				local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
				if localHRP and targetHRP then
					localHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 3)
				end
			end
		end

		teleportBehind()
		teleportConnection = runService.RenderStepped:Connect(teleportBehind)
	end
end)

-- Wallhack Paneli
local wallhackButton = Instance.new("TextButton", whPanel)
wallhackButton.Size = UDim2.new(0, 200, 0, 40)
wallhackButton.Position = UDim2.new(0, 10, 0, 10)
wallhackButton.Text = "Wallhack: Kapalı"
wallhackButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
wallhackButton.TextColor3 = Color3.fromRGB(255, 255, 255)
wallhackButton.Font = Enum.Font.GothamBold
wallhackButton.TextSize = 20
wallhackButton.AutoButtonColor = false
wallhackButton.BorderSizePixel = 0
local whBtnCorner = Instance.new("UICorner", wallhackButton)
whBtnCorner.CornerRadius = UDim.new(0, 8)

local wallhackEnabled = false
local highlights = {}

local function addHighlight(character)
	if highlights[character] then return end

	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 0, 0)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 0.5
	highlight.OutlineTransparency = 0
	highlight.Enabled = false
	highlight.Parent = character
	highlights[character] = highlight
end

local function setupWallhack()
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= player then
			if p.Character then
				addHighlight(p.Character)
			end
			p.CharacterAdded:Connect(function(char)
				addHighlight(char)
			end)
		end
	end
	Players.PlayerAdded:Connect(function(p)
		if p ~= player then
			p.CharacterAdded:Connect(function(char)
				addHighlight(char)
			end)
		end
	end)
end

wallhackButton.MouseButton1Click:Connect(function()
	wallhackEnabled = not wallhackEnabled
	for _, highlight in pairs(highlights) do
		highlight.Enabled = wallhackEnabled
	end
	if wallhackEnabled then
		wallhackButton.Text = "Wallhack: Açık"
		wallhackButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
	else
		wallhackButton.Text = "Wallhack: Kapalı"
		wallhackButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
	end
end)

setupWallhack()
-- Bildirim Gösterme Fonksiyonu
local function showNotification(msg)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 300, 0, 50)
    notif.Position = UDim2.new(0.5, -150, 0.1, 0)
    notif.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    notif.BackgroundTransparency = 0.3
    notif.TextColor3 = Color3.fromRGB(255, 255, 255)
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 24
    notif.Text = msg
    notif.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

    local corner = Instance.new("UICorner", notif)
    corner.CornerRadius = UDim.new(0, 10)

    -- 2 saniye sonra kaybolsun
    task.delay(2, function()
        notif:Destroy()
    end)
end


-- Aimbot kısmı
local aimbotEnabled = false
local lockedTarget = nil -- kitlenilen hedef burada saklanacak
local aimbotEnabled = false
local lockedTarget = nil -- kitlenilen hedef burada saklanacak

-- Bildirim ve Ses Fonksiyonu
local function showNotification(msg)
    -- Ses
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://12222005" -- Roblox'un uyarı sesi
    sound.Volume = 1
    sound.Parent = workspace
    sound:Play()
    game:GetService("Debris"):AddItem(sound, 2)

    -- Bildirim GUI
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 300, 0, 50)
    notif.Position = UDim2.new(0.5, -150, 0.1, 0)
    notif.BackgroundTransparency = 0.3
    notif.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    notif.TextColor3 = Color3.fromRGB(255, 255, 255)
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 24
    notif.Text = msg
    notif.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    notif.TextTransparency = 1
    notif.BackgroundTransparency = 1

    -- Köşe yuvarlama
    local corner = Instance.new("UICorner", notif)
    corner.CornerRadius = UDim.new(0, 10)

    -- Görünür yap
    notif:TweenPosition(UDim2.new(0.5, -150, 0.15, 0), "Out", "Quad", 0.3, true)
    notif:TweenSize(UDim2.new(0, 300, 0, 50), "Out", "Quad", 0.3, true)
    notif.TextTransparency = 0
    notif.BackgroundTransparency = 0.3

    -- 2 saniye sonra sil
    task.delay(2, function()
        notif:TweenPosition(UDim2.new(0.5, -150, 0.1, 0), "In", "Quad", 0.3, true)
        notif:TweenSize(UDim2.new(0, 300, 0, 0), "In", "Quad", 0.3, true)
        task.delay(0.3, function()
            notif:Destroy()
        end)
    end)
end

-- Bildirim Gösterme Fonksiyonu
local function showNotification(msg)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 300, 0, 50)
    notif.Position = UDim2.new(0.5, -150, 0.1, 0)
    notif.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    notif.BackgroundTransparency = 0.3
    notif.TextColor3 = Color3.fromRGB(255, 255, 255)
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 24
    notif.Text = msg
    notif.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

    local corner = Instance.new("UICorner", notif)
    corner.CornerRadius = UDim.new(0, 10)

    -- 2 saniye sonra kaybolsun
    task.delay(2, function()
        notif:Destroy()
    end)
end

-- Bildirim Gösterme Fonksiyonu
local function showNotification(msg)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 300, 0, 50)
    notif.Position = UDim2.new(0.5, -150, 0.1, 0)
    notif.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    notif.BackgroundTransparency = 0.3
    notif.TextColor3 = Color3.fromRGB(255, 255, 255)
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 24
    notif.Text = msg
    notif.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

    local corner = Instance.new("UICorner", notif)
    corner.CornerRadius = UDim.new(0, 10)

    task.delay(2, function()
        notif:Destroy()
    end)
end


local function showNotification(message, color)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 300, 0, 50)
    notif.Position = UDim2.new(0.5, -150, 0.1, 0)
    notif.BackgroundTransparency = 0.3
    notif.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    notif.Text = message
    notif.TextColor3 = color
    notif.Font = Enum.Font.GothamBold
    notif.TextSize = 24
    notif.Parent = ScreenGui

    game:GetService("Debris"):AddItem(notif, 2) -- 2 saniye sonra sil
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.E then
		aimbotEnabled = not aimbotEnabled

		if aimbotEnabled then
			-- Eğer hedef zaten varsa, yenisini seçme
			if not lockedTarget then
				local shortestDistance = math.huge
				local screenCenter = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
				local localChar = player.Character
				if localChar and localChar:FindFirstChild("HumanoidRootPart") then
					for _, p in pairs(Players:GetPlayers()) do
						if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Head") then
							local headPos, onScreen = camera:WorldToViewportPoint(p.Character.Head.Position)
							if onScreen then
								local distFromCenter = (Vector2.new(headPos.X, headPos.Y) - screenCenter).Magnitude
								if distFromCenter < fovValue and distFromCenter < shortestDistance then
									shortestDistance = distFromCenter
									lockedTarget = p
								end
							end
						end
					end
				end
			end
			-- Bildirim kaldırıldı
		else
			lockedTarget = nil
			-- Bildirim kaldırıldı
		end
	end
end)







local fovLabel = Instance.new("TextLabel", aimPanel)
fovLabel.Size = UDim2.new(0, 150, 0, 30)
fovLabel.Position = UDim2.new(0, 10, 0, 10)
fovLabel.BackgroundTransparency = 1
fovLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
fovLabel.Font = Enum.Font.GothamBold
fovLabel.TextSize = 18
fovLabel.Text = "FOV: " .. tostring(math.floor(fovValue))


runService.RenderStepped:Connect(function()
	if aimbotEnabled and lockedTarget and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		if lockedTarget.Character and lockedTarget.Character:FindFirstChild("Head") then
			local headPos = lockedTarget.Character.Head.Position
			camera.CFrame = CFrame.new(camera.CFrame.Position, headPos)
		else
			-- Eğer hedef ölür veya çıkar ise aimbot kapansın ya da hedef sıfırlansın
			lockedTarget = nil
			aimbotEnabled = false
			print("Hedef kaybedildi, aimbot kapandı.")
		end
	end
end)


runService.RenderStepped:Connect(function()
	if aimbotEnabled and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		local closestPlayer = nil
		local shortestDistance = math.huge
		local localPos = player.Character.HumanoidRootPart.Position

		for _, p in pairs(Players:GetPlayers()) do
	if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Head") then
		local headPos = camera:WorldToViewportPoint(p.Character.Head.Position)
		local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
		local distFromCenter = (Vector2.new(headPos.X, headPos.Y) - screenCenter).Magnitude

		if distFromCenter < fovValue and distFromCenter < shortestDistance then
			shortestDistance = distFromCenter
			closestPlayer = p
		end
	end
end


		if closestPlayer and closestPlayer.Character and closestPlayer.Character:FindFirstChild("Head") then
			local headPos = closestPlayer.Character.Head.Position
			camera.CFrame = CFrame.new(camera.CFrame.Position, headPos)
		end
	end
end)

-- Fly Paneli
local flySpeed = 50
local flyEnabled = false
local bodyVelocity

local flySpeedButtons = {}

local speeds = {
	[1] = 50,
	[2] = 100,
	[3] = 150,
	[4] = 200,
}

local function updateFlySpeed(newSpeed)
	flySpeed = newSpeed
	for i, btn in pairs(flySpeedButtons) do
		if speeds[i] == flySpeed then
			btn.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
		else
			btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
		end
	end
end

local labelFly = Instance.new("TextLabel", flyPanel)
labelFly.Size = UDim2.new(1, 0, 0, 30)
labelFly.Position = UDim2.new(0, 10, 0, 10)
labelFly.BackgroundTransparency = 1
labelFly.Text = "Fly Hızı Seçin:"
labelFly.TextColor3 = Color3.fromRGB(230, 230, 230)
labelFly.Font = Enum.Font.Gotham
labelFly.TextSize = 20
labelFly.TextXAlignment = Enum.TextXAlignment.Left

for i = 1, 4 do
	local btn = Instance.new("TextButton", flyPanel)
	btn.Size = UDim2.new(0, 60, 0, 40)
	btn.Position = UDim2.new(0, 10 + (65 * (i - 1)), 0, 50)
	btn.Text = tostring(i)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 22
	btn.TextColor3 = Color3.fromRGB(230, 230, 230)
	btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	btn.BorderSizePixel = 0
	local corner = Instance.new("UICorner", btn)
	corner.CornerRadius = UDim.new(0, 8)
	btn.AutoButtonColor = true
	
	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	end)
	btn.MouseLeave:Connect(function()
		if speeds[i] == flySpeed then
			btn.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
		else
			btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
		end
	end)
	
	btn.MouseButton1Click:Connect(function()
		updateFlySpeed(speeds[i])
	end)
	flySpeedButtons[i] = btn
end

updateFlySpeed(flySpeed)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed then
		if input.KeyCode == Enum.KeyCode.F then
			flyEnabled = not flyEnabled
			if flyEnabled then
				local character = player.Character
				if character and character:FindFirstChild("HumanoidRootPart") then
					bodyVelocity = Instance.new("BodyVelocity")
					bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
					bodyVelocity.Velocity = Vector3.new(0, 0, 0)
					bodyVelocity.Parent = character.HumanoidRootPart
					print("Fly açıldı.")
				end
			else
				if bodyVelocity then
					bodyVelocity:Destroy()
					bodyVelocity = nil
					print("Fly kapandı.")
				end
			end
		end
	end
end)

runService.RenderStepped:Connect(function()
	if flyEnabled and bodyVelocity and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		local moveVec = Vector3.new(0, 0, 0)
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			moveVec = moveVec + (camera.CFrame.LookVector * flySpeed)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			moveVec = moveVec - (camera.CFrame.LookVector * flySpeed)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			moveVec = moveVec - (camera.CFrame.RightVector * flySpeed)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			moveVec = moveVec + (camera.CFrame.RightVector * flySpeed)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			moveVec = moveVec + Vector3.new(0, flySpeed, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			moveVec = moveVec - Vector3.new(0, flySpeed, 0)
		end
		bodyVelocity.Velocity = moveVec
	else
		if bodyVelocity then
			bodyVelocity.Velocity = Vector3.new(0, 0, 0)
		end
	end
end)

-- Panel aç/kapa animasyon fonksiyonu
local function closePanel(panel)
	local tween = TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1})
	tween:Play()
	tween.Completed:Wait()
	panel.Visible = false
	panel.Position = UDim2.new(1, 0, 0, 40)
	panel.BackgroundTransparency = 0.7
end

local function openPanel(panel)
	panel.Position = UDim2.new(1, 0, 0, 40)
	panel.BackgroundTransparency = 1
	panel.Visible = true
	local tween = TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, 40), BackgroundTransparency = 0.7})
	tween:Play()
end

local function togglePanel(panel)
	-- Diğer panelleri kapat
	for _, pnl in pairs({tpPanel, whPanel, aimPanel, flyPanel}) do
		if pnl ~= panel and pnl.Visible then
			closePanel(pnl)
		end
	end

	if panel.Visible then
		closePanel(panel)
	else
		openPanel(panel)
	end
end

-- Butonlar tıklama eventleri
tpButton.MouseButton1Click:Connect(function()
	togglePanel(tpPanel)
end)

whButton.MouseButton1Click:Connect(function()
	togglePanel(whPanel)
end)

aimButton.MouseButton1Click:Connect(function()
	togglePanel(aimPanel)
end)

flyButton.MouseButton1Click:Connect(function()
	togglePanel(flyPanel)
end)

-- GUI Sürükleme
local dragging = false
local dragStartPos
local guiStartPos

MainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStartPos = input.Position
		guiStartPos = MainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

MainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		if dragging then
			local delta = input.Position - dragStartPos
			local newPos = UDim2.new(
				guiStartPos.X.Scale,
				guiStartPos.X.Offset + delta.X,
				guiStartPos.Y.Scale,
				guiStartPos.Y.Offset + delta.Y
			)
			MainFrame.Position = newPos
			BorderFrame.Position = UDim2.new(
				newPos.X.Scale,
				newPos.X.Offset - 3,
				newPos.Y.Scale,
				newPos.Y.Offset - 3
			)
			labelBatu.Position = UDim2.new(
				0,
				5 + newPos.X.Offset - 3,
				0,
				-28 + newPos.Y.Offset - 3
			)
		end
	end
end)

-- Insert tuşu ile GUI aç/kapa
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed then
		if input.KeyCode == Enum.KeyCode.Insert then
			ScreenGui.Enabled = not ScreenGui.Enabled
		end
	end
end)
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local runService = game:GetService("RunService")

local function createNameTag(character, targetPlayer)
	if not character then return end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- Eğer varsa önce eski tagı kaldır
	local existingTag = hrp:FindFirstChild("PlayerNameTag")
	if existingTag then
		existingTag:Destroy()
	end

	-- BillboardGui oluştur
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "PlayerNameTag"
	billboardGui.Adornee = hrp
	billboardGui.Size = UDim2.new(0, 150, 0, 50)
	billboardGui.StudsOffset = Vector3.new(0, 3, 0) -- 3 studs yukarı
	billboardGui.AlwaysOnTop = true
	billboardGui.Parent = hrp

	-- TextLabel oluştur
	local textLabel = Instance.new("TextLabel", billboardGui)
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextStrokeTransparency = 0
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextSize = 14
	textLabel.TextWrapped = true
	textLabel.TextYAlignment = Enum.TextYAlignment.Center
	textLabel.TextXAlignment = Enum.TextXAlignment.Center

	-- Mesafe güncelleme fonksiyonu
	local function updateText()
		if not character or not character.Parent then
			billboardGui:Destroy()
			return
		end
		local localHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if localHRP then
			local dist = (hrp.Position - localHRP.Position).Magnitude
			textLabel.Text = targetPlayer.Name .. "\n" .. string.format("Mesafe: %.1f", dist) .. " stud"
		else
			textLabel.Text = targetPlayer.Name
		end
	end

	-- Her frame mesafeyi güncelle
	local conn
	conn = runService.RenderStepped:Connect(function()
		if not billboardGui or not billboardGui.Parent then
			conn:Disconnect()
			return
		end
		updateText()
	end)
end
-- İsimleri Aç/Kapat Butonu
local isimButton = Instance.new("TextButton", whPanel)
isimButton.Size = UDim2.new(0, 200, 0, 40)
isimButton.Position = UDim2.new(0, 10, 0, 60) -- Wallhack butonunun altına
isimButton.Text = "İsimler: Kapalı"
isimButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
isimButton.TextColor3 = Color3.fromRGB(255, 255, 255)
isimButton.Font = Enum.Font.GothamBold
isimButton.TextSize = 20
Instance.new("UICorner", isimButton).CornerRadius = UDim.new(0, 8)

local isimlerAcik = false
isimButton.MouseButton1Click:Connect(function()
    isimlerAcik = not isimlerAcik
    if isimlerAcik then
        isimButton.Text = "İsimler: Açık"
        isimButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
        -- Burada isimleri gösterme fonksiyonu çağırabilirsin
    else
        isimButton.Text = "İsimler: Kapalı"
        isimButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
        -- Burada isimleri gizleme fonksiyonu çağırabilirsin
    end
end)

-- Can Göstergesi Aç/Kapat Butonu
local canButton = Instance.new("TextButton", whPanel)
canButton.Size = UDim2.new(0, 200, 0, 40)
canButton.Position = UDim2.new(0, 10, 0, 110) -- İsim butonunun altına
canButton.Text = "Can: Kapalı"
canButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
canButton.TextColor3 = Color3.fromRGB(255, 255, 255)
canButton.Font = Enum.Font.GothamBold
canButton.TextSize = 20
Instance.new("UICorner", canButton).CornerRadius = UDim.new(0, 8)

local canAcik = false
canButton.MouseButton1Click:Connect(function()
    canAcik = not canAcik
    if canAcik then
        canButton.Text = "Can: Açık"
        canButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
        -- Burada can barını gösterme fonksiyonu çağırabilirsin
    else
        canButton.Text = "Can: Kapalı"
        canButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
        -- Burada can barını gizleme fonksiyonu çağırabilirsin
    end
end)
-- WH Paneline ek butonlar (İsim ve Can aç/kapa)
local isimButton = Instance.new("TextButton", whPanel)
isimButton.Size = UDim2.new(0, 200, 0, 40)
isimButton.Position = UDim2.new(0, 10, 0, 60)
isimButton.Text = "İsim: Kapalı"
isimButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
isimButton.TextColor3 = Color3.fromRGB(255, 255, 255)
isimButton.Font = Enum.Font.GothamBold
isimButton.TextSize = 20
isimButton.BorderSizePixel = 0
Instance.new("UICorner", isimButton).CornerRadius = UDim.new(0, 8)

local canButton = Instance.new("TextButton", whPanel)
canButton.Size = UDim2.new(0, 200, 0, 40)
canButton.Position = UDim2.new(0, 10, 0, 110)
canButton.Text = "Can: Kapalı"
canButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
canButton.TextColor3 = Color3.fromRGB(255, 255, 255)
canButton.Font = Enum.Font.GothamBold
canButton.TextSize = 20
canButton.BorderSizePixel = 0
Instance.new("UICorner", canButton).CornerRadius = UDim.new(0, 8)

-- İsim ve Can gösterme sistemleri
local isimEnabled = false
local canEnabled = false
local nameTags = {}
local healthBars = {}

-- İsim ekleme fonksiyonu
local function toggleNameTags(state)
    isimEnabled = state
    if isimEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
                local tag = Instance.new("BillboardGui")
                tag.Name = "NameTag"
                tag.Adornee = p.Character.Head
                tag.Size = UDim2.new(0, 200, 0, 50)
                tag.StudsOffset = Vector3.new(0, 2, 0)
                tag.AlwaysOnTop = true
                tag.Parent = p.Character.Head

                local text = Instance.new("TextLabel", tag)
                text.Size = UDim2.new(1, 0, 1, 0)
                text.BackgroundTransparency = 1
                text.Text = p.Name
                text.TextColor3 = Color3.fromRGB(255, 255, 255)
                text.TextStrokeTransparency = 0
                text.Font = Enum.Font.GothamBold
                text.TextSize = 14

                nameTags[p] = tag
            end
        end
    else
        for _, tag in pairs(nameTags) do
            if tag then tag:Destroy() end
        end
        nameTags = {}
    end
end

-- Can ekleme fonksiyonu
local function toggleHealthBars(state)
    canEnabled = state
    if canEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character:FindFirstChild("Head") then
                local barGui = Instance.new("BillboardGui")
                barGui.Name = "HealthBar"
                barGui.Adornee = p.Character.Head
                barGui.Size = UDim2.new(0, 50, 0, 5)
                barGui.StudsOffset = Vector3.new(0, 3, 0)
                barGui.AlwaysOnTop = true
                barGui.Parent = p.Character.Head

                local bg = Instance.new("Frame", barGui)
                bg.Size = UDim2.new(1, 0, 1, 0)
                bg.BackgroundColor3 = Color3.fromRGB(80, 80, 80)

                local fill = Instance.new("Frame", bg)
                fill.Size = UDim2.new(p.Character.Humanoid.Health / p.Character.Humanoid.MaxHealth, 0, 1, 0)
                fill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)

                p.Character.Humanoid.HealthChanged:Connect(function(hp)
                    fill.Size = UDim2.new(hp / p.Character.Humanoid.MaxHealth, 0, 1, 0)
                end)

                healthBars[p] = barGui
            end
        end
    else
        for _, bar in pairs(healthBars) do
            if bar then bar:Destroy() end
        end
        healthBars = {}
    end
end

-- Buton işlevleri
isimButton.MouseButton1Click:Connect(function()
    isimEnabled = not isimEnabled
    toggleNameTags(isimEnabled)
    isimButton.Text = "İsim: " .. (isimEnabled and "Açık" or "Kapalı")
    isimButton.BackgroundColor3 = isimEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(230, 70, 70)
end)

canButton.MouseButton1Click:Connect(function()
    canEnabled = not canEnabled
    toggleHealthBars(canEnabled)
    canButton.Text = "Can: " .. (canEnabled and "Açık" or "Kapalı")
    canButton.BackgroundColor3 = canEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(230, 70, 70)
end)
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(char)
        -- Karakter yüklendiğinde isim ve can göstergesini güncelle
        if isimEnabled then
            -- İsim etiketi ekle
            wait(0.5) -- karakter biraz yüklensin diye
            if p ~= player and char and char:FindFirstChild("Head") then
                -- Önce varsa eskisini sil
                if nameTags[p] then
                    nameTags[p]:Destroy()
                    nameTags[p] = nil
                end
                local tag = Instance.new("BillboardGui")
                tag.Name = "NameTag"
                tag.Adornee = char.Head
                tag.Size = UDim2.new(0, 200, 0, 50)
                tag.StudsOffset = Vector3.new(0, 2, 0)
                tag.AlwaysOnTop = true
                tag.Parent = char.Head

                local text = Instance.new("TextLabel", tag)
                text.Size = UDim2.new(1, 0, 1, 0)
                text.BackgroundTransparency = 1
                text.Text = p.Name
                text.TextColor3 = Color3.fromRGB(255, 255, 255)
                text.TextStrokeTransparency = 0
                text.Font = Enum.Font.GothamBold
                text.TextSize = 14

                nameTags[p] = tag
            end
        end

        if canEnabled then
            wait(0.5)
            if p ~= player and char and char:FindFirstChild("Humanoid") and char:FindFirstChild("Head") then
                -- Önce varsa eskisini sil
                if healthBars[p] then
                    healthBars[p]:Destroy()
                    healthBars[p] = nil
                end
                local barGui = Instance.new("BillboardGui")
                barGui.Name = "HealthBar"
                barGui.Adornee = char.Head
                barGui.Size = UDim2.new(0, 50, 0, 5)
                barGui.StudsOffset = Vector3.new(0, 3, 0)
                barGui.AlwaysOnTop = true
                barGui.Parent = char.Head

                local bg = Instance.new("Frame", barGui)
                bg.Size = UDim2.new(1, 0, 1, 0)
                bg.BackgroundColor3 = Color3.fromRGB(80, 80, 80)

                local fill = Instance.new("Frame", bg)
                fill.Size = UDim2.new(char.Humanoid.Health / char.Humanoid.MaxHealth, 0, 1, 0)
                fill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)

                char.Humanoid.HealthChanged:Connect(function(hp)
                    fill.Size = UDim2.new(hp / char.Humanoid.MaxHealth, 0, 1, 0)
                end)

                healthBars[p] = barGui
            end
        end
    end)
end)
for _, p in pairs(Players:GetPlayers()) do
    p.CharacterAdded:Connect(function(char)
        -- Aynı yukarıdaki mantık
        if isimEnabled then
            wait(0.5)
            if p ~= player and char and char:FindFirstChild("Head") then
                if nameTags[p] then
                    nameTags[p]:Destroy()
                    nameTags[p] = nil
                end
                local tag = Instance.new("BillboardGui")
                tag.Name = "NameTag"
                tag.Adornee = char.Head
                tag.Size = UDim2.new(0, 200, 0, 50)
                tag.StudsOffset = Vector3.new(0, 2, 0)
                tag.AlwaysOnTop = true
                tag.Parent = char.Head

                local text = Instance.new("TextLabel", tag)
                text.Size = UDim2.new(1, 0, 1, 0)
                text.BackgroundTransparency = 1
                text.Text = p.Name
                text.TextColor3 = Color3.fromRGB(255, 255, 255)
                text.TextStrokeTransparency = 0
                text.Font = Enum.Font.GothamBold
                text.TextSize = 14

                nameTags[p] = tag
            end
        end
        if canEnabled then
            wait(0.5)
            if p ~= player and char and char:FindFirstChild("Humanoid") and char:FindFirstChild("Head") then
                if healthBars[p] then
                    healthBars[p]:Destroy()
                    healthBars[p] = nil
                end
                local barGui = Instance.new("BillboardGui")
                barGui.Name = "HealthBar"
                barGui.Adornee = char.Head
                barGui.Size = UDim2.new(0, 50, 0, 5)
                barGui.StudsOffset = Vector3.new(0, 3, 0)
                barGui.AlwaysOnTop = true
                barGui.Parent = char.Head

                local bg = Instance.new("Frame", barGui)
                bg.Size = UDim2.new(1, 0, 1, 0)
                bg.BackgroundColor3 = Color3.fromRGB(80, 80, 80)

                local fill = Instance.new("Frame", bg)
                fill.Size = UDim2.new(char.Humanoid.Health / char.Humanoid.MaxHealth, 0, 1, 0)
                fill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)

                char.Humanoid.HealthChanged:Connect(function(hp)
                    fill.Size = UDim2.new(hp / char.Humanoid.MaxHealth, 0, 1, 0)
                end)

                healthBars[p] = barGui
            end
        end
    end)
end
local tracersEnabled = false
local tracerLines = {}

local function createTracerLine(targetChar)
    if not targetChar or tracerLines[targetChar] then return end
    local line = Drawing.new("Line")
    line.Color = Color3.fromRGB(0, 255, 0) -- yeşil
    line.Thickness = 1.5
    line.Transparency = 1
    tracerLines[targetChar] = line
end

local function removeTracerLine(targetChar)
    if tracerLines[targetChar] then
        tracerLines[targetChar]:Remove()
        tracerLines[targetChar] = nil
    end
end

local function updateTracers()
    local localPlayer = game.Players.LocalPlayer
    local camera = workspace.CurrentCamera
    for _, player in pairs(game.Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("Head") then
            if tracersEnabled then
                createTracerLine(player.Character)
                local line = tracerLines[player.Character]
                local headPos, onScreen = camera:WorldToViewportPoint(player.Character.Head.Position)
                local screenPos = Vector2.new(headPos.X, headPos.Y)

                local screenCenter = Vector2.new(camera.ViewportSize.X / 2, 0) -- ekranın üst ortası (x yarısı, y = 0)

                if onScreen then
                    line.From = screenCenter
                    line.To = screenPos
                    line.Visible = true
                else
                    line.Visible = false
                end
            else
                removeTracerLine(player.Character)
            end
        end
    end
end

game:GetService("RunService").RenderStepped:Connect(updateTracers)
local tracerButton = Instance.new("TextButton", whPanel)
tracerButton.Size = UDim2.new(0, 200, 0, 40)
tracerButton.Position = UDim2.new(0, 220, 0, 10)  -- Yani yatayda 220 piksel sola kaydır (en sağ), üstte 10 piksel
tracerButton.Text = "Tracers: Kapalı"
tracerButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
tracerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
tracerButton.Font = Enum.Font.GothamBold
tracerButton.TextSize = 20
tracerButton.AutoButtonColor = false
tracerButton.BorderSizePixel = 0
local tracerBtnCorner = Instance.new("UICorner", tracerButton)
tracerBtnCorner.CornerRadius = UDim.new(0, 8)

tracerButton.MouseButton1Click:Connect(function()
    tracersEnabled = not tracersEnabled
    if tracersEnabled then
        tracerButton.Text = "Tracers: Açık"
        tracerButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
    else
        tracerButton.Text = "Tracers: Kapalı"
        tracerButton.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
        -- tracers kapandığında çizgileri temizle
        for char, line in pairs(tracerLines) do
            line:Remove()
            tracerLines[char] = nil
        end
    end
end)
local Players = game:GetService("Players")
local runService = game:GetService("RunService")
local localPlayer = Players.LocalPlayer

-- Örnek: Mesafeyi hesaplayan fonksiyon
local function getDistanceToPlayer(targetPlayer)
    if not localPlayer.Character or not targetPlayer.Character then return nil end

    local localHRP = localPlayer.Character:FindFirstChild("HumanoidRootPart")
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if localHRP and targetHRP then
        local distance = (localHRP.Position - targetHRP.Position).Magnitude
        return distance
    end
    return nil
end

-- Örnek kullanım: Mesafeyi sürekli yazdırmak
runService.RenderStepped:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= localPlayer then
            local dist = getDistanceToPlayer(p)
            if dist then
                print(p.Name .. " ile mesafe: " .. string.format("%.1f", dist) .. " stud")
            end
        end
    end
end)
-- WH panelindeki tracersButton varsayalım var, ona göre pozisyon alıyoruz
local tracersButton = whPanel:FindFirstChild("TracersButton") -- veya senin tracers button değişkenin

-- Eğer tracersButton yoksa, konumu elle ayarlayabiliriz, ama varsa aşağıdaki gibi:
local distanceButton = Instance.new("TextButton")
distanceButton.Name = "DistanceToggleButton"
distanceButton.Size = UDim2.new(0, 200, 0, 40)
distanceButton.Position = UDim2.new(0, 10, 0, tracersButton.Position.Y.Offset + tracersButton.Size.Y.Offset + 10) -- tracersButton altında 10 px boşlukla
distanceButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
distanceButton.TextColor3 = Color3.fromRGB(230, 230, 230)
distanceButton.Font = Enum.Font.GothamBold
distanceButton.TextSize = 18
distanceButton.Text = "Mesafeyi Göster: Kapalı"
distanceButton.BorderSizePixel = 0
distanceButton.Parent = whPanel
local corner = Instance.new("UICorner", distanceButton)
corner.CornerRadius = UDim.new(0, 8)
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = game.Players.LocalPlayer

-- Tracer objesi oluşturma fonksiyonu
local function createTracer(player)
    local tracer = Drawing.new("Line")
    tracer.Color = Color3.fromRGB(255, 0, 0)
    tracer.Thickness = 1
    tracer.Transparency = 1

    -- Tracer'ı güncelleme
    local connection
    connection = RunService.RenderStepped:Connect(function()
        -- Hedef geçerli mi?
        if player and player.Character and player.Character:FindFirstChild("Head") then
            local headPos, onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
            if onScreen then
                tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y) -- Alt merkez
                tracer.To = Vector2.new(headPos.X, headPos.Y)
                tracer.Visible = true
            else
                tracer.Visible = false
            end
        else
            tracer:Remove()
            connection:Disconnect()
        end
    end)

    return tracer
end

-- Örnek: tüm oyunculara tracer ekleme
for _, p in ipairs(game.Players:GetPlayers()) do
    if p ~= LocalPlayer then
        createTracer(p)
    end
end

-- Yeni oyuncu girerse tracer ekle
game.Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then
        createTracer(p)
    end
end)
-- Varsayılan FOV değeri
local aimbotFOV = 100

-- AİM kategorine Slider ekleme
AIMCategory:AddSlider({
    Name = "Aimbot FOV",
    Min = 10,
    Max = 500,
    Default = aimbotFOV,
    Callback = function(value)
        aimbotFOV = value
        print("Yeni FOV:", aimbotFOV)
    end
})

-- Hedefin FOV içinde olup olmadığını kontrol eden fonksiyon
local Camera = workspace.CurrentCamera
local LocalPlayer = game.Players.LocalPlayer

local function isInFOV(target)
    if not target.Character or not target.Character:FindFirstChild("Head") then
        return false
    end

    local headPos, onScreen = Camera:WorldToViewportPoint(target.Character.Head.Position)
    if not onScreen then
        return false
    end

    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local targetPos = Vector2.new(headPos.X, headPos.Y)
    local distance = (screenCenter - targetPos).Magnitude

    return distance <= aimbotFOV
end

-- Aimbot hedef bulma örneği
local function getClosestTarget()
    local closest, closestDist = nil, aimbotFOV
    for _, player in ipairs(game.Players:GetPlayers()) do
        if player ~= LocalPlayer and isInFOV(player) then
            local headPos, _ = Camera:WorldToViewportPoint(player.Character.Head.Position)
            local dist = (Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2) - Vector2.new(headPos.X, headPos.Y)).Magnitude
            if dist < closestDist then
                closestDist = dist
                closest = player
            end
        end
    end
    return closest
end
local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Bildirimler için ayrı ScreenGui
local notificationGui = Instance.new("ScreenGui")
notificationGui.Name = "NotificationGui"
notificationGui.Parent = player:WaitForChild("PlayerGui")
notificationGui.ResetOnSpawn = false
notificationGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Bildirim gösterme fonksiyonu
local function showNotification(text, color)
    -- Önce varsa mevcut bildirimleri temizle
    for _, child in pairs(notificationGui:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    local notification = Instance.new("TextLabel")
    notification.Size = UDim2.new(0, 250, 0, 40)
    notification.Position = UDim2.new(0.5, -125, 0.1, 0)
    notification.BackgroundColor3 = color or Color3.new(0, 0, 0)
    notification.BackgroundTransparency = 0.7
    notification.TextColor3 = Color3.new(1, 1, 1)
    notification.Font = Enum.Font.GothamBold
    notification.TextSize = 20
    notification.Text = text or "Bildirim"
    notification.TextStrokeTransparency = 0.7
    notification.Parent = notificationGui

    -- 3 saniye sonra kaybolsun
    delay(3, function()
        if notification then
            notification:Destroy()
        end
    end)
end

-- Kullanımı:
-- showNotification("Aimbot Açıldı", Color3.fromRGB(0,255,0))
-- showNotification("Aimbot Kapandı", Color3.fromRGB(255,0,0))
