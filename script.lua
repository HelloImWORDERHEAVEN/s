local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Переменные для джамп буста
local JumpEnabled = false
local JumpConnection = nil
local IsJumping = false
local JumpCooldown = false
local OriginalJumpPower = 50
local SuperJumpPower = 100
local LocalPlayer = player

-- Основной GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MainMenu"
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ResetOnSpawn = false

-- Квадрат для открытия меню (всегда видимый)
local openButton = Instance.new("Frame")
openButton.Name = "OpenButton"
openButton.Size = UDim2.new(0, 30, 0, 30)
openButton.Position = UDim2.new(0, 50, 0, 50)
openButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
openButton.BorderSizePixel = 0
openButton.Visible = true
openButton.ZIndex = 10

local openButtonCorner = Instance.new("UICorner")
openButtonCorner.CornerRadius = UDim.new(0, 4)
openButtonCorner.Parent = openButton

local openButtonStroke = Instance.new("UIStroke")
openButtonStroke.Thickness = 1
openButtonStroke.Color = Color3.fromRGB(0, 120, 215)
openButtonStroke.Parent = openButton

local openIcon = Instance.new("TextLabel")
openIcon.Name = "OpenIcon"
openIcon.Size = UDim2.new(1, 0, 1, 0)
openIcon.Position = UDim2.new(0, 0, 0, 0)
openIcon.BackgroundTransparency = 1
openIcon.Text = "☰"
openIcon.TextColor3 = Color3.fromRGB(0, 120, 215)
openIcon.TextSize = 18
openIcon.Font = Enum.Font.GothamBold

-- Основной контейнер меню
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 412, 0, 232)
mainFrame.Position = UDim2.new(0, 50, 0, 50)
mainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Visible = false -- Сначала меню скрыто

-- Скругление углов
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = mainFrame

-- Тень
local uiShadow = Instance.new("UIStroke")
uiShadow.Thickness = 2
uiShadow.Color = Color3.fromRGB(20, 20, 20)
uiShadow.Parent = mainFrame

-- Верхняя панель для перетаскивания
local dragFrame = Instance.new("Frame")
dragFrame.Name = "DragFrame"
dragFrame.Size = UDim2.new(1, 0, 0, 30)
dragFrame.Position = UDim2.new(0, 0, 0, 0)
dragFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
dragFrame.BorderSizePixel = 0
dragFrame.ZIndex = 2

local topBarCorner = Instance.new("UICorner")
topBarCorner.CornerRadius = UDim.new(0, 8)
topBarCorner.Parent = dragFrame

-- Заголовок (изменено на "x tape")
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(0, 200, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "x tape"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 3

-- Кнопка закрытия (три линии)
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 20, 0, 20)
closeButton.Position = UDim2.new(1, -25, 0, 5)
closeButton.BackgroundTransparency = 1
closeButton.ZIndex = 3
closeButton.Text = "☰"
closeButton.TextColor3 = Color3.fromRGB(0, 120, 215)
closeButton.TextSize = 16
closeButton.Font = Enum.Font.GothamBold

-- Контейнер для вкладок
local tabsContainer = Instance.new("Frame")
tabsContainer.Name = "TabsContainer"
tabsContainer.Size = UDim2.new(0, 100, 1, -30)
tabsContainer.Position = UDim2.new(0, 0, 0, 30)
tabsContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
tabsContainer.BorderSizePixel = 0

-- Контейнер для контента
local contentContainer = Instance.new("Frame")
contentContainer.Name = "ContentContainer"
contentContainer.Size = UDim2.new(1, -100, 1, -30)
contentContainer.Position = UDim2.new(0, 100, 0, 30)
contentContainer.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
contentContainer.BorderSizePixel = 0

-- Создание вкладок и их содержимого
local tabs = {
    {Name = "Steal", Color = Color3.fromRGB(0, 120, 215)},
    {Name = "Helper", Color = Color3.fromRGB(0, 120, 215)},
    {Name = "Visual", Color = Color3.fromRGB(0, 120, 215)}
}

local currentTab = "Steal"
local tabButtons = {}
local contentFrames = {}

