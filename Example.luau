local Modules = game:GetService("StarterPlayerScripts"):WaitForChild("Modules")
local Client = Modules:WaitForChild("Client")
local Icon = require(Client:WaitForChild("Icon"))
local Option = require(Client:WaitForChild("Option"))

local button = Icon.new():setLabel("Button"):onClick(function()
	print("The button was clicked!")
end)

local toggle = Icon.new():setLabel("Toggle"):setType("toggle"):onToggle(function(toggled)
	print("Toggled:", toggled)
end)

local buttonDropdown = Icon.new()
	:setLabel("Dropdown 1")
	:setType("dropdown")
	:setDropdownType("button")
	:setOptions(
		Option.new("Hi!"):onClick(function()
			print("Hi!")
		end),
		Option.new("Meow!"):onClick(function()
			print("Meow!")
		end)
	)
	:onToggle(function(toggled)
		print("Toggled:", toggled)
	end)

local toggleDropdown = Icon.new()
	:setLabel("Dropdown 2")
	:setType("dropdown")
	:setDropdownType("toggle")
	:setSelectionType("multiple")
	:setOptions(
		Option.new("Awesomeness"):onToggle(function(on)
			local string = on and "Awesome!" or "Not awesome..."
			print(string)
		end),
		Option.new("Topbar"):onToggle(function(on)
			local string = on and "Topbar enabled!" or "Yeah this doesn't disable the topbar lol"
			print(string)
		end)
	)
	:onToggle(function(toggled)
		print("Toggled:", toggled)
	end)
