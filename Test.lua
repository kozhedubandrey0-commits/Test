--[[
    Grow a Garden 2 - Дюп семян / петов
    Метод: Save Desync (откат сохранения)
    Работает на Delta, требует быстрого выполнения
]]

local Players = game:GetService("Players")
local Player = Players.LocalPlayer

-- Функция для получения сервисов сохранения игры
local function getDataService()
    -- В Grow a Garden 2 данные часто хранятся в ReplicatedStorage или в отдельном модуле
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("ModuleScript") and (obj.Name:find("Data") or obj.Name:find("Save") or obj.Name:find("Profile")) then
            return obj
        end
    end
    return nil
end

-- Функция дюпа через откат
local function dupeItems(amount)
    amount = amount or 10
    
    -- Шаг 1: Запоминаем текущее состояние данных игрока
    local oldData = nil
    local dataModule = getDataService()
    
    if dataModule then
        -- Пытаемся сохранить текущие данные в локальную переменную
        local success, result = pcall(function()
            return require(dataModule)
        end)
        if success then
            oldData = result
        end
    end
    
    -- Шаг 2: Быстро тратим предмет (тратим семена/петов)
    -- Для этого нужно найти кнопку "Plant" или "Use"
    for _, btn in ipairs(game:GetDescendants()) do
        if btn:IsA("TextButton") or btn:IsA("ImageButton") then
            if btn.Name:find("Plant") or btn.Name:find("Use") or btn.Text:find("Plant") then
                -- Быстро кликаем много раз, тратя предметы
                for i = 1, amount do
                    task.spawn(function()
                        for _, event in ipairs(btn:GetAttribute("Events") or {}) do
                            pcall(function()
                                firetouchinterest(btn, Player.Character, 1)
                                firetouchinterest(btn, Player.Character, 0)
                            end)
                        end
                        firesignal(btn.MouseButton1Click)
                    end)
                    task.wait(0.01) -- Минимальная задержка
                end
            end
        end
    end
    
    -- Шаг 3: Пытаемся заменить данные на старые до сохранения
    -- Это сработает только если игра сохраняет с задержкой
    task.wait(0.1)
    
    -- Пробуем через удаление меток сохранения
    for _, v in ipairs(game:GetDescendants()) do
        if v:IsA("BoolValue") and v.Name:find("Save") then
            v.Value = false -- Блокируем сохранение
        end
    end
    
    -- Принудительный ресет персонажа для отката локальных данных
    -- (работает в некоторых случаях, когда данные не синхронизированы с сервером)
    local character = Player.Character
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.Health = 0
    end
    
    task.wait(0.5)
    
    -- Уведомление
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Dupe",
        Text = "Попытка дюпа выполнена! Проверь инвентарь.",
        Duration = 5
    })
end

-- Создаём UI-кнопку для запуска
local function createButton()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Parent = game:GetService("CoreGui")
    
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0, 150, 0, 40)
    Button.Position = UDim2.new(0.8, 0, 0.5, 0)
    Button.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
    Button.Text = "DUPE x10"
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Parent = ScreenGui
    
    Button.MouseButton1Click:Connect(function()
        dupeItems(10)
    end)
end

createButton()
