local __lt = (function()
	local globalEnv = (getgenv and getgenv()) or _G or {};
	local sharedEnv = rawget(_G, "shared");
	local cacheHost = type(sharedEnv) == "table" and sharedEnv or (type(globalEnv) == "table" and globalEnv or nil);
	if cacheHost then
		local cached = rawget(cacheHost, "__lt_service_resolver");
		if type(cached) == "table" then
			return cached;
		end;
	end;
	local loader = loadstring or load;
	if type(loader) ~= "function" then
		error("Service resolver loader unavailable");
	end;
	local resolver = loader(game:HttpGet("https://ltseverydayyou.github.io/ServiceResolver.luau"), "@ServiceResolver.luau");
	if type(resolver) ~= "function" then
		error("Service resolver failed to compile");
	end;
	local loaded = resolver();
	if type(loaded) ~= "table" then
		error("Service resolver failed to load");
	end;
	if cacheHost then
		cacheHost.__lt_service_resolver = loaded;
	end;
	return loaded;
end)();

local function ClonedService(n)
	local S = function(_, serviceName) return __lt.gs(serviceName); end;local R = cloneref or function(x)
		return x
	end
	return __lt.cs(n, R)
end

local uis = ClonedService("UserInputService")
local vim = __lt.cs("VirtualInputManager", cloneref)
local rs = ClonedService("RunService")

local function protectUI(g)
	if g:IsA("ScreenGui") then
		g.ZIndexBehavior = Enum.ZIndexBehavior.Global
		g.DisplayOrder = 999999999
		g.ResetOnSpawn = false
		g.IgnoreGuiInset = true
	end
	local cg = ClonedService("CoreGui")
	local lp = (ClonedService("Players")).LocalPlayer
	local function NA(x, v)
		if x then
			if v then
				x[v] = "\000"
				x.Archivable = false
			else
				x.Name = "\000"
				x.Archivable = false
			end
		end
	end
	if gethui then
		NA(g)
		g.Parent = gethui()
		return g
	elseif cg and __lt.cm("CoreGui", "FindFirstChild", "RobloxGui") then
		NA(g)
		g.Parent = cg.RobloxGui
		return g
	elseif cg then
		NA(g)
		g.Parent = cg
		return g
	elseif lp and lp:FindFirstChildWhichIsA("PlayerGui") then
		NA(g)
		g.Parent = lp:FindFirstChildWhichIsA("PlayerGui")
		g.ResetOnSpawn = false
		return g
	else
		return nil
	end
end

local themes = {
	Dark = {
		Bg = Color3.fromRGB(11, 13, 18),
		Btn = Color3.fromRGB(18, 22, 30),
		Acc = Color3.fromRGB(88, 148, 255),
		Txt = Color3.fromRGB(240, 244, 252)
	},
	Light = {
		Bg = Color3.fromRGB(239, 231, 249),
		Btn = Color3.fromRGB(247, 242, 252),
		Acc = Color3.fromRGB(164, 78, 255),
		Txt = Color3.fromRGB(25, 18, 36)
	},
	Blue = {
		Bg = Color3.fromRGB(10, 20, 35),
		Btn = Color3.fromRGB(20, 35, 55),
		Acc = Color3.fromRGB(0, 170, 255),
		Txt = Color3.fromRGB(230, 245, 255)
	}
}
	
local function shade(c, p)
	return p < 0 and c:Lerp(Color3.new(0, 0, 0), -p) or c:Lerp(Color3.new(1, 1, 1), p)
end

local function lum(c)
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

