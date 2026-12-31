# moniker
animated 2d and 3d nametags for roblox!

<img width="480" height="270" alt="koi" src="https://github.com/user-attachments/assets/5a291269-314d-4a94-836d-80d5f3ac6e33" />

<img width="480" height="270" alt="seasons" src="https://github.com/user-attachments/assets/fba33ad3-8d69-408c-9a9a-f7617044b65f" />

above are two example nametags made with moniker, they are an example of what is possible, but are not included

every player gets their name above their head, and each player can wear a different tag (if you so please). roblox's default nametag gets hidden automatically

# setup
**1.** put `moniker` in ReplicatedStorage

**2.** add a LocalScript to StarterPlayerScripts:
```lua
require("@game/ReplicatedStorage/moniker").start()
```
**3.** pick tags from a server script:
```lua
const Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	player:SetAttribute("nametag", "example")
end)
```
that's it. change the attribute whenever you want and the tag changes instantly. set it to `"none"` for no nametag at all

moniker includes two tags:
* `default`: plain white text with an outline. anyone without a tag gets this
* `example`: letters that bob in a wave

# custom text
set `nametag_text` to show something other than the player's name:
```lua
player:SetAttribute("nametag_text", "the chosen one")
```
clear it to go back to their name

**if players can type the text themselves, filter it first.** moniker shows exactly what you give it, and roblox requires filtering. use `TextService:FilterStringAsync()` on the server, roblox's [text filtering guide](https://create.roblox.com/docs/ui/text-filtering) shows how

# npcs
give any Model the tag `nametag` (in the Tags section of its properties, or with `model:AddTag("nametag")`) and it gets a nametag too. it uses the same attributes as players, set on the model:
```lua
model:AddTag("nametag")
model:SetAttribute("nametag", "example")
model:SetAttribute("nametag_text", "shopkeeper")
```
* without `nametag_text`, it shows the model's name
* the nametag sits above the part named `Head`. if there isn't one, the model needs a PrimaryPart
* if it has a Humanoid, roblox's own name gets hidden. it stays hidden if you remove the tag later
* a player's character never gets a second nametag, even if you tag it

# make your own
add a ModuleScript to `moniker/tags`. its name is the tag's name:
```lua
const types = require("../types")

const tag: types.Tag = {
	text_color = Color3.fromRGB(255, 220, 120),
}

return tag
```
you can sort tags into folders inside `moniker/tags`, as deep as you like. the attribute is still just the tag's name, without the folder, so give every tag a different name. inside a folder, get the types with `require("@game/ReplicatedStorage/moniker/types")` instead

only `text_color` is required. you can also add:
* `font`, `gradient` and `stroke` to style the text
* `split_letters` to move each letter on its own
* `height_offset` to raise the tag further above a player's head
* `animate` to make it move

want pictures or particles? put them in folders named `backdrop` and `particles` inside your tag

open `example` to see how a simple animation works, or copy it to start your own

