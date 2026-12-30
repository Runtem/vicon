--[[
Option
by @Runtem

- Option.new(label: string?, imageId: string?): Option
	Creates a dropdown option. label defaults to "Option".
- Option.setLabel(self: Option, label: string): Option
- Option.setImage(self: Option, imageId: string): Option
- Option.onClick(self: Option, callback: () -> ()): Option
- Option.onToggle(self: Option, callback: (boolean) -> ()): Option

Configure options before passing them to setOptions in the Icon module. Rebuilding options resets their toggle state.
]]

local Option = {}
Option.__index = Option

type OptionType = {
	Label: string?,
	ImageId: number?,
	Type: string,
	OnClick: () -> (),
	OnToggle: (boolean) -> (),
}

export type Option = typeof(setmetatable({} :: OptionType, Option))

local function noop() end

function Option.new(label: string?, image: number?)
	local self: Option = setmetatable({
		Label = label or "Option",
		ImageId = image,
		Type = "button",
		OnClick = noop,
		OnToggle = noop,
	}, Option)

	return self
end

function Option.setLabel(self: Option, label: string)
	self.Label = label
	return self
end

function Option.setImage(self: Option, image: number)
	self.ImageId = image
	return self
end

function Option.onClick(self: Option, callback: () -> ())
	self.OnClick = callback
	return self
end

function Option.onToggle(self: Option, callback: (boolean) -> ())
	self.OnToggle = callback
	return self
end

return Option
