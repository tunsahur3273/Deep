-- Авто-фарм с открытием сундуков
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
    Name = "Авто-Открытие Сундуков",
    LoadingTitle = "Загрузка...",
    LoadingSubtitle = "Сундуки открываются сами!"
})

-- Настройки
local immortal = false
local noclip = false
local autoFarm = false
local openedChests = {}

-- Бессмертие
spawn(function()
    while true do
        if immortal and game.Players.LocalPlayer.Character then
            local humanoid = game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.Health = humanoid.MaxHealth
            end
        end
        task.wait(0.1)
    end
end)

-- NoClip
spawn(function()
    while true do
        if noclip and game.Players.LocalPlayer.Character then
            for _, part in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
        task.wait()
    end
end)

-- Найти сундуки
local function FindChests()
    local chests = {}
    
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Part") or obj:IsA("MeshPart") then
            local name = obj.Name:lower()
            
            -- Ищем сундуки по разным названиям
            if (name:find("chest") or name:find("сундук") or 
                name:find("box") or name:find("ящик") or
                name:find("treasure")) and not openedChests[obj] then
                
                table.insert(chests, {
                    Object = obj,
                    Position = obj.Position,
                    Name = obj.Name
                })
            end
        end
    end
    
    return chests
end

-- Попытаться открыть сундук
local function TryOpenChest(chestObj)
    -- Способ 1: Ищем ClickDetector (самый частый)
    for _, child in pairs(chestObj:GetDescendants()) do
        if child:IsA("ClickDetector") then
            fireclickdetector(child)
            return true
        end
    end
    
    -- Способ 2: Ищем ProximityPrompt
    for _, child in pairs(chestObj:GetDescendants()) do
        if child:IsA("ProximityPrompt") then
            fireproximityprompt(child)
            return true
        end
    end
    
    -- Способ 3: Ищем TouchInterest
    for _, child in pairs(chestObj:GetDescendants()) do
        if child:IsA("TouchTransmitter") then
            -- Имитируем касание
            local character = game.Players.LocalPlayer.Character
            if character then
                local hrp = character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    -- Телепортируемся прямо в сундук
                    hrp.CFrame = chestObj.CFrame
                    task.wait(0.1)
                    return true
                end
            end
        end
    end
    
    return false
end

-- Телепорт и открытие сундука
local function OpenChest(chest)
    local player = game.Players.LocalPlayer
    local character = player.Character
    
    if not character then
        character = player.CharacterAdded:Wait()
        task.wait(1)
    end
    
    local hrp = character:WaitForChild("HumanoidRootPart")
    
    -- Телепортируемся к сундуку
    hrp.CFrame = CFrame.new(chest.Position + Vector3.new(0, 2, 0))
    task.wait(0.2)
    
    -- Поворачиваемся к сундуку
    hrp.CFrame = CFrame.new(hrp.Position, chest.Position)
    task.wait(0.2)
    
    -- Пытаемся открыть
    local opened = TryOpenChest(chest.Object)
    
    if opened then
        print("✅ Сундук открыт: " .. chest.Name)
        openedChests[chest.Object] = true
        return true
    else
        print("⚠️ Не удалось открыть: " .. chest.Name)
        openedChests[chest.Object] = true -- Все равно помечаем
        return false
    end
end