every option is explained in the [api](#api)

# api
everything a tag can use. a `?` after a type means you can leave it out

## moniker
| | |
| --- | --- |
| `moniker.start()` | shows every nametag. call it once, from a client script |
| `nametag` attribute | goes on a player or npc. a string, the name of a ModuleScript in `moniker/tags` or a folder inside it. `"none"` shows nothing |
| `nametag_text` attribute | goes on a player or npc. a string to show instead of their name. leave it out or empty to show the name |
| `nametag` tag | goes on a Model to give it a nametag, see [npcs](#npcs) |

* set attributes on the server so everyone sees them. if you set one on the client, only that player sees the change
* names are case sensitive. if there's no tag with that name, `default` is used. don't name your own tag `none`
* if a tag breaks, the reason shows in the output, starting with `[moniker]`

## tag
this is what your ModuleScript returns

| field | type | what it does |
| --- | --- | --- |
| `text_color` | `Color3` | the color of the name |
| `font` | `Font?` | the font. builder sans bold if left out |
| `gradient` | `Gradient?` | a gradient over the text, see [gradient](#gradient) |
| `stroke` | `Stroke?` | an outline around the text, see [stroke](#stroke)
| `split_letters` | `boolean?` | gives every letter its own TextLabel, so they can move separately. off if left out |
| `height_offset` | `number?` | how many studs to raise the tag. negative numbers lower it. 0 if left out
| `animate` | `((view: View) -> Step?)?` | makes the tag move, see [animate](#animate)
| `id`, `name`, `description`, `rarity` | `string?` | moniker doesn't use these. they're there for your own menus, shops, etc |

`font` takes a `Font`, not an `Enum.Font`. use `Font.fromEnum(Enum.Font.FredokaOne)` to turn one into the other

## gradient
| field | type | what it does |
| --- | --- | --- |
| `color` | `ColorSequence` | the colors |
| `rotation` | `number?` | the angle in degrees. 0 is left to right, 90 is top to bottom. 0 if left out |
| `offset` | `Vector2?` | slides the gradient. 1 is the full width or height. no offset if left out
| `transparency` | `NumberSequence?` | fades the text. fully visible if left out |

* the gradient gets multiplied by `text_color`, so use white text if you want its exact color
* with `split_letters` on, every letter gets the whole gradient instead of sharing one

## stroke
| field | type | what it does |
| --- | --- | --- |
| `color` | `Color3` | the color of the outline |
| `thickness` | `number` | how thick it is, in pixels |
| `transparency` | `number?` | 0 is solid, 1 is invisible. 0 if left out |
| `line_join_mode` | `Enum.LineJoinMode?` | the shape of the corners. round if left out |
| `gradient` | `Gradient?` | a gradient for the outline. works the same as the text one

## animate
`animate` runs once when the tag appears, so set things up there. return a function and it runs every frame while the tag is on screen

```lua
const function animate(view: types.View): types.Step
	-- runs once
	local time = 0
	
	return function(dt: number)
		-- runs every frame. dt is the seconds since the last one
		time += dt
		for index, label in view.labels do
			label.Rotation = math.sin(time * 3 + index) * 8
		end
	end
end
```

* the animation pauses while the tag is off screen and continues where it left off
* the tag is destroyed when it goes out of range, its text or tag changes, or the player respawns. it's built again when it comes back, so `animate` runs again too
* anything you put inside `view.part` gets cleaned up for you. if you make something outside of it, clean it up when the tag goes away: `view.part.Destroying:Connect(function() thing:Destroy() end)`
* don't use `task.wait()` or anything else that waits in the every frame function
* everyone wearing a tag shares its ModuleScript, so keep things like `time` inside `animate`, not at the top of the script
* if you only need the setup, don't return anything

## view
what `animate` gets

| field | type | what it is |
| --- | --- | --- |
| `labels` | `{ TextLabel }` | the text. one label, or one for each letter with `split_letters` |
| `positions` | `{ UDim2 }` | where each label normally sits, in the same order as `labels` |
| `text_size` | `number` | the text size in pixels |
| `text_frame` | `Frame` | the frame the labels are in. it's the size of the text |
| `part` | `Part` | the invisible part the tag is drawn on |

* to move a label, add to its spot in `positions`: `label.Position = view.positions[index] + UDim2.fromOffset(0, 10)`
* the gradient is a UIGradient inside the label, and the outline is a UIStroke
* moniker moves `part` every frame so it stays above the head and faces the camera. don't move it yourself, use `height_offset` or weld things to it
* 100 pixels is 1 stud
* `part` has a number attribute called `top`: how many studs it is from the middle of the name to the highest thing the tag draws. use it to put other things above the nametag. it starts as half the height of the text, so if your tag draws higher than that, set it in `animate`: `view.part:SetAttribute("top", 1.5)`

## pictures and particles
put these folders inside your tags ModuleScript. both are optional

**`backdrop`** is for ui, like Frames and ImageLabels
* everything in it gets copied into `text_frame`, behind the text. give something a ZIndex above 1 to put it in front
* a size of `{1, 0}, {1, 0}` is the size of the text
* it can stick out past the text, but anything that doesn't touch the text area at all won't show up

**`particles`** is for 3d things
* Attachments get copied onto `part`, so put your ParticleEmitters inside one
* Parts and MeshParts get copied and welded to `part`
* anything else directly in the folder is ignored
* build it around `0, 0, 0`, that's the middle of the name. +y is up, -z is towards the camera, and -x is to the right on screen (not +x, because the tag faces the player)

you can find your copies in `animate` with `view.text_frame:FindFirstChild("name")` and `view.part:FindFirstChild("name")`

## a tag that uses everything
```lua
--!strict

const types = require("@game/ReplicatedStorage/moniker/types")

const function animate(view: types.View): types.Step
	local time = 0

	return function(dt: number)
		time += dt
		for index, label in view.labels do
			const wave = math.sin(time * 3 + index * 0.5)
			label.Position = view.positions[index] + UDim2.fromOffset(0, wave * 5)
			label.Rotation = wave * 4
		end
	end
end

const tag: types.Tag = {
	id = "sunset",
	name = "Sunset",
	description = "Warm letters that sway",
	rarity = "rare",

	text_color = Color3.new(1, 1, 1),
	font = Font.fromEnum(Enum.Font.FredokaOne),
	gradient = {
		color = ColorSequence.new(Color3.fromRGB(255, 220, 120), Color3.fromRGB(255, 90, 120)),
		rotation = 90,
		offset = Vector2.new(0, 0.1),
		transparency = NumberSequence.new(0),
	},
	stroke = {
		color = Color3.new(1, 1, 1),
		thickness = 4,
		transparency = 0,
		line_join_mode = Enum.LineJoinMode.Round,
		gradient = {
			color = ColorSequence.new(Color3.fromRGB(90, 30, 90), Color3.fromRGB(40, 15, 70)),
			rotation = 90
		},
	},
	split_letters = true,
	height_offset = 0.25,
	animate = animate,
}

return tag
```

## settings
these are at the top of the `moniker` module

| setting | default | what it does |
| --- | --- | --- |
| `ATTRIBUTE` | `"nametag"` | the attribute that picks a player's tag |
| `TEXT_ATTRIBUTE` | `"nametag_text"` | the attribute that changes the text |
| `NPC_TAG` | `"nametag"` | the tag that gives a Model a nametag |
| `DEFAULT_TAG` | `"default"` | the tag players get when they don't have one |
| `NO_TAG` | `"none"` | the name that shows nothing |
| `DEFAULT_FONT` | builder sans bold | the font for tags that don't pick one |
| `SHOW_RANGE` | `100` | how close a tag has to be to your character or camera to show up, in studs |
| `HIDE_RANGE` | `110` | how far away it has to be from both to hide. keep it above `SHOW_RANGE` so tags don't flicker |
| `TEXT_SIZE` | `60` | the text size in pixels |
| `HEAD_GAP` | `1.25` | how far above the nametags sit, in studs |
| `OFF_SCREEN_MARGIN` | `10` | how far past the edge of the screen a tag keeps animating, in studs. raise it if your tag draws further out than that |
| `REFRESH_INTERVAL` | `0.1` | how often it checks for changes, in seconds |
| `PIXELS_PER_STUD` | `100` | how many pixels fit in a stud. higher makes tags smaller, lower makes them bigger |
| `RENDER_STEP` | `"nametag"` | an internal name. only change it if something else in your game uses the same one |

# good to know
* tags show up within 100 studs of your character or camera, so they work while spectating too. change in settings
* if a tag breaks, that player falls back to `default` or the tag just stops moving. everyone else's continues working

# license
MIT. use it in anything, including paid games, just keep the license file with it
