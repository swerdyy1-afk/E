-- Переменные для оптимизации
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = game:GetService("Workspace").CurrentCamera

-- Функция для создания ESP бокса
local function CreateESP(player)
    if player == LocalPlayer then return end

    -- Создаем квадрат для отрисовки
    local Box = Drawing.new("Square")
    Box.Visible = false
    Box.Color = Color3.fromRGB(255, 0, 0) -- Красный цвет
    Box.Thickness = 2
    Box.Filled = false

    local Connection
    
    -- Функция обновления позиции бокса
    local function Update()
        Connection = game:GetService("RunService").RenderStepped:Connect(function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                local RootPart = player.Character.HumanoidRootPart
                local Position, OnScreen = Camera:WorldToViewportPoint(RootPart.Position)

                if OnScreen then
                    -- Рассчитываем размер бокса в зависимости от дистанции
                    local Scale = 1000 / Position.Z
                    Box.Size = Vector2.new(2 * Scale, 3 * Scale)
                    -- Центрируем бокс по игроку
                    Box.Position = Vector2.new(Position.X - Box.Size.X / 2, Position.Y - Box.Size.Y / 2)
                    Box.Visible = true
                else
                    Box.Visible = false
                end
            else
                Box.Visible = false
                if not Players:FindFirstChild(player.Name) then
                    Box:Remove()
                    Connection:Disconnect()
                end
            end
        end)
    end

    coroutine.wrap(Update)()
end

-- Включаем ESP для уже находящихся на сервере игроков
for _, player in pairs(Players:GetPlayers()) do
    CreateESP(player)
end

-- Включаем ESP для новых игроков, которые заходят в игру
Players.PlayerAdded:Connect(CreateESP)
