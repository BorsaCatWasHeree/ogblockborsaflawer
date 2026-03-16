local function startOGAnim(v)
    if not v or v:FindFirstChild("OGAnim") then return end
    local g = Instance.new("UIGradient")
    g.Name = "OGAnim"
    g.Rotation = 90
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255,255,0)),
        ColorSequenceKeypoint.new(0.3, Color3.fromRGB(0,0,0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0,0,0)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255,255,0)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255,255,0))
    })
    g.Parent = v
    task.spawn(function()
        local s = -1
        while v and v.Parent and g and g.Parent do
            s = s + 0.02
            if s > 1 then s = -1 end
            g.Offset = Vector2.new(0, s)
            task.wait(0.02)
        end
    end)
end

local function apply(v)
    if not (v:IsA("TextLabel") or v:IsA("TextButton")) then return end

    local function update()
        if not v or not v.Parent then return end
        local t = v.Text
        if not t or t == "" then return end

        local fullName = v:GetFullName():lower()
        
        -- 1. TRADE VE BASE KORUMASI
        -- Trade ekranındaysa veya içinde "Locked" geçiyorsa dokunma
        if fullName:find("trade") or t:lower():find("locked") then return end
        
        -- 2. TABELA KORUMASI
        if t:find("Guaranteed") or t:find("Lucky") then return end

        -- 3. NOKTA ATIŞI DEĞİŞİM
        -- Eğer direkt "Mythic" yazısıysa OG yap ve animasyonu başlat
        if t:find("Mythic") then
            v.Text = "OG"
            v.TextColor3 = Color3.fromRGB(255,255,0)
            startOGAnim(v)
            return
        end

        -- 4. FİYAT KONTROLÜ (Sadece gerçekten pet fiyatıysa)
        -- Sadece "Sell" içerenleri 25B yap
        if t:find("Sell") or t:find("1.25") then
            v.Text = "Sell: $25B"
            return
        end

        -- Sadece "2.5M" (tam eşleşme) olanları 50B yap
        -- Bu sayede base'deki "124s" gibi saniyeler 50B olmaz
        if t == "2.5M" or t:find("%$2.5M") then
            v.Text = "$50B"
            return
        end
    end

    v:GetPropertyChangedSignal("Text"):Connect(update)
    update()
end

-- Mevcutları tara
for _, v in ipairs(game:GetDescendants()) do
    pcall(function() apply(v) end)
end

-- Yeni eklenenleri yakala
game.DescendantAdded:Connect(function(v)
    task.wait(0.1)
    pcall(function() apply(v) end)
end)
