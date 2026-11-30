--[[ EcoGX · Full · visualsui ]]
print("[EcoGX] boot")
pcall(function()
	if type(getgenv) == "function" then getgenv().__EcoxRunning = false end
end)
pcall(function()
	if type(Library) == "table" and type(Library.Unload) == "function" then
		Library:Unload()
	end
end)

local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local GuiService = game:GetService("GuiService")
--
local Client = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Camera = Workspace.CurrentCamera
if not Camera then
    pcall(function() Camera = Workspace:FindFirstChildWhichIsA("Camera") end)
end
local Viewport = Vector2.new(1920, 1080)
pcall(function()
    if Camera and Camera.ViewportSize then Viewport = Camera.ViewportSize end
end)
--
do -- Folders
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" then
            if not isfolder("gamesense") then makefolder("gamesense") end
            if not isfolder("gamesense/Configs") then makefolder("gamesense/Configs") end
            if not isfolder("ecogx") then makefolder("ecogx") end
            if not isfolder("ecogx/configs") then makefolder("ecogx/configs") end
        end
    end)
end
--

-- ============================ Library shim → visualsui ============================
do
	local vlib
	local EMBEDDED_VISUALSUI = [=[local ASSETS = ...;

if not LPH_OBFUSCATED then
	local a = function() end
	local g = getgenv and getgenv() or _G
	g.LPH_ATTRIBUTES = a
	g.ENCRYPT, g.VM, g.PRESET, g.OPTIMIZE, g.TRANSFORM, g.ERROR_HANDLING = a, a, a, a, a, a
	g.UNROLL, g.INLINE, g.NO_UPVALUES = a, a, a
	g.NONE, g.OPAL, g.ONYX, g.FAST, g.BALANCED, g.SECURE = a, a, a, a, a, a
	g.EXTRACT, g.CONTROL_FLOW, g.REWRITE_NAMECALLS, g.GLOBALS, g.CONSTANTS = a, a, a, a, a
end

LPH_ATTRIBUTES(VM(NONE), TRANSFORM(EXTRACT))

local next, pairs, ipairs = next, pairs, ipairs

cloneref = cloneref or function(o) return o end
gethui = gethui or get_hidden_gui
getcustomasset = getcustomasset or getsynasset
getgenv = getgenv or getfenv

-- Some mobile executors expose gethui/protect_gui but throw when the hidden
-- container is not ready. Keep that from aborting the whole UI bootstrap.
do
	local rawHui = gethui or get_hidden_gui
	local function safeHui()
		if type(rawHui) == "function" then
			local ok, result = pcall(rawHui)
			if ok and typeof(result) == "Instance" then return result end
		end
	end

	gethui = safeHui
	get_hidden_gui = safeHui
end

local tws = cloneref(game:GetService("TweenService"))
local txs = cloneref(game:GetService("TextService"))
local uis = cloneref(game:GetService("UserInputService"))
local rs = cloneref(game:GetService("RunService"))
local plrs = cloneref(game:GetService("Players"))
local gus = cloneref(game:GetService("GuiService"))
local lp = plrs.LocalPlayer
local mouse = lp:GetMouse()
local clipput = setclipboard or toclipboard or (clipboard and clipboard.set)
local clipget = getclipboard or readclipboard or (clipboard and clipboard.get)
local hui = gethui and gethui()

if not hui then
	local ok, core = pcall(function() return cloneref(game:GetService("CoreGui")) end)
	hui = ok and core or nil
end

hui = hui or lp:WaitForChild("PlayerGui")
local prot = protect_gui or protectgui or (syn and syn.protect_gui) or function(g) return g end

local visualsui = {}

visualsui.ver = "67"
visualsui.wins = {}
visualsui.conns = {}

local drawmask = getgenv().visuals_drawmask

if type(drawmask) ~= "table" then
	drawmask = {}
	getgenv().visuals_drawmask = drawmask
end

visualsui.drawmask = drawmask

local function maskdel(f)
	for i = #drawmask, 1, -1 do
		if drawmask[i] == f then
			table.remove(drawmask, i)
		end
	end
end

local function maskadd(f)
	for i = #drawmask, 1, -1 do
		local e = drawmask[i]

		if e == f or typeof(e) ~= "Instance" or not e.Parent then
			table.remove(drawmask, i)
		end
	end

	drawmask[#drawmask + 1] = f
end

-- Detect the device at load time. There is intentionally no persisted/manual
-- layout override: Delta can expose a stale layout file or a virtual input
-- device and make a desktop stick in the phone UI on later injects.
visualsui.layout = "auto"

local touch = uis.TouchEnabled
local keyboard = uis.KeyboardEnabled
local mouseEnabled = uis.MouseEnabled

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local preferredTouch = false
pcall(function() preferredTouch = uis.PreferredInput == Enum.PreferredInput.Touch end)
-- getgenv().VISUALS_FORCE_MOBILE is for looking at the phone layout on a PC;
-- it lives only in this session, so nothing can get stuck on it
local forced = false
pcall(function() forced = getgenv().VISUALS_FORCE_MOBILE == true end)
visualsui.mobile = forced or (touch and (preferredTouch or not mouseEnabled or math.min(viewport.X, viewport.Y) < 700))
visualsui.scale = visualsui.mobile and 0.85 or 1

local sc = visualsui.scale

visualsui.theme = {
	bg = Color3.fromRGB(6, 6, 8),
	side = Color3.fromRGB(12, 12, 15),
	panel = Color3.fromRGB(11, 11, 14),
	head = Color3.fromRGB(15, 15, 18),
	line = Color3.fromRGB(52, 52, 64),
	glow = Color3.fromRGB(150, 152, 175),
	text = Color3.fromRGB(240, 240, 245),
	dim = Color3.fromRGB(122, 122, 134),
	accent = Color3.fromRGB(255, 255, 255),
}

visualsui.icons = {
	activity = 137527339160230,
	banknote = 113703117675594,
	bell = 84691420588185,
	book = 74111869099427,
	bot = 70979486241131,
	box = 117371753006597,
	boxes = 95055252135506,
	brain = 116902501990569,
	bug = 75649814233484,
	car = 91451724283877,
	["car-front"] = 79993076477613,
	check = 86817768619372,
	["chevron-down"] = 71457658246709,
	["chevron-right"] = 101007429951147,
	["chevron-up"] = 98648581502859,
	["circle-dot"] = 122878673716704,
	["clipboard-paste"] = 79192963603923,
	clock = 136533241128438,
	code = 75851496262862,
	copy = 116378866141355,
	pipette = 104047428948587,
	cog = 123222732420633,
	coins = 117341212186115,
	compass = 73836660434977,
	crosshair = 83752373575368,
	crown = 92253403464658,
	database = 99154172590159,
	dices = 116678154854810,
	ellipsis = 101330725759187,
	eye = 127234874352422,
	["eye-off"] = 85207295981701,
	["file-text"] = 92774566080911,
	fish = 114555142566431,
	flame = 125012650497883,
	folder = 77937190465422,
	footprints = 80792036653047,
	["gamepad-2"] = 99293705721130,
	gauge = 128279962545721,
	ghost = 132705178126217,
	globe = 125685532120024,
	hand = 83088528355903,
	heart = 88525382655929,
	home = 109841253338329,
	image = 114022611279795,
	info = 120620848266512,
	key = 83474888140571,
	keyboard = 121978468376124,
	layers = 114499998778667,
	link = 86131768436965,
	list = 101699539545687,
	lock = 119765975153029,
	["log-out"] = 140299936053191,
	map = 131325044235094,
	["map-pin"] = 137091405832737,
	minus = 95070996149109,
	monitor = 70520152532392,
	move = 77028714324861,
	["mouse-pointer"] = 113428527051320,
	package = 106101842173393,
	palette = 127369887384101,
	["person-standing"] = 101118444346965,
	pickaxe = 111300940329486,
	plus = 101123124881873,
	power = 89331085993646,
	radar = 132868138496209,
	["refresh-cw"] = 106497040962250,
	rocket = 109537053598807,
	save = 122894934359450,
	["scan-eye"] = 109514269737059,
	search = 72296609649861,
	send = 94849431195865,
	settings = 106205298246017,
	["settings-2"] = 109485777305919,
	shield = 106509993556171,
	["shield-check"] = 71867984579031,
	shirt = 128162112866809,
	["shopping-cart"] = 79435149356304,
	skull = 101060850237115,
	["sliders-horizontal"] = 125396339381135,
	sparkles = 105634041692696,
	star = 72669221096319,
	["swatch-book"] = 70990631477660,
	sword = 121406454377051,
	swords = 99199363807265,
	target = 121091323240554,
	terminal = 102379915564176,
	["toggle-right"] = 129483325318573,
	["trash-2"] = 126010725826757,
	user = 114567720540659,
	users = 85332511060401,
	["users-round"] = 103880524805720,
	video = 99411215690870,
	["volume-2"] = 129861259578431,
	["wand-sparkles"] = 115623066336607,
	wifi = 104941258142372,
	wrench = 85345725497834,
	x = 116396312853810,
	zap = 109718589733073,
}

local function icon(v)
	if type(v) == "number" then
		return "rbxassetid://" .. v
	end

	if type(v) ~= "string" or v == "" then
		return ""
	end

	if string.find(v, "://", 1, true) then
		return v
	end

	if string.match(v, "^%d+$") then
		return "rbxassetid://" .. v
	end

	local id = visualsui.icons[string.lower(v)]

	return id and ("rbxassetid://" .. id) or ""
end

local shots = {
	asset = "rbxthumb://type=Asset&id=%d&w=150&h=150",
	bundlethumbnail = "rbxthumb://type=BundleThumbnail&id=%d&w=150&h=150",
	avatarheadshot = "rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150",
	avatar = "rbxthumb://type=Avatar&id=%d&w=352&h=352",
	avatarbust = "rbxthumb://type=AvatarBust&id=%d&w=150&h=150",
	gameicon = "rbxthumb://type=GameIcon&id=%d&w=150&h=150",
	gamepass = "rbxthumb://type=GamePass&id=%d&w=150&h=150",
	badgeicon = "rbxthumb://type=BadgeIcon&id=%d&w=150&h=150",
	outfit = "rbxthumb://type=Outfit&id=%d&w=150&h=150",
	group = "rbxthumb://type=GroupIcon&id=%d&w=150&h=150",
}

local terse = {
	LeftAlt = "LAlt",
	RightAlt = "RAlt",
	LeftShift = "LShift",
	RightShift = "RShift",
	LeftControl = "LCtrl",
	RightControl = "RCtrl",
	LeftSuper = "LWin",
	RightSuper = "RWin",
	LeftMeta = "LMeta",
	RightMeta = "RMeta",
	Backspace = "Bksp",
	CapsLock = "Caps",
	Insert = "Ins",
	Delete = "Del",
	PageUp = "PgUp",
	PageDown = "PgDn",
	Escape = "Esc",
	Return = "Enter",
	PrintScreen = "PrtSc",
	ScrollLock = "ScrLk",
	NumLock = "NumLk",
	Semicolon = ";",
	Comma = ",",
	Period = ".",
	Slash = "/",
	BackSlash = "\\",
	Quote = "'",
	LeftBracket = "[",
	RightBracket = "]",
	Minus = "-",
	Equals = "=",
	Backquote = "`",
	Unknown = "None",
}

local function keyname(k)
	if typeof(k) ~= "EnumItem" then
		return "None"
	end

	local n = k.Name

	if terse[n] then
		return terse[n]
	end

	local pad = string.match(n, "^Keypad(.+)$")

	if pad then
		return "Num" .. pad
	end

	return n
end

local med = TweenInfo.new(0.18)
local quick = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local glide = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local soft = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)


local function rnd()
	local t = table.create(12)
	for i = 1, 12 do
		t[i] = string.char(math.random(97, 122))
	end
	return table.concat(t)
end

local function new(cls, props, parent)
	local o = Instance.new(cls)
	if cls == "Sound" then o:SetAttribute("VisualsOwned", true) end
	if cls == "ImageButton" or cls == "TextButton" then
		o.AutoButtonColor = false
		o.Selectable = false
	end
	for k, v in next, props do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function conn(sig, fn)
	if #visualsui.conns > 128 then
		for i = #visualsui.conns, 1, -1 do
			if not visualsui.conns[i].Connected then table.remove(visualsui.conns, i) end
		end
	end
	local c = sig:Connect(fn)
	table.insert(visualsui.conns, c)
	return c
end

local function anim(o, info, props)
	local t = tws:Create(o, info, props)
	t:Play()
	return t
end

local function shrink(o)
	if sc ~= 1 then
		new("UIScale", { Scale = sc }, o)
	end

	return o
end

-- A CanvasGroup draws its children into a texture and then draws that, and
-- text drawn that way loses its edges - soft, uneven letters all over the
-- menu, worst on phones where the texture is smaller than the screen it
-- covers. A group only has to be a group while it fades, so at rest what is
-- on screen moves into a plain twin laid under it. Hidden children (the
-- dropdown popups, over a thousand of them) stay put: moving them made
-- opening the menu hitch, and the group, lifted one layer, keeps them above.
local mirrored = { "AnchorPoint", "Position", "Size", "LayoutOrder" }

local function crisp(group)
	local twin = Instance.new("Frame")
	twin.Name = rnd()
	twin.BorderSizePixel = 0
	twin.ClipsDescendants = group.ClipsDescendants
	twin.ZIndex = group.ZIndex
	twin.Visible = false

	for _, key in next, mirrored do
		twin[key] = group[key]
	end

	for _, d in next, group:GetChildren() do
		if d:IsA("UICorner") then
			d:Clone().Parent = twin
		end
	end

	twin.Parent = group.Parent

	local resting, keep = false, nil

	local function shown(child)
		return child:IsA("GuiObject") and child.Visible
	end

	local function rest()
		if resting or group.GroupTransparency > 0.001 or not group.Parent then
			return
		end

		resting = true
		keep = { bg = group.BackgroundTransparency, active = group.Active, z = group.ZIndex }
		twin.BackgroundColor3 = group.BackgroundColor3
		twin.BackgroundTransparency = keep.bg
		twin.Active = keep.active
		twin.ZIndex = keep.z

		for _, child in next, group:GetChildren() do
			if shown(child) then
				child.Parent = twin
			end
		end

		group.BackgroundTransparency = 1
		group.Active = false
		group.ZIndex = keep.z + 1
		twin.Visible = group.Visible
	end

	local function wake()
		if not resting then
			return
		end

		resting = false

		for _, child in next, twin:GetChildren() do
			if not child:IsA("UICorner") then
				child.Parent = group
			end
		end

		group.BackgroundTransparency = keep.bg
		group.Active = keep.active
		group.ZIndex = keep.z
		twin.Visible = false
	end

	conn(group:GetPropertyChangedSignal("GroupTransparency"), function()
		if group.GroupTransparency > 0.001 then
			wake()
		else
			rest()
		end
	end)

	conn(group:GetPropertyChangedSignal("Visible"), function()
		twin.Visible = resting and group.Visible
	end)

	for _, key in next, mirrored do
		conn(group:GetPropertyChangedSignal(key), function()
			twin[key] = group[key]
		end)
	end

	-- something shown inside the group while it rests belongs on the twin
	conn(group.ChildAdded, function(child)
		if resting then
			task.defer(function()
				if resting and child.Parent == group and shown(child) then
					child.Parent = twin
				end
			end)
		end
	end)

	conn(group.Destroying, function()
		twin:Destroy()
	end)

	rest()

	return twin
end

local function apos(o)
	return o.AbsolutePosition / sc
end

local function asz(o)
	return o.AbsoluteSize / sc
end

local function acs(o)
	return o.AbsoluteContentSize / sc
end

local rides = setmetatable({}, { __mode = "k" })
local skip = setmetatable({}, { __mode = "k" })

local function outq(t)
	return 1 - (1 - t) ^ 5
end

local function inq(t)
	return t * t
end

local function flow(o, dur, curve, step, lag)
	local prev = rides[o]

	if prev then
		prev:Disconnect()
		rides[o] = nil
	end

	local t = -(lag or 0)
	local c

	c = rs.RenderStepped:Connect(function(dt)
		if not o.Parent then
			c:Disconnect()

			if rides[o] == c then
				rides[o] = nil
			end

			return
		end

		t = math.min(t + dt, dur)

		if t < 0 then
			step(0)

			return
		end

		step(curve(t / dur))

		if t >= dur then
			c:Disconnect()

			if rides[o] == c then
				rides[o] = nil
			end
		end
	end)

	rides[o] = c

	return c
end

local function round(o, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function hexof(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function fromhex(s)
	if type(s) ~= "string" then
		return nil
	end

	local raw = string.gsub(s, "[^%x]", "")

	if #raw == 3 then
		raw = string.gsub(raw, "%x", "%1%1")
	end

	if #raw ~= 6 then
		return nil
	end

	local n = tonumber(raw, 16)

	if not n then
		return nil
	end

	return Color3.fromRGB(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
end

local function fade(o, rot, keys)
	return new("UIGradient", {
		Rotation = rot,
		Transparency = NumberSequence.new(keys),
	}, o)
end

local nooks = {
	Vector3.new(1, 1, 1),
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, 1),
	Vector3.new(1, -1, -1),
	Vector3.new(-1, 1, 1),
	Vector3.new(-1, 1, -1),
	Vector3.new(-1, -1, 1),
	Vector3.new(-1, -1, -1),
}

local optionalAssetsBlocked = false
local function optionalAsset(fn)
	if optionalAssetsBlocked then return nil end
	local done, abandoned, result = false, false, nil
	task.spawn(function()
		local ok, value = pcall(fn)
		if not abandoned then result = ok and value or nil; done = true end
	end)
	local deadline = os.clock() + 1.5
	while not done and visualsui.alive ~= false and os.clock() < deadline do task.wait(0.03) end
	if not done or visualsui.alive == false then
		abandoned = true
		if not done and visualsui.alive ~= false then
			optionalAssetsBlocked = true
			visualsui.assetIssue = "optional UI asset timed out"
		end
		return nil
	end
	return result
end

local function pullasset(name)
	local grab = type(ASSETS) == "table" and ASSETS.asset or getgenv().visuals_asset

	if type(grab) ~= "function" or type(name) ~= "string" or name == "" then
		return nil
	end

	local res = optionalAsset(function() return grab(name) end)

	if type(res) == "string" and res ~= "" then
		return res
	end
end

local function pulllist(prefix)
	local names = type(ASSETS) == "table" and ASSETS.under or getgenv().visuals_assetlist

	if type(names) ~= "function" then
		return {}
	end

	local ok, res = pcall(names, prefix)

	if ok and type(res) == "table" then
		return res
	end

	return {}
end

local function asset(paths)
	if type(ASSETS) == "table" then
		return pullasset(paths[1]) or ""
	end
	if getcustomasset and isfile then
		for _, p in next, paths do
			local res = optionalAsset(function()
				return isfile(p) and getcustomasset(p) or nil
			end)
			if type(res) == "string" and res ~= "" then
				return res
			end
		end
	end
	local got = pullasset(string.match(tostring(paths[1] or ""), "([^/\\]+)$"))
	if got then
		return got
	end
	return ""
end

local locks = 0

local function latch(d)
	locks = math.max(locks + d, 0)
end

-- Calls done() once the pointer that started a drag is no longer down. A phone
-- does not always deliver the matching "ended" event, and a drag that never
-- ended kept the page it sits on from scrolling.
local function untilReleased(input, done)
	local watch
	watch = rs.Heartbeat:Connect(function()
		local down

		if input and input.UserInputType == Enum.UserInputType.Touch then
			down = input.UserInputState == Enum.UserInputState.Begin or input.UserInputState == Enum.UserInputState.Change
		else
			down = uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		end

		if not down then
			watch:Disconnect()
			done()
		end
	end)

	return watch
end

-- A drag that ends off a control, or on one destroyed mid-drag, can leave the
-- counter standing. Nothing then closes again and the popup's backdrop eats
-- every click. With no button held and no box being typed in there is nothing
-- left to protect, so the counter is let go.
do
	local touches, idle = {}, 0

	conn(uis.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.Touch then
			touches[i] = true
		end
	end)

	local function held()
		for t in next, touches do
			if t.UserInputState == Enum.UserInputState.Begin or t.UserInputState == Enum.UserInputState.Change then
				return true
			end

			touches[t] = nil
		end

		return uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	end

	conn(rs.Heartbeat, function(dt)
		if locks > 0 and not held() and not uis:GetFocusedTextBox() then
			idle += dt

			if idle > 0.4 then
				locks = 0
				idle = 0
			end
		else
			idle = 0
		end
	end)
end

local sky = nil
local skyzone = nil
local overkeys = nil

local function inset()
	local ok, v = pcall(function()
		return gus:GetGuiInset()
	end)

	if ok and typeof(v) == "Vector2" then
		return v
	end

	return Vector2.zero
end

local function inside(frame, slack)
	if not frame or not frame.Parent or not frame.Visible then
		return false
	end

	local s = frame.AbsoluteSize

	if s.X <= 0 or s.Y <= 0 then
		return false
	end

	local p = frame.AbsolutePosition + inset()

	slack = slack or 0

	local m = uis:GetMouseLocation()

	return m.X >= p.X - slack and m.X <= p.X + s.X + slack and m.Y >= p.Y - slack and m.Y <= p.Y + s.Y + slack
end

local function sink()
	local s = sky

	if not s then
		return
	end

	sky = nil
	skyzone = nil

	s()
end

conn(uis.InputBegan, function(i, typing)
	if not sky or typing then
		return
	end

	if locks > 0 then
		return
	end

	if overkeys and overkeys() then
		return
	end

	if skyzone and inside(skyzone, 2) then
		return
	end

	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		sink()
	end
end)

local function drag(handle, target, speed)
	local info = TweenInfo.new(speed or 0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	-- a finger is followed by that finger alone: with every touch counted, the
	-- thumb on the joystick pulled the window (or the watermark) across the
	-- screen and letting go of it dropped the drag
	local held, origin, base, finger = false, nil, nil, nil

	conn(handle.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local spot, seat = i.Position, target.Position

		task.wait()

		if locks > 0 or i.UserInputState == Enum.UserInputState.End then
			return
		end

		held, origin, base = true, spot, seat
		finger = i.UserInputType == Enum.UserInputType.Touch and i or nil

		local stop
		stop = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				held = false
				stop:Disconnect()
			end
		end)
	end)

	conn(uis.InputEnded, function(i)
		if finger then
			if i == finger then
				held = false
			end
		elseif i.UserInputType == Enum.UserInputType.MouseButton1 then
			held = false
		end
	end)

	conn(uis.InputChanged, function(i)
		if not held or locks > 0 then
			return
		end

		if finger then
			if i ~= finger then
				return
			end
		elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		local d = i.Position - origin
		local goal = UDim2.new(
			base.X.Scale,
			math.floor(base.X.Offset + d.X),
			base.Y.Scale,
			math.floor(base.Y.Offset + d.Y)
		)

		-- under a finger it sits where the finger is; the eased follow reads
		-- as lag on a touch screen
		if finger then
			target.Position = goal
		else
			anim(target, info, { Position = goal })
		end
	end)
end

local function net(parent, count, reach, speed, zi)
	local th = visualsui.theme

	local layer = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = zi,
	}, parent)

	local api = { layer = layer, on = true, veil = 0, marks = {} }
	local dots, link, hook = {}, {}, {}

	skip[layer] = true

	local function strand(alpha)
		local o = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = th.glow,
			BackgroundTransparency = alpha,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 1),
			Visible = false,
			ZIndex = zi,
		}, layer)

		skip[o] = true

		return o
	end

	for i = 1, count do
		local s = math.random(2, 4)
		local base = 0.2 + math.random() * 0.3

		local o = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = th.glow,
			BackgroundTransparency = base,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(s, s),
			ZIndex = zi + 1,
		}, layer)

		new("UICorner", { CornerRadius = UDim.new(1, 0) }, o)

		skip[o] = true

		dots[i] = {
			o = o,
			base = base,
			x = math.random(),
			y = math.random(),
			vx = (math.random() - 0.5) * speed,
			vy = (math.random() - 0.5) * speed,
			px = 0,
			py = 0,
			jam = 0,
		}
	end

	for i = 1, count do
		link[i] = {}

		for j = i + 1, count do
			link[i][j] = strand(1)
		end

		hook[i] = strand(1)
	end

	local function put(l, ax, ay, bx, by, span)
		local dx, dy = bx - ax, by - ay
		local dist = math.sqrt(dx * dx + dy * dy)

		if dist >= span or dist < 2 then
			if l.Visible then
				l.Visible = false
			end

			return
		end

		local t = dist / span
		local base = 0.35 + 0.6 * t * t

		l.Size = UDim2.fromOffset(dist, 1)
		l.Position = UDim2.fromOffset((ax + bx) * 0.5, (ay + by) * 0.5)
		l.Rotation = math.deg(math.atan2(dy, dx))
		l.BackgroundTransparency = base + (1 - base) * api.veil
		l.Visible = true
	end

	local rects, pts = {}, {}
	local carry = 0

	api.conn = conn(rs.RenderStepped, function(dt)
		if not api.on then
			carry = 0

			return
		end

		carry = math.min(carry + dt, 0.1)

		-- the dots drift a few pixels a second; 30 steps a second (20 on a
		-- phone) look the same as 60 and halve the ~90 frames rewritten per step
		local tick = visualsui.mobile and 1 / 20 or 1 / 30

		if carry < tick then
			return
		end

		dt = carry
		carry %= tick

		local size = asz(layer)
		local w, h = size.X, size.Y

		if w < 1 or h < 1 then
			return
		end

		local step = math.min(dt, 0.05)
		local span = reach * math.min(w, h)
		local origin = apos(layer)

		table.clear(rects)
		table.clear(pts)

		for _, m in next, api.marks do
			if m.Parent and m.Visible then
				local p = apos(m) - origin
				local s = asz(m)
				local x1, y1, x2, y2 = p.X, p.Y, p.X + s.X, p.Y + s.Y

				table.insert(rects, { x1 - 3, y1 - 3, x2 + 3, y2 + 3 })

				for _, c in next, { { x1, y1 }, { x2, y1 }, { x1, y2 }, { x2, y2 } } do
					if c[1] > 3 and c[1] < w - 3 and c[2] > 3 and c[2] < h - 3 then
						table.insert(pts, c)
					end
				end
			end
		end

		for _, d in next, dots do
			d.x += d.vx * step
			d.y += d.vy * step

			if d.x < 0.015 or d.x > 0.985 then
				d.vx = -d.vx
				d.x = math.clamp(d.x, 0.015, 0.985)
			end

			if d.y < 0.015 or d.y > 0.985 then
				d.vy = -d.vy
				d.y = math.clamp(d.y, 0.015, 0.985)
			end

			d.px, d.py = d.x * w, d.y * h
			d.hit = false

			for _, rc in next, rects do
				if d.px > rc[1] and d.px < rc[3] and d.py > rc[2] and d.py < rc[4] then
					local l, r = d.px - rc[1], rc[3] - d.px
					local t, b = d.py - rc[2], rc[4] - d.py
					local m = math.min(l, r, t, b)
					local sp = math.max(math.abs(d.vx), math.abs(d.vy), speed * 0.75)

					if m == l and rc[1] > 4 then
						d.vx = -sp
					elseif m == r and rc[3] < w - 4 then
						d.vx = sp
					elseif m == t and rc[2] > 4 then
						d.vy = -sp
					elseif m == b and rc[4] < h - 4 then
						d.vy = sp
					else
						d.vx = (d.x < 0.5) and sp or -sp
						d.vy = (d.y < 0.5) and sp or -sp
					end

					d.hit = true
				end
			end

			if d.hit then
				d.jam += step

				if d.jam > 2.5 then
					d.jam = 0
					d.x, d.y = 0.2 + math.random() * 0.6, 0.2 + math.random() * 0.6
					d.vx = (math.random() - 0.5) * speed
					d.vy = (math.random() - 0.5) * speed
					d.px, d.py = d.x * w, d.y * h
					d.hit = false
				end
			else
				d.jam = 0
			end

			d.o.Position = UDim2.fromOffset(d.px, d.py)
			d.o.BackgroundTransparency = d.base + (1 - d.base) * api.veil
		end

		for i = 1, count do
			local a = dots[i]
			local row = link[i]

			for j = i + 1, count do
				local b = dots[j]

				put(row[j], a.px, a.py, b.px, b.py, span)
			end

			local best, bx, by = math.huge, 0, 0

			if not a.hit then
				for _, p in next, pts do
					local dx, dy = p[1] - a.px, p[2] - a.py
					local d2 = dx * dx + dy * dy

					if d2 < best then
						best, bx, by = d2, p[1], p[2]
					end
				end
			end

			if best < math.huge then
				put(hook[i], a.px, a.py, bx, by, span * 0.8)
			elseif hook[i].Visible then
				hook[i].Visible = false
			end
		end
	end)

	function api:mark(o)
		table.insert(api.marks, o)
	end

	return api
end

local function params(cfg, def)
	cfg = cfg or {}
	for k, v in next, def do
		if cfg[k] == nil then
			cfg[k] = v
		end
	end
	return cfg
end

visualsui.logo = ""

do
	local before = getgenv().visualsui

	if type(before) == "table" and before ~= visualsui and typeof(before.scr) == "Instance" and before.scr.Parent then
		pcall(before.unload, before)

		pcall(function()
			before.scr:Destroy()
		end)
	end
end

local scr = new("ScreenGui", {
	Name = rnd(),
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 1000,
})

pcall(prot, scr)

local attached = pcall(function() scr.Parent = hui end)

if not attached or not scr.Parent then
	pcall(function() scr.Parent = lp:WaitForChild("PlayerGui") end)
end

local function supports(class)
	local ok, object = pcall(Instance.new, class)
	if ok then object:Destroy() end
	return ok
end

local function pointer(input)
	-- InputObject.Position and AbsolutePosition already share GUI coordinates.
	-- GetMouseLocation is screen-relative and is the only path needing inset.
	if input and input.UserInputType == Enum.UserInputType.Touch then
		return Vector2.new(input.Position.X, input.Position.Y)
	end
	return uis:GetMouseLocation() - gus:GetGuiInset()
end

local function callback(fn, ...)
	if not visualsui.alive or type(fn) ~= "function" then return end
	if visualsui.configApplying then return fn(...) end
	local args, epoch = table.pack(...), visualsui.applyEpoch
	task.spawn(function()
		if visualsui.alive and epoch == visualsui.applyEpoch then
			local ok, err = pcall(fn, table.unpack(args, 1, args.n))
			if not ok then warn("[visuals] UI callback: " .. tostring(err)) end
		end
	end)
end

visualsui.scr = scr

-- One wheel handler for every list in the menu. Roblox's own wheel scrolling
-- jumps a fixed step and snaps, and nested lists fight over it; here each
-- list's native wheel is off, a notch moves a target and the list eases to
-- it. The notch goes to the innermost list under the cursor that scrolls at
-- all; one at its end keeps it rather than scrolling the page around it.
-- ScrollingEnabled keeps its meaning for the code that switches it off while
-- a slider or a colour is dragged: off means the wheel leaves that list alone.
-- Touch devices keep native scrolling.
do
	local lists = {}
	local moving = {}
	local STEP = 120

	visualsui.floating = visualsui.floating or setmetatable({}, { __mode = "k" })

	local function range(sf)
		return math.max(sf.AbsoluteCanvasSize.Y - sf.AbsoluteWindowSize.Y, 0)
	end

	local function inside(o, p)
		local a, z = o.AbsolutePosition, o.AbsoluteSize

		return p.X >= a.X and p.Y >= a.Y and p.X <= a.X + z.X and p.Y <= a.Y + z.Y
	end

	-- visible all the way up, and the cursor inside every clipping frame
	-- above the list as well as the list itself; returns the depth
	local function reach(sf, p)
		local o, depth, lift = sf, 0, 0

		while o and o ~= scr do
			-- a popup floats over the page but sits shallower in the tree, so
			-- by depth alone the page column under it took the wheel
			if visualsui.floating[o] then
				lift = 1000
			end

			if o:IsA("GuiObject") then
				if not o.Visible then
					return nil
				end

				if (o == sf or o.ClipsDescendants) and not inside(o, p) then
					return nil
				end
			end

			depth += 1
			o = o.Parent
		end

		return o == scr and depth + lift or nil
	end

	local function watch(sf)
		if lists[sf] or visualsui.mobile or not sf.Parent then
			return
		end

		local st = { y = sf.CanvasPosition.Y, goal = sf.CanvasPosition.Y, allowed = sf.ScrollingEnabled, own = 0 }

		lists[sf] = st

		-- Our own writes are counted, not flagged: in a game with deferred
		-- signals the handler runs after a flag would already be cleared, read
		-- the false we just wrote as "a slider locked this list", and the list
		-- ignored the wheel for good. Only a real change fires, so only those
		-- are counted.
		local function shut()
			if sf.ScrollingEnabled then
				st.own += 1
				sf.ScrollingEnabled = false
			end
		end

		shut()

		st.links = {
			sf:GetPropertyChangedSignal("ScrollingEnabled"):Connect(function()
				if st.own > 0 then
					st.own -= 1

					return
				end

				st.allowed = sf.ScrollingEnabled

				shut()
			end),
		}

		st.links[3] = sf.AncestryChanged:Connect(function()
			if not sf:IsDescendantOf(game) then
				for _, c in next, st.links do
					c:Disconnect()
				end

				lists[sf] = nil
				moving[sf] = nil
			end
		end)
	end

	visualsui.glide = watch

	conn(uis.InputChanged, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseWheel or not visualsui.shown then
			return
		end

		local p = pointer()
		local notch = -i.Position.Z
		local hits = {}

		for sf, st in next, lists do
			if st.allowed then
				local depth = reach(sf, p)

				if depth then
					hits[#hits + 1] = { sf = sf, depth = depth }
				end
			end
		end

		table.sort(hits, function(a, b)
			return a.depth > b.depth
		end)

		-- over an open popup the wheel stays in it: a short list, or one at its
		-- end, handed the notch to the page underneath and the tab scrolled
		local held = false

		for o in next, visualsui.floating do
			if o.Visible and o.Parent and inside(o, p) then
				held = true

				break
			end
		end

		-- The innermost list that scrolls at all owns the notch, even at its
		-- end. Handing it on to the list around it scrolled the whole tab
		-- whenever a preset list or a gallery ran out. A list too short to
		-- scroll is part of the page, so the page still scrolls over it.
		for _, hit in next, hits do
			if held and hit.depth < 1000 then
				return
			end

			local span = range(hit.sf)

			if span > 1 then
				local st = lists[hit.sf]

				if not st.moving then
					local now = hit.sf.CanvasPosition.Y
					st.y, st.goal = now, now
				end

				local goal = math.clamp(st.goal + notch * STEP, 0, span)

				if goal ~= st.goal then
					st.goal = goal
					st.moving = true
					moving[hit.sf] = st
				end

				return
			end
		end
	end)

	-- The list is driven from here, not from CanvasPosition changes: a drag,
	-- a jump from code or a canvas that grew is read back, and only a glide
	-- in flight writes. Watching the property instead cancelled the glide
	-- whenever the engine clamped a write or a virtualised list rebuilt.
	conn(rs.RenderStepped, function(dt)
		if not visualsui.shown then
			for sf, st in next, moving do
				st.moving = false
				moving[sf] = nil
			end

			return
		end

		if not next(moving) then return end

		local k = 1 - math.exp(-dt * 24)

		for sf, st in next, moving do
			local now = sf.CanvasPosition.Y

			-- something else moved it mid-glide: carry on from there
			if math.abs(now - st.y) > 1.5 then st.y = now end

			st.goal = math.clamp(st.goal, 0, range(sf))

			local y = st.y + (st.goal - st.y) * k

			if math.abs(st.goal - y) < 0.5 then
				y = st.goal
				st.moving = false
				moving[sf] = nil
			end

			st.y = y
			sf.CanvasPosition = Vector2.new(sf.CanvasPosition.X, y)
		end
	end)

	conn(scr.DescendantAdded, function(d)
		if d:IsA("ScrollingFrame") then
			task.defer(watch, d)
		end
	end)
end

local flock = {}
local flocked = 0
local inflock = setmetatable({}, { __mode = "k" })

conn(scr.DescendantAdded, function(o)
	if (o:IsA("GuiObject") or o:IsA("UIStroke") or o:IsA("UIShadow")) and not inflock[o] then
		inflock[o] = true
		table.insert(flock, o)
		flocked += 1

		-- dead entries used to go only on a recolour; lists that rebuild their
		-- rows (the chat, the galleries) piled them up for the whole session
		if flocked >= 4096 then
			flocked = 0

			local keep = 0

			for i = 1, #flock do
				local v = flock[i]

				if v.Parent then
					keep += 1
					flock[keep] = v
				else
					inflock[v] = nil
				end
			end

			for i = #flock, keep + 1, -1 do
				flock[i] = nil
			end
		end
	end
end)

-- Guis of the script's own that wear the theme outside this ScreenGui (the
-- music player and its lyrics): recoloured with everything else.
visualsui.themeroots = {}

-- The whole palette in one pass. Swapping one role at a time broke as soon
-- as a new colour of one role was the old colour of another: the second swap
-- took the first one's objects with it. Here every object is looked up once
-- against the old palette and gets its own role's new colour.
function visualsui:retheme(map)
	local swap, any = {}, false

	for key, c in next, map do
		local old = visualsui.theme[key]

		if typeof(c) == "Color3" and typeof(old) == "Color3" and c:ToHex() ~= old:ToHex() then
			swap[old:ToHex()] = c
			any = true
		end
	end

	for key, c in next, map do
		if typeof(c) == "Color3" and typeof(visualsui.theme[key]) == "Color3" then
			visualsui.theme[key] = c
		end
	end

	if not any then
		return
	end

	local function fix(o)
		if o:IsA("UIStroke") or o:IsA("UIShadow") then
			local n = swap[o.Color:ToHex()]

			if n then
				o.Color = n
			end
		elseif o:IsA("GuiObject") then
			local n = swap[o.BackgroundColor3:ToHex()]

			if n then
				o.BackgroundColor3 = n
			end

			if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
				n = swap[o.TextColor3:ToHex()]

				if n then
					o.TextColor3 = n
				end
			elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
				n = swap[o.ImageColor3:ToHex()]

				if n then
					o.ImageColor3 = n
				end
			end
		end
	end

	for i = #flock, 1, -1 do
		local o = flock[i]

		if not o.Parent then
			table.remove(flock, i)
			inflock[o] = nil
		else
			fix(o)
		end
	end

	for root in next, visualsui.themeroots do
		if root.Parent then
			for _, o in next, root:GetDescendants() do
				fix(o)
			end
		else
			visualsui.themeroots[root] = nil
		end
	end
end

function visualsui:recolor(key, c)
	visualsui:retheme({ [key] = c })
end

-- The menu's typeface. Every label keeps its own weight - a bold heading
-- stays bold in the new face - and only the menu's own faces are swapped:
-- anything drawn in another font on purpose (a code box, an emoji) is left be.
-- "Fortnite" is Oswald: Fortnite's own Burbank is not a Roblox font, and
-- Oswald is the nearest heavy condensed face there is.
local FONT_CHOICES = {
	{ "Default", nil },
	{ "Fortnite", "Oswald" },
	{ "Builder Sans", "BuilderSans" },
	{ "Montserrat", "Montserrat" },
	{ "Nunito", "Nunito" },
	{ "Fredoka", "FredokaOne" },
	{ "Luckiest Guy", "LuckiestGuy" },
	{ "Bangers", "Bangers" },
	{ "Titillium", "TitilliumWeb" },
	{ "Michroma", "Michroma" },
	{ "Ubuntu", "Ubuntu" },
	{ "Roboto", "Roboto" },
	{ "Jura", "Jura" },
}

local FACE_WEIGHT = {
	[Enum.Font.GothamBlack] = Enum.FontWeight.Heavy,
	[Enum.Font.GothamBold] = Enum.FontWeight.Bold,
	[Enum.Font.GothamSemibold] = Enum.FontWeight.SemiBold,
	[Enum.Font.GothamMedium] = Enum.FontWeight.Medium,
	[Enum.Font.Gotham] = Enum.FontWeight.Regular,
}

pcall(function()
	FACE_WEIGHT[Enum.Font.BuilderSansBold] = Enum.FontWeight.Bold
	FACE_WEIGHT[Enum.Font.BuilderSansMedium] = Enum.FontWeight.Medium
	FACE_WEIGHT[Enum.Font.BuilderSans] = Enum.FontWeight.Regular
end)

local fontFamily = nil
local fontBase = setmetatable({}, { __mode = "k" })

visualsui.font = "Default"

function visualsui:fontnames()
	local out = {}

	for _, choice in ipairs(FONT_CHOICES) do
		-- only faces this client actually has
		if not choice[2] or pcall(function() return Font.fromEnum(Enum.Font[choice[2]]) end) then
			out[#out + 1] = choice[1]
		end
	end

	return out
end

local function refont(o)
	if not (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then
		return
	end

	local base = fontBase[o]

	if base == nil then
		base = o.Font
		fontBase[o] = base
	end

	local weight = FACE_WEIGHT[base]

	if not weight then
		return
	end

	if fontFamily then
		o.FontFace = Font.new(fontFamily, weight)
	elseif o.Font ~= base then
		o.Font = base
	end
end

visualsui.refont = refont

function visualsui:setfont(name)
	local family = nil

	for _, choice in ipairs(FONT_CHOICES) do
		if choice[1] == name and choice[2] then
			local ok, face = pcall(function() return Font.fromEnum(Enum.Font[choice[2]]) end)

			family = ok and face.Family or nil
		end
	end

	if family == fontFamily then
		return
	end

	fontFamily = family
	visualsui.font = family and name or "Default"

	-- a few thousand labels: in slices, so the switch never stalls a frame
	task.spawn(function()
		local roots = { scr }

		for root in next, visualsui.themeroots do
			if root.Parent then roots[#roots + 1] = root end
		end

		local done = 0

		for _, root in ipairs(roots) do
			for _, o in next, root:GetDescendants() do
				pcall(refont, o)
				done += 1

				if done % 400 == 0 then
					task.wait()
				end
			end
		end
	end)
end

-- whatever is built later wears the chosen face too
conn(scr.DescendantAdded, function(o)
	if fontFamily and (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then
		task.defer(function()
			pcall(refont, o)
		end)
	end
end)

visualsui.dir = "visualscfgs"
visualsui.pool = {}
visualsui.order = {}
visualsui.alive = true

local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local rev = {}

for i = 1, 64 do
	rev[string.sub(abc, i, i)] = i - 1
end

local salt = "sh1t4r0::cfg::v1"

local function mask(raw)
	local out = table.create(#raw)

	for i = 1, #raw do
		local k = (string.byte(salt, (i - 1) % #salt + 1) + i * 31 + 91) % 256

		out[i] = string.char(bit32.bxor(string.byte(raw, i), k))
	end

	return table.concat(out)
end

local function pack(raw)
	local out = {}
	local i = 1

	while i <= #raw do
		local a = string.byte(raw, i)
		local b = string.byte(raw, i + 1)
		local c = string.byte(raw, i + 2)
		local v = a * 65536 + (b or 0) * 256 + (c or 0)
		local q = { math.floor(v / 262144) % 64, math.floor(v / 4096) % 64, math.floor(v / 64) % 64, v % 64 }

		out[#out + 1] = string.sub(abc, q[1] + 1, q[1] + 1)
		out[#out + 1] = string.sub(abc, q[2] + 1, q[2] + 1)
		out[#out + 1] = b and string.sub(abc, q[3] + 1, q[3] + 1) or "="
		out[#out + 1] = c and string.sub(abc, q[4] + 1, q[4] + 1) or "="

		i = i + 3
	end

	return table.concat(out)
end

local function peel(txt)
	txt = string.gsub(txt, "[^%w%+/=]", "")

	local out = {}
	local i = 1

	while i < #txt do
		local v, gap = 0, 0

		for j = 0, 3 do
			local ch = string.sub(txt, i + j, i + j)

			if ch == "=" or ch == "" then
				v = v * 64
				gap = gap + 1
			else
				v = v * 64 + (rev[ch] or 0)
			end
		end

		out[#out + 1] = string.char(math.floor(v / 65536) % 256)

		if gap < 2 then
			out[#out + 1] = string.char(math.floor(v / 256) % 256)
		end

		if gap < 1 then
			out[#out + 1] = string.char(v % 256)
		end

		i = i + 4
	end

	return table.concat(out)
end

local function esc(s)
	return (string.gsub(tostring(s), "[%%\1\2\r\n]", function(ch)
		return string.format("%%%02X", string.byte(ch))
	end))
end

local function unesc(s)
	return (string.gsub(s, "%%(%x%x)", function(h)
		return string.char(tonumber(h, 16))
	end))
end

local function slap(fn, ...)
	if type(fn) ~= "function" then
		return nil
	end

	local ok, res = pcall(fn, ...)

	if ok then
		return res
	end
	if visualsui.configApplying then error(res, 0) end
	warn("[visuals] UI: " .. tostring(res))
end

local function vault()
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return false
	end

	local path = ""
	for piece in string.gmatch(string.gsub(visualsui.dir, "\\", "/"), "[^/]+") do
		path = path == "" and piece or (path .. "/" .. piece)
		if not slap(isfolder, path) then slap(makefolder, path) end
		if not slap(isfolder, path) then return false end
	end
	return path ~= ""
end

local function tidy(name)
	if type(name) ~= "string" then
		return nil
	end

	name = string.match(name, "^%s*(.-)%s*$") or ""
	name = string.gsub(name, "%.[yY][aA][nN]$", "")

	if #name == 0 or #name > 128 or name == "." or name == ".." or name:find('[%c<>:"/\\|?*]')
		or name:match("[%.%s]$") then
		return nil
	end

	return name
end

local function slot(name)
	return visualsui.dir .. "/" .. name .. ".yan"
end

function visualsui:hook(id, kind, get, set, schema)
	if type(id) ~= "string" or id == "" then
		return
	end

	if not visualsui.pool[id] then
		table.insert(visualsui.order, id)
	end

	visualsui.pool[id] = { kind = kind, get = get, set = set, schema = schema }
end

function visualsui:unhook(id)
	if type(id) ~= "string" or not visualsui.pool[id] then
		return
	end

	visualsui.pool[id] = nil

	local at = table.find(visualsui.order, id)

	if at then
		table.remove(visualsui.order, at)
	end
end

function visualsui:freeze()
	local rows = {}

	for _, id in next, visualsui.order do
		local e = visualsui.pool[id]

		if e and not (self.secrets and self.secrets[id]) then
			local v = slap(e.get)
			local t = nil

			if typeof(v) == "Color3" then
				t, v = "c", hexof(v)
			elseif type(v) == "boolean" then
				t, v = "b", v and "1" or "0"
			elseif type(v) == "number" and v == v and math.abs(v) < math.huge then
				t, v = "n", tostring(v)
			elseif type(v) == "string" then
				t = "s"
			elseif v == nil and e.kind == "key" then
				t, v = "s", "Unknown"
			end

			if t then
				rows[#rows + 1] = "f\1" .. esc(id) .. "\1" .. t .. "\1" .. esc(v)
			end
		end
	end

	for k, v in next, visualsui.theme do
		if typeof(v) == "Color3" then
			rows[#rows + 1] = "t\1" .. esc(k) .. "\1c\1" .. hexof(v)
		end
	end

	return "SHC1" .. pack(mask(table.concat(rows, "\2")))
end

function visualsui:thaw(blob)
	if type(blob) ~= "string" or #blob > 4 * 1024 * 1024 then return nil end
	blob = string.gsub(blob, "^\239\187\191", "")
	blob = string.match(blob, "^%s*(.-)%s*$") or ""
	if string.sub(blob, 1, 4) ~= "SHC1" then
		return nil
	end

	local encoded = string.gsub(string.sub(blob, 5), "%s", "")
	if encoded:find("[^%w+/=]") or #encoded % 4 ~= 0 or not encoded:match("^[%w+/]*=?=?$") then return nil end
	local raw = mask(peel(encoded))
	local flags, tint = {}, {}

	for chunk in string.gmatch(raw, "[^\2]+") do
		local kind, id, t, v = string.match(chunk, "^(%a)\1([^\1]*)\1(%a)\1(.*)$")

		if (kind == "f" or kind == "t") and (t == "b" or t == "n" or t == "s" or t == "c") then
			id = unesc(id)
			v = unesc(v)

			if t == "b" then
				if v ~= "1" and v ~= "0" then return nil end
				v = v == "1"
			elseif t == "n" then
				v = tonumber(v)
				if not v or v ~= v or math.abs(v) == math.huge then return nil end
			elseif t == "c" and not fromhex(v) then
				return nil
			end

			if v ~= nil then
				if kind == "f" then
					flags[id] = v
				elseif kind == "t" then
					tint[id] = v
				end
			end
		else return nil end
	end

	return { flags = flags, theme = tint }
end

-- Clipboard configs never touch the profile folder. Import only validates and
-- stages the decoded snapshot; Load applies that staged snapshot, or reads the
-- clipboard directly when the user skips Import.
function visualsui:clipboardExport()
	if type(clipput) ~= "function" then
		return false, "Clipboard write is unavailable"
	end

	local ok, blob = pcall(self.freeze, self)
	if not ok or type(blob) ~= "string" or blob == "" then
		return false, "Could not serialize current settings"
	end

	local copied, reason = pcall(clipput, blob)
	if not copied then
		return false, tostring(reason)
	end

	return true, #blob
end

function visualsui:clipboardImport()
	if type(clipget) ~= "function" then
		return false, "Clipboard read is unavailable"
	end

	local ok, blob = pcall(clipget)
	if not ok or type(blob) ~= "string" or blob == "" then
		return false, "Clipboard is empty or unavailable"
	end

	local fine, data = pcall(self.thaw, self, blob)
	if not fine or type(data) ~= "table" then
		return false, "Clipboard does not contain a valid config"
	end

	self.clipboardBlob = blob
	self.clipboardData = data
	return true
end

function visualsui:clipboardLoad()
	local data = self.clipboardData
	if type(data) ~= "table" then
		local imported, reason = self:clipboardImport()
		if not imported then return false, reason end
		data = self.clipboardData
	end

	local ok, result = pcall(self.apply, self, data)
	self.clipboardBlob, self.clipboardData = nil, nil
	if not ok then
		self.configResult = { ok = false, errors = { tostring(result) } }
		return false, tostring(result)
	end

	if result ~= true then
		local errors = self.configResult and self.configResult.errors
		return false, errors and errors[1] or "Could not apply clipboard config"
	end

	return true
end

function visualsui:apply(data)
	if type(data) ~= "table" or not self.alive then
		return false
	end
	local errors, warnings, prepared = {}, {}, {}
	local flags = data.flags or {}
	if type(flags) ~= "table" or (data.theme ~= nil and type(data.theme) ~= "table") then return false end
	for id, v in pairs(flags) do
		local e = self.pool[id]
		if e and not (self.secrets and self.secrets[id]) then
			local valid = true
			if e.kind == "number" then
				local n = tonumber(v)
				valid = n ~= nil and n == n and math.abs(n) < math.huge
				if valid then
					if e.schema and e.schema.min ~= nil then n = math.max(n, e.schema.min) end
					if e.schema and e.schema.max ~= nil then n = math.min(n, e.schema.max) end
					v = n
				end
			elseif e.kind == "toggle" then valid = type(v) == "boolean"
			elseif e.kind == "color" then valid = typeof(v) == "Color3" or (type(v) == "string" and fromhex(v) ~= nil)
			elseif e.kind == "key" then
				valid = type(v) == "string" and pcall(function() assert(Enum.KeyCode[v]) end)
			else valid = type(v) == "string" and #v <= 65536 end
			if not valid then errors[#errors + 1] = id .. ": invalid value" end
			if valid then prepared[id] = v end
		end
	end
	for key, value in pairs(data.theme or {}) do
		if type(key) ~= "string" or type(value) ~= "string" or not fromhex(value) then errors[#errors + 1] = "theme: invalid color" end
	end
	if #errors > 0 then self.configResult = { ok = false, errors = errors }; warn("[visuals] config: " .. table.concat(errors, "; ")); return false end
	-- Structural validation precedes catalogue imports, which may add valid
	-- accessory choices. A damaged profile must not mutate the local catalogue.
	if type(self.beforeConfigApply) == "function" then
		-- Pass the prepared values so migrations can safely rewrite a legacy
		-- selection before membership validation and application.
		local ok, reason = pcall(self.beforeConfigApply, { flags = prepared, theme = data.theme })
		if not ok then self.configResult = { ok = false, errors = { tostring(reason) } }; return false end
	end
	if not self.alive then return false end
	for id, v in pairs(prepared) do
		local e = self.pool[id]
		if e.schema and e.schema.validate then
			local ok, accepted = pcall(e.schema.validate, v)
			if ok and accepted ~= true and (e.kind == "list" or e.kind == "string") then
				warnings[#warnings + 1] = id .. ": selection unavailable on this device"
				prepared[id] = nil
			elseif not ok or accepted ~= true then errors[#errors + 1] = id .. ": invalid value" end
		end
	end
	if #errors > 0 then self.configResult = { ok = false, errors = errors }; return false end
	self.applyEpoch = (self.applyEpoch or 0) + 1
	local epoch = self.applyEpoch
	self.configApplying = true
	self.quiet = true
	self.configResult = { ok = false, pending = true, errors = errors, warnings = warnings }
	local function active() return self.alive and self.applyEpoch == epoch end
		local ok, err = pcall(function()
			local work = 0

			if type(data.theme) == "table" then
				-- the whole saved palette in one pass, like a preset
				local map = {}

				for k, v in next, data.theme do
					local c = fromhex(v)

					-- cards included: their own callbacks, a moment later, then
					-- find the colour already in place
					if c then
						map[k] = c
					end
				end

				if not active() then return end
				self:retheme(map)
				task.wait()
			end

			if type(data.flags) == "table" then
				for _, id in next, self.order do
					if not active() then return end
					local e = self.pool[id]
					local v = prepared[id]

					if e and v ~= nil then
						if not (self.secrets and self.secrets[id]) then
							local fine, reason = pcall(e.set, v)
							if not fine then errors[#errors + 1] = id .. ": " .. tostring(reason) end
						end
					end

					work += 1

					-- Keep the render/input thread responsive while a large profile
					-- restores dozens of controls and feature callbacks.
					if work % 6 == 0 then task.wait() end
				end
			end
		end)

		if self.applyEpoch == epoch then
			self.quiet = false
			self.configApplying = false
			self.appliedAt = os.clock()
			if not ok then errors[#errors + 1] = tostring(err) end
			self.configResult = { ok = ok and self.alive and #errors == 0, errors = errors, warnings = warnings }
		end

		if not ok then
			warn("[visuals] config apply: " .. tostring(err))
		end
	if #errors > 0 then warn("[visuals] config setters: " .. table.concat(errors, "; ")) end
	return ok and active() and #errors == 0
end

function visualsui:roster()
	local out = {}

	if type(listfiles) ~= "function" or not vault() then
		return out
	end

	for _, f in next, slap(listfiles, visualsui.dir) or {} do
		local nm = string.match(string.gsub(tostring(f), "\\", "/"), "([^/]+)%.yan$")

		if nm then
			table.insert(out, nm)
		end
	end

	table.sort(out, function(a, b)
		return string.lower(a) < string.lower(b)
	end)

	return out
end

-- The config loaded by itself after every inject. Only its name is kept, in
-- a file the host points autoloadfile at (outside the config folder, so that
-- folder holds nothing but configs).
visualsui.autoloadfile = nil

function visualsui:autoload()
	local path = visualsui.autoloadfile

	if not (path and type(isfile) == "function" and type(readfile) == "function") then
		return nil
	end

	local ok, has = pcall(isfile, path)

	if not (ok and has) then
		return nil
	end

	local read, name = pcall(readfile, path)
	name = read and tidy(tostring(name)) or nil

	return name
end

function visualsui:setautoload(name)
	local path = visualsui.autoloadfile

	if not path then
		return false
	end

	if not name then
		if type(isfile) == "function" and type(delfile) == "function" and select(2, pcall(isfile, path)) == true then
			pcall(delfile, path)
		end

		return true
	end

	local folder = string.match(path, "^(.*)/[^/]+$")

	if folder and type(isfolder) == "function" and type(makefolder) == "function" and not select(2, pcall(isfolder, folder)) then
		pcall(makefolder, folder)
	end

	return type(writefile) == "function" and pcall(writefile, path, name) or false
end

function visualsui:store(name)
	name = tidy(name)

	if not name or type(writefile) ~= "function" or not vault() then
		return nil
	end

	local ok, blob = pcall(visualsui.freeze, visualsui)

	if not ok or type(blob) ~= "string" then
		return nil
	end

	if not pcall(writefile, slot(name), blob) then
		return nil
	end
	if type(readfile) == "function" then
		local verified, saved = pcall(readfile, slot(name))
		if not verified or saved ~= blob then return nil end
	end

	return name
end

function visualsui:fetch(name)
	name = tidy(name)
	self.configResult = nil

	if not name or type(readfile) ~= "function" then
		self.configResult = { ok = false, errors = { "Config name or file API unavailable" } }
		return nil
	end

	local ok, blob = pcall(readfile, slot(name))

	if not ok or type(blob) ~= "string" then
		self.configResult = { ok = false, errors = { "Config file not found" } }
		return nil
	end

	local fine, data = pcall(visualsui.thaw, visualsui, blob)

	if not fine or not data then
		self.configResult = { ok = false, errors = { "Invalid or damaged config" } }
		return nil
	end

	local applied, result = pcall(self.apply, self, data)
	if not applied then
		self.quiet, self.configApplying = false, false
		self.configResult = { ok = false, errors = { tostring(result) } }
	end
	return applied and result and name or nil
end

function visualsui:erase(name)
	name = tidy(name)

	local kill = delfile or delete_file

	if not name or type(kill) ~= "function" then
		return nil
	end

	if not pcall(kill, slot(name)) then
		return nil
	end

	return name
end

function visualsui:retitle(from, to)
	from, to = tidy(from), tidy(to)

	if not from or not to or type(readfile) ~= "function" or type(writefile) ~= "function" then
		return nil
	end

	if from == to then
		return to
	end
	if type(isfile) ~= "function" or isfile(slot(to)) then return nil end

	local ok, blob = pcall(readfile, slot(from))

	if not ok or type(blob) ~= "string" then
		return nil
	end

	if not pcall(writefile, slot(to), blob) then
		return nil
	end

	local verified, saved = pcall(readfile, slot(to))
	if not verified or saved ~= blob or not visualsui:erase(from) then return nil end

	return to
end

local eyes = {}
local stamp = nil

local function sweep()
	local ls = visualsui:roster()
	local sig = table.concat(ls, "\1")

	if sig == stamp then
		return
	end

	stamp = sig

	for _, fn in next, eyes do
		task.spawn(fn, ls)
	end
end

function visualsui:watch(fn)
	local ls = visualsui:roster()

	stamp = table.concat(ls, "\1")

	table.insert(eyes, fn)

	task.spawn(fn, ls)
end

task.spawn(function()
	while visualsui.alive do
		task.wait(1.25)

		if #eyes > 0 then
			sweep()
		end
	end
end)

visualsui.shown = false

local reel = {
	Click = "click",
	Bubble = "bubble",
	Hentai = "hentai1",
}

visualsui.tonelist = { "Click", "Bubble", "Hentai" }
visualsui.tones = {}
visualsui.tone = "Click"
visualsui.sound = false

local spare = "rbxasset://sounds/electronicpingshort.wav"
local barns = { "visualsui/", "visualssnd/", "assets/", "" }
local looked = {}

local function lift(file)
	if type(isfile) == "function" and type(getcustomasset) == "function" then
		for _, dir in next, barns do
			for _, ext in next, { ".mp3", ".wav", ".ogg" } do
				local p = dir .. file .. ext

				if slap(isfile, p) then
					local asset = slap(getcustomasset, p)

					if type(asset) == "string" and asset ~= "" then
						return asset
					end
				end
			end
		end
	end

	for _, entry in next, pulllist("") do
		local stem, ext = string.match(entry, "^([^/]+)(%.[^%.]+)$")

		if stem == file and (ext == ".mp3" or ext == ".wav" or ext == ".ogg") then
			local got = pullasset(entry)

			if got then
				return got
			end
		end
	end
end

local function seek(name)
	if looked[name] ~= nil then
		return looked[name] or nil
	end

	local file = reel[name]
	local got = file and lift(file) or nil

	looked[name] = got or false

	return got
end

local bells = {}
local turnbell = 0

for i = 1, 4 do
	bells[i] = new("Sound", {
		Name = rnd(),
		SoundId = spare,
		Volume = 0.34,
	}, scr)
end

local grades = {
	on = { 1.08, 0.4 },
	off = { 0.86, 0.34 },
	tab = { 1, 0.32 },
	flip = { 1.18, 0.22 },
	open = { 0.8, 0.42 },
	close = { 1.32, 0.3 },
	tap = { 1.22, 0.26 },
}

function visualsui:chime(kind)
	if not visualsui.sound or visualsui.quiet then
		return
	end

	local g = grades[kind] or grades.tap

	turnbell = turnbell % #bells + 1

	local s = bells[turnbell]

	s.PlaybackSpeed = g[1]
	s.Volume = g[2]
	s.TimePosition = 0

	pcall(s.Play, s)
end

local function stock(id)
	for _, s in next, bells do
		if s.SoundId ~= id then
			s.SoundId = id
		end
	end
end

function visualsui:settone(name)
	if not reel[name] then
		return
	end

	visualsui.tone = name

	local set = visualsui.tones[name]

	if set then
		stock(set)

		return
	end

	task.spawn(function()
		local got = seek(name)

		if visualsui.tone ~= name then
			return
		end

		visualsui.tones[name] = got or spare

		stock(visualsui.tones[name])
	end)
end

function visualsui:setsound(v)
	visualsui.sound = v and true or false
end

visualsui.cursors = {}
visualsui.cursorlist = {}
visualsui.style = nil
visualsui.cursor = false
-- also over the game with the menu closed, not only over the menu
visualsui.cursorgame = false

for _, entry in next, type(ASSETS) == "table" and {} or pulllist("cursors/") do
	local nm = string.match(entry, "([^/]+)%.png$")

	if nm and not visualsui.cursors[nm] then
		local got = pullasset(entry)

		if got then
			visualsui.cursors[nm] = got

			table.insert(visualsui.cursorlist, nm)
		end
	end
end

for _, dir in next, { "visualsui/cursors", "cursors" } do
	if slap(isfolder, dir) and type(listfiles) == "function" and type(getcustomasset) == "function" then
		for _, f in next, slap(listfiles, dir) or {} do
			local nm = string.match(string.gsub(tostring(f), "\\", "/"), "([^/]+)%.png$")

			if nm and not visualsui.cursors[nm] then
				local asset = slap(getcustomasset, dir .. "/" .. nm .. ".png")

				if type(asset) == "string" and asset ~= "" then
					visualsui.cursors[nm] = asset

					table.insert(visualsui.cursorlist, nm)
				end
			end
		end
	end
end

table.sort(visualsui.cursorlist, function(a, b)
	return string.lower(a) < string.lower(b)
end)

visualsui.style = visualsui.cursorlist[1]

local claw = new("ImageLabel", {
	Name = rnd(),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(64, 64),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = "",
	ScaleType = Enum.ScaleType.Stretch,
	Visible = false,
	ZIndex = 2147483647,
}, scr)

pcall(function()
	claw.ResampleMode = Enum.ResamplerMode.Pixelated
end)

-- The pixel of a 64x64 cursor that clicks. Arrows are drawn with their tip
-- on the centre; the rest click with their top-left edge or their crossing,
-- so the picture never sits over what you point at.
local HOTSPOT = {
	ChromeHearts = { 33, 40 },
	CodeGeass = { 1, 5 },
	FlowerBear = { 11, 22 },
	FlowerBearSmall = { 15, 24 },
	HelloKitty = { 15, 17 },
	SakuraFawn = { 6, 11 },
	SakuraFawnSmall = { 14, 19 },
	UnicornPusheen = { 13, 18 },
	UnicornPusheenSmall = { 18, 19 },
	WhiteAlicornPusheen = { 15, 20 },
}

local function dress(art)
	local spot = HOTSPOT[visualsui.style]

	claw.Image = art
	claw.AnchorPoint = spot and Vector2.new(spot[1] / 64, spot[2] / 64) or Vector2.new(0.5, 0.5)
end

local leash = nil
local kept = nil

local function trace()
	local p = uis:GetMouseLocation()

	claw.Position = UDim2.fromOffset(p.X, p.Y)

	-- in game, a mouse the game has locked to the centre (first person,
	-- shift lock) keeps the game's own crosshair: aiming stays as it was
	local locked = not visualsui.shown and uis.MouseBehavior == Enum.MouseBehavior.LockCenter

	if claw.Visible == locked then
		claw.Visible = not locked
	end

	-- the system arrow only where ours steps aside
	if uis.MouseIconEnabled ~= locked then
		uis.MouseIconEnabled = locked
	end
end

local function rouse()
	local art = visualsui.cursors[visualsui.style]
	local go = visualsui.cursor and (visualsui.shown or visualsui.cursorgame) and not visualsui.mobile and art ~= nil

	if go == (leash ~= nil) then
		if go then
			dress(art)
		end

		return
	end

	if go then
		kept = uis.MouseIconEnabled
		dress(art)

		trace()

		claw.Visible = true
		leash = rs.RenderStepped:Connect(trace)

		return
	end

	leash:Disconnect()
	leash = nil

	claw.Visible = false

	if kept ~= nil then
		uis.MouseIconEnabled = kept
		kept = nil
	end
end

function visualsui:setstyle(name)
	if not visualsui.cursors[name] then
		return
	end

	visualsui.style = name

	rouse()
end

function visualsui:setcursor(v)
	visualsui.cursor = v and true or false

	rouse()
end

function visualsui:setcursorgame(v)
	visualsui.cursorgame = v and true or false

	rouse()
end

function visualsui:wake()
	rouse()
end

local th = visualsui.theme

local ear, quit = nil, nil

local function capture(fn, off)
	if quit then
		local prev = quit

		quit = nil

		prev()
	end

	if ear then
		ear:Disconnect()
		ear = nil
	end

	if not fn then
		visualsui.capturing = false

		return
	end

	quit = off
	visualsui.capturing = true

	ear = uis.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Keyboard or i.KeyCode == Enum.KeyCode.Unknown then
			return
		end

		local k = i.KeyCode

		quit = nil

		capture(nil)

		fn(k ~= Enum.KeyCode.Escape and k or nil)
	end)
end

visualsui.hotkeys = true

local hive = {}

local function hush(skip)
	for i = #hive, 1, -1 do
		local bd = hive[i]

		if bd ~= skip then
			bd:setopen(false)
		end
	end
end

local function gauge(txt, size)
	local ok, sz = pcall(function()
		return txs:GetTextSize(txt, size, Enum.Font.GothamBold, Vector2.new(9e9, 9e9))
	end)

	if ok and sz then
		return math.ceil(sz.X)
	end

	return math.ceil(#tostring(txt) * size * 0.6)
end

local deep = supports("UIShadow")

local hutch = new("CanvasGroup", {
	Name = rnd(),
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 8, 0.5, 0),
	Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 900,
}, scr)

new("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 3),
}, hutch)

new("UIPadding", {
	PaddingTop = UDim.new(0, 10),
	PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
}, hutch)

hutch.Visible = false
hutch.GroupTransparency = 1

shrink(hutch)

local function plate(parent, order, pad, gap, lift)
	local card = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = th.panel,
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = order,
		ZIndex = 2,
	}, parent)

	round(card, 8)

	local edge = new("UIStroke", {
		Color = th.line,
		Thickness = 1,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, card)

	if lift and deep then
		new("UIShadow", {
			Color = th.bg,
			BlurRadius = UDim.new(0, lift),
			Offset = UDim2.fromOffset(0, 2),
			Spread = UDim2.fromOffset(-2, -2),
			Transparency = 0.6,
			ZIndex = -1,
		}, card)
	end

	local skin = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = th.glow,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, card)

	round(skin, 8)

	fade(skin, 90, {
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.6, 0.82),
		NumberSequenceKeypoint.new(1, 0.9),
	})

	local gloss = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(1, -14, 0, 1),
		BackgroundColor3 = th.glow,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)

	fade(gloss, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})

	local hold = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)

	if pad then
		new("UIPadding", {
			PaddingLeft = UDim.new(0, pad),
			PaddingRight = UDim.new(0, pad),
		}, hold)
	end

	if gap then
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, gap),
		}, hold)
	end

	return card, edge, skin, hold
end

local crown, crownedge, crownskin, crownhold = plate(hutch, 0, 14, 8, 10)

crown.Active = true

local crownart = new("ImageLabel", {
	Name = rnd(),
	Size = UDim2.fromOffset(17, 17),
	BackgroundTransparency = 1,
	Image = icon("keyboard"),
	ImageColor3 = th.dim,
	ImageTransparency = 0,
	LayoutOrder = 1,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 4,
}, crownhold)

local crowntag = new("TextLabel", {
	Name = rnd(),
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 20),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	Text = "hotkeys",
	TextColor3 = th.text,
	TextSize = 14,
	LayoutOrder = 2,
	ZIndex = 4,
}, crownhold)

local brief = 53 + gauge("hotkeys", 14)

drag(crown, hutch, 0.12)

local roost, ranks = {}, {}
local aired, span = false, nil

local function crest()
	local wide = brief

	for i = 1, #ranks do
		local p = roost[ranks[i]]

		if p and p.span and p.span > wide then
			wide = p.span
		end
	end

	if wide == span then
		return
	end

	if span == nil then
		span = wide
		crown.Size = UDim2.fromOffset(wide, 36)

		return
	end

	span = wide

	anim(crown, soft, { Size = UDim2.fromOffset(wide, 36) })
end

local function sort()
	table.sort(ranks, function(a, b)
		local pa, pb = roost[a], roost[b]

		if not pa or not pb then
			return false
		end

		if pa.tw ~= pb.tw then
			return pa.tw < pb.tw
		end

		return pa.name < pb.name
	end)

	for i = 1, #ranks do
		local p = roost[ranks[i]]

		if p then
			p.row.LayoutOrder = i
		end
	end
end

local function air()
	local want = visualsui.hotkeys and #ranks > 0

	if want == aired then
		return
	end

	aired = want

	crest()

	if want then
		hutch.Visible = true
	end

	local from = hutch.GroupTransparency
	local to = want and 0 or 1

	flow(hutch, want and 0.3 or 0.22, want and outq or inq, function(k)
		hutch.GroupTransparency = from + (to - from) * k

		if k >= 1 and not aired then
			hutch.Visible = false
		end
	end)
end

local function knob(p, on)
	on = on and true or false

	if not p.rail or p.on == on then
		return
	end

	p.on = on

	anim(p.rail, soft, { BackgroundColor3 = on and th.accent or th.bg })
	anim(p.bead, soft, {
		Position = UDim2.new(on and 0.68 or 0.32, 0, 0.5, 0),
		BackgroundColor3 = on and th.bg or Color3.new(1, 1, 1),
		BackgroundTransparency = on and 0 or 0.45,
	})
end

local function tally(p)
	local wide = 28 + p.tw

	if p.worth then
		wide = wide + p.vw + 10
	end

	local slim = math.max(24 + p.kw, 32)

	if wide == p.iw and slim == p.kwide then
		return
	end

	p.iw = wide
	p.kwide = slim
	p.span = wide + 5 + slim + (p.tumb and 37 or 0) + 4

	if p.born then
		anim(p.info, soft, { Size = UDim2.fromOffset(wide, 32) })
		anim(p.cue, soft, { Size = UDim2.fromOffset(slim, 32) })
		anim(p.row, soft, { Size = UDim2.fromOffset(p.span, 36) })
	else
		p.info.Size = UDim2.fromOffset(wide, 32)
		p.cue.Size = UDim2.fromOffset(slim, 32)
		p.row.Size = UDim2.fromOffset(p.span, 36)
	end
end

local function dawn(p)
	if p.gone or p.open then
		return
	end

	p.open = true

	p.row.Visible = true

	local from = p.row.GroupTransparency

	flow(p.row, 0.28, outq, function(k)
		p.row.GroupTransparency = from * (1 - k)
	end)
end

local function dusk(p, kill)
	if p.gone or (not p.open and not kill) then
		return
	end

	p.gone = kill and true or false
	p.open = false

	local from = p.row.GroupTransparency

	flow(p.row, 0.22, inq, function(k)
		p.row.GroupTransparency = from + (1 - from) * k

		if k < 1 then
			return
		end

		if p.gone then
			if p.row and p.row.Parent then
				p.row:Destroy()
			end

			return
		end

		p.row.Visible = false
	end)
end

local function perch(id, spec)
	local p = roost[id]

	if p then
		p.name = spec.name
		p.tw = gauge(spec.name, 14)
		p.kw = gauge(spec.key, 14)

		p.tag.Text = spec.name
		p.keyl.Text = spec.key

		if p.worth then
			p.worth.Text = spec.worth or ""
			p.vw = gauge(p.worth.Text, 14)
		end

		tally(p)
		knob(p, spec.lit)
		sort()
		crest()
		dawn(p)

		return
	end

	p = { name = spec.name, tw = gauge(spec.name, 14), kw = gauge(spec.key, 14), vw = 0 }

	p.row = new("CanvasGroup", {
		Name = rnd(),
		Size = UDim2.fromOffset(0, 36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 2,
	}, hutch)

	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
	}, p.row)

	new("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 2),
	}, p.row)

	if spec.art then
		p.tumb, p.tumbedge, p.tumbskin = plate(p.row, 1)

		p.tumb.Size = UDim2.fromOffset(32, 32)

		p.rail = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 13),
			BackgroundColor3 = th.bg,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, p.tumb)

		new("UICorner", { CornerRadius = UDim.new(1, 0) }, p.rail)

		p.bead = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.3, 0, 0.5, 0),
			Size = UDim2.fromOffset(9, 9),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, p.rail)

		new("UICorner", { CornerRadius = UDim.new(1, 0) }, p.bead)

		if spec.press then
			p.hit = new("ImageButton", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				ZIndex = 6,
			}, p.tumb)

			conn(p.hit.MouseButton1Click, function()
				spec.press()
			end)
		end
	end

	local hold

	p.info, p.infoedge, p.infoskin, hold = plate(p.row, 2, 14, 10)

	p.tag = new("TextLabel", {
		Name = rnd(),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = spec.name,
		TextColor3 = th.text,
		TextSize = 14,
		TextTransparency = 0.05,
		LayoutOrder = 1,
		ZIndex = 4,
	}, hold)

	if spec.worth then
		p.worth = new("TextLabel", {
			Name = rnd(),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = spec.worth,
			TextColor3 = th.dim,
			TextSize = 14,
			TextTransparency = 0.25,
			LayoutOrder = 2,
			ZIndex = 4,
		}, hold)

		p.vw = gauge(spec.worth, 14)
	end

	local perchhold

	p.cue, p.cueedge, p.cueskin, perchhold = plate(p.row, 3, 12, 0)

	p.keyl = new("TextLabel", {
		Name = rnd(),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = spec.key,
		TextColor3 = th.accent,
		TextSize = 14,
		TextTransparency = 0.1,
		LayoutOrder = 1,
		ZIndex = 4,
	}, perchhold)

	roost[id] = p

	table.insert(ranks, id)

	tally(p)
	knob(p, spec.lit)
	sort()
	air()
	crest()

	p.born = true

	task.spawn(function()
		rs.Heartbeat:Wait()

		if p.row.Parent then
			dawn(p)
		end
	end)
end

local function unperch(id)
	local p = roost[id]

	if not p then
		return
	end

	roost[id] = nil

	local at = table.find(ranks, id)

	if at then
		table.remove(ranks, at)
	end

	sort()
	air()
	crest()
	dusk(p, true)
end

local function relight(id, lit)
	local p = roost[id]

	if p then
		knob(p, lit)
	end
end

function overkeys()
	return inside(hutch, 6)
end

function visualsui:sethotkeys(v)
	visualsui.hotkeys = v and true or false

	air()
end

function visualsui:hotkeyspot(v)
	if typeof(v) == "UDim2" then
		hutch.Position = v
	end
end

crest()

visualsui.watermark = true

local function spotof(v)
	return string.format(
		"%.4f,%d,%.4f,%d",
		v.X.Scale,
		math.floor(v.X.Offset + 0.5),
		v.Y.Scale,
		math.floor(v.Y.Offset + 0.5)
	)
end

local function readspot(v)
	if type(v) ~= "string" then
		return nil
	end

	local xs, xo, ys, yo = string.match(v, "^(-?[%d%.]+),(-?%d+),(-?[%d%.]+),(-?%d+)$")

	if not xs then
		return nil
	end

	return UDim2.new(tonumber(xs), tonumber(xo), tonumber(ys), tonumber(yo))
end

local nest = new("CanvasGroup", {
	Name = rnd(),
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 8),
	Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 900,
}, scr)

new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
}, nest)

new("UIPadding", {
	PaddingTop = UDim.new(0, 10),
	PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
}, nest)

nest.Visible = false
nest.GroupTransparency = 1

shrink(nest)

local function pod(order, pad, gap)
	local card = new("Frame", {
		Name = rnd(),
		Active = true,
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = th.panel,
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 2,
	}, nest)

	round(card, 8)

	new("UIStroke", {
		Color = th.line,
		Thickness = 1,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, card)

	if deep then
		new("UIShadow", {
			Color = th.bg,
			BlurRadius = UDim.new(0, 10),
			Offset = UDim2.fromOffset(0, 2),
			Spread = UDim2.fromOffset(-2, -2),
			Transparency = 0.6,
			ZIndex = -1,
		}, card)
	end

	local skin = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = th.glow,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, card)

	round(skin, 8)

	fade(skin, 90, {
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.6, 0.82),
		NumberSequenceKeypoint.new(1, 0.9),
	})

	local gloss = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(1, -14, 0, 1),
		BackgroundColor3 = th.glow,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)

	fade(gloss, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})

	local hold = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)

	new("UIPadding", {
		PaddingLeft = UDim.new(0, pad),
		PaddingRight = UDim.new(0, pad),
	}, hold)

	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
	}, hold)

	drag(card, nest, 0.12)

	return card, hold
end

local badge, badgehold = pod(1, 13, 8)

new("ImageLabel", {
	Name = rnd(),
	Size = UDim2.fromOffset(16, 16),
	BackgroundTransparency = 1,
	Image = icon("code"),
	ImageColor3 = th.dim,
	ImageTransparency = 0,
	LayoutOrder = 1,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 4,
}, badgehold)

new("TextLabel", {
	Name = rnd(),
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 20),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	Text = "inertiahub.xyz",
	TextColor3 = th.text,
	TextSize = 14,
	TextTransparency = 0.05,
	LayoutOrder = 2,
	ZIndex = 4,
}, badgehold)

local stat, stathold = pod(2, 13, 8)

local face = new("ImageLabel", {
	Name = rnd(),
	Size = UDim2.fromOffset(22, 22),
	BackgroundColor3 = th.bg,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Image = visualsui.logo ~= "" and visualsui.logo
		or string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", lp.UserId),
	ImageTransparency = 0.02,
	LayoutOrder = 10,
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 4,
}, stathold)

new("UICorner", { CornerRadius = UDim.new(1, 0) }, face)

new("UIStroke", {
	Color = th.line,
	Thickness = 1,
	Transparency = 0.35,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, face)

local function chip(order, art, txt, lead)
	if not lead then
		local rail = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromOffset(14, 16),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = order,
			ZIndex = 4,
		}, stathold)

		local line = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(1, 16),
			BackgroundColor3 = th.glow,
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, rail)

		fade(line, 90, {
			NumberSequenceKeypoint.new(0, 0.85),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0.85),
		})
	end

	if art then
		new("ImageLabel", {
			Name = rnd(),
			Size = UDim2.fromOffset(15, 15),
			BackgroundTransparency = 1,
			Image = icon(art),
			ImageColor3 = th.text,
			ImageTransparency = 0.25,
			LayoutOrder = order + 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 4,
		}, stathold)
	end

	return new("TextLabel", {
		Name = rnd(),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = txt,
		TextColor3 = th.text,
		TextSize = 14,
		TextTransparency = 0.05,
		LayoutOrder = order + 2,
		ZIndex = 4,
	}, stathold)
end

local whotag = chip(20, nil, lp.Name, true)
local ratetag = chip(30, "layers", "0")
local lagtag = chip(40, "wifi", "0ms")
local timetag = chip(50, "clock", "00:00")

for tag, wide in next, {
	[ratetag] = gauge("999", 14),
	[lagtag] = gauge("999ms", 14),
	[timetag] = gauge("00:00", 14),
} do
	tag.AutomaticSize = Enum.AutomaticSize.None
	tag.Size = UDim2.fromOffset(wide, 20)
	tag.TextXAlignment = Enum.TextXAlignment.Left
end

local keyszone = overkeys

function overkeys()
	return (keyszone and keyszone()) or inside(nest, 6)
end

local marked = false

local function flare()
	local want = visualsui.watermark and true or false

	if want == marked then
		return
	end

	marked = want

	if want then
		nest.Visible = true
	end

	local from = nest.GroupTransparency
	local to = want and 0 or 1

	flow(nest, want and 0.3 or 0.22, want and outq or inq, function(k)
		nest.GroupTransparency = from + (to - from) * k

		if k >= 1 and not marked then
			nest.Visible = false
		end
	end)
end

local meter = nil

pcall(function()
	meter = cloneref(game:GetService("Stats"))
end)

local function lagof()
	if not meter then
		return 0
	end

	local ok, v = pcall(function()
		return meter.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)

	if not ok or type(v) ~= "number" then
		return 0
	end

	return math.floor(v + 0.5)
end

local beats, drift = 0, 0

conn(rs.RenderStepped, function(dt)
	beats += 1
	drift += dt

	if drift < 0.5 then
		return
	end

	local rate = math.floor(beats / drift + 0.5)

	beats, drift = 0, 0

	if not nest.Visible then
		return
	end

	if whotag.Text ~= lp.Name then
		whotag.Text = lp.Name
	end

	ratetag.Text = tostring(rate)
	lagtag.Text = tostring(lagof()) .. "ms"
	timetag.Text = os.date("%H:%M")
end)

visualsui:hook("menu|hotkeyspot", "string", function()
	return spotof(hutch.Position)
end, function(v)
	local p = readspot(v)

	if p then
		hutch.Position = p
	end
end)

visualsui:hook("menu|markspot2", "string", function()
	return spotof(nest.Position)
end, function(v)
	local p = readspot(v)

	if p then
		nest.Position = p
	end
end)

function visualsui:setwatermark(v)
	visualsui.watermark = v and true or false

	flare()
end

function visualsui:watermarkspot(v)
	if typeof(v) == "UDim2" then
		nest.Position = v
	end
end

timetag.Text = os.date("%H:%M")

flare()

visualsui.opener = visualsui.mobile

local knock = new("ImageButton", {
	Name = rnd(),
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(54, 54),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", lp.UserId),
	ImageColor3 = Color3.new(1, 1, 1),
	ScaleType = Enum.ScaleType.Fit,
	Visible = visualsui.opener,
	Active = true,
	ZIndex = 950,
}, scr)

drag(knock, knock, 0.1)

local rap, rapt = nil, 0

conn(knock.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		rap, rapt = i.Position, os.clock()
	end
end)

conn(knock.InputEnded, function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	local from = rap

	rap = nil

	if not from or locks > 0 then
		return
	end

	if (i.Position - from).Magnitude > 8 or os.clock() - rapt > 0.7 then
		return
	end

	for _, w in next, visualsui.wins do
		pcall(function()
			w:toggle()
		end)
	end
end)

visualsui:hook("menu|openerspot", "string", function()
	return spotof(knock.Position)
end, function(v)
	local p = readspot(v)

	if p then
		knock.Position = p
	end
end)

function visualsui:setopener(v)
	visualsui.opener = v and true or false

	knock.Visible = visualsui.opener
end

function visualsui:openerspot(v)
	if typeof(v) == "UDim2" then
		knock.Position = v
	end
end

function visualsui:openericon(v)
	knock.Image = tostring(v)
end

local shelf = new("Frame", {
	Name = rnd(),
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.new(0, 18, 0, 18),
	Size = UDim2.fromOffset(268, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	ZIndex = 400,
}, scr)

shrink(shelf)

local puffs = {}
local puffn = 0

local function stack(fresh)
	local y = 0

	for i = 1, #puffs do
		local p = puffs[i]
		local card = p.husk

		if card and card.Parent then
			local at = UDim2.fromOffset(0, y)

			if p == fresh or p.spot == nil then
				card.Position = at
			elseif p.spot ~= y then
				anim(card, soft, { Position = at })
			end

			p.spot = y

			y += (p.tall or card.Size.Y.Offset) + 8
		end
	end
end

visualsui.notices = true
visualsui.noticecap = 5

function visualsui:setnotices(v)
	visualsui.notices = v and true or false
end

function visualsui:notify(cfg)
	if not visualsui.alive or not visualsui.notices then
		return
	end

	cfg = params(cfg, {
		title = "visuals",
		text = "",
		icon = "info",
		life = 5,
		tone = nil,
	})

	local th = visualsui.theme
	local wide = 268
	local head = tostring(cfg.title or "")
	local body = tostring(cfg.text or "")
	local tint = (typeof(cfg.tone) == "Color3") and cfg.tone or th.accent
	local rows = 0

	if body ~= "" then
		rows = math.clamp(math.ceil(gauge(body, 11) / (wide - 52)), 1, 4)
	end

	local tall = 27 + (rows > 0 and (rows * 12 + 3) or 0)

	puffn += 1

	local husk = new("CanvasGroup", {
		Name = rnd(),
		Size = UDim2.fromOffset(wide, tall),
		BackgroundColor3 = th.panel,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		LayoutOrder = puffn,
		ZIndex = 400,
	}, shelf)

	round(husk, 7)

	new("UIStroke", {
		Color = th.line,
		Thickness = 1,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, husk)

	if deep then
		new("UIShadow", {
			Color = th.bg,
			BlurRadius = UDim.new(0, 14),
			Offset = UDim2.fromOffset(0, 3),
			Spread = UDim2.fromOffset(-2, -2),
			Transparency = 0.3,
			ZIndex = -1,
		}, husk)
	end

	local sheen = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = th.glow,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 400,
	}, husk)

	round(sheen, 7)

	fade(sheen, 90, {
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.6, 0.82),
		NumberSequenceKeypoint.new(1, 0.9),
	})

	local gloss = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(1, -14, 0, 1),
		BackgroundColor3 = th.glow,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ZIndex = 402,
	}, husk)

	fade(gloss, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})

	local bar = new("Frame", {
		Name = rnd(),
		Size = UDim2.new(0, 2, 1, 0),
		BackgroundColor3 = tint,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 402,
	}, husk)

	fade(bar, 90, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.2),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.88, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})

	new("ImageLabel", {
		Name = rnd(),
		Position = UDim2.fromOffset(11, 7),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		Image = icon(cfg.icon),
		ImageColor3 = tint,
		ImageTransparency = 0.05,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 402,
	}, husk)

	new("TextLabel", {
		Name = rnd(),
		Position = UDim2.fromOffset(31, 5),
		Size = UDim2.new(1, -46, 0, 17),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = head,
		TextColor3 = th.text,
		TextSize = 13,
		TextTransparency = 0.05,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 402,
	}, husk)

	if rows > 0 then
		new("TextLabel", {
			Name = rnd(),
			Position = UDim2.fromOffset(31, 21),
			Size = UDim2.new(1, -42, 0, rows * 12),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = body,
			TextColor3 = th.dim,
			TextSize = 11,
			TextTransparency = 0.15,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 402,
		}, husk)
	end

	local fuse = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = tint,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 403,
	}, husk)

	fade(fuse, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.2),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.88, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})

	local shut = new("ImageButton", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ZIndex = 404,
	}, husk)

	local function drift(inn, done)
		local a0 = husk.GroupTransparency
		local a1 = inn and 0 or 1

		flow(husk, inn and 0.3 or 0.22, inn and outq or inq, function(k)
			husk.GroupTransparency = a0 + (a1 - a0) * k

			if k >= 1 and done then
				done()
			end
		end)
	end

	local puff = { husk = husk, tall = tall, dead = false }

	function puff:close()
		if puff.dead then
			return
		end

		puff.dead = true

		drift(false, function()
			local at = table.find(puffs, puff)

			if at then
				table.remove(puffs, at)
			end

			husk:Destroy()

			stack()
		end)
	end

	table.insert(puffs, puff)

	stack(puff)

	local seen = 0
	local cap = math.max(visualsui.noticecap, 1)

	for i = #puffs, 1, -1 do
		local p = puffs[i]

		if not p.dead then
			seen += 1

			if seen > cap then
				p:close()
			end
		end
	end

	conn(shut.MouseButton1Click, function()
		visualsui:chime("tap")

		puff:close()
	end)

	conn(shut.MouseEnter, function()
		anim(sheen, soft, { BackgroundTransparency = 0.65 })
	end)

	conn(shut.MouseLeave, function()
		anim(sheen, soft, { BackgroundTransparency = 0.82 })
	end)

	drift(true)

	local life = math.max(tonumber(cfg.life) or 5, 0.4)

	anim(fuse, TweenInfo.new(life, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })

	task.delay(life, function()
		puff:close()
	end)

	return puff
end

-- small round buttons at the left of every page header; list entries are
-- { image = content id, tip = text, callback = fn }
visualsui.linklist = {}

function visualsui.linkhead(head)
	for _, b in next, head.links do
		b:Destroy()
	end

	table.clear(head.links)

	local th = visualsui.theme

	for n, l in next, visualsui.linklist do
		local b = new("ImageButton", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 16 + (n - 1) * 28, 0.5, 2),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = th.head,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = l.image or "",
			ImageColor3 = th.dim,
			ImageTransparency = 0.15,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 8,
		}, head.quest)

		round(b, 6)

		conn(b.MouseEnter, function()
			anim(b, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.45 })
		end)

		conn(b.MouseLeave, function()
			anim(b, soft, { ImageTransparency = 0.15, ImageColor3 = th.dim, BackgroundTransparency = 1 })
		end)

		conn(b.MouseButton1Click, function()
			visualsui:chime("tap")

			if type(l.callback) == "function" then
				task.spawn(l.callback)
			end
		end)

		head.links[n] = b
	end
end

function visualsui:setlinks(list)
	visualsui.linklist = type(list) == "table" and list or {}

	for _, head in next, visualsui.heads or {} do
		visualsui.linkhead(head)
	end
end

function visualsui:window(cfg)
	cfg = params(cfg, {
		logo = visualsui.logo,
		size = UDim2.fromOffset(528, 540),
		side = 153,
		radius = 9,
		bind = "RightShift",
	})

	local th = visualsui.theme
	local r = cfg.radius
	local sw = cfg.side

	local win = {
		size = cfg.size,
		open = true,
		list = {},
		bind = typeof(cfg.bind) == "EnumItem" and cfg.bind or Enum.KeyCode[cfg.bind],
	}

	-- Own the bind through ContextActionService so RightShift is consumed
	-- before Roblox's camera Shift Lock action sees it. The old UserInputService
	-- listener toggled the menu but still let the game enable Shift Lock.
	local ContextActionService = game:GetService("ContextActionService")
	local bindActionName = "Visuals_MenuBind"
	local function bindMenuAction()
		pcall(function() ContextActionService:UnbindAction(bindActionName) end)
		if not win.bind then return end
		pcall(function()
			ContextActionService:BindActionAtPriority(bindActionName, function(_, state)
				if state == Enum.UserInputState.Begin then win:toggle() end
				return Enum.ContextActionResult.Sink
			end, false, Enum.ContextActionPriority.High.Value, win.bind)
		end)
	end

	local shell = new("Frame", {
		Name = rnd(),
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = cfg.size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, scr)

	shrink(shell)

	local aura, halo = {}, {}
	local native = supports("UIShadow")

	if native then
		local lamp = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 1,
		}, shell)

		round(lamp, r)

		for i, spec in next, {
			{ UDim.new(0, 16), UDim2.fromOffset(2, 2), 0.2 },
			{ UDim.new(0, 38), UDim2.fromOffset(12, 12), 0.45 },
		} do
			aura[i] = new("UIShadow", {
				Color = th.bg,
				BlurRadius = spec[1],
				Spread = spec[2],
				Offset = UDim2.new(),
				Transparency = 1,
				ZIndex = -i,
			}, lamp)

			halo[i] = spec[3]
		end
	else
		for i, alpha in next, { 0.35, 0.55, 0.72 } do
			local ring = new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, i * 5, 1, i * 5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, shell)

			round(ring, r + i * 3)

			aura[i] = new("UIStroke", {
				Color = th.bg,
				Thickness = 3,
				Transparency = 1,
			}, ring)

			halo[i] = alpha
		end
	end

	local root = new("CanvasGroup", {
		Name = rnd(),
		Active = true,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = th.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupTransparency = 1,
		ZIndex = 2,
	}, shell)

	round(root, r)

	win.plate = crisp(root)

	local rim = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
	}, root)

	round(rim, r)
	new("UIStroke", { Color = th.line, Transparency = 0.6 }, rim)

	-- Legacy built-in Fury was a second sticker owner with its own preload and
	-- frame loop. The standalone Menu Sticker system is the only owner now.
	function win:setfury()
	end

	local grip = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 0,
		Active = true,
	}, root)

	local body = new("Frame", {
		Name = rnd(),
		Position = UDim2.fromOffset(sw, 0),
		Size = UDim2.new(1, -sw, 1, 0),
		BackgroundColor3 = th.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 1,
	}, root)

	round(body, r)

	new("Frame", {
		Name = rnd(),
		Size = UDim2.new(0, r, 1, 0),
		BackgroundColor3 = th.bg,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, body)

	-- No drifting dot-and-line network behind the pages any more: it was
	-- decoration that read as filler, and it rewrote ~90 frames every step.
	-- The stub keeps the window's calls (mark, on) harmless.
	local bgnet = { on = false, mark = function() end }

	local pages = new("Frame", {
		Name = rnd(),
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.new(1, -32, 1, -32),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, body)

	-- A page not on show, and every dropdown list and picker while it is
	-- closed (one per control, some four hundred), waits here, outside the
	-- window. Everything under the window is laid out again on every frame
	-- it moves; those hidden trees were four fifths of it, and dragging the
	-- menu cost as much as the rest of the frame. It is kept the size of the
	-- pages, so nothing in a page re-flows when the page comes and goes.
	local attic = new("Frame", {
		Name = rnd(),
		BackgroundTransparency = 1,
		Visible = false,
	}, scr)

	shrink(attic)

	local function fitattic()
		local abs = pages.AbsoluteSize

		if abs.X > 1 and abs.Y > 1 then
			attic.Size = UDim2.fromOffset(math.floor(abs.X / sc + 0.5), math.floor(abs.Y / sc + 0.5))
		else
			local z = shell.Size

			attic.Size = UDim2.fromOffset(math.max(z.X.Offset - sw - 32, 1), math.max(z.Y.Offset - 32, 1))
		end
	end

	fitattic()
	conn(pages:GetPropertyChangedSignal("AbsoluteSize"), fitattic)
	conn(shell:GetPropertyChangedSignal("Size"), fitattic)

	-- a popup is parented to the window's root; while hidden it lives in
	-- the attic and comes back the moment it is shown
	local lodged = setmetatable({}, { __mode = "k" })

	local function lodge(child)
		if lodged[child] or not child:IsA("GuiObject") then
			return
		end

		lodged[child] = true

		-- popups are built hidden and shown on demand; the rail and the
		-- window's own frames are built visible and are not popups - marked as
		-- one, the cursor over the rail counted as "over a popup"
		if not child.Visible then
			visualsui.floating[child] = true
		end

		local function sync()
			if child.Visible then
				if child.Parent == attic then
					child.Parent = root
				end
			elseif child.Parent == root or child.Parent == win.plate then
				child.Parent = attic
			end
		end

		conn(child:GetPropertyChangedSignal("Visible"), sync)
		task.defer(sync)
	end

	conn(root.ChildAdded, lodge)

	local side = new("Frame", {
		Name = rnd(),
		Size = UDim2.new(0, sw, 1, 0),
		BackgroundColor3 = th.side,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
	}, root)

	round(side, r)

	new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, r, 1, 0),
		BackgroundColor3 = th.side,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, side)

	local split = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, sw, 0.5, 0),
		Size = UDim2.new(0, 16, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, root)

	local splitGlow = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = th.glow,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, split)

	fade(splitGlow, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})

	local splitLine = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = th.line,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, split)

	fade(splitLine, 90, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.25),
		NumberSequenceKeypoint.new(0.88, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})

	local logo = new("ImageLabel", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(117, 117),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = cfg.logo,
		ImageColor3 = th.accent,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 7,
	}, side)
	win.Logo = logo

	local under = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 140),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = th.line,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, side)

	fade(under, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})

	local tabs = new("ScrollingFrame", {
		Name = rnd(),
		Active = true,
		Position = UDim2.fromOffset(6, 154),
		Size = UDim2.new(1, -12, 1, -222),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		ZIndex = 7,
	}, side)

	local list = new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
	}, tabs)

	conn(list:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		tabs.CanvasSize = UDim2.fromOffset(0, acs(list).Y + 2)
	end)

	-- The sidebar is a list too; register it directly instead of relying on
	-- descendant timing during the window's first frame.
	visualsui.glide(tabs)

	local seam = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -60),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = th.line,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, side)

	fade(seam, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})

	local badge = new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -12, 0, 44),
		BackgroundColor3 = th.head,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, side)

	round(badge, 8)

	new("UIStroke", { Color = th.line, Transparency = 0.72 }, badge)

	local face = new("ImageLabel", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = th.panel,
		BorderSizePixel = 0,
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", lp.UserId),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 8,
	}, badge)

	new("UICorner", { CornerRadius = UDim.new(1, 0) }, face)

	new("UIStroke", { Color = th.line, Transparency = 0.45 }, face)

	local nick = new("TextLabel", {
		Name = rnd(),
		Position = UDim2.fromOffset(45, 6),
		Size = UDim2.new(1, -51, 0, 15),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = lp.DisplayName,
		TextColor3 = th.text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
	}, badge)

	local handle = new("TextLabel", {
		Name = rnd(),
		Position = UDim2.fromOffset(45, 22),
		Size = UDim2.new(1, -51, 0, 13),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "@" .. lp.Name,
		TextColor3 = th.dim,
		TextSize = 11,
		TextTransparency = 0.3,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
	}, badge)

	conn(lp:GetPropertyChangedSignal("DisplayName"), function()
		nick.Text = lp.DisplayName
	end)

	-- A phone keeps the desktop rail: room at the top where the menu sticker
	-- sits, the tabs under it, the profile card at the bottom. The logo is the
	-- one thing left out, and the top room is a share of the height rather
	-- than the desktop's fixed 154, which on a phone left no room for tabs.
	if visualsui.mobile then
		logo.Visible = false
		under.Visible = false

		win.perch = new("Frame", {
			Name = rnd(),
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.new(1, -12, 0.26, -6),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, side)

		tabs.Position = UDim2.new(0, 6, 0.26, 4)
		tabs.Size = UDim2.new(1, -12, 0.74, -72)
	end

	local order, live = 0, nil

	local function inlay(card, item, tail)
		local sv = new("Frame", {
			Name = rnd(),
			Active = true,
			Position = UDim2.fromOffset(10, 40),
			Size = UDim2.new(1, -20, 0, 98),
			BackgroundColor3 = Color3.fromHSV(0, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 6,
		}, card)

		round(sv, 6)

		local tintw = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 30,
		}, sv)

		round(tintw, 6)

		new("UIGradient", {
			Color = ColorSequence.new(Color3.new(1, 1, 1)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, tintw)

		local tintb = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(),
			BorderSizePixel = 0,
			ZIndex = 30,
		}, sv)

		round(tintb, 6)

		new("UIGradient", {
			Color = ColorSequence.new(Color3.new()),
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}, tintb)

		new("UIStroke", { Color = th.panel, Thickness = 1.5 }, sv)

		local dot = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(9, 9),
			BackgroundColor3 = th.accent,
			BorderSizePixel = 0,
			ZIndex = 31,
		}, sv)

		new("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
		new("UIStroke", { Color = th.bg, Transparency = 0.25 }, dot)

		local bar = new("Frame", {
			Name = rnd(),
			Active = true,
			Position = UDim2.fromOffset(10, 146),
			Size = UDim2.new(1, -20, 0, 10),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 6,
		}, card)

		round(bar, 5)
		new("UIStroke", { Color = th.panel, Thickness = 1.5 }, bar)

		local keys = {}

		for i = 0, 6 do
			table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
		end

		new("UIGradient", { Color = ColorSequence.new(keys) }, bar)

		local pin = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(4, 16),
			BackgroundColor3 = th.accent,
			BorderSizePixel = 0,
			ZIndex = 31,
		}, bar)

		new("UICorner", { CornerRadius = UDim.new(1, 0) }, pin)
		new("UIStroke", { Color = th.bg, Transparency = 0.25 }, pin)

		local field = new("TextBox", {
			Name = rnd(),
			Position = UDim2.fromOffset(10, 164),
			Size = UDim2.new(1, -66, 0, 22),
			BackgroundColor3 = th.head,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			Font = Enum.Font.GothamBold,
			Text = hexof(item.color),
			TextColor3 = th.text,
			TextSize = 13,
			ZIndex = 6,
		}, card)

		round(field, 5)

		local st = { h = 0, s = 1, v = 1, hold = false, drag = nil }

		st.h, st.s, st.v = Color3.toHSV(item.color)

		local function paint(fire, snap)
			local c = Color3.fromHSV(st.h, st.s, st.v)
			local spot = UDim2.fromScale(st.s, 1 - st.v)
			local slide = UDim2.new(st.h, 0, 0.5, 0)

			if snap then
				dot.Position = spot
				pin.Position = slide
				dot.BackgroundColor3 = c
				sv.BackgroundColor3 = Color3.fromHSV(st.h, 1, 1)

				if item.chip then
					item.chip.BackgroundColor3 = c
				end
			else
				anim(dot, quick, { Position = spot, BackgroundColor3 = c })
				anim(pin, quick, { Position = slide })
				anim(sv, quick, { BackgroundColor3 = Color3.fromHSV(st.h, 1, 1) })

				if item.chip then
					anim(item.chip, quick, { BackgroundColor3 = c })
				end
			end

			if not field:IsFocused() then
				field.Text = hexof(c)
			end

			item.apply(c, fire)
		end

		local function reel()
			local o = card.Parent

			while o and o ~= scr do
				if o:IsA("ScrollingFrame") then
					return o
				end

				o = o.Parent
			end
		end

		local roll = reel()

		local function releaseDrag()
			if not st.hold then
				return
			end

			st.hold = false
			st.drag = nil
			if st.watch then st.watch:Disconnect() st.watch = nil end

			if roll then
				roll.ScrollingEnabled = true
			end

			latch(-1)
		end

		local function updateDrag()
			if st.hold and st.drag then
				local ok, err = pcall(function() st.drag(); paint(true, true) end)
				if not ok then releaseDrag(); warn("[visuals] color drag: " .. tostring(err)) end
			end
		end

		local function graze(frame, apply)
			conn(frame.Destroying, releaseDrag)
			conn(frame.InputBegan, function(i)
				if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
					return
				end

				if st.hold then
					return
				end

				st.hold = true
				st.drag = apply
				st.input = i

				latch(1)
				st.watch = untilReleased(i, releaseDrag)

				if roll then
					roll.ScrollingEnabled = false
				end

				updateDrag()
			end)

			conn(frame.InputEnded, function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or (i.UserInputType == Enum.UserInputType.Touch and i == st.input) then
					releaseDrag()
				end
			end)
		end

		graze(sv, function()
			local p, s = sv.AbsolutePosition, sv.AbsoluteSize

			local at = pointer(st.input)
			st.s = math.clamp((at.X - p.X) / math.max(s.X, 1), 0, 1)
			st.v = 1 - math.clamp((at.Y - p.Y) / math.max(s.Y, 1), 0, 1)
		end)

		graze(bar, function()
			local p, s = bar.AbsolutePosition, bar.AbsoluteSize

			st.h = math.clamp((pointer(st.input).X - p.X) / math.max(s.X, 1), 0, 1)
		end)

		conn(uis.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or (i.UserInputType == Enum.UserInputType.Touch and i == st.input) then
				releaseDrag()
			end
		end)

		conn(uis.InputChanged, function(i)
			if not st.hold then
				return
			end

			if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
				if i.UserInputType == Enum.UserInputType.Touch and i ~= st.input then return end
				updateDrag()
			end
		end)

		conn(field.FocusLost, function()
			local c = fromhex(field.Text)

			if c then
				st.h, st.s, st.v = Color3.toHSV(c)
			end

			paint(true)
		end)

		function tail.pull(c)
			st.h, st.s, st.v = Color3.toHSV(c)

			paint(true)
		end

		paint(false, true)
	end

	local function attach(pg, trail)
		if not visualsui.heads then
			visualsui.heads = {}
		end

		local cols = {}
		local cards = {}
		local lip = 34

		trail = trail or "root"

		for i = 1, 2 do
			local col = new("ScrollingFrame", {
				Name = rnd(),
				Position = UDim2.new(0.5 * (i - 1), (i == 1) and 0 or 4, 0, lip),
				Size = UDim2.new(0.5, -4, 1, -lip),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 0,
				ZIndex = 5,
			}, pg)

			local cl = new("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 9),
			}, col)

			conn(cl:GetPropertyChangedSignal("AbsoluteContentSize"), function()
				col.CanvasSize = UDim2.fromOffset(0, acs(cl).Y + 4)
			end)

			cols[i] = { frame = col, slots = {}, n = 0 }
		end

		local function lane(side)
			if side == "full" or side == 3 then
				if not cols[3] then
					local col = new("ScrollingFrame", {
						Name = rnd(),
						Position = UDim2.fromOffset(0, lip),
						Size = UDim2.new(1, 0, 1, -lip),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						CanvasSize = UDim2.new(),
						ScrollBarThickness = 0,
						ZIndex = 5,
					}, pg)

					local cl = new("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 9),
					}, col)

					conn(cl:GetPropertyChangedSignal("AbsoluteContentSize"), function()
						col.CanvasSize = UDim2.fromOffset(0, acs(cl).Y + 4)
					end)

					cols[3] = { frame = col, slots = {}, n = 0 }

					cols[1].frame.Visible = false
					cols[2].frame.Visible = false
				end

				return cols[3]
			end

			return cols[(side == "right" or side == 2) and 2 or 1]
		end

		local quest = new("Frame", {
			Name = rnd(),
			Position = UDim2.fromOffset(-16, -16),
			Size = UDim2.new(1, 32, 0, 42),
			BackgroundColor3 = th.bg,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, pg)

		local seam = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, quest)

		local seamGlow = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = th.glow,
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, seam)

		fade(seamGlow, 90, {
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})

		local seamLine = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = th.line,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, seam)

		fade(seamLine, 0, {
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.12, 0.25),
			NumberSequenceKeypoint.new(0.88, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		})

		local tally = new("TextLabel", {
			Name = rnd(),
			Position = UDim2.fromOffset(17, 3),
			Size = UDim2.new(1, -110, 1, -8),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = "",
			TextColor3 = th.dim,
			TextSize = 14,
			TextTransparency = 1,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 7,
		}, quest)

		local probe = new("TextBox", {
			Name = rnd(),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -44, 0.5, -1),
			Size = UDim2.new(0, 0, 0, 27),
			BackgroundColor3 = th.head,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			Font = Enum.Font.GothamBold,
			PlaceholderColor3 = th.dim,
			PlaceholderText = "search",
			Text = "",
			TextColor3 = th.text,
			TextSize = 14,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			Visible = false,
			ZIndex = 7,
		}, quest)

		round(probe, 8)

		new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, probe)

		local hem = new("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = th.line,
			Transparency = 0.55,
		}, probe)

		local glint = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.new(1, 6, 0, 1),
			BackgroundColor3 = th.accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, probe)

		fade(glint, 0, {
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 1),
		})

		local lens = new("ImageButton", {
			Name = rnd(),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -17, 0.5, 2),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = th.head,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = icon("search"),
			ImageColor3 = th.dim,
			ImageTransparency = 0.2,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 8,
		}, quest)

		round(lens, 6)

		-- a phone has no menu key, so the header carries a way to close it
		if visualsui.mobile then
			local shut = new("ImageButton", {
				Name = rnd(),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 2),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = icon("x"),
				ImageColor3 = th.dim,
				ImageTransparency = 0.1,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 8,
			}, quest)

			lens.Position = UDim2.new(1, -48, 0.5, 2)
			probe.Position = UDim2.new(1, -76, 0.5, -1)

			conn(shut.MouseButton1Click, function()
				win:toggle()
			end)
		end

		local head = { quest = quest, links = {} }

		table.insert(visualsui.heads, head)
		visualsui.linkhead(head)

		local function sift(raw)
			local q = string.match(string.lower(raw or ""), "^%s*(.-)%s*$") or ""
			local hits = 0

			for _, cd in next, cards do
				local own = q == "" or string.find(string.lower(cd.name), q, 1, true) ~= nil
				local any, moved = false, false

				for _, rw in next, cd.rows do
					local direct = q ~= "" and string.find(string.lower(rw.name), q, 1, true) ~= nil
					local ok = own or direct

					if rw.row.Visible ~= ok then
						rw.row.Visible = ok
						moved = true
					end

					any = any or ok

					if direct then
						hits += 1
					end
				end

				if cd.gate then
					cd.gate(q ~= "" and any or nil)
				end

				if moved and cd.fit then
					cd.fit()
				end

				if own and q ~= "" then
					hits += 1
				end

				cd.slot.show(own or any)
			end

			return hits
		end

		local lit, shut = false, 0

		local function flick(v)
			if lit == v then
				return
			end

			lit = v

			for _, b in next, head.links do
				b.Visible = not v
			end

			if v then
				probe.Visible = true
				lens.Image = icon("x")

				anim(probe, soft, { Size = UDim2.new(0.66, -44, 0, 27), TextTransparency = 0 })
				anim(hem, soft, { Transparency = 0.35 })
				anim(glint, soft, { BackgroundTransparency = 0.35 })
				anim(lens, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.45 })

				task.delay(0.12, function()
					if lit then
						probe:CaptureFocus()
					end
				end)
			else
				shut = os.clock()

				lens.Image = icon("search")

				probe:ReleaseFocus()

				if probe.Text ~= "" then
					probe.Text = ""
				end

				anim(probe, soft, { Size = UDim2.new(0, 0, 0, 27), TextTransparency = 1 })
				anim(hem, soft, { Transparency = 0.55 })
				anim(glint, soft, { BackgroundTransparency = 1 })
				anim(lens, soft, { ImageTransparency = 0.2, ImageColor3 = th.dim, BackgroundTransparency = 1 })

				task.delay(0.28, function()
					if not lit then
						probe.Visible = false
					end
				end)
			end
		end

		conn(lens.MouseButton1Click, function()
			if not lit and os.clock() - shut < 0.25 then
				return
			end

			flick(not lit)
		end)

		conn(lens.MouseEnter, function()
			anim(lens, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.45 })
		end)

		conn(lens.MouseLeave, function()
			if not lit then
				anim(lens, soft, { ImageTransparency = 0.2, ImageColor3 = th.dim, BackgroundTransparency = 1 })
			end
		end)

		conn(probe:GetPropertyChangedSignal("Text"), function()
			local hits = sift(probe.Text)
			local busy = string.match(probe.Text, "%S") ~= nil

			tally.Text = busy and (hits .. (hits == 1 and " result" or " results")) or ""

			anim(tally, soft, { TextTransparency = busy and 0.2 or 1 })
		end)

		conn(probe.FocusLost, function()
			if not string.match(probe.Text, "%S") then
				flick(false)
			end
		end)

		local api = {}

		local function crate(col, fixed)
			col.n += 1

			local slot = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, fixed or 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = col.n,
				ZIndex = 5,
			}, col.frame)

			local curtain = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, fixed or 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = 5,
			}, slot)

			curtain:SetAttribute("VisualsCardCurtain", true)

			local skin = new("Frame", {
				Name = rnd(),
				Size = fixed and UDim2.new(1, 0, 0, fixed) or UDim2.new(1, 0, 0, 0),
				AutomaticSize = (not fixed) and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
				BackgroundColor3 = th.panel,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, curtain)

			round(skin, 7)

			new("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 178, 190)),
				}),
			}, skin)

			if native then
				new("UIShadow", {
					Color = th.bg,
					BlurRadius = UDim.new(0, 12),
					Offset = UDim2.fromOffset(0, 3),
					Spread = UDim2.fromOffset(-2, -2),
					Transparency = 0.45,
					ZIndex = -1,
				}, skin)
			end

			local rec = { frame = slot, curtain = curtain, panel = skin, live = true }

			function rec.show(v)
				v = v and true or false

				if rec.live == v then
					return
				end

				rec.live = v

				if v then
					slot.Visible = true
				end

				flow(curtain, 0.26, v and outq or inq, function(k)
					local h = asz(skin).Y
					local p = v and k or (1 - k)
					local a = math.floor(h * p + 0.5)

					slot.Size = UDim2.new(1, 0, 0, a)
					curtain.Size = UDim2.new(1, 0, 0, a)
					skin.Position = UDim2.fromOffset(0, -math.floor(math.min(18, h) * (1 - p) + 0.5))

					if k >= 1 then
						skin.Position = UDim2.new()
						slot.Visible = v

						if v then
							slot.Size = UDim2.new(1, 0, 0, h)
							curtain.Size = UDim2.new(1, 0, 0, h)
						end
					end
				end)
			end

			table.insert(col.slots, rec)

			conn(skin:GetPropertyChangedSignal("AbsoluteSize"), function()
				local h = asz(skin).Y

				if not rec.live then
					return
				end

				slot.Size = UDim2.new(1, 0, 0, h)

				if not rides[curtain] then
					curtain.Size = UDim2.new(1, 0, 0, h)
				end
			end)

			return skin, rec
		end

		function api.reveal()
			api.settle()
		end

		function api.settle()
			for _, c in next, cols do
				for _, s in next, c.slots do
					if s.live then
						local prev = rides[s.curtain]

						if prev then
							prev:Disconnect()
							rides[s.curtain] = nil
						end

						s.panel.Position = UDim2.new()
						s.curtain.Size = UDim2.new(1, 0, 0, asz(s.panel).Y)
					end
				end
			end
		end

		local function bindpod(anchor, title, vue, keep, opt)
			local bd = { on = false, live = false, key = nil, mode = "toggle", value = 0, w = 198, h = 0 }
			local slot = opt.value

			if slot then
				bd.value = tonumber(slot.default) or slot.min or 0
			end

			local veil = new("ImageButton", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				Visible = false,
				ZIndex = 33,
			}, root)

			local pit = native and new("Frame", {
				Name = rnd(),
				Size = UDim2.fromOffset(0, 0),
				BackgroundColor3 = th.panel,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 34,
			}, root) or nil

			local cast = pit and new("UIShadow", {
				Color = th.bg,
				BlurRadius = UDim.new(0, 16),
				Offset = UDim2.fromOffset(0, 5),
				Spread = UDim2.fromOffset(-3, -3),
				Transparency = 1,
				ZIndex = -1,
			}, pit) or nil

			if pit then
				round(pit, 8)
			end

			local hull = new("CanvasGroup", {
				Name = rnd(),
				Size = UDim2.fromOffset(0, 0),
				BackgroundColor3 = th.panel,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				GroupTransparency = 1,
				Visible = false,
				ZIndex = 35,
			}, root)

			round(hull, 8)

			new("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 178, 190)),
				}),
			}, hull)

			new("ImageButton", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				ZIndex = 1,
			}, hull)

			local brim = new("Frame", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 44,
			}, hull)

			round(brim, 8)

			new("UIStroke", { Color = th.line, Transparency = 0.6 }, brim)

			local cap = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 31),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 36,
			}, hull)

			round(cap, 8)

			new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 8),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 36,
			}, cap)

			local mast = new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -20, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 37,
			}, cap)

			new("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 7),
			}, mast)

			new("ImageLabel", {
				Name = rnd(),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				Image = icon("keyboard"),
				ImageColor3 = th.accent,
				ImageTransparency = 0.12,
				LayoutOrder = 1,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 38,
			}, mast)

			new("TextLabel", {
				Name = rnd(),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 16),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = th.text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 2,
				ZIndex = 38,
			}, mast)

			local rule = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(0, 31),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = th.line,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				ZIndex = 37,
			}, hull)

			fade(rule, 0, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.18, 0.15),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.82, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			})

			local slab = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(0, 34),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 36,
			}, hull)

			new("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}, slab)

			new("UIPadding", {
				PaddingTop = UDim.new(0, 7),
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 7),
				PaddingRight = UDim.new(0, 7),
			}, slab)

			local tier = 0

			local function bunk(h)
				tier += 1

				return new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, h),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = tier,
					ZIndex = 36,
				}, slab)
			end

			local function stub(host, text, y, w)
				return new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, y),
					Size = UDim2.new(w or 0.4, -8, 0, 15),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = text,
					TextColor3 = th.dim,
					TextSize = 11,
					TextTransparency = 0.4,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 37,
				}, host)
			end

			local keybunk = bunk(22)

			stub(keybunk, "bind", 4)

			local wipe = new("ImageButton", {
				Name = rnd(),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -5, 0.5, 0),
				Size = UDim2.fromOffset(20, 20),
				BackgroundColor3 = th.head,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = "",
				ZIndex = 38,
			}, keybunk)

			round(wipe, 5)

			local wipepip = new("ImageLabel", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(11, 11),
				BackgroundTransparency = 1,
				Image = icon("trash-2"),
				ImageColor3 = th.dim,
				ImageTransparency = 0.65,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 39,
			}, wipe)

			local pill = new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -28, 0.5, 0),
				Size = UDim2.new(0.6, -33, 0, 21),
				BackgroundColor3 = th.head,
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = 37,
			}, keybunk)

			round(pill, 6)

			local ring = new("UIStroke", { Color = th.line, Transparency = 0.62 }, pill)

			local shown = new("TextLabel", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "None",
				TextColor3 = th.text,
				TextSize = 12,
				TextTransparency = 0.1,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 38,
			}, pill)

			local beam = new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = th.accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 39,
			}, pill)

			fade(beam, 0, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			})

			local hit = new("ImageButton", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				ZIndex = 40,
			}, pill)

			local dial, fill, worth, grab = nil, nil, nil, nil

			if slot then
				local valbunk = bunk(34)

				stub(valbunk, "value", 1)

				worth = new("TextLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -5, 0, 1),
					Size = UDim2.fromOffset(70, 15),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "",
					TextColor3 = th.text,
					TextSize = 12,
					TextTransparency = 0.15,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 37,
				}, valbunk)

				dial = new("Frame", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 23),
					Size = UDim2.new(1, -10, 0, 6),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					ZIndex = 37,
				}, valbunk)

				new("UICorner", { CornerRadius = UDim.new(1, 0) }, dial)

				fill = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(0, 6, 1, 0),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 0.1,
					BorderSizePixel = 0,
					ZIndex = 38,
				}, dial)

				new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

				grab = new("Frame", {
					Name = rnd(),
					Active = true,
					Position = UDim2.fromOffset(0, 18),
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 39,
				}, valbunk)
			end

			local picks, glider = {}, nil

			if opt.mode then
				local segbunk = bunk(24)

				local seg = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, -10, 0, 22),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 37,
				}, segbunk)

				round(seg, 6)

				new("UIStroke", { Color = th.line, Transparency = 0.62 }, seg)

				glider = new("Frame", {
					Name = rnd(),
					Position = UDim2.new(0, 2, 0, 2),
					Size = UDim2.new(0.5, -3, 1, -4),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 0.82,
					BorderSizePixel = 0,
					ZIndex = 38,
				}, seg)

				round(glider, 5)

				fade(glider, 90, {
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 0.55),
				})

				new("UIStroke", { Color = th.accent, Transparency = 0.72 }, glider)

				for i, name in next, { "toggle", "hold" } do
					local o = { name = name, warm = false, slot = i }

					o.btn = new("ImageButton", {
						Name = rnd(),
						Position = UDim2.new(0.5 * (i - 1), 0, 0, 0),
						Size = UDim2.new(0.5, 0, 1, 0),
						BackgroundTransparency = 1,
						ImageTransparency = 1,
						ZIndex = 40,
					}, seg)

					o.lbl = new("TextLabel", {
						Name = rnd(),
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = name,
						TextColor3 = th.dim,
						TextSize = 12,
						TextTransparency = 0.45,
						ZIndex = 39,
					}, o.btn)

					picks[i] = o
				end
			end

			local step = slot and math.max(tonumber(slot.step) or 1, 0) or 0
			local dec = slot and slot.dec or 0
			local live = false

			local function tag(v)
				if dec > 0 then
					return string.format("%." .. dec .. "f", v) .. (slot.suffix or "")
				end

				return string.format("%d", math.floor(v + 0.5)) .. (slot.suffix or "")
			end

			local function snap(v)
				v = math.clamp(v, slot.min, slot.max)

				if step > 0 then
					v = slot.min + math.floor((v - slot.min) / step + 0.5) * step
				end

				if dec > 0 then
					v = tonumber(string.format("%." .. dec .. "f", v)) or v
				end

				return math.clamp(v, slot.min, slot.max)
			end

			local function meter()
				if not slot then
					return
				end

				local range = slot.max - slot.min
				local k = (range > 0) and (bd.value - slot.min) / range or 0

				worth.Text = tag(bd.value)

				anim(fill, live and glide or quick, {
					Size = UDim2.new(k, math.floor(6 * (1 - k) + 0.5), 1, 0),
				})
			end

			local function shade()
				for i = 1, #picks do
					local o = picks[i]
					local sel = bd.mode == o.name

					anim(o.lbl, quick, {
						TextTransparency = sel and 0 or (o.warm and 0.2 or 0.45),
						TextColor3 = sel and th.text or th.dim,
					})

					if sel and glider then
						anim(glider, soft, { Position = UDim2.new(0.5 * (o.slot - 1), 2, 0, 2) })
					end
				end
			end

			local function tint()
				shown.Text = bd.hunting and "..." or keyname(bd.key)

				anim(pill, soft, { BackgroundTransparency = bd.hunting and 0 or 0.12 })
				anim(ring, soft, { Transparency = bd.hunting and 0.22 or 0.62 })
				anim(beam, soft, { BackgroundTransparency = bd.hunting and 0.25 or 1 })
				anim(shown, soft, {
					TextTransparency = bd.key and 0.05 or 0.35,
					TextColor3 = bd.hunting and th.accent or (bd.key and th.text or th.dim),
				})
				anim(wipepip, soft, { ImageTransparency = bd.key and 0.25 or 0.7 })
			end

			local function post()
				if not bd.key then
					unperch(opt.id)

					return
				end

				perch(opt.id, {
					name = title,
					key = keyname(bd.key),
					art = opt.art,
					press = opt.press,
					worth = opt.show and opt.show() or nil,
					lit = opt.state and opt.state() or false,
				})
			end

			local function tall()
				return 34 + math.max(math.floor(asz(slab).Y + 0.5), 24)
			end

			local function place()
				local rp, rz = apos(root), asz(root)
				local pp, ps = apos(vue), asz(vue)
				local ap, as = apos(anchor), asz(anchor)
				local rightx = pp.X - rp.X + ps.X + 8
				local leftx = pp.X - rp.X - bd.w - 8
				local x = rightx

				if rightx + bd.w > rz.X - 8 then
					x = (leftx >= 8) and leftx or math.max(8, rz.X - 8 - bd.w)
				end

				local y = math.clamp(
					ap.Y - rp.Y + as.Y * 0.5 - bd.h * 0.5,
					8,
					math.max(8, rz.Y - bd.h - 8)
				)

				hull.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))

				if pit then
					pit.Position = hull.Position
				end
			end

			local function fit()
				bd.h = tall()

				hull.Size = UDim2.fromOffset(bd.w, bd.h)

				if pit then
					pit.Size = hull.Size
				end
			end

			local function slide()
				local from = hull.GroupTransparency
				local to = bd.on and 0 or 1

				flow(hull, bd.on and 0.34 or 0.26, bd.on and outq or inq, function(k)
					local a = from + (to - from) * k

					hull.GroupTransparency = a

					if pit then
						pit.BackgroundTransparency = a
						cast.Transparency = 0.35 + 0.65 * a
					end

					if k >= 1 then
						hull.Visible = bd.on

						if pit then
							pit.Visible = bd.on
						end
					end
				end)
			end

			local track = nil

			local function untrack()
				if track then
					track:Disconnect()
					track = nil
				end
			end

			local function shut()
				bd:setopen(false)
			end

			local function follow()
				if locks > 0 then
					place()

					return
				end

				if not win.open or not pg.Visible or not anchor.Visible then
					bd:setopen(false)

					return
				end

				local vp, vs = vue.AbsolutePosition, vue.AbsoluteSize
				local hp, hs = keep.AbsolutePosition, keep.AbsoluteSize
				local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
				local mid = ap.Y + as.Y * 0.5

				if mid < vp.Y or mid > vp.Y + vs.Y or mid < hp.Y or mid > hp.Y + hs.Y then
					bd:setopen(false)

					return
				end

				place()
			end

			function bd:setopen(v)
				v = v and true or false

				if bd.on == v then
					return
				end

				bd.on = v

				if v then
					sink()
					hush(bd)
					fit()

					veil.Visible = true
					hull.Visible = true

					if pit then
						pit.Visible = true
					end

					place()

					sky = shut
					skyzone = hull

					untrack()

					track = rs.RenderStepped:Connect(follow)
				else
					untrack()

					veil.Visible = false

					if bd.hunting then
						bd.hunting = false

						capture(nil)
						tint()
					end

					if sky == shut then
						sky = nil
						skyzone = nil
					end
				end

				slide()
			end

			local flick = 0

			function bd:flip()
				local now = os.clock()

				if now - flick < 0.2 then
					return false
				end

				flick = now

				if bd.on and (inside(hull, 2) or (pit and inside(pit, 2))) then
					return false
				end

				bd:setopen(not bd.on)

				return true
			end

			local function shed()
				if overkeys() then
					return
				end

				flick = os.clock()

				bd:setopen(false)
			end

			conn(veil.MouseButton1Click, shed)
			conn(veil.MouseButton2Click, shed)

			function bd:setkey(v)
				local k = v

				if type(k) == "string" then
					k = select(2, pcall(function()
						return Enum.KeyCode[v]
					end))
				end

				if typeof(k) ~= "EnumItem" or k == Enum.KeyCode.Unknown then
					k = nil
				end

				if bd.key == k then
					return
				end

				if bd.live then
					bd.live = false

					opt.fire(false)
				end

				bd.key = k

				tint()
				post()
			end

			function bd:setmode(m)
				if m ~= "toggle" and m ~= "hold" then
					return
				end

				if bd.mode == m then
					return
				end

				if bd.live then
					bd.live = false

					opt.fire(false)
				end

				bd.mode = m

				shade()
			end

			function bd:setvalue(v)
				if not slot then
					return
				end

				v = snap(tonumber(v) or slot.min)

				if bd.value == v then
					return
				end

				bd.value = v

				meter()

				if bd.key then
					post()
				end
			end

			function bd:sync(v)
				bd.live = v and true or false
			end

			function bd:lit(v)
				relight(opt.id, v)
			end

			bd.fire = opt.fire

			local function halt()
				bd.hunting = false

				tint()
			end

			conn(hit.MouseButton1Click, function()
				if bd.hunting then
					capture(nil)
					halt()

					return
				end

				bd.hunting = true

				tint()

				visualsui:chime("flip")

				capture(function(k)
					halt()

					if k then
						bd:setkey(k)

						visualsui:chime("tap")
					end
				end, halt)
			end)

			conn(wipe.MouseButton1Click, function()
				if bd.hunting then
					capture(nil)
					halt()
				end

				if not bd.key then
					return
				end

				bd:setkey(nil)

				wipepip.ImageColor3 = th.accent

				anim(wipepip, soft, { ImageColor3 = th.dim })

				visualsui:chime("off")
			end)

			conn(wipe.MouseEnter, function()
				anim(wipe, soft, { BackgroundTransparency = 0.4 })
				anim(wipepip, soft, { ImageTransparency = 0, ImageColor3 = th.text })
			end)

			conn(wipe.MouseLeave, function()
				anim(wipe, soft, { BackgroundTransparency = 1 })
				anim(wipepip, soft, {
					ImageTransparency = bd.key and 0.25 or 0.7,
					ImageColor3 = th.dim,
				})
			end)

			for i = 1, #picks do
				local o = picks[i]

				conn(o.btn.MouseEnter, function()
					o.warm = true

					shade()
				end)

				conn(o.btn.MouseLeave, function()
					o.warm = false

					shade()
				end)

				conn(o.btn.MouseButton1Click, function()
					bd:setmode(o.name)

					visualsui:chime("tap")
				end)
			end

			shade()

			if slot then
				local dragLocked = false
				local function finishDrag()
					live = false
					if dragLocked then dragLocked = false; latch(-1) end
				end
				conn(grab.Destroying, finishDrag)
				conn(grab.InputBegan, function(i)
					if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
						return
					end

					if live then
						return
					end

					live = true
					dragLocked = true

					latch(1)

					local ok, err = pcall(function()
					visualsui:chime("tap")
					while live and visualsui.alive and grab.Parent and i.UserInputState ~= Enum.UserInputState.End and i.UserInputState ~= Enum.UserInputState.Cancel do
						local p, s = dial.AbsolutePosition, dial.AbsoluteSize

						if s.X > 0 then
							bd:setvalue(slot.min + (slot.max - slot.min) * math.clamp((pointer(i).X - p.X) / s.X, 0, 1))
						end

						task.wait()
					end

					end)
					finishDrag()
					if not ok then warn("[visuals] slider drag: " .. tostring(err)) end
					meter()
				end)

				conn(grab.InputEnded, function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
						finishDrag()
					end
				end)

				conn(uis.InputEnded, function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
						finishDrag()
					end
				end)

				bd.value = snap(bd.value)

				meter()
			end

			conn(slab:GetPropertyChangedSignal("AbsoluteSize"), function()
				if bd.on then
					fit()
					place()
				end
			end)

			conn(uis.InputBegan, function(i)
				if not bd.on or locks > 0 or overkeys() then
					return
				end

				if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
					return
				end

				if inside(hull, 2) or (pit and inside(pit, 2)) then
					return
				end

				task.defer(function()
					if bd.on then
						bd:setopen(false)
					end
				end)
			end)

			conn(uis.InputBegan, function(i, typing)
				if typing or visualsui.capturing or not bd.key or not visualsui.alive then
					return
				end

				if i.UserInputType ~= Enum.UserInputType.Keyboard or i.KeyCode ~= bd.key then
					return
				end

				if not opt.mode then
					opt.fire(true)

					return
				end

				if bd.mode == "hold" then
					if bd.live then
						return
					end

					bd.live = true

					opt.fire(true)
				else
					bd.live = not bd.live

					opt.fire(bd.live)
				end
			end)

			conn(uis.InputEnded, function(i)
				if bd.mode ~= "hold" or not bd.key or not bd.live then
					return
				end

				if i.UserInputType ~= Enum.UserInputType.Keyboard or i.KeyCode ~= bd.key then
					return
				end

				bd.live = false

				opt.fire(false)
			end)

			tint()

			table.insert(hive, bd)

			visualsui:hook(opt.id .. "|bind", "key", function()
				return bd.key and bd.key.Name or nil
			end, function(v)
				bd:setkey(v)
			end)

			if opt.mode then
				visualsui:hook(opt.id .. "|bindmode", "list", function()
					return bd.mode
				end, function(v)
					bd:setmode(v)
				end, {validate=function(v) return v == "toggle" or v == "hold" end})
			end

			if slot then
				visualsui:hook(opt.id .. "|bindvalue", "number", function()
					return bd.value
				end, function(v)
					bd:setvalue(v)
				end, {min=slot.min, max=slot.max})
			end

			return bd
		end

		function api:section(cfg)
			cfg = params(cfg, {
				name = "section",
				side = "left",
			})

			local col = lane(cfg.side)
			local panel, rec = crate(col)
			local seek = { slot = rec, name = cfg.name, rows = {} }
			local base = trail .. "|" .. cfg.name

			table.insert(cards, seek)

			new("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0),
			}, panel)

			local top = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundColor3 = th.head,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				ZIndex = 5,
			}, panel)

			round(top, 7)

			new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 8),
				BackgroundColor3 = th.head,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, top)

			new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -38, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.name,
				TextColor3 = th.text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
			}, top)

			local caret = new("ImageLabel", {
				Name = rnd(),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -9, 0.5, 0),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				Image = icon("chevron-down"),
				ImageColor3 = th.dim,
				ImageTransparency = 0.35,
				Rotation = 180,
				ZIndex = 6,
			}, top)

			local grab = new("ImageButton", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				ZIndex = 7,
			}, top)

			local rule = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = th.accent,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				LayoutOrder = 2,
				ZIndex = 6,
			}, panel)

			fade(rule, 0, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.2),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.88, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			})

			local hold = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = 3,
				ZIndex = 5,
			}, panel)

			local items = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ZIndex = 5,
			}, hold)

			new("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 1),
			}, items)

			new("UIPadding", {
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
			}, items)

			local sec = { panel = panel, items = items, n = 0, open = true }

			conn(items:GetPropertyChangedSignal("AbsoluteSize"), function()
				if sec.open and not sec.glide then
					hold.Size = UDim2.new(1, 0, 0, asz(items).Y)
				end
			end)

			function sec.refit()
				local h0 = hold.Size.Y.Offset

				sec.glide = true

				task.defer(function()
					local h1 = sec.open and asz(items).Y or 0

					flow(hold, 0.32, (h1 >= h0) and outq or inq, function(k)
						hold.Size = UDim2.new(1, 0, 0, math.floor(h0 + (h1 - h0) * k + 0.5))

						if k >= 1 then
							sec.glide = false
							hold.Size = UDim2.new(1, 0, 0, sec.open and asz(items).Y or 0)
						end
					end)
				end)
			end

			function sec:setopen(v)
				sec.open = v and true or false

				local r0, r1 = caret.Rotation, sec.open and 180 or 0

				flow(caret, 0.34, outq, function(k)
					caret.Rotation = r0 + (r1 - r0) * k
				end)

				sec.refit()
			end

			seek.fit = sec.refit

			seek.gate = function(v)
				if v == nil then
					if seek.kept ~= nil then
						local back = seek.kept

						seek.kept = nil

						if sec.open ~= back then
							sec:setopen(back)
						end
					end

					return
				end

				if v and not sec.open then
					if seek.kept == nil then
						seek.kept = false
					end

					sec:setopen(true)
				end
			end

			conn(grab.MouseButton1Click, function()
				sec:setopen(not sec.open)

				visualsui:chime("flip")
			end)

			conn(grab.MouseEnter, function()
				anim(caret, soft, { ImageTransparency = 0.1 })
			end)

			conn(grab.MouseLeave, function()
				anim(caret, soft, { ImageTransparency = 0.35 })
			end)

			local host = { frame = items, va = col.frame, vb = hold }
			local kits = { "toggle", "slider", "keybind", "dropdown", "combo", "color", "button", "label" }

			local function branch(nest, va, vb)
				local sub = {}

				for _, k in next, kits do
					sub[k] = function(_, cfg)
						local pf, pa, pb = host.frame, host.va, host.vb

						host.frame, host.va, host.vb = nest, va, vb

						local ok, res = pcall(sec[k], sec, cfg)

						host.frame, host.va, host.vb = pf, pa, pb

						if not ok then
							error(res, 2)
						end

						table.remove(seek.rows)

						return res
					end
				end

				return sub
			end

			local function bloom(anchor, title, vue, keep)
				local pod = { on = false, w = 0, h = 0 }

				local veil = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					Visible = false,
					ZIndex = 22,
				}, root)

				local pit = native and new("Frame", {
					Name = rnd(),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = th.panel,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 23,
				}, root) or nil

				local cast = pit and new("UIShadow", {
					Color = th.bg,
					BlurRadius = UDim.new(0, 14),
					Offset = UDim2.fromOffset(0, 4),
					Spread = UDim2.fromOffset(-2, -2),
					Transparency = 1,
					ZIndex = -1,
				}, pit) or nil

				if pit then
					round(pit, 7)
				end

				local husk = new("CanvasGroup", {
					Name = rnd(),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = th.panel,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					GroupTransparency = 1,
					Visible = false,
					ZIndex = 24,
				}, root)

				round(husk, 7)

				new("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 178, 190)),
					}),
				}, husk)

				local brim = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 26,
				}, husk)

				round(brim, 7)

				new("UIStroke", { Color = th.line, Transparency = 0.6 }, brim)

				local pane = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 24,
				}, husk)

				local cap = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 30),
					BackgroundColor3 = th.head,
					BorderSizePixel = 0,
					ZIndex = 24,
				}, pane)

				round(cap, 7)

				new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 8),
					BackgroundColor3 = th.head,
					BorderSizePixel = 0,
					ZIndex = 24,
				}, cap)

				new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 10, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					Image = icon("sliders-horizontal"),
					ImageColor3 = th.dim,
					ImageTransparency = 0.3,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 25,
				}, cap)

				new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(28, 0),
					Size = UDim2.new(1, -36, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = title,
					TextColor3 = th.text,
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 25,
				}, cap)

				local rule = new("Frame", {
					Name = rnd(),
					Position = UDim2.fromOffset(0, 30),
					Size = UDim2.new(1, 0, 0, 2),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					ZIndex = 25,
				}, pane)

				fade(rule, 0, {
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.12, 0.2),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.88, 0.2),
					NumberSequenceKeypoint.new(1, 1),
				})

				local roll = new("ScrollingFrame", {
					Name = rnd(),
					-- Active: a popup list takes the finger itself; inactive, the drag
					-- fell through to the page under it and the whole tab scrolled
					Active = true,
					Position = UDim2.fromOffset(0, 32),
					Size = UDim2.new(1, 0, 1, -32),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					CanvasSize = UDim2.new(),
					ScrollBarThickness = 0,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ZIndex = 24,
				}, pane)

				local slab = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 24,
				}, roll)

				new("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 1),
				}, slab)

				new("UIPadding", {
					PaddingTop = UDim.new(0, 6),
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 5),
					PaddingRight = UDim.new(0, 5),
				}, slab)

				local function gauge()
					local rz = asz(root)
					local wide = math.floor(asz(vue).X + 0.5)

					return math.clamp(wide, 160, math.max(math.floor(rz.X) - 24, 160))
				end

				local function tall()
					local rz = asz(root)
					local body = math.max(math.floor(asz(slab).Y + 0.5), 26)

					return math.clamp(32 + body, 64, math.max(math.floor(rz.Y) - 24, 64))
				end

				local function place()
					local rp, rz = apos(root), asz(root)
					local pp, ps = apos(vue), asz(vue)
					local ap, as = apos(anchor), asz(anchor)
					local rightx = pp.X - rp.X + ps.X + 8
					local leftx = pp.X - rp.X - pod.w - 8
					local x = rightx

					if rightx + pod.w > rz.X - 8 then
						x = (leftx >= 8) and leftx or math.max(8, rz.X - 8 - pod.w)
					end

					local y = math.clamp(
						ap.Y - rp.Y + as.Y * 0.5 - pod.h * 0.5,
						8,
						math.max(8, rz.Y - pod.h - 8)
					)

					husk.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))

					if pit then
						pit.Position = husk.Position
					end
				end

				local function slide()
					local from = husk.GroupTransparency
					local to = pod.on and 0 or 1

					flow(husk, pod.on and 0.34 or 0.26, pod.on and outq or inq, function(k)
						local a = from + (to - from) * k

						husk.GroupTransparency = a

						if pit then
							pit.BackgroundTransparency = a
							cast.Transparency = 0.4 + 0.6 * a
						end

						if k >= 1 then
							husk.Visible = pod.on

							if pit then
								pit.Visible = pod.on
							end
						end
					end)
				end

				local function fit()
					pod.w = gauge()
					pod.h = tall()

					husk.Size = UDim2.fromOffset(pod.w, pod.h)

					if pit then
						pit.Size = husk.Size
					end
				end

				local track = nil

				local function untrack()
					if track then
						track:Disconnect()
						track = nil
					end
				end

				local function follow()
					if locks > 0 then
						place()

						return
					end

					if not win.open or not pg.Visible or not anchor.Visible then
						pod:setopen(false)

						return
					end

					local vp, vs = vue.AbsolutePosition, vue.AbsoluteSize
					local hp, hs = keep.AbsolutePosition, keep.AbsoluteSize
					local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
					local mid = ap.Y + as.Y * 0.5

					if mid < vp.Y or mid > vp.Y + vs.Y or mid < hp.Y or mid > hp.Y + hs.Y then
						pod:setopen(false)

						return
					end

					place()
				end

				function pod:setopen(v)
					v = v and true or false

					if pod.on == v then
						return
					end

					pod.on = v

					if v then
						fit()

						husk.Visible = true
						veil.Visible = true
						roll.CanvasPosition = Vector2.new()

						if pit then
							pit.Visible = true
						end

						place()
						untrack()
						maskadd(husk)

						track = rs.RenderStepped:Connect(follow)
					else
						untrack()
						sink()
						maskdel(husk)

						veil.Visible = false
					end

					slide()
				end

				conn(slab:GetPropertyChangedSignal("AbsoluteSize"), function()
					roll.CanvasSize = UDim2.fromOffset(0, math.floor(asz(slab).Y + 0.5))

					if pod.on then
						fit()
						place()
					end
				end)

				conn(veil.MouseButton1Click, function()
					if locks > 0 then
						return
					end

					pod:setopen(false)
				end)

				pod.frame = husk
				pod.body = slab
				pod.api = branch(slab, roll, roll)

				return pod
			end

			function sec:toggle(t)
				t = params(t, {
					name = "toggle",
					default = false,
					options = false,
					flag = nil,
					callback = nil,
				})

				sec.n += 1

				local nest, vue, keep = host.frame, host.va, host.vb

				local row = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				local box = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 5, 0.5, 0),
					Size = UDim2.fromOffset(16, 16),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, row)

				round(box, 4)

				local edge = new("UIStroke", { Color = th.line, Transparency = 0.2 }, box)

				local tick = new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(6, 6),
					BackgroundTransparency = 1,
					Image = icon("check"),
					ImageColor3 = th.bg,
					ImageTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, box)

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(29, 0),
					Size = UDim2.new(1, t.options and -60 or -35, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.name,
					TextColor3 = th.dim,
					TextSize = 13,
					TextTransparency = 0.35,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
				}, row)

				local btn = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 8,
				}, row)

				local grip = new("ImageButton", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 2, 0.5, 0),
					Size = UDim2.fromOffset(22, 22),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 9,
				}, row)

				local dots = t.options and new("ImageButton", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -5, 0.5, 0),
					Size = UDim2.fromOffset(21, 21),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Image = icon("ellipsis"),
					ImageColor3 = th.dim,
					ImageTransparency = 0.35,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 10,
				}, row) or nil

				if dots then
					round(dots, 6)
				end

				table.insert(seek.rows, { row = row, name = t.name })

				local item = { row = row, on = false }
				local warm = false

				if dots then
					local pod = bloom(row, t.name, vue, keep)

					item.pod = pod
					item.options = pod.api

					function item:setoptions(v)
						pod:setopen(v)
					end

					conn(dots.MouseButton1Click, function()
						pod:setopen(not pod.on)

						visualsui:chime("flip")
					end)

					conn(dots.MouseEnter, function()
						anim(dots, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.45 })
					end)

					conn(dots.MouseLeave, function()
						anim(dots, soft, { ImageTransparency = 0.35, ImageColor3 = th.dim, BackgroundTransparency = 1 })
					end)
				end

				local function paint()
					anim(box, soft, { BackgroundTransparency = item.on and 0.05 or (warm and 0.88 or 1) })
					anim(edge, soft, { Transparency = item.on and 1 or (warm and 0.05 or 0.2) })
					anim(tick, soft, {
						ImageTransparency = item.on and 0 or 1,
						Size = UDim2.fromOffset(item.on and 12 or 6, item.on and 12 or 6),
					})
					anim(lbl, soft, {
						TextTransparency = item.on and 0 or 0.35,
						TextColor3 = item.on and th.text or th.dim,
					})
				end

				function item:set(v, quiet)
					v = v and true or false

					if item.on == v and not visualsui.configApplying then
						return
					end

					item.on = v
					paint()

					if item.bind then
						item.bind:sync(v)
						item.bind:lit(v)
					end

					if not quiet then
						visualsui:chime(v and "on" or "off")

						if t.callback then
							callback(t.callback, v)
						end
					end
				end

				function item:get()
					return item.on
				end

				conn(btn.MouseButton1Click, function()
					item:set(not item.on)
				end)

				conn(grip.MouseButton1Click, function()
					item:set(not item.on)
				end)

				conn(grip.MouseEnter, function()
					warm = true
					paint()
				end)

				conn(grip.MouseLeave, function()
					warm = false
					paint()
				end)

				if t.default then
					item.on = true
					paint()
				end

				local id = t.flag or (base .. "|" .. t.name)

				local bind = bindpod(row, t.name, vue, keep, {
					id = id,
					art = "toggle-right",
					mode = true,
					fire = function(v)
						item:set(v)
					end,
					press = function()
						item:set(not item.on)
					end,
					state = function()
						return item.on
					end,
				})

				item.bind = bind

				bind:lit(item.on)

				conn(btn.MouseButton2Click, function()
					if not bind:flip() then
						return
					end

					visualsui:chime("flip")
				end)

				conn(grip.MouseButton2Click, function()
					if not bind:flip() then
						return
					end

					visualsui:chime("flip")
				end)

				visualsui:hook(id, "toggle", function()
					return item.on
				end, function(v)
					item:set(v == true or v == "true" or v == 1)
				end)

				return item
			end

			function sec:slider(t)
				t = params(t, {
					name = "slider",
					min = 0,
					max = 100,
					default = nil,
					step = 1,
					suffix = "",
					flag = nil,
					callback = nil,
				})

				sec.n += 1

				local nest, vue, keep = host.frame, host.va, host.vb
				local step = math.max(tonumber(t.step) or 1, 0)
				local dec = (step > 0 and step < 1) and #(string.match(tostring(step), "%.(%d+)") or "") or 0

				local row = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 1),
					Size = UDim2.new(1, -74, 0, 16),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.name,
					TextColor3 = th.dim,
					TextSize = 13,
					TextTransparency = 0.35,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
				}, row)

				local val = new("TextLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -5, 0, 1),
					Size = UDim2.fromOffset(64, 16),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "",
					TextColor3 = th.text,
					TextSize = 12,
					TextTransparency = 0.2,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 6,
				}, row)

				local track = new("Frame", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 22),
					Size = UDim2.new(1, -10, 0, 6),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, row)

				new("UICorner", { CornerRadius = UDim.new(1, 0) }, track)

				local fill = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(0, 6, 1, 0),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 0.1,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, track)

				new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

				local grab = new("Frame", {
					Name = rnd(),
					Active = true,
					Position = UDim2.fromOffset(0, 15),
					Size = UDim2.new(1, 0, 0, 17),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 8,
				}, row)

				local item = { row = row, value = t.min }
				local warm, live, finger, watch = false, false, nil, nil

				table.insert(seek.rows, { row = row, name = t.name })

				local function tag(v)
					if dec > 0 then
						return string.format("%." .. dec .. "f", v) .. t.suffix
					end

					return string.format("%d", math.floor(v + 0.5)) .. t.suffix
				end

				local function snap(v)
					v = math.clamp(v, t.min, t.max)

					if step > 0 then
						v = t.min + math.floor((v - t.min) / step + 0.5) * step
					end

					if dec > 0 then
						v = tonumber(string.format("%." .. dec .. "f", v)) or v
					end

					return math.clamp(v, t.min, t.max)
				end

				local function span(k)
					return UDim2.new(k, math.floor(6 * (1 - k) + 0.5), 1, 0)
				end

				local function paint()
					local range = t.max - t.min
					local k = (range > 0) and (item.value - t.min) / range or 0

					val.Text = tag(item.value)

					anim(fill, live and glide or quick, { Size = span(k) })
				end

				local function glow()
					anim(track, soft, { BackgroundTransparency = (live or warm) and 0 or 0.12 })
					anim(fill, soft, { BackgroundTransparency = live and 0 or (warm and 0.04 or 0.1) })
					anim(lbl, soft, { TextTransparency = (live or warm) and 0.1 or 0.35 })
					anim(val, soft, { TextTransparency = (live or warm) and 0 or 0.2 })
				end

				function item:set(v, quiet)
					v = snap(tonumber(v) or t.min)

					if item.value == v and not visualsui.configApplying then
						return
					end

					item.value = v

					paint()

					if not quiet and t.callback then
						callback(t.callback, v)
					end
				end

				function item:get()
					return item.value
				end

				local function positionX(input)
					if input and input.Position then
						return input.Position.X
					end

					return uis:GetMouseLocation().X
				end

				local function reach(x)
					local p, s = track.AbsolutePosition, track.AbsoluteSize

					if s.X <= 0 then
						return item.value
					end

					return t.min + (t.max - t.min) * math.clamp((x - p.X) / s.X, 0, 1)
				end

				local function finishDrag()
					if watch then
						watch:Disconnect()
						watch = nil
					end

					if not live then return end

					live = false
					finger = nil
					vue.ScrollingEnabled = true
					latch(-1)
					paint()
					glow()
				end

				conn(grab.InputBegan, function(i)
					if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
						return
					end

					if live then
						return
					end

					live = true
					finger = i.UserInputType == Enum.UserInputType.Touch and i or nil

					if watch then watch:Disconnect() end

					watch = rs.Heartbeat:Connect(function()
						local down

						if finger then
							down = finger.UserInputState == Enum.UserInputState.Begin
								or finger.UserInputState == Enum.UserInputState.Change
						else
							down = uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
						end

						if not down then
							finishDrag()
						end
					end)

					latch(1)
					glow()

					vue.ScrollingEnabled = false

					visualsui:chime("tap")
					item:set(reach(positionX(i)))
				end)

				-- only the finger that took hold moves it; the joystick thumb
				-- used to drag the value along
				local function ours(i)
					if finger then
						return i == finger
					end

					return i.UserInputType == Enum.UserInputType.MouseButton1
				end

				conn(grab.InputEnded, function(i)
					if ours(i) then
						finishDrag()
					end
				end)

				conn(uis.InputChanged, function(i)
					if not live then return end

					if finger then
						if i ~= finger then return end
					elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
						return
					end

					item:set(reach(positionX(i)))
				end)

				conn(uis.InputEnded, function(i)
					if ours(i) then
						finishDrag()
					end
				end)

				conn(row.MouseEnter, function()
					warm = true

					glow()
				end)

				conn(row.MouseLeave, function()
					warm = false

					glow()
				end)

				item.value = snap(tonumber(t.default) or t.min)

				paint()

				local id = t.flag or (base .. "|" .. t.name)
				local kept = nil
				local bind

				bind = bindpod(row, t.name, vue, keep, {
					id = id,
					art = "sliders-horizontal",
					mode = true,
					value = {
						min = t.min,
						max = t.max,
						step = step,
						dec = dec,
						suffix = t.suffix,
						default = item.value,
					},
					show = function()
						return tag(bind.value)
					end,
					fire = function(v)
						if v then
							if kept == nil then
								kept = item.value
							end

							item:set(bind.value)
						elseif kept ~= nil then
							item:set(kept)

							kept = nil
						end

						bind:lit(kept ~= nil)
					end,
					press = function()
						bind.live = not bind.live

						bind.fire(bind.live)
					end,
					state = function()
						return kept ~= nil
					end,
				})

				item.bind = bind

				local snoop = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 15),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 7,
				}, row)

				local function pop()
					if not bind:flip() then
						return
					end

					visualsui:chime("flip")
				end

				conn(snoop.MouseButton2Click, pop)

				conn(grab.InputBegan, function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton2 then
						pop()
					end
				end)

				visualsui:hook(id, "number", function()
					return item.value
				end, function(v)
					item:set(v)
				end, {min=t.min, max=t.max})

				return item
			end

			function sec:keybind(t)
				t = params(t, {
					name = "keybind",
					default = nil,
					flag = nil,
					callback = nil,
				})

				sec.n += 1

				local nest = host.frame

				local row = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 0),
					Size = UDim2.new(0.56, -8, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.name,
					TextColor3 = th.dim,
					TextSize = 13,
					TextTransparency = 0.35,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
				}, row)

				local pill = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -5, 0.5, 0),
					Size = UDim2.new(0.42, -5, 0, 21),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 6,
				}, row)

				round(pill, 6)

				local ring = new("UIStroke", { Color = th.line, Transparency = 0.62 }, pill)

				local nib = new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 5, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					Image = icon("keyboard"),
					ImageColor3 = th.dim,
					ImageTransparency = 0.3,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, pill)

				local slit = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0, 22, 0.5, 0),
					Size = UDim2.new(0, 1, 0, 13),
					BackgroundColor3 = th.line,
					BackgroundTransparency = 0.35,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, pill)

				fade(slit, 90, {
					NumberSequenceKeypoint.new(0, 0.85),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 0.85),
				})

				local val = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(28, 0),
					Size = UDim2.new(1, -33, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "None",
					TextColor3 = th.text,
					TextSize = 12,
					TextTransparency = 0.1,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 7,
				}, pill)

				local beam = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 8,
				}, pill)

				fade(beam, 0, {
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1),
				})

				local tap = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 9,
				}, row)

				local pin = { row = row, key = nil, live = false }
				local warm = false

				table.insert(seek.rows, { row = row, name = t.name })

				local function show()
					val.Text = pin.live and "..." or keyname(pin.key)
				end

				local function paint()
					anim(pill, soft, { BackgroundTransparency = pin.live and 0 or (warm and 0.04 or 0.12) })
					anim(ring, soft, { Transparency = pin.live and 0.22 or (warm and 0.45 or 0.62) })
					anim(beam, soft, { BackgroundTransparency = pin.live and 0.25 or 1 })
					anim(slit, soft, { BackgroundTransparency = pin.live and 0.1 or 0.35 })
					anim(val, soft, {
						TextTransparency = pin.live and 0 or 0.1,
						TextColor3 = pin.live and th.accent or th.text,
					})
					anim(nib, soft, {
						ImageTransparency = pin.live and 0 or (warm and 0.1 or 0.3),
						ImageColor3 = pin.live and th.accent or th.dim,
					})
					anim(lbl, soft, { TextTransparency = (pin.live or warm) and 0.1 or 0.35 })
				end

				function pin:set(v, quiet)
					local k = v

					if type(k) == "string" then
						k = select(2, pcall(function()
							return Enum.KeyCode[v]
						end))
					end

					if typeof(k) ~= "EnumItem" or k == pin.key then
						return
					end

					pin.key = k

					show()

					if not quiet and t.callback then
						callback(t.callback, k.Name)
					end
				end

				function pin:get()
					return pin.key and pin.key.Name or nil
				end

				local function halt()
					pin.live = false

					show()
					paint()
				end

				conn(tap.MouseButton1Click, function()
					if pin.live then
						capture(nil)

						halt()

						return
					end

					pin.live = true

					show()
					paint()

					visualsui:chime("flip")

					capture(function(k)
						halt()

						if k then
							pin:set(k)

							visualsui:chime("tap")
						end
					end, halt)
				end)

				conn(tap.MouseEnter, function()
					warm = true

					paint()
				end)

				conn(tap.MouseLeave, function()
					warm = false

					paint()
				end)

				pin:set(t.default)

				show()
				paint()

				visualsui:hook(t.flag or (base .. "|" .. t.name), "key", function()
					return pin:get()
				end, function(v)
					pin:set(v)
				end)

				return pin
			end

			function sec:dropdown(t)
				t = params(t, {
					name = "dropdown",
					list = {},
					default = nil,
					flag = nil,
					callback = nil,
				})

				sec.n += 1

				local nest = host.frame

				local wrap = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				local hood = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 5,
				}, wrap)

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 0),
					Size = UDim2.new(0.44, -8, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.name,
					TextColor3 = th.dim,
					TextSize = 13,
					TextTransparency = 0.35,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
				}, hood)

				local pill = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -5, 0.5, 0),
					Size = UDim2.new(0.56, -5, 0, 21),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, hood)

				round(pill, 6)

				local ring = new("UIStroke", { Color = th.line, Transparency = 0.62 }, pill)

				local val = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(9, 0),
					Size = UDim2.new(1, -27, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "",
					TextColor3 = th.text,
					TextSize = 12,
					TextTransparency = 0.1,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 7,
				}, pill)

				local caret = new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(11, 11),
					BackgroundTransparency = 1,
					Image = icon("chevron-down"),
					ImageColor3 = th.dim,
					ImageTransparency = 0.3,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, pill)

				local tap = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 9,
				}, hood)

				local cage = new("Frame", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 28),
					Size = UDim2.new(1, -10, 0, 0),
					BackgroundColor3 = th.bg,
					BackgroundTransparency = 0.28,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 6,
				}, wrap)

				round(cage, 6)

				new("UIStroke", { Color = th.line, Transparency = 0.74 }, cage)

				local crop = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, cage)

				new("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 1),
				}, crop)

				new("UIPadding", {
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 4),
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 4),
				}, crop)

				local drop = { row = wrap, on = false, pick = nil, leaf = {} }

				table.insert(seek.rows, { row = wrap, name = t.name })

				local function shade(o)
					local sel = drop.pick == o.name

					anim(o.tint, quick, { BackgroundTransparency = sel and 0.12 or (o.warm and 0.5 or 1) })
					anim(o.dot, quick, {
						BackgroundTransparency = sel and 0.05 or 1,
						Size = UDim2.fromOffset(sel and 7 or 4, sel and 7 or 4),
					})
					anim(o.lbl, quick, {
						TextTransparency = sel and 0 or (o.warm and 0.18 or 0.45),
						TextColor3 = sel and th.text or th.dim,
					})
				end

				local function slide()
					local h0 = cage.Size.Y.Offset
					local h1 = drop.on and (asz(crop).Y) or 0
					local w0 = wrap.Size.Y.Offset
					local w1 = 26 + (drop.on and (h1 + 6) or 0)
					local r0 = caret.Rotation
					local r1 = drop.on and 180 or 0

					flow(cage, 0.3, drop.on and outq or inq, function(k)
						cage.Size = UDim2.new(1, -10, 0, math.floor(h0 + (h1 - h0) * k + 0.5))
						wrap.Size = UDim2.new(1, 0, 0, math.floor(w0 + (w1 - w0) * k + 0.5))
					end)

					flow(caret, 0.3, outq, function(k)
						caret.Rotation = r0 + (r1 - r0) * k
					end)

					anim(ring, soft, { Transparency = drop.on and 0.38 or 0.62 })
				end

				function drop:setopen(v)
					drop.on = v and true or false

					slide()
				end

				function drop:set(v, quiet)
					if type(v) ~= "string" or (v == drop.pick and not visualsui.configApplying) then
						return
					end

					if not table.find(t.list, v) then
						return
					end

					drop.pick = v
					val.Text = v

					for _, o in next, drop.leaf do
						shade(o)
					end

					if not quiet and t.callback then
						callback(t.callback, v)
					end
				end

				function drop:get()
					return drop.pick
				end

				for i, name in next, t.list do
					local o = { name = name, warm = false }

					o.head = new("Frame", {
						Name = rnd(),
						Size = UDim2.new(1, 0, 0, 21),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = i,
						ZIndex = 6,
					}, crop)

					o.tint = new("Frame", {
						Name = rnd(),
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = th.panel,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ZIndex = 6,
					}, o.head)

					round(o.tint, 5)

					fade(o.tint, 0, {
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.7, 0.25),
						NumberSequenceKeypoint.new(1, 0.55),
					})

					o.dot = new("Frame", {
						Name = rnd(),
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 8, 0.5, 0),
						Size = UDim2.fromOffset(4, 4),
						BackgroundColor3 = th.accent,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ZIndex = 7,
					}, o.head)

					new("UICorner", { CornerRadius = UDim.new(1, 0) }, o.dot)

					o.lbl = new("TextLabel", {
						Name = rnd(),
						Position = UDim2.fromOffset(22, 0),
						Size = UDim2.new(1, -30, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = name,
						TextColor3 = th.dim,
						TextSize = 12,
						TextTransparency = 0.45,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 7,
					}, o.head)

					o.btn = new("ImageButton", {
						Name = rnd(),
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						ImageTransparency = 1,
						ZIndex = 8,
					}, o.head)

					conn(o.btn.MouseEnter, function()
						o.warm = true

						shade(o)
					end)

					conn(o.btn.MouseLeave, function()
						o.warm = false

						shade(o)
					end)

					conn(o.btn.MouseButton1Click, function()
						drop:set(o.name)
						drop:setopen(false)

						visualsui:chime("tap")
					end)

					drop.leaf[i] = o
				end

				conn(tap.MouseButton1Click, function()
					drop:setopen(not drop.on)

					visualsui:chime("flip")
				end)

				conn(tap.MouseEnter, function()
					anim(lbl, soft, { TextTransparency = 0.1 })
					anim(caret, soft, { ImageTransparency = 0.05 })
					anim(pill, soft, { BackgroundTransparency = 0 })
				end)

				conn(tap.MouseLeave, function()
					anim(lbl, soft, { TextTransparency = 0.35 })
					anim(caret, soft, { ImageTransparency = 0.3 })
					anim(pill, soft, { BackgroundTransparency = 0.12 })
				end)

				drop:set(t.default or t.list[1])

				visualsui:hook(t.flag or (base .. "|" .. t.name), "list", function()
					return drop.pick
				end, function(v)
					drop:set(v)
				end, {validate=function(v) return table.find(t.list, v) ~= nil end})

				return drop
			end

			function sec:combo(t)
				t = params(t, {
					name = "combo",
					list = {},
					default = nil,
					max = 8,
					multi = false,
					flag = nil,
					callback = nil,
				})

				sec.n += 1

				local nest, vue, keep = host.frame, host.va, host.vb
				local pitch = 27
				local cap = math.max(math.floor(tonumber(t.max) or 8), 1)

				local row = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 0),
					Size = UDim2.new(0.42, -8, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.name,
					TextColor3 = th.dim,
					TextSize = 13,
					TextTransparency = 0.35,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
				}, row)

				local pill = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -5, 0.5, 0),
					Size = UDim2.new(0.58, -5, 0, 22),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 6,
				}, row)

				round(pill, 6)

				local ring = new("UIStroke", { Color = th.line, Transparency = 0.62 }, pill)

				local val = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(9, 0),
					Size = UDim2.new(1, -28, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "",
					TextColor3 = th.text,
					TextSize = 12,
					TextTransparency = 0.1,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 7,
				}, pill)

				local beam = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 9,
				}, pill)

				fade(beam, 0, {
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1),
				})

				local caret = new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -7, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					Image = icon("chevron-down"),
					ImageColor3 = th.dim,
					ImageTransparency = 0.3,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, pill)

				local tap = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 10,
				}, pill)

				local veil = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					Visible = false,
					ZIndex = 29,
				}, root)

				local pit = native and new("Frame", {
					Name = rnd(),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = th.panel,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 30,
				}, root) or nil

				local cast = pit and new("UIShadow", {
					Color = th.bg,
					BlurRadius = UDim.new(0, 16),
					Offset = UDim2.fromOffset(0, 5),
					Spread = UDim2.fromOffset(-3, -3),
					Transparency = 1,
					ZIndex = -1,
				}, pit) or nil

				if pit then
					round(pit, 8)
				end

				local hull = new("CanvasGroup", {
					Name = rnd(),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = th.panel,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					GroupTransparency = 1,
					Visible = false,
					ZIndex = 31,
				}, root)

				round(hull, 8)

				new("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 178, 190)),
					}),
				}, hull)

				new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 1,
				}, hull)

				local brim = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 40,
				}, hull)

				round(brim, 8)

				new("UIStroke", { Color = th.line, Transparency = 0.6 }, brim)

				local roll = new("ScrollingFrame", {
					Name = rnd(),
					-- Active: a popup list takes the finger itself; inactive, the drag
					-- fell through to the page under it and the whole tab scrolled
					Active = true,
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					CanvasSize = UDim2.new(),
					ScrollBarThickness = 0,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ZIndex = 32,
				}, hull)

				local lay = new("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 2),
				}, roll)

				new("UIPadding", {
					PaddingTop = UDim.new(0, 6),
					PaddingBottom = UDim.new(0, 6),
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 6),
				}, roll)

				local drop = { row = row, on = false, pick = nil, tick = {}, leaf = {}, up = false, w = 0, h = 0 }
				local warm, cue = false, 0

				table.insert(seek.rows, { row = row, name = t.name })

				local function hot(name)
					if t.multi then
						return drop.tick[name] == true
					end

					return drop.pick == name
				end

				local function chosen()
					local out = {}

					for i = 1, #t.list do
						if drop.tick[t.list[i]] then
							table.insert(out, t.list[i])
						end
					end

					return out
				end

				local function shade(o, snap)
					local sel = hot(o.name)
					local aim = o.warm or drop.leaf[cue] == o
					local tw = snap and quick or soft

					anim(o.head, tw, { BackgroundTransparency = sel and 0.08 or (aim and 0.4 or 1) })
					anim(o.edge, tw, { Transparency = sel and 0.7 or 1 })
					anim(o.tint, tw, { BackgroundTransparency = sel and 0.86 or 1 })
					anim(o.bar, tw, {
						Size = UDim2.new(0, 3, 0, sel and 13 or 0),
						BackgroundTransparency = sel and 0.05 or 1,
					})
					anim(o.lbl, tw, {
						TextTransparency = sel and 0 or (aim and 0.15 or 0.45),
						TextColor3 = sel and th.text or th.dim,
					})

					if t.multi then
						anim(o.knob, tw, { BackgroundTransparency = sel and 0.05 or 1 })
						anim(o.pin, tw, { Transparency = sel and 1 or (aim and 0.05 or 0.3) })
						anim(o.nod, tw, {
							ImageTransparency = sel and 0 or 1,
							Size = UDim2.fromOffset(sel and 10 or 4, sel and 10 or 4),
						})
					else
						anim(o.mark, tw, {
							ImageTransparency = sel and 0 or 1,
							Size = UDim2.fromOffset(sel and 12 or 7, sel and 12 or 7),
						})
					end
				end

				local function show()
					if not t.multi then
						val.Text = drop.pick or "None"

						return
					end

					local out = chosen()

					val.Text = #out > 0 and table.concat(out, ", ") or "None"
				end

				local function paint()
					anim(pill, soft, { BackgroundTransparency = (drop.on or warm) and 0 or 0.12 })
					anim(ring, soft, { Transparency = drop.on and 0.3 or (warm and 0.45 or 0.62) })
					anim(beam, soft, { BackgroundTransparency = drop.on and 0.2 or 1 })
					anim(lbl, soft, { TextTransparency = (drop.on or warm) and 0.1 or 0.35 })
					anim(caret, soft, {
						ImageTransparency = (drop.on or warm) and 0.05 or 0.3,
						ImageColor3 = drop.on and th.text or th.dim,
					})
				end

				local function repaint()
					show()

					for i = 1, #drop.leaf do
						shade(drop.leaf[i], true)
					end
				end

				local function tallness()
					return math.clamp(#drop.leaf, 1, cap) * pitch + 10
				end

				local function wideness()
					local wide = 0

					for i = 1, #t.list do
						local ok, sz = pcall(function()
							return txs:GetTextSize(t.list[i], 12, Enum.Font.GothamBold, Vector2.new(4096, 24))
						end)

						if ok and sz then
							wide = math.max(wide, sz.X)
						end
					end

					return math.ceil(wide) + (t.multi and 56 or 52)
				end

				local function place()
					local rp, rz = apos(root), asz(root)
					local pp, ps = apos(pill), asz(pill)
					local x = pp.X - rp.X
					local y = drop.up and (pp.Y - rp.Y - 6) or (pp.Y - rp.Y + ps.Y + 6)

					if x + drop.w > rz.X - 8 then
						x = math.max(8, pp.X - rp.X + ps.X - drop.w)
					end

					hull.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))

					if pit then
						pit.Position = hull.Position
					end
				end

				local function refit()
					drop.h = tallness()

					hull.Size = UDim2.fromOffset(drop.w, drop.h)

					if pit then
						pit.Size = hull.Size
					end

					place()
				end

				local function slide()
					local from = hull.GroupTransparency
					local to = drop.on and 0 or 1
					local r0, r1 = caret.Rotation, drop.on and 180 or 0

					flow(hull, drop.on and 0.34 or 0.26, drop.on and outq or inq, function(k)
						local a = from + (to - from) * k

						hull.GroupTransparency = a

						if pit then
							pit.BackgroundTransparency = a
							cast.Transparency = 0.35 + 0.65 * a
						end

						if k >= 1 then
							hull.Visible = drop.on

							if pit then
								pit.Visible = drop.on
							end
						end
					end)

					flow(caret, 0.3, outq, function(k)
						caret.Rotation = r0 + (r1 - r0) * k
					end)
				end

				local function reveal(o)
					local view = roll.AbsoluteWindowSize.Y / sc
					local full = acs(lay).Y + 12
					local idx = table.find(drop.leaf, o)

					if not idx or view <= 0 or full <= view then
						return
					end

					local y = 6 + (idx - 1) * pitch
					local at = roll.CanvasPosition.Y

					if y < at then
						roll.CanvasPosition = Vector2.new(0, math.max(y - 6, 0))
					elseif y + 25 > at + view then
						roll.CanvasPosition = Vector2.new(0, y + 31 - view)
					end
				end

				local function mark(i)
					local was = drop.leaf[cue]

					cue = i

					if was then
						shade(was, true)
					end

					local now = drop.leaf[cue]

					if now then
						shade(now, true)
						reveal(now)
					end
				end

				local function nudge(d)
					if #drop.leaf == 0 then
						return
					end

					local i = cue + d

					if i < 1 then
						i = #drop.leaf
					elseif i > #drop.leaf then
						i = 1
					end

					mark(i)

					visualsui:chime("tap")
				end

				local function commit(o)
					if not o then
						return
					end

					if t.multi then
						drop.tick[o.name] = not drop.tick[o.name] or nil

						repaint()

						visualsui:chime(drop.tick[o.name] and "on" or "off")

						if t.callback then
							callback(t.callback, drop:get())
						end

						return
					end

					drop:set(o.name)
					drop:setopen(false)

					visualsui:chime("tap")
				end

				local function build()
					for i = 1, #drop.leaf do
						local o = drop.leaf[i]

						for _, c in next, o.cx do
							c:Disconnect()
						end

						o.head:Destroy()
					end

					table.clear(drop.leaf)

					local lead = t.multi and 30 or 11
					local trail = t.multi and 10 or 28

					for i = 1, #t.list do
						local name = t.list[i]
						local o = { name = name, warm = false, cx = {} }

						o.head = new("Frame", {
							Name = rnd(),
							Size = UDim2.new(1, 0, 0, 25),
							BackgroundColor3 = th.head,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							LayoutOrder = i,
							ZIndex = 32,
						}, roll)

						round(o.head, 6)

						o.edge = new("UIStroke", { Color = th.line, Transparency = 1 }, o.head)

						o.tint = new("Frame", {
							Name = rnd(),
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = th.accent,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							ZIndex = 32,
						}, o.head)

						round(o.tint, 6)

						fade(o.tint, 0, {
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.55, 0.62),
							NumberSequenceKeypoint.new(1, 1),
						})

						o.bar = new("Frame", {
							Name = rnd(),
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, 1, 0.5, 0),
							Size = UDim2.new(0, 3, 0, 0),
							BackgroundColor3 = th.accent,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							ZIndex = 33,
						}, o.head)

						new("UICorner", { CornerRadius = UDim.new(1, 0) }, o.bar)

						if t.multi then
							o.knob = new("Frame", {
								Name = rnd(),
								AnchorPoint = Vector2.new(0, 0.5),
								Position = UDim2.new(0, 9, 0.5, 0),
								Size = UDim2.fromOffset(14, 14),
								BackgroundColor3 = th.accent,
								BackgroundTransparency = 1,
								BorderSizePixel = 0,
								ZIndex = 33,
							}, o.head)

							round(o.knob, 4)

							o.pin = new("UIStroke", { Color = th.line, Transparency = 0.3 }, o.knob)

							o.nod = new("ImageLabel", {
								Name = rnd(),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
								Size = UDim2.fromOffset(4, 4),
								BackgroundTransparency = 1,
								Image = icon("check"),
								ImageColor3 = th.bg,
								ImageTransparency = 1,
								ScaleType = Enum.ScaleType.Fit,
								ZIndex = 34,
							}, o.knob)
						else
							o.mark = new("ImageLabel", {
								Name = rnd(),
								AnchorPoint = Vector2.new(1, 0.5),
								Position = UDim2.new(1, -9, 0.5, 0),
								Size = UDim2.fromOffset(7, 7),
								BackgroundTransparency = 1,
								Image = icon("check"),
								ImageColor3 = th.accent,
								ImageTransparency = 1,
								ScaleType = Enum.ScaleType.Fit,
								ZIndex = 33,
							}, o.head)
						end

						o.lbl = new("TextLabel", {
							Name = rnd(),
							Position = UDim2.fromOffset(lead, 0),
							Size = UDim2.new(1, -lead - trail, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.GothamBold,
							Text = name,
							TextColor3 = th.dim,
							TextSize = 12,
							TextTransparency = 0.45,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = 33,
						}, o.head)

						o.btn = new("ImageButton", {
							Name = rnd(),
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							ImageTransparency = 1,
							ZIndex = 34,
						}, o.head)

						table.insert(o.cx, o.btn.MouseEnter:Connect(function()
							local was = drop.leaf[cue]

							o.warm = true
							cue = 0

							if was and was ~= o then
								shade(was, true)
							end

							shade(o, true)
						end))

						table.insert(o.cx, o.btn.MouseLeave:Connect(function()
							o.warm = false

							shade(o, true)
						end))

						table.insert(o.cx, o.btn.MouseButton1Click:Connect(function()
							commit(o)
						end))

						drop.leaf[i] = o

						shade(o, true)
					end
				end

				local track, ears = nil, nil

				local function untrack()
					if track then
						track:Disconnect()
						track = nil
					end
				end

				local function unears()
					if ears then
						ears:Disconnect()
						ears = nil
					end
				end

				local function shut()
					drop:setopen(false)
				end

				local function follow()
					if locks > 0 then
						place()

						return
					end

					if not win.open or not pg.Visible or not row.Visible then
						shut()

						return
					end

					local vp, vs = vue.AbsolutePosition, vue.AbsoluteSize
					local hp, hs = keep.AbsolutePosition, keep.AbsoluteSize
					local pp, ps = pill.AbsolutePosition, pill.AbsoluteSize
					local mid = pp.Y + ps.Y * 0.5

					if mid < vp.Y or mid > vp.Y + vs.Y or mid < hp.Y or mid > hp.Y + hs.Y then
						shut()

						return
					end

					place()
				end

				local function pilot(i)
					if visualsui.capturing or i.UserInputType ~= Enum.UserInputType.Keyboard then
						return
					end

					local k = i.KeyCode

					if k == Enum.KeyCode.Down then
						nudge(1)
					elseif k == Enum.KeyCode.Up then
						nudge(-1)
					elseif k == Enum.KeyCode.Return or k == Enum.KeyCode.KeypadEnter then
						commit(drop.leaf[cue])
					elseif k == Enum.KeyCode.Escape then
						shut()
					end
				end

				function drop:setopen(v)
					v = v and true or false

					if drop.on == v then
						return
					end

					drop.on = v

					if v then
						sink()

						local rp, rz = apos(root), asz(root)
						local pp, ps = apos(pill), asz(pill)

						drop.w = math.clamp(
							math.max(wideness(), math.floor(ps.X + 0.5)),
							130,
							math.max(math.floor(rz.X) - 16, 130)
						)
						drop.h = tallness()

						local under = rz.Y - (pp.Y - rp.Y + ps.Y + 6) - 6
						local over = pp.Y - rp.Y - 12

						drop.up = under < drop.h and over > under

						hull.AnchorPoint = Vector2.new(0, drop.up and 1 or 0)
						hull.Visible = true
						veil.Visible = true
						roll.CanvasPosition = Vector2.new()

						if pit then
							pit.AnchorPoint = hull.AnchorPoint
							pit.Visible = true
						end

						refit()
						repaint()

						if not t.multi then
							for i = 1, #drop.leaf do
								if drop.leaf[i].name == drop.pick then
									cue = i

									shade(drop.leaf[i], true)
									reveal(drop.leaf[i])

									break
								end
							end
						end

						sky = shut
						skyzone = hull

						untrack()
						unears()

						track = rs.RenderStepped:Connect(follow)
						ears = uis.InputBegan:Connect(pilot)
					else
						untrack()
						unears()

						veil.Visible = false
						cue = 0

						if sky == shut then
							sky = nil
							skyzone = nil
						end

						for i = 1, #drop.leaf do
							drop.leaf[i].warm = false

							shade(drop.leaf[i], true)
						end
					end

					paint()
					slide()
				end

				function drop:get()
					if not t.multi then
						return drop.pick
					end

					return chosen()
				end

				function drop:set(v, quiet)
					if t.multi then
						local want = {}

						if type(v) == "table" then
							for _, n in next, v do
								want[n] = true
							end
						elseif type(v) == "string" then
							for n in string.gmatch(v, "[^,]+") do
								want[string.match(n, "^%s*(.-)%s*$")] = true
							end
						else
							return
						end

						table.clear(drop.tick)

						for i = 1, #t.list do
							if want[t.list[i]] then
								drop.tick[t.list[i]] = true
							end
						end

						repaint()

						if not quiet and t.callback then
							callback(t.callback, drop:get())
						end

						return
					end

					if type(v) ~= "string" or (v == drop.pick and not visualsui.configApplying) or not table.find(t.list, v) then
						return
					end

					drop.pick = v

					repaint()

					if not quiet and t.callback then
						callback(t.callback, v)
					end
				end

				function drop:setlist(ls)
					if type(ls) ~= "table" then
						return
					end

					local held = t.multi and drop:get() or drop.pick

					t.list = ls
					drop.pick = nil

					table.clear(drop.tick)
					build()

					if t.multi then
						drop:set(held, true)
					elseif held and table.find(ls, held) then
						drop:set(held, true)
					else
						drop:set(ls[1], true)
					end

					show()

					if not drop.on then
						return
					end

					if #ls == 0 then
						shut()

						return
					end

					refit()
				end

				conn(lay:GetPropertyChangedSignal("AbsoluteContentSize"), function()
					roll.CanvasSize = UDim2.fromOffset(0, acs(lay).Y + 12)
				end)

				conn(veil.MouseButton1Click, shut)

				conn(tap.MouseButton1Click, function()
					if #t.list == 0 then
						return
					end

					drop:setopen(not drop.on)

					visualsui:chime("flip")
				end)

				conn(tap.MouseEnter, function()
					warm = true

					paint()
				end)

				conn(tap.MouseLeave, function()
					warm = false

					paint()
				end)

				build()

				if t.multi then
					if t.default ~= nil then
						drop:set(t.default)
					end
				else
					drop:set(t.default or t.list[1])
				end

				show()
				paint()

				visualsui:hook(t.flag or (base .. "|" .. t.name), "list", function()
					if t.multi then
						return table.concat(drop:get(), ", ")
					end

					return drop.pick
				end, function(v)
					drop:set(v)
				end, {validate=function(v)
					if not t.multi then return table.find(t.list, v) ~= nil end
					for name in string.gmatch(v, "[^,]+") do
						if not table.find(t.list, string.match(name, "^%s*(.-)%s*$")) then return false end
					end
					return true
				end})

				return drop
			end

			function sec:button(t)
				t = params(t, {
					name = "button",
					icon = nil,
					flag = nil,
					callback = nil,
				})

				sec.n += 1

				local nest, vue, keep = host.frame, host.va, host.vb

				local row = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				local slab = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, -10, 0, 24),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 6,
				}, row)

				round(slab, 6)

				local ring = new("UIStroke", { Color = th.line, Transparency = 0.62 }, slab)

				local wash = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, slab)

				round(wash, 6)

				fade(wash, 0, {
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.55, 0.62),
					NumberSequenceKeypoint.new(1, 1),
				})

				local art = t.icon and new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 9, 0.5, 0),
					Size = UDim2.fromOffset(13, 13),
					BackgroundTransparency = 1,
					Image = icon(t.icon),
					ImageColor3 = th.dim,
					ImageTransparency = 0.25,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, slab) or nil

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(t.icon and 27 or 9, 0),
					Size = UDim2.new(1, t.icon and -36 or -18, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.name,
					TextColor3 = th.dim,
					TextSize = 13,
					TextTransparency = 0.25,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = t.icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
					ZIndex = 7,
				}, slab)

				local beam = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = th.accent,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 8,
				}, slab)

				fade(beam, 0, {
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1),
				})

				local tap = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 9,
				}, slab)

				table.insert(seek.rows, { row = row, name = t.name })

				local item = { row = row }
				local warm = false

				local function glow()
					anim(slab, soft, { BackgroundTransparency = warm and 0 or 0.12 })
					anim(ring, soft, { Transparency = warm and 0.4 or 0.62 })
					anim(wash, soft, { BackgroundTransparency = warm and 0.88 or 1 })
					anim(lbl, soft, {
						TextTransparency = warm and 0 or 0.25,
						TextColor3 = warm and th.text or th.dim,
					})

					if art then
						anim(art, soft, {
							ImageTransparency = warm and 0 or 0.25,
							ImageColor3 = warm and th.text or th.dim,
						})
					end
				end

				function item:fire()
					wash.BackgroundTransparency = 0.72
					beam.BackgroundTransparency = 0.15

					anim(wash, soft, { BackgroundTransparency = warm and 0.88 or 1 })
					anim(beam, soft, { BackgroundTransparency = 1 })

					visualsui:chime("tap")

					if t.callback then
						callback(t.callback)
					end
				end

				conn(tap.MouseButton1Click, function()
					item:fire()
				end)

				conn(tap.MouseEnter, function()
					warm = true

					glow()
				end)

				conn(tap.MouseLeave, function()
					warm = false

					glow()
				end)

				local bind = bindpod(row, t.name, vue, keep, {
					id = t.flag or (base .. "|" .. t.name),
					art = nil,
					mode = false,
					fire = function(v)
						if v then
							item:fire()
						end
					end,
				})

				item.bind = bind

				conn(tap.MouseButton2Click, function()
					if not bind:flip() then
						return
					end

					visualsui:chime("flip")
				end)

				glow()

				return item
			end

			function sec:label(t)
				if type(t) == "string" then
					t = { name = t }
				end

				t = params(t, {
					name = "label",
					icon = nil,
					wrap = false,
					tone = nil,
				})

				sec.n += 1

				local nest = host.frame

				local row = new("Frame", {
					Name = rnd(),
					Size = t.wrap and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, 22),
					AutomaticSize = t.wrap and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				table.insert(seek.rows, { row = row, name = t.name })

				local lead = 5

				if t.icon then
					lead = 24

					new("ImageLabel", {
						Name = rnd(),
						AnchorPoint = Vector2.new(0, 0),
						Position = UDim2.fromOffset(5, 5),
						Size = UDim2.fromOffset(12, 12),
						BackgroundTransparency = 1,
						Image = icon(t.icon),
						ImageColor3 = th.dim,
						ImageTransparency = 0.3,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 6,
					}, row)
				end

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(lead, 0),
					Size = t.wrap and UDim2.new(1, -(lead + 8), 0, 0) or UDim2.new(1, -(lead + 8), 1, 0),
					AutomaticSize = t.wrap and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = tostring(t.name),
					TextColor3 = t.tone or th.dim,
					TextSize = 12,
					TextTransparency = 0.15,
					TextTruncate = (not t.wrap) and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None,
					TextWrapped = t.wrap and true or false,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = t.wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
					ZIndex = 6,
				}, row)

				if t.wrap then
					new("UIPadding", {
						PaddingTop = UDim.new(0, 4),
						PaddingBottom = UDim.new(0, 4),
					}, row)
				end

				local item = { row = row, text = lbl }

				function item:set(v)
					lbl.Text = tostring(v)
				end

				function item:get()
					return lbl.Text
				end

				function item:settone(c)
					if typeof(c) == "Color3" then
						lbl.TextColor3 = c
					end
				end

				return item
			end

			function sec:color(t)
				t = params(t, {
					name = "color",
					default = th.accent,
					flag = nil,
					callback = nil,
				})

				if t.key and typeof(th[t.key]) == "Color3" then
					local hook = t.callback

					t.default = th[t.key]

					t.callback = function(c)
						visualsui:recolor(t.key, c)

						if hook then
							hook(c)
						end
					end
				end

				sec.n += 1

				local nest, vue, keep = host.frame, host.va, host.vb
				local wide, tall = 178, 178

				local row = new("Frame", {
					Name = rnd(),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = sec.n,
					ZIndex = 5,
				}, nest)

				local lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(5, 0),
					Size = UDim2.new(1, -42, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = t.name,
					TextColor3 = th.dim,
					TextSize = 13,
					TextTransparency = 0.35,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
				}, row)

				local swatch = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -5, 0.5, 0),
					Size = UDim2.fromOffset(26, 16),
					BackgroundColor3 = t.default,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, row)

				round(swatch, 4)

				local ring = new("UIStroke", { Color = th.line, Transparency = 0.25 }, swatch)

				local sheen = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, swatch)

				round(sheen, 4)

				fade(sheen, 90, {
					NumberSequenceKeypoint.new(0, 0.72),
					NumberSequenceKeypoint.new(1, 1),
				})

				local tap = new("ImageButton", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -3, 0.5, 0),
					Size = UDim2.fromOffset(32, 22),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 9,
				}, row)

				local veil = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					Visible = false,
					ZIndex = 29,
				}, root)

				local pit = native and new("Frame", {
					Name = rnd(),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = th.panel,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 30,
				}, root) or nil

				local cast = pit and new("UIShadow", {
					Color = th.bg,
					BlurRadius = UDim.new(0, 16),
					Offset = UDim2.fromOffset(0, 5),
					Spread = UDim2.fromOffset(-3, -3),
					Transparency = 1,
					ZIndex = -1,
				}, pit) or nil

				if pit then
					round(pit, 8)
				end

				local hull = new("CanvasGroup", {
					Name = rnd(),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = th.panel,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					GroupTransparency = 1,
					Visible = false,
					ZIndex = 31,
				}, root)

				round(hull, 8)

				new("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 178, 190)),
					}),
				}, hull)

				new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 1,
				}, hull)

				local brim = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 40,
				}, hull)

				round(brim, 8)

				new("UIStroke", { Color = th.line, Transparency = 0.6 }, brim)

				local sv = new("Frame", {
					Name = rnd(),
					Active = true,
					Position = UDim2.fromOffset(10, 10),
					Size = UDim2.new(1, -20, 0, 110),
					BackgroundColor3 = Color3.fromHSV(0, 1, 1),
					BorderSizePixel = 0,
					ZIndex = 32,
				}, hull)

				round(sv, 6)

				local tintw = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					ZIndex = 33,
				}, sv)

				round(tintw, 6)

				new("UIGradient", {
					Color = ColorSequence.new(Color3.new(1, 1, 1)),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}, tintw)

				local tintb = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(),
					BorderSizePixel = 0,
					ZIndex = 33,
				}, sv)

				round(tintb, 6)

				new("UIGradient", {
					Color = ColorSequence.new(Color3.new()),
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}, tintb)

				new("UIStroke", { Color = th.panel, Thickness = 1.5 }, sv)

				local dot = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(9, 9),
					BackgroundColor3 = th.accent,
					BorderSizePixel = 0,
					ZIndex = 34,
				}, sv)

				new("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
				new("UIStroke", { Color = th.bg, Transparency = 0.25 }, dot)

				local bar = new("Frame", {
					Name = rnd(),
					Active = true,
					Position = UDim2.fromOffset(10, 128),
					Size = UDim2.new(1, -20, 0, 10),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					ZIndex = 32,
				}, hull)

				round(bar, 5)

				new("UIStroke", { Color = th.panel, Thickness = 1.5 }, bar)

				local keys = {}

				for i = 0, 6 do
					table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
				end

				new("UIGradient", { Color = ColorSequence.new(keys) }, bar)

				local pin = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromOffset(4, 16),
					BackgroundColor3 = th.accent,
					BorderSizePixel = 0,
					ZIndex = 34,
				}, bar)

				new("UICorner", { CornerRadius = UDim.new(1, 0) }, pin)
				new("UIStroke", { Color = th.bg, Transparency = 0.25 }, pin)

				local field = new("TextBox", {
					Name = rnd(),
					Position = UDim2.fromOffset(10, 146),
					Size = UDim2.new(1, -78, 0, 22),
					BackgroundColor3 = th.head,
					BorderSizePixel = 0,
					ClearTextOnFocus = false,
					ClipsDescendants = true,
					Font = Enum.Font.GothamBold,
					Text = hexof(t.default),
					TextColor3 = th.text,
					TextSize = 13,
					ZIndex = 32,
				}, hull)

				round(field, 5)

				local hem = new("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = th.line,
					Transparency = 0.65,
				}, field)

				local function nib(x, art)
					local b = new("ImageButton", {
						Name = rnd(),
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, x, 0, 147),
						Size = UDim2.fromOffset(20, 20),
						BackgroundColor3 = th.head,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = icon(art),
						ImageColor3 = th.dim,
						ImageTransparency = 0.25,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 32,
					}, hull)

					round(b, 5)

					conn(b.MouseEnter, function()
						anim(b, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.4 })
					end)

					conn(b.MouseLeave, function()
						anim(b, soft, { ImageTransparency = 0.25, ImageColor3 = th.dim, BackgroundTransparency = 1 })
					end)

					return b
				end

				local copier = nib(-34, "copy")
				local paster = nib(-10, "clipboard-paste")

				local item = { row = row, on = false, color = t.default, up = false }
				local st = { h = 0, s = 1, v = 1, hold = false, drag = nil }
				local warm = false
				local pendingColor = nil
				local callbackQueued = false
				local colorSerial = 0

				local function queueCallback(c)
					if not t.callback then
						return
					end
					if visualsui.configApplying then
						colorSerial += 1
						pendingColor, callbackQueued = nil, false
						callback(t.callback, c)
						return
					end

					pendingColor = c

					if callbackQueued then
						return
					end

					callbackQueued = true
					colorSerial += 1
					local serial, epoch = colorSerial, visualsui.applyEpoch

					task.delay(0.05, function()
						if serial ~= colorSerial then return end
						local value = pendingColor

						pendingColor = nil
						callbackQueued = false

						if value and visualsui.alive and epoch == visualsui.applyEpoch then
							callback(t.callback, value)
						end
					end)
				end

				table.insert(seek.rows, { row = row, name = t.name })

				st.h, st.s, st.v = Color3.toHSV(t.default)

				local function glow()
					anim(ring, soft, { Transparency = (item.on or warm) and 0 or 0.25 })
					anim(lbl, soft, { TextTransparency = (item.on or warm) and 0.1 or 0.35 })
					anim(swatch, soft, {
						Size = UDim2.fromOffset((item.on or warm) and 28 or 26, (item.on or warm) and 17 or 16),
					})
				end

				local function paint(fire, snap)
					local c = Color3.fromHSV(st.h, st.s, st.v)
					local spot = UDim2.fromScale(st.s, 1 - st.v)
					local seat = UDim2.new(st.h, 0, 0.5, 0)

					if snap then
						dot.Position = spot
						pin.Position = seat
						dot.BackgroundColor3 = c
						sv.BackgroundColor3 = Color3.fromHSV(st.h, 1, 1)
						swatch.BackgroundColor3 = c
					else
						anim(dot, quick, { Position = spot, BackgroundColor3 = c })
						anim(pin, quick, { Position = seat })
						anim(sv, quick, { BackgroundColor3 = Color3.fromHSV(st.h, 1, 1) })
						anim(swatch, quick, { BackgroundColor3 = c })
					end

					if not field:IsFocused() then
						field.Text = hexof(c)
					end

					item.color = c

					if fire then
						queueCallback(c)
					end
				end

				local function place()
					local rp, rz = apos(root), asz(root)
					local sp, ss = apos(swatch), asz(swatch)
					local x = sp.X - rp.X + ss.X - wide
					local y = item.up and (sp.Y - rp.Y - 6) or (sp.Y - rp.Y + ss.Y + 6)

					if x + wide > rz.X - 8 then
						x = rz.X - 8 - wide
					end

					hull.Position = UDim2.fromOffset(math.floor(math.max(x, 8) + 0.5), math.floor(y + 0.5))

					if pit then
						pit.Position = hull.Position
					end
				end

				local function slide()
					local from = hull.GroupTransparency
					local to = item.on and 0 or 1

					flow(hull, item.on and 0.34 or 0.26, item.on and outq or inq, function(k)
						local a = from + (to - from) * k

						hull.GroupTransparency = a

						if pit then
							pit.BackgroundTransparency = a
							cast.Transparency = 0.35 + 0.65 * a
						end

						if k >= 1 then
							hull.Visible = item.on

							if pit then
								pit.Visible = item.on
							end
						end
					end)
				end

				local track = nil

				local function untrack()
					if track then
						track:Disconnect()
						track = nil
					end
				end

				local function shut()
					if locks > 0 then
						return
					end

					item:setopen(false)
				end

				local function follow()
					if locks > 0 then
						place()

						return
					end

					if not win.open or not pg.Visible or not row.Visible then
						item:setopen(false)

						return
					end

					local vp, vs = vue.AbsolutePosition, vue.AbsoluteSize
					local hp, hs = keep.AbsolutePosition, keep.AbsoluteSize
					local sp, ss = swatch.AbsolutePosition, swatch.AbsoluteSize
					local mid = sp.Y + ss.Y * 0.5

					if mid < vp.Y or mid > vp.Y + vs.Y or mid < hp.Y or mid > hp.Y + hs.Y then
						item:setopen(false)

						return
					end

					place()
				end

				function item:setopen(v)
					v = v and true or false

					if item.on == v then
						return
					end

					item.on = v

					if v then
						sink()

						local rp, rz = apos(root), asz(root)
						local sp, ss = apos(swatch), asz(swatch)
						local under = rz.Y - (sp.Y - rp.Y + ss.Y + 6) - 6
						local over = sp.Y - rp.Y - 12

						item.up = under < tall and over > under

						hull.AnchorPoint = Vector2.new(0, item.up and 1 or 0)
						hull.Size = UDim2.fromOffset(wide, tall)
						hull.Visible = true
						veil.Visible = true

						if pit then
							pit.AnchorPoint = hull.AnchorPoint
							pit.Size = hull.Size
							pit.Visible = true
						end

						place()

						sky = shut
						skyzone = hull

						untrack()

						track = rs.RenderStepped:Connect(follow)
					else
						untrack()

						veil.Visible = false

						if sky == shut then
							sky = nil
							skyzone = nil
						end

						if field:IsFocused() then
							field:ReleaseFocus()
						end
					end

					glow()
					slide()
				end

				function item:set(c)
					if typeof(c) == "string" then
						c = fromhex(c)
					end

					if typeof(c) ~= "Color3" then
						return
					end

					st.h, st.s, st.v = Color3.toHSV(c)

					paint(true)
				end

				function item:get()
					return item.color
				end

				local function releaseDrag()
					if not st.hold then
						return
					end

					st.hold = false
					st.drag = nil
					if st.watch then st.watch:Disconnect() st.watch = nil end
					vue.ScrollingEnabled = true
					latch(-1)
				end

				local function updateDrag()
					if st.hold and st.drag then
						local ok, err = pcall(function() st.drag(); paint(true, true) end)
						if not ok then releaseDrag(); warn("[visuals] color drag: " .. tostring(err)) end
					end
				end

				local function graze(frame, apply)
					conn(frame.Destroying, releaseDrag)
					conn(frame.InputBegan, function(i)
						if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
							return
						end

						if st.hold then
							return
						end

						st.hold = true
						st.drag = apply
						st.input = i

						latch(1)
						st.watch = untilReleased(i, releaseDrag)

 						vue.ScrollingEnabled = false
						updateDrag()
					end)

					conn(frame.InputEnded, function(i)
						if i.UserInputType == Enum.UserInputType.MouseButton1 or (i.UserInputType == Enum.UserInputType.Touch and i == st.input) then
							releaseDrag()
						end
					end)
				end

				graze(sv, function()
					local p, s = sv.AbsolutePosition, sv.AbsoluteSize

					local at = pointer(st.input)
					st.s = math.clamp((at.X - p.X) / math.max(s.X, 1), 0, 1)
					st.v = 1 - math.clamp((at.Y - p.Y) / math.max(s.Y, 1), 0, 1)
				end)

				graze(bar, function()
					local p, s = bar.AbsolutePosition, bar.AbsoluteSize

					st.h = math.clamp((pointer(st.input).X - p.X) / math.max(s.X, 1), 0, 1)
				end)

				conn(uis.InputEnded, function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or (i.UserInputType == Enum.UserInputType.Touch and i == st.input) then
						releaseDrag()
					end
				end)

				conn(uis.InputChanged, function(i)
					if not st.hold then
						return
					end

					if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
						if i.UserInputType == Enum.UserInputType.Touch and i ~= st.input then return end
						updateDrag()
					end
				end)

				conn(field.Focused, function()
					latch(1)

					anim(hem, soft, { Transparency = 0.35 })
				end)

				conn(field.FocusLost, function()
					latch(-1)

					anim(hem, soft, { Transparency = 0.65 })

					local c = fromhex(field.Text)

					if c then
						st.h, st.s, st.v = Color3.toHSV(c)
					end

					paint(true)
				end)

				local function blink(b)
					b.ImageColor3 = th.accent
					b.ImageTransparency = 0

					anim(b, soft, { ImageColor3 = th.dim, ImageTransparency = 0.25 })
				end

				conn(copier.MouseButton1Click, function()
					if clipput then
						pcall(clipput, hexof(item.color))
					end

					blink(copier)

					visualsui:chime("tap")
				end)

				conn(paster.MouseButton1Click, function()
					local grab = clipget and select(2, pcall(clipget))
					local c = fromhex(grab)

					if c then
						st.h, st.s, st.v = Color3.toHSV(c)

						paint(true)
						blink(paster)

						visualsui:chime("tap")
					end
				end)

				conn(veil.MouseButton1Click, shut)

				conn(tap.MouseButton1Click, function()
					item:setopen(not item.on)

					visualsui:chime("flip")
				end)

				conn(tap.MouseEnter, function()
					warm = true

					glow()
				end)

				conn(tap.MouseLeave, function()
					warm = false

					glow()
				end)

				paint(false, true)
				glow()

				visualsui:hook(t.flag or (t.key and ("theme|" .. t.key)) or (base .. "|" .. t.name), "color", function()
					return item.color
				end, function(v)
					item:set(v)
				end)

				return item
			end

			return sec
		end

		function api:color(cfg)
			cfg = params(cfg, {
				name = "color",
				default = th.accent,
				side = "left",
				flag = nil,
				callback = nil,
			})

			if cfg.key and typeof(th[cfg.key]) == "Color3" then
				local hook = cfg.callback

				cfg.default = th[cfg.key]

				cfg.callback = function(c)
					visualsui:recolor(cfg.key, c)

					if hook then
						hook(c)
					end
				end
			end

			local col = lane(cfg.side)
			local card, rec = crate(col, 196)

			table.insert(cards, { slot = rec, name = cfg.name, rows = {} })

			local strip = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, card)

			round(strip, 7)

			new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 8),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, strip)

			local rule = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(0, 28),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = th.accent,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, card)

			fade(rule, 0, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.2),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.88, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			})

			new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(28, 0),
				Size = UDim2.new(1, -38, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.name,
				TextColor3 = th.text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 7,
			}, strip)

			local chip = new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = cfg.default,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, strip)

			new("UICorner", { CornerRadius = UDim.new(1, 0) }, chip)
			new("UIStroke", { Color = th.line, Transparency = 0.35 }, chip)

			local item = { card = card, color = cfg.default, chip = chip }
			local tail = {}
			local pendingColor = nil
			local callbackQueued = false
			local colorSerial = 0

			local function queueCallback(c)
				if not cfg.callback then
					return
				end
				if visualsui.configApplying then
					colorSerial += 1
					pendingColor, callbackQueued = nil, false
					callback(cfg.callback, c)
					return
				end

				pendingColor = c

				if callbackQueued then
					return
				end

				callbackQueued = true
				colorSerial += 1
				local serial, epoch = colorSerial, visualsui.applyEpoch

				task.delay(0.05, function()
					if serial ~= colorSerial then return end
					local value = pendingColor

					pendingColor = nil
					callbackQueued = false

					if value and visualsui.alive and epoch == visualsui.applyEpoch then
						callback(cfg.callback, value)
					end
				end)
			end

			function item.apply(c, fire)
				item.color = c

				if fire then
					queueCallback(c)
				end
			end

			function item:set(c)
				if typeof(c) == "string" then
					c = fromhex(c)
				end

				if typeof(c) == "Color3" then
					tail.pull(c)
				end
			end

			function item:get()
				return item.color
			end

			local function nib(x, art)
				local b = new("ImageButton", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, x, 0, 175),
					Size = UDim2.fromOffset(20, 20),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Image = icon(art),
					ImageColor3 = th.dim,
					ImageTransparency = 0.25,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, card)

				round(b, 5)

				conn(b.MouseEnter, function()
					anim(b, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.4 })
				end)

				conn(b.MouseLeave, function()
					anim(b, soft, { ImageTransparency = 0.25, ImageColor3 = th.dim, BackgroundTransparency = 1 })
				end)

				return b
			end

			local copier = nib(-32, "copy")
			local paster = nib(-10, "clipboard-paste")

			local function blink(b)
				b.ImageColor3 = th.accent
				b.ImageTransparency = 0

				anim(b, soft, { ImageColor3 = th.dim, ImageTransparency = 0.25 })
			end

			conn(copier.MouseButton1Click, function()
				if clipput then
					pcall(clipput, hexof(item.color))
				end

				blink(copier)
			end)

			conn(paster.MouseButton1Click, function()
				local grab = clipget and select(2, pcall(clipget))
				local c = fromhex(grab)

				if c then
					tail.pull(c)
					blink(paster)
				end
			end)

			inlay(card, item, tail)

			visualsui:hook(cfg.flag or (cfg.key and ("theme|" .. cfg.key)) or (trail .. "|" .. cfg.name), "color", function()
				return item.color
			end, function(v)
				item:set(v)
			end)

			return item
		end

		function api:configs(cfg)
			cfg = params(cfg, {
				name = "Configs",
				side = "left",
			})

			local col = lane(cfg.side)
			local card, rec = crate(col, 266)

			table.insert(cards, { slot = rec, name = cfg.name, rows = {} })

			local strip = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, card)

			round(strip, 7)

			new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 8),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, strip)

			new("ImageLabel", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				Image = icon("save"),
				ImageColor3 = th.dim,
				ImageTransparency = 0.25,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 7,
			}, strip)

			new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(30, 0),
				Size = UDim2.new(1, -40, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.name,
				TextColor3 = th.text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
			}, strip)

			local rule = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(0, 28),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = th.accent,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, card)

			fade(rule, 0, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.2),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.88, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			})

			local list = new("ScrollingFrame", {
				Name = rnd(),
				Position = UDim2.fromOffset(10, 38),
				Size = UDim2.new(1, -20, 0, 128),
				BackgroundColor3 = th.bg,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 0,
				ZIndex = 6,
			}, card)

			round(list, 6)

			new("UIStroke", { Color = th.line, Transparency = 0.74 }, list)

			local lay = new("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 2),
			}, list)

			new("UIPadding", {
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
			}, list)

			conn(lay:GetPropertyChangedSignal("AbsoluteContentSize"), function()
				list.CanvasSize = UDim2.fromOffset(0, acs(lay).Y + 8)
			end)

			local void = new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(10, 38),
				Size = UDim2.new(1, -20, 0, 128),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "no configs yet",
				TextColor3 = th.dim,
				TextSize = 12,
				TextTransparency = 0.5,
				Visible = false,
				ZIndex = 7,
			}, card)

			local field = new("TextBox", {
				Name = rnd(),
				Position = UDim2.fromOffset(10, 174),
				Size = UDim2.new(1, -20, 0, 26),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				ClipsDescendants = true,
				Font = Enum.Font.GothamBold,
				PlaceholderColor3 = th.dim,
				PlaceholderText = "config name",
				Text = "",
				TextColor3 = th.text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
			}, card)

			round(field, 6)

			new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, field)

			local brim = new("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = th.line,
				Transparency = 0.6,
			}, field)

			local deck = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(10, 208),
				Size = UDim2.new(1, -20, 0, 28),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, card)

			new("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}, deck)

			local note = new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(11, 242),
				Size = UDim2.new(1, -22, 0, 14),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "",
				TextColor3 = th.dim,
				TextSize = 11,
				TextTransparency = 1,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
			}, card)

			local turn, hint = 0, false

			local function say(txt, tone, stay)
				turn += 1
				hint = stay and true or false

				local mine = turn

				note.Text = txt
				note.TextColor3 = tone or th.dim

				anim(note, quick, { TextTransparency = 0.2 })

				if stay then
					return
				end

				task.delay(1.9, function()
					if turn == mine then
						anim(note, soft, { TextTransparency = 1 })
					end
				end)
			end

			local function hush()
				if not hint then
					return
				end

				turn += 1
				hint = false

				anim(note, soft, { TextTransparency = 1 })
			end

			local rows, mark, hail = {}, nil, nil

			local function polish(r)
				local sel = mark == r.name

				anim(r.head, soft, { BackgroundTransparency = sel and 0.02 or 0.06 })
				anim(r.tint, soft, { BackgroundTransparency = sel and 0.12 or (r.warm and 0.5 or 1) })
				anim(r.edge, soft, { Transparency = sel and 0.72 or 1 })
				anim(r.bar, soft, {
					Size = UDim2.new(0, 3, 0, sel and 13 or 0),
					BackgroundTransparency = sel and 0.05 or 1,
				})
				anim(r.img, soft, {
					ImageTransparency = sel and 0 or (r.warm and 0.15 or 0.4),
					ImageColor3 = sel and th.text or th.dim,
				})
				anim(r.lbl, soft, {
					TextTransparency = sel and 0 or (r.warm and 0.15 or 0.4),
					TextColor3 = sel and th.text or th.dim,
				})
			end

			local function repaint()
				for _, r in next, rows do
					polish(r)
				end
			end

			local function pin(name)
				mark = name
				field.Text = name or ""

				repaint()
			end

			local function keep()
				local nm = tidy(field.Text) or mark

				if not nm then
					say("type a name first")

					return
				end

				if visualsui:store(nm) then
					mark = nm

					say("saved " .. nm, th.text)
					sweep()
				else
					say("could not write the file")
				end
			end

			local function overwrite()
				if not mark then
					say("select a config first")

					return
				end

				if visualsui:store(mark) then
					field.Text = mark

					say("overwritten " .. mark, th.text)
					sweep()
				else
					say("could not overwrite the file")
				end
			end

			local function draw(name)
				local nm = tidy(name) or mark

				if not nm then
					say("select a config first")

					return
				end

				if visualsui:fetch(nm) then
					pin(nm)

					say("loaded " .. nm, th.text)
				else
					local result = visualsui.configResult
					say(result and result.errors and result.errors[1] or "could not read the file")
				end
			end

			local function toss()
				local nm = mark or tidy(field.Text)

				if not nm then
					say("select a config first")

					return
				end

				if visualsui:erase(nm) then
					if visualsui:autoload() == nm then
						visualsui:setautoload(nil)
					end

					mark = nil
					field.Text = ""

					say("deleted " .. nm, th.text)
					sweep()
				else
					say("could not delete the file")
				end
			end

			local function brand()
				local nm = tidy(field.Text)

				if not mark then
					say("select a config first")

					return
				end

				if not nm then
					say("type a new name")

					return
				end

				local was = mark
				local res = visualsui:retitle(mark, nm)

				if res and visualsui:autoload() == was then
					visualsui:setautoload(res)
				end

				if res then
					pin(res)

					say("renamed to " .. res, th.text)
					sweep()
				else
					say("could not rename the file")
				end
			end

			local function fill(ls)
				for _, r in next, rows do
					for _, c in next, r.cx do
						c:Disconnect()
					end

					r.head:Destroy()
				end

				table.clear(rows)

				if mark and not table.find(ls, mark) then
					mark = nil
				end

				void.Visible = #ls == 0

				for i, name in next, ls do
					local r = { name = name, warm = false, cx = {} }

					r.head = new("Frame", {
						Name = rnd(),
						Size = UDim2.new(1, 0, 0, 25),
						BackgroundColor3 = th.side,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = i,
						ZIndex = 6,
					}, list)

					round(r.head, 6)

					r.edge = new("UIStroke", { Color = th.line, Transparency = 1 }, r.head)

					r.tint = new("Frame", {
						Name = rnd(),
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = th.panel,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ZIndex = 6,
					}, r.head)

					round(r.tint, 6)

					fade(r.tint, 0, {
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.7, 0.25),
						NumberSequenceKeypoint.new(1, 0.55),
					})

					r.bar = new("Frame", {
						Name = rnd(),
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 1, 0.5, 0),
						Size = UDim2.new(0, 3, 0, 0),
						BackgroundColor3 = th.accent,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ZIndex = 7,
					}, r.head)

					new("UICorner", { CornerRadius = UDim.new(1, 0) }, r.bar)

					r.img = new("ImageLabel", {
						Name = rnd(),
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 9, 0.5, 0),
						Size = UDim2.fromOffset(12, 12),
						BackgroundTransparency = 1,
						Image = icon(name == visualsui:autoload() and "star" or "file-text"),
						ImageColor3 = th.dim,
						ImageTransparency = 1,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 7,
					}, r.head)

					r.lbl = new("TextLabel", {
						Name = rnd(),
						Position = UDim2.fromOffset(28, 0),
						Size = UDim2.new(1, -36, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = name,
						TextColor3 = th.dim,
						TextSize = 12,
						TextTransparency = 1,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 7,
					}, r.head)

					r.btn = new("ImageButton", {
						Name = rnd(),
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						ImageTransparency = 1,
						ZIndex = 8,
					}, r.head)

					table.insert(r.cx, r.btn.MouseEnter:Connect(function()
						r.warm = true

						polish(r)
					end))

					table.insert(r.cx, r.btn.MouseLeave:Connect(function()
						r.warm = false

						polish(r)
					end))

					table.insert(r.cx, r.btn.MouseButton1Click:Connect(function()
						local now = os.clock()

						if mark == r.name and now - (hail or 0) < 0.4 then
							hail = nil

							draw(r.name)

							return
						end

						hail = now

						pin(r.name)
					end))

					rows[i] = r

					task.delay((i - 1) * 0.03, function()
						if r.head.Parent then
							polish(r)
						end
					end)
				end
			end

			local function automate()
				if not mark then
					say("select a config first")

					return
				end

				if visualsui:autoload() == mark then
					visualsui:setautoload(nil)

					say("auto load off", th.text)
				elseif visualsui:setautoload(mark) then
					say("auto load: " .. mark, th.text)
				else
					say("could not write the file")
				end

				fill(visualsui:roster())
			end

			local ord = 0

			local function nub(art, label, fn)
				ord += 1

				local b = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.new(1 / 6, -5, 1, 0),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 0.12,
					BorderSizePixel = 0,
					Image = "",
					LayoutOrder = ord,
					ZIndex = 6,
				}, deck)

				round(b, 6)

				local ring = new("UIStroke", { Color = th.line, Transparency = 0.78 }, b)

				local pip = new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(15, 15),
					BackgroundTransparency = 1,
					Image = icon(art),
					ImageColor3 = th.dim,
					ImageTransparency = 0.25,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, b)

				conn(b.MouseEnter, function()
					anim(b, soft, { BackgroundTransparency = 0 })
					anim(ring, soft, { Transparency = 0.45 })
					anim(pip, soft, { ImageTransparency = 0, ImageColor3 = th.text })

					say(label, th.dim, true)
				end)

				conn(b.MouseLeave, function()
					anim(b, soft, { BackgroundTransparency = 0.12 })
					anim(ring, soft, { Transparency = 0.78 })
					anim(pip, soft, { ImageTransparency = 0.25, ImageColor3 = th.dim })

					hush()
				end)

				conn(b.MouseButton1Click, function()
					pip.ImageColor3 = th.accent

					anim(pip, soft, { ImageColor3 = th.text })

					visualsui:chime("tap")

					fn()
				end)

				return b
			end

			nub("save", "save current settings", keep)
			nub("folder", "load selected config", draw)
			nub("refresh-cw", "overwrite selected config", overwrite)
			nub("file-text", "rename selected config", brand)
			nub("trash-2", "delete selected config", toss)
			nub("star", "auto load selected config on inject", automate)

			conn(field.Focused, function()
				anim(brim, soft, { Transparency = 0.35 })
			end)

			conn(field.FocusLost, function(enter)
				anim(brim, soft, { Transparency = 0.6 })

				if enter then
					keep()
				end
			end)

			visualsui:watch(fill)

			local box = {
				card = card,
				list = list,
				refresh = function()
					fill(visualsui:roster())
				end,
			}

			function box:get()
				return mark
			end

			function box:select(name)
				pin(tidy(name))
			end

			return box
		end

		function api:gallery(cfg)
			cfg = params(cfg, {
				name = "Gallery",
				icon = "image",
				side = "left",
				height = 250,
				list = {},
				default = nil,
				multi = false,
				thumb = "Asset",
				blank = "image",
				cell = 76,
				gap = 6,
				wrap = false,
				smooth = false,
				search = true,
				tools = true,
				reset = false,
				buttons = nil,
				action = nil,
				context = nil,
				empty = "nothing here",
				flag = nil,
				callback = nil,
			})

			local tall = math.clamp(math.floor(tonumber(cfg.height) or 250), 110, 560)
			local hunt = cfg.search and true or false
			local extra = type(cfg.buttons) == "table" and cfg.buttons or {}
			local deckon = (cfg.tools and true or false) or #extra > 0
			local shape = shots[string.lower(tostring(cfg.thumb))]
			local gy = 38 + (hunt and 32 or 0)
			local dy = gy + tall + 8
			local ny = dy + (deckon and 34 or 0)

			local col = lane(cfg.side)
			local card, rec = crate(col, ny + 20)

			table.insert(cards, { slot = rec, name = cfg.name, rows = {} })

			local strip = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, card)

			round(strip, 7)

			new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 8),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, strip)

			new("ImageLabel", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				Image = icon(cfg.icon),
				ImageColor3 = th.dim,
				ImageTransparency = 0.25,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 7,
			}, strip)

			new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(30, 0),
				Size = UDim2.new(1, -96, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.name,
				TextColor3 = th.text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
			}, strip)

			local count = new("TextLabel", {
				Name = rnd(),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(60, 14),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "0",
				TextColor3 = th.dim,
				TextSize = 11,
				TextTransparency = 0.3,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 7,
			}, strip)

			local rule = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(0, 28),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = th.accent,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, card)

			fade(rule, 0, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.2),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.88, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			})

			local field, brim = nil, nil

			if hunt then
				field = new("TextBox", {
					Name = rnd(),
					Position = UDim2.fromOffset(10, 38),
					Size = UDim2.new(1, -20, 0, 26),
					BackgroundColor3 = th.head,
					BorderSizePixel = 0,
					ClearTextOnFocus = false,
					ClipsDescendants = true,
					Font = Enum.Font.GothamBold,
					PlaceholderColor3 = th.dim,
					PlaceholderText = "search",
					Text = "",
					TextColor3 = th.text,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6,
				}, card)

				round(field, 6)

				new("UIPadding", { PaddingLeft = UDim.new(0, 30), PaddingRight = UDim.new(0, 10) }, field)

				brim = new("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = th.line,
					Transparency = 0.6,
				}, field)

				new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 20, 0, 51),
					Size = UDim2.fromOffset(13, 13),
					BackgroundTransparency = 1,
					Image = icon("search"),
					ImageColor3 = th.dim,
					ImageTransparency = 0.3,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 8,
				}, card)
			end

			local list = new("ScrollingFrame", {
				Name = rnd(),
				Active = true,
				Position = UDim2.fromOffset(10, gy),
				Size = UDim2.new(1, -20, 0, tall),
				BackgroundColor3 = th.bg,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ClipsDescendants = true,
				ElasticBehavior = Enum.ElasticBehavior.Never,
				ScrollingEnabled = true,
				ScrollBarImageColor3 = th.accent,
				ScrollBarImageTransparency = cfg.smooth and 0.3 or 1,
				ScrollBarThickness = cfg.smooth and 3 or 0,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ZIndex = 6,
			}, card)

			round(list, 6)

			local ring = new("UIStroke", { Color = th.line, Transparency = 0.74 }, list)

			local void = new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(10, gy),
				Size = UDim2.new(1, -20, 0, tall),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.empty,
				TextColor3 = th.dim,
				TextSize = 12,
				TextTransparency = 0.5,
				Visible = false,
				ZIndex = 7,
			}, card)

			local deck, note = nil, nil

			if deckon then
				deck = new("Frame", {
					Name = rnd(),
					Position = UDim2.fromOffset(10, dy),
					Size = UDim2.new(1, -20, 0, 28),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, card)

				new("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}, deck)
			end

			note = new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(11, ny),
				Size = UDim2.new(1, -22, 0, 14),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "",
				TextColor3 = th.dim,
				TextSize = 11,
				TextTransparency = 1,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
			}, card)

			local turn, stick = 0, false

			local function say(txt, tone, stay)
				turn += 1
				stick = stay and true or false

				local mine = turn

				note.Text = txt
				note.TextColor3 = tone or th.dim

				anim(note, quick, { TextTransparency = 0.2 })

				if stay then
					return
				end

				task.delay(1.9, function()
					if turn == mine then
						anim(note, soft, { TextTransparency = 1 })
					end
				end)
			end

			local function mute()
				if not stick then
					return
				end

				turn += 1
				stick = false

				anim(note, soft, { TextTransparency = 1 })
			end

			local item
			local data, view = {}, {}
			local pick, bag = nil, {}
			local pool, live = {}, 0
			local span, held = 0, {}
			local want = math.clamp(math.floor(tonumber(cfg.cell) or 76), 44, 220)
			local gap = math.max(math.floor(tonumber(cfg.gap) or 6), 2)
			local pad = 5
			local labelh = cfg.wrap and 28 or 14
			local lane, cw, chh, rowh = 1, want, want + labelh, want + labelh + 6
			local query = ""
			local dirty, tick = true, false
			local revision = 0
			local drawnFirst, drawnLast, drawnCap, drawnWidth, drawnLane, drawnRevision

			local function melt(v)
				if type(v) == "string" then
					if v == "" then
						return nil
					end

					return { name = v, label = v }
				end

				if type(v) ~= "table" then
					return nil
				end

				local nm = v.name or v.Name or v.label or v.Label or v.id or v.Id
				if nm == nil then
					return nil
				end

				nm = tostring(nm)

				local id = tonumber(v.id or v.Id or v.ID or v.asset or v.Asset or v.assetid or v.AssetId or v.userid or v.UserId)
				local art = v.image or v.Image or v.icon or v.Icon or v.art or v.thumb or v.Thumb

				return {
					name = nm,
					label = tostring(v.display or v.Display or v.label or v.Label or nm),
					id = id,
					art = (type(art) == "string" or type(art) == "number") and art or nil,
					rect = typeof(v.rect) == "Vector2" and v.rect or nil,
					rectsize = typeof(v.rectsize) == "Vector2" and v.rectsize or nil,
				}
			end

			local function pull(e)
				if e.art then
					return icon(e.art)
				end

				if shape and e.id and e.id > 0 then
					return string.format(shape, e.id)
				end

				return ""
			end

			visualsui.thumbnailState = visualsui.thumbnailState or { ready = {}, loading = {} }
			local thumbnailState = visualsui.thumbnailState
			local thumbnailQueue = {}
			local thumbnailWorker = false
			local function warm(e)
				local id = e and pull(e) or ""
				if id == "" or thumbnailState.ready[id] or thumbnailState.loading[id] then return end
				thumbnailState.loading[id] = true
				thumbnailQueue[#thumbnailQueue + 1] = id
				if thumbnailWorker then return end
				thumbnailWorker = true
				task.spawn(function()
					local provider = game:GetService("ContentProvider")
					while visualsui.alive and #thumbnailQueue > 0 do
						local batch = {}
						for _ = 1, math.min(12, #thumbnailQueue) do batch[#batch + 1] = table.remove(thumbnailQueue, 1) end
						local ok = pcall(provider.PreloadAsync, provider, batch)
						for _, content in ipairs(batch) do
							thumbnailState.loading[content] = nil
							if ok then thumbnailState.ready[content] = true end
						end
						task.wait()
					end
					for _, content in ipairs(thumbnailQueue) do thumbnailState.loading[content] = nil end
					table.clear(thumbnailQueue)
					thumbnailWorker = false
				end)
			end

			local function chosen(nm)
				if cfg.multi then
					return bag[nm] == true
				end

				return pick == nm
			end

			local function total()
				if not cfg.multi then
					return pick and 1 or 0
				end

				local n = 0

				for _ in next, bag do
					n += 1
				end

				return n
			end

			local function tag()
				local n = #view
				local all = #data

				if n == all then
					count.Text = (cfg.multi and (total() .. "/" .. all)) or tostring(all)
				else
					count.Text = n .. "/" .. all
				end
			end

			local function value()
				if not cfg.multi then
					return pick
				end

				local out = {}

				for i = 1, #data do
					local nm = data[i].name

					if bag[nm] then
						out[#out + 1] = nm
					end
				end

				return out
			end

			local function shout()
				if cfg.callback and not visualsui.quiet then
					callback(cfg.callback, value())
				end
			end

			local function dress(t, instant)
				if not t.head.Visible and not instant then
					return
				end

				local sel = t.name ~= nil and chosen(t.name)
				local hot = t.warm and not sel

				local bt = sel and 0.02 or 0.07
				local tt = sel and 0.1 or (hot and 0.45 or 1)
				local et = sel and 0.35 or (hot and 0.6 or 1)
				local ec = sel and th.accent or th.line
				local lt = sel and 0 or (hot and 0.12 or 0.4)
				local lc = sel and th.text or th.dim
				local it = sel and 0 or (hot and 0.06 or 0.22)

				t.mark.Visible = sel

				if instant then
					t.head.BackgroundTransparency = bt
					t.tint.BackgroundTransparency = tt
					t.edge.Transparency = et
					t.edge.Color = ec
					t.lbl.TextTransparency = lt
					t.lbl.TextColor3 = lc
					t.shot.ImageTransparency = it

					return
				end

				anim(t.head, soft, { BackgroundTransparency = bt })
				anim(t.tint, soft, { BackgroundTransparency = tt })
				anim(t.edge, soft, { Transparency = et, Color = ec })
				anim(t.lbl, soft, { TextTransparency = lt, TextColor3 = lc })
				anim(t.shot, soft, { ImageTransparency = it })
			end

			local function tap(t)
				if not t.name then
					return
				end

				visualsui:chime("tap")

				if cfg.multi then
					if bag[t.name] then
						bag[t.name] = nil
					else
						bag[t.name] = true
					end
				else
					if pick == t.name then
						pick = nil
					else
						pick = t.name
					end
				end

				for i = 1, live do
					dress(pool[i])
				end

				tag()
				shout()
			end

			local function forge()
				local t = { warm = false }

				t.head = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromOffset(cw, chh),
					BackgroundColor3 = th.side,
					BackgroundTransparency = 0.07,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 6,
				}, list)

				round(t.head, 6)

				t.edge = new("UIStroke", { Color = th.line, Transparency = 1 }, t.head)

				t.tint = new("Frame", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = th.panel,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, t.head)

				round(t.tint, 6)

				fade(t.tint, 90, {
					NumberSequenceKeypoint.new(0, 0.1),
					NumberSequenceKeypoint.new(0.7, 0.3),
					NumberSequenceKeypoint.new(1, 0.6),
				})

				t.shot = new("ImageLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(4, 4),
					Size = UDim2.fromOffset(cw - 8, cw - 8),
					BackgroundColor3 = th.bg,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					Image = "",
					ImageColor3 = Color3.new(1, 1, 1),
					ImageTransparency = 0.22,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 7,
				}, t.head)

				round(t.shot, 5)

				t.mark = new("Frame", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -6, 0, 6),
					Size = UDim2.fromOffset(14, 14),
					BackgroundColor3 = th.accent,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 8,
				}, t.head)

				new("UICorner", { CornerRadius = UDim.new(1, 0) }, t.mark)

				new("ImageLabel", {
					Name = rnd(),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(9, 9),
					BackgroundTransparency = 1,
					Image = icon("check"),
					ImageColor3 = th.bg,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 9,
				}, t.mark)

				t.lbl = new("TextLabel", {
					Name = rnd(),
					Position = UDim2.fromOffset(4, cw - 3),
					Size = UDim2.new(1, -8, 0, labelh),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "",
					TextColor3 = th.dim,
					TextSize = 11,
					TextTransparency = 0.4,
					TextTruncate = cfg.wrap and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
					TextWrapped = cfg.wrap,
					TextYAlignment = cfg.wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
					ZIndex = 7,
				}, t.head)

				t.btn = new("ImageButton", {
					Name = rnd(),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					ZIndex = 9,
				}, t.head)

				conn(t.btn.MouseEnter, function()
					t.warm = true

					dress(t)

					if t.name then
						say(t.label or t.name, th.dim, true)
					end
				end)

				conn(t.btn.MouseLeave, function()
					t.warm = false

					dress(t)
					mute()
				end)

				conn(t.btn.MouseButton1Click, function()
					if t.skip then
						t.skip = nil

						return
					end

					tap(t)
				end)

				if type(cfg.context) == "function" then
					local function fire()
						if not t.name then
							return
						end

						visualsui:chime("tap")

						local at = t.head.AbsolutePosition

						task.spawn(cfg.context, t.name, item, at.X + t.head.AbsoluteSize.X * 0.5, at.Y + 12, t.head)
					end

					conn(t.btn.MouseButton2Click, fire)

					conn(t.btn.InputBegan, function(i)
						if i.UserInputType ~= Enum.UserInputType.Touch then
							return
						end

						local mine = os.clock()

						t.hold = mine

						task.delay(0.35, function()
							if t.hold == mine then
								t.hold = nil
								t.skip = true

								fire()
							end
						end)
					end)

					conn(t.btn.InputChanged, function(i)
						if i.UserInputType == Enum.UserInputType.Touch then
							t.hold = nil
						end
					end)

					conn(t.btn.InputEnded, function(i)
						if i.UserInputType == Enum.UserInputType.Touch then
							t.hold = nil
						end
					end)
				end

				if type(cfg.action) == "table" then
						t.act = new("ImageButton", {
							Name = rnd(),
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, -5, 0, 5),
							Size = UDim2.fromOffset(19, 19),
							BackgroundColor3 = th.bg,
							BackgroundTransparency = 0.2,
							BorderSizePixel = 0,
							Active = true,
						Image = "",
						ZIndex = 10,
					}, t.head)

					round(t.act, 5)

					new("UIStroke", { Color = th.line, Transparency = 0.6 }, t.act)

					local pin = new("ImageLabel", {
						Name = rnd(),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(12, 12),
						BackgroundTransparency = 1,
						Image = icon(cfg.action.icon or "sliders-horizontal"),
						ImageColor3 = th.text,
						ImageTransparency = 0.15,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 11,
					}, t.act)

					conn(t.act.MouseEnter, function()
						anim(t.act, soft, { BackgroundTransparency = 0 })
						anim(pin, soft, { ImageTransparency = 0, ImageColor3 = th.accent })
					end)

					conn(t.act.MouseLeave, function()
						anim(t.act, soft, { BackgroundTransparency = 0.2 })
						anim(pin, soft, { ImageTransparency = 0.15, ImageColor3 = th.text })
					end)

					conn(t.act.MouseButton1Click, function()
						if not t.name then
							return
						end

						visualsui:chime("tap")

						local fn = cfg.action.callback

						if type(fn) == "function" then
							local at = t.head.AbsolutePosition

							task.spawn(fn, t.name, item, at.X + 22, at.Y + 20, t.head)
						end
					end)
				end

				return t
			end

			local function fitCell(t)
				t.head.Size = UDim2.fromOffset(cw, chh)
				t.shot.Size = UDim2.fromOffset(cw - 8, cw - 8)
				t.lbl.Position = UDim2.fromOffset(4, cw - 3)
			end

			local function metrics()
				local w = asz(list).X - pad * 2

				if w < 20 then
					return false
				end

				local n = math.max(math.floor((w + gap) / (want + gap)), 1)
				local c = math.max(math.floor((w - gap * (n - 1)) / n), 30)

				if n == lane and c == cw then
					return false
				end

				lane, cw = n, c
				chh = cw + 14
				rowh = chh + gap

				for i = 1, #pool do
					fitCell(pool[i])
				end

				return true
			end

			local function draw()
				local n = #view

				local canvas = UDim2.fromOffset(0, math.max(math.ceil(n / lane) * rowh - gap + pad * 2, 0))
				if list.CanvasSize ~= canvas then list.CanvasSize = canvas end

				local top = list.CanvasPosition.Y
				local seen = asz(list).Y
				-- rows realised past each edge (clipped, so unseen): a fling on a
				-- phone no longer shows an empty strip before draw catches up, and
				-- a row scrolled just out keeps its picture
				local over = visualsui.mobile and 3 or 2
				local first = math.max(math.floor((top - pad) / rowh) - over, 0)
				local last = math.max(math.ceil((top + seen - pad) / rowh) + over, first + 1)
				local a = first * lane + 1
				local b = math.min(last * lane, n)
				-- The pool size comes from the view height alone. It used to come
				-- from last - first, which flips between two values as you scroll;
				-- every flip cleared every cell and re-set every picture, which on
				-- a phone was the flicker and the pictures loading again.
				local cap = lane * (math.ceil(seen / rowh) + 2 + over * 2 + 1)

				if drawnFirst == a and drawnLast == b and drawnCap == cap and drawnWidth == cw and drawnLane == lane and drawnRevision == revision then
					return
				end

				drawnFirst, drawnLast, drawnCap, drawnWidth, drawnLane, drawnRevision = a, b, cap, cw, lane, revision

				if cap ~= span then
					span = cap

					for i = 1, #pool do
						pool[i].name = nil
						pool[i].head.Visible = false
					end
				end

				table.clear(held)

				for i = a, b do
					local e = view[i]

					if e then
						warm(e)
						local s = (i - 1) % cap + 1
						local t = pool[s]

						if not t then
							t = forge()
							pool[s] = t
						end

						held[s] = true

						local fresh = t.name ~= e.name or t.entry ~= e
						local r = math.floor((i - 1) / lane)
						local c = (i - 1) % lane

						t.name = e.name
						t.entry = e
						t.label = e.label

						t.head.Position = UDim2.fromOffset(pad + c * (cw + gap), pad + r * rowh)

						if fresh then
							t.lbl.Text = e.label
							t.shot.Image = pull(e)
							t.shot.ImageRectOffset = e.rect or Vector2.zero
							t.shot.ImageRectSize = e.rectsize or Vector2.zero

							if t.shot.Image == "" then
								t.shot.Image = icon(cfg.blank)
								t.shot.ImageColor3 = th.dim
							else
								t.shot.ImageColor3 = Color3.new(1, 1, 1)
							end
						end

						if not t.head.Visible then
							t.head.Visible = true
						end

						-- instant, not tweened: draw runs on every scroll frame,
						-- and a tween per visible cell per frame was pure churn.
						-- hover and selection still animate through their own paths.
						dress(t, true)
					end
				end
				for i = b + 1, math.min(b + cap, n) do warm(view[i]) end

				for i = 1, #pool do
					if not held[i] then
						local t = pool[i]

						t.name = nil
						t.head.Visible = false
					end
				end

				live = #pool
			end

			local function stir()
				if tick then
					return
				end

				tick = true

				task.defer(function()
					tick = false

					if not win.open or not pg.Visible or not rec.live then
						dirty = true

						return
					end

					dirty = false

					metrics()
					draw()
				end)
			end

			local function sieve()
				revision += 1
				table.clear(view)

				if query == "" then
					for i = 1, #data do
						view[i] = data[i]
					end
				else
					for i = 1, #data do
						local e = data[i]

						if string.find(string.lower(e.label), query, 1, true) or string.find(string.lower(e.name), query, 1, true) then
							view[#view + 1] = e
						end
					end
				end

				void.Visible = #view == 0
				list.CanvasPosition = Vector2.new(0, math.min(list.CanvasPosition.Y, math.max(math.ceil(#view / math.max(lane, 1)) * rowh - asz(list).Y, 0)))

				tag()
				stir()
			end

			local function soak(ls)
				table.clear(data)

				local seen = {}

				if type(ls) == "table" then
					for _, v in next, ls do
						local e = melt(v)

						if e and not seen[e.name] then
							seen[e.name] = true
							data[#data + 1] = e
						end
					end
				end

				if cfg.multi then
					for nm in next, bag do
						if not seen[nm] then
							bag[nm] = nil
						end
					end
				elseif pick and not seen[pick] then
					pick = nil
				end

				sieve()
			end

			conn(list:GetPropertyChangedSignal("CanvasPosition"), stir)
			conn(list:GetPropertyChangedSignal("AbsoluteSize"), stir)

			conn(list.MouseEnter, function()
				anim(ring, soft, { Transparency = 0.5 })
			end)

			conn(list.MouseLeave, function()
				anim(ring, soft, { Transparency = 0.74 })
			end)

			if field then
				conn(field.Focused, function()
					anim(brim, soft, { Transparency = 0.35 })
				end)

				conn(field.FocusLost, function()
					anim(brim, soft, { Transparency = 0.6 })
				end)

				conn(field:GetPropertyChangedSignal("Text"), function()
					local q = string.lower(string.match(field.Text, "^%s*(.-)%s*$") or "")

					if q == query then
						return
					end

					query = q

					sieve()
				end)
			end

			item = { card = card, list = list, data = data }

			function item:get()
				return value()
			end

			function item:set(v, quiet)
				if cfg.multi then
					table.clear(bag)

					if type(v) == "table" then
						for k, s in next, v do
							if s == true and type(k) == "string" then
								bag[k] = true
							elseif type(s) == "string" and s ~= "" then
								bag[s] = true
							end
						end
					elseif type(v) == "string" and v ~= "" then
						for s in string.gmatch(v, "[^,]+") do
							local nm = string.match(s, "^%s*(.-)%s*$")

							if nm ~= "" then
								bag[nm] = true
							end
						end
					end
				else
					if type(v) == "table" then
						v = v.name or v.Name
					end

					pick = (type(v) == "string" and v ~= "") and v or nil
				end

				for i = 1, live do
					dress(pool[i])
				end

				tag()

				if not quiet then
					shout()
				end
			end

			function item:setdata(ls)
				soak(ls)
			end

			function item:setdefault(v)
				item:set(v, true)
			end

			function item:clear()
				table.clear(bag)

				pick = nil

				for i = 1, live do
					dress(pool[i])
				end

				tag()
				shout()
			end

			function item:all()
				if not cfg.multi then
					return
				end

				for i = 1, #view do
					bag[view[i].name] = true
				end

				for i = 1, live do
					dress(pool[i])
				end

				tag()
				shout()
			end

			function item:refresh()
				sieve()
			end

			function item:values()
				local out = {}

				for i = 1, #data do
					out[i] = data[i].name
				end

				return out
			end

			function item:search(q)
				if field then
					field.Text = tostring(q or "")
				end
			end

			if deck then
				local ord = 0
				local slots = {}

				if cfg.multi then
					slots[#slots + 1] = { icon = "check", tip = "select everything shown", callback = function()
						item:all()
					end }
					slots[#slots + 1] = { icon = "x", tip = "clear selection", callback = function()
						item:clear()
					end }
				elseif cfg.tools then
					slots[#slots + 1] = { icon = "x", tip = "clear selection", callback = function()
						item:clear()
					end }
				end

				if cfg.tools then
					slots[#slots + 1] = { icon = "refresh-cw", tip = "reload the list", callback = function()
						sieve()
					end }
				end

				for _, b in next, extra do
					if type(b) == "table" then
						slots[#slots + 1] = b
					end
				end

				local span = math.max(#slots, 1)

				for _, b in next, slots do
					ord += 1

					local hit = new("ImageButton", {
						Name = rnd(),
						Size = UDim2.new(1 / span, -(gap * (span - 1)) / span, 1, 0),
						BackgroundColor3 = th.head,
						BackgroundTransparency = 0.12,
						BorderSizePixel = 0,
						Image = "",
						LayoutOrder = ord,
						ZIndex = 6,
					}, deck)

					round(hit, 6)

					local band = new("UIStroke", { Color = th.line, Transparency = 0.78 }, hit)

					local pip = new("ImageLabel", {
						Name = rnd(),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(15, 15),
						BackgroundTransparency = 1,
						Image = icon(b.icon or b.Icon or "circle-dot"),
						ImageColor3 = th.dim,
						ImageTransparency = 0.25,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = 7,
					}, hit)

					local hint = b.tip or b.Tip or b.name or b.Name

					conn(hit.MouseEnter, function()
						anim(hit, soft, { BackgroundTransparency = 0 })
						anim(band, soft, { Transparency = 0.45 })
						anim(pip, soft, { ImageTransparency = 0, ImageColor3 = th.text })

						if hint then
							say(hint, th.dim, true)
						end
					end)

					conn(hit.MouseLeave, function()
						anim(hit, soft, { BackgroundTransparency = 0.12 })
						anim(band, soft, { Transparency = 0.78 })
						anim(pip, soft, { ImageTransparency = 0.25, ImageColor3 = th.dim })

						mute()
					end)

					conn(hit.MouseButton1Click, function()
						pip.ImageColor3 = th.accent

						anim(pip, soft, { ImageColor3 = th.text })

						visualsui:chime("tap")

						local fn = b.callback or b.Callback

						if type(fn) == "function" then
							task.spawn(fn, item)
						end
					end)
				end
			end

			local function wake()
				if win.open and pg.Visible and rec.live and dirty then
					stir()
				end
			end

			conn(rec.frame:GetPropertyChangedSignal("Visible"), wake)
			conn(pg:GetPropertyChangedSignal("Visible"), wake)
			conn(shell:GetPropertyChangedSignal("Visible"), wake)

			soak(cfg.list)

			if cfg.default ~= nil then
				item:set(cfg.default, true)
			end

			visualsui:hook(cfg.flag or (trail .. "|" .. cfg.name), cfg.multi and "list" or "string", function()
				if cfg.multi then
					return table.concat(value(), ", ")
				end

				return pick or ""
			end, function(v)
				item:set(v, true)

				if cfg.callback then
					callback(cfg.callback, value())
				end
			end, {validate=function(v)
				local function known(name)
					for _, entry in ipairs(data) do if entry.name == name then return true end end
					return false
				end
				if not cfg.multi then return v == "" or known(v) end
				for name in string.gmatch(v, "[^,]+") do
					if not known(string.match(name, "^%s*(.-)%s*$")) then return false end
				end
				return true
			end})

			task.defer(stir)

			return item
		end

		function api:clone(cfg)
			cfg = params(cfg, {
				name = "Clone",
				icon = "person-standing",
				side = "left",
				height = 208,
				fov = 45,
				zoom = 1,
				yaw = 18,
				pitch = -6,
				spin = 24,
				delay = 0.45,
				warm = 1.1,
				sens = 0.5,
				rotate = true,
				reset = true,
				callback = nil,
			})

			local tall = math.clamp(math.floor(tonumber(cfg.height) or 208), 90, 560)
			local col = lane(cfg.side)
			local card, rec = crate(col, tall + 48)

			table.insert(cards, { slot = rec, name = cfg.name, rows = {} })

			local strip = new("Frame", {
				Name = rnd(),
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, card)

			round(strip, 7)

			new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 8),
				BackgroundColor3 = th.head,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, strip)

			new("ImageLabel", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				Image = icon(cfg.icon),
				ImageColor3 = th.dim,
				ImageTransparency = 0.25,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 7,
			}, strip)

			new("TextLabel", {
				Name = rnd(),
				Position = UDim2.fromOffset(30, 0),
				Size = UDim2.new(1, -66, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.name,
				TextColor3 = th.text,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
			}, strip)

			local rule = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(0, 28),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = th.accent,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, card)

			fade(rule, 0, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.2),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.88, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			})

			local stage = new("Frame", {
				Name = rnd(),
				Position = UDim2.fromOffset(10, 38),
				Size = UDim2.new(1, -20, 0, tall),
				BackgroundColor3 = th.bg,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = 6,
			}, card)

			round(stage, 6)

			local ring = new("UIStroke", { Color = th.line, Transparency = 0.74 }, stage)

			local haze = new("Frame", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0.6, 0),
				BackgroundColor3 = th.glow,
				BackgroundTransparency = 0.88,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, stage)

			round(haze, 6)

			fade(haze, 90, {
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.3),
			})

			local view = new("ViewportFrame", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Ambient = Color3.fromRGB(148, 148, 160),
				LightColor = Color3.fromRGB(255, 255, 255),
				LightDirection = Vector3.new(-0.35, -1, -0.55),
				ZIndex = 7,
			}, stage)

			round(view, 6)

			local host = view

			if supports("WorldModel") then
				host = new("WorldModel", { Name = rnd() }, view)
			end

			local cam = new("Camera", {
				Name = rnd(),
				FieldOfView = math.clamp(tonumber(cfg.fov) or 45, 10, 100),
			}, view)

			view.CurrentCamera = cam

			local overlay = new("Frame", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = 8,
			}, stage)

			local grab = new("ImageButton", {
				Name = rnd(),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				ZIndex = 9,
			}, stage)

			local item = {
				card = card,
				stage = stage,
				viewport = view,
				world = host,
				camera = cam,
				overlay = overlay,
				model = nil,
				root = nil,
				parts = {},
				active = false,
				yaw = tonumber(cfg.yaw) or 0,
				pitch = math.clamp(tonumber(cfg.pitch) or 0, -80, 80),
				zoom = math.clamp(tonumber(cfg.zoom) or 1, 0.35, 4),
			}

			local hooks = {}
			local bounds = Vector3.new(4, 5.5, 4)
			local center = Vector3.new(0, 2.75, 0)
			local pivot = Vector3.new(0, 2.75, 0)
			local reach, ready, held, wait0, watch = 12, false, false, 0, nil
			local drift, rest = 0, 0
			local dirty, dirty0 = false, 0

			local function fit()
				local tan = math.tan(math.rad(cam.FieldOfView * 0.5))
				local sz = view.AbsoluteSize
				local ratio = (sz.Y > 1) and (sz.X / sz.Y) or 1
				local drop = math.abs(center.Y - pivot.Y)
				local high = bounds.Y * 0.5 + drop
				local wide = math.sqrt(bounds.X * bounds.X + bounds.Z * bounds.Z) * 0.5

				reach = math.max(high / tan, wide / (tan * math.max(ratio, 0.05))) * 1.12
			end

			local function place()
				cam.CFrame = CFrame.new(pivot)
					* CFrame.fromEulerAnglesYXZ(math.rad(item.pitch), math.rad(item.yaw), 0)
					* CFrame.new(0, 0, reach * item.zoom)
			end

			local function nudge()
				local at = view.Parent

				if not at then
					return
				end

				view.Parent = nil
				view.Parent = at
			end

			local function bay()
				return view.AbsolutePosition + inset(), view.AbsoluteSize
			end

			local function cast(v3)
				local at, sz = bay()

				if sz.X < 1 or sz.Y < 1 then
					return 0, 0, false
				end

				local rel = cam.CFrame:PointToObjectSpace(v3)

				if rel.Z > -0.05 then
					return 0, 0, false
				end

				local tan = math.tan(math.rad(cam.FieldOfView * 0.5))
				local far = -rel.Z
				local nx = rel.X / (far * tan * (sz.X / sz.Y))
				local ny = rel.Y / (far * tan)

				return at.X + sz.X * (0.5 + nx * 0.5), at.Y + sz.Y * (0.5 - ny * 0.5), true
			end

			local function ping(dt)
				for i = #hooks, 1, -1 do
					local fn = hooks[i]

					if type(fn) ~= "function" then
						table.remove(hooks, i)
					elseif not pcall(fn, item, dt) then
						table.remove(hooks, i)
					end
				end
			end

			local function wipe()
				if watch then
					watch:Disconnect()
					watch = nil
				end

				if item.model then
					item.model:Destroy()
					item.model = nil
				end

				table.clear(item.parts)

				item.root = nil
				ready = false
			end

			local function twin(a, b, out)
				local ac, bc = a:GetChildren(), b:GetChildren()

				for i = 1, #ac do
					local x = ac[i]
					local y = bc[i]

					if not y or y.Name ~= x.Name or y.ClassName ~= x.ClassName then
						y = b:FindFirstChild(x.Name)
					end

					if y then
						if x:IsA("BasePart") and y:IsA("BasePart") then
							out[#out + 1] = { x, y }
						end

						twin(x, y, out)
					end
				end
			end

			local function scrub(m)
				for _, o in next, m:GetDescendants() do
					if o:IsA("BasePart") then
						o.Anchored = true
						o.CanCollide = false
						o.Massless = true
						o.CastShadow = false
						o.LocalTransparencyModifier = 0
					elseif o:IsA("Humanoid") then
						local motor = o:FindFirstChildOfClass("Animator")

						if motor then
							motor:Destroy()
						end

						pcall(function()
							o.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
							o.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
							o.NameDisplayDistance = 0
							o.HealthDisplayDistance = 0
							o.AutoRotate = false
							o.BreakJointsOnDeath = false
							o.RequiresNeck = false
							o.EvaluateStateMachine = false
							o.Health = o.MaxHealth
						end)
					elseif o:IsA("LuaSourceContainer") or o:IsA("Sound") or o:IsA("BodyMover") or o:IsA("Camera") or o:IsA("Fire") or o:IsA("Smoke") then
						o:Destroy()
					end
				end
			end
			local function stale()
				if not dirty then
					dirty = true
					dirty0 = os.clock()
				end

				wait0 = os.clock() + 0.35
			end

			local function raise()
				local char = lp.Character

				if not char or not char.Parent then
					return
				end

				local core = char.PrimaryPart
					or char:FindFirstChild("HumanoidRootPart")
					or char:FindFirstChild("UpperTorso")
					or char:FindFirstChild("Torso")
					or char:FindFirstChildWhichIsA("BasePart")

				if not core then
					return
				end

				local locked = {}
				local was = char.Archivable

				for _, o in next, char:GetDescendants() do
					if not o.Archivable then
						locked[#locked + 1] = o

						pcall(function()
							o.Archivable = true
						end)
					end
				end

				pcall(function()
					char.Archivable = true
				end)

				local ok, dup = pcall(function()
					return char:Clone()
				end)

				pcall(function()
					char.Archivable = was
				end)

				for _, o in next, locked do
					pcall(function()
						o.Archivable = false
					end)
				end

				if not ok or not dup then
					return
				end

				local map = {}

				twin(char, dup, map)
				scrub(dup)

				if #map == 0 then
					dup:Destroy()

					return
				end

				dup.Name = rnd()
				wipe()

				dup.Parent = host

				item.model = dup
				item.parts = map
				item.root = core

				local base = core.CFrame:Inverse()

				for i = 1, #map do
					local p = map[i]

					if p[1].Parent and p[2].Parent then
						p[2].CFrame = base * p[1].CFrame
					end
				end

				local okb, bcf, bsz = pcall(dup.GetBoundingBox, dup)

				if okb and typeof(bsz) == "Vector3" and bsz.Y > 0 then
					bounds = bsz
				end

				if okb and typeof(bcf) == "CFrame" then
					center = Vector3.new(0, bcf.Position.Y, 0)
					pivot = Vector3.new(0, center.Y - bounds.Y * 0.08, 0)
				end

				ready = true
				dirty = false

				fit()
				place()

				task.defer(nudge)

				watch = conn(char.DescendantAdded, function(o)
					if o:IsA("BasePart") or o:IsA("Accoutrement") or o:IsA("Clothing") or o:IsA("ShirtGraphic") or o:IsA("CharacterMesh") then
						stale()
					end
				end)

				if cfg.callback then
					callback(cfg.callback, dup, item)
				end
			end

			local function pose()
				local core = item.root

				if not core or not core.Parent then
					stale()

					return
				end

				local base = core.CFrame:Inverse()
				local map = item.parts

				for i = 1, #map do
					local p = map[i]
					local a, b = p[1], p[2]

					if a.Parent and b.Parent then
						b.CFrame = base * a.CFrame
					end
				end
			end

			conn(view:GetPropertyChangedSignal("AbsoluteSize"), function()
				fit()

				if ready then
					place()
				end
			end)

			conn(rs.RenderStepped, function(dt)
				local go = visualsui.alive and win.open and pg.Visible and rec.live and true or false

				if go ~= item.active then
					item.active = go

					if go then
						task.defer(nudge)
					else
						ping(0)
					end
				end

				if not go then
					return
				end

				if not ready or not item.model or not item.model.Parent then
					if os.clock() >= wait0 then
						wait0 = os.clock() + 0.4

						raise()
					end

					return
				end
				if dirty and (os.clock() >= wait0 or os.clock() - dirty0 >= 2) then
					wait0 = os.clock() + 0.4

					raise()
				end

				pose()

				if held then
					rest = 0
					drift = math.max(drift - dt * 7, 0)
				else
					rest += dt

					if rest > cfg.delay then
						drift = math.min(drift + dt / math.max(cfg.warm, 0.05), 1)
					end
				end

				if cfg.spin ~= 0 and drift > 0 then
					local k = drift * drift * (3 - 2 * drift)

					item.yaw = (item.yaw + cfg.spin * k * dt) % 360
				end

				place()
				ping(dt)
			end)

			conn(grab.InputBegan, function(i)
				if not cfg.rotate or held then
					return
				end

				if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
					return
				end

				held = true

				latch(1)

				col.frame.ScrollingEnabled = false

				visualsui:chime("tap")

				anim(ring, soft, { Transparency = 0.4 })

				local last = uis:GetMouseLocation()

				while held and (uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or i.UserInputState ~= Enum.UserInputState.End) do
					local now = uis:GetMouseLocation()
					local d = now - last

					last = now

					if d.X ~= 0 or d.Y ~= 0 then
						item.yaw = (item.yaw - d.X * cfg.sens) % 360
						item.pitch = math.clamp(item.pitch - d.Y * cfg.sens, -80, 80)

						if ready then
							place()
						end
					end

					task.wait()
				end

				held = false

				col.frame.ScrollingEnabled = true

				latch(-1)

				anim(ring, soft, { Transparency = 0.74 })
			end)

			conn(grab.InputEnded, function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					held = false
				end
			end)

			conn(uis.InputEnded, function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					held = false
				end
			end)

			conn(grab.MouseEnter, function()
				anim(ring, soft, { Transparency = 0.55 })
			end)

			conn(grab.MouseLeave, function()
				if not held then
					anim(ring, soft, { Transparency = 0.74 })
				end
			end)

			function item:set(y, p)
				if tonumber(y) then
					item.yaw = tonumber(y) % 360
				end

				if tonumber(p) then
					item.pitch = math.clamp(tonumber(p), -80, 80)
				end

				if ready then
					place()
				end
			end

			function item:get()
				return item.yaw, item.pitch, item.zoom
			end

			function item:setzoom(v)
				item.zoom = math.clamp(tonumber(v) or 1, 0.35, 4)

				if ready then
					place()
				end
			end

			function item:setspin(v)
				cfg.spin = tonumber(v) or 0
			end

			function item:setfov(v)
				cam.FieldOfView = math.clamp(tonumber(v) or 45, 10, 100)

				fit()

				if ready then
					place()
				end
			end

			function item:reset()
				item.yaw = tonumber(cfg.yaw) or 0
				item.pitch = math.clamp(tonumber(cfg.pitch) or 0, -80, 80)
				item.zoom = math.clamp(tonumber(cfg.zoom) or 1, 0.35, 4)

				fit()

				if ready then
					place()
				end
			end

			function item:refresh()
				wait0 = 0

				wipe()
			end

			function item:redraw()
				nudge()
			end

			function item:onrender(fn)
				if type(fn) ~= "function" then
					return function() end
				end

				table.insert(hooks, fn)

				return function()
					local at = table.find(hooks, fn)

					if at then
						table.remove(hooks, at)
					end
				end
			end

			function item:project(v3)
				if typeof(v3) ~= "Vector3" then
					return Vector2.new(), false
				end

				local x, y, front = cast(v3)

				if not front then
					return Vector2.new(), false
				end

				local at, sz = bay()

				return Vector2.new(x, y), x >= at.X and y >= at.Y and x <= at.X + sz.X and y <= at.Y + sz.Y
			end

			function item:rect(target, loose)
				local m = target or item.model

				if not item.active or not m or not m.Parent then
					return nil
				end

				local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
				local hit = false

				local function chew(part)
					if part.Transparency >= 1 or part.Size.Magnitude <= 0 then
						return true
					end

					local half = part.Size * 0.5

					for i = 1, 8 do
						local x, y, front = cast(part.CFrame * (nooks[i] * half))

						if not front then
							return false
						end

						x1, y1 = math.min(x1, x), math.min(y1, y)
						x2, y2 = math.max(x2, x), math.max(y2, y)
					end

					hit = true

					return true
				end

				if m:IsA("BasePart") then
					if not chew(m) then
						return nil
					end
				elseif m == item.model then
					local map = item.parts

					for i = 1, #map do
						local part = map[i][2]

						if part.Parent and not chew(part) then
							return nil
						end
					end
				else
					for _, o in next, m:GetDescendants() do
						if o:IsA("BasePart") and not chew(o) then
							return nil
						end
					end
				end

				if not hit then
					return nil
				end

				if not loose then
					local at, sz = bay()

					x1, y1 = math.max(x1, at.X), math.max(y1, at.Y)
					x2, y2 = math.min(x2, at.X + sz.X), math.min(y2, at.Y + sz.Y)

					if x2 - x1 < 1 or y2 - y1 < 1 then
						return nil
					end
				end

				return x1, y1, x2 - x1, y2 - y1
			end

			function item:onscreen()
				local at, sz = bay()

				return at, sz, item.active
			end

			if cfg.reset then
				local nib = new("ImageButton", {
					Name = rnd(),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(20, 20),
					BackgroundColor3 = th.head,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Image = icon("refresh-cw"),
					ImageColor3 = th.dim,
					ImageTransparency = 0.25,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 8,
				}, strip)

				round(nib, 5)

				conn(nib.MouseEnter, function()
					anim(nib, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.4 })
				end)

				conn(nib.MouseLeave, function()
					anim(nib, soft, { ImageTransparency = 0.25, ImageColor3 = th.dim, BackgroundTransparency = 1 })
				end)

				conn(nib.MouseButton1Click, function()
					nib.ImageColor3 = th.accent

					anim(nib, soft, { ImageColor3 = th.dim })

					visualsui:chime("tap")

					item:reset()
					item:refresh()
				end)
			end

			conn(lp.CharacterAdded, stale)

			conn(lp.CharacterRemoving, stale)

			return item
		end

		return api
	end

	local function board(trail)
		local pg = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 4,
		}, attic)

		return pg, attach(pg, trail)
	end

	local function pick(t)
		if live == t then
			return
		end

		if live then
			live.hit(false)

			visualsui:chime("tab")
		end

		live = t
		win.active = t
		t.hit(true)
	end

	local function row(parent, cfg, depth, ord)
		local deep = depth > 0
		local tall = (cfg.tip ~= "" and (deep and 32 or 40)) or (deep and 24 or 30)
		local pad = 8 + depth * 9
		local isz = deep and 13 or 16
		local tx = pad + isz + 7
		local r = { pad = 8 }

		r.head = new("Frame", {
			Name = rnd(),
			Size = UDim2.new(1, 0, 0, tall),
			BackgroundColor3 = th.side,
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			LayoutOrder = ord,
			ZIndex = 7,
		}, parent)

		round(r.head, 6)

		r.edge = new("UIStroke", { Color = th.line, Transparency = 1 }, r.head)

		r.tint = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = th.panel,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, r.head)

		round(r.tint, 6)

		fade(r.tint, 0, {
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.7, 0.25),
			NumberSequenceKeypoint.new(1, 0.55),
		})

		r.bar = new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 1, 0.5, 0),
			Size = UDim2.new(0, 3, 0, 0),
			BackgroundColor3 = th.accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, r.head)

		new("UICorner", { CornerRadius = UDim.new(1, 0) }, r.bar)

		r.img = new("ImageLabel", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, pad, 0.5, 0),
			Size = UDim2.fromOffset(isz, isz),
			BackgroundTransparency = 1,
			Image = icon(cfg.icon),
			ImageColor3 = th.dim,
			ImageTransparency = 0.35,
			ZIndex = 8,
		}, r.head)

		if cfg.tip ~= "" then
			r.nm = new("TextLabel", {
				Name = rnd(),
				Position = UDim2.new(0, tx, 0, deep and 3 or 5),
				Size = UDim2.new(1, -tx - r.pad, 0, deep and 14 or 16),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.name,
				TextColor3 = th.dim,
				TextSize = deep and 12 or 13,
				TextTransparency = 0.4,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 8,
			}, r.head)

			r.ds = new("TextLabel", {
				Name = rnd(),
				Position = UDim2.new(0, tx, 0, deep and 16 or 21),
				Size = UDim2.new(1, -tx - r.pad, 0, 11),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.tip,
				TextColor3 = th.dim,
				TextSize = 9,
				TextTransparency = 0.7,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 8,
			}, r.head)
		else
			r.nm = new("TextLabel", {
				Name = rnd(),
				Position = UDim2.new(0, tx, 0, 0),
				Size = UDim2.new(1, -tx - r.pad, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = cfg.name,
				TextColor3 = th.dim,
				TextSize = deep and 12 or 13,
				TextTransparency = 0.4,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 8,
			}, r.head)
		end

		r.btn = new("ImageButton", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ZIndex = 9,
		}, r.head)

		function r.reserve(px)
			r.pad = px
			r.nm.Size = UDim2.new(1, -tx - px, r.nm.Size.Y.Scale, r.nm.Size.Y.Offset)

			if r.ds then
				r.ds.Size = UDim2.new(1, -tx - px, 0, 11)
			end
		end

		function r.paint(sel)
			r.sel = sel

			anim(r.tint, soft, { BackgroundTransparency = sel and 0.12 or 1 })
			anim(r.edge, soft, { Transparency = sel and 0.72 or 1 })
			anim(r.bar, soft, { Size = UDim2.new(0, 3, 0, sel and math.floor(tall * 0.55) or 0), BackgroundTransparency = sel and 0.05 or 1 })
			anim(r.img, soft, { ImageTransparency = sel and 0 or 0.35, ImageColor3 = sel and th.text or th.dim })
			anim(r.nm, soft, { TextTransparency = sel and 0 or 0.4, TextColor3 = sel and th.text or th.dim })

			if r.ds then
				anim(r.ds, soft, { TextTransparency = sel and 0.4 or 0.7 })
			end
		end

		conn(r.head.MouseEnter, function()
			if not r.sel then
				anim(r.tint, soft, { BackgroundTransparency = 0.55 })
				anim(r.nm, soft, { TextTransparency = 0.15 })
				anim(r.img, soft, { ImageTransparency = 0.15 })
			end
		end)

		conn(r.head.MouseLeave, function()
			if not r.sel then
				anim(r.tint, soft, { BackgroundTransparency = 1 })
				anim(r.nm, soft, { TextTransparency = 0.4 })
				anim(r.img, soft, { ImageTransparency = 0.35 })
			end
		end)

		return r
	end

	function win:tab(cfg)
		cfg = params(cfg, {
			name = "tab",
			icon = "",
			tip = "",
			open = false,
		})

		order += 1

		local holder = new("Frame", {
			Name = rnd(),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = order,
			ZIndex = 7,
		}, tabs)

		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
		}, holder)

		local r = row(holder, cfg, 0, 1)

		local arrow = new("ImageLabel", {
			Name = rnd(),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(13, 13),
			BackgroundTransparency = 1,
			Image = icon("chevron-down"),
			ImageColor3 = th.dim,
			ImageTransparency = 1,
			Rotation = 0,
			Visible = false,
			ZIndex = 8,
		}, r.head)

		local kids = new("Frame", {
			Name = rnd(),
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = 2,
			ZIndex = 7,
		}, holder)

		local klist = new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
		}, kids)

		local pg, px = board(cfg.name)

		local tab = {
			name = cfg.name,
			page = pg,
			subs = {},
			open = false,
			head = r.head,
		}

		function tab:section(c)
			return px:section(c)
		end

		function tab:color(c)
			return px:color(c)
		end

		function tab:configs(c)
			return px:configs(c)
		end

		function tab:clone(c)
			return px:clone(c)
		end

		function tab:gallery(c)
			return px:gallery(c)
		end

		tab.hit = function(sel)
			r.paint(sel)

			if sel then
				pg.Parent = pages
				pg.Visible = true

				px.reveal()
			else
				pg.Visible = false
				pg.Parent = attic

				px.settle()
			end
		end

		local function fit(instant)
			local h1 = tab.open and acs(klist).Y or 0

			if instant then
				kids.Size = UDim2.new(1, 0, 0, h1)

				return
			end

			local h0 = kids.Size.Y.Offset

			flow(kids, 0.34, tab.open and outq or inq, function(k)
				kids.Size = UDim2.new(1, 0, 0, h0 + (h1 - h0) * k)
			end)

		end

		conn(klist:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			if tab.open then
				fit(true)
			end
		end)

		function tab:setopen(v)
			tab.open = v and true or false

			fit(false)

			local r0, r1 = arrow.Rotation, tab.open and 180 or 0

			flow(arrow, 0.36, outq, function(k)
				arrow.Rotation = r0 + (r1 - r0) * k
			end)
		end

		function tab:select()
			pick(tab)
		end

		function tab:sub(scfg)
			scfg = params(scfg, {
				name = "sub",
				icon = "",
				tip = "",
			})

			local sr = row(kids, scfg, 1, #tab.subs + 1)

			local spg, spx = board(cfg.name .. "|" .. scfg.name)

			local sub = {
				name = scfg.name,
				page = spg,
				head = sr.head,
			}

			function sub:section(c)
				return spx:section(c)
			end

			function sub:color(c)
				return spx:color(c)
			end

			function sub:configs(c)
				return spx:configs(c)
			end

			function sub:clone(c)
				return spx:clone(c)
			end

			function sub:gallery(c)
				return spx:gallery(c)
			end

			sub.hit = function(sel)
				sr.paint(sel)

				if sel then
					spg.Parent = pages
					spg.Visible = true

					spx.reveal()
				else
					spg.Visible = false
					spg.Parent = attic

					spx.settle()
				end
			end

			function sub:select()
				pick(sub)
			end

			conn(sr.btn.MouseButton1Click, function()
				pick(sub)
			end)

			table.insert(tab.subs, sub)

			if not arrow.Visible then
				arrow.Visible = true
				r.reserve(26)
				anim(arrow, soft, { ImageTransparency = 0.35 })
			end

			if cfg.open and not tab.open then
				tab:setopen(true)
			end

			return sub
		end

		conn(r.btn.MouseButton1Click, function()
			if #tab.subs > 0 then
				local wasOpen = tab.open
				tab:setopen(not wasOpen)

				-- Closing a group must not select its parent first: adapters that
				-- restore the last subpage would immediately open it again.
				if wasOpen then
					return
				end
			end

			pick(tab)
		end)

		if not live then
			pick(tab)
		end

		table.insert(win.list, tab)

		return tab
	end

	bgnet:mark(split)

	drag(grip, shell, 0.14)

	win.shell = shell
	win.root = root
	win.side = side
	win.body = body
	win.pages = pages
	win.tabs = tabs
	win.net = bgnet


	function win:mark(o)
		bgnet:mark(o)
	end

	function win:render(v)
		win.open = v and true or false

		local from = root.GroupTransparency
		local to = win.open and 0 or 1

		visualsui.shown = win.open

		if not win.open then
			-- closing is instant, on purpose: you press the key to get the
			-- menu out of the way, and a quarter second of fade is a quarter
			-- second of it still being in the way. The frame and its shadow
			-- go first: the shadow left behind on its own was a dark square
			-- where the menu had been.
			local ride = rides[root]

			if ride then
				ride:Disconnect()
				rides[root] = nil
			end

			shell.Visible = false

			-- numeric on purpose: the obfuscated build lost the global
			-- `next` in this function and the close stopped right here
			for i = 1, #aura do
				aura[i].Transparency = 1
			end

			root.GroupTransparency = 1
			bgnet.on = false

			pcall(visualsui.chime, visualsui, "close")
			pcall(visualsui.wake, visualsui)

			return
		end

		pcall(visualsui.chime, visualsui, "open")
		pcall(visualsui.wake, visualsui)

		shell.Visible = true
		bgnet.on = true

		flow(root, 0.34, outq, function(k)
			local a = from + (to - from) * k

			root.GroupTransparency = a

			for i = 1, #aura do
				aura[i].Transparency = halo[i] + (1 - halo[i]) * a
			end
		end)
	end

	function win:toggle()
		win:render(not win.open)
	end

	conn(shell:GetPropertyChangedSignal("Visible"), function()
		if shell.Visible and not win.open then
			shell.Visible = false
		end
	end)

	function win:setlogo(v)
		logo.Image = tostring(v)
	end

	function win:setsize(v)
		win.size = v

		if win.open then
			anim(shell, med, { Size = v })
		else
			shell.Size = v
		end
	end

	function win:setbind(v)
		if typeof(v) == "EnumItem" then
			win.bind = v
			bindMenuAction()

			return
		end

		if type(v) == "string" then
			local ok, k = pcall(function()
				return Enum.KeyCode[v]
			end)

			if ok and typeof(k) == "EnumItem" then
				win.bind = k
				bindMenuAction()
			end
		end
	end

	bindMenuAction()
	conn(shell.Destroying, function()
		pcall(function() ContextActionService:UnbindAction(bindActionName) end)
	end)

	conn(body.MouseEnter, function()
		visualsui.hover = true
	end)

	conn(body.MouseLeave, function()
		visualsui.hover = false
	end)

	table.insert(visualsui.wins, win)
	task.defer(function() win:render(true) end)

	return win
end

visualsui.browsers = {}

local shade = supports("UIShadow")

local decoder = nil

local function unb64(s)
	if decoder then
		local ok, res = pcall(decoder, s)

		return (ok and type(res) == "string") and res or nil
	end

	local env = getgenv()

	for _, fn in next, {
		crypt and crypt.base64decode,
		crypt and crypt.base64 and crypt.base64.decode,
		crypt and crypt.base64_decode,
		env.base64 and env.base64.decode,
		env.base64_decode,
		env.base64decode,
	} do
		if type(fn) == "function" then
			local ok, res = pcall(fn, s)

			if ok and type(res) == "string" then
				decoder = fn

				return res
			end
		end
	end

	return nil
end

local function socket(url)
	local env = getgenv()

	for _, fn in next, {
		env.WebSocket and env.WebSocket.connect,
		env.syn and env.syn.websocket and env.syn.websocket.connect,
		env.websocket and env.websocket.connect,
	} do
		if type(fn) == "function" then
			local ok, res = pcall(fn, url)

			if ok and res then
				return res
			end
		end
	end

	return nil
end

function visualsui:browser(cfg)
	local th = visualsui.theme

	cfg = params(cfg, {
		name = "browser",
		url = "https://inertiahub.xyz",
		size = Vector2.new(580, 430),
		min = Vector2.new(340, 260),
		host = "ws://127.0.0.1:8787",
		fps = 30,
		retry = 3,
		callback = nil,
	})

	local wide = math.max(math.floor(cfg.size.X), cfg.min.X)
	local high = math.max(math.floor(cfg.size.Y), cfg.min.Y)

	local shell = new("Frame", {
		Name = rnd(),
		Active = true,
		Position = UDim2.new(0.5, -math.floor(wide * 0.5), 0.5, -math.floor(high * 0.5)),
		Size = UDim2.fromOffset(wide, high),
		BackgroundColor3 = th.bg,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 60,
	}, scr)

	shrink(shell)

	round(shell, 9)

	new("UIStroke", { Color = th.line, Transparency = 0.55 }, shell)

	if shade then
		new("UIShadow", {
			Color = th.bg,
			BlurRadius = UDim.new(0, 26),
			Offset = UDim2.fromOffset(0, 6),
			Spread = UDim2.fromOffset(-4, -4),
			Transparency = 0.4,
			ZIndex = -1,
		}, shell)
	end

	local head = new("Frame", {
		Name = rnd(),
		Active = true,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = th.head,
		BorderSizePixel = 0,
		ZIndex = 61,
	}, shell)

	round(head, 9)

	new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 9),
		BackgroundColor3 = th.head,
		BorderSizePixel = 0,
		ZIndex = 61,
	}, head)

	local rule = new("Frame", {
		Name = rnd(),
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = th.accent,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 62,
	}, shell)

	fade(rule, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.2),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.88, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})

	local function nib(x, art, side)
		local b = new("ImageButton", {
			Name = rnd(),
			AnchorPoint = Vector2.new(side and 1 or 0, 0.5),
			Position = UDim2.new(side and 1 or 0, x, 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = th.panel,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = icon(art),
			ImageColor3 = th.dim,
			ImageTransparency = 0.25,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 63,
		}, head)

		round(b, 6)

		conn(b.MouseEnter, function()
			anim(b, soft, { ImageTransparency = 0, ImageColor3 = th.text, BackgroundTransparency = 0.35 })
		end)

		conn(b.MouseLeave, function()
			anim(b, soft, { ImageTransparency = 0.25, ImageColor3 = th.dim, BackgroundTransparency = 1 })
		end)

		return b
	end

	local rear = nib(8, "chevron-right")
	local fore = nib(32, "chevron-right")
	local spin = nib(56, "refresh-cw")
	local shut = nib(-8, "x", true)

	rear.Rotation = 180

	local bar = new("TextBox", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 82, 0.5, 0),
		Size = UDim2.new(1, -118, 0, 24),
		BackgroundColor3 = th.bg,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.GothamMedium,
		PlaceholderText = "type a link",
		PlaceholderColor3 = th.dim,
		Text = cfg.url,
		TextColor3 = th.text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 63,
	}, head)

	round(bar, 6)

	pcall(function()
		bar.FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Medium)
	end)

	new("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, bar)

	local brim = new("UIStroke", { Color = th.line, Transparency = 0.6 }, bar)

	local stage = new("Frame", {
		Name = rnd(),
		Position = UDim2.fromOffset(8, 42),
		Size = UDim2.new(1, -16, 1, -68),
		BackgroundColor3 = th.bg,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 61,
	}, shell)

	round(stage, 7)

	new("UIStroke", { Color = th.line, Transparency = 0.72 }, stage)

	local sheet = new("ImageLabel", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ImageTransparency = 1,
		ResampleMode = Enum.ResamplerMode.Default,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 62,
	}, stage)

	round(sheet, 7)

	local note = new("TextLabel", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -40, 0, 40),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "host offline",
		TextColor3 = th.dim,
		TextSize = 12,
		TextTransparency = 0.25,
		TextWrapped = true,
		ZIndex = 63,
	}, stage)

	local veil = new("ImageButton", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ZIndex = 64,
	}, stage)

	local keys = new("TextBox", {
		Name = rnd(),
		Position = UDim2.fromOffset(-40, -40),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		TextTransparency = 1,
		ZIndex = 61,
	}, shell)

	local foot = new("TextLabel", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -6),
		Size = UDim2.new(1, -46, 0, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = "idle",
		TextColor3 = th.dim,
		TextSize = 11,
		TextTransparency = 0.3,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 62,
	}, shell)

	local grip = new("ImageButton", {
		Name = rnd(),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Image = icon("move"),
		ImageColor3 = th.dim,
		ImageTransparency = 0.45,
		Rotation = 45,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 63,
	}, shell)

	local api = {
		shell = shell,
		stage = stage,
		image = sheet,
		url = cfg.url,
		open = false,
		live = false,
		host = cfg.host,
	}

	local sock, ed, want, hot, tick, moved = nil, nil, Vector2.zero, false, 0, 0
	local browserGeneration, killed, dialing = 0, false, false
	local socketConnections = {}
	local asvc = nil
	local mist, ghost = {}, nil

	local function tally(o)
		if o:IsA("UIStroke") or o:IsA("UIShadow") then
			table.insert(mist, { o = o, k = "Transparency", b = o.Transparency })
		elseif o:IsA("TextLabel") or o:IsA("TextBox") or o:IsA("TextButton") then
			table.insert(mist, { o = o, k = "BackgroundTransparency", b = o.BackgroundTransparency })
			table.insert(mist, { o = o, k = "TextTransparency", b = o.TextTransparency })
		elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
			table.insert(mist, { o = o, k = "BackgroundTransparency", b = o.BackgroundTransparency })

			local rec = { o = o, k = "ImageTransparency", b = o.ImageTransparency }

			table.insert(mist, rec)

			if o == sheet then
				ghost = rec
			end
		elseif o:IsA("GuiObject") then
			table.insert(mist, { o = o, k = "BackgroundTransparency", b = o.BackgroundTransparency })
		end
	end

	local function mask(a)
		for i = 1, #mist do
			local r = mist[i]

			if r.o.Parent then
				r.o[r.k] = r.b + (1 - r.b) * a
			end
		end
	end

	pcall(function()
		asvc = cloneref(game:GetService("AssetService"))
	end)

	local function tell(txt)
		if foot.Text ~= txt then
			foot.Text = txt
		end
	end

	local function push(msg)
		if not sock then
			return false
		end

		local ok = pcall(function()
			sock:Send(msg)
		end)

		if not ok then
			api.live = false
		end

		return ok
	end

	local function canvas(w, h)
		if killed or not api.open or type(w) ~= "number" or type(h) ~= "number" or w < 1 or h < 1 or w > 1024 or h > 1024 or w % 1 ~= 0 or h % 1 ~= 0 then return false end
		if not asvc then
			return false
		end

		local ok, res = pcall(function()
			return asvc:CreateEditableImage({ Size = Vector2.new(w, h) })
		end)

		if not ok or not res then
			return false
		end

		local bound = pcall(function()
			sheet.ImageContent = Content.fromObject(res)
		end)

		if not bound then
			bound = pcall(function()
				res.Parent = sheet
			end)
		end

		if not bound then
			pcall(function()
				res:Destroy()
			end)

			return false
		end

		if ed then
			pcall(function()
				ed:Destroy()
			end)
		end

		ed = res
		want = Vector2.new(w, h)

		sheet.ImageTransparency = 0
		note.Visible = false

		return true
	end

	local function blit(x, y, w, h, blob)
		if killed or not api.open or not x or not y or not w or not h or x < 0 or y < 0 or w < 1 or h < 1
			or x % 1 ~= 0 or y % 1 ~= 0 or w % 1 ~= 0 or h % 1 ~= 0 or x+w > want.X or y+h > want.Y or type(blob) ~= "string" or #blob > 8*1024*1024 then return end
		if not ed then
			return
		end

		local raw = unb64(blob)
		local need = w * h * 4

		if not raw or #raw < need then
			return
		end

		if #raw > need then
			raw = string.sub(raw, 1, need)
		end

		pcall(function()
			ed:WritePixelsBuffer(Vector2.new(x, y), Vector2.new(w, h), buffer.fromstring(raw))
		end)
	end

	local function fitted()
		local s = stage.AbsoluteSize
		local w = math.clamp(math.floor(s.X / 8) * 8, 128, 1024)
		local h = math.clamp(math.floor(s.Y / 8) * 8, 128, 1024)

		return w, h
	end

	local function relay()
		local w, h = fitted()

		if want.X ~= w or want.Y ~= h then
			push("size\1" .. w .. "\1" .. h)
		end
	end

	local function eat(msg)
		if killed or not visualsui.alive or not api.open or type(msg) ~= "string" or #msg > 8*1024*1024 then return end
		local kind = string.match(msg, "^(%a+)")

		if kind == "f" then
			local x, y, w, h, blob = string.match(msg, "^f\1(%-?%d+)\1(%-?%d+)\1(%d+)\1(%d+)\1(.*)$")

			if blob then
				blit(tonumber(x), tonumber(y), tonumber(w), tonumber(h), blob)
			end
		elseif kind == "s" then
			local w, h = string.match(msg, "^s\1(%d+)\1(%d+)$")

			if w then
				canvas(tonumber(w), tonumber(h))
			end
		elseif kind == "u" then
			local u = string.sub(msg, 3)

			api.url = u

			if not bar:IsFocused() then
				bar.Text = u
			end
		elseif kind == "t" then
			tell(string.sub(msg, 3))
		elseif kind == "e" then
			tell(string.sub(msg, 3))
		end
	end

	local function drop()
		browserGeneration += 1
		dialing = false
		for _, connection in ipairs(socketConnections) do connection:Disconnect() end
		table.clear(socketConnections)
		if sock then
			local dead = sock

			sock = nil

			pcall(function()
				dead:Close()
			end)
		end

		api.live = false
		want = Vector2.zero

		if ed then
			pcall(function()
				ed:Destroy()
			end)

			ed = nil
		end

		sheet.ImageTransparency = 1
		note.Visible = true
	end

	local function dial()
		if sock or dialing or killed or not visualsui.alive or not api.open then
			return
		end

		note.Text = "connecting to " .. api.host
		note.Visible = true
		local generation = browserGeneration
		dialing = true

		local s = socket(api.host)
		if generation ~= browserGeneration or killed or not visualsui.alive or not api.open then if s then pcall(function() s:Close() end) end; return end
		dialing = false

		if not s then
			note.Text = "no host at " .. api.host .. "\nstart webhost.py and reopen"

			return
		end

		sock = s
		api.live = true

		pcall(function()
			socketConnections[#socketConnections+1] = s.OnMessage:Connect(function(msg) if sock == s then eat(msg) end end)
		end)

		pcall(function()
			socketConnections[#socketConnections+1] = s.OnClose:Connect(function()
				if sock == s then
					drop()

					note.Text = "host closed the link"
				end
			end)
		end)

		local w, h = fitted()

		push("fps\1" .. math.clamp(math.floor(cfg.fps), 1, 60))
		push("size\1" .. w .. "\1" .. h)
		push("nav\1" .. api.url)

		tell("linked")
	end

	local function place()
		local m = uis:GetMouseLocation()
		local at = sheet.AbsolutePosition + inset()
		local sz = sheet.AbsoluteSize

		if sz.X < 1 or sz.Y < 1 then
			return nil
		end

		return math.clamp((m.X - at.X) / sz.X, 0, 1), math.clamp((m.Y - at.Y) / sz.Y, 0, 1)
	end

	function api:go(u)
		u = tostring(u or "")

		if not string.match(u, "%S") then
			return
		end

		if not string.find(u, "://", 1, true) then
			u = (string.find(u, "%.") and not string.find(u, "%s")) and ("https://" .. u) or ("https://www.google.com/search?q=" .. (string.gsub(u, "%s+", "+")))
		end
		if not u:match("^https?://") or #u > 4096 then return false end

		api.url = u
		bar.Text = u

		tell("loading")
		push("nav\1" .. u)
	end

	function api:render(v)
		if killed or not visualsui.alive then return end
		v = v and true or false

		if api.open == v then
			return
		end

		api.open = v
		browserGeneration += 1
		local generation = browserGeneration

		visualsui:chime(v and "open" or "close")

		if ghost then
			ghost.b = sheet.ImageTransparency
		end

		if v then
			mask(1)

			shell.Visible = true

			task.defer(dial)

			flow(shell, 0.34, outq, function(k)
				mask(1 - k)
			end)
		else
			flow(shell, 0.26, inq, function(k)
				mask(k)

				if k >= 1 then
					shell.Visible = false

					mask(0)
				end
			end)

			task.delay(0.26, function() if generation == browserGeneration and not api.open and not killed then drop() end end)
		end

		if cfg.callback then
			callback(cfg.callback, v)
		end
	end

	function api:toggle()
		api:render(not api.open)
	end

	function api:sethost(v)
		api.host = tostring(v or api.host)

		if api.open then
			drop()
			task.defer(dial)
		end
	end

	function api:kill()
		if killed then return end
		killed, api.open = true, false
		drop()
		local index = table.find(visualsui.browsers, api)
		if index then table.remove(visualsui.browsers,index) end

		shell:Destroy()
	end

	conn(shut.MouseButton1Click, function()
		api:render(false)
	end)

	conn(rear.MouseButton1Click, function()
		visualsui:chime("flip")

		push("back")
	end)

	conn(fore.MouseButton1Click, function()
		visualsui:chime("flip")

		push("fwd")
	end)

	conn(spin.MouseButton1Click, function()
		visualsui:chime("tap")

		push("reload")
	end)

	conn(bar.FocusLost, function(enter)
		anim(brim, soft, { Transparency = 0.6 })

		if enter then
			api:go(bar.Text)
		end
	end)

	conn(bar.Focused, function()
		anim(brim, soft, { Transparency = 0.3 })
	end)

	conn(veil.MouseButton1Click, function()
		local x, y = place()

		if x then
			visualsui:chime("tap")

			push("click\1" .. string.format("%.5f\1%.5f", x, y) .. "\1l")

			pcall(function()
				keys:CaptureFocus()
			end)
		end
	end)

	conn(veil.MouseButton2Click, function()
		local x, y = place()

		if x then
			push("click\1" .. string.format("%.5f\1%.5f", x, y) .. "\1r")
		end
	end)

	conn(veil.InputChanged, function(i)
		if not api.live then
			return
		end

		if i.UserInputType == Enum.UserInputType.MouseWheel then
			local x, y = place()

			if x then
				push("wheel\1" .. string.format("%.5f\1%.5f", x, y) .. "\1" .. (i.Position.Z > 0 and -120 or 120))
			end

			return
		end

		if i.UserInputType == Enum.UserInputType.MouseMovement then
			local now = os.clock()

			if now - moved < 0.06 then
				return
			end

			moved = now

			local x, y = place()

			if x then
				push("move\1" .. string.format("%.5f\1%.5f", x, y))
			end
		end
	end)

	conn(veil.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch or not api.live then
			return
		end

		local last = uis:GetMouseLocation()
		local born = os.clock()
		local slid = 0

		while i.UserInputState ~= Enum.UserInputState.End do
			local now = uis:GetMouseLocation()
			local d = now - last

			if math.abs(d.Y) >= 2 then
				local x, y = place()

				if x then
					push("wheel\1" .. string.format("%.5f\1%.5f", x, y) .. "\1" .. math.floor(-d.Y * 3))
				end

				slid += math.abs(d.Y)
				last = now
			end

			task.wait()
		end

		if slid < 6 and os.clock() - born < 0.5 then
			local x, y = place()

			if x then
				push("click\1" .. string.format("%.5f\1%.5f", x, y) .. "\1l")
			end
		end
	end)

	conn(keys:GetPropertyChangedSignal("Text"), function()
		local txt = keys.Text

		if txt == "" or not api.live then
			return
		end

		keys.Text = ""

		push("text\1" .. txt)
	end)

	conn(uis.InputBegan, function(i, typing)
		if not api.open or not api.live or not keys:IsFocused() then
			return
		end

		local name = keyname(i.KeyCode)

		if name == "Enter" or name == "Bksp" or name == "Tab" or name == "Del" or name == "Up" or name == "Down" or name == "Left" or name == "Right" then
			push("key\1" .. name)
		end
	end)

	conn(grip.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		if hot then
			return
		end

		hot = true

		latch(1)

		local start = uis:GetMouseLocation()
		local base = asz(shell)
		local w0, h0 = base.X, base.Y
		local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)) / sc

		anim(grip, soft, { ImageTransparency = 0, ImageColor3 = th.text })

		while hot and (uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or i.UserInputState ~= Enum.UserInputState.End) do
			local d = (uis:GetMouseLocation() - start) / sc

			shell.Size = UDim2.fromOffset(
				math.clamp(w0 + d.X, cfg.min.X, math.max(cfg.min.X, vp.X - 16)),
				math.clamp(h0 + d.Y, cfg.min.Y, math.max(cfg.min.Y, vp.Y - 16))
			)

			task.wait()
		end

		hot = false

		latch(-1)

		anim(grip, soft, { ImageTransparency = 0.45, ImageColor3 = th.dim })

		relay()
	end)

	conn(grip.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			hot = false
		end
	end)

	conn(rs.Heartbeat, function()
		if not api.open then
			return
		end

		local now = os.clock()

		if now - tick < cfg.retry then
			return
		end

		tick = now

		if not sock then
			dial()
		elseif not hot then
			relay()
		end
	end)

	tally(shell)

	for _, o in next, shell:GetDescendants() do
		tally(o)
	end

	mask(1)

	drag(head, shell, 0.1)

	table.insert(visualsui.browsers, api)

	return api
end

local popper = nil

function visualsui:closepopup()
	if popper then
		popper.kill()
		popper = nil
	end
end

function visualsui:popup(cfg)
	cfg = type(cfg) == "table" and cfg or {}

	local rows = type(cfg.items) == "table" and cfg.items or {}
	local sliders = {}
	for _, slider in ipairs(type(cfg.sliders) == "table" and cfg.sliders or {}) do
		if type(slider) == "table" and #sliders < 8 then sliders[#sliders + 1] = slider end
	end
	if #sliders == 0 and type(cfg.slider) == "table" then sliders[1] = cfg.slider end
	local popupConnections = {}
	local function conn(signal, fn)
		local connection = signal:Connect(fn)
		popupConnections[#popupConnections + 1] = connection
		return connection
	end

	visualsui:closepopup()

	if (#rows == 0 and #sliders == 0) or not visualsui.alive then
		return
	end

	local vs = scr.AbsoluteSize
	local room = vs / sc
	local wide = math.clamp(math.floor(tonumber(cfg.width) or 170), 140, math.max(math.floor(room.X) - 24, 140))
	local crown = 32
	local body = #rows * 27 + 14 + #sliders * 48
	local tall = math.clamp(crown + body, 64, math.max(math.floor(room.Y) - 24, 64))
	local m = uis:GetMouseLocation()
	local ax = math.floor(tonumber(cfg.x) or m.X)
	local ay = math.floor(tonumber(cfg.y) or m.Y)
	local px = math.clamp(ax, 8, math.max(vs.X - wide * sc - 8, 8))
	local py = math.clamp(ay, 8, math.max(vs.Y - tall * sc - 8, 8))

	local pit = deep and new("Frame", {
		Name = rnd(),
		Position = UDim2.fromOffset(px, py),
		Size = UDim2.fromOffset(wide, tall),
		BackgroundColor3 = th.panel,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 399,
	}, scr) or nil

	local cast = pit and new("UIShadow", {
		Color = th.bg,
		BlurRadius = UDim.new(0, 14),
		Offset = UDim2.fromOffset(0, 4),
		Spread = UDim2.fromOffset(-2, -2),
		Transparency = 1,
		ZIndex = -1,
	}, pit) or nil

	if pit then
		round(pit, 7)
		shrink(pit)
	end

	local husk = new("CanvasGroup", {
		Name = cfg.name or rnd(),
		Position = UDim2.fromOffset(px, py),
		Size = UDim2.fromOffset(wide, tall),
		BackgroundColor3 = th.panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupTransparency = 1,
		ZIndex = 400,
	}, scr)

	round(husk, 7)
	shrink(husk)

	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 178, 190)),
		}),
	}, husk)

	local brim = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 406,
	}, husk)

	round(brim, 7)

	new("UIStroke", { Color = th.line, Transparency = 0.6 }, brim)

	local pane = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 401,
	}, husk)

	local cap = new("Frame", {
		Name = rnd(),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = th.head,
		BorderSizePixel = 0,
		ZIndex = 401,
	}, pane)

	round(cap, 7)

	new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = th.head,
		BorderSizePixel = 0,
		ZIndex = 401,
	}, cap)

	new("ImageLabel", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Image = icon(cfg.icon or "ellipsis"),
		ImageColor3 = th.dim,
		ImageTransparency = 0.3,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 402,
	}, cap)

	new("TextLabel", {
		Name = rnd(),
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = tostring(cfg.title or ""),
		TextColor3 = th.text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 402,
	}, cap)

	local rule = new("Frame", {
		Name = rnd(),
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = th.accent,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 402,
	}, pane)

	fade(rule, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.2),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.88, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})

	local roll = new("ScrollingFrame", {
		Name = rnd(),
		-- Active: a popup list takes the finger itself; inactive, the drag
		-- fell through to the page under it and the whole tab scrolled
		Active = true,
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 1, -32),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 401,
	}, pane)

	local slab = new("Frame", {
		Name = rnd(),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 401,
	}, roll)

	new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 1),
	}, slab)

	new("UIPadding", {
		PaddingTop = UDim.new(0, 5),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 5),
		PaddingRight = UDim.new(0, 5),
	}, slab)

	local rec = { alive = true, frame = husk, release = {}, sliders = {} }

	local function shut(done)
		local from = husk.GroupTransparency

		flow(husk, 0.26, inq, function(k)
			local a = from + (1 - from) * k

			husk.GroupTransparency = a
			husk.Position = UDim2.fromOffset(px, py + math.floor(7 * k + 0.5))

			if pit then
				pit.BackgroundTransparency = a
				pit.Position = husk.Position
				cast.Transparency = 0.4 + 0.6 * a
			end

			if k >= 1 then
				husk.Visible = false

				if pit then
					pit.Visible = false
				end

				if done then
					done()
				end
			end
		end)
	end

	function rec.kill()
		if not rec.alive then
			return
		end

		rec.alive = false
		for _, finish in ipairs(rec.release) do finish() end
		for _, connection in ipairs(popupConnections) do connection:Disconnect() end
		table.clear(popupConnections)

		if rec.watch then
			pcall(function()
				rec.watch:Disconnect()
			end)

			rec.watch = nil
		end

		if rec.spin then
			pcall(function()
				rec.spin:Disconnect()
			end)

			rec.spin = nil
		end

		if rec.trail then
			pcall(function()
				rec.trail:Disconnect()
			end)

			rec.trail = nil
		end

		if not visualsui.alive or not husk.Parent then
			husk:Destroy()
			if pit then pit:Destroy() end
			return
		end
		shut(function()
			pcall(function()
				husk:Destroy()
			end)

			if pit then
				pcall(function()
					pit:Destroy()
				end)
			end
		end)
	end

	conn(husk.Destroying, rec.kill)
	for i = 1, #rows do
		local r = rows[i]
		local flip = r.on ~= nil
		local live = r.on == true

		local row = new("Frame", {
			Name = rnd(),
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = i,
			ZIndex = 402,
		}, slab)

		local box = flip and new("Frame", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 5, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = th.accent,
			BackgroundTransparency = live and 0.05 or 1,
			BorderSizePixel = 0,
			ZIndex = 403,
		}, row) or nil

		local edge = nil
		local tick = nil

		if box then
			round(box, 4)

			edge = new("UIStroke", { Color = th.line, Transparency = live and 1 or 0.2 }, box)

			tick = new("ImageLabel", {
				Name = rnd(),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(live and 12 or 6, live and 12 or 6),
				BackgroundTransparency = 1,
				Image = icon("check"),
				ImageColor3 = th.bg,
				ImageTransparency = live and 0 or 1,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 404,
			}, box)
		end

		local art = (not flip) and new("ImageLabel", {
			Name = rnd(),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 7, 0.5, 0),
			Size = UDim2.fromOffset(13, 13),
			BackgroundTransparency = 1,
			Image = icon(r.icon or "circle-dot"),
			ImageColor3 = th.dim,
			ImageTransparency = 0.3,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 403,
		}, row) or nil

		local lbl = new("TextLabel", {
			Name = rnd(),
			Position = UDim2.fromOffset(29, 0),
			Size = UDim2.new(1, -35, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = tostring(r.name or ""),
			TextColor3 = live and th.text or th.dim,
			TextSize = 13,
			TextTransparency = live and 0 or 0.35,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 403,
		}, row)

		local btn = new("ImageButton", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ZIndex = 405,
		}, row)

		local warm = false

		local function paint()
			if box then
				anim(box, soft, { BackgroundTransparency = live and 0.05 or (warm and 0.88 or 1) })
				anim(edge, soft, { Transparency = live and 1 or (warm and 0.05 or 0.2) })
				anim(tick, soft, {
					ImageTransparency = live and 0 or 1,
					Size = UDim2.fromOffset(live and 12 or 6, live and 12 or 6),
				})
			end

			if art then
				anim(art, soft, {
					ImageTransparency = warm and 0 or 0.3,
					ImageColor3 = warm and th.text or th.dim,
				})
			end

			anim(lbl, soft, {
				TextTransparency = (live or warm) and 0 or 0.35,
				TextColor3 = (live or warm) and th.text or th.dim,
			})
		end

		conn(btn.MouseEnter, function()
			warm = true

			paint()
		end)

		conn(btn.MouseLeave, function()
			warm = false

			paint()
		end)

		conn(btn.MouseButton1Click, function()
			local fn = r.callback

			if not flip then
				visualsui:chime("tap")

				if popper == rec then
					popper = nil
				end

				rec.kill()

				if type(fn) == "function" then
					task.spawn(fn, r)
				end

				return
			end

			visualsui:chime(live and "off" or "on")

			local res = nil

			if type(fn) == "function" then
				local ok, out = pcall(fn, r)

				if ok then
					res = out
				end
			end

			if type(res) == "boolean" then
				live = res
			else
				live = not live
			end

			r.on = live

			if not rec.alive then
				return
			end

			paint()
		end)
	end

	conn(slab:GetPropertyChangedSignal("AbsoluteSize"), function()
		roll.CanvasSize = UDim2.fromOffset(0, math.floor(asz(slab).Y + 0.5))
	end)

	for index, slider in ipairs(sliders) do
		local minimum = tonumber(slider.min) or 0
		local maximum = tonumber(slider.max) or 100
		local step = tonumber(slider.step) or 1
		if step ~= step or step <= 0 or step == math.huge then step = 1 end
		local precision = math.clamp(math.floor(tonumber(slider.precision) or 0), 0, 4)
		local value = math.clamp(tonumber(slider.value) or minimum, minimum, maximum)
		local srow = new("Frame", {
			Name = rnd(), Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1, BorderSizePixel = 0,
			LayoutOrder = #rows + index, ZIndex = 402,
		}, slab)

		new("TextLabel", {
			Name = rnd(), Position = UDim2.fromOffset(5, 1),
			Size = UDim2.new(1, -64, 0, 16), BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold, Text = tostring(slider.name or "size"),
			TextColor3 = th.dim, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 403,
		}, srow)

		local svalue = new("TextLabel", {
			Name = rnd(), AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -5, 0, 1), Size = UDim2.fromOffset(56, 16),
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
			TextColor3 = th.text, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 403,
		}, srow)

		local strack = new("Frame", {
			Name = rnd(), Position = UDim2.fromOffset(5, 25),
			Size = UDim2.new(1, -10, 0, 6), BackgroundColor3 = th.head,
			BorderSizePixel = 0, ZIndex = 403,
		}, srow)

		round(strack, 4)

		local sfill = new("Frame", {
			Name = rnd(), Size = UDim2.new(0, 6, 1, 0),
			BackgroundColor3 = th.accent, BorderSizePixel = 0, ZIndex = 404,
		}, strack)

		round(sfill, 4)

		local sgrab = new("ImageButton", {
			Name = rnd(), Position = UDim2.fromOffset(0, 18),
			Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
			ImageTransparency = 1, Active = true, ZIndex = 405,
		}, srow)

		local dragging, dragInput = false, nil
		local function finishDrag()
			if dragging then dragging = false; latch(-1) end
			dragInput = nil
		end
		rec.release[#rec.release + 1] = finishDrag
		local function paintSlider()
			local span = maximum - minimum
			local k = span > 0 and (value - minimum) / span or 0

			svalue.Text = (precision > 0 and string.format("%." .. precision .. "f", value) or tostring(math.floor(value + 0.5))) .. tostring(slider.suffix or "%")
			sfill.Size = UDim2.new(k, math.floor(6 * (1 - k) + 0.5), 1, 0)
		end

		local function setSlider(x)
			if not rec.alive then return end
			local p, size = strack.AbsolutePosition, strack.AbsoluteSize

			if size.X <= 0 then return end

			local raw = minimum + (maximum - minimum) * math.clamp((x - p.X) / size.X, 0, 1)
			local nextValue = math.clamp(minimum + math.floor((raw - minimum) / step + 0.5) * step, minimum, maximum)
			if precision > 0 then local factor = 10 ^ precision; nextValue = math.floor(nextValue * factor + 0.5) / factor end
			if nextValue == value then return end
			value = nextValue
			paintSlider()

			if type(slider.callback) == "function" then
				callback(function(v) if rec.alive then slider.callback(v) end end, value)
			end
		end

		local function inputX(input)
			return pointer(input).X
		end

		conn(sgrab.InputBegan, function(input)
			if not rec.alive or dragging then return end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then return end

			dragging = true
			dragInput = input
			latch(1)
			local ok, err = pcall(setSlider, inputX(input))
			if not ok then finishDrag(); warn("[visuals] popup slider: " .. tostring(err)) end
		end)

		conn(uis.InputChanged, function(input)
			if not rec.alive or not dragging then return end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement
				and input.UserInputType ~= Enum.UserInputType.Touch then return end

			if input.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then return end
			local ok, err = pcall(setSlider, inputX(dragInput))
			if not ok then finishDrag(); warn("[visuals] popup slider: " .. tostring(err)) end
		end)

		conn(uis.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or (input.UserInputType == Enum.UserInputType.Touch and input == dragInput) then
				finishDrag()
			end
		end)

		conn(sgrab.Destroying, finishDrag)
		rec.sliders[index] = {name=slider.name, grab=sgrab, track=strack, row=srow}
		paintSlider()
	end

	roll.CanvasSize = UDim2.fromOffset(0, body)

	local function open()
		husk.Visible = true

		if pit then
			pit.Visible = true
		end

		flow(husk, 0.34, outq, function(k)
			local a = 1 - k

			husk.GroupTransparency = a
			husk.Position = UDim2.fromOffset(px, py + math.floor(7 * (1 - k) + 0.5))

			if pit then
				pit.BackgroundTransparency = a
				pit.Position = husk.Position
				cast.Transparency = 0.4 + 0.6 * a
			end
		end)
	end

	local born = os.clock()

	local function stray(input)
		local kind = input.UserInputType
		if not rec.alive or os.clock() - born < 0.2 then
			return false
		end

		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseWheel then
			return false
		end

		if kind == Enum.UserInputType.Touch then
			local at, position, size = pointer(input), husk.AbsolutePosition, husk.AbsoluteSize
			return at.X < position.X - 4 or at.Y < position.Y - 4 or at.X > position.X + size.X + 4 or at.Y > position.Y + size.Y + 4
		end
		return not inside(husk, 4)
	end

	rec.watch = conn(uis.InputBegan, function(i)
		if not stray(i) then
			return
		end

		if popper == rec then
			popper = nil
		end

		rec.kill()
	end)

	rec.spin = conn(uis.InputChanged, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseWheel then
			return
		end

		if not stray(i) then
			return
		end

		if popper == rec then
			popper = nil
		end

		rec.kill()
	end)

	if typeof(cfg.follow) == "Instance" and cfg.follow:IsA("GuiObject") then
		local anchor = cfg.follow
		local base = anchor.AbsolutePosition

		rec.trail = conn(rs.RenderStepped, function()
			if not rec.alive then
				return
			end

			local gone = not anchor.Parent or not anchor.Visible

			if gone or (anchor.AbsolutePosition - base).Magnitude > 4 then
				if popper == rec then
					popper = nil
				end

				rec.kill()
			end
		end)
	end

	task.spawn(function()
		while rec.alive do
			if not visualsui.alive or not visualsui.shown then
				if popper == rec then
					popper = nil
				end

				rec.kill()

				break
			end

			task.wait(0.12)
		end
	end)

	popper = rec

	open()

	return rec
end

local asker = nil

function visualsui:closeask()
	if asker then
		asker.kill()
		asker = nil
	end
end

function visualsui:ask(cfg)
	cfg = params(cfg, {
		title = "input",
		icon = "keyboard",
		hint = "",
		text = "",
		accept = "ok",
		deny = "cancel",
		width = 268,
		callback = nil,
	})

	visualsui:closeask()
	visualsui:closepopup()

	if not visualsui.alive then
		return nil
	end

	local host = nil

	for _, w in next, visualsui.wins do
		if w.root and w.root.Parent and w.open then
			host = w
		end
	end

	if not host then
		return nil
	end

	local wide = math.clamp(math.floor(tonumber(cfg.width) or 268), 200, 420)
	local tall = 122

	local veil = new("ImageButton", {
		Name = rnd(),
		Active = true,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ImageTransparency = 1,
		ZIndex = 40,
	}, host.shell or host.root)

	local pit = deep and new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(wide, tall),
		BackgroundColor3 = th.panel,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 42,
	}, veil) or nil

	local cast = pit and new("UIShadow", {
		Color = th.bg,
		BlurRadius = UDim.new(0, 22),
		Offset = UDim2.fromOffset(0, 6),
		Spread = UDim2.fromOffset(-3, -3),
		Transparency = 1,
		ZIndex = -1,
	}, pit) or nil

	if pit then
		round(pit, 8)
	end

	local husk = new("CanvasGroup", {
		Name = rnd(),
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(wide, tall),
		BackgroundColor3 = th.panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupTransparency = 1,
		ZIndex = 43,
	}, veil)

	round(husk, 8)

	local brim = new("Frame", {
		Name = rnd(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 310,
	}, husk)

	round(brim, 8)

	new("UIStroke", { Color = th.line, Transparency = 0.55 }, brim)

	local cap = new("Frame", {
		Name = rnd(),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = th.head,
		BorderSizePixel = 0,
		ZIndex = 303,
	}, husk)

	round(cap, 8)

	new("Frame", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = th.head,
		BorderSizePixel = 0,
		ZIndex = 303,
	}, cap)

	new("ImageLabel", {
		Name = rnd(),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		Image = icon(cfg.icon),
		ImageColor3 = th.dim,
		ImageTransparency = 0.25,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 304,
	}, cap)

	new("TextLabel", {
		Name = rnd(),
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -40, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = tostring(cfg.title),
		TextColor3 = th.text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 304,
	}, cap)

	local rule = new("Frame", {
		Name = rnd(),
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = th.accent,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 304,
	}, husk)

	fade(rule, 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.2),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.88, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})

	local field = new("TextBox", {
		Name = rnd(),
		Position = UDim2.fromOffset(10, 42),
		Size = UDim2.new(1, -20, 0, 28),
		BackgroundColor3 = th.head,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Font = Enum.Font.GothamBold,
		PlaceholderColor3 = th.dim,
		PlaceholderText = tostring(cfg.hint),
		Text = tostring(cfg.text),
		TextColor3 = th.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 303,
	}, husk)

	round(field, 6)

	new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, field)

	local edge = new("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = th.line,
		Transparency = 0.6,
	}, field)

	local rec = { alive = true, frame = husk, field = field }

	local function nib(x, w, text, lead)
		local slab = new("Frame", {
			Name = rnd(),
			Position = UDim2.fromOffset(x, 82),
			Size = UDim2.fromOffset(w, 28),
			BackgroundColor3 = th.head,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 303,
		}, husk)

		round(slab, 6)

		local ring = new("UIStroke", { Color = th.line, Transparency = 0.62 }, slab)

		local wash = new("Frame", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = th.accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 304,
		}, slab)

		round(wash, 6)

		fade(wash, 0, {
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.62),
			NumberSequenceKeypoint.new(1, 1),
		})

		local lbl = new("TextLabel", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = tostring(text),
			TextColor3 = lead and th.text or th.dim,
			TextSize = 13,
			TextTransparency = lead and 0.05 or 0.25,
			ZIndex = 305,
		}, slab)

		local tap = new("ImageButton", {
			Name = rnd(),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ZIndex = 306,
		}, slab)

		local warm = false

		local function glow()
			anim(slab, soft, { BackgroundTransparency = warm and 0 or 0.12 })
			anim(ring, soft, { Transparency = warm and 0.4 or 0.62 })
			anim(wash, soft, { BackgroundTransparency = warm and 0.88 or 1 })
			anim(lbl, soft, {
				TextTransparency = warm and 0 or (lead and 0.05 or 0.25),
				TextColor3 = (warm or lead) and th.text or th.dim,
			})
		end

		conn(tap.MouseEnter, function()
			warm = true

			glow()
		end)

		conn(tap.MouseLeave, function()
			warm = false

			glow()
		end)

		return tap, wash
	end

	local gap = 6
	local half = math.floor((wide - 20 - gap) / 2)
	local deny, denywash = nib(10, half, cfg.deny, false)
	local okay, okaywash = nib(10 + half + gap, wide - 20 - half - gap, cfg.accept, true)

	local function paint(a)
		husk.GroupTransparency = a

		if pit then
			pit.BackgroundTransparency = a
			cast.Transparency = 0.35 + 0.65 * a
		end
	end

	local function shut(done)
		local from = husk.GroupTransparency

		flow(husk, 0.26, inq, function(k)
			paint(from + (1 - from) * k)

			if k >= 1 and done then
				done()
			end
		end)
	end

	function rec.kill()
		if not rec.alive then
			return
		end

		rec.alive = false

		latch(-1)

		if rec.watch then
			pcall(function()
				rec.watch:Disconnect()
			end)

			rec.watch = nil
		end

		if rec.guard then
			pcall(function()
				rec.guard:Disconnect()
			end)

			rec.guard = nil
		end

		pcall(function()
			field:ReleaseFocus(false)
		end)

		if asker == rec then
			asker = nil
		end

		shut(function()
			pcall(function()
				veil:Destroy()
			end)
		end)
	end

	local function refuse()
		edge.Color = th.accent
		edge.Transparency = 0.1

		anim(edge, soft, { Color = th.line, Transparency = 0.6 })

		flow(field, 0.26, outq, function(k)
			field.Position = UDim2.fromOffset(10 + math.floor(math.sin(k * math.pi * 3) * 4 * (1 - k) + 0.5), 42)
		end)

		task.defer(function()
			if rec.alive then
				field:CaptureFocus()
			end
		end)
	end

	local function submit()
		if not rec.alive then
			return
		end

		okaywash.BackgroundTransparency = 0.72

		anim(okaywash, soft, { BackgroundTransparency = 1 })

		visualsui:chime("tap")

		local text = string.match(field.Text, "^%s*(.-)%s*$") or ""

		if text == "" then
			refuse()

			return
		end

		if type(cfg.callback) == "function" then
			local ok, res = pcall(cfg.callback, text)

			if ok and res == false then
				refuse()

				return
			end
		end

		rec.kill()
	end

	local function drop()
		if not rec.alive then
			return
		end

		denywash.BackgroundTransparency = 0.72

		anim(denywash, soft, { BackgroundTransparency = 1 })

		visualsui:chime("tap")

		rec.kill()
	end

	conn(okay.MouseButton1Click, submit)
	conn(deny.MouseButton1Click, drop)

	conn(veil.MouseButton1Click, function()
		if inside(husk, 2) then
			return
		end

		drop()
	end)

	conn(field.Focused, function()
		anim(edge, soft, { Transparency = 0.3 })
	end)

	conn(field.FocusLost, function(enter)
		anim(edge, soft, { Transparency = 0.6 })

		if enter then
			submit()
		end
	end)

	rec.watch = conn(uis.InputBegan, function(i)
		if not rec.alive or i.KeyCode ~= Enum.KeyCode.Escape then
			return
		end

		drop()
	end)

	rec.guard = host.shell and conn(host.shell:GetPropertyChangedSignal("Visible"), function()
		if not host.shell.Visible then
			rec.kill()
		end
	end) or nil

	latch(1)

	paint(1)

	flow(husk, 0.34, outq, function(k)
		paint(1 - k)
	end)

	task.defer(function()
		if rec.alive then
			field:CaptureFocus()
		end
	end)

	asker = rec

	return rec
end

function visualsui:unload()
	-- off the screen before anything else: a step failing below used to
	-- leave the whole menu standing, still running
	if scr then
		pcall(function()
			scr.Enabled = false
		end)
	end

	pcall(visualsui.closeask, visualsui)
	pcall(visualsui.closepopup, visualsui)

	for _, b in next, table.clone(visualsui.browsers) do
		pcall(function()
			b:kill()
		end)
	end

	table.clear(visualsui.browsers)

	visualsui.alive = false
	visualsui.applyEpoch = (visualsui.applyEpoch or 0) + 1
	visualsui.quiet = false
	visualsui.configApplying = false
	locks = 0
	visualsui.cursor = false
	visualsui.shown = false

	pcall(rouse)
	pcall(capture, nil)
	pcall(hush)

	table.clear(eyes)
	table.clear(hive)
	table.clear(visualsui.pool)
	table.clear(visualsui.order)

	for _, c in next, visualsui.conns do
		pcall(function()
			c:Disconnect()
		end)
	end

	table.clear(visualsui.conns)
	table.clear(visualsui.wins)

	if scr then
		pcall(function()
			scr:Destroy()
		end)
	end
end

getgenv().visualsui = visualsui

return visualsui
]=]

	local function ensureDirs()
		pcall(function()
			if type(makefolder) ~= "function" then return end
			if not isfolder("ecogx") then makefolder("ecogx") end
			if not isfolder("ecogx/configs") then makefolder("ecogx/configs") end
			if not isfolder("UI-lib") then makefolder("UI-lib") end
			if not isfolder("ecogx/UI-lib") then makefolder("ecogx/UI-lib") end
		end)
	end
	ensureDirs()

	local function writeUI()
		if type(writefile) ~= "function" then return false end
		local paths = { "UI-lib/visualsui.luau", "ecogx/UI-lib/visualsui.luau" }
		for _, p in ipairs(paths) do
			pcall(writefile, p, EMBEDDED_VISUALSUI)
		end
		return true
	end

	local function tryRead(path)
		if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
		local ok, ex = pcall(isfile, path)
		if not ok or not ex then return nil end
		local ok2, data = pcall(readfile, path)
		if ok2 and type(data) == "string" and #data > 100 then return data end
		return nil
	end

	-- Always materialize UI from embedded source so one script is enough
	pcall(writeUI)
	print("[EcoGX] UI-lib written")

	local UI_PATHS = {
		"UI-lib/visualsui.luau",
		"ecogx/UI-lib/visualsui.luau",
		"Desktop/visuals/UI-lib/visualsui.luau",
		"visuals/UI-lib/visualsui.luau",
	}

	local function loadVisualsUI(src)
		if type(src) ~= "string" or #src < 100 then return nil end
		local fn, err = loadstring(src, "@visualsui")
		if not fn then
			warn("[EcoGX] visualsui compile:", err)
			return nil
		end
		local ok, res = pcall(fn, nil)
		if ok and type(res) == "table" and type(res.window) == "function" then
			return res
		end
		-- some builds return after defer; try getgenv
		if type(getgenv) == "function" and type(getgenv().visualsui) == "table" then
			return getgenv().visualsui
		end
		warn("[EcoGX] visualsui run:", res)
		return nil
	end

	-- Prefer in-memory embed (no disk required)
	vlib = loadVisualsUI(EMBEDDED_VISUALSUI)
	if not vlib then
		for _, p in ipairs(UI_PATHS) do
			local src = tryRead(p)
			if src then
				print("[EcoGX] loading visualsui from", p)
				vlib = loadVisualsUI(src)
				if vlib then break end
			end
		end
	end

	if not vlib then
		warn("[EcoGX] visualsui failed to load — menu may be incomplete")
	else
		print("[EcoGX] visualsui OK")
	end

	getgenv().Library = {
		Connections = {},
		Errors = {},
		Tweens = {},
		Objects = {},
		Sections = {},
		ThemeSections = {},
		Flags = {},
		UnnamedFlags = 0,
		Build = "EcoGX",
		Folder = "ecogx",
		ConfigFolder = "ecogx/configs",
		UI = {
			Name = "EcoGX",
			CloseBind = Enum.KeyCode.RightControl,
			Initialized = false,
			MainUI = nil,
			ScreenGUI = nil,
			Faded = false,
			TabIndex = 0,
			NewFont = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			FontSize = 13,
			TweenSpeed = 0.15,
			Notifications = { TopLeft = {}, Middle = {} },
			Keys = {},
		},
		Theme = {
			Objects = {},
			Default = {
				Accent = Color3.fromRGB(140, 100, 255),
				SecondAccent = Color3.fromRGB(100, 70, 200),
				TextColor = Color3.fromRGB(205, 205, 205),
				Risky = Color3.fromRGB(165, 165, 120),
			},
		},
		_vlib = vlib,
		_win = nil,
	}

	local Library = getgenv().Library

	function Library:Validate(Defaults, Options)
		Options = Options or {}
		for Index, Value in pairs(Defaults) do
			if Options[Index] == nil then Options[Index] = Value end
		end
		return Options
	end

	function Library:Connection(Signal, Func)
		local c = Signal:Connect(Func)
		table.insert(Library.Connections, c)
		return c
	end

	function Library:Notify(opts)
		opts = type(opts) == "table" and opts or { Message = tostring(opts) }
		print("[EcoGX]", opts.Message or opts.Title or "")
	end

	function Library:Unload()
		for _, c in ipairs(Library.Connections) do pcall(function() c:Disconnect() end) end
		Library.Connections = {}
		pcall(function()
			if Library._vlib and Library._vlib.unload then Library._vlib:unload() end
		end)
		Library.UI.Initialized = false
	end

	function Library:Init()
		Library.UI.Initialized = true
	end

	function Library:UpdateColor() end
	function Library:GetConfig()
		local Config = {}
		for Index, Value in pairs(Library.Flags) do
			if Value.Get then
				pcall(function() Config[Index] = Value:Get() end)
			end
		end
		return HttpService:JSONEncode(Config)
	end
	function Library:LoadConfig(Config)
		local ok, data = pcall(function() return HttpService:JSONDecode(Config) end)
		if not ok or type(data) ~= "table" then return end
		for Index, Value in pairs(data) do
			if Library.Flags[Index] and Library.Flags[Index].Set then
				pcall(function() Library.Flags[Index]:Set(Value) end)
			end
		end
	end

	-- Flag helper
	local function makeFlag(flag, get, set)
		if not flag then return end
		Library.Flags[flag] = {
			Get = get,
			Set = set,
		}
	end

	-- Section object
	local function makeSection(vsec, name)
		local S = { Name = name, _sec = vsec, Elements = { ContentHolder = nil } }

		function S:Toggle(opts)
			opts = opts or {}
			local state = opts.Default and true or false
			local flag = opts.Flag
			local cb = opts.Callback
			local obj = {
				Get = function() return state end,
				Set = function(_, v)
					state = v and true or false
					if cb then pcall(cb, state) end
				end,
			}
			makeFlag(flag, function() return state end, function(self, v) obj:Set(v) end)
			if vsec and vsec.toggle then
				pcall(function()
					vsec:toggle({
						name = opts.Name or "Toggle",
						default = state,
						flag = flag,
						callback = function(v)
							state = v and true or false
							if cb then pcall(cb, state) end
						end,
					})
				end)
			end
			return obj
		end

		function S:Slider(opts)
			opts = opts or {}
			local min = opts.Min or 0
			local max = opts.Max or 100
			local value = opts.Default or min
			local flag = opts.Flag
			local cb = opts.Callback
			local obj = {
				Get = function() return value end,
				Set = function(_, v)
					value = math.clamp(tonumber(v) or min, min, max)
					if cb then pcall(cb, value) end
				end,
			}
			makeFlag(flag, function() return value end, function(_, v) obj:Set(v) end)
			if vsec and vsec.slider then
				pcall(function()
					vsec:slider({
						name = opts.Name or "Slider",
						min = min,
						max = max,
						default = value,
						step = opts.Decimal or 1,
						suffix = opts.Ending or "",
						flag = flag,
						callback = function(v)
							value = v
							if cb then pcall(cb, v) end
						end,
					})
				end)
			end
			return obj
		end

		function S:Dropdown(opts)
			opts = opts or {}
			local list = opts.Values or opts.List or {}
			local value = opts.Default or list[1]
			local flag = opts.Flag
			local cb = opts.Callback
			local obj = {
				Get = function() return value end,
				Set = function(_, v)
					value = v
					if cb then pcall(cb, value) end
				end,
			}
			makeFlag(flag, function() return value end, function(_, v) obj:Set(v) end)
			if vsec and vsec.dropdown then
				pcall(function()
					vsec:dropdown({
						name = opts.Name or "Dropdown",
						list = list,
						default = value,
						flag = flag,
						callback = function(v)
							value = v
							if cb then pcall(cb, v) end
						end,
					})
				end)
			end
			return obj
		end

		function S:Label(opts)
			opts = type(opts) == "table" and opts or { Message = tostring(opts) }
			local text = opts.Message or opts.Name or ""
			if vsec and vsec.label then
				pcall(function() vsec:label({ name = text }) end)
			end
			return {
				Set = function(_, v)
					text = tostring(v)
				end,
				Get = function() return text end,
			}
		end

		function S:Button(opts)
			opts = opts or {}
			if vsec and vsec.button then
				pcall(function()
					vsec:button({
						name = opts.Name or "Button",
						callback = opts.Callback,
					})
				end)
			end
			return {}
		end

		function S:Keybind(opts)
			opts = opts or {}
			local key = opts.Default
			local flag = opts.Flag
			local cb = opts.Callback
			local obj = {
				Get = function() return key end,
				Set = function(_, v) key = v; if cb then pcall(cb, v) end end,
			}
			makeFlag(flag, function() return key end, function(_, v) obj:Set(v) end)
			if vsec and vsec.keybind then
				pcall(function()
					vsec:keybind({
						name = opts.Name or "Keybind",
						default = key,
						flag = flag,
						callback = function(v)
							key = v
							if cb then pcall(cb, v) end
						end,
					})
				end)
			end
			return obj
		end

		function S:List(opts)
			opts = opts or {}
			local values = {}
			local selected = nil
			local flag = opts.Flag
			local obj = {
				AddValue = function(_, v)
					if not table.find(values, v) then values[#values + 1] = v end
				end,
				RemoveValue = function(_, v)
					local i = table.find(values, v)
					if i then table.remove(values, i) end
				end,
				Get = function() return selected or values[1] end,
				Set = function(_, v) selected = v end,
			}
			makeFlag(flag, function() return obj:Get() end, function(_, v) obj:Set(v) end)
			-- Represent as dropdown that we refresh weakly
			if vsec and vsec.dropdown then
				pcall(function()
					vsec:dropdown({
						name = opts.Name or "List",
						list = values,
						default = values[1],
						flag = flag,
						callback = function(v) selected = v end,
					})
				end)
			elseif vsec and vsec.label then
				pcall(function() vsec:label({ name = (opts.Name or "List") .. " (list)" }) end)
			end
			return obj
		end

		function S:Colorpicker(opts)
			opts = opts or {}
			local col = opts.Default or Color3.fromRGB(255, 255, 255)
			local flag = opts.Flag
			local cb = opts.Callback
			local obj = {
				Get = function() return { Color = col, Transparency = 0 } end,
				Set = function(_, v)
					if typeof(v) == "Color3" then col = v
					elseif type(v) == "table" and v.Color then col = v.Color end
					if cb then pcall(cb, col) end
				end,
			}
			makeFlag(flag, function() return obj:Get() end, function(_, v) obj:Set(v) end)
			if vsec and vsec.color then
				pcall(function()
					vsec:color({
						name = opts.Name or "Color",
						default = col,
						flag = flag,
						callback = function(c)
							col = c
							if cb then pcall(cb, c) end
						end,
					})
				end)
			end
			return obj
		end

		return S
	end

	function Library:Window(cfg)
		cfg = cfg or {}
		local winObj

		if Library._vlib and Library._vlib.window then
			local bindName = "RightControl"
			if typeof(cfg.CloseBind) == "EnumItem" then
				bindName = cfg.CloseBind.Name
			elseif type(cfg.CloseBind) == "string" then
				bindName = cfg.CloseBind
			end
			local ok, w = pcall(function()
				return Library._vlib:window({
					size = cfg.Size or UDim2.fromOffset(700, 520),
					bind = bindName,
				})
			end)
			if ok then
				winObj = w
				Library._win = w
				Library.UI.MainUI = w and w.shell
			else
				warn("[EcoGX] window create failed:", w)
			end
		end

		local Window = {
			Tabs = {},
			CurrentTab = nil,
			Visible = true,
			_win = winObj,
		}

		function Window:CreateTab(opts)
			opts = opts or {}
			local name = opts.Name or opts.Title or ("Tab" .. tostring(#Window.Tabs + 1))
			-- Ecox often only passes Icon — invent name from order
			if not opts.Name and opts.Icon then
				name = "Tab" .. tostring(#Window.Tabs + 1)
			end
			local tabObj
			if winObj and winObj.tab then
				local ok, t = pcall(function()
					return winObj:tab({ name = name, icon = opts.Icon or "" })
				end)
				if ok then tabObj = t end
			end

			-- Create a default sub+page for sections
			local subObj, defaultSec
			if tabObj and tabObj.sub then
				local ok, s = pcall(function()
					return tabObj:sub({ name = "Main" })
				end)
				if ok then subObj = s end
			end

			local Tab = {
				Name = name,
				_tab = tabObj,
				_sub = subObj,
				Sides = {
					Left = { Sizes = 0 },
					Right = { Sizes = 0 },
				},
			}

			function Tab:Section(sopts)
				sopts = sopts or {}
				local sname = sopts.Name or "Section"
				local vsec
				if subObj and subObj.section then
					local ok, sec = pcall(function()
						return subObj:section({ name = sname })
					end)
					if ok then vsec = sec end
				elseif tabObj and tabObj.section then
					local ok, sec = pcall(function()
						return tabObj:section({ name = sname })
					end)
					if ok then vsec = sec end
				end
				return makeSection(vsec, sname)
			end

			Window.Tabs[#Window.Tabs + 1] = Tab
			return Tab
		end

		function Window:SetTab(i)
			Window.CurrentTab = i
		end

		function Window:ToggleMenu()
			-- visualsui handles bind; try toggle if exposed
			pcall(function()
				if winObj and winObj.toggle then winObj:toggle() end
			end)
		end

		return setmetatable(Window, { __index = Library })
	end

	print("[EcoGX] Library shim ready")
end
--
-- ============================ ECOX ============================
local function EcoxMain()
-- Allow re-execute: clean previous run
pcall(function()
	if getgenv().__EcoxUnload then getgenv().__EcoxUnload() end
end)
getgenv().__EcoxRunning = true
pcall(function()
	local f = workspace:FindFirstChild("EcoAuraWorld")
	if f then f:Destroy() end
end)
if type(Library) ~= "table" then
	warn("[EcoGX] Library missing")
	getgenv().__EcoxRunning = false
	return
end
local LIBREF = Library
--[[
	=
	=   ECOX  ·  v3                                                =
	=   Executor / LocalScript.  Tecla de menú: RightControl       =
	=
	Pestañas: Auras · Mundo · Luz · Clima · Efectos · Pantalla ·
	          Personaje · Ajustes (configs, hotkeys, utilidades)
	Auras: Sakura · Angelical · Fénix · Infierno · Círculo Arcano ·
	       Órbitas · Luciérnagas · Ambiental · Nimbo · Tornado
]]

local GENV = (getgenv and getgenv()) or _G
for _, key in ipairs({ "__Ecox", "__AurasMundo" }) do
	if type(GENV[key]) == "table" and type(GENV[key].Unload) == "function" then
		pcall(GENV[key].Unload)
	end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
if not player then
	player = Players.PlayerAdded:Wait()
end
local ALIVE = true
local unpack = table.unpack or unpack


----------------------------------------------------------------
-- UTILIDADES BASE
----------------------------------------------------------------
local conns, unloaders = {}, {}
local function connect(signal, fn)
	local c = signal:Connect(fn)
	conns[#conns + 1] = c
	return c
end
local function onUnload(fn) unloaders[#unloaders + 1] = fn end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function rndName()
	local t = table.create(12)
	for i = 1, 12 do t[i] = string.char(math.random(97, 122)) end
	return table.concat(t)
end
local function tw(obj, t, props, style, dir)
	local tween = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end
local function deepCopy(t)
	local c = {}
	for k, v in pairs(t) do c[k] = type(v) == "table" and deepCopy(v) or v end
	return c
end
local function hex(c)
	return string.format("%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function hasFS()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end
local function fsWrite(path, data)
	ensureConfigDirs()
	return writefile(path, data)
end
local function fsRead(path)
	return readfile(path)
end


local frameTasks = {}   -- funciones por frame: fn(dt, now)
local function everyFrame(fn) frameTasks[#frameTasks + 1] = fn end

local function charParts(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	return hum, hrp
end

local function eachTarget(kind, fn)
	for _, p in ipairs(Players:GetPlayers()) do
		if kind == "All" or (kind == "Self" and p == player) or (kind == "Other" and p ~= player) then
			fn(p)
		end
	end
end

----------------------------------------------------------------
-- TEXTURAS (IDs del proyecto original)
----------------------------------------------------------------
local TEX = {
	Wing = "rbxassetid://13267054240",
	Burst = "rbxassetid://11402221943",
	Crescent = "rbxassetid://12713358087",
	Ring = "rbxassetid://7216849325",
	Wide = "rbxassetid://7216855136",
	Halo = "rbxassetid://8819682608",
	Funnel = "rbxassetid://8553497052",
}
local SOFT = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"

----------------------------------------------------------------
-- INTERFAZ: LIBRERÍA
----------------------------------------------------------------
local THEME = {
	bg = rgb(11, 11, 19),
	bar = rgb(17, 17, 29),
	panel = rgb(21, 21, 36),
	item = rgb(28, 28, 47),
	item2 = rgb(42, 42, 70),
	accent = rgb(168, 130, 255),
	text = rgb(236, 236, 252),
	dim = rgb(144, 144, 184),
	good = rgb(80, 210, 140),
	bad = rgb(228, 84, 104),
}

local accentPaint = {}
local function onAccent(fn)
	accentPaint[#accentPaint + 1] = fn
	fn()
end
local function setAccent(c)
	THEME.accent = c
	for _, fn in ipairs(accentPaint) do pcall(fn) end
end

local function guiParent()
	-- Prefer PlayerGui (menos señales a anti-cheats que escanean CoreGui)
	local pg = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 5)
	if pg then return pg end
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and h then return h end
	return game:GetService("CoreGui")
end

local gui = Instance.new("ScreenGui")
gui.Name = rndName()
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
gui.Parent = guiParent()
onUnload(function() gui:Destroy() end)

local hud = Instance.new("Frame")      -- capa de HUD (crosshair, marcas, etc.)
hud.Name = "HUD"
hud.Size = UDim2.fromScale(1, 1)
hud.BackgroundTransparency = 1
hud.Active = false
hud.Parent = gui

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end
local function stroke(inst, color, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = th or 1
	s.Transparency = tr or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end
local function label(parent, text, size, color, font, xa)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextSize = size or 13
	l.TextColor3 = color or THEME.text
	l.Font = font or Enum.Font.Gotham
	l.TextXAlignment = xa or Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end


----------------------------------------------------------------
-- PUENTE CON LA LIBRERÍA YOKAITEPLE (notificaciones, hotkeys, acento)
----------------------------------------------------------------
local function notify(title, msg, dur, color)
	local c = color or THEME.accent
	local function n(x) return math.floor(x * 255 + 0.5) end
	pcall(function()
		Library:Notify({
			Message = string.format("<font color='rgb(%d, %d, %d)'>%s</font> %s", n(c.R), n(c.G), n(c.B), tostring(title), tostring(msg or "")),
			Delay = dur or 3,
			Position = "Top Left",
		})
	end)
end

local CONFIG_DIR = "ecogx/configs"
local function ensureConfigDirs()
	if type(makefolder) ~= "function" then return false end
	pcall(function()
		if type(isfolder) == "function" then
			if not isfolder("ecogx") then makefolder("ecogx") end
			if not isfolder("ecogx/configs") then makefolder("ecogx/configs") end
		else
			makefolder("ecogx")
			makefolder("ecogx/configs")
		end
	end)
	return true
end
ensureConfigDirs()
local hotkeys = {}   -- { name, k (KeyCode), state(), cb, key() }
connect(UserInputService.InputBegan, function(input, processed)
	if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	for _, e in ipairs(hotkeys) do
		if e.k and input.KeyCode == e.k then pcall(e.cb) end
	end
end)

----------------------------------------------------------------
-- AVATAR SPOOFER (integrado desde AvatarSpoofer.lua)
--  · Thumbnails: reescribe rbxthumb:// y *-thumbnail de PlayerGui + CoreGui
--  · Personaje: aplica el HumanoidDescription real y guarda el original
--    para poder restaurarlo (el script original no restauraba nada)
----------------------------------------------------------------
local AVX = (function()
--[[
	Avatar Spoofer visual (cliente)
	- No usa ApplyDescription (bloqueado en casi todos los juegos).
	- Carga HumanoidDescription por UserId (esté o no en el servidor).
	- Crea un modelo fantasma y lo sincroniza por CFrame.
	- El cuerpo real solo se hace transparente; no se toca la física.
]]
local AV = {
	spoofs = {},       -- [Player] = userId
	ghosts = {},       -- [Character] = { folder, model, step, hidden={}, conn }
	busy = {},
	nameOverrides = {}, -- [Player] = { name=, display= }
	hset = setmetatable({}, { __mode = "k" }),
}

local function notifyAv(msg, bad)
	pcall(function()
		if notify then notify("Avatar", msg, 3.5, bad and THEME.bad or THEME.good) end
	end)
end

local function resolveInput(raw)
	raw = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if raw == "" then return nil, "vacío" end
	-- profile URL
	local idFromUrl = raw:match("roblox%.com/users/(%d+)")
	if idFromUrl then return tonumber(idFromUrl) end
	-- pure number
	if raw:match("^%d+$") then return tonumber(raw) end
	-- username
	local ok, uid = pcall(function() return Players:GetUserIdFromNameAsync(raw) end)
	if ok and uid then return uid end
	return nil, "no se encontró el usuario"
end

local function fetchDescription(uid)
	local ok, desc = pcall(function()
		return Players:GetHumanoidDescriptionFromUserId(uid)
	end)
	if ok and desc then return desc end
	return nil, tostring(desc)
end

local function fetchName(uid)
	local ok, name = pcall(function() return Players:GetNameFromUserIdAsync(uid) end)
	if ok then return name end
	return tostring(uid)
end

local function clearGhost(char)
	local g = AV.ghosts[char]
	if not g then return end
	AV.ghosts[char] = nil
	if g.step then pcall(function() g.step:Disconnect() end) end
	if g.conn then pcall(function() g.conn:Disconnect() end) end
	if g.folder then pcall(function() g.folder:Destroy() end)
	elseif g.model then pcall(function() g.model:Destroy() end) end
	for _, e in ipairs(g.hidden or {}) do
		AV.hset[e[1]] = nil
		pcall(function()
			if e[1] and e[1].Parent then e[1][e[2]] = e[3] end
		end)
	end
end

local function hideAppearance(char, store)
	-- NUNCA tocamos HumanoidRootPart ni propiedades de física (Anchored/CanCollide/Velocity).
	local function hide(o)
		if not o or AV.hset[o] then return end
		if o:IsA("BasePart") then
			if o.Name == "HumanoidRootPart" then return end
			store.hidden[#store.hidden + 1] = { o, "Transparency", o.Transparency }
			AV.hset[o] = true
			o.Transparency = 1
		elseif o:IsA("Decal") or o:IsA("Texture") then
			store.hidden[#store.hidden + 1] = { o, "Transparency", o.Transparency }
			AV.hset[o] = true
			o.Transparency = 1
		elseif o:IsA("Accessory") then
			local h = o:FindFirstChild("Handle")
			if h then hide(h) end
		end
	end
	for _, o in ipairs(char:GetDescendants()) do hide(o) end
	store.conn = char.DescendantAdded:Connect(function(o)
		task.defer(hide, o)
	end)
end

local function buildGhost(char, hum, desc)
	clearGhost(char)
	local rroot = char:FindFirstChild("HumanoidRootPart")
	if not rroot then return false, "sin HumanoidRootPart" end

	-- Snapshot física del jugador REAL (no la tocamos después salvo restaurar)
	local savedCF = rroot.CFrame
	local savedVel = rroot.AssemblyLinearVelocity
	local savedAng = rroot.AssemblyAngularVelocity

	local model
	local okCreate = pcall(function()
		model = Players:CreateHumanoidModelFromDescription(desc, hum.RigType)
	end)
	if not okCreate or not model then
		return false, "no se pudo crear el modelo"
	end

	-- Aislar YA: fuera del mundo físico
	pcall(function()
		model.Parent = nil
		model:PivotTo(CFrame.new(0, 10000, 0))
	end)

	local ghum = model:FindFirstChildOfClass("Humanoid")
	local groot = model:FindFirstChild("HumanoidRootPart")
	if not (ghum and groot) then
		pcall(function() model:Destroy() end)
		return false, "modelo incompleto"
	end

	-- Matar por completo la física / IA del fantasma
	pcall(function()
		ghum.EvaluateStateMachine = false
		ghum.PlatformStand = true
		ghum.AutoRotate = false
		ghum.WalkSpeed = 0
		ghum.JumpPower = 0
		ghum.JumpHeight = 0
		ghum.HipHeight = 0
		ghum.MaxSlopeAngle = 0
		ghum.BreakJointsOnDeath = false
		ghum.RequiresNeck = false
		ghum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		ghum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		ghum.NameDisplayDistance = 0
		ghum.HealthDisplayDistance = 0
		ghum.AutoJumpEnabled = false
	end)

	for _, o in ipairs(model:GetDescendants()) do
		if o:IsA("BasePart") then
			o.Anchored = true
			o.CanCollide = false
			o.CanTouch = false
			o.CanQuery = false
			o.Massless = true
			o.CastShadow = false
			pcall(function()
				o.AssemblyLinearVelocity = Vector3.zero
				o.AssemblyAngularVelocity = Vector3.zero
			end)
		elseif o:IsA("BaseScript") or o:IsA("LocalScript") or o:IsA("Script") then
			pcall(function() o:Destroy() end)
		elseif o:IsA("ForceField") or o:IsA("BodyMover") or o:IsA("BodyVelocity") or o:IsA("BodyGyro") or o:IsA("LinearVelocity") or o:IsA("AlignPosition") or o:IsA("AlignOrientation") then
			pcall(function() o:Destroy() end)
		elseif o:IsA("WeldConstraint") or o:IsA("Weld") or o:IsA("Constraint") then
			-- dejar Motor6D para pose; el resto fuera
			if not o:IsA("Motor6D") then pcall(function() o:Destroy() end) end
		end
	end

	-- Carpeta solo bajo la cámara (no Workspace raíz)
	local folder = Instance.new("Folder")
	folder.Name = "EcoxAvatarGhost"
	local cam = workspace.CurrentCamera
	folder.Parent = cam or nil
	if not folder.Parent then
		pcall(function() model:Destroy() end)
		return false, "sin cámara"
	end
	model.Name = "Ghost"
	model.Parent = folder

	-- Restaurar física del jugador real de inmediato
	pcall(function()
		rroot.CFrame = savedCF
		rroot.AssemblyLinearVelocity = savedVel
		rroot.AssemblyAngularVelocity = savedAng
		rroot.Anchored = false
		rroot.CanCollide = true
		if hum then
			hum.PlatformStand = false
			hum.Sit = false
		end
	end)

	local store = { folder = folder, model = model, hidden = {}, realRoot = rroot }
	hideAppearance(char, store)

	local realMap, ghostMap = {}, {}
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then realMap[p.Name] = p end
	end
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			ghostMap[p.Name] = p
			p.Anchored = true
			p.CanCollide = false
		end
	end

	-- Sync SOLO ghost <- real (nunca al revés)
	store.step = RunService.RenderStepped:Connect(function()
		if not (char.Parent and rroot.Parent and model.Parent) then return end
		for name, gp in pairs(ghostMap) do
			local rp = realMap[name]
			if rp and rp.Parent and gp.Parent then
				gp.CFrame = rp.CFrame
			end
		end
		-- re-aplicar invisibilidad si el juego la resetea
		for _, e in ipairs(store.hidden) do
			local o = e[1]
			if o and o.Parent and o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" then
				if o.Transparency ~= 1 then o.Transparency = 1 end
			elseif o and o.Parent and (o:IsA("Decal") or o:IsA("Texture")) then
				if o.Transparency ~= 1 then o.Transparency = 1 end
			end
		end
	end)

	AV.ghosts[char] = store
	return true
end

local function applyToCharacter(char, uid)
	if not char or AV.busy[char] then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return false, "sin Humanoid" end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return false, "sin HRP" end

	AV.busy[char] = true

	local savedCF = hrp.CFrame
	local savedVel = hrp.AssemblyLinearVelocity
	local savedAng = hrp.AssemblyAngularVelocity

	local desc, err = fetchDescription(uid)
	if not desc then
		AV.busy[char] = nil
		return false, err or "descripción no disponible"
	end

	local ok, e2 = buildGhost(char, hum, desc)

	-- Si el motor nos desplazó al crear el fantasma, solo corrige posición.
	-- NUNCA pisa la velocidad actual del jugador (evita "volar" / frenazos).
	pcall(function()
		if hrp and hrp.Parent then
			hrp.Anchored = false
			hrp.CanCollide = true
			if (hrp.Position - savedCF.Position).Magnitude > 1.5 then
				hrp.CFrame = savedCF
				hrp.AssemblyLinearVelocity = savedVel
				hrp.AssemblyAngularVelocity = savedAng
			end
		end
		if hum and hum.Parent then
			hum.PlatformStand = false
			hum.Sit = false
		end
	end)
	task.defer(function()
		pcall(function()
			if not (hrp and hrp.Parent) then return end
			hrp.Anchored = false
			hrp.CanCollide = true
			if hum and hum.Parent then
				hum.PlatformStand = false
				hum.Sit = false
			end
		end)
	end)

	AV.busy[char] = nil
	return ok, e2
end


-- Thumbnail spoof (estilo Kicia): reescribe rbxthumb / headshot en GUI
local thumbConn
local function thumbUrl(uid, size)
	size = size or 150
	return string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=%d&h=%d", uid, size, size)
end
local function rewriteImage(img)
	if not (img and (img:IsA("ImageLabel") or img:IsA("ImageButton"))) then return end
	local src = img.Image or ""
	if src == "" then return end
	-- map original player id in thumb URL to spoofed id
	local oid = src:match("id=(%d+)")
	if not oid then return end
	oid = tonumber(oid)
	for plr, uid in pairs(AV.spoofs) do
		if plr.UserId == oid and uid then
			img.Image = thumbUrl(uid, tonumber(src:match("w=(%d+)") or 150) or 150)
			return
		end
	end
end
local function scanThumbs(root)
	if not root then return end
	for _, d in ipairs(root:GetDescendants()) do
		rewriteImage(d)
	end
end
local function ensureThumbWatch()
	if thumbConn then return end
	local function hook(root)
		if not root then return end
		pcall(function()
			scanThumbs(root)
			root.DescendantAdded:Connect(function(d)
				task.defer(rewriteImage, d)
			end)
		end)
	end
	pcall(function() hook(player:FindFirstChild("PlayerGui")) end)
	pcall(function() hook(game:GetService("CoreGui")) end)
	pcall(function()
		local hui = (type(gethui) == "function" and gethui()) or nil
		if hui then hook(hui) end
	end)
	thumbConn = true
end

local function setPlayer(plr, uid)

	if not plr then return end
	-- disconnect old character listener
	if AV.charConn and AV.charConn[plr] then
		pcall(function() AV.charConn[plr]:Disconnect() end)
		AV.charConn[plr] = nil
	end
	AV.charConn = AV.charConn or {}
	if not uid then
		AV.spoofs[plr] = nil
		if plr.Character then clearGhost(plr.Character) end
		return
	end
	AV.spoofs[plr] = uid
	ensureThumbWatch()
	local function go(char)
		task.spawn(function()
			char:WaitForChild("Humanoid", 12)
			task.wait(0.35)
			if not ALIVE or AV.spoofs[plr] ~= uid then return end
			local ok, err = applyToCharacter(char, uid)
			if not ok then
				notifyAv("No se pudo aplicar: " .. tostring(err), true)
			else
				notifyAv("Skin aplicada: " .. fetchName(uid), false)
			end
		end)
	end
	if plr.Character then go(plr.Character) end
	AV.charConn[plr] = plr.CharacterAdded:Connect(go)
end

local function setOthers(uid)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			setPlayer(p, uid)
		end
	end
end

local function clearAll()
	for plr in pairs(AV.spoofs) do
		setPlayer(plr, nil)
	end
	table.clear(AV.spoofs)
	for char in pairs(AV.ghosts) do
		clearGhost(char)
	end
end

local function findPlayer(raw)
	raw = tostring(raw or ""):lower()
	if raw == "" then return nil end
	for _, p in ipairs(Players:GetPlayers()) do
		if tostring(p.UserId) == raw or p.Name:lower() == raw or p.DisplayName:lower() == raw then
			return p
		end
	end
	return nil
end

-- name override (visual Billboard only if needed - simple DisplayName attempt)
local function setName(plr, name, display)
	if not plr then return end
	if not name and not display then
		AV.nameOverrides[plr] = nil
		return
	end
	AV.nameOverrides[plr] = { name = name, display = display }
	-- best-effort local only
	pcall(function()
		if display and display ~= "" then
			plr.DisplayName = display
		end
	end)
end

local function clearNames()
	for plr in pairs(AV.nameOverrides) do
		AV.nameOverrides[plr] = nil
	end
end

-- cleanup
pcall(function()
	if onUnload then
		onUnload(function()
			clearAll()
		end)
	end
end)

return {
	resolve = resolveInput,
	preload = fetchDescription,
	nameOf = fetchName,
	set = setPlayer,
	others = setOthers,
	clear = clearAll,
	findPlayer = findPlayer,
	setName = setName,
	clearNames = clearNames,
	setMode = function() end, -- compat no-op (solo visual)
	hiddenPart = function(o) return AV.hset[o] == true end,
}
end)()


----------------------------------------------------------------
-- AURAS
----------------------------------------------------------------
local A = {
	On = true,
	FirstPerson = false, -- first-person visibility
	Lifetime = 1, -- segundos del efecto / desvanecido del aura
	Types = {
		Halo = false, AngelAura = false, FloorAura = false, Ambient = false, Nimb = false, Tornado = false,
		Sakura = false, Phoenix = false, Orbits = false, Arcane = false, Inferno = false, Fireflies = false,
		Frost = false, Electric = false, Void = false, Nature = false, Galaxy = false,
	},
	Color = Color3.fromRGB(133, 220, 255),
	RGB = false,
	RGBSpeed = 1,
	Tint = false,      -- true = todas las auras usan "Color del aura"
	Glow = 2,
	Rate = 1,
	Size = 1,
	Speed = 1,
}
local ORDER = {
	"Sakura", "Halo", "AngelAura", "FloorAura", "Phoenix", "Inferno", "Arcane",
	"Orbits", "Fireflies", "Ambient", "Nimb", "Tornado", "Frost", "Electric", "Void", "Nature", "Galaxy",
}



-- ========== AngelAura engine (Halo / Wings / Floor) ==========
local AuraEngine = {}

-- ---------------------------------------------------------------- state ----
local state = {
    loaded = false,
    tree = nil,          -- node tree { name, nodes = {...}, links = {...} }
    instances = {},      -- id -> Instance
    baseValues = {},     -- Instance -> { prop -> original value }
    roots = {},          -- root node id -> Instance (parented to a bone)
    rig = nil,           -- character
    currentName = nil,
    connections = {},
}

-- Bones this engine knows how to attach to, with R15/R6 name variants.
local BONE_MAP = {
    Head = { "Head" },
    UpperTorso = { "UpperTorso", "Torso" },
    LowerTorso = { "LowerTorso" },
    RightUpperArm = { "RightUpperArm", "Right Arm" },
    RightLowerArm = { "RightLowerArm", "Right Arm" },
    RightHand = { "RightHand", "Right Arm" },
    LeftUpperArm = { "LeftUpperArm", "Left Arm" },
    LeftLowerArm = { "LeftLowerArm", "Left Arm" },
    LeftHand = { "LeftHand", "Left Arm" },
    RightUpperLeg = { "RightUpperLeg", "Right Leg" },
    RightLowerLeg = { "RightLowerLeg", "Right Leg" },
    LeftUpperLeg = { "LeftUpperLeg", "Left Leg" },
    LeftLowerLeg = { "LeftLowerLeg", "Left Leg" },
    HumanoidRootPart = { "HumanoidRootPart" },
    Torso = { "Torso", "UpperTorso" },
}

-- ---------------------------------------------------------------- helpers ---
local function newInstance(className)
    local ok, inst = pcall(function() return Instance.new(className) end)
    if not ok or not inst then return nil end
    return inst
end

-- Resolves "Enum.Material.Plastic" style strings to the real enum value.
local function resolveEnum(value, enumType)
    if type(value) ~= "string" then return value end
    local short = value:match("^Enum%.[^.]+%.(.+)$")
    if not short then return value end
    local enum = enumType
    if not enum then
        enum = Enum
        for part in value:gmatch("Enum%.([^.]+)") do
            enum = enum[part]
            if not enum then break end
        end
    end
    if type(enum) == "table" then
        local v = enum[short]
        if v ~= nil then return v end
    end
    return value
end

-- Applies one property, converting enum strings on the way.
local function applyProp(inst, key, value)
    local enumType
    if key == "Material" then
        enumType = Enum.Material
    elseif key == "Shape" and inst:IsA("BasePart") then
        enumType = Enum.PartType
    elseif key == "Shape" and inst:IsA("ParticleEmitter") then
        enumType = Enum.ParticleEmitterShape
    elseif key == "ShapeInOut" then
        enumType = Enum.ParticleEmitterShapeInOut
    elseif key == "ShapeStyle" then
        enumType = Enum.ParticleEmitterShapeStyle
    elseif key == "EmissionDirection" then
        enumType = Enum.NormalId
    elseif key == "Orientation" then
        enumType = Enum.ParticleOrientation
    elseif key == "FlipbookLayout" then
        enumType = Enum.ParticleFlipbookLayout
    elseif key == "FlipbookMode" then
        enumType = Enum.ParticleFlipbookMode
    elseif key == "TextureMode" then
        enumType = Enum.TextureMode
    end

    local resolved = resolveEnum(value, enumType)
    local ok = pcall(function() inst[key] = resolved end)
    return ok
end

-- Finds the real bone on the character for a root node.
local function resolveBone(node)
    local candidates = BONE_MAP[node.name]
    if not candidates then return nil end
    for _, name in ipairs(candidates) do
        local found = state.rig:FindFirstChild(name)
        if found and found:IsA("BasePart") then return found end
    end
    return nil
end

-- Welds a part to a bone so it follows the character.
-- Parenting a Part to a Bone is not enough: the Part keeps its own transform
-- and does not follow the rig. A WeldConstraint with the bone as the second
-- part pins it in place.
local function weldToBone(part, bone)
    if not (part and bone) then return false end

    -- the part must be in the workspace before it can be welded
    if not part.Parent then
        part.Parent = bone
    end

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = part
    weld.Part1 = bone
    weld.Parent = part

    return true
end

-- ------------------------------------------------------------------ load ---
function AuraEngine.Load(tree, character)
    AuraEngine.Unload()

    if type(tree) ~= "table" then
        --
        return false
    end

    state.tree = tree
    state.rig = character or (Players.LocalPlayer and Players.LocalPlayer.Character)
    if not state.rig then
        --
        return false
    end

    local nodes = tree.nodes or {}

    -- id -> node, used to walk the tree when re-parenting
    local byId = {}
    for _, node in ipairs(nodes) do
        byId[node.id] = node
    end

    -- 1) create every instance, remembering the original values
    for _, node in ipairs(nodes) do
        local inst = newInstance(node.class)
        if inst then
        local props = node.props or {}
        local base = {}
        for key, value in pairs(props) do
            if key ~= "CFrame" then
                applyProp(inst, key, value)
                if type(value) == "number" then
                    base[key] = value
                elseif type(value) == "table" and value.Min and value.Max then
                    base[key] = { Min = value.Min, Max = value.Max }
                end
            end
        end

        state.instances[node.id] = inst
        state.baseValues[inst] = base
        end
    end

    -- 2) parent them following the tree hierarchy
    --
    -- Roblox rule: an Attachment may only be a child of a BasePart, never of
    -- another Attachment. The dump has eight beam-endpoint Attachments whose
    -- parent is an Attachment (they carry the far end of a beam). Parenting
    -- them that way makes Roblox reject the instance, so they are re-parented
    -- to the Part at the top of their branch instead. Their CFrame is still
    -- relative to the same origin, so the beam geometry stays correct.
    for _, node in ipairs(nodes) do
        local inst = state.instances[node.id]
        if inst then

        if node.parent == 0 then
            -- Root: it becomes a proxy part welded to the matching bone of the
            -- live character. The dump's CFrames were captured from a specific
            -- pose, so they are ignored; only the Attachment offsets (local to
            -- their part) are meaningful and they are applied in step 4.
            local bone = resolveBone(node)
            if bone then
                inst.Name = "AuraRoot_" .. node.name

                -- the proxy must not collide with the character
                inst.CanCollide = false
                inst.CanTouch = false
                inst.CanQuery = false
                inst.Massless = true
                inst.CastShadow = false
                inst.Transparency = 1
                inst.LocalTransparencyModifier = 1
                inst.Size = Vector3.new(0.05, 0.05, 0.05)
                inst.Material = Enum.Material.SmoothPlastic

                -- Fuera del Character para que ESP/chams no dibujen hitbox extra
                inst.CFrame = bone.CFrame
                local folder = workspace:FindFirstChild("EcoAuraWorld")
                if not folder then
                    folder = Instance.new("Folder")
                    folder.Name = "EcoAuraWorld"
                    folder.Parent = workspace
                end
                inst.Parent = folder
                weldToBone(inst, bone)

                state.roots[node.id] = inst
            end
        else
            local parentNode = byId[node.parent]
            local parentInst = state.instances[node.parent]

            -- an Attachment cannot live under another Attachment: lift it to
            -- the Part at the top of its branch
            if inst:IsA("Attachment") and parentNode and parentNode.class == "Attachment" then
                -- walk up until the parent is a BasePart
                local topNode = parentNode
                while topNode do
                    local up = byId[topNode.parent]
                    if not up or up.class ~= "Attachment" then break end
                    topNode = up
                end

                -- topNode is the Attachment just above the Part; the Part is
                -- its own parent
                local partNode = topNode and byId[topNode.parent]
                if partNode and partNode.class ~= "Attachment" then
                    parentInst = state.instances[partNode.id]
                    state.lifted = (state.lifted or 0) + 1
                end
            end

            if parentInst then
                inst.Parent = parentInst
            end
        end
        end -- if inst
    end

    -- 3) wire the beams: links = { { beamId, att0Id, att1Id }, ... }
    for _, link in ipairs(tree.links or {}) do
        local beam = state.instances[link[1]]
        local a0 = state.instances[link[2]]
        local a1 = state.instances[link[3]]
        if beam and a0 and a1 then
            local ok = pcall(function()
                beam.Attachment0 = a0
                beam.Attachment1 = a1
            end)
            if not ok then warn("[aura] link failed: " .. tostring(link[1])) end
        end
    end

    -- 4) restore the Attachment offsets (local to their bone, so they matter)
    for _, node in ipairs(nodes) do
        local inst = state.instances[node.id]
        if inst and inst:IsA("Attachment") then
            local props = node.props or {}
            if props.CFrame then
                pcall(function() inst.CFrame = props.CFrame end)
            end
        end
    end

    state.loaded = true
    state.currentName = tree.name

    for _, inst in pairs(state.instances) do
        if inst and inst:IsA("BasePart") then
            pcall(function()
                inst.CanCollide = false
                inst.CanTouch = false
                inst.CanQuery = false
                inst.Massless = true
                inst.CastShadow = false
                inst.Transparency = 1
                inst.Size = Vector3.new(0.05, 0.05, 0.05)
                inst.Material = Enum.Material.ForceField
                -- quitar meshes/decals que pintan cuadrados
                for _, ch in ipairs(inst:GetChildren()) do
                    if ch:IsA("SpecialMesh") or ch:IsA("BlockMesh") or ch:IsA("CylinderMesh")
                        or ch:IsA("Decal") or ch:IsA("Texture") or ch:IsA("SurfaceAppearance") then
                        ch:Destroy()
                    end
                end
            end)
        elseif inst and inst:IsA("ParticleEmitter") then
            pcall(function()
                inst:SetAttribute("EcoRate", inst.Rate)
                inst:SetAttribute("EcoBright", inst.Brightness)
                inst:SetAttribute("EcoSpMin", inst.Speed.Min)
                inst:SetAttribute("EcoSpMax", inst.Speed.Max)
                local maxSz = 1
                local seqParts = {}
                for _, k in ipairs(inst.Size.Keypoints) do
                    if k.Value > maxSz then maxSz = k.Value end
                    seqParts[#seqParts + 1] = string.format("%.4f:%.4f:%.4f", k.Time, k.Value, k.Envelope)
                end
                inst:SetAttribute("EcoSize", maxSz)
                inst:SetAttribute("EcoSizeSeq", table.concat(seqParts, ";"))
                -- anti base negra: transparencia inicial minima
                local tr = inst.Transparency
                if tr and tr.Keypoints and #tr.Keypoints > 0 and tr.Keypoints[1].Value < 0.25 then
                    local kps = {}
                    for i, k in ipairs(tr.Keypoints) do
                        local v = k.Value
                        if i == 1 then v = math.max(0.4, v) end
                        kps[#kps + 1] = NumberSequenceKeypoint.new(k.Time, v, k.Envelope)
                    end
                    inst.Transparency = NumberSequence.new(kps)
                end
            end)
        elseif inst and inst:IsA("Beam") then
            pcall(function()
                inst:SetAttribute("EcoW0", inst.Width0)
                inst:SetAttribute("EcoW1", inst.Width1)
            end)
        end
    end
    for _, root in pairs(state.roots) do
        if root and root:IsA("BasePart") then
            pcall(function()
                root.CanCollide = false
                root.CanTouch = false
                root.CanQuery = false
                root.Massless = true
                root.Transparency = 1
            end)
        end
    end

    return true
end

-- ---------------------------------------------------------------- unload ---
function AuraEngine.Unload()
    for _, inst in pairs(state.instances) do
        if inst and inst.Parent then pcall(function() inst:Destroy() end) end
    end
    for _, anchor in pairs(state.roots) do
        if anchor and anchor.Parent then pcall(function() anchor:Destroy() end) end
    end
    pcall(function()
        local folder = workspace:FindFirstChild("EcoAuraWorld")
        if folder and #folder:GetChildren() == 0 then folder:Destroy() end
    end)
    for _, c in pairs(state.connections) do
        pcall(function() c:Disconnect() end)
    end

    state.instances = {}
    state.baseValues = {}
    state.roots = {}
    state.connections = {}
    state.tree = nil
    state.loaded = false
    state.currentName = nil
end

-- ---------------------------------------------------------------- access ---
function AuraEngine.IsLoaded() return state and state.loaded == true end
function AuraEngine.Current() return state.currentName end

-- Live instances of the current aura (used to tweak properties at runtime).
function AuraEngine.GetInstances()
    local out = {}
    if not state or not state.instances then return out end
    for _, inst in pairs(state.instances) do
        if inst and inst.Parent then out[#out + 1] = inst end
    end
    return out
end

-- Original value of a property, captured when the instance was created.
-- Needed to scale repeatedly without compounding.
function AuraEngine.GetBase(inst, prop)
    if not inst then return nil end
    local entry = state.baseValues[inst]
    if entry and entry[prop] ~= nil then return entry[prop] end
    local current = inst[prop]
    if type(current) == "table" and current.Min and current.Max then
        return { Min = current.Min, Max = current.Max }
    end
    if type(current) == "number" then return current end
    return nil
end

-- Scales a numeric property, always starting from its base value.
function AuraEngine.ScaleProp(inst, prop, factor)
    if not inst then return end
    local base = state.baseValues[inst]
    local original = base and base[prop]
    if original == nil then return end
    pcall(function() inst[prop] = original * factor end)
end

-- ------------------------------------------------------------- respawning ---
-- Reload the aura when the character respawns.

local TREE = {
name = "angel",
nodes = {
{ id = 1, parent = 0, class = "Part", name = "Head", props = {
Size = Vector3.new(2, 1, 1),
Color = Color3.fromRGB(127, 127, 127),
Material = Enum.Material.Plastic,
Transparency = 1,
Reflectance = 0,
CastShadow = true,
Shape = Enum.PartType.Block,
Anchored = false,
CanCollide = true,
CanQuery = true,
CanTouch = true,
Massless = false,
CFrame = CFrame.new(158.375, -210.449, 49.5779, -1, 0, 0, 0, 1, 0, 0, 0, -1),
} },
{ id = 2, parent = 1, class = "Attachment", name = "Halo", props = {
CFrame = CFrame.new(-0.25, 0.933013, 0.25882, 0.965932, -0.249973, 0.0670034, 0.258797, 0.933026, -0.249973, -2.93739e-05, 0.258797, 0.965932),
Visible = false,
} },
{ id = 3, parent = 2, class = "ParticleEmitter", name = "Ring2", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 2,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Top,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.None,
FlipbookMode = Enum.ParticleFlipbookMode.Loop,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(1, 1),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
Rate = 7,
RotSpeed = NumberRange.new(-400, 400),
Rotation = NumberRange.new(0, 360),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2, 0), NumberSequenceKeypoint.new(1, 3, 0) }),
SpreadAngle = Vector2.new(5, 5),
Speed = NumberRange.new(0.001, 0.001),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
Texture = "rbxassetid://8819682608",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.2, 0, 0), NumberSequenceKeypoint.new(0.8, 0, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 5,
WindAffectsDrag = false,
ZOffset = 0,
} },
{ id = 4, parent = 2, class = "ParticleEmitter", name = "Ring1", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 2,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Top,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.None,
FlipbookMode = Enum.ParticleFlipbookMode.Loop,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(1, 1),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
Rate = 7,
RotSpeed = NumberRange.new(-400, 400),
Rotation = NumberRange.new(0, 360),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5, 0), NumberSequenceKeypoint.new(1, 3, 0) }),
SpreadAngle = Vector2.new(5, 5),
Speed = NumberRange.new(0.001, 0.001),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
Texture = "rbxassetid://8819682608",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.2, 0, 0), NumberSequenceKeypoint.new(0.8, 0, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 5,
WindAffectsDrag = false,
ZOffset = 0,
} },
{ id = 5, parent = 0, class = "Part", name = "RightUpperArm", props = {
Size = Vector3.new(1, 2, 1),
Color = Color3.fromRGB(127, 127, 127),
Material = Enum.Material.Plastic,
Transparency = 1,
Reflectance = 0,
CastShadow = true,
Shape = Enum.PartType.Block,
Anchored = false,
CanCollide = false,
CanQuery = true,
CanTouch = true,
Massless = false,
CFrame = CFrame.new(156.875, -211.949, 49.5779, -1, 0, 0, 0, 1, 0, 0, 0, -1),
} },
{ id = 6, parent = 5, class = "Attachment", name = "Beam1", props = {
CFrame = CFrame.new(0.5, -1, 0, 1, 0, -0, 0, 0, 1, 0, -1, 0),
Visible = false,
} },
{ id = 7, parent = 6, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 8, parent = 6, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 9, parent = 5, class = "Attachment", name = "Beam3", props = {
CFrame = CFrame.new(0, -1, -0.5, 0, -1, 0, 0, 0, 1, -1, 0, 0),
Visible = false,
} },
{ id = 10, parent = 9, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 11, parent = 9, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 12, parent = 5, class = "Attachment", name = "Beam2", props = {
CFrame = CFrame.new(-0.5, -1, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0),
Visible = false,
} },
{ id = 13, parent = 12, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 14, parent = 12, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 15, parent = 5, class = "Attachment", name = "Beam4", props = {
CFrame = CFrame.new(0, -1, 0.5, 0, 1, 0, 0, 0, 1, 1, 0, 0),
Visible = false,
} },
{ id = 16, parent = 15, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 17, parent = 15, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 18, parent = 0, class = "Part", name = "UpperTorso", props = {
Size = Vector3.new(2, 2, 1),
Color = Color3.fromRGB(127, 127, 127),
Material = Enum.Material.Plastic,
Transparency = 1,
Reflectance = 0,
CastShadow = true,
Shape = Enum.PartType.Block,
Anchored = false,
CanCollide = true,
CanQuery = true,
CanTouch = true,
Massless = false,
CFrame = CFrame.new(158.375, -211.949, 49.5779, -1, 0, 0, 0, 1, 0, 0, 0, -1),
} },
{ id = 19, parent = 18, class = "Attachment", name = "Center", props = {
CFrame = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 20, parent = 19, class = "ParticleEmitter", name = "Ambient", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 2,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Top,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(2, 2),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.FacingCamera,
Rate = 5,
RotSpeed = NumberRange.new(0, 0),
Rotation = NumberRange.new(0, 360),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3, 0), NumberSequenceKeypoint.new(1, 4, 0) }),
SpreadAngle = Vector2.new(180, 180),
Speed = NumberRange.new(0.5, 0.5),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
Texture = "rbxassetid://11402221943",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.3, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 180,
WindAffectsDrag = false,
ZOffset = 0,
} },
{ id = 21, parent = 18, class = "Attachment", name = "LeftWing", props = {
CFrame = CFrame.new(-2, 0.5, 1, 0.96593, 0, 0.258805, 0, 1, -0, -0.258805, 0, 0.96593),
Visible = false,
} },
{ id = 22, parent = 21, class = "ParticleEmitter", name = "Wing", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 1,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Back,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.None,
FlipbookMode = Enum.ParticleFlipbookMode.Loop,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(1, 1),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
Rate = 4,
RotSpeed = NumberRange.new(0, 0),
Rotation = NumberRange.new(-15, -15),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.75, 0), NumberSequenceKeypoint.new(1, 3.5, 0) }),
SpreadAngle = Vector2.new(0, 0),
Speed = NumberRange.new(0.05, 0.05),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
Texture = "rbxassetid://13267054240",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.944444, 0), NumberSequenceKeypoint.new(0.2, 0, 0), NumberSequenceKeypoint.new(0.8, 0, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 0,
WindAffectsDrag = false,
ZOffset = 0,
} },
{ id = 23, parent = 18, class = "Attachment", name = "RightWing", props = {
CFrame = CFrame.new(2, 0.5, 1, 0.96593, 0, -0.258805, 0, 1, 0, 0.258805, 0, 0.96593),
Visible = false,
} },
{ id = 24, parent = 23, class = "ParticleEmitter", name = "Wing", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 1,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Front,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.None,
FlipbookMode = Enum.ParticleFlipbookMode.Loop,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(1, 1),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
Rate = 4,
RotSpeed = NumberRange.new(0, 0),
Rotation = NumberRange.new(-15, -15),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.75, 0), NumberSequenceKeypoint.new(1, 3.5, 0) }),
SpreadAngle = Vector2.new(0, 0),
Speed = NumberRange.new(0.05, 0.05),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
Texture = "rbxassetid://13267054240",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.944444, 0), NumberSequenceKeypoint.new(0.2, 0, 0), NumberSequenceKeypoint.new(0.8, 0, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 0,
WindAffectsDrag = false,
ZOffset = 0,
} },
{ id = 25, parent = 0, class = "Part", name = "LeftUpperArm", props = {
Size = Vector3.new(1, 2, 1),
Color = Color3.fromRGB(127, 127, 127),
Material = Enum.Material.Plastic,
Transparency = 1,
Reflectance = 0,
CastShadow = true,
Shape = Enum.PartType.Block,
Anchored = false,
CanCollide = false,
CanQuery = true,
CanTouch = true,
Massless = false,
CFrame = CFrame.new(159.875, -211.949, 49.5779, -1, 0, 0, 0, 1, 0, 0, 0, -1),
} },
{ id = 26, parent = 25, class = "Attachment", name = "Beam3", props = {
CFrame = CFrame.new(0, -1, -0.5, 0, -1, 0, 0, 0, 1, -1, 0, 0),
Visible = false,
} },
{ id = 27, parent = 26, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 28, parent = 26, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 29, parent = 25, class = "Attachment", name = "Beam4", props = {
CFrame = CFrame.new(0, -1, 0.5, 0, 1, 0, 0, 0, 1, 1, 0, 0),
Visible = false,
} },
{ id = 30, parent = 29, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 31, parent = 29, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 32, parent = 25, class = "Attachment", name = "Beam2", props = {
CFrame = CFrame.new(-0.5, -1, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0),
Visible = false,
} },
{ id = 33, parent = 32, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 34, parent = 32, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 35, parent = 25, class = "Attachment", name = "Beam1", props = {
CFrame = CFrame.new(0.5, -1, 0, 1, 0, -0, 0, 0, 1, 0, -1, 0),
Visible = false,
} },
{ id = 36, parent = 35, class = "Beam", name = "Beam", props = {
Brightness = 10,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
CurveSize0 = 0,
CurveSize1 = 0,
Enabled = true,
FaceCamera = false,
LightEmission = 1,
LightInfluence = 0,
Segments = 10,
Texture = "http://www.roblox.com/asset/?id=5059527230",
TextureLength = 0.1,
TextureMode = Enum.TextureMode.Stretch,
TextureSpeed = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.5, 0.9, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
Width0 = 2,
Width1 = 2,
ZOffset = 0.1,
} },
{ id = 37, parent = 35, class = "Attachment", name = "Attachment", props = {
CFrame = CFrame.new(0, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 38, parent = 0, class = "Part", name = "RightUpperLeg", props = {
Size = Vector3.new(1, 2, 1),
Color = Color3.fromRGB(127, 127, 127),
Material = Enum.Material.Plastic,
Transparency = 1,
Reflectance = 0,
CastShadow = true,
Shape = Enum.PartType.Block,
Anchored = false,
CanCollide = false,
CanQuery = true,
CanTouch = true,
Massless = false,
CFrame = CFrame.new(157.875, -213.949, 49.5779, -1, 0, 0, 0, 1, 0, 0, 0, -1),
} },
{ id = 39, parent = 0, class = "Part", name = "HumanoidRootPart", props = {
Size = Vector3.new(2, 2, 1),
Color = Color3.fromRGB(163, 162, 165),
Material = Enum.Material.Plastic,
Transparency = 1,
Reflectance = 0,
CastShadow = true,
Shape = Enum.PartType.Block,
Anchored = false,
CanCollide = false,
CanQuery = true,
CanTouch = true,
Massless = false,
CFrame = CFrame.new(158.375, -211.949, 49.5779, -1, 0, 0, 0, 1, 0, 0, 0, -1),
} },
{ id = 40, parent = 39, class = "Attachment", name = "Floor", props = {
CFrame = CFrame.new(0, -2.75, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
Visible = false,
} },
{ id = 41, parent = 40, class = "ParticleEmitter", name = "Ambient1", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 2,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Top,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.None,
FlipbookMode = Enum.ParticleFlipbookMode.Loop,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(2, 2),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
Rate = 20,
RotSpeed = NumberRange.new(-40, 40),
Rotation = NumberRange.new(0, 360),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(0.3, 2, 0), NumberSequenceKeypoint.new(0.6, 5, 0), NumberSequenceKeypoint.new(0.8, 8, 0), NumberSequenceKeypoint.new(1, 12, 0) }),
SpreadAngle = Vector2.new(0.001, 0.001),
Speed = NumberRange.new(0.001, 0.001),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0.2) }),
Texture = "rbxassetid://7216855136",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(0.2, 0.3, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 0.001,
WindAffectsDrag = false,
ZOffset = 0,
} },
{ id = 42, parent = 40, class = "ParticleEmitter", name = "Ambient2", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 2,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Top,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.None,
FlipbookMode = Enum.ParticleFlipbookMode.Loop,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(2, 2),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
Rate = 20,
RotSpeed = NumberRange.new(-600, 600),
Rotation = NumberRange.new(0, 360),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(0.3, 1, 0), NumberSequenceKeypoint.new(0.6, 2.5, 0), NumberSequenceKeypoint.new(0.8, 4, 0), NumberSequenceKeypoint.new(1, 6, 0) }),
SpreadAngle = Vector2.new(0.001, 0.001),
Speed = NumberRange.new(0.001, 0.001),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0.2) }),
Texture = "rbxassetid://12713358087",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(0.4, 0.2, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 0.001,
WindAffectsDrag = false,
ZOffset = 0.2,
} },
{ id = 43, parent = 40, class = "ParticleEmitter", name = "Stars", props = {
Acceleration = Vector3.new(0, 0, 0),
Brightness = 2,
Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 220, 255)) }),
Drag = 0,
EmissionDirection = Enum.NormalId.Top,
Enabled = true,
FlipbookFramerate = NumberRange.new(1, 1),
FlipbookLayout = Enum.ParticleFlipbookLayout.None,
FlipbookMode = Enum.ParticleFlipbookMode.Loop,
FlipbookStartRandom = false,
Lifetime = NumberRange.new(2, 2),
LightEmission = 1,
LightInfluence = 0,
LockedToPart = true,
Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
Rate = 20,
RotSpeed = NumberRange.new(-30, 30),
Rotation = NumberRange.new(0, 360),
Shape = Enum.ParticleEmitterShape.Box,
ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
ShapePartial = 1,
ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(0.3, 1, 0), NumberSequenceKeypoint.new(0.6, 2.5, 0), NumberSequenceKeypoint.new(0.8, 4, 0), NumberSequenceKeypoint.new(1, 6, 0) }),
SpreadAngle = Vector2.new(0.001, 0.001),
Speed = NumberRange.new(0.001, 0.001),
Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 2, 0) }),
Texture = "rbxassetid://7216849325",
TimeScale = 1,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45, 0), NumberSequenceKeypoint.new(0.5, 0.15, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
VelocityInheritance = 0,
VelocitySpread = 0.001,
WindAffectsDrag = false,
ZOffset = 0,
} },
{ id = 44, parent = 0, class = "Part", name = "LeftUpperLeg", props = {
Size = Vector3.new(1, 2, 1),
Color = Color3.fromRGB(127, 127, 127),
Material = Enum.Material.Plastic,
Transparency = 1,
Reflectance = 0,
CastShadow = true,
Shape = Enum.PartType.Block,
Anchored = false,
CanCollide = false,
CanQuery = true,
CanTouch = true,
Massless = false,
CFrame = CFrame.new(158.875, -213.949, 49.5779, -1, 0, 0, 0, 1, 0, 0, 0, -1),
} },
},
links = {
{ 7, 6, 8 },
{ 10, 9, 11 },
{ 13, 12, 14 },
{ 17, 15, 16 },
{ 28, 26, 27 },
{ 30, 29, 31 },
{ 34, 32, 33 },
{ 36, 35, 37 },
},
}






local function filterAuraTree(fullTree, rootNames)
	local want = {}
	for _, n in ipairs(rootNames) do want[n] = true end
	local nodes = fullTree.nodes or {}
	local byId = {}
	for _, n in ipairs(nodes) do byId[n.id] = n end
	local function rootNameOf(node)
		local cur = node
		local guard = 0
		while cur and cur.parent ~= 0 and guard < 64 do
			cur = byId[cur.parent]
			guard = guard + 1
		end
		return cur and cur.name or nil
	end
	local keep, idMap = {}, {}
	for _, n in ipairs(nodes) do
		local rn = rootNameOf(n)
		if rn and want[rn] then
			keep[#keep + 1] = n
			idMap[n.id] = true
		end
	end
	local links = {}
	for _, link in ipairs(fullTree.links or {}) do
		if idMap[link[1]] and idMap[link[2]] and idMap[link[3]] then
			links[#links + 1] = link
		end
	end
	return { name = fullTree.name, nodes = keep, links = links }
end

local ANGEL_FULL_TREE = TREE
local TREE_HALO = filterAuraTree(ANGEL_FULL_TREE, { "Head" })
local TREE_ANGEL = filterAuraTree(ANGEL_FULL_TREE, { "UpperTorso" }) -- solo alas, sin beams de brazos/codos
local TREE_FLOOR = filterAuraTree(ANGEL_FULL_TREE, { "HumanoidRootPart" })

local function applyAngelVisuals(instances)
	local life = math.clamp(tonumber(A.Lifetime) or 1, 0.15, 10)
	local rateMul = math.clamp(A.Rate or 1, 0.2, 3)
	local sizeMul = math.clamp(A.Size or 1, 0.3, 3)
	local speedMul = math.clamp(A.Speed or 1, 0.1, 5)
	local glowMul = math.clamp(A.Glow or 1, 0.2, 4)
	local col = A.Color
	if A.RGB then
		col = Color3.fromHSV((os.clock() * 0.2 * (A.RGBSpeed or 1)) % 1, 0.85, 1)
	end
	local colSeq = ColorSequence.new(col)

	for _, inst in ipairs(instances or {}) do
		if typeof(inst) == "Instance" and inst:IsA("ParticleEmitter") then
			local baseRate = inst:GetAttribute("EcoRate") or inst.Rate or 4
			local density = baseRate * rateMul
			inst.Lifetime = NumberRange.new(life, life)
			inst.Rate = math.clamp(density / math.max(life, 0.05), 0.2, 45)
			local spMin = inst:GetAttribute("EcoSpMin") or 0.05
			local spMax = inst:GetAttribute("EcoSpMax") or 0.05
			-- no pisar speeds casi-cero del floor (anillos); solo escalar si había velocidad real
			if (spMax or 0) > 0.05 then
				inst.Speed = NumberRange.new(spMin * speedMul, spMax * speedMul)
			end
			inst.Color = colSeq
			local br = inst:GetAttribute("EcoBright") or 1
			inst.Brightness = math.clamp(br * glowMul, 0.1, 12)
			inst.LightEmission = math.clamp(0.55 + glowMul * 0.15, 0, 1)
			-- Escalar Size conservando keyframes (NO plato solido)
			local orig = inst:GetAttribute("EcoSizeSeq")
			if type(orig) == "string" and #orig > 0 then
				local ok, decoded = pcall(function()
					local kps = {}
					for time, value, env in string.gmatch(orig, "([%d%.]+):([%d%.]+):([%d%.]+)") do
						kps[#kps + 1] = NumberSequenceKeypoint.new(tonumber(time), tonumber(value) * sizeMul, tonumber(env))
					end
					if #kps >= 2 then return NumberSequence.new(kps) end
					return nil
				end)
				if ok and decoded then inst.Size = decoded end
			end
-- transparency fixed once at load (avoid per-frame alloc)
		elseif typeof(inst) == "Instance" and inst:IsA("Beam") then
			inst.Color = colSeq
			inst.LightEmission = math.clamp(0.5 + glowMul * 0.2, 0, 1)
			local w0 = inst:GetAttribute("EcoW0") or inst.Width0 or 1
			local w1 = inst:GetAttribute("EcoW1") or inst.Width1 or 1
			inst.Width0 = math.max(0.05, w0 * sizeMul)
			inst.Width1 = math.max(0.05, w1 * sizeMul)
		elseif typeof(inst) == "Instance" and inst:IsA("BasePart") then
			pcall(function()
				inst.CanCollide = false
				inst.CanTouch = false
				inst.CanQuery = false
				inst.Massless = true
				inst.CastShadow = false
				inst.Transparency = 1
				inst.LocalTransparencyModifier = 1
				inst.Size = Vector3.new(0.05, 0.05, 0.05)
				inst.Material = Enum.Material.SmoothPlastic
			end)
		end
	end
end

local function applyLifetimeToInstances(instances, life)
	if life then A.Lifetime = life end
	applyAngelVisuals(instances)
end

local function mergeTrees(...)
	local trees = { ... }
	local nodes, links, idOffset, maxId = {}, {}, 0, 0
	for _, tree in ipairs(trees) do
		local map = {}
		for _, n in ipairs(tree.nodes or {}) do
			local nn = {}
			for k, v in pairs(n) do nn[k] = v end
			local newId = n.id + idOffset
			map[n.id] = newId
			nn.id = newId
			if n.parent and n.parent ~= 0 then
				nn.parent = n.parent + idOffset
			end
			nodes[#nodes + 1] = nn
			if newId > maxId then maxId = newId end
		end
		for _, link in ipairs(tree.links or {}) do
			if map[link[1]] and map[link[2]] and map[link[3]] then
				links[#links + 1] = { map[link[1]], map[link[2]], map[link[3]] }
			end
		end
		idOffset = maxId
	end
	return { name = "merged", nodes = nodes, links = links }
end

local function rebuildAngelPack()
	pcall(function()
		if AuraEngine and AuraEngine.Unload then AuraEngine.Unload() end
	end)
	local char = player and player.Character
	if not (A.On and char and char.Parent) then return end
	if not char:FindFirstChild("HumanoidRootPart") then return end
	local parts = {}
	if A.Types.Halo then parts[#parts + 1] = TREE_HALO end
	if A.Types.AngelAura then parts[#parts + 1] = TREE_ANGEL end
	if A.Types.FloorAura then parts[#parts + 1] = TREE_FLOOR end
	if #parts == 0 then return end
	local tree = (#parts == 1) and parts[1] or mergeTrees(table.unpack(parts))
	local okLoad = pcall(function() AuraEngine.Load(tree, char) end)
	if not okLoad then return end
	-- Seguridad: partes invisibles y sin hitbox
	pcall(function()
		for _, inst in ipairs(AuraEngine.GetInstances() or {}) do
			if typeof(inst) == "Instance" and inst:IsA("BasePart") then
				inst.Transparency = 1
				inst.LocalTransparencyModifier = 1
				inst.Size = Vector3.new(0.05, 0.05, 0.05)
				inst.CastShadow = false
				inst.CanCollide = false
				inst.CanQuery = false
				inst.CanTouch = false
				inst.Massless = true
				inst.Material = Enum.Material.SmoothPlastic
			end
		end
	end)
	pcall(function() applyAngelVisuals(AuraEngine.GetInstances()) end)
end

local AX = { dyn = {}, white = Color3.new(1, 1, 1) }

AX.list = {
	{ key = "Sakura",    icon = "❀",  name = "Sakura",           desc = "Pétalos de cerezo en remolino con brillo rosa" },
	{ key = "Halo",      icon = "◎",  name = "Halo",             desc = "Anillos de luz sobre la cabeza" },
	{ key = "AngelAura", icon = "✦",  name = "Angel Aura",       desc = "Alas angelicales y haces de luz" },
	{ key = "FloorAura", icon = "✧",  name = "Floor Aura",       desc = "Aura de suelo angelical" },
	{ key = "Phoenix",   icon = "♨",  name = "Fénix",            desc = "Alas de fuego y brasas ascendentes" },
	{ key = "Inferno",   icon = "🔥", name = "Infierno",         desc = "Llamas vivas que te envuelven" },
	{ key = "Arcane",    icon = "✡",  name = "Círculo Arcano",   desc = "Sello dorado giratorio en el suelo" },
	{ key = "Orbits",    icon = "☄",  name = "Órbitas",          desc = "Orbes con estela girando a tu alrededor" },
	{ key = "Fireflies", icon = "✺",  name = "Luciérnagas",      desc = "Luces que flotan y parpadean cerca de ti" },
	{ key = "Ambient",   icon = "◎",  name = "Ambiental",        desc = "Ondas de energía expandiéndose en el suelo" },
	{ key = "Nimb",      icon = "○",  name = "Nimbo",            desc = "Halo giratorio sobre la cabeza" },
	{ key = "Tornado",   icon = "🌀", name = "Tornado",          desc = "Embudo de energía que gira" },
	{ key = "Frost",     icon = "❄",  name = "Escarcha",         desc = "Cristales de hielo y niebla fría" },
	{ key = "Electric",  icon = "⚡",  name = "Eléctrico",        desc = "Chispas y arcos eléctricos" },
	{ key = "Void",      icon = "🌑", name = "Vacío",            desc = "Humos oscuros y órbitas púrpuras" },
	{ key = "Nature",    icon = "🍃", name = "Naturaleza",       desc = "Hojas y polen flotando a tu alrededor" },
	{ key = "Galaxy",    icon = "✦",  name = "Galaxia",          desc = "Estrellas y nebulosas orbitando" },
}
AX.combos = {
	["Jardín de Sakura"] = { "Sakura", "Fireflies" },
	["Santuario"] = { "Angelic", "Nimb", "Arcane" },
	["Dragón de fuego"] = { "Phoenix", "Inferno" },
	["Cósmico"] = { "Orbits", "Arcane", "Ambient" },
	["Ascensión"] = { "Angelic", "Nimb", "Tornado" },
	["Invierno"] = { "Frost", "Nimb" },
	["Tormenta"] = { "Electric", "Tornado" },
	["Abismo"] = { "Void", "Orbits" },
	["Bosque"] = { "Nature", "Fireflies", "Sakura" },
	["Cósmico II"] = { "Galaxy", "Orbits", "Arcane" },
	["Ninguno"] = {},
}
-- Presets de skybox de 6 caras (World Visuals)
AX.skyPresets = {
	GreenHaze = { SkyboxUp = "rbxassetid://160193458", SkyboxBk = "rbxassetid://160193404", SkyboxFt = "rbxassetid://160193461",
		SkyboxLf = "rbxassetid://160193469", SkyboxRt = "rbxassetid://160193463", SkyboxDn = "rbxassetid://160193466", SunAngularSize = 0 },
	Space2 = { StarCount = 3000, SkyboxUp = "rbxassetid://11844053742", SkyboxBk = "rbxassetid://11844076072", SkyboxDn = "rbxassetid://11844069700",
		SkyboxFt = "rbxassetid://11844067209", SkyboxLf = "rbxassetid://11844063543", SkyboxRt = "rbxassetid://11844058446",
		MoonTextureId = "rbxassetid://11844121592", SunAngularSize = 11, MoonAngularSize = 20 },
	PinkMountains = { StarCount = 3000, SkyboxUp = "rbxassetid://160188588", SkyboxFt = "rbxassetid://160188609", SkyboxLf = "rbxassetid://160188589",
		SkyboxDn = "rbxassetid://160188614", SkyboxBk = "rbxassetid://160188495", SkyboxRt = "rbxassetid://160188597", SunAngularSize = 21, MoonAngularSize = 0 },
	Valentines = { StarCount = 3000, SkyboxUp = "rbxassetid://11427771954", SkyboxFt = "rbxassetid://11427769401", SkyboxLf = "rbxassetid://11427769401",
		SkyboxDn = "rbxassetid://11427770685", SkyboxBk = "rbxassetid://11427769401", SkyboxRt = "rbxassetid://11427769401", SunAngularSize = 21, MoonAngularSize = 0 },
	PinkArt = { StarCount = 3000, SkyboxUp = "rbxassetid://79190209626172", SkyboxFt = "rbxassetid://104560113223878", SkyboxLf = "rbxassetid://80395333901607",
		SkyboxDn = "rbxassetid://78865378050055", SkyboxBk = "rbxassetid://71607054149497", SkyboxRt = "rbxassetid://87570388049514", SunAngularSize = 21, MoonAngularSize = 0 },
	PurplePlanet = { StarCount = 3000, SkyboxUp = "rbxassetid://16262366016", SkyboxFt = "rbxassetid://16262360469", SkyboxLf = "rbxassetid://16262362003",
		SkyboxDn = "rbxassetid://16262358026", SkyboxBk = "rbxassetid://16262356578", SkyboxRt = "rbxassetid://16262363873",
		MoonTextureId = "rbxassetid://6444320592", SunTextureId = "rbxassetid://8281961896", SunAngularSize = 21, MoonAngularSize = 0 },
	Blizzard = { StarCount = 3000, SkyboxUp = "rbxassetid://16653228333", SkyboxBk = "rbxassetid://16653221738", SkyboxFt = "rbxassetid://16653224051",
		SkyboxDn = "rbxassetid://16653222701", SkyboxLf = "rbxassetid://16653225849", SkyboxRt = "rbxassetid://16653227200",
		MoonTextureId = "rbxassetid://6444320592", SunTextureId = "rbxassetid://6196665106", SunAngularSize = 21, MoonAngularSize = 0 },
	Winter = { StarCount = 3000, SkyboxUp = "rbxassetid://155674931", SkyboxBk = "rbxassetid://155657655", SkyboxFt = "rbxassetid://155657609",
		SkyboxLf = "rbxassetid://155657671", SkyboxDn = "rbxassetid://155674246", SkyboxRt = "rbxassetid://155657619",
		MoonTextureId = "rbxassetid://6444320592", SunTextureId = "rbxassetid://8281961896", SunAngularSize = 21, MoonAngularSize = 0 },
	Night = { StarCount = 5000, SkyboxUp = "rbxassetid://12064107", SkyboxBk = "rbxassetid://12064152", SkyboxFt = "rbxassetid://12064121",
		SkyboxLf = "rbxassetid://12064115", SkyboxRt = "rbxassetid://12064125", SkyboxDn = "rbxassetid://12064132", SunAngularSize = 0, MoonAngularSize = 11 },
	Cloudy = { StarCount = 0, SkyboxUp = "rbxassetid://15093439", SkyboxBk = "rbxassetid://15093447", SkyboxFt = "rbxassetid://15093453",
		SkyboxLf = "rbxassetid://15093458", SkyboxRt = "rbxassetid://15093462", SkyboxDn = "rbxassetid://15093466", SunAngularSize = 11 },
}
AX.skyOrder = { "None", "Cloudy", "Night", "Space2", "PurplePlanet", "PinkMountains", "PinkArt", "Valentines", "GreenHaze", "Winter", "Blizzard" }
AX.comboOrder = { "Jardín de Sakura", "Santuario", "Dragón de fuego", "Cósmico", "Ascensión", "Invierno", "Tormenta", "Abismo", "Bosque", "Cósmico II", "Ninguno" }

local records = {}
local attachments = {}
local huePhase = 0
local colorDirty = true

local function currentColor()
	if A.RGB then
		return Color3.fromHSV(huePhase % 1, 0.85, 1)
	end
	return A.Color
end

-- Carpeta para las auras hechas con partes (pétalos, orbes, luciérnagas)
function AX.root()
	if not (AX.folder and AX.folder.Parent) then
		AX.folder = Instance.new("Folder")
		AX.folder.Name = rndName()
		AX.folder.Parent = workspace
	end
	return AX.folder
end

function AX.part(size, color, round)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Material = Enum.Material.Neon
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	if round then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	end
	p.Parent = AX.root()
	return p
end

local function clearAuras()
	for _, a in ipairs(attachments) do
		if a.Parent then a:Destroy() end
	end
	table.clear(attachments)
	table.clear(records)
	table.clear(AX.dyn)
	if AX.folder then
		AX.folder:Destroy()
		AX.folder = nil
	end
	pcall(function()
		if AuraEngine and AuraEngine.Unload then AuraEngine.Unload() end
	end)
end

local function anchor(host, cframe)
	local att = Instance.new("Attachment")
	att.CFrame = cframe
	att.Parent = host
	table.insert(attachments, att)
	return att
end

-- fixed = true: el emisor conserva su paleta propia salvo que actives RGB / "usar mi color"
local function keep(emitter, att, fixed, emitOnce)
	emitter.Parent = att
	if emitOnce or (A.Persist and emitter.Rate <= 1 and emitter.Lifetime.Max >= 100) then
		-- un solo sprite permanente: no emitir en loop
		local want = math.max(1, math.floor(emitter.Rate + 0.5))
		emitter.Rate = 0
		pcall(function() emitter:Emit(want) end)
		table.insert(records, {
			emitter = emitter,
			fixed = fixed,
			emitOnce = true,
			color = emitter.Color,
			rate = 0,
			bright = emitter.Brightness,
			size = emitter.Size,
			speed = emitter.Speed,
			rotation = emitter.RotSpeed,
			life = emitter.Lifetime,
			emission = emitter.LightEmission,
			transparency = emitter.Transparency,
		})
	else
		table.insert(records, {
			emitter = emitter,
			fixed = fixed,
			emitOnce = false,
			color = emitter.Color,
			rate = emitter.Rate,
			bright = emitter.Brightness,
			size = emitter.Size,
			speed = emitter.Speed,
			rotation = emitter.RotSpeed,
			life = emitter.Lifetime,
			emission = emitter.LightEmission,
			transparency = emitter.Transparency,
		})
	end
	return emitter
end

local function scaleSequence(seq, f)
	if f == 1 then return seq end
	local pts = {}
	for i, k in ipairs(seq.Keypoints) do
		pts[i] = NumberSequenceKeypoint.new(k.Time, k.Value * f, k.Envelope * f)
	end
	return NumberSequence.new(pts)
end

-- Velocidad, brillo, tamaño y cantidad
local function tuneAuras()
	local s = math.clamp(A.Speed, 0.05, 5)
	-- Auras del pack Angel (Halo / AngelAura / FloorAura)
	pcall(function()
		if AuraEngine and AuraEngine.IsLoaded and AuraEngine.IsLoaded() then
			applyAngelVisuals(AuraEngine.GetInstances())
		end
	end)
	for _, d in ipairs(AX.dyn) do
		if d.tune then d.tune() end
	end
	for _, r in ipairs(records) do
		local e = r.emitter
		if e.Parent then
			local rateMul = A.Rate
			local lifeMin = math.max(0.05, r.life.Min / s)
			local lifeMax = math.max(0.06, r.life.Max / s)
			do
				if r.transparency then e.Transparency = r.transparency end
				e.Brightness = r.bright * A.Glow * 0.5
				e.Size = scaleSequence(r.size, A.Size)
				e.Speed = NumberRange.new(r.speed.Min * s, r.speed.Max * s)
				e.RotSpeed = NumberRange.new(r.rotation.Min * s, r.rotation.Max * s)
				-- Lifetime custom: densidad constante (no se apilan al subir el tiempo)
				local userLife = math.clamp(A.Lifetime or 1, 0.15, 10)
				local baseLife = math.max(0.05, (lifeMin + lifeMax) * 0.5)
				local density = (r.rate * rateMul) * baseLife
				e.Lifetime = NumberRange.new(userLife, userLife)
				e.Rate = math.clamp(density / userLife, 0.2, 120)
				e.LightEmission = math.clamp(r.emission + (A.Glow * 0.5 - 1) * 0.5, 0, 1)
			end
		end
	end
	-- permanent part-based auras (wings etc.): keep visible
	if A.Persist then
		for _, d in ipairs(AX.dyn) do
			if d.parts then
				for _, p in ipairs(d.parts) do
					if typeof(p) == "Instance" and p:IsA("BasePart") then
						p.Transparency = math.min(p.Transparency, 0.15)
						p.LocalTransparencyModifier = 0
					end
				end
			end
		end
	end
	colorDirty = true
end

-- Paso por frame de las auras hechas con partes
everyFrame(function(dt)
	if #AX.dyn == 0 then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local sdt = math.min(dt, 0.1)
	for _, d in ipairs(AX.dyn) do d.step(sdt, hrp) end
end)

local function findPart(char, ...)
	for _, name in ipairs({ ... }) do
		local p = char:FindFirstChild(name)
		if p then return p end
	end
end

local BUILDERS
do
local function createHalo(char) end -- handled by rebuildAngelPack
local function createAngelAura(char) end
local function createFloorAura(char) end

local function createAmbient(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local base = anchor(hrp, CFrame.new(0, -2.75, 0))
	local color = ColorSequence.new(A.Color)

	local grow = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 1),
		NumberSequenceKeypoint.new(0.6, 2.5),
		NumberSequenceKeypoint.new(0.8, 4),
		NumberSequenceKeypoint.new(1, 6),
	})

	local crescent = Instance.new("ParticleEmitter")
	crescent.Lifetime = NumberRange.new(2, 2)
	crescent.SpreadAngle = Vector2.new(0.001, 0.001)
	crescent.LockedToPart = true
	crescent.Transparency = NumberSequence.new(0, 1)
	crescent.LightEmission = 1
	crescent.Color = color
	crescent.Squash = NumberSequence.new(0)
	crescent.Speed = NumberRange.new(0.001, 0.001)
	crescent.Brightness = 2
	crescent.Size = grow
	crescent.RotSpeed = NumberRange.new(-600, 600)
	crescent.Texture = TEX.Crescent
	crescent.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	crescent.Rotation = NumberRange.new(0, 360)
	keep(crescent, base)

	local ring = Instance.new("ParticleEmitter")
	ring.Lifetime = NumberRange.new(2, 2)
	ring.SpreadAngle = Vector2.new(0.001, 0.001)
	ring.LockedToPart = true
	ring.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.6, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	ring.LightEmission = 1
	ring.Color = color
	ring.Squash = NumberSequence.new(0, 2)
	ring.Speed = NumberRange.new(0.001, 0.001)
	ring.Brightness = 2
	ring.Size = grow
	ring.RotSpeed = NumberRange.new(-30, 30)
	ring.Texture = TEX.Ring
	ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	ring.Rotation = NumberRange.new(0, 360)
	keep(ring, base)

	local wide = Instance.new("ParticleEmitter")
	wide.Lifetime = NumberRange.new(2, 2)
	wide.SpreadAngle = Vector2.new(0.001, 0.001)
	wide.LockedToPart = true
	wide.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	wide.LightEmission = 1
	wide.Color = color
	wide.Squash = NumberSequence.new(0)
	wide.Speed = NumberRange.new(0.001, 0.001)
	wide.Brightness = 2
	wide.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 2),
		NumberSequenceKeypoint.new(0.6, 5),
		NumberSequenceKeypoint.new(0.8, 8),
		NumberSequenceKeypoint.new(1, 12),
	})
	wide.RotSpeed = NumberRange.new(-40, 40)
	wide.Texture = TEX.Wide
	wide.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	wide.Rotation = NumberRange.new(0, 360)
	keep(wide, base)
end

local function createNimb(char)
	local head = findPart(char, "Head")
	if not head then return end
	local halo = anchor(head, CFrame.new(-0.25, 0.933, 0.259,
		0.469, -0.25, -0.847, -0.117, 0.933, -0.34, 0.875, 0.259, 0.408))

	for index = 1, 2 do
		local e = Instance.new("ParticleEmitter")
		e.Lifetime = NumberRange.new(1, 1)
		e.SpreadAngle = Vector2.new(5, 5)
		e.LockedToPart = true
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0),
			NumberSequenceKeypoint.new(0.8, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.LightEmission = 1
		e.Color = ColorSequence.new(A.Color)
		e.Speed = NumberRange.new(0.001, 0.001)
		e.Brightness = 2
		e.Size = (index == 1) and NumberSequence.new(2.5, 3) or NumberSequence.new(2, 3)
		e.RotSpeed = NumberRange.new(-400, 400)
		e.Rate = 7
		e.Texture = TEX.Halo
		e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		e.Rotation = NumberRange.new(0, 360)
		keep(e, halo)
	end
end

local function createTornado(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local base = anchor(hrp, CFrame.new(0, -3, 0))

	local funnel = Instance.new("ParticleEmitter")
	funnel.LightInfluence = 1
	funnel.LockedToPart = true
	funnel.LightEmission = 1
	funnel.Color = ColorSequence.new(A.Color)
	funnel.Speed = NumberRange.new(0.01, 0.01)
	funnel.Size = NumberSequence.new(6, 10)
	funnel.RotSpeed = NumberRange.new(360, 360)
	funnel.Rate = 1
	funnel.Texture = TEX.Funnel
	funnel.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	keep(funnel, base)
end


local NK, CK = NumberSequenceKeypoint.new, ColorSequenceKeypoint.new

-- ❀ SAKURA: pétalos reales en remolino + brillo rosa + chispas
local PETALS = {
	rgb(255, 205, 220), rgb(255, 183, 197), rgb(255, 160, 185), rgb(255, 224, 233), rgb(248, 140, 176),
}
local function createSakura(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local torso = findPart(char, "UpperTorso", "Torso") or hrp
	local core = anchor(torso, CFrame.new(0, 0, 0))

	local glow = Instance.new("ParticleEmitter")
	glow.Texture = SOFT
	glow.Lifetime = NumberRange.new(1.8, 2.4)
	glow.Rate = 5
	glow.Speed = NumberRange.new(0.1, 0.3)
	glow.LockedToPart = true
	glow.Size = NumberSequence.new({ NK(0, 5), NK(1, 8) })
	glow.Transparency = NumberSequence.new({ NK(0, 1), NK(0.3, 0.87), NK(1, 1) })
	glow.Color = ColorSequence.new(rgb(255, 150, 190))
	glow.LightEmission = 0.8
	glow.Rotation = NumberRange.new(0, 360)
	glow.RotSpeed = NumberRange.new(-20, 20)
	keep(glow, core, true)

	local spark = Instance.new("ParticleEmitter")
	spark.Texture = SPARK
	spark.Lifetime = NumberRange.new(1.5, 2.5)
	spark.Rate = 9
	spark.Speed = NumberRange.new(0.5, 1.5)
	spark.SpreadAngle = Vector2.new(180, 180)
	spark.Acceleration = Vector3.new(0, -0.6, 0)
	spark.Size = NumberSequence.new({ NK(0, 0), NK(0.3, 0.55), NK(1, 0) })
	spark.Transparency = NumberSequence.new({ NK(0, 1), NK(0.2, 0.2), NK(0.8, 0.2), NK(1, 1) })
	spark.Color = ColorSequence.new(rgb(255, 214, 228), rgb(255, 150, 190))
	spark.LightEmission = 1
	spark.Rotation = NumberRange.new(0, 360)
	keep(spark, core, true)

	local petals = {}
	local d = { t = 0 }
	local function respawn(p, first)
		p.life = first and math.random() or 0
		p.a0 = math.random() * math.pi * 2
		p.r = 1.6 + math.random() * 2.6
		p.w = (math.random() < 0.5 and -1 or 1) * (0.5 + math.random() * 0.9)
		p.fall = 0.10 + math.random() * 0.08
		p.rx, p.ry, p.rz = 1 + math.random() * 2, 1 + math.random() * 2, 1 + math.random() * 2
		p.bob = 1 + math.random() * 2
	end
	local function setCount(n)
		while #petals < n do
			local p = {}
			local sz = 0.26 + math.random() * 0.14
			p.base = PETALS[math.random(#PETALS)]
			p.shade = math.random() * 0.35
			p.size = Vector3.new(sz, 0.035, sz * 0.72)
			p.part = AX.part(p.size, p.base, true)
			respawn(p, true)
			petals[#petals + 1] = p
		end
		while #petals > n do
			local p = table.remove(petals)
			p.part:Destroy()
		end
	end
	function d.tune() setCount(math.clamp(math.floor(26 * A.Rate + 0.5), 4, 90)) end
	function d.step(dt, root)
		d.t = d.t + (dt * A.Speed)
		local origin = root.Position
		local sc = A.Size
		local tc = (A.RGB or A.Tint) and currentColor() or nil
		for _, p in ipairs(petals) do
			p.life = p.life + (dt * p.fall * A.Speed)
			if p.life >= 1 then respawn(p, false) end
			local k = p.life
			local ang = p.a0 + d.t * p.w
			local rad = p.r * sc * (0.75 + 0.35 * math.sin(k * math.pi))
			local y = (4.4 - k * 7.6) * sc + math.sin(d.t * p.bob + p.a0) * 0.2
			local pos = origin + Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)
			local part = p.part
			part.CFrame = CFrame.new(pos) * CFrame.Angles(d.t * p.rx + p.a0, d.t * p.ry, d.t * p.rz)
			local fade = math.min(k / 0.12, (1 - k) / 0.2, 1)
			part.Transparency = 1 - fade * 0.92
			part.Size = p.size * sc
			part.Color = tc and tc:Lerp(AX.white, p.shade) or p.base
		end
	end
	table.insert(AX.dyn, d)
	d.tune()
end

-- ♨ FÉNIX: alas de fuego + brasas
local function createPhoenix(char)
	local torso = findPart(char, "UpperTorso", "Torso")
	if not torso then return end
	local fire = ColorSequence.new({
		CK(0, rgb(255, 236, 160)), CK(0.35, rgb(255, 150, 40)), CK(1, rgb(220, 40, 20)),
	})
	local function wing(cf, dir)
		local att = anchor(torso, cf)
		local e = Instance.new("ParticleEmitter")
		e.Texture = TEX.Wing
		if A.Persist then
			e.Lifetime = NumberRange.new(999, 999)
			e.Transparency = NumberSequence.new(0)
			e.Size = NumberSequence.new(5.4)
			e.Rate = 1
		else
			e.Lifetime = NumberRange.new(1.2, 1.2)
			e.Transparency = NumberSequence.new({ NK(0, 0.95), NK(0.25, 0), NK(0.75, 0.1), NK(1, 1) })
			e.Size = NumberSequence.new(4.6, 6.2)
			e.Rate = 4
		end
		e.LockedToPart = true
		e.LightEmission = 1
		e.Color = fire
		e.Speed = NumberRange.new(0.05, 0.05)
		e.EmissionDirection = dir
		e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		e.Rotation = NumberRange.new(-15, -15)
		keep(e, att, true)
	end
	wing(CFrame.new(-1.3, 0.7, 0.9, 0.966, 0, 0.259, 0, 1, 0, -0.259, 0, 0.966), Enum.NormalId.Back)
	wing(CFrame.new(1.45, 0.7, 0.9, 0.966, 0, -0.259, 0, 1, 0, 0.259, 0, 0.966), Enum.NormalId.Front)

	local core = anchor(torso, CFrame.new(0, -0.3, 0))
	local embers = Instance.new("ParticleEmitter")
	embers.Texture = SPARK
	embers.Lifetime = NumberRange.new(1.4, 2.4)
	embers.Rate = 22
	embers.Speed = NumberRange.new(3, 6)
	embers.SpreadAngle = Vector2.new(35, 35)
	embers.EmissionDirection = Enum.NormalId.Top
	embers.Acceleration = Vector3.new(0, 3, 0)
	embers.Size = NumberSequence.new({ NK(0, 0), NK(0.15, 0.55), NK(1, 0) })
	embers.Transparency = NumberSequence.new({ NK(0, 1), NK(0.15, 0.1), NK(0.8, 0.3), NK(1, 1) })
	embers.Color = fire
	embers.LightEmission = 1
	embers.Rotation = NumberRange.new(0, 360)
	embers.RotSpeed = NumberRange.new(-180, 180)
	keep(embers, core, true)

	local heat = Instance.new("ParticleEmitter")
	heat.Texture = SOFT
	heat.Lifetime = NumberRange.new(1.5, 1.5)
	heat.Rate = 5
	heat.Speed = NumberRange.new(0.1, 0.1)
	heat.LockedToPart = true
	heat.Size = NumberSequence.new({ NK(0, 5), NK(1, 7) })
	heat.Transparency = NumberSequence.new({ NK(0, 1), NK(0.3, 0.88), NK(1, 1) })
	heat.Color = ColorSequence.new(rgb(255, 130, 40))
	heat.LightEmission = 1
	keep(heat, core, true)
end

-- 🔥 INFIERNO: llamas que envuelven el cuerpo
local function createInferno(char)
	local torso = findPart(char, "UpperTorso", "Torso")
	local hrp = findPart(char, "HumanoidRootPart")
	if not (torso and hrp) then return end
	local flame = ColorSequence.new({
		CK(0, rgb(255, 240, 180)), CK(0.25, rgb(255, 170, 50)), CK(0.7, rgb(220, 60, 20)), CK(1, rgb(70, 24, 20)),
	})
	local function fire(att, rate, size, speed, spread)
		local e = Instance.new("ParticleEmitter")
		e.Texture = SOFT
		e.Lifetime = NumberRange.new(0.7, 1.2)
		e.Rate = rate
		e.Speed = speed
		e.SpreadAngle = spread
		e.EmissionDirection = Enum.NormalId.Top
		e.Acceleration = Vector3.new(0, 6, 0)
		e.Size = size
		e.Transparency = NumberSequence.new({ NK(0, 0.35), NK(0.5, 0.5), NK(1, 1) })
		e.Color = flame
		e.LightEmission = 1
		e.LightInfluence = 0
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-100, 100)
		keep(e, att, true)
	end
	fire(anchor(hrp, CFrame.new(0, -2.6, 0)), 38, NumberSequence.new({ NK(0, 2.6), NK(1, 0.4) }), NumberRange.new(2, 4), Vector2.new(40, 40))
	fire(anchor(torso, CFrame.new(0, 0.2, 0)), 22, NumberSequence.new({ NK(0, 1.8), NK(1, 0.2) }), NumberRange.new(1.5, 3), Vector2.new(60, 60))

	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARK
	sparks.Lifetime = NumberRange.new(1, 2)
	sparks.Rate = 16
	sparks.Speed = NumberRange.new(3, 7)
	sparks.SpreadAngle = Vector2.new(45, 45)
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Acceleration = Vector3.new(0, 2, 0)
	sparks.Size = NumberSequence.new({ NK(0, 0), NK(0.2, 0.4), NK(1, 0) })
	sparks.Transparency = NumberSequence.new({ NK(0, 1), NK(0.2, 0.1), NK(1, 1) })
	sparks.Color = ColorSequence.new(rgb(255, 210, 120), rgb(255, 90, 30))
	sparks.LightEmission = 1
	sparks.Rotation = NumberRange.new(0, 360)
	keep(sparks, anchor(torso, CFrame.new(0, 0, 0)), true)
end

-- ✡ CÍRCULO ARCANO: sello dorado en el suelo + motas de luz
local function createArcane(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local base = anchor(hrp, CFrame.new(0, -2.9, 0))
	local gold = ColorSequence.new(rgb(255, 232, 150), rgb(255, 176, 70))
	local function disc(tex, size, rot, peak, rate)
		local e = Instance.new("ParticleEmitter")
		e.Texture = tex
		e.Lifetime = NumberRange.new(2, 2)
		e.Rate = rate
		e.SpreadAngle = Vector2.new(0.001, 0.001)
		e.LockedToPart = true
		e.Transparency = NumberSequence.new({ NK(0, 1), NK(0.25, peak), NK(0.75, peak), NK(1, 1) })
		e.LightEmission = 1
		e.Color = gold
		e.Speed = NumberRange.new(0.001, 0.001)
		e.Brightness = 2
		e.Size = NumberSequence.new(size)
		e.RotSpeed = NumberRange.new(rot, rot)
		e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		e.Rotation = NumberRange.new(0, 360)
		keep(e, base, true)
	end
	disc(TEX.Ring, 9, 20, 0.35, 1.5)
	disc(TEX.Wide, 12, -25, 0.55, 1.2)
	disc(TEX.Crescent, 6, 110, 0.4, 1.5)
	disc(TEX.Crescent, 4.5, -160, 0.45, 1.5)

	for i = 1, 8 do
		local ang = (i / 8) * math.pi * 2
		local att = anchor(hrp, CFrame.new(math.cos(ang) * 3.6, -2.8, math.sin(ang) * 3.6))
		local e = Instance.new("ParticleEmitter")
		e.Texture = SPARK
		e.Lifetime = NumberRange.new(1.3, 2)
		e.Rate = 2.5
		e.Speed = NumberRange.new(1.5, 3)
		e.SpreadAngle = Vector2.new(8, 8)
		e.EmissionDirection = Enum.NormalId.Top
		e.Size = NumberSequence.new({ NK(0, 0), NK(0.3, 0.45), NK(1, 0) })
		e.Transparency = NumberSequence.new({ NK(0, 1), NK(0.2, 0.1), NK(0.8, 0.3), NK(1, 1) })
		e.Color = gold
		e.LightEmission = 1
		e.Rotation = NumberRange.new(0, 360)
		keep(e, att, true)
	end
end

-- ☄ ÓRBITAS: orbes con estela en planos inclinados
local ORBS = { rgb(120, 220, 255), rgb(190, 140, 255), rgb(255, 255, 255), rgb(255, 170, 220), rgb(150, 255, 200) }
local function createOrbits(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local orbs = {}
	local d = { t = 0 }
	local function setCount(n)
		while #orbs < n do
			local i = #orbs + 1
			local o = {}
			o.base = ORBS[(i - 1) % #ORBS + 1]
			o.tiltX = (i * 1.1) % math.pi
			o.tiltY = i * 2.1
			o.phase = i * 2.1
			o.speed = 1.6 + (i % 3) * 0.5
			o.radius = 3 + (i % 3) * 0.5
			o.part = AX.part(Vector3.new(0.55, 0.55, 0.55), o.base, true)
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(0, 0.3, 0)
			a0.Parent = o.part
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(0, -0.3, 0)
			a1.Parent = o.part
			local tr = Instance.new("Trail")
			tr.Attachment0, tr.Attachment1 = a0, a1
			tr.Lifetime = 0.7
			tr.MinLength = 0.05
			tr.LightEmission = 1
			tr.FaceCamera = true
			tr.Transparency = NumberSequence.new(0.1, 1)
			tr.WidthScale = NumberSequence.new(1, 0)
			tr.Color = ColorSequence.new(o.base)
			tr.Parent = o.part
			o.trail = tr

			local halo = Instance.new("ParticleEmitter")
			halo.Texture = SOFT
			halo.Lifetime = NumberRange.new(0.5, 0.5)
			halo.Rate = 10
			halo.Speed = NumberRange.new(0, 0)
			halo.Size = NumberSequence.new({ NK(0, 1.8), NK(1, 0) })
			halo.Transparency = NumberSequence.new({ NK(0, 0.6), NK(1, 1) })
			halo.Color = ColorSequence.new(o.base)
			halo.LightEmission = 1
			keep(halo, o.part, true)
			orbs[i] = o
		end
		while #orbs > n do
			local o = table.remove(orbs)
			o.part:Destroy()
		end
	end
	function d.tune() setCount(math.clamp(math.floor(3 * A.Rate + 0.5), 1, 9)) end
	function d.step(dt, root)
		d.t = d.t + (dt * A.Speed)
		local origin = root.Position
		local tc = (A.RGB or A.Tint) and currentColor() or nil
		for i, o in ipairs(orbs) do
			local ang = o.phase + d.t * o.speed
			local r = o.radius * A.Size
			local off = CFrame.Angles(o.tiltX, o.tiltY, 0) * Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			o.part.CFrame = CFrame.new(origin + off + Vector3.new(0, 0.3 * math.sin(d.t * 1.3 + i), 0))
			local c = tc and tc:Lerp(AX.white, (i % 3) * 0.2) or o.base
			o.part.Color = c
			o.trail.Color = ColorSequence.new(c)
		end
	end
	table.insert(AX.dyn, d)
	d.tune()
end

-- ✺ LUCIÉRNAGAS: luces que flotan con movimiento suave
local function createFireflies(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local flies = {}
	local d = { t = 0 }
	local function setCount(n)
		while #flies < n do
			local f = {}
			f.seed = math.random() * 100
			f.pulse = 1.5 + math.random() * 2
			f.base = (math.random() < 0.5) and rgb(215, 255, 140) or rgb(255, 238, 150)
			f.part = AX.part(Vector3.new(0.2, 0.2, 0.2), f.base, true)
			local e = Instance.new("ParticleEmitter")
			e.Texture = SOFT
			e.Lifetime = NumberRange.new(0.9, 0.9)
			e.Rate = 4
			e.Speed = NumberRange.new(0, 0)
			e.LockedToPart = true
			e.Size = NumberSequence.new({ NK(0, 1.6), NK(0.5, 2.4), NK(1, 0) })
			e.Transparency = NumberSequence.new({ NK(0, 0.9), NK(0.4, 0.6), NK(1, 1) })
			e.Color = ColorSequence.new(f.base)
			e.LightEmission = 1
			keep(e, f.part, true)
			flies[#flies + 1] = f
		end
		while #flies > n do
			local f = table.remove(flies)
			f.part:Destroy()
		end
	end
	function d.tune() setCount(math.clamp(math.floor(16 * A.Rate + 0.5), 3, 50)) end
	function d.step(dt, root)
		d.t = d.t + (dt * A.Speed)
		local origin = root.Position
		local sc = A.Size
		local tc = (A.RGB or A.Tint) and currentColor() or nil
		for _, f in ipairs(flies) do
			local x = math.noise(f.seed, d.t * 0.25, f.seed * 0.37) * 10 * sc
			local y = math.noise(f.seed + 10, d.t * 0.22, f.seed * 0.53) * 5 * sc + 0.8
			local z = math.noise(f.seed + 20, d.t * 0.25, f.seed * 0.71) * 10 * sc
			f.part.CFrame = CFrame.new(origin + Vector3.new(x, y, z))
			f.part.Transparency = 0.1 + 0.75 * (0.5 + 0.5 * math.sin(d.t * f.pulse * 2 + f.seed))
			f.part.Color = tc or f.base
		end
	end
	table.insert(AX.dyn, d)
	d.tune()
end


-- ❄ ESCARCHA: cristales de hielo + niebla fría
local function createFrost(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local torso = findPart(char, "UpperTorso", "Torso") or hrp
	local core = anchor(torso, CFrame.new(0, 0, 0))
	local base = anchor(hrp, CFrame.new(0, -2.6, 0))

	local mist = Instance.new("ParticleEmitter")
	mist.Texture = SOFT
	mist.Lifetime = NumberRange.new(2.2, 3.2)
	mist.Rate = 7
	mist.Speed = NumberRange.new(0.15, 0.45)
	mist.SpreadAngle = Vector2.new(180, 180)
	mist.LockedToPart = true
	mist.Size = NumberSequence.new({ NK(0, 2.5), NK(0.5, 4.5), NK(1, 6) })
	mist.Transparency = NumberSequence.new({ NK(0, 1), NK(0.25, 0.55), NK(1, 1) })
	mist.Color = ColorSequence.new(rgb(180, 230, 255), rgb(220, 245, 255))
	mist.LightEmission = 0.55
	mist.Rotation = NumberRange.new(0, 360)
	mist.RotSpeed = NumberRange.new(-15, 15)
	keep(mist, core, true)

	local crystals = Instance.new("ParticleEmitter")
	crystals.Texture = SPARK
	crystals.Lifetime = NumberRange.new(1.2, 2.0)
	crystals.Rate = 12
	crystals.Speed = NumberRange.new(0.8, 2.2)
	crystals.SpreadAngle = Vector2.new(90, 90)
	crystals.Acceleration = Vector3.new(0, -1.2, 0)
	crystals.Size = NumberSequence.new({ NK(0, 0.15), NK(0.3, 0.55), NK(1, 0) })
	crystals.Transparency = NumberSequence.new({ NK(0, 0.2), NK(0.7, 0.3), NK(1, 1) })
	crystals.Color = ColorSequence.new(rgb(160, 220, 255), rgb(230, 250, 255))
	crystals.LightEmission = 1
	crystals.Rotation = NumberRange.new(0, 360)
	crystals.RotSpeed = NumberRange.new(-90, 90)
	keep(crystals, core, true)

	local ground = Instance.new("ParticleEmitter")
	ground.Texture = TEX.Ring
	ground.Lifetime = NumberRange.new(1.8, 1.8)
	ground.Rate = 2
	ground.Speed = NumberRange.new(0.001, 0.001)
	ground.LockedToPart = true
	ground.Size = NumberSequence.new({ NK(0, 0), NK(0.4, 3), NK(1, 6) })
	ground.Transparency = NumberSequence.new({ NK(0, 0.2), NK(0.6, 0.5), NK(1, 1) })
	ground.Color = ColorSequence.new(rgb(170, 225, 255))
	ground.LightEmission = 0.8
	ground.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	ground.Rotation = NumberRange.new(0, 360)
	keep(ground, base, true)
end

-- ⚡ ELÉCTRICO: chispas y arcos
local function createElectric(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local torso = findPart(char, "UpperTorso", "Torso") or hrp
	local core = anchor(torso, CFrame.new(0, 0.2, 0))

	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARK
	sparks.Lifetime = NumberRange.new(0.25, 0.55)
	sparks.Rate = 28
	sparks.Speed = NumberRange.new(4, 12)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Acceleration = Vector3.new(0, -2, 0)
	sparks.Size = NumberSequence.new({ NK(0, 0.35), NK(0.4, 0.2), NK(1, 0) })
	sparks.Transparency = NumberSequence.new({ NK(0, 0), NK(0.7, 0.2), NK(1, 1) })
	sparks.Color = ColorSequence.new(rgb(160, 210, 255), rgb(255, 255, 255))
	sparks.LightEmission = 1
	sparks.Brightness = 3
	sparks.Rotation = NumberRange.new(0, 360)
	keep(sparks, core, true)

	local arcs = Instance.new("ParticleEmitter")
	arcs.Texture = SOFT
	arcs.Lifetime = NumberRange.new(0.15, 0.35)
	arcs.Rate = 10
	arcs.Speed = NumberRange.new(6, 14)
	arcs.SpreadAngle = Vector2.new(40, 40)
	arcs.Size = NumberSequence.new({ NK(0, 0.8), NK(0.5, 0.25), NK(1, 0) })
	arcs.Transparency = NumberSequence.new({ NK(0, 0.1), NK(0.6, 0.4), NK(1, 1) })
	arcs.Color = ColorSequence.new(rgb(100, 180, 255), rgb(200, 230, 255))
	arcs.LightEmission = 1
	arcs.Brightness = 2.5
	arcs.LockedToPart = false
	keep(arcs, core, true)

	local shell = Instance.new("ParticleEmitter")
	shell.Texture = TEX.Halo
	shell.Lifetime = NumberRange.new(0.8, 1.1)
	shell.Rate = 3
	shell.Speed = NumberRange.new(0.01, 0.01)
	shell.LockedToPart = true
	shell.Size = NumberSequence.new({ NK(0, 2.2), NK(0.5, 3.2), NK(1, 4) })
	shell.Transparency = NumberSequence.new({ NK(0, 0.7), NK(0.4, 0.4), NK(1, 1) })
	shell.Color = ColorSequence.new(rgb(120, 190, 255))
	shell.LightEmission = 1
	shell.RotSpeed = NumberRange.new(-120, 120)
	keep(shell, core, true)
end

-- 🌑 VACÍO: humo oscuro + orbes púrpuras
local function createVoid(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local torso = findPart(char, "UpperTorso", "Torso") or hrp
	local core = anchor(torso, CFrame.new(0, 0, 0))

	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = SOFT
	smoke.Lifetime = NumberRange.new(2.0, 3.5)
	smoke.Rate = 8
	smoke.Speed = NumberRange.new(0.2, 0.8)
	smoke.SpreadAngle = Vector2.new(180, 180)
	smoke.Acceleration = Vector3.new(0, 0.4, 0)
	smoke.Size = NumberSequence.new({ NK(0, 1.5), NK(0.5, 3.5), NK(1, 5) })
	smoke.Transparency = NumberSequence.new({ NK(0, 0.6), NK(0.4, 0.35), NK(1, 1) })
	smoke.Color = ColorSequence.new(rgb(40, 10, 60), rgb(90, 30, 120))
	smoke.LightEmission = 0.2
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.RotSpeed = NumberRange.new(-25, 25)
	keep(smoke, core, true)

	local orbs = {}
	local d = { t = 0 }
	local function setCount(n)
		while #orbs < n do
			local o = {}
			o.phase = math.random() * math.pi * 2
			o.speed = 0.6 + math.random() * 0.8
			o.r = 1.8 + math.random() * 1.8
			o.y = -0.5 + math.random() * 2.5
			o.base = Color3.fromHSV(0.75 + math.random() * 0.1, 0.8, 0.9)
			o.part = AX.part(Vector3.new(0.35, 0.35, 0.35), o.base, true)
			local e = Instance.new("ParticleEmitter")
			e.Texture = SOFT
			e.Lifetime = NumberRange.new(0.7, 0.7)
			e.Rate = 5
			e.Speed = NumberRange.new(0, 0)
			e.LockedToPart = true
			e.Size = NumberSequence.new({ NK(0, 1.2), NK(0.5, 2.0), NK(1, 0) })
			e.Transparency = NumberSequence.new({ NK(0, 0.7), NK(0.4, 0.5), NK(1, 1) })
			e.Color = ColorSequence.new(o.base)
			e.LightEmission = 0.9
			keep(e, o.part, true)
			orbs[#orbs + 1] = o
		end
		while #orbs > n do
			local o = table.remove(orbs)
			o.part:Destroy()
		end
	end
	function d.tune() setCount(math.clamp(math.floor(10 * A.Rate + 0.5), 3, 30)) end
	function d.step(dt, root)
		d.t = d.t + (dt * A.Speed)
		local origin = root.Position
		local sc = A.Size
		local tc = (A.RGB or A.Tint) and currentColor() or nil
		for _, o in ipairs(orbs) do
			local a = o.phase + d.t * o.speed
			local pos = origin + Vector3.new(math.cos(a) * o.r * sc, o.y * sc + math.sin(d.t * 1.5 + o.phase) * 0.3, math.sin(a) * o.r * sc)
			o.part.CFrame = CFrame.new(pos)
			o.part.Color = tc or o.base
			o.part.Transparency = 0.15 + 0.25 * (0.5 + 0.5 * math.sin(d.t * 3 + o.phase))
		end
	end
	table.insert(AX.dyn, d)
	d.tune()
end

-- 🍃 NATURALEZA: hojas + polen
local function createNature(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local torso = findPart(char, "UpperTorso", "Torso") or hrp
	local core = anchor(torso, CFrame.new(0, 0.5, 0))

	local pollen = Instance.new("ParticleEmitter")
	pollen.Texture = SPARK
	pollen.Lifetime = NumberRange.new(2.0, 3.5)
	pollen.Rate = 10
	pollen.Speed = NumberRange.new(0.3, 1.2)
	pollen.SpreadAngle = Vector2.new(180, 180)
	pollen.Acceleration = Vector3.new(0, -0.3, 0)
	pollen.Size = NumberSequence.new({ NK(0, 0.1), NK(0.4, 0.35), NK(1, 0) })
	pollen.Transparency = NumberSequence.new({ NK(0, 0.3), NK(0.6, 0.2), NK(1, 1) })
	pollen.Color = ColorSequence.new(rgb(180, 255, 140), rgb(255, 240, 120))
	pollen.LightEmission = 0.7
	pollen.Rotation = NumberRange.new(0, 360)
	keep(pollen, core, true)

	local leaves = {}
	local LEAF_COLS = { rgb(90, 180, 70), rgb(120, 200, 80), rgb(60, 140, 50), rgb(170, 210, 90), rgb(100, 160, 60) }
	local d = { t = 0 }
	local function setCount(n)
		while #leaves < n do
			local L = {}
			L.a0 = math.random() * math.pi * 2
			L.r = 1.4 + math.random() * 2.4
			L.w = (math.random() < 0.5 and -1 or 1) * (0.4 + math.random() * 0.9)
			L.fall = 0.08 + math.random() * 0.1
			L.life = math.random()
			L.rx, L.ry = 1 + math.random() * 2, 1 + math.random() * 2
			L.base = LEAF_COLS[math.random(#LEAF_COLS)]
			local sz = 0.28 + math.random() * 0.18
			L.size = Vector3.new(sz, 0.04, sz * 0.65)
			L.part = AX.part(L.size, L.base, false)
			leaves[#leaves + 1] = L
		end
		while #leaves > n do
			local L = table.remove(leaves)
			L.part:Destroy()
		end
	end
	function d.tune() setCount(math.clamp(math.floor(22 * A.Rate + 0.5), 4, 70)) end
	function d.step(dt, root)
		d.t = d.t + (dt * A.Speed)
		local origin = root.Position
		local sc = A.Size
		local tc = (A.RGB or A.Tint) and currentColor() or nil
		for _, L in ipairs(leaves) do
			L.life = L.life + (dt * L.fall * A.Speed)
			if L.life >= 1 then
				L.life = 0
				L.a0 = math.random() * math.pi * 2
				L.r = 1.4 + math.random() * 2.4
			end
			local k = L.life
			local ang = L.a0 + d.t * L.w
			local rad = L.r * sc * (0.8 + 0.3 * math.sin(k * math.pi))
			local y = (3.8 - k * 7.0) * sc + math.sin(d.t * 1.5 + L.a0) * 0.25
			local pos = origin + Vector3.new(math.cos(ang) * rad, y, math.sin(ang) * rad)
			L.part.CFrame = CFrame.new(pos) * CFrame.Angles(d.t * L.rx, d.t * L.ry, ang)
			local fade = math.min(k / 0.12, (1 - k) / 0.18, 1)
			L.part.Transparency = 1 - fade * 0.9
			L.part.Size = L.size * sc
			L.part.Color = tc or L.base
		end
	end
	table.insert(AX.dyn, d)
	d.tune()
end

-- ✦ GALAXIA: estrellas y nebulosa orbitando
local function createGalaxy(char)
	local hrp = findPart(char, "HumanoidRootPart")
	if not hrp then return end
	local torso = findPart(char, "UpperTorso", "Torso") or hrp
	local core = anchor(torso, CFrame.new(0, 0.3, 0))

	local nebula = Instance.new("ParticleEmitter")
	nebula.Texture = SOFT
	nebula.Lifetime = NumberRange.new(2.5, 4.0)
	nebula.Rate = 6
	nebula.Speed = NumberRange.new(0.1, 0.4)
	nebula.SpreadAngle = Vector2.new(180, 180)
	nebula.LockedToPart = true
	nebula.Size = NumberSequence.new({ NK(0, 3), NK(0.5, 5), NK(1, 7) })
	nebula.Transparency = NumberSequence.new({ NK(0, 1), NK(0.3, 0.7), NK(1, 1) })
	nebula.Color = ColorSequence.new(rgb(80, 40, 160), rgb(40, 80, 180))
	nebula.LightEmission = 0.45
	nebula.Rotation = NumberRange.new(0, 360)
	nebula.RotSpeed = NumberRange.new(-10, 10)
	keep(nebula, core, true)

	local stars = {}
	local d = { t = 0 }
	local function setCount(n)
		while #stars < n do
			local s = {}
			s.phase = math.random() * math.pi * 2
			s.speed = 0.5 + math.random() * 1.2
			s.r = 1.5 + math.random() * 3.0
			s.y = -1 + math.random() * 3.5
			s.pulse = 2 + math.random() * 3
			s.hue = math.random()
			s.base = Color3.fromHSV(s.hue, 0.5, 1)
			s.part = AX.part(Vector3.new(0.18, 0.18, 0.18), s.base, true)
			local e = Instance.new("ParticleEmitter")
			e.Texture = SPARK
			e.Lifetime = NumberRange.new(0.5, 0.5)
			e.Rate = 3
			e.Speed = NumberRange.new(0, 0)
			e.LockedToPart = true
			e.Size = NumberSequence.new({ NK(0, 0.8), NK(0.5, 1.4), NK(1, 0) })
			e.Transparency = NumberSequence.new({ NK(0, 0.5), NK(0.4, 0.2), NK(1, 1) })
			e.Color = ColorSequence.new(s.base)
			e.LightEmission = 1
			keep(e, s.part, true)
			stars[#stars + 1] = s
		end
		while #stars > n do
			local s = table.remove(stars)
			s.part:Destroy()
		end
	end
	function d.tune() setCount(math.clamp(math.floor(18 * A.Rate + 0.5), 4, 55)) end
	function d.step(dt, root)
		d.t = d.t + (dt * A.Speed)
		local origin = root.Position
		local sc = A.Size
		local tc = (A.RGB or A.Tint) and currentColor() or nil
		for _, s in ipairs(stars) do
			local a = s.phase + d.t * s.speed
			local wobble = math.sin(d.t * 1.2 + s.phase) * 0.25
			local pos = origin + Vector3.new(math.cos(a) * s.r * sc, s.y * sc + wobble, math.sin(a) * s.r * sc)
			s.part.CFrame = CFrame.new(pos)
			local pulse = 0.1 + 0.7 * (0.5 + 0.5 * math.sin(d.t * s.pulse + s.phase))
			s.part.Transparency = 1 - pulse
			if tc then
				s.part.Color = tc
			else
				s.part.Color = Color3.fromHSV((s.hue + d.t * 0.08) % 1, 0.55, 1)
			end
		end
	end
	table.insert(AX.dyn, d)
	d.tune()
end

BUILDERS = {
	Halo = createHalo,
	AngelAura = createAngelAura,
	FloorAura = createFloorAura,
	Ambient = createAmbient,
	Nimb = createNimb,
	Tornado = createTornado,
	Sakura = createSakura,
	Phoenix = createPhoenix,
	Inferno = createInferno,
	Arcane = createArcane,
	Orbits = createOrbits,
	Fireflies = createFireflies,
	Frost = createFrost,
	Electric = createElectric,
	Void = createVoid,
	Nature = createNature,
	Galaxy = createGalaxy,
}
end

local buildToken = 0
local function rebuildAuras()
	buildToken = buildToken + (1)
	local token = buildToken
	clearAuras()

	local char = player.Character
	if not (A.On and char) then return end

	task.defer(function()
		if token ~= buildToken then return end
		local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
		if not hum or token ~= buildToken then return end
		char:WaitForChild("HumanoidRootPart", 5)
		if hum.RigType == Enum.HumanoidRigType.R15 then
			char:WaitForChild("UpperTorso", 5)
		else
			char:WaitForChild("Torso", 5)
		end
		if token ~= buildToken then return end

		for _, name in ipairs(ORDER) do
			if A.Types[name] and BUILDERS[name] and name ~= "Halo" and name ~= "AngelAura" and name ~= "FloorAura" then
				local ok, err = pcall(BUILDERS[name], char)
				if not ok then warn("[Auras] " .. name .. ": " .. tostring(err)) end
			end
		end
		-- Angel pack (Halo / AngelAura / FloorAura) from AuraEngine tree
		pcall(rebuildAngelPack)
		tuneAuras()
	end)
end

function AX.applyCombo(name)
	local list = AX.combos[name]
	if not list then return end
	local set = {}
	for _, k in ipairs(list) do set[k] = true end
	for _, k in ipairs(ORDER) do
		A.Types[k] = set[k] or false
		local f = Library.Flags["aura_" .. k]
		if f and f.Set then
			AX.silent = true
			pcall(f.Set, f, A.Types[k])
			AX.silent = false
		end
	end
	rebuildAuras()
end

onUnload(function() buildToken = buildToken + 1; clearAuras() end)

-- Aura persist watchdog (Rivals may wipe particles)
do
	local acc = 0
	everyFrame(function(dt)
		if not (A.On and A.Persist and ALIVE) then return end
		acc = acc + (dt)
		if acc < 0.75 then return end
		acc = 0
		local alive = 0
		for _, r in ipairs(records) do
			if r.emitter and r.emitter.Parent then alive = alive + 1 end
		end
		if alive == 0 then
			-- solo reconstruye si realmente se borraron (Rivals wipe)
			pcall(rebuildAuras)
		else
			for _, r in ipairs(records) do
				local e = r.emitter
				if e and e.Parent then
					e.Enabled = true
					e.Transparency = NumberSequence.new(0)
					e.Lifetime = NumberRange.new(9999, 9999)
					if r.emitOnce then
						e.Rate = 0
						-- si Rivals borró las partículas, re-emitir UNA
						pcall(function()
							if e.NumberOfParticles and e.NumberOfParticles < 1 then
								e:Emit(1)
							end
						end)
					end
				end
			end
		end
	end)
end


-- First-person auras (Rivals): camera scripts force LocalTransparencyModifier=1 on the local
-- character every frame. We re-apply AFTER the camera (RenderPriority.Last) and keep
-- ParticleEmitters enabled. When FP mode is off we do nothing so 3rd person is unchanged.
do
	local fpBound = false
	local function fpStep()
		if not (A.On and A.FirstPerson) then return end
		local char = player.Character
		if not char then return end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
				d.LocalTransparencyModifier = 0
			elseif d:IsA("ParticleEmitter") then
				if not d.Enabled then d.Enabled = true end
			elseif d:IsA("Decal") or d:IsA("Texture") then
				pcall(function() d.LocalTransparencyModifier = 0 end)
			end
		end
		-- also keep any Ecox aura folder particles alive
		if AX.folder then
			for _, d in ipairs(AX.folder:GetDescendants()) do
				if d:IsA("ParticleEmitter") and not d.Enabled then d.Enabled = true end
			end
		end
	end
	local function stopFP()
		if fpBound then
			pcall(function() RunService:UnbindFromRenderStep("EcoxAuraFP") end)
			fpBound = false
		end
	end
	local function startFP()
		stopFP()
		pcall(function()
			RunService:BindToRenderStep("EcoxAuraFP", Enum.RenderPriority.Last.Value, fpStep)
			fpBound = true
		end)
		-- fallback if BindToRenderStep fails
		if not fpBound then
			fpBound = true
			connect(RunService.RenderStepped, function()
				if A.FirstPerson then fpStep() end
			end)
		end
	end
	function A.setFirstPerson(v)
		A.FirstPerson = v and true or false
		if A.FirstPerson then startFP() else stopFP() end
	end
	onUnload(stopFP)
end


----------------------------------------------------------------
-- MUNDO: ESCRITOR GENÉRICO (guarda y restaura valores originales)
----------------------------------------------------------------
local function newWriter(getInst)
	local snap, written = {}, {}
	local writer = {}
	function writer.apply(wanted)
		local inst = getInst(next(wanted) ~= nil)
		if not inst then return end
		for p in pairs(written) do
			if wanted[p] == nil then
				pcall(function() if inst[p] == written[p] then inst[p] = snap[p] end end)
				snap[p], written[p] = nil, nil
			end
		end
		for p, v in pairs(wanted) do
			if written[p] == nil then pcall(function() snap[p] = inst[p] end) end
			pcall(function() if inst[p] ~= v then inst[p] = v end end)
			written[p] = v
		end
	end
	function writer.active() return next(written) ~= nil end
	function writer.reset() writer.apply({}) end
	return writer
end

local lightWriter = newWriter(function() return Lighting end)
local createdSky
local skyWriter = newWriter(function(needed)
	local s = Lighting:FindFirstChildOfClass("Sky")
	if s then return s end
	if needed then
		createdSky = Instance.new("Sky")
		createdSky.Name = rndName()
		createdSky.Parent = Lighting
		return createdSky
	end
end)

----------------------------------------------------------------
-- MUNDO: EFECTOS DE POST-PROCESADO
----------------------------------------------------------------
local function mkEffect(class)
	local e = Instance.new(class)
	e.Name = rndName()
	e.Enabled = false
	e.Parent = Lighting
	onUnload(function() e:Destroy() end)
	return e
end
local FX = {
	bloom = mkEffect("BloomEffect"),
	rays = mkEffect("SunRaysEffect"),
	blur = mkEffect("BlurEffect"),
	grade = mkEffect("ColorCorrectionEffect"),
	dof = mkEffect("DepthOfFieldEffect"),
	flash = mkEffect("ColorCorrectionEffect"),
}
FX.flash.Enabled = true
FX.flash.Brightness = 0

local WS = {
	preset = "Off",
	bloom = { on = false, intensity = 0.6, size = 24, threshold = 0.9 },
	rays = { on = false, intensity = 0.15 },
	blur = { on = false, size = 8 },
	grade = { on = false, tint = rgb(255, 255, 255), sat = 0.2, con = 0.1, bri = 0 },
	air = { on = false, color = rgb(199, 199, 199), decay = rgb(106, 112, 125), density = 0.3, offset = 0, haze = 0, glare = 0, rgb = false },
	fog = { on = false, color = rgb(190, 200, 215), density = 35 },
	dof = { on = false, far = 0.4, focus = 60, radius = 24, near = 0 },
	presetLight = {},
	fb = false,
	time = { on = false, value = 12 },
	ambient = { on = false, color = rgb(128, 128, 128) },
	exposure = { on = false, value = 0 },
	shadows = { on = false, value = true },
	brightness = { on = false, value = 2 },
	geo = { on = false, value = 41.7 },
	soft = { on = false, value = 0.5 },
	shiftTop = { on = false, color = rgb(100, 160, 255) },
	shiftBot = { on = false, color = rgb(20, 40, 90) },
	outAmb = { on = false, color = rgb(1, 102, 139) },
	sky = { preset = "None", bodies = "Default", stars = false, starCount = 3000, sun = false, sunSize = 21, moon = false, moonSize = 11, box = "" },
}

local createdAtmosphere, savedAtmosphere
local function getAtmosphere(create)
	local a = Lighting:FindFirstChildOfClass("Atmosphere")
	if a then
		if a ~= createdAtmosphere and (not savedAtmosphere or savedAtmosphere.inst ~= a) then
			savedAtmosphere = { inst = a, vals = { Density = a.Density, Offset = a.Offset, Haze = a.Haze, Glare = a.Glare, Color = a.Color, Decay = a.Decay } }
		end
		return a
	end
	if create then
		createdAtmosphere = Instance.new("Atmosphere")
		createdAtmosphere.Name = rndName()
		createdAtmosphere.Parent = Lighting
		return createdAtmosphere
	end
end
local function restoreAtmosphere()
	if createdAtmosphere then createdAtmosphere:Destroy(); createdAtmosphere = nil end
	if savedAtmosphere and savedAtmosphere.inst and savedAtmosphere.inst.Parent then
		for p, v in pairs(savedAtmosphere.vals) do pcall(function() savedAtmosphere.inst[p] = v end) end
	end
	savedAtmosphere = nil
end

local function paintWorld()
	FX.bloom.Enabled = WS.bloom.on
	FX.bloom.Intensity, FX.bloom.Size, FX.bloom.Threshold = WS.bloom.intensity, WS.bloom.size, WS.bloom.threshold
	FX.rays.Enabled = WS.rays.on
	FX.rays.Intensity = WS.rays.intensity
	FX.blur.Enabled = WS.blur.on
	FX.blur.Size = WS.blur.size
	FX.grade.Enabled = WS.grade.on
	FX.grade.TintColor, FX.grade.Saturation, FX.grade.Contrast, FX.grade.Brightness = (WS.grade.rgb and Color3.fromHSV(huePhase % 1, 0.7, 1) or WS.grade.tint), WS.grade.sat, WS.grade.con, WS.grade.bri
	FX.dof.Enabled = WS.dof.on
	FX.dof.FarIntensity, FX.dof.FocusDistance, FX.dof.InFocusRadius, FX.dof.NearIntensity = WS.dof.far, WS.dof.focus, WS.dof.radius, WS.dof.near

	if WS.air.on then
		local a = getAtmosphere(true)
		a.Density, a.Offset, a.Haze, a.Glare = WS.air.density, WS.air.offset, WS.air.haze, WS.air.glare
		a.Color, a.Decay = (WS.air.rgb and Color3.fromHSV(huePhase % 1, 0.55, 0.95) or WS.air.color), WS.air.decay
	else
		restoreAtmosphere()
	end

	-- iluminación
	local wanted = table.clone(WS.presetLight)
	if WS.fb then
		wanted.Brightness, wanted.GlobalShadows = 2, false
		wanted.OutdoorAmbient, wanted.Ambient, wanted.ClockTime = rgb(128, 128, 128), rgb(128, 128, 128), 14
	end
	if WS.brightness.on then wanted.Brightness = WS.brightness.value end
	if WS.shadows.on then wanted.GlobalShadows = WS.shadows.value end
	if WS.ambient.on then wanted.Ambient, wanted.OutdoorAmbient = WS.ambient.color, WS.ambient.color end
	if WS.outAmb.on then wanted.OutdoorAmbient = WS.outAmb.color end
	if WS.geo.on then wanted.GeographicLatitude = WS.geo.value end
	if WS.soft.on then wanted.ShadowSoftness = WS.soft.value end
	if WS.shiftTop.on then wanted.ColorShift_Top = WS.shiftTop.color end
	if WS.shiftBot.on then wanted.ColorShift_Bottom = WS.shiftBot.color end
	if WS.time.on then wanted.ClockTime = WS.time.value end
	if WS.exposure.on then wanted.ExposureCompensation = WS.exposure.value end
	if WS.fog.on then
		local d = WS.fog.density / 100
		wanted.FogColor = WS.fog.color
		wanted.FogStart = 0
		wanted.FogEnd = math.max(40, 6000 * (1 - d) ^ 3 + 40)
	end
	lightWriter.apply(wanted)

	-- cielo
	local sky, sw = WS.sky, {}
	local pre = sky.preset ~= "None" and AX.skyPresets[sky.preset]
	if pre then for k, v in pairs(pre) do sw[k] = v end end
	if sky.bodies == "Sun" then sw.CelestialBodiesShown, sw.MoonAngularSize = true, 0
	elseif sky.bodies == "Moon" then sw.CelestialBodiesShown, sw.SunAngularSize = true, 0
	elseif sky.bodies == "Eclipse" then sw.CelestialBodiesShown, sw.SunAngularSize, sw.MoonAngularSize = true, 21, 21
	elseif sky.bodies == "None" then sw.CelestialBodiesShown = false end
	if sky.stars then sw.StarCount = sky.starCount end
	if sky.sun then sw.SunAngularSize = sky.sunSize end
	if sky.moon then sw.MoonAngularSize = sky.moonSize end
	if sky.box ~= "" then
		local id = sky.box:match("%d+")
		if id then
			for _, f in ipairs({ "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }) do sw["Skybox" .. f] = "rbxassetid://" .. id end
		end
	end
	skyWriter.apply(sw)
	if next(sw) == nil and createdSky and createdSky.Parent then createdSky:Destroy(); createdSky = nil end
end

task.spawn(function()
	while ALIVE do
		task.wait(1)
		if ALIVE and (lightWriter.active() or skyWriter.active() or WS.air.on) then pcall(paintWorld) end
	end
end)

onUnload(function()
	lightWriter.reset()
	skyWriter.reset()
	restoreAtmosphere()
	if createdSky then createdSky:Destroy() end
end)

----------------------------------------------------------------
-- MUNDO: PRESETS DE ESCENA
----------------------------------------------------------------
local PRESETS = {
	Natural = {
		bloom = { on = true, intensity = 0.2, size = 20, threshold = 1.2 },
		rays = { on = true, intensity = 0.05 },
		grade = { on = true, bri = 0.01, con = 0.08, sat = 0.08, tint = rgb(255, 253, 250) },
		air = { on = true, density = 0.26, offset = 0.08, haze = 0.6, glare = 0, color = rgb(198, 214, 232), decay = rgb(104, 112, 124) },
		lighting = { EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ShadowSoftness = 0.2 },
	},
	Competitive = {
		bloom = { on = false, intensity = 0.1, size = 16, threshold = 1.4 },
		rays = { on = false, intensity = 0 },
		grade = { on = true, bri = 0.02, con = 0.14, sat = 0.12, tint = rgb(255, 255, 255) },
		air = { on = false, density = 0.1, offset = 0, haze = 0, glare = 0, color = rgb(199, 199, 199), decay = rgb(106, 112, 125) },
		lighting = { Brightness = 2.4, GlobalShadows = true, ShadowSoftness = 0.1 },
	},
	Summer = {
		bloom = { on = true, intensity = 0.3, size = 22, threshold = 1.15 },
		rays = { on = true, intensity = 0.08 },
		grade = { on = true, bri = 0.02, con = 0.12, sat = 0.2, tint = rgb(255, 250, 240) },
		air = { on = true, density = 0.22, offset = 0.1, haze = 0.4, glare = 0, color = rgb(205, 222, 240), decay = rgb(110, 120, 135) },
		lighting = { ClockTime = 13.5, Brightness = 3, ExposureCompensation = 0, GlobalShadows = true, ShadowSoftness = 0.15,
			Ambient = rgb(115, 112, 108), OutdoorAmbient = rgb(140, 138, 132), ColorShift_Top = rgb(255, 238, 214) },
	},
	["Golden Hour"] = {
		bloom = { on = true, intensity = 0.5, size = 26, threshold = 1 },
		rays = { on = true, intensity = 0.14 },
		grade = { on = true, bri = 0.02, con = 0.14, sat = 0.18, tint = rgb(255, 230, 204) },
		air = { on = true, density = 0.28, offset = 0.12, haze = 1.4, glare = 1.2, color = rgb(255, 202, 164), decay = rgb(182, 112, 92) },
		lighting = { ClockTime = 17.6, Brightness = 2.4, ExposureCompensation = 0.2, GlobalShadows = true, ShadowSoftness = 0.3,
			Ambient = rgb(120, 100, 92), OutdoorAmbient = rgb(150, 122, 108), ColorShift_Top = rgb(255, 184, 120) },
	},
	["Blue Hour"] = {
		bloom = { on = true, intensity = 0.45, size = 26, threshold = 1 },
		rays = { on = false, intensity = 0 },
		grade = { on = true, bri = 0.03, con = 0.12, sat = 0.1, tint = rgb(232, 226, 255) },
		air = { on = true, density = 0.3, offset = 0.1, haze = 1.2, glare = 0.3, color = rgb(150, 140, 192), decay = rgb(92, 80, 132) },
		lighting = { ClockTime = 18.5, Brightness = 1.4, ExposureCompensation = 0.35, GlobalShadows = true,
			Ambient = rgb(104, 100, 136), OutdoorAmbient = rgb(124, 116, 160), ColorShift_Top = rgb(206, 158, 255) },
	},
	Moonlight = {
		bloom = { on = true, intensity = 0.45, size = 24, threshold = 0.95 },
		rays = { on = false, intensity = 0 },
		grade = { on = true, bri = 0.02, con = 0.14, sat = -0.1, tint = rgb(222, 231, 255) },
		air = { on = true, density = 0.2, offset = 0, haze = 0.3, glare = 0, color = rgb(92, 106, 142), decay = rgb(60, 70, 102) },
		lighting = { ClockTime = 0, Brightness = 1.2, ExposureCompensation = 0.35, GlobalShadows = true,
			Ambient = rgb(84, 94, 122), OutdoorAmbient = rgb(102, 114, 146), ColorShift_Top = rgb(172, 192, 255) },
	},
	Overcast = {
		bloom = { on = false, intensity = 0, size = 18, threshold = 1.3 },
		rays = { on = false, intensity = 0 },
		grade = { on = true, bri = 0.01, con = 0.05, sat = -0.08, tint = rgb(242, 246, 255) },
		air = { on = true, density = 0.35, offset = 0.05, haze = 2, glare = 0, color = rgb(196, 201, 209), decay = rgb(150, 156, 166) },
		lighting = { ClockTime = 12, Brightness = 1.5, GlobalShadows = true, ShadowSoftness = 1,
			Ambient = rgb(128, 130, 136), OutdoorAmbient = rgb(152, 154, 160), ColorShift_Top = rgb(222, 226, 236) },
	},
	["Misty Morning"] = {
		bloom = { on = true, intensity = 0.35, size = 28, threshold = 1.05 },
		rays = { on = true, intensity = 0.12 },
		grade = { on = true, bri = 0.02, con = 0.05, sat = 0.05, tint = rgb(255, 244, 238) },
		air = { on = true, density = 0.38, offset = 0.25, haze = 2.5, glare = 0.5, color = rgb(222, 214, 210), decay = rgb(204, 172, 160) },
		lighting = { ClockTime = 7, Brightness = 2, ExposureCompensation = 0.15, GlobalShadows = true, ShadowSoftness = 0.4,
			Ambient = rgb(118, 112, 112), OutdoorAmbient = rgb(146, 138, 138), ColorShift_Top = rgb(255, 214, 190) },
	},
	Cinematic = {
		bloom = { on = true, intensity = 0.4, size = 26, threshold = 1 },
		rays = { on = true, intensity = 0.08 },
		grade = { on = true, bri = 0, con = 0.22, sat = 0.1, tint = rgb(244, 236, 226) },
		air = { on = true, density = 0.25, offset = 0.1, haze = 0.8, glare = 0.2, color = rgb(178, 198, 214), decay = rgb(112, 120, 134) },
		lighting = { ExposureCompensation = 0.05, Ambient = rgb(96, 108, 122), OutdoorAmbient = rgb(110, 126, 142),
			ColorShift_Top = rgb(255, 226, 192) },
	},
	["Neon Night"] = {
		bloom = { on = true, intensity = 1, size = 32, threshold = 0.8 },
		rays = { on = false, intensity = 0 },
		grade = { on = true, bri = 0.02, con = 0.18, sat = 0.35, tint = rgb(246, 236, 255) },
		air = { on = true, density = 0.26, offset = 0.05, haze = 0.6, glare = 0, color = rgb(82, 62, 122), decay = rgb(142, 62, 162) },
		lighting = { ClockTime = 22, Brightness = 0.8, ExposureCompensation = 0.25, GlobalShadows = true,
			Ambient = rgb(68, 60, 98), OutdoorAmbient = rgb(80, 68, 120), ColorShift_Top = rgb(200, 140, 255) },
	},
}
local PRESET_ORDER = { "Off", "Natural", "Competitive", "Summer", "Golden Hour", "Blue Hour", "Moonlight",
	"Overcast", "Misty Morning", "Cinematic", "Neon Night" }
local presetSyncers = {}   -- se rellena al crear la UI
local function loadPreset(name)
	WS.preset = name
	local p = PRESETS[name]
	if not p then
		WS.bloom.on, WS.rays.on, WS.grade.on, WS.air.on, WS.presetLight = false, false, false, false, {}
		paintWorld()
		for _, fn in ipairs(presetSyncers) do fn() end
		return
	end
	p = deepCopy(p)
	WS.bloom.on, WS.bloom.intensity, WS.bloom.size, WS.bloom.threshold = p.bloom.on, p.bloom.intensity, p.bloom.size, p.bloom.threshold
	WS.rays.on, WS.rays.intensity = p.rays.on, p.rays.intensity
	WS.grade.on, WS.grade.bri, WS.grade.con, WS.grade.sat, WS.grade.tint = p.grade.on, p.grade.bri, p.grade.con, p.grade.sat, p.grade.tint
	WS.air.on, WS.air.density, WS.air.offset, WS.air.haze, WS.air.glare = p.air.on, p.air.density, p.air.offset, p.air.haze, p.air.glare
	WS.air.color, WS.air.decay = p.air.color, p.air.decay
	WS.presetLight = p.lighting
	paintWorld()
	for _, fn in ipairs(presetSyncers) do fn() end
end

----------------------------------------------------------------
-- CLIMA
----------------------------------------------------------------
-- CLIMA: sistema multi-emisor (Rain / Snow / Blizzard de calidad + presets extra)
local SOFT_W = "rbxasset://textures/particles/smoke_main.dds"
local SPARK_W = "rbxasset://textures/particles/sparkles_main.dds"

local function wxMakeSpec(t)
	t.RotationMin = t.RotationMin or 0
	t.RotationMax = t.RotationMax or 360
	t.RotationSpeedMin = t.RotationSpeedMin or -40
	t.RotationSpeedMax = t.RotationSpeedMax or 40
	return t
end

-- Capas multi-emisor (estilo Weather System standalone)
local WEATHER_LAYERS = {
	Snow = {
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.15,
			LifetimeMin = 6, LifetimeMax = 9, BaseRate = 90,
			SpeedMin = 6, SpeedMax = 10, SizeStart = 0.35, SizeEnd = 0.25,
			BaseSpread = 0.4, BaseAccelerationY = -1,
		}),
		wxMakeSpec({
			Texture = SPARK_W, TransparencyMax = 0.35,
			LifetimeMin = 6, LifetimeMax = 9, BaseRate = 60,
			SpeedMin = 5, SpeedMax = 8, SizeStart = 0.2, SizeEnd = 0.15,
			BaseSpread = 0.6, BaseAccelerationY = -0.5,
		}),
	},
	["Snow Soft"] = {
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.4,
			LifetimeMin = 7, LifetimeMax = 11, BaseRate = 90,
			SpeedMin = 2, SpeedMax = 5, SizeStart = 0.55, SizeEnd = 0.4,
			BaseSpread = 0.7, BaseAccelerationY = -0.6,
		}),
		wxMakeSpec({
			Texture = SPARK_W, TransparencyMax = 0.5,
			LifetimeMin = 6, LifetimeMax = 9, BaseRate = 40,
			SpeedMin = 1.5, SpeedMax = 4, SizeStart = 0.25, SizeEnd = 0.15,
			BaseSpread = 0.8, BaseAccelerationY = -0.3,
		}),
	},
	Rain = {
		-- capa principal: palitos blancos largos (UE style)
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.08,
			LifetimeMin = 0.45, LifetimeMax = 0.7, BaseRate = 90,
			SpeedMin = 140, SpeedMax = 200, SizeStart = 0.028, SizeEnd = 0.018,
			BaseSpread = 0.008, BaseAccelerationY = -90,
			RotationMin = 0, RotationMax = 0, RotationSpeedMin = 0, RotationSpeedMax = 0,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.5, Squash = 1.15,
		}),
		-- capa media: más delgados
		wxMakeSpec({
			Texture = SPARK_W, TransparencyMax = 0.18,
			LifetimeMin = 0.4, LifetimeMax = 0.65, BaseRate = 90,
			SpeedMin = 130, SpeedMax = 190, SizeStart = 0.02, SizeEnd = 0.012,
			BaseSpread = 0.014, BaseAccelerationY = -85,
			RotationMin = 0, RotationMax = 0, RotationSpeedMin = 0, RotationSpeedMax = 0,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.5, Squash = 1.25,
		}),
		-- capa densa cercana
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.22,
			LifetimeMin = 0.35, LifetimeMax = 0.55, BaseRate = 90,
			SpeedMin = 150, SpeedMax = 210, SizeStart = 0.016, SizeEnd = 0.01,
			BaseSpread = 0.02, BaseAccelerationY = -95,
			RotationMin = 0, RotationMax = 0, RotationSpeedMin = 0, RotationSpeedMax = 0,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.48, Squash = 1.35,
		}),
	},
	["UE Rain"] = {
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.05,
			LifetimeMin = 0.35, LifetimeMax = 0.55, BaseRate = 90,
			SpeedMin = 160, SpeedMax = 220, SizeStart = 0.022, SizeEnd = 0.014,
			BaseSpread = 0.006, BaseAccelerationY = -110,
			RotationMin = 0, RotationMax = 0, RotationSpeedMin = 0, RotationSpeedMax = 0,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.45, Squash = 1.35,
		}),
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.12,
			LifetimeMin = 0.4, LifetimeMax = 0.65, BaseRate = 70,
			SpeedMin = 120, SpeedMax = 180, SizeStart = 0.018, SizeEnd = 0.012,
			BaseSpread = 0.01, BaseAccelerationY = -95,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.5, Squash = 1.2,
		}),
		wxMakeSpec({
			Texture = SPARK_W, TransparencyMax = 0.25,
			LifetimeMin = 0.3, LifetimeMax = 0.5, BaseRate = 40,
			SpeedMin = 100, SpeedMax = 150, SizeStart = 0.015, SizeEnd = 0.01,
			BaseSpread = 0.02, BaseAccelerationY = -80,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.55, Squash = 1.0,
		}),
	},
	["Light Rain"] = {
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.14,
			LifetimeMin = 0.42, LifetimeMax = 0.65, BaseRate = 90,
			SpeedMin = 110, SpeedMax = 160, SizeStart = 0.024, SizeEnd = 0.015,
			BaseSpread = 0.012, BaseAccelerationY = -70,
			RotationMin = 0, RotationMax = 0, RotationSpeedMin = 0, RotationSpeedMax = 0,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.52, Squash = 1.15,
		}),
		wxMakeSpec({
			Texture = SPARK_W, TransparencyMax = 0.28,
			LifetimeMin = 0.35, LifetimeMax = 0.55, BaseRate = 90,
			SpeedMin = 100, SpeedMax = 150, SizeStart = 0.018, SizeEnd = 0.011,
			BaseSpread = 0.02, BaseAccelerationY = -65,
			RotationMin = 0, RotationMax = 0, RotationSpeedMin = 0, RotationSpeedMax = 0,
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			TimeScale = 0.52, Squash = 1.25,
		}),
	},
	Blizzard = {
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.1,
			LifetimeMin = 3, LifetimeMax = 5, BaseRate = 90,
			SpeedMin = 18, SpeedMax = 28, SizeStart = 0.3, SizeEnd = 0.2,
			BaseSpread = 0.8, BaseAccelerationY = -6,
		}),
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.75,
			LifetimeMin = 3, LifetimeMax = 5, BaseRate = 90,
			SpeedMin = 14, SpeedMax = 22, SizeStart = 3, SizeEnd = 5,
			BaseSpread = 1, BaseAccelerationY = -2,
		}),
	},
	Sakura = {
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.2,
			LifetimeMin = 5, LifetimeMax = 7, BaseRate = 90,
			SpeedMin = 5, SpeedMax = 10, SizeStart = 0.45, SizeEnd = 0.3,
			BaseSpread = 0.55, BaseAccelerationY = -4,
			RotationSpeedMin = -80, RotationSpeedMax = 80,
		}),
		wxMakeSpec({
			Texture = SPARK_W, TransparencyMax = 0.4,
			LifetimeMin = 4, LifetimeMax = 6, BaseRate = 50,
			SpeedMin = 3, SpeedMax = 7, SizeStart = 0.2, SizeEnd = 0.1,
			BaseSpread = 0.6, BaseAccelerationY = -2,
		}),
	},
	Ash = {
		wxMakeSpec({
			Texture = SOFT_W, TransparencyMax = 0.3,
			LifetimeMin = 6, LifetimeMax = 9, BaseRate = 90,
			SpeedMin = 3, SpeedMax = 7, SizeStart = 0.32, SizeEnd = 0.2,
			BaseSpread = 0.6, BaseAccelerationY = -2.5,
		}),
	},
	Fireflies = {
		wxMakeSpec({
			Texture = SPARK_W, TransparencyMax = 0.1,
			LifetimeMin = 3, LifetimeMax = 5, BaseRate = 80,
			SpeedMin = 1, SpeedMax = 3, SizeStart = 0.22, SizeEnd = 0.12,
			BaseSpread = 2.5, BaseAccelerationY = 0.4,
			RotationSpeedMin = -10, RotationSpeedMax = 10,
		}),
	},
}

-- Colores por defecto de cada preset (si no hay color personalizado)
local WEATHER_COLORS = {
	Snow = rgb(226, 240, 255),
	["Snow Soft"] = rgb(240, 247, 255),
	Blizzard = rgb(235, 245, 255),
	Sakura = rgb(255, 170, 210),
	Rain = rgb(255, 255, 255),
	["Light Rain"] = rgb(240, 245, 255),
	Ash = rgb(90, 90, 95),
	Fireflies = rgb(255, 220, 120),
}

local WEATHER_ORDER = { "Off", "Light Rain", "Rain", "UE Rain", "Snow", "Snow Soft", "Blizzard", "Sakura", "Ash", "Fireflies" }

local WX = { Kind = "Off", Rate = 1, Speed = 1, Size = 1, Fade = 100, Distance = 140, Height = 45,
	Custom = false, Color = rgb(200, 220, 255), RGB = false, Wind = 0, Intensity = 1, Glow = 0.6,
	Lightning = false, LInterval = 7, LFlash = 0.7, LBolt = true, LThick = 3, LColor = rgb(214, 230, 255) }

local wPart
local wEmitters = {} -- { Emitter = pe, Spec = s }

local function removeWeather()
	for _, entry in ipairs(wEmitters) do
		if entry.Emitter and entry.Emitter.Parent then entry.Emitter:Destroy() end
	end
	table.clear(wEmitters)
	if wPart then wPart:Destroy() end
	wPart = nil
end
onUnload(removeWeather)

local function wxTransparency(max)
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, max),
		NumberSequenceKeypoint.new(0.85, max),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function styleWeather()
	removeWeather()
	if WX.Kind == "Off" then return end
	local layers = WEATHER_LAYERS[WX.Kind]
	if not layers then return end
	local cam = workspace.CurrentCamera
	if not cam then return end

	local dist = math.clamp(WX.Distance or 60, 20, 200)
	local height = WX.Height or 45

	wPart = Instance.new("Part")
	wPart.Name = rndName()
	wPart.Anchored = true
	wPart.CanCollide = false
	wPart.CanQuery = false
	wPart.CanTouch = false
	wPart.CastShadow = false
	wPart.Transparency = 1
	wPart.Size = Vector3.new(dist, 1, dist)
	wPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, height, 0))
	-- workspace (no Camera): algunos anti-cheats limpian hijos de Camera
	wPart.Parent = workspace

	local intensity = WX.Intensity or 1
	local rate = WX.Rate or 1
	local speed = WX.Speed or 1
	local size = WX.Size or 1
	local glow = WX.Glow or 0.6
	local windX = (WX.Wind or 0) * 0.15
	local col = (WX.Custom or WX.RGB) and (WX.RGB and Color3.fromHSV(huePhase % 1, 0.85, 1) or WX.Color) or (WEATHER_COLORS[WX.Kind] or WX.Color)
	local colorSeq = ColorSequence.new(col)
	local fadeK = math.clamp((WX.Fade or 100) / 100, 0.2, 2)

	for _, s in ipairs(layers) do
		local pe = Instance.new("ParticleEmitter")
		pe.Shape = Enum.ParticleEmitterShape.Box
		pe.EmissionDirection = Enum.NormalId.Bottom
		pe.Enabled = true
		pe.Texture = s.Texture or SOFT_W
		pe.LightInfluence = 0
		pe.Drag = 0
		pe.ZOffset = 1
		pcall(function()
			if s.Orientation then pe.Orientation = s.Orientation end
		end)
		pe.Rate = math.min((s.BaseRate or 200) * intensity * rate, 5000)
		pe.Speed = NumberRange.new((s.SpeedMin or 40) * speed, (s.SpeedMax or 80) * speed)
		pe.Size = NumberSequence.new((s.SizeStart or 0.1) * size, (s.SizeEnd or 0.05) * size)
		pe.LightEmission = glow
		local sp = (s.BaseSpread or 0.1) * 60
		pe.SpreadAngle = Vector2.new(sp, sp)
		pe.Color = colorSeq
		pe.Acceleration = Vector3.new(windX * speed, (s.BaseAccelerationY or -40) * speed, 0)
		pe.Lifetime = NumberRange.new(s.LifetimeMin or 0.4, s.LifetimeMax or 1)
		pe.Rotation = NumberRange.new(s.RotationMin or 0, s.RotationMax or 0)
		pe.RotSpeed = NumberRange.new(s.RotationSpeedMin or 0, s.RotationSpeedMax or 0)
		local tmax = math.clamp((s.TransparencyMax or 0.3) / fadeK, 0, 1)
		pe.Transparency = wxTransparency(tmax)
		if s.TimeScale then
			pcall(function() pe.TimeScale = s.TimeScale end)
		end
		-- palitos de lluvia estilo UE
		pcall(function()
			if s.Orientation == Enum.ParticleOrientation.VelocityParallel then
				local sq = s.Squash or 1.1
				pe.Squash = NumberSequence.new(sq)
			end
		end)
		pe.Parent = wPart
		wEmitters[#wEmitters + 1] = { Emitter = pe, Spec = s }
	end
end

local function weatherBurst()
	for _, entry in ipairs(wEmitters) do
		if entry.Emitter then entry.Emitter:Emit(math.min(math.floor((WX.Rate or 1) * 80), 1500)) end
	end
end


do
local nextBolt = 8
local function lightning()
	local f = WX.LFlash
	tw(FX.flash, 0.05, { Brightness = f })
	task.delay(0.07, function() tw(FX.flash, 0.12, { Brightness = f * 0.15 }) end)
	task.delay(0.22, function() tw(FX.flash, 0.08, { Brightness = f * 0.8 }) end)
	task.delay(0.32, function() tw(FX.flash, 0.5, { Brightness = 0 }) end)
	if not WX.LBolt then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	-- rayo en zigzag cayendo desde el cielo, a una distancia aleatoria de ti
	local start = cam.CFrame.Position + Vector3.new(math.random(-90, 90), 130, math.random(-90, 90))
	local finish = start - Vector3.new(0, 200, 0)
	local anchor = Instance.new("Part")
	anchor.Name = rndName()
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = true, false, false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = CFrame.new(start)
	anchor.Parent = AX.root()
	local atts, n = {}, 7
	for i = 0, n do
		local pos = start:Lerp(finish, i / n)
		if i > 0 and i < n then pos = pos + Vector3.new(math.random(-8, 8), 0, math.random(-8, 8)) end
		local a = Instance.new("Attachment")
		a.Parent = anchor
		a.WorldPosition = pos
		atts[#atts + 1] = a
	end
	for i = 1, #atts - 1 do
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = atts[i], atts[i + 1]
		b.Width0, b.Width1 = WX.LThick, WX.LThick * 0.7
		b.Color = ColorSequence.new(WX.LColor)
		b.LightEmission = 1
		b.FaceCamera = true
		b.Parent = anchor
	end
	task.delay(0.18, function() anchor:Destroy() end)
end
WX.Strike = lightning

local wxRgbTimer = 0
everyFrame(function(dt)
	if WX.Kind ~= "Off" then
		local cam = workspace.CurrentCamera
		if cam then
			if not (wPart and wPart.Parent) then styleWeather() end
			if wPart then wPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, WX.Height or 45, 0)) end
		end
		if WX.RGB then
			wxRgbTimer = wxRgbTimer + (dt)
			if wxRgbTimer > 0.08 then
				wxRgbTimer = 0
				local col = Color3.fromHSV(huePhase % 1, 0.85, 1)
				local seq = ColorSequence.new(col)
				for _, entry in ipairs(wEmitters) do
					if entry.Emitter then entry.Emitter.Color = seq end
				end
			end
		end
	end
	if WX.Lightning then
		nextBolt = nextBolt - (dt)
		if nextBolt <= 0 then
			nextBolt = WX.LInterval + math.random() * 3
			lightning()
		end
	end
end)
end

----------------------------------------------------------------
-- LLUVIA DE ESTRELLAS
----------------------------------------------------------------
local SHOWERS = {
	Perseids = { color = rgb(200, 225, 255), speed = 1 },
	Leonids = { color = rgb(255, 230, 170), speed = 1.4 },
	Geminids = { color = rgb(190, 255, 210), speed = 0.9 },
	Lyrids = { color = rgb(255, 200, 230), speed = 1.1 },
	Draconids = { color = rgb(210, 190, 255), speed = 0.7 },
}
local SHOWER_ORDER = { "Perseids", "Leonids", "Geminids", "Lyrids", "Draconids" }
local SF = { On = false, preset = "Perseids", count = 20, rate = 150 }
local falling = {}
local sfTimer = 0

local function spawnStar()
	local cam = workspace.CurrentCamera
	if not cam or #falling >= SF.count then return end
	local sh = SHOWERS[SF.preset]
	local ang = math.random() * math.pi * 2
	local elev = math.rad(math.random(25, 70))
	local dist = math.random(380, 520)
	local dir = Vector3.new(math.cos(ang) * math.cos(elev), math.sin(elev), math.sin(ang) * math.cos(elev))
	local pos = cam.CFrame.Position + dir * dist
	local fall = Vector3.new(math.random(-100, 100) / 100, -math.random(40, 90) / 100, math.random(-100, 100) / 100).Unit

	local p = Instance.new("Part")
	p.Name = rndName()
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(5, 5, 5)
	p.Material = Enum.Material.Neon
	p.Color = sh.color
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Position = pos
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = Vector3.new(0, 2.5, 0), Vector3.new(0, -2.5, 0)
	a0.Parent, a1.Parent = p, p
	local tr = Instance.new("Trail")
	tr.Attachment0, tr.Attachment1 = a0, a1
	tr.Lifetime = 1.1
	tr.LightEmission = 1
	tr.FaceCamera = true
	tr.Color = ColorSequence.new(sh.color)
	tr.Transparency = NumberSequence.new(0, 1)
	tr.WidthScale = NumberSequence.new(1, 0)
	tr.Parent = p
	p.Parent = cam
	falling[#falling + 1] = { part = p, vel = fall * math.random(260, 380) * sh.speed, born = os.clock(), life = math.random(12, 22) / 10 }
end

everyFrame(function(dt)
	if SF.On then
		sfTimer = sfTimer + (dt)
		local interval = 60 / math.max(SF.rate, 1)
		while sfTimer >= interval do
			sfTimer = sfTimer - (interval)
			spawnStar()
		end
	end
	for i = #falling, 1, -1 do
		local s = falling[i]
		local age = os.clock() - s.born
		if age >= s.life or not s.part.Parent then
			s.part:Destroy()
			table.remove(falling, i)
		else
			s.part.Position = s.part.Position + (s.vel * dt)
			s.part.Transparency = math.clamp((age / s.life) - 0.6, 0, 1) * 2.5
		end
	end
end)
onUnload(function()
	for _, s in ipairs(falling) do s.part:Destroy() end
	table.clear(falling)
end)

----------------------------------------------------------------
-- EFECTOS: CÍRCULOS DE SALTO / ATERRIZAJE
----------------------------------------------------------------
local function matchTarget(p, kind)
	return kind == "All" or (kind == "Self" and p == player) or (kind == "Other" and p ~= player)
end

local CIRCLE_STYLES = { Ring = TEX.Ring, Crescent = TEX.Crescent, Wide = TEX.Wide, Halo = TEX.Halo, Burst = TEX.Burst, Solid = "" }
local CIRCLE_ORDER = { "Ring", "Crescent", "Wide", "Halo", "Burst", "Solid" }
local CI = { jump = false, land = false, style = "Ring", size = 4, life = 8, grow = 220, bright = 100, spin = 0,
	target = "Self", rainbow = false, color = rgb(133, 220, 255) }

local function spawnCircle(pos)
	local col = CI.rainbow and Color3.fromHSV(huePhase % 1, 0.8, 1) or CI.color
	local d = CI.size * 2
	local p = Instance.new("Part")
	p.Name = rndName()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(d, 0.05, d)
	p.CFrame = CFrame.new(pos + Vector3.new(0, 0.12, 0))
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Top
	sg.LightInfluence = 0
	sg.Brightness = 1
	sg.Parent = p
	local img
	if CIRCLE_STYLES[CI.style] == "" then
		img = Instance.new("Frame")
		img.BorderSizePixel = 0
		img.BackgroundColor3 = col
		corner(img, 9999)
		img.BackgroundTransparency = 1 - CI.bright / 100
	else
		img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Image = CIRCLE_STYLES[CI.style]
		img.ImageColor3 = col
		img.ImageTransparency = 1 - CI.bright / 100
	end
	img.Size = UDim2.fromScale(1, 1)
	img.Parent = sg
	p.Parent = workspace
	local life = CI.life / 10
	local final = CFrame.new(p.Position) * CFrame.Angles(0, math.rad(CI.spin * life), 0)
	tw(p, life, { Size = Vector3.new(d * CI.grow / 100, 0.05, d * CI.grow / 100), CFrame = final }, Enum.EasingStyle.Quint)
	if img:IsA("ImageLabel") then tw(img, life, { ImageTransparency = 1 }) else tw(img, life, { BackgroundTransparency = 1 }) end
	Debris:AddItem(p, life + 0.1)
end

local function groundPos(char, hrp)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -12, 0), params)
	return hit and hit.Position or (hrp.Position - Vector3.new(0, 3, 0))
end

local function hookCircles(p, char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum or not ALIVE then return end
	hum.StateChanged:Connect(function(_, new)
		if not ALIVE or not matchTarget(p, CI.target) then return end
		local want = (new == Enum.HumanoidStateType.Jumping and CI.jump) or (new == Enum.HumanoidStateType.Landed and CI.land)
		if want then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then pcall(spawnCircle, groundPos(char, hrp)) end
		end
	end)
end

----------------------------------------------------------------
-- EFECTOS: TRAIL
----------------------------------------------------------------
local TR = { on = false, target = "Self", color = rgb(133, 220, 255), color2 = rgb(80, 120, 255), rainbow = false,
	width = 10, length = 9, bright = 85, always = false }
local trails = {}

local function clearTrail(p)
	local rec = trails[p]
	if not rec then return end
	-- NEVER destroy hrp — only trail + attachments
	pcall(function() if rec.trail then rec.trail:Destroy() end end)
	pcall(function() if rec.a0 then rec.a0:Destroy() end end)
	pcall(function() if rec.a1 then rec.a1:Destroy() end end)
	trails[p] = nil
end
local function buildTrail(p)
	clearTrail(p)
	if not (TR.on and matchTarget(p, TR.target)) then return end
	local char = p.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local half = math.clamp(TR.width / 8, 0.05, 4)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = "EcoGX_Trail0", "EcoGX_Trail1"
	a0.Position, a1.Position = Vector3.new(0, half, 0), Vector3.new(0, -half, 0)
	a0.Parent, a1.Parent = hrp, hrp
	local tr = Instance.new("Trail")
	tr.Name = "EcoGX_Trail"
	tr.Attachment0, tr.Attachment1 = a0, a1
	tr.Lifetime = math.clamp(TR.length / 8, 0.1, 8)
	tr.LightEmission = 1
	tr.FaceCamera = true
	tr.MinLength = 0.05
	tr.Color = ColorSequence.new(TR.color, TR.color2)
	local base = 1 - math.clamp(TR.bright, 0, 100) / 100 * 0.95
	tr.Transparency = NumberSequence.new(base, 1)
	tr.WidthScale = NumberSequence.new(1, 0.2)
	tr.Enabled = TR.always and true or false
	tr.Parent = hrp
	trails[p] = { a0 = a0, a1 = a1, trail = tr, hrp = hrp }
end
local function refreshTrails()
	-- soft refresh: update existing without destroy when possible
	for _, p in ipairs(Players:GetPlayers()) do
		local rec = trails[p]
		if TR.on and matchTarget(p, TR.target) then
			if rec and rec.trail and rec.trail.Parent and rec.hrp and rec.hrp.Parent then
				local tr = rec.trail
				tr.Lifetime = math.clamp(TR.length / 8, 0.1, 8)
				tr.Color = ColorSequence.new(TR.color, TR.color2)
				local base = 1 - math.clamp(TR.bright, 0, 100) / 100 * 0.95
				tr.Transparency = NumberSequence.new(base, 1)
				tr.Enabled = TR.always and true or tr.Enabled
				local half = math.clamp(TR.width / 8, 0.05, 4)
				if rec.a0 then rec.a0.Position = Vector3.new(0, half, 0) end
				if rec.a1 then rec.a1.Position = Vector3.new(0, -half, 0) end
			else
				buildTrail(p)
			end
		else
			clearTrail(p)
		end
	end
end
onUnload(function() for p in pairs(trails) do clearTrail(p) end end)

everyFrame(function()
	if not TR.on then return end
	for p, t in pairs(trails) do
		if t.trail.Parent then
			if TR.rainbow then
				local h = huePhase % 1
				t.trail.Color = ColorSequence.new(Color3.fromHSV(h, 0.85, 1), Color3.fromHSV((h + 0.2) % 1, 0.85, 1))
			end
			if not TR.always then t.trail.Enabled = t.hrp.AssemblyLinearVelocity.Magnitude > 2 end
		end
	end
end)

----------------------------------------------------------------
-- EFECTOS: CHINA HAT (mesh FileMesh + PointLight)
----------------------------------------------------------------
local CHH = {
	on = false,
	color = rgb(255, 105, 180),
	lightColor = rgb(255, 105, 180),
	lightBrightness = 0,
	lightRange = 12,
	scale = Vector3.new(1.7, 1.1, 1.7),
	trans = 0.2,
	rainbow = false,
	size = 100, -- % sobre scale base
}
local hatPart, hatMesh, hatLight = nil, nil, nil
local function removeHat()
	if hatPart then pcall(function() hatPart:Destroy() end) end
	hatPart, hatMesh, hatLight = nil, nil, nil
end
local function buildHat()
	removeHat()
	if not CHH.on then return end
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if not head then return end

	local cone = Instance.new("Part")
	cone.Name = rndName()
	cone.Size = Vector3.new(1, 1, 1)
	cone.Material = Enum.Material.Neon
	cone.Transparency = CHH.trans
	cone.Anchored = false
	cone.CanCollide = false
	cone.CanQuery = false
	cone.CanTouch = false
	cone.CastShadow = false
	cone.Massless = true
	cone.Color = CHH.color

	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://1033714"
	local sc = (CHH.size or 100) / 100
	mesh.Scale = Vector3.new(CHH.scale.X * sc, CHH.scale.Y * sc, CHH.scale.Z * sc)
	mesh.Parent = cone

	local weld = Instance.new("Weld")
	weld.Part0 = head
	weld.Part1 = cone
	weld.C0 = CFrame.new(0, 0.9, 0)
	weld.Parent = cone

	local light = Instance.new("PointLight")
	light.Color = CHH.lightColor
	light.Brightness = CHH.lightBrightness
	light.Range = CHH.lightRange
	light.Shadows = true
	light.Parent = cone

	cone.Parent = char
	hatPart, hatMesh, hatLight = cone, mesh, light
end
everyFrame(function()
	if CHH.on and CHH.rainbow and hatPart and hatPart.Parent then
		local c = Color3.fromHSV((huePhase * 1.5) % 1, 0.85, 1)
		hatPart.Color = c
		if hatLight then hatLight.Color = c end
	end
end)
onUnload(removeHat)

----------------------------------------------------------------
-- EFECTOS: RUNAS ORBITALES
----------------------------------------------------------------
local RU = { on = false, count = 14, speed = 40, radius = 5, mode = "Theme", color = rgb(255, 255, 255), height = 2 }
local RUNE_CHARS = { "✦", "✧", "❖", "✺", "☾", "✶", "✷", "❂", "✹" }
local runes, runeFolder = {}, nil
local function removeRunes()
	if runeFolder then runeFolder:Destroy() end
	runeFolder = nil
	table.clear(runes)
end
local function buildRunes()
	removeRunes()
	if not RU.on then return end
	runeFolder = Instance.new("Folder")
	runeFolder.Name = rndName()
	runeFolder.Parent = workspace.CurrentCamera
	for i = 1, RU.count do
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Transparency = 1
		part.Size = Vector3.one * 0.2
		part.Parent = runeFolder
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(34, 34)
		bb.AlwaysOnTop = false
		bb.LightInfluence = 0
		bb.Adornee = part
		bb.Parent = part
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.fromScale(1, 1)
		tl.BackgroundTransparency = 1
		tl.Text = RUNE_CHARS[(i - 1) % #RUNE_CHARS + 1]
		tl.TextScaled = true
		tl.Font = Enum.Font.GothamBold
		tl.TextColor3 = rgb(255, 255, 255)
		tl.Parent = bb
		local st = Instance.new("UIStroke")
		st.Thickness = 1.5
		st.Transparency = 0.5
		st.Parent = tl
		runes[#runes + 1] = { part = part, label = tl, stroke = st, phase = i / RU.count }
	end
end
everyFrame(function(dt, now)
	if not RU.on or #runes == 0 then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local base = hrp.Position
	for i, r in ipairs(runes) do
		local a = math.rad(now * RU.speed) + r.phase * math.pi * 2
		local y = math.sin(now * 1.3 + i) * 0.8 + RU.height - 2 + (i % 3) * 0.9
		r.part.Position = base + Vector3.new(math.cos(a) * RU.radius, y, math.sin(a) * RU.radius)
		local c
		if RU.mode == "Rainbow" then c = Color3.fromHSV((huePhase * 2 + r.phase) % 1, 0.8, 1)
		elseif RU.mode == "Single" then c = RU.color
		else c = THEME.accent end
		r.label.TextColor3 = c
		r.stroke.Color = c
	end
end)
onUnload(removeRunes)

----------------------------------------------------------------
-- PANTALLA: CROSSHAIR
----------------------------------------------------------------
local CX = { on = false, hide = false, followMouse = false, gap = 4, len = 8, th = 2, spin = 0, color = rgb(255, 255, 255),
	outline = rgb(0, 0, 0), style = "Cross", dot = false, rgb = false }
local cross, paintCross
do
cross = Instance.new("Frame")
cross.Name = "Crosshair"
cross.AnchorPoint = Vector2.new(0.5, 0.5)
cross.Position = UDim2.fromScale(0.5, 0.5)
cross.Size = UDim2.fromOffset(0, 0)
cross.BackgroundTransparency = 1
cross.Visible = false
cross.Parent = hud
local lines = {}
for i = 1, 4 do
	local l = Instance.new("Frame")
	l.BorderSizePixel = 0
	l.Parent = cross
	local s = Instance.new("UIStroke")
	s.Thickness = 1
	s.Parent = l
	lines[i] = { frame = l, stroke = s }
end
local dotF = Instance.new("Frame")
dotF.AnchorPoint = Vector2.new(0.5, 0.5)
dotF.BorderSizePixel = 0
dotF.Parent = cross
corner(dotF, 9999)
local dotS = Instance.new("UIStroke")
dotS.Thickness = 1
dotS.Parent = dotF
local ringF = Instance.new("Frame")
ringF.AnchorPoint = Vector2.new(0.5, 0.5)
ringF.BackgroundTransparency = 1
ringF.Parent = cross
corner(ringF, 9999)
local ringS = Instance.new("UIStroke")
ringS.Parent = ringF

local mouseIconSaved
function paintCross()
	cross.Visible = CX.on
	local useCol = CX.rgb and Color3.fromHSV(huePhase % 1, 0.85, 1) or CX.color
	local g, L, t = CX.gap, CX.len, CX.th
	local showLines = CX.style == "Cross" or CX.style == "Cross + Dot"
	local geo = {
		{ Vector2.new(-t / 2, -g - L), Vector2.new(t, L) },
		{ Vector2.new(-t / 2, g), Vector2.new(t, L) },
		{ Vector2.new(-g - L, -t / 2), Vector2.new(L, t) },
		{ Vector2.new(g, -t / 2), Vector2.new(L, t) },
	}
	for i, l in ipairs(lines) do
		l.frame.Visible = showLines
		l.frame.Position = UDim2.fromOffset(geo[i][1].X, geo[i][1].Y)
		l.frame.Size = UDim2.fromOffset(geo[i][2].X, geo[i][2].Y)
		l.frame.BackgroundColor3 = useCol
		l.stroke.Color = CX.outline
	end
	dotF.Visible = CX.dot or CX.style == "Dot" or CX.style == "Cross + Dot"
	dotF.Size = UDim2.fromOffset(t + 2, t + 2)
	dotF.BackgroundColor3 = useCol
	dotS.Color = CX.outline
	ringF.Visible = CX.style == "Circle"
	ringF.Size = UDim2.fromOffset(g * 2 + L, g * 2 + L)
	ringS.Thickness = t
	ringS.Color = useCol
	if CX.on and CX.hide then
		if mouseIconSaved == nil then mouseIconSaved = UserInputService.MouseIconEnabled end
		UserInputService.MouseIconEnabled = false
	elseif mouseIconSaved ~= nil then
		UserInputService.MouseIconEnabled = mouseIconSaved
		mouseIconSaved = nil
	end
end
paintCross()
everyFrame(function(dt)
	if CX.on then
		if CX.followMouse then
			-- Posición absoluta del cursor en el ScreenGui (IgnoreGuiInset=true)
			local m = UserInputService:GetMouseLocation()
			cross.AnchorPoint = Vector2.new(0.5, 0.5)
			cross.Position = UDim2.fromOffset(m.X, m.Y)
		else
			cross.Position = UDim2.fromScale(0.5, 0.5)
		end
		if CX.spin > 0 then cross.Rotation = (cross.Rotation + CX.spin * 36 * dt) % 360 end
		if CX.rgb then paintCross() end
	end
end)
onUnload(function()
	if mouseIconSaved ~= nil then UserInputService.MouseIconEnabled = mouseIconSaved end
end)
end

----------------------------------------------------------------
-- PANTALLA: GRÁFICA DE VELOCIDAD, MARCA DE AGUA, LISTA DE HOTKEYS
----------------------------------------------------------------
local HUDS = { graph = false, mark = true, keys = false, letterbox = false, lbSize = 12, vignette = false, vIntensity = 55, vSize = 30 }

local graph
do
graph = Instance.new("Frame")
graph.Size = UDim2.fromOffset(200, 76)
graph.Position = UDim2.new(0, 14, 1, -92)
graph.BackgroundColor3 = THEME.bar
graph.BackgroundTransparency = 0.2
graph.BorderSizePixel = 0
graph.Visible = false
graph.Parent = hud
corner(graph, 8)
local graphStroke = stroke(graph, THEME.accent, 1, 0.5)
onAccent(function() graphStroke.Color = THEME.accent end)
local graphText = label(graph, "Velocidad: 0", 11, THEME.text, Enum.Font.GothamMedium)
graphText.Size = UDim2.new(1, -12, 0, 16)
graphText.Position = UDim2.fromOffset(8, 3)
local bars = {}
local BARN = 48
for i = 1, BARN do
	local b = Instance.new("Frame")
	b.AnchorPoint = Vector2.new(0, 1)
	b.Size = UDim2.new(0, 3, 0, 2)
	b.Position = UDim2.new(0, 8 + (i - 1) * 4, 1, -6)
	b.BorderSizePixel = 0
	b.Parent = graph
	onAccent(function() b.BackgroundColor3 = THEME.accent end)
	bars[i] = b
end
local speedHist = table.create(BARN, 0)
local graphTimer = 0
everyFrame(function(dt)
	if not HUDS.graph then return end
	graphTimer = graphTimer + (dt)
	if graphTimer < 0.05 then return end
	graphTimer = 0
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local sp = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
	table.remove(speedHist, 1)
	speedHist[BARN] = sp
	local mx = 30
	for _, v in ipairs(speedHist) do mx = math.max(mx, v) end
	for i, b in ipairs(bars) do
		b.Size = UDim2.new(0, 3, 0, math.max(2, (speedHist[i] / mx) * 44))
	end
	graphText.Text = string.format("Velocidad: %.1f studs/s", sp)
end)

end

do
-- Marca de agua con el mismo diseño exacto que la del UI (Library:CreateWatermark):
-- fondo negro con degradado, borde con degradado, SourceSans 14, acento en color del menú.
local mark = Instance.new("Frame")
mark.Name = "EcoxWatermark"
mark.Position = UDim2.fromOffset(5, 5)
mark.Size = UDim2.fromOffset(400, 20)
mark.BorderColor3 = rgb(0, 0, 0)
mark.BorderSizePixel = 0
mark.BackgroundColor3 = rgb(0, 0, 0)
mark.ZIndex = 10000
mark.Parent = hud

local markGrad = Instance.new("UIGradient")
markGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.25, 0.6119999885559082),
	NumberSequenceKeypoint.new(0.5, 0.625),
	NumberSequenceKeypoint.new(0.75, 0.625),
	NumberSequenceKeypoint.new(1, 1),
})
markGrad.Parent = mark

local markStroke = Instance.new("UIStroke")
markStroke.Parent = mark

local markStrokeGrad = Instance.new("UIGradient")
markStrokeGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.232, 0.4000000059604645),
	NumberSequenceKeypoint.new(0.5, 0.4000000059604645),
	NumberSequenceKeypoint.new(0.75, 0.4000000059604645),
	NumberSequenceKeypoint.new(1, 1),
})
markStrokeGrad.Parent = markStroke

local markText = Instance.new("TextLabel")
markText.Name = "Text"
markText.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
markText.TextColor3 = rgb(208, 208, 208)
markText.BorderColor3 = rgb(0, 0, 0)
markText.Text = "Ecox"
markText.Size = UDim2.new(1, 0, 1, 0)
markText.BackgroundTransparency = 1
markText.TextXAlignment = Enum.TextXAlignment.Left
markText.BorderSizePixel = 0
markText.ZIndex = 10000
markText.RichText = true
markText.TextSize = 14
markText.BackgroundColor3 = rgb(255, 255, 255)
markText.Parent = mark

local markTextStroke = Instance.new("UIStroke")
markTextStroke.LineJoinMode = Enum.LineJoinMode.Miter
markTextStroke.Color = rgb(50, 50, 50)
markTextStroke.Parent = markText

local markPad = Instance.new("UIPadding")
markPad.PaddingRight = UDim.new(0, 22)
markPad.PaddingLeft = UDim.new(0, 22)
markPad.Parent = markText

local fpsAvg, markTimer = 60, 99
local wmDrag = { on = false, dragging = false, start = nil, origin = nil }
GENV.__EcoxWatermarkMove = function(v) wmDrag.on = v and true or false end
mark.Active = true
pcall(function()
	connect(mark.InputBegan, function(input)
		if not wmDrag.on then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			wmDrag.dragging = true
			wmDrag.start = input.Position
			wmDrag.origin = mark.AbsolutePosition
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if not wmDrag.dragging or not wmDrag.start then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - wmDrag.start
			mark.Position = UDim2.fromOffset(wmDrag.origin.X + delta.X, wmDrag.origin.Y + delta.Y)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			wmDrag.dragging = false
		end
	end)
end)

everyFrame(function(dt)
	fpsAvg = fpsAvg + (((1 / math.max(dt, 1e-4)) - fpsAvg) * 0.08)
	mark.Visible = HUDS.mark
	if not HUDS.mark then markTimer = 99 return end
	markTimer = markTimer + (dt)
	if markTimer < 0.35 then return end
	markTimer = 0
	local ping = 0
	pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
	local uname = player.DisplayName ~= "" and player.DisplayName or player.Name
	local c = THEME.accent
	local ac = string.format("rgb(%d, %d, %d)", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	markText.Text = string.format(
		"<font color='%s'>EcoGX</font> | %s | %d FPS | %s | %dms",
		ac, uname, math.floor(fpsAvg + 0.5), os.date("%H:%M:%S"), ping
	)
	mark.Size = UDim2.fromOffset(math.max(280, markText.TextBounds.X + 44), 22)
end)

end

do
local keyList = Instance.new("TextLabel")
keyList.AnchorPoint = Vector2.new(1, 0)
keyList.Position = UDim2.new(1, -14, 0, 14)
keyList.Size = UDim2.fromOffset(190, 0)
keyList.AutomaticSize = Enum.AutomaticSize.Y
keyList.BackgroundColor3 = THEME.bar
keyList.BackgroundTransparency = 0.15
keyList.BorderSizePixel = 0
keyList.RichText = true
keyList.Font = Enum.Font.GothamMedium
keyList.TextSize = 12
keyList.TextColor3 = THEME.text
keyList.TextXAlignment = Enum.TextXAlignment.Left
keyList.TextYAlignment = Enum.TextYAlignment.Top
keyList.Visible = false
keyList.Parent = hud
corner(keyList, 8)
do
	local pd = Instance.new("UIPadding")
	pd.PaddingLeft, pd.PaddingRight, pd.PaddingTop, pd.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 8), UDim.new(0, 8)
	pd.Parent = keyList
end
local keyTimer = 0
everyFrame(function(dt)
	keyList.Visible = HUDS.keys
	if not HUDS.keys then return end
	keyTimer = keyTimer + (dt)
	if keyTimer < 0.25 then return end
	keyTimer = 0
	local out = { '<font color="#' .. hex(THEME.accent) .. '"><b>HOTKEYS</b></font>' }
	for _, e in ipairs(hotkeys) do
		local k = e.key()
		if k then
			local on = e.state and e.state()
			local col = (on == nil) and "#B4BEDC" or (on and "#46C878" or "#DC505F")
			out[#out + 1] = string.format('<font color="%s">%s</font>  <font color="#8C98BE">[%s]</font>', col, e.name, k.Name)
		end
	end
	keyList.Text = table.concat(out, "\n")
end)

end

-- Cinemático (barras) y viñeta
local paintOverlay
do
local barTop, barBot = Instance.new("Frame"), Instance.new("Frame")
for _, b in ipairs({ barTop, barBot }) do
	b.BackgroundColor3 = rgb(0, 0, 0)
	b.BorderSizePixel = 0
	b.Visible = false
	b.Parent = hud
end
barTop.Position = UDim2.fromScale(0, 0)
barBot.AnchorPoint = Vector2.new(0, 1)
barBot.Position = UDim2.fromScale(0, 1)
local vig = {}
function paintOverlay()
	barTop.Visible, barBot.Visible = HUDS.letterbox, HUDS.letterbox
	barTop.Size = UDim2.new(1, 0, HUDS.lbSize / 100, 0)
	barBot.Size = UDim2.new(1, 0, HUDS.lbSize / 100, 0)
	for _, v in ipairs(vig) do
		v.f.Visible = HUDS.vignette
		v.g.Transparency = NumberSequence.new(1 - HUDS.vIntensity / 100, 1)
		if v.horizontal then v.f.Size = UDim2.new(HUDS.vSize / 100, 0, 1, 0) else v.f.Size = UDim2.new(1, 0, HUDS.vSize / 100, 0) end
	end
end
for _, d in ipairs({
	{ rot = 90, a = Vector2.new(0, 0), pos = UDim2.fromScale(0, 0), h = false },
	{ rot = 270, a = Vector2.new(0, 1), pos = UDim2.fromScale(0, 1), h = false },
	{ rot = 0, a = Vector2.new(0, 0), pos = UDim2.fromScale(0, 0), h = true },
	{ rot = 180, a = Vector2.new(1, 0), pos = UDim2.fromScale(1, 0), h = true },
}) do
	local f = Instance.new("Frame")
	f.AnchorPoint = d.a
	f.Position = d.pos
	f.BackgroundColor3 = rgb(0, 0, 0)
	f.BorderSizePixel = 0
	f.Visible = false
	f.Parent = hud
	local g = Instance.new("UIGradient")
	g.Rotation = d.rot
	g.Parent = f
	vig[#vig + 1] = { f = f, g = g, horizontal = d.h }
end
paintOverlay()
end

----------------------------------------------------------------
-- ESP DE JUGADORES: caja, nombre, distancia, vida, trazadores y resaltado
-- Se dibuja con Frames de UI (sin la librería Drawing → funciona también en móvil)
----------------------------------------------------------------
AX.esp = (function()
	local E = {
		on = false, teamCheck = false, teamColor = false, maxDist = 1500, nameType = "Visible", rgb = false,
		onlyAlive = true,
		box = true, boxStyle = "Completa", boxColor = rgb(255, 70, 70), boxThick = 1, boxWidth = 0.6,
		name = true, nameColor = rgb(255, 255, 255), nameSize = 13,
		dist = true, distColor = rgb(200, 200, 200), distSize = 12,
		hp = true, hpFull = rgb(80, 220, 120), hpLow = rgb(230, 60, 60), hpWidth = 3,
		hpText = false, hpTextSize = 12, hpTextColor = rgb(255, 255, 255),
		tracer = false, tracerOrigin = "Abajo", tracerColor = rgb(255, 70, 70), tracerThick = 1,
		hl = false, hlFill = rgb(255, 70, 70), hlOutline = rgb(255, 255, 255), hlFillT = 0.6, hlWalls = true,
		outline = false, outlineColor = rgb(255, 255, 255), outlineT = 0.2,
		skeleton = false, skelColor = rgb(255, 255, 255), skelThick = 1.5,
		headDot = false, headDotSize = 6, headDotColor = rgb(255, 80, 80),
		arrow = false, arrowSize = 14, arrowColor = rgb(255, 80, 80),
		box3d = false, box3dColor = rgb(255, 70, 70), box3dThick = 1,
		butterfly = false, butterflyCount = 12, butterflyColor = rgb(255, 150, 220),
	}

	local espGui = Instance.new("ScreenGui")
	espGui.Name = rndName()
	espGui.ResetOnSpawn = false
	espGui.IgnoreGuiInset = true
	espGui.DisplayOrder = 5
	espGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(espGui) end end)
	espGui.Parent = guiParent()

	local items = {}
	local black = Color3.new(0, 0, 0)

	local function mk(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function lineFrame()
		return mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Active = false }, espGui)
	end
	local function newItem()
		local it = {}
		it.box = mk("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Active = false }, espGui)
		it.stroke = mk("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, it.box)
		it.corners = {}
		for i = 1, 8 do
			it.corners[i] = mk("Frame", { BorderSizePixel = 0, Visible = false, Active = false }, it.box)
		end
		local function text(anchorY)
			return mk("TextLabel", {
				BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "", Visible = false,
				TextStrokeTransparency = 0.4, TextStrokeColor3 = black, AnchorPoint = Vector2.new(0.5, anchorY),
				TextWrapped = false, Active = false,
			}, espGui)
		end
		it.name = text(1)
		it.dist = text(0)
		it.hpText = text(0.5)
		it.hpBack = mk("Frame", { BackgroundColor3 = black, BackgroundTransparency = 0.35, BorderSizePixel = 0, Visible = false, Active = false }, espGui)
		it.hpFill = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 1, 1, -1) }, it.hpBack)
		it.tracer = lineFrame()
		it.headDot = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Active = false }, espGui)
		local hdCorner = Instance.new("UICorner"); hdCorner.CornerRadius = UDim.new(1, 0); hdCorner.Parent = it.headDot
		it.arrow = mk("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = "▼", Visible = false, Active = false,
			TextStrokeTransparency = 0.3, TextStrokeColor3 = black, AnchorPoint = Vector2.new(0.5, 0.5),
			TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
		}, espGui)
		-- skeleton: hasta 16 segmentos
		it.skel = {}
		for i = 1, 16 do it.skel[i] = lineFrame() end
		-- box3d: 12 aristas
		it.b3 = {}
		for i = 1, 12 do it.b3[i] = lineFrame() end
		return it
	end
	local function hideLines(list)
		if not list then return end
		for _, f in ipairs(list) do f.Visible = false end
	end
	local function hide2D(it)
		it.box.Visible = false
		it.name.Visible = false
		it.dist.Visible = false
		it.hpBack.Visible = false
		it.tracer.Visible = false
		it.hpText.Visible = false
		it.headDot.Visible = false
		it.arrow.Visible = false
		hideLines(it.skel)
		hideLines(it.b3)
	end
	local function hideItem(it)
		hide2D(it)
		if it.hl then it.hl.Enabled = false end
	end
	local function removeItem(p)
		local it = items[p]
		if not it then return end
		items[p] = nil
		for _, k in ipairs({ "box", "name", "dist", "hpBack", "tracer", "hl", "hpText", "headDot", "arrow" }) do
			if it[k] then pcall(function() it[k]:Destroy() end) end
		end
		hideLines(it.skel); hideLines(it.b3)
		for _, f in ipairs(it.skel or {}) do pcall(function() f:Destroy() end) end
		for _, f in ipairs(it.b3 or {}) do pcall(function() f:Destroy() end) end
	end
	local function drawSeg(frame, a, b, thick, col)
		local d = b - a
		local len = d.Magnitude
		if len < 1 then frame.Visible = false return end
		frame.Visible = true
		frame.Size = UDim2.fromOffset(len, thick)
		frame.Position = UDim2.fromOffset((a.X + b.X) * 0.5, (a.Y + b.Y) * 0.5)
		frame.Rotation = math.deg(math.atan2(d.Y, d.X))
		frame.BackgroundColor3 = col
	end
	local function w2v(cam, world)
		local v, on = cam:WorldToViewportPoint(world)
		return Vector2.new(v.X, v.Y), on and v.Z > 0
	end
	local function tint(p, base)
		if E.rgb then return Color3.fromHSV(huePhase % 1, 0.85, 1) end
		if E.teamColor and p.Team then return p.TeamColor.Color end
		return base
	end

	local cleared = true
	local function update()
		if not E.on then
			if not cleared then
				cleared = true
				for _, it in pairs(items) do hideItem(it) end
			end
			return
		end
		cleared = false
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vs = cam.ViewportSize
		local camPos = cam.CFrame.Position

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local char = p.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local ok = hum ~= nil and hrp ~= nil and hum.Health > 0
				if ok and E.teamCheck and p.Team ~= nil and p.Team == player.Team then ok = false end
				if ok and BL and BL.ids and BL.ids[p.UserId] then ok = false end
				local dist = 0
				if ok then
					dist = (camPos - hrp.Position).Magnitude
					if dist > E.maxDist then ok = false end
				end

				local it = items[p]
				if not ok then
					if it then hideItem(it) end
				else
					if not it then it = newItem(); items[p] = it end

					-- resaltado (independiente de la proyección en pantalla)
					if E.hl then
						if not it.hl then it.hl = mk("Highlight", {}, espGui) end
						if it.hl.Adornee ~= char then it.hl.Adornee = char end
						it.hl.Enabled = true
						it.hl.FillColor = tint(p, E.hlFill)
						it.hl.OutlineColor = E.hlOutline
						it.hl.FillTransparency = E.hlFillT
						it.hl.OutlineTransparency = 0
						it.hl.DepthMode = E.hlWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
					elseif it.hl then
						it.hl.Enabled = false
					end

					-- proyección: cabeza arriba, pies abajo
					local pos = hrp.Position
					local head = char:FindFirstChild("Head")
					local topY = head and (head.Position.Y + head.Size.Y * 0.5 + 0.15) or (pos.Y + 2.8)
					local drop = math.max(hum.HipHeight + hrp.Size.Y * 0.5, 3)
					local topV = cam:WorldToViewportPoint(Vector3.new(pos.X, topY, pos.Z))
					local botV = cam:WorldToViewportPoint(Vector3.new(pos.X, pos.Y - drop, pos.Z))
					local h = math.abs(botV.Y - topV.Y)
					local w = h * E.boxWidth
					local cx = (topV.X + botV.X) * 0.5
					local y = math.min(topV.Y, botV.Y)
					local x = cx - w * 0.5
					if topV.Z <= 0 or botV.Z <= 0 or h < 2 or cx + w < -60 or cx - w > vs.X + 60 or y + h < -60 or y > vs.Y + 60 then
						hide2D(it)
					else
						x, y, w, h = math.floor(x + 0.5), math.floor(y + 0.5), math.floor(w + 0.5), math.floor(h + 0.5)

						-- caja
						if E.box then
							it.box.Visible = true
							it.box.Position = UDim2.fromOffset(x, y)
							it.box.Size = UDim2.fromOffset(w, h)
							local c = tint(p, E.boxColor)
							local th = E.boxThick
							if E.boxStyle == "Completa" then
								it.stroke.Enabled = true
								it.stroke.Color = c
								it.stroke.Thickness = th
								for i = 1, 8 do it.corners[i].Visible = false end
							else
								it.stroke.Enabled = false
								local len = math.clamp(math.min(w, h) * 0.3, 4, 40)
								local cr = it.corners
								local def = {
									{ 0, 0, len, th }, { 0, 0, th, len },
									{ w - len, 0, len, th }, { w - th, 0, th, len },
									{ 0, h - th, len, th }, { 0, h - len, th, len },
									{ w - len, h - th, len, th }, { w - th, h - len, th, len },
								}
								for i = 1, 8 do
									local f, d = cr[i], def[i]
									f.Visible = true
									f.BackgroundColor3 = c
									f.Position = UDim2.fromOffset(d[1], d[2])
									f.Size = UDim2.fromOffset(d[3], d[4])
								end
							end
						else
							it.box.Visible = false
						end

						-- nombre (encima de la caja)
						if E.name then
							local l = it.name
							l.Visible = true
							l.Text = (E.nameType == "Usuario") and p.Name or p.DisplayName
							l.TextSize = E.nameSize
							l.TextColor3 = tint(p, E.nameColor)
							l.Size = UDim2.fromOffset(260, E.nameSize + 2)
							l.Position = UDim2.fromOffset(x + w * 0.5, y - 2)
						else
							it.name.Visible = false
						end

						-- distancia (debajo de la caja)
						if E.dist then
							local l = it.dist
							l.Visible = true
							l.Text = string.format("%dm", math.floor(dist + 0.5))
							l.TextSize = E.distSize
							l.TextColor3 = E.distColor
							l.Size = UDim2.fromOffset(160, E.distSize + 2)
							l.Position = UDim2.fromOffset(x + w * 0.5, y + h + 1)
						else
							it.dist.Visible = false
						end

						-- barra de vida (a la izquierda)
						if E.hp then
							local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
							it.hpBack.Visible = true
							it.hpBack.Position = UDim2.fromOffset(x - E.hpWidth - 4, y)
							it.hpBack.Size = UDim2.fromOffset(E.hpWidth + 2, h)
							it.hpFill.Size = UDim2.fromOffset(E.hpWidth, math.max(1, (h - 2) * frac))
							it.hpFill.BackgroundColor3 = E.hpLow:Lerp(E.hpFull, frac)
						else
							it.hpBack.Visible = false
						end

						-- trazador (línea desde la pantalla hasta los pies)
						if E.tracer then
							local a
							if E.tracerOrigin == "Arriba" then a = Vector2.new(vs.X * 0.5, 0)
							elseif E.tracerOrigin == "Centro" then a = Vector2.new(vs.X * 0.5, vs.Y * 0.5)
							else a = Vector2.new(vs.X * 0.5, vs.Y) end
							local b = Vector2.new(x + w * 0.5, y + h)
							local d = b - a
							local len = d.Magnitude
							local t = it.tracer
							t.Visible = len > 1
							t.Size = UDim2.fromOffset(len, E.tracerThick)
							t.Position = UDim2.fromOffset((a.X + b.X) * 0.5, (a.Y + b.Y) * 0.5)
							t.Rotation = math.deg(math.atan2(d.Y, d.X))
							t.BackgroundColor3 = tint(p, E.tracerColor)
						else
							it.tracer.Visible = false
						end

						-- texto de vida
						if E.hpText then
							local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
							local ht = it.hpText
							ht.Visible = true
							ht.Text = string.format("%d", math.floor(hum.Health + 0.5))
							ht.TextSize = E.hpTextSize
							ht.TextColor3 = E.hpLow:Lerp(E.hpFull, frac)
							ht.Size = UDim2.fromOffset(60, E.hpTextSize + 2)
							ht.Position = UDim2.fromOffset(x - E.hpWidth - 28, y + h * 0.5)
						else
							it.hpText.Visible = false
						end

						-- punto en la cabeza
						if E.headDot then
							local head = char:FindFirstChild("Head")
							if head then
								local hv, hon = w2v(cam, head.Position)
								if hon then
									it.headDot.Visible = true
									local s = E.headDotSize
									it.headDot.Size = UDim2.fromOffset(s, s)
									it.headDot.Position = UDim2.fromOffset(hv.X, hv.Y)
									it.headDot.BackgroundColor3 = tint(p, E.headDotColor)
								else
									it.headDot.Visible = false
								end
							else
								it.headDot.Visible = false
							end
						else
							it.headDot.Visible = false
						end

						-- flecha sobre la cabeza
						if E.arrow then
							it.arrow.Visible = true
							it.arrow.TextSize = E.arrowSize
							it.arrow.TextColor3 = tint(p, E.arrowColor)
							it.arrow.Size = UDim2.fromOffset(E.arrowSize + 8, E.arrowSize + 8)
							it.arrow.Position = UDim2.fromOffset(x + w * 0.5, y - E.arrowSize - 4)
						else
							it.arrow.Visible = false
						end

						-- esqueleto (huesos principales)
						if E.skeleton then
							local function partPos(name)
								local pr = char:FindFirstChild(name)
								if pr and pr:IsA("BasePart") then return pr.Position end
								return nil
							end
							local joints = {
								{ "Head", "UpperTorso" }, { "Head", "Torso" },
								{ "UpperTorso", "LowerTorso" }, { "Torso", "HumanoidRootPart" },
								{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
								{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
								{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
								{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
								-- R6 fallbacks
								{ "Torso", "Left Arm" }, { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
							}
							local col = tint(p, E.skelColor)
							local si = 0
							for _, pair in ipairs(joints) do
								if si >= 16 then break end
								local p0, p1 = partPos(pair[1]), partPos(pair[2])
								if p0 and p1 then
									local a, oa = w2v(cam, p0)
									local b, ob = w2v(cam, p1)
									if oa and ob then
										si = si + (1)
										drawSeg(it.skel[si], a, b, E.skelThick, col)
									end
								end
							end
							for i = si + 1, 16 do it.skel[i].Visible = false end
						else
							hideLines(it.skel)
						end

						-- caja 3D (aristas del bounding box orientado)
						if E.box3d then
							local cf = hrp.CFrame
							local size = Vector3.new(math.max(hrp.Size.X, 2) * 1.1, h * 0.02 + 3, math.max(hrp.Size.Z, 1) * 1.1)
							-- estima altura desde proyección
							local half = Vector3.new(0.9, 2.6, 0.9)
							pcall(function()
								local head = char:FindFirstChild("Head")
								if head then
									half = Vector3.new(1.0, math.max((head.Position.Y - hrp.Position.Y) + 1.2, 2.2), 1.0)
								end
							end)
							local corners3 = {}
							for _, sx in ipairs({ -1, 1 }) do
								for _, sy in ipairs({ -1, 1 }) do
									for _, sz in ipairs({ -1, 1 }) do
										corners3[#corners3 + 1] = cf * Vector3.new(sx * half.X, sy * half.Y, sz * half.Z)
									end
								end
							end
							-- índices de aristas entre las 8 esquinas (orden sx,sy,sz)
							local edges = {
								{1,2},{3,4},{5,6},{7,8}, -- según orden de inserción puede variar
							}
							-- reconstrucción ordenada: bit flags x=4 y=2 z=1
							local pts = {}
							for i = 0, 7 do
								local sx = (i % 2 == 0) and -1 or 1
								local sy = (math.floor(i / 2) % 2 == 0) and -1 or 1
								local sz = (math.floor(i / 4) % 2 == 0) and -1 or 1
								pts[i + 1] = cf * Vector3.new(sx * half.X, sy * half.Y, sz * half.Z)
							end
							local edgeIdx = {
								{1,2},{2,4},{4,3},{3,1}, -- bottom? use all 12
								{5,6},{6,8},{8,7},{7,5},
								{1,5},{2,6},{3,7},{4,8},
							}
							local col = tint(p, E.box3dColor)
							for i, e in ipairs(edgeIdx) do
								local a, oa = w2v(cam, pts[e[1]])
								local b, ob = w2v(cam, pts[e[2]])
								if oa and ob then
									drawSeg(it.b3[i], a, b, E.box3dThick, col)
								else
									it.b3[i].Visible = false
								end
							end
						else
							hideLines(it.b3)
						end
					end
				end
			end
		end
	end

	-- se ejecuta justo después de la cámara para que las cajas no vayan con retraso
	local bindName = "EcoxESP_" .. rndName()
	local warned = false
	RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 1, function()
		local ok, err = pcall(update)
		if not ok and not warned then warned = true; warn("[Ecox ESP] " .. tostring(err)) end
	end)
	connect(Players.PlayerRemoving, removeItem)
	onUnload(function()
		pcall(function() RunService:UnbindFromRenderStep(bindName) end)
		pcall(function() espGui:Destroy() end)
		table.clear(items)
	end)
	return E
end)()

----------------------------------------------------------------
-- CÁMARA
----------------------------------------------------------------
local CAM = { fov = false, fovValue = 70, zoom = false }
local fovSaved, zoomSaved
everyFrame(function()
	local cam = workspace.CurrentCamera
	if not cam then return end
	if CAM.fov then
		if fovSaved == nil then fovSaved = cam.FieldOfView end
		cam.FieldOfView = CAM.fovValue
	elseif fovSaved ~= nil then
		cam.FieldOfView = fovSaved
		fovSaved = nil
	end
end)
local function paintZoom()
	if CAM.zoom then
		if not zoomSaved then zoomSaved = { player.CameraMaxZoomDistance, player.CameraMinZoomDistance } end
		player.CameraMaxZoomDistance = 100000
		player.CameraMinZoomDistance = 0
	elseif zoomSaved then
		player.CameraMaxZoomDistance, player.CameraMinZoomDistance = zoomSaved[1], zoomSaved[2]
		zoomSaved = nil
	end
end
onUnload(function() CAM.fov, CAM.zoom = false, false; paintZoom() end)

----------------------------------------------------------------
-- PERSONAJE
----------------------------------------------------------------
local PC = { headless = false, hairless = false, noacc = false, matOn = false, material = "ForceField",
	color = rgb(120, 190, 255), rainbow = false, trans = 0, glow = false, glowFill = rgb(133, 220, 255),
	glowOutline = rgb(255, 255, 255), glowFillT = 0.6 }
local hidden = {}     -- part -> transparencia original
local matStore = {}   -- part -> { Material, Color, Transparency }
local highlight

local function setHidden(part, on)
	if on then
		if hidden[part] == nil then hidden[part] = part.Transparency end
		part.Transparency = 1
	elseif hidden[part] ~= nil then
		part.Transparency = hidden[part]
		hidden[part] = nil
	end
end

local function paintCharacter()
	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	-- headless
	local head = char:FindFirstChild("Head")
	if head then
		setHidden(head, PC.headless)
		for _, d in ipairs(head:GetChildren()) do
			if d:IsA("Decal") then
				if PC.headless then
					if d:GetAttribute("am_t") == nil then d:SetAttribute("am_t", d.Transparency) end
					d.Transparency = 1
				elseif d:GetAttribute("am_t") ~= nil then
					d.Transparency = d:GetAttribute("am_t")
					d:SetAttribute("am_t", nil)
				end
			end
		end
	end
	-- accesorios
	for _, acc in ipairs(char:GetChildren()) do
		if acc:IsA("Accessory") then
			local h = acc:FindFirstChild("Handle")
			if h and h:IsA("BasePart") then
				local isHair = false
				pcall(function() isHair = acc.AccessoryType == Enum.AccessoryType.Hair end)
				if not isHair then isHair = acc.Name:lower():find("hair") ~= nil end
				setHidden(h, PC.noacc or (PC.hairless and isHair))
			end
		end
	end
	-- material / color del cuerpo (SOLO visual; nunca HRP / motores / fisica)
	local matEnum = Enum.Material[PC.material]
	if not matEnum then matEnum = Enum.Material.Neon end
	-- ForceField a veces rompe movimiento en Rivals -> usar Neon como look similar
	if PC.material == "ForceField" then matEnum = Enum.Material.ForceField end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart")
			and part ~= root
			and part.Name ~= "HumanoidRootPart"
			and not part:FindFirstAncestorOfClass("Accessory")
			and not (part.Parent and part.Parent:IsA("Tool"))
			and not AVX.hiddenPart(part)
		then
			-- nunca tocar anclaje / colision / massless
			if PC.matOn then
				if not matStore[part] then
					matStore[part] = { part.Material, part.Color, part.Transparency, part.Reflectance }
				end
				if hidden[part] == nil then
					pcall(function()
						part.Material = matEnum
						part.Color = PC.rainbow and Color3.fromHSV(huePhase % 1, 0.7, 1) or PC.color
						part.Transparency = math.clamp(PC.trans or 0, 0, 0.85)
					end)
				end
			elseif matStore[part] then
				local m = matStore[part]
				pcall(function()
					part.Material, part.Color, part.Reflectance = m[1], m[2], m[4] or 0
					if hidden[part] == nil then part.Transparency = m[3] end
				end)
				matStore[part] = nil
			end
		end
	end
	-- resplandor
	if PC.glow then
		if not (highlight and highlight.Parent == char) then
			if highlight then highlight:Destroy() end
			highlight = Instance.new("Highlight")
			highlight.Name = rndName()
			highlight.DepthMode = Enum.HighlightDepthMode.Occluded
			highlight.Parent = char
		end
		highlight.FillColor = PC.rainbow and Color3.fromHSV(huePhase % 1, 0.7, 1) or PC.glowFill
		highlight.OutlineColor = PC.glowOutline
		highlight.FillTransparency = PC.glowFillT
		highlight.OutlineTransparency = 0
	elseif highlight then
		highlight:Destroy()
		highlight = nil
	end
end
local charTimer = 0
everyFrame(function(dt)
	charTimer = charTimer + (dt)
	local needs = PC.headless or PC.hairless or PC.noacc or PC.matOn or PC.glow or next(matStore) or next(hidden)
	if needs and (charTimer > 0.25 or PC.rainbow) then
		charTimer = 0
		pcall(paintCharacter)
	end
end)
onUnload(function()
	PC.headless, PC.hairless, PC.noacc, PC.matOn, PC.glow = false, false, false, false, false
	pcall(paintCharacter)
end)

----------------------------------------------------------------
-- UTILIDADES (AFK, FPS, SONIDO, SERVIDOR)
----------------------------------------------------------------
local U = { afk = true, fps = false, fpsCap = 240, mute = false }
connect(player.Idled, function()
	if not U.afk then return end
	pcall(function()
		local vu = game:GetService("VirtualUser")
		vu:CaptureController()
		vu:ClickButton2(Vector2.new())
	end)
end)
local function paintFps()
	if type(setfpscap) == "function" then pcall(setfpscap, U.fps and U.fpsCap or 60) end
end
local volSaved
local function paintMute()
	pcall(function()
		local s = UserSettings():GetService("UserGameSettings")
		if U.mute then
			if volSaved == nil then volSaved = s.MasterVolume end
			s.MasterVolume = 0
		elseif volSaved ~= nil then
			s.MasterVolume = volSaved
			volSaved = nil
		end
	end)
end
onUnload(function() U.mute = false; paintMute() end)

local function rejoin()
	if #Players:GetPlayers() <= 1 then
		player:Kick("\nRejoining...")
		task.wait()
		TeleportService:Teleport(game.PlaceId, player)
	else
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
	end
end
local function serverHop()
	notify("Server Hop", "Buscando servidor...", 2)
	task.spawn(function()
		local ok, res = pcall(function()
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
			return HttpService:JSONDecode(game:HttpGet(url))
		end)
		if ok and res and res.data then
			local best
			for _, s in ipairs(res.data) do
				if s.id ~= game.JobId and s.playing < s.maxPlayers and (not best or s.playing < best.playing) then best = s end
			end
			if best then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, player)
				return
			end
		end
		notify("Server Hop", "No se encontró otro servidor.", 3, THEME.bad)
	end)
end
local function copyJoin()
	local link = ("roblox://experiences/start?placeId=%d&gameInstanceId=%s"):format(game.PlaceId, game.JobId)
	if type(setclipboard) == "function" then
		setclipboard(link)
		notify("Enlace copiado", "Pégalo en tu navegador para unirte.", 3)
	else
		notify("Sin portapapeles", "Tu executor no soporta setclipboard.", 3, THEME.bad)
	end
end


----------------------------------------------------------------
-- INTERFAZ (librería yokaiteple)
----------------------------------------------------------------
local ready = false
local function G(fn) return function(...) if ready then return fn(...) end end end
local function stepOf(dec) return dec <= 0 and 1 or tonumber(string.format("%." .. dec .. "f", 10 ^ -dec)) end

local function sep(S, text) return S:Label({ Message = "— " .. text .. " —" }) end
local function tgl(S, name, flag, def, cb, guard)
	return S:Toggle({ Name = name, Flag = flag, Default = def and true or false, Callback = guard and G(cb) or cb })
end
local function sld(S, name, flag, min, max, def, dec, cb, ending)
	return S:Slider({ Name = name, Flag = flag, Min = min, Max = max, Default = math.clamp(def, min, max), Decimal = stepOf(dec), Ending = ending or "", Callback = cb })
end
local function drp(S, name, flag, list, def, cb, guard)
	if not table.find(list, def) then def = "None" end
	return S:Dropdown({ Name = name, Flag = flag, Content = list, Default = def, Callback = guard and G(cb) or cb })
end
local function col(S, name, flag, def, cb)
	return S:Label({ Message = name }):ColorPicker({ Name = name, Flag = flag, Default = def, Callback = function(c) cb(c) end })
end
local function btn(S, name, cb) return S:Button({ Name = name, Callback = cb }) end
local function txt(S, name, flag, def, cb)
	return S:TextBox({ Name = name, Flag = flag, Default = def or "", Callback = cb and G(cb) or function() end })
end
local function hk(S, name, flag, stateFn, cb)
	local e = { name = name, state = stateFn, cb = cb }
	e.key = function() return e.k end
	hotkeys[#hotkeys + 1] = e
	S:Label({ Message = name }):Keybind({
		UseMode = false, Flag = flag,
		Callback = function(Key)
			if typeof(Key) == "EnumItem" and Key.EnumType == Enum.KeyCode then e.k = Key end
		end,
	})
end

Library.Theme.Default.Accent = THEME.accent
Library.Theme.Default.SecondAccent = Color3.fromRGB(math.max(math.floor(THEME.accent.R * 255) - 28, 0), math.max(math.floor(THEME.accent.G * 255) - 28, 0), math.max(math.floor(THEME.accent.B * 255) - 28, 0))
Library.UI.Name = "EcoGX"

local _vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
local _winW = math.floor(math.clamp(_vp.X * 0.92, 900, math.max(900, _vp.X - 20)))
local _winH = math.floor(math.clamp(_vp.Y * 0.88, 620, math.max(620, _vp.Y - 40)))
local Window = Library:Window({
	Name = "ecox",
	CloseBind = Enum.KeyCode.RightControl,
	Size = UDim2.new(0, _winW, 0, _winH),
	MinResize = UDim2.new(0, 720, 0, 520),
	MaxResize = UDim2.new(0, 10000, 0, 10000),
})
Library.UI.CloseBind = Enum.KeyCode.RightControl
pcall(function() Window.ToggleMenu = Window.ToggleMenu end)
local tAuras  = Window:CreateTab({ Name = "Auras", Icon = "rbxassetid://15453344494" })
local tCombat = Window:CreateTab({ Name = "Combat", Icon = "rbxassetid://121406454377051" })
local tMundo  = Window:CreateTab({ Name = "World", Icon = "rbxassetid://15453313321" })
local tLuz    = Window:CreateTab({ Name = "Lighting", Icon = "rbxassetid://15453335745" })
local tClima  = Window:CreateTab({ Name = "Weather", Icon = "rbxassetid://18248771514" })
local tFx     = Window:CreateTab({ Name = "Effects", Icon = "rbxassetid://15453354931" })
local tScreen = Window:CreateTab({ Name = "Crosshair", Icon = "rbxassetid://15453359751" })
local tChar   = Window:CreateTab({ Name = "Character", Icon = "rbxassetid://18240049800" })
AX.tEsp = Window:CreateTab({ Name = "ESP", Icon = "rbxassetid://8547236654" })
local tCosm   = Window:CreateTab({ Name = "Skins", Icon = "rbxassetid://128162112866809" })
local tSet    = Window:CreateTab({ Name = "Settings", Icon = "rbxassetid://15453349637" })
local function L(t, name) return t:Section({ Name = name, Side = "Left", Fill = true }) end
local function R(t, name) return t:Section({ Name = name, Side = "Right", Fill = true }) end

local function safeUI(name, fn)
	local ok, err = pcall(fn)
	if not ok then
		warn("[EcoGX UI] " .. tostring(name) .. ": " .. tostring(err))
	end
end


local Tg = {}   -- toggles usados por hotkeys

----------------------------------------------------------------
-- RAGEBOT + FLY
----------------------------------------------------------------
-- ============================================================
-- RIVALS COMBAT · Acid Pack RB2 Ragebot + Counters (ported)
-- Uses FighterController + UseItem remote (real Rivals pipeline)
-- ============================================================
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = workspace

local RageCfg = {
	MainRagebotEnabled = false,
	RagebotAutoAttack = true,
	RagebotUnderDepth = 2.5,
	RagebotHeight = 12,
	RagebotPosMode = "Under", -- Under | Above | Mixed
	RagebotVoid = true,
	RagebotVoidMin = 150,
	RagebotVoidSpread = 2000,
	RagebotSpin = true,
	RagebotSpinSpeed = 18,
	RagebotWeapon = "Primary",
	RagebotDistance = 0,
	RagebotJitterStrength = 4.5,
	RagebotOnlyOnAttack = false,
	RagebotWaitGodEnd = false,
	RagebotPauseOnReload = false,
	RagebotAntiBait = true,
	RagebotAvoidMelee = true,
	RagebotSnapReps = 6,
	RagebotAttackInterval = 0.08,
	RagebotTargetRange = 500,
	RagebotClickBackup = true,
	RagebotPredict = true,
	RagebotPredictMult = 1.25,
	RagebotPrioritizeLowHP = true,
	RagebotMaxTargetsScan = 12,
	RagebotSilentSnap = true,
	RagebotVelocityComp = true,
	CameraLockEnabled = false,
	CameraLockDistance = 8,
	CameraLockHeight = 4,
	TeamCheck = false,
	-- Counters
	CounterEnabled = false,
	CounterCooldown = 0.2,
	CounterYDistance = 500,
	NebuCounterEnabled = false,
	NebuCounterMode = "UE", -- UE | Kicia | Solix
	NebuCounterCooldown = 0.15,
	NebuCounterYDist = 450,
	NebuCounterJitter = 3.0,
	NebuCounterAutoTarget = true,
	NebuCounterRange = 10000,
}

-- Keep RB table name for any leftover references
local RB = {
	Enabled = false,
	Config = RageCfg,
	Counters = { UE = false, Kicia = false, Nebula = false, Sleepy = false },
}

local FLY = {
	Enabled = false,
	Speed = 50,
	Key = Enum.KeyCode.F,
	Mode = "Toggle",
	_held = false,
	_active = false,
	_bv = nil,
	_bg = nil,
}

-- God Mode (void) kept
local GOD = {
	Enabled = false,
	_active = false,
	_root = nil,
	_original = nil,
	_voidPos = nil,
	_hb = nil,
	_renderName = "EcoGX_GodMode",
}
local function godRestore()
	local root, original, voidPos = GOD._root, GOD._original, GOD._voidPos
	if root and original and voidPos and root.Parent then
		pcall(function()
			if (root.Position - voidPos).Magnitude < 100000 then
				root.CFrame = original
			end
		end)
	end
	GOD._original, GOD._voidPos = nil, nil
end
local function godStop()
	GOD._active = false
	if GOD._hb then pcall(function() GOD._hb:Disconnect() end); GOD._hb = nil end
	pcall(function() RunService:UnbindFromRenderStep(GOD._renderName) end)
	godRestore()
	GOD._root = nil
end
local function godStart()
	godStop()
	if not GOD.Enabled then return end
	GOD._active = true
	pcall(function()
		RunService:BindToRenderStep(GOD._renderName, Enum.RenderPriority.Camera.Value - 2, godRestore)
	end)
	GOD._hb = RunService.Heartbeat:Connect(function()
		if not GOD._active or not GOD.Enabled then return end
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then godRestore(); GOD._root = nil; return end
		if root ~= GOD._root then godRestore(); GOD._root = root end
		if GOD._original ~= nil then godRestore() end
		if GOD._voidPos ~= nil then return end
		local cf = root.CFrame
		GOD._original = cf
		local ang = math.random() * math.pi * 2
		local dist = 1e8 + math.random() * 5e7
		local pos = cf.Position + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
		local axis = math.random(1, 3)
		if axis == 1 then pos = Vector3.new(1e9, pos.Y, pos.Z)
		elseif axis == 2 then pos = Vector3.new(pos.X, 1e9, pos.Z)
		else pos = Vector3.new(pos.X, pos.Y, 1e9) end
		GOD._voidPos = pos
		pcall(function() root.CFrame = cf - cf.Position + pos end)
	end)
end
function GOD.setEnabled(v)
	GOD.Enabled = v and true or false
	if GOD.Enabled then
		if FLY.Enabled then FLY.Enabled = false end
		godStart()
	else
		godStop()
	end
end
onUnload(godStop)

local function isEnemy(plr)
	if not plr or plr == player then return false end
	if RageCfg.TeamCheck then
		if plr.Team and player.Team and plr.Team == player.Team then return false end
	end
	if BL and BL.ids and BL.ids[plr.UserId] then return false end
	return true
end

-- ===================== RB2 STATE =====================
local RB2State = {
	Enabled = false, Conn = nil, LastFire = 0, LastLoadAttempt = 0, FailCount = 0, Saved = nil,
	Util = nil, Enums = nil, Fighter = nil, Remote = nil, Loaded = false,
	CameraTarget = nil, CameraStep = "EcoGXCamLock", WasLocking = false, SpinAngle = 0,
}
local RB2 = {}

local function rb2_loadModules()
	if RB2State.Loaded and RB2State.Remote and RB2State.Util and RB2State.Enums and RB2State.Fighter then return true end
	if tick() - (RB2State.LastLoadAttempt or 0) < 0.3 then return RB2State.Loaded == true end
	RB2State.LastLoadAttempt = tick()
	local ok, err = pcall(function()
		local rs = ReplicatedStorage
		local util = require(rs.Modules.Utility)
		local enums = require(rs.Modules.EnumLibrary)
		local fc = require(player.PlayerScripts.Controllers.FighterController)
		local rem = rs.Remotes.Replication.Fighter.UseItem
		if not rem then error("no UseItem remote") end
		RB2State.Util, RB2State.Enums, RB2State.Fighter, RB2State.Remote = util, enums, fc, rem
	end)
	RB2State.Loaded = ok and RB2State.Util ~= nil and RB2State.Fighter ~= nil and RB2State.Remote ~= nil
	return RB2State.Loaded
end

local function rb2_isReloading()
	local f = RB2State.Fighter and RB2State.Fighter.LocalFighter
	if type(f) ~= "table" then return false end
	for _, k in ipairs({ "IsReloading", "Reloading", "IsReload" }) do
		if rawget(f, k) == true then return true end
	end
	return UserInputService:IsKeyDown(Enum.KeyCode.R)
end

local function rb2_isAttacking()
	local f = RB2State.Fighter and RB2State.Fighter.LocalFighter
	if type(f) == "table" then
		for _, k in ipairs({ "IsShooting", "IsAttacking", "Attacking", "Shooting" }) do
			if rawget(f, k) == true then return true end
		end
	end
	return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
end

local function rb2_isTargetInvulnerable(plr)
	local ch = plr and plr.Character
	if not ch then return false end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	if not hum then return false end
	if hum.Health <= 0 then return true end
	for _, a in ipairs({ "GodMode","godmode","IsGod","Invulnerable","invulnerable","ForceField","Invincible" }) do
		if hum:GetAttribute(a) == true or ch:GetAttribute(a) == true then return true end
	end
	if ch:FindFirstChildOfClass("ForceField") then return true end
	return false
end

local function rb2_findTarget(myRoot, maxDist)
	local best, bestRoot, bestHead, bestScore = nil, nil, nil, -1e9
	local maxD = maxDist or RageCfg.RagebotTargetRange or 500
	local predictOn = RageCfg.RagebotPredict ~= false
	local predMult = RageCfg.RagebotPredictMult or 1.25
	local lowHP = RageCfg.RagebotPrioritizeLowHP ~= false
	local scanLimit = math.max(4, math.floor(RageCfg.RagebotMaxTargetsScan or 12))
	local candidates = 0

	for _, p in ipairs(Players:GetPlayers()) do
		if candidates >= scanLimit then break end
		if isEnemy(p) then
			if not (RageCfg.RagebotWaitGodEnd and rb2_isTargetInvulnerable(p)) then
				local c = p.Character
				local hrp = c and c:FindFirstChild("HumanoidRootPart")
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				local hd = c and c:FindFirstChild("Head")
				if hrp and hum and hd and hum.Health > 0 then
					candidates = candidates + 1
					local pos = hrp.Position
					if predictOn and RageCfg.RagebotVelocityComp ~= false then
						local vel = hrp.AssemblyLinearVelocity
						if typeof(vel) == "Vector3" and vel.Magnitude > 1 then
							local dist0 = (myRoot.Position - pos).Magnitude
							local tt = math.clamp(dist0 / 280, 0.02, 0.35) * predMult
							pos = pos + vel * tt
						end
					end
					local d = (myRoot.Position - pos).Magnitude
					if d <= maxD then
						local score = (maxD - d)
						if lowHP then
							local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
							score = score + (1 - hpRatio) * 180
						end
						if score > bestScore then
							bestScore = score
							best, bestRoot, bestHead = p, hrp, hd
						end
					end
				end
			end
		end
	end
	return best, bestRoot, bestHead, bestScore
end

local function rb2_writeCF(hrp, cf)
	local V0 = Vector3.zero
	local wrote = false
	if type(getrawmetatable) == "function" then
		wrote = pcall(function()
			local mt = getrawmetatable(hrp)
			if not mt then return end
			local ni = rawget(mt, "__newindex")
			if not ni then return end
			ni(hrp, "AssemblyLinearVelocity", V0)
			ni(hrp, "AssemblyAngularVelocity", V0)
			ni(hrp, "CFrame", cf)
		end)
	end
	if not wrote then
		pcall(function()
			hrp.AssemblyLinearVelocity = V0
			hrp.AssemblyAngularVelocity = V0
			hrp.CFrame = cf
		end)
	end
	if type(sethiddenproperty) == "function" then
		pcall(sethiddenproperty, hrp, "CFrame", cf)
		pcall(sethiddenproperty, hrp, "AssemblyLinearVelocity", V0)
	end
end

local function rb2_fire(head, targetChar)
	if not RB2State.Remote or not RB2State.Util or not RB2State.Enums or not RB2State.Fighter then return false end
	local f = RB2State.Fighter.LocalFighter
	if type(f) ~= "table" then return false end
	local item = f.EquippedItem
	if not item then return false end

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local charHead = char and char:FindFirstChild("Head")
	if not hrp then return false end

	local shootPos = (charHead and charHead.Position) or (hrp.Position + Vector3.new(0, 1.5, 0))
	local targetPos = head.Position
	local aimCF = CFrame.lookAt(shootPos, targetPos)

	local objectId = nil
	pcall(function() objectId = item:Get("ObjectID") end)
	if not objectId then pcall(function() objectId = rawget(item, "ObjectID") end) end
	if not objectId then pcall(function() objectId = item:GetAttribute("ObjectID") end) end
	if not objectId then pcall(function() local info = rawget(item, "Info") or {}; objectId = rawget(info, "ObjectID") end) end
	if not objectId then return false end

	pcall(function() rawset(f, "IsShooting", true) end)
	pcall(function() rawset(f, "IsAttacking", true) end)

	local cameraData = {}
	cameraData[utf8.char(1)] = {
		[utf8.char(0)] = RB2State.Util:EncodeCFrame(aimCF),
		[utf8.char(1)] = RB2State.Util:EncodeCFrame(head.CFrame),
		[utf8.char(2)] = head,
		[utf8.char(3)] = RB2State.Util:EncodeCFrame(head.CFrame:ToObjectSpace(CFrame.new(targetPos))),
	}

	local ok1 = pcall(function()
		RB2State.Remote:FireServer(objectId, RB2State.Enums:ToEnum("StartShooting"), cameraData, nil)
	end)
	if ok1 then
		task.delay(0.05, function()
			pcall(function()
				RB2State.Remote:FireServer(objectId, RB2State.Enums:ToEnum("StopShooting"), nil, nil)
			end)
		end)
	end

	if RageCfg.RagebotClickBackup then
		pcall(function()
			local vp = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 600)
			local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
			if type(mouse1press) == "function" and type(mouse1release) == "function" then
				mouse1press(); task.defer(function() pcall(mouse1release) end)
			elseif type(mouse1click) == "function" then
				mouse1click()
			else
				VirtualUser:Button1Down(center)
				task.defer(function() pcall(function() VirtualUser:Button1Up(center) end) end)
			end
		end)
	end

	task.delay(0.15, function()
		if RB2State.Fighter and RB2State.Fighter.LocalFighter == f then
			pcall(function() rawset(f, "IsShooting", false) end)
			pcall(function() rawset(f, "IsAttacking", false) end)
		end
	end)
	return ok1
end

local function rb2_nebu_void_vec()
	local base = (RageCfg.RagebotVoidMin or 150) * 1000000
	local spread = (RageCfg.RagebotVoidSpread or 2000) * 1000000
	local lo, hi = base, base + spread
	return Vector3.new(
		lo + math.random() * (hi - lo),
		lo + math.random() * (hi - lo),
		lo + math.random() * (hi - lo)
	)
end

local function rb2_try_equip()
	local pref = RageCfg.RagebotWeapon or "Primary"
	if pref == "None" then return end
	pcall(function()
		local f = RB2State.Fighter and RB2State.Fighter.LocalFighter
		if type(f) ~= "table" then return end
		local slot = (pref == "Secondary") and 2 or 1
		if type(f.EquipSlot) == "function" then f:EquipSlot(slot) end
		if type(f.equipSlot) == "function" then f:equipSlot(slot) end
	end)
end

local function rb2_tick()
	if not RageCfg.MainRagebotEnabled or not RB2State.Enabled then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		RB2State.CameraTarget = nil
		return
	end

	if RageCfg.RagebotOnlyOnAttack and not rb2_isAttacking() then return end
	if RageCfg.RagebotPauseOnReload and rb2_isReloading() then return end

	local _, thrp, head = rb2_findTarget(hrp, RageCfg.RagebotTargetRange or 500)
	if not thrp or not head then
		RB2State.CameraTarget = nil
		if RageCfg.RagebotVoid ~= false then
			local v = rb2_nebu_void_vec()
			if math.random() < 0.5 then v = -v end
			local cf = CFrame.new(v)
			local reps = math.max(1, math.floor(RageCfg.RagebotSnapReps or 6))
			for _ = 1, reps do rb2_writeCF(hrp, cf) end
		end
		return
	end
	RB2State.CameraTarget = head

	local depth = RageCfg.RagebotUnderDepth or 2.5
	if RageCfg.RagebotAvoidMelee and depth < 1.5 then depth = 1.5 end
	local height = RageCfg.RagebotHeight or 12
	local horiz = RageCfg.RagebotDistance or 0
	local jit = RageCfg.RagebotJitterStrength or 4.5
	local mode = RageCfg.RagebotPosMode or "Under"

	local yOff
	if mode == "Above" then
		yOff = height
	elseif mode == "Mixed" then
		yOff = (tick() % 0.4 < 0.2) and height or (-depth)
	else
		yOff = -depth
	end

	local pos = thrp.Position + Vector3.new(0, yOff, 0)
	if horiz > 0 then
		pos = pos + Vector3.new((math.random() - 0.5) * horiz, 0, (math.random() - 0.5) * horiz)
	end
	pos = pos + Vector3.new((math.random() - 0.5) * jit, 0, (math.random() - 0.5) * jit)

	local spin = 0
	if RageCfg.RagebotSpin ~= false then
		RB2State.SpinAngle = (RB2State.SpinAngle or 0) + math.rad(RageCfg.RagebotSpinSpeed or 18)
		spin = RB2State.SpinAngle
	end
	local cf = CFrame.lookAt(pos, head.Position) * CFrame.Angles(0, spin, 0)
	local reps = math.max(1, math.floor(RageCfg.RagebotSnapReps or 6))
	for _ = 1, reps do rb2_writeCF(hrp, cf) end

	if RageCfg.RagebotAutoAttack then
		local now = tick()
		if now - (RB2State.LastFire or 0) >= (RageCfg.RagebotAttackInterval or 0.08) then
			RB2State.LastFire = now
			if rb2_loadModules() then
				rb2_try_equip()
				pcall(rb2_fire, head, thrp.Parent)
			end
		end
	end
end

function RB2.Start()
	if RB2State.Enabled then return true end
	RB2State.Enabled = true
	RB.Enabled = true
	RageCfg.MainRagebotEnabled = true
	pcall(rb2_loadModules)
	pcall(function()
		RunService:BindToRenderStep(RB2State.CameraStep, Enum.RenderPriority.Camera.Value + 1, function()
			local cam = Workspace.CurrentCamera
			if not cam then return end
			local shouldLock = RageCfg.CameraLockEnabled and RageCfg.MainRagebotEnabled and RB2State.Enabled and RB2State.CameraTarget and RB2State.CameraTarget.Parent
			if shouldLock then
				local char = player.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if not hrp then return end
				local targetPos = RB2State.CameraTarget.Position
				local fromPos = hrp.Position
				local dir = targetPos - fromPos
				local flatDir = Vector3.new(dir.X, 0, dir.Z)
				if flatDir.Magnitude < 0.1 then flatDir = Vector3.new(0, 0, -1) end
				flatDir = flatDir.Unit
				local dist = RageCfg.CameraLockDistance or 8
				local height = RageCfg.CameraLockHeight or 4
				local camPos = fromPos - flatDir * dist + Vector3.new(0, height, 0)
				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = CFrame.lookAt(camPos, targetPos)
				RB2State.WasLocking = true
			else
				if RB2State.WasLocking then
					RB2State.WasLocking = false
					cam.CameraType = Enum.CameraType.Custom
					local char = player.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if hum then cam.CameraSubject = hum end
				end
			end
		end)
	end)
	if RB2State.Conn then pcall(function() RB2State.Conn:Disconnect() end) end
	RB2State.Conn = RunService.Heartbeat:Connect(function()
		if not RB2State.Enabled then return end
		pcall(rb2_tick)
	end)
	return true
end

function RB2.Stop()
	RB2State.Enabled = false
	RB.Enabled = false
	RageCfg.MainRagebotEnabled = false
	if RB2State.Conn then RB2State.Conn:Disconnect(); RB2State.Conn = nil end
	pcall(function() RunService:UnbindFromRenderStep(RB2State.CameraStep) end)
	RB2State.CameraTarget = nil
	RB2State.WasLocking = false
	pcall(function()
		local cam = Workspace.CurrentCamera
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			if hum then cam.CameraSubject = hum end
		end
	end)
end
onUnload(function() pcall(RB2.Stop) end)

-- ===================== COUNTERS =====================
local lastCounterTeleport = 0
local lastNebuCounterTeleport = 0
local function UpdateCounter()
	-- Classic vertical counter
	if RageCfg.CounterEnabled then
		if tick() - lastCounterTeleport >= (RageCfg.CounterCooldown or 0.2) then
			lastCounterTeleport = tick()
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = CFrame.new(hrp.Position + Vector3.new(0, RageCfg.CounterYDistance or 500, 0))
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end

	if not RageCfg.NebuCounterEnabled then return end
	if tick() - lastNebuCounterTeleport < (RageCfg.NebuCounterCooldown or 0.15) then return end
	lastNebuCounterTeleport = tick()
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local mode = RageCfg.NebuCounterMode or "UE"
	local ydist = RageCfg.NebuCounterYDist or 450
	local jit = RageCfg.NebuCounterJitter or 3.0
	local range = RageCfg.NebuCounterRange or 10000
	local jx = (math.random() - 0.5) * 2 * jit
	local jz = (math.random() - 0.5) * 2 * jit

	local bestRoot, bestDist = nil, range
	local function consider(p)
		if not isEnemy(p) then return end
		local pc = p.Character
		if not pc then return end
		local pr = pc:FindFirstChild("HumanoidRootPart")
		local ph = pc:FindFirstChildOfClass("Humanoid")
		if not pr or not ph or ph.Health <= 0 then return end
		local d = (hrp.Position - pr.Position).Magnitude
		if d > range then return end
		if d < bestDist then bestDist, bestRoot = d, pr end
	end
	for _, p in ipairs(Players:GetPlayers()) do consider(p) end

	local basePos = hrp.Position
	if RageCfg.NebuCounterAutoTarget and bestRoot then
		local tpos = bestRoot.Position
		local away = hrp.Position - tpos
		if away.Magnitude < 0.1 then away = Vector3.new(1, 0, 0) else away = away.Unit end
		if mode == "Kicia" then
			basePos = tpos + away * (8 + jit) + Vector3.new(jx * 1.5, 0, jz * 1.5)
			hrp.CFrame = CFrame.new(basePos + Vector3.new(0, ydist * 1.15, 0))
		elseif mode == "Solix" then
			local right = bestRoot.CFrame.RightVector
			local side = (tick() % 2 < 1) and 1 or -1
			basePos = tpos + right * (side * (6 + jit)) + Vector3.new(jx, 0, jz)
			hrp.CFrame = CFrame.new(basePos + Vector3.new(0, ydist * 0.9, 0))
		else
			-- UE
			basePos = hrp.Position + away * (4 + jit) + Vector3.new(jx, 0, jz)
			hrp.CFrame = CFrame.new(basePos + Vector3.new(0, ydist, 0))
		end
	else
		hrp.CFrame = CFrame.new(basePos + Vector3.new(jx, ydist, jz))
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
end

connect(RunService.Heartbeat, function()
	pcall(UpdateCounter)
end)

-- Legacy stubs so old UI refs don't error
RB.Tick = function() end
RB.GetClosest = function() return nil end
RB.EnsureMouseHook = function() end
RB.RefreshSilentTarget = function() end
RB.ApplyAimbot = function() end
RB.TryShoot = function() end

-- Heartbeat for fly still needed after this block
local function flyIsOn()
	if not FLY.Enabled then return false end
	-- Toggle mode follows the UI toggle (keybind uses ChangeToggle on the same toggle)
	if FLY.Mode == "Always" or FLY.Mode == "Toggle" then return true end
	if FLY.Mode == "Hold" then return FLY._held end
	return FLY.Enabled
end

local function flyCleanup()
	if FLY._bv then pcall(function() FLY._bv:Destroy() end); FLY._bv = nil end
	if FLY._bg then pcall(function() FLY._bg:Destroy() end); FLY._bg = nil end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function flyStep(dt)
	if not flyIsOn() then flyCleanup(); return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	hum.PlatformStand = true
	if not FLY._bv or FLY._bv.Parent ~= root then
		flyCleanup()
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bv.Velocity = Vector3.zero
		bv.Parent = root
		FLY._bv = bv
		local bg = Instance.new("BodyGyro")
		bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		bg.P = 3000
		bg.Parent = root
		FLY._bg = bg
	end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local look = cam.CFrame.LookVector
	local right = cam.CFrame.RightVector
	local dir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + look end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - look end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - right end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + right end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
	if dir.Magnitude > 0 then dir = dir.Unit end
	FLY._bv.Velocity = dir * FLY.Speed
	FLY._bg.CFrame = CFrame.new(root.Position, root.Position + look)
end

connect(UserInputService.InputBegan, function(input, gpe)
	if gpe then return end
	if input.KeyCode == FLY.Key then
		if FLY.Mode == "Toggle" then FLY._active = not FLY._active
		elseif FLY.Mode == "Hold" then FLY._held = true end
	end
end)
connect(UserInputService.InputEnded, function(input)
	if input.KeyCode == FLY.Key then FLY._held = false end
end)
connect(RunService.Heartbeat, function(dt)
	pcall(function() flyStep(dt) end)
end)
onUnload(flyCleanup)


-- Fire rate boost (Rivals ItemLibrary if present)
local FR = { Enabled = false, Value = 50, _orig = {} }
local function frApply()
	pcall(function()
		local mod = game:GetService("ReplicatedStorage"):FindFirstChild("Modules")
		mod = mod and mod:FindFirstChild("ItemLibrary")
		if not mod then return end
		local items = require(mod).Items
		if type(items) ~= "table" then return end
		local fields = { "ShootCooldown", "ShootBurstCooldown", "AttackCooldown", "SwingCooldown", "MeleeCooldown", "Cooldown", "RecoveryTime" }
		local n = tonumber(FR.Value) or 50
		local fraction = math.clamp((100 - n) / 90, 0, 1)
		for _, data in pairs(items) do
			if type(data) == "table" then
				if not FR._orig[data] then
					local o = {}
					for _, f in ipairs(fields) do
						if type(data[f]) == "number" then o[f] = data[f] end
					end
					if next(o) then FR._orig[data] = o end
				end
				local o = FR._orig[data]
				if o then
					for f, old in pairs(o) do
						if FR.Enabled and fraction > 0 then
							data[f] = old * (1 - fraction) + 0.001 * fraction
						else
							data[f] = old
						end
					end
				end
			end
		end
	end)
end

local function setVoidOptsVisible(vis)
	for _, el in ipairs(RB._voidOpts or {}) do
		pcall(function() el:SetVisible(vis) end)
	end
end

-- ░░ AURAS + RAGEBOT + FLY ░░
do
	local S = L(tAuras, "Auras")
	Tg.auras = tgl(S, "Enable auras", "aura_on", A.On, function(v) A.On = v; rebuildAuras() end, true)
	tgl(S, "Auras in first person", "aura_fp", false, function(v)
		if A.setFirstPerson then A.setFirstPerson(v) else A.FirstPerson = v end
	end)
	sep(S, "Aura types")
	for _, a in ipairs(AX.list) do
		tgl(S, a.name, "aura_" .. a.key, A.Types[a.key], function(v)
			if AX.silent then return end
			A.Types[a.key] = v; rebuildAuras()
		end, true)
	end
	sep(S, "Quick combos")
	drp(S, "Combo", nil, AX.comboOrder, "None", function(n) AX.applyCombo(n) end, true)

	local S2 = L(tCombat, "Combat")
	-- Ragebot (Acid RB2)
	tgl(S2, "Enable Ragebot", "rage_on", false, function(v)
		if v then RB2.Start() else RB2.Stop() end
	end)
	tgl(S2, "Auto Attack", "rage_auto", true, function(v) RageCfg.RagebotAutoAttack = v end)
	tgl(S2, "Team Check", "rage_team", false, function(v) RageCfg.TeamCheck = v end)
	drp(S2, "Position Mode", "rage_posmode", { "Under", "Above", "Mixed" }, "Under", function(v) RageCfg.RagebotPosMode = v end)
	sld(S2, "Under Depth", "rage_depth", 0.5, 8, 2.5, 1, function(v) RageCfg.RagebotUnderDepth = v end)
	sld(S2, "Above Height", "rage_height", 2, 30, 12, 0, function(v) RageCfg.RagebotHeight = v end)
	sld(S2, "Target Range", "rage_range", 50, 2000, 500, 0, function(v) RageCfg.RagebotTargetRange = v end)
	sld(S2, "Attack Interval", "rage_interval", 0.02, 0.5, 0.08, 2, function(v) RageCfg.RagebotAttackInterval = v end)
	sld(S2, "Jitter", "rage_jitter", 0, 15, 4.5, 1, function(v) RageCfg.RagebotJitterStrength = v end)
	sld(S2, "Snap Reps", "rage_snaps", 1, 12, 6, 0, function(v) RageCfg.RagebotSnapReps = v end)
	drp(S2, "Weapon", "rage_wep", { "Primary", "Secondary", "None" }, "Primary", function(v) RageCfg.RagebotWeapon = v end)
	tgl(S2, "Prediction", "rage_pred", true, function(v) RageCfg.RagebotPredict = v end)
	sld(S2, "Predict Mult", "rage_predm", 0.5, 3, 1.25, 2, function(v) RageCfg.RagebotPredictMult = v end)
	tgl(S2, "Prioritize Low HP", "rage_lowhp", true, function(v) RageCfg.RagebotPrioritizeLowHP = v end)
	tgl(S2, "Spin", "rage_spin", true, function(v) RageCfg.RagebotSpin = v end)
	sld(S2, "Spin Speed", "rage_spins", 1, 60, 18, 0, function(v) RageCfg.RagebotSpinSpeed = v end)
	tgl(S2, "Void when no target", "rage_void", true, function(v) RageCfg.RagebotVoid = v end)
	tgl(S2, "Click Backup", "rage_click", true, function(v) RageCfg.RagebotClickBackup = v end)
	tgl(S2, "Only On Attack", "rage_ooa", false, function(v) RageCfg.RagebotOnlyOnAttack = v end)
	tgl(S2, "Pause On Reload", "rage_por", false, function(v) RageCfg.RagebotPauseOnReload = v end)
	tgl(S2, "Camera Lock", "rage_camlock", false, function(v) RageCfg.CameraLockEnabled = v end)

	sep(S2, "God Mode")
	tgl(S2, "God Mode (void)", "god_mode", false, function(v)
		if GOD and GOD.setEnabled then GOD.setEnabled(v) end
	end)

	sep(S2, "Counters")
	tgl(S2, "UE Counter (vertical)", "cnt_classic", false, function(v) RageCfg.CounterEnabled = v end)
	sld(S2, "Counter Y Dist", "cnt_ydist", 50, 2000, 500, 0, function(v) RageCfg.CounterYDistance = v end)
	sld(S2, "Counter Cooldown", "cnt_cd", 0.05, 1, 0.2, 2, function(v) RageCfg.CounterCooldown = v end)
	tgl(S2, "Nebu Counter", "cnt_nebu", false, function(v) RageCfg.NebuCounterEnabled = v end)
	drp(S2, "Nebu Mode", "cnt_mode", { "UE", "Kicia", "Solix" }, "UE", function(v) RageCfg.NebuCounterMode = v end)
	sld(S2, "Nebu Y Dist", "cnt_ny", 50, 2000, 450, 0, function(v) RageCfg.NebuCounterYDist = v end)
	sld(S2, "Nebu Jitter", "cnt_nj", 0, 15, 3, 1, function(v) RageCfg.NebuCounterJitter = v end)
	sld(S2, "Nebu Cooldown", "cnt_ncd", 0.05, 1, 0.15, 2, function(v) RageCfg.NebuCounterCooldown = v end)

	-- Fire rate if present
	pcall(function()
		if FR and frApply then
			sep(S2, "Exploits")
			tgl(S2, "Fire rate boost", "fr_on", false, function(v) FR.Enabled = v; frApply() end)
			sld(S2, "Fire rate (100=normal)", "fr_val", 10, 100, 50, 0, function(v) FR.Value = v; if FR.Enabled then frApply() end end)
		end
	end)

	sep(S2, "Fly")
	Tg.fly = tgl(S2, "Enable fly", "fly_on", false, function(v)
		FLY.Enabled = v
		if not v then FLY._active = false; flyCleanup() end
	end)
	pcall(function()
		Tg.fly:Keybind({
			Default = Enum.KeyCode.F, Mode = "Toggle", UseMode = true,
			ChangeToggle = true, Flag = "fly_keybind",
			Callback = function(key)
				if typeof(key) == "EnumItem" then FLY.Key = key end
			end,
		})
	end)
	sld(S2, "Fly speed", "fly_speed", 10, 200, 50, 0, function(v) FLY.Speed = v end)

end

-- Aura settings on Auras tab (right)
do
	local S2 = R(tAuras, "Aura settings")
	sld(S2, "Speed", "aura_speed", 0.1, 5, A.Speed, 1, function(v) A.Speed = v; tuneAuras() end)
	sld(S2, "Glow", "aura_glow", 0.2, 4, A.Glow, 1, function(v) A.Glow = v; tuneAuras() end)
	sld(S2, "Size", "aura_size", 0.3, 3, A.Size, 1, function(v) A.Size = v; tuneAuras() end)
	sld(S2, "Rate", "aura_rate", 0.2, 3, A.Rate, 1, function(v) A.Rate = v; tuneAuras() end)
	sld(S2, "Lifetime (fade time)", "aura_lifetime", 0.2, 8, A.Lifetime or 1, 1, function(v)
		A.Lifetime = v
		-- solo tune: NO rebuild (evita que se vuelvan a poner / apilar)
		pcall(function()
			if AuraEngine and AuraEngine.IsLoaded and AuraEngine.IsLoaded() then
				applyAngelVisuals(AuraEngine.GetInstances())
			end
		end)
		pcall(tuneAuras)
	end)
	col(S2, "Aura color", "aura_color", A.Color, function(c) A.Color = c; colorDirty = true end)
	tgl(S2, "Force aura color", "aura_tint", A.Tint, function(v) A.Tint = v; colorDirty = true end)
	tgl(S2, "RGB mode", "aura_rgb", A.RGB, function(v) A.RGB = v; colorDirty = true end)
	sld(S2, "RGB speed", "aura_rgbspeed", 0.1, 5, A.RGBSpeed, 1, function(v) A.RGBSpeed = v end)
end

-- ░░ MUNDO ░░
local C = {}
do
	local S = L(tMundo, "Scene · Bloom · Color")
	drp(S, "Scene preset", "world_preset", PRESET_ORDER, "Off", function(n) loadPreset(n) end, true)

	sep(S, "Bloom")
	C.bloomOn = tgl(S, "Bloom", "bloom_on", false, function(v) WS.bloom.on = v; paintWorld() end)
	C.bloomI = sld(S, "Intensity", "bloom_i", 0, 2, WS.bloom.intensity, 2, function(v) WS.bloom.intensity = v; paintWorld() end)
	C.bloomS = sld(S, "Tamaño", "bloom_s", 1, 56, WS.bloom.size, 0, function(v) WS.bloom.size = v; paintWorld() end)
	C.bloomT = sld(S, "Threshold", "bloom_t", 0, 2, WS.bloom.threshold, 2, function(v) WS.bloom.threshold = v; paintWorld() end)

	sep(S, "Rayos de sol y desenfoque")
	C.raysOn = tgl(S, "Sun rays", "rays_on", false, function(v) WS.rays.on = v; paintWorld() end)
	C.raysI = sld(S, "Rays intensity", "rays_i", 0, 1, WS.rays.intensity, 2, function(v) WS.rays.intensity = v; paintWorld() end)
	tgl(S, "Blur", "blur_on", false, function(v) WS.blur.on = v; paintWorld() end)
	sld(S, "Blur strength", "blur_s", 1, 40, WS.blur.size, 0, function(v) WS.blur.size = v; paintWorld() end)
	tgl(S, "Depth of field", "dof_on", false, function(v) WS.dof.on = v; paintWorld() end)
	sld(S, "DoF far", "dof_far", 0, 1, WS.dof.far, 2, function(v) WS.dof.far = v; paintWorld() end)
	sld(S, "DoF focus", "dof_focus", 1, 500, WS.dof.focus, 0, function(v) WS.dof.focus = v; paintWorld() end)
	sld(S, "DoF radius", "dof_radius", 0, 200, WS.dof.radius, 0, function(v) WS.dof.radius = v; paintWorld() end)

	sep(S, "Corrección de color")
	C.gradeOn = tgl(S, "Color grade", "grade_on", false, function(v) WS.grade.on = v; paintWorld() end)
	C.gradeTint = col(S, "Tinte", "grade_tint", WS.grade.tint, function(c) WS.grade.tint = c; paintWorld() end)
	tgl(S, "Tinte RGB", "grade_rgb", false, function(v) WS.grade.rgb = v; paintWorld() end)
	C.gradeSat = sld(S, "Saturación", "grade_sat", -1, 2, WS.grade.sat, 2, function(v) WS.grade.sat = v; paintWorld() end)
	C.gradeCon = sld(S, "Contraste", "grade_con", -1, 2, WS.grade.con, 2, function(v) WS.grade.con = v; paintWorld() end)
	C.gradeBri = sld(S, "Brillo", "grade_bri", -1, 1, WS.grade.bri, 2, function(v) WS.grade.bri = v; paintWorld() end)

	local S2 = R(tMundo, "Atmosphere & fog")
	C.airOn = tgl(S2, "Atmosphere", "air_on", false, function(v) WS.air.on = v; paintWorld() end)
	C.airColor = col(S2, "Atmosphere color", "air_color", WS.air.color, function(c) WS.air.color = c; paintWorld() end)
	tgl(S2, "Atmosphere RGB", "air_rgb", false, function(v) WS.air.rgb = v; paintWorld() end)
	C.airDecay = col(S2, "Decay color", "air_decay", WS.air.decay, function(c) WS.air.decay = c; paintWorld() end)
	C.airD = sld(S2, "Density", "air_d", 0, 1, WS.air.density, 2, function(v) WS.air.density = v; paintWorld() end)
	C.airO = sld(S2, "Offset", "air_o", 0, 1, WS.air.offset, 2, function(v) WS.air.offset = v; paintWorld() end)
	C.airH = sld(S2, "Haze", "air_h", 0, 10, WS.air.haze, 1, function(v) WS.air.haze = v; paintWorld() end)
	C.airG = sld(S2, "Glare", "air_g", 0, 10, WS.air.glare, 1, function(v) WS.air.glare = v; paintWorld() end)
	sep(S2, "Classic fog")
	tgl(S2, "Classic fog", "fog_on", false, function(v) WS.fog.on = v; paintWorld() end)
	col(S2, "Fog color", "fog_color", WS.fog.color, function(c) WS.fog.color = c; paintWorld() end)
	sld(S2, "Fog density", "fog_d", 0, 100, WS.fog.density, 0, function(v) WS.fog.density = v; paintWorld() end)

	-- los presets mueven la interfaz para reflejar sus valores
	presetSyncers[1] = function()
		C.bloomOn:Set(WS.bloom.on); C.bloomI:Set(WS.bloom.intensity)
		C.bloomS:Set(WS.bloom.size); C.bloomT:Set(WS.bloom.threshold)
		C.raysOn:Set(WS.rays.on); C.raysI:Set(WS.rays.intensity)
		C.gradeOn:Set(WS.grade.on); C.gradeTint:Set(WS.grade.tint)
		C.gradeSat:Set(WS.grade.sat); C.gradeCon:Set(WS.grade.con); C.gradeBri:Set(WS.grade.bri)
		C.airOn:Set(WS.air.on); C.airColor:Set(WS.air.color); C.airDecay:Set(WS.air.decay)
		C.airD:Set(WS.air.density); C.airO:Set(WS.air.offset)
		C.airH:Set(WS.air.haze); C.airG:Set(WS.air.glare)
	end
end

-- ░░ LUZ (+ cielo) ░░
do
	local S = L(tLuz, "Iluminación")
	Tg.fullbright = tgl(S, "Fullbright", "fullbright", false, function(v) WS.fb = v; paintWorld() end)
	tgl(S, "Cambiar hora", "time_on", false, function(v) WS.time.on = v; paintWorld() end)
	sld(S, "Hora del día", "time_v", 0, 24, WS.time.value, 1, function(v) WS.time.value = v; paintWorld() end)
	tgl(S, "Ambiente", "amb_on", false, function(v) WS.ambient.on = v; paintWorld() end)
	col(S, "Color ambiente", "amb_color", WS.ambient.color, function(c) WS.ambient.color = c; paintWorld() end)
	tgl(S, "Exposición", "exp_on", false, function(v) WS.exposure.on = v; paintWorld() end)
	sld(S, "Valor exposición", "exp_v", -5, 5, WS.exposure.value, 2, function(v) WS.exposure.value = v; paintWorld() end)
	tgl(S, "Brillo de luz", "lbr_on", false, function(v) WS.brightness.on = v; paintWorld() end)
	sld(S, "Brillo", "lbr_v", 0, 10, WS.brightness.value, 1, function(v) WS.brightness.value = v; paintWorld() end)
	tgl(S, "Forzar sombras", "shd_on", false, function(v) WS.shadows.on = v; paintWorld() end)
	tgl(S, "Sombras globales", "shd_v", true, function(v) WS.shadows.value = v; paintWorld() end)
	sep(S, "Luz avanzada")
	tgl(S, "Ambiente exterior", "outamb_on", false, function(v) WS.outAmb.on = v; paintWorld() end)
	col(S, "Color ambiente exterior", "outamb_color", WS.outAmb.color, function(c) WS.outAmb.color = c; paintWorld() end)
	tgl(S, "Tinte de luz arriba", "shifttop_on", false, function(v) WS.shiftTop.on = v; paintWorld() end)
	col(S, "Color tinte arriba", "shifttop_color", WS.shiftTop.color, function(c) WS.shiftTop.color = c; paintWorld() end)
	tgl(S, "Tinte de luz abajo", "shiftbot_on", false, function(v) WS.shiftBot.on = v; paintWorld() end)
	col(S, "Color tinte abajo", "shiftbot_color", WS.shiftBot.color, function(c) WS.shiftBot.color = c; paintWorld() end)
	tgl(S, "Latitud geográfica", "geo_on", false, function(v) WS.geo.on = v; paintWorld() end)
	sld(S, "Latitud", "geo_v", -90, 90, WS.geo.value, 1, function(v) WS.geo.value = v; paintWorld() end)
	tgl(S, "Suavidad de sombras", "soft_on", false, function(v) WS.soft.on = v; paintWorld() end)
	sld(S, "Suavidad", "soft_v", 0, 1, WS.soft.value, 2, function(v) WS.soft.value = v; paintWorld() end)
	S:Label({ Message = "Se restauran los valores originales al apagar." })

	local S2 = R(tLuz, "Cielo")
	drp(S2, "Sol / Luna", "sky_bodies", { "Default", "Sun", "Moon", "Eclipse", "None" }, "Default", function(v) WS.sky.bodies = v; paintWorld() end)
	tgl(S2, "Estrellas", "sky_stars", false, function(v) WS.sky.stars = v; paintWorld() end)
	sld(S2, "Cantidad de estrellas", "sky_starcount", 0, 5000, WS.sky.starCount, 0, function(v) WS.sky.starCount = v; paintWorld() end)
	tgl(S2, "Tamaño del sol", "sky_sun", false, function(v) WS.sky.sun = v; paintWorld() end)
	sld(S2, "Sol", "sky_sunsize", 1, 60, WS.sky.sunSize, 0, function(v) WS.sky.sunSize = v; paintWorld() end)
	tgl(S2, "Tamaño de la luna", "sky_moon", false, function(v) WS.sky.moon = v; paintWorld() end)
	sld(S2, "Luna", "sky_moonsize", 1, 60, WS.sky.moonSize, 0, function(v) WS.sky.moonSize = v; paintWorld() end)
	drp(S2, "Skybox (preset)", "sky_preset", AX.skyOrder, "None", function(v) WS.sky.preset = v; paintWorld() end)
	txt(S2, "Skybox (ID de imagen)", "sky_box", "", function(t) WS.sky.box = t; paintWorld() end)
end

-- ░░ CLIMA ░░
do
	local S = L(tClima, "Weather")
	drp(S, "Type", "weather_kind", WEATHER_ORDER, "Off", function(n) WX.Kind = n; styleWeather() end, true)
	sld(S, "Intensidad", "weather_intensity", 0.1, 3, WX.Intensity, 2, function(v) WX.Intensity = v; styleWeather() end)
	sld(S, "Cantidad (rate)", "weather_rate", 0.1, 3, WX.Rate, 2, function(v) WX.Rate = v; styleWeather() end)
	sld(S, "Fall speed", "weather_speed", 0.1, 3, WX.Speed, 2, function(v) WX.Speed = v; styleWeather() end)
	sld(S, "Particle size", "weather_size", 0.2, 3, WX.Size, 2, function(v) WX.Size = v; styleWeather() end)
	sld(S, "Glow", "weather_glow", 0, 1.5, WX.Glow, 2, function(v) WX.Glow = v; styleWeather() end)
	sld(S, "Opacity", "weather_fade", 20, 200, WX.Fade, 0, function(v) WX.Fade = v; styleWeather() end, "%")
	sld(S, "Distance", "weather_dist", 60, 400, WX.Distance, 0, function(v) WX.Distance = v; styleWeather() end)
	sld(S, "Height", "weather_height", 20, 120, WX.Height, 0, function(v) WX.Height = v end)
	sld(S, "Wind", "weather_wind", -100, 100, WX.Wind, 0, function(v) WX.Wind = v; styleWeather() end)
	tgl(S, "Custom color", "weather_custom", false, function(v) WX.Custom = v; styleWeather() end)
	col(S, "Weather color", "weather_color", WX.Color, function(c) WX.Color = c; styleWeather() end)
	tgl(S, "Weather RGB", "weather_rgb", false, function(v) WX.RGB = v; styleWeather() end)
	sep(S, "Lightning")
	tgl(S, "Lightning", "weather_lightning", false, function(v) WX.Lightning = v end)
	sld(S, "Interval", "lightning_interval", 1, 30, WX.LInterval, 0, function(v) WX.LInterval = v end, "s")
	sld(S, "Flash strength", "lightning_flash", 0.1, 3, WX.LFlash, 2, function(v) WX.LFlash = v end)
	tgl(S, "Visible bolt", "lightning_bolt", WX.LBolt, function(v) WX.LBolt = v end)
	sld(S, "Bolt thickness", "lightning_thick", 0.5, 12, WX.LThick, 1, function(v) WX.LThick = v end)
	col(S, "Bolt color", "lightning_color", WX.LColor, function(c) WX.LColor = c end)
	btn(S, "Strike now", function() if WX.Strike then WX.Strike() end end)
	btn(S, "Ráfaga (Burst)", weatherBurst)

	local S2 = R(tClima, "Lluvia de estrellas")
	tgl(S2, "Starfall", "starfall", false, function(v) SF.On = v end)
	drp(S2, "Preset de lluvia", "starfall_preset", SHOWER_ORDER, "Perseids", function(v) SF.preset = v end)
	sld(S2, "Estrellas máximas", "starfall_count", 1, 60, SF.count, 0, function(v) SF.count = v end)
	sld(S2, "Frecuencia", "starfall_rate", 2, 600, SF.rate, 0, function(v) SF.rate = v end, "/min")
end

-- ░░ EFECTOS ░░
do
	local targets = { "Self", "Other", "All" }
	local S = L(tFx, "Círculos y trail")
	sep(S, "Círculos de salto / aterrizaje")
	tgl(S, "Círculo al saltar", "jump_circle", false, function(v) CI.jump = v end)
	tgl(S, "Círculo al aterrizar", "land_circle", false, function(v) CI.land = v end)
	drp(S, "Estilo", "circle_style", CIRCLE_ORDER, CI.style, function(v) CI.style = v end)
	drp(S, "Objetivo", "circle_target", targets, CI.target, function(v) CI.target = v end)
	sld(S, "Tamaño", "circle_size", 1, 30, CI.size, 1, function(v) CI.size = v end)
	sld(S, "Duración", "circle_life", 2, 40, CI.life, 0, function(v) CI.life = v end, " ds")
	sld(S, "Crecimiento", "circle_grow", 100, 400, CI.grow, 0, function(v) CI.grow = v end, "%")
	sld(S, "Brillo", "circle_bright", 10, 100, CI.bright, 0, function(v) CI.bright = v end, "%")
	sld(S, "Giro", "circle_spin", 0, 180, CI.spin, 0, function(v) CI.spin = v end)
	tgl(S, "Arcoíris", "circle_rainbow", false, function(v) CI.rainbow = v end)
	col(S, "Color del círculo", "circle_color", CI.color, function(c) CI.color = c end)
	btn(S, "Probar círculo", function()
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then spawnCircle(groundPos(char, hrp)) end
	end)
	sep(S, "Trail")
	Tg.trail = tgl(S, "Trail activo", "trail", false, function(v) TR.on = v; refreshTrails() end)
	drp(S, "Objetivo del trail", "trail_target", targets, TR.target, function(v) TR.target = v; refreshTrails() end)
	tgl(S, "Arcoíris", "trail_rainbow", false, function(v) TR.rainbow = v; if not v then refreshTrails() end end)
	col(S, "Color inicial", "trail_color", TR.color, function(c) TR.color = c; refreshTrails() end)
	col(S, "Color final", "trail_color2", TR.color2, function(c) TR.color2 = c; refreshTrails() end)
	sld(S, "Ancho", "trail_width", 2, 40, TR.width, 0, function(v) TR.width = v; refreshTrails() end)
	sld(S, "Largo", "trail_length", 2, 40, TR.length, 0, function(v) TR.length = v; refreshTrails() end)
	sld(S, "Brillo del trail", "trail_bright", 5, 100, TR.bright, 0, function(v) TR.bright = v; refreshTrails() end, "%")
	tgl(S, "Siempre activo", "trail_always", false, function(v) TR.always = v; refreshTrails() end)

	local S2 = R(tFx, "China Hat y runas")
	sep(S2, "China hat")
	tgl(S2, "China Hat", "china_hat", false, function(v) CHH.on = v; buildHat() end)
	col(S2, "Color del sombrero", "china_color", CHH.color, function(c) CHH.color = c; if hatPart then hatPart.Color = c end end)
	col(S2, "Color de la luz", "china_light_color", CHH.lightColor, function(c) CHH.lightColor = c; if hatLight then hatLight.Color = c end end)
	tgl(S2, "Arcoíris sombrero", "china_rainbow", false, function(v) CHH.rainbow = v; if not v then buildHat() end end)
	sld(S2, "Transparencia", "china_trans", 0, 0.9, CHH.trans, 2, function(v) CHH.trans = v; if hatPart then hatPart.Transparency = v end end)
	sld(S2, "Tamaño sombrero", "china_size", 40, 250, CHH.size, 0, function(v) CHH.size = v; buildHat() end, "%")
	sld(S2, "Brillo luz", "china_light_bri", 0, 5, CHH.lightBrightness, 1, function(v) CHH.lightBrightness = v; if hatLight then hatLight.Brightness = v end end)
	sld(S2, "Rango luz", "china_light_range", 0, 30, CHH.lightRange, 0, function(v) CHH.lightRange = v; if hatLight then hatLight.Range = v end end)
	sep(S2, "Orbit runes")
	tgl(S2, "Runas", "runes", false, function(v) RU.on = v; buildRunes() end)
	drp(S2, "Color de runas", "runes_mode", { "Theme", "Rainbow", "Single" }, RU.mode, function(v) RU.mode = v end)
	col(S2, "Color único", "runes_color", RU.color, function(c) RU.color = c end)
	sld(S2, "Cantidad runas", "runes_count", 4, 40, RU.count, 0, function(v) RU.count = v; buildRunes() end)
	sld(S2, "Velocidad runas", "runes_speed", 5, 200, RU.speed, 0, function(v) RU.speed = v end)
	sld(S2, "Radio", "runes_radius", 2, 14, RU.radius, 1, function(v) RU.radius = v end)
	sld(S2, "Altura runas", "runes_height", -2, 6, RU.height, 1, function(v) RU.height = v end)
end

----------------------------------------------------------------
-- PANTALLA: CROSSHAIR ECO (el del script pegado: barras rotatorias con bloom + texto editable)
-- Se guarda en Tg.eco ({ on, text, box }); el interruptor y la caja de texto están en Pantalla.
----------------------------------------------------------------
Tg.eco = (function()
-- ajustes (todos editables desde Pantalla > Crosshair Eco)
local CE = {
	on = false, text = "Eco.win", box = nil,
	followMouse = false,
	rgb = false, rgbSpeed = 0.12, color = Color3.fromRGB(255, 255, 255),
	length = 17, thick = 1, gap = 10,
	rotSpd = 150, pulseSpd = 3.5, pulseAmp = 5,
	outline = true,
	glow = true, glowStr = 0.45, glowRad = 6,
	textRgb = false, textColor = Color3.fromRGB(255, 255, 255), textSize = 13, textGlow = true,
}
local N = 24            -- capas del bloom de las barras
local OUT_PAD = 1       -- el contorno suma 1px por lado en el grosor
local TG_N, TG_R, TG_STR = 6, 3, 0.25 -- bloom del texto
-- espacio fijo para el mayor tamaño posible (gap 30 + largo 40 + pulso 15 + bloom 15)
local H = 2 * math.ceil(30 + 40 + 15 + 15 + OUT_PAD + 2)

local root = Instance.new("Frame")
root.Name = "CrosshairEco"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundTransparency = 1
root.BorderSizePixel = 0
root.Active = false
root.Visible = false
root.Parent = hud

local center = Instance.new("Frame")
center.Name = "Centro"
center.AnchorPoint = Vector2.new(0.5, 0.5)
center.Size = UDim2.fromOffset(0, 0)
center.Position = UDim2.fromScale(0.5, 0.5)
center.BackgroundTransparency = 1
center.BorderSizePixel = 0
center.Parent = root

local glowSpace = Instance.new("Frame")
glowSpace.Name = "GlowSpace"
glowSpace.AnchorPoint = Vector2.new(0.5, 0.5)
glowSpace.Position = UDim2.fromOffset(0, 0)
glowSpace.Size = UDim2.fromOffset(H, H)
glowSpace.BackgroundTransparency = 1
glowSpace.BorderSizePixel = 0
glowSpace.ZIndex = 1
glowSpace.Parent = center

local function smoothstep(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local DIRECTIONS = { Vector2.new(0, -1), Vector2.new(0, 1), Vector2.new(-1, 0), Vector2.new(1, 0) }
local comps = {}
for i, dir in ipairs(DIRECTIONS) do
	local isHoriz = dir.X ~= 0

	local outline = Instance.new("Frame")
	outline.Name = "Borde_" .. i
	outline.BorderSizePixel = 0
	outline.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	outline.BackgroundTransparency = 0.5
	outline.AnchorPoint = Vector2.new(0.5, 0.5)
	outline.ZIndex = 10
	outline.Parent = center

	local line = Instance.new("Frame")
	line.Name = "Linea_" .. i
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BackgroundColor3 = CE.color
	line.ZIndex = 11
	line.Parent = center

	local lineStroke = Instance.new("UIStroke")
	lineStroke.Name = "ContornoNegro"
	lineStroke.Thickness = 1
	lineStroke.Color = Color3.fromRGB(0, 0, 0)
	lineStroke.Transparency = 0
	lineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	lineStroke.LineJoinMode = Enum.LineJoinMode.Miter
	lineStroke.Parent = line

	local layers = table.create(N)
	for j = 1, N do
		local glow = Instance.new("Frame")
		glow.Name = "GlowLayer_" .. i .. "_" .. j
		glow.BorderSizePixel = 0
		glow.BackgroundColor3 = CE.color
		-- anclada en el extremo interno de la barra: solo cambia el tamaño cada frame
		glow.AnchorPoint = Vector2.new(isHoriz and (0.5 - dir.X * 0.5) or 0.5, isHoriz and 0.5 or (0.5 - dir.Y * 0.5))
		glow.ZIndex = N - j + 1
		local gc = Instance.new("UICorner")
		gc.CornerRadius = UDim.new(0.5, 0)
		gc.Parent = glow
		glow.Parent = glowSpace
		layers[j] = glow
	end
	comps[i] = { Line = line, Outline = outline, Stroke = lineStroke, Glows = layers, Dir = dir, Horiz = isHoriz }
end

-- texto de abajo + su bloom
local function newLabel(name, z)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Font = Enum.Font.Code
	l.TextSize = CE.textSize
	l.Size = UDim2.fromOffset(0, 20)
	l.AutomaticSize = Enum.AutomaticSize.X
	l.AnchorPoint = Vector2.new(0.5, 0)
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Text = CE.text
	l.ZIndex = z
	l.Parent = root
	return l
end

local wm = newLabel("TextoEco", 12)
wm.TextColor3 = CE.textColor
local wmStroke = Instance.new("UIStroke")
wmStroke.Thickness = 1
wmStroke.Color = Color3.fromRGB(0, 0, 0)
wmStroke.Transparency = 0.4
wmStroke.Parent = wm

local glowLabels, glowStrokes = {}, {}
for j = 1, TG_N do
	local function tt(d) return TG_STR * (1 - smoothstep(d / TG_R)) end
	local tj = tt(TG_R * (j - 0.5) / TG_N)
	local tn = (j < TG_N) and tt(TG_R * (j + 0.5) / TG_N) or 0
	local k = TG_R * j / TG_N

	local gl = newLabel("TextGlowLayer_" .. j, 12 - j)
	gl.TextTransparency = 1 -- solo se ve el stroke (el bloom)

	local gs = Instance.new("UIStroke")
	gs.Thickness = k * 2
	gs.Color = CE.textColor
	gs.Transparency = (1 - tj) / (1 - tn)
	gs.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	gs.LineJoinMode = Enum.LineJoinMode.Round
	gs.Parent = gl
	glowLabels[j], glowStrokes[j] = gl, gs
end

local LayerPerp, LayerExtra = table.create(N, 0), table.create(N, 0)
-- recalcula bloom, contorno y texto cuando cambia un ajuste
local function refresh()
	local R = math.max(CE.glowRad, 0.5)
	local function tgt(d) return CE.glowStr * (1 - smoothstep(d / R)) end
	for j = 1, N do
		local tj = tgt(R * (j - 0.5) / N)
		local tn = (j < N) and tgt(R * (j + 0.5) / N) or 0
		local k = R * j / N
		local tr = CE.glow and ((1 - tj) / (1 - tn)) or 1
		LayerPerp[j] = (CE.thick + 2 * OUT_PAD + 2 * k) / H
		LayerExtra[j] = 2 * k
		for _, comp in ipairs(comps) do
			local g = comp.Glows[j]
			g.BackgroundTransparency = tr
			g.Position = UDim2.fromScale(0.5 + comp.Dir.X * (CE.gap - k) / H, 0.5 + comp.Dir.Y * (CE.gap - k) / H)
		end
	end
	for _, comp in ipairs(comps) do
		comp.Outline.Visible = CE.outline
		comp.Stroke.Enabled = CE.outline
	end
	wm.TextSize = CE.textSize
	for _, gl in ipairs(glowLabels) do
		gl.TextSize = CE.textSize
		gl.Visible = CE.textGlow
	end
end
CE.refresh = refresh
refresh()

local tickCounter, menuMode, smoothPos, smoothRot, wasOn = 0, false, Vector2.new(0, 0), 0, false
local lastCol, lastTCol

-- tecla M (o Select del mando): el crosshair sigue al cursor / objeto seleccionado
connect(UserInputService.InputBegan, function(input, processed)
	if processed or not CE.on then return end
	if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonSelect then menuMode = not menuMode end
end)

everyFrame(function(dt)
	root.Visible = CE.on
	if not CE.on then wasOn = false return end
	tickCounter = tickCounter + (dt)

	local targetPos
	local follow = CE.followMouse or menuMode
	if not follow then
		targetPos = hud.AbsoluteSize * 0.5
	else
		local origin = hud.AbsolutePosition
		-- Solo en menuMode (tecla M) usar SelectedObject; followMouse siempre al cursor real
		local m = UserInputService:GetMouseLocation()
		if menuMode and not CE.followMouse then
			local sel = GuiService.SelectedObject
			if sel then
				local p = sel.AbsolutePosition + sel.AbsoluteSize * 0.5
				targetPos = Vector2.new(p.X - origin.X, p.Y - origin.Y)
			else
				targetPos = Vector2.new(m.X - origin.X, m.Y - origin.Y)
			end
		else
			-- GetMouseLocation = espacio de ventana; IgnoreGuiInset=true → coincide en cualquier res
			targetPos = Vector2.new(m.X - origin.X, m.Y - origin.Y)
		end
	end
	if not wasOn then smoothPos = targetPos; wasOn = true end
	-- Sin delay: sigue al mouse en tiempo real
	if CE.followMouse then
		local m = UserInputService:GetMouseLocation()
		smoothPos = Vector2.new(m.X, m.Y)
		center.Position = UDim2.fromOffset(m.X, m.Y)
	else
		smoothPos = targetPos
		center.Position = UDim2.fromOffset(targetPos.X, targetPos.Y)
	end

	local pulse = math.sin(tickCounter * CE.pulseSpd)
	local dynLen = CE.length + (pulse * CE.pulseAmp)
	smoothRot = (smoothRot + (CE.rotSpd * (0.35 + ((pulse + 1) * 0.5 * (1.75 - 0.35)))) * dt) % 360
	center.Rotation = smoothRot

	local hue = Color3.fromHSV((tickCounter * CE.rgbSpeed) % 1, 1, 1)
	local col = CE.rgb and hue or CE.color
	local recolor = col ~= lastCol
	lastCol = col

	for _, comp in ipairs(comps) do
		local centerOffset = CE.gap + (dynLen * 0.5)
		local posX, posY = comp.Dir.X * centerOffset, comp.Dir.Y * centerOffset
		local sizeW = comp.Horiz and dynLen or CE.thick
		local sizeH = comp.Horiz and CE.thick or dynLen

		comp.Line.Size = UDim2.fromOffset(sizeW, sizeH)
		comp.Line.Position = UDim2.fromOffset(posX, posY)
		comp.Outline.Size = UDim2.fromOffset(sizeW + (comp.Horiz and 0 or 2), sizeH + (comp.Horiz and 2 or 0))
		comp.Outline.Position = UDim2.fromOffset(posX, posY)
		if recolor then comp.Line.BackgroundColor3 = col end

		for j, glow in ipairs(comp.Glows) do
			local along = (dynLen + LayerExtra[j]) / H
			glow.Size = comp.Horiz and UDim2.fromScale(along, LayerPerp[j]) or UDim2.fromScale(LayerPerp[j], along)
			if recolor then glow.BackgroundColor3 = col end
		end
	end

	-- texto: se lee de la caja del menú (puede ir vacío)
	if CE.box then CE.text = CE.box:Get() end
	if wm.Text ~= CE.text then
		wm.Text = CE.text
		for _, gl in ipairs(glowLabels) do gl.Text = CE.text end
	end
	local tcol = CE.textRgb and hue or CE.textColor
	if tcol ~= lastTCol then
		lastTCol = tcol
		wm.TextColor3 = tcol
		for _, gs in ipairs(glowStrokes) do gs.Color = tcol end
	end
	local textPos = UDim2.fromOffset(smoothPos.X, smoothPos.Y + CE.gap + CE.length + CE.pulseAmp)
	wm.Position = textPos
	for _, gl in ipairs(glowLabels) do gl.Position = textPos end
end)

return CE
end)()

-- ░░ PANTALLA ░░
do
	local S = L(tScreen, "Crosshair & camera")
	sep(S, "Crosshair")
	tgl(S, "Crosshair", "crosshair", false, function(v) CX.on = v; paintCross() end)
	drp(S, "Crosshair style", "cross_style", { "Cross", "Cross + Dot", "Dot", "Circle" }, CX.style, function(v) CX.style = v; paintCross() end)
	tgl(S, "Center dot", "cross_dot", false, function(v) CX.dot = v; paintCross() end)
	tgl(S, "Hide default cursor", "cross_hide", false, function(v) CX.hide = v; paintCross() end)
	tgl(S, "Crosshair follows mouse", "cross_follow", false, function(v) CX.followMouse = v end)
	sld(S, "Gap", "cross_gap", 0, 20, CX.gap, 0, function(v) CX.gap = v; paintCross() end)
	sld(S, "Line length", "cross_len", 2, 30, CX.len, 0, function(v) CX.len = v; paintCross() end)
	sld(S, "Thickness", "cross_th", 1, 5, CX.th, 0, function(v) CX.th = v; paintCross() end)
	sld(S, "Spin", "cross_spin", 0, 10, CX.spin, 0, function(v) CX.spin = v; if v == 0 then cross.Rotation = 0 end end)
	col(S, "Line color", "cross_color", CX.color, function(c) CX.color = c; paintCross() end)
	col(S, "Outline color", "cross_outline", CX.outline, function(c) CX.outline = c; paintCross() end)
	tgl(S, "Crosshair RGB", "cross_rgb", false, function(v) CX.rgb = v; paintCross() end)
	sep(S, "Eco crosshair")
	local E = Tg.eco
	tgl(S, "Enable eco crosshair", "cross_eco", false, function(v) E.on = v end)
	tgl(S, "El crosshair sigue al mouse", "ceco_follow", false, function(v) E.followMouse = v end)
	-- texto de abajo: escribe lo que quieras (la librería no pone el valor inicial, así que lo pongo yo)
	E.box = S:TextBox({ Name = "Eco text", Flag = "cross_eco_text", Default = E.text, Max = 40, Callback = function(t) E.text = t end })
	E.box.Object.Text = E.text
	tgl(S, "Text RGB", "ceco_text_rgb", false, function(v) E.textRgb = v end)
	col(S, "Text color", "ceco_text_color", E.textColor, function(c) E.textColor = c end)
	sld(S, "Text size", "ceco_text_size", 8, 30, E.textSize, 0, function(v) E.textSize = v; E.refresh() end)
	tgl(S, "Bloom del texto", "ceco_text_glow", true, function(v) E.textGlow = v; E.refresh() end)
	tgl(S, "Barras RGB", "ceco_rgb", false, function(v) E.rgb = v end)
	sld(S, "Velocidad RGB", "ceco_rgb_speed", 0.01, 1, E.rgbSpeed, 2, function(v) E.rgbSpeed = v end)
	col(S, "Color de las barras", "ceco_color", E.color, function(c) E.color = c end)
	sld(S, "Largo de las barras", "ceco_len", 2, 40, E.length, 0, function(v) E.length = v end)
	sld(S, "Grosor de las barras", "ceco_th", 1, 5, E.thick, 0, function(v) E.thick = v; E.refresh() end)
	sld(S, "Separación (gap)", "ceco_gap", 0, 30, E.gap, 0, function(v) E.gap = v; E.refresh() end)
	sld(S, "Velocidad de giro", "ceco_rot", 0, 600, E.rotSpd, 0, function(v) E.rotSpd = v end)
	sld(S, "Velocidad de pulso", "ceco_pulse_spd", 0, 10, E.pulseSpd, 1, function(v) E.pulseSpd = v end)
	sld(S, "Amplitud de pulso", "ceco_pulse_amp", 0, 15, E.pulseAmp, 0, function(v) E.pulseAmp = v end)
	tgl(S, "Contorno negro", "ceco_outline", true, function(v) E.outline = v; E.refresh() end)
	tgl(S, "Bloom de las barras", "ceco_glow", true, function(v) E.glow = v; E.refresh() end)
	sld(S, "Intensidad del bloom", "ceco_glow_str", 0.05, 0.9, E.glowStr, 2, function(v) E.glowStr = v; E.refresh() end)
	sld(S, "Radio del bloom", "ceco_glow_rad", 1, 15, E.glowRad, 0, function(v) E.glowRad = v; E.refresh() end)
	sep(S, "Cámara")
	tgl(S, "Campo de visión (FOV)", "camera_fov", false, function(v) CAM.fov = v end)
	sld(S, "FOV", "camera_fovv", 40, 120, CAM.fovValue, 0, function(v) CAM.fovValue = v end)
	tgl(S, "Sin límite de zoom", "no_zoom", false, function(v) CAM.zoom = v; paintZoom() end)

	local S2 = R(tScreen, "Información y cine")
	sep(S2, "Información en pantalla")
	tgl(S2, "Marca de agua (FPS/ping)", "hud_watermark", true, function(v) HUDS.mark = v end)
	tgl(S2, "Gráfica de velocidad", "motion_graph", false, function(v) HUDS.graph = v; graph.Visible = v end)
	tgl(S2, "Lista de hotkeys", "hud_keybinds", false, function(v) HUDS.keys = v end)
	sep(S2, "Cine y viñeta")
	tgl(S2, "Barras cinemáticas", "letterbox", false, function(v) HUDS.letterbox = v; paintOverlay() end)
	sld(S2, "Tamaño de barras", "letterbox_size", 4, 30, HUDS.lbSize, 0, function(v) HUDS.lbSize = v; paintOverlay() end, "%")
	tgl(S2, "Viñeta", "vignette", false, function(v) HUDS.vignette = v; paintOverlay() end)
	sld(S2, "Intensidad viñeta", "vignette_i", 5, 100, HUDS.vIntensity, 0, function(v) HUDS.vIntensity = v; paintOverlay() end, "%")
	sld(S2, "Alcance viñeta", "vignette_s", 10, 60, HUDS.vSize, 0, function(v) HUDS.vSize = v; paintOverlay() end, "%")
end

-- ░░ PERSONAJE + AVATAR SPOOFER ░░
do
	local mats = { "ForceField", "Neon", "Glass", "Metal", "Foil", "Ice", "Marble", "Granite", "DiamondPlate", "SmoothPlastic" }
	local S = L(tChar, "Apariencia (solo para ti)")
	tgl(S, "Headless", "headless", false, function(v) PC.headless = v; pcall(paintCharacter) end)
	tgl(S, "Sin pelo", "hairless", false, function(v) PC.hairless = v; pcall(paintCharacter) end)
	tgl(S, "Sin accesorios", "no_accessories", false, function(v) PC.noacc = v; pcall(paintCharacter) end)
	sep(S, "Material del cuerpo")
	tgl(S, "Material personalizado", "mat_on", false, function(v) PC.matOn = v; pcall(paintCharacter) end)
	drp(S, "Material", "mat_kind", mats, PC.material, function(v) PC.material = v; pcall(paintCharacter) end)
	col(S, "Color del cuerpo", "mat_color", PC.color, function(c) PC.color = c; pcall(paintCharacter) end)
	tgl(S, "Arcoíris", "mat_rainbow", false, function(v) PC.rainbow = v end)
	sld(S, "Transparencia cuerpo", "mat_trans", 0, 0.95, PC.trans, 2, function(v) PC.trans = v; pcall(paintCharacter) end)
	sep(S, "Resplandor")
	tgl(S, "Glow (Highlight)", "glow", false, function(v) PC.glow = v; pcall(paintCharacter) end)
	col(S, "Relleno", "glow_fill", PC.glowFill, function(c) PC.glowFill = c; pcall(paintCharacter) end)
	col(S, "Contorno", "glow_outline", PC.glowOutline, function(c) PC.glowOutline = c; pcall(paintCharacter) end)
	sld(S, "Transparencia relleno", "glow_t", 0, 1, PC.glowFillT, 2, function(v) PC.glowFillT = v; pcall(paintCharacter) end)

	----------------------------------------------------------------
	-- Larp ID / Convertir a todos (usa AVX: ghost model, sin ApplyDescription)
	----------------------------------------------------------------
	local LARP = {
		keepRespawn = true,
		copyName = true,
		uid = nil,
		name = nil,
	}

	local function larpApplySelf(userId)
		local name = AVX.nameOf(userId)
		-- AVX.set re-aplica en CharacterAdded automáticamente
		AVX.set(player, userId)
		if LARP.copyName then
			pcall(function() AVX.setName(player, name, name) end)
		end
		LARP.uid, LARP.name = userId, name
		return true, "Avatar de " .. tostring(name) .. " (ghost visual)"
	end

	local function larpRestoreSelf()
		AVX.set(player, nil)
		pcall(function() AVX.setName(player, nil, nil) end)
		LARP.uid, LARP.name = nil, nil
		return true, "Avatar restaurado"
	end

	local function convertAll(userId)
		AVX.others(userId)
		local name = AVX.nameOf(userId)
		return true, ("Ghost de %s en otros jugadores (solo tú lo ves)"):format(tostring(name))
	end

	local S2 = R(tChar, "Larp / ID")
	S2:Label({ Message = "Spoof visual (ghost). No usa ApplyDescription." })
	S2:Label({ Message = "Acepta UserId, nombre o link de perfil." })
	S2:Label({ Message = "Ayuda: si te lanza, restaura avatar y reintenta; es solo cliente." })

	sep(S2, "Larp ID (you)")
	local larpBox = txt(S2, "UserId / nombre / link", "larp_id", "")
	tgl(S2, "Mantener al reaparecer", "larp_respawn", true, function(v)
		LARP.keepRespawn = v
		-- AVX ya re-aplica por CharacterAdded mientras spoofs[player] exista
		if not v and LARP.uid then
			-- dejar el ghost actual pero no reaplicar si el usuario lo pide:
			-- se gestiona quitando el spoof al morir si se desea; por simplicidad
			-- si se desactiva, solo no reescribimos al respawn (AVX lo hace igual;
			-- para cortarlo de verdad hay que AVX.set(nil) en CharacterRemoving).
		end
	end)
	tgl(S2, "Copiar nombre visible", "larp_name", true, function(v) LARP.copyName = v end)
	btn(S2, "Aplicar a mí", function()
		task.spawn(function()
			local raw = larpBox:Get()
			local uid, err = AVX.resolve(raw)
			if not uid then
				notify("Larp ID", err or "ID inválido", 3, THEME.bad)
				return
			end
			-- precarga description para fallar tempr si el ID no existe
			local desc = AVX.preload(uid)
			if not desc then
				notify("Larp ID", "No se pudo cargar el avatar (ID inválido o privado)", 3.5, THEME.bad)
				return
			end
			local ok, msg = larpApplySelf(uid)
			notify("Larp ID", msg, 2.5, ok and THEME.good or THEME.bad)
		end)
	end)
	btn(S2, "Restaurar mi avatar", function()
		task.spawn(function()
			local ok, msg = larpRestoreSelf()
			notify("Larp ID", msg, 2.5, ok and THEME.good or THEME.bad)
		end)
	end)

	sep(S2, "Spoof everyone (visual)")
	local allBox = txt(S2, "UserId / nombre / link", "larp_all_id", "")
	btn(S2, "Aplicar a todos", function()
		task.spawn(function()
			local uid, err = AVX.resolve(allBox:Get())
			if not uid then
				notify("Convertir", err or "ID inválido", 3, THEME.bad)
				return
			end
			local desc = AVX.preload(uid)
			if not desc then
				notify("Convertir", "No se pudo cargar el avatar", 3, THEME.bad)
				return
			end
			local ok, msg = convertAll(uid)
			notify("Convertir", msg, 2.5, ok and THEME.good or THEME.bad)
		end)
	end)
	btn(S2, "Quitar spoof de todos", function()
		AVX.clear()
		LARP.uid, LARP.name = nil, nil
		notify("Convertir", "Spoofs limpiados", 2)
	end)
end


-- ░░ ESP ░░
do
	local E = AX.esp
	local S = L(AX.tEsp, "ESP · General")
	tgl(S, "Enable ESP", "esp_on", false, function(v) E.on = v end)
	tgl(S, "ESP RGB", "esp_rgb", false, function(v) E.rgb = v end)
	tgl(S, "Team check", "esp_team", false, function(v) E.teamCheck = v end)
	tgl(S, "Only alive", "esp_onlyalive", true, function(v) E.onlyAlive = v end)
	tgl(S, "Outline", "esp_outline", false, function(v) E.outline = v end)
	tgl(S, "Outline through walls", "esp_walls", true, function(v) E.hlWalls = v end)
	tgl(S, "Use team color", "esp_teamcolor", false, function(v) E.teamColor = v end)
	sld(S, "Max distance", "esp_maxdist", 100, 5000, E.maxDist, 0, function(v) E.maxDist = v end, "m")
	drp(S, "Name type", "esp_nametype", { "Visible", "Usuario" }, E.nameType, function(v) E.nameType = v end)

	sep(S, "Box")
	tgl(S, "Box", "esp_box", E.box, function(v) E.box = v end)
	drp(S, "Box style", "esp_boxstyle", { "Completa", "Esquinas" }, E.boxStyle, function(v) E.boxStyle = v end)
	col(S, "Box color", "esp_boxcol", E.boxColor, function(c) E.boxColor = c end)
	sld(S, "Box thickness", "esp_boxth", 1, 5, E.boxThick, 0, function(v) E.boxThick = v end)
	sld(S, "Box width", "esp_boxw", 0.3, 1, E.boxWidth, 2, function(v) E.boxWidth = v end)

	sep(S, "Name")
	tgl(S, "Name", "esp_name", E.name, function(v) E.name = v end)
	col(S, "Name color", "esp_namecol", E.nameColor, function(c) E.nameColor = c end)
	sld(S, "Name size", "esp_namesize", 8, 30, E.nameSize, 0, function(v) E.nameSize = v end)

	local R1 = R(AX.tEsp, "ESP · Extra")
	sep(R1, "Distance")
	tgl(R1, "Distance", "esp_dist", E.dist, function(v) E.dist = v end)
	col(R1, "Distance color", "esp_distcol", E.distColor, function(c) E.distColor = c end)
	sld(R1, "Distance size", "esp_distsize", 8, 30, E.distSize, 0, function(v) E.distSize = v end)

	sep(R1, "Health")
	tgl(R1, "Health bar", "esp_hp", E.hp, function(v) E.hp = v end)
	col(R1, "Full HP color", "esp_hpfull", E.hpFull, function(c) E.hpFull = c end)
	col(R1, "Low HP color", "esp_hplow", E.hpLow, function(c) E.hpLow = c end)
	sld(R1, "Bar width", "esp_hpw", 1, 8, E.hpWidth, 0, function(v) E.hpWidth = v end)

	sep(R1, "Tracers")
	tgl(R1, "Tracers", "esp_tracer", E.tracer, function(v) E.tracer = v end)
	drp(R1, "Tracer origin", "esp_tracerorigin", { "Abajo", "Centro", "Arriba" }, E.tracerOrigin, function(v) E.tracerOrigin = v end)
	col(R1, "Tracer color", "esp_tracercol", E.tracerColor, function(c) E.tracerColor = c end)
	sld(R1, "Tracer thickness", "esp_tracerth", 1, 5, E.tracerThick, 0, function(v) E.tracerThick = v end)

	sep(R1, "Highlight")
	tgl(R1, "Resaltado (Highlight)", "esp_hl", E.hl, function(v) E.hl = v end)
	col(R1, "Relleno", "esp_hlfill", E.hlFill, function(c) E.hlFill = c end)
	col(R1, "Contorno", "esp_hloutline", E.hlOutline, function(c) E.hlOutline = c end)
	sld(R1, "Transparencia del relleno", "esp_hlt", 0, 1, E.hlFillT, 2, function(v) E.hlFillT = v end)
	tgl(R1, "Ver a través de paredes", "esp_hlwalls", E.hlWalls, function(v) E.hlWalls = v end)

	sep(R1, "Vida (texto)")
	tgl(R1, "Texto de vida", "esp_hptext", false, function(v) E.hpText = v end)
	sld(R1, "Tamaño texto vida", "esp_hptextsize", 8, 28, E.hpTextSize, 0, function(v) E.hpTextSize = v end)

	sep(R1, "Esqueleto")
	tgl(R1, "Esqueleto", "esp_skel", false, function(v) E.skeleton = v end)
	col(R1, "Color esqueleto", "esp_skelcol", E.skelColor, function(c) E.skelColor = c end)
	sld(R1, "Grosor esqueleto", "esp_skelth", 1, 5, E.skelThick, 1, function(v) E.skelThick = v end)

	sep(R1, "Punto / flecha / caja 3D")
	tgl(R1, "Punto en la cabeza", "esp_headdot", false, function(v) E.headDot = v end)
	col(R1, "Color del punto", "esp_headdotcol", E.headDotColor, function(c) E.headDotColor = c end)
	sld(R1, "Tamaño del punto", "esp_headdotsize", 3, 20, E.headDotSize, 0, function(v) E.headDotSize = v end)
	tgl(R1, "Flecha sobre la cabeza", "esp_arrow", false, function(v) E.arrow = v end)
	col(R1, "Color de la flecha", "esp_arrowcol", E.arrowColor, function(c) E.arrowColor = c end)
	sld(R1, "Tamaño de la flecha", "esp_arrowsize", 8, 40, E.arrowSize, 0, function(v) E.arrowSize = v end)
	tgl(R1, "Caja 3D", "esp_box3d", false, function(v) E.box3d = v end)
	col(R1, "Color caja 3D", "esp_box3dcol", E.box3dColor, function(c) E.box3dColor = c end)
	sld(R1, "Grosor caja 3D", "esp_box3dth", 1, 4, E.box3dThick, 0, function(v) E.box3dThick = v end)
end


----------------------------------------------------------------
-- BLACKLIST LOCAL DE JUGADORES
-- Lista local (el cliente NO puede bloquear el matchmaking de Roblox).
-- Sirve para ignorar jugadores en ESP y guardar una lista personal.
----------------------------------------------------------------
local BL = {
	ids = {},           -- [userId] = displayName
	selectedLobby = nil,
	selectedBL = nil,
}
local BL_FILE = "ecogx/configs/blacklist.json"

local function blSave()
	if type(writefile) ~= "function" then return end
	local arr = {}
	for uid, name in pairs(BL.ids) do
		arr[#arr + 1] = { id = uid, name = name }
	end
	pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" then
			if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
		end
		writefile(BL_FILE, HttpService:JSONEncode(arr))
	end)
end
local function blLoad()
	if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
	pcall(function()
		if isfile(BL_FILE) then
			local data = HttpService:JSONDecode(readfile(BL_FILE))
			if type(data) == "table" then
				for _, e in ipairs(data) do
					if e.id then BL.ids[tonumber(e.id) or e.id] = e.name or tostring(e.id) end
				end
			end
		end
	end)
end
blLoad()

local function blIs(uid)
	return BL.ids[uid] ~= nil
end
local function blAdd(plr)
	if not plr or plr == player then return end
	BL.ids[plr.UserId] = plr.DisplayName ~= "" and plr.DisplayName or plr.Name
	blSave()
end
local function blRemove(uid)
	BL.ids[uid] = nil
	blSave()
end

-- ESP respeta blacklist (no dibuja a jugadores en la lista)
do
	local espRef = AX.esp
	if espRef then
		local oldOn -- wrap via teamCheck-style filter in update would need patch;
		-- patch: set a flag the ESP update already can use
		espRef.blacklist = BL.ids
	end
end


-- ░░ AJUSTES ░░
local floatBtn
do
	local S = L(tSet, "Interface & utilities")
	sep(S, "Interface")
	tgl(S, "Watermark bar", "ui_watermark", true, function(v)
		HUDS.mark = v
		pcall(function() Library:ToggleWatermark(false) end)
	end)
	tgl(S, "Move watermark (drag)", "ui_wm_move", false, function(v)
		pcall(function() if GENV.__EcoxWatermarkMove then GENV.__EcoxWatermarkMove(v) end end)
		if v then notify("Watermark", "Drag the bar to move it", 3) end
	end)
	S:Label({ Message = "Menu key" }):Keybind({
		Default = Enum.KeyCode.RightControl, UseMode = false, Flag = "key_menu",
		Callback = function(Key)
			if typeof(Key) == "EnumItem" then
				Library.UI.CloseBind = Key
			elseif type(Key) == "string" and Enum.KeyCode[Key] then
				Library.UI.CloseBind = Enum.KeyCode[Key]
			end
		end,
	})
	col(S, "Menu accent", "ui_accent", THEME.accent, function(c)
		Library:UpdateColor("Accent", c)
		Library:UpdateColor("SecondAccent", Color3.fromRGB(math.max(math.floor(c.R * 255) - 28, 0), math.max(math.floor(c.G * 255) - 28, 0), math.max(math.floor(c.B * 255) - 28, 0)))
		setAccent(c)
	end)
	tgl(S, "Floating button (mobile)", "ui_float", UserInputService.TouchEnabled, function(v) if floatBtn then floatBtn.Visible = v end end)

	sep(S, "Quick hotkeys")
	hk(S, "Toggle auras", "key_auras", function() return A.On end, function() Tg.auras:Set(not Tg.auras:Get()) end)
	hk(S, "Toggle fullbright", "key_fb", function() return WS.fb end, function() Tg.fullbright:Set(not Tg.fullbright:Get()) end)
	hk(S, "Toggle trail", "key_trail", function() return TR.on end, function() Tg.trail:Set(not Tg.trail:Get()) end)

	sep(S, "Utilities")
	tgl(S, "Anti AFK", "anti_afk", true, function(v) U.afk = v end)
	tgl(S, "Unlock FPS", "unlock_fps", false, function(v) U.fps = v; paintFps() end)
	sld(S, "FPS cap", "fps_cap", 30, 360, U.fpsCap, 0, function(v) U.fpsCap = v; paintFps() end)
	tgl(S, "Mute game sounds", "sound_hush", false, function(v) U.mute = v; paintMute() end)
	btn(S, "Rejoin", rejoin)
	btn(S, "Server hop", serverHop)
	btn(S, "Copy join link", copyJoin)
	btn(S, "Unload script", function()
		notify("Ecox", "Descargando...", 1.5)
		task.delay(0.4, function() if GENV.__Ecox then GENV.__Ecox.Unload() end end)
	end)

	-- Configuraciones
	local S2 = R(tSet, "Configs")
	local cfgList = S2:List({ Flag = "x_cfg_list", Size = 90 })
	local cfgName = txt(S2, "Nombre", "x_cfg_name", "default")
	local listed = {}

	local function serialize()
		-- Prefer library encoder (handles colors/keybinds)
		local okLib, encoded = pcall(function() return Library:GetConfig() end)
		if okLib and type(encoded) == "string" and #encoded > 2 then
			local okDec, decoded = pcall(function() return HttpService:JSONDecode(encoded) end)
			if okDec and type(decoded) == "table" then
				if Tg.eco and Tg.eco.box then decoded.cross_eco_text = Tg.eco.box:Get() end
				return decoded
			end
		end
		local out = {}
		for name, f in pairs(Library.Flags) do
			if type(name) == "string" and not name:find("^x_") and not name:find("^UnknownFlag") and not name:find("^bl_") and type(f) == "table" and f.Get and f.Set then
				local ok, v = pcall(f.Get, f)
				if ok and v ~= nil then
					if type(v) == "table" and typeof(v.Color) == "Color3" then
						local h, s, vv = v.Color:ToHSV()
						out[name] = { h, s, vv, v.Transparency or 0 }
					elseif type(v) == "string" or type(v) == "number" or type(v) == "boolean" then
						out[name] = v
					end
				end
			end
		end
		if Tg.eco and Tg.eco.box then out.cross_eco_text = Tg.eco.box:Get() end
		return out
	end
	local function applyConfig(data)
		if type(data) ~= "table" then return end
		if type(data.cross_eco_text) == "string" and Tg.eco and Tg.eco.box then
			pcall(function() Tg.eco.box.Object.Text = data.cross_eco_text:sub(1, 40) end)
		end
		-- Library loader
		pcall(function()
			Library:LoadConfig(HttpService:JSONEncode(data))
		end)
		if data.world_preset and Library.Flags.world_preset then pcall(Library.Flags.world_preset.Set, Library.Flags.world_preset, data.world_preset) end
		for name, v in pairs(data) do
			local f = Library.Flags[name]
			if f and f.Set and name ~= "world_preset" and name ~= "cross_eco_text" then
				pcall(f.Set, f, v)
			end
		end
	end
	GENV.__EcoxApplyConfig = applyConfig

	local function listConfigs()
		local names = {}
		ensureConfigDirs()
		if type(listfiles) == "function" then
			local ok, files = pcall(listfiles, CONFIG_DIR)
			if ok and type(files) == "table" then
				for _, p in ipairs(files) do
					local n = tostring(p):gsub("\\", "/"):match("([^/]+)%.json$")
					if n and n ~= "auto" and n ~= "blacklist" and not n:match("^cos_") then
						names[#names + 1] = n
					end
				end
			end
		end
		table.sort(names)
		return names
	end
	local function refreshList()
		for _, n in ipairs(listed) do pcall(function() cfgList:RemoveValue(n) end) end
		listed = {}
		for _, n in ipairs(listConfigs()) do
			pcall(function() cfgList:AddValue(n) end)
			listed[#listed + 1] = n
		end
	end
	refreshList()
	local function cleanName()
		local n = (cfgName:Get() or ""):gsub("[^%w_%-]", "")
		if n == "" then n = cfgList:Get() or "" end
		return n
	end
	btn(S2, "Save", function()
		if not hasFS() then notify("Config", "Tu executor no soporta writefile/readfile.", 3, THEME.bad) return end
		local n = cleanName()
		if n == "" then notify("Config", "Pon un nombre válido", 2, THEME.bad) return end
		ensureConfigDirs()
		local path = CONFIG_DIR .. "/" .. n .. ".json"
		local ok, err = pcall(function()
			writefile(path, HttpService:JSONEncode(serialize()))
		end)
		refreshList()
		if ok then notify("Config guardada", path, 2.5, THEME.good)
		else notify("Config", "Error al guardar: " .. tostring(err), 3, THEME.bad) end
	end)
	btn(S2, "Load", function()
		if not hasFS() then notify("Config", "Sin FS", 2, THEME.bad) return end
		local n = cleanName()
		local path = CONFIG_DIR .. "/" .. n .. ".json"
		if n == "" or not isfile(path) then notify("Config", "No existe: " .. tostring(path), 3, THEME.bad) return end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
		if ok and type(data) == "table" then
			applyConfig(data)
			notify("Config cargada", n, 2.5, THEME.good)
		else
			notify("Config", "Archivo dañado.", 3, THEME.bad)
		end
	end)
	btn(S2, "Delete", function()
		if not hasFS() or type(delfile) ~= "function" then return end
		local n = cleanName()
		local path = CONFIG_DIR .. "/" .. n .. ".json"
		if n ~= "" and isfile(path) then delfile(path); refreshList(); notify("Config eliminada", n, 2.5) end
	end)
	btn(S2, "Move watermark", function()
		local cur = GENV.__EcoxWmMoveState and true or false
		cur = not cur
		GENV.__EcoxWmMoveState = cur
		pcall(function() if GENV.__EcoxWatermarkMove then GENV.__EcoxWatermarkMove(cur) end end)
		notify("Watermark", cur and "Drag mode ON — arrastra la barra" or "Drag mode OFF", 2.5)
	end)
	btn(S2, "Save as autoload", function()
		if not hasFS() then return end
		ensureConfigDirs()
		local ok, err = pcall(function()
			writefile(CONFIG_DIR .. "/auto.json", HttpService:JSONEncode(serialize()))
		end)
		if ok then notify("Auto-carga", "ecogx/configs/auto.json", 3, THEME.good)
		else notify("Config", tostring(err), 3, THEME.bad) end
	end)
	btn(S2, "Refresh list", refreshList)
	S2:Label({ Message = "Path: ecogx/configs/*.json" })

	----------------------------------------------------------------
	-- Blacklist (mismo recuadro Configuraciones) con avatar + nombre
	----------------------------------------------------------------
sep(S2, "Player blacklist")
	S2:Label({ Message = "Local only. Avatar + name. Optional auto-hop." })
	S2:Label({ Message = "Cannot block Roblox matchmaking; can hop if a BL player is present." })

	local blAutoHop = false
	tgl(S2, "Auto hop if BL player", "bl_autohop", false, function(v) blAutoHop = v end)

	-- Preview del seleccionado (avatar grande)
	local previewHolder = S2:Label({ Message = "Seleccionado: nadie" })
	local previewImg
	pcall(function()
		local holder = (S2.Elements and S2.Elements.ContentHolder)
		if not holder then return end
		local box = Instance.new("Frame")
		box.Name = "BLPreview"
		box.Size = UDim2.new(1, -4, 0, 52)
		box.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		box.BorderSizePixel = 0
		box.Parent = holder
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromOffset(44, 44)
		img.Position = UDim2.fromOffset(4, 4)
		img.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
		img.BorderSizePixel = 0
		img.Image = ""
		img.Parent = box
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = img
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(56, 0)
		t.Size = UDim2.new(1, -60, 1, 0)
		t.Font = Enum.Font.GothamMedium
		t.TextSize = 13
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = Color3.fromRGB(220, 220, 220)
		t.Text = "Seleccionado: nadie"
		t.Parent = box
		previewImg = { box = box, img = img, text = t }
	end)

	local lobbyList = S2:List({ Flag = "bl_lobby_list", Size = 120 })
	local blList = S2:List({ Flag = "bl_saved_list", Size = 90 })
	local lobbyMap, blMap = {}, {}
	local selectedLobby, selectedBL = nil, nil

	local function setPreview(uid, label)
		if previewImg then
			if uid then
				previewImg.img.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", uid)
				previewImg.text.Text = label or tostring(uid)
			else
				previewImg.img.Image = ""
				previewImg.text.Text = "Seleccionado: nadie"
			end
		end
		pcall(function()
			if previewHolder and previewHolder.Set then previewHolder:Set(label or "Seleccionado: nadie") end
		end)
	end

	local function refreshLobby()
		for label in pairs(lobbyMap) do pcall(function() lobbyList:RemoveValue(label) end) end
		lobbyMap = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local tag = blIs(p.UserId) and " [BL]" or ""
				local label = string.format("%s (@%s)%s", p.DisplayName ~= "" and p.DisplayName or p.Name, p.Name, tag)
				if lobbyMap[label] then label = label .. " #" .. p.UserId end
				lobbyMap[label] = p
				pcall(function() lobbyList:AddValue(label) end)
			end
		end
	end
	local function refreshBL()
		for label in pairs(blMap) do pcall(function() blList:RemoveValue(label) end) end
		blMap = {}
		for uid, name in pairs(BL.ids) do
			local label = string.format("%s (%d)", name, uid)
			blMap[label] = uid
			pcall(function() blList:AddValue(label) end)
		end
	end
	refreshLobby()
	refreshBL()

	-- click selection via list Get polling is weak; use buttons after select
	btn(S2, "Use server selection", function()
		local sel = lobbyList:Get()
		local p = sel and lobbyMap[sel]
		if not p then notify("Blacklist", "Elige un nombre en la lista del servidor", 3, THEME.bad) return end
		selectedLobby = p
		setPreview(p.UserId, string.format("%s (@%s)", p.DisplayName, p.Name))
	end)
	btn(S2, "Blacklist selected", function()
		local p = selectedLobby
		if not p then
			local sel = lobbyList:Get()
			p = sel and lobbyMap[sel]
		end
		if not p then notify("Blacklist", "Selecciona alguien del servidor", 3, THEME.bad) return end
		blAdd(p)
		refreshLobby(); refreshBL()
		setPreview(p.UserId, p.Name .. " [BL]")
		notify("Blacklist", p.Name .. " añadido", 2.5, THEME.good)
	end)
	btn(S2, "Remove from blacklist", function()
		local uid = selectedBL
		if not uid then
			local sel = blList:Get()
			uid = sel and blMap[sel]
		end
		if not uid then notify("Blacklist", "Elige alguien de la blacklist", 3, THEME.bad) return end
		local name = BL.ids[uid] or tostring(uid)
		blRemove(uid)
		refreshLobby(); refreshBL()
		setPreview(nil)
		notify("Blacklist", name .. " eliminado", 2.5)
	end)
	btn(S2, "Preview blacklist pick", function()
		local sel = blList:Get()
		local uid = sel and blMap[sel]
		if not uid then notify("Blacklist", "Elige de la lista BL", 2, THEME.bad) return end
		selectedBL = uid
		setPreview(uid, BL.ids[uid] or tostring(uid))
	end)
	btn(S2, "Refresh lists", function()
		refreshLobby(); refreshBL()
		notify("Blacklist", "Listas actualizadas", 2)
	end)

	-- Matchmaking helper: hop if BL player is present / joins
	local function checkBLHop(reasonPlayer)
		if not blAutoHop then return end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and BL.ids[p.UserId] then
				notify("Blacklist", "Jugador en BL detectado: " .. p.Name .. " → Server Hop", 3, THEME.bad)
				task.defer(serverHop)
				return
			end
		end
	end
	connect(Players.PlayerAdded, function(p)
		task.defer(refreshLobby)
		if BL.ids[p.UserId] then
			notify("Blacklist", p.Name .. " (en BL) entró al server", 3, THEME.bad)
			checkBLHop(p)
		end
	end)
	connect(Players.PlayerRemoving, function() task.defer(refreshLobby) end)
	task.defer(checkBLHop)

end
-- botón flotante para abrir/ocultar el menú-- botón flotante para abrir/ocultar el menú (móvil)
floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.fromOffset(44, 44)
floatBtn.Position = UDim2.new(0, 10, 0.5, -22)
floatBtn.BackgroundColor3 = THEME.bar
floatBtn.Text = "✦"
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 22
floatBtn.TextColor3 = THEME.accent
floatBtn.AutoButtonColor = false
floatBtn.Visible = UserInputService.TouchEnabled
floatBtn.Parent = gui
corner(floatBtn, 22)
local floatStroke = stroke(floatBtn, THEME.accent, 1.5)
onAccent(function() floatStroke.Color = THEME.accent; floatBtn.TextColor3 = THEME.accent end)
floatBtn.Activated:Connect(function() if Window.ToggleMenu then Window:ToggleMenu() end end)

Library:Init()

----------------------------------------------------------------
-- BUCLE PRINCIPAL
----------------------------------------------------------------
local __ecoxAuraPaintAcc = 0
connect(RunService.RenderStepped, function(dt)
	huePhase = huePhase + (dt * (A.RGBSpeed or 1) * 0.15)
	dt = math.clamp(dt or 0.016, 0, 0.1)

	if (WS.grade.rgb or WS.air.rgb) and (WS.grade.on or WS.air.on) then
		pcall(paintWorld)
	end

	-- throttle aura paint (RGB every ~0.08s; dirty once)
	__ecoxAuraPaintAcc = __ecoxAuraPaintAcc + dt
	if (A.RGB and __ecoxAuraPaintAcc >= 0.08) or colorDirty then
		__ecoxAuraPaintAcc = 0
		pcall(function()
			if AuraEngine and AuraEngine.IsLoaded and AuraEngine.IsLoaded() then
				applyAngelVisuals(AuraEngine.GetInstances())
			end
		end)
	end
	if (A.RGB or colorDirty) and #records > 0 then
		local seq = ColorSequence.new(currentColor())
		local override = A.RGB or A.Tint
		for _, r in ipairs(records) do
			if r.emitter and r.emitter.Parent then
				if (not r.fixed) or override then r.emitter.Color = seq else r.emitter.Color = r.color end
			end
		end
		colorDirty = false
	end

	local now = os.clock()
	for _, fn in ipairs(frameTasks) do
		local ok, err = pcall(fn, dt, now)
		if not ok and not GENV.__EcoxWarned then
			GENV.__EcoxWarned = true
		end
	end
end)

----------------------------------------------------------------
-- PERSONAJES Y JUGADORES
----------------------------------------------------------------
local function onCharacter(p, char)
	task.spawn(hookCircles, p, char)
	task.spawn(function()
		char:WaitForChild("HumanoidRootPart", 10)
		if ALIVE then buildTrail(p) end
	end)
	if p == player then
		rebuildAuras()
		task.spawn(function()
			char:WaitForChild("Head", 10)
			task.wait(0.6)
			if not ALIVE then return end
			buildHat()
			buildRunes()
			pcall(paintCharacter)
		end)
	end
end
local function hookPlayer(p)
	connect(p.CharacterAdded, function(c) onCharacter(p, c) end)
	connect(p.CharacterRemoving, function()
		clearTrail(p)
		if p == player then
			clearAuras()
			removeHat(); highlight = nil; table.clear(hidden); table.clear(matStore)
		end
	end)
	if p.Character then task.spawn(onCharacter, p, p.Character) end
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
connect(Players.PlayerAdded, hookPlayer)
connect(Players.PlayerRemoving, clearTrail)


----------------------------------------------------------------
-- EcoGX watermark bar (bottom style like Yokaisense screenshot)
----------------------------------------------------------------
do
	local wm = Instance.new("Frame")
	wm.Name = "EcoGXWatermark"
	wm.AnchorPoint = Vector2.new(0.5, 1)
	wm.Position = UDim2.new(0.5, 0, 1, -8)
	wm.Size = UDim2.fromOffset(520, 28)
	wm.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
	wm.BorderSizePixel = 0
	wm.ZIndex = 50
	wm.Parent = hud
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = wm
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(40, 40, 48)
	stroke.Thickness = 1
	stroke.Parent = wm
	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(1, 0, 0, 2)
	accent.BackgroundColor3 = THEME.accent
	accent.BorderSizePixel = 0
	accent.Parent = wm
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 200, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 180)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 220, 80)),
	})
	grad.Parent = accent
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -12, 1, -2)
	label.Position = UDim2.fromOffset(6, 2)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextColor3 = Color3.fromRGB(255, 70, 70)
	label.Text = "EcoGX | ... | -- FPS | -- | --ms"
	label.ZIndex = 51
	label.Parent = wm
	local wmOn = false -- disabled: EcoxWatermark is the only bar
	local fpsAcc, fpsFrames, fpsVal = 0, 0, 0
	everyFrame(function(dt)
		fpsAcc = fpsAcc + (dt)
		fpsFrames = fpsFrames + (1)
		if fpsAcc >= 0.5 then
			fpsVal = math.floor(fpsFrames / fpsAcc + 0.5)
			fpsAcc, fpsFrames = 0, 0
		end
		if not wmOn then wm.Visible = false return end
		wm.Visible = true
		local uname = player.DisplayName ~= "" and player.DisplayName or player.Name
		local pingMs = "--"
		pcall(function()
			local item = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
			if item then pingMs = tostring(math.floor(item:GetValue())) end
		end)
		label.Text = string.format("EcoGX | %s | %d FPS | %s | %sms", uname, fpsVal, os.date("%H:%M:%S"), pingMs)
		-- autosize
		local w = math.clamp(#label.Text * 7.2 + 24, 280, 700)
		wm.Size = UDim2.fromOffset(w, 28)
	end)
	onAccent(function()
		accent.BackgroundColor3 = THEME.accent
	end)
	-- expose toggle
	GENV.__EcoxWatermark = function(v) wmOn = v and true or false end
end


----------------------------------------------------------------
-- SELF FX: jump circle, local butterfly particles (Salad-style)
----------------------------------------------------------------
do
	local FX = {
		jumpCircle = false,
		jumpColor = Color3.fromRGB(255, 120, 200),
		butterflySelf = false,
		butterflyN = 8,
		butterflyColor = Color3.fromRGB(255, 150, 220),
	}
	AX.selfFX = FX
	local folder
	local function ensureFolder()
		if folder and folder.Parent then return folder end
		folder = Instance.new("Folder")
		folder.Name = "EcoGX_SelfFX"
		folder.Parent = workspace.CurrentCamera or workspace
		return folder
	end
	local function ringAt(pos, col)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = col
		p.Transparency = 0.35
		p.Size = Vector3.new(0.2, 0.05, 0.2)
		p.CFrame = CFrame.new(pos)
		p.Parent = ensureFolder()
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		task.spawn(function()
			for i = 1, 18 do
				local t = i / 18
				p.Size = Vector3.new(0.2 + t * 6, 0.05, 0.2 + t * 6)
				p.Transparency = 0.35 + t * 0.65
				task.wait(0.03)
			end
			p:Destroy()
		end)
	end
	local function attachButterflies(char)
		if not FX.butterflySelf then return end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local att = Instance.new("Attachment")
		att.Name = "EcoGX_BF"
		att.Parent = hrp
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxassetid://241650934" -- soft spark
		pe.Rate = FX.butterflyN
		pe.Lifetime = NumberRange.new(1.2, 2)
		pe.Speed = NumberRange.new(0.5, 1.5)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Size = NumberSequence.new(0.35, 0.1)
		pe.Transparency = NumberSequence.new(0.2, 1)
		pe.Color = ColorSequence.new(FX.butterflyColor)
		pe.LightEmission = 0.6
		pe.Parent = att
		return att
	end
	local bfAtt
	local function onChar(char)
		if bfAtt then pcall(function() bfAtt:Destroy() end) bfAtt = nil end
		local hum = char:WaitForChild("Humanoid", 8)
		if not hum then return end
		connect(hum.StateChanged, function(_, new)
			if FX.jumpCircle and new == Enum.HumanoidStateType.Jumping then
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then ringAt(hrp.Position - Vector3.new(0, 2.5, 0), FX.jumpColor) end
			end
		end)
		if FX.butterflySelf then bfAtt = attachButterflies(char) end
	end
	if player.Character then task.spawn(onChar, player.Character) end
	connect(player.CharacterAdded, function(c) task.spawn(onChar, c) end)
	function FX.refresh()
		if player.Character then task.spawn(onChar, player.Character) end
	end
	onUnload(function()
		if folder then pcall(function() folder:Destroy() end) end
		if bfAtt then pcall(function() bfAtt:Destroy() end) end
	end)
end

----------------------------------------------------------------
-- DESCARGA
----------------------------------------------------------------
local function unload()
	if not ALIVE then return end
	ALIVE = false
	for _, fn in ipairs(unloaders) do pcall(fn) end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() LIBREF:Unload() end)
	GENV.__Ecox = nil
	GENV.__EcoxWarned = nil
end
GENV.__Ecox = { Unload = unload }

ready = true
Window:SetTab(1)
pcall(function()
	-- force layout refresh so sections get real height
	task.defer(function()
		task.wait()
		if Window.SetTab then Window:SetTab(1) end
	end)
end)

-- auto-carga
if hasFS() then
	pcall(function()
		ensureConfigDirs()
		local path = CONFIG_DIR .. "/auto.json"
		if isfile(path) then
			local data = HttpService:JSONDecode(readfile(path))
			if type(data) == "table" and GENV.__EcoxApplyConfig then GENV.__EcoxApplyConfig(data) end
		end
	end)
end

if getgenv().ECOGX then
	pcall(function()
		-- Visual suite is the main menu (video style). Ecox panel stays available on RightControl.
		if Library.UI and Library.UI.Open then
			-- leave closed
		end
	end)
	notify("EcoGX", "Visuals menu loaded · Ecox combat: RightControl", 5)
else
	notify("EcoGX", "Menu: RightControl", 4)
end
--[[ ECOGX_MENU_PATCH ]]

end

print("[EcoGX] calling EcoxMain...")
getgenv().EcoxMain = EcoxMain
local ok, err = pcall(EcoxMain)
if not ok then
	pcall(function() getgenv().__EcoxRunning = false end)
	warn("[EcoGX] load error: " .. tostring(err))
	print("[EcoGX] load error: " .. tostring(err))
else
	print("[EcoGX] loaded OK")
end
