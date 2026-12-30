--!strict

const types = require("../types")

const tag: types.Tag = {
	id = "default",
	name = "Default",
	text_color = Color3.new(1,1,1),
	stroke = { color = Color3.new(0, 0, 0), thickness = 4 },
}

return tag