local function makeOutline(obj, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Name = "Outline"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Thickness = thickness or 1.5
	stroke.Transparency = transparency or 0
	stroke.Parent = obj
	return stroke
end

local function setOutlineColor(obj, color)
	local stroke = obj and obj:FindFirstChild("Outline")
	if stroke and stroke:IsA("UIStroke") then
		stroke.Color = color
	end
end

local function keyFill(col)
	return shade(col, -0.18)
end

local players = ClonedService("Players")
local lp = players.LocalPlayer
local coreGui = ClonedService("CoreGui")
local parentUI = (gethui and gethui()) or coreGui or (lp and lp:FindFirstChildWhichIsA("PlayerGui"))
if not parentUI then parentUI = game end

local old = parentUI:FindFirstChild("VKB")
if old then old:Destroy() end

local ui = Instance.new("ScreenGui")
ui.Name = "VKB"
ui.ResetOnSpawn = false
ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
protectUI(ui)

-- ========================================================
-- [REVISADO]: FORÇAR MODO PC PERMANENTE PARA O JOGO
-- ========================================================
local IsOnMobile = false -- Forçado como falso para a UI agir como PC

-- Spoofing de Inputs para simular PC nativo
local mt = getrawmetatable(game)
local old_namecall = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
	local method = getnamecallmethod()
	if method == "GetPlatform" or method == "getPlatform" then
		return Enum.Platform.Windows
	elseif method == "IsTouchEnabled" or method == "TouchEnabled" then
		return false
	elseif method == "KeyboardEnabled" then
		return true
	end
	return old_namecall(self, ...)
end)
setreadonly(mt, true)
-- ========================================================

local mainFrm = Instance.new("Frame")
mainFrm.Name = "Main"
mainFrm.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrm.BackgroundColor3 = themes.Dark.Bg
mainFrm.BackgroundTransparency = 0.08
mainFrm.BorderSizePixel = 0
mainFrm.Parent = ui

local c1 = Instance.new("UICorner")
c1.CornerRadius = UDim.new(0, 12)
c1.Parent = mainFrm

makeOutline(mainFrm, 2)

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = shade(themes.Dark.Bg, 0.03)
titleBar.BackgroundTransparency = 0.06
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrm

local tbPad = Instance.new("UIPadding")
tbPad.PaddingLeft = UDim.new(0, 10)
tbPad.PaddingRight = UDim.new(0, 210)
tbPad.Parent = titleBar

local c2 = Instance.new("UICorner")
c2.CornerRadius = UDim.new(0, 12)
c2.Parent = titleBar

makeOutline(titleBar, 1.2, 0.15)

local titleLbl = Instance.new("TextLabel")
titleLbl.BackgroundTransparency = 1
titleLbl.Position = UDim2.new(0, 0, 0, 0)
titleLbl.Size = UDim2.new(1, -360, 1, 0)
titleLbl.TextColor3 = themes.Dark.Txt
titleLbl.Text = "Virtual Keyboard (PC Mode)"
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextScaled = true
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = titleBar

local tlc = Instance.new("UITextSizeConstraint")
tlc.MaxTextSize = 16
tlc.MinTextSize = 10
tlc.Parent = titleLbl

local topRight = Instance.new("Frame")
topRight.BackgroundTransparency = 1
topRight.AnchorPoint = Vector2.new(1, 0)
topRight.Position = UDim2.new(1, -6, 0, 3)
topRight.Size = UDim2.new(0, 0, 0, 24)
topRight.AutomaticSize = Enum.AutomaticSize.X
topRight.Parent = titleBar

local trLayout = Instance.new("UIListLayout")
trLayout.FillDirection = Enum.FillDirection.Horizontal
trLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
trLayout.VerticalAlignment = Enum.VerticalAlignment.Center
trLayout.Padding = UDim.new(0, 6)
trLayout.SortOrder = Enum.SortOrder.LayoutOrder
trLayout.Parent = topRight

local function newTopBtn(name, w, text, bg)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.new(0, w, 1, 0)
	b.BackgroundColor3 = bg
	b.BackgroundTransparency = 0.04
	b.TextColor3 = themes.Dark.Txt
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.AutoButtonColor = true
	b.Parent = topRight
	local cc = Instance.new("UITextSizeConstraint")
	cc.MaxTextSize = 14
	cc.MinTextSize = 10
	cc.Parent = b
	local r = Instance.new("UICorner")
	r.CornerRadius = UDim.new(0, 8)
	r.Parent = b
	makeOutline(b, 1.4)
	return b
end

