local ts = game:GetService('TweenService')
local plr = game.Players.LocalPlayer
local Gui = game:GetService("ReplicatedFirst"):WaitForChild("Main")
local SOund = game:GetService("SoundService"):WaitForChild("Sound")

-- text options
local text = {
	"^w^",
	"Made by bruhion",
	"Crazy",
	"Woah",
	">w<",
	":3",
	"Supa",
	"OP",
	special = " ☆"
}

-- setup gui
Gui.Parent = plr.PlayerGui
Gui.Black.Visible = true

-- setup viewport camera
local cam = Instance.new("Camera")
local ViewFrame = Gui.ViewFrame 
cam.Parent = ViewFrame
ViewFrame.CurrentCamera = cam
cam.CFrame = ViewFrame.Value.Value

-- set beat timings
local beats = { 
	.36,
	1,
	1.15,
	1.45,
	1.81,
	2.24,
	2.60,
	3
}

-- aim element at target
local function Point(el, trgt) 
	local elPos = el.AbsolutePosition + (el.AbsoluteSize / 2)
	local dir = trgt - elPos
	local ang = math.atan2(dir.Y, dir.X)
	el.Rotation = math.deg(ang)-90
end

-- start sequence
function star()
	-- hide default ui
	pcall(function()
		game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
	end)
	
	-- play sound and setup warning
	SOund:Play()
	Gui.Black.Visible = false
	Gui.FlashWarning.Visible = true
	
	-- bounce tween
	local t1 = ts:Create(Gui.FlashWarning,TweenInfo.new(.5,Enum.EasingStyle.Bounce),{BackgroundColor3 = Color3.fromRGB(47, 47, 47)})
	t1:Play()
	
	t1.Completed:Once(function() 
		-- fade tween
		t1 = ts:Create(Gui.FlashWarning,TweenInfo.new(.5),{BackgroundColor3 = Color3.fromRGB(21,21,21)})
		t1:Play()
		
		-- move to next part
		t1.Completed:Once(next1) 
	end)
end

-- main animation phase
function next1()
	Gui.Black.Visible = true
	local f = Gui.First 
	f.Visible = true
	
	local currenttime = 0
	local conn
	local g = false
	
	-- transition phase
	local function next2()
		-- prevent double fire
		if g then
			return
		end
		g = true
		conn:Disconnect()
		
		-- flash screen white
		local t1 = ts:Create(Gui.Black,TweenInfo.new(1.3),{BackgroundColor3 = Color3.fromRGB(255,255,255)})
		t1:Play() 
		
		t1.Completed:Once(function()
			-- reset random and hide initial
			math.randomseed(tick())
			Gui.Black.BackgroundColor3 = Color3.fromRGB(0,0,0)
			Gui.First.Visible = false
			
			-- spawn moving text
			local function makerandomt(text1,sp)
				local newlbl = Gui.RandomLol:Clone()
				newlbl.Parent = Gui
				newlbl.Visible = true
				game:GetService('Debris'):AddItem(newlbl,10)
				
				local middle = workspace.CurrentCamera.ViewportSize/2
				
				-- assign text and start position
				if text1 then
					if sp then
						newlbl.Size = UDim2.fromScale(.5,.2)
					end
					newlbl.Text = text1
					newlbl.Position = UDim2.fromScale(newlbl.Position.X.Scale+(math.random()-.5)*.7,newlbl.Position.Y.Scale-1e-1)
					Point(newlbl,middle)
				else
					newlbl.Text = "Prepare!!"
				end
				
				-- fade out text
				ts:Create(newlbl,TweenInfo.new(1),{TextTransparency = 1}):Play()
				
				local middle = workspace.CurrentCamera.ViewportSize / 2
				local basepos = newlbl.AbsolutePosition
				local dir = (basepos - middle).Unit
				local distance = (middle * 2) / 10 
				local goal = dir * distance
				local conn3, maxtime = nil, 0
				
				-- move text outward
				conn3 = game:GetService("RunService").RenderStepped:Connect(function(dt)
					maxtime += dt
					
					-- spin if special
					if sp then
						newlbl.Rotation += 90 * dt * 2
					end
					
					-- update position
					if text1 then
						newlbl.Position = UDim2.fromOffset(
							basepos.X + (goal.X * maxtime)/2, 
							basepos.Y + (goal.Y * maxtime)/2
						)
					end
					
					-- stop loop
					if maxtime > 4 then
						conn3:Disconnect()
					end
				end)
			end
			
			local conn2,prevd,alldt,total = nil,0,0,0
			
			-- cleanup phase
			local function final()
				-- flash screen
				local t2 = ts:Create(Gui.Black,TweenInfo.new(.2),{BackgroundColor3 = Color3.fromRGB(255,255,255)})
				
				-- hide all labels
				for _,e in next,Gui:GetChildren() do
					if e:IsA("TextLabel") and e.Visible then
						e.Visible = false
					end
				end
				
				Gui.FlashWarning.Visible = false
				t2:Play()
				
				-- fade to clear
				t2.Completed:Once(function()
					ts:Create(Gui.Black,TweenInfo.new(.8),{BackgroundTransparency = 1}):Play()
				end)
				
				-- restore default ui
				pcall(function()
					game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,true)
				end)
			end
			
			-- text spawner loop
			conn2 = game:GetService("RunService").RenderStepped:Connect(function(dt)
				alldt += dt
				
				-- spawn interval check
				if alldt-prevd >= .19 then
					warn('created')
					prevd = alldt
					total += 1 
					local text1 = text[total]
					
					-- spawn normal or special
					if math.random(1,4) == 1 or not text1 then
						makerandomt(text.special,true)
					else
						makerandomt(text1)
					end
				end
				
				-- end loop and finish
				if alldt >= 1.5 then
					makerandomt()
					conn2:Disconnect()
					final()
				end
			end)
			
		end)
	end
	
	-- move viewport across screen
	local t3 = ts:Create(ViewFrame,TweenInfo.new(.7,Enum.EasingStyle.Back),{Position = UDim2.fromScale(-.3,1)})
	t3:Play() 
	
	t3.Completed:Once(function()
		t3 = ts:Create(ViewFrame,TweenInfo.new(2.2),{Position = UDim2.fromScale(.3,1)})
		t3:Play()
		
		t3.Completed:Once(function()
			ts:Create(ViewFrame,TweenInfo.new(.5),{Position = UDim2.fromScale(1.3,1)}):Play()
		end)
	end)
	
	local original = ViewFrame.Char:GetPivot()
	
	-- character animation loop
	conn = game:GetService("RunService").RenderStepped:Connect(function(dt)
		currenttime += dt
		
		-- spin and scale character parts
		ViewFrame.Char:PivotTo(original*CFrame.Angles(0,5*dt,0))
		ViewFrame.Char:FindFirstChild("Nani Eye"):ScaleTo(.178+(currenttime/20))
		ViewFrame.Char.Star.CFrame = ViewFrame.Char.Star.CFrame * CFrame.Angles(0,(dt/8+2-currenttime)/60,0)
		
		-- show beat labels on time
		for i,value in next,beats do
			if value <= currenttime then
				f:FindFirstChild("E"..tostring(i)).Visible = true
			end
		end
		
		-- trigger next phase
		if 3 <= currenttime then
			next2()
		end
	end)
	
end

-- run script after delay
task.delay(5,star)