-- Функция джамп буста
local function ToggleJump()
    JumpEnabled = not JumpEnabled
    
    if JumpEnabled then
        -- Сохраняем оригинальную силу прыжка
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            OriginalJumpPower = LocalPlayer.Character.Humanoid.JumpPower
            LocalPlayer.Character.Humanoid.JumpPower = SuperJumpPower
        end
        
        -- Улучшенное подключение для прыжка
        JumpConnection = RunService.Heartbeat:Connect(function()
            if not JumpEnabled or not LocalPlayer.Character then return end
            
            local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            local rootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            
            if humanoid and rootPart then
                -- Поддерживаем силу супер-прыжка
                if humanoid.JumpPower ~= SuperJumpPower then
                    humanoid.JumpPower = SuperJumpPower
                end
                
                -- Определяем, когда игрок прыгает
                if humanoid:GetState() == Enum.HumanoidStateType.Jumping and not IsJumping and not JumpCooldown then
                    IsJumping = true
                    JumpCooldown = true
                    
                    -- Применяем уменьшенную вертикальную скорость
                    if rootPart then
                        local currentVelocity = rootPart.Velocity
                        -- Уменьшена вертикальная скорость
                        rootPart.Velocity = Vector3.new(currentVelocity.X, 85, currentVelocity.Z) -- Уменьшено до 85
                    end
                    
                    -- КД для предотвращения спама прыжками
                    task.spawn(function()
                        wait(0.5)
                        JumpCooldown = false
                    end)
                    
                elseif humanoid:GetState() ~= Enum.HumanoidStateType.Jumping then
                    IsJumping = false
                end
            end
        end)
        
        -- Автоматический прыжок при включении
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    else
        -- Восстанавливаем оригинальную силу прыжка
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = OriginalJumpPower
        end
        
        -- Очищаем подключение прыжка
        if JumpConnection then
            JumpConnection:Disconnect()
            JumpConnection = nil
        end
        
        IsJumping = false
        JumpCooldown = false
    end
end

-- Функция для загрузки Speed Open
local function LoadSpeedOpen()
    local success, errorMessage = pcall(function()
        loadstring(game:HttpGet("https://pastebin.com/raw/rmxfZDPd"))()
    end)
    
    if success then
        print("Speed Open успешно загружен!")
        -- Можно добавить уведомление в интерфейс
    else
        warn("Ошибка при загрузке Speed Open:", errorMessage)
        -- Можно добавить уведомление об ошибке
    end
end

