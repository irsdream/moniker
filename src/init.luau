--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const TextService = game:GetService("TextService")

const types = require("@self/types")

const ATTRIBUTE = "nametag"
const RENDER_STEP = "nametag"
const DEFAULT_TAG = "default"
const DEFAULT_FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
const SHOW_RANGE = 100
const HIDE_RANGE = 110
const REFRESH_INTERVAL = 0.1
const PIXELS_PER_STUD = 100
const TEXT_SIZE = 60
const HEAD_GAP = 1.25

type Showing = {
	head: BasePart,
	tag_name: string,
	height: number,
	view: types.View?,
	step: types.Step?,
}

const tags = script:WaitForChild("tags")
const showings: { [Player]: Showing } = {}

const function find_head(player: Player): BasePart?
	const character = player.Character
	const head = character and (character:FindFirstChild("Head") or character.PrimaryPart)
	return if head and head:IsA("BasePart") and head:IsDescendantOf(workspace) then head else nil
end

const function find_tag_name(player: Player): string
	const name = player:GetAttribute(ATTRIBUTE)
	return if type(name) == "string" and tags:FindFirstChild(name) then name else DEFAULT_TAG
end

const function hide_roblox_name(player: Player)
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	
	if not humanoid then
		return
	end
	
	if player == Players.LocalPlayer then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	else
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
		humanoid.NameDisplayDistance = 0
	end
end

const function add_gradient(parent: Instance, gradient: types.Gradient)
	const instance = Instance.new("UIGradient")
	instance.Color = gradient.color
	instance.Rotation = gradient.rotation or 0
	instance.Offset = gradient.offset or Vector2.zero
	instance.Transparency = gradient.transparency or NumberSequence.new(0)
	instance.Parent = parent
end

const function add_stroke(parent: Instance, stroke: types.Stroke)
	const instance = Instance.new("UIStroke")
	instance.Color = stroke.color
	instance.Thickness = stroke.thickness
	instance.Transparency = stroke.transparency or 0
	instance.LineJoinMode = stroke.line_join_mode or Enum.LineJoinMode.Round
	if stroke.gradient then
		add_gradient(instance, stroke.gradient)
	end
	instance.Parent = parent
end

const function split_graphemes(text: string): { string }
	const letters: { string } = {}
	for first, last in utf8.graphemes(text) do
		table.insert(letters, string.sub(text, first, last))
	end
	return letters
end

const function copy_particles(folder: Instance, part: Part)
	for _, child in folder:GetChildren() do
		const copy = child:Clone()
		if copy:IsA("Attachment") then
			copy.Parent = part
		elseif copy:IsA("BasePart") then
			copy.Anchored = false
			copy.Massless = true
			copy.CanCollide = false
			copy.CanQuery = false
			copy.CanTouch = false
			const weld = Instance.new("Weld")
			weld.Part0 = part
			weld.Part1 = copy
			weld.C0 = copy.CFrame
			weld.Parent = copy
			copy.Parent = part
		end
	end
end

