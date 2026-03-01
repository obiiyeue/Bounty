--[[
    ╔═══════════════════════════════════════════════════════════╗
    ║           Switch Hub - Bounty Hunting System              ║
    ║           Advanced PvP Combat & Auto Bounty               ║
    ║           Version: 1.0 Final                              ║
    ╚═══════════════════════════════════════════════════════════╝
]]

repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Variables
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- Config từ script ngoài
getgenv().Team = "Pirates"
getgenv().Config = {
    ["SafeZone"] = {
        ["Enable"] = true,
        ["LowHealth"] = 4500,
        ["MaxHealth"] = 6000,
        ["Teleport Y"] = 9999
    },
    ["Hunt Method"] = {
        ["Use Move Predict"] = false,
        ["Hit and Run"] = false,
        ["Aimbot"] = true,
        ["Hitbox"] = {
            ["Enable"] = true,
            ["Part"] = "Player",
            ["Size"] = 30,
            ["Transparency"] = 0.6,
            ["Color"] = Color3.fromRGB(255, 0, 0),
            ["Material"] = "Neon",
            ["Show Hitbox"] = true,
            ["Only When Lock"] = true,
            ["Disable When Low Health"] = false,
            ["Max Distance"] = 320,
            ["Ignore Air Target"] = true,
            ["Ignore When Target Dash"] = true
        },
        ["ESP Player"] = true,
        ["Skip Player"] = {},
        ["Skip Player High Bounty"] = nil,
        ["Max Attack Time"] = 60,
        ["Lock Bounty"] = {
            ["Enabled"] = false,
            ["Bounty"] = {0, 30000000}
        }
    },
    ["Hop Server"] = {
        ["Enable"] = true,
        ["Hop When No Target"] = true,
        ["Hop When Low Player"] = false,
        ["Min Player"] = 0,
        ["Delay Hop"] = 1,
        ["Save Joined Server"] = true
    },
    ["Select Region"] = {
        ["Enabled"] = true,
        ["Region"] = {
            ["Singapore"] = true,
            ["United States"] = false,
            ["Netherlands"] = false,
            ["Germany"] = false,
            ["India"] = false,
            ["Australia"] = false
        }
    },
    ["Setting"] = {
        ["World"] = 3,
        ["Fast Delay"] = 0.45,
        ["Url"] = ""
    },
    ["Skip"] = {
        ["Avoid V4"] = false,
        ["Fruit"] = {
            ["Enabled"] = true,
            ["Avoid Fruit"] = {
                "Portal-Portal",
                "Kitsune-Kitsune"
            }
        }
    },
    ["Spam All Skill On V4"] = {
        Enabled = true,
        ["Weapons"] = {"Melee", "Sword", "Gun", "Blox Fruit"}
    },
    ["Items"] = {
        ["Melee"] = {
            Enable = true,
            Delay = 0.4,
            Skills = {
                Z = {Enable = true, HoldTime = 0.3},
                X = {Enable = true, HoldTime = 0.2},
                C = {Enable = true, HoldTime = 0.5}
            }
        },
        ["Sword"] = {
            Enable = true,
            Delay = 0.5,
            Skills = {
                Z = {Enable = true, HoldTime = 1},
                X = {Enable = true, HoldTime = 0}
            }
        },
        ["Gun"] = {
            Enable = true,
            Delay = 0.3,
            Skills = {
                Z = {Enable = true, HoldTime = 0.1},
                X = {Enable = true, HoldTime = 0.1}
            }
        },
        ["Blox Fruit"] = {
            Enable = true,
            Delay = 0.4,
            Skills = {
                Z = {Enable = true, HoldTime = 0.1},
                X = {Enable = true, HoldTime = 0.1},
                C = {Enable = true, HoldTime = 0.15},
                V = {Enable = true, HoldTime = 0.2},
                F = {Enable = true, HoldTime = 0.1}
            }
        }
    }
}

-- Global Variables
_G.AutoBounty = false
_G.CurrentTarget = nil
_G.AttackTime = 0
_G.JoinedServers = {}
_G.AutoAttack = true

-- ═══════════════════════════════════════════════════════════
-- UI SYSTEM
-- ═══════════════════════════════════════════════════════════

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SwitchHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

