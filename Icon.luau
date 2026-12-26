--[[
VIcon v1.0.0
by @Runtem

AI usage:
- Copilot Autocomplete in Visual Studio Code
- Claude Sonnet 5.6 used to clean up code

API:
- Icon.new(label: string?, imageId: string?, alignment: string?, iconType: string?): Icon
	Creates a button.
	- alignment accepts "Left", "Center", or "Right".
	- iconType accepts "button", "toggle", or "dropdown".

- Icon.update(self: Icon): Icon
	Updates the button UI and injects its event connections.

- Icon.setLabel(self: Icon, label: string?): Icon
	Sets the label of the button. Passing nil hides the label.

- Icon.setImage(self: Icon, imageId: string?): Icon
	Sets the image ID of the button. Passing nil hides the image.

- Icon.setAlignment(self: Icon, alignment: string): Icon
	Moves the button to "Left", "Center", or "Right".

- Icon.setType(self: Icon, iconType: string): Icon
	Sets the button type to "button", "toggle", or "dropdown".

- Icon.onClick(self: Icon, callback: () -> (): Icon
	Sets the callback invoked when the button is clicked.

- Icon.onToggle(self: Icon, callback: (boolean) -> (): Icon
	Sets the callback invoked when toggle state changes.

- Icon.onEnter(self: Icon, callback: () -> (): Icon
	Sets the callback invoked when the mouse enters the icon.

- Icon.onLeave(self: Icon, callback: () -> (): Icon
	Sets the callback invoked when the mouse leaves the icon.

- Icon.remove(self: Icon): Icon
	Removes the icon. Duh.

Properties:
	Label: string?            The label of the button.
	ImageId: string?          Vortex image asset ID.
	Alignment: string         One of "Left", "Center", or "Right".
	Type: string              One of "button", "toggle", or "dropdown".
	Icon: Instance?           The UI slot instance.
	Hovered: boolean          Whether the mouse is hovering over the button.
	Toggled: boolean          Whether a toggle button is currently active.
	OnClick: () -> ()         Click callback. Only available for regular buttons.
	OnToggle: (boolean) -> () Toggle callback. Only available for toggle buttons.
	OnEnter: () -> ()         Mouse enter callback.
	OnLeave: () -> ()         Mouse leave callback.
	Connections: table?       Injected button script connections.

WARNING: Dropdown buttons aren't finished. They will be released in the next update.
]]

local Icon = {}
Icon.__index = Icon

local Players = game:GetService("Players")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local Row = playerGui:WaitForChild("Topbar"):WaitForChild("Row")
local Slot = script:WaitForChild("Slot")
local Injector = require(assert(script.Parent):WaitForChild("Injector"))

local ALIGNMENTS = { "Left", "Center", "Right" }
local TYPES = { "button", "toggle", "dropdown" }

local function isAlignment(value: string?): boolean
	return table.find(ALIGNMENTS, value) ~= nil
end

local function isIconType(value: string?): boolean
	return table.find(TYPES, value) ~= nil
end

local function noop() end

export type Icon = typeof(setmetatable(
	{} :: {
		Label: string?,
		ImageId: string?,
		Alignment: string,
		Type: string,
		Icon: typeof(Slot)?,

		Hovered: boolean,
		Toggled: boolean,

		OnClick: () -> (),
		OnToggle: (boolean) -> (),
		OnEnter: () -> (),
		OnLeave: () -> (),

		Connections: { RBXScriptConnection }?,
	},
	Icon
))

function Icon.new(label: string?, imageId: string?, alignment: string?, iconType: string?): Icon
	local self: Icon = setmetatable({
		Label = label or "Icon",
		ImageId = imageId,
		Alignment = if isAlignment(alignment) then alignment else "Left",
		Type = if isIconType(iconType) then iconType else "button",

		Hovered = false,
		Toggled = false,

		OnClick = noop,
		OnToggle = noop,
		OnEnter = noop,
		OnLeave = noop,
	}, Icon)

	return self
end

function Icon.remove(self: Icon): Icon
	if self.Connections then
		for _, connection in self.Connections do
			connection:Disconnect()
		end

		self.Connections = nil
	end

	if self.Icon then
		self.Icon:Destroy()
		self.Icon = nil
	end

	return self
end

function Icon.update(self: Icon)
	local slot = self.Icon or Slot:Clone()
	self.Icon = slot

	local button = slot:WaitForChild("Icon")
	local label = button:WaitForChild("Label")
	local image = button:WaitForChild("Image")
	local dropdown = button:WaitForChild("Dropdown")

	label.Text = self.Label or ""
	label.Visible = self.Label ~= nil
	image.Image = self.ImageId or ""
	image.Visible = self.ImageId ~= nil
	dropdown.Visible = self.Type == "dropdown"

	slot.Parent = Row[self.Alignment]

	if not self.Connections then
		self.Connections = { Injector.inject(self) }
	end

	return self
end

function Icon.setLabel(self: Icon, label: string?)
	self.Label = label
	return self:update()
end

function Icon.setImage(self: Icon, imageId: string?)
	self.ImageId = imageId
	return self:update()
end

function Icon.setAlignment(self: Icon, alignment: string)
	if not isAlignment(alignment) then
		return self
	end
	self.Alignment = alignment
	return self:update()
end

function Icon.setType(self: Icon, iconType: string)
	if not isIconType(iconType) then
		return self
	end
	self.Type = iconType
	return self:update()
end

function Icon.onClick(self: Icon, callback: () -> ())
	self.OnClick = callback
	return self:update()
end

function Icon.onToggle(self: Icon, callback: (boolean) -> ())
	self.OnToggle = callback
	return self:update()
end

function Icon.onEnter(self: Icon, callback: () -> ())
	self.OnEnter = callback
	return self:update()
end

function Icon.onLeave(self: Icon, callback: () -> ())
	self.OnLeave = callback
	return self:update()
end

return Icon