const function build_view(tag: types.Tag, module: Instance, pieces: { string }, edges: { number }, height: number): types.View
	const width = edges[#edges]
	
	const part = Instance.new("Part")
	part.Name = "nametag"
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = Vector3.new(width / PIXELS_PER_STUD, height / PIXELS_PER_STUD, 0.05)
	
	const gui = Instance.new("SurfaceGui")
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.ClipsDescendants = false
	gui.LightInfluence = 0
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = part
	
	const text_frame = Instance.new("Frame")
	text_frame.Name = "text_frame"
	text_frame.BackgroundTransparency = 1
	text_frame.Size = UDim2.fromScale(1, 1)
	text_frame.Parent = gui
	
	const backdrop = module:FindFirstChild("backdrop")
	if backdrop then
		for _, child in backdrop:GetChildren() do
			child:Clone().Parent = text_frame
		end
	end
	
	const labels: { TextLabel } = {}
	const positions: { UDim2 } = {}
	for index, piece in pieces do
		const left, right = edges[index], edges[index + 1]
		const label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.new(0, (left + right) / 2, 0.5, 0)
		label.Size = UDim2.new(0, right - left, 1, 0)
		label.Text = piece
		label.TextSize = TEXT_SIZE
		label.TextColor3 = tag.text_color
		label.FontFace = tag.font or DEFAULT_FONT
		if tag.gradient then
			add_gradient(label, tag.gradient)
		end
		if tag.stroke then
			add_stroke(label, tag.stroke)
		end
		label.Parent = text_frame
		labels[index] = label
		positions[index] = label.Position
	end
	
	const particles = module:FindFirstChild("particles")
	if particles then
		copy_particles(particles, part)
	end
	
	return { part = part, text_frame = text_frame, labels = labels, positions = positions, text_size = TEXT_SIZE }
end

const function place(showing: Showing, part: Part, camera: Camera)
	const head = showing.head
	const position = head.Position + Vector3.yAxis * (head.Size.Y / 2 + showing.height)
	part.CFrame = CFrame.new(position) * camera.CFrame.Rotation * CFrame.Angles(0, math.pi, 0)
end

const function build(player: Player, showing: Showing, tag_name: string)
	const module = tags:FindFirstChild(tag_name) :: Instance
	const tag = (require :: any)(module) :: types.Tag
	
	const pieces = if tag.split_letters then split_graphemes(player.DisplayName) else { player.DisplayName }
	const params = Instance.new("GetTextBoundsParams")
	params.Font = tag.font or DEFAULT_FONT
	params.Size = TEXT_SIZE
	const edges: { number } = { 0 }
	local height = 0
	for index in pieces do
		params.Text = table.concat(pieces, "", 1, index)
		const bounds = TextService:GetTextBoundsAsync(params)
		edges[index + 1] = bounds.X
		height = bounds.Y
	end
	
	if showings[player] ~= showing then
		return
	end
	
	const view = build_view(tag, module, pieces, edges, height)
	showing.view = view
	showing.height = HEAD_GAP + (tag.height_offset or 0)
	place(showing, view.part, workspace.CurrentCamera :: Camera)
	view.part.Parent = workspace
	if tag.animate then
		showing.step = tag.animate(view)
	end
end

const function clear(showing: Showing)
	if showing.view then
		showing.view.part:Destroy()
	end
	showing.view = nil
	showing.step = nil
end

const function hide(player: Player)
	const showing = showings[player]
	showings[player] = nil
	clear(showing)
end

const function show(player: Player, head: BasePart)
	const showing: Showing = { head = head, tag_name = find_tag_name(player), height = 0 }
	showings[player] = showing
	for _, tag_name in { showing.tag_name, DEFAULT_TAG } do
		const ok, message = pcall(build, player, showing, tag_name)
		if ok then
			return
		end
		warn(`[nametags]: "{tag_name}" could not be shown: {message}`)
		clear(showing)
	end
end

const function refresh()
	const local_head = find_head(Players.LocalPlayer :: Player)
	const origin = if local_head then local_head.Position else (workspace.CurrentCamera :: Camera).CFrame.Position
	
	for player, showing in showings do
		if 
			find_head(player) ~= showing.head
			or find_tag_name(player) ~= showing.tag_name
			or (showing.head.Position - origin).Magnitude > HIDE_RANGE
		then
			hide(player)
		end
	end
	
	for _, player in Players:GetPlayers() do
		hide_roblox_name(player)
		const head = find_head(player)
		if head and not showings[player] and (head.Position - origin).Magnitude <= SHOW_RANGE then
			task.spawn(show, player, head)
		end
	end
end

const function render(dt: number)
	for _, showing in showings do
		const view, step = showing.view, showing.step
		if not view then
			continue
		end
		place(showing, view.part, workspace.CurrentCamera :: Camera)
		if step then
			const ok, message = pcall(step, dt)
			if not ok then
				showing.step = nil
				warn(`[nametags]: "{showing.tag_name}" stopped animation: {message}`)
			end
		end
	end
end

const function start()
	RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, render)
	task.spawn(function()
		while true do
			refresh()
			task.wait(REFRESH_INTERVAL)
		end
	end)
end

return { start = start }
