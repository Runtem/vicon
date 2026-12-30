local Injector = {}

local parent = script.Parent
assert(parent, "Module must have a parent")
local Colors = require(parent:WaitForChild("Colors"))

local function getComponents(icon)
	if typeof(icon) ~= "table" or not icon.Icon then
		warn("Invalid icon provided.")
		return nil
	end

	local button = icon.Icon:FindFirstChild("Icon")
	local options = icon.Icon:FindFirstChild("Options")
	local label = button and button:FindFirstChild("Label")
	local image = button and button:FindFirstChild("Image")
	local stroke = button and button:FindFirstChild("UIStroke")

	if not (label and image and stroke) then
		warn("Icon is missing required components.")
		return nil
	end

	return {
		button = button,
		options = options,
		label = label,
		image = image,
		stroke = stroke,
		dropdown = button:FindFirstChild("Dropdown"),
	}
end

local function getState(icon)
	if icon.Toggled and icon.Type ~= "dropdown" then
		return "toggled"
	elseif icon.Hovered then
		return "active"
	end
	return "inactive"
end

local function getBorderState(icon)
	if icon.Hovered then
		return "active"
	else
		return "inactive"
	end
end

local function updateAppearance(icon, components)
	local state = getState(icon)
	local borderState = getBorderState(icon)
	local color = Colors[state .. "Color"]
	local borderColor = Colors[borderState .. "BorderColor"]

	components.label.TextColor3 = color
	components.image.ImageColor3 = color
	components.stroke.Color = borderColor

	local dropdown = components.dropdown
	if dropdown then
		if state ~= "toggled" then
			dropdown.ImageColor3 = color
		end
		if icon.Type == "dropdown" then
			dropdown.Rotation = if icon.Toggled then 180 else 0
			components.options.Visible = icon.Toggled
		end
	end
end

local function setHovered(icon, hovered)
	local components = getComponents(icon)
	if not components then
		return
	end

	icon.Hovered = hovered

	if hovered then
		icon.OnEnter()
	else
		icon.OnLeave()
	end

	updateAppearance(icon, components)
end

local function onClick(icon)
	local components = getComponents(icon)
	if not components then
		return
	end

	if icon.Type ~= "toggle" and icon.Type ~= "dropdown" then
		icon.OnClick()
		return
	end

	icon.Toggled = not icon.Toggled
	icon.OnToggle(icon.Toggled)
	updateAppearance(icon, components)
end

function Injector.inject(icon)
	local components = getComponents(icon)
	if not components then
		return
	end

	local button = components.button

	local mouseEnter = button.MouseEnter:Connect(function()
		setHovered(icon, true)
	end)
	local mouseLeave = button.MouseLeave:Connect(function()
		setHovered(icon, false)
	end)
	local mouseClick = button.MouseButton1Click:Connect(function()
		onClick(icon)
	end)

	return mouseEnter, mouseLeave, mouseClick
end

function Injector.refresh(icon)
	local components = getComponents(icon)
	if components then
		updateAppearance(icon, components)
	end
end

return Injector
