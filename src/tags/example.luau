--!strict

const types = require("../types")

const tag: types.Tag = {
	id = "example",
	name = "Example",
	description = "Letters that bob up and down in a wave",
	text_color = Color3.new(1,1,1),
	gradient = {
		color = ColorSequence.new(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 120, 80)),
		rotation = 90,
	},
	stroke = { color = Color3.fromRGB(70, 20, 30), thickness = 4 },
	split_letters = true,
	
	animate = function(view)
		local time = 0
		return function(dt: number)
			time += dt
			for index, label in view.labels do
				const lift = math.sin(time * 4 - index * 0.6) * view.text_size * 0.1
				label.Position = view.positions[index] + UDim2.fromOffset(0, lift)
			end
		end
	end,
}

return tag