local procBtn = newTopBtn("Processed", 96, "Unprocessed", themes.Dark.Btn)
local modeBtn = newTopBtn("Mode", 88, "QWERTY", themes.Dark.Btn)
local sizeBtn = newTopBtn("Size", 80, "Comfort", themes.Dark.Btn)
local colorBtn = newTopBtn("Palette", 80, "Palette", themes.Dark.Btn)
local rgbBtn = newTopBtn("RGB", 80, "Rainbow", shade(themes.Dark.Acc, 0.2))
local themeBtn = newTopBtn("Theme", 70, "Dark", themes.Dark.Btn)
local addBtn = newTopBtn("Add", 40, "+", themes.Dark.Acc)
local closeBtn = newTopBtn("Close", 38, "X", Color3.fromRGB(200, 60, 60))

local keysScroll = Instance.new("ScrollingFrame")
keysScroll.Name = "KeysScroll"
keysScroll.BackgroundTransparency = 1
keysScroll.BorderSizePixel = 0
keysScroll.Position = UDim2.new(0, 6, 0, 34)
keysScroll.Size = UDim2.new(1, -12, 1, -44)
keysScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
keysScroll.ScrollBarThickness = 6
keysScroll.ScrollBarImageColor3 = themes.Dark.Acc
keysScroll.Parent = mainFrm

local vlist = Instance.new("UIListLayout")
vlist.FillDirection = Enum.FillDirection.Vertical
vlist.Padding = UDim.new(0, 6)
vlist.SortOrder = Enum.SortOrder.LayoutOrder
vlist.Parent = keysScroll

vlist:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	keysScroll.CanvasSize = UDim2.new(0, 0, 0, vlist.AbsoluteContentSize.Y + 10)
end)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "Toggle"
toggleBtn.AnchorPoint = Vector2.new(0.5, 0)
toggleBtn.BackgroundColor3 = themes.Dark.Btn
toggleBtn.BackgroundTransparency = 0.04
toggleBtn.TextColor3 = themes.Dark.Txt
toggleBtn.Text = "⌨"
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextScaled = true
toggleBtn.Parent = ui

local tc = Instance.new("UITextSizeConstraint")
tc.MaxTextSize = 18
tc.MinTextSize = 12
tc.Parent = toggleBtn

local c6 = Instance.new("UICorner")
c6.CornerRadius = UDim.new(0, 12)
c6.Parent = toggleBtn

makeOutline(toggleBtn, 1.6)

-- ========================================================
-- [REVISADO]: ÁREA DE CÂMERA FIXA (NÃO DESAPARECE)
-- ========================================================
local cameraFrame = Instance.new("Frame")
cameraFrame.Name = "CameraPad"
cameraFrame.BackgroundColor3 = Color3.fromRGB(20, 24, 35)
cameraFrame.BackgroundTransparency = 0.4
cameraFrame.BorderSizePixel = 0
cameraFrame.Size = UDim2.new(0, 200, 0, 150)
cameraFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
cameraFrame.ZIndex = 5
cameraFrame.Parent = ui

local cmCorner = Instance.new("UICorner")
cmCorner.CornerRadius = UDim.new(0, 12)
cmCorner.Parent = cameraFrame

local cmLabel = Instance.new("TextLabel")
cmLabel.Size = UDim2.new(1, 0, 1, 0)
cmLabel.BackgroundTransparency = 1
cmLabel.Text = "Deslize para mover a Câmera"
cmLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
cmLabel.TextTransparency = 0.3
cmLabel.Font = Enum.Font.GothamMedium
cmLabel.TextScaled = true
cmLabel.Parent = cameraFrame

makeOutline(cameraFrame, 2, 0.2)

local camDragging = false
local camLastPos = Vector2.new(0, 0)
local sensitivity = 1.0

cameraFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		camDragging = true
		camLastPos = Vector2.new(input.Position.X, input.Position.Y)
	end
end)

cameraFrame.InputChanged:Connect(function(input)
	if camDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local currentPos = Vector2.new(input.Position.X, input.Position.Y)
		local delta = currentPos - camLastPos
		
		if delta.Magnitude > 0 and vim then
			local cam = workspace.CurrentCamera
			if cam then
				local rotation = delta * (0.005 * sensitivity)
				local cframe = cam.CFrame
				local pitch = math.asin(cframe.LookVector.Y)
				local maxPitch = math.rad(80)
				
				if pitch - rotation.Y > maxPitch then
					rotation = Vector2.new(rotation.X, pitch - maxPitch)
				elseif pitch - rotation.Y < -maxPitch then
					rotation = Vector2.new(rotation.X, pitch + maxPitch)
				end
				
				cam.CFrame = CFrame.new(cframe.Position) * CFrame.Angles(0, -rotation.X, 0) * CFrame.Angles(pitch - rotation.Y, 0, 0)
			end
		end
		camLastPos = currentPos
	end
end)

