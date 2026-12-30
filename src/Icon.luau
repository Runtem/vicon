--[[
VIcon v1.1.0
by @Runtem

AI usage:
- Copilot Autocomplete in Visual Studio Code
- Claude Sonnet 5.6 used to clean up code

Icon API:
- Icon.new(label: string?, imageId: string?, alignment: string?, iconType: string?): Icon
	Creates a button. It appears once update or a setter is called.
	- label defaults to "Icon".
	- alignment accepts "Left" (default), "Center", or "Right".
	- iconType accepts "button" (default), "toggle", or "dropdown".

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

- Icon.setOptions(self: Icon, ...: Option): Icon
	Replaces the dropdown options and rebuilds them.

- Icon.setDropdownType(self: Icon, dropdownType: string): Icon
	Sets all options to "button" (default) or "toggle" and rebuilds them.

- Icon.setSelectionType(self: Icon, selectionType: string): Icon
	For toggle options. "singular" (default) allows one option to be on
	at a time, "multiple" allows any number. Rebuilds the options.

- Icon.onClick(self: Icon, callback: () -> ()): Icon
	Sets the callback invoked when a regular button is clicked.

- Icon.onToggle(self: Icon, callback: (boolean) -> ()): Icon
	Sets the callback invoked when a toggle or dropdown changes state.

- Icon.onEnter(self: Icon, callback: () -> ()): Icon
	Sets the callback invoked when the mouse enters the icon.

- Icon.onLeave(self: Icon, callback: () -> ()): Icon
	Sets the callback invoked when the mouse leaves the icon.

- Icon.remove(self: Icon): Icon
	Removes the icon and its options. Duh.

Properties:
	Label: string?            The label of the button.
	ImageId: string?          Vortex image asset ID.
	Alignment: string         One of "Left", "Center", or "Right".
	Type: string              One of "button", "toggle", or "dropdown".
	Icon: Instance?           The UI slot instance.
	Hovered: boolean          Whether the mouse is hovering over the button.
	Toggled: boolean          Whether a toggle is on or a dropdown is open.
	OnClick: () -> ()         Click callback. Used by regular buttons.
	OnToggle: (boolean) -> () Toggle callback. Used by toggles and dropdowns.
	OnEnter: () -> ()         Mouse enter callback.
	OnLeave: () -> ()         Mouse leave callback.
	Connections: table?       Injected button script connections.
	Options: table?           Options given to setOptions.
	OptionIcons: table?       Icons built from the options.
	DropdownType: string?     One of "button" or "toggle".
	SelectionType: string?    One of "singular" or "multiple".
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
local DROPDOWN_TYPES = { "button", "toggle" }
local SELECTION_TYPES = { "singular", "multiple" }

local function isAlignment(value: string?): boolean
	return table.find(ALIGNMENTS, value) ~= nil
end

local function isIconType(value: string?): boolean
	return table.find(TYPES, value) ~= nil
end

local function isDropdownType(value: string?): boolean
	return table.find(DROPDOWN_TYPES, value) ~= nil
end

local function isSelectionType(value: string?): boolean
	return table.find(SELECTION_TYPES, value) ~= nil
end

local function clearOptions(self)
	if not self.OptionIcons then
		return
	end

	for _, optionIcon in self.OptionIcons do
		optionIcon:remove()
	end

	self.OptionIcons = nil
end

local function noop() end

type IconOptions = {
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

	Connections: { VRTXScriptConnection }?,

	DropdownType: string?,
	Options: { any }?,
	OptionIcons: { any }?,
	SelectionType: string?,
}

export type Icon = typeof(setmetatable({} :: IconOptions, Icon))

local function setSelected(selectedIcon: Icon, icons: { Icon })
	for _, icon in icons do
		if icon ~= selectedIcon and icon.Toggled then
			icon.Toggled = false
			Injector.refresh(icon)
			icon.OnToggle(false)
		end
	end
end

function Icon.new(label: string?, imageId: string?, alignment: string?, iconType: string?): Icon
	local self: Icon = setmetatable({
		Label = label or "Icon",
		ImageId = imageId,
		Alignment = if isAlignment(alignment) then alignment else "Left",
		DropdownType = "button",
		Type = if isIconType(iconType) then iconType else "button",

		Hovered = false,
		Toggled = false,

		OnClick = noop,
		OnToggle = noop,
		OnEnter = noop,
		OnLeave = noop,
		Options = {},
		SelectionType = "singular",
	}, Icon)

	return self
end

function Icon.remove(self: Icon): Icon
	clearOptions(self)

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
	local options = slot:WaitForChild("Options")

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

	options.Visible = self.Type == "dropdown" and self.Toggled

	if self.Type == "dropdown" and not self.OptionIcons then
		self.OptionIcons = {}

		for _, option in self.Options do
			local optionIcon = Icon.new(option.Label, option.ImageId)
			optionIcon.Type = self.DropdownType
			optionIcon.OnClick = option.OnClick
			optionIcon.OnToggle = function(toggled: boolean)
				if toggled and self.SelectionType == "singular" then
					setSelected(optionIcon, self.OptionIcons)
				end
				option.OnToggle(toggled)
			end
			optionIcon:update()
			optionIcon.Icon.Parent = options

			local sizeConstraint = optionIcon.Icon:WaitForChild("UISizeConstraint")

			local function matchWidth()
				sizeConstraint.MinSize = Vector2.new(button.AbsoluteSize.X, 0)
			end
			matchWidth()

			table.insert(optionIcon.Connections, button:GetPropertyChangedSignal("AbsoluteSize"):Connect(matchWidth))
			table.insert(self.OptionIcons, optionIcon)
		end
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

function Icon.setDropdownType(self: Icon, dropdownType: string)
	if not isDropdownType(dropdownType) then
		return self
	end
	self.DropdownType = dropdownType
	clearOptions(self)
	return self:update()
end

function Icon.setOptions(self: Icon, ...)
	self.Options = { ... }
	clearOptions(self)
	return self:update()
end

function Icon.onClick(self: Icon, callback: () -> ())
	self.OnClick = callback
	return self:update()
end

function Icon.setSelectionType(self: Icon, selectionType: string)
	if not isSelectionType(selectionType) then
		return self
	end
	self.SelectionType = selectionType
	clearOptions(self)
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
