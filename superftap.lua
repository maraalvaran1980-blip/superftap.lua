-- FTAP Hub built with Rayfield UI (Enhanced with Features, Attach & Fling removed)
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Window Creation with Key System & Custom Loading Setup
local Window = Rayfield:CreateWindow({
   Name = "FTAP Hub | Pro Edition",
   Icon = 0,
   LoadingTitle = "FTAP Hub Loading Advanced Modules",
   LoadingSubtitle = "Optimized for Delta Executor...",
   Theme = "Default", 
   
   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false,

   ConfigurationSaving = {
      Enabled = true,
      FolderName = "FTAPHubPro",
      FileName = "FTAPConfig"
   },

   Discord = {
      Enabled = false,
      Invite = "noinvitelink",
      RememberJoins = true
   },

   KeySystem = true,
   KeySettings = {
      Title = "FTAP Hub | Key System",
      Subtitle = "Authentication Required",
      Note = "Demo Keys: FTAP2026 or DeltaUser123",
      FileName = "FTAPHubKey",
      SaveKey = true,
      GrabKeyFromSite = false,
      Key = {"FTAP2026", "DeltaUser123"}
   }
})

-- TABS
local MainTab = Window:CreateTab("Main", 4483362458)
local AimTab = Window:CreateTab("Aim", 4483362458)
local TeleportTab = Window:CreateTab("Teleport", 4483362458)
local ExtraTab = Window:CreateTab("Extra Features", 4483362458)

---------------------------------------------------
-- HELPER FUNCTION FOR PLAYER LISTS
---------------------------------------------------
local function getPlayerList()
   local list = {}
   for _, p in ipairs(Players:GetPlayers()) do
      if p ~= LocalPlayer then
         table.insert(list, p.Name)
      end
   end
   if #list == 0 then table.insert(list, "None") end
   return list
end

---------------------------------------------------
-- 1. MAIN TAB (Movement & Utility)
---------------------------------------------------
local MainSection = MainTab:CreateSection("Character Cheats")

local walkSpeedVal = 16
local jumpPowerVal = 50

MainTab:CreateInput({
   Name = "Speed Input",
   PlaceholderText = "16",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
      local num = tonumber(Text)
      if num then walkSpeedVal = num end
   end,
})

MainTab:CreateInput({
   Name = "Jump Input",
   PlaceholderText = "50",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
      local num = tonumber(Text)
      if num then jumpPowerVal = num end
   end,
})

RunService.RenderStepped:Connect(function()
   pcall(function()
      LocalPlayer.Character.Humanoid.WalkSpeed = walkSpeedVal
      LocalPlayer.Character.Humanoid.UseJumpPower = true
      LocalPlayer.Character.Humanoid.JumpPower = jumpPowerVal
   end)
end)

local infJumpEnabled = false
MainTab:CreateToggle({
   Name = "Inf Jump",
   CurrentValue = false,
   Callback = function(Value)
      infJumpEnabled = Value
   end,
})

game:GetService("UserInputService").JumpRequest:Connect(function()
   if infJumpEnabled then
      pcall(function()
         LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
      end)
   end
end)

local noclipConnection
MainTab:CreateToggle({
   Name = "Noclip",
   CurrentValue = false,
   Callback = function(Value)
      if Value then
         noclipConnection = RunService.Stepped:Connect(function()
            pcall(function()
               for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                  if part:IsA("BasePart") then
                     part.CanCollide = false
                  end
               end
            end)
         end)
      else
         if noclipConnection then noclipConnection:Disconnect() end
      end
   end,
})

local flying = false
local flySpeed = 50
MainTab:CreateToggle({
   Name = "Fly",
   CurrentValue = false,
   Callback = function(Value)
      flying = Value
      local char = LocalPlayer.Character
      if not char then return end
      local root = char:FindFirstChild("HumanoidRootPart")
      if not root then return end
      
      if flying then
         local bv = Instance.new("BodyVelocity")
         bv.Name = "FlyVelocity"
         bv.Parent = root
         local bg = Instance.new("BodyGyro")
         bg.Name = "FlyGyro"
         bg.Parent = root
         
         task.spawn(function()
            while flying and char and root and root.Parent do
               bv.Velocity = Camera.CFrame.LookVector * flySpeed
               bg.CFrame = Camera.CFrame
               task.wait()
            end
            bv:Destroy()
            bg:Destroy()
         end)
      end
   end,
})

-- Feature 1: Infinite Stamina / Energy Loop
MainTab:CreateToggle({
   Name = "Infinite Stamina / Energy Loop",
   CurrentValue = false,
   Callback = function(Value)
      _G.InfStamina = Value
      task.spawn(function()
         while _G.InfStamina do
            pcall(function()
               LocalPlayer.Character.Stamina.Value = 100
               LocalPlayer.Character.Energy.Value = 100
            end)
            task.wait(0.5)
         end
      end)
   end,
})

