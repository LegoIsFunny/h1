--[[
local Notification = require("workspace/Notification.lua") -- recommended way to get the module

Notification:Notify({Title = "Title", 
    Description = "Description", 
    Duration = 3, 
    TitleColor = Color3.fromRGB(255, 255, 255),
    DescriptionColor = Color3.fromRGB(255, 255, 255),
    BackgroundColor = Color3.fromRGB(25, 25, 25),
    Color = Color3.fromRGB(195, 66, 148), -- this is basically the accent
    Duration = 5
})

]]

local Notification = {}
Notification.__index = Notification

Notification.Notifications = {}

local function GetTextBounds(str)
	return Vector2.new(#str * 7, 7)
end

function Notification:Notify(Options)
	Options = Options or {}

	local Data = {
		Title = Options["Title"] or "",
		Description = Options["Description"] or "",
		TitleColor = Options["TitleColor"] or Color3.fromRGB(255, 255, 255),
		DescriptionColor = Options["DescriptionColor"] or Color3.fromRGB(255, 255, 255),
		BackgroundColor = Options["BackgroundColor"] or Color3.fromRGB(25, 25, 25),
		Color = Options["Color"] or Color3.fromRGB(195, 66, 148),
		Duration = Options["Duration"] or 5,
		RandID = math.random(1, 1e6) + os.clock() * 1e6,
	}

	if not game:GetService("Workspace").CurrentCamera then
		return
	end
	local ViewportSize = game:GetService("Workspace").CurrentCamera.ViewportSize

	local _offset = 10

	local Base = Drawing.new("Square")
	Base.Filled = true
	Base.Color = Data.BackgroundColor
	Base.Size = Vector2.new(250, 75)
	Base.Position = ViewportSize - Vector2.new(275, 100)

	local Shadow = Drawing.new("Square")
	Shadow.Filled = false
	Shadow.Color = Data.Color
	Shadow.Size = Base.Size - Vector2.new(2, 2)
	Shadow.Position = Base.Position + Vector2.new(1, 1)

	local Title = Drawing.new("Text")
	Title.Outline = true
	Title.Color = Data.TitleColor
	Title.Text = Data.Title
	Title.Position = Base.Position + Vector2.new(_offset, 5 + GetTextBounds(Title.Text).Y / 2)

	local Seperator = Drawing.new("Square")
	Seperator.Filled = true
	Seperator.Color = Data.Color
	Seperator.Size = Vector2.new(Base.Size.X, 2) - Vector2.new(4, 0)
	Seperator.Position = Base.Position + Vector2.new(0, 5 + 7) + Vector2.new(2, 12)

	local Description = Drawing.new("Text")
	Description.Outline = true
	Description.Color = Data.DescriptionColor
	Description.Text = Data.Description
	Description.Position = Base.Position + Vector2.new(_offset, Base.Size.Y - 45 + GetTextBounds(Description.Text).Y / 2)

	local ProgressBar = Drawing.new("Square")
	ProgressBar.Filled = true
	ProgressBar.Color = Data.Color
	ProgressBar.Size = Vector2.new(Base.Size.X - _offset * 2, 15)
	ProgressBar.Position = Base.Position + Vector2.new(_offset, Base.Size.Y - 25)

	local Drawings = { Base, Shadow, Title, Seperator, Description, ProgressBar }

	table.insert(self.Notifications, Data)

	local Success, Error = pcall(function()
		spawn(function()
			local _durationStart = os.clock()
			local _startSizeX = ProgressBar.Size.X

			while Data.Duration > os.clock() - _durationStart do
				local index = table.find(self.Notifications, Data)
				local _timeLeft = Data.Duration - (os.clock() - _durationStart)

				Base.Position = Vector2.new(ViewportSize.X, ViewportSize.Y) - Vector2.new(275, 100) - Vector2.new(0, (-1 + index) * Base.Size.Y + _offset * 2)
				Shadow.Position = Base.Position + Vector2.new(1, 1)
				Title.Position = Base.Position + Vector2.new(_offset, 5 + GetTextBounds(Title.Text).Y / 2)
				Seperator.Position = Base.Position + Vector2.new(0, 5 + 7) + Vector2.new(2, 12)
				Description.Position = Base.Position + Vector2.new(_offset, Base.Size.Y - 45 + GetTextBounds(Description.Text).Y / 2)
				ProgressBar.Position = Base.Position + Vector2.new(_offset, Base.Size.Y - 25)

				ProgressBar.Size = Vector2.new(_startSizeX * (_timeLeft / Data.Duration), ProgressBar.Size.Y)
				task.wait()
			end

			table.remove(self.Notifications, table.find(self.Notifications, Data))
			for _, Drawing in Drawings do
				Drawing:Remove()
			end
		end)
	end)
	if Error then
		error(Error)
	end
end

return Notification
