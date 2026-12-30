--!strict

export type Gradient = {
	color: ColorSequence,
	rotation: number?,
	offset: Vector2?,
	transparency: NumberSequence?,
}

export type Stroke = {
	color: Color3,
	thickness: number,
	transparency: number?,
	line_join_mode: Enum.LineJoinMode?,
	gradient: Gradient?,
}

export type View = {
	part: Part,
	text_frame: Frame,
	labels: { TextLabel },
	positions: { UDim2 },
	text_size: number,
}

export type Step = (dt: number) -> ()

export type Tag = {
	id: string?,
	name: string?,
	description: string?,
	rarity: string?,
	text_color: Color3,
	font: Font?,
	gradient: Gradient?,
	stroke: Stroke?,
	split_letters: boolean?,
	height_offset: number?,
	animate: ((view: View) -> Step?)?,
}

return {}