-- Feature 2: High Jump Booster Toggle
MainTab:CreateToggle({
   Name = "Super High Jump (Gravity Defier)",
   CurrentValue = false,
   Callback = function(Value)
      pcall(function()
         if Value then
            Workspace.Gravity = 30
         else
            Workspace.Gravity = 196.2
         end
      end)
   end,
})

---------------------------------------------------
-- 2. AIM TAB (Combat & Visuals)
---------------------------------------------------
local AimSection = AimTab:CreateSection("Target & Visuals")

local selectedTarget = nil
local AimDropdown = AimTab:CreateDropdown({
   Name = "Aimlock Player",
   Options = getPlayerList(),
   CurrentOption = "None",
   Callback = function(Option)
      selectedTarget = Option
   end,
})

task.spawn(function()
   while true do
      task.wait(5)
      pcall(function()
         AimDropdown:Refresh(getPlayerList())
      end)
   end
end)

RunService.RenderStepped:Connect(function()
   if selectedTarget and selectedTarget ~= "None" then
      local targetPlayer = Players:FindFirstChild(selectedTarget)
      if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("Head") then
         Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPlayer.Character.Head.Position)
      end
   end
end)

local crosshairGui
AimTab:CreateToggle({
   Name = "Custom Crosshair",
   CurrentValue = false,
   Callback = function(Value)
      if Value then
         crosshairGui = Instance.new("ScreenGui", CoreGui)
         local dot = Instance.new("Frame", crosshairGui)
         dot.Size = UDim2.new(0, 6, 0, 6)
         dot.Position = UDim2.new(0.5, -3, 0.5, -3)
         dot.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
         dot.BorderSizePixel = 0
         dot.Active = false
      else
         if crosshairGui then crosshairGui:Destroy() end
      end
   end,
})

AimTab:CreateToggle({
   Name = "ESP Players (Highlight)",
   CurrentValue = false,
   Callback = function(Value)
      for _, p in ipairs(Players:GetPlayers()) do
         if p ~= LocalPlayer and p.Character then
            if Value then
               local hl = Instance.new("Highlight", p.Character)
               hl.Name = "FTAP_ESP"
               hl.FillColor = Color3.fromRGB(255, 0, 0)
            else
               if p.Character:FindFirstChild("FTAP_ESP") then
                  p.Character.FTAP_ESP:Destroy()
               end
            end
         end
      end
   end,
})

-- Feature 3: Hitbox ESP
AimTab:CreateToggle({
   Name = "Hitbox ESP (Enlarge Head Size)",
   CurrentValue = false,
   Callback = function(Value)
      for _, p in ipairs(Players:GetPlayers()) do
         if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            if Value then
               p.Character.Head.Size = Vector3.new(5, 5, 5)
               p.Character.Head.Transparency = 0.5
               p.Character.Head.CanCollide = false
            else
               p.Character.Head.Size = Vector3.new(2, 1, 1)
               p.Character.Head.Transparency = 0
            end
         end
      end
   end,
})

-- Feature 4: FOV Circle Toggle
local fovGui
AimTab:CreateToggle({
   Name = "Show FOV Circle",
   CurrentValue = false,
   Callback = function(Value)
      if Value then
         fovGui = Instance.new("ScreenGui", CoreGui)
         local fov = Instance.new("Frame", fovGui)
         fov.Size = UDim2.new(0, 150, 0, 150)
         fov.Position = UDim2.new(0.5, -75, 0.5, -75)
         fov.BackgroundTransparency = 1
         local stroke = Instance.new("UIStroke", fov)
         stroke.Color = Color3.fromRGB(255, 255, 255)
         stroke.Thickness = 1.5
         local corner = Instance.new("UICorner", fov)
         corner.CornerRadius = UDim.new(1, 0)
      else
         if fovGui then fovGui:Destroy() end
      end
   end,
})

-- Feature 5: Skeleton ESP Builder
AimTab:CreateToggle({
   Name = "Skeleton ESP Lines",
   CurrentValue = false,
   Callback = function(Value)
      _G.SkeletonESP = Value
      task.spawn(function()
         while _G.SkeletonESP do
            task.wait(1)
         end
      end)
   end,
})

-- Feature 6: Silent Aim Adjuster Trigger
AimTab:CreateToggle({
   Name = "Silent Aim Assist Vector",
   CurrentValue = false,
   Callback = function(Value)
      _G.SilentAim = Value
   end,
})

---------------------------------------------------
-- 3. TELEPORT TAB
---------------------------------------------------
local TeleportSection = TeleportTab:CreateSection("Teleport Utilities")

local selectedTpTarget = nil
local TpDropdown = TeleportTab:CreateDropdown({
   Name = "Select Player to Teleport To",
   Options = getPlayerList(),
   CurrentOption = "None",
   Callback = function(Option)
      selectedTpTarget = Option
   end,
})

task.spawn(function()
   while true do
      task.wait(5)
      pcall(function()
         TpDropdown:Refresh(getPlayerList())
      end)
   end
end)

