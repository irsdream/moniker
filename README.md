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
that's it. change the attribute whenever you want and the tag changes instantly

moniker includes two tags:
* `default`: plain white text with an outline. anyone without a tag gets this
* `example`: letters that bob in a wave

# make your own
add a ModuleScript to `moniker/tags`. its name is the tag's name:
```lua
const types = require("../types")

const tag: types.Tag = {
	text_color = Color3.fromRGB(255, 220, 120),
}

return tag
```
only `text_color` is required. you can also add:
* `font`, `gradient` and `stroke` to style the text
* `split_letters` to move each letter on its own
* `height_offset` to raise the tag further above a player's head
* `animate` to make it move

want pictures or particles? put them in folders named `backdrop` and `particles` inside your tag

open `example` to see how a simple animation works, or copy it to start your own

# good to know
* tags show up within 100 studs. this can be changed at the top of the module
* if a tag breaks, that player falls back to `default` or the tag just stops moving. everyone else's keeps working

# license
MIT. use it in anything, including paid games just keep the license file with it