pcall(function()
    ScreenGui.Parent = game:GetService("CoreGui")
end)
if ScreenGui.Parent ~= game:GetService("CoreGui") then
    ScreenGui.Parent = Player.PlayerGui
end

-- Avatar Display (Center)
local AvatarFrame = Instance.new("Frame")
AvatarFrame.Name = "AvatarFrame"
AvatarFrame.Size = UDim2.new(0, 120, 0, 120)
AvatarFrame.Position = UDim2.new(0.5, -60, 0.5, -180)
AvatarFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
AvatarFrame.BorderSizePixel = 0
AvatarFrame.ZIndex = 10
AvatarFrame.Parent = ScreenGui

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarFrame

local AvatarImage = Instance.new("ImageLabel")
AvatarImage.Size = UDim2.new(1, -8, 1, -8)
AvatarImage.Position = UDim2.new(0, 4, 0, 4)
AvatarImage.BackgroundTransparency = 1
AvatarImage.Image = "rbxthumb://type=AvatarHeadShot&id="..Player.UserId.."&w=420&h=420"
AvatarImage.ZIndex = 11
AvatarImage.Parent = AvatarFrame

local AvatarImageCorner = Instance.new("UICorner")
AvatarImageCorner.CornerRadius = UDim.new(1, 0)
AvatarImageCorner.Parent = AvatarImage

local AvatarBorder = Instance.new("UIStroke")
AvatarBorder.Color = Color3.fromRGB(100, 200, 255)
AvatarBorder.Thickness = 3
AvatarBorder.Parent = AvatarFrame

-- Title (Below Avatar)
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Size = UDim2.new(0, 400, 0, 50)
TitleLabel.Position = UDim2.new(0.5, -200, 0.5, -40)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Switch Hub ( Bounty )"
TitleLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
TitleLabel.TextSize = 36
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextStrokeTransparency = 0.5
TitleLabel.ZIndex = 10
TitleLabel.Parent = ScreenGui

-- Target Info (Below Title)
local TargetLabel = Instance.new("TextLabel")
TargetLabel.Name = "TargetLabel"
TargetLabel.Size = UDim2.new(0, 400, 0, 30)
TargetLabel.Position = UDim2.new(0.5, -200, 0.5, 20)
TargetLabel.BackgroundTransparency = 1
TargetLabel.Text = "Target: None | Distance: 0"
TargetLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetLabel.TextSize = 18
TargetLabel.Font = Enum.Font.Gotham
TargetLabel.ZIndex = 10
TargetLabel.Parent = ScreenGui

-- Skip Button (Top Right)
local SkipButton = Instance.new("TextButton")
SkipButton.Name = "SkipButton"
SkipButton.Size = UDim2.new(0, 120, 0, 40)
SkipButton.Position = UDim2.new(1, -140, 0, 20)
SkipButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SkipButton.BorderSizePixel = 0
SkipButton.Text = "Skip Player"
SkipButton.TextColor3 = Color3.fromRGB(0, 0, 0)
SkipButton.TextSize = 16
SkipButton.Font = Enum.Font.GothamBold
SkipButton.ZIndex = 10
SkipButton.Parent = ScreenGui

local SkipCorner = Instance.new("UICorner")
SkipCorner.CornerRadius = UDim.new(0, 8)
SkipCorner.Parent = SkipButton

-- ═══════════════════════════════════════════════════════════
-- AIMBOT SYSTEM (From attack_aimbot.lua)
-- ═══════════════════════════════════════════════════════════

local AimbotModule = loadstring(game:HttpGet("https://raw.githubusercontent.com/PlockScripts/Aimbot-skill-config/refs/heads/main/Aimbot.lua"))()

local AimbotEnabled = true
local AimPlayers = true

-- Initialize Aimbot
if AimbotEnabled then
    AimbotModule:SetPlayerSilentAim(true)
    AimbotModule:SetNPCSilentAim(false)
    AimbotModule:Restore()
end

-- ═══════════════════════════════════════════════════════════
-- FAST ATTACK SYSTEM
-- ═══════════════════════════════════════════════════════════