-- Создаем контент для каждой вкладки
for i, tab in ipairs(tabs) do
    -- Фрейм для контента
    local contentFrame = Instance.new("Frame")
    contentFrame.Name = tab.Name .. "Content"
    contentFrame.Size = UDim2.new(1, 0, 1, 0)
    contentFrame.Position = UDim2.new(0, 0, 0, 0)
    contentFrame.BackgroundTransparency = 1
    contentFrame.BorderSizePixel = 0
    contentFrame.Visible = (tab.Name == "Steal")
    
    -- Создаем UIListLayout для упорядочивания элементов
    local uiListLayout = Instance.new("UIListLayout")
    uiListLayout.Padding = UDim.new(0, 5)
    uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    uiListLayout.Parent = contentFrame
    
    if tab.Name == "Steal" then
        -- Просто заголовок для Steal вкладки
        local contentLabel = Instance.new("TextLabel")
        contentLabel.Size = UDim2.new(1, -20, 0, 25)
        contentLabel.Position = UDim2.new(0, 10, 0, 10)
        contentLabel.BackgroundTransparency = 1
        contentLabel.Text = tab.Name .. " Section"
        contentLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        contentLabel.TextSize = 16
        contentLabel.Font = Enum.Font.GothamBold
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.LayoutOrder = 1
        contentLabel.Parent = contentFrame
        
    elseif tab.Name == "Helper" then
        -- Заголовок для Helper вкладки
        local helperLabel = Instance.new("TextLabel")
        helperLabel.Size = UDim2.new(1, -20, 0, 25)
        helperLabel.Position = UDim2.new(0, 10, 0, 10)
        helperLabel.BackgroundTransparency = 1
        helperLabel.Text = "Helper Tools"
        helperLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        helperLabel.TextSize = 16
        helperLabel.Font = Enum.Font.GothamBold
        helperLabel.TextXAlignment = Enum.TextXAlignment.Left
        helperLabel.LayoutOrder = 1
        helperLabel.Parent = contentFrame
        
        -- Кнопка для Jump Boost
        local jumpButton = Instance.new("TextButton")
        jumpButton.Name = "JumpButton"
        jumpButton.Size = UDim2.new(1, -20, 0, 30)
        jumpButton.Position = UDim2.new(0, 10, 0, 40)
        jumpButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        jumpButton.BorderSizePixel = 0
        jumpButton.Text = "JUMP BOOST: OFF"
        jumpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        jumpButton.TextSize = 14
        jumpButton.Font = Enum.Font.GothamBold
        jumpButton.LayoutOrder = 2
        
        local jumpButtonCorner = Instance.new("UICorner")
        jumpButtonCorner.CornerRadius = UDim.new(0, 4)
        jumpButtonCorner.Parent = jumpButton
        
        local jumpButtonStroke = Instance.new("UIStroke")
        jumpButtonStroke.Thickness = 1
        jumpButtonStroke.Color = Color3.fromRGB(0, 120, 215)
        jumpButtonStroke.Parent = jumpButton
        
        -- Обработчик для кнопки джамп буста
        jumpButton.MouseButton1Click:Connect(function()
            ToggleJump()
            if JumpEnabled then
                jumpButton.Text = "JUMP BOOST: ON"
                jumpButton.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
                jumpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                jumpButton.Text = "JUMP BOOST: OFF"
                jumpButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                jumpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end)
        
        jumpButton.Parent = contentFrame
        
        -- Кнопка для Speed Open
        local speedOpenButton = Instance.new("TextButton")
        speedOpenButton.Name = "SpeedOpenButton"
        speedOpenButton.Size = UDim2.new(1, -20, 0, 30)
        speedOpenButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        speedOpenButton.BorderSizePixel = 0
        speedOpenButton.Text = "SPEED OPEN"
        speedOpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        speedOpenButton.TextSize = 14
        speedOpenButton.Font = Enum.Font.GothamBold
        speedOpenButton.LayoutOrder = 3
        
        local speedOpenButtonCorner = Instance.new("UICorner")
        speedOpenButtonCorner.CornerRadius = UDim.new(0, 4)
        speedOpenButtonCorner.Parent = speedOpenButton
        
        local speedOpenButtonStroke = Instance.new("UIStroke")
        speedOpenButtonStroke.Thickness = 1
        speedOpenButtonStroke.Color = Color3.fromRGB(0, 120, 215)
        speedOpenButtonStroke.Parent = speedOpenButton
        
        -- Обработчик для кнопки Speed Open
        speedOpenButton.MouseButton1Click:Connect(function()
            LoadSpeedOpen()
            -- Меняем текст на короткое время для подтверждения
            local originalText = speedOpenButton.Text
            speedOpenButton.Text = "LOADING..."
            speedOpenButton.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
            
            -- Через 1 секунду возвращаем исходный вид
            task.spawn(function()
                wait(1)
                speedOpenButton.Text = originalText
                speedOpenButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            end)
        end)
        
        speedOpenButton.Parent = contentFrame
        
    else -- Visual
        -- Просто заголовок для Visual вкладки
        local visualLabel = Instance.new("TextLabel")
        visualLabel.Size = UDim2.new(1, -20, 0, 25)
        visualLabel.Position = UDim2.new(0, 10, 0, 10)
        visualLabel.BackgroundTransparency = 1
        visualLabel.Text = tab.Name .. " Section"
        visualLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        visualLabel.TextSize = 16
        visualLabel.Font = Enum.Font.GothamBold
        visualLabel.TextXAlignment = Enum.TextXAlignment.Left
        visualLabel.LayoutOrder = 1
        visualLabel.Parent = contentFrame
    end
    
    contentFrame.Parent = contentContainer
    contentFrames[tab.Name] = contentFrame
end