-- Авто-фарм
local function StartAutoFarm()
    autoFarm = true
    
    spawn(function()
        while autoFarm do
            -- Ждем персонажа
            local player = game.Players.LocalPlayer
            if not player.Character then
                player.CharacterAdded:Wait()
                task.wait(2)
            end
            
            -- Ищем сундуки
            local chests = FindChests()
            
            if #chests == 0 then
                print("⏳ Нет сундуков, жду 10 секунд...")
                task.wait(10)
            else
                print("📦 Найдено сундуков: " .. #chests)
                
                -- Сортируем по расстоянию
                local character = player.Character
                local hrp = character:FindFirstChild("HumanoidRootPart")
                
                if hrp then
                    table.sort(chests, function(a, b)
                        local distA = (hrp.Position - a.Position).Magnitude
                        local distB = (hrp.Position - b.Position).Magnitude
                        return distA < distB
                    end)
                end
                
                -- Открываем сундуки
                for i, chest in ipairs(chests) do
                    if not autoFarm then break end
                    
                    print("🎯 Открываю сундук " .. i .. "/" .. #chests .. ": " .. chest.Name)
                    OpenChest(chest)
                    task.wait(1) -- Пауза между сундуками
                end
                
                print("📊 Цикл завершен, жду 5 секунд...")
                task.wait(5)
            end
        end
    end)
end

-- Вкладки
local MainTab = Window:CreateTab("Основное")
local FarmTab = Window:CreateTab("Авто-Фарм")

-- Бессмертие
MainTab:CreateToggle({
    Name = "🌊 Бессмертие",
    CurrentValue = false,
    Callback = function(value)
        immortal = value
    end
})

-- NoClip
MainTab:CreateToggle({
    Name = "🚫 NoClip",
    CurrentValue = false,
    Callback = function(value)
        noclip = value
    end
})

-- Авто-фарм
FarmTab:CreateToggle({
    Name = "⚡ Авто-открытие сундуков",
    CurrentValue = false,
    Callback = function(value)
        if value then
            StartAutoFarm()
            Rayfield:Notify({
                Title = "Фарм запущен",
                Content = "Сундуки открываются автоматически!",
                Duration = 5
            })
        else
            autoFarm = false
        end
    end
})

-- Кнопка теста открытия
FarmTab:CreateButton({
    Name = "🎯 Тест открытия",
    Callback = function()
        local chests = FindChests()
        
        if #chests == 0 then
            Rayfield:Notify({
                Title = "Нет сундуков",
                Content = "Не найдено сундуков для теста",
                Duration = 3
            })
            return
        end
        
        -- Берем ближайший сундук
        local player = game.Players.LocalPlayer
        local character = player.Character
        if not character then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        local nearest = nil
        local nearestDist = math.huge
        
        for _, chest in ipairs(chests) do
            local dist = (hrp.Position - chest.Position).Magnitude
            if dist < nearestDist then
                nearestDist = dist
                nearest = chest
            end
        end
        
        if nearest then
            Rayfield:Notify({
                Title = "Тест открытия",
                Content = "Пытаюсь открыть: " .. nearest.Name,
                Duration = 3
            })
            
            local success = OpenChest(nearest)
            
            Rayfield:Notify({
                Title = "Результат теста",
                Content = "Сундук: " .. nearest.Name .. "\n" .. 
                         (success and "✅ УСПЕШНО открыт!" or "❌ Не удалось открыть"),
                Duration = 5
            })
        end
    end
})

-- Кнопка поиска
FarmTab:CreateButton({
    Name = "🔍 Найти сундуки",
    Callback = function()
        local chests = FindChests()
        Rayfield:Notify({
            Title = "Поиск завершен",
            Content = "Найдено сундуков: " .. #chests,
            Duration = 5
        })
    end
})

-- Очистка памяти
FarmTab:CreateButton({
    Name = "🧹 Очистить память",
    Callback = function()
        openedChests = {}
        Rayfield:Notify({
            Title = "Память очищена",
            Content = "Все сундуки будут считаться новыми",
            Duration = 3
        })
    end
})

-- Уведомление о загрузке
Rayfield:Notify({
    Title = "✅ Скрипт загружен!",
    Content = "Сундуки открываются автоматически при подлете!\n\nВключите авто-фарм и наслаждайтесь!",
    Duration = 8
})

print([[
======================================
   АВТО-ОТКРЫТИЕ СУНДУКОВ
======================================
✅ Особенности:
1. 📦 Автоматически открывает сундуки
2. 🔍 Ищет ClickDetector, ProximityPrompt
3. 🎯 Телепортируется точно к сундуку
4. 📝 Запоминает открытые сундуки

📋 Как использовать:
1. Включите "Авто-открытие сундуков"
2. Смотрите прогресс в консоли (F9)
3. Сундуки открываются сами при подлете!

======================================
]])