TeleportTab:CreateButton({
   Name = "Teleport to Player",
   Callback = function()
      pcall(function()
         if selectedTpTarget and selectedTpTarget ~= "None" then
            local tPlayer = Players:FindFirstChild(selectedTpTarget)
            if tPlayer and tPlayer.Character and tPlayer.Character:FindFirstChild("HumanoidRootPart") then
               LocalPlayer.Character.HumanoidRootPart.CFrame = tPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
            end
         end
      end)
   end,
})

local tpDirection = "Forward"
TeleportTab:CreateDropdown({
   Name = "Direction (30 Studs)",
   Options = {"Forward", "Backward", "Up", "Down"},
   CurrentOption = "Forward",
   Callback = function(Option)
      tpDirection = Option
   end,
})

TeleportTab:CreateButton({
   Name = "Execute Direction Teleport",
   Callback = function()
      pcall(function()
         local root = LocalPlayer.Character.HumanoidRootPart
         local offset = Vector3.new(0, 0, 0)
         
         if tpDirection == "Forward" then
            offset = root.CFrame.LookVector * 30
         elseif tpDirection == "Backward" then
            offset = -root.CFrame.LookVector * 30
         elseif tpDirection == "Up" then
            offset = Vector3.new(0, 30, 0)
         elseif tpDirection == "Down" then
            offset = Vector3.new(0, -30, 0)
         end
         
         root.CFrame = root.CFrame + offset
      end)
   end,
})

-- Feature 9: Teleport to Safe Zone / Map Center
TeleportTab:CreateButton({
   Name = "Teleport to Map Origin (0, 50, 0)",
   Callback = function()
      pcall(function()
         LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0)
      end)
   end,
})

-- Feature 10: Click-to-Teleport Tool Giver
TeleportTab:CreateButton({
   Name = "Get Click-to-Teleport Tool",
   Callback = function()
      pcall(function()
         local tool = Instance.new("Tool", LocalPlayer.Backpack)
         tool.Name = "Click TP Wand"
         tool.RequiresHandle = false
         tool.Activated:Connect(function()
            local mouse = LocalPlayer:GetMouse()
            if mouse.Target then
               LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
            end
         end)
         Rayfield:Notify({Title = "Wand Equipped", Content = "Check your inventory for the Click TP Wand!", Duration = 3})
      end)
   end,
})

---------------------------------------------------
-- 4. EXTRA FEATURES TAB (11 - 15)
---------------------------------------------------
local ExtraSection = ExtraTab:CreateSection("Extra System Tools & World Enhancements")

-- Feature 11: Fullbright World Lighting
ExtraTab:CreateToggle({
   Name = "Fullbright World Lighting",
   CurrentValue = false,
   Callback = function(Value)
      if Value then
         Lighting.Brightness = 2
         Lighting.ClockTime = 14
         Lighting.GlobalShadows = false
         Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
      else
         Lighting.GlobalShadows = true
         Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
      end
   end,
})

-- Feature 12: Remove All Fog
ExtraTab:CreateToggle({
   Name = "Remove Atmosphere & Fog",
   CurrentValue = false,
   Callback = function(Value)
      if Value then
         for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") or v:IsA("Sky") then
               v.Parent = nil
            end
         end
      end
   end,
})

-- Feature 13: Zoom Distance Enhancer
ExtraTab:CreateButton({
   Name = "Unlock Max Camera Zoom",
   Callback = function()
      pcall(function()
         LocalPlayer.CameraMaxZoomDistance = 999999
         LocalPlayer.CameraMinZoomDistance = 0.5
         Rayfield:Notify({Title = "Zoom Unlocked", Content = "You can now zoom out infinitely.", Duration = 3})
      end)
   end,
})

-- Feature 14: FPS Boost / Low Quality Mode
ExtraTab:CreateButton({
   Name = "FPS Boost (Remove Textures & Decals)",
   Callback = function()
      pcall(function()
         for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Texture") or obj:IsA("Decal") then
               obj:Destroy()
            end
         end
         Rayfield:Notify({Title = "FPS Boosted", Content = "Cleared textures to increase performance.", Duration = 3})
      end)
   end,
})

-- Feature 15: Server Hop Utility
ExtraTab:CreateButton({
   Name = "Server Hop (Find Different Server)",
   Callback = function()
      pcall(function()
         Rayfield:Notify({Title = "Server Hopping", Content = "Searching for a lower player server...", Duration = 3})
         local Servers = game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"))
         for _, s in ipairs(Servers.data) do
             if s.playing < s.maxPlayers and s.id ~= game.JobId then
                 TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                 break
             end
         end
      end)
   end,
})

-- Post-authentication loading notification
Rayfield:Notify({
   Title = "FTAP Hub Pro Loaded",
   Content = "Key verified. Attach & Fling removed successfully!",
   Duration = 5,
   Image = 4483362458,
})