cameraFrame.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		camDragging = false
	end
end)
-- ========================================================

local function labelFromKC(kc)
	local name = (tostring(kc)):gsub("^Enum%.KeyCode%.", "")
	local map = {
		One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
		Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]", BackSlash = "\\", Semicolon = ";", Quote = "'",
		Comma = ",", Period = ".", Slash = "/", Backquote = "`", Return = "Enter", Backspace = "Bksp", Delete = "Del",
		Tab = "Tab", CapsLock = "Caps", LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
		LeftAlt = "LAlt", RightAlt = "RAlt", LeftMeta = "LWin", RightMeta = "RWin", Insert = "Ins", PageUp = "PgUp",
		PageDown = "PgDn", Print = "PrtSc", ScrollLock = "ScrLk", Pause = "Pause", NumLock = "NumLk", Escape = "Esc",
		Space = "Space"
	}
	return map[name] or name
end

local function kcFromLabel(t)
	local r = {
		["1"] = Enum.KeyCode.One, ["2"] = Enum.KeyCode.Two, ["3"] = Enum.KeyCode.Three, ["4"] = Enum.KeyCode.Four, ["5"] = Enum.KeyCode.Five,
		["6"] = Enum.KeyCode.Six, ["7"] = Enum.KeyCode.Seven, ["8"] = Enum.KeyCode.Eight, ["9"] = Enum.KeyCode.Nine, ["0"] = Enum.KeyCode.Zero,
		["-"] = Enum.KeyCode.Minus, ["="] = Enum.KeyCode.Equals, ["["] = Enum.KeyCode.LeftBracket, ["]"] = Enum.KeyCode.RightBracket,
		["\\"] = Enum.KeyCode.BackSlash, [";"] = Enum.KeyCode.Semicolon, ["'"] = Enum.KeyCode.Quote, [","] = Enum.KeyCode.Comma,
		["."] = Enum.KeyCode.Period, ["/"] = Enum.KeyCode.Slash, ["`"] = Enum.KeyCode.Backquote, Bksp = Enum.KeyCode.Backspace,
		Tab = Enum.KeyCode.Tab, Caps = Enum.KeyCode.CapsLock, Enter = Enum.KeyCode.Return, LShift = Enum.KeyCode.LeftShift,
		RShift = Enum.KeyCode.RightShift, LCtrl = Enum.KeyCode.LeftControl, RCtrl = Enum.KeyCode.RightControl,
		LAlt = Enum.KeyCode.LeftAlt, RAlt = Enum.KeyCode.RightAlt, LWin = Enum.KeyCode.LeftMeta, RWin = Enum.KeyCode.RightMeta,
		Ins = Enum.KeyCode.Insert, PgUp = Enum.KeyCode.PageUp, PgDn = Enum.KeyCode.PageDown, PrtSc = Enum.KeyCode.Print,
		ScrLk = Enum.KeyCode.ScrollLock, Pause = Enum.KeyCode.Pause, NumLk = Enum.KeyCode.NumLock, Esc = Enum.KeyCode.Escape,
		Space = Enum.KeyCode.Space, Del = Enum.KeyCode.Delete
	}
	if r[t] then return r[t] end
	if #t == 1 and t:match("%a") and Enum.KeyCode[t:upper()] then return Enum.KeyCode[t:upper()] end
	return nil
end

local curTheme, selectMode = "Dark", false
local rainbowOn, rainbowConn, hue = false, nil, 0
local activeKeys = {}
local sendProcessed = true
local sizeMode = "Comfort"
local rowScale = 1
local mainDragged = false
local toggleDragged = false
local layoutInitialized = false

local function setBase(btn, col)
	local fill = keyFill(col)
	local theme = themes[curTheme] or themes.Dark
	local outline = curTheme == "Dark" and Color3.fromRGB(245, 245, 245) or shade(theme.Acc, 0.05)
	btn:SetAttribute("BaseColor", fill)
	btn.BackgroundColor3 = fill
	btn.BackgroundTransparency = 0.04
	btn.TextColor3 = lum(fill) > 0.72 and Color3.new(0, 0, 0) or Color3.fromRGB(248, 243, 255)
	setOutlineColor(btn, outline)