-- Создаем кнопки вкладок
for i, tab in ipairs(tabs) do
    local tabButton = Instance.new("TextButton")
    tabButton.Name = tab.Name .. "Tab"
    tabButton.Size = UDim2.new(1, -10, 0, 30)
    tabButton.Position = UDim2.new(0, 5, 0, 5 + (i-1) * 35)
    tabButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    tabButton.BorderSizePixel = 0
    tabButton.Text = tab.Name
    tabButton.TextColor3 = (tab.Name == "Steal") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150)
    tabButton.TextSize = 12
    tabButton.Font = Enum.Font.GothamBold
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 4)
    tabCorner.Parent = tabButton
    
    local tabHighlight = Instance.new("Frame")
    tabHighlight.Name = "Highlight"
    tabHighlight.Size = UDim2.new(0, 3, 0.7, 0)
    tabHighlight.Position = UDim2.new(0, 0, 0.15, 0)
    tabHighlight.BackgroundColor3 = tab.Color
    tabHighlight.BorderSizePixel = 0
    tabHighlight.Visible = (tab.Name == "Steal")
    
    tabHighlight.Parent = tabButton
    tabButton.Parent = tabsContainer
    tabButtons[tab.Name] = tabButton
    
    -- Обработчик клика по вкладке
    tabButton.MouseButton1Click:Connect(function()
        if currentTab ~= tab.Name then
            -- Скрываем текущую вкладку
            contentFrames[currentTab].Visible = false
            tabButtons[currentTab].TextColor3 = Color3.fromRGB(150, 150, 150)
            tabButtons[currentTab]:FindFirstChild("Highlight").Visible = false
            
            -- Показываем новую вкладку
            currentTab = tab.Name
            contentFrames[tab.Name].Visible = true
            tabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            tabHighlight.Visible = true
        end
    end)
end

-- Собираем все элементы
openIcon.Parent = openButton
title.Parent = dragFrame
closeButton.Parent = dragFrame
dragFrame.Parent = mainFrame
tabsContainer.Parent = mainFrame
contentContainer.Parent = mainFrame
mainFrame.Parent = gui
openButton.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")

-- Переменные для перетаскивания
local draggingMain = false
local draggingOpen = false
local dragStartMain, startPosMain
local openButtonDragStart, openButtonStartPos

-- Функция для перетаскивания главного меню
local function updateMainFrame(input)
    local delta = input.Position - dragStartMain
    mainFrame.Position = UDim2.new(
        startPosMain.X.Scale, 
        startPosMain.X.Offset + delta.X,
        startPosMain.Y.Scale, 
        startPosMain.Y.Offset + delta.Y
    )
end

-- Обработчики для главного меню
dragFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingMain = true
        dragStartMain = input.Position
        startPosMain = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                draggingMain = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingMain and input.UserInputType == Enum.UserInputType.MouseMovement then
        updateMainFrame(input)
    end
end)

-- Обработчик открытия меню (клик на квадратик)
openButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        -- Запоминаем позицию для возможного перетаскивания
        draggingOpen = true
        openButtonDragStart = input.Position
        openButtonStartPos = openButton.Position
        
        -- Открываем меню
        mainFrame.Position = openButton.Position
        mainFrame.Visible = true
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                draggingOpen = false
            end
        end)
    end
end)

-- Обработчик закрытия меню (клик на три линии в меню)
closeButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
end)

-- Перетаскивание квадратика
UserInputService.InputChanged:Connect(function(input)
    if draggingOpen and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - openButtonDragStart
        openButton.Position = UDim2.new(
            openButtonStartPos.X.Scale, 
            openButtonStartPos.X.Offset + delta.X,
            openButtonStartPos.Y.Scale, 
            openButtonStartPos.Y.Offset + delta.Y
        )
        
        -- Если меню открыто, двигаем его вместе с квадратиком
        if mainFrame.Visible then
            mainFrame.Position = openButton.Position
        end
    end
end)

-- Функция для открытия/закрытия меню по горячей клавише (Insert)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed then
        if input.KeyCode == Enum.KeyCode.Insert then
            if mainFrame.Visible then
                -- Закрываем меню
                mainFrame.Visible = false
            else
                -- Открываем меню
                mainFrame.Position = openButton.Position
                mainFrame.Visible = true
            end
        end
    end
end)

-- Обработчик изменения персонажа для джамп буста
player.CharacterAdded:Connect(function(character)
    if JumpEnabled then
        wait(0.5) -- Ждем полной загрузки персонажа
        if character and character:FindFirstChildOfClass("Humanoid") then
            character.Humanoid.JumpPower = SuperJumpPower
        end
    end
end)

print("Menu loaded successfully! Press Insert to open/close.")
print("Jump Boost available in Helper tab.")
print("Speed Open available in Helper tab.")
