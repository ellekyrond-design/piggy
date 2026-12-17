--[[
 PIGGY AUTO ESCAPE V6
 Book 1 + Book 2 Experimental Solver

 - Real pickup attempts
 - Automatic matching objectives
 - One item at a time
 - Keys and keycards handled separately
 - Safe avoidance of detected enemies
 - GUI with status information
 - Pickup and objective verification
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Env = getgenv and getgenv() or _G

Env.PiggyV6Token = (Env.PiggyV6Token or 0) + 1

local Token