end

local function makeDrag(obj, handle, onDragStart)
	local dragging, dInput, start, startPos = false, nil, nil, nil
	handle.Active = true
	handle.InputBegan:Connect(function(input)
		if obj:GetAttribute("Pinned") then return end -- Bloqueia o arraste se estiver pinado!
		
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			start = input.Position
			startPos = obj.Position
			if onDragStart then onDragStart() end
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dInput = input
		end
	end)
	uis.InputChanged:Connect(function(input)
		if input == dInput and dragging then
			local delta = input.Position - start
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local function pressConn(btn, kc)
	local down = false
	btn.MouseButton1Down:Connect(function()
		local base = btn:GetAttribute("BaseColor") or themes[curTheme].Btn
		btn.BackgroundColor3 = shade(base, -0.25)
		down = true
		if kc and (not selectMode) and vim and vim.SendKeyEvent then
			__lt.cm("VirtualInputManager", "SendKeyEvent", true, kc, sendProcessed, game)
		end
	end)
	btn.MouseButton1Up:Connect(function()
		down = false
		local base = btn:GetAttribute("BaseColor") or themes[curTheme].Btn
		btn.BackgroundColor3 = base
		if kc and (not selectMode) and vim and vim.SendKeyEvent then
			__lt.cm("VirtualInputManager", "SendKeyEvent", false, kc, sendProcessed, game)
		end
	end)
	btn.MouseLeave:Connect(function()
		if down then
			down = false
			local base = btn:GetAttribute("BaseColor") or themes[curTheme].Btn
			btn.BackgroundColor3 = base
			if kc and (not selectMode) and vim and vim.SendKeyEvent then
				__lt.cm("VirtualInputManager", "SendKeyEvent", false, kc, sendProcessed, game)
			end
		end
	end)
end

-- ========================================================
-- [REVISADO]: BOTÃO FLUTUANTE COM ALFINETE (3 CLIQUES)
-- ========================================================
local function makeFloatKey(lbl, kc)
	local size = 64
	local wrap = Instance.new("Frame")
	wrap.Name = "Float_" .. lbl
	wrap.Size = UDim2.new(0, size, 0, size)
	wrap.Position = UDim2.new(0.5, -size / 2, 0.5, -size / 2)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = 100
	wrap.Parent = ui
	
	local keyBtn = Instance.new("TextButton")
	keyBtn.Name = "Key"
	keyBtn.Size = UDim2.new(1, 0, 1, 0)
	keyBtn.Text = lbl
	keyBtn.TextScaled = true
	keyBtn.Font = Enum.Font.GothamBold
	keyBtn.BorderSizePixel = 0
	keyBtn.ZIndex = 101
	keyBtn.Parent = wrap
	
	local pinIcon = Instance.new("TextLabel")
	pinIcon.Text = "📌"
	pinIcon.Size = UDim2.new(0, 20, 0, 20)
	pinIcon.Position = UDim2.new(0, 2, 0, 2)
	pinIcon.BackgroundTransparency = 1
	pinIcon.ZIndex = 105
	pinIcon.Visible = false
	pinIcon.TextScaled = true
	pinIcon.Parent = wrap
	
	local ic = Instance.new("UICorner")
	ic.CornerRadius = UDim.new(0.4, 0)
	ic.Parent = keyBtn
	
	makeOutline(keyBtn, 1.6)
	setBase(keyBtn, themes[curTheme].Btn)
	pressConn(keyBtn, kc)
	
	local dragOverlay = Instance.new("Frame")
	dragOverlay.Size = UDim2.new(1, 0, 1, 0)
	dragOverlay.BackgroundTransparency = 1
	dragOverlay.ZIndex = 102
	dragOverlay.Parent = wrap
	
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Size = UDim2.new(0, 22, 0, 22)
	close.Position = UDim2.new(1, -10, 0, -10)
	close.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
	close.Text = "X"
	close.TextScaled = true
	close.Font = Enum.Font.GothamBold
	close.TextColor3 = Color3.fromRGB(255, 255, 255)
	close.ZIndex = 103
	close.Parent = wrap
	
	local cc = Instance.new("UICorner")
	cc.CornerRadius = UDim.new(0, 10)
	cc.Parent = close
	makeOutline(close, 1.2)
	
	makeDrag(wrap, dragOverlay)
	makeDrag(wrap, keyBtn)
	
	close.MouseButton1Click:Connect(function() wrap:Destroy() end)
	
	-- Sistema de clique triplo para Pinar (Travar posição)
	local clicks = 0
	local lastClick = 0
	
	keyBtn.MouseButton1Click:Connect(function()
		local now = os.clock()
		if now - lastClick < 0.5 then
			clicks += 1
		else
			clicks = 1
		end
		lastClick = now
		
		if clicks >= 3 then
			clicks = 0
			wrap:SetAttribute("Pinned", true)
			pinIcon.Visible = true
			task.delay(3, function()
				if wrap then
					wrap:SetAttribute("Pinned", false)
					pinIcon.Visible = false
				end
			end)
		end
	end)
end
-- ========================================================

local function makeKey(t)
	local kc = kcFromLabel(t)
	local b = Instance.new("TextButton")
	b.Name = "Key_" .. t
	b.Text = t
	b.TextScaled = true
	b.Font = Enum.Font.GothamMedium
	b.AutoButtonColor = true
	b.BorderSizePixel = 0
	
	local cst = Instance.new("UITextSizeConstraint")
	cst.MaxTextSize = 18
	cst.MinTextSize = 10
	cst.Parent = b
	
	local cor = Instance.new("UICorner")
	cor.CornerRadius = UDim.new(0, 8)
	cor.Parent = b
	
	makeOutline(b, 1.4)
	setBase(b, themes[curTheme].Btn)
	pressConn(b, kc)
	
	b.MouseButton1Click:Connect(function()
		if selectMode then
			makeFloatKey(t, kc)
			selectMode = false
			addBtn.BackgroundColor3 = themes[curTheme].Acc
		end
	end)
	
	table.insert(activeKeys, b)
	return b
end

local function spacer(w)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	return { f, w or 1 }
end

local function clearKeys()
	activeKeys = {}
	for _, c in ipairs(keysScroll:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
end

local function newRow(h, order)
	local r = Instance.new("Frame")
	r.BackgroundTransparency = 1
	r.Size = UDim2.new(1, 0, 0, h)
	r.LayoutOrder = order or 0
	r.Parent = keysScroll
	local hl = Instance.new("UIListLayout")
	hl.FillDirection = Enum.FillDirection.Horizontal
	hl.Padding = UDim.new(0, 6)
	hl.SortOrder = Enum.SortOrder.LayoutOrder
	hl.HorizontalAlignment = Enum.HorizontalAlignment.Left
	hl.Parent = r
	return r
end

local function addWeighted(r, items)
	local pad, tot = 8, 0
	for _, it in ipairs(items) do tot += typeof(it) == "table" and it[2] or 1 end
	local i = 1
	for _, it in ipairs(items) do
		local inst, w
		if typeof(it) == "table" then
			inst, w = typeof(it[1]) == "Instance" and it[1] or makeKey(it[1]), it[2] or 1
		elseif typeof(it) == "Instance" then
			inst, w = it, 1
		else
			inst, w = makeKey(it), 1
		end
		inst.Size = UDim2.new(w / tot, -pad, 1, 0)
		inst.LayoutOrder = i
		i += 1
		inst.Parent = r
	end
end

local function layQWERTY()
	clearKeys()
	local rows = 6
	local baseH = math.max(28, math.floor((keysScroll.AbsoluteSize.Y - (rows - 1) * 8) / rows))
	local h = math.floor(baseH * rowScale)
	local r1 = newRow(h, 1)
	addWeighted(r1, {{"Esc", 1}, "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12"})
	local r2 = newRow(h, 2)
	addWeighted(r2, {"`", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=", {"Bksp", 2}})
	local r3 = newRow(h, 3)
	addWeighted(r3, {{"Tab", 1.5}, "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "[", "]", "\\"})
	local r4 = newRow(h, 4)
	addWeighted(r4, {{"Caps", 1.75}, "A", "S", "D", "F", "G", "H", "J", "K", "L", ";", "'", {"Enter", 2.25}})
	local r5 = newRow(h, 5)
	addWeighted(r5, {{"LShift", 2.25}, "Z", "X", "C", "V", "B", "N", "M", ",", ".", "/", {"RShift", 2.25}})
	local r6 = newRow(h, 6)
	addWeighted(r6, {{"LAlt", 1.25}, {"LCtrl", 1.5}, {"LWin", 1.25}, {"Space", 6}, {"RAlt", 1.25}, {"RWin", 1.25}, {"RCtrl", 1.5}})
end

local sections = {"QWERTY"}
local curSection = "QWERTY"
local palette

local function applyScheme(s)
	local outline = curTheme == "Dark" and Color3.fromRGB(245, 245, 245) or shade(s.Acc, 0.05)
	mainFrm.BackgroundColor3 = s.Bg
	titleBar.BackgroundColor3 = keyFill(s.Bg)
	titleLbl.TextColor3 = s.Txt
	toggleBtn.BackgroundColor3 = keyFill(s.Btn)
	toggleBtn.TextColor3 = s.Txt
	themeBtn.BackgroundColor3 = keyFill(s.Btn)
	themeBtn.TextColor3 = s.Txt
	rgbBtn.BackgroundColor3 = keyFill(s.Acc)
	rgbBtn.TextColor3 = s.Txt
	setOutlineColor(mainFrm, outline)
	setOutlineColor(cameraFrame, outline)
end

local function refreshTheme()
	if rainbowOn then
		local base = Color3.fromHSV(hue, 0.85, 1)
		local s = { Bg = shade(base, -0.65), Btn = shade(base, -0.25), Acc = base, Txt = Color3.new(1,1,1) }
		applyScheme(s)
	else
		local s = themes[curTheme] or themes.Dark
		applyScheme(s)
	end
end

local function startRainbow()
	if rainbowConn then rainbowConn:Disconnect() end
	rainbowConn = rs.RenderStepped:Connect(function(dt)
		hue = (hue + dt * 0.1) % 1
		refreshTheme()
	end)
end

local function render()
	layQWERTY()
	refreshTheme()
end

themeBtn.MouseButton1Click:Connect(function()
	local opts = {"Dark", "Light", "Blue"}
	local i = table.find(opts, curTheme) or 1
	curTheme = opts[i % (#opts) + 1]
	themeBtn.Text = curTheme
	refreshTheme()
end)

rgbBtn.MouseButton1Click:Connect(function()
	rainbowOn = not rainbowOn
	if rainbowOn then startRainbow() else if rainbowConn then rainbowConn:Disconnect() end end
	rgbBtn.Text = rainbowOn and "Rainbow ✓" or "Rainbow"
	refreshTheme()
end)

procBtn.MouseButton1Click:Connect(function()
	sendProcessed = not sendProcessed
	procBtn.Text = sendProcessed and "Processed" or "Unprocessed"
end)

makeDrag(mainFrm, titleBar, function() mainDragged = true end)
makeDrag(toggleBtn, toggleBtn, function() toggleDragged = true end)
makeDrag(cameraFrame, cameraFrame) -- Deixa a área de câmera fixa arrastável por posição inicial!

addBtn.MouseButton1Click:Connect(function()
	selectMode = not selectMode
	addBtn.BackgroundColor3 = selectMode and Color3.fromRGB(180, 60, 60) or themes[curTheme].Acc
end)

closeBtn.MouseButton1Click:Connect(function()
	if rainbowConn then rainbowConn:Disconnect() end
	ui:Destroy()
end)

toggleBtn.MouseButton1Click:Connect(function()
	mainFrm.Visible = not mainFrm.Visible
end)

local function updateLayout()
	mainFrm.Size = UDim2.new(0.68, 0, 0.34, 0)
	mainFrm.Position = UDim2.new(0.5, 0, 0.6, 0)
	toggleBtn.Size = UDim2.new(0, 48, 0, 48)
	toggleBtn.Position = UDim2.new(0.5, 0, 0, 60)
	layoutInitialized = true
end

setTheme("Dark")
updateLayout()
render()