local function FindRemoteEvent()
    local remoteEvent = nil
    local remoteId = nil
    
    local folders = {
        ReplicatedStorage.Util,
        ReplicatedStorage.Common,
        ReplicatedStorage.Remotes,
        ReplicatedStorage.Assets,
        ReplicatedStorage.FX,
    }
    
    for _, folder in pairs(folders) do
        for _, child in pairs(folder:GetChildren()) do
            if child:IsA('RemoteEvent') and child:GetAttribute('Id') then
                remoteId = child:GetAttribute('Id')
                remoteEvent = child
                return remoteEvent, remoteId
            end
        end
    end
    
    return remoteEvent, remoteId
end

local RemoteEvent, RemoteId = FindRemoteEvent()

spawn(function()
    while task.wait(Config.Setting["Fast Delay"] or 0.45) do
        if _G.AutoAttack and _G.CurrentTarget then
            pcall(function()
                local character = Player.Character
                if not character then return end
                
                local root = character:FindFirstChild("HumanoidRootPart")
                if not root then return end
                
                local targets = {}
                
                -- Check if current target is valid
                if _G.CurrentTarget and _G.CurrentTarget.Character then
                    local targetRoot = _G.CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
                    local targetHuman = _G.CurrentTarget.Character:FindFirstChild("Humanoid")
                    
                    if targetRoot and targetHuman and targetHuman.Health > 0 then
                        local distance = (targetRoot.Position - root.Position).Magnitude
                        
                        if distance <= 60 then
                            for _, part in pairs(_G.CurrentTarget.Character:GetChildren()) do
                                if part:IsA("BasePart") then
                                    table.insert(targets, {_G.CurrentTarget.Character, part})
                                end
                            end
                        end
                    end
                end
                
                local tool = character:FindFirstChildOfClass("Tool")
                
                if #targets > 0 and tool and (tool:GetAttribute("WeaponType") == "Melee" or tool:GetAttribute("WeaponType") == "Sword") then
                    pcall(function()
                        require(ReplicatedStorage.Modules.Net):RemoteEvent("RegisterHit", true)
                        ReplicatedStorage.Modules.Net["RE/RegisterAttack"]:FireServer()
                        
                        local head = targets[1][1]:FindFirstChild("Head")
                        
                        if head then
                            ReplicatedStorage.Modules.Net["RE/RegisterHit"]:FireServer(head, targets, {}, tostring(Player.UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15))
                        end
                    end)
                end
            end)
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- HITBOX SYSTEM
-- ═══════════════════════════════════════════════════════════

local HitboxParts = {}

local function CreateHitbox(target)
    if not Config["Hunt Method"]["Hitbox"]["Enable"] then return end
    if not target or not target.Character then return end
    
    local root = target.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    -- Remove old hitbox
    if HitboxParts[target.Name] then
        HitboxParts[target.Name]:Destroy()
    end
    
    -- Create new hitbox
    local hitbox = Instance.new("Part")
    hitbox.Name = "Hitbox_" .. target.Name
    hitbox.Size = Vector3.new(
        Config["Hunt Method"]["Hitbox"]["Size"],
        Config["Hunt Method"]["Hitbox"]["Size"],
        Config["Hunt Method"]["Hitbox"]["Size"]
    )
    hitbox.CFrame = root.CFrame
    hitbox.Transparency = Config["Hunt Method"]["Hitbox"]["Transparency"]
    hitbox.Color = Config["Hunt Method"]["Hitbox"]["Color"]
    hitbox.Material = Enum.Material.Neon
    hitbox.CanCollide = false
    hitbox.Anchored = true
    hitbox.Parent = workspace
    
    HitboxParts[target.Name] = hitbox
    
    -- Update hitbox position
    spawn(function()
        while hitbox and hitbox.Parent and _G.CurrentTarget == target do
            if root and root.Parent then
                hitbox.CFrame = root.CFrame
            else
                break
            end
            task.wait()
        end
        if hitbox then
            hitbox:Destroy()
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- ESP SYSTEM
-- ═══════════════════════════════════════════════════════════

local ESPObjects = {}

local function CreateESP(player)
    if not Config["Hunt Method"]["ESP Player"] then return end
    if player == Player then return end
    
    local function AddESP(character)
        -- Remove old ESP
        if ESPObjects[player.Name] then
            for _, obj in pairs(ESPObjects[player.Name]) do
                obj:Destroy()
            end
        end
        
        ESPObjects[player.Name] = {}
        
        local root = character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        -- Highlight
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESP"
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.Parent = character
        
        table.insert(ESPObjects[player.Name], highlight)
        
        -- BillboardGui for name and info
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Billboard"
        billboard.Size = UDim2.new(0, 200, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = root
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextSize = 16
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextStrokeTransparency = 0.5
        nameLabel.Parent = billboard
        
        local distanceLabel = Instance.new("TextLabel")
        distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
        distanceLabel.Position = UDim2.new(0, 0, 0.5, 0)
        distanceLabel.BackgroundTransparency = 1
        distanceLabel.Text = "Distance: 0"
        distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
        distanceLabel.TextSize = 14
        distanceLabel.Font = Enum.Font.Gotham
        distanceLabel.TextStrokeTransparency = 0.5
        distanceLabel.Parent = billboard
        
        table.insert(ESPObjects[player.Name], billboard)
        
        -- Update distance
        spawn(function()
            while billboard and billboard.Parent and player.Character and HumanoidRootPart do
                local distance = (root.Position - HumanoidRootPart.Position).Magnitude
                distanceLabel.Text = "Distance: " .. math.floor(distance)
                task.wait(0.1)
            end
        end)
    end
    
    if player.Character then
        AddESP(player.Character)
    end
    
    player.CharacterAdded:Connect(AddESP)
end

-- Initialize ESP for all players
for _, player in pairs(Players:GetPlayers()) do
    if player ~= Player then
        CreateESP(player)
    end
end

Players.PlayerAdded:Connect(function(player)
    CreateESP(player)
end)

-- ═══════════════════════════════════════════════════════════
-- SKILL SPAM SYSTEM
-- ═══════════════════════════════════════════════════════════

local function GetWeaponType(tool)
    if not tool then return nil end
    return tool:GetAttribute("WeaponType")
end

local function UseSkill(weaponType, skillKey)
    local config = Config.Items[weaponType]
    if not config or not config.Enable then return end
    
    local skill = config.Skills[skillKey]
    if not skill or not skill.Enable then return end
    
    pcall(function()
        local VirtualInputManager = game:GetService("VirtualInputManager")
        
        -- Press key
        VirtualInputManager:SendKeyEvent(true, skillKey, false, game)
        
        -- Hold time
        if skill.HoldTime > 0 then
            task.wait(skill.HoldTime)
        end
        
        -- Release key
        VirtualInputManager:SendKeyEvent(false, skillKey, false, game)
    end)
end

local function SpamSkills()
    if not _G.CurrentTarget then return end
    
    local character = Player.Character
    if not character then return end
    
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then return end
    
    local weaponType = GetWeaponType(tool)
    if not weaponType then return end
    
    local config = Config.Items[weaponType]
    if not config or not config.Enable then return end
    
    -- Use all enabled skills
    for key, skill in pairs(config.Skills) do
        if skill.Enable then
            UseSkill(weaponType, key)
            task.wait(config.Delay)
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- V4 AUTO ACTIVATION
-- ═══════════════════════════════════════════════════════════

local function CheckV4()
    pcall(function()
        local success = ReplicatedStorage.Remotes.CommF_:InvokeServer("ActivateAbility")
        if success then
            print("V4 Activated!")
        end
    end)
end

spawn(function()
    while task.wait(1) do
        if _G.AutoBounty and _G.CurrentTarget then
            CheckV4()
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- TWEEN SYSTEM
-- ═══════════════════════════════════════════════════════════

local function TweenToPosition(targetCFrame)
    if not HumanoidRootPart then return end
    
    local distance = (targetCFrame.Position - HumanoidRootPart.Position).Magnitude
    local speed = 350
    local time = distance / speed
    
    local tweenInfo = TweenInfo.new(
        time,
        Enum.EasingStyle.Linear,
        Enum.EasingDirection.Out
    )
    
    local tween = TweenService:Create(HumanoidRootPart, tweenInfo, {CFrame = targetCFrame})
    tween:Play()
    
    return tween
end

-- ═══════════════════════════════════════════════════════════
-- TARGET SELECTION
-- ═══════════════════════════════════════════════════════════

local function GetBounty(player)
    local success, result = pcall(function()
        return ReplicatedStorage.Remotes.CommF_:InvokeServer("GetPlayerBounty", player.Name)
    end)
    return success and result or 0
end

local function ShouldSkipPlayer(player)
    -- Skip self
    if player == Player then return true end
    
    -- Skip players in skip list
    if table.find(Config["Hunt Method"]["Skip Player"], player.Name) then return true end
    
    -- Skip same team
    if player.Team == Player.Team then return true end
    
    -- Check bounty range
    if Config["Hunt Method"]["Lock Bounty"]["Enabled"] then
        local bounty = GetBounty(player)
        local min = Config["Hunt Method"]["Lock Bounty"]["Bounty"][1]
        local max = Config["Hunt Method"]["Lock Bounty"]["Bounty"][2]
        
        if bounty < min or bounty > max then
            return true
        end
    end
    
    -- Skip V4 players
    if Config.Skip["Avoid V4"] then
        -- Check if player has V4 active (implement check here)
    end
    
    -- Skip certain fruits
    if Config.Skip.Fruit.Enabled then
        local playerFruit = player:FindFirstChild("Fruit")
        if playerFruit then
            for _, fruit in pairs(Config.Skip.Fruit["Avoid Fruit"]) do
                if playerFruit.Value == fruit then
                    return true
                end
            end
        end
    end
    
    return false
end

local function FindTarget()
    local nearestPlayer = nil
    local nearestDistance = math.huge
    
    for _, player in pairs(Players:GetPlayers()) do
        if not ShouldSkipPlayer(player) and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
            local targetHuman = player.Character:FindFirstChild("Humanoid")
            
            if targetRoot and targetHuman and targetHuman.Health > 0 then
                local distance = (targetRoot.Position - HumanoidRootPart.Position).Magnitude
                
                if distance < nearestDistance and distance <= Config["Hunt Method"]["Hitbox"]["Max Distance"] then
                    nearestDistance = distance
                    nearestPlayer = player
                end
            end
        end
    end
    
    return nearestPlayer
end

-- ═══════════════════════════════════════════════════════════
-- SAFE ZONE SYSTEM
-- ═══════════════════════════════════════════════════════════

local InSafeZone = false

local function CheckHealth()
    if not Config.SafeZone.Enable then return false end
    
    local humanoid = Character:FindFirstChild("Humanoid")
    if not humanoid then return false end
    
    return humanoid.Health < Config.SafeZone.LowHealth
end

local function GoToSafeZone()
    if InSafeZone then return end
    InSafeZone = true
    
    print("Going to Safe Zone...")
    
    -- Fly up
    local safeCFrame = HumanoidRootPart.CFrame * CFrame.new(0, Config.SafeZone["Teleport Y"], 0)
    TweenToPosition(safeCFrame)
    
    -- Wait for health recovery
    spawn(function()
        while InSafeZone do
            local humanoid = Character:FindFirstChild("Humanoid")
            if humanoid and humanoid.Health >= Config.SafeZone.MaxHealth then
                InSafeZone = false
                print("Health recovered! Returning to combat...")
                break
            end
            task.wait(1)
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- COMBAT LOOP
-- ═══════════════════════════════════════════════════════════

local AttackStartTime = 0

spawn(function()
    while task.wait(0.5) do
        if _G.AutoBounty and not InSafeZone then
            pcall(function()
                -- Check health
                if CheckHealth() then
                    GoToSafeZone()
                    return
                end
                
                -- Find target if none
                if not _G.CurrentTarget or not _G.CurrentTarget.Character then
                    _G.CurrentTarget = FindTarget()
                    AttackStartTime = tick()
                    
                    if _G.CurrentTarget then
                        print("New target: " .. _G.CurrentTarget.Name)
                        CreateHitbox(_G.CurrentTarget)
                    end
                end
                
                -- Attack current target
                if _G.CurrentTarget and _G.CurrentTarget.Character then
                    local targetRoot = _G.CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
                    local targetHuman = _G.CurrentTarget.Character:FindFirstChild("Humanoid")
                    
                    if targetRoot and targetHuman and targetHuman.Health > 0 then
                        local distance = (targetRoot.Position - HumanoidRootPart.Position).Magnitude
                        
                        -- Update UI
                        TargetLabel.Text = "Target: " .. _G.CurrentTarget.Name .. " | Distance: " .. math.floor(distance)
                        
                        -- Check max attack time
                        if tick() - AttackStartTime > Config["Hunt Method"]["Max Attack Time"] then
                            print("Max attack time reached. Switching target...")
                            _G.CurrentTarget = nil
                            return
                        end
                        
                        -- Tween to target
                        if distance > 10 then
                            local targetCFrame = targetRoot.CFrame * CFrame.new(0, 0, -10)
                            TweenToPosition(targetCFrame)
                        end
                        
                        -- Spam skills
                        SpamSkills()
                    else
                        -- Target died
                        print("Target eliminated!")
                        
                        -- Send webhook if configured
                        if Config.Setting.Url ~= "" then
                            local bounty = GetBounty(_G.CurrentTarget)
                            pcall(function()
                                local data = {
                                    ["content"] = "",
                                    ["embeds"] = {{
                                        ["title"] = "Bounty Eliminated!",
                                        ["description"] = "Player: " .. _G.CurrentTarget.Name .. "\nBounty: " .. bounty,
                                        ["color"] = 65280
                                    }}
                                }
                                HttpService:PostAsync(Config.Setting.Url, HttpService:JSONEncode(data))
                            end)
                        end
                        
                        _G.CurrentTarget = nil
                    end
                else
                    TargetLabel.Text = "Target: None | Distance: 0"
                end
            end)
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- SERVER HOP SYSTEM
-- ═══════════════════════════════════════════════════════════

local function GetServers()
    local servers = {}
    
    pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local response = HttpService:JSONDecode(game:HttpGet(url))
        
        if response and response.data then
            for _, server in pairs(response.data) do
                -- Check if already joined
                if not table.find(_G.JoinedServers, server.id) and server.id ~= game.JobId then
                    table.insert(servers, server)
                end
            end
        end
    end)
    
    return servers
end

local function HopServer()
    if not Config["Hop Server"].Enable then return end
    
    print("Hopping to new server...")
    
    local servers = GetServers()
    
    if #servers > 0 then
        local randomServer = servers[math.random(1, #servers)]
        
        -- Save joined server
        if Config["Hop Server"]["Save Joined Server"] then
            table.insert(_G.JoinedServers, randomServer.id)
        end
        
        TeleportService:TeleportToPlaceInstance(game.PlaceId, randomServer.id, Player)
    else
        print("No available servers found!")
    end
end

-- Check if should hop
spawn(function()
    while task.wait(30) do
        if _G.AutoBounty then
            pcall(function()
                -- Hop if no target found for long time
                if Config["Hop Server"]["Hop When No Target"] and not _G.CurrentTarget then
                    task.wait(Config["Hop Server"]["Delay Hop"])
                    HopServer()
                end
                
                -- Hop if low players
                if Config["Hop Server"]["Hop When Low Player"] then
                    local playerCount = #Players:GetPlayers()
                    if playerCount <= Config["Hop Server"]["Min Player"] then
                        HopServer()
                    end
                end
            end)
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- SKIP BUTTON
-- ═══════════════════════════════════════════════════════════

SkipButton.MouseButton1Click:Connect(function()
    if _G.CurrentTarget then
        print("Skipping target: " .. _G.CurrentTarget.Name)
        table.insert(Config["Hunt Method"]["Skip Player"], _G.CurrentTarget.Name)
        _G.CurrentTarget = nil
    end
end)

-- ═══════════════════════════════════════════════════════════
-- AUTO START
-- ═══════════════════════════════════════════════════════════

_G.AutoBounty = true

game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Switch Hub",
    Text = "Bounty Hunting System Loaded! ✅",
    Duration = 5
})

print("╔═══════════════════════════════════════════════════════════╗")
print("║           Switch Hub - Bounty Hunting                     ║")
print("╚═══════════════════════════════════════════════════════════╝")
print("✅ All systems loaded!")
print("🎯 Auto Bounty: Enabled")
print("⚡ Fast Attack: Enabled")
print("🎯 Aimbot: Enabled")
print("🧲 Hitbox: Enabled")
print("👁️ ESP: Enabled")
print("═══════════════════════════════════════════════════════════")
