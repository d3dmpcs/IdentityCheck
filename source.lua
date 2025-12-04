local p = getgenv().printidentity or getrenv().printidentity
local gti = getgenv().getthreadidentity or getgenv().getthreadcontext or getgenv().getidentity
local sti = getgenv().setthreadidentity or getgenv().setthreadcontext or getgenv().setidentity

local function last()
	return game:GetService("LogService").MessageOut:Wait()
end

local function out()
	p()
	local s = last():split(" ")
	return tonumber(s[#s]) or -1
end

local caps = {
	A=function()return game.Name end,
	B=function()return game:GetService("CoreGui").Name end,
	C=function()return game.DataCost end,
	D=function()return Instance.new("Player") end,
	E=function()return game:GetService("CorePackages").Name end,
	F=function()return Instance.new("SurfaceAppearance").TexturePack end,
	X=function()Instance.new("MeshPart").MeshId="" end
}

local map = {
	[1]={"B","A","C"},
	[2]={"A"},
	[3]={"B","A","C","E"},
	[4]={"B","A","C"},
	[5]={"B","A"},
	[6]={"B","A","C","E"},
	[7]={"B","A","C","D","E","F","X"},
	[8]={"B","A","C","D","E","F","X"}
}

local function real()
	local best = -1
	local bestLen = -1
	for i=1,8 do
		local ok = true
		for _,k in ipairs(map[i]) do
			if not pcall(caps[k]) then ok=false break end
		end
		if ok and #map[i] > bestLen then best=i bestLen=#map[i] end
	end
	return best
end

local printed = out()
local actual  = real()

local function chk(a,b) return a==b end

local faked = false
if printed < 1 or printed > 9 then
	faked = true
elseif actual ~= printed then
	faked = true
end

local gi = gti and gti() or nil
if gi and not chk(gi, printed) then
	faked = true
end

if sti and gti then
	local r = math.random(1,6)
	sti(r)
	if gti() ~= r then faked=true end
	sti(printed)
end

local function hookTest(fn)
	local old = getgenv()[fn]
	if not old then return end
	local hit = false
	getgenv()[fn] = function() hit=true end
	p()
	getgenv()[fn] = old
	if hit then faked=true end
end

hookTest("print")
hookTest("assert")

print("\nIdentity Check")
print("Printed:", printed)
print("Real:", actual)
print("Thread:", gi or "nil")
print("Result:", faked and "FAKE" or "OK")
