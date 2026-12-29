--[[
Copyright (C) 2026 Chris12089
SPDX-License-Identifier: AGPL-3.0-only
Licensed strictly under GNU AGPL version 3 (no later version).
Provided without warranty; see LICENSE.
]]
local getthreadidentity = getthreadidentity or getidentity or getthreadcontext or function()
return 8
end
local setthreadidentity = setthreadidentity or setidentity or setthreadcontext or function() end
local setclipboard = setclipboard or toclipboard or set_clipboard or function()
error("this executor cannot copy")
end
local identifyexecutor = identifyexecutor or getexecutorname or function()
return "unknown executor"
end
local queue_on_teleport = queue_on_teleport or queueonteleport
local request = request or http_request or (http and http.request)
local newcclosure = newcclosure or function(fn)
return fn
end
local clonefunction = clonefunction or clonefunc or function(fn)
return fn
end
local WebSocket = WebSocket or {
connect = function()
error("this executor has no WebSocket")
end,
}
local debug = (function()
local native = debug
local get_all = native.getupvalues or getupvalues
local get = native.getupvalue or getupvalue
return setmetatable({
getupvalues = get_all or function()
return {}
end,
getupvalue = get or get_all and function(fn, index)
return get_all(fn)[index]
end,
setupvalue = native.setupvalue or setupvalue or function() end,
}, { __index = native })
end)()
local require = (function()
local native = require
return function(module)
local ok, result = pcall(native, module)
if ok then
return result
end
local identity = getthreadidentity()
setthreadidentity(2)
local ok2, result2 = pcall(native, module)
setthreadidentity(identity)
if ok2 then
return result2
end
error(result, 2)
end
end)()
local getconnections = (function()
local native = getconnections or get_signal_cons
return function(signal)
if not native then
return {}
end
local ok, list = pcall(native, signal)
return if ok and type(list) == "table" then list else {}
end
end)()
local firesignal = firesignal
or function(signal, ...)
for _, connection in getconnections(signal) do
if connection.Function then
task.spawn(connection.Function, ...)
elseif connection.Fire then
connection:Fire(...)
end
end
end
local replaced = setmetatable({}, { __mode = "k" })
local hookfunction, restorefunction, isfunctionhooked = (function()
local native = hookfunction or replaceclosure
local works = false
if native then
pcall(function()
local function probe()
return 1
end
native(probe, function()
return 2
end)
works = probe() == 2
end)
end
if not works then
_G.atlas_replaced = replaced
return function(fn, with)
replaced[fn] = with
return function() end
end, function(fn)
replaced[fn] = nil
end, function(fn)
return replaced[fn] ~= nil
end
end
_G.atlas_replaced = nil
local originals = setmetatable({}, { __mode = "k" })
local native_restore, native_check = restorefunction, isfunctionhooked
return function(fn, with)
local original = native(fn, with)
originals[fn] = original
return original
end, function(fn)
local original = originals[fn]
originals[fn] = nil
if native_restore then
native_restore(fn)
elseif original then
native(fn, original)
end
end, function(fn)
if native_check then
return native_check(fn)
end
return originals[fn] ~= nil
end
end)()
local isfile, isfolder, readfile, writefile, makefolder, listfiles, delfile = (function()
if writefile and readfile and isfile then
return isfile,
isfolder or function()
return true
end,
readfile,
writefile,
makefolder or function() end,
listfiles or function()
return {}
end,
delfile or function() end
end
local files = {}
return function(path)
return files[path] ~= nil
end, function()
return true
end, function(path)
return files[path] or error("no such file")
end, function(path, text)
files[path] = text
end, function() end, function(folder)
local list = {}
for path in files do
if path:sub(1, #folder + 1) == folder .. "/" then
table.insert(list, path)
end
end
return list
end, function(path)
files[path] = nil
end
end)()
local a={cache={}}do do local function b()
local c
local d
local e = "starting"
local function f()
return {
function()
return (gethui )()
end,
function()
return game:GetService"CoreGui"
end,
function()
return (((game:GetService"Players")).LocalPlayer ):WaitForChild("PlayerGui", 10)
end,
}
end
local function g()
if c and c.Parent then
return c
end
local h = Instance.new"ScreenGui"
h.Name = "AtlasStartup"
h.ResetOnSpawn = false
h.IgnoreGuiInset = true
h.DisplayOrder = 1000
for i, j in f() do
local k = pcall(function()
h.Parent = j()
end)
if k and h.Parent then
c = h
return h
end
end
return nil
end
local function h(i, j, k, l)
local m = Instance.new"TextLabel"
m.BackgroundTransparency = 1
m.Font = Enum.Font.GothamMedium
m.TextColor3 = Color3.new(1, 1, 1)
m.TextSize = 14
m.TextWrapped = true
m.TextXAlignment = Enum.TextXAlignment.Left
m.Size = k
m.Position = l
m.Text = j
m.Parent = i
return m
end
local function i(j, k, l, m)
local n = Instance.new"TextButton"
n.BackgroundColor3 = Color3.fromRGB(60, 110, 220)
n.BorderSizePixel = 0
n.Font = Enum.Font.GothamBold
n.TextColor3 = Color3.new(1, 1, 1)
n.TextSize = 14
n.Size = UDim2.new(0.5, -15, 0, 34)
n.Position = UDim2.new(l, if l == 0 then 10 else 5, 1, -44)
n.Text = k
n.Activated:Connect(function()
m(n)
end)
n.Parent = j
end
local function j(k)
e = k
pcall(function()
local l = g()
if not d and l then
local m = Instance.new"Frame"
m.AnchorPoint = Vector2.new(0.5, 0)
m.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
m.BackgroundTransparency = 0.15
m.BorderSizePixel = 0
m.Position = UDim2.new(0.5, 0, 0, 50)
m.Size = UDim2.fromOffset(330, 34)
m.Parent = l
d = h(m, "", UDim2.new(1, -20, 1, 0), UDim2.fromOffset(10, 0))
end
if d then
d.Text = `Atlas BSS Plus: {k}`
end
end)
end
local function k()
if c then
c:Destroy()
end
c, d = nil, nil
end
local function l(m, n)
local o = `{m}\nDuring: {e}\n\n{n}`
warn("Atlas BSS Plus:", o)
k()
pcall(function()
local p = g()
if not p then
return
end
local q = Instance.new"Frame"
q.AnchorPoint = Vector2.new(0.5, 0.5)
q.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
q.BorderSizePixel = 0
q.Position = UDim2.fromScale(0.5, 0.5)
q.Size = UDim2.new(0.8, 0, 0.75, 0)
q.Parent = p
local r = h(q, m, UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 5))
r.Font = Enum.Font.GothamBold
r.TextSize = 16
local s = Instance.new"ScrollingFrame"
s.AutomaticCanvasSize = Enum.AutomaticSize.Y
s.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
s.BorderSizePixel = 0
s.CanvasSize = UDim2.new()
s.Position = UDim2.fromOffset(10, 50)
s.Size = UDim2.new(1, -20, 1, -105)
s.Parent = q
local t = h(s, o, UDim2.new(1, -10, 0, 0), UDim2.fromOffset(5, 5))
t.AutomaticSize = Enum.AutomaticSize.Y
t.TextSize = 12
t.TextYAlignment = Enum.TextYAlignment.Top
i(q, "Copy", 0, function(u)
local v = pcall(setclipboard, o)
u.Text = if v then "Copied" else "Take a screenshot instead"
end)
i(q, "Close", 0.5, function()
k()
end)
end)
end
return {
Step = j,
Done = k,
Fail = l,
}
end a.a=function()local c=a.cache.a if not c then c={c=b()}a.cache.a=c end return c.c end end do local function b()
local function c(d)
local e = game:GetService(d)
return if cloneref then cloneref(e) else e
end
local d = (c"Players")
local e = (c"RunService")
local function f(g, h)
local i = h or 2
local j = os.clock() + i
while g() do
if os.clock() >= j then return false end
e.Heartbeat:Wait()
end
return true
end
return {
WaitWhile = f,
Players = d,
RunService = e,
LocalPlayer = (d.LocalPlayer ) ,
ReplicatedStorage = (c"ReplicatedStorage"),
ReplicatedFirst = (c"ReplicatedFirst"),
CoreGui = (c"CoreGui"),
TweenService = (c"TweenService"),
TextService = (c"TextService"),
StarterGui = (c"StarterGui"),
GuiService = (c"GuiService"),
VirtualUser = (c"VirtualUser"),
UserInputService = (c"UserInputService"),
HttpService = (c"HttpService"),
TeleportService = (c"TeleportService"),
Lighting = (c"Lighting"),
}
end a.b=function()local c=a.cache.b if not c then c={c=b()}a.cache.b=c end return c.c end end do local function b()
local c = a.a()
local d = a.b()
local e = d.ReplicatedStorage
local f = 60
local function g(h)
local i, j = pcall(h)
return i and j ~= nil and j ~= false, if i then "gives nothing" else tostring(j)
end
return function()
local h= {}
local function i(j, k)
local l, m = g(k)
if not l then
table.insert(h, `- {j}: {m}`)
end
end
i("debug.getupvalue", function()
local j = {}
local function k()
return j
end
return debug.getupvalue(k, 1) == j
end)
local j
i("require of game modules", function()
j = (require )(e:WaitForChild("ClientStatCache", 30))
return j.Get ~= nil
end)
if #h > 0 then
return `Missing or broken:\n{table.concat(h, "\n")}\n\nTry the newest version of your executor.`
end
c.Step"waiting for your stats"
d.WaitWhile(function()
local k, l = pcall(debug.getupvalue, j.Get, 1)
return not k or type(l) ~= "table"
end, f)
i("your stats", function()
return type(debug.getupvalue(j.Get, 1)) == "table"
end)
return if #h > 0
then `The game did not load your stats:\n{table.concat(h, "\n")}\n\nWait until you can walk, then run it again.`
else nil
end
end a.c=function()local c=a.cache.c if not c then c={c=b()}a.cache.c=c end return c.c end end do local function b()
local c = 50
local d = 1500
local e = 5
local f = 60
local g = 180
local h = 1800
local function i(j)
local k= {}
local l = {}
l.Clean=function(m)
for n, o in j or {} do
if #o > 2 then
local p = string.gsub(o, "%W", "%%%0")
m = string.gsub(m, p, "<player>")
end
end
return m
end
local function m(n)
return string.sub(l.Clean(n), 1, d)
end
l.Record=function(n, o, p)
local q = m(o)
local r = m(n)
for s, t in k do
if t.Source == r and t.Message == q then
t.Count += 1
t.At = p
table.remove(k, s)
table.insert(k, t)
return false
end
end
table.insert(k, { Source = r, Message = q, Count = 1, At = p })
if #k > c then
table.remove(k, 1)
end
return true
end
l.Count=function()
return #k
end
l.Text=function(n)
local o = { n, `{#k} different errors` }
for p = #k, 1, -1 do
local q = k[p]
table.insert(o, "")
table.insert(o, `[{q.Source}] x{q.Count}, last at {q.At}`)
table.insert(o, q.Message)
end
return table.concat(o, "\n")
end
return l
end
local function j()
local k= {}
local l= {}
local m= {}
local n = {}
n.Fail=function(o, p)
local q = k[o] or {}
k[o] = q
table.insert(q, p)
while q[1] and p - q[1] > f do
table.remove(q, 1)
end
if #q < e then
return nil
end
table.clear(q)
m[o] = (m[o] or 0) + 1
local r = math.min(g * 2 ^ (m[o] - 1), h)
l[o] = p + r
return r
end
n.Paused=function(o, p)
local q = l[o]
return q ~= nil and p < q
end
return n
end
return {
NewLog = i,
NewBreaker = j,
}
end a.d=function()local c=a.cache.d if not c then c={c=b()}a.cache.d=c end return c.c end end do local function b()
return "Atlas BSS Plus v1.3.0-plus.14"
end a.e=function()local c=a.cache.e if not c then c={c=b()}a.cache.e=c end return c.c end end do local function b()
local c = a.d()
local d = a.e()
local e = a.b()
.LocalPlayer
local f = "atlas/_errors.txt"
local g = 3
local h = c.NewLog{ e.Name, e.DisplayName, tostring(e.UserId) }local i = false
local function j()
local k, l, m = pcall(function()
return (identifyexecutor )()
end)
return if k and l then `{l} {m or ""}` else "unknown executor"
end
local function k()
return h.Text(`{d} on {j()}, place version {game.PlaceVersion}`)
end
local function l()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(f, k())
end)
end
local function m(n, o)
local p = h.Record(n, o, (os.date"%H:%M:%S"))
if not i then
i = true
task.delay(g, function()
i = false
l()
end)
end
return p
end
local function n(o, p)
local q, r = xpcall(p, function(q)
return debug.traceback(tostring(q), 2)
end)
if not q then
m(`load {o}`, tostring(r))
end
return q
end
return {
Path = f,
Record = m,
Load = n,
Save = l,
Text = k,
Count = h.Count,
Clean = h.Clean,
}
end a.f=function()local c=a.cache.f if not c then c={c=b()}a.cache.f=c end return c.c end end do local function b()
return true end a.g=function()local c=a.cache.g if not c then c={c=b()}a.cache.g=c end return c.c end end do local function b()
local c= {}
local function d(e, f)
local g = c[e]
c[e] = f
if g then
pcall(g.Disconnect, g)
end
end
local function e(f)
return c[f]
end
local function f(g)
local h = c[g]
if h then
pcall(h.Disconnect, h)
c[g] = nil
end
end
local function g()
for h in c do
f(h)
end
end
return {
Add = d,
Get = e,
Disconnect = f,
DisconnectAll = g,
}
end a.h=function()local c=a.cache.h if not c then c={c=b()}a.cache.h=c end return c.c end end do local function b()a.g()
local d = a.b()
.LocalPlayer
local e = a.h()
local f = d.Character or (d.CharacterAdded:Wait() )
local g = (f:WaitForChild"Humanoid")
local h = (f:WaitForChild"HumanoidRootPart")
local i= {
Context = {},
Log = {},
Active = true,
Bees = 0,
Character = f,
Humanoid = g,
Root = h,
ActiveConfig = "default",
SelectedConfig = "default",
SelectedProfile = {
UserId = tostring(d.UserId),
Username = d.Name,
Autoload = "default",
},
}
local function j()
i.SprinklersField = nil
i.Context.Cancelled = true
end
local function k(l)
local m = (l:WaitForChild"Humanoid")
local n = (l:WaitForChild"HumanoidRootPart")
e.Add("died", m.Died:Connect(j))
i.Character = l
i.Humanoid = m
i.Root = n
end
e.Add("died", g.Died:Connect(j))
e.Add("character", d.CharacterAdded:Connect(k))
return i
end a.i=function()local c=a.cache.i if not c then c={c=b()}a.cache.i=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.f()
local f = a.b()
.HttpService
local g= {}
local h= {}
local i= {}
local j= {}
local k= {}
local function l(m, n)
if m == n then
return true
end
if type(m) ~= "table" or type(n) ~= "table" then
return false
end
for o, p in m do
if n[o] ~= p then
return false
end
end
for o in n do
if m[o] == nil then
return false
end
end
return true
end
local function m(n, o, p, q)
local r = math.clamp(n, o, p)
local s = if q then math.floor(r / q + 0.5) * q else math.floor(r)
return math.clamp(s, o, p)
end
local function n(o)
for p, q in o do
local r= {}
for s, t in q.Children do
if t.Kind == "navbar" then
for u, v in t.Children do
table.insert(r, v)
end
else
table.insert(r, t)
end
end
for s, t in r do
if not t.Children then
continue
end
for u, v in t.Children do
local w
local x
if v.Kind == "slider" then
w = v.ID
i[w] = v
local y = v.Default or v.Min
local z = if v.Options then v.Options.Step else nil
x = m(y, v.Min, v.Max, z)
elseif v.Kind == "dropdown" then
w = v.ID
x = v.Default
if x == nil and v.Options and (v.Options.Multiple or v.Options.Blacklist) then
x = {}
end
elseif v.Kind == "switch" or v.Kind == "textbox" or v.Kind == "colorpicker" then
w = v.ID
x = v.Default
else
continue
end
if x ~= nil then
local _=h[w] == nil
g[w] = x
h[w] = x
end
end
end
end
end
local o= {
webhook = true,
webhook_url = true,
webhook_interval = true,
webhook_graph = true,
webhook_graph_url = true,
webhook_disconnect_id = true,
dashboard = true,
dashboard_key = true,
}
local function p(q)
return o[q] == true
end
local function q(r)
local s = {}
for t, u in h do
local v = g[t]
if (r or not p(t)) and not l(v, u) then
s[t] = v
end
end
return f:JSONEncode(s)
end
local function r(s, t)
local u, v = pcall(function()
if not isfolder"atlas"then makefolder"atlas"end
writefile(`atlas/{s}.json`, t or q(true))
end)
return u, if u then nil else tostring(v)
end
local s
local t = false
local function u(v, w)
if s then
task.cancel(s)
s = nil
end
if v then
t = t or w == true
if not t then return true, nil end
local x, y = r(d.ActiveConfig)
if not x then return false, y end
t = false
else
t = true
s = task.delay(1, function()
s = nil
local x, y = u(true)
if not x and y then
local z = d.Notify
if z then
z("Failed to save config", y, { Type = "error" })
else
warn(`Failed to save config: {y}`)
end
end
end)
end
return true, nil
end
local function v(w, x, y, z)
local A = j[w]
if not A then return end
local B, C = pcall(A, x, y, z)
if not B then
e.Record(`option {w}`, tostring(C))
local D = d.Notify
if D then
D(`Action Failed: {w}`, tostring(C), { Type = "error" })
else
warn(`Config action failed for {w}: {C}`)
end
end
end
local function w(x, y, z)
v(x, y, z)
end
local function x(y, z, A)
v(y, z, A, true)
end
local function y(z, A, B)
local C = g[z]
if l(C, A) then
return false
end
g[z] = A
local D = k[z]
if D then
local E = D.Update
if E then E(A) end
for F, G in D.Listeners do
G(A)
end
end
if not B then
w(z, A, C)
if h[z] ~= nil then
u()
end
end
return true
end
local function z(A)
local B = k[A]
return B and B.Update
end
local function A(B)
local C = k[B]
if C then
return C
else
local D= { Listeners = {} }
k[B] = D
return D
end
end
local function B(C, D, E)
local F = A(D)
F.Update = E
C.Destroying:Once(function()
F.Update = nil
end)
end
local function C(D, E)
j[D] = E
end
local function D(E, F)
local G = A(E).Listeners
table.insert(G, F)
return function()
local H = table.find(G, F)
if H then
table.remove(G, H)
end
end
end
return {
State = g ,
Values = g,
Defaults = h,
Sliders = i,
Events = k,
GenerateDefaults = n,
GetSliderValue = m,
SaveConfig = u,
WriteConfig = r,
Export = q,
IsLocal = p,
RunAction = w,
RunLoadedAction = x,
Set = y,
GetUpdateEvent = z,
GetEvents = A,
BindUpdate = B,
OnChange = C,
Subscribe = D,
}
end a.j=function()local c=a.cache.j if not c then c={c=b()}a.cache.j=c end return c.c end end do local function b()
local c = a.j().OnChange
local d = a.i()
c("discord_copy", function()
local e = d.Notify
e("Discord", "Copied the invite! (discord.gg/KevBAZ3SE9)")
setclipboard"discord.gg/KevBAZ3SE9"
end)
return nil
end a.k=function()local c=a.cache.k if not c then c={c=b()}a.cache.k=c end return c.c end end do local function b()
local c = 2
local d= {
"return function(__renv, __func, ...)",
"\tpcall(setfenv, 0, __renv)",
`\tlocal function l{c}(...) return __func(...) end`,
}
for e = c - 1, 1, -1 do
d[#d + 1] = `\tlocal function l{e}(...) return l{e + 1}(...) end`
end
d[#d + 1] = "\treturn l1(...)"
d[#d + 1] = "end"
local e = table.concat(d, "\n")
local f = setmetatable({}, { __mode = "k" })
local function g(h, i)
local j = h:GetFullName()
local k, l= pcall(getsenv, h)
if not k or type(l) ~= "table" then
l = setmetatable({ script = h }, { __index = i, __newindex = i })
end
local m, n = loadstring(e, `={j}`)
if not m then
error(`synthetic sentinel build failed: {n}`, 2)
end
setfenv(m, l)
return (m )()
end
local function h(i, ...)
local j = getthreadidentity()
setthreadidentity(2)
local k = table.pack(pcall(i, ...))
setthreadidentity(j)
if not k[1] then
error(k[2], 3)
end
return table.unpack(k, 2, k.n)
end
local i = type(getrenv) == "function" and type(setfenv) == "function" and type(loadstring) == "function"
return function(j, k, ...)local _=
type(j) == "function", `invalid argument #1 to 'secure_call' (function expected, got {typeof(j)})`local _=
debug.info(j, "s") ~= "[C]"local _=
typeof(k) == "Instance" and k:IsA"LuaSourceContainer",
`invalid argument #2 to 'secure_call' (LuaSourceContainer expected, got {typeof(k)})`
if not i then
return h(j, ...)
end
local l= getthreadidentity()
local m= getrenv()
local n = f[k]
if not n then
local o, p = pcall(g, k, m)
if not o or type(p) ~= "function" then
i = false
return h(j, ...)
end
n = p
f[k] = n
end
local o = n
local p= debug.getupvalues(j)
for q = 1, #p do
local r = p[q]
if typeof(r) == "Instance" and r:IsA"LuaSourceContainer"then
debug.setupvalue(j, q, k)
end
end
local q, r = pcall(getfenv, 0)
setthreadidentity(2)
local s = table.pack(...)
local t = table.pack(pcall(o, m, j, table.unpack(s, 1, s.n)))
setthreadidentity(l)
if q then
pcall(setfenv, 0, r)
end
for u = 1, #p do
debug.setupvalue(j, u, p[u])
end
if not t[1] then
error(t[2], 2)
end
return table.unpack(t, 2, t.n)
end
end a.l=function()local c=a.cache.l if not c then c={c=b()}a.cache.l=c end return c.c end end do local function b()a.g()
local d = a.b()
local e = a.f()
local f = a.l()
local g = game:GetService"ReplicatedStorage"
local h = g.Activatables
local i = g.LocalAnimation
local j = g.Events
local k = require(j).ClientCall
local l = require(g.ClientStatCache)
local m = require(g.StatTools)
local n = require(g.Gui.TileDisplay.BuffTile)
local o = require(g.ClientMonsterTools)
local p = require(g.LocalPlanters).CheckForNearbyHarvestablePlanters
local q = d.ReplicatedFirst.IsBeesmas.Value
local r = require(g.CameraTools)
local s = require(g.LocalFlyingEntity).new
local t = require(g.Quests)
local u = require(g.NPCs)
local function v(w, x, y)
local z, A = pcall(x)
if z and A ~= nil then
return A
end
e.Record(`game {w}`, if z then "it is empty" else tostring(A))
return y
end
local w = {
Hives = require(h.Hives),
NPCs = require(h.NPCs),
Shops = require(h.Shops),
Toys = require(h.Toys),
}
local x = h:FindFirstChild"Runes"
if x and x:IsA"ModuleScript"then
(w ).Runes = require(x)
end
local y= function(y, z, ...)
local A = if z then "ButtonText" else "ButtonEffect"
return f(w[y][A], h, ...)
end
local function z()
return debug.getupvalue(l.Get, 1)
end
local A= (setmetatable({}, {
__index = function(A, B)
return function(C, ...)
local D = (m )[B]
return f(D, g.ClientStatCache, C or z(), ...)
end
end,
}) )
local B= (setmetatable({}, {
__index = function(B, C)
return function(...)
return f(k, g.ClientStatTools, C, ...)
end
end,
}) )
local C = debug.getupvalue(n.GetBuffTile, 1).TilesByTag
local D = debug.getupvalue(n.GetBuffTile, 2).TilesByTag
local function E(F, G)
if G then
local H = D[F]
if H then
return H.TimerStart, H.Combo
end
else
local H = C[F]
if H then
return H.TimerStart, H.Combo
end
end
return nil, nil
end
local function F(G)
return C[G]
end
local function G()
return r.PlayerFrozen
end
local function H(I, J)
local K = I:FindFirstChild"Requirements"or I:FindFirstChild"HideRequirements"
if not K or not K:IsA"ModuleScript"then
return true
end
return A.CheckReqs(J, (require(K) ))
end
local function I(J, K)
local L = workspace.Toys:FindFirstChild(J)
return L ~= nil and H(L, K)
end
local function J(K, L)
f((l ).Set, g.ClientStatTools, l, K, L)
end
local K= {}
local L = 300
local function M(N)
local O = K[N]
if O and os.clock() - O.At < L then
return O.Seconds
end
local P = f(
o.GetSpawnerCooldown,
g.ClientScripts.Listeners.MonsterListener,
N
)
K[N] = { Seconds = P, At = os.clock() }
return P
end
local function N(O)
local P = M(O)
if not P then
return nil
end
local Q = z().MonsterTimes[O]
if type(Q) ~= "number" then
return 0
end
return math.max(P - (workspace:GetServerTimeNow() - Q), 0)
end
local function O(P)
return N(P) == 0
end
local function P(
Q,
R,
S,
T
)
return f(
t.GetProgression,
g.Quests,
t.GetProgression,
Q,
R,
S,
T
)
end
local function Q(R, S)
return f(u.GetNextEventPhase, g.NPCs, R, S)
end
local function R(S)
return f(u.ResolveOverrideEvent, g.NPCs, S)
end
local function S()
return debug.getupvalue(p, 1)
end
local function T()
local U = g.Gui.RoboBearGui
f(require(U).ClosePromptBox, U)
local V = g.MusicPlayer
f(require(V).SetClientOverrideSong, V, nil)
end
local function U(
V,
W,
X,
Y
)
return f(s, g.LocalFlyingEntity, V, W, X, Y)
end
return {
SecureCall = f,
IsBeesmas = q,
Events = j,
Button = y,
Cache = z,
StatTools = A,
Event = B,
GetBuffInfo = E,
GetBuffTile = F,
IsPlayerFrozen = G,
IsGateOpen = I,
MeetsRequirements = H,
IsMobReady = O,
MobTimeLeft = N,
SetCache = J,
CloseRBCPrompt = T,
BeeTypes = (require(g.BeeTypes) )
,
RBCUpgrades = (v("RBCUpgrades", function()
return require(g.RBCUpgrades)
end, {
GetUpgrades = function()
return {}
end,
}) )
,
LocalAnimation = i,
CreateLocalFlyingEntity = U,
FlyingEntitiesByID = v("FlyingEntities", function()
return debug.getupvalue(require(g.LocalFlyingEntity).new, 1)
end, {}),
GetPlanters = S,
PlanterTypes = (debug.getupvalue(require(g.PlanterTypes).GetTypes, 1) ),
ClickManager = g.ClickManager,
LocalCollect = require(g.Collectors.LocalCollect),
CameraTools = require(g.CameraTools),
CameraCutScenes = v("CameraCutScenes", function()
return require(g.CameraTools.CameraCutScenes).ZoomDisplay
end, nil),
MemoryMatchManager = v("MemoryMatchManager", function()
return require(g.MemoryMatchManager).SetActiveGame
end, nil),
MemoryMatchGameTypes = v("MemoryMatchGameTypes", function()
return require(g.MemoryMatchGameTypes)
end, {}),
StickerTypes = (v("StickerTypes", function()
return debug.getupvalue(require(g.Stickers.StickerTypes).GetTypes, 1)
end, {}) ),
StickerPrinterAnimator = v("StickerPrinterAnimator", function()
return require(g.Stickers.StickerPrinters.StickerPrinterAnimator)
end, nil),
EggTypes = (debug.getupvalue(require(g.EggTypes).Get, 1) ),
Collectors = (debug.getupvalue(require(g.Collectors).Get, 1) ),
NPCData = (debug.getupvalue(u.Get, 1) ),
QuestData = (debug.getupvalue(t.Get, 1) ),
GetNextEventPhase = Q,
ResolveOverrideEvent = R,
QuestProgress = P,
SetBeequipFile = v("BeequipInspector", function()
return ((require(g.Gui.BeequipMenus.BeequipInspector) )).SetBeequipFile
end, function() end),
LocalBees = v("LocalBees", function()
return ((require(i.LocalBees) )).UpdateAppearance
end, function() end),
UpdateFieldBoostParticles = v("LocalFlowerTools", function()
return require(g.LocalFlowerTools).UpdateFieldBoostParticles
end, function() end),
}
end a.m=function()local c=a.cache.m if not c then c={c=b()}a.cache.m=c end return c.c end end do local function b()
local c = a.i()
local d = a.m()
local e = workspace.FlowerZones
local f= {}
local g= {}
local h
= {}
local i= {}
local j= {}
local k= {}
local l= {}
local m = Vector3.new(-5, 0, -5)
local n= {
["Ant Field"] = Vector3.new(1, 0, 9),
["Bamboo Field"] = Vector3.new(-11, 0, -13),
["Clover Field"] = Vector3.new(-10, 0, -10),
["Coconut Field"] = Vector3.new(-10, 0, -10),
["Dandelion Field"] = Vector3.new(-10, 0, -10),
["Mountain Top Field"] = Vector3.new(-10, 0, -10),
["Mushroom Field"] = Vector3.new(-10, 0, -10),
["Pine Tree Forest"] = Vector3.new(-10, 0, -10),
["Pineapple Patch"] = Vector3.new(-10, 0, -10),
["Pumpkin Patch"] = Vector3.new(-10, 0, -10),
["Rose Field"] = Vector3.new(-10, 0, -10),
["Spider Field"] = Vector3.new(-10, 0, -10),
["Strawberry Field"] = Vector3.new(-10, 0, -10),
["Stump Field"] = Vector3.new(-25, 0, -25),
["Sunflower Field"] = Vector3.new(-10, 0, -10),
}
local o = Vector3.new(5, 100, 5)
local p= {
["Clover Field"] = Vector3.new(0, 100, 5),
["Blue Flower Field"] = Vector3.new(5, 100, 0),
["Stump Field"] = Vector3.new(-5, 100, -5),
["Pepper Patch"] = Vector3.new(5, 100, 15),
}
local q= {
["Clover Field"] = true,
["Cactus Field"] = true,
["Mountain Top Field"] = true,
}
local r = {
{ req = 0, fields = { "Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field" } },
{ req = 5, fields = { "Bamboo Field", "Spider Field", "Strawberry Field" } },
{ req = 10, fields = { "Pineapple Patch", "Stump Field" } },
{ req = 15, fields = { "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" } },
{ req = 25, fields = { "Mountain Top Field" } },
{ req = 35, fields = { "Coconut Field", "Pepper Patch" } },
}
local function s(t, u, v)
local w = n[t] or m
local x = e[t]
local y = x.Size
c.Field = x
c.FieldPosition = x.Position
c.FieldName = t
c.FieldSize = Vector3.new(y.X + w.X, 0, y.Z + w.Z)
if u then
c.FarmingField = x
c.FarmingFieldName = t
end
end
local function t(u)
local v, w, x = u.X, u.Y, u.Z
for y, z in h do
local A, B = z.min, z.max
if v >= A.X and v <= B.X and w >= A.Y and w <= B.Y and x >= A.Z and x <= B.Z then
return z.name
end
end
return nil
end
local function u(v)
local w = e[v]
local x = w.Size * 0.5 + (p[v] or o)
local y = w.Position
table.insert(h, {
name = v,
min = y - x,
max = y + x,
})
end
local function v(w)
for x, y in h do
if y.name == w then
return
end
end
if e:FindFirstChild(w) then
u(w)
end
end
local function w()
table.clear(h)
table.clear(i)
table.clear(j)
table.clear(k)
table.clear(l)
local x = d.StatTools.CountBees() or 0
c.Bees = x
for y, z in r do
table.move(z.fields, 1, #z.fields, #i + 1, i)
local A = z.req
if x < A then
break
end
for B, C in z.fields do
f[C] = true
if not q[C] then
local D= e[C]:FindFirstChild"ColorGroup"
local E = if D then D.Value else "White"
g[C] = E
if E == "Blue" then
table.insert(j, C)
elseif E == "Red" then
table.insert(k, C)
else
table.insert(l, C)
end
end
end
end
for y in f do
u(y)
end
end
return {
FieldSearch = h,
FieldNames = f,
FieldColors = g,
AllFields = i,
Set = s,
Find = t,
Load = w,
Include = v,
List = function() return f end,
ListBlue = function() return j end,
ListRed = function() return k end,
ListWhite = function() return l end,
}
end a.n=function()local c=a.cache.n if not c then c={c=b()}a.cache.n=c end return c.c end end do local function b()
local c = 1.5
local d = 0.25
local e = 0.12
local f = 0.6
local g = 2
local h = 45
local i, j = 9, 12
local k = 4
local l= { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Event = 5, Mythic = 6 }
local m= {
Red = { "Precise", "Spicy" },
Blue = { "Buoyant", "Tadpole" },
White = { "Fuzzy", "Vector" },
}
local function n(o, p)
local q = { Red = 0, Blue = 0, White = 0 }
local r, s, t, u, v = 0, math.huge, 0, 0, 0
for w, x in o do
q[x.Color] = (q[x.Color] or 0) + 1
r += x.Level
s = math.min(s, x.Level)
t = math.max(t, x.Level)
u += if x.Gifted then 1 else 0
v += if x.Mutated then 1 else 0
end
local w = #o
local x = if q.Red >= q.Blue then "Red" else "Blue"
local y = if x == "Red" then q.Blue else q.Red
local z = 0
for A, B in o do
z += if table.find(m[x], B.Type) then 1 else 0
end
local A = if w > 0 then q[x] / w else 0
local B = if z >= 2 then e else d
local C = "Mixed"
if A >= B and q[x] >= y * c then
C = x
elseif w > 0 and q.White / w > f then
C = "White"
end
return {
Bees = w,
Empty = math.max(p - w, 0),
Color = C,
Colors = q,
Average = if w > 0 then r / w else 0,
Lowest = if w > 0 then s else 0,
Highest = t,
Gifted = u,
Mutated = v,
}
end
local function o(p)
if #p <= k then
return table.concat(p, ", ")
end
return `{table.concat(p, ", ", 1, k)} and {#p - k} more`
end
local function p(q, r)
local s= {}
if r.Bees == 0 then
return { "No bees found in your hive" }
end
if r.Empty > 0 then
table.insert(s, `Hatch eggs: {r.Empty} slots are empty`)
end
local t= {}
local u= {}
local v= {}
for w, x in q do
t[x.Type] = true
v[x.Type] = x.Rarity
if x.Gifted then
u[x.Type] = true
end
end
local w = {}
for x, y in m[r.Color] or {} do
if not t[y] then
table.insert(w, `{y} Bee`)
end
end
if #w > 0 then
table.insert(s, `Missing for a {r.Color} hive: {o(w)}`)
end
if r.Color == "Red" and r.Bees >= h then
for x, y in m.Red do
local z = 0
for A, B in q do
z += if B.Type == y then 1 else 0
end
if z > 0 and z < i then
table.insert(s, `Red hive guides use {i} to {j} {y} Bees, you have {z}`)
end
end
end
local x = {}
for y, z in q do
if z.Level <= r.Average - g then
table.insert(x, z)
end
end
table.sort(x, function(y, z)
if y.Level ~= z.Level then
return y.Level < z.Level
end
return y.Y < z.Y or y.Y == z.Y and y.X < z.X
end)
if #x > 0 then
local y = {}
for z, A in x do
y[z] = `{A.Type} {A.Level} (column {A.X}, row {A.Y})`
end
table.insert(s, `Feed treats to your weakest: {o(y)}`)
end
if r.Color == "Red" or r.Color == "Blue" then
local y = if r.Color == "Red" then "Blue" else "Red"
local z = {}
for A, B in q do
if B.Color == y and B.Rarity ~= "Event" then
table.insert(z, `{B.Type} (column {B.X}, row {B.Y})`)
end
end
if #z > 0 then
table.insert(s, `{y} bees that don't fit a {r.Color} hive: {o(z)}`)
end
end
local y = {}
for z in t do
if not u[z] then
table.insert(y, z)
end
end
table.sort(y, function(z, A)
local B, C = l[v[z] ] or 0, l[v[A] ] or 0
if B ~= C then
return B > C
end
return z < A
end)
if #y > 0 then
table.insert(s, `No gifted one yet: {o(y)}`)
end
if r.Mutated == 0 then
table.insert(s, "No mutations yet: Neonberries and Bitterberries can give them")
end
return s
end
local function q(r, s)
if type(r) ~= "table" or type(s) ~= "table" then
return r == s
end
for t, u in r do
if s[t] ~= u then
return false
end
end
for t, u in s do
if r[t] ~= u then
return false
end
end
return true
end
local function r(s, t)
local u = {}
for v, w in s do
if t[v] ~= nil and not q(t[v], w) then
table.insert(u, v)
end
end
table.sort(u)
return u
end
return {
Summarize = n,
Advice = p,
Changes = r,
}
end a.o=function()local c=a.cache.o if not c then c={c=b()}a.cache.o=c end return c.c end end do local function b()
local c= {
Red = {
Options = {
precise = true,
precise_mark = true,
precise_mark_stand = false,
convert_precise_stand = true,
scorching = true,
scorching_score = 250,
xflame = true,
xflame_tokens = 25,
flames = true,
pop_star = false,
gummy_star = false,
bubbles = false,
balloons = false,
marks = false,
honey_tokens = false,
clouds = true,
coconuts = true,
combo = true,
showers = true,
avoid_mobs = true,
priority_tokens = {
Focus = true,
Inspire = true,
Melody = true,
Haste = true,
["Red Boost"] = true,
["Blue Boost"] = true,
["White Boost"] = true,
["Baby Love"] = true,
},
convert_honey = true,
convert_honey_at = 100,
convert_after_boost = true,
boosters_first = true,
stuck_recovery = true,
amulet_prefer = { ["Red Pollen"] = true },
rbc_preset = "Red",
planters_nectar_preset = "Red",
},
Fields = { "Pepper Patch", "Rose Field", "Strawberry Field", "Mushroom Field" },
Masks = { "Demon Mask", "Fire Mask" },
},
Blue = {
Options = {
pop_star = true,
bubbles = true,
balloons = true,
xflame = false,
flames = false,
priority_tokens = {
Focus = true,
Inspire = true,
Melody = true,
Haste = true,
["Blue Boost"] = true,
["Inflate Balloon"] = true,
},
rbc_preset = "Blue",
planters_nectar_preset = "Blue",
},
Fields = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field" },
Masks = { "Diamond Mask", "Bubble Mask" },
},
White = {
Options = {
gummy_star = true,
honey_tokens = true,
xflame = false,
flames = false,
bubbles = false,
priority_tokens = { Focus = true, Inspire = true, Melody = true, Haste = true, ["Baby Love"] = true },
rbc_preset = "White",
planters_nectar_preset = "White",
},
Fields = { "Coconut Field", "Pumpkin Patch", "Pineapple Patch", "Spider Field", "Sunflower Field" },
Masks = { "Gummy Mask" },
},
}
return c
end a.p=function()local c=a.cache.p if not c then c={c=b()}a.cache.p=c end return c.c end end do local function b()
return {
"Comforting",
"Motivating",
"Satisfying",
"Refreshing",
"Invigorating",
}
end a.q=function()local c=a.cache.q if not c then c={c=b()}a.cache.q=c end return c.c end end do local function b()a.g()
local d = a.m()
local e = a.j()
local f = a.n().FieldNames
local g = a.b()
.HttpService
local h = a.o()
local i = a.p()
local j = a.q()
local k = "atlas/_hive_setup.json"
local l = 25
local function m()	local n= {}
local o = ((d.Cache() )).Honeycomb
for p, q in if type(o) == "table" then o else {} do
local r = tonumber(string.sub(tostring(p), 2))
if not r or type(q) ~= "table" then
continue
end
for s, t in q do
local u = tonumber(string.sub(tostring(s), 2))
if not u or type(t) ~= "table" or not t.Type or t.Type == "Empty" then
continue
end
local v= d.BeeTypes:Get(t.Type)
local w = if v then v.ColorType else nil
table.insert(n, {
X = r,
Y = u,
Type = t.Type,
Level = t.Lvl or 1,
Gifted = type(t.Traits) == "table" and table.find(t.Traits, "Gifted") ~= nil,
Color = if w == "Red" or w == "Blue" then w else "White",
Rarity = v and v.Rarity or "Common",
Mutated = type(t.Mutas) == "table" and next(t.Mutas) ~= nil,
})
end
end
return n
end
local function n()
local o = m()
local p = ((d.Cache() )).UnlockedCells
local q = h.Summarize(o, if type(p) == "number" then p else l)
return q, h.Advice(o, q)
end
local function o(p)
local q = i[p]
local r= table.clone(q.Options)
for s, t in q.Fields do
if f[t] then
r.field = t
break
end
end
for s, t in q.Masks do
if table.find(d.Cache().Accessories, t) then
r.convert_default_mask = t
break
end
end
return r
end
local function p()
local q = {}
for r, s in j do
local t = `planters_nectar_{string.lower(s)}`
table.insert(q, t)
table.insert(q, t .. "_p")
table.insert(q, t .. "_min")
end
return q
end
local function q()
local r, s = pcall(function()
return if isfile(k) then g:JSONDecode(readfile(k)) else nil
end)
return if r and type(s) == "table" and next(s) then s else nil
end
local function r(s)
local t = o(s)
local u = h.Changes(t, e.Values )
if #u == 0 then
return 0, `Everything is already set for a {s} hive`
end
local v = q() or {}
local w = table.clone(u)
if table.find(u, "planters_nectar_preset") then
table.move(p(), 1, #j * 3, #w + 1, w)
end
for x, y in w do
if v[y] == nil then
v[y] = e.Values[y]
end
end
local x, y = pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(k, g:JSONEncode(v))
end)
if not x then
return 0, `Nothing changed, your settings could not be saved first: {y}`
end
for z, A in u do
e.Set(A, t[A])
end
return #u, nil
end
local function s()
local t = q()
if not t then
return nil
end
local u = 0
local v = t.planters_nectar_preset
for w, x in t do
if e.Defaults[w] ~= nil and w ~= "planters_nectar_preset" and e.Set(w, x) then
u += 1
end
end
if type(v) == "string" and e.Set("planters_nectar_preset", v, true) then
u += 1
e.SaveConfig()
end
pcall(writefile, k, "{}")
return u
end
local function t()
local u, v = pcall(isfile, k)
return u and v == true
end
return {
Resolve = o,
WasApplied = t,
Read = n,
Apply = r,
Undo = s,
}
end a.r=function()local c=a.cache.r if not c then c={c=b()}a.cache.r=c end return c.c end end do local function b()
local c = a.j()
local d = a.i()
local e = a.f()
local f = a.r()
local g = "Sunflower Field"
local function h()
if f.WasApplied() then
return "", true
end
local i, j = pcall(f.Read)
if not i then
e.Record("read hive", tostring(j))
return ". Your hive could not be read, see Settings > Copy Report For Help", false
elseif j.Color == "Mixed" then
local k = j.Colors
return `. Your hive has {k.Red} red, {k.Blue} blue and {k.White} other bees, `
.. "so pick a setup yourself on the Hive tab",
true
end
local k = f.Apply(j.Color)
if k == 0 then
return "", true
end
return `. Set {k} options for your {j.Color} hive, Hive > Undo Setup puts yours back`, true
end
c.OnChange("quick_start", function()
local i = d.Notify
local j, k = h()
if type(c.Values.field) ~= "string" then
c.Set("field", g)
end
c.Set("convert_honey", true)
c.Set("autofarm", true)
i("Started", `Farming {c.Values.field}{j}`, {
Type = if k then "success" else "warning",
Duration = if j == "" then 4 else 10,
})
end)
c.OnChange("quick_stop", function()
c.Set("autofarm", false)
d.Context.Cancelled = true
d.Humanoid:Move(Vector3.zero, false)
local i = d.Notify
i("Stopped", "Nothing is done until you press Start Farming", { Type = "info" })
end)
return true
end a.s=function()local c=a.cache.s if not c then c={c=b()}a.cache.s=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = d.Context
local f= {}
local g= {}
local h= {}
local i= {}
local j = 0
local function k(l, m, n, o)
local p = 1
while p <= n do
local q = bit32.rshift(p + n, 1)
local r = l[q].Priority
if r < m or (o and r == m) then
p = q + 1
else
n = q - 1
end
end
return p
end
local function l(
m,
n,
o,
p,
q
)
local r = if o then g else f
local s = q or (j + 2)
i[m] = s
j = s
local t = {
Name = m,
SkipConditions = p,
Priority = s,
FN = n,
}
local u = #r
if u == 0 or r[u].Priority <= s then
r[u + 1] = t
return
end
local v = k(r, s, u - 1, true)
table.insert(r, v, t)
end
local function m(n, o)
local p = i[n]
if not p then return end
i[n] = nil
local q= if o then g else f
local r = k(q, p, #q, false)
for s = r, #q do
local t = q[s]
if t.Priority ~= p then
break
end
if t.Name == n then
table.remove(q, s)
break
end
end
end
local function n(o, p, q, r, s)
if s then
h[o] = p or nil
end
if not q or e[r] then
return
end
local t
if p then
local u = i[o]
t = if u then u <= q.Priority else nil
else
t = q.Name == o and i[o] == q.Priority
end
if t then
e[r] = true
end
end
local function o(p)
local q = d.Task1
local r = i[p]
if q and r and r < q.Priority then
e.Cancelled = true
end
end
local function p(q)
local r = d.Task2
local s = i[q]
if r and s and not e.Avoid and not e.Arriving and s < (e.Priority or r.Priority) then
e.Cancelled2 = true
end
end
return {
Queue = f,
Fallback = g,
EnabledTasks = h,
Priorities = i,
Add = l,
Remove = m,
Cancel = n,
CancelTask1 = o,
CancelTask2 = p,
}
end a.t=function()local c=a.cache.t if not c then c={c=b()}a.cache.t=c end return c.c end end do local function b()
local c = a.i()
local d = a.f()
local e= {}
local function f(g)
local h = e[g]
if h then
pcall(task.cancel, h)
e[g] = nil
end
end
local function g(h, i)
f(h)
local j = coroutine.create(function()
local j = getthreadidentity()
local k, l = xpcall(function()
i()
return nil
end, function(k)
return debug.traceback(tostring(k), 2)
end)
setthreadidentity(j)
if e[h] == coroutine.running() then
e[h] = nil
end
if not k then
d.Record(`background {h}`, tostring(l))
local m = c.Notify
m(`Task Failed`, `{h}: {l}`, { Type = "error", Persistent = true })
end
end)
e[h] = j
task.spawn(j)
end
local function h(i)
return e[i]
end
local function i()
for j in e do
f(j)
end
end
return {
Add = g,
Get = h,
Cancel = f,
CancelAll = i,
}
end a.u=function()local c=a.cache.u if not c then c={c=b()}a.cache.u=c end return c.c end end do local function b()
local c = a.i()
local d = c.Context
local e = a.b()
local f = e.UserInputService
local g = e.RunService.Heartbeat
local h = e.RunService.PreRender
local function i(j, k)
if k.Jump then
return true
end
local l = k:GetState()
return l == Enum.HumanoidStateType.Freefall
or l == Enum.HumanoidStateType.Landed
or j:FindFirstChild"Glider"~= nil
end
local function j(k, l)
local m, n = l.X - k.X, l.Z - k.Z
return m * m + n * n
end
local function k(l)
return l.Health == 0 or d.Cancelled == true
end
local function l()
local m= {}
for n, o in getconnections(f.JumpRequest) do
table.insert(m, o)
o:Disable()
end
c.Humanoid.Jump = true
for n, o in m do o:Enable() end
end
local function m(n, o)
local p = os.clock() + 4
while not k(o) and os.clock() < p do
if not i(n, o) then
return true
end
g:Wait()
end
return false
end
local function n(o, p, q, r)
local s, t = q.X, q.Z
while not k(o) do
local u = p.Position
local v, w = s - u.X, t - u.Z
if v * v + w * w < 16 or r <= 0 then
return true
end
o:Move(Vector3.new(v, 0, w).Unit, false)
r -= h:Wait()
end
return false
end
local o = 6
local function p(
q,
r,
s,
t,
u,
v,
w,
x
)
local y = t * t
local z = not w and not x
local A, B, C = s.X, s.Y, s.Z
local D, E, F = 0, 0, 0
local G = r.Position
local H = G
while not k(q) and not (x and d.Cancelled2) do
local I, J = A - H.X, C - H.Z
local K = if u then B - H.Y else 0
local L = I * I + J * J
if L + K * K < y then
return true
end
if v and w and w > H.Y + 2 then
if L > j(H, v) then
return true
end
end
if (z and D >= 6) or (E > 0.1 and F >= o) or L == 0 then
break
end
q:Move(Vector3.new(I, 0, J).Unit, false)
local M = h:Wait()
D += M
H = r.Position
if D > 0.2 and (H - G).Magnitude < 0.1 then
E += M
F += 1
if not z and E > 0.1 and F >= o then
break
end
else
G = H
E, F = 0, 0
end
end
return false
end
local function q(
r,
s,
t,
u,
v,
w
)
local x = p(r, s, t, w or 4, false, u, v)
local y = 0
for z = 1, 12 do
local A = s.Position.Y
if x or y >= 3 or k(r) or t.Y < A + 3 then
break
end
l()
x = p(r, s, t, 4, false, u, v)
y = if s.Position.Y > A + 1 then 0 else y + 1
end
return x
end
return {
InAir = i,
HorizontalDistanceSquared = j,
Stopped = k,
Jump = l,
WaitUntilLanded = m,
MoveTowardFor = n,
WalkTo = p,
WalkRoute = q,
}
end a.v=function()local c=a.cache.v if not c then c={c=b()}a.cache.v=c end return c.c end end do local function b()
local c = a.i()
local d = a.v().Stopped
local e = a.b()
local f = e.UserInputService
local g = e.RunService.Heartbeat
local h = e.LocalPlayer
local function i()
return f.MouseBehavior == Enum.MouseBehavior.LockCenter
end
local function j()
local k = h.PlayerGui.ShiftLockButton.MouseLockLabel
if k.Visible then
return k
else
local l = h.PlayerGui:FindFirstChild"ControlGui"
local m = l and l:FindFirstChild"BottomLeftControl"
local n = m and m:FindFirstChild"MouseLockLabel"
if n and n:IsA"ImageButton"then
return n
end
end
return nil
end
local function k(l)
if l == i() then
return true
end
local m = c.Humanoid
local n = j()
if not n then
UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
local o = os.clock() + 1
while not n and os.clock() < o and g:Wait() do
if d(m) then
return false
end
n = j()
end
end
if n then
firesignal(n.MouseButton1Click)
return true
end
return false
end
return {
ShiftLock = k,
}
end a.w=function()local c=a.cache.w if not c then c={c=b()}a.cache.w=c end return c.c end end do local function b()
local c = a.n().Find
return function(d, e, f, g)
if e.Field then
return e.Field
end
local h = c(d)
if not h then
f[g] = nil
end
e.Field = h
return h
end
end a.x=function()local c=a.cache.x if not c then c={c=b()}a.cache.x=c end return c.c end end do local function b()
return nil
end a.y=function()local c=a.cache.y if not c then c={c=b()}a.cache.y=c end return c.c end end do local function b()a.g()
return function(d)
d.Balloon = {}
end
end a.z=function()local c=a.cache.z if not c then c={c=b()}a.cache.z=c end return c.c end end do local function b()a.g()
return function(d)
d.Bloom = {}
end
end a.A=function()local c=a.cache.A if not c then c={c=b()}a.cache.A=c end return c.c end end do local function b()a.g()
return function(d)
d.Cloud = {}
end
end a.B=function()local c=a.cache.B if not c then c={c=b()}a.cache.B=c end return c.c end end do local function b()a.g()
return function(d)
d.DupedIdMap = {}
d.DupedTokens = {}
d.DupedBear = {}
d.DupedSmiley = {}
end
end a.C=function()local c=a.cache.C if not c then c={c=b()}a.cache.C=c end return c.c end end do local function b()a.g()
return function(d)
d.Leaves = {}
d.Sparkles = {}
d.AntFire = {}
end
end a.D=function()local c=a.cache.D if not c then c={c=b()}a.cache.D=c end return c.c end end do local function b()a.g()
return function(d)
d.Mark = {}
d.PreciseMark = {}
end
end a.E=function()local c=a.cache.E if not c then c={c=b()}a.cache.E=c end return c.c end end do local function b()a.g()
return function(d)
d.KillTime = {}
d.Mob = {}
d.Aphid = {}
d.StickBug = {}
d.Snowbear = {}
d.WindyMob = {}
d.Commando = {}
end
end a.F=function()local c=a.cache.F if not c then c={c=b()}a.cache.F=c end return c.c end end do local function b()
local c = 2
local d = 0.15
local e = 6
local f = 2
local function g(
h,
i,
j,
k,
l,
m
)
if j <= 0 then
return {}
end
local n= m or function()
return false
end
local o = table.clone(k)
if #o > e then
table.sort(o, function(p, q)
local r, s, t, u = p.X - h, p.Z - i, q.X - h, q.Z - i
return r * r + s * s < t * t + u * u
end)
for p = #o, e + 1, -1 do
o[p] = nil
end
end
local p= {}
local q, r = 0, math.huge
local s= {}
local t= {}
local u = table.clone(l)
local function v(w, x, y, z)
if z > q or z == q and y < r and z > 0 then
p = table.clone(t)
q, r = z, y
end
for A, B in o do
if s[A] then
continue
end
local C, D = B.X - w, B.Z - x
local E = math.max(math.sqrt(C * C + D * D) - c, 0) / j
local F = y + E
local G = n(w, x, B.X, B.Z)
if F + d > B.Left or G then
continue
end
local H = B.Group
local I = (u[H] or 1) - 1
s[A] = true
u[H] = I
table.insert(t, B.ID)
v(B.X, B.Z, F, z + 1 + (if I == 0 then f else 0))
table.remove(t)
u[H] = I + 1
s[A] = false
end
end
v(h, i, 0, 0)
return p
end
local h = 0.3
local i, j = 0.25, 0.9
local k = 0.85
local l = 0.1
local function m()
local n = h
local o = 0.5
local p= {}
local q= {}
local r = {}
local function s()
return math.clamp(n * 1.3 + 0.1, i, j)
end
r.Reached=function(t, u)
p[t] = u
end
r.Touched=function(t, u)
local v = p[t]
if v then
n = n * 0.8 + math.clamp(u - v, 0, j) * 0.2
end
if not q[t] then
o = o * 0.85 + 0.15
end
p[t], q[t] = nil, nil
end
r.Waiting=function(t, u)
local v = p[t]
if not v then
return false
elseif u - v < s() then
return true
end
if not q[t] then
q[t] = true
o *= 0.85
end
p[t] = nil
return false
end
r.Forget=function(t)
p[t], q[t] = nil, nil
end
r.Stay=function()
return if o >= k then 0 else l
end
r.Sure=function()
return o
end
return r
end
local n = 60
local o = 10
local p = 10
local function q(r, s, t, u)
if not r or not s or s < o then
return true
end
local v = n - (t - r)
return v <= math.clamp((u or p) * 2, 20, 40)
end
local function r(s, t, u, v)
if not s or not t or t < o then
return false
end
local w = n - (u - s)
return w > math.clamp((v or p) * 2, 20, 40) + 10
end
local function s(t, u)
if u < 1 or u > 60 then
return t
end
return if t then t * 0.7 + u * 0.3 else u
end
local function t(
u,
v,
w
)
local x = #u
local y = v * v + 0.01
local z
local A, B = 0, math.huge
local function C(D, E)
local F, G, H, I = 0, 0, 0, 0
for J = 1, x do
if F + x - J + 1 < A then
return
end
local K = u[J]
local L, M = K.X - D, K.Z - E
local N = L * L + M * M
if N <= y then
F += 1
G += N
H += K.X
I += K.Z
end
end
if F == 0 or F < A then
return
end
local J, K = H / F, I / F
local L, M = 0, 0
for N = 1, x do
local O, P = u[N].X - J, u[N].Z - K
local Q = O * O + P * P
if Q <= y then
L += 1
M += Q
end
end
if L >= F then
F, G, D, E = L, M, J, K
end
if (F > A or G < B - 0.01) and (not w or w(D, E)) then
z = { X = D, Z = E }
A, B = F, G
end
end
for D = 1, x do
C(u[D].X, u[D].Z)
end
for D = 1, x - 1 do
for E = D + 1, x do
local F, G = u[D], u[E]
local H, I = G.X - F.X, G.Z - F.Z
local J = H * H + I * I
if J > 4 * v * v or J < 0.01 then
continue
end
local K, L = (F.X + G.X) / 2, (F.Z + G.Z) / 2
local M = math.sqrt(math.max(v * v - J / 4, 0) / J)
C(K - I * M, L + H * M)
C(K + I * M, L - H * M)
end
end
return z, A
end
return {
NewConfirm = m,
Route = g,
NeedsPrecision = q,
CanSpareForMark = r,
Gap = s,
BestSpot = t,
}
end a.G=function()local c=a.cache.G if not c then c={c=b()}a.cache.G=c end return c.c end end do local function b()a.g()
local d = a.G().NewConfirm
return function(e)
e.Avoid = {}
e.Shower = {}
e.Lob = {}
e.Bubble = {}
e.CogSaw = {}
e.Flame = {}
e.CrabCoconut = {}
e.ComboCoconut = {}
e.Coconut = {}
e.Precise = {}
e.PreciseGroup = {}
e.PreciseConfirm = d()
e.Guiding = {}
e.Fuzzbomb = {}
end
end a.H=function()local c=a.cache.H if not c then c={c=b()}a.cache.H=c end return c.c end end do local function b()a.g()
return function(d)
d.Puffshroom = {}
end
end a.I=function()local c=a.cache.I if not c then c={c=b()}a.cache.I=c end return c.c end end do local function b()a.g()
local function d()
return (setmetatable({}, { __mode = "v" }) )
end
return function(e)
e.RbcMobsIdToBucket = d()
e.GoldCog = d()
e.Cog = d()
e.CogTurret = d()
e.Mech = d()
e.MegaMech = d()
e.PartyCog = d()
e.PartyCogTurret = d()
e.PartyMech = d()
e.PartyMegaMech = d()
end
end a.J=function()local c=a.cache.J if not c then c={c=b()}a.cache.J=c end return c.c end end do local function b()a.g()
return function(d)
d.Sprout = {}
end
end a.K=function()local c=a.cache.K if not c then c={c=b()}a.cache.K=c end return c.c end end do local function b()a.g()
local function d()
return {
Token = {},
PriorityToken = {},
PriorityTokenLoot = {},
TreatToken = {},
TokenLink = {},
BuffToken = {},
Petal = {},
}
end
return function(e)
local f = { None = d() }
for g, h in workspace.FlowerZones:GetChildren() do
f[h.Name] = d()
end
e.Field = f
e.TokensIdMap = {}
e.Rare = {}
e.FestiveGift = {}
end
end a.L=function()local c=a.cache.L if not c then c={c=b()}a.cache.L=c end return c.c end end do local function b()a.g()
local d= (setmetatable({}, { __mode = "k" }) )
local e= {}
local f = {
a.y(),
a.z(),
a.A(),
a.B(),
a.C(),
a.D(),
a.E(),
a.F(),
a.H(),
a.I(),
a.J(),
a.K(),
a.L(),
}
for g, h in f do
h(e)
end
return {
Items = e,
List = d,
}
end a.M=function()local c=a.cache.M if not c then c={c=b()}a.cache.M=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.j().State
local f = a.u()
local g = a.b()
local h = g.RunService
local i = g.UserInputService
local j = a.w().ShiftLock
local k = a.m()
.GetBuffInfo
local l = a.x()
local m = a.M().Items
local n = m.Bubble
local o = m.Balloon
local p = m.Bloom
local q = m.Flame
local r= {
North = Vector3.new(0, 0, -1),
West = Vector3.new(-1, 0, 0),
South = Vector3.new(0, 0, 1),
East = Vector3.new(1, 0, 0),
}
local function s()
local t = false
local u = 0
while h.Heartbeat:Wait() do
if d.Status == "farm" then
local v = i.MouseBehavior == Enum.MouseBehavior.LockCenter
if t and not v then
u = os.clock() + 2
end
t = v
local w = d.FieldName
local x = d.FieldPosition
if not w or not x then
continue
end
local y = d.Root
local z = y.Position
local A, B
local C = e.face_bubbles
local D = e.face_gbubbles
if C or D then
for E, F in n do
if not C and not F.Gold then
continue
end
local G = F.Position
if l(G, F, n, E) ~= w then
continue
end
local H = G.X - z.X
local I = G.Z - z.Z
local J = H * H + I * I
if J > 36 and (not B or J > B) then
A = G
B = J
end
end
end
local E = e.face_balloons
local F = e.face_gballoons
if (E or F) and k"Tidal Surge"then
for G, H in o do
if not E and H.Body.BrickColor.Name ~= "Gold" then
continue
end
local I = H.Body.Position
if l(I, H, o, G) ~= w then
continue
end
local J = I.X - z.X
local K = I.Z - z.Z
local L = J * J + K * K
if L > 25 and (not B or L > B) then
A = I
B = L
end
end
end
if e.face_blooms then
for G, H in p do
local I = H.Position
if l(I, H, p, G) ~= w then
continue
end
local J = I.X - z.X
local K = I.Z - z.Z
local L = J * J + K * K
if L > 36 and (not B or L > B) then
A = I
B = L
end
end
end
if e.face_fires then
if e.face_refresh then
local G = false
local H
for I, J in q do
if not J.Active or J.Dark or l(I, J, q, I) ~= w then
continue
end
local K = J.End - os.clock()
local L = I.X - z.X
local M = I.Z - z.Z
local N = L * L + M * M
if K > 3 and N < 900 then
G = true
end
if N > 25 then
if
K < 3
and N < 900								and (not B or not H or N < B)
then
H = true
A = I
B = N
elseif not B or not H and N < B then
H = nil
A = I
B = N
end
end
end
if A and H then
d.StopDig = nil
else
d.StopDig = G
end
else
for G, H in q do
if not H.Active or H.Dark or l(G, H, q, G) ~= w then
continue
end
local I = G.X - z.X
local J = G.Z - z.Z
local K = I * I + J * J
if K > 25 and (not B or K > B) then
A = G
B = K
end
end
end
end
if not A and e.face_center then
local G = x.X - z.X
local H = x.Z - z.Z
local I = G * G + H * H
if I > 36 then
A = x
end
end
if e.face_method == "BodyGyro" then
local G = d.Gyro
if not G or not G.Parent then
G = Instance.new"BodyGyro"
d.Gyro = G
G.D = 0
G.P = 5000
G.Parent = y
end
if A or e.face_direction then
local H = if A
then A
else z + (r[e.face_direction_dir] or r.North)
d.Humanoid.AutoRotate = false
G.MaxTorque = Vector3.new(0, math.huge, 0)
G.CFrame = CFrame.new(z, H)
else
d.Humanoid.AutoRotate = true
G.MaxTorque = Vector3.new(0, 0, 0)
end
elseif (A or e.face_direction) and os.clock() >= u then
local G = if A
then Vector3.new(A.X - z.X, 0, A.Z - z.Z).Unit
else r[e.face_direction_dir] or r.North
local H = y.Position
local I = H - G * 12 + Vector3.new(0, 8, 0)
j(true)
local J = workspace.CurrentCamera
J.CFrame = CFrame.lookAt(I, H)
end
else
t = false
d.StopDig = nil
local v = d.Gyro
if v then
d.Humanoid.AutoRotate = true
v:Destroy()
d.Gyro = nil
else
j(false)
end
end
end
end
return function(t)
if t and not f.Get"face"then
f.Add("face", s)
elseif
not t
and not e.face_balloons
and not e.face_gballoons
and not e.face_bubbles
and not e.face_gbubbles
and not e.face_blooms
and not e.face_center
and not e.face_direction
and not e.face_fires
then
f.Cancel"face"
j(false)
d.StopDig = false
local u = d.Gyro
if u then
d.Humanoid.AutoRotate = true
u:Destroy()
d.Gyro = nil
end
end
end
end a.N=function()local c=a.cache.N if not c then c={c=b()}a.cache.N=c end return c.c end end do local function b()
local c = a.M().Items
local d = a.h()
local e = a.b()
.LocalPlayer.PlayerGui.ScreenGui.Alerts
local f = a.n().FieldNames
local g = 0
local function h(i)	if not string.find(i, "Science Bear", 1, true) then
return false
end
return string.find(i, "I've managed to corrupt", 1, true) ~= nil
or string.find(i, "It seems I was able to corrupt", 1, true) ~= nil
or string.find(i, "Ah ha! My device is glitching out", 1, true) ~= nil
end
local function i(j)
if not j:IsA"TextLabel"then
return
end
task.defer(function()
if not j.Parent or not d.Get"alerts"then
return
end
local k = j.Text
if not h(k) then return end
local l
for m in f do
if string.find(k, m, 1, true) then
l = m
break
end
end
if l then
c.CorruptedField = l
local m = os.clock() + 240
g = m
task.delay(240, function()
if g == m and c.CorruptedField == l then
c.CorruptedField = nil
end
end)
end
end)
end
return function(j)
if j and not d.Get"alerts"then
d.Add("alerts", e.ChildAdded:Connect(i))
elseif not j then
d.Disconnect"alerts"
g = 0
c.CorruptedField = nil
end
end
end a.O=function()local c=a.cache.O if not c then c={c=b()}a.cache.O=c end return c.c end end do local function b()
local c = a.i()
local d = a.j().State
local e = a.h()
local f = a.b()
.LocalPlayer.Name
local g = a.M().Items
local h = g.Balloon
local function i(j)
local k = j:WaitForChild("PlayerName", 2)
if not k or not k:IsA"StringValue"or k.Value ~= f or not c.Active then return end
local l = j:WaitForChild("BalloonBody", 2)
if not l or not l:IsA"Part"or not c.Active then return end
h[j] = {
Body = l,
}
end
local function j(k)
h[k] = nil
end
return function()
local k = d.balloons
or d.face_balloons
or d.face_gballoons
or d.hide_balloons
if k and not e.Get"balloons1"then
local l = workspace.Balloons:FindFirstChild"FieldBalloons"
if l then
e.Add("balloons1", l.ChildAdded:Connect(i))
e.Add("balloons2", l.ChildRemoved:Connect(j))
for m, n in l:GetChildren() do
task.spawn(i, n)
end
end
elseif not k then
e.Disconnect"balloons1"
e.Disconnect"balloons2"
table.clear(h)
end
end
end a.P=function()local c=a.cache.P if not c then c={c=b()}a.cache.P=c end return c.c end end do local function b()
local c = a.t()
local d = a.h()
local e = a.i()
local f = a.j().State
local g = a.M().Items
local h = g.Cloud
local function i(j)
local k = j:WaitForChild("Plane", 2)
if not k or not k:IsA"Part"or not e.Active then return end
h[j] = {
Plane = k,
}
c.EnabledTasks.clouds = true
c.CancelTask2"clouds"
end
local function j(k)
h[k] = nil
end
return function()
local k = f.clouds
if k and not d.Get"clouds1"then
local l = workspace:FindFirstChild"Clouds"
if l then
d.Add("clouds1", l.ChildAdded:Connect(i))
d.Add("clouds2", l.ChildRemoved:Connect(j))
for m, n in l:GetChildren() do
task.spawn(i, n)
end
end
elseif not k then
d.Disconnect"clouds1"
d.Disconnect"clouds2"
table.clear(h)
c.EnabledTasks.clouds = nil
end
end
end a.Q=function()local c=a.cache.Q if not c then c={c=b()}a.cache.Q=c end return c.c end end do local function b()
local c = a.j().State
local d = a.M().Items
local e = a.h()
local f = a.t()
local g = d.Leaves
local h = d.Sparkles
local i = d.AntFire
local function j(k)
local l = k.Name
local m = k.Parent
if not m then
return
end
if l == "FireParticles" then
i[m] = true
elseif m:IsA"BasePart"then
if l == "LeafBurst" then
g[m] = {}
if c.leaves then
f.EnabledTasks.leaves = true
f.CancelTask2"leaves"
end
elseif l == "Sparkles" then
h[m] = {}
end
end
end
local function k(l)
local m = l.Name
local n = l.Parent
if not n then
return
end
if m == "FireParticles" then
i[n] = nil
elseif n:IsA"BasePart"then
if m == "LeafBurst" then
g[n] = nil
elseif m == "Sparkles" then
h[n] = nil
end
end
end
return function()
if not c.leaves then
table.clear(g)
table.clear(h)
f.EnabledTasks.leaves = nil
end
if not c.ant and not c.quest_ants then
table.clear(i)
end
local l = c.leaves or c.ant or c.quest_ants
if l and not e.Get"flowers1"then
local m = workspace:FindFirstChild"Flowers"
if m then
e.Add("flowers1", m.DescendantAdded:Connect(j))
e.Add("flowers2", m.DescendantRemoving:Connect(k))
for n, o in m:GetDescendants() do
j(o)
end
end
elseif not l then
e.Disconnect"flowers1"
e.Disconnect"flowers2"
end
end
end a.R=function()local c=a.cache.R if not c then c={c=b()}a.cache.R=c end return c.c end end do local function b()a.g()
local d = a.m()
.Events
local e = a.h()
local f = a.j().State
local g = a.M().Items
local h = a.t()
local i = h.CancelTask2
local function j()
if f.xflame then
i"xflamelineup"	end
end
local function k(l)
for m, n in l do
if m == "X-Flame" then
local o = n.Action
if o == "Use" then
g.XFlame = nil
g.XFlameActive = os.clock() + 12
i"xflame"
elseif o == "Update" then
g.XFlame = n.Values[1]
j()
elseif o == "Remove" then
g.XFlame = nil
end
elseif m == "Scorching Star" then
local o = n.Action
if o == "Update" then
g.Scorching = n.Values[1]
j()
elseif o == "Remove" or o == "Use" then
g.Scorching = nil
end
end
end
end
return function()
local l = f.scorching or f.xflame
h.EnabledTasks.xflame = f.scorching or nil
h.EnabledTasks.xflamelineup = f.xflame or nil
if l and not e.Get"passives"then
local m = d.PlayerAbilityEvent.OnClientEvent
e.Add("passives", m:Connect(k))
elseif not l then
g.XFlame = nil
g.XFlameActive = nil
g.Scorching = nil
e.Disconnect"passives"
end
end
end a.S=function()local c=a.cache.S if not c then c={c=b()}a.cache.S=c end return c.c end end do local function b()
local c = a.i()
local d = c.Context
local e = a.j().State
local f = a.h()
local g = a.n().Find
local h = a.t()
local i = h.EnabledTasks
local j = a.M().Items
local k = j.Sprout
local l = {
["Sage green"] = 1,
["Light grey metallic"] = 2,
["Medium blue"] = 3,
Alder = 4,
}
local m= {
"Basic",
"Rare",
"Moon",
"Gummy",
"Epic+",
}
local function n(o)
if o.Name ~= "Sprout" or not o:IsA"MeshPart"then
return
end
local p = o.Position
local q = g(p)
if not q then
return
end
i.sprouts = true
local r = l[o.BrickColor.Name] or 5
k[o] = {
Rarity = r,
RarityName = m[r],
Pos = p,
Field = q,
}
local s = c.Task1
if j.SproutLooting or not s then
return
end
local t = j.SproutCurrentRarity
local u = h.Priorities.sprouts
if
(s.Name ~= "sprouts" or not t) and u and u < s.Priority
or s.Name == "sprouts" and t and r > t
then
j.SproutCurrentRarity = nil
d.Cancelled = true
end
end
local function o(p)
if p.Name == "Sprout" then
k[p] = nil
end
end
return function()
local p = e.sprouts_enabled or e.sprouts_plant
if p and not f.Get"sprouts1"then
local q = workspace:FindFirstChild"Sprouts"
if q then
f.Add("sprouts1", q.ChildAdded:Connect(n))
f.Add("sprouts2", q.ChildRemoved:Connect(o))
for r, s in q:GetChildren() do
n(s)
end
end
elseif not p then
table.clear(k)
i.sprouts = nil
f.Disconnect"sprouts1"
f.Disconnect"sprouts2"
end
j.SproutCurrentRarity = nil
j.SproutLooting = nil
if e.sprouts_plant then
i.sprouts = true
end
local q = c.Task1
h.Cancel("sprouts", i.sprouts, q, "Cancelled")
if not p and q and q.Name == "sprouts" then
d.Cancelled = true
end
end
end a.T=function()local c=a.cache.T if not c then c={c=b()}a.cache.T=c end return c.c end end do local function b()
return function(c)
local d = (_G ).atlas_replaced
if not d then
for e, f in getconnections(c) do
local g, h = pcall(function()
return f.Function
end)
if g and type(h) == "function" then
return h
end
end
end
local e
e = function(...)
local f = if d then d[e] else nil
if f then
return f(...)
end
return nil
end
c:Connect(function(...)
e(...)
end)
return e
end
end a.U=function()local c=a.cache.U if not c then c={c=b()}a.cache.U=c end return c.c end end do local function b()
local c = a.U()
a.g()
local e = a.t()
local f = a.j().State
local g = a.M()
local h = g.List
local i = g.Items.Bloom
local j = a.m()
.Events
local k = c(j.PoppablePlant_Spawn.OnClientEvent)
local l = c(j.PoppablePlant_Update.OnClientEvent)
local m = c(j.PoppablePlant_Remove.OnClientEvent)
local n local o
local p
local function q(r, ...)
local s = f.blooms or f.quest_near_blooms
if s or f.face_blooms then
i[r.ID] = {
Position = r.Pos,
Petals = r.Petals,
}
if s then
e.EnabledTasks.blooms = true
e.CancelTask2"blooms"
end
end
if not f.hide_blooms then
return n(r, ...)
end
end
local function r(...)
if not f.hide_blooms then
return o(...)
end
end
local function s(t, ...)
i[t] = nil
return p(t, ...)
end
return function()
if k and l and m then
local t = isfunctionhooked(k)
if
not f.blooms
and not f.quest_near_blooms
and not f.face_blooms
and not f.hide_blooms
then
if t then
for u, v in { k, l, m } do
restorefunction(v)
h[v] = nil
end
end
table.clear(i)
elseif not t then
n = hookfunction(k, newcclosure(q))
h[k] = true
o = hookfunction(l, newcclosure(r))
h[l] = true
p = hookfunction(m, newcclosure(s))
h[m] = true
end
end
end
end a.V=function()local c=a.cache.V if not c then c={c=b()}a.cache.V=c end return c.c end end do local function b()
local c= {
["Brown Bear Morph"] = "rbxassetid://1472425802",
["Panda Bear Morph"] = "rbxassetid://1472580249",
["Polar Bear Morph"] = "rbxassetid://1472532912",
["Mother Bear Morph"] = "rbxassetid://2032949183",
["Black Bear Morph"] = "rbxassetid://1472491940",
["Science Bear Morph"] = "rbxassetid://1489734171",
["Gummy Bear Morph"] = "rbxassetid://1837410537",
}
return c
end a.W=function()local c=a.cache.W if not c then c={c=b()}a.cache.W=c end return c.c end end do local function b()
local c = a.U()
a.g()
local e = a.t()
local f = a.j().State
local g = a.W()
local h = a.M()
local i = h.List
local j = h.Items
local k = a.m()
.Events
local l = c(k.DupedTokenCreate.OnClientEvent)
local m = c(k.DupedTokenDestroy.OnClientEvent)
local n = c(k.DupedTokenCharge.OnClientEvent)
local o = c(k.DupedTokenUncharge.OnClientEvent)
local p local q
local r
local s
local t = j.DupedIdMap
local u = j.DupedTokens
local v = j.DupedBear
local w = j.DupedSmiley
local x = {
Bucket = v,
Task = "dupedbear",
}
local y = {
Bucket = w,
Task = "dupedsmiley",
}
local z = {
Bucket = u,
Task = "dupedtokens",
}
local A= {
["rbxassetid://5877939956"] = y,
}
for B, C in g do
A[C] = x
end
local function B(C)
if f.duped_tokens or f.quest_duped_tokens or f.smiley then
local D = A[C.Icon] or z
local E = D.Bucket
local F = D.Task
local G = C.ID
local H = os.clock()
local I = H + (C.EndTime - workspace.ServerTime.Value)
local J = if D == z then string.match(C.Icon, "%d+") else nil
local K= {
Position = C.Pos,
Icon = C.Icon,
IconId = J,
Start = H,
End = I,
Bucket = E,
}
E[G] = K
t[G] = K
local L = if D == y
then f.smiley
else f.duped_tokens or f.quest_duped_tokens
if L then
e.EnabledTasks[F] = true
if D ~= z then
task.delay(I - H - 4, function()
e.CancelTask2(F)
end)
else
e.CancelTask2(F)
end
end
end
if not f.hide_duped_tokens then
return p(C)
end
end
local function C(D, E)
local F = t[D]
if F then
t[D] = nil
local G = F.Bucket
G[D] = nil
end
return q(D, E)
end
local function D(E)
local F = t[E]
if F and not F.ChargeStart then
F.ChargeStart = os.clock()
end
if not f.hide_duped_tokens then
return r(E)
end
end
local function E(F)
local G = t[F]
if G then
G.ChargeStart = nil
end
if not f.hide_duped_tokens then
return s(F)
end
end
return function()
if l and m and n and o then
local F = isfunctionhooked(l)
local G = f.duped_tokens or f.quest_duped_tokens
if not G then
e.EnabledTasks.dupedbear = nil
e.EnabledTasks.dupedtokens = nil
end
if not f.smiley then
e.EnabledTasks.dupedsmiley = nil
end
if not G and not f.smiley and not f.hide_duped_tokens then
if F then
for H, I in { l, m, n, o } do
restorefunction(I)
i[I] = nil
end
end
table.clear(t)
table.clear(u)
table.clear(v)
table.clear(w)
elseif not F then
p = hookfunction(l, newcclosure(B))
i[l] = true
q = hookfunction(m, newcclosure(C))
i[m] = true
r = hookfunction(n, newcclosure(D))
i[n] = true
s = hookfunction(o, newcclosure(E))
i[o] = true
end
end
end
end a.X=function()local c=a.cache.X if not c then c={c=b()}a.cache.X=c end return c.c end end do local function b()
local c = a.U()
a.g()
local e = a.i()
local f = a.j().State
local g = a.b()
.LocalPlayer
local h = a.M()local i = h.List
local j = h.Items.Mark
local k = h.Items.PreciseMark
local l = "http://www.roblox.com/asset/?id=8173559749"
local m = a.m()
.Events
local n = c(m.StationEvent.OnClientEvent)
local o
local function p(q, r, ...)
if r == "Spawn" then
if not f.hide_marks then
o(q, r, ...)
end
local s = q
local t = s.Model
local u = s.Id
if f.hide_marks then
t:Destroy()
end
if s.Targets then
local v = false
for w, x in s.Targets do
if x == g then
v = true
break
end
end
if not v then
return
end
end
local v = t:WaitForChild("Base", 1)
if not v or not v:IsA"Part"or not e.Active then
return
end
j[u] = {
Position = v.Position,
Radius = s.Radius,
Model = t,
}
local w = t:WaitForChild("Sign", 1)
local x = if w then w:WaitForChild("FrontDecal", 1) else nil
if not x or not x:IsA"Decal"or not e.Active then
return
end
if x.Texture == l then
k[u] = true
end
else
if r == "AnimDestroy" then
local s = q
local t = s.Id
j[t] = nil
k[t] = nil
end
if r == "AnimDestroy" or not f.hide_marks then
return o(q, r, ...)
end
end
end
return function()
if n then
if f.hide_marks then
for q, r in j do
if r then
local s = r.Model
if s then
s:Destroy()
end
end
end
end
local q = isfunctionhooked(n)
if
not f.marks
and not f.hide_marks
and not f.smiley_marks
and not f.scorching
and not f.precise_mark_stand
then
if q then
restorefunction(n)
i[n] = nil
end
table.clear(j)
table.clear(k)
elseif not q then
o = hookfunction(n, newcclosure(p))
i[n] = true
end
end
end
end a.Y=function()local c=a.cache.Y if not c then c={c=b()}a.cache.Y=c end return c.c end end do local function b()a.g()
local d = a.j()
local e = d.OnChange
local f = d.State
local g = a.i()
local h = g.Context
local i = a.t()
local j = i.EnabledTasks
local k = a.N()
local l = a.O()
local m = a.P()
local n = a.Q()
local o = a.R()
local p = a.S()
local q = a.T()
local r = a.V()
local s = a.X()
local t = a.Y()
do
e("field", function(u)
local v = g.Task1
if u and v and v.Name == "set_field" then
h.Cancelled = true
end
end)
do
local function u(v)
m()
k(v)
end
for v, w in { "face_balloons", "face_gballoons" } do
e(w, u)
end
for v, w in { "face_bubbles", "face_gbubbles", "face_center", "face_direction", "face_fires" } do
e(w, k)
end
e("face_blooms", function(v)
r()
k(v)
end)
end
end
do
local u = {
"fuzzbombs",
"combo",
"coconuts",
"showers",
}
for v, w in u do
e(w, function(x)
if not x then
j[w] = nil
end
end)
end
local function v()
j.interrupt = f.scorching or f.pop_star or f.gummy_star or nil
end
local function w()
if not f.bubbles and not f.pop_star then
j.bubbles = nil
end
end
e("gummy_star", v)
e("bubbles", w)
e("pop_star", function()
w()
v()
end)
e("clouds", n)
e("leaves", o)
local function x()
j.overlap = f.balloons or f.marks or nil
end
e("balloons", function()
m()
x()
end)
e("marks", function()
t()
x()
end)
for y, z in { "hide_marks", "smiley_marks", "precise_mark_stand" } do
e(z, t)
end
e("scorching", function()
p()
t()
v()
end)
e("xflame", p)
for y, z in { "smiley", "duped_tokens", "hide_duped_tokens" } do
e(z, s)
end
e("quest_duped_tokens", function()
s()
l(f.quest_duped_tokens)
end)
e("blooms", function(y)
r()
if not y and not f.quest_near_blooms then
j.blooms = nil
end
end)
e("hide_blooms", r)
end
e("sprouts_enabled", q)
e("sprouts_plant", q)
return true
end a.Z=function()local c=a.cache.Z if not c then c={c=b()}a.cache.Z=c end return c.c end end do local function b()
return true
end a._=function()local c=a.cache._ if not c then c={c=b()}a.cache._=c end return c.c end end do local function b()
return true
end a.aa=function()local c=a.cache.aa if not c then c={c=b()}a.cache.aa=c end return c.c end end do local function b()
local c = a.j().State
local d = a.M().List
local e = a.m()
.SetBeequipFile
local f
local function g(h, i)
f(h, i)
local j = i:GetQuality()
if j then
h.GeneralInfoGuiBox.BoxQuality.TextLabel.Text = string.format("%.2f★", j * 5)
end
end
return function()
local h = isfunctionhooked(e)
if not c.bq_real_pot then
if h then
restorefunction(e)
d[e] = nil
end
elseif not h then
f = hookfunction(e, newcclosure(g))
d[e] = true
end
end
end a.ab=function()local c=a.cache.ab if not c then c={c=b()}a.cache.ab=c end return c.c end end do local function b()
local c = a.b()
.ReplicatedStorage
local d = a.j().State
local e = a.M().List
local f = (require(c.WaxTypes) )local g = (require(c.BeeStats.BeeStatMods) )
local h = (require(c.StatModifiers) )
local i = ((require(c.Gui.BeequipMenus.BeequipInspector) )).UpdateWaxWindow
local j = 32
local k
for l, m in debug.getupvalues(i) do
if type(m) == "function" and debug.info(m, "n") == "buildWaxButton" then
k = m
end
end
local l
local m
local n
local o
local function p(q)
local r = {}
local s, t, u = q:GenerateModifiers()
for v, w in s or {} do
if w.FromUpgrade then
local x = g.GetType(w.Stat)
r[w.Stat] = {
Amount = w.FromUpgrade,
Describe = function(y)
return (x.Desc{ Stat = w.Stat, Value = if x.Op == "Mul" then y + 1 else y })
end,
}
end
end
for v, w in t or {} do
if w.FromUpgrade then
local function x(y)
local z = { Type = w.Type, Op = w.Op, Params = w.Params, Value = y }
return `[Hive Bonus] {(h.Description(z))}`
end
r[x(1)] = { Amount = w.FromUpgrade, Describe = x }
end
end
for v, w in u or {} do
if w[2] then
r[`ability {w[1]}`] = {
Amount = 1,
Describe = function()
return `+Ability: {w[1]}`
end,
}
end
end
return r
end
local function q(r, s)
local t = p(r)
local u = {}
local v = {}
for w = 1, j do
local x = r:Clone()
x:AppendWaxHistory{ s.ID, true, w }
for y, z in p(x) do
local A = t[y]
local B = z.Amount - (if A then A.Amount else 0)
if B < 1e-6 then
continue
end
local C = u[y]
if not C then
C = { Key = y, Count = 0, Min = B, Max = B, Describe = z.Describe }
u[y] = C
table.insert(v, C)
end
C.Count += 1
C.Min = math.min(C.Min, B)
C.Max = math.max(C.Max, B)
end
end
table.sort(v, function(w, x)
if w.Count == x.Count then
return w.Key < x.Key
end
return w.Count > x.Count
end)
local w = { "If it works:" }
for x, y in v do
local z, A = y.Describe(y.Min), y.Describe(y.Max)
local B = if z == A then z else `{z} up to {A}`
table.insert(w, `{math.round(y.Count / j * 100)}%: {B}`)
end
if #v == 0 then
table.insert(w, "No upgrades")
end
return table.concat(w, "\n")
end
local function r(s)
local t = s:GetWaxTarget()
n = if t then t.Beequip else nil
local u = if n then `{n:GetSeed()} {n:GetWaxUseCount()}` else nil
if u ~= o then
o = u
s.WaxWindowShown = nil
end
return l(s)
end
local function s(t, u, v, w)
local x = f.Get((string.gsub(t, "Wax$", "")))
if n and not w and x and x.Upgrades then
local y, z = pcall(q, n, x)
if y then
u = { DisplayName = u.DisplayName, Description = `{u.Description}\n{z}` }
end
end
return m(t, u, v, w)
end
return function()
if not k then
return
end
local t = isfunctionhooked(i)
if not d.bq_wax_predictor then
if t then
for u, v in { i, k } do
restorefunction(v)
e[v] = nil
end
n = nil
o = nil
end
elseif not t then
l = hookfunction(i, newcclosure(r))
m = hookfunction(k, newcclosure(s))
e[i] = true
e[k] = true
end
end
end a.ac=function()local c=a.cache.ac if not c then c={c=b()}a.cache.ac=c end return c.c end end do local function b()
local c = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N" }
local function d(e)
e = math.round(e)
if e == 0 then
return "0"
end
local f = math.abs(e)
if f < 1000 then
return tostring(e)
end
local g = 1
local h = 1000
while f >= h * 1000 do
g += 1
h *= 1000
end
local i = if e < 0 then "-" else ""
local j = math.floor(f / (h / 100)) / 100
return `{i}{j}{c[g] or "?"}`
end
local function e(f)
return string.format(
"%02i:%02i:%02i",
f // 3600,
(f // 60) % 60,
math.floor(f) % 60
)
end
return {
FormatNum = d,
FormatTime = e,
}
end a.ad=function()local c=a.cache.ad if not c then c={c=b()}a.cache.ad=c end return c.c end end do local function b()
local c = a.i()
local d = c.Context
local e = a.j().State
a.g()
local g = a.m()
local h = a.ad().FormatTime
local i = a.b()
local j = i.ReplicatedStorage:FindFirstChild"WindShrineCooldown"
local k = i.WaitWhile
local l
local m
local function n(o)
return (string.gsub(string.lower(o), "%s", ""))
end
local function o()
local p = n(e.windshrine_item)
for q, r in g.EggTypes do
if
r.DonatableToWindShrine
and (
n(q) == p
or n(r.DisplayName) == p
or n(r.PluralDisplayName) == p
)
then
return q, r.DisplayName
end
end
return nil, nil
end
local function p()
local q = m
local r = if q then g.EggTypes[q.Item] else nil
if q and r then
return q.Item, r.DisplayName, q.Amount
end
local s, t = o()
return s, t, math.floor(e.windshrine_amount)
end
local function q(r, s)
m = if r and s and s >= 1 then { Item = r, Amount = s } else nil
end
local function r(s)
local t = s.SystemTimes.WindShrine
local u = if j and j:IsA"ValueBase"then (j ).Value else 3600
return if t then math.max(u - (workspace:GetServerTimeNow() - t), 0) else 0
end
local function s(t)
local u = r(t)
if u > 0 then
return u
end
local
v, w, x =p()
local y = v and x >= 1 and (t.Eggs[v] or 0) >= x
return if y then 0 else 30
end
local function t()
local u = c.Console
local v, w, x = p()
u.Status(nil, "Donating", x, w, "to Wind Shrine")
local y = g.Event.WindShrineDonation(v, x)
g.Event.WindShrineTrigger()
local z = {}
for A, B in if type(y) == "table" then y else { y } do
if type(B) == "string" then
table.insert(z, B)
end
end
if #z > 0 then
local A = table.concat(z, " ")
l = A
u.Log("Wind Shrine:", A)
end
return k(function()
return not d.Cancelled and r(g.Cache()) <= 0
end, 5) and not d.Cancelled
end
local function u()
local v = g.Cache()
local w, x = o()
local y = c.Notify
if not w then
y("Wind Shrine", `"{e.windshrine_item}" can't be donated`, { Type = "error" })
return
end
local z = if v.WindShrine then v.WindShrine.Donations[w] or 0 else 0
local A = r(v)
local B = if A > 0 then `in {h(A)}` else "ready"
local C = l or "Nothing yet, donate first"
y("Wind Shrine", `{x} donated: {z}\nNext donation: {B}\nLast reply: {C}`)
end
return {
FindItem = o,
Request = q,
GetCooldown = s,
Donate = t,
CheckFavour = u,
}
end a.ae=function()local c=a.cache.ae if not c then c={c=b()}a.cache.ae=c end return c.c end end do local function b()
local function c(d)
local e= {}
for f = 1, 6 do
local g = `Dapper Bundle {f}`
local h = d[g]
if not h or not h.Packs or not h.Cost or (h.CycleCount or 0) >= (h.CycleLimit or 1) then
continue
end
for i, j in h.Packs do
local k = if j.File and j.File.T then j.File.T else j.Type
if j.Category == "Beequip" and k then
local l = { g, k }
for m, n in h.Cost do
table.insert(l, `{n.Type or n.Category} {n.Amount or 1}`)
end
table.insert(e, {
Bundle = g,
Beequip = k,
Cost = h.Cost,
Key = table.concat(l, "|"),
})
break
end
end
end
return e
end
local function d(e, f, g, h)
for i, j in e do
local k = j.Amount or 1
if j.Category == "Honey" then
if f < k then
return false
end
elseif j.Category == "Eggs" and j.Type then
local l = if j.Type == "Ticket" then h else 0
if (g[j.Type] or 0) - l < k then
return false
end
else
return false
end
end
return #e > 0
end
local function e(
f,
g,
h,
i,
j,
k
)
for l, m in f do
if g[m.Beequip] and not h[m.Key] and d(m.Cost, i, j, k) then
return m
end
end
return nil
end
return { Offers = c, CanPay = d, Pick = e }
end a.af=function()local c=a.cache.af if not c then c={c=b()}a.cache.af=c end return c.c end end do local function b()
return function(c)
if not c or not c:IsA"ModuleScript"then
return nil
end
local d, e = pcall(require , c)
return if d then e else nil
end
end a.ag=function()local c=a.cache.ag if not c then c={c=b()}a.cache.ag=c end return c.c end end do local function b()
local c = a.i()
local d = a.m()
local e = a.ad()
local f = a.af()
local g = a.ag()
local h = a.b()
.ReplicatedStorage
local function i(j, k)	return if j then j:FindFirstChild(k) else nil
end
local j = g(i(h:FindFirstChild"ShopTools", "CyclingShopTools"))
local k = g(i(h:FindFirstChild"Beequips", "BeequipTypes"))
local function l()
local m, n = pcall(function()
return j.GetCache()
end)
return if m and type(n) == "table" then f.Offers(n ) else {}
end
local function m()
local n= {}
pcall(function()
for o in k.GetTypes() do
n[o] = true
end
end)
return n
end
local function n(o)
local p = {}
for q, r in o do
local s = if r.Type then d.EggTypes[r.Type] else nil
local t = if r.Category == "Honey" then "Honey" else if s then s.DisplayName else r.Type
table.insert(p, `{e.FormatNum(r.Amount or 1)} {t or "?"}`)
end
return table.concat(p, ", ")
end
local function o()
local p = {}
for q, r in l() do
p[q] = `{r.Beequip}: {n(r.Cost)}`
end
local q = c.Notify
q(
"Dapper Bear's Shop",
if #p > 0 then table.concat(p, "\n") else "No beequips for sale, or the game did not send them yet",
{ Type = "info", Duration = 12 }
)
end
return { Offers = l, Names = m, Show = o }
end a.ah=function()local c=a.cache.ah if not c then c={c=b()}a.cache.ah=c end return c.c end end do local function b()
local c = a.j().OnChange
local d = a.ab()
local e = a.ac()
c("bq_real_pot", d)
c("bq_wax_predictor", e)
local f = a.ae()
c("windshrine_check_favour", f.CheckFavour)
c("dapper_show", a.ah().Show)
return true
end a.ai=function()local c=a.cache.ai if not c then c={c=b()}a.cache.ai=c end return c.c end end do local function b()
return true
end a.aj=function()local c=a.cache.aj if not c then c={c=b()}a.cache.aj=c end return c.c end end do local function b()
local c = {
["discord.com"] = true,
["discordapp.com"] = true,
["canary.discord.com"] = true,
["ptb.discord.com"] = true,
}
local function d(e)
if type(e) ~= "string" then
return false
end
local f, g = e:match"^https://([^/]+)(/.*)$"
if not f or not c[f] then
return false
end
return g:match"^/api/webhooks/%d+/[%w_-]+$"~= nil
or g:match"^/api/v%d+/webhooks/%d+/[%w_-]+$"~= nil
end
local function e(f, g, h)
if not d(g) then
return false, "Enter a valid Discord webhook URL."
end
if type(f) ~= "function" then
return false, "HTTP requests are unavailable."
end
local i, j = pcall(f, {
Url = g,
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = h,
})
if not i or type(j) ~= "table" then
return false, "Webhook request failed."
end
local k = j.StatusCode
local l
if type(k) == "number" or type(k) == "string" then
l = tonumber(k)
end
if not l or l ~= math.floor(l) or l < 100 or l > 599 then
return false, "Webhook returned an invalid response."
end
if l >= 200 and l < 300 then
return true, nil
end
return false, string.format("Discord returned HTTP %d.", l)
end
return {
ValidateUrl = d,
Send = e,
}
end a.ak=function()local c=a.cache.ak if not c then c={c=b()}a.cache.ak=c end return c.c end end do local function b()
local function c(d)
local e = {
{ name = "Player", value = d.Player, inline = false },
{ name = "Uptime", value = d.Uptime, inline = true },
{ name = "Honey", value = d.Honey or "Unavailable", inline = true },
{ name = "Pollen", value = d.Pollen or "Unavailable", inline = true },
}
if d.Capacity then
table.insert(e, { name = "Capacity", value = d.Capacity, inline = true })
end
if d.Field and d.Field ~= "" then
table.insert(e, { name = "Field", value = d.Field, inline = true })
end
for f, g in ipairs(d.Extra or {}) do
table.insert(e, g)
end
return {
username = "Atlas BSS",
avatar_url = d.Icon,
embeds = {
{
author = { name = "Atlas BSS", icon_url = d.Icon },
title = if d.Test then "Webhook Test" else "Status Update",
description = if d.Test then "This is a test notification." else "Atlas BSS is running.",
color = 0xE5A93B,
fields = e,
timestamp = d.Timestamp,
},
},
}
end
local function d(e, f)
if not e or not f or #f <= #e then
return nil
end
for g, h in ipairs(e) do
if f[g] ~= h then
return nil
end
end
local g = {}
for h = #e + 1, #f do
local i = f[h]
if type(i) ~= "string" or #i > 180 or i == "" or #g >= 5 then
break
end
table.insert(g, i)
end
local h = #f - #e - #g
if h > 0 then
table.insert(g, "+" .. h .. " more")
end
return table.concat(g, "\n")
end
local function e(f, g, h, i)
local j = if h then string.match(h, "^%d+$") else nil
return {
username = "Atlas BSS",
content = if j then `<@{j}>` else nil,
allowed_mentions = { parse = {}, users = if j then { j } else nil },
embeds = {
{
title = "Disconnected",
description = string.sub(g, 1, 1000),
color = 0xD63A3A,
fields = { { name = "Player", value = f, inline = false } },
timestamp = i,
},
},
}
end
local function f(g)
local h = ""
for i, j in g do
if #h + #j > 950 then
return `{h}\n+{#g - i + 1} more`
end
h = if h == "" then j else `{h}\n{j}`
end
return h
end
return { Build = c, Completed = d, Disconnected = e, Lines = f }
end a.al=function()local c=a.cache.al if not c then c={c=b()}a.cache.al=c end return c.c end end do local function b()
local function c(d, e)
if d == "rewrite.lua" or d == "hivehub.lua" then
return `https://raw.githubusercontent.com/Chris12089/atlasbss/main/{d}`
elseif e == "dashboard" then
return `https://gumtune.net/{d}`
elseif e == "dashboard_api" then
return `https://api.gumtune.net/{d}`
elseif e == "dashboard_websocket" then
return `wss://api.gumtune.net/websocket/{d}`
elseif e == "websocket" then
return `ws://88.99.190.15:8080/{d}`
else
return `https://chris12089.github.io/atlas/{d}`
end
end
local d = request or http_request
local e = a.i()
local function f(g, h)
if not e.Active then
return nil, nil
end
local i, j = pcall(d, g)
if not i or not j then
local k = e.Console
k.Error(h, j)
return nil, nil
end
if not j.Success or (j.StatusCode ~= 200 and j.StatusCode ~= 204) then
local k = e.Console
k.Error(h, j.StatusCode)
local l= if j.Headers then j.Headers["Content-Type"] else nil
if not l or not l:find("text/html", 1, true) then
warn(j.Body or j.StatusMessage)
end
return nil, nil
end
return j.Body, j.StatusCode
end
return {
GetUrl = c,
Req = f,
}
end a.am=function()local c=a.cache.am if not c then c={c=b()}a.cache.am=c end return c.c end end do local function b()
local c= {}
return c
end a.an=function()local c=a.cache.an if not c then c={c=b()}a.cache.an=c end return c.c end end do local function b()
local c= {
Comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
Motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
Satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
Refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
Invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
}
return c
end a.ao=function()local c=a.cache.ao if not c then c={c=b()}a.cache.ao=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.ao()
local f = a.b()
local g = f.LocalPlayer
local h = f.HttpService
local i = a.m()
local j = i.PlanterTypes
local k = a.n()
local l = k.FieldNames
local m = k.FieldColors
local n= {
LastFields = {},
UsedAt = {},
}
local o= {}
local p = `atlas/_planters_{g.UserId}.json`
if isfile(p) then
local q, r = pcall(function()
return h:JSONDecode(readfile(p))
end)
if q and type(r) == "table" then
local s = r.Cycle
local t = r.CycleStarted
local u = r.LastFields
if type(s) == "number" and type(t) == "number" then
n.Cycle = s
n.CycleStarted = t
end
local v = r.UsedAt
if type(v) == "table" then
for w, x in v do
if type(w) == "string" and type(x) == "number" then
n.UsedAt[w] = x
end
end
end
if type(u) == "table" then
for w, x in u do
if type(w) == "string" and type(x) == "string" then
n.LastFields[w] = x
end
end
end
end
end
local function q()
local r, s = pcall(function()
writefile(p, h:JSONEncode(n))
end)
if not r then
local t = d.Notify
t("Failed to save planters", tostring(s), { Type = "error" })
end
end
local function r(s)
for t, u in e do
if table.find(u, s) then
return t
end
end
return nil
end
local function s(t)
local u = i.GetBuffTile(`{t} Nectar`)
if not u then
return 0
end
local v = u.TimerDur - (workspace:GetServerTimeNow() - u.TimerStart)
return math.max(v, 0) / 3600
end
local function t(u, v)
local w = u.GrowthMultipliers
local x = w.Zones[v]
if x then
return x
end
local y = m[v]
local z = if y then w.Colors[y] else nil
return z or 1
end
local function u(v)
local w = i.Cache().Eggs
local x= {}
for y, z in j do
if v[z.DisplayName] and (w[`{y}Planter`] or 0) > 0 then
x[y] = z
end
end
for y, z in i.GetPlanters() do
x[z.Type] = nil
end
return x
end
local function v(w)
if os.clock() < (o[w] or 0) then
return false
end
for x, y in i.GetPlanters() do
if k.Find(y.Pos) == w then
return false
end
end
return true
end
local function w(
x,
y,
z
)
local A, B
local C, D = 0, false
for E, F in y do
if not l[F] or not v(F) then
continue
end
for G, H in x do
local I = t(H, F)
if z then
I *= H.NectarMultipliers[z] or 1
end
if I > C or I == C and H.Reusable and not D then
A = G
B = F
C = I
D = H.Reusable
end
end
end
return A, B
end
local function x(y, z)
return w(u{ [y] = true }, { z })
end
local function y(z, A)
for B, C in i.GetPlanters() do
if C.Type == z then
return false
end
end
return v(A)
end
return {
IsFree = y,
State = n,
SaveState = q,
GetNectar = r,
GetNectarHours = s,
GrowthMultiplier = t,
RetryAt = o,
GetAvailable = u,
FindBest = w,
FindSpecific = x,
}
end a.ap=function()local c=a.cache.ap if not c then c={c=b()}a.cache.ap=c end return c.c end end do local function b()
return {
BlueHQ = Vector3.new(282, 5, 83),
RedHQ = Vector3.new(-325, 21, 197),
GummyBearShop = Vector3.new(273, 25270, -785),
DiamondMaskShop = Vector3.new(-337, 132, -390),
LavaShop = Vector3.new(298, 26, 272),
["Petal Shop"] = Vector3.new(-500, 50, 450),
EventShop = Vector3.new(-230, 16, 400),
BasicShop = Vector3.new(77, 5, 293),
ProShop = Vector3.new(165, 69, -155),
Mountaintop = Vector3.new(-19, 177, -160),
CoconutShop = Vector3.new(-140, 72, 500),
DapperBeequipShop = Vector3.new(504, 139, -366),
DapperPlanterShop = Vector3.new(540, 139, -325),
BadgeBearersGuild = Vector3.new(-390, 69, -25),
MasterRoomShop = Vector3.new(-487, 70, 1),
DigitalBeeShop = Vector3.new(-473, 61, 111),
RoyalJellyShop = Vector3.new(-298, 52, 68),
BasicEggShop = Vector3.new(-140, 2, 240),
TreatShop = Vector3.new(-230, 5, 89),
}
end a.aq=function()local c=a.cache.aq if not c then c={c=b()}a.cache.aq=c end return c.c end end do local function b()
local function c(d, e, f)
local g
if d == "BluePortal" or d == "RedPortal" then
g = 1.5
elseif d == "BlueCannon" or d == "YellowCannon" or d == "Slingshot" then
g = 2 + e / 90
else
g = 0.6 + e / 110
end
return g * f
end
return c
end a.ar=function()local c=a.cache.ar if not c then c={c=b()}a.cache.ar=c end return c.c end end do local function b()a.g()
local d = a.ar()
return function(
e,
f,
g,
h
)
local i= {}
local j= {}
for k, l in f do
local m = e[k]
if not m then
continue
end
local n= { Position = m, Left = math.huge }
table.insert(i, n)
for o, p in l do
local q = e[o]
if q and p then
local r = d(p, (q - m).Magnitude, h)
table.insert(j, { Entrance = n, Landing = q, Cost = r })
n.Left = math.min(n.Left, r + (q - g).Magnitude)
end
end
end
for k = 2, #i do
local l = false
for m, n in j do
for o, p in i do
local q = n.Cost + (n.Landing - p.Position).Magnitude + p.Left
if q < n.Entrance.Left then
n.Entrance.Left = q
l = true
end
end
end
if not l then
break
end
end
local k= {}
for l, m in i do
if m.Left < (m.Position - g).Magnitude then
table.insert(k, m)
end
end
return function(l)
local m = (l - g).Magnitude
for n, o in k do
local p = (l - o.Position).Magnitude + o.Left
if p < m then
m = p
end
end
return m
end
end
end a.as=function()local c=a.cache.as if not c then c={c=b()}a.cache.as=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.ar()
local f = a.as()
local function g(h, i)
return h.Priority < i.Priority or (h.Priority == i.Priority and h.Serial < i.Serial)
end
local function h(i, j)
local k = j.Index
while k > 1 do
local l = k // 2
local m = i[l]
if not g(j, m) then
break
end
i[k] = m
m.Index = k
k = l
end
i[k] = j
j.Index = k
end
local function i(j)
local k = j[1]
local l = table.remove(j)
local m = #j
if m > 0 and l then
local n = 1
while n * 2 <= m do
local o = n * 2
if o < m and g(j[o + 1], j[o]) then
o += 1
end
local p = j[o]
if not g(p, l) then break end
j[n] = p
p.Index = n
n = o
end
j[n] = l
l.Index = n
end
return k
end
local function j(
k,
l,
m,
n,
o,
p
)
local q= {}
local r = n
local s = k[r]
while s do
local t = s.Parent
if not t then break end
local u = {
Position = l[r],
Label = s.Label,
Id = r,
}
r = t
s = k[r]
q[#q + 1] = u
end
local t = #q
for u = 1, t // 2 do
local v = t - u + 1
q[u], q[v] = q[v], q[u]
end
local u = {
Position = o,
Label = "",
Id = n,
}
q[t + 1] = u
local v = q[1]
if v and (v.Label ~= "" or (p and p(v.Position))) then
local w = {
Position = l[m],
Label = "",
Id = m,
}
table.insert(q, 1, w)
end
return q
end
return function(
k,
l,
m,
n,
o,
p,
q,
r,
s
)
local t = if r then r.Edges else nil
local u = if r then r.Nodes else nil
if u and (u[m] or u[n]) then
return nil
end
local v = k[n]
local w = if q and d.Humanoid then math.max(d.Humanoid.WalkSpeed, 16) else 16
local x = if q then f(k, q, v, w) else nil
local y= {
Serial = m,
Cost = 0,
Heuristic = 0,
Priority = 0,
Index = 1,
Label = "",
}
local z = { y }
local A= { [m] = y }
while #z > 0 do
local B = i(z)
local C = B.Serial
if C == n then
return j(A, k, m, C, p, s)
end
B.Index = 0
local D = l[C]
local E = if t then t[C] else nil
if not D then
continue
end
local F = k[C]
local G = if q then q[C] else nil
for H, I in D do
if (E and E[H]) or (u and u[H]) then
continue
end
local J = A[H]
local K = k[H]
if (J and J.Index == 0) or not K then
continue
end
local L = (K - F).Magnitude
if G and G[H] == I then
L = e(I, L, w)
end
local M = B.Cost + L
if J then
if M >= J.Cost then
continue
end
J.Cost = M
J.Priority = M + J.Heuristic
J.Parent = C
J.Label = I
h(z, J)
else
local N = if x then x(K) else (K - v).Magnitude
local O= {
Serial = H,
Cost = M,
Heuristic = N,
Priority = M + N,
Index = #z + 1,
Parent = C,
Label = I,
}
A[H] = O
h(z, O)
end
end
end
return nil
end
end a.at=function()local c=a.cache.at if not c then c={c=b()}a.cache.at=c end return c.c end end do local function b()
local c = a.i()
local d = a.j()
local e = d.State.hide_decorations == true
d.Subscribe("hide_decorations", function(f)
if f == true then
e = true
end
end)
local f= {
Requires35Bees = function()
return not (c.Bees >= 35)
end,
DecorationsDestroyed = function()
return not (e or d.State.hide_decorations)
end,
}
local function g(h, i, j)
local k = h[i]
if not k then
k = {}
h[i] = k
end
k[j] = true
end
return function(h, i)
local j= {}
local k= {}
local l= {}
local function m(n)
local o = l[n]
if o ~= nil then
return o
end
local p = f[n]
local q = true
if p then
q = p()
end
l[n] = q
return q
end
for n, o in h do
if #o == 0 or not m(n) then
continue
end
for p, q in o do
g(j, q.From, q.To)
if q.BothWays then
g(j, q.To, q.From)
end
end
end
for n, o in i do
if #o > 0 and m(n) then
for p, q in o do
k[q] = true
end
end
end
local n = if next(j) then j else nil
local o = if next(k) then k else nil
return if n or o then { Edges = n, Nodes = o } else nil
end
end a.au=function()local c=a.cache.au if not c then c={c=b()}a.cache.au=c end return c.c end end do local function b()
local c = 1
local d= {
BluePortal = "Blue Portal",
RedPortal = "Red Portal",
BlueCannon = "Blue Cannon",
YellowCannon = "Yellow Cannon",
Slingshot = "Slingshot",
}
local function e(f)
return d[f] or "Red Cannon"
end
local function f(g, h, i, j, k)
local l = h - g
if math.abs(l) < 1e-6 then
if math.abs(g) > i then
return 1, 0
end
return j, k
end
local m, n = (-i - g) / l, (i - g) / l
return math.max(j, math.min(m, n)), math.min(k, math.max(m, n))
end
local function g(h, i, j)
local k, l = f(h.X, i.X, j.X / 2 + c, 0, 1)
k, l = f(h.Y, i.Y, j.Y / 2 + c, k, l)
k, l = f(h.Z, i.Z, j.Z / 2 + c, k, l)
return k <= l
end
local function h(i, j, k, l, m)
local n = {}
local o= {}
for p, q in i do
o[p] = l:PointToObjectSpace(q)
end
for p, q in o do
local r = k[p]
for s in j[p] or {} do
local t = o[s]
if t and not (r and r[s]) and g(q, t, m) then
table.insert(n, { From = p, To = s })
end
end
end
return n
end
local i = 14
local function j(k, l)
return k * k / (2 * l) >= i
end
return {
CanUseJumpLinks = j,
ToyFor = e,
CrossesBox = g,
DoorEdges = h,
}
end a.av=function()local c=a.cache.av if not c then c={c=b()}a.cache.av=c end return c.c end end do local function b()
return {
Points = "47,30,479;47,30,492;47,30,505;47,30,518;47,30,531;47,30,544;47,30,557;60,30,479;60,30,492;60,30,505;60,30,518;60,30,531;60,30,544;60,30,557;73,30,479;73,30,492;73,30,505;73,30,518;73,30,531;73,30,544;73,30,557;86,30,479;86,30,492;86,30,505;86,30,518;86,30,531;86,30,544;86,30,557;31=99,30,505;99,30,518;99,30,531;99,30,544;99,30,557;38=112,30,505;112,30,518;112,30,531;112,30,544;112,30,557;89,18,-61;89,18,-48;89,18,-35;89,18,-22;89,18,-9;89,18,4;102,18,-61;102,18,-48;102,18,-35;102,18,-22;102,18,-9;102,18,4;115,18,-61;115,18,-48;115,18,-35;115,18,-22;115,18,-9;115,18,4;128,18,-61;128,18,-48;128,18,-35;128,18,-22;128,18,-9;128,18,4;141,18,-61;141,18,-48;141,18,-35;141,18,-22;141,18,-9;141,18,4;154,18,-61;154,18,-48;154,18,-35;154,18,-22;154,18,-9;154,18,4;167,18,-61;167,18,-48;167,18,-35;167,18,-22;167,18,-9;167,18,4;180,18,-61;180,18,-48;180,18,-35;180,18,-22;180,18,-9;180,18,4;193,18,-61;193,18,-48;193,18,-35;193,18,-22;193,18,-9;193,18,4;206,18,-61;206,18,-48;206,18,-35;206,18,-22;206,18,-9;206,18,4;29,18,-48;29,18,-35;29,18,-22;29,18,-9;29,18,4;29,18,17;29,18,30;29,18,43;112=42,18,-48;42,18,-35;42,18,-22;42,18,-9;42,18,4;42,18,17;42,18,30;42,18,43;121=55,18,-48;55,18,-35;55,18,-22;55,18,-9;55,18,4;55,18,17;55,18,30;55,18,43;130=68,18,-48;68,18,-35;68,18,-22;68,18,-9;68,18,4;68,18,17;68,18,30;68,18,43;139=81,18,-48;81,18,-35;81,18,-22;81,18,-9;81,18,4;82,18,8;146=81,18,43;81,18,56;-132,18,4;-132,18,17;151=-132,18,43;-132,18,56;-119,18,4;-119,18,17;-119,18,30;-119,18,43;-119,18,56;-106,18,4;-106,18,17;-106,18,30;-106,18,43;-106,18,56;169,18,20;169,18,33;169,18,46;169,18,59;182,18,20;182,18,33;182,18,46;171=195,18,20;195,18,33;195,18,46;195,18,59;176=92,34,36;92,34,49;92,34,62;105,34,23;105,34,36;105,34,49;105,34,62;118,34,23;118,34,36;118,34,49;118,34,62;188=131,34,36;131,34,49;131,34,62;192=144,34,36;144,34,49;144,34,62;157,34,23;157,34,36;157,34,49;157,34,62;121,2,149;121,2,162;121,2,175;121,2,188;121,2,201;121,2,214;121,2,227;121,2,240;134,2,149;134,2,162;134,2,175;134,2,188;134,2,201;134,2,214;134,2,227;134,2,240;147,2,149;147,2,162;147,2,175;147,2,188;147,2,201;147,2,214;147,2,227;147,2,240;160,2,149;160,2,162;160,2,175;160,2,188;160,2,201;160,2,214;160,2,227;160,2,240;173,2,149;173,2,162;173,2,175;173,2,188;173,2,201;173,2,214;173,2,227;173,2,240;186,2,149;186,2,162;186,2,175;186,2,188;186,2,201;186,2,214;186,2,227;186,2,240;199,2,149;199,2,162;199,2,175;199,2,188;199,2,201;199,2,214;199,2,227;199,2,240;212,2,149;212,2,162;212,2,175;212,2,188;212,2,201;212,2,214;212,2,227;212,2,240;225,2,149;225,2,162;225,2,175;225,2,188;225,2,201;225,2,214;225,2,227;225,2,240;238,2,149;238,2,162;238,2,175;238,2,188;238,2,201;238,2,214;238,2,227;238,2,240;29,2,68;29,2,81;29,2,94;29,2,107;29,2,120;42,2,68;42,2,81;42,2,94;42,2,107;42,2,120;55,2,68;55,2,81;55,2,94;55,2,107;55,2,120;68,2,68;68,2,81;68,2,94;68,2,107;68,2,120;81,2,68;81,2,81;81,2,94;81,2,107;81,2,120;94,2,68;94,2,81;94,2,94;94,2,107;94,2,120;107,2,68;107,2,81;107,2,94;107,2,107;107,2,120;120,2,68;120,2,81;120,2,94;120,2,107;120,2,120;133,2,68;133,2,81;133,2,94;133,2,107;133,2,120;146,2,68;146,2,81;146,2,94;146,2,107;146,2,120;159,2,68;159,2,81;159,2,94;159,2,107;159,2,120;172,2,68;172,2,81;172,2,94;172,2,107;172,2,120;185,2,68;185,2,81;185,2,94;185,2,107;185,2,120;198,2,68;198,2,81;198,2,94;198,2,107;198,2,120;211,2,68;211,2,81;211,2,94;211,2,107;211,2,120;224,2,68;224,2,81;224,2,94;224,2,107;224,2,120;237,2,68;237,2,81;237,2,94;237,2,107;237,2,120;272,2,82;272,2,95;272,2,108;272,2,121;285,2,82;285,2,95;285,2,108;285,2,121;298,2,82;298,2,95;298,2,108;298,2,121;311,2,82;311,2,95;311,2,108;311,2,121;324,2,82;324,2,95;324,2,108;324,2,121;337,2,82;337,2,95;337,2,108;337,2,121;287,56,63;287,56,76;287,56,89;300,56,63;300,56,76;300,56,89;313,56,63;313,56,76;313,56,89;326,56,63;326,56,76;326,56,89;-372,66,-214;-372,66,-201;-372,66,-188;-372,66,-175;-372,66,-162;-372,66,-149;-372,66,-136;-372,66,-123;-372,66,-110;-372,66,-97;-372,66,-84;-372,66,-71;-359,66,-214;-359,66,-201;-359,66,-188;-359,66,-175;-359,66,-162;-359,66,-149;-359,66,-136;-359,66,-123;-359,66,-110;-359,66,-97;-359,66,-84;-359,66,-71;-346,66,-214;-346,66,-201;-346,66,-188;-346,66,-175;-346,66,-162;-346,66,-149;-346,66,-136;-346,66,-123;-346,66,-110;-346,66,-97;-346,66,-84;-346,66,-71;-333,66,-214;-333,66,-201;-333,66,-188;-333,66,-175;-333,66,-162;-333,66,-149;-333,66,-136;-333,66,-123;-333,66,-110;-333,66,-97;-333,66,-84;-333,66,-71;-320,66,-214;-320,66,-201;-320,66,-188;-320,66,-175;-320,66,-162;-320,66,-149;-320,66,-136;-320,66,-123;-320,66,-110;-320,66,-97;-320,66,-84;-320,66,-71;-307,66,-214;-307,66,-201;-307,66,-188;-307,66,-175;-307,66,-162;-307,66,-149;-307,66,-136;-307,66,-123;-307,66,-110;-307,66,-97;-307,66,-84;-307,66,-71;-294,66,-214;-294,66,-201;-294,66,-188;-294,66,-175;-294,66,-162;-294,66,-149;-294,66,-136;-294,66,-123;-294,66,-110;-294,66,-97;-294,66,-84;-294,66,-71;-281,66,-214;-281,66,-201;-281,66,-188;-281,66,-175;-281,66,-162;-281,66,-149;-281,66,-136;-281,66,-123;-281,66,-110;-281,66,-97;-281,66,-84;-281,66,-71;-268,66,-214;-268,66,-201;-268,66,-188;-268,66,-175;-268,66,-162;-268,66,-149;-268,66,-136;-268,66,-123;-268,66,-110;-268,66,-97;-268,66,-84;-268,66,-71;509=-255,66,-201;-255,66,-188;-255,66,-175;-255,66,-162;514=-255,66,-136;-255,66,-123;-255,66,-110;-255,66,-97;-255,66,-84;-255,66,-71;-242,66,-214;-242,66,-201;-242,66,-188;-242,66,-175;-242,66,-162;-242,66,-149;-242,66,-136;-242,66,-123;-242,66,-110;-242,66,-97;-242,66,-84;-242,66,-71;-229,66,-214;-229,66,-201;-229,66,-188;-229,66,-175;-229,66,-162;-229,66,-149;-229,66,-136;-229,66,-123;-229,66,-110;-229,66,-97;-229,66,-84;-227,66,-68;-216,66,-214;-216,66,-201;-216,66,-188;-216,66,-175;-216,66,-162;-216,66,-149;-216,66,-136;-216,66,-123;-216,66,-110;-216,66,-97;-223,66,-82;-218,66,-75;-203,66,-214;-203,66,-201;-203,66,-188;-203,66,-175;-203,66,-162;-203,66,-149;-203,66,-136;-203,66,-123;-203,66,-110;-203,66,-97;-203,66,-84;568=-190,66,-214;-190,66,-201;-190,66,-188;-190,66,-175;-190,66,-162;-190,66,-149;-190,66,-136;-190,66,-123;-190,66,-110;-190,66,-97;-190,66,-84;-190,66,-71;-177,66,-214;-177,66,-201;-177,66,-188;-177,66,-175;-177,66,-162;-177,66,-149;-177,66,-136;-177,66,-123;-177,66,-110;-177,66,-97;-177,66,-84;-177,66,-71;-164,66,-214;-164,66,-201;-164,66,-188;-164,66,-175;-164,66,-162;-164,66,-149;-164,66,-136;-164,66,-123;-164,66,-110;-164,66,-97;-164,66,-84;-164,66,-71;-151,66,-214;-151,66,-201;-151,66,-188;-151,66,-175;-151,66,-162;-151,66,-149;-151,66,-136;-151,66,-123;-151,66,-110;-151,66,-97;-151,66,-84;-151,66,-71;-138,66,-214;-138,66,-201;-138,66,-188;-138,66,-175;-138,66,-162;-138,66,-149;-138,66,-136;-138,66,-123;-138,66,-110;-138,66,-97;-138,66,-84;-138,66,-71;-125,66,-214;-125,66,-201;-125,66,-188;-125,66,-175;-125,66,-162;-125,66,-149;-125,66,-136;-125,66,-123;637=-125,66,-97;-125,66,-84;640=108,31,137;108,31,150;108,31,163;108,31,176;108,31,189;108,31,202;108,31,215;108,31,228;108,31,241;108,31,254;121,31,137;121,31,150;121,31,163;121,31,176;121,31,189;121,31,202;121,31,215;121,31,228;121,31,241;121,31,254;134,31,137;134,31,150;134,31,163;134,31,176;134,31,189;134,31,202;134,31,215;134,31,228;134,31,241;134,31,254;147,31,137;147,31,150;147,31,163;147,31,176;147,31,189;147,31,202;147,31,215;147,31,228;147,31,241;147,31,254;160,31,137;160,31,150;160,31,163;160,31,176;160,31,189;160,31,202;160,31,215;160,31,228;160,31,241;160,31,254;173,31,137;173,31,150;173,31,163;173,31,176;173,31,189;173,31,202;173,31,215;173,31,228;173,31,241;173,31,254;186,31,137;186,31,150;186,31,163;186,31,176;186,31,189;186,31,202;186,31,215;186,31,228;186,31,241;186,31,254;199,31,137;199,31,150;199,31,163;199,31,176;199,31,189;199,31,202;199,31,215;199,31,228;199,31,241;199,31,254;212,31,137;212,31,150;212,31,163;212,31,176;212,31,189;212,31,202;212,31,215;212,31,228;212,31,241;212,31,254;225,31,137;225,31,150;225,31,163;225,31,176;225,31,189;225,31,202;225,31,215;225,31,228;225,31,241;740=238,31,137;238,31,150;238,31,163;238,31,176;238,31,189;238,31,202;238,31,215;238,31,228;238,31,241;750=251,31,137;251,31,150;251,31,163;251,31,176;251,31,189;251,31,202;251,31,215;251,31,228;251,31,241;760=272,31,159;272,31,172;285,31,159;285,31,172;298,31,159;298,31,172;311,31,159;311,31,172;324,31,159;324,31,172;337,31,159;337,31,172;350,31,159;350,31,172;363,31,159;363,31,172;291,49,185;291,49,198;304,49,185;304,49,198;317,49,185;317,49,198;330,49,185;330,49,198;786=300,59,209;300,59,222;313,59,209;313,59,222;326,59,209;326,59,222;339,59,209;339,59,222;308,71,228;308,71,241;308,71,254;321,71,228;321,71,241;321,71,254;334,71,228;802=334,71,254;347,71,228;347,71,241;347,71,254;-310,69,430;-310,69,443;-310,69,456;-310,69,469;-310,69,482;-310,69,495;-310,69,508;-297,69,430;-297,69,443;-297,69,456;-297,69,469;-297,69,482;-297,69,495;-297,69,508;-284,69,430;-284,69,443;-284,69,456;-284,69,469;-284,69,482;-284,69,495;-284,69,508;-271,69,430;-271,69,443;-271,69,456;-271,69,469;-271,69,482;-271,69,495;-271,69,508;-258,69,430;-258,69,443;-258,69,456;-258,69,469;-258,69,482;-258,69,495;-258,69,508;-245,69,430;-245,69,443;-245,69,456;-245,69,469;-245,69,482;-245,69,495;-245,69,508;-232,69,430;-232,69,443;-232,69,456;-232,69,469;-232,69,482;-232,69,495;-232,69,508;-219,69,430;-219,69,443;-219,69,456;-219,69,469;-219,69,482;-219,69,495;-219,69,508;-206,69,430;-206,69,443;-206,69,456;-206,69,469;-206,69,482;-206,69,495;-206,69,508;-118,2,214;-118,2,227;-118,2,240;-118,2,253;-105,2,214;-105,2,227;-105,2,240;-105,2,253;-92,2,214;-92,2,227;-92,2,240;-92,2,253;-79,2,214;-79,2,227;-79,2,240;-79,2,253;-66,2,214;-66,2,227;-66,2,240;-66,2,253;-53,2,214;-53,2,227;-53,2,240;-53,2,253;-40,2,214;-40,2,227;-40,2,240;-40,2,253;-27,2,214;-27,2,227;-27,2,240;-27,2,253;-14,2,214;-14,2,227;-14,2,240;-14,2,253;-1,2,214;-1,2,227;-1,2,240;-1,2,253;12,2,214;12,2,227;12,2,240;12,2,253;25,2,214;25,2,227;25,2,240;25,2,253;38,2,214;38,2,227;38,2,240;38,2,253;51,2,214;51,2,227;51,2,240;51,2,253;20,174,-241;929=20,174,-189;20,174,-176;20,174,-163;20,174,-150;20,174,-137;20,174,-124;20,174,-111;33,174,-241;33,174,-228;33,174,-215;33,174,-202;33,174,-189;33,174,-176;33,174,-163;33,174,-150;33,174,-137;33,174,-124;33,174,-111;46,174,-241;46,174,-228;46,174,-215;46,174,-202;46,174,-189;46,174,-176;46,174,-163;46,174,-150;46,174,-137;46,174,-124;46,174,-111;59,174,-241;59,174,-228;59,174,-215;59,174,-202;59,174,-189;59,174,-176;59,174,-163;59,174,-150;59,174,-137;59,174,-124;59,174,-111;72,174,-241;72,174,-228;72,174,-215;72,174,-202;72,174,-189;72,174,-176;72,174,-163;72,174,-150;72,174,-137;72,174,-124;72,174,-111;85,174,-241;85,174,-228;85,174,-215;85,174,-202;85,174,-189;85,174,-176;85,174,-163;85,174,-150;85,174,-137;85,174,-124;85,174,-111;98,174,-241;98,174,-228;98,174,-215;98,174,-202;98,174,-189;98,174,-176;98,174,-163;98,174,-150;98,174,-137;98,174,-124;98,174,-111;1003=111,174,-228;111,174,-215;111,174,-202;111,174,-189;111,174,-176;111,174,-163;111,174,-150;111,174,-137;111,174,-124;111,174,-111;1015=124,174,-215;124,174,-202;124,174,-189;124,174,-176;124,174,-163;124,174,-150;124,174,-137;124,174,-124;124,174,-111;1027=-44,174,-129;-44,174,-116;-44,174,-103;-31,174,-168;-31,174,-155;-31,174,-142;-31,174,-129;-31,174,-116;-31,174,-103;-18,174,-168;-18,174,-155;-18,174,-142;-18,174,-129;-18,174,-116;-18,174,-103;1048=-50,230,-591;-50,230,-578;-50,230,-565;-50,230,-552;-50,230,-539;-50,230,-526;-50,230,-513;-50,230,-500;-50,230,-487;-50,230,-474;-50,230,-461;-37,230,-591;-37,230,-578;-37,230,-565;-37,230,-552;-37,230,-539;-37,230,-526;-37,230,-513;-37,230,-500;-37,230,-487;-37,230,-474;-37,230,-461;-24,230,-591;-24,230,-578;-24,230,-565;-24,230,-552;-24,230,-539;-24,230,-526;-24,230,-513;-24,230,-500;-24,230,-487;-24,230,-474;-24,230,-461;-11,230,-591;-11,230,-578;-11,230,-565;-11,230,-552;-11,230,-539;-11,230,-526;-11,230,-513;-11,230,-500;-11,230,-487;-11,230,-474;-11,230,-461;2,230,-591;2,230,-578;2,230,-565;2,230,-552;2,230,-539;2,230,-526;2,230,-513;2,230,-500;2,230,-487;2,230,-474;2,230,-461;1110=15,230,-500;15,230,-487;15,230,-474;15,230,-461;1121=28,230,-500;28,230,-487;28,230,-474;28,230,-461;1132=41,230,-500;41,230,-487;41,230,-474;41,230,-461;1143=54,230,-500;54,230,-487;54,230,-474;54,230,-461;67,230,-591;67,230,-578;67,230,-565;67,230,-552;67,230,-539;67,230,-526;67,230,-513;67,230,-500;67,230,-487;67,230,-474;67,230,-461;80,230,-591;80,230,-578;80,230,-565;80,230,-552;80,230,-539;80,230,-526;80,230,-513;80,230,-500;80,230,-487;80,230,-474;80,230,-461;93,230,-591;93,230,-578;93,230,-565;93,230,-552;93,230,-539;93,230,-526;93,230,-513;93,230,-500;93,230,-487;93,230,-474;93,230,-461;106,230,-591;106,230,-578;106,230,-565;106,230,-552;106,230,-539;106,230,-526;106,230,-513;106,230,-500;106,230,-487;106,230,-474;106,230,-461;119,230,-591;119,230,-578;119,230,-565;119,230,-552;119,230,-539;119,230,-526;119,230,-513;119,230,-500;119,230,-487;119,230,-474;119,230,-461;-157,1,71;-157,1,84;-157,1,97;-157,1,110;-157,1,123;-157,1,136;-157,1,149;-157,1,162;-157,1,175;-157,1,188;1213=-144,1,71;-144,1,84;-144,1,97;-144,1,110;-144,1,123;-144,1,136;-144,1,149;-144,1,162;-144,1,175;-144,1,188;-144,1,201;-131,1,71;-131,1,84;-131,1,97;-131,1,110;-131,1,123;1231=-131,1,162;-131,1,175;-131,1,188;-131,1,201;-118,1,71;-118,1,84;-118,1,97;-118,1,110;-118,1,123;-118,1,136;-118,1,149;-118,1,162;-118,1,175;-118,1,188;-118,1,201;-105,1,71;-105,1,84;-105,1,97;-105,1,110;-105,1,123;-105,1,136;-105,1,149;-105,1,162;-105,1,175;-105,1,188;-105,1,201;-92,1,71;-92,1,84;-92,1,97;-92,1,110;-92,1,123;-92,1,136;-92,1,149;-92,1,162;-92,1,175;-92,1,188;-92,1,201;-79,1,71;-79,1,84;-79,1,97;-79,1,110;-79,1,123;-79,1,136;-79,1,149;-79,1,162;-79,1,175;-79,1,188;-79,1,201;-66,1,71;-66,1,84;-66,1,97;-66,1,110;-66,1,123;-66,1,136;-66,1,149;-66,1,162;-66,1,175;-66,1,188;-66,1,201;-53,1,71;-53,1,84;-53,1,97;1294=-53,1,123;-53,1,136;-53,1,149;-53,1,162;-53,1,175;-53,1,188;-53,1,201;-40,1,71;-40,1,84;-40,1,97;-40,1,110;-40,1,123;-40,1,136;-40,1,149;-40,1,162;-40,1,175;-40,1,188;-40,1,201;-27,1,71;-27,1,84;-27,1,97;-27,1,110;-27,1,123;-27,1,136;-27,1,149;-27,1,162;-27,1,175;-27,1,188;-27,1,201;-535,121,470;-535,121,483;-535,121,496;-535,121,509;-535,121,522;-535,121,535;-535,121,548;-535,121,561;-535,121,574;-535,121,587;-535,121,600;-522,121,470;-522,121,483;-522,121,496;-522,121,509;-522,121,522;-522,121,535;-522,121,548;-522,121,561;-522,121,574;-522,121,587;-522,121,600;-509,121,470;-509,121,483;-509,121,496;-509,121,509;-509,121,522;-509,121,535;-509,121,548;-509,121,561;-509,121,574;-509,121,587;-509,121,600;-496,121,470;-496,121,483;-496,121,496;-496,121,509;-496,121,522;-496,121,535;-496,121,548;-496,121,561;-496,121,574;-496,121,587;-496,121,600;-483,121,470;-483,121,483;-483,121,496;-483,121,509;-483,121,522;-483,121,535;-483,121,548;-483,121,561;-483,121,574;-483,121,587;-483,121,600;-470,121,470;-470,121,483;-470,121,496;-470,121,509;-470,121,522;-470,121,535;-470,121,548;-470,121,561;-470,121,574;-470,121,587;-470,121,600;-457,121,470;-457,121,483;-457,121,496;-457,121,509;-457,121,522;-457,121,535;-457,121,548;-457,121,561;-457,121,574;-457,121,587;-457,121,600;-444,121,470;-444,121,483;-444,121,496;-444,121,509;-444,121,522;-444,121,535;-444,121,548;-444,121,561;-444,121,574;-444,121,587;-444,121,600;-544,136,369;-544,136,382;-544,136,395;-544,136,408;-544,136,421;-544,136,434;-544,136,447;-544,136,460;-531,136,369;-531,136,382;-531,136,395;-531,136,408;-531,136,421;-531,136,434;-531,136,447;-531,136,460;-518,136,369;-518,136,382;-518,136,395;-518,136,408;-518,136,421;-518,136,434;-518,136,447;-518,136,460;-505,136,369;1437=-505,136,395;-505,136,408;-505,136,421;1442=-505,136,460;-492,136,369;-492,136,382;-492,136,395;1448=-492,136,434;-492,136,447;-492,136,460;-479,136,369;-479,136,382;-479,136,395;1456=-479,136,434;-479,136,447;-479,136,460;-466,136,369;-466,136,382;-466,136,395;-466,136,408;-466,136,421;-466,136,434;-466,136,447;-466,136,460;-453,136,369;-453,136,382;-453,136,395;-453,136,408;-453,136,421;-453,136,434;-453,136,447;-453,136,460;-440,136,369;-440,136,382;-440,136,395;-440,136,408;-440,136,421;-440,136,434;-440,136,447;-440,136,460;-372,66,-252;-372,66,-239;-372,66,-226;-359,66,-252;-359,66,-239;-359,66,-226;-346,66,-252;-346,66,-239;-346,66,-226;-333,66,-252;-333,66,-239;-333,66,-226;-320,66,-252;-320,66,-239;-320,66,-226;-307,66,-252;-307,66,-239;-307,66,-226;-294,66,-252;-294,66,-239;-294,66,-226;-281,66,-252;-281,66,-239;-281,66,-226;-268,66,-252;-268,66,-239;-268,66,-226;-255,66,-252;-255,66,-239;-255,66,-226;-242,66,-252;-242,66,-239;-242,66,-226;1517=-435,66,-48;-435,66,-35;-435,66,-22;-435,66,-9;-435,66,4;-435,66,17;-435,66,30;1526=-422,66,-61;-422,66,-48;-422,66,-35;-422,66,-22;-422,66,-9;-422,66,4;-422,66,17;-422,66,30;-422,66,43;1536=-409,66,-61;-409,66,-48;-409,66,-35;-409,66,-22;-409,66,-9;-409,66,4;-409,66,17;-409,66,30;-409,66,43;-409,66,56;-396,66,-61;-396,66,-48;-396,66,-35;-396,66,-22;-396,66,-9;-396,66,4;-396,66,17;-396,66,30;-396,66,43;-396,66,56;-383,66,-61;-383,66,-48;-383,66,-35;-383,66,-22;-383,66,-9;-383,66,4;-383,66,17;-383,66,30;-383,66,43;-383,66,56;-474,66,-110;-474,66,-97;-474,66,-84;-461,66,-110;-461,66,-97;-461,66,-84;1573=-448,66,-97;-448,66,-84;1576=-435,66,-97;-435,66,-84;1580=-422,66,-84;1583=-409,66,-84;1585=-396,66,-97;-396,66,-84;-383,66,-110;-383,66,-97;-383,66,-84;-474,88,-129;-474,88,-116;-461,88,-129;-461,88,-116;-448,88,-129;-448,88,-116;-435,88,-129;-435,88,-116;-422,88,-129;-422,88,-116;-409,88,-129;-409,88,-116;-396,88,-129;-396,88,-116;-383,88,-129;-383,88,-116;-396,88,-245;-396,88,-232;-396,88,-219;-396,88,-206;-396,88,-193;-396,88,-180;-396,88,-167;-396,88,-154;-396,88,-141;-383,88,-245;-383,88,-232;-383,88,-219;-383,88,-206;-383,88,-193;-383,88,-180;-383,88,-167;-383,88,-154;-383,88,-141;-472,102,-247;-472,102,-234;-472,102,-221;-472,102,-208;-459,102,-247;-459,102,-234;-459,102,-221;-459,102,-208;-446,102,-247;-446,102,-234;-446,102,-221;-446,102,-208;-470,109,-188;-470,109,-175;-470,109,-162;-470,109,-149;-470,109,-136;-457,109,-188;1644=-457,109,-149;-457,109,-136;-444,109,-188;1649=-444,109,-149;-444,109,-136;-431,109,-188;-431,109,-175;1655=-431,109,-136;-418,109,-188;-418,109,-175;-418,109,-162;-418,109,-149;-418,109,-136;-405,109,-188;-405,109,-175;-405,109,-162;-405,109,-149;-405,109,-136;1667=-531,66,-10;-531,66,3;-531,66,16;1671=-518,66,-23;1675=-518,66,29;-505,66,-23;1680=-505,66,29;-492,66,-23;-492,66,-10;-492,66,3;-492,66,16;-492,66,29;-479,66,-23;-479,66,-10;-479,66,3;-479,66,16;-479,66,29;-466,66,-23;-466,66,-10;-466,66,3;-466,66,16;-466,66,29;197,66,-247;197,66,-234;197,66,-221;197,66,-208;197,66,-195;197,66,-182;197,66,-169;210,66,-247;210,66,-234;210,66,-221;210,66,-208;210,66,-195;210,66,-182;210,66,-169;223,66,-247;223,66,-234;223,66,-221;223,66,-208;223,66,-195;223,66,-182;223,66,-169;236,66,-247;236,66,-234;236,66,-221;236,66,-208;236,66,-195;236,66,-182;236,66,-169;249,66,-247;249,66,-234;249,66,-221;249,66,-208;249,66,-195;249,66,-182;249,66,-169;262,66,-247;262,66,-234;262,66,-221;262,66,-208;262,66,-195;262,66,-182;262,66,-169;275,66,-247;275,66,-234;275,66,-221;275,66,-208;275,66,-195;275,66,-182;275,66,-169;288,66,-247;288,66,-234;288,66,-221;288,66,-208;288,66,-195;288,66,-182;288,66,-169;301,66,-247;301,66,-234;301,66,-221;301,66,-208;301,66,-195;301,66,-182;301,66,-169;314,66,-247;314,66,-234;314,66,-221;314,66,-208;314,66,-195;314,66,-182;314,66,-169;130,66,-139;130,66,-126;130,66,-113;130,66,-100;130,66,-87;143,66,-139;143,66,-126;143,66,-113;143,66,-100;143,66,-87;156,66,-139;156,66,-126;156,66,-113;156,66,-100;156,66,-87;169,66,-139;169,66,-126;169,66,-113;169,66,-100;169,66,-87;182,66,-139;182,66,-126;182,66,-113;182,66,-100;182,66,-87;1792=195,66,-126;195,66,-113;195,66,-100;195,66,-87;1797=208,66,-126;208,66,-113;208,66,-100;208,66,-87;221,66,-139;221,66,-126;221,66,-113;221,66,-100;221,66,-87;234,66,-139;234,66,-126;234,66,-113;234,66,-100;234,66,-87;247,66,-139;247,66,-126;247,66,-113;247,66,-100;247,66,-87;260,66,-139;260,66,-126;260,66,-113;260,66,-100;260,66,-87;273,66,-139;273,66,-126;273,66,-113;273,66,-100;273,66,-87;286,66,-139;286,66,-126;286,66,-113;286,66,-100;286,66,-87;-389,18,90;-389,18,103;-389,18,116;1838=-376,18,90;-376,18,103;-376,18,116;-376,18,129;-376,18,142;-376,18,155;-376,18,168;-363,18,90;-363,18,103;-363,18,116;-363,18,129;-363,18,142;-363,18,155;-363,18,168;-350,18,90;-350,18,103;-350,18,116;-350,18,129;-350,18,142;-350,18,155;-350,18,168;-337,18,90;-337,18,103;-337,18,116;-337,18,129;-337,18,142;-337,18,155;-337,18,168;-324,18,90;-324,18,103;-324,18,116;-324,18,129;-324,18,142;-324,18,155;-324,18,168;-311,18,90;-311,18,103;-311,18,116;-311,18,129;-311,18,142;-311,18,155;-311,18,168;-298,18,90;-298,18,103;-298,18,116;-298,18,129;-298,18,142;-298,18,155;-298,18,168;-285,18,90;-285,18,103;-285,18,116;-285,18,129;-285,18,142;-285,18,155;-285,18,168;-272,18,90;-272,18,103;-272,18,116;-272,18,129;-272,18,142;-272,18,155;-272,18,168;1906=-379,18,188;-379,18,201;-379,18,214;-379,18,227;-379,18,240;-366,18,188;-366,18,201;-366,18,214;-366,18,227;-366,18,240;-353,18,188;-353,18,201;-353,18,214;-353,18,227;-353,18,240;-340,18,188;-340,18,201;-340,18,214;-340,18,227;-340,18,240;-327,18,188;-327,18,201;-327,18,214;-327,18,227;-327,18,240;-314,18,188;-314,18,201;-314,18,214;-314,18,227;-314,18,240;-423,44,264;-423,44,277;-423,44,290;-423,44,303;-410,44,264;1943=-410,44,303;-397,44,264;-397,44,277;-397,44,290;-397,44,303;-384,44,264;-384,44,277;-384,44,290;-384,44,303;-371,44,264;-371,44,277;-371,44,290;-371,44,303;-358,44,264;-358,44,277;-358,44,290;-358,44,303;1961=-345,44,277;-345,44,290;-345,44,303;1965=-332,44,277;-332,44,290;-332,44,303;1969=-319,44,277;-319,44,290;-319,44,303;1973=-306,44,277;-306,44,290;-306,44,303;1977=-293,44,277;-293,44,290;-293,44,303;-385,18,317;-385,18,330;-372,18,317;1984=-359,18,317;-359,18,330;-346,18,317;-346,18,330;-333,18,317;-333,18,330;-320,18,317;-320,18,330;-307,18,317;-307,18,330;-294,18,317;-294,18,330;-281,18,317;-281,18,330;-382,66,175;-382,66,188;2005=-369,66,175;-369,66,188;2010=-369,66,240;-369,66,253;-356,66,175;-356,66,188;2017=-356,66,240;-356,66,253;-343,66,175;-343,66,188;-343,66,201;-343,66,214;-343,66,227;-343,66,240;2026=-330,66,175;-330,66,188;-330,66,201;-330,66,214;-330,66,227;-330,66,240;2033=-317,66,175;-317,66,188;-317,66,201;-317,66,214;-317,66,227;-316,66,237;-317,66,253;-304,66,175;-304,66,188;-304,66,201;-304,66,214;-304,66,227;-304,66,240;-304,66,253;-379,48,359;-379,48,372;-379,48,385;-379,48,398;-366,48,359;-366,48,372;-366,48,385;-366,48,398;-353,48,359;-353,48,372;-353,48,385;2059=-340,48,359;-340,48,372;-340,48,385;-340,48,398;-327,48,359;-327,48,372;-327,48,385;-327,48,398;-314,48,359;-314,48,372;-314,48,385;-314,48,398;-301,48,359;-301,48,372;-301,48,385;-301,48,398;-523,48,384;-523,48,397;-523,48,410;-510,48,384;-510,48,397;-510,48,410;-497,48,384;-497,48,397;2084=-484,48,384;-484,48,397;2087=-471,48,384;-471,48,397;2090=-458,48,384;-458,48,397;2093=-445,48,384;-445,48,397;2096=-432,48,384;-432,48,397;2099=-419,48,384;-419,48,397;2103=-406,48,397;2105=-393,48,384;-393,48,397;-393,48,410;2120=-496,48,427;-496,48,440;-496,48,453;-496,48,466;-496,48,479;-496,48,492;-496,48,505;-496,48,518;-496,48,531;-496,48,544;-496,48,557;-496,48,570;2144=-432,70,426;-432,70,439;-432,70,452;-432,70,465;-419,70,426;-419,70,439;-419,70,452;-419,70,465;-406,70,426;-406,70,439;-406,70,452;-406,70,465;-393,70,426;-393,70,439;-393,70,452;-393,70,465;2168=-358,80,449;-358,80,462;-345,80,436;-345,80,449;-345,80,462;-332,80,436;-332,80,449;-332,80,462;-319,80,436;-319,80,449;-319,80,462;-14,2,162;-14,2,175;-14,2,188;-14,2,201;-1,2,162;-1,2,175;-1,2,188;-1,2,201;12,2,162;12,2,175;12,2,188;12,2,201;25,2,162;25,2,175;25,2,188;25,2,201;38,2,162;38,2,175;38,2,188;38,2,201;51,2,162;51,2,175;51,2,188;51,2,201;-196,2,267;-196,2,280;-196,2,293;-196,2,306;-196,2,319;-196,2,332;2210=-183,2,267;-183,2,280;-183,2,293;-183,2,306;-183,2,319;-183,2,332;2217=-170,2,267;-170,2,280;-170,2,293;-170,2,306;-170,2,319;-170,2,332;2224=-157,2,267;-157,2,280;-157,2,293;-157,2,306;-157,2,319;-157,2,332;2231=-144,2,267;-144,2,280;-144,2,293;-144,2,306;-144,2,319;-144,2,332;2238=-131,2,267;-131,2,280;-131,2,293;-131,2,306;-131,2,319;-131,2,332;2245=-118,2,267;-118,2,280;-118,2,293;-118,2,306;-118,2,319;-118,2,332;2252=-105,2,267;-105,2,280;-105,2,293;-105,2,306;-105,2,319;-105,2,332;2259=-92,2,267;-92,2,280;-92,2,293;-92,2,306;-92,2,319;-92,2,332;2267=-79,2,280;-79,2,293;-79,2,306;-79,2,319;-79,2,332;2273=-66,2,267;-66,2,280;-66,2,293;-66,2,306;-66,2,319;-66,2,332;2280=-53,2,267;2282=-53,2,293;-53,2,306;-53,2,319;-53,2,332;2287=-40,2,267;2289=-40,2,293;-40,2,306;-40,2,319;-40,2,332;2294=-27,2,267;-27,2,280;-27,2,293;-27,2,306;-27,2,319;-27,2,332;2302=-14,2,280;-14,2,293;-14,2,306;-14,2,319;-14,2,332;2309=-1,2,280;-1,2,293;-1,2,306;-1,2,319;-1,2,332;2315=12,2,267;12,2,280;12,2,293;12,2,306;12,2,319;12,2,332;12,2,345;25,2,267;25,2,280;25,2,293;25,2,306;25,2,319;2329=38,2,267;38,2,280;38,2,293;38,2,306;38,2,319;2336=51,2,267;51,2,280;51,2,293;51,2,306;51,2,319;2343=-273,2,288;-273,2,301;2346=-260,2,288;-260,2,301;-260,2,314;-247,2,288;-247,2,301;-247,2,314;-234,2,288;-234,2,301;-234,2,314;-221,2,288;-221,2,301;-221,2,314;-208,2,288;-208,2,301;-208,2,314;25,2,133;25,2,146;38,2,133;38,2,146;2366=51,2,146;67,17,167;67,17,180;67,17,193;67,17,206;67,17,219;67,17,232;67,17,245;80,17,167;80,17,180;80,17,193;80,17,206;80,17,219;80,17,232;80,17,245;93,17,167;93,17,180;93,17,193;93,17,206;93,17,219;93,17,232;2388=-94,18,-61;-94,18,-48;-94,18,-35;-94,18,-22;-94,18,-9;-94,18,4;-94,18,17;-94,18,30;-94,18,43;-81,18,-61;-81,18,-48;-81,18,-35;-81,18,-22;-81,18,-9;-81,18,4;-81,18,17;-81,18,30;-81,18,43;-68,18,-61;-68,18,-48;-68,18,-35;-68,18,-22;-68,18,-9;-68,18,4;-68,18,17;-68,18,30;-68,18,43;-55,18,-61;-55,18,-48;-55,18,-35;-55,18,-22;-55,18,-9;-55,18,4;-55,18,17;-55,18,30;-55,18,43;-42,18,-61;-42,18,-48;-42,18,-35;-42,18,-22;-42,18,-9;-42,18,4;-42,18,17;-42,18,30;-42,18,43;-29,18,-61;-29,18,-48;-29,18,-35;-29,18,-22;-29,18,-9;-29,18,4;-29,18,17;-29,18,30;-29,18,43;-16,18,-61;-16,18,-48;-16,18,-35;-16,18,-22;-16,18,-9;-16,18,4;-16,18,17;-16,18,30;-16,18,43;-3,18,-61;-3,18,-48;-3,18,-35;-3,18,-22;-3,18,-9;-3,18,4;-3,18,17;-3,18,30;-3,18,43;10,18,-61;10,18,-48;10,18,-35;10,18,-22;10,18,-9;10,18,4;10,18,17;10,18,30;10,18,43;2470=64,63,272;64,63,285;2473=64,63,311;64,63,324;77,63,259;77,63,272;77,63,285;77,63,298;77,63,311;77,63,324;90,63,259;90,63,272;90,63,285;90,63,298;90,63,311;90,63,324;103,63,259;103,63,272;103,63,285;103,63,298;103,63,311;2493=-218,18,-61;-218,18,-48;-218,18,-35;-218,18,-22;-218,18,-9;-218,18,4;-218,18,17;-218,18,30;-218,18,43;-205,18,-61;-205,18,-48;-205,18,-35;-205,18,-22;-205,18,-9;-205,18,4;-205,18,17;-205,18,30;-205,18,43;-192,18,-61;-192,18,-48;-192,18,-35;-192,18,-22;-192,18,-9;-192,18,4;-192,18,17;-192,18,30;-192,18,43;-179,18,-61;-179,18,-48;-179,18,-35;-179,18,-22;-179,18,-9;-179,18,4;-179,18,17;-179,18,30;-179,18,43;-166,18,-61;-166,18,-48;-166,18,-35;-166,18,-22;-166,18,-9;-166,18,4;-166,18,17;-166,18,30;-166,18,43;-153,18,-61;-153,18,-48;-153,18,-35;-153,18,-22;-153,18,-9;-153,18,4;-153,18,17;-153,18,30;-153,18,43;-140,18,-61;-140,18,-48;-140,18,-35;-140,18,-22;-140,18,-9;-140,18,4;-140,18,17;-140,18,30;-140,18,43;378,94,-221;378,94,-208;378,94,-195;378,94,-182;378,94,-169;378,94,-156;378,94,-143;378,94,-130;391,94,-221;391,94,-208;391,94,-195;391,94,-182;391,94,-169;391,94,-156;391,94,-143;391,94,-130;404,94,-221;404,94,-208;404,94,-195;404,94,-182;404,94,-169;404,94,-156;404,94,-143;404,94,-130;417,94,-221;417,94,-208;417,94,-195;417,94,-182;417,94,-169;417,94,-156;417,94,-143;417,94,-130;430,94,-221;430,94,-208;430,94,-195;430,94,-182;430,94,-169;430,94,-156;430,94,-143;430,94,-130;443,94,-221;443,94,-208;443,94,-195;443,94,-182;443,94,-169;443,94,-156;443,94,-143;443,94,-130;456,94,-221;456,94,-208;456,94,-195;456,94,-182;456,94,-169;456,94,-156;456,94,-143;456,94,-130;469,94,-221;469,94,-208;469,94,-195;469,94,-182;469,94,-169;469,94,-156;469,94,-143;469,94,-130;-246,2,71;-246,2,84;-246,2,97;-246,2,110;-246,2,123;-246,2,136;-246,2,149;-246,2,162;-246,2,175;-246,2,188;-246,2,201;-246,2,214;-246,2,227;-246,2,240;2635=-233,2,71;-233,2,84;-233,2,97;-233,2,110;-233,2,123;-233,2,136;-233,2,149;-233,2,162;-233,2,175;-233,2,188;-233,2,201;-233,2,214;-233,2,227;-233,2,240;-232,2,247;-220,2,71;-220,2,84;-220,2,97;-220,2,110;-220,2,123;-220,2,136;-220,2,149;-220,2,162;-220,2,175;-220,2,188;-220,2,201;-220,2,214;-220,2,227;-220,2,240;-220,2,253;-207,2,71;-207,2,84;-207,2,97;-207,2,110;-207,2,123;-207,2,136;-207,2,149;-207,2,162;-207,2,175;-207,2,188;-207,2,201;-207,2,214;-207,2,227;-207,2,240;-207,2,253;-194,2,71;-194,2,84;-194,2,97;-194,2,110;-194,2,123;-194,2,136;-194,2,149;-194,2,162;-194,2,175;-194,2,188;-194,2,201;-194,2,214;-194,2,227;-194,2,240;-194,2,253;-181,2,71;-181,2,84;-181,2,97;-181,2,110;-181,2,123;-181,2,136;-181,2,149;-181,2,162;-181,2,175;-181,2,188;-181,2,201;-181,2,214;-181,2,227;-181,2,240;-181,2,253;-168,2,71;-168,2,84;-168,2,97;-168,2,110;-168,2,123;-168,2,136;-168,2,149;-168,2,162;-168,2,175;-168,2,188;-168,2,201;-168,2,214;-168,2,227;-168,2,240;-168,2,253;-283,17,380;314,134,20;219,2,150;123,2,140;34,6,336;31,14,350;18,14,360;87,12,332;69,12,335;59,14,343;61,14,357;50,14,373;27,14,397;5,14,406;29,14,374;82,25,348;74,26,367;63,25,384;40,33,426;3,32,418;52,32,458;68,32,452;226,45,481;206,45,464;186,45,445;152,45,443;169,45,461;190,45,484;169,45,503;148,45,480;131,45,462;140,32,405;151,32,417;129,33,437;114,33,426;96,32,440;107,32,457;95,32,468;96,32,488;121,33,495;137,33,512;119,43,468;81,32,447;76,32,466;165,32,521;176,32,545;170,32,573;166,32,706;107,32,701;19,32,692;16,50,627;14,66,554;14,66,535;14,72,515;14,73,484;8,72,461;-7,63,460;32,72,492;146,32,527;150,32,557;166,32,558;135,32,557;123,32,556;122,32,544;133,32,544;122,33,530;132,32,530;33,22,414;27,11,348;16,11,353;75,5,293;-213,13,341;-222,17,351;-233,18,349;-237,18,339;-247,18,341;-245,18,351;-233,17,365;-233,18,387;-261,17,326;-232,4,278;2807=-222,4,270;-207,2,261;-131,5,254;-131,5,239;-131,5,227;-144,5,253;-144,5,238;-157,4,253;-155,5,238;-152,4,219;-141,5,223;11,8,146;-1,8,146;-14,8,146;11,11,132;-1,11,132;-14,11,132;11,14,117;-1,14,117;-14,14,117;11,17,102;-1,17,102;-14,17,102;11,20,87;-1,20,87;-14,20,87;11,20,72;-1,20,72;-11,20,75;10,20,58;-2,20,57;-21,20,70;-15,20,57;-281,17,362;-290,19,351;-281,19,343;-261,17,364;-259,17,342;-238,17,356;-200,6,337;-47,5,287;-52,5,278;-42,5,278;-221,14,343;-225,4,319;-256,17,337;-265,17,343;55,2,128;-206,5,323;-202,3,328;-221,15,348;-216,4,319;56,5,218;104,34,180;78,23,149;256,34,156;259,33,184;282,33,183;261,45,252;261,45,240;261,45,227;261,45,215;261,40,202;278,45,252;278,46,240;278,46,227;282,40,204;292,48,219;102,19,173;102,19,186;60,4,218;288,47,202;247,4,107;247,4,94;262,4,94;262,4,107;279,4,133;291,4,133;304,4,133;345,4,77;331,4,66;345,13,101;344,24,131;289,48,132;266,58,131;268,58,118;319,58,133;286,58,112;304,62,105;273,58,85;256,58,77;256,58,91;256,58,115;256,58,131;247,49,103;-76,20,56;-95,20,56;167,20,51;205,28,6;206,36,32;209,41,51;217,41,49;216,41,55;234,41,55;217,48,27;217,54,9;217,61,-14;217,68,-37;217,68,-60;236,49,27;237,54,8;238,62,-16;239,68,-38;241,68,-63;217,68,-81;250,68,-36;251,68,-15;251,68,14;251,75,24;251,71,35;256,67,52;250,64,62;262,70,66;275,70,66;289,70,66;303,70,66;317,70,66;317,84,80;303,83,80;289,83,80;275,83,80;262,83,80;275,92,93;289,92,93;303,92,93;317,92,93;317,92,116;303,92,116;289,92,116;275,92,116;262,83,128;275,83,128;289,83,128;303,83,128;317,83,128;317,70,142;303,70,142;289,70,142;275,70,142;251,20,61;252,20,49;254,20,37;258,29,36;266,29,37;266,29,49;279,29,49;279,29,37;294,37,49;294,37,37;314,37,49;314,37,37;-124,20,20;-106,33,-23;-115,33,-23;-122,33,-23;-130,33,-23;-129,33,-34;-122,33,-34;-115,33,-34;-106,33,-34;-129,28,-13;-118,26,-14;-112,25,-13;-113,20,-4;163,20,50;107,22,-64;69,19,48;62,19,52;66,19,62;52,19,56;72,19,61;37,19,59;31,19,53;284,66,-72;284,88,-51;284,88,-46;284,6,-46;403,6,-37;166,67,-158;166,66,-68;148,66,-68;223,66,-154;234,66,-154;247,66,-154;260,66,-154;273,66,-154;286,66,-154;299,66,-154;312,66,-154;325,66,-154;338,66,-154;310,66,-142;326,66,-142;342,66,-142;296,66,-133;296,66,-120;296,66,-107;296,66,-94;296,66,-81;296,66,-72;272,66,-72;272,66,-62;279,66,-62;302,66,-35;283,66,-35;261,66,-36;261,66,-53;302,66,-62;293,82,-45;270,82,-45;342,66,-126;342,66,-112;359,66,-126;359,66,-112;374,66,-106;374,66,-84;395,66,-71;418,66,-74;431,70,-81;310,74,-120;326,74,-120;326,79,-104;310,79,-104;310,84,-90;326,84,-90;326,89,-75;310,89,-75;310,94,-60;326,94,-60;326,99,-45;310,99,-45;310,103,-28;326,103,-28;336,91,-76;336,91,-90;349,92,-84;364,91,-76;363,92,-90;349,91,-98;326,103,-18;310,103,-18;310,103,-5;326,103,-5;287,103,-25;287,103,-14;287,103,-2;275,103,0;263,103,0;285,103,12;275,103,12;263,103,12;284,103,26;275,103,26;263,103,26;275,109,-10;275,110,-30;264,110,-30;265,109,-11;264,110,-21;314,133,4;314,135,31;296,122,12;296,122,39;329,69,-184;329,72,-199;365,93,-215;370,85,-240;372,88,-250;374,88,-269;392,88,-271;411,88,-273;430,88,-275;447,88,-276;394,88,-259;413,88,-259;436,88,-259;478,88,-253;487,88,-240;443,101,-288;421,101,-286;400,101,-284;387,101,-283;402,101,-302;384,101,-323;404,117,-316;389,116,-331;384,115,-340;401,116,-358;417,117,-374;432,117,-389;448,117,-405;455,123,-413;461,130,-408;462,130,-381;402,130,-334;417,130,-353;432,130,-372;447,130,-391;417,130,-323;423,131,-333;431,130,-314;485,130,-406;457,130,-356;445,133,-303;444,130,-338;447,130,-332;460,137,-320;461,137,-313;494,138,-345;504,138,-324;496,138,-365;523,138,-316;554,142,-363;535,138,-384;464,130,-295;475,130,-289;514,130,-276;562,130,-300;609,130,-324;613,123,-332;609,112,-340;600,104,-352;599,104,-362;617,104,-372;603,104,-382;-304,66,-65;-396,66,-107;-402,66,-96;-447,68,-103;-422,68,-91;-405,79,-110;-411,79,-110;-424,79,-110;-437,79,-110;-416,79,-102;-407,88,-206;-418,88,-206;-407,88,-219;-418,88,-219;-428,89,-225;-417,89,-233;-415,89,-246;-423,96,-247;-424,96,-235;-431,96,-236;-433,96,-245;-441,103,-233;-436,103,-206;-432,110,-196;-406,110,-196;-194,87,-224;-141,110,-224;-116,118,-224;-117,118,-186;-117,118,-169;-95,118,-166;-87,118,-147;-87,118,-95;-79,118,-86;-103,119,-81;17,148,-83;84,176,-81;99,177,-71;45,161,-71;17,148,-71;-34,125,-71;17,148,-60;17,88,-60;-88,118,-125;-97,127,-103;-97,127,-122;-105,128,-114;-118,127,-114;-113,119,-81;-113,119,-71;-103,119,-71;-454,66,-8;-454,66,6;-365,68,-66;-360,68,-55;-358,68,55;-358,68,73;-378,68,70;-414,63,81;-327,68,-70;-351,68,-69;-317,68,-65;-328,54,-26;-328,36,21;-328,20,77;-350,54,-26;-350,36,21;-350,20,77;-445,42,111;-392,20,111;-392,20,97;-419,25,103;-420,23,154;-420,25,140;-435,41,131;-436,37,157;-460,41,132;-472,47,130;-474,60,112;-449,41,143;-477,48,143;-446,37,160;-462,37,158;-483,37,162;-446,30,172;-464,30,168;-491,30,172;-456,30,165;-429,30,95;-439,37,91;-450,37,86;-464,37,86;-483,37,83;-426,30,85;-414,26,90;-407,26,126;-438,30,79;-458,30,81;-468,30,81;-263,18,159;-263,18,174;-278,18,174;-263,18,189;-278,18,189;-263,18,204;-278,18,204;-263,18,219;-278,18,219;-263,18,234;-278,18,234;-285,18,189;-285,18,204;-285,18,221;-268,18,247;-262,18,245;-268,27,262;-249,27,270;-251,27,253;-282,20,245;-263,30,134;-263,50,88;-238,34,77;-206,34,77;-194,29,63;-269,51,70;-275,51,58;-293,51,52;-312,51,52;-312,69,36;-315,68,5;-308,68,5;-280,74,0;-268,74,0;-251,55,-1;-228,55,-1;-260,45,-52;-260,45,-23;-260,45,3;-259,45,23;-267,51,81;-276,51,74;-287,51,73;-298,51,80;-311,51,80;-306,68,-13;-298,74,4;-285,74,22;-317,68,-26;-339,44,271;-321,44,271;-339,66,253;-397,28,128;-353,73,222;-353,73,213;-353,73,204;-184,28,53;-229,35,50;-227,68,-54;-318,51,45;-307,51,44;-304,52,52;-340,46,256;-331,46,259;-350,46,259;-467,47,125;-471,47,125;-483,47,125;-483,47,130;-477,47,133;-468,47,134;-471,116,-71;-456,116,-71;-441,116,-71;-426,116,-71;-411,116,-71;-396,116,-71;3320=-471,116,-56;-456,116,-56;-441,116,-56;-426,116,-56;-411,116,-56;-396,116,-56;-381,116,-56;3328=-471,116,-41;-456,116,-41;-441,116,-41;-426,116,-41;-411,116,-41;-396,116,-41;-381,116,-41;-366,116,-41;-471,116,-26;-456,116,-26;-441,116,-26;-426,116,-26;-411,116,-26;-396,116,-26;-381,116,-26;-366,116,-26;-471,116,-11;-456,116,-11;-441,116,-11;-426,116,-11;-411,116,-11;-396,116,-11;-381,116,-11;-366,116,-11;-471,116,4;-456,116,4;-441,116,4;-426,116,4;-411,116,4;-396,116,4;-381,116,4;-366,116,4;-471,116,19;-456,116,19;-441,116,19;-426,116,19;-411,116,19;-396,116,19;-381,116,19;-366,116,19;-471,116,34;3370=-441,116,34;-426,116,34;-411,116,34;-396,116,34;-381,116,34;-366,116,34;-471,116,49;-456,116,49;-441,116,49;-426,116,49;-411,116,49;-396,116,49;-381,116,49;-366,116,49;-471,116,64;-456,116,64;-441,116,64;-426,116,64;-411,116,64;-396,116,64;-381,116,64;3392=-463,116,40;-451,116,28;-457,116,33;16,176,-88;-17,176,-179;-39,177,-189;-4,176,-189;-51,184,-210;-29,184,-210;-2,184,-210;-2,184,-224;-34,184,-227;-11,184,-238;-39,194,-241;-38,206,-250;-130,232,-250;-340,134,-250;-340,132,-265;-340,132,-292;-340,132,-301;-340,132,-338;-340,132,-349;-340,132,-380;-20,176,-188;-25,176,-198;10,179,-232;10,179,-208;142,182,-219;125,182,-232;201,162,-199;132,170,-179;132,170,-187;144,169,-182;153,160,-185;163,160,-154;200,160,-162;225,160,-196;147,160,-162;49,229,-408;44,232,-418;23,229,-409;21,232,-418;94,229,-424;140,229,-455;152,231,-450;163,231,-444;173,241,-429;182,241,-422;187,248,-398;187,248,-387;186,256,-368;185,256,-354;184,263,-340;179,263,-329;172,273,-318;163,273,-309;154,279,-295;144,279,-289;131,285,-277;119,285,-278;90,310,-284;34,304,-298;-18,310,-283;-17,313,-270;34,304,-325;35,199,-330;21,192,-300;11,195,-301;-46,195,-303;-86,183,-323;-92,183,-296;-60,183,-305;33,236,-512;-494,52,410;-300,17,343;-324,33,349;-413,50,412;-434,50,407;-380,72,458;-381,72,446;-406,50,387;-320,95,471;-320,95,481;-320,95,491;-320,95,501;-320,95,511;-328,95,471;-328,95,481;-328,95,491;-328,95,501;-328,95,511;-328,95,521;-336,95,471;-336,95,481;-336,95,491;-336,95,501;-336,95,511;-336,95,521;-344,95,471;-344,95,481;-344,95,491;-344,95,501;-344,95,511;-344,95,521;-352,95,471;-352,95,481;-352,95,491;-352,95,501;-352,95,511;-352,95,521;-360,95,471;-360,95,481;-360,95,491;-360,95,501;-360,95,511;-360,95,521;-368,95,471;-368,95,481;-368,95,491;-368,95,501;-368,95,511;-376,95,471;-376,95,481;-376,95,491;-376,95,501;-376,95,511;-384,95,471;-384,95,481;-384,95,491;-384,95,501;-392,95,471;-392,95,481;-392,95,491;-392,95,501;-400,95,471;-400,95,481;-400,95,491;-400,95,501;-408,95,471;-408,95,481;-408,95,491;-416,95,471;-416,95,481;-416,95,491;-424,95,471;-424,95,481;-432,95,471;-432,95,481;-344,95,528;-433,109,604;-433,109,594;-433,109,584;-433,109,574;-433,109,564;-433,109,554;-433,109,544;-433,109,534;-433,109,524;-433,109,514;-433,109,504;-433,109,494;-423,109,604;-423,109,594;-423,109,584;-423,109,574;-423,109,564;-423,109,554;-423,109,544;-423,109,534;-423,109,524;-423,109,514;-423,109,504;-413,109,594;-413,109,584;-413,109,574;3568=-413,109,554;-413,109,544;-413,109,534;-413,109,524;-413,109,514;-403,109,584;-403,109,574;3576=-403,109,554;-403,109,544;-403,109,534;-403,109,524;-403,109,514;-393,109,574;3583=-393,109,554;-393,109,544;-393,109,534;-393,109,524;-393,109,514;-383,109,564;-383,109,554;-383,109,544;-383,109,534;-383,109,524;-373,109,554;-373,109,544;-373,109,534;-373,109,524;-363,109,544;-363,109,534;-353,109,534;-413,109,504;-184,72,509;-138,72,499;-178,73,533;-368,81,459;-368,81,449;-483,142,411;-543,123,462;-534,123,462;-525,123,462;-516,123,462;-507,123,462;-498,123,462;-489,123,462;-480,123,462;-471,123,462;-462,123,462;-453,123,462;-444,123,462;-204,17,370;-315,82,415;-285,79,416;-370,88,436;-352,89,431;-334,89,423;-335,88,406;-350,88,411;-371,87,420;-378,81,410;-387,81,395;-393,81,374;-398,92,361;-410,101,349;-394,91,348;-394,90,308;-353,46,350;-458,122,347;131,65,281;142,65,270;114,65,296;152,65,259;121,65,259;127,65,311;146,65,297;129,65,335;173,66,309;175,65,329;157,65,345;165,71,353;182,71,338;192,71,351;177,71,364;197,77,357;183,77,370;204,77,391;216,77,381;221,84,387;209,84,397;236,84,407;228,84,414;242,89,414;234,89,420;252,91,435;158,65,327;276,25251,-715;284,25253,-723;277,25255,-730;271,25257,-725;263,25255,-730;256,25253,-723;264,25251,-714;271,25283,-837;271,25292,-844;258,25285,-846;263,25292,-848;285,25285,-846;280,25292,-848;286,25290,-866;258,25290,-866;271,25292,-866;3681=172,66,-83;74,19,38;3686=-326,66,253;3689=-228,2,266",
Links = "1:1,7,8,2744;2:1,6,7,8;3:1,6,7,8;4:1,6,7,8;5:1,6,7,8;6:1,6,7,8;7:6,7;8:1,7,8,2737,2760;9:1,6,7,8;10:1,6,7,8;11:1,6,7,8;12:1,6,7,8;13:1,6,7,8;14:6,7;15:1,7,8,2730,2753;16:1,6,7,8;17:1,6,7,8;18:1,6,7,8;19:1,6,7,8;20:1,6,7,8;21:6,7;22:1,2740,2741,2746;23:1,8,2740;24:1,7,8;25:1,6,7,8;26:1,6,7,8;27:1,6,7,8;28:6,7;31:1,7,8,2732;32:1,6,7,8;33:1,6,7,8;34:1,6,7,8;35:6,7;38:1,2725,2726,2727,2752,2753;39:1,2726,2751,2752;40:1,2725,2748,2750;41:1,2746,2747,2749;42:2745,2746;43:1,6,7;44:1,6,7,86,95,96;45:1,5,6,7,85,94,95,96;46:1,5,6,7,94,95,96;47:1,5,6,7,94,95,96;48:5,6,94,95,96;49:1,7,2933;50:1,6,7;51:1,5,6,7;52:1,5,6,7;53:1,5,6,7;54:5,6,88,89,90;55:1,6,7;56:1,5,6,7;57:1,5,6,7;58:1,5,6,7;59:1,5,6,7;60:5,6;61:1,6,7;62:1,5,6,7;63:1,5,6,7;64:1,5,6,7;65:1,5,6,7;66:5,6;67:1,6,7;68:1,5,6,7;69:1,5,6,7;70:1,5,6,7;71:1,5,6,7;72:5,6;73:1,6,7;74:1,5,6,7;75:1,5,6,7;76:1,5,6,7;77:1,5,6,7;78:5,6,85;79:1,6,7;80:1,5,6,7;81:1,5,6,7;82:1,5,6,7;83:1,5,6,7;84:5,6,79,83;85:1,6;86:1,6,7;87:1,5,6,7;88:1,5,6,7;89:1,5,6,7;90:5,6,73,77,81;91:1,6;92:1,6,7;93:1,5,6,7;94:1,5,6,7;95:1,5,6,7;96:5,6,71,75;97:1;98:1;99:1;100:1,2805;101:1;102:69;103:1,9,10,2357,2358,2359;104:1,8,9,10,2357,2358,2359;105:1,8,9,10,2357,2358,2359;106:1,8,9,10,2357,2358,2359;107:1,8,9,10,2357,2358,2359;108:1,8,9,10,2357,2358,2359;109:1,8,9,10,2357,2358,2359;110:8,9,2357,2358,2879;112:1,9,10;113:1,8,9,10;114:1,8,9,10;115:1,8,9,10;116:1,8,9,10;117:1,8,9,10;118:1,8,9,10;119:8,9;121:1,9,10;122:1,8,9,10;123:1,8,9,10;124:1,8,9,10;125:1,8,9,10;126:1,8,9,10;127:1,8,9,10,3555;128:8,9;130:1,9,10;131:1,8,9,10;132:1,8,9,10;133:1,8,9,10;134:1,8,9,10;135:1,8,9;136:1,8,3546;137:3545;139:1;140:1;141:1;142:1;143:1;146:1,2837,2841;147:2836,2840;148:1,5,6,2403,2404,2405,2832;149:4,5,2403,2404,2405,2819;151:1,5,6,2395,2404;152:4,5,2394,2403,3145;153:1,5,6,2240,2398,2399,2400,2827;154:1,4,5,6,2814;155:1,4,5,6,2813;156:1,4,5,6;157:4,5,2398;158:1,2234,2235,2236,2822;159:1,2234,2235,2236;160:1,2234,2235,2236;161:1,2234,2235,2244,2742;162:2234,2741;163:1,4,5;164:1,3,4,5;165:1,3,4,2739;166:3,2738;167:1,4,5;168:1,3,4,5;169:3,4,5,2735;171:1;172:1;173:1;176:1,4,5;177:1,3,4,5;178:3,4;179:1,4,5;180:1,3,4,5;181:1,3,4,5;182:3,4;183:1,5;184:1,4,5;185:1,3,4,5;186:3,4;188:1,4,5;189:1,3,4,5;190:3,4;192:1,4,5;193:1,3,4,5;194:3,4;195:1;196:1;197:1,2707;199:1,8,9,2529;200:1,7,8,9;201:1,7,8,9;202:1,7,8,9;203:1,7,8,9;204:1,7,8,9;205:1,7,8,9;206:7,8;207:1,8,9,2521;208:1,7,8,9;209:1,7,8,9;210:1,7,8,9;211:1,7,8,9;212:1,7,8,9;213:1,7,8,9;214:7,8;215:1,8,9;216:1,7,8,9;217:1,7,8,9;218:1,7,8,9;219:1,7,8,9;220:1,7,8,9;221:1,7,8,9;222:7,8;223:1,8,9;224:1,7,8,9;225:1,7,8,9;226:1,7,8,9;227:1,7,8,9;228:1,7,8,9;229:1,7,8,9;230:7,8;231:1,8,9;232:1,7,8,9;233:1,7,8,9;234:1,7,8,9;235:1,7,8,9;236:1,7,8,9;237:1,7,8,9;238:7,8;239:1,8,9;240:1,7,8,9;241:1,7,8,9;242:1,7,8,9;243:1,7,8,9;244:1,7,8,9;245:1,7,8,9;246:7,8;247:1,8,9;248:1,7,8,9;249:1,7,8,9;250:1,7,8,9;251:1,7,8,9;252:1,7,8,9;253:1,7,8,9;254:7,8;255:1,8,9,2472;256:1,7,8,9,2471;257:1,7,8,9;258:1,7,8,9;259:1,7,8,9;260:1,7,8,9;261:1,7,8,9;262:7,8;263:1,8,9,2464;264:1,7,8,9,2463;265:1,7,8,9;266:1,7,8,9;267:1,7,8,9;268:1,7,8,9;269:1,7,8,9;270:7,8;271:1;272:1;273:1;274:1;275:1;276:1;277:1;279:1,5,6;280:1,4,5,6;281:1,4,5,6;282:1,4,5,6;283:4,5,2078,2080;284:1,5,6;285:1,4,5,6;286:1,4,5,6;287:1,4,5,6;288:4,5,2073,2075,2566;289:1,5,6;290:1,4,5,6;291:1,4,5,6;292:1,4,5,6;293:4,5,2070,2561;294:1,5,6;295:1,4,5,6;296:1,4,5,6;297:1,4,5,6;298:4,5,2556;299:1,5,6;300:1,4,5,6;301:1,4,5,6;302:1,4,5,6;303:4,5;304:1,5,6;305:1,4,5,6;306:1,4,5,6;307:1,4,5,6;308:4,5;309:1,5,6;310:1,4,5,6;311:1,4,5,6;312:1,4,5,6;313:4,5;314:1,5,6;315:1,4,5,6;316:1,4,5,6;317:1,4,5,6;318:4,5;319:1,5,6;320:1,4,5,6;321:1,4,5,6;322:1,4,5,6;323:4,5;324:1,5,6;325:1,4,5,6;326:1,4,5,6;327:1,4,5,6;328:4,5;329:1,5,6;330:1,4,5,6;331:1,4,5,6;332:1,4,5,6;333:4,5;334:1,5,6;335:1,4,5,6;336:1,4,5,6;337:1,4,5,6;338:4,5;339:1,5,6;340:1,4,5,6;341:1,4,5,6;342:1,4,5,6;343:4,5;344:1,5,6;345:1,4,5,6;346:1,4,5,6;347:1,4,5,6;348:4,5;349:1,5,6;350:1,4,5,6;351:1,4,5,6;352:1,4,5,6;353:4,5;354:1,5,6;355:1,4,5,6;356:1,4,5,6;357:1,4,5,6;358:4,5;359:1;360:1,2520;361:1,2518,2519;362:1,2517,2518;363:2516;364:1,4,5,2517;365:1,3,4,5,2516,2517;366:1,3,4,5,2515,2516;367:3,4,2516;368:1,4,5;369:1,3,4,5;370:1,3,4,5;371:3,4,2512,2513;372:1,4,5;373:1,3,4,5,2512;374:1,3,4,5;375:3,4,2509,2510;376:1,4,5;377:1,3,4,5;378:1,3,4,5;379:3,4,2506;380:1,4,5,2507;381:1,3,4,5;382:1,3,4;384:1,2502,2503;385:1;386:1;388:1,3,4;389:1,2,3,4;390:2,3,2502,2504,2506;391:1,3,4;392:1,2,3,4;393:2,3;394:1,3,4;395:1,2,3,4;396:2,3;397:1;398:1;400:1,12,13,1084,1085,1088;401:1,11,12,13,1084;402:1,11,12,13;403:1,11,12,13;404:1,11,12,13;405:1,11,12,13;406:1,11,12,13;407:1,11,12,13,1180;408:1,11,12,13,1179,1180;409:1,11,12,13,1178,1179,1180;410:1,11,12,13,1146,1176,1178,1179;411:11,12,1145,1146,1178,2784;412:1,12,13,1073,1076,1079;413:1,11,12,13;414:1,11,12,13;415:1,11,12,13;416:1,11,12,13;417:1,11,12,13;418:1,11,12,13;419:1,11,12,13;420:1,11,12,13;421:1,11,12,13;422:1,11,12,13;423:11,12,1133,2772,2773,2779;424:1,12,13,1064,1067,1070;425:1,11,12,13;426:1,11,12,13;427:1,11,12,13;428:1,11,12,13;429:1,11,12,13;430:1,11,12,13;431:1,11,12,13;432:1,11,12,13;433:1,11,12,13;434:1,11,12,13;435:11,12,2767;436:1,12,13,1055,1058,1061;437:1,11,12,13;438:1,11,12,13;439:1,11,12,13;440:1,11,12,13;441:1,11,12,13;442:1,11,12,13;443:1,11,12,13;444:1,11,12,13;445:1,11,12,13;446:1,11,12,13;447:11,12,2754;448:1,12,13,1046,1049,1052;449:1,11,12,13;450:1,11,12,13;451:1,11,12,13;452:1,11,12,13;453:1,11,12,13;454:1,11,12,13;455:1,11,12,13;456:1,11,12,13;457:1,11,12,13;458:1,11,12,13;459:11,12,2742,2744;460:1,12,13,1037,1040,1043;461:1,11,12,13;462:1,11,12,13;463:1,11,12,13;464:1,11,12,13;465:1,11,12,13;466:1,11,12,13;467:1,11,12,13;468:1,11,12,13;469:1,11,12,13;470:1,11,12,13;471:11,12,2671,2732;472:1,12,13,1028,1031,1034;473:1,11,12,13;474:1,11,12,13;475:1,11,12,13;476:1,11,12,13;477:1,11,12,13;478:1,11,12,13;479:1,11,12,13;480:1,11,12,13;481:1,11,12,13;482:1,11,12,13;483:11,12,2659;484:1,12,13,1019,1022,1025;485:1,11,12,13;486:1,11,12,13;487:1,11,12,13;488:1,11,12,13;489:1,11,12,13;490:1,11,12,13;491:1,11,12,13;492:1,11,12,13;493:1,11,12,13;494:1,11,12,13;495:11,12,2647;496:1,13,1010,1013,1016;497:1,12,13;498:1,11,12,13;499:1,11,12,13;500:1,11,12;501:1,11,13;502:1,12,13;503:1,11,12,13;504:1,12,13;505:1,11,12,13;506:1,11,12,13;507:11,12;509:1,11,12,13;510:1,11,12,13;511:1,11,12,13;512:11,12;514:1,11,12,13;515:11,12;516:1,11,12,13;517:1,11,12,13;518:1,11,12,13;519:11,12,2756;520:1,12,13,992,994,995;521:1,11,12,13;522:1,11,12,13;523:1,11,12,13;524:1,11,12,13;525:1,11,12,13;526:1,11,12,13;527:1,11,12,13;528:1,11,12,13;529:1,11,12,13;530:1,11,12,13;531:11,12,2744,2768;532:1,12,13,983;533:1,11,12,13;534:1,11,12,13;535:1,11,12,13;536:1,11,12,13;537:1,11,12,13;538:1,11,12,13;539:1,11,12,13;540:1,11,12,13;541:1,11,12,13;542:1,11,12;543:11,12,2732,2756;544:1,12,13;545:1,11,12,13;546:1,11,12,13;547:1,11,12,13;548:1,11,12,13;549:1,11,12,13;550:1,11,12,13;551:1,11,12,13;552:1,11,12,13;553:1,11,12,13;554:1,11,12;555:11;556:1,12,13;557:1,11,12,13;558:1,11,12,13;559:1,11,12,13;560:1,11,12,13;561:1,11,12,13;562:1,11,12,13;563:1,11,12,13;564:1,11,12,13;565:1,11,12,13;566:11,12,13;568:1,12,13;569:1,11,12,13;570:1,11,12,13;571:1,11,12,13;572:1,11,12,13;573:1,11,12,13;574:1,11,12,13;575:1,11,12,13;576:1,11,12,13;577:1,11,12,13;578:1,11,12,13;579:11,12;580:1,12,13;581:1,11,12,13;582:1,11,12,13;583:1,11,12,13;584:1,11,12,13;585:1,11,12,13;586:1,11,12,13;587:1,11,12,13;588:1,11,12,13;589:1,11,12,13;590:1,11,12,13;591:11,12;592:1,12,13;593:1,11,12,13;594:1,11,12,13;595:1,11,12,13;596:1,11,12,13;597:1,11,12,13;598:1,11,12,13;599:1,11,12,13;600:1,11,12,13;601:1,11,12,13;602:1,11,12,13;603:11,12;604:1,12,13;605:1,11,12,13;606:1,11,12,13;607:1,11,12,13;608:1,11,12,13;609:1,11,12,13;610:1,11,12,13;611:1,11,12,13;612:1,11,12,13;613:1,11,12,13;614:1,11,12,13;615:11,12;616:1,12,13;617:1,11,12,13;618:1,11,12,13;619:1,11,12,13;620:1,11,12,13;621:1,11,12,13;622:1,11,12,13;623:1,11,12;624:1,11,13;625:1,12,13;626:1,11,12;627:11;628:1;629:1;630:1;631:1;632:1;633:1;634:1;637:1;640:1,10,11;641:1,9,10,11;642:1,9,10,11;643:1,9,10,11,2217;644:1,9,10,11,2216;645:1,9,10,11;646:1,9,10,11;647:1,9,10,11;648:1,9,10,11;649:9,10;650:1,10,11;651:1,9,10,11;652:1,9,10,11;653:1,9,10,11,2207;654:1,9,10,11,2206;655:1,9,10,11;656:1,9,10,11;657:1,9,10,11;658:1,9,10,11;659:9,10;660:1,10,11;661:1,9,10,11;662:1,9,10,11;663:1,9,10,11;664:1,9,10,11;665:1,9,10,11;666:1,9,10,11;667:1,9,10,11;668:1,9,10,11;669:9,10;670:1,10,11;671:1,9,10,11;672:1,9,10,11;673:1,9,10,11;674:1,9,10,11;675:1,9,10,11;676:1,9,10,11;677:1,9,10,11;678:1,9,10,11;679:9,10;680:1,10,11;681:1,9,10,11;682:1,9,10,11;683:1,9,10,11;684:1,9,10,11;685:1,9,10,11;686:1,9,10,11;687:1,9,10,11;688:1,9,10,11;689:9,10;690:1,10,11;691:1,9,10,11;692:1,9,10,11;693:1,9,10,11;694:1,9,10,11;695:1,9,10,11;696:1,9,10,11;697:1,9,10,11;698:1,9,10,11;699:9,10;700:1,10,11;701:1,9,10,11;702:1,9,10,11;703:1,9,10,11;704:1,9,10,11;705:1,9,10,11;706:1,9,10,11;707:1,9,10,11;708:1,9,10,11;709:9,10;710:1,10,11;711:1,9,10,11;712:1,9,10,11;713:1,9,10,11;714:1,9,10,11;715:1,9,10,11;716:1,9,10,11;717:1,9,10,11;718:1,9,10,11;719:9,10;720:1,10,11;721:1,9,10,11;722:1,9,10,11;723:1,9,10,11;724:1,9,10,11;725:1,9,10,11;726:1,9,10,11;727:1,9,10,11;728:1,9,10;729:9;730:1,10,11;731:1,9,10,11;732:1,9,10,11;733:1,9,10,11;734:1,9,10,11;735:1,9,10,11;736:1,9,10,11;737:1,9,10,11;738:9,10;740:1,10,11;741:1,9,10;742:1,10,11;743:1,9,10,11;744:1,9,10,11;745:1,9,10,11;746:1,9,10,11;747:1,9,10,11;748:9,10;750:1;751:1,9,2111;752:1,8,9,2110;753:1,8,2110;754:1,2109;755:1;756:1;757:1;760:1,2,3,2102;761:1,2,2101,2102,2103;762:1,2,3;763:1,2,2101;764:1,2,3;765:1,2;766:1,2,3;767:1,2;768:1,2,3;769:1,2;770:1,2,3;771:1,2;772:1,2,3;773:1,2;774:1;776:1,2,3;777:1,2,2097,2101;778:1,2,3;779:1,2,2099;780:1,2,3;781:1,2;782:1;786:1,2,3;787:1,2;788:1,2,3;789:1,2;790:1,2,3;791:1,2;792:1;794:1,3,4;795:1,2,3,4;796:2,3;797:1,3;798:1,2,4;799:3;800:3,4;802:3;803:1;804:1;806:1,7,8;807:1,6,7,8;808:1,6,7,8;809:1,6,7,8;810:1,6,7,8;811:1,6,7,8;812:6,7;813:1,7,8;814:1,6,7,8;815:1,6,7,8;816:1,6,7,8;817:1,6,7,8;818:1,6,7,8;819:6,7;820:1,7,8;821:1,6,7,8;822:1,6,7,8;823:1,6,7,8;824:1,6,7,8;825:1,6,7,8;826:6,7;827:1,7,8;828:1,6,7,8;829:1,6,7,8;830:1,6,7,8;831:1,6,7,8;832:1,6,7,8;833:6,7;834:1,7,8;835:1,6,7,8;836:1,6,7,8;837:1,6,7,8;838:1,6,7,8;839:1,6,7,8;840:6,7;841:1,7,8;842:1,6,7,8;843:1,6,7,8;844:1,6,7,8;845:1,6,7,8;846:1,6,7,8;847:6,7;848:1,7,8;849:1,6,7,8;850:1,6,7,8;851:1,6,7,8;852:1,6,7,8;853:1,6,7,8;854:6,7;855:1,7,8;856:1,6,7,8;857:1,6,7,8;858:1,6,7,8;859:1,6,7,8;860:1,6,7,8;861:6,7;862:1;863:1;864:1;865:1,2736;866:1,2735,2736;867:1,2734,2735;868:2733,2734;869:1,4,5,365,376,387,1942;870:1,3,4,5,1940,1941;871:1,3,4,5,1939,1940;872:3,4,1366,1373,1380,1937,1938;873:1,4,5,372,383,394;874:1,3,4,5;875:1,3,4,5;876:3,4,1369,1376;877:1,4,5,379,390,401;878:1,3,4,5;879:1,3,4,5;880:3,4;881:1,4,5,386,397,408;882:1,3,4,5;883:1,3,4,5;884:3,4;885:1,4,5,393,404,415;886:1,3,4,5;887:1,3,4,5;888:3,4;889:1,4,5,400,411,422;890:1,3,4,5;891:1,3,4,5;892:3,4,1381,1388,1395;893:1,4,5,407,418,429;894:1,3,4,5;895:1,3,4,5;896:3,4,1384,1391,1398;897:1,4,5,414,425,1285;898:1,3,4,5;899:1,3,4,5;900:3,4,1387,1394;901:1,4,5,421,1281,1285;902:1,3,4,5;903:1,3,4,5;904:3,4;905:1,4,5,1277,1281,1285;906:1,3,4,5;907:1,3,4,5;908:3,4;909:1,4,5,1277,1281,1285;910:1,3,4,5;911:1,3,4,5;912:3,4;913:1,4,5,1277,1281,1285;914:1,3,4,5;915:1,3,4,5;916:3,4;917:1,4,5,1277,1281,1285;918:1,3,4,5;919:1,3,4,5;920:3,4;921:1,1277,1281,1938;922:1,1937;923:1;925:11,12,2532,2533;929:1,10,11,12,2467,2469;930:1,10,11,12,2466;931:1,10,11,12;932:1,10,11,12;933:1,10,11,12;934:1,10,11,12;935:10,11;936:1,11,12,2521,2522;937:1,10,11,12;938:1,10,11,12;939:1,10,11,12;940:1,10,11,12;941:1,10,11,12;942:1,10,11,12;943:1,10,11,12;944:1,10,11,12;945:1,10,11,12;946:10,11;947:1,11,12,2483,2510,2511;948:1,10,11,12;949:1,10,11,12;950:1,10,11,12;951:1,10,11,12;952:1,10,11,12;953:1,10,11,12;954:1,10,11,12;955:1,10,11,12;956:1,10,11,12;957:10,11;958:1,11,12;959:1,10,11,12;960:1,10,11,12;961:1,10,11,12;962:1,10,11,12;963:1,10,11,12;964:1,10,11,12;965:1,10,11,12;966:1,10,11,12;967:1,10,11,12;968:10,11;969:1,11,12;970:1,10,11,12;971:1,10,11,12;972:1,10,11,12;973:1,10,11,12;974:1,10,11,12;975:1,10,11,12;976:1,10,11,12;977:1,10,11,12;978:1,10,11,12;979:10,11;980:1,11,12;981:1,10,11,12;982:1,10,11,12;983:1,10,11,12;984:1,10,11,12;985:1,10,11,12;986:1,10,11,12;987:1,10,11,12;988:1,10,11,12;989:1,10,11,12;990:10,11,2188,2189;991:1,12;992:1,11,12;993:1,10,11,12;994:1,10,11,12;995:1,10,11,12;996:1,10,11,12;997:1,10,11,12;998:1,10,11,12;999:1,10,11,12;1000:1,10,11,12;1001:10,11,2177,2178;1003:1,12;1004:1,11,12;1005:1,10,11,12;1006:1,10,11,12;1007:1,10,11,12;1008:1,10,11,12;1009:1,10,11,12;1010:1,10,11,12;1011:1,10,11,12;1012:10,11,2166,2167;1015:1;1016:1;1017:1;1018:1;1019:1;1020:1;1021:1;1022:1;1027:1,5,6,7;1028:1,5,6,7;1029:5,6;1030:1,6,7;1031:1,5,6,7;1032:1,5,6,7;1033:1,5,6,7;1034:1,5,6,7;1035:5,6;1036:1,2360;1037:1;1038:1;1039:1;1040:1;1048:1,11,12;1049:1,10,11,12;1050:1,10,11,12;1051:1,10,11,12;1052:1,10,11,12;1053:1,10,11,12;1054:1,10,11,12;1055:1,10,11,12;1056:1,10,11,12;1057:1,10,11,12;1058:10,11;1059:1,11,12;1060:1,10,11,12;1061:1,10,11,12;1062:1,10,11,12;1063:1,10,11,12;1064:1,10,11,12;1065:1,10,11,12;1066:1,10,11,12;1067:1,10,11,12;1068:1,10,11,12;1069:10,11;1070:1,11,12;1071:1,10,11,12;1072:1,10,11,12;1073:1,10,11,12;1074:1,10,11,12;1075:1,10,11,12;1076:1,10,11,12;1077:1,10,11,12;1078:1,10,11,12;1079:1,10,11,12;1080:10,11;1081:1,11,12;1082:1,10,11,12;1083:1,10,11,12;1084:1,10,11,12;1085:1,10,11,12;1086:1,10,11,12;1087:1,10,11,12;1088:1,10,11,12;1089:1,10,11,12;1090:1,10,11,12;1091:10,11;1092:1;1093:1;1094:1;1095:1;1096:1;1097:1;1098:1,12;1099:1,11,12;1100:1,10,11,12;1101:1,10,11,12;1102:10,11,2331;1110:1,11,12;1111:1,10,11,12;1112:1,10,11,12;1113:10,11,2318,2320;1121:1,11,12;1122:1,10,11,12;1123:1,10,11,12;1124:10,11,2307,2309;1132:1,11,12;1133:1,10,11,12;1134:1,10,11,12;1135:10,11,2296,2298;1143:1,10,11,12;1144:1,10,11,12;1145:1,10,11,12;1146:10,11,2285;1147:1,11,12;1148:1,10,11,12;1149:1,10,11,12;1150:1,10,11,12;1151:1,10,11,12;1152:1,10,11,12;1153:1,10,11,12;1154:1,10,11,12;1155:1,10,11,12;1156:1,10,11,12;1157:10,11,2274;1158:1,11,12;1159:1,10,11,12;1160:1,10,11,12;1161:1,10,11,12;1162:1,10,11,12;1163:1,10,11,12;1164:1,10,11,12;1165:1,10,11,12;1166:1,10,11,12;1167:1,10,11,12;1168:10,11;1169:1,11,12;1170:1,10,11,12;1171:1,10,11,12;1172:1,10,11,12;1173:1,10,11,12;1174:1,10,11,12;1175:1,10,11,12;1176:1,10,11,12;1177:1,10,11,12;1178:1,10,11,12;1179:10,11;1180:1,11,12;1181:1,10,11,12;1182:1,10,11,12;1183:1,10,11,12;1184:1,10,11,12;1185:1,10,11,12;1186:1,10,11,12;1187:1,10,11,12;1188:1,10,11,12;1189:1,10,11,12;1190:10,11;1191:1;1192:1;1193:1;1194:1;1195:1;1196:1;1197:1;1198:1;1199:1;1200:1;1202:1,11,12;1203:1,10,11,12;1204:1,10,11,12;1205:1,10,11,12;1206:1,10,11,12;1207:1,10,11,12;1208:1,10,11,12,1508,1509;1209:1,10,11,12,1507,1508,1509;1210:1,10,11,12,1507,1508;1211:10,11,12;1213:1,11,12;1214:1,10,11,12;1215:1,10,11,12;1216:1,10,11,12;1217:1,10,11;1218:1,10;1219:1,12;1220:1,11,12;1221:1,10,11,12;1222:1,10,11,12;1223:10,11;1224:1,11,12;1225:1,10,11,12;1226:1,10,11,12;1227:1,10,11,12;1228:10,11,12;1231:1,10,11,12;1232:1,10,11,12;1233:1,10,11,12;1234:10,11;1235:1,11,12;1236:1,10,11,12;1237:1,10,11,12;1238:1,10,11,12;1239:1,10,11,12;1240:1,10,11,12;1241:1,10,11,12;1242:1,10,11,12;1243:1,10,11,12;1244:1,10,11,12;1245:10,11;1246:1,11,12;1247:1,10,11,12;1248:1,10,11,12;1249:1,10,11,12;1250:1,10,11,12;1251:1,10,11,12;1252:1,10,11,12;1253:1,10,11,12;1254:1,10,11,12;1255:1,10,11,12;1256:10,11;1257:1,11,12;1258:1,10,11,12;1259:1,10,11,12;1260:1,10,11,12;1261:1,10,11,12;1262:1,10,11,12;1263:1,10,11,12;1264:1,10,11,12;1265:1,10,11,12;1266:1,10,11,12;1267:10,11;1268:1,11,12;1269:1,10,11,12;1270:1,10,11,12;1271:1,10,11,12;1272:1,10,11,12;1273:1,10,11,12;1274:1,10,11,12;1275:1,10,11,12;1276:1,10,11,12;1277:1,10,11,12;1278:10,11;1279:1,11,12;1280:1,10,11,12;1281:1,10,11;1282:1,12;1283:1,11,12;1284:1,10,11,12;1285:1,10,11,12;1286:1,10,11,12;1287:1,10,11,12;1288:1,10,11,12;1289:10,11;1290:1,11,12;1291:1,10,11,12;1292:10,11,12;1294:1,10,11,12;1295:1,10,11,12;1296:1,10,11,12;1297:1,10,11,12;1298:1,10,11,12;1299:1,10,11,12;1300:10,11;1301:1,11,12;1302:1,10,11,12;1303:1,10,11,12;1304:1,10,11,12;1305:1,10,11,12;1306:1,10,11,12;1307:1,10,11,12;1308:1,10,11,12;1309:1,10,11,12;1310:1,10,11,12;1311:10,11;1312:1;1313:1;1314:1;1315:1;1316:1;1317:1;1318:1;1319:1,860,861,1501;1320:1,859,860,861;1321:1,859,860,861;1322:859,860;1323:1,11,12,2284,2285,2286;1324:1,10,11,12;1325:1,10,11,12;1326:1,10,11,12;1327:1,10,11,12;1328:1,10,11,12;1329:1,10,11,12;1330:1,10,11,12;1331:1,10,11,12;1332:1,10,11,12;1333:10,11;1334:1,11,12,2274,2275,2276,2277;1335:1,10,11,12;1336:1,10,11,12;1337:1,10,11,12;1338:1,10,11,12;1339:1,10,11,12;1340:1,10,11,12;1341:1,10,11,12;1342:1,10,11,12;1343:1,10,11,12;1344:10,11;1345:1,11,12,2265,2266,2267;1346:1,10,11,12;1347:1,10,11,12;1348:1,10,11,12;1349:1,10,11,12;1350:1,10,11,12;1351:1,10,11,12;1352:1,10,11,12;1353:1,10,11,12;1354:1,10,11,12;1355:10,11;1356:1,11,12,2255,2256,2257,2258;1357:1,10,11,12;1358:1,10,11,12;1359:1,10,11,12;1360:1,10,11,12;1361:1,10,11,12;1362:1,10,11,12;1363:1,10,11,12;1364:1,10,11,12;1365:1,10,11,12;1366:10,11;1367:1,11,12,2245,2246,2247,2248;1368:1,10,11,12;1369:1,10,11,12;1370:1,10,11,12;1371:1,10,11,12;1372:1,10,11,12;1373:1,10,11,12;1374:1,10,11,12;1375:1,10,11,12;1376:1,10,11,12;1377:10,11;1378:1,11,12,2236,2237,2238,2239;1379:1,10,11,12;1380:1,10,11,12;1381:1,10,11,12;1382:1,10,11,12;1383:1,10,11,12;1384:1,10,11,12;1385:1,10,11,12;1386:1,10,11,12;1387:1,10,11,12;1388:10,11;1389:1,11,12,2226,2227,2228,2229;1390:1,10,11,12;1391:1,10,11,12;1392:1,10,11,12;1393:1,10,11,12;1394:1,10,11,12;1395:1,10,11,12;1396:1,10,11,12;1397:1,10,11,12;1398:1,10,11,12;1399:10,11;1400:1,2217,2218;1401:1;1402:1;1403:1;1404:1;1405:1;1406:1;1407:1;1408:1;1409:1;1411:1,8,9;1412:1,7,8,9;1413:1,7,8,9;1414:1,7,8,9;1415:1,7,8,9;1416:1,7,8,9;1417:1,7,8,9;1418:7,8;1419:1,8,9;1420:1,7,8,9;1421:1,7,8,9;1422:1,7,8,9;1423:1,7,8,9;1424:1,7,8,9;1425:1,7,8,9;1426:7,8;1427:1,8;1428:1,7,9;1429:1,8,9;1430:1,7,8,9;1431:1,7,8;1432:1,7;1433:1,9;1434:8;1435:8,9;1437:1,7,8,2169;1438:1,7,2168;1439:9,2167;1442:7,8;1443:1,8,9;1444:1,7,8,9;1445:7,8,2161;1448:1,8,9,2158;1449:1,7,8,9;1450:7,8;1451:1,8,9;1452:1,7,8,9;1453:7,8,9,2153;1456:1,7,8,9,2150;1457:1,7,8,9;1458:7,8;1459:1,8,9;1460:1,7,8,9;1461:1,7,8,9,2145;1462:1,7,8,9,2144;1463:1,7,8,9,2143;1464:1,7,8,9,2142;1465:1,7,8,9;1466:7,8;1467:1,8,9;1468:1,7,8,9;1469:1,7,8,9;1470:1,7,8,9;1471:1,7,8,9;1472:1,7,8,9;1473:1,7,8,9;1474:7,8;1475:1;1476:1;1477:1;1478:1;1479:1;1480:1;1481:1;1483:1,3,4;1484:1,2,3,4;1485:2,3;1486:1,3,4;1487:1,2,3,4;1488:2,3;1489:1,3,4;1490:1,2,3,4;1491:2,3;1492:1,3,4;1493:1,2,3,4;1494:2,3;1495:1,3,4;1496:1,2,3,4;1497:2,3;1498:1,3,4;1499:1,2,3,4;1500:2,3;1501:1,3,4;1502:1,2,3,4;1503:2,3;1504:1,3,4;1505:1,2,3,4;1506:2,3;1507:1,3,4;1508:1,2,3,4;1509:2,3;1510:1,3,4;1511:1,2,3,4;1512:2,3;1513:1;1514:1,1653;1515:1652;1517:1,9,10,11;1518:1,9,10,11;1519:1,9,10,11;1520:1,9,10,11,1673,1674;1521:1,9,10,11,1672,1673;1522:1,9,10,11;1523:9,10,11;1526:1,10,11;1527:1,9,10,11;1528:1,9,10,11;1529:1,9,10,11;1530:1,9,10,11;1531:1,9,10,11;1532:1,9,10,11;1533:1,9,10,11;1534:9,10,11;1536:1,10,11;1537:1,9,10,11;1538:1,9,10,11;1539:1,9,10,11;1540:1,9,10,11;1541:1,9,10,11;1542:1,9,10,11;1543:1,9,10,11;1544:1,9,10,11;1545:9,10;1546:1,10,11;1547:1,9,10,11;1548:1,9,10,11;1549:1,9,10,11;1550:1,9,10,11;1551:1,9,10,11;1552:1,9,10,11;1553:1,9,10,11;1554:1,9,10,11;1555:9,10;1556:1,1639;1557:1,1638;1558:1;1559:1;1560:1;1561:1;1562:1;1563:1;1564:1;1566:1,3,4;1567:1,2,3,4;1568:2,3;1569:1,4,1576;1570:1,3,4;1571:2,3;1573:1,3,4,1572;1574:2,3;1576:1,4,1569,1570;1577:3;1580:3,1566;1583:2,3,1561,1563;1585:1,2,3,4,1558,1559;1586:2,3;1587:1,1556;1588:1;1590:1,2,3;1591:1,2;1592:1,2,3;1593:1,2;1594:1,2,3;1595:1,2;1596:1,2,3;1597:1,2;1598:1,2,3;1599:1,2;1600:1,2,3,14;1601:1,2;1602:1,2,3,11,12,21;1603:1,2,11;1604:1,10,18,19;1605:18;1606:1,9,10,1551,1552;1607:1,8,9,10,1550,1551;1608:1,8,9,10,1544,1546,1549,1550;1609:1,8,9,10,1543,1545,1546,1549;1610:1,8,9,10;1611:1,8,9,10;1612:1,8,9,10;1613:1,8,9,10;1614:8,9;1615:1;1616:1;1617:1;1618:1;1619:1;1620:1;1621:1;1622:1;1624:1,4,5;1625:1,3,4,5;1626:1,3,4,5;1627:3,4,14;1628:1,4,5;1629:1,3,4,5;1630:1,3,4,5;1631:3,4,5,15;1632:1,1531;1633:1,1530;1634:1,1529,1530;1635:6,16,1529;1636:1,5;1637:1,4;1638:1,6;1639:1,5,6;1640:4,5;1641:5;1644:1,5,6;1645:4,5;1646:5,6,1519;1649:1,6;1650:5;1651:1,5,6,1514,1515;1652:4,5,6;1655:4,5;1656:1,5,6,1509,1510;1657:1,4,5,6;1658:1,4,5,6;1659:1,4,5,6;1660:4,5;1661:1,1505;1662:1;1663:1;1664:1;1667:1,4;1668:1;1669:6;1671:5;1675:5;1676:5,6;1680:4,5;1681:1,5,6;1682:1,4,5,6;1683:1,4,5,6;1684:1,4,5,6;1685:4,5;1686:1,5,6;1687:1,4,5,6;1688:1,4,5,6;1689:1,4,5,6;1690:4,5;1691:1,1502;1692:1,1501,1502;1693:1,1500,1501;1694:1,1500;1695:1499;1696:1,7,8;1697:1,6,7,8;1698:1,6,7,8;1699:1,6,7,8;1700:1,6,7,8;1701:1,6,7,8;1702:6,7;1703:1,7,8;1704:1,6,7,8;1705:1,6,7,8;1706:1,6,7,8;1707:1,6,7,8;1708:1,6,7,8;1709:6,7,1289;1710:1,7,8;1711:1,6,7,8;1712:1,6,7,8;1713:1,6,7,8;1714:1,6,7,8;1715:1,6,7,8;1716:6,7,1282,1283;1717:1,7,8;1718:1,6,7,8;1719:1,6,7,8;1720:1,6,7,8;1721:1,6,7,8;1722:1,6,7,8;1723:6,7,1275,1276,1277;1724:1,7,8;1725:1,6,7,8;1726:1,6,7,8;1727:1,6,7,8;1728:1,6,7,8;1729:1,6,7,8;1730:6,7,1269,1270,1271;1731:1,7,8;1732:1,6,7,8;1733:1,6,7,8;1734:1,6,7,8;1735:1,6,7,8;1736:1,6,7,8;1737:6,7,1263,1264,1265;1738:1,7,8;1739:1,6,7,8;1740:1,6,7,8;1741:1,6,7,8;1742:1,6,7,8;1743:1,6,7,8;1744:6,7,1257,1258,1259;1745:1,7,8;1746:1,6,7,8;1747:1,6,7,8;1748:1,6,7,8;1749:1,6,7,8;1750:1,6,7,8;1751:6,7,1251,1252,1253;1752:1,7,8;1753:1,6,7,8;1754:1,6,7,8;1755:1,6,7,8;1756:1,6,7,8;1757:1,6,7,8;1758:6,7,1245,1246,1247;1759:1;1760:1;1761:1;1762:1,1319;1763:1,1317,1318;1764:1,1316;1765:1239,1240;1766:1,5,6;1767:1,4,5,6;1768:1,4,5,6;1769:1,4,5,6;1770:4,5,1227;1771:1,5,6;1772:1,4,5,6;1773:1,4,5,6;1774:1,4,5,6;1775:4,5,1221,1222;1776:1,5,6;1777:1,4,5,6;1778:1,4,5,6;1779:1,4,5,6;1780:4,5,1216,1217;1781:1,5,6,1214;1782:1,4,5,6;1783:1,4,5,6;1784:1,4,5,6;1785:4,5,1211,1212,1896;1786:1;1787:1,5,6;1788:1,4,5,6;1789:1,4,5,6;1790:4,5,1891;1792:1,5,6;1793:1,4,5,6;1794:1,4,5,6;1795:4,5;1797:1,4,5,6;1798:1,4,5,6;1799:1,4,5,6;1800:4,5,1121;1801:1,5,6,1197,1198;1802:1,4,5,6;1803:1,4,5,6;1804:1,4,5,6;1805:4,5,1115,1116;1806:1,5,6,1192,1193,1194;1807:1,4,5,6;1808:1,4,5,6;1809:1,4,5,6;1810:4,5,1105,1110,1111;1811:1,5,6,1188,1189,1190;1812:1,4,5,6;1813:1,4,5,6;1814:1,4,5,6;1815:4,5,1100,1105;1816:1,5,6,1184,1185,1186;1817:1,4,5,6;1818:1,4,5,6;1819:1,4,5,6;1820:4,5,1197,1203;1821:1,5,6,1180,1181,1182;1822:1,4,5,6;1823:1,4,5,6;1824:1,4,5,6;1825:4,5,1192,1198;1826:1,1176,1177,1178,1182,1185;1827:1,1184,1185;1828:1,1184,1185;1829:1,1184,1185;1830:1160,1184,1185,1187;1831:1,7,8,1381;1832:1,6,7,8,1379,1380;1833:6,7,8,1378;1838:1,7,8,1374;1839:1,6,7,8,1372,1373;1840:1,6,7,8,1371;1841:1,6,7,8;1842:1,6,7,8;1843:1,6,7,8;1844:6,7;1845:1,7,8,1364;1846:1,6,7,8;1847:1,6,7,8;1848:1,6,7,8;1849:1,6,7,8;1850:1,6,7,8;1851:6,7;1852:1,7,8,1354,1357;1853:1,6,7,8;1854:1,6,7,8;1855:1,6,7,8;1856:1,6,7,8;1857:1,6,7,8;1858:6,7;1859:1,7,8,1347,1350;1860:1,6,7,8;1861:1,6,7,8;1862:1,6,7,8;1863:1,6,7,8;1864:1,6,7,8;1865:6,7;1866:1,7,8,1340;1867:1,6,7,8;1868:1,6,7,8;1869:1,6,7,8;1870:1,6,7,8;1871:1,6,7,8;1872:6,7;1873:1,7,8;1874:1,6,7,8;1875:1,6,7,8;1876:1,6,7,8;1877:1,6,7,8;1878:1,6,7,8;1879:6,7;1880:1,7,8;1881:1,6,7,8;1882:1,6,7,8;1883:1,6,7,8;1884:1,6,7,8;1885:1,6,7,8;1886:6,7;1887:1,7,8;1888:1,6,7,8;1889:1,6,7,8;1890:1,6,7,8;1891:1,6,7,8;1892:1,6,7,8;1893:6,7,1350,1359;1894:1;1895:1;1896:1;1897:1;1898:1;1899:1,1342;1900:1341,1342,1343;1906:1,5,6;1907:1,4,5,6;1908:1,4,5,6;1909:1,4,5,6;1910:4,5;1911:1,5,6;1912:1,4,5,6;1913:1,4,5,6;1914:1,4,5,6;1915:4,5,37;1916:1,5,6;1917:1,4,5,6;1918:1,4,5,6;1919:1,4,5,6;1920:4,5;1921:1,5,6;1922:1,4,5,6;1923:1,4,5,6;1924:1,4,5,6;1925:4,5;1926:1,5,6;1927:1,4,5,6;1928:1,4,5,6;1929:1,4,5,6;1930:4,5;1931:1;1932:1,1321,1322;1933:1,1320,1321;1934:1,1319,1320;1936:1,4;1937:1;1938:1,5;1939:4;1940:4,5;1943:3,4;1944:1,4,5;1945:1,3,4,5;1946:1,3,4,5;1947:3,4;1948:1,4,5;1949:1,3,4,5;1950:1,3,4,5;1951:3,4;1952:1,4,5;1953:1,3,4,5;1954:1,3,4,5;1955:3,4;1956:1,5,1334,1349;1957:1,4,5;1958:1,3,4,5;1959:3,4;1961:1,4,5,1329,1344;1962:1,3,4,5;1963:3,4;1965:1,4,5,1325,1326,1339;1966:1,3,4,5;1967:3,4;1969:1,4,5,1322;1970:1,3,4,5;1971:3,4;1973:1,4,5,1318;1974:1,3,4,5;1975:3,4;1977:1;1978:1;1980:1,2;1981:1;1982:2,3;1984:1,2,3;1985:1,2;1986:1,2,3;1987:1,2;1988:1,2,3;1989:1,2;1990:1,2,3;1991:1,2;1992:1,2,3;1993:1,2,1473;1994:1,2,3;1995:1,2,847,1471;1996:1,808;1997:807,845;1998:1,7,8;1999:6,7;2005:1,7,8;2006:6,7;2010:1,7,8;2011:6,7;2012:1,7,8;2013:6,7;2017:1,6,7,1275;2018:6,1274;2019:1,7,8;2020:1,6,7,8;2021:1,6,7,8;2022:1,6,7,8;2023:1,6,7,8;2024:6,7,1268;2026:1,7,8;2027:1,6,7,8;2028:1,6,7,8;2029:1,6,7,8;2030:1,6,7,8;2031:6,7,1261,1655;2033:1,7,8;2034:1,6,7,8;2035:1,6,7,8;2036:1,6,7,8;2037:1,6,7,8;2038:6,7;2039:7,1647;2040:1;2041:1;2042:1;2043:1;2044:1;2045:1;2047:1,4,5;2048:1,3,4,5,57;2049:1,3,4,5,56,57;2050:3,4,55,56,57;2051:1,4,5;2052:1,3,4,5;2053:1,3,4;2054:3;2055:1,4,5;2056:1,3,4,5;2057:3,4,5;2059:1,4,5,1409;2060:1,3,4,5;2061:1,3,4,5;2062:3,4;2063:1,4,5;2064:1,3,4,5;2065:1,3,4,5;2066:3,4;2067:1,4,5;2068:1,3,4,5;2069:1,3,4,5;2070:3,4;2071:1;2072:1;2073:1;2075:1,3,4;2076:1,2,3,4;2077:2,3;2078:1,3,4;2079:1,2,3,1386;2080:2,40,1385;2081:1,3,4;2082:2,3,1383;2084:1,3,4;2085:2,3,1380;2087:1,3,4;2088:2,3,1377;2090:1,3,4;2091:2,3;2093:1,3,4;2094:2,3,1375;2096:1,3,4;2097:2,3,1372;2099:1,4,1373;2100:3,1368,1369,1372;2103:2,3,4,1365,1369;2105:1,1367;2106:1,1362,1366;2107:1361;2120:1,1345;2121:1;2122:1;2123:1;2124:1;2125:1;2126:1;2127:1;2128:1;2129:1;2130:1;2144:1,4,5;2145:1,3,4,5;2146:1,3,4,5;2147:3,4;2148:1,4,5,1322,1323;2149:1,3,4,5;2150:1,3,4,5;2151:3,4;2152:1,4,5;2153:1,3,4,5;2154:1,3,4,5;2155:3,4;2156:1;2157:1,1313,1314;2158:1,1312,1313;2159:1311,1312;2168:1,2,3,4,1436,1437;2169:2,3,1435,1436;2170:1,3,4;2171:1,2,3,4;2172:2,3;2173:1,3,4,1447;2174:1,2,3,4;2175:2,3;2176:1,1444;2177:1;2179:1,4,5,640,641;2180:1,3,4,5;2181:1,3,4,5;2182:3,4;2183:1,4,5,635,636;2184:1,3,4,5;2185:1,3,4,5;2186:3,4;2187:1,4,5,631,632;2188:1,3,4,5;2189:1,3,4,5;2190:3,4;2191:1,4,5,171,173;2192:1,3,4,5;2193:1,3,4,5;2194:3,4;2195:1,4,5,167,169,171;2196:1,3,4,5;2197:1,3,4,5;2198:3,4;2199:1,165,167;2200:1;2201:1;2203:1,7,8,155,605;2204:1,6,7,8,154,155,604;2205:1,6,7,8,150,153,154,155;2206:1,6,7,8,152,153,154;2207:1,6,7,8,150,152,153,648,649;2208:6,7,152,638,648;2210:1,7,8;2211:1,6,7,8;2212:1,6,7,8;2213:1,6,7,8;2214:1,6,7,8;2215:6,7,631;2218:1,6,7,8;2219:1,6,7,8;2220:1,6,7,8;2221:1,6,7,8;2222:6,7;2224:1,7,8,588;2225:1,6,7,8;2226:1,6,7,8;2227:1,6,7,8;2228:1,6,7,8;2229:6,7;2231:1,7,8,581,583;2232:1,6,7,8;2233:1,6,7,8;2234:1,6,7,8;2235:1,6,7,8;2236:6,7;2238:1,7,8,571,574;2239:1,6,7,8;2240:1,6,7,8;2241:1,6,7,8;2242:1,6,7,8;2243:6,7;2245:1,7,8,564;2246:1,6,7,8;2247:1,6,7,8;2248:1,6,7,8;2249:1,6,7,8;2250:6,7;2252:1,7,8;2253:1,6,7,8;2254:1,6,7,8;2255:1,6,7,8;2256:1,6,7,8;2257:6,7;2259:1,8;2260:1,7,8;2261:1,6,7,8;2262:1,6,7,8;2263:1,6,7,8;2264:6,7;2267:1,7,8;2268:1,6,7,8;2269:1,6,7,8;2270:1,6,7,8;2271:6,7;2273:1,7,575;2274:1,6,8,574;2275:1,7,8;2276:1,6,7,8;2277:1,6,7,8;2278:6,7;2280:7,568,569;2282:1,7,8,565;2283:1,6,7,8;2284:1,6,7,8;2285:6,7;2287:7,8,561,562;2289:1,6,7,8,558;2290:1,6,7,8;2291:1,6,7,8;2292:6,7;2294:1,8,555;2295:1,7,8,554;2296:1,6,7,8;2297:1,6,7,8;2298:1,6,7,8;2299:6,7;2302:1,7,8;2303:1,6,7,8;2304:1,6,7,8;2305:1,6,7,8;2306:6,7;2309:1,6,7,8;2310:1,6,7,8;2311:1,6,7,8;2312:1,6,7,8;2313:6,7,8;2315:1,7,8;2316:1,6,7,8;2317:1,6,7,8;2318:1,6,7,8;2319:1,6,7;2320:1,6;2322:1,7,8;2323:1,6,7,8;2324:1,6,7,8;2325:1,6,7,8;2326:6,7;2329:1,7,8;2330:1,6,7,8;2331:1,6,7,8;2332:1,6,7,8;2333:6,7;2336:1;2337:1;2338:1,457;2339:1;2343:1,3,4;2344:2,3,4;2346:1,3,4;2347:1,2,3,4;2348:2,3;2349:1,3,4,456;2350:1,2,3,4;2351:2,3;2352:1,3,4,453;2353:1,2,3,4;2354:2,3,497,504;2355:1,3,4,450,452,453;2356:1,2,3,4;2357:2,3,494,501;2358:1,449,450;2359:1;2360:436,490,495,498;2361:1,2,3;2362:1,2;2363:1,3,491;2364:2,490;2366:488;2367:1,7,8;2368:1,6,7,8;2369:1,6,7,8;2370:1,6,7,8;2371:1,4,6,7,8,11,488;2372:1,6,7,8;2373:6,7;2374:1,7,8;2375:1,6,7,8;2376:1,6,7,8;2377:1,6,7,8;2378:1,6,7,8;2379:1,6,7;2380:6;2381:1,494;2382:1,478;2383:1,493;2384:1;2385:1;2388:1,9,10;2389:1,8,9,10;2390:1,8,9,10;2391:1,8,9,10;2392:1,8,9,10,588;2393:1,8,9,10,587;2394:1,8,9,10;2395:1,8,9,10;2396:8,9,506,507;2397:1,9,10;2398:1,8,9,10;2399:1,8,9,10;2400:1,8,9,10;2401:1,8,9,10;2402:1,8,9,10;2403:1,8,9,10;2404:1,8,9,10;2405:8,9,497,498;2406:1,9,10;2407:1,8,9,10;2408:1,8,9,10;2409:1,8,9,10;2410:1,8,9,10;2411:1,8,9,10;2412:1,8,9,10;2413:1,8,9,10;2414:8,9,488;2415:1,9,10;2416:1,8,9,10;2417:1,8,9,10;2418:1,8,9,10;2419:1,8,9,10;2420:1,8,9,10;2421:1,8,9,10;2422:1,8,9,10;2423:8,9,479;2424:1,9,10;2425:1,8,9,10;2426:1,8,9,10;2427:1,8,9,10;2428:1,8,9,10;2429:1,8,9,10;2430:1,8,9,10;2431:1,8,9,10;2432:8,9,470;2433:1,9,10;2434:1,8,9,10;2435:1,8,9,10;2436:1,8,9,10;2437:1,8,9,10;2438:1,8,9,10;2439:1,8,9,10;2440:1,8,9,10;2441:8,9;2442:1,9,10;2443:1,8,9,10;2444:1,8,9,10;2445:1,8,9,10;2446:1,8,9,10;2447:1,8,9,10;2448:1,8,9,10;2449:1,8,9,10;2450:8,9,387,389;2451:1,9,10;2452:1,8,9,10;2453:1,8,9,10;2454:1,8,9,10;2455:1,8,9,10;2456:1,8,9,10;2457:1,8,9,10;2458:1,8,9,10;2459:8,9,377,378,380;2460:1;2461:1;2462:1;2463:1;2464:1;2465:1;2466:1;2467:1;2468:368,369;2470:1,5,6,7;2471:5,6,7;2473:1,6,7;2474:5,6;2475:1,6,7;2476:1,5,6,7;2477:1,5,6,7;2478:1,5,6,7;2479:1,5,6,7;2480:5,6;2481:1,6,7;2482:1,5,6,7;2483:1,5,6,7;2484:1,5,6,7;2485:1,5,6;2486:5;2487:1,1150,1154;2488:1,1149,1151,1152,1153,1175;2489:1,1148,1150,1151,1152;2490:1,1149;2491:1148;2493:1,9,10;2494:1,8,9,10;2495:1,8,9,10;2496:1,8,9,10;2497:1,8,9,10;2498:1,8,9,10;2499:1,8,9,10;2500:1,8,9,10;2501:8,9;2502:1,9,10;2503:1,8,9,10;2504:1,8,9,10;2505:1,8,9,10;2506:1,8,9,10;2507:1,8,9,10;2508:1,8,9,10;2509:1,8,9,10;2510:8,9;2511:1,9,10;2512:1,8,9,10;2513:1,8,9,10;2514:1,8,9,10;2515:1,8,9,10;2516:1,8,9,10;2517:1,8,9,10;2518:1,8,9,10;2519:8,9;2520:1,9,10;2521:1,8,9,10;2522:1,8,9,10;2523:1,8,9,10;2524:1,8,9,10;2525:1,8,9,10;2526:1,8,9,10;2527:1,8,9,10;2528:8,9;2529:1,9,10;2530:1,8,9,10;2531:1,8,9,10;2532:1,8,9,10;2533:1,8,9,10;2534:1,8,9,10;2535:1,8,9,10;2536:1,8,9,10;2537:8,9;2538:1,9,10;2539:1,8,9,10;2540:1,8,9,10;2541:1,8,9,10;2542:1,8,9,10;2543:1,8,9,10;2544:1,8,9,10;2545:1,8,9,10;2546:8,9;2547:1;2548:1;2549:1;2550:1;2551:1;2552:1;2553:1;2554:1;2556:1,8,9,526;2557:1,7,8,9,525;2558:1,7,8,9,524;2559:1,7,8,9;2560:1,7,8,9;2561:1,7,8,9;2562:1,7,8,9;2563:7,8;2564:1,8,9;2565:1,7,8,9;2566:1,7,8,9;2567:1,7,8,9;2568:1,7,8,9;2569:1,7,8,9;2570:1,7,8,9;2571:7,8;2572:1,8,9;2573:1,7,8,9;2574:1,7,8,9;2575:1,7,8,9;2576:1,7,8,9;2577:1,7,8,9;2578:1,7,8,9;2579:7,8;2580:1,8,9;2581:1,7,8,9;2582:1,7,8,9;2583:1,7,8,9;2584:1,7,8,9;2585:1,7,8,9;2586:1,7,8,9;2587:7,8;2588:1,8,9;2589:1,7,8,9;2590:1,7,8,9;2591:1,7,8,9;2592:1,7,8,9;2593:1,7,8,9;2594:1,7,8,9;2595:7,8;2596:1,8,9;2597:1,7,8,9;2598:1,7,8,9;2599:1,7,8,9;2600:1,7,8,9;2601:1,7,8,9;2602:1,7,8,9;2603:7,8;2604:1,8,9;2605:1,7,8,9;2606:1,7,8,9;2607:1,7,8,9;2608:1,7,8,9;2609:1,7,8,9;2610:1,7,8,9;2611:7,8;2612:1;2613:1;2614:1;2615:1;2616:1;2617:1;2618:1;2620:1,15,16;2621:1,14,15,16;2622:1,14,15,16;2623:1,14,15,16;2624:1,14,15,16;2625:1,14,15,16;2626:1,14,15,16;2627:1,14,15,16;2628:1,14,15,16;2629:1,14,15,16;2630:1,14,15,16;2631:1,14,15,16;2632:1,14,15,16;2633:14,15,16;2635:1,15,16;2636:1,14,15,16;2637:1,14,15,16;2638:1,14,15,16;2639:1,14,15,16;2640:1,14,15,16;2641:1,14,15,16;2642:1,14,15,16;2643:1,14,15,16;2644:1,14,15,16;2645:1,14,15,16;2646:1,14,15,16;2647:1,14,15,16;2648:1,14,15,16;2649:14,15,158,1040;2650:1,15,16;2651:1,14,15,16;2652:1,14,15,16;2653:1,14,15,16;2654:1,14,15,16;2655:1,14,15,16;2656:1,14,15,16;2657:1,14,15,16;2658:1,14,15,16;2659:1,14,15,16;2660:1,14,15,16;2661:1,14,15,16;2662:1,14,15,16;2663:1,14,15,16;2664:14,15,143,144,1025;2665:1,15,16;2666:1,14,15,16;2667:1,14,15,16;2668:1,14,15,16;2669:1,14,15,16;2670:1,14,15,16;2671:1,14,15,16;2672:1,14,15,16;2673:1,14,15,16;2674:1,14,15,16;2675:1,14,15,16;2676:1,14,15,16;2677:1,14,15,16;2678:1,14,15,16;2679:14,15,128,129;2680:1,15,16;2681:1,14,15,16;2682:1,14,15,16;2683:1,14,15,16;2684:1,14,15,16;2685:1,14,15,16;2686:1,14,15,16;2687:1,14,15,16;2688:1,14,15,16;2689:1,14,15,16;2690:1,14,15,16;2691:1,14,15,16;2692:1,14,15,16;2693:1,14,15,16;2694:14,15;2695:1,15,16;2696:1,14,15,16;2697:1,14,15,16;2698:1,14,15,16;2699:1,14,15,16;2700:1,14,15,16;2701:1,14,15,16;2702:1,14,15,16;2703:1,14,15,16;2704:1,14,15,16;2705:1,14,15,16;2706:1,14,15,16;2707:1,14,15,16;2708:1,14,15,16;2709:14,15;2710:1;2711:1;2712:1;2713:1;2714:1;2715:1;2716:1;2717:1;2718:1;2719:1;2720:1;2721:1;2722:1;2723:1;2725:79,115,118;2726:350,351;2730:1,4,6,8,9;2731:7,8;2732:1;2733:1,2;2734:1,5;2735:1;2736:1,3;2737:1,2;2738:1,6;2741:1;2743:1,2,3;2744:1,2;2745:1,23;2746:0,21,22;2747:1,5;2748:1,3,4;2749:2;2750:1,4,5;2751:1,2,3,4;2752:1,2;2753:1;2754:1;2755:11;2756:1,3;2757:1;2758:1,2,3;2759:1,2;2760:1,7;2761:1,6;2762:1,5,6;2763:1,3;2764:1,26,27;2765:18,25,26;2767:1;2769:1,14;2770:1,15;2771:1,14;2772:1;2773:1;2774:1;2775:1;2776:1;2778:1,4;2779:1,3;2780:2;2783:1,6,8;2784:1,5,7;2785:1;2786:1,3;2787:1;2788:1,2;2789:1;2790:1;2796:1,54,59,823;2797:1,5,48,53,822;2798:1,2,3,46,47,59,821;2799:1,2;2800:1,44;2801:1,42,43,44;2802:1,41,43,817;2804:38,40,48,49;2805:2,884;2807:1,882;2809:1,3,4;2810:1,2,3,7;2811:2,6;2812:1,2,3;2813:1,2;2814:1;2815:1;2816:1;2818:1,3,4;2819:1,2,3,4;2820:2,3;2821:1,3,4;2822:1,2,3,4;2823:2,3;2824:1,3,4;2825:1,2,3,4;2826:2,3;2827:1,3,4;2828:1,2,3,4;2829:2,3;2830:1,3,4;2831:1,2,3,4;2832:2,3;2833:1,3,4;2834:1,2,3,5;2835:2,3;2836:1;2837:2;2838:1;2840:1,2,3,4;2841:1,625;2842:1,2,3,624;2843:1,2;2844:9;2845:774;2847:1,2;2848:1;2850:8;2851:7;2852:1;2863:1,6,9,10;2864:5,8,9;2865:1,5,6;2866:1,4,5,6;2867:1,4,5,6;2868:1,4,5;2869:4;2870:1;2871:1;2872:1;2879:1,2;2880:1;2881:1;2883:1;2884:1;2886:1,2;2888:1;2889:1;2890:1;2891:1,3;2892:2,4;2894:2;2902:1;2905:1;2906:1;2907:1,2;2908:1,3,8;2909:1;2910:6;2911:1,5,6;2912:1,5,6;2913:1,4,5,6;2914:1,4,5,6;2915:4,5,6,7;2916:1;2917:1;2918:1,4;2919:1,3;2920:1,2;2921:1;2922:1;2923:1;2925:1;2926:1,2;2927:1,2;2929:1,8,9;2930:1,6,7,8;2931:1,4,5,6;2932:1,2,3,4;2933:1,2;2934:1,7,8;2935:1,5,6,7;2936:1,3,4,5;2937:1,2,3;2938:1;2939:1,6,7;2940:1,4,5,6;2941:1,2,3,4;2942:1,2;2943:1,2,7,8;2944:1,5,6,7;2945:1,3,4,5;2946:1,2,3;2947:1,2,8;2948:1,6,7;2949:1,3,4,5,6;2950:1,2,3,4;2951:1,2;2952:1;2953:1;2954:1;2956:1;2957:1;2959:1,2;2960:1,2,3;2961:1,2;2962:1;2964:1,2,3;2965:1,2;2966:1;2969:1,6,7;2970:1,4,5,6;2971:1,2,3,4;2972:1,2;2973:1;2974:2;2975:1;2977:1;2978:1;2983:4;2984:1,2;2985:1;2988:1;2990:1,26,27;2993:1;2996:1,685;2997:684;2998:1;2999:1;3000:1;3001:1;3002:1;3003:1;3004:1,4;3005:1,3,4;3006:1,2,3,4;3007:2,3;3008:1,3,28;3009:1,28;3010:17,19;3011:1;3012:1;3013:1;3014:1;3015:1;3016:8;3017:1,6;3018:1,5;3020:1,4;3021:1;3022:1;3027:1,2,3;3028:1,2;3029:1,2;3030:1;3031:1,2,3,4;3032:1;3033:1;3034:1;3036:1,2,3;3037:1,2;3038:1,2,3;3039:1,2;3040:1,2,3;3041:1,2;3042:1,2,3;3043:1,2;3044:1,2,3;3045:1,2;3046:1,2,3;3047:1,2;3048:1,8,9,12,13,14;3049:7,8;3050:1,2;3051:1,4;3052:1,2,3;3053:1;3054:1;3056:1,2,3;3057:1,2,3,4,5;3058:1,3,4;3060:1;3061:1;3062:1,3,4;3063:1,2,3,4;3064:2,3;3065:1,3;3066:1,2,3,4;3067:2,3;3068:1;3069:1;3071:1,2,3,4;3072:1,2,3;3073:2;3074:1;3078:1;3080:1;3082:1;3084:1,6;3085:1,5;3086:1,4,5;3087:1,3,4,5;3088:1,3,4;3089:3,4;3090:1;3091:1;3092:1;3093:1;3095:1,4;3096:1,3;3097:1,2,3;3098:1,2;3099:1;3101:1;3102:1;3103:1;3104:1;3105:1;3106:1;3109:1,5,9;3110:4,8,9;3111:1,4,5;3112:1,4;3113:1;3115:1,2,6,7;3116:1,5;3117:3,4,6,7;3119:2;3120:3,4,9;3121:1;3123:1,2,3,6;3124:1,2;3125:1,2,4,5;3126:2,3;3127:1,2,3;3128:1;3131:1;3132:1;3133:1;3134:1;3138:1;3139:1,2;3140:1;3142:61,144,147;3143:1;3147:1,4;3148:1,3;3149:1,2;3150:1;3152:1,2,3;3153:1,2,3;3154:1,2,3,4;3155:1,2;3157:1;3159:1,2,3;3160:1,2;3161:1;3163:1;3165:1;3167:1;3168:1;3169:1,3;3170:1,2;3171:1;3172:1;3173:2,12;3174:1,2,11,18;3175:1,2,7,10,17;3176:6,14,15,16;3177:1,3,4,5;3178:1,2;3179:1;3180:1;3181:1,2;3182:10;3186:1,2;3187:1;3188:1;3190:1,2;3191:1;3193:1;3195:1;3196:1;3197:1,2;3198:1;3201:1,2,3,6;3202:2,5;3203:83,86;3204:1;3205:1,4;3206:2,3;3207:1;3208:1;3210:6,8;3211:1;3213:23,24;3215:22,78;3216:2,5;3217:6;3218:3;3219:1,3,91,92;3220:90;3222:87,88;3223:1;3224:1;3226:1,3;3227:2;3230:5;3231:1;3232:1;3233:1;3235:3;3236:1;3237:56;3239:1;3241:1,20;3242:1,2,3;3243:1,2,9;3244:1,2,3;3245:1,2,7,8;3246:1,2,3;3247:1,2,5,6,7;3248:1,2,3;3249:1,2,4,5;3250:1,5,6;3251:3,4,9;3252:1;3253:1;3255:1,5;3257:1,2;3258:1;3261:1;3262:4,19;3263:1,12,17,34,35;3264:16,34;3265:32;3266:1,15,16;3267:1,15;3268:1,15,16,17,34;3269:1,14,15,16,33;3270:1,2;3271:1,15,18;3272:14,17;3273:1,14,15;3275:1,23;3276:22,23;3277:1;3278:1;3279:1;3281:1,2,3;3282:1,2;3283:1;3284:1;3287:1;3290:1,2;3291:13;3292:394;3294:1;3295:1;3297:1;3300:1;3301:1;3303:1,2;3306:5;3308:1;3309:1;3312:1,8,9;3313:1,7,8,9;3314:1,7,8,9;3315:1,7,8,9;3316:1,7,8,9;3317:7,8,9;3320:1,8,9;3321:1,7,8,9;3322:1,7,8,9;3323:1,7,8,9;3324:1,7,8,9;3325:1,7,8,9;3326:7,8,9;3328:1,8,9;3329:1,7,8,9;3330:1,7,8,9;3331:1,7,8,9;3332:1,7,8,9;3333:1,7,8,9;3334:1,7,8,9;3335:7,8;3336:1,8,9;3337:1,7,8,9;3338:1,7,8,9;3339:1,7,8,9;3340:1,7,8,9;3341:1,7,8,9;3342:1,7,8,9;3343:7,8;3344:1,8,9;3345:1,7,8,9;3346:1,7,8,9;3347:1,7,8,9;3348:1,7,8,9;3349:1,7,8,9;3350:1,7,8,9;3351:7,8;3352:1,8,9;3353:1,7,8,9;3354:1,7,8,9;3355:1,7,8,9;3356:1,7,8,9;3357:1,7,8,9;3358:1,7,8,9;3359:7,8;3360:1,8,32;3361:1,7,9,31,32;3362:1,8,9,31;3363:1,7,8,9;3364:1,7,8,9;3365:1,7,8,9;3366:1,7,8,9;3367:7,8;3368:8,9,24,25;3370:1,7,8,9,23;3371:1,7,8,9;3372:1,7,8,9;3373:1,7,8,9;3374:1,7,8,9;3375:7,8;3376:1,8,9,16;3377:1,7,8,9,15;3378:1,7,8,9;3379:1,7,8,9;3380:1,7,8,9;3381:1,7,8,9;3382:1,7,8;3383:7;3384:1;3385:1;3386:1;3387:1;3388:1;3389:1;3392:2;3393:1;3396:1,2,19;3397:18,19;3398:17;3399:1,4;3400:1,2,3,4;3401:1,2;3402:1,2;3403:1;3406:1;3408:1;3410:1;3412:1;3415:1;3417:1;3419:1;3421:4,5,6,7,8;3422:1,2;3425:1,2,3;3426:1,3;3427:1,2;3428:1;3430:2,4,27,28;3431:2;3432:25,26;3434:1;3436:1;3438:1;3440:1;3442:1;3444:1;3446:1;3448:1;3450:1;3452:1;3453:1;3454:1;3457:1;3459:1;3461:1,2;3462:1;3470:1;3473:1,5,6;3474:1,4,5,6;3475:1,4,5,6;3476:1,4,5,6;3477:4,5,6;3478:1,6,7;3479:1,5,6,7;3480:1,5,6,7;3481:1,5,6,7;3482:1,5,6,7;3483:5,6,57;3484:1,6,7;3485:1,5,6,7;3486:1,5,6,7;3487:1,5,6,7;3488:1,5,6,7;3489:5,6,51;3490:1,6,7;3491:1,5,6,7;3492:1,5,6,7;3493:1,5,6,7;3494:1,5,6,7;3495:5,6,45;3496:1,6,7;3497:1,5,6,7;3498:1,5,6,7;3499:1,5,6,7;3500:1,5,6,7;3501:5,6,39;3502:1,6,7;3503:1,5,6,7;3504:1,5,6,7;3505:1,5,6,7;3506:1,5,6;3507:5,10,33;3508:1,5,6;3509:1,4,5,6;3510:1,4,5,6;3511:1,4,5,6;3512:4,5;3513:1,5,6;3514:1,4,5,6;3515:1,4,5,6;3516:1,4,5;3517:4,8,12;3518:1,4,5;3519:1,3,4,5;3520:1,3,4,5;3521:3,4;3522:1,4,5;3523:1,3,4,5;3524:1,3,4,5;3525:3,4;3526:1,4,5;3527:1,3,4,5;3528:1,3,4;3529:3,6;3530:1,3,4;3531:1,2,3,4;3532:2,3;3533:1,3,4;3534:1,2,3;3535:2,4;3536:1,2,3;3537:1,2;3538:1;3541:1,12,13;3542:1,11,12,13;3543:1,11,12,13;3544:1,11,12,13;3545:1,11,12,13;3546:1,11,12,13;3547:1,11,12,13;3548:1,11,12,13;3549:1,11,12,13;3550:1,11,12,13;3551:1,11,12;3552:11;3553:1,11;3554:1,10,11;3555:1,9,10,11;3556:1,9,10;3557:1,9,11;3558:1,10,11;3559:1,9,10,11;3560:1,9,10,11;3561:1,9,10,11;3562:1,9,10,38;3563:37;3564:1,9;3565:1,8,9;3566:7,8;3568:1,8,9;3569:1,7,8,9;3570:1,7,8,9;3571:1,7,8,9;3572:7,8,28;3573:1,8;3574:7;3576:1,7,8;3577:1,6,7,8;3578:1,6,7,8;3579:1,6,7,8;3580:6,7,20;3581:7;3583:1,5,6,7;3584:1,5,6,7;3585:1,5,6,7;3586:1,5,6;3588:1,5;3589:1,4,5;3590:1,3,4,5;3591:1,3,4,5;3592:3,4;3593:1,4;3594:1,3,4;3595:1,3;3597:1,2;3598:1;3601:1,2;3602:1;3604:1;3607:1;3608:1;3609:1;3610:1;3611:1;3612:1;3613:1;3614:1;3615:1;3616:1;3617:1;3620:1;3622:1,3,4,5;3623:1,2,3,4;3624:1,3;3625:1;3626:1;3628:1;3629:1;3631:2;3633:1;3637:1,2,4,5,6,26;3638:2,3;3639:3,4,24;3640:1;3642:1,2,3,4,5,21;3643:1,2,3,4,20;3644:1,2,3;3645:1,2;3646:1;3648:1,2,3;3649:1,2;3650:1;3652:1,2,3;3653:1,2;3654:1;3656:1,2,3;3657:1,2;3658:1;3660:1,2;3661:1;3664:1;3665:1,6;3666:1,2,5;3667:1,4;3668:1,3;3669:1,2;3671:2,4;3672:2,4,7;3673:5;3674:5;3675:2;3676:3;3677:2;3678:1",
Special = "147>290=;147>295=;147>300=;152>1213=;152>1224=;157>1224=;157>1235=;157>1246=;162>1235=;162>1246=;162>1257=;166>329=;166>330=;166>334=;166>335=;166>339=;166>340=;166>345=;174>335=;174>339=;174>340=;174>344=;174>345=;174>349=;174>350=;176>135=;176>146=;177>146=;177>147=;177>290=;177>3682=;178>147=;178>295=;178>300=;178>305=;178>310=;179>48=;179>54=;182>305=;182>310=;182>315=;183>54=;183>60=;183>66=;186>310=;186>315=;186>320=;190>315=;190>320=;190>325=;194>320=;194>325=;194>330=;195>72=;195>78=;195>90=;195>163=;195>164=;195>165=;195>167=;195>168=;196>90=;196>163=;196>164=;196>165=;196>167=;196>168=;196>169=;197>164=;197>165=;197>166=;197>168=;198>165=;198>166=;198>169=;198>325=;198>330=;198>335=;358>2727=KingBeetle;390>2895=Jump1;393>2895=Jump1;396>2895=Jump1;603>2522=;603>2531=;603>2540=;603>2541=;603>2551=;615>2531=;615>2540=;615>2549=;627>2531=;627>2540=;627>2548=;627>2549=;640>308=;640>313=;640>318=;642>2381=;642>2861=;643>2381=;643>2382=;644>2382=;644>2383=;645>2383=;645>2384=;646>2384=;646>2385=;647>2385=;647>2386=;648>2386=;650>313=;650>318=;650>323=;660>318=;660>323=;660>328=;670>323=;670>328=;670>333=;680>328=;680>333=;680>338=;690>333=;690>338=;690>343=;700>338=;700>343=;700>348=;730>2879=;740>352=;740>357=;740>363=;740>2879=;750>363=;750>2879=;776>761=;776>763=;776>765=;776>2863=;777>2863=;778>765=;778>767=;780>767=;780>769=;782>769=;782>771=;786>777=;786>779=;786>781=;788>779=;788>781=;788>783=;790>781=;790>783=;792>783=;794>786=;794>787=;794>788=;794>789=;794>791=;795>787=;795>789=;797>787=;797>788=;797>789=;797>790=;797>791=;797>793=;800>789=;800>790=;800>791=;800>792=;800>793=;803>791=;803>792=;803>793=;804>793=;806>2176=Jump1;806>3620=Jump;806>3621=Jump;807>2176=Jump1;807>2177=Jump1;808>2177=Jump1;808>2178=Jump1;809>2178=Jump1;813>3620=Jump;813>3621=Jump;820>3621=Jump;827>2840=;827>2843=;834>2840=;834>2843=;841>2840=;841>2843=;841>3619=;848>2840=;848>2843=;848>3619=;855>3619=;862>3619=;925>3417=Jump;935>3395=;938>3418=Jump;939>3418=Jump;1015>3419=Jump;1016>3424=;1017>3423=;1017>3424=;1018>3422=;1018>3424=;1019>3429=;1020>3426=;1020>3429=;1110>3464=Jump;1121>3464=Jump;1132>3464=Jump;1143>3464=Jump;1201>3435=;1345>1442=Jump1;1356>1450=Jump1;1367>1450=Jump1;1367>1458=Jump1;1378>1458=Jump1;1378>1466=Jump1;1389>1466=Jump1;1389>1474=Jump1;1390>3551=;1391>3550=;1391>3551=;1392>3549=;1392>3550=;1392>3551=;1393>3547=;1393>3548=;1393>3549=;1393>3550=;1393>3551=;1394>3546=;1394>3547=;1394>3548=;1394>3549=;1395>3545=;1395>3546=;1395>3547=;1395>3548=;1396>3544=;1396>3545=;1396>3546=;1396>3547=;1397>3542=;1397>3543=;1397>3544=;1398>3541=;1398>3542=;1400>2152=;1400>2153=;1400>2158=;1400>3533=;1400>3534=;1400>3535=;1401>2152=;1401>2153=;1401>3533=;1401>3534=;1401>3535=;1401>3536=;1402>2153=;1402>3531=;1402>3536=;1402>3537=;1402>3563=;1403>3524=;1403>3561=;1403>3562=;1403>3563=;1404>3560=;1404>3561=;1404>3562=;1405>3559=;1405>3560=;1405>3561=;1406>3558=;1406>3559=;1406>3560=;1407>3558=;1407>3559=;1408>3556=;1408>3558=;1409>3557=;1409>3566=;1410>3554=;1410>3555=;1410>3565=;1418>1323=;1426>1323=;1426>1334=;1434>1323=;1434>1334=;1434>1345=;1442>1334=;1442>1345=;1442>1356=;1450>1345=;1450>1356=;1450>1367=;1458>1356=;1458>1367=;1458>1378=;1466>1367=;1466>1378=;1466>1389=;1474>1378=;1474>1389=;1474>1400=;1475>3472=;1475>3631=;1475>3632=;1476>2103=;1476>3472=;1477>2103=;1477>2105=;1477>2106=;1477>3468=;1477>3472=;1478>2103=;1478>2105=;1478>2106=;1478>2107=;1478>3468=;1478>3472=;1479>2103=;1479>2105=;1479>2106=;1479>2107=;1479>2148=;1479>2149=;1479>3468=;1479>3472=;1480>2106=;1480>2148=;1480>2149=;1480>2153=;1480>2158=;1480>3468=;1481>2107=;1481>2152=;1481>2153=;1481>2154=;1481>2156=;1481>2158=;1482>1389=;1482>1400=;1482>2107=;1482>2153=;1482>2154=;1482>2155=;1482>2156=;1482>2158=;1482>2159=;1576>3149=Jump;1583>3151=Jump;1591>1566=;1593>1569=;1597>3150=;1599>3149=;1601>3148=;1602>3147=;1604>406=;1604>407=;1605>407=;1605>408=;1605>1587=;1615>1483=;1615>1484=;1616>1484=;1616>1485=;1617>400=;1617>1485=;1618>400=;1618>401=;1619>401=;1619>402=;1620>402=;1620>403=;1621>403=;1621>404=;1622>404=;1622>405=;1623>405=;1623>406=;1627>1636=Jump;1631>1641=Jump;1632>3159=;1632>3160=;1634>3155=;1635>1646=Jump;1636>1627=;1640>1590=;1640>1592=;1641>1631=;1645>1592=;1645>1594=;1646>1635=;1650>1594=;1650>1596=;1655>1596=;1655>1598=;1660>1598=;1660>1600=;1661>1610=;1661>1611=;1662>1611=;1662>1612=;1663>1612=;1663>1613=;1664>1613=;1664>1614=;1665>1600=;1665>1602=;1665>1614=;1833>3237=Jump1;1833>3293=Jump;1955>1982=;1955>1984=;1959>1982=;1959>1984=;1959>1986=;1963>1984=;1963>1986=;1963>1988=;1967>1986=;1967>1988=;1967>1990=;1971>1988=;1971>1990=;1971>1992=;1975>1990=;1975>1992=;1975>1994=;1977>3257=;1977>3260=;1978>2343=;1978>2344=;1979>1994=;1979>1996=;1979>2343=;1979>2344=;1996>2347=;1996>2348=;1998>1843=;1998>1850=;2005>1843=;2005>1850=;2005>1857=;2011>1952=;2011>1956=;2012>1850=;2012>1857=;2012>1864=;2018>1956=;2018>1961=;2019>1857=;2019>1864=;2019>1871=;2021>3296=Jump1;2022>3295=Jump1;2023>3294=Jump1;2026>1864=;2026>1871=;2026>1878=;2033>1871=;2033>1878=;2033>1885=;2039>1969=;2039>1973=;2040>1878=;2040>1885=;2046>1973=;2046>1977=;2052>3635=;2059>3467=;2067>3466=;2071>2842=;2148>3468=;2148>3469=;2152>2107=;2152>3468=;2156>2050=;2156>2100=;2168>3622=Jump1;2168>3623=Jump1;2170>3623=Jump1;2170>3624=Jump1;2171>3623=Jump1;2173>3623=Jump1;2173>3624=Jump1;2176>806=;2176>807=;2176>3624=Jump1;2177>807=;2177>808=;2178>808=;2178>809=;2321>2730=MultiJump;2321>2731=MultiJump;2326>2729=Jump;2333>2729=Jump;2367>2199=;2367>2200=;2367>2861=Jump;2368>2200=;2368>2201=;2369>2201=;2369>2202=;2370>921=;2370>2202=;2371>921=;2371>922=;2372>922=;2372>923=;2373>923=;2373>924=;2374>2861=Jump;2381>2861=Jump;2470>2329=;2470>2330=;2470>2331=;2471>2329=;2471>2330=;2471>2331=;2471>2332=;2473>2331=;2473>2332=;2473>2333=;2474>2332=;2474>2333=;2474>2734=;2475>923=;2475>2372=;2475>2373=;2475>2379=;2480>2734=;2480>2740=;2481>2372=;2481>2373=;2481>2379=;2486>2733=;2486>2740=;2487>648=;2487>658=;2487>2379=;2487>2385=;2528>3265=Jump1;2528>3297=Jump1;2537>3297=Jump;2551>2977=Jump;2556>3090=;2557>3080=;2558>3080=;2558>3081=;2559>3007=;2559>3080=;2559>3081=;2560>3007=;2560>3080=;2561>3010=;2562>3010=;2562>3029=;2563>3010=;2563>3029=;2564>3090=;2572>3090=;2572>3091=;2580>3091=;2580>3092=;2588>3091=;2588>3092=;2596>3092=;2604>3093=;2612>3093=;2612>3094=;2726>3078=;2726>3079=;2728>318=Jump;2729>2319=;2729>2326=;2729>2333=;2729>2730=Jump;2730>2321=;2730>2729=;2731>2321=;2731>2793=;2731>2794=;2734>2729=;2735>2729=;2740>2732=;2740>2734=;2740>2735=;2741>2735=;2741>2736=;2741>2740=;2742>2735=;2742>2736=;2743>2737=;2745>2737=;2753>2769=;2753>2770=;2766>38=;2766>2762=;2766>2764=;2776>4=;2776>5=;2776>6=;2777>4=;2777>5=;2777>6=;2777>2778=Jump1;2778>2=;2778>3=;2778>4=;2778>5=;2778>2777=;2779>2781=;2780>2737=;2780>2744=;2780>2781=;2781>2744=;2781>2779=Jump;2782>8=;2782>9=;2782>10=;2782>11=;2793>2320=;2793>2321=;2793>2333=;2793>2731=Jump;2794>2321=;2794>2731=Jump;2796>2846=;2796>2856=;2804>2347=;2804>2350=;2804>2351=;2804>2353=;2804>2354=;2818>2191=;2818>2361=;2820>1318=;2821>283=;2821>2362=;2823>1305=;2823>1307=;2824>282=;2824>283=;2824>2362=;2826>1305=;2826>1306=;2827>282=;2827>283=;2827>2361=;2829>1304=;2829>1305=;2830>281=;2830>283=;2832>1303=;2832>1304=;2833>280=;2833>281=;2838>1302=;2846>2796=Jump;2846>2857=Jump;2856>2796=Jump;2857>2846=;2861>2367=;2861>2374=;2861>2381=;2865>758=;2866>757=;2866>758=;2867>756=;2867>757=;2867>758=;2868>755=;2868>756=;2868>757=;2869>754=;2869>755=;2869>756=;2872>2874=Jump1;2873>2878=Jump1;2874>2871=;2874>2872=;2874>2873=;2877>2859=Reset;2878>2873=;2888>381=;2888>382=;2893>2890=;2894>2890=;2894>2895=Jump1;2895>390=;2895>393=;2895>396=;2895>2890=;2895>2894=;2897>355=;2897>356=;2897>360=;2898>355=;2898>356=;2898>357=;2899>356=;2899>357=;2899>358=;2900>362=;2900>363=;2900>741=;2900>750=;2900>751=;2901>355=;2901>356=;2901>357=;2902>1257=;2902>1268=;2902>1279=;2903>1246=;2903>1257=;2903>1268=;2905>95=;2905>96=;2905>171=;2906>90=;2906>169=;2907>167=;2907>340=;2907>345=;2907>350=;2907>355=;2907>360=;2907>2904=;2909>345=;2909>350=;2909>355=;2909>360=;2910>350=;2910>355=;2910>360=;2923>2917=;2923>2918=;2923>2919=;2924>2917=;2924>2918=;2924>2925=Jump;2925>2908=;2925>2910=;2925>2911=;2925>2912=;2925>2917=;2925>2918=;2925>2924=;2926>2908=;2926>2910=;2926>2911=;2926>2912=;2928>354=;2928>360=;2928>2910=;2928>2916=;2956>359=;2956>360=;2958>2959=Jump;2959>2957=;2959>2958=;2964>2962=;2964>2963=;2965>2962=;2965>2963=;2969>2390=;2969>2391=;2969>2392=;2970>2978=;2970>2979=;2971>2977=;2971>2978=;2972>2549=;2972>2550=;2972>2551=;2972>2977=;2973>2549=;2973>2550=;2976>2390=;2976>2391=;2977>148=;2977>153=;2977>2551=;2977>2552=;2977>2971=Jump;2977>2972=Jump;2978>2970=Jump;2978>2971=Jump;2978>2980=;2979>2980=;2980>2978=Jump;2980>2979=Jump;2981>2904=Reset;2985>295=;2985>300=;2987>290=;2987>295=;2987>300=;2987>305=;2991>2992=TunnelBearDrop;2992>2993=DropWait;2996>69=;2996>74=;2996>75=;2996>80=;2996>81=;2996>86=;2996>87=;2996>93=;2997>63=;2997>68=;2997>69=;2997>74=;2997>75=;2997>80=;2997>81=;2997>87=;3007>2559=MultiJump;3007>2560=MultiJump;3025>3024=;3026>1820=;3026>3018=;3036>3011=;3036>3012=;3036>3013=;3037>3007=;3037>3010=;3038>3007=;3038>3010=;3039>3012=;3039>3013=;3039>3014=;3040>3013=;3040>3014=;3041>3051=Jump;3042>3050=Jump;3043>3014=;3043>3015=;3044>3015=;3044>3016=;3050>3042=;3051>3041=;3054>3028=;3054>3030=;3055>3027=;3055>3028=;3055>3030=;3060>3072=Jump1;3061>3071=Jump;3061>3072=Jump;3062>3071=Jump;3063>3071=Jump;3063>3074=Jump;3064>2917=Jump;3064>3074=Jump;3067>2916=Jump;3067>2917=Jump;3070>2910=Jump;3070>2916=Jump;3070>2917=Jump;3070>2927=Jump;3071>3061=;3071>3062=;3071>3063=;3072>3026=;3072>3060=;3072>3061=;3073>3026=;3074>3063=;3074>3064=;3076>3057=;3076>3061=;3076>3062=;3077>2931=Jump;3077>2932=Jump;3077>2933=Jump;3077>3079=;3078>3048=;3078>3061=;3078>3062=;3078>3066=;3078>3076=;3079>2930=Jump;3079>2931=Jump;3079>2932=Jump;3080>2557=MultiJump;3080>2558=MultiJump;3080>2559=MultiJump;3080>2560=MultiJump;3081>2558=MultiJump;3081>2559=MultiJump;3081>3082=;3082>3081=MultiJump;3083>3084=Jump;3084>3083=;3089>3095=MultiJump;3090>2556=Jump;3090>2564=Jump;3090>2572=Jump;3090>3082=;3090>3083=;3091>2572=Jump;3091>2580=Jump;3091>2588=Jump;3092>2580=Jump;3092>2588=Jump;3092>2596=Jump;3093>2604=Jump;3093>2612=Jump;3094>2612=Jump;3095>3089=;3096>3087=;3096>3088=;3097>3086=;3097>3087=;3098>3085=;3098>3086=;3100>3103=MultiJump;3101>3099=;3103>3100=;3107>3108=Jump;3108>3107=;3108>3109=Jump;3109>3108=;3111>3097=;3111>3098=;3111>3101=;3112>3103=;3112>3104=;3112>3105=;3113>3104=;3113>3105=;3113>3106=;3114>3105=;3114>3106=;3114>3107=;3115>3096=;3115>3097=;3115>3098=;3117>3096=;3117>3097=;3120>3091=;3120>3092=;3120>3096=;3120>3131=;3122>3123=Jump;3123>3116=;3123>3122=;3124>3116=;3124>3131=;3131>3091=;3131>3092=;3131>3120=Jump;3131>3124=Jump;3132>3091=;3132>3092=;3135>3136=;3136>3135=Jump;3136>3137=;3137>3136=Jump;3137>3138=;3138>3137=Jump;3143>3147=Jump;3144>3147=Jump;3144>3151=Jump;3145>3150=Jump;3146>3151=Jump;3147>1602=Jump;3147>3143=;3147>3144=;3148>1601=Jump;3149>1576=;3149>1599=Jump;3150>1597=Jump;3150>3145=;3151>1583=;3151>3144=;3151>3146=;3156>3160=Jump;3156>3161=Jump;3157>3160=Jump;3158>3159=Jump;3159>3158=;3160>3156=;3160>3157=;3161>3156=;3161>3163=Jump;3162>3163=Jump;3163>3161=;3163>3162=;3164>3153=;3164>3155=;3164>3165=Jump;3165>3164=;3166>1609=;3166>1610=;3174>3186=Jump1;3179>46=;3179>52=;3179>58=;3179>141=;3180>105=;3180>114=;3180>123=;3180>132=;3182>2417=;3182>2426=;3182>2435=;3182>2444=;3183>3184=DropWait;3185>3187=Jump1;3186>3174=;3187>3185=;3189>611=;3189>612=;3189>623=;3189>624=;3190>612=Jump;3190>613=Jump;3190>614=Jump;3190>615=Jump;3191>148=Jump;3191>2392=Jump;3191>2400=Jump;3191>2401=Jump;3191>2540=Jump;3191>2551=Jump;3191>2552=Jump;3192>2392=Jump;3192>2400=Jump;3192>2401=Jump;3197>1859=;3197>1866=;3198>1838=;3198>1839=;3198>1853=;3198>1861=;3198>1866=;3198>1867=;3198>3200=;3199>3200=;3200>3210=Jump;3210>3213=;3210>3230=;3210>3231=;3210>3232=;3210>3233=;3210>3237=;3211>3213=Jump1;3211>3237=Jump1;3212>3213=Jump1;3212>3236=Jump1;3213>3210=MultiJump;3213>3211=;3213>3212=;3213>3230=Jump;3214>3215=Jump1;3214>3217=MultiJump;3215>3214=;3215>3216=MultiJump;3216>3211=;3216>3212=;3216>3215=;3216>3217=;3216>3237=;3217>3214=;3217>3215=;3217>3216=Jump1;3217>3221=Jump1;3218>3219=Jump1;3218>3224=;3219>3218=;3220>3210=;3220>3213=;3220>3216=;3221>3217=;3221>3223=;3221>3224=;3222>3221=;3222>3225=;3223>3221=Jump1;3223>3226=;3223>3229=;3224>3218=Jump1;3224>3221=Jump1;3224>3227=;3224>3229=;3225>3222=Jump1;3225>3227=;3225>3228=;3226>3223=Jump1;3227>3224=Jump1;3228>3225=Jump1;3229>3223=Jump1;3229>3224=Jump1;3230>3210=MultiJump;3230>3213=;3230>3231=Jump1;3230>3236=;3231>3210=Jump1;3231>3230=;3231>3235=;3231>3238=;3232>3210=Jump1;3232>3238=;3232>3239=;3233>3210=Jump1;3233>3240=;3235>3231=Jump1;3235>3236=;3236>1831=;3236>3212=;3236>3230=Jump1;3236>3235=Jump1;3237>1833=;3237>3211=;3238>3231=Jump1;3238>3232=Jump1;3239>3232=Jump1;3240>3233=Jump1;3241>2628=;3241>2641=;3241>2642=;3241>3243=;3242>2628=;3242>2629=;3242>2643=;3242>2644=;3244>2628=;3244>2629=;3244>2630=;3244>2643=;3244>2644=;3244>2645=;3246>2629=;3246>2630=;3246>2631=;3246>2644=;3246>2645=;3246>2646=;3248>2630=;3248>2631=;3248>2632=;3248>2645=;3248>2646=;3248>2647=;3250>2632=;3250>2633=;3250>2647=;3250>2648=;3250>2649=;3255>3257=Jump1;3256>3257=Jump1;3256>3259=Jump1;3257>3255=;3257>3256=;3257>3260=;3258>2349=;3258>2352=;3258>2649=;3258>2805=;3259>2648=;3259>2649=;3259>3256=;3260>3257=Jump1;3262>1888=;3262>2638=;3262>3263=;3263>2623=;3263>2638=;3263>2653=;3264>2653=;3264>2668=;3264>2683=;3264>3265=;3265>2528=;3265>3264=Jump;3270>3288=Jump;3271>3204=;3271>3206=;3271>3209=;3272>3287=Jump;3272>3288=Jump;3274>3275=Jump;3275>3279=;3275>3280=;3276>2505=;3276>2506=;3276>2507=;3276>2508=;3279>3275=Jump;3280>3275=Jump;3281>3263=;3284>1874=;3284>1881=;3284>1888=;3285>1867=;3285>1874=;3285>1881=;3286>3287=Jump;3287>3272=;3287>3286=;3288>3270=;3288>3272=;3289>3205=;3289>3208=;3292>1961=;3292>1965=;3293>1833=;3294>2017=;3294>2023=;3294>2024=;3295>2022=;3296>2006=;3296>2013=;3296>2020=;3296>2021=;3297>2528=;3297>2537=;3299>2504=;3306>3218=;3307>3306=Reset;3308>3307=Reset;3312>3145=;3313>1576=;3313>3145=;3313>3146=;3314>1576=;3314>1583=;3314>3145=;3314>3146=;3315>1576=;3315>1583=;3315>1585=;3315>1586=;3315>3146=;3316>1585=;3316>1586=;3316>3144=;3316>3146=;3317>408=;3317>421=;3317>422=;3317>423=;3317>3144=;3326>409=;3326>421=;3326>422=;3326>423=;3326>434=;3335>422=;3335>434=;3335>447=;3335>459=;3343>435=;3343>447=;3343>459=;3343>3205=;3343>3207=;3343>3208=;3351>435=;3351>447=;3351>459=;3351>3205=;3351>3206=;3351>3208=;3359>447=;3359>459=;3359>3206=;3367>3206=;3375>1866=;3375>3198=;3375>3206=;3383>1866=;3383>3198=;3383>3211=;3388>1846=;3388>1853=;3389>1846=;3389>1852=;3389>1853=;3389>3200=;3390>1853=;3390>1866=;3390>3198=;3390>3200=;3395>3177=DropWait;3399>3169=;3399>3170=;3399>3171=;3399>3173=;3400>3416=;3401>3418=;3402>937=;3402>938=;3402>939=;3402>3417=;3403>3405=Jump;3404>3417=;3405>3399=;3405>3400=;3405>3401=;3405>3403=;3405>3406=Jump;3406>3405=;3407>3408=DiamondGlider;3408>424=;3408>436=;3408>448=;3408>460=;3408>472=;3408>1503=;3408>1506=;3409>3410=Diamond1;3410>3409=Diamond3;3411>3412=Diamond1;3412>3411=Diamond3;3413>3414=Diamond1;3414>3413=Diamond2;3416>3400=Jump;3417>925=;3417>3402=Jump;3418>938=;3418>939=;3418>3401=Jump;3419>1015=;3419>3421=;3419>3423=;3419>3426=;3419>3427=;3420>1003=;3420>1004=;3422>1018=Jump;3423>1017=Jump;3424>3425=;3425>3424=Jump;3426>1777=;3426>1782=;3426>1787=;3427>1806=;3427>2999=;3428>1734=;3428>1736=;3428>1737=;3428>3000=;3430>3431=Jump;3431>3430=;3431>3432=;3432>3433=Jump;3433>3430=;3433>3432=;3435>1201=Jump;3435>3436=Night;3436>3435=Night;3437>3438=Night;3438>3437=Night;3439>3440=Night;3440>3439=Night;3441>3442=Night;3442>3441=Night;3443>3444=Night;3444>3443=Night;3445>3446=Night;3446>3445=Night;3447>3448=Night;3448>3447=Night;3449>3450=Night;3450>3449=Night;3451>3452=Night;3452>3451=Night;3453>3456=;3455>3453=;3456>3457=;3458>3459=Jump1;3459>3458=;3460>3461=;3460>3462=;3460>3463=;3463>3460=Jump;3464>1097=;3464>1098=;3464>1110=;3464>1121=;3464>1132=;3464>1143=;3464>1152=;3464>1153=;3466>3467=Jump1;3467>2059=Jump1;3467>3466=;3468>2148=CoconutJump;3469>2148=CoconutJump;3470>3604=Jump1;3470>3605=Jump1;3471>3604=Jump1;3471>3605=Jump1;3473>814=;3473>815=;3473>816=;3473>817=;3473>2173=;3473>2176=;3474>816=;3474>817=;3474>818=;3475>817=;3475>818=;3476>817=;3476>818=;3476>819=;3477>818=;3477>819=;3478>2171=;3478>2173=;3478>2174=;3478>2176=;3478>2177=;3484>2171=;3484>2174=;3484>2177=;3490>2168=;3490>2171=;3490>2173=;3490>2174=;3496>2171=;3496>2173=;3496>3604=;3502>2168=;3502>2171=;3507>3595=Jump1;3508>2168=;3508>3604=;3513>2157=;3513>3604=;3517>3586=Jump1;3517>3592=Jump1;3518>2158=;3519>3604=;3522>2154=;3522>2158=;3526>2154=;3526>2158=;3529>3572=Jump1;3530>2150=;3530>2154=;3530>2158=;3533>2146=;3533>2150=;3533>2154=;3535>3563=Jump1;3536>2146=;3536>2150=;3536>2154=;3538>2146=;3538>2150=;3541>1398=Jump1;3542>1397=Jump1;3542>1398=Jump1;3543>1397=Jump1;3544>1396=Jump1;3544>1397=Jump1;3545>1395=Jump1;3545>1396=Jump1;3546>1394=Jump1;3546>1395=Jump1;3546>1396=Jump1;3547>1393=Jump1;3547>1394=Jump1;3547>1395=Jump1;3547>1396=Jump1;3548>1393=Jump1;3548>1394=Jump1;3548>1395=Jump1;3549>1392=Jump1;3549>1393=Jump1;3549>1394=Jump1;3550>1391=Jump1;3550>1392=Jump1;3550>1393=Jump1;3551>1390=Jump1;3551>1391=Jump1;3551>1392=Jump1;3551>1393=Jump1;3552>3534=;3552>3537=;3552>3539=;3563>3535=;3572>3529=;3586>3517=;3587>3516=;3587>3520=;3587>3521=;3587>3524=;3592>3517=;3595>3507=;3596>3500=;3596>3501=;3596>3506=;3596>3511=;3596>3516=;3599>3483=;3599>3488=;3599>3489=;3599>3494=;3599>3500=;3599>3506=;3600>3523=;3600>3524=;3600>3527=;3600>3528=;3600>3531=;3600>3532=;3600>3534=;3600>3535=;3600>3537=;3604>3470=;3604>3471=;3604>3508=Jump1;3604>3513=Jump1;3604>3519=Jump1;3605>3470=;3605>3471=;3605>3622=Jump1;3620>806=;3620>813=;3620>2061=;3620>2065=;3620>2069=;3620>2073=;3620>2843=;3621>806=;3621>813=;3621>820=;3621>2066=;3621>2070=;3621>2840=;3621>2843=;3622>2168=;3622>3605=;3623>2168=;3623>2170=;3623>2171=;3623>2173=;3624>2170=;3624>2173=;3624>2176=;3624>3620=;3625>2057=;3625>2061=;3625>2065=;3625>2069=;3626>2061=;3626>2062=;3626>2065=;3627>3628=;3628>2056=;3628>2100=;3628>3627=Jump1;3630>2051=;3630>2052=;3630>2055=;3630>3631=Jump1;3631>2051=;3631>2052=;3631>2096=;3631>2097=;3631>3468=;3631>3630=;3631>3632=Jump1;3632>1987=;3632>2047=;3632>2096=;3632>2097=;3632>2100=;3632>2103=;3632>3631=;3632>3634=;3633>1987=;3634>1946=;3634>1950=;3634>1954=;3634>1955=;3635>2052=Jump1;3636>3631=;3636>3632=;3640>668=;3640>678=;3640>688=;3640>698=;3640>708=;3641>648=;3641>658=;3641>668=;3641>678=;3641>688=;3641>2386=;3646>3649=Jump1;3647>3648=Jump1;3648>3647=;3649>3646=;3650>3652=Jump1;3651>3653=Jump1;3652>3650=;3653>3651=;3654>3657=Jump1;3655>3656=Jump1;3656>3655=;3657>3654=;3658>3660=Jump1;3659>3661=Jump1;3660>3658=;3661>3659=;3662>3663=;3671>3672=Jump1;3672>3671=;3673>3674=Jump1;3674>3673=;3675>3676=Jump1;3676>3675=;3686>1965=;3686>1969=",
}
end a.aw=function()local c=a.cache.aw if not c then c={c=b()}a.cache.aw=c end return c.c end end do local function b()a.g()
local d = a.aw()
local e= {}
local f= {}
do
local g = 0
for h in string.gmatch(d.Points, "[^;]+") do
local i = string.match(h, "^(%d+)=")
g = if i then (tonumber(i) )else g + 1
local j, k, l= string.match(h, "([^=,]+),([^,]+),([^,]+)$")
e[g] = Vector3.new(tonumber(j), tonumber(k), tonumber(l))
f[g] = {}
end
for h, i in string.gmatch(d.Links, "(%d+):([%d,]+)") do
local j = (tonumber(h) )
for k in string.gmatch(i , "%d+") do
local l = j + (tonumber(k) )
f[j][l] = ""
f[l][j] = ""
end
end
for h, i, j in string.gmatch(d.Special, "(%d+)>(%d+)=([^;]*)") do
f[(tonumber(h) )][(tonumber(i) )] = j
end
end
return {
Waypoints = e,
Connections = f,
}
end a.ax=function()local c=a.cache.ax if not c then c={c=b()}a.cache.ax=c end return c.c end end do local function b()
return {
[382] = {
[2725] = "BluePortal",
},
[1916] = {
[2726] = "RedPortal",
},
[2798] = {
[70] = "Bamboo Field",
[326] = "Blue Flower Field",
[361] = "Blue HQ",
[411] = "Badge Guild",
[438] = "Pine Tree Forest",
[570] = "Pumpkin Patch",
[577] = "Cactus Field",
[685] = "Clover Field",
[777] = "Brown Bear",
[973] = "Mountain Top Field",
[1617] = "Honey Bee",
[1737] = "Pineapple Patch",
[1792] = "Treat Dispenser",
[1876] = "Rose Field",
[2426] = "Spider Field",
[2489] = "Star Hall",
[2524] = "Strawberry Field",
[2584] = "Stump Field",
[2743] = "20BeeGate",
[3176] = "Polar Bear",
[3367] = "Mythic Meteor Shower",
},
[2799] = {
[70] = "Bamboo Field",
[326] = "Blue Flower Field",
[361] = "Blue HQ",
[411] = "Badge Guild",
[438] = "Pine Tree Forest",
[570] = "Pumpkin Patch",
[577] = "Cactus Field",
[685] = "Clover Field",
[777] = "Brown Bear",
[973] = "Mountain Top Field",
[1617] = "Honey Bee",
[1737] = "Pineapple Patch",
[1792] = "Treat Dispenser",
[1876] = "Rose Field",
[2426] = "Spider Field",
[2489] = "Star Hall",
[2524] = "Strawberry Field",
[2584] = "Stump Field",
[2743] = "20BeeGate",
[3176] = "Polar Bear",
[3367] = "Mythic Meteor Shower",
},
[2800] = {
[70] = "Bamboo Field",
[326] = "Blue Flower Field",
[361] = "Blue HQ",
[411] = "Badge Guild",
[438] = "Pine Tree Forest",
[570] = "Pumpkin Patch",
[577] = "Cactus Field",
[685] = "Clover Field",
[777] = "Brown Bear",
[973] = "Mountain Top Field",
[1617] = "Honey Bee",
[1737] = "Pineapple Patch",
[1792] = "Treat Dispenser",
[1876] = "Rose Field",
[2426] = "Spider Field",
[2489] = "Star Hall",
[2524] = "Strawberry Field",
[2584] = "Stump Field",
[2743] = "20BeeGate",
[3176] = "Polar Bear",
[3367] = "Mythic Meteor Shower",
},
[2801] = {
[70] = "Bamboo Field",
[326] = "Blue Flower Field",
[361] = "Blue HQ",
[411] = "Badge Guild",
[438] = "Pine Tree Forest",
[570] = "Pumpkin Patch",
[577] = "Cactus Field",
[685] = "Clover Field",
[777] = "Brown Bear",
[973] = "Mountain Top Field",
[1617] = "Honey Bee",
[1737] = "Pineapple Patch",
[1792] = "Treat Dispenser",
[1876] = "Rose Field",
[2426] = "Spider Field",
[2489] = "Star Hall",
[2524] = "Strawberry Field",
[2584] = "Stump Field",
[2743] = "20BeeGate",
[3176] = "Polar Bear",
[3367] = "Mythic Meteor Shower",
},
[2861] = {
[1782] = "Slingshot",
},
[3075] = {
[2252] = "YellowCannon",
},
[3288] = {
[714] = "BlueCannon",
},
}
end a.ay=function()local c=a.cache.ay if not c then c={c=b()}a.cache.ay=c end return c.c end end do local function b()a.g()
local d = a.av()
local e = a.m()
local f= a.ax().Waypoints
local g = a.ax().Connections
local h = (a.ay() )
local i = 10
local j= {}
local k= {}
local l = 0
local function m(n, o)
local p = k[n]
if not p then
p = {}
k[n] = p
end
p[o] = true
end
return function()
if os.clock() < l then
return k
end
l = os.clock() + i
k = {}
local n = e.Cache()
for o, p in workspace.Gates:GetChildren() do
local q = p:FindFirstChild"Door"
if not q or not q:IsA"BasePart"or p.Name == "Coconut Gate" or e.MeetsRequirements(p, n) then
continue
end
local r = j[p]
or d.DoorEdges(f, g, h, q.CFrame, q.Size)
j[p] = r
for s, t in r do
m(t.From, t.To)
end
end
local o= {}
for p, q in h do
for r, s in q do
local t = d.ToyFor(s)
local u = o[t]
if u == nil then
local v = workspace.Toys:FindFirstChild(t)
u = v ~= nil and e.MeetsRequirements(v, n)
o[t] = u
end
if not u then
m(p, r)
end
end
end
return k
end
end a.az=function()local c=a.cache.az if not c then c={c=b()}a.cache.az=c end return c.c end end do local function b()
local c = a.i()
local d = a.b()
.LocalPlayer
local e = a.m()
.Button
local f = a.v().WalkTo
return function(g)	local h = c.Humanoid
local i = c.Root
local j = workspace.Toys:FindFirstChild(g)
local k = if j then j:FindFirstChild"Platform"else nil
if not j or not k or not k:IsA"BasePart"then
return false
end
local l = k.Position
local m = i.Position - l
if m:Dot(m) > 144 and not f(h, i, l, 8, true) then
return false
end
local n, o =e("Toys", true, d, j)
if o == "Red" then
return false
end
e("Toys", nil, d, j)
task.wait(if g == "Red Cannon" then 0.1 else 1)
return true
end
end a.aA=function()local c=a.cache.aA if not c then c={c=b()}a.cache.aA=c end return c.c end end do local function b()
local c = a.i()
local d = a.b()
.WaitWhile
local e = a.aA()
local f = a.v()local g = f.HorizontalDistanceSquared
local h = f.Stopped
local i = f.MoveTowardFor
local j = f.WaitUntilLanded
return function(k, l, m)
if not e"Red Cannon"then
return false
end
local n = c.Character
local o = c.Humanoid
local p = c.Root
if m == 0 then
d(function()
return g(p.Position, k) > 16
and not h(o)
end, l)
else
task.wait(l)
if h(o) then
return false
end
o.Jump = true
o.Jump = false
o.Jump = true
o.Jump = false
if not i(o, p, k, m) then
return false
end
o.Jump = true
end
return j(n, o)
end
end a.aB=function()local c=a.cache.aB if not c then c={c=b()}a.cache.aB=c end return c.c end end do local function b()
local c = a.i()
local d = a.v()
local e = d.Stopped
local f = d.WalkTo
local g = d.Jump
local h = Vector3.new(219, 4, 125)
local i = Vector3.new(227, 4, 120)
local j = Vector3.new(219, 18, 132)
return function(k)
local l, m = c.Humanoid, c.Root
local n = workspace.Decorations.Misc:FindFirstChild"Blue Flower 5"
if not f(l, m, if n then i else h, 2) then
return false
end
task.wait(0.35)
if e(l) then return false end
g()
if n and not f(l, m, j, 2) then
return false
end
return f(l, m, k, 2)
end
end a.aC=function()local c=a.cache.aC if not c then c={c=b()}a.cache.aC=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.m()
local f = a.b()
.RunService.PreRender
local g = a.w().ShiftLock
local h = a.v()local i = h.HorizontalDistanceSquared
local j = h.Stopped
local k = 70
local l = 24
local m = 0.24
local n = 0.11
local o = 145
local p = 3
local q = RaycastParams.new()
q.FilterType = Enum.RaycastFilterType.Exclude
q.RespectCanCollide = true
local r = 0
local function s(t, u)
return math.sqrt(i(t, u))
end
local function t()
if e.Cache().EquippedParachute ~= "Glider" then
return nil
end
local u = d.Humanoid
local v = workspace.Gravity
return {
WalkSpeed = u.WalkSpeed,
JumpSpeed = if u.UseJumpPower then u.JumpPower else math.sqrt(2 * v * u.JumpHeight),
Gravity = v,
RootHeight = u.HipHeight + d.Root.Size.Y / 2,
}
end
local function u()
q.FilterDescendantsInstances = { d.Character }
q.CollisionGroup = d.Root.CollisionGroup
end
local function v(w, x)
local y = math.min(x, math.max(k - w.WalkSpeed, 0) / o)
return k * y - o / 2 * y * y + w.WalkSpeed * (x - y)
end
local function w(x, y)
local z, A = l, x.Gravity
return (math.sqrt(z * z + 2 * A * math.max(y, 0)) - z) / A
end
local function x(y, z, A)
local B, C, D = y.WalkSpeed, y.JumpSpeed, y.Gravity
local E = C / D
local F = l / k
local G = (k - B) / o
local H = m
while true do
local I = z - B * H
if I <= 0 then
return nil
end
local J = C * H - D / 2 * H * H - A
local K = J - I * F - 3
if K >= 0 then
local L = math.sqrt(K / (D / 2 + F * o / 2))
if L > G then
local M = l - F * B
local N = v(y, G) - B * G
local O = K + F * N
L = (math.sqrt(M * M + 2 * D * O) - M) / D
end
local M = v(y, L)
if M < I then
local N = I - M
return {
Time = H + n + N / k + L,
OpenTime = H,
CoastDistance = M,
CloseHeight = J - N * F,
}
end
return nil
end
if H >= E then
return nil
end
H = math.min(H + 0.04, E)
end
end
local function y(z, A, B)
local C = workspace:Raycast(z + Vector3.new(0, 3, 0), Vector3.new(0, -A - B - 3, 0), q)
return if C then Vector3.new(z.X, C.Position.Y + B, z.Z) else nil
end
local function z(A, B, C, D)
local E = Vector3.new(B.X - A.X, 0, B.Z - A.Z).Unit
if not y(B + E * 6, p, D.RootHeight) then
return false
end
local function F(G)
local H = D.JumpSpeed * G - D.Gravity / 2 * G * G
return A + E * D.WalkSpeed * G + Vector3.new(0, H, 0)
end
local G = {
F(C.OpenTime / 2),
F(C.OpenTime),
B - E * C.CoastDistance + Vector3.new(0, C.CloseHeight, 0),
B + Vector3.yAxis,
}
local H = CFrame.lookAlong(Vector3.zero, E)
local I = A
for J, K in G do
if workspace:Blockcast(H + I, Vector3.new(3, 4, 3), K - I, q) then
return false
end
I = K
end
return true
end
local function A(B, C, D)
local E = B.Y - C.Y + p
local F = Vector3.new(C.X, B.Y, C.Z)
local G, H = 0, 1
for I = 1, 4 do
local J = (G + H) / 2
local K = y(B:Lerp(F, J), E, D.RootHeight)
if K and B.Y - K.Y < p then
G = J
else
H = J
end
end
return B:Lerp(F, G)
end
local function B(
C,
D,
E,
F,
G
)
local H = C[#C]
if H then
local I = H.Position
local J = I.Y - D.Y > p
local K = if J then s(I, D) else (D - I).Magnitude
H.WalkTime = K / G.WalkSpeed
end
table.insert(C, {
Position = D,
Usable = E,
PathIndex = F,
WalkTime = 0,
})
end
local function C(D, E, F, G)
local H = math.max(E.Y, F.Y)
local I = math.abs(E.Y - F.Y) + p
local J = math.ceil(s(E, F) / 5)
local K = E
for L = 1, J do
local M = E:Lerp(F, L / J)
local N = Vector3.new(M.X, H, M.Z)
local O = if L == J then F else y(N, I, G.RootHeight)
if O and K.Y - O.Y > p then
local P = A(K, O, G)
if s(K, P) > 1 then
B(D, P, true, nil, G)
end
end
if L < J then
B(D, O or M, O ~= nil, nil, G)
K = O or K
end
end
end
local function D(E, F)
local G = #E
local H= {}
local I= {
[G] = 0,
}
for J = G - 1, 1, -1 do
local K = E[J]
local L = K.Position
local M = K.WalkTime + I[J + 1]
if K.Usable then
local N= {}
local O = 0
for P = J + 1, G do
O += E[P - 1].WalkTime * F.WalkSpeed
if O > 400 then
break
end
if not E[P].Usable then
continue
end
local Q = E[P].Position
local R = s(L, Q)
local S = I[P] + 0.15
if R / k + m + n + S >= M then
continue
end
local T = x(F, R, Q.Y - L.Y)
if T and T.Time + S < M then
table.insert(N, { Landing = P, TotalTime = T.Time + S, Flight = T })
end
end
table.sort(N, function(P, Q)
return P.TotalTime < Q.TotalTime
end)
for P = 1, math.min(#N, 12) do
local Q = N[P]
if z(L, E[Q.Landing].Position, Q.Flight, F) then
M = Q.TotalTime
H[J] = Q.Landing
break
end
end
end
I[J] = M
end
return H
end
local function E(
F,
G,
H,
I
)
local J = D(H, I)
local K = 1
while K <= #H do
local L = J[K]
if L then
table.insert(F, { Position = H[K].Position, Label = "" })
table.insert(F, { Position = H[L].Position, Label = "Glide" })
K = L
else
K += 1
local M = H[K]
if M and M.PathIndex then
table.insert(F, G[M.PathIndex])
end
end
end
end
local function F(G, H)
local I = t()
if not I or I.WalkSpeed <= 0 or k <= I.WalkSpeed or os.clock() < r then
return H
end
u()
local J= {}
local K= {}
local function L(M, N)
local O = y(M, p, I.RootHeight)
local P = O or M
B(K, P, O ~= nil, N, I)
return P
end
local M = L(G)
for N, O in H do
local P = O.Label
if P == "" then
local Q = y(O.Position, p, I.RootHeight)
C(K, M, Q or O.Position, I)
M = L(O.Position, N)
elseif P == "Jump" or P == "Jump1" then
M = L(O.Position, N)
else
E(J, H, K, I)
table.insert(J, O)
K = {}
M = L(O.Position)
end
end
E(J, H, K, I)
return J
end
local function G(H, I)
local J = os.clock() + I
while not j(H) and os.clock() < J do
if H:GetState() == Enum.HumanoidStateType.Running then
return true
end
f:Wait()
end
return false
end
local function H(I, J, K)
if (J:FindFirstChild"SteeringVelocity"~= nil) == K then
I.Jump = false
return true
end
I.Jump = not I.Jump
return false
end
local function I(J, K, L, M)
local N = K.Position
local O = os.clock() + 1
while not j(J) and os.clock() < O and i(N, K.Position) < 36 do
local P = K.Position
local Q = x(M, s(P, L), L.Y - P.Y)
if Q and z(P, L, Q, M) then
return Q
end
local R = Vector3.new(L.X - P.X, 0, L.Z - P.Z)
if R.Magnitude < 4 then
break
end
J:Move(R.Unit, false)
f:Wait()
end
return nil
end
local function J(
K,
L,
M,
N,
O
)
local P = os.clock()
local Q = P + O.Time + 2
local R = L.Position
local S = Vector3.new(M.X - R.X, 0, M.Z - R.Z).Unit
local T = O.OpenTime
local U, V, W, X = false, false, false, false
h.Jump()
while os.clock() < Q do
if j(K) then
K.Jump = false
return false
end
local Y = L.Position
local Z = Vector3.new(M.X - Y.X, 0, M.Z - Y.Z)
local _ = Z:Dot(S)
local aa = os.clock() - P
if aa > m and K.FloorMaterial ~= Enum.Material.Air then
break
end
if Z.Magnitude > 1 then
K:Move(Z.Unit, false)
else
K:Move(Vector3.zero, false)
end
if not V then
local ab = L.CFrame.LookVector:Dot(Z.Unit) > 0.97
U = U or (aa >= T and ab)
if U then
V = H(K, L, true)
end
elseif not X then
local ab = w(N, Y.Y - M.Y)
W = W or _ <= v(N, ab)
if W then
X = H(K, L, false)
end
end
f:Wait()
end
K.Jump = false
if not V and os.clock() - P > T + 0.5 then
r = os.clock() + 30
end
return G(K, 2) and h.WalkTo(K, L, M, 4, false)
end
local function aa(ab)
local K, L = d.Humanoid, d.Root
local M = t()
if not G(K, 2) then
return false
end
u()
local N = if M then I(K, L, ab, M) else nil
if not M or not N then
return h.WalkTo(K, L, ab, 4, false)
end
return J(K, L, ab, M, N)
end
local function ab(K)
local L, M = d.Humanoid, d.Root
local N = t()
if not N or not g(false) or not G(L, 2) then
return false
end
u()
local O = y(K, p, N.RootHeight)
local P = if O then I(L, M, O, N) else nil
if not O or not P then
return false
end
return J(L, M, O, N, P) and math.abs(M.Position.Y - O.Y) < p
end
return {
GetRoute = F,
Glide = aa,
GlideOnly = ab,
}
end a.aD=function()local aa=a.cache.aD if not aa then aa={c=b()}a.cache.aD=aa end return aa.c end end do local function aa()
local ab = a.i()
local b = a.v().WalkTo
local c = a.aD().GlideOnly
local d = Vector3.new(-340, 132, -378)
return {
DiamondGlider = c,
Diamond1 = c,
Diamond2 = function(e)
return b(ab.Humanoid, ab.Root, d, 5) and c(e)
end,
Diamond3 = c,
}
end a.aE=function()local ab=a.cache.aE if not ab then ab={c=aa()}a.cache.aE=ab end return ab.c end end do local function aa()
local ab = a.i()
local b = Vector3.new(0, 0, 2)
local c = a.v()
local d = c.Stopped
local e = c.MoveTowardFor
local f = c.Jump
local g = c.WaitUntilLanded
local function h(i)
task.wait(0.5)
return g(ab.Character, ab.Humanoid)
end
local function i(j)
task.wait(0.2)
local k, l = ab.Humanoid, ab.Root
return e(k, l, j, 0.2) and e(k, l, j + b, 0.2)
end
local function j(k)
local l, m, n = ab.Character, ab.Humanoid, ab.Root
task.wait(0.25)
if d(m) then
return false
end
f()
return e(m, n, k, 1) and g(l, m)
end
return {
DropWait = h,
TunnelBearDrop = i,
Night = j,
}
end a.aF=function()local ab=a.cache.aF if not ab then ab={c=aa()}a.cache.aF=ab end return ab.c end end do local function aa()
local ab = a.i()
local b = a.b()
local c = b.RunService
local d = b.LocalPlayer
local e = a.v()
local f = e.Stopped
local g = e.Jump
local function h(i)
ab.Humanoid.Health = 0
d.CharacterAdded:Wait()
task.wait(1)
return not f(ab.Humanoid)
end
local function i(j, k)
local l, m = ab.Humanoid, ab.Root
local n, o, p = j.X, j.Y, j.Z + (if k then 10 else 0)
local q = os.clock() + 2
while not f(l) and os.clock() < q do
local r = m.Position
local s = math.abs(r.Y - o)
local t = n - r.X
local u = p - r.Z
local v = t * t + u * u
if
k and s < 2 and l:GetState() == Enum.HumanoidStateType.Landed
or not k and v < 16
then
return true
end
if k or s > 2 then
g()
end
l:Move(Vector3.new(t, 0, u).Unit, false)
c.PreRender:Wait()
end
return false
end
local function j(k)
return i(k, false)
end
local function k(l)
return i(l, true)
end
return {
Reset = h,
MultiJump = j,
CoconutJump = k,
}
end a.aG=function()local ab=a.cache.aG if not ab then ab={c=aa()}a.cache.aG=ab end return ab.c end end do local function aa()
local ab = a.aB()
local b = a.aA()
local c= {
KingBeetle = a.aC(),
Glide = a.aD().Glide,
}
local d = {
a.aE(),
a.aF(),
a.aG(),
}
for e, f in d do
for g, h in f do
c[g] = h
end
end
local e= {
BluePortal = "Blue Portal",
RedPortal = "Red Portal",
BlueCannon = "Blue Cannon",
YellowCannon = "Yellow Cannon",
Slingshot = "Slingshot",
}
local f= {
["20BeeGate"] = { Delay = 0.6, Duration = 5 },
["Badge Guild"] = { Delay = 0.95, Duration = 4.7 },
["Bamboo Field"] = { Delay = 1.25, Duration = 2 },
["Blue Flower Field"] = { Delay = 0.7, Duration = 3.3 },
["Blue HQ"] = { Delay = 0.4, Duration = 4.4 },
["Brown Bear"] = { Delay = 1.4, Duration = 6 },
["Cactus Field"] = { Delay = 0.95, Duration = 2.7 },
["Clover Field"] = { Delay = 0.5, Duration = 4 },
["Honey Bee"] = { Delay = 1.15, Duration = 6 },
["Mountain Top Field"] = { Delay = 2.25, Duration = 0 },
["Mythic Meteor Shower"] = { Delay = 0.95, Duration = 6 },
["Pine Tree Forest"] = { Delay = 0.925, Duration = 5 },
["Pineapple Patch"] = { Delay = 1.85, Duration = 3 },
["Polar Bear"] = { Delay = 1.2, Duration = 1.4 },
["Pumpkin Patch"] = { Delay = 0.95, Duration = 3.5 },
["Rose Field"] = { Delay = 0.55, Duration = 3 },
["Spider Field"] = { Delay = 0.9, Duration = 0.3 },
["Star Hall"] = { Delay = 0.75, Duration = 4.15 },
["Strawberry Field"] = { Delay = 0.7, Duration = 1.8 },
["Stump Field"] = { Delay = 1.85, Duration = 5.4 },
["Treat Dispenser"] = { Delay = 1.6, Duration = 2.3 },
}
return function(g, h)
local i = c[g]
if i then
return i(h)
end
local j = f[g]
if j then
return ab(h, j.Delay, j.Duration)
end
local k = e[g]
if k then
return b(k)
end
return nil
end
end a.aH=function()local ab=a.cache.aH if not ab then ab={c=aa()}a.cache.aH=ab end return ab.c end end do local function aa()
local ab = 120
local function b()
local c= {}
local d = 0
local e = math.huge
local f = {}
f.Version=function(g)
if g >= e then
e = math.huge
for h, i in c do
for j, k in i do
if k <= g then
i[j] = nil
else
e = math.min(e, k)
end
end
if not next(i) then
c[h] = nil
end
end
d += 1
end
return d
end
f.Block=function(g, h, i)
local j = c[g] or {}
c[g] = j
j[h] = i + ab
e = math.min(e, i + ab)
d += 1
end
f.Clear=function()
if not next(c) then
return false
end
table.clear(c)
e = math.huge
d += 1
return true
end
f.AddTo=function(g)
for h, i in c do
local j = if g[h] then table.clone(g[h]) else {}
for k in i do
j[k] = true
end
g[h] = j
end
end
return f
end
local function c(
d,
e,
f,
g,
h,
i
)
local j = 4
local k = math.sqrt((e * e + f * f) * (g * g + h * h))
if k < 1 or math.abs(i) > 1 or (e * g + f * h) / k < 0.7 then
return j
end
local l = math.sqrt(g * g + h * h) / 2
return math.max(math.min(d / 8, 8, l), j)
end
return {
New = b,
TurnRadius = c,
}
end a.aI=function()local ab=a.cache.aI if not ab then ab={c=aa()}a.cache.aI=ab end return ab.c end end do local function aa()a.g()
local function b(c)
local d = #c
if d == 0 then return nil end
if d == 1 then
return { Entry = c[1], Axis = "X" }
end
local e = c[1].Position
local f, g, h = e.X, e.Y, e.Z
local i, j, k = f, g, h
for l = 2, d do
local m = c[l].Position
f = math.min(f, m.X)
g = math.min(g, m.Y)
h = math.min(h, m.Z)
i = math.max(i, m.X)
j = math.max(j, m.Y)
k = math.max(k, m.Z)
end
local l, m, n = i - f, j - g, k - h
local o= if l >= m and l >= n then "X" elseif m >= n then "Y" else "Z"
table.sort(c, function(p, q)
return p.Position[o] < q.Position[o]
end)
local p = (d + 1) // 2
local q= {}
local r= {}
table.move(c, 1, p - 1, 1, q)
table.move(c, p + 1, d, 1, r)
return {
Entry = c[p],
Axis = o,
Left = b(q),
Right = b(r),
}
end
local function c(
d,
e,
f,
g,
h,
i
)
local j, k = d.Entry, d.Axis
local l, m = d.Left, d.Right
local n= (e )[k] - (j ).Position[k]
local o = n * n
if n > 0 then
l, m = m, l
end
if l then
f, g = c(l, e, f, g, h, i)
end
if not (o <= g) then
return f, g
end
local p = j.Position - e
local q = p:Dot(p)
if
q < g
and not (i and i[j.Id])
and not (h and workspace:Raycast(e, p, h))
then
f, g = j.Id, q
end
if m and o <= g then
return c(m, e, f, g, h, i)
end
return f, g
end
return function(d)
local e= {}
for f, g in d do
e[#e + 1] = { Id = f, Position = g }
end
local f = b(e)
return function(g, h, i, j)
if not f then
return nil
end
local k = h or math.huge
return (c(f, g, nil, k * k, i, j))
end
end
end a.aJ=function()local ab=a.cache.aJ if not ab then ab={c=aa()}a.cache.aJ=ab end return ab.c end end do local function aa()a.g()
local b = a.aJ()
local c= a.ax().Waypoints
local d
local e= {
workspace.Map,
workspace.Gates,
workspace:FindFirstChild"Leaderboards",
}
for f, g in workspace.Decorations:GetDescendants() do
if g:IsA"Model"then
table.insert(e, g)
end
end
local f = RaycastParams.new()
f.FilterDescendantsInstances = e
f.FilterType = Enum.RaycastFilterType.Include
f.RespectCanCollide = true
local g = 100
local h = g * g
local function i(
j,
k,
l,
m
)
if l == c then
local n = d or b(c)
d = n
local o = n(j, g, f, m)
return o, if o and k then n(k, nil, nil, m) else nil
end
local n
local o = h
local p
local q = math.huge
for r, s in l do
if m and m[r] then
continue
end
local t = s - j
local u = t:Dot(t)
if u < o and not workspace:Raycast(j, t, f) then
n = r
o = u
end
if k then
local v = k - s
local w = v:Dot(v)
if w < q then
p = r
q = w
end
end
end
return n, p
end
local function j(k, l)
return workspace:Raycast(k, l - k, f) ~= nil
end
return {
Find = i,
HasObstacle = j,
}
end a.aK=function()local ab=a.cache.aK if not ab then ab={c=aa()}a.cache.aK=ab end return ab.c end end do local function aa()
return {
DecorationsDestroyed = {
{
BothWays = true,
From = 555,
To = 566,
},
{
BothWays = true,
From = 554,
To = 555,
},
{
BothWays = true,
From = 543,
To = 555,
},
{
BothWays = true,
From = 519,
To = 506,
},
{
BothWays = true,
From = 507,
To = 518,
},
{
BothWays = true,
From = 507,
To = 519,
},
{
From = 1301,
To = 2441,
},
{
From = 1301,
To = 2432,
},
{
From = 1301,
To = 2423,
},
{
From = 1290,
To = 2432,
},
{
From = 1290,
To = 2423,
},
{
From = 1290,
To = 2414,
},
},
Requires35Bees = {
{
From = 2048,
To = 2105,
},
{
From = 2054,
To = 2050,
},
{
From = 2053,
To = 2050,
},
{
From = 2049,
To = 2106,
},
{
From = 2049,
To = 2050,
},
{
From = 2049,
To = 2105,
},
{
From = 2059,
To = 3468,
},
},
}
end a.aL=function()local ab=a.cache.aL if not ab then ab={c=aa()}a.cache.aL=ab end return ab.c end end do local function aa()
return {
DecorationsDestroyed = {
3263,
3264,
3265,
},
}
end a.aM=function()local ab=a.cache.aM if not ab then ab={c=aa()}a.cache.aM=ab end return ab.c end end do local function aa()
return {
[334] = {
[166] = "Jump1",
},
[344] = {
[174] = "Jump1",
},
[1213] = {
[152] = "Jump1",
},
[1224] = {
[152] = "Jump1",
[157] = "Jump1",
},
[1235] = {
[152] = "Jump1",
[157] = "Jump1",
[162] = "Jump1",
},
[1246] = {
[157] = "Jump1",
[162] = "Jump1",
[2903] = "Jump1",
},
[1257] = {
[162] = "Jump1",
[2902] = "Jump1",
[2903] = "Jump1",
},
[1268] = {
[2902] = "Jump1",
[2903] = "Jump1",
},
[1279] = {
[2902] = "Jump1",
},
[1290] = {
[2414] = "Jump1",
[2423] = "Jump1",
[2432] = "Jump1",
},
[1301] = {
[2423] = "Jump1",
[2432] = "Jump1",
[2441] = "Jump1",
},
[2200] = {
[2367] = "Jump1",
[2368] = "Jump1",
},
[2201] = {
[2368] = "Jump1",
[2369] = "Jump1",
},
[2381] = {
[642] = "Jump1",
[643] = "Jump1",
},
[2383] = {
[644] = "Jump1",
[645] = "Jump1",
},
[2628] = {
[3242] = "Jump1",
},
[2629] = {
[3244] = "Jump1",
},
[2630] = {
[3244] = "Jump1",
[3246] = "Jump1",
},
[2631] = {
[3246] = "Jump1",
[3248] = "Jump1",
},
[2632] = {
[3248] = "Jump1",
[3250] = "Jump1",
},
[2633] = {
[3243] = "Jump1",
[3250] = "Jump1",
},
[2737] = {
[2792] = "Jump1",
},
[2792] = {
[2743] = "Jump",
},
}
end a.aN=function()local ab=a.cache.aN if not ab then ab={c=aa()}a.cache.aN=ab end return ab.c end end do local function aa()a.g()
local b = a.i()
local c = a.j().State
local d = a.at()
local e = a.au()
local f = a.az()
local g = a.av()
.CanUseJumpLinks
local h = a.aH()
local i = a.aD().GetRoute
local j = a.aI()
local k = j.New()
local l = j.TurnRadius
local m = a.aK()
local n = m.Find
local o = m.HasObstacle
local p = a.v()local q = p.HorizontalDistanceSquared
local r = p.Stopped
local s = p.InAir
local t = p.Jump
local u = p.WalkRoute
local v = a.b()
local w = v.WaitWhile
local x = v.LocalPlayer
local y= a.ax().Waypoints
local z = a.ax().Connections
local A = (a.aL() )
local B = (a.aM() )
local C = (a.ay() )
local D = (a.aN() )
local E = false
local F = false
local function G(H, I)
for J, K in H do
local L = z[J]
for M, N in K do
L[M] = if I then N else nil
end
end
end
local H
local I
local J = ""
local function K()
local L = f()
local M = `{k.Version(os.clock())}|{b.Bees}|{c.hide_decorations}`
local N = H
if N and L == I and M == J then
return N
end
local O = e(A, B)
local P= table.clone(L)
for Q, R in (if O then O.Edges else nil) or {} do
local S = table.clone(R)
for T in P[Q] or {} do
S[T] = true
end
P[Q] = S
end
k.AddTo(P)
local Q= { Edges = P, Nodes = if O then O.Nodes else nil }
H, I, J = Q, L, M
return Q
end
local function L(
M,
N,
O,
P,
Q,
R
)
if not R then
local S = O == true
if E ~= S then
E = S
G(C, S)
end
local T = P == true
and b.Humanoid ~= nil
and g(b.Humanoid.JumpPower, workspace.Gravity)
if F ~= T then
F = T
G(D, T)
end
end
local S = Q or y
local T = R or z
local U = if not R then K() else nil
local V, W = n(M, N, S, U and U.Nodes)
if not V or not W then return nil end
local X = if O and not R then C else nil
local Y = if not R
then function(Y)
return o(M, Y)
end
else nil
return d(S, T, V, W, M, N, X, U, Y)
end
local M = 4
local function N(O)
local P = b.Character
local Q = b.Humanoid
local R = b.Root
for S, T in O do
if r(Q) then
return false, nil
end
local U = T.Label
local V = U == "Jump" or U == "Jump1"
if U ~= "" and not V then
if h(U, T.Position) == false then
return false, if r(Q) then nil else S
end
continue
end
local W = T.Position
local X = R.Position
local Y = X.Y
if V then
if U == "Jump1" and Q.WalkSpeed > 55 then
task.wait(0.1)
end
local Z
w(function()
Z = q(R.Position, W)
return Z > 16 and not r(Q) and s(P, Q)
end, 4)
if r(Q) then
return false, nil
end
if Z > 16 or math.abs(Y - W.Y) > 2 then
t()
end
end
local Z = O[S + 1]
local _ = 4
if Z and Z.Label == "" and not V and math.abs(W.Y - Y) < 5 then
local ac = Z.Position
_ = l(
Q.WalkSpeed,
W.X - X.X,
W.Z - X.Z,
ac.X - W.X,
ac.Z - W.Z,
ac.Y - W.Y
)
end
if not u(Q, R, W, Z and Z.Position, Y, _) then
return false, if r(Q) then nil else S
end
end
return true, nil
end
local function ac(O, P, Q)
local R = b.Character
local S = b.Humanoid
local T = b.Root
for U = 1, M do
p.WaitUntilLanded(R, S)
if r(S) then return false end
local V = T.Position
local function W()
return L(V, O, c.cannon, c.jump_shortcuts)
end
local X = if U == 1 and Q then Q else W()
if not X and k.Clear() then
X = W()
end
if not X then
local Y = b.Notify
Y("No path found", P or "<no name>", { Type = "error" })
if q(T.Position, x.SpawnPos.Value.Position) > 81 then
S.Health = 0
x.CharacterAdded:Wait()
b.Context.Cancelled = nil
end
task.wait(1)
return false
end
local Y = nil
local Z = if c.glider then i(T.Position, X) else X
local _ = if Y then Y.Draw(T.Position, Z) else nil
local ad, ae = N(Z)
S:Move(Vector3.zero, false)
if Y then
Y.Clear(_)
end
if ad then
return true
elseif not ae or r(S) then
return false
end
local af = Z[ae].Id
local ag = if ae > 1 then Z[ae - 1].Id else nil
if not ag and af then
ag = (n(V, nil, y))
end
if ag and af and ag ~= af then
k.Block(ag, af, os.clock())
end
if U < M then
t()
task.wait(0.3)
end
end
return false
end
return {
GetPath = L,
Pathfind = ac,
}
end a.aO=function()local ab=a.cache.aO if not ab then ab={c=aa()}a.cache.aO=ab end return ab.c end end do local function aa()
local ab = 8
local ac = 4
local ad = 20
local function ae(af, ag, b)
local c, d = ag.X - af.X, ag.Z - af.Z
local e, f = b.X - af.X, b.Z - af.Z
local g = c * c + d * d
local h = if g > 0 then math.clamp((e * c + f * d) / g, 0, 1) else 0
local i, j = e - c * h, f - d * h
return math.sqrt(i * i + j * j)
end
local function af(ag, b, c, d, e)
local f, g = math.max(d.X / 2 - ac, 0), math.max(d.Z / 2 - ac, 0)
local h= { X = ag.X, Z = ag.Z }
local i, j, k = -1, -1, math.huge
for l = c.X - f, c.X + f, ab do
for m = c.Z - g, c.Z + g, ab do
local n = { X = l, Z = m }
local o = math.min(ae(n, n, b), e)
local p = math.floor(ae(ag, n, b))
local q = ae(ag, ag, n)
local r = o > i
if o == i then
r = p > j or p == j and q < k
end
if r then
h, i, j, k = n, o, p, q
end
end
end
return h
end
local function ag(b, c, d, e)
return ae(c, c, d) >= e and ae(b, b, c) >= 2 and ae(b, c, d) >= ad
end
return { Closest = ae, Escape = af, Good = ag }
end a.aP=function()local ab=a.cache.aP if not ab then ab={c=aa()}a.cache.aP=ab end return ab.c end end do local function aa()
local ab = 3
local function ac(ad, ae, af, ag)
if ad.Tool and ad.Tool ~= af then
return false
end
return ad.Field == ae or ad.Color ~= nil and ad.Color == ag(ae)
end
local function ad(ae, af)
if not af then
return true
elseif ae.Current ~= af.Current then
return ae.Current
elseif ae.Score ~= af.Score then
return ae.Score > af.Score
end
return ae.Amount < af.Amount
end
local function ae(af, ag)
local b= {}
local c= {}
for d, e in af do
local f = `{e.Field}|{e.Tool or ""}`
if c[f] then
continue
end
c[f] = true
local g
local h = 0
local i = {}
for j, k in af do
if not ac(k, e.Field, e.Tool, ag) then
continue
end
table.insert(i, k.Index)
h += 1
if ad(k, g) then
g = k
end
end
if g then
h += g.Score + (if g.Current then ab else 0)
table.insert(b, {
Spot = { Field = e.Field, Tool = e.Tool, Leader = g.Index, Matched = i },
Value = h,
Amount = g.Amount,
})
end
end
table.sort(b, function(d, e)
if d.Value ~= e.Value then
return d.Value > e.Value
elseif d.Amount ~= e.Amount then
return d.Amount < e.Amount
end
return d.Spot.Leader < e.Spot.Leader
end)
local d = {}
for e, f in b do
d[e] = f.Spot
end
return d
end
local function af(ag)
if not ag then
return 0
end
local b, c = ag[2], ag[3]
return if b and c then math.max(math.ceil(c - b), 0) else 0
end
return {
Rank = ae,
Left = af,
}
end a.aQ=function()local ab=a.cache.aQ if not ab then ab={c=aa()}a.cache.aQ=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.aq()
local ad= {
["Gummy Mask"] = ac.GummyBearShop,
Gummyballer=ac.GummyBearShop,
["Bubble Mask"] = ac.BlueHQ,
["Tide Popper"] = ac.BlueHQ,
["Fire Mask"] = ac.RedHQ,
["Dark Scythe"] = ac.RedHQ,
["Diamond Mask"] = ac.DiamondMaskShop,
["Demon Mask"] = ac.LavaShop,
["Honey Mask"] = ac.MasterRoomShop,
["Petal Wand"] = ac["Petal Shop"],
Scooper=
ac.BasicShop,
Rake=ac.BasicShop,
Clippers=ac.BasicShop,
Magnet=ac.BasicShop,
Vacuum=ac.BasicShop,
["Super-Scooper"] = ac.ProShop,
Pulsar=ac.ProShop,
["Electro-Magnet"] = ac.ProShop,
Scissors=ac.ProShop,
["Honey Dipper"] = ac.ProShop,
["Bubble Wand"] = ac.BlueHQ,
Scythe=ac.RedHQ,
["Golden Rake"] = ac.Mountaintop,
["Spark Staff"] = ac.Mountaintop,
["Porcelain Dipper"] = ac.Mountaintop,
}
local function ae(af)
return ad[af] ~= nil and table.find(ab.Cache().Collectors, af) ~= nil
end
return {
ShopMap = ad,
CanSwitchTo = ae,
}
end a.aR=function()local ab=a.cache.aR if not ab then ab={c=aa()}a.cache.aR=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().State
local ad = a.n().FieldNames
local ae = a.M().Items
local af = a.l()
local ag = a.b()
.ReplicatedStorage
local b = a.m()
local c = b.Cache
local d = a.aQ()
local e = a.aR().CanSwitchTo
local f = 1
local g = 0
local h= {
List = {},
Priority = {},
Planters = {},
Puffshrooms = {},
Tasks = {},
}
local function i(j, k)
return ac.quest_all_npcs
or j == "Black Bear" and not k and ac.quest_blackbear
or j == "Mother Bear" and ac.quest_motherbear
or j == "Panda Bear" and ac.quest_pandabear
or j == "Science Bear" and ac.quest_sciencebear
or j == "Dapper Bear" and ac.quest_dapperbear
or j == "Onett" and ac.quest_onett
or j == "Spirit Bear" and ac.quest_spiritbear
or j == "Black Bear" and k and ac.quest_blackbear2
or j == "Brown Bear" and ac.quest_brownbear
or j == "Bucko Bee" and ac.quest_buckobee
or j == "Riley Bee" and ac.quest_rileybee
or j == "Honey Bee" and ac.quest_honeybee
or j == "Polar Bear" and ac.quest_polarbear
or string.find(j, "Gummy Bear", 1, true) and ac.quest_gummybear
or string.find(j, "Bee Bear", 1, true) and ac.quest_beebear
end
local function j(k)
if k.Type == "Collect Pollen" then
if k.Zone == "Ant Field" then
return ac.quest_ants and "Ant" or nil
else
return if ac.quest_pollen then "Farm" else nil
end
elseif k.Type == "Collect Goo" then
if k.Zone == "Ant Field" then
return ac.quest_ants and "Ant" or nil
else
return if ac.quest_goo then "Goo" else nil
end
elseif k.Type == "Defeat Monsters" then
if string.find(k.MonsterType, "Ant", 1, true) then
return ac.quest_ants and "Ant" or nil
else
return if ac.quest_mobs then "Mob" else nil
end
elseif k.Type == "Collect Tokens" then
if ac.quest_duped_tokens and k.Tag == "Duped Ability" then
return "Duped"
elseif ac.quest_rage_tokens and k.Tag == "Rage" then
return "Rage"
elseif ac.quest_planters and k.Tag and string.find(k.Tag, "Planter", 1, true) then
return "Planter Tokens"
end
elseif k.Type == "Use Toy" then
return if ac.quest_toys then "Toy" else nil
elseif k.Type == "Match Pairs" then
return if ac.quest_memory_match then "Match" else nil
elseif k.Type == "Donate To Wind Shrine" then
return if ac.quest_windshrine then "Donate" else nil
elseif k.Type == "Craft Ingredients" then
return if ac.quest_craft then "Craft" else nil
elseif k.Type == "Share Jelly Beans" then
return if ac.quest_share_beans then "Share" else nil
elseif k.Type == "Defeat Puffshrooms" then
return if ac.quest_puffs then "Puffshrooms" else nil
elseif k.Type == "Have Total" then
local l = k.Tag
if ac.quest_petals and type(l) == "table" and l[1] == "Petals" then
return "Petals"
end
elseif k.Type == "Use Items" then
if k.Item == "RoyalJelly" then
return if ac.quest_rj then "RJ" else nil
else
return if ac.quest_items or ac.quest_feed_bees then "Items" else nil
end
elseif k.Type == "Feed Treats" then
return if ac.quest_feed_bees then "Feed" else nil
elseif k.Type == "Have Bees" then
return if ac.quest_level_bees and k.Level then "Level" else nil
elseif k.Type == "Collect Items" then
return if ac.quest_planters and k.Source == "Planter" then "Planter Items" else nil
elseif k.Type == "Collect Nectar" then
return if ac.quest_planters and k.NectarType then "Planter Nectar" else nil
end
return nil
end
local function k(l)
local m = h.Current
return m ~= nil and l.Title == m.Title and l.Description == m.Description
end
local function l(m)
local n = 0
if m.Type == "Duped" then
n += 20
elseif m.Type2 == "Field" then
n += 2
elseif m.Type2 == "Color" then
n += 1
end
if m.Type == "Goo" then
n += 5
end
if ac.quest_bear_priority and m.NPC and m.NPC == ac.quest_first_bear then
n += 50
end
if ac.quest_xmas_prio and m.Theme == "Xmas" then
n += 10
end
return n
end
local function m(n, o)
local p, q = k(n), k(o)
if p ~= q then
return p
end
local r, s = l(n), l(o)
if r ~= s then
return r > s
end
return (n.Amount or math.huge) < (o.Amount or math.huge)
end
local function n()
if os.clock() - g < f then
return
end
local o = c()
local p, q = h.List, h.Priority
local r, s = h.Planters, h.Puffshrooms
table.clear(p)
table.clear(q)
table.clear(r)
table.clear(s)
local t
for u, v in o.Quests.Active do
local w = b.QuestData[v.Name]
if
w
and w.NPC
and not w.Hidden
and (ac.quest_xmas and w.Theme == "Xmas" or w.Theme ~= "Xmas")
and i(w.NPC, w.Repeatable)
then
local x = w.Tasks
local y = b.QuestProgress(x, o, v.StartValues, w.Name)
if type(x) == "function" then
x = af(x, ag.Quests, o)
end
if type(x) == "table" then
for z, A in y do
if A[1] >= 1 then
continue
end
local B = x[z]
local C = j(B)
if not C then
continue
end
local D = B.Description
if type(D) == "function" then
D = af(D, ag.Gui.QuestMenu.QuestMenuData, o)
end
if type(D) ~= "string" then
continue
end
local E = w.DisplayName
if E then
if type(E) == "function" then
E = af(E, ag.Gui.QuestMenu.QuestMenuData, o)
end
if type(E) ~= "string" then
continue
end
end
local F= {
Type = C,
Title = E or w.Name,
Description = D,
Theme = w.Theme,
NPC = w.NPC,
}
if C == "Farm" or C == "Goo" then
local G = if B.Tag then b.Collectors[B.Tag] else nil
if G and not G.Restricted then
local H = B.Tag
if
H ~= o.EquippedCollector and not (ac.quest_tools and e(H))
then
continue
end
F.Tool = H
end
local H = B.Zone and ad[B.Zone] ~= nil
local I = B.Color
if not H and not I then
continue
end
local J = B.Amount
if type(J) == "function" then
J = af(J, ag.Quests, o)
end
if type(J) ~= "number" then
continue
end
F.Amount = J
F.NPC = w.NPC
if H then
F.Type2 = "Field"
F.Field = B.Zone
elseif I then
F.Type2 = "Color"
F.Color = I
end
table.insert(p, F)
elseif C == "Duped" then
local G = ae.CorruptedField
if not G then
continue
end
F.NPC = w.NPC
F.Field = G
table.insert(p, F)
elseif C == "Petals" then
local G = if (B.Tag[3] == "InByColor" or B.Tag[3] == "In")
then B.Tag[4]
else nil
local H = if G then B.Tag[5] else B.Tag[3]
if G and ad[G] then
F.Field = G
F.NPC = w.NPC
table.insert(p, F)
elseif not G and H then
F.Color = H
F.NPC = w.NPC
table.insert(p, F)
end
elseif C == "Items" or C == "Feed" then
local G = B.Item or "Treat"
local H = b.EggTypes[G]
local I = H ~= nil and H.TreatValue ~= nil
if H and (if I then ac.quest_feed_bees else ac.quest_items) then
F.Type = if I then "Feed" else "Items"
F.Item = G
F.Left = d.Left(A)
F.Progress = A
table.insert(q, F)
end
elseif
C == "Craft"
or C == "Share"
or C == "RJ"
or C == "Donate"
or C == "Level"
then
F.Level = B.Level
F.Progress = A
F.Item = B.Item
F.Left = d.Left(A)
table.insert(q, F)
elseif C == "Puffshrooms" then
F.Field = B.Zone
table.insert(s, F)
elseif C == "Ant" or C == "Rage" or C == "Match" then
t = t or C == "Rage"
table.insert(q, F)
elseif C == "Mob" then
F.MonsterType = B.MonsterType
table.insert(q, F)
elseif C == "Toy" then
F.Toy = B.Toy
table.insert(q, F)
elseif C == "Planter Tokens" then
local G, H = string.gsub(B.Tag, "Planter In ", "")
if ad[G] then
F.Field = G
elseif H == 0 then
F.Planter = B.Tag
end
if F.Field or F.Planter then
table.insert(r, F)
end
elseif C == "Planter Items" then
F.Item = B.Item
table.insert(r, F)
elseif C == "Planter Nectar" then
F.NectarType = B.NectarType
F.Progress = A
table.insert(r, F)
end
end
end
end
end
g = os.clock()
h.RageTokens = t
table.sort(p, m)
table.sort(r, function(u, v)
return u.Type ~= "Planter Nectar" and v.Type == "Planter Nectar"
end)
end
local function o()
g = 0
h.Current = nil
table.clear(h.Tasks)
end
return {
State = h,
Refresh = n,
Reset = o,
Score = l,
IsCurrent = k,
}
end a.aS=function()local ab=a.cache.aS if not ab then ab={c=aa()}a.cache.aS=ab end return ab.c end end do local function aa()a.g()
local ac = 6
local ad = 3
local ae= {
Options = {},
PhaseAt = 0,
Retries = 0,
StartedAt = 0,
Attempts = 0,
}
local function af()
ae.Phase = nil
ae.Options = {}
ae.MaxRerolls = nil
ae.Sent = nil
ae.Retries = 0
ae.Starting = nil
end
local function ag()
af()
ae.Attempts = 0
ae.StartedAt = 0
ae.Bought = nil
ae.RoundStartedAt = nil
end
local function b(c, d, e, f)
af()
ae.Phase = c
ae.Options = if type(d) == "table" then d else {}
ae.MaxRerolls = e
ae.PhaseAt = f
ae.Attempts = 0
if c == "quest" then
ae.Bought = nil
ae.RoundStartedAt = nil
end
end
local function c(d)
local e = ae.Phase
if e then
ae.Sent = {
Phase = e,
Options = ae.Options,
MaxRerolls = ae.MaxRerolls,
At = d,
}
ae.Phase = nil
end
end
local function d(e)
local f = ae.Sent
if not f or ae.Phase or e - f.At < ac or ae.Retries >= ad then
return false
end
ae.Phase = f.Phase
ae.Options = f.Options
ae.MaxRerolls = f.MaxRerolls
ae.PhaseAt = e
ae.Sent = nil
ae.Retries += 1
return true
end
local function e(f)
local g = f.RoboChallenges
return if g then g.ActiveChallenge else nil
end
local function f(g)
local h = g.RoundState
return h ~= nil and h ~= false and h ~= "Complete" and h ~= "Lost"
end
local function g(h, i)
return if h.RoundState == "Complete" and not i then h.Round else h.Round - 1
end
local function h(i)
return if i == "Blue" or i == "Red" then i else "White"
end
local function i(j, k)
for l, m in j.Tasks do
if m.Color then
return h(m.Color)
end
local n = m.Zone
local o = if n then k(n) else nil
if o then
return o
end
end
return nil
end
local function j(k)
for l, m in k.Tasks do
if m.Type == "Convert Pollen" then
return true
end
end
return false
end
local k = 4
local l = 3
local function m(
n,
o,
p,
q,
r
)
local s = o.rbc_highest_cog and p <= o.rbc_cog_max_round
local t = o.rbc_preset
local u
local v = -math.huge
for w, x in n do
if type(x) ~= "table" or type(x.Tasks) ~= "table" then
continue
end
local y = x
local z = y.Reward or 0
if not s and i(y, r) == t then
z += 1000
end
local A= {}
local B = 0
for C, D in y.Tasks do
local E = D.Zone
if E then
if not q(E) then
z -= 100000
end
if not A[E] then
A[E] = true
B += 1
end
elseif D.MonsterType then
z -= l
end
end
z -= math.max(B - 1, 0) * k
if not (s and o.rbc_cog_convert) and j(y) then
z -= 10000
end
if z > v then
u = w
v = z
end
end
return u
end
local function n(
o,
p,
q,
r,
s
)
if
not p.rbc_reroll_quests
or q.Round < p.rbc_reroll_quests_min
or not r
or (q.QuestRerolls or 0) >= r
then
return false
end
for t, u in o do
if
type(u) == "table"
and type(u.Tasks) == "table"
and i(u, s) == p.rbc_preset
and not j(u)
then
return false
end
end
return #o > 0
end
local function o(p, q)
local r = 4 + 8 * (q - 1) / 24
return math.floor(r + r * 0.5 * p + 0.5)
end
local p = 300
local function q(
r,
s,
t,
u
)
local v
local w = -math.huge
for x, y in r do
if type(y) ~= "table" then
continue
end
local z, A = t(y)
if not z then
continue
elseif z.Type == "Digital" then
return x, true
end
local B = h(A)
local C = (z.Lvl or 0)
+ (if B == s then 1000 elseif B == "White" then 500 else 0)
+ (if u then u(y) * p else 0)
if C > w then
v = x
w = C
end
end
return v, false
end
local function r(s, t)
for u, v in s.ActiveUpgrades or {} do
if v[1] == t then
return v[2]
end
end
return 0
end
local function s(t, u)
local v = 0
for w, x in t.BuffMods or {} do
local y = x.Value or x.MinValue
if x.Type ~= "PollenBonus" or type(y) ~= "number" then
continue
end
local z = x.Params
if z and z.Color and z.Color ~= u then
continue
end
local A = if x.Op == "Mul" then y - 1 else y
v += if z and z.Tag then A * 0.25 else A
end
return v
end
local function t(
u,
v,
w,
x,
y
)
local z
local A = 0
for B, C in u do
if type(C) ~= "table" then
continue
end
local D, E = C[1], C[2]
local F = y[D]
if not F or type(E) ~= "number" or E > w then
continue
end
local G = r(v, D)
if G >= (F.MaxStacks or math.huge) then
continue
end
local H = 0
if x.rbc_homepage and D == "Homepage" and G < x.rbc_homepage_min then
H = 1000
end
if x.rbc_cog_upgrades then
for I, J in F.BuffMods or {} do
local K = J.Value or J.MinValue or 0
if (J.Type == "CogsPerRound" or J.Type == "RBCMonetize") and K > 0 then
H = math.max(H, 100 + K)
end
end
end
if x.rbc_upgrades then
H = math.max(H, s(F, x.rbc_preset))
end
if H > A then
z = B
A = H
end
end
return z
end
local u = 4
local v = 2
local w = 1
local function x(
y,
z,
A,
B
)
local C= {}
local D= {}
local function E(F)
if F and B.available(F) and not table.find(D, F) then
table.insert(D, F)
end
end
for F, G in y.Tasks do
local H = z[F]
if H and H[1] >= 1 then
continue
end
table.insert(C, G)
E(G.Zone)
if G.Color and not G.Zone then
E(B.best(h(G.Color)))
end
if G.MonsterType then
E(B.monster(G.MonsterType))
end
end
local F
local G = 0
for H, I in D do
local J = 0
for K, L in C do
if L.Zone then
J += if L.Zone == I then u else 0
elseif L.Color then
J += if B.color(I) == h(L.Color) then v else 0
elseif L.MonsterType and B.monster(L.MonsterType) == I then
J += w
end
end
if J > G or J == G and J > 0 and I == B.current then
F = I
G = J
end
end
return F or D[1] or B.best(A)
end
local function y(z, A)
for B in z.Tasks do
local C = A[B]
if not C or C[1] < 1 then
return false
end
end
return #z.Tasks > 0
end
local function z(A, B)
local C = 0
local D = 0
local E = true
for F, G in A.Tasks do
local H = B[F]
local I = if H then H[1] else 0
if I < 1 then
local J = (G.Amount or 0) * (1 - I)
if G.Type == "Convert Pollen" then
C += J
elseif G.Type == "Make Honey" then
D += J
else
E = false
end
end
end
return C, D, E
end
local A= {
Blue = { Tag = "RBBDrive", Item = "BlueDrive", Honey = 250000, Cogs = 50 },
Red = { Tag = "RBRDrive", Item = "RedDrive", Honey = 250000, Cogs = 50 },
White = { Tag = "RBWDrive", Item = "WhiteDrive", Honey = 250000, Cogs = 50 },
Glitched = { Tag = "RBGDrive", Item = "GlitchedDrive", Honey = 1000000, Cogs = 100 },
}
local function B(C, D, E)
local F = A[C]
local G = D.Eggs
if not F or (G[F.Item] or 0) > 0 or (G.Cog or 0) < F.Cogs then
return false
end
local H = if D.Totals then D.Totals.Bundles else nil
local I = (if H then H[F.Tag] or 0 else 0) + 1
if E < F.Honey * I * I then
return false
end
if C == "Glitched" then
return (G.RedDrive or 0) >= 5 and (G.WhiteDrive or 0) >= 5 and (G.BlueDrive or 0) >= 5
end
return true
end
return {
State = ae,
Reset = ag,
ClearMenu = af,
SetPhase = b,
Answered = c,
Recover = d,
Active = e,
Running = f,
Completed = g,
NormalColor = h,
ChooseQuest = m,
ShouldRerollQuest = n,
RerollCost = o,
ChooseBee = q,
ChooseUpgrade = t,
ChooseField = x,
QuestDone = y,
ConvertLeft = z,
CanBuyDrive = B,
}
end a.aT=function()local ab=a.cache.aT if not ab then ab={c=aa()}a.cache.aT=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().Values
local ad = a.i()
local ae = ad.Context
local af = a.b()
local ag = af.WaitWhile
local b = game:GetService"ReplicatedStorage"
local c = b.Gui.MemoryMatchGui.MemoryMatchGuiTile
local d = a.m()
local e = a.l()
task.spawn(function()
local f = require(b.MemoryMatchManager)
setthreadidentity(2)
f.InitListeners()
end)
local f = {
Basic = "Memory Match",
BadgeGuild = "Mega Memory Match",
Night = "Night Memory Match",
["35Zone"] = "Extreme Memory Match",
Winter = "Winter Memory Match",
}
local g = 3
local h = 10
local function i(j)
local k = 0
for l in j do
k += 1
end
return k
end
local function j(k)
local l = k.Grid.SlotArray
local m = k.MatchedTiles
local n = k.RevealedTiles
local o = ac[`memorymatch_bl_{k.GameType.Name}`]
local _=type(o) == "table"
local p = k.LastSelectedIndex
if p and not m[p] then
local q = n[p]
if q and not o[q] then
for r, s in l do
if r ~= p and not m[r] and n[r] == q and s.Tile.Flipped then
return { s }
end
end
end
end
for q, r in l do
if m[q] then
continue
end
local s = n[q]
if not s or o[s] then
continue
end
for t, u in l do
if q == t or m[t] then
continue
end
local v = n[t]
if not v then
continue
end
if s == v then
local w = (table.create(2) )
if r.Tile.Flipped then
table.insert(w, r)
end
if u.Tile.Flipped then
table.insert(w, u)
end
if #w > 0 then
return w
end
end
end
end
return nil
end
local function k(
l,
m
)
local n = l.Tile.Button
if not n:IsA"ImageButton"then
local o = ad.Console
o.Error"Invalid slot button"
return "error"
end
local o = m.Grid
local p = m.Chances
local q = m.LastSelectedIndex
local r = m.RevealedTiles[l.Index]
local s = getconnections(n.Activated)
for t, u in s do
local v = u.Function
if v then
e(v, c)
end
end
local t = ag(function()
return not ae.Cancelled
and not o.InputActive
and not m.WaitingForResponse
and not m.Finished
and o.Alive
end, 4)
if ae.Cancelled then
return "cancelled"
end
if
not t
or m.Chances == p
and m.LastSelectedIndex == q
and m.RevealedTiles[l.Index] == r
and not m.Finished
and o.Alive
then
return "stalled"
end
task.wait(0.15)
return "ok"
end
return function()
local l = ad.Console
local m = (debug.getupvalue(d.MemoryMatchManager, 2) )
local n = if m then m.Grid else nil
if not m or not n then
l.Error"No active memory match game found"
return false
end
l.Status(true, `Doing {f[m.GameType.Name]}: {m.Chances} chances remaining`)
local o = ag(function()
return not ae.Cancelled
and not n.InputActive
and not m.WaitingForResponse
and not m.Finished
and n.Alive
end, 4)
if ae.Cancelled or not o or m.Finished or not n.Alive then
if not ae.Cancelled and not o then
l.Error"Memory match timed out waiting for input"
end
return false
end
local p = m.NumTiles
local q = n.SlotArray
local r = 0
local s = m.Chances
local t = i(m.MatchedTiles)
local u = i(m.RevealedTiles)
local v = os.clock()
local function w()
local x = m.Chances
local y = i(m.MatchedTiles)
local z = i(m.RevealedTiles)
if x ~= s or y ~= t or z ~= u then
s, t, u = x, y, z
v = os.clock()
return false
end
if os.clock() - v >= h then
l.Error"Memory match made no progress"
return true
end
return false
end
while not ae.Cancelled and m.Chances > 0 and n.Alive and not m.Finished do
if w() then
return false
end
l.Status(true, `Doing {f[m.GameType.Name]}: {m.Chances} chances remaining`)
local x = j(m)
if x then
for y, z in x do
local A = k(z, m)
if A == "cancelled" or A == "error" then
return false
end
if w() then
return false
end
if A == "stalled" then
r += 1
if r >= g then
l.Error"Memory match stalled"
return false
end
break
end
r = 0
end
else
local y = m.MatchedTiles
local z = m.RevealedTiles
local A = (table.create(p) )
for B = 1, p do
if not y[B] and not z[B] then
table.insert(A, B)
end
end
if #A == 0 then
for B = 1, p do
if not y[B] and q[B].Tile.Flipped then
table.insert(A, B)
end
end
end
if #A == 0 then
break
end
local B = A[math.random(#A)]
local C = k(q[B], m)
if C == "cancelled" or C == "error" then
return false
end
if w() then
return false
end
if C == "stalled" then
r += 1
if r >= g then
l.Error"Memory match stalled"
return false
end
else
r = 0
end
end
end
if ae.Cancelled then
return false
end
local x = {}
local y = table.create(#m.MatchedTiles / 2)
for z in m.MatchedTiles do
local A = m.RevealedTiles[z]
x[A] = true
end
for z in x do
table.insert(y, z)
end
l.Status(true, `{f[m.GameType.Name]} Rewards: {table.concat(y, ", ")}`)
return true
end
end a.aU=function()local ab=a.cache.aU if not ab then ab={c=aa()}a.cache.aU=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local _=a.j().State
a.n()
local af = a.aS()
local ag = a.aT().State
local b = a.i()
local c = b.Context
local d = a.b()
local e = d.RunService
local f = d.LocalPlayer
local g = a.aU()
local h = f.PlayerGui.ScreenGui.MinigameLayer
local i = f.PlayerGui.ScreenGui.NPC
local j = i.OptionFrame
local k = a.l()
local l = f.PlayerGui.Camera.Controllers.NPC
local m = 10
local n = 90
local o = 15
local p = 120
local q, r = 0, 0
local s, t = 0, 0
local function u()
for v, w in j:GetChildren() do
if w:IsA"TextButton"and w.Visible and string.find(w.Text, "Cancel", 1, true) then
local x = getconnections(w.MouseButton1Click)
for y, z in x do
local A = z.Function
if A then
k(A, l)
end
end
return true
end
end
local v = getconnections(i.ButtonOverlay.MouseButton1Click)
for w, x in v do
local y = x.Function
if y then
k(y, l)
end
end
return false
end
local function v()
local w = l.ActiveNPC.Value
local x = ag.Starting and w and w.Name == "Robo Bear"
local y = i.TextBox.Text
local z = j.Visible
local A = os.clock()
local B = os.clock() + n
while i.Visible and e.Heartbeat:Wait() do
if c.Cancelled then
return false
end
if os.clock() >= B then
local C = b.Console
C.Warn"NPC dialog timed out, attempting to cancel"
u()
return false
end
local C = i.TextBox.Text
local D = j.Visible
if C ~= y or D ~= z then
y = C
z = D
A = os.clock()
elseif os.clock() - A >= m then
local E = b.Console
E.Warn"NPC dialog stalled, attempting to cancel"
u()
return false
end
if j.Visible then
local E = j.Option1
local F = false
local G = false
if x then
for H, I in j:GetChildren() do
if
I:IsA"TextButton"
and I.Visible
and (
string.find(I.Text, "Spend 1 Robo Pass", 1, true)
or string.find(I.Text, "Start Round", 1, true)
)
then
G = true
E = I
break
end
end
end
if not G then
for H, I in j:GetChildren() do
if I:IsA"TextButton"and I.Visible and string.find(I.Text, "Cancel", 1, true) then
F = true
E = I
break
end
end
end
if not G and not F then
local H = if j.Option3.Visible
then j.Option3
elseif j.Option2.Visible then j.Option2
else nil
if H then
E = H
end
end
local H = getconnections(E.MouseButton1Click)
for I, J in H do
local K = J.Function
if K then
k(K, l)
end
end
else
local E = getconnections(i.ButtonOverlay.MouseButton1Click)
for F, G in E do
local H = G.Function
if H then
k(H, l)
end
end
end
end
return true
end
ac.Add("menus", function(w)
if i.Visible then
if os.clock() >= q then
af.Reset()
local x = v()
if c.Cancelled then
return false
end
task.wait(0.25)
if not x then
s += 1
q = os.clock()
+ math.min(o * s, p)
else
s = 0
end
end
else
q = 0
s = 0
end
if h.Visible then
local x = false
for y, z in h:GetChildren() do
if not z:IsA"ImageLabel"then
continue
end
local A = z:FindFirstChild"GuiGrid"
local B = z:FindFirstChild"ChancesFrame"
local C = if B then B:FindFirstChild"CountLabel"else nil
if
A
and C
and z.Position.Y.Scale ~= 1
and C:IsA"TextLabel"
and C.Text ~= "0"
then
for D, E in A:GetChildren() do
if E:FindFirstChild"MemoryMatchGuiSlot"then
x = true
if os.clock() >= r then
local F = g()
if not F and not c.Cancelled then
t += 1
r = os.clock()
+ math.min(o * t, p)
break
end
t = 0
return false
end
end
end
end
end
if not x then
r = 0
t = 0
end
else
r = 0
t = 0
end
return true
end)
ac.EnabledTasks.menus = true
return {
Dialog = i,
DoDialog = v,
}
end a.aV=function()local ab=a.cache.aV if not ab then ab={c=aa()}a.cache.aV=ab end return ab.c end end do local function aa()a.g()
local ac = a.M().Items
local ad = a.i()
local ae = ad.Context
local af = a.b()
local ag = af.RunService
local b = af.LocalPlayer
local c = af.WaitWhile
local d = a.m()
local e = a.aq()
local f = a.aO().Pathfind
local g = a.v()
local h = a.aP().Closest
local i = g.Stopped
local j = a.aV()
local k = j.DoDialog
local l = j.Dialog
local m = 500
local n = 100
local o = 6
local p = Vector3.new(-2, 0, 8)
local q = RaycastParams.new()
q.FilterDescendantsInstances = { workspace.Cave }
q.FilterType = Enum.RaycastFilterType.Include
local r
local s
local function t(u, v, w, x)
if v == "Glue Dispenser" or v == "Gummy Mask" or v == "Gummyballer" then
return s(u)
end
if not x and (ad.Root.Position - u).Magnitude > 9 and not r() then
return false
end
local y = ad.Root
if (y.Position - u).Magnitude > 9 then
if not f(u, v, w) then
return false
end
c(function()
return y.AssemblyLinearVelocity.Magnitude > 0.1
end, 2)
if (y.Position - u).Magnitude > 9 then
return false
end
end
return true
end
s = function(u)
local v = ad.Character
local w = ad.Humanoid
local x = ad.Root
if (x.Position - u).Magnitude > m then
local y = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local z = if y then y:FindFirstChild"Platform"else nil
if
not z
or not z:IsA"BasePart"
or not t(z.Position + p, "Gummy Bee Claimer", nil, true)
then
return false
end
local A = workspace:GetServerTimeNow()
local B = d.Cache().PlayerActiveTimes.Gumdrops
local C = if type(B) == "number" then math.clamp(2 - (A - B), 0, 2) else 0
while C > 0 and not i(w) do
C -= ag.Heartbeat:Wait()
end
if not g.WaitUntilLanded(v, w) then
return false
end
g.Jump()
local D = os.clock() + 4
while not ac.GummyBee and os.clock() < D and ag.Heartbeat:Wait() do
if i(w) then
return false
end
end
d.Event.PlayerActivesCommand{
Name = "Gumdrops",
}
if
not c(function()
return not i(w) and (x.Position - u).Magnitude > m
end, 4) or i(w)
then
return false
end
if not g.WaitUntilLanded(v, w) then
return false
end
end
return g.WalkTo(w, x, u, 8, true)
end
r = function()
if (ad.Root.Position - e.GummyBearShop).Magnitude >= m then
return true
end
if table.find(d.Cache().Accessories, "Gummy Mask") then
local u = workspace.NPCs["Gummy Bear"]
if not t(u.Platform.Position, "Gummy Bear", nil, true) then
return false
end
d.Button("NPCs", nil, b, u)
local v = c(function() return not l.Visible end, 4)
if not v then
return false
end
local w = ad.Root
local x = k()
if not x then
return false
end
if
not c(function()
return (w.Position - u.Platform.Position).Magnitude < m
end, 4)
then
return false
end
else
ad.Humanoid.Health = 0
b.CharacterAdded:Wait()
task.wait(1)
end
return not ae.Cancelled
end
local u = 28
local v = {
"Cloud Boost",
"Cloud Boost+",
}
local function w(
x,
y,
z,
A,
B,
C,
D,
E
)
local F = ad.Root
local G = ad.Humanoid
local H = y * y
local I = os.clock()
local J, K = F.Position
local L, M = 0, 0
local N
while true do
if ae.Cancelled or ae.Cancelled2 or z and A and not z[A] then
return false
end
local O = F.Position
local P = if D then x.Position else x
local Q = P.X - O.X
local R = P.Z - O.Z
local S = Q * Q + R * R
local T= if C and z and A then z[A] else nil
if S < H or T and T.Touched then
if E then
local U = workspace:GetServerTimeNow()
for V, W in v do
local X = d.GetBuffInfo(W)
if X and U - X < 1 then
E = nil
break
end
end
if not (K and S > 9) then
K = nil
ag.Heartbeat:Wait()
continue
end
else
if C and A then
if T and not T.Touched then
local U = os.clock()
N = N or U
if U - N < ac.PreciseConfirm.Stay() then
G:Move(if S > 0.25 then Vector3.new(Q, 0, R).Unit else Vector3.zero, false)
ag.PreRender:Wait()
continue
end
ac.PreciseConfirm.Reached(A, U)
end
elseif B and z and A then
z[A] = nil
end
return true
end
end
local U = ae.AvoidMob
if U and U.Parent and h(O, P, U.Position) < u then
return false
end
ae.Arriving = B and S < n or nil
K = true
G:Move(Vector3.new(Q, 0, R).Unit, false)
local V = ag.PreRender:Wait()
if os.clock() - I > 0.2 and (F.Position - J).Magnitude < 0.1 then
L += V
M += 1
if L > 0.1 and M >= o then
return false
end
else
J = F.Position
L, M = 0, 0
end
end
end
return {
Move = t,
GummyLeave = r,
FarmParticle = w,
}
end a.aW=function()local ab=a.cache.aW if not ab then ab={c=aa()}a.cache.aW=ab end return ab.c end end do local function aa()
local ab = 30
local ac = 5
local ad = 12
local ae = 0.02
local af = 0.986
local ag= {
mobs = true,
mondo = true,
sprouts = true,
follow = true,
bosses = true,
snowbear = true,
ants = true,
roboparty = true,
gummy = true,
huntwindy = true,
huntvicious = true,
}
local b= { menus = true, set_field = true, passives = true }
local function c(d)
return math.min(600 * 2 ^ (d - 1), 7200)
end
local function d()
local e= {}
local f
local g = 0
local h, i
local j, k = 0, 0
local l = 0
local m= {}
local n= {}
local o = {}
o.Clear=function()
e = {}
f = nil
h, i = nil, nil
end
o.Skip=function(p, q, r)
n[p] = r + q
end
o.Blocked=function(p, q)
local r = n[p]
return r ~= nil and q < r and not b[p]
end
local function p(q, r)
table.insert(e, q)
if #e > ad then
table.remove(e, 1)
end
if #e < ac then
return nil
end
local function s(t)
local u, v, w = 0, 0, false
local x= {}
local y
for z = #e - t + 1, #e do
local A = e[z]
u += A.Pollen
v += A.Honey
w = w or A.Spent
for B, C in A.Tasks do
x[B] = (x[B] or 0) + C
if not y or x[B] > x[y] then
y = B
end
end
end
return u, v, w, y
end
local t, u, v, w = s(ac)
j = math.max(j * af, t)
k = math.max(k * af, u)
if v or t > j * ae or u > k * ae then
l = 0
return nil
end
if w and ag[w] and not o.Blocked(w, r) then
if #e < ad then
return nil
end
t, u, v = s(ad)
if v or t > j * ae or u > k * ae then
return nil
end
end
e = {}
l += 1
if w and not b[w] and not o.Blocked(w, r) then
local x = (m[w] or 0) + 1
m[w] = x
local y = c(x)
o.Skip(w, y, r)
return { Kind = "skip" , Task = w, Seconds = y }
end
return { Kind = if l < 2 then "reset" else "restart", Task = w, Seconds = 0 }
end
o.Update=function(q, r)
local s = f
if not s or not h or not i then
s = { Pollen = 0, Honey = 0, Spent = false, Tasks = {} }
f = s
g = q
h, i = r.Pollen, r.Honey
end
s.Pollen += math.max(0, r.Pollen - h)
s.Honey += math.max(0, r.Honey - i)
s.Spent = s.Spent or r.Honey < i
h, i = r.Pollen, r.Honey
local t = r.Task
if t then
s.Tasks[t] = (s.Tasks[t] or 0) + 1
end
if q - g < ab then
return nil
end
g = q
f = { Pollen = 0, Honey = 0, Spent = false, Tasks = {} }
return p(s, q)
end
return o
end
return { New = d, SkipSeconds = c }
end a.aX=function()local ab=a.cache.aX if not ab then ab={c=aa()}a.cache.aX=ab end return ab.c end end do local function aa()
local ab = a.aX()
local ac = a.i()
local ad = ac.Context
local ae = a.j().State
local af = a.u()
local ag = a.b()
.LocalPlayer
local b = 2
local c = ab.New()
local function d(e)
local f = ac.Task1
if f and f.Name == e then
ad.Cancelled = true
end
end
local function e(f)	return c.Blocked(f, os.clock())
end
local function f(g)
if not ae.autofarm or not ae.stuck_recovery then
c.Clear()
return
end
local h = ag:FindFirstChild"CoreStats"
if not h then
return
end
local i = ac.Task1
local j = c.Update(os.clock(), {
Task = if i then i.Name else nil,
Pollen = h.Pollen.Value,
Honey = h.Honey.Value,
})
if not j then
return
end
local k = ac.Console
if j.Kind == "skip" and j.Task then
k.Warn(`Nothing earned during "{j.Task}", skipping it for {j.Seconds // 60} minutes`)
d(j.Task)
return
end
k.Warn(`Nothing earned lately, {if j.Kind == "reset" then "resetting" else "restarting the farm loop"}`)
ad.Cancelled = true
ac.Humanoid.Health = 0
if j.Kind == "restart" then
ac.Task1, ac.Task2 = nil, nil
g()
end
end
local function g(h)
af.Add("stall", function()
while ac.Active do
f(h)
task.wait(b)
end
end)
end
return { Start = g, Blocked = e }
end a.aY=function()local ab=a.cache.aY if not ab then ab={c=aa()}a.cache.aY=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().State
local ad = a.i()
local ae = ad.Context
local af = a.t()
local ag = af.EnabledTasks
local b = af.Queue
local c = af.Fallback
local d = a.m()
.IsPlayerFrozen
local e = a.u()
local f = a.aY()
local g = a.f()
local h = a.d()
.NewBreaker()
local i = a.b()
local j = i.LocalPlayer
local k = i.RunService
local l= { menus = true, set_field = true, movetofield = true }
local function m(n)	for o, p in n do
if ae[p] then
return true
end
end
return false
end
local function n()	return ad.Active and ac.autofarm and ad.Humanoid.Health > 0
end
local function o(p, q)
ae.Cancelled = nil
ae.Cancelled2 = nil
ae.Arriving = nil
if q then
ad.Task2 = p
local r = af.Priorities.movetofield
if r and p.Priority > r then
ad.Status = "farm"
end
else
ad.Task1 = p
ad.Task2 = nil
end
local r = getthreadidentity()
local s, t = xpcall(p.FN, function(s)
return debug.traceback(tostring(s), 2)
end, ae)
setthreadidentity(r)
ad.Status = nil
if q then
ad.Task2 = nil
ae.Priority = nil
end
if s then
return t
end
local u = tostring(t)
local v = ad.Notify
if g.Record(`task {p.Name}`, u) and v then
v(`Task Error: {p.Name}`, u, { Type = "error", Persistent = true })
end
local w = if l[p.Name] then nil else h.Fail(p.Name, os.clock())
local x = ad.Console
if w and x then
x.Warn(`"{p.Name}" keeps failing, pausing it for {w // 60} minutes. Settings > Copy Errors`)
end
return nil
end
local function p()
for q, r in c do
if not n() or ae.Cancelled then
return false
end
if
ag[r.Name]
and not h.Paused(r.Name, os.clock())
and not (r.SkipConditions and m(r.SkipConditions))
then
local s = o(r, true)
if not s then
return false
elseif s == "again" then
return true
end
end
end
return true
end
local function q(r)
table.clear(ae)
if r then
for s, t in r do
ae[s] = t
end
end
return p()
end
local function r()
e.Add("farm", function()
while k.Heartbeat:Wait() do
if ad.Humanoid.Health == 0 then
j.CharacterAdded:Wait()
task.wait(1)
continue
end
if n() then
table.clear(ae)
for s, t in b do
if not n() then
break
end
if
ag[t.Name]
and not f.Blocked(t.Name)
and not h.Paused(t.Name, os.clock())
and (t.Name == "menus" or t.Name == "rbc" or not d())
and not (t.SkipConditions and m(t.SkipConditions))
then
local u = o(t, false)
if u == "farm" then p() end
ad.Task1 = nil
if not u or u == "farm" or ae.Cancelled then
break
end
end
end
else
task.wait(0.05)
end
end
end)
end
return {
Farm = q,
Start = r,
}
end a.aZ=function()local ab=a.cache.aZ if not ab then ab={c=aa()}a.cache.aZ=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().Values
local ad = a.M().Items
local ae = a.i()
local af = ae.Context
local ag = a.ap()
local b = ag.State
local c = ag.RetryAt
local d = a.b()
local e = d.RunService.Heartbeat
local f = d.WaitWhile
local g = a.m()
local h = g.PlanterTypes
local i = a.n()
local j = a.aW().Move
local k = a.aZ().Farm
local l= {
Ticket = true,
Sticker = true,
Festive = true,
}
local function m(n)
local o = h[n.Type]
return if o then o.DisplayName else n.Type
end
local function n(o)
return {
AtPercentage = ac[o .. "harvest_at_percentage"] == true,
Percentage = ac[o .. "harvest_at"] ,
AfterTime = ac[o .. "harvest_after_time"] == true,
Hours = ac[o .. "time_to_harvest"] ,
IgnoreSmoking = ac[o .. "ignore_smoking"] == true,
}
end
local function o(p)
return p.Puffshroom or p.BulbPart.PuffshroomSpores.Enabled
end
local function p(q, r)
local s = q.GrowthPercent
if s >= 1 then
return true
end
if r.AtPercentage and s * 100 >= r.Percentage then
return true
end
if r.AfterTime then
local t = h[q.Type]
if t then
local u = s * t.MaxGrowth / 3600
return u >= r.Hours
end
end
return false
end
local function q(r, s)
if s.IgnoreSmoking and o(r) then
return false
end
if l[r.Type] then
return r.GrowthPercent >= 1
end
return true
end
local function r(s)
local t = ad.Field[s]
return t ~= nil
and (
next(t.Token) ~= nil
or next(t.TreatToken) ~= nil
or next(t.BuffToken) ~= nil
or next(t.PriorityToken) ~= nil
or next(t.PriorityTokenLoot) ~= nil
)
end
local function s(t)
if af.Cancelled or os.clock() < (c[t.ActorID] or 0) then
return false
end
local u = m(t)
local v = i.Find(t.Pos)
if not v then
local w = ae.Console
w.Warn("Failed to find field for", u)
c[t.ActorID] = os.clock() + 60
return false
end
local w = ae.Console
w.Status(nil, "Harvesting", u, "in", v)
if not j(t.Pos, u) then
if not af.Cancelled then
c[t.ActorID] = os.clock() + 60
w.Warn("Failed to reach", u, "in", v)
end
return false
end
if t.Active then
t.Collected = true
g.Event.PlanterModelCollect(t.ActorID)
f(function()
return not af.Cancelled and t.Active == true
end, 10)
end
if t.Active then
if not af.Cancelled then
c[t.ActorID] = os.clock() + 60
w.Warn("Failed to harvest", u, "in", v)
end
t.Collected = nil
return false
end
b.LastFields[u] = v
b.UsedAt[v] = os.time()
local x = ag.GetNectar(v)
if x then
b.LastFields[x] = v
end
ag.SaveState()
i.Set(v)
local y= {
Loot = true,
Loot2 = true,
IgnoreFlower = true,
IgnoreMask = true,
IgnoreMats = true,
IgnoreConvert = true,
IgnoreStatus = true,
}
local z = os.clock() + 8
local A
while not af.Cancelled and os.clock() < z do
if r(v) then
A = os.clock()
elseif A and os.clock() - A > 0.5 then
break
end
k(y)
e:Wait()
end
return true
end
return {
GetName = m,
GetConfig = n,
IsSmoking = o,
IsGrown = p,
FullyGrownOnly = l,
CanHarvest = q,
Harvest = s,
}
end a.a_=function()local ab=a.cache.a_ if not ab then ab={c=aa()}a.cache.a_=ab end return ab.c end end do local function aa()
local ab = 45
local ac = 1200
local ad = 24
local function ae(af)
if not af then
return nil
end
local ag = af.LastAt - af.From
local b = af.LastGrowth - af.Growth
return if ag >= ab and b > 0 then b / ag else nil
end
local function af(ag, b, c)
if not ag or b < ag.LastGrowth then
return { From = c, Growth = b, LastAt = c, LastGrowth = b, Started = false }
end
if b > ag.LastGrowth then
if not ag.Started then
return { From = c, Growth = b, LastAt = c, LastGrowth = b, Started = true }
end
ag.LastAt = c
ag.LastGrowth = b
if c - ag.From > ac then
local d = (ag.LastGrowth - ag.Growth) / (c - ag.From)
ag.From = c - ac / 2
ag.Growth = b - d * ac / 2
end
end
return ag
end
local function ag(b, c, d)
return if b >= c then 0 elseif d <= 0 then math.huge else (c - b) / d
end
local function b(c)
local function d(e)
return math.min(e.Hours + e.Coming, ad)
end
local e = {}
for f, g in c do
if g.Growing == 0 or d(g) < g.Minimum then
table.insert(e, g)
end
end
table.sort(e, function(f, g)
local h, i = d(f) < f.Minimum, d(g) < g.Minimum
if h ~= i then
return h
elseif h and f.Priority ~= g.Priority then
return f.Priority < g.Priority
elseif d(f) ~= d(g) then
return d(f) < d(g)
end
return f.Name < g.Name
end)
local f = {}
for g, h in e do
f[g] = h.Name
end
return f
end
local function c(d, e)
local f = table.clone(d)
local g= {}
for h, i in d do
g[i] = h
end
table.sort(f, function(h, i)
local j, k = e[h] or 0, e[i] or 0
if j ~= k then
return j < k
end
return g[h] < g[i]
end)
return f
end
return {
Rate = ae,
Track = af,
Left = ag,
Wanted = b,
Rested = c,
}
end a.a0=function()local ab=a.cache.a0 if not ab then ab={c=aa()}a.cache.a0=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
.WaitWhile
local ad = a.aW().Move
local ae = a.i()
local af = ae.Context
local ag = a.m()
local b = ag.PlanterTypes
local c = a.ap()
.RetryAt
local d = a.n()
local function e()	return not af.Cancelled and #ag.GetPlanters() < 3 and os.clock() >= (c.Plant or 0)
end
local function f(g)
for h, i in ag.GetPlanters() do
if i.Type == g then
return true
end
end
return false
end
local function g(h, i, j)
local k = (workspace.FlowerZones:FindFirstChild(i) )
local l = k.Position
if i == "Coconut Field" then
l += Vector3.new(0, 0, -10)
end
local m = ae.Console
local n = b[h].DisplayName
m.Status(nil, "Planting", n, "in", i, if j then `({j})` else "")
ad(l, i)
if not af.Cancelled and d.Find(ae.Root.Position) == i then
ag.Event.PlayerActivesCommand{
Name = n,
}
ac(function()
return not af.Cancelled and not f(h)
end, 10)
end
if f(h) then
return true
elseif not af.Cancelled then
c.Plant = os.clock() + 60
c[i] = os.clock() + 300
m.Warn("Failed to plant", n, "in", i)
end
return false
end
return {
CanPlant = e,
Plant = g,
}
end a.a1=function()local ab=a.cache.a1 if not ab then ab={c=aa()}a.cache.a1=ab end return ab.c end end do local function aa()a.g()
local ac= {
Gumdrops = {
{ Planter = "Candy", Fields = { "Blue Flower Field", "Strawberry Field", "Pineapple Patch" } },
{ Planter = "Plenty" },
{ Planter = "Candy" },
{ Fields = { "Stump Field" } },
},
Blueberry = {
{ Fields = { "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest" } },
},
Strawberry = {
{ Fields = { "Mushroom Field", "Strawberry Field", "Rose Field", "Pepper Patch" } },
},
Pineapple = {
{ Fields = { "Pineapple Patch" } },
},
SunflowerSeed = {
{ Planter = "Tacky" },
{ Fields = { "Sunflower Field" } },
},
Honeysuckle = {
{ Planter = "Blue Clay" },
{ Fields = { "Sunflower Field", "Blue Flower Field", "Rose Field" } },
},
Stinger = {
{ Planter = "Heat-Treated", Fields = { "Cactus Field" } },
{ Fields = { "Cactus Field", "Rose Field" } },
},
Whirligig = {
{ Fields = { "Pine Tree Forest" } },
},
["Micro-Converter"] = {
{ Planter = "Plenty" },
{ Planter = "Blue Clay", Fields = { "Spider Field" } },
},
JellyBeans = {
{ Planter = "Plenty" },
{ Planter = "Petal" },
{ Planter = "Candy" },
},
BlueExtract = {
{ Planter = "Hydroponic" },
},
RedExtract = {
{ Planter = "Heat-Treated" },
{ Planter = "Red Clay" },
},
Glue = {
{ Planter = "Candy", Fields = { "Stump Field" } },
},
Oil = {
{ Planter = "Hydroponic", Fields = { "Sunflower Field" } },
{ Planter = "Hydroponic" },
{ Fields = { "Sunflower Field" } },
},
Enzymes = {
{ Planter = "Heat-Treated", Fields = { "Pineapple Patch" } },
{ Planter = "Heat-Treated" },
{ Fields = { "Pineapple Patch" } },
},
Neonberry = {
{ Planter = "Plenty" },
{ Planter = "Pesticide" },
},
}
return ac
end a.a2=function()local ab=a.cache.a2 if not ab then ab={c=aa()}a.cache.a2=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().State
local ad = a.n()
local ae = a.m()
local af = ae.PlanterTypes
local ag = ae.GetPlanters
local b = a.ap()
local c = a.a_()
local d = a.a1()
local e = a.a2()
local f = a.ao()
local function g(h, i)
local j = ad.Find(h.Pos)
if i.Type == "Planter Items" then
local k = if i.Item then e[i.Item] else nil
if k then
for l, m in k do
if
(not m.Planter or m.Planter == h.Type)
and (not m.Fields or j and table.find(m.Fields, j))
then
return true
end
end
end
elseif i.Type == "Planter Tokens" then
local k = i.Planter
local l = af[h.Type]
local m = not i.Field or i.Field == j
local n = not k or k == "Planter" or l ~= nil and l.DisplayName == k
return m and n
elseif i.Type == "Planter Nectar" then
return j ~= nil and b.GetNectar(j) == i.NectarType
end
return false
end
local function h(i)
return i.GrowthPercent >= 1
and not (ac.quest_planters_ignore_smoking and c.IsSmoking(i))
end
local function i(j, k)
return g(j, k)
or k.Type == "Planter Tokens" and h(j)
end
local function j(k, l)
for m, n in l do
if i(k, n) then
return true
end
end
return false
end
local function k(l)
for m, n in l do
for o, p in ag() do
if h(p) and i(p, n) and c.Harvest(p) then
return true
end
end
end
return false
end
local function l(m, n)
local o = e[m]
if not o then
return nil, nil
end
for p, q in o do
local r = q.Planter
local s = q.Fields or ad.AllFields
local t = if r then { [r] = n[r] } else n
local u, v = b.FindBest(t, s)
if u then
return u, v
end
end
return nil, nil
end
local function m(
n,
o
)
local p, q = n.NectarType, n.Progress
local r = if p then f[p] else nil
if not p or not q or not r then
return nil, nil
end
local s = q[3] - q[2]
for t, u in ag() do
local v = af[u.Type]
if v and g(u, n) then
local w = v.NectarMultipliers[p] or 1
s -= v.MaxGrowth * w
end
end
if s <= 0 then
return nil, nil
end
return b.FindBest(o, r, p)
end
local function n(
o,
p
)
local q, r
local s
if o.Type == "Planter Items" and o.Item then
s = o.Item
q, r = l(o.Item, b.GetAvailable(p))
elseif o.Type == "Planter Tokens" then
local t = p
local u = o.Planter
if u and u ~= "Planter" then
t = { [u ] = p[u] }
end
local v = b.GetAvailable(t)
local w = if o.Field then { o.Field } else ad.AllFields
s = "Tokens"
q, r = b.FindBest(v, w)
elseif o.Type == "Planter Nectar" and o.NectarType then
s = o.NectarType
q, r = m(o, b.GetAvailable(p))
end
return q, r, s
end
local function o(p)
for q, r in p do
for s = 1, if r.Type == "Planter Nectar" then 3 else 1 do
if not d.CanPlant() then
return true
end
local t, u, v = n(r, ac.quest_allowed_planters)
if not t or not u then
break
end
if not d.Plant(t, u, `{r.Title}: {v}`) then
return false
end
end
end
return true
end
return {
IsForQuests = j,
Harvest = k,
Plant = o,
}
end a.a3=function()local ab=a.cache.a3 if not ab then ab={c=aa()}a.cache.a3=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.n()
local ae = a.j()
local af = ae.State
local ag = ae.Values
local b = a.ap()
local c = a.a_()
local d = a.a0()
local e = a.aS()
local f = a.a3()
local g= {}
local function h()
local i = os.clock()
local j= {}
for k, l in ac.GetPlanters() do
j[l.ActorID] = true
g[l.ActorID] = d.Track(g[l.ActorID], l.GrowthPercent, i)
end
for k in g do
if not j[k] then
g[k] = nil
end
end
end
local function i(j)
local k = af.planters_method
if not af.planters_enabled then
return nil
elseif k == "Nectar" then
return c.GetConfig"planters_nectar_"
elseif k == "Cycles" then
local l = b.State.Cycle
return if l then c.GetConfig(`planters_cycles_cycle{l}_`) else nil
end
local l = c.GetName(j)
for m = 1, 3 do
local n = `planters_manual_planter{m}_`
if ag[n .. "harvest"] and ag[n .. "planter"] == l then
return c.GetConfig(n)
end
end
return nil
end
local function j(k, l)
if
c.FullyGrownOnly[k.Type]
or af.quest_enabled
and af.quest_planters
and f.IsForQuests(k, e.State.Planters)
then
return 1
end
local m = i(k)
local n = 1
if m then
if m.AtPercentage then
n = math.min(n, m.Percentage / 100)
end
if m.AfterTime and af.planters_method ~= "Cycles" then
n = math.min(n, m.Hours * 3600 / l.MaxGrowth)
end
end
return n
end
local function k(l)
local m = ad.Find(l.Pos)
local n = ac.PlanterTypes[l.Type]
local o = l.GrowthPercent
local p = d.Rate(g[l.ActorID])
local q = math.huge
if n then
local r = p or b.GrowthMultiplier(n, m or "") / n.MaxGrowth
q = d.Left(o, j(l, n), r)
end
local r = i(l)
local s = b.State.CycleStarted
if af.planters_method == "Cycles" and r and r.AfterTime and s then
q = math.min(q, math.max(r.Hours * 3600 - (os.time() - s), 0))
end
return {
ID = l.ActorID,
Name = c.GetName(l),
Field = m or "Unknown Field",
Nectar = if m then b.GetNectar(m) else nil,
Growth = o,
Smoking = c.IsSmoking(l),
Left = q,
Measured = p ~= nil,
}
end
local function l()
local m = {}
for n, o in ac.GetPlanters() do
m[n] = k(o)
end
return m
end
return {
Sample = h,
List = l,
}
end a.a4=function()local ab=a.cache.a4 if not ab then ab={c=aa()}a.cache.a4=ab end return ab.c end end do local function aa()a.g()
local ac = a.ad().FormatTime
return function(ad)
local ae = string.format("%.1f", math.floor(ad.Growth * 1000) / 10)
local af = if ad.Left <= 0
then "ready"
elseif ad.Left == math.huge then "not growing"
else `{if ad.Measured then "" else "about "}{ac(ad.Left)} left`
return `{ad.Name}: {ae}%, {af} ({ad.Field})`
end
end a.a5=function()local ab=a.cache.a5 if not ab then ab={c=aa()}a.cache.a5=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j().State
local ad = a.u()
local ae = a.b()
local af = ae.HttpService
local ag = ae.LocalPlayer
local b = a.ak()
local c = a.al()
local d = a.am().GetUrl
local e = a.ad()
local f = request or http_request
local g = a.an()
local h = a.ah()
local i = a.m()
local j = a.a4()
local k = a.a5()
local l = os.clock()
local m = {
"Ticket",
"RoyalJelly",
"StarJelly",
"Gumdrops",
"Stinger",
"Enzymes",
"Oil",
"Glue",
"TropicalDrink",
"RedExtract",
"BlueExtract",
"Micro-Converter",
"MagicBean",
"FieldDice",
"SmoothDice",
"LoadedDice",
"CloudVial",
"Neonberry",
"Bitterberry",
"JellyBeans",
"Cog",
"RoboPass",
"AntPass",
"Snowflake",
"GingerbreadBear",
"Slot-Swapper",
}
local n = -math.huge
local function o(p, q, r)
local s = ab.Notify
if s then
s(p, q, { Type = if r then "success" else "error" })
end
end
local function p(q, r)
local s = if q then q:FindFirstChild(r) else nil
if s and (s:IsA"NumberValue"or s:IsA"IntValue") then
local t = s.Value
if t == t and math.abs(t) < math.huge then
return e.FormatNum(t)
end
end
return nil
end
local function q()
if not ac.webhook_quest_done then
return nil
end
local r, s = pcall(function()
return table.clone(i.Cache().Quests.Completed)
end)
return if r then s else nil
end
local function r(s)
local t= {}
local function u(v, w, x)
if w and w ~= "" then
table.insert(t, { name = v, value = w, inline = not x })
end
end
u("Server Uptime", g.Server)
u("Session Honey", g.Gain)
u("Honey per Hour", g.Rate)
u("Honey Last Hour", g.Hour)
if ac.webhook_balloon then
local v, w = pcall(function()
local v = i.Cache().HiveBalloon
return if v then v.Pollen else 0
end)
if v and type(w) == "number" and w >= 0 and w < math.huge then
u("Hive Balloon Pollen", e.FormatNum(w))
end
end
if ac.webhook_nectars then
local v = {}
local w = workspace:GetServerTimeNow()
for x, y in { "Comforting", "Invigorating", "Motivating", "Refreshing", "Satisfying" } do
local z, A = pcall(i.GetBuffTile, y .. " Nectar")
if z and A and type(A.TimerStart) == "number" and type(A.TimerDur) == "number" then
local B = A.TimerStart + A.TimerDur - w
if B > 0 and B < math.huge then
table.insert(v, y .. ": " .. e.FormatTime(B))
end
end
end
u("Active Nectars", table.concat(v, "\n"), true)
end
if ac.webhook_planters then
local v, w = pcall(j.List)
local x= {}
for y, z in if v then w else {} do
x[y] = k(z)
end
u("Planters", c.Lines(x), true)
end
if ac.webhook_items then
local v, w = pcall(function()
local v = i.Cache().Eggs
local w= {}
for x, y in m do
local z = v[y] or 0
local A = i.EggTypes[y]
if z > 0 and A then
table.insert(w, `{A.DisplayName}: {e.FormatNum(z)}`)
end
end
return w
end)
u("Items", if v then c.Lines(w) else nil, true)
end
if ac.webhook_drives then
local v, w = pcall(function()
local v = i.Cache().Eggs
local w= {}
for x, y in { "Red", "Blue", "White", "Glitched" } do
local z = v[`{y}Drive`] or 0
if z > 0 then
table.insert(w, `{y}: {z}`)
end
end
return w
end)
u("Drives", if v then c.Lines(w) else nil)
end
if ac.webhook_stickers then
local v, w = pcall(function()
local v = ((i.Cache() )).Stickers
return `{#v.Book} in the book, {#v.Inbox} in the inbox`
end)
u("Stickers", if v then w else nil)
end
if ac.webhook_beequips then
local v, w = pcall(function()
local v = ((i.Cache() )).Beequips
return `{#v.Case} in the case, {#v.Storage} in storage`
end)
u("Beequips", if v then w else nil)
end
if ac.webhook_dappershop then
local v= {}
for w, x in h.Offers() do
v[w] = x.Beequip
end
u("Dapper Bear Sells", c.Lines(v), true)
end
if ac.webhook_console then
local v = ab.Log
u("Console", c.Lines(table.move(v, math.max(#v - 9, 1), #v, 1, {})), true)
end
u("Quests Completed", s, true)
return t
end
local function s(t, u)
local v = ag:FindFirstChild"CoreStats"
local w = c.Build{
Player = ag.Name,
Extra = r(u),
Uptime = g.Uptime or e.FormatTime(os.clock() - l),
Honey = p(v, "Honey"),
Pollen = p(v, "Pollen"),
Capacity = p(v, "Capacity"),
Field = ab.FieldName,
Timestamp = DateTime.now():ToIsoDate(),
Icon = d"icon.png",
Test = t,
}
return b.Send(f, ac.webhook_url, af:JSONEncode(w))
end
local function t()
ad.Cancel"webhook"
if not ab.Active or not ab.Notify or not ac.webhook then
return
end
if not b.ValidateUrl(ac.webhook_url) then
o("Webhook", "Enter a valid Discord webhook URL.", false)
return
end
ad.Add("webhook", function()
local u = 0
local v = q()
while ab.Active and ac.webhook do
local w = math.clamp(ac.webhook_interval, 1, 60)
task.wait(w * 60)
if not ab.Active or not ac.webhook then
break
end
local x = q()
local y, z = s(false, c.Completed(v, x))
if y then
v = x or v
u = 0
else
u += 1
local A = ab.Console
if A then
A.Warn("Webhook:", z)
end
if u >= 3 then
o("Webhook paused", "Three requests failed. Check the URL and re-enable the webhook.", false)
return
end
end
end
end)
end
local function u()
if not ab.Active or not ab.Notify or ad.Get"webhook_test"then
return
end
local v = os.clock()
if v - n < 5 then
o("Webhook", "Please wait before sending another test.", false)
return
end
n = v
ad.Add("webhook_test", function()
local w, x = s(true, nil)
if ab.Active then
o("Webhook test", if w then "Test message sent." else x or "Webhook request failed.", w)
end
end)
end
local function v(w)
if not ac.webhook_disconnect or not b.ValidateUrl(ac.webhook_url) then
return
end
local x =
c.Disconnected(ag.Name, w, ac.webhook_disconnect_id, DateTime.now():ToIsoDate())
task.spawn(b.Send, f, ac.webhook_url, af:JSONEncode(x))
end
return {
Disconnected = v,
Refresh = t,
Test = u,
}
end a.a6=function()local ab=a.cache.a6 if not ab then ab={c=aa()}a.cache.a6=ab end return ab.c end end do local function aa()
local ab = a.j().OnChange
local ac = a.a6()
ab("webhook", ac.Refresh)
ab("webhook_url", ac.Refresh)
ab("webhook_interval", ac.Refresh)
ab("webhook_quest_done", ac.Refresh)
ab("webhook_test", ac.Test)
return ac.Refresh
end a.a7=function()local ab=a.cache.a7 if not ab then ab={c=aa()}a.cache.a7=ab end return ab.c end end do local function aa()
local ab = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
local ac = "rbxassetid://10734950309"
local ad = "rbxassetid://10709812485"
local ae = Color3.fromRGB(125, 5, 0)
local af = ae
local ag = Color3.fromRGB(21, 22, 23)
local b = Color3.fromRGB(27, 27, 29)
local c = Color3.fromRGB(30, 30, 30)
local d = Color3.fromRGB(33, 33, 33)
local e = Color3.fromRGB(42, 42, 42)
local f = Color3.fromRGB(52, 53, 56)
local g = Color3.fromRGB(65, 67, 71)
local function h(i, j)
local k = Instance.new"UICorner"
k.CornerRadius = UDim.new(0, j)
k.Parent = i
return k
end
local function i(j, k)
local l = Instance.new"UIListLayout"
l.SortOrder = Enum.SortOrder.LayoutOrder
l.Padding = UDim.new(0, k)
l.Parent = j
return l
end
local function j(k, l)
local m = Instance.new"UIPadding"
if l.Top then    m.PaddingTop = UDim.new(0, l.Top) end
if l.Bottom then m.PaddingBottom = UDim.new(0, l.Bottom) end
if l.Left then   m.PaddingLeft = UDim.new(0, l.Left) end
if l.Right then  m.PaddingRight = UDim.new(0, l.Right) end
m.Parent = k
return m
end
local function k(l, m)
return UDim2.fromOffset(
math.max(8, (l.X - m.X) / 2),
math.max(8, (l.Y - m.Y) / 2)
)
end
local l
= setmetatable({}, { __mode = "k" })
local function m(n)
n.BackgroundColor3 = ae
l[n] = true
n.Destroying:Once(function()
l[n] = nil
end)
end
local function n(o)
if o ~= ae then
ae = o
for p in l do
p.BackgroundColor3 = o
end
end
end
return {
Indicator = ab,
SettingsIcon = ac,
IndentIcon = ad,
OriginalColor = af,
BackgroundColor = ag,
ModalBackgroundColor = b,
TabsBackColor = c,
ModalTabsBackColor = d,
FolderColor = e,
ObjectColor = f,
ObjectLightColor = g,
MainColor = function()
return ae
end,
SetMainColor = n,
BindMainColor = m,
AddCorner = h,
AddListLayout = i,
AddPadding = j,
CenteredPosition = k,
Tween08 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween10 = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween12 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween16 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
LayoutTween = TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
}
end a.a8=function()local ab=a.cache.a8 if not ab then ab={c=aa()}a.cache.a8=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.b()
local ad = ac.LocalPlayer
local ae = ac.ReplicatedStorage
local function af(ag)
return ag
end
local ag= {
{
Name = "getconnections",
Feature = "buttons, menus, token tracking",
Run = function()
return getconnections
end,
},
{
Name = "hookfunction",
Feature = "tokens, Precise, flames, marks, blooms",
Run = function()
return hookfunction
end,
},
{
Name = "restorefunction",
Feature = "turning options off again",
Run = function()
return restorefunction
end,
},
{
Name = "isfunctionhooked",
Feature = "marks, anti lag",
Run = function()
return isfunctionhooked
end,
},
{
Name = "newcclosure",
Feature = "tokens, marks",
Run = function()
return newcclosure
end,
},
{
Name = "setthreadidentity",
Feature = "everything that talks to the game",
Run = function()
return setthreadidentity
end,
},
{
Name = "getsenv or getrenv",
Feature = "everything that talks to the game",
Run = function()
return getrenv()
end,
},
{
Name = "setfenv",
Feature = "everything that talks to the game",
Run = function()
return setfenv
end,
},
{
Name = "debug.getupvalues",
Feature = "everything that talks to the game",
Run = function()
local ag = { 1 }
local function b()
return ag
end
return ((debug.getupvalues(b) ))[1] == ag
end,
},
{
Name = "debug.info",
Feature = "everything that talks to the game",
Run = function()
return debug.info(af, "s")
end,
},
{
Name = "writefile",
Feature = "saving settings",
Run = function()
return writefile and readfile and isfile
end,
},
{
Name = "request",
Feature = "webhook",
Run = function()
return request or http_request
end,
},
{
Name = "setclipboard",
Feature = "Copy Errors",
Run = function()
return setclipboard
end,
},
{
Name = "queue_on_teleport",
Feature = "starting again after Auto Rejoin",
Run = function()
return queue_on_teleport
end,
},
{
Name = "player stats",
Feature = "everything",
Run = function()
return ab.Cache().Eggs
end,
},
{
Name = "hive",
Feature = "Hive Helper, Hive Combos",
Run = function()
return ((ab.Cache() )).Honeycomb
end,
},
{
Name = "quests",
Feature = "Auto Quest",
Run = function()
return (next(ab.QuestData))
end,
},
{
Name = "planters",
Feature = "Auto Planters",
Run = function()
return ab.GetPlanters()
end,
},
{
Name = "planter types",
Feature = "Auto Planters",
Run = function()
return ab.PlanterTypes.Plastic
end,
},
{
Name = "items",
Feature = "quests, combos",
Run = function()
return ab.EggTypes.Treat
end,
},
{
Name = "mob timers",
Feature = "Auto Mobs, timers",
Run = function()
return ab.MobTimeLeft"Rhino Bush"
end,
},
{
Name = "monsters",
Feature = "mobs, bosses",
Run = function()
return workspace:FindFirstChild"Monsters"
end,
},
{
Name = "flower zones",
Feature = "every field",
Run = function()
return workspace:FindFirstChild"FlowerZones"
end,
},
{
Name = "particles",
Feature = "tokens, Vicious Bee, Guiding Star",
Run = function()
return workspace:FindFirstChild"Particles"
end,
},
{
Name = "toys",
Feature = "boosters, dispensers",
Run = function()
return workspace:FindFirstChild"Toys"
end,
},
{
Name = "game menus",
Feature = "quests, RBC",
Run = function()
return ad.PlayerGui:FindFirstChild"ScreenGui"
end,
},
{
Name = "SlotSwapper",
Feature = "Auto Combo",
Run = function()
return ae:FindFirstChild"SlotSwapper"
end,
},
{
Name = "HiveCombos",
Feature = "Hive Combos",
Run = function()
return ae:FindFirstChild"HiveCombos"
end,
},
{
Name = "Runes",
Feature = "Runes",
Run = function()
return ae.Activatables:FindFirstChild"Runes"
end,
},
}
return function()
local b= {}
local c = 0
for d, e in ag do
local f, g = pcall(e.Run)
local h = f and g ~= nil and g ~= false
if not h then
c += 1
end
b[d] = {
Name = e.Name,
Feature = e.Feature,
OK = h,
Error = if f then nil else tostring(g),
}
end
return b, c
end
end a.a9=function()local ab=a.cache.a9 if not ab then ab={c=aa()}a.cache.a9=ab end return ab.c end end do local function aa()
local ab
= {}
return ab
end a.ba=function()local ab=a.cache.ba if not ab then ab={c=aa()}a.cache.ba=ab end return ab.c end end do local function aa()
local ab = a.j().State
local ac = a.ba()
local ad = a.u()
local ae = a.n().FieldNames
local af = a.am()
local ag = af.Req
local b = af.GetUrl
local c = a.i()
local d = c.Context
local e = a.b()
local f = e.Players
local g = e.LocalPlayer
local h = e.HttpService
local i
local j
local k
local function l()
if not k then return end
local m = ab.follow
local n = if m ~= "None" then f:FindFirstChild(m) else nil
local o = h:JSONEncode{
type = "follow",
data = if m ~= "None" and n and n:IsA"Player"then n.UserId else nil,
}
k:Send(o)
end
local m = { 15, 30, 60, 120, 300 }
local function n()
local o = os.clock()
local p, q = pcall(WebSocket.connect, b(tostring(g.UserId), "websocket"))
if not c.Active then
return true
end
local r = c.Console
if p then
r.Log("Connected to websocket in", math.floor((os.clock() - o) * 100) / 100, "seconds")
k = q
else
r.Error("Failed to connect to websocket:", q)
return false
end
k.OnMessage:Connect(function(s)
if not c.Active then return end
local t = string.sub(s, 1, 1)
if t == "{" then
local u, v = pcall(h.JSONDecode, h, s)
if not u or not v.type then
return
end
if v.type == "farm_field" then
ac.Following = true
local w = c.Task1
if w and w.Name == "set_field" then
d.Cancelled = true
end
if ae[v.field] and not ab.follow_fields_bl[v.field] then
ac.Field = v.field
end
elseif v.type == "follow_stop" then
ac.Following = nil
elseif v.type == "followed" then
ac.Followed = v.value
elseif v.type == "planter_times" then
end
if k then
k:Send(h:JSONEncode{
_id = v._id,
type = "ack",
})
end
elseif t == "g" then
local u = h:JSONEncode{
username = "Atlas BSS",
avatar_url = b"icon.png",
embeds = {
{
author = {
name = `{if string.sub(s, 2, 2) == "t" then "Webhook Test" else "Atlas BSS"} - {identifyexecutor()}`,
icon_url = b"icon.png",
},
image = {
url = "attachment://image.png",
},
},
},
}
local v = '--boundary\nContent-Disposition: form-data; name="payload_json"\n\n'
.. u
.. "\n"
.. '--boundary\nContent-Disposition: form-data; name="file[0]"; filename="image.png"\n'
.. "Content-Type: image/png\n\n"
.. string.sub(s, 3)
.. "\n--boundary--"
ag({
Method = "POST",
Url = ab.webhook_graph_url,
Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
Body = v,
}, "Failed to send graph:")
end
end)
k.OnClose:Connect(function()
k = nil
if not c.Active then return end
r.Warn"Connection to websocket closed"
ac.Field = nil
ac.Following = nil
ac.Followed = nil
local s = c.Task1
if s and s.Name == "set_field" then
d.Cancelled = true
end
if i then
i = nil
return
end
ad.Add("websocket", function()
task.wait(15)
j()
end)
end)
l()
return true
end
j = function()
local o = 0
while c.Active and not n() do
o += 1
task.wait(m[math.min(o, #m)])
end
end
local function o()
if k then
i = true
k:Close()
k = nil
end
end
local function p()
ad.Cancel"websocket"
o()
if ab.enable_websocket then
ad.Add("websocket", j)
end
end
return {
Close = o,
Connect = p,
Follow = l,
}
end a.bb=function()local ab=a.cache.bb if not ab then ab={c=aa()}a.cache.bb=ab end return ab.c end end do local function aa()
local ab = a.U()
a.g()
local ad = a.j().State
local ae = a.i()
local af = ae.Context
local ag = a.m()
local b = ag.LocalAnimation
local c = ag.Events
local d = a.M()
local e = d.List
local f = d.Items
local g = ab(c.FlyingEntityMove.OnClientEvent)
local h = ab(c.FlyingEntityMoveToPart.OnClientEvent)
local i = ab(c.FlyingEntityCreate.OnClientEvent)
local j = ab(c.FlyingEntityDestroy.OnClientEvent)
local k = f.RbcMobsIdToBucket
local l = f.GoldCog
local m = f.Cog
local n = f.CogTurret
local o = f.Mech
local p = f.MegaMech
local q = f.PartyCog
local r = f.PartyCogTurret
local s = f.PartyMech
local t = f.PartyMegaMech
local function u(v, ...)
local w = ag.FlyingEntitiesByID[v]
if w then
local x = w.TypeName
if x ~= "Bee" or not ad.hide_bees then
(w ):MoveTo(...)
end
if (x == "Cogmower" or x == "Cogturret") and ae.Status == "farm" then
local y = ae.Task1
if y and y.Name == "rbc" then
af.Cancelled2 = true
end
end
end
end
local function v(
w,
x,
y,
z,
A,
...
)
local B = ag.FlyingEntitiesByID[w]
if B then
local C = B.TypeName
if C ~= "Bee" or not ad.hide_bees then
(B ):MoveToPart(x, y, A, z, ...)
end
if (C == "Cogmower" or C == "Cogturret") and ae.Status == "farm" then
local D = ae.Task1
if D and D.Name == "rbc" then
af.Cancelled2 = true
end
end
end
end
local function w(x, y, z, A)
local B = ag.CreateLocalFlyingEntity(x, y, z, A)
local C = A.TypeName
if C ~= "Bee" then
local D = A.ClientParams
local E = (
C == "Cogmower" and (D and (D.Gold and l or (D.Party and q)) or m)
or C == "Cogturret" and (D and (D.Party and r) or n)
or C == "Mechsquito" and (D and (D.Party and s or o) or o)
or C == "Mega Mechsquito" and (D and (D.Party and t or p) or p)
)
if E then
E[x] = B
k[x] = E
end
end
end
local function x(y)
local z = ag.FlyingEntitiesByID[y]
if z then
if z.TypeName ~= "Bee" then
local A = k[y]
if A then
A[y] = nil
k[y] = nil
end
end
(z ):Destroy()
end
end
local y, z = {}, {
"LocalCogmowers",
"LocalCogturrets",
"LocalMechsquitos",
"LocalMegaMechsquitos",
}
for A, B in z do
local C = (require )((b )[B])
y[B] = debug.getupvalue(C.Init, 1)
end
local function A()
for B, C in y do
for D, E in C do
local F = E.Model.Name
local G = string.find(F, "Party")
local H = string.find(F, "Gold")
local I = (
string.find(F, "Cogmower") and (H and l or (G and q) or m)
or string.find(F, "Cogturret") and (G and r or n)
or string.find(F, "Mechsquito") and (G and s or o)
or string.find(F, "Mega Mechsquito") and (G and t or p)
)
if I then
local J = E.Entity.ID
I[J] = E
k[J] = I
end
end
end
end
return function(B)
if g and h and i and j then
local C = isfunctionhooked(g)
if not B then
if C then
for D, E in { g, h, i, j } do
restorefunction(E)
e[E] = nil
end
end
table.clear(k)
table.clear(l)
table.clear(m)
table.clear(n)
table.clear(o)
table.clear(p)
table.clear(q)
table.clear(r)
table.clear(s)
table.clear(t)
elseif not C then
A()
hookfunction(g, newcclosure(u))
e[g] = true
hookfunction(h, newcclosure(v))
e[h] = true
hookfunction(i, newcclosure(w))
e[i] = true
hookfunction(j, newcclosure(x))
e[j] = true
end
end
end
end a.bc=function()local ab=a.cache.bc if not ab then ab={c=aa()}a.cache.bc=ab end return ab.c end end do local function aa()
return "https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/script.lua"
end a.bd=function()local ab=a.cache.bd if not ab then ab={c=aa()}a.cache.bd=ab end return ab.c end end do local function aa()
local function ab(ac)
local ad, ae, af, ag = string.match(ac, "v(%d+)%.(%d+)%.(%d+)%-plus%.(%d+)")
if not ad then
return nil
end
local b = {}
for c, d in { ad, ae, af, ag } do
b[c] = tonumber(d) or 0
end
return b
end
local function ac(ad, ae)
local af, ag = ab(ad), ab(ae)
if not af or not ag then
return false
end
for b = 1, 4 do
if af[b] ~= ag[b] then
return af[b] > ag[b]
end
end
return false
end
local function ad(ae)
return string.match(ae, "v[%d%.]+%-plus%.%d+") or "unknown version"
end
return { Newer = ac, Name = ad }
end a.be=function()local ab=a.cache.be if not ab then ab={c=aa()}a.cache.be=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.e()
local ad = a.bd()
local ae = a.be()
local af = a.f()
local ag = string.gsub(ad, "script%.lua$", "version.txt")
local b
local c = false
local function d(e)
local f, g = pcall(function()
return (game ):HttpGet(e)
end)
return if f and type(g) == "string" then g else nil
end
local function e(f)
local g = ab.Notify
local h = d(ag)
if not g then
return
elseif not h then
if f then
g("Updates", "GitHub did not answer", { Type = "warning" })
end
elseif ae.Newer(h, ac) then
if f or b ~= h then
b = h
g(
"Update",
`{ae.Name(h)} is out, you have {ae.Name(ac)}. Settings > Update Now`,
{ Type = "info", Duration = 20 }
)
end
elseif f then
g("Updates", `{ae.Name(ac)} is the newest`, { Type = "success" })
end
end
local function f()
local g = ab.Notify
if c then
return
end
c = true
g("Update", "Downloading", { Type = "info" })
local h = d(ad)
local i, j
if h and string.find(h, "Atlas BSS Plus", 1, true) then
i, j = loadstring(h)
else
i, j = nil, "the download failed"
end
c = false
if not i then
af.Record("update", tostring(j))
g("Update", `Not updated: {j}`, { Type = "error", Duration = 10 })
return
end
task.spawn(i)
end
return { Check = e, UpdateNow = f }
end a.bf=function()local ab=a.cache.bf if not ab then ab={c=aa()}a.cache.bf=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j()
local ad = a.f()
local ae = a.a9()
local af = a.an()
local ag = a.r()
local b = a.M().Items
local c = "atlas/_report.txt"
local function d()
local e = {}
for f, g in ac.Defaults do
local h = ac.Values[f]
if type(g) == "boolean" and type(h) == "boolean" and h ~= g then
table.insert(e, if h then f else `not {f}`)
end
end
table.sort(e)
return if #e > 0 then table.concat(e, ", ") else "all as they came"
end
local function e()
local f = {}
for g, h in (ae()) do
if not h.OK then
table.insert(f, `{h.Name} ({h.Feature}): {h.Error or "missing"}`)
end
end
return if #f > 0 then table.concat(f, "\n") else "nothing"
end
local function f()
local g, h = pcall(ag.Read)
local i = `{ab.StatusText or "nothing"}, field {tostring(ab.FieldName)}, {ab.Bees or 0} bees`
return ad.Clean(table.concat({
ad.Text(),
"\n== Now",
`{i}, {if g then h.Color else "unknown"} hive`,
`uptime {af.Uptime or "?"}, {af.Rate or "?"} honey per hour`,
`Precise targets stay {b.PreciseSeconds or "?"} s, {math.floor(b.PreciseConfirm.Sure() * 100)}% confirmed at the first try`,
"\n== Missing",
e(),
"\n== Changed options",
d(),
"\n== Console",
table.concat(ab.Log, "\n"),
}, "\n"))
end
local function g()
local h = f()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(c, h)
end)
local i = pcall(setclipboard, h)
local j = ab.Notify
j(
"Report",
if i then "Copied, paste it where you ask for help" else `Your executor can't copy. It is in {c}`,
{ Type = if i then "success" else "warning", Duration = 8 }
)
end
return { Text = f, Copy = g }
end a.bg=function()local ab=a.cache.bg if not ab then ab={c=aa()}a.cache.bg=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j().State
local ad = a.m()
local ae = 1.5
local af = 100
local ag= {}
local b = false
local function c()
local d = ab.Notify
if b then
return
end
local e = {}
for f in string.gmatch(tostring(ac.promo_codes), "[^%s,;]+") do
if #f <= af and not ag[f] then
ag[f] = true
table.insert(e, f)
end
end
if #e == 0 then
d("Codes", "Every code in the box was tried already", { Type = "info" })
return
end
b = true
d("Codes", `Trying {#e} codes, the game says which ones worked`, { Type = "info" })
task.spawn(function()
for f, g in e do
pcall(function()
ad.Event.PromoCodeEvent(g)
end)
task.wait(ae)
end
b = false
end)
end
return { Redeem = c }
end a.bh=function()local ab=a.cache.bh if not ab then ab={c=aa()}a.cache.bh=ab end return ab.c end end do local function aa()
local ab = a.a8()
local ac = a.j()
local ad = ac.OnChange
local ae = a.i()
local af = a.f()
local ag = a.a9()
local b = a.h()
local c = a.M().List
local d = a.b()
local e = d.Players
local f = d.LocalPlayer
local g = d.RunService
local h = d.Lighting
local i = a.m()
local j = a.bb()
local k = a.bc()
ad("enable_websocket", j.Connect)
ad("errors_copy", function()
local l = ae.Notify
if af.Count() == 0 then
l("Errors", "Nothing went wrong so far", { Type = "success" })
return
end
af.Save()
local m = pcall(setclipboard, af.Text())
l(
"Errors",
if m
then "Copied, paste them where you ask for help"
else `Your executor can't copy. They are in {af.Path}`,
{ Type = if m then "success" else "warning", Duration = 8 }
)
end)
local l = a.bf()
ad("update_ask", function()
l.Check(true)
end)
ad("update_now", l.UpdateNow)
ad("report_copy", a.bg().Copy)
ad("codes_redeem", a.bh().Redeem)
ad("self_check", function()
local m, n = ag()
local o = ae.Console
for p, q in m do
if q.OK then
o.Log("OK", q.Name)
else
o.Warn("MISSING", `{q.Name}: {q.Feature}`)
af.Record(`check {q.Name}`, `{q.Error or "missing"}. Needed for: {q.Feature}`)
end
end
local p = ae.Notify
p(
"Self Check",
if n == 0
then `All {#m} checks passed`
else `{n} of {#m} checks failed, see the console or Copy Errors`,
{ Type = if n == 0 then "success" else "warning", Duration = 10 }
)
end)
local m = {
"hide_particles",
"hide_duped_tokens",
"hide_blooms",
"hide_marks",
}
ad("phone_mode", function()
for n, o in m do
ac.Set(o, true)
end
local n = ae.Notify
n("Phone Mode", "On until you leave the game. Nothing was destroyed", { Type = "success" })
end)
ad("color", function(n)
if type(n) == "string" then
ab.SetMainColor(Color3.fromHex(n))
end
end)
do
ad("hide_bees", function(n)
k(n)
local o = i.LocalBees
if n and not b.Get"hide_bees"then
local p = workspace.Bees.ChildAdded:Connect(function(p)
g.Heartbeat:Wait()
p:Destroy()
end)
workspace.Bees:ClearAllChildren()
b.Add("hide_bees", p)
if not isfunctionhooked(o) then
hookfunction(o, function() end)
c[o] = true
end
elseif not n then
b.Disconnect"hide_bees"
if isfunctionhooked(o) then
restorefunction(o)
c[o] = nil
local p = (require )((i.LocalAnimation ).LocalBees)
for q, r in p.GetOwnerBeeArrays() do
for s, t in r do
if t.Body and not t.Body.Parent then
p.CreateBody(t)
end
end
end
end
end
end)
ad("hide_flowers", function(n)
if n then
local o = workspace:FindFirstChild"Flowers"
if o then
o:Destroy()
end
local p = i.UpdateFieldBoostParticles
if not isfunctionhooked(p) then
hookfunction(p, function() end)
end
end
end)
ad("hide_balloons", function(n)
if n then
local o = workspace.Balloons:FindFirstChild"FieldBalloons"
if o then
o:Destroy()
end
end
end)
ad("hide_other_players", function(n)
if n and not b.Get"hide_other_players"then
local function o(p)
if p ~= f then
local q = p.Character
if q then
q:Destroy()
end
b.Add(p.Name, p.CharacterAdded:Connect(function(r)
r:Destroy()
end))
end
end
for p, q in e:GetPlayers() do
o(q)
end
b.Add("hide_other_players", e.PlayerAdded:Connect(o))
elseif not n then
b.Disconnect"hide_other_players"
for o, p in e:GetPlayers() do
b.Disconnect(p.Name)
end
end
end)
ad("hide_bss_ui", function(n)
f.PlayerGui.ScreenGui.Enabled = not n
end)
ad("hide_main", function(n)
if n and not b.Get"hide_main"then
local o = i.Cache()
o.Settings.PollenPopUps = false
i.Event.PlayerSettingsEvent("PollenPopUps", false)
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
workspace.Terrain.WaterWaveSize = 0
workspace.Terrain.WaterWaveSpeed = 0
workspace.Terrain.WaterReflectance = 0
workspace.Terrain.WaterTransparency = 0
h.GlobalShadows = false
h.FogEnd = math.huge
h.FogStart = math.huge
h.Brightness = 0
b.Add("hide_main", h.Changed:Connect(function()
h.GlobalShadows = false
h.FogEnd = math.huge
h.FogStart = math.huge
h.Brightness = 0
end))
end
end)
end
return true
end a.bi=function()local ab=a.cache.bi if not ab then ab={c=aa()}a.cache.bi=ab end return ab.c end end do local function aa()
local function ab(ac, ad, ae, af)
local ag, b = pcall(ac, af)
if not ag then
return nil, "Failed to check autoload file"
end
if not b then
return {}, nil
end
local c, d = pcall(ad, af)
if not c or type(d) ~= "string" then
return nil, "Failed to read autoload file"
end
if not d:match"^%s*{"and not d:match"^%s*%[%s*%]%s*$"then
return nil, "Invalid autoload JSON"
end
local e, f = pcall(ae, d)
if not e or type(f) ~= "table" then
return nil, "Invalid autoload JSON"
end
local g = {}
for h, i in pairs(f) do
if type(h) == "string" and h ~= "" and type(i) == "table" then
local j, k = i[1], i[2]
if type(j) == "string" and j ~= "" and type(k) == "string" and k ~= "" then
g[h] = { j, k }
end
end
end
return g, nil
end
local function ac(ad, ae, af)
local ag, b = ad()
if not ag then
return false, b, nil
end
af(ag)
local c, d = ae(ag)
if not c then
return false, d, nil
end
return true, nil, ag
end
return {
Read = ab,
Update = ac,
}
end a.bj=function()local ab=a.cache.bj if not ab then ab={c=aa()}a.cache.bj=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j()
local ad = a.bj()
local ae = a.b()
local af = ae.LocalPlayer
local ag = ae.HttpService
local b = "default"
local c = "atlas/_autoload.json"
local d = tostring(af.UserId)
if not isfile(`atlas/{b}.json`) then
local e, f = ac.WriteConfig(b, "{}")
if not e then warn(`Failed to create default config: {f}`) end
end
local function e()
return ad.Read(isfile, readfile, function(f)
return ag:JSONDecode(f)
end, c)
end
local f, g = e()
local h= f or {}
local function i()
local j, k = e()
if not j then
return false, k
end
h = j
return true, nil
end
local function j(k)
local l, m = pcall(function()
writefile(c, ag:JSONEncode(k))
end)
return l, if l then nil else tostring(m)
end
local function k(l)
local m, n, o = ad.Update(e, j, l)
if o then
h = o
end
return m, n
end
local function l()
if not f then
warn(g or "Failed to load autoload file")
return
end
local m = h[d]
local n = if af.Name ~= d then h[af.Name] else nil
if m and m[2] == af.Name and not n then
return
end
local o = m or n
local p = `profile-{d}`
if not o and not isfile(`atlas/{p}.json`) then
local q, r = ac.WriteConfig(p, "{}")
if not q then
warn(`Failed to create profile config: {r}`)
return
end
end
local q, r = k(function(q)
local r = q[d] or q[af.Name]
q[d] = { if r then r[1] else p, af.Name }
if af.Name ~= d then
q[af.Name] = nil
end
end)
if not q then
warn(`Failed to save autoload map: {r}`)
end
end
l()
local function m()
i()
local n = {}
for o, p in h do
table.insert(n, p[2])
end
table.sort(n)
return n
end
local function n(o, p)
return k(function(q)
q[o] = p
end)
end
local function o(p)
local q, r = i()
if not q then
return false, r
end
if p == "" then
return false, "Username cannot be empty"
elseif p == af.Name then
return false, "Cannot add your own username"
elseif h[p] then
return false, "Username already added"
else
for s, t in h do
if t[2] == p then
return false, "Username already added"
end
end
end
local s = ab.SelectedConfig
local t, u = n(p, { s, p })
if not t then return false, u end
ab.SelectedProfile = {
UserId = nil,
Username = p,
Autoload = s,
}
return true, nil
end
local function p()
local q = ab.SelectedProfile
local r = q.UserId or q.Username
if r == d then
return false, "Cannot delete your own autoload profile"
end
local s, t = n(r, nil)
if not s then return false, t end
local u = h[d]
ab.SelectedProfile = {
UserId = d,
Username = af.Name,
Autoload = if u then u[1] else ab.ActiveConfig,
}
return true, nil
end
local function q(r)
local s, t = i()
if not s then
return false, t
end
for u, v in h do
if v[2] == r then
ab.SelectedProfile = {
UserId = u,
Username = r,
Autoload = v[1],
}
return true, nil
end
end
return false, `Autoload not found for {r}`
end
local function r()
local s = ab.SelectedConfig
local t = ab.SelectedProfile
local u = t.UserId or t.Username
local v, w = n(u, { s, t.Username })
if not v then return false, w end
t.Autoload = s
return true, nil
end
local function s(t)
local u, v = n(d, { t, af.Name })
if u then
ab.SelectedProfile = { UserId = d, Username = af.Name, Autoload = t }
end
return u, v
end
local function t(u)
i()
local v = h[d]
if not v then return end
local w = v[1]
local x, y = u(w)
if x then
ab.SelectedProfile.Autoload = w
ab.SelectedConfig = w
return
else
warn(`Failed to load autoload config: {y}`)
end
local z, A = u(b)
if not z then warn(`Failed to load default config: {A}`) end
end
local function u(v, w)
if not isfile(`atlas/{w}.json`) then
return false, "Cannot redirect to a missing config"
end
local x= {}
local y, z = k(function(y)
for z, A in y do
if A and A[1] == v then
x[z] = A
y[z] = { w, A[2] }
end
end
end)
if not y then
return false, z
end
local A = ab.SelectedProfile
local B, C = pcall(delfile, `atlas/{v}.json`)
if not B and next(x) then
local D, E = k(function(D)
for E, F in x do
local G = D[E]
if F and G and G[1] == w and G[2] == F[2] then
D[E] = F
end
end
end)
if not D then
if A.Autoload == v then
A.Autoload = w
end
return false, `{C}\n{E}`
end
elseif B and A.Autoload == v then
A.Autoload = w
end
return B, if B then nil else `Failed to delete config file: {C}`
end
return {
SetOwn = s,
GetMap = m,
Add = o,
Delete = p,
Select = q,
Set = r,
LoadPlayerConfig = t,
Redirect = u,
}
end a.bk=function()local ab=a.cache.bk if not ab then ab={c=aa()}a.cache.bk=ab end return ab.c end end do local function aa()
return {
battery_saver = true,
hide_tokens = true,
hide_honey_tokens = true,
hide_particles = true,
hide_duped_tokens = true,
hide_blooms = true,
hide_marks = true,
hide_bees = true,
hide_flowers = true,
hide_balloons = true,
hide_textures = true,
hide_decorations = true,
hide_other_players = true,
hide_bss_ui = true,
hide_main = true,
} end a.bl=function()local ab=a.cache.bl if not ab then ab={c=aa()}a.cache.bl=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j()
local ad = a.bk()
local ae = a.n().FieldNames
local af = a.b()
.HttpService
local ag = ac.Values
local b = ac.Defaults
local c = ac.Sliders
local d = ac.WriteConfig
local e = "default"
local f = a.bl()
local function g()	if not isfolder"atlas"then
return { e }
end
local h, i = pcall(listfiles, "atlas")
if not h or type(i) ~= "table" then return { e } end
local j = {}
for k, l in i do
local m = l:match"([^/\\]+)%.json$"
if m and m:sub(1, 1) ~= "_" then
table.insert(j, m)
end
end
if #j == 0 then
table.insert(j, e)
end
return j
end
local function h(i)
if i:sub(1, 1) == "_" then
return false, "Config name cannot start with an underscore"
elseif i:match"[/\\]"then
return false, "Config name cannot contain slashes"
elseif i:match"%.json$"then
return false, "Config name cannot end with .json"
elseif i == "" then
return false, "Config name cannot be empty"
end
return true, nil
end
local function i(j)
if isfile(`atlas/{j}.json`) then
return false, "Config already exists"
end
local k, l = h(j)
if not k then return false, l end
local m, n = d(j, "{}")
if not m then return false, n end
ab.SelectedConfig = j
return true, nil
end
local function j(k)
if k == ab.ActiveConfig then
return false, "Cannot delete the active config"
end
local l = `atlas/{k}.json`
if not isfile(l) then return false, "Config file not found" end
local m, n = ad.Redirect(k, ab.ActiveConfig)
if not m then return false, n end
ab.SelectedConfig = ab.ActiveConfig
return true, nil
end
local function k(l, m)
local n = `atlas/{l}.json`
if not isfile(n) then return nil, "Config file not found" end
if m then
local o, p = ac.SaveConfig(true)
if not o then return nil, p end
end
local o, p = pcall(readfile, n)
if not o then return nil, `Failed to read config file: {p}` end
return p, nil
end
local function l(m, n)
local o, p = k(m, m == ab.ActiveConfig)
if o == nil then
return false, p
end
return d(n, o)
end
local function m(n)
local o = `{n}_copy`
while isfile(`atlas/{o}.json`) do
o = `{o}_copy`
end
local p, q = l(n, o)
if not p then return false, q end
ab.SelectedConfig = o
return true, nil
end
local function n(o, p)
if isfile(`atlas/{p}.json`) then
return false, "Config already exists"
end
local q, r = h(p)
if not q then return false, r end
local s, t = l(o, p)
if not s then return false, t end
local u, v = ad.Redirect(o, p)
if not u then return false, v end
if ab.ActiveConfig == o then
ab.ActiveConfig = p
end
ab.SelectedConfig = p
return true, nil
end
local function o(p)
if not isfile(`atlas/{p}.json`) then
return false, "Config file not found"
end
return d(p)
end
local function p(q, r)
local s, t = pcall(af.JSONDecode, af, q)
if not s or type(t) ~= "table" then return false, `Failed to decode JSON: {t}` end
if r then
ab.ActiveConfig = r
end
local u
= {}
for v, w in b do
if not r and ac.IsLocal(v) then
continue
end
local x = ag[v]
if f[v] and t.antilag_keep ~= true then
continue
end
local y= t[v]
local z = w
if type(y) == "table" and type(w) == "table" then
local A= {}
for B, C in y do
if type(B) == "string" and C == true then
A[B] = true
end
end
z = A
elseif type(y) == "number" and type(w) == "number" and y == y then
local A = c[v]
if A then
local B = if A.Options then A.Options.Step else nil
z = ac.GetSliderValue(y, A.Min, A.Max, B)
else
z = y
end
elseif type(y) == "string" and type(w) == "string" then
if v == "field" then
if ae[y] then
z = y
end
elseif v ~= "color" or pcall(Color3.fromHex, y) then
z = y
end
elseif type(y) == "boolean" and type(w) == "boolean" then
z = y
end
if ac.Set(v, z, true) then
table.insert(u, {
Id = v,
Value = z,
Old = x,
})
end
end
for v, w in u do
task.spawn(ac.RunLoadedAction, w.Id, w.Value, w.Old)
end
if not r then
return ac.SaveConfig(true, true)
end
return true, nil
end
local function q(r)
local s, t = k(r, true)
if s == nil then
return false, t
end
return p(s, r)
end
return {
ListConfigs = g,
CreateConfig = i,
DeleteConfig = j,
DuplicateConfig = m,
RenameConfig = n,
SaveToConfig = o,
ImportJSON = p,
LoadConfig = q,
}
end a.bm=function()local ab=a.cache.bm if not ab then ab={c=aa()}a.cache.bm=ab end return ab.c end end do local function aa()
local function ab(ac)
return if type(ac) == "table" then table.clone(ac) else ac
end
local function ac(ad, ae, af, ag)
local b= {}
for c, d in ae do
local e = ad[c]
if af[c] ~= nil and type(af[c]) == type(d) then
e = af[c]
end
if ag[c] then
e = false
end
if e ~= nil then
b[c] = ab(e)
end
end
return b
end
local function ad(ae)
local af= {}
for ag, b in ae do
local c = `planters_nectar_{string.lower(b.Name)}`
af[c] = true
af[c .. "_p"] = ag
af[c .. "_min"] = b.Minimum
end
return af
end
return { Merge = ac, Nectars = ad }
end a.bn=function()local ab=a.cache.bn if not ab then ab={c=aa()}a.cache.bn=ab end return ab.c end end do local function aa()
local ab= {
Blue = {
{ Name = "Comforting", Minimum = 18 },
{ Name = "Motivating", Minimum = 18 },
{ Name = "Satisfying", Minimum = 18 },
{ Name = "Refreshing", Minimum = 15 },
{ Name = "Invigorating", Minimum = 10 },
},
Red = {
{ Name = "Invigorating", Minimum = 18 },
{ Name = "Refreshing", Minimum = 18 },
{ Name = "Satisfying", Minimum = 18 },
{ Name = "Motivating", Minimum = 15 },
{ Name = "Comforting", Minimum = 10 },
},
White = {
{ Name = "Satisfying", Minimum = 18 },
{ Name = "Motivating", Minimum = 18 },
{ Name = "Refreshing", Minimum = 18 },
{ Name = "Comforting", Minimum = 15 },
{ Name = "Invigorating", Minimum = 10 },
},
}
return ab
end a.bo=function()local ab=a.cache.bo if not ab then ab={c=aa()}a.cache.bo=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j()
local ad = a.m()
local ae = a.n().FieldNames
local af = a.r()
local ag = a.bn()
local b = a.bo()
local c = a.bl()
local d = a.bm()
local e = a.bk()
local f = a.b()
local g = f.HttpService
local h = f.UserInputService.TouchEnabled
local i = "Red 21"
local j = "Dark Scythe"
local function k()
local l= {}
for m, n in ad.PlanterTypes do
if n.Reusable and m ~= "Plastic" then
l[n.DisplayName] = true
end
end
return l
end
local function l()
local m= (af.Resolve"Red")
for n, o in ag.Nectars(b.Red) do
m[n] = o
end
m.planters_enabled = true
m.planters_method = "Nectar"
m.planters_nectar_preset = "Red"
m.planters_nectar_allowed_planters = k()
m.convert_balloon = true
m.convert_balloon_when = "Smart"
m.convert_balloon_hold = true
if ad.Cache().EquippedCollector == j then
m.face_fires = true
m.face_refresh = true
end
if h then
m.face_method = "BodyGyro"
end
local n = m.field
if type(n) == "string" then
m.quest_best_red_field = n
end
return m
end
local function m()
local n = ag.Merge(ac.Values , ac.Defaults , l(), c)
local o, p = ac.WriteConfig(i, g:JSONEncode(n))
return if o then n else nil, p
end
local function n(o)
ac.SaveConfig(true)
if o or not isfile(`atlas/{i}.json`) then
local p, q = m()
if not p then
return false, q
end
end
local p, q = d.LoadConfig(i)
if p then
ab.SelectedConfig = i
end
return p, q
end
local function o()
if not isfile(`atlas/{i}.json`) then
local p, q = m()
if not p then
return false, q
end
end
return e.SetOwn(i)
end
local function p()
local q = ac.Values.field
if not ae["Pepper Patch"] and q ~= "Pepper Patch" then
return `{q}, because you can't enter Pepper Patch yet`
end
return tostring(q)
end
return {
Name = i,
Options = l,
Create = m,
Load = n,
StartWith = o,
FieldText = p,
}
end a.bp=function()local ab=a.cache.bp if not ab then ab={c=aa()}a.cache.bp=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j()
local ad = ac.GetUpdateEvent
local ae = ac.OnChange
local af = a.bk()
local ag = a.bm()
local function b()
ac.Set("config_select", ab.SelectedConfig, true)
ac.Set("profile_select", ab.SelectedProfile.Username, true)
local c = ad"config_loaded"
local d = ad"profile_current"
if c and d then
c(`Loaded config: {ab.ActiveConfig}`)
d(`Config to autoload: {ab.SelectedProfile.Autoload}`)
end
end
local function c(d, e, f, g)
local h = ab.Notify
if not e then
h("Error", f or "Config action failed", { Type = "error" })
return
end
if g then
local i = g.CloseDropdown
if i then
local j = ac.Events[i]
local k = if j then j.DropdownClose else nil
if k then
k()
end
end
local j = g.Message
if j then
h(d, if type(j) == "string" then j else j(), {
Type = "success",
})
end
end
if not (g and g.SkipRefresh) then
b()
end
end
local function d(e, f, g, h)
ae(e, function()
local i, j = g()
c(f, i, j, h)
end)
end
local function e(
f,
g,
h,
i
)
ae(f, function(j)
if type(j) == "string" then
local k, l = h(j)
c(g, k, l, i)
end
end)
end
ae("config_select", function(f)
if type(f) == "string" then
ab.SelectedConfig = f
b()
end
end)
d("config_load", "Config Loaded", function()
return ag.LoadConfig(ab.SelectedConfig)
end, {
Message = function()
return `Loaded config: {ab.ActiveConfig}`
end,
})
d("config_duplicate", "Config Duplicated", function()
return ag.DuplicateConfig(ab.SelectedConfig)
end, { CloseDropdown = "config_select" })
d("config_save", "Config Saved", function()
return ag.SaveToConfig(ab.SelectedConfig)
end, {
Message = function()
return `Saved to config: {ab.SelectedConfig}`
end,
})
d("config_delete", "Config Deleted", function()
return ag.DeleteConfig(ab.SelectedConfig)
end, { Message = "Deleted config", CloseDropdown = "config_select" })
e("config_create", "Config Created", ag.CreateConfig, { CloseDropdown = "config_select" })
e("config_rename", "Config Renamed", function(f)
return ag.RenameConfig(ab.SelectedConfig, f)
end, { CloseDropdown = "config_select" })
d("config_export", "Config Exported", function()
setclipboard(ac.Export())
return true, nil
end, { Message = "Copied config to clipboard", SkipRefresh = true })
e("config_import", "Config Imported", function(f)
return ag.ImportJSON(f)
end, {
Message = "Imported config from JSON",
SkipRefresh = true,
})
local f = a.bp()
local function g()
return `{f.Name} is on. Farming {f.FieldText()}`
end
d("preset_red_load", "Red 21", function()
return f.Load()
end, { Message = g })
d("preset_red_new", "Red 21", function()
return f.Load(true)
end, { Message = g })
d("preset_red_start", "Red 21", f.StartWith, {
Message = "Used from the next start on. Load it to use it now",
})
e("profile_select", "Profile Selected", af.Select)
e("profile_add", "Profile Added", af.Add, { CloseDropdown = "profile_select" })
d("profile_set", "Profile Set", af.Set, { Message = "Set config for profile" })
d(
"profile_delete",
"Profile Deleted",
af.Delete,
{ Message = "Deleted autoload profile", CloseDropdown = "profile_select" }
)
return b
end a.bq=function()local ab=a.cache.bq if not ab then ab={c=aa()}a.cache.bq=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j().State
local ad = a.b()
.RunService
local ae = 20
local af = 240
local ag = false
local b = false
local function c(d)	return (pcall(function()
(ad ):Set3dRenderingEnabled(d)
end))
end
local function d()
local e = ac.battery_saver
if e ~= ag then
if c(not e) then
ag = e
elseif e and ab.Notify then
ab.Notify("Battery Saver", "Your executor can't turn the 3D world off", { Type = "warning" })
end
end
local f = ac.fps_limit
local g = setfpscap
if type(g) == "function" and (f > 0 or b) then
b = f > 0
pcall(g, if b then math.max(f, ae) else af)
end
end
local function e()
if ag then
c(true)
ag = false
end
if b then
b = false
pcall(setfpscap, af)
end
end
return { Refresh = d, Restore = e }
end a.br=function()local ab=a.cache.br if not ab then ab={c=aa()}a.cache.br=ab end return ab.c end end do local function aa()
local ab = a.a8()
local ac = ab.AddCorner
local ad = a.b()
local ae = ad.TweenService
local af = ad.RunService.PreRender
local ag
local function b()
if ag then
return ag:Clone()
end
local c = (Instance.new"Frame")
c.Name = "Bar"
c.Active = true
c.BorderSizePixel = 0
c.ClipsDescendants = true
local d = ac(c, 4)
d.BottomLeftRadius = UDim.new(0, 0)
d.BottomRightRadius = UDim.new(0, 0)
c.Size = UDim2.new(1, 0, 0, 25)
local e = Instance.new"TextLabel"
e.BackgroundTransparency = 1
e.Font = Enum.Font.GothamBold
e.TextColor3 = Color3.new(1, 1, 1)
e.TextSize = 14
e.TextXAlignment = Enum.TextXAlignment.Left
e.Position = UDim2.fromOffset(10, -1.5)
e.Size = UDim2.new(1, -45, 1, 0)
e.Parent = c
local f = Instance.new"ImageButton"
f.BackgroundTransparency = 1
f.Image = ab.Indicator
f.Rotation = 90
f.Position = UDim2.new(1, -25, 0, 2.5)
f.Size = UDim2.fromOffset(20, 20)
f.Parent = c
ag = c
return c:Clone()
end
return function(c, d, e)
local f = b()
ab.BindMainColor(f)
local g = f.TextLabel
g.Text = d
do
local h = Instance.new"UIDragDetector"
h.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
h.Parent = f
local i
local j
local k
local function l(m)
if i and j then
local n = m - i
return j + UDim2.fromOffset(n.X, n.Y)
end
return nil
end
local function m()
if k then
c.Position = k
k = nil
end
end
h.DragStart:Connect(function(n)
i = n
j = c.Position
k = nil
end)
h.DragContinue:Connect(function(n)
local o = k ~= nil
k = l(n)
if k and not o then
af:Once(m)
end
end)
h.DragEnd:Connect(function(n)
k = l(n)
m()
i = nil
j = nil
end)
end
local h = false
local i = f.UICorner
local j = f.ImageButton
local function k(l)
if h == l then return end
h = l
ae:Create(j, ab.Tween12, {
Rotation = if h then 180 else 90,
}):Play()
i.BottomLeftRadius = UDim.new(0, if h then 4 else 0)
i.BottomRightRadius = UDim.new(0, if h then 4 else 0)
e(h)
end
j.Activated:Connect(function()
k(not h)
end)
f.Parent = c
return f, k
end
end a.bs=function()local ab=a.cache.bs if not ab then ab={c=aa()}a.cache.bs=ab end return ab.c end end do local function aa()
local ab = a.b()
.TweenService
local ac = a.bs()
local ad = a.a8()
local function ae(af, ag, b)	local c = math.max(120, af.X - 16)
local d = math.max(120, af.Y - 16)
local e = math.min(ag.X, c)
local f = math.min(ag.Y, d)
return Vector2.new(
math.clamp(b.X, e, c),
math.clamp(b.Y, f, d)
)
end
return function(
af,
ag,
b,
c,
d,
e
)
local f = ae(b.AbsoluteSize, d, c)
local g = false
local function h()
return UDim2.fromOffset(f.X, if g then 25 else f.Y)
end
local i = if e then e.OnSizeChanged else nil
af.Size = h()
local j = Instance.new"UIScale"
j.Parent = af
local k = Instance.new"Frame"
k.AnchorPoint = Vector2.new(1, 1)
k.BackgroundTransparency = 1
k.Position = UDim2.fromScale(1, 1)
k.Size = UDim2.fromOffset(20, 20)
k.Parent = af
local l, m = ac(af, ag, function(l)
g = l
k.Visible = not g
local m = ab:Create(af, ad.Tween10, {
Size = h(),
})
m:Play()
return m
end)
local function n(o, p)
f = ae(b.AbsoluteSize, d, Vector2.new(o, p))
af.Size = h()
if i then i(f) end
return f
end
local o = Instance.new"UIDragDetector"
o.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
o.Parent = k
local p
local q
o.DragStart:Connect(function(r)
p = r
q = af.AbsoluteSize / j.Scale
end)
o.DragContinue:Connect(function(r)
local s = q + (r - p) / j.Scale
n(s.X, s.Y)
end)
local function r()
return f
end
local function s(t)
j.Scale = t
end
return {
Bar = l,
SetScale = s,
SetCollapsed = m,
SetSize = n,
GetExpandedSize = r,
}
end
end a.bt=function()local ab=a.cache.bt if not ab then ab={c=aa()}a.cache.bt=ab end return ab.c end end do local function aa()
local ab = a.a8()
local ac
return function(ad, ae, af)
if not ac then
local ag = Instance.new"TextButton"
ac = ag
ag.AutoButtonColor = true
ag.BackgroundColor3 = ab.ObjectColor
ag.BackgroundTransparency = 0.35
ag.BorderSizePixel = 0
ag.Font = Enum.Font.GothamBold
ag.TextColor3 = Color3.new(1, 1, 1)
ag.TextSize = 12
ag.Size = UDim2.new(0, 60, 0.8, 0)
ab.AddCorner(ag, 4)
end
local ag = ac:Clone()
ag.Text = ae
ag.Position = af
ag.Parent = ad
return ag
end
end a.bu=function()local ab=a.cache.bu if not ab then ab={c=aa()}a.cache.bu=ab end return ab.c end end do local function aa()
local ab = a.b()
local ac = ab.GuiService
local ad = a.a8()
local ae = ad.AddCorner
local af = ad.AddPadding
local ag = ad.AddListLayout
local b = a.bt()
local c = a.bu()
local d = 8
local e
local function f()
if not e then
local g = Instance.new"Frame"
g.Name = "Modal"
g.Active = true
g.BackgroundColor3 = ad.ModalBackgroundColor
g.BorderSizePixel = 0
g.ClipsDescendants = true
ae(g, 4)
local h = Instance.new"ScrollingFrame"
h.AutomaticCanvasSize = Enum.AutomaticSize.Y
h.BackgroundTransparency = 1
h.BorderSizePixel = 0
h.CanvasSize = UDim2.new()
h.ScrollBarThickness = 6
h.ScrollingDirection = Enum.ScrollingDirection.Y
h.Size = UDim2.fromScale(1, 1)
local i = ag(h, 4)
i.HorizontalAlignment = Enum.HorizontalAlignment.Center
af(h, { Left = 10, Right = 10, Top = 35, Bottom = 10 })
h.Parent = g
local j = Instance.new"TextBox"
j.BackgroundColor3 = ad.ObjectColor
j.BorderSizePixel = 0
j.ClearTextOnFocus = true
j.Font = Enum.Font.GothamBold
j.TextColor3 = Color3.new(1, 1, 1)
j.TextSize = 13
j.PlaceholderText = "Search"
j.Text = ""
j.Size = UDim2.fromOffset(150, 20)
ae(j, 4)
af(j, { Bottom = 4 })
j.Parent = h
e = g
end
return (e
):Clone()
end
return function(g, h, i, j)
local k = f()
local l = k.ScrollingFrame
local m = Vector2.new(300, if h then h.AbsoluteSize.Y else 520)
local n = b(k, i, g, m, j or Vector2.new(300, 200))
local o = n.GetExpandedSize().X
local p = g.AbsoluteSize
local q = if h then h.AbsolutePosition.X + h.AbsoluteSize.X + d else d
if q + o > p.X then
q = math.max(8, p.X - o - d)
end
local r = if h then h.AbsolutePosition.Y + ac:GetGuiInset().Y else d
k.Position = UDim2.fromOffset(q, r)
k.Parent = g
local s = c(n.Bar, "Close", UDim2.new(1, -90, 0, 3.5))
s.Activated:Once(function()
k:Destroy()
end)
return {
Instance = k,
Box = l,
Bar = n.Bar,
}
end
end a.bv=function()local ab=a.cache.bv if not ab then ab={c=aa()}a.cache.bv=ab end return ab.c end end do local function aa()
return {
{
Version = "v1.3.0-plus.14",
Changes = {
"Precise targets: a target counts only when the server confirms it. A missed one is walked to again, which happens a lot on phones",
"Stays on a target for a moment when your connection needs it, and measures that by itself",
"Uses how long targets really stay, instead of a fixed 2.5 seconds",
"The token that brings Precise targets goes first until Precision is at x10",
"The journal and the report tell how many targets were hit at the first try",
},
},
{
Version = "v1.3.0-plus.13",
Changes = {
"Config > Ready-Made: Red 21, a config for red hives with bees around level 21. Your own config stays as it is",
"It spends no items and never turns on anti lag options",
"Red nectars: Satisfying before Motivating, it gives red bees x2 convert rate and x1.5 honey at hive",
"White Boost can be a priority token. All Boost tokens count for the Scorching Star",
"The Hive tab compares your Spicy and Precise Bees with what red hive guides use",
},
},
{
Version = "v1.3.0-plus.12",
Changes = {
"The window looks like Atlas again: two columns on phones too, its red color, and every option visible",
"Home has everything: farm, session, your hive, balloon, next up and honey per day",
"New balloon settings: Smart, Blessing Timer, Every N Minutes or Balloon Size, with the balloon, blessing and plan shown live",
"A balloon that was started is converted until it is empty, leaving earlier gives no blessing",
"The journal tells how good a Scorching Star was, the average Precision and how many Precise targets were hit",
},
},
{
Version = "v1.3.0-plus.11",
Changes = {
"New Home: one big Start/Stop button, what is being done, honey per hour and today, advice for your hive",
"Simple view on phones: only the options most players need. Settings > Show All Options brings back the rest",
"The console is a journal: conversions, stars, Precision, boosts, deaths and a summary every 10 minutes, with colors and filters",
"Anti lag options are off after every start until you turn them on, or choose to keep them",
"Phone Mode only hides things, it no longer destroys flowers, bees and textures",
"Start Farming sets options for your hive only the first time, so it no longer undoes your changes",
},
},
{
Version = "v1.3.0-plus.10",
Changes = {
"First version made after screenshots of the real game",
"Fixed: the word Button behind every title",
"The status box never leaves the screen, makes room for the window and stays where you put it",
"The window opens below the buttons of Roblox, and its button no longer covers the pollen",
"Red and blue hives are recognized when many of their bees have no color",
"Quick Start says why it could not tell your hive",
},
},
{
Version = "v1.3.0-plus.9",
Changes = {
"Auto Avoid Mobs works: it was on by default but did nothing. Keeps out of reach of Ladybugs, Rhino Beetles, Spiders, Mantises, Scorpions and Werewolves while farming",
"Fixed: turning on Ant Challenge quests did nothing until the next start",
"Fixed: a new ant did not change the way during the Ant Challenge",
"Removed Change Field (Alt) for combo coconuts, they fall faster than any field can be reached",
},
},
{
Version = "v1.3.0-plus.8",
Changes = {
"A short loader that tries again, says what went wrong and keeps a copy for when GitHub does not answer",
"Tells when a new version is out, Settings > Update Now starts it without leaving the game",
"Honey Per Day on Home, kept between sessions",
"Sticker Stack in the late rounds of RBC",
},
},
{
Version = "v1.3.0-plus.7",
Changes = {
"Dapper Bear's shop: shows what is for sale and buys the beequips you chose",
"Collect Hidden Stickers around the map",
"Auto Discard Stickers works and keeps as many of each as you want",
"Amulets that are better in some lines and worse in others: you choose which lines decide",
"Redeem Codes on Home",
"Copy Report For Help in Settings: errors, missing parts, options and console in one text",
"Webhook: drives, stickers, beequips, Dapper Bear's shop and console",
},
},
{
Version = "v1.3.0-plus.6",
Changes = {
"Status Overlay: a small box with what is being done, honey per hour and Start/Stop, on by default on phones",
"Battery Saver and FPS Limit in Settings, Stop After on Home",
"Gummy Beacon: activates it and fights the invasion",
"One quest giver first, and buying Treats to level bees for a quest",
"Fixed: Stuck Recovery could pause farming itself",
"Fixed: a mob or planter could end a running Ant Challenge",
"Fixed: Auto Best Field could stay forever on a field it can't measure",
},
},
{
Version = "v1.3.0-plus.5",
Changes = {
"Starts on executors with an older Luau, like mobile ones, that refused the whole file before",
"Missing executor functions are replaced instead of stopping the start",
"Shows on the screen what is loading, and the error with a Copy button when it can't start",
"The file is 40% smaller",
"Quick Start on Home: one button picks everything for your hive and farms",
"Dice for the field boost you want, Sticker Stack, Nectar Condenser, Cloud Vials for the Wind Shrine",
},
},
{
Version = "v1.3.0-plus.4",
Changes = {
"Quests: Craft Items with the Blender, Use Royal Jelly, Level Up Bees, Farm Ants",
"Ant Challenge, with passes from tickets if you want",
"Beesmas: Snowbear, Robo Party, Collect Festive Blessing while converting",
"Ant, King Beetle, Shell and Cog Amulets: takes the better one, or always keeps the old",
},
},
{
Version = "v1.3.0-plus.3",
Changes = {
"One broken part no longer stops the rest. Settings > Copy Errors and Run Self Check",
"Phone: button on by default, Window Scale, Phone Mode",
"Hive tab: what your hive is made of, what to improve, farming setup for a color with undo",
"Red: Precise targets by the best route, Stand In Mark, Precision refresh, RBC Precision",
"Farming: better token choice, Field Report, Auto Best Field, Next Up on Home",
"Planters: real time left, nectar hours, next planter, notification when ready",
"Paths: finds another way when stuck, turns earlier when fast",
"Combat: King Beetle, Tunnel Bear, Coconut Crab, Stump Snail, Windy Bee",
"Guiding Star, Badges, Auto Rejoin, planters, items and disconnects in the webhook",
},
},
{
Version = "v1.3.0-plus.2",
Changes = {
"Auto Combo: swaps bees until a Hive Combo is active (Beesmas > Hive Combos)",
"Combat: timers for every mob, and a notification when a boss is ready",
"Mobs: goes where the most kills per second are, not just to the nearest field",
"Robo Bear Challenge: live status, smarter fields, quests and bees, boosters, less waiting",
"Quests: do and claim them from everyone, one field for several quests at once",
"Quests: Use Items, Feed Bees, Share Jelly Beans, Rage Tokens and Wind Shrine now work",
"Fixed: 18 working Robo Bear options were hidden as unfinished",
},
},
{
Version = "v1.3.0-plus.1",
Changes = {
"New Beesmas tab: Rune timers, anomalies, Hive Combo planner, gift boxes, catalog",
"Bloom Shaker in Auto Materials",
"Quests: Use Tools, Use Toys and Do Memory Match now work",
"Options that do nothing yet are hidden (Settings > Show Unfinished Options)",
"Faster route searches with the cannon on",
"The websocket is off by default and no longer retries nonstop",
},
},
{
Version = "v1.3.0",
Changes = {
"Initial release - basically all features are missing",
},
},
}
end a.bw=function()local ab=a.cache.bw if not ab then ab={c=aa()}a.cache.bw=ab end return ab.c end end do local function aa()a.g()
local ac = a.bv()
local ad = a.bw()
local function ae(af, ag, b)
local c = Instance.new"TextLabel"
c.AutomaticSize = Enum.AutomaticSize.Y
c.BackgroundTransparency = 1
c.Font = if b then Enum.Font.GothamBold else Enum.Font.GothamMedium
c.TextColor3 = Color3.new(1, 1, 1)
c.TextSize = if b then 14 else 13
c.TextXAlignment = Enum.TextXAlignment.Left
c.TextWrapped = true
c.Text = ag
c.Size = UDim2.new(1, 0, 0, if b then 22 else 17)
c.Parent = af
end
local af
return function(ag)
if af then
af:Destroy()
af = nil
return
end
local b = ac(ag.Screen, ag.Main, "Changelogs")
af = b.Instance
local c = b.Box
c.TextBox:Destroy()
for d, e in ad do
ae(c, e.Version, true)
for f, g in e.Changes do
ae(c, `• {g}`, false)
end
end
end
end a.bx=function()local ab=a.cache.bx if not ab then ab={c=aa()}a.cache.bx=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
return function(ad, ae, af)
local ag = 0
return function(b)
if (af == "Enable" and b == false) or (af == "Disable" and b == true) then
ag = 0
return true
end
local c = if type(ae) == "function" then ae() else ae
local d = os.clock()
if d < ag then
ag = 0
return true
end
ag = d + 4
local e = ac.Notify
e(ad, c, { Type = "warning" })
return false
end
end
end a.by=function()local ab=a.cache.by if not ab then ab={c=aa()}a.cache.by=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.b()
.TweenService
local ae = a.a8()
local af= setmetatable({}, { __mode = "k" })
local function ag(b, c, d)
local e = b.Parent
local f = if e then af[e] else nil
if f then
f(b, c, d)
else
b.Visible = c
end
end
local function b(c, d, e)
if not d then
return
end
local f = d.Id
local g = if d.Value ~= nil then d.Value else true
local function h(i, j)
if e then
e(i)
else
ag(c, i, j)
end
end
local i = d.Also
local j= if type(i) == "string" then { i } else i or {}
local function k()
local l = if type(f) == "boolean" then f else ac.Values[f]
if l ~= g then
return false
end
for m, n in j do
if ac.Values[n] ~= true then
return false
end
end
return true
end
h(k(), false)
local l= table.clone(j)
table.insert(l, f)
for m, n in l do
if type(n) == "string" then
c.Destroying:Once(ac.Subscribe(n, function()
h(k(), true)
end))
end
end
end
local function c(d, e)
local f= {}
local function g(h)
local i = h.Animation
h.Animation = nil
if i then
i.Tween:Cancel()
i.Tween:Destroy()
end
end
local function h(i)
local j = f[i]
if not j then
return
end
f[i] = nil
g(j)
i.ClipsDescendants = j.Clipped
i.Size = j.Size
i.Visible = j.Visible
end
af[d] = function(i, j, k)
local l = f[i]
if not k then
if l then
l.Visible = j
h(i)
elseif i.Visible ~= j then
i.Visible = j
else
return
end
elseif l then
if l.Visible == j then
return
end
l.Visible = j
elseif i.Visible ~= j then
f[i] = {
Visible = j,
Size = i.Size,
Clipped = i.ClipsDescendants,
}
else
return
end
e()
end
local function i(j)
local k = f[j]
return if k
then if k.Visible then k.Size.Y.Offset else nil
else if j.Visible then j.Size.Y.Offset else nil
end
local function j(k)
for l, m in f do
if not k or l.Parent ~= d then
h(l)
continue
end
local n = m.Visible
local o = m.Animation
local p = if o then o.Visible else l.Visible
if p == n then
if not o then
h(l)
end
continue
end
g(m)
local q = UDim2.new(m.Size.X.Scale, m.Size.X.Offset, 0, 0)
l.ClipsDescendants = true
if not l.Visible then
l.Size = q
l.Visible = true
end
local r = ad:Create(l, ae.LayoutTween, {
Size = if n then m.Size else q,
})
r.Completed:Once(function()
local s = m.Animation
if s and s.Tween == r and m.Visible == n then
m.Animation = nil
r:Destroy()
h(l)
end
end)
m.Animation = { Tween = r, Visible = n }
r:Play()
end
end
d.ChildAdded:Connect(e)
d.ChildRemoved:Connect(function(k)
if k:IsA"GuiObject"then
h(k)
end
e()
end)
d.Destroying:Once(function()
af[d] = nil
j(false)
end)
return {
GetTargetHeight = i,
ApplyPending = j,
FinishTransition = h,
}
end
return {
Bind = b,
Track = c,
SetVisible = ag,
}
end a.bz=function()local ab=a.cache.bz if not ab then ab={c=aa()}a.cache.bz=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.m()
.Cache
local ae = a.b()
.TweenService
local af = a.j()local ag = af.State
local b = a.by()
local c = a.bz()
local d = a.a8()
local e = d.AddCorner
local f = 3982592
local g
local function h()
if not g then
local i = Instance.new"Frame"
g = i
i.BackgroundTransparency = 1
i.Size = UDim2.new(1, -20, 0, 20)
local j = Instance.new"TextButton"
j.Text = ""
j.AutoButtonColor = false
j.BackgroundTransparency = 0.4
j.BorderSizePixel = 0
j.Font = Enum.Font.SourceSans
j.TextColor3 = Color3.new(1, 1, 1)
j.TextSize = 18
j.Size = UDim2.fromOffset(20, 20)
e(j, 4)
j.Parent = i
local k = Instance.new"TextLabel"
k.BackgroundTransparency = 1
k.Font = Enum.Font.GothamMedium
k.TextColor3 = Color3.fromRGB(200, 200, 200)
k.TextSize = 13
k.TextXAlignment = Enum.TextXAlignment.Left
k.Position = UDim2.fromOffset(25, 0)
k.Size = UDim2.fromOffset(0, 20)
k.Parent = j
end
return (g
):Clone()
end
return function(
i,
j,
k,
l,
m,
n
)
local o = h()
local p = l == true
local q = if n then n.Confirm else nil
local r = if n then n.ConfirmOn else nil
local s = if q then b(j, q, r) else nil
local t = o.TextButton
d.BindMainColor(t)
local u = t.TextLabel
u.Text = j
local v = if n then n.Indent else nil
local w = if n then n.Tooltip else nil
local x = if n then n.Settings else nil
if v then
local y = Instance.new"ImageLabel"
y.BackgroundTransparency = 1
y.Image = d.IndentIcon
y.Position = UDim2.fromOffset(5, 4)
y.Size = UDim2.fromOffset(12, 12)
y.Parent = o
t.Position = UDim2.fromOffset(22, 0)
end
if w then
local y = Instance.new"ImageButton"
y.AutoButtonColor = false
y.BackgroundTransparency = 1
y.Image = "rbxassetid://10723415903"
y.ImageTransparency = 0.5
y.Position = UDim2.new(1, if x then -39 else -15, 0, 2.5)
y.Size = UDim2.fromOffset(15, 15)
y.Parent = o
y.Activated:Connect(function()
local z = ac.Notify
z(j, w)
end)
end
if x then
local y = if v then 47 else 25
local z = if w then 43 else 24
u.Position = UDim2.fromOffset(y, 0)
u.Size = UDim2.new(1, -y - z, 0, 20)
u.Parent = o
local A = Instance.new"TextButton"
A.AutoButtonColor = false
A.BackgroundColor3 = d.ObjectColor
A.BackgroundTransparency = 0.35
A.BorderSizePixel = 0
A.Text = ""
A.Position = UDim2.new(1, -13, 0, 0)
A.Size = UDim2.fromOffset(20, 20)
e(A, 4)
A.Parent = o
local B = Instance.new"ImageLabel"
B.BackgroundTransparency = 1
B.Image = d.SettingsIcon
B.ImageColor3 = Color3.fromRGB(200, 200, 200)
B.Position = UDim2.fromOffset(3, 3)
B.Size = UDim2.fromOffset(14, 14)
B.Parent = A
A.Activated:Connect(function()
af.RunAction(x)
end)
A.MouseEnter:Connect(function()
ae:Create(A, d.Tween16, {
BackgroundColor3 = d.ObjectLightColor,
BackgroundTransparency = 0,
}):Play()
end)
A.MouseLeave:Connect(function()
ae:Create(A, d.Tween16, {
BackgroundColor3 = d.ObjectColor,
BackgroundTransparency = 0.35,
}):Play()
end)
end
local function y() t.Text = if p then utf8.char(10003) else "" end
y()
local function z()
if not n then
return true
end
local A
if n.Cannon and not ag.cannon then
A = "You must enable the red cannon"
elseif n.Bee then
elseif n.Group then
local B
for C, D in ad().Groups do
if D == f then
B = true
break
end
end
if not B then
A = "You must join the bss group"
end
end
if A then
local B = ac.Notify
B(j, A, { Type = "warning" })
return false
end
return true
end
local function A(B, C)
if p == B or B and C and not z() then
return
end
p = B
y()
if C and m then
m(k, p)
end
end
t.Activated:Connect(function()
local B = not p
if not s or s(B) then
A(B, true)
end
end)
af.BindUpdate(o, k, function(B)
if type(B) == "boolean" then
A(B)
end
end)
c.Bind(o, n and n.ShowIf)
o.Parent = i
return o
end
end a.bA=function()local ab=a.cache.bA if not ab then ab={c=aa()}a.cache.bA=ab end return ab.c end end do local function aa()
local ab= {
{ Name = "Inspire", Icon = "2000457501" },
{ Name = "Scratch", Icon = "1104415222" },
{ Name = "Festive Mark", Icon = "6077288982" },
{ Name = "Blue Boost", Icon = "1442863423" },
{ Name = "Red Boost", Icon = "1442859163" },
{ Name = "Haste", Icon = "65867881" },
{ Name = "Focus", Icon = "1629649299" },
{ Name = "Melody", Icon = "253828517" },
{ Name = "Baby Love", Icon = "1472256444" },
{ Name = "Inflate Balloon", Icon = "8083436978" },
{ Name = "Surprise Party", Icon = "8083943936" },
{ Name = "Fuzz Bombs", Icon = "4889322534" },
{ Name = "Pollen Haze", Icon = "4889470194" },
{ Name = "Target Practice", Icon = "8173559749" },
{ Name = "Flame Fuel", Icon = "4528208186" },
{ Name = "Summon Frog", Icon = "4528414666" },
{ Name = "Pollen Mark", Icon = "2499540966" },
{ Name = "Honey Mark", Icon = "2499514197" },
{ Name = "Mark Surge", Icon = "4528379338" },
{ Name = "Festive Gift", Icon = "1874564120" },
{ Name = "Inferno", Icon = "4519549299" },
{ Name = "Triangulate", Icon = "4519523935" },
{ Name = "Tornado", Icon = "3582519526" },
}
return ab
end a.bB=function()local ab=a.cache.bB if not ab then ab={c=aa()}a.cache.bB=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bv()
local ae = a.bA()
local af = a.bB()
local ag
return function(b)
if ag then
ag:Destroy()
ag = nil
return
end
local c = ac.State.duped_tokens_wl
local d = ad(b.Screen, b.Main, "Allowed Duped Tokens")
ag = d.Instance
local e = d.Box
local f = e.TextBox
local g= {}
local h= {}
for i, j in af do
local k = j.Name
local l = `duped_tokens_wl_{k}`
local m = type(c) == "table" and c[k] == true
local n = ae(e, k, l, m, function(n, o)
local p = table.clone(ac.State.duped_tokens_wl)
p[k] = if o then true else nil
ac.Set("duped_tokens_wl", p)
end)
h[k] = ac.GetUpdateEvent(l)
g[n] = string.lower(k)
end
f:GetPropertyChangedSignal"Text":Connect(function()
local i = string.lower(f.Text)
for j, k in g do
j.Visible = string.find(k, i, 1, true) ~= nil
end
end)
local i = ac.Subscribe("duped_tokens_wl", function(i)
if type(i) == "table" then
for j, k in h do
k(i[j] == true)
end
end
end)
d.Instance.Destroying:Once(function()
ag = nil
i()
end)
end
end a.bC=function()local ab=a.cache.bC if not ab then ab={c=aa()}a.cache.bC=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
local ae = ad.TweenService
local af = a.bz()
local ag = a.a8()
local b = ag.AddCorner
local c = ag.AddPadding
local d = ag.AddListLayout
local e
local function f()
if not e then
local g = Instance.new"Frame"
e = g
g.BackgroundColor3 = ag.TabsBackColor
g.BackgroundTransparency = 1
g.BorderSizePixel = 0
g.ClipsDescendants = true
g.Size = UDim2.new(1, 0, 0, 23)
b(g, 4)
local h = Instance.new"TextButton"
h.Text = ""
h.AutoButtonColor = false
h.BackgroundColor3 = ag.FolderColor
h.BorderSizePixel = 0
h.ClipsDescendants = true
h.Size = UDim2.new(1, 0, 0, 23)
b(h, 4)
h.Parent = g
local i = Instance.new"TextLabel"
i.BackgroundTransparency = 1
i.Font = Enum.Font.GothamBold
i.TextColor3 = Color3.fromRGB(200, 200, 200)
i.TextSize = 13
i.TextXAlignment = Enum.TextXAlignment.Left
i.Position = UDim2.fromOffset(9, 0)
i.Size = UDim2.new(1, -38, 1, 0)
i.Parent = h
local j = Instance.new"ImageLabel"
j.BackgroundTransparency = 1
j.Image = ag.Indicator
j.Rotation = 180
j.Position = UDim2.new(1, -25, 0, 1)
j.Size = UDim2.fromOffset(20, 20)
j.Parent = h
local k = Instance.new"Frame"
k.Name = "Box"
k.BackgroundTransparency = 1
k.ClipsDescendants = true
k.Position = UDim2.fromOffset(0, 21)
k.Size = UDim2.new(1, 0, 1, -21)
k.Visible = false
b(k, 4)
d(k, 4)
c(k, { Top = 12, Left = 12 })
k.Parent = g
end
return (e
):Clone()
end
return function(
g,
h,
i,
j,
k
)
local l = f()
local m = l.Box
local n = m.UIPadding
local o = m.UIListLayout
local p = l.TextButton
local q = p.UICorner
local r = p.ImageLabel
local s = if k then k.Right else nil
local t = if k then k.Enabled else nil
local u = if k then k.Enabled_D else nil
p.TextLabel.Text = h
l.Parent = if ac.Desktop and s then j else i
local v = false
local w= {}
setmetatable(w, { __mode = "k" })
local function x(y, z)
local A = ae:Create(l, ag.LayoutTween, {
Size = UDim2.new(1, 0, 0, y),
BackgroundTransparency = if z then 1 else 0,
})
if z then
A.Completed:Once(function(B)
if B == Enum.PlaybackState.Completed and not v then
m.Visible = false
q.BottomLeftRadius = UDim.new(0, 4)
q.BottomRightRadius = UDim.new(0, 4)
end
end)
end
A:Play()
end
local y
local z = af.Track(m, function()
y()
end)
local function A()
local B = 31+ n.PaddingTop.Offset + n.PaddingBottom.Offset
local C = 0
for D, E in m:GetChildren() do
if E:IsA"GuiObject"then
local F = z.GetTargetHeight(E)
if F ~= nil then
B += w[E] or F
C += 1
end
end
end
if C > 1 then
B += (C - 1) * o.Padding.Offset
end
return B
end
local B = false
y = function()
if B then return end
B = true
task.defer(function()
B = false
if v and l.Parent then
local C = A()
z.ApplyPending(true)
x(C)
else
z.ApplyPending(false)
end
end)
end
local function C(D, E)
z.FinishTransition(D)
w[D] = E
y()
end
local function D(E)
l.Parent = if ac.Desktop and s then j else i
end
local function E(F)
if v == F then return end
v = F
if F then
m.Visible = true
q.BottomLeftRadius = UDim.new(0, 0)
q.BottomRightRadius = UDim.new(0, 0)
end
x(if F then A() else 23, not F)
ae:Create(r, ag.Tween08, {
Rotation = if F then 90 else 180,
}):Play()
end
p.Activated:Connect(function()
E(not v)
end)
if t or u and ac.Desktop then
E(true)
end
local F = false
local G = false
local H
local function I(J)
H = J
end
local function J()
return F
end
local function K(L)
G = L
l.Visible = not F and not G
end
af.Bind(l, k and k.ShowIf, function(L)
local M = F == L
F = not L
l.Visible = not F and not G
if M and H then
H()
end
end)
local L= {
Instance = l,
Box = m,
IsHidden = J,
OnAvailabilityChanged = I,
SetFiltered = K,
SetLayout = D,
SetOpen = E,
SetChildHeight = C,
}
if g then
table.insert(g.Folders, L)
end
return L
end
end a.bD=function()local ab=a.cache.bD if not ab then ab={c=aa()}a.cache.bD=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.b()
.ReplicatedStorage.EggTypes
local ae = a.m()
local af = ae.MemoryMatchGameTypes
local ag = ae.StickerTypes
local b = a.bz()
local c = a.a8()
local d = a.bv()
local e = a.bD()
local f = a.bA()
local g = {
Basic = "Memory Match",
BadgeGuild = "Mega Memory Match",
Night = "Night Memory Match",
["35Zone"] = "Extreme Memory Match",
Winter = "Winter Memory Match",
}
local h = {
"Basic",
"BadgeGuild",
"Night",
"35Zone",
"Winter",
}
local i
return function(j)
if i then
i:Destroy()
i = nil
return
end
local k = d(j.Screen, j.Main, "Memory Match Items Blacklist")
i = k.Instance
local l = k.Box
local m = l.TextBox
local n= {}
local o= {}
local p= {}
for q, r in af do
local s = g[q]
if not s then
continue
end
local t = e(
nil,
s,
l,
nil,
if q == "Basic"
then {
Enabled = true,
}
else nil
)
local u = t.Box
t.Instance.BackgroundColor3 = c.ModalTabsBackColor
t.Instance.LayoutOrder = table.find(h, q) or 10
local v = `memorymatch_bl_{q}`
local w = ac.Values[v]
for x, y in r.Pool do
local z = y.Name
local A = `memorymatch_bl_{q}_{z}`
local B = type(w) == "table" and w[z] == true
local C = f(u, z, A, B, function(C, D)
local E = ac.Values[v]
local _=type(E) == "table"
local F = table.clone(E)
F[z] = if D then true else nil
ac.Set(v, F)
end)
local D = y.Prize.Category
local E = if D == "Sticker" then ag[y.Prize.Type ] else nil
local F = if D == "Eggs" then ad:FindFirstChild(y.Prize.Type .. "Icon") else nil
local G = if E
then E.Image
elseif F and F:IsA"Decal"then F.Texture
else nil
if G then
local H = Instance.new"ImageLabel"
H.BackgroundTransparency = 1
H.Image = G
H.Position = UDim2.fromOffset(25, 0)
H.Size = UDim2.fromOffset(20, 20)
H.Parent = C
local I = C.TextButton.TextLabel
I.Position = UDim2.fromOffset(50, 0)
end
n[C] = string.lower(y.Prize.Type) .. string.lower(q)
o[z] = ac.GetUpdateEvent(A)
end
local x = ac.Subscribe(v, function(x)
if type(x) == "table" then
for y, z in o do
z(x[y] == true)
end
end
end)
table.insert(p, x)
end
m:GetPropertyChangedSignal"Text":Connect(function()
local q = string.lower(m.Text)
for r, s in n do
b.SetVisible(r, string.find(s, q, 1, true) ~= nil, false)
end
end)
k.Instance.Destroying:Once(function()
i = nil
for q, r in p do
r()
end
end)
end
end a.bE=function()local ab=a.cache.bE if not ab then ab={c=aa()}a.cache.bE=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.j().Values
local ae = a.m()
local af = ae.GetBuffInfo
local ag= {
{ Name = "Gumdrops", DefaultInterval = 2, Seconds = 2 },
{ Name = "Stinger", DefaultInterval = 30, Seconds = 10 },
{ Name = "Enzymes", DefaultInterval = 10 },
{ Name = "Glue", DefaultInterval = 10 },
{ Name = "Oil", DefaultInterval = 10 },
{ Name = "Snowflake", DefaultInterval = 3, Seconds = 3 },
{ Name = "Blue Extract", DefaultInterval = 10 },
{ Name = "Red Extract", DefaultInterval = 10 },
{ Name = "Jelly Beans", DefaultInterval = 1 },
{ Name = "Cloud Vial", DefaultInterval = 3 },
{ Name = "Tropical Drink", DefaultInterval = 10 },
{ Name = "Purple Potion", DefaultInterval = 15 },
{ Name = "Super Smoothie", DefaultInterval = 20 },
{ Name = "Bloom Shaker", DefaultInterval = 3 },
}
local function b(c)
return (string.gsub(c, " ", ""))
end
local function c(d)
return "materials_" .. string.lower(b(d))
end
local d = {}
for e, f in ag do
local g = c(f.Name)
d[e] = {
Name = f.Name,
EggType = b(f.Name),
Seconds = if f.Seconds then 1 else 60,
DefaultInterval = f.DefaultInterval,
Enabled = g,
Interval = g .. "_interval",
UseAfterInterval = g .. "_after_interval",
StarSaw = g .. "_star_saw",
Pop = g .. "_pop",
Scorch = g .. "_scorch",
Gummy = g .. "_gummy",
}
end
local function e(f)
if f == "Cloud Vial" then
return af"Cloud Boost"~= nil or af"Cloud Boost+"~= nil
elseif f == "Snowflake" then
return af"Cool Breeze"~= nil
end
return af(f) ~= nil
end
local function f(
g,
h,
i,
j
)
local k = i or ae.Cache()
local l = k.PlayerActiveTimes
local m = ad.materials and not (h and h.Skip)
local n = k.Abilities and k.Abilities["Star Saw"] ~= nil
local o = workspace:GetServerTimeNow()
local p, q, r
for s, t in d do
if (k.Eggs[t.EggType] or 0) <= 0 then
continue
end
local u = t.Name
local v = l[u]
local w = if v then o - v else math.huge
local x = false
if u == "Gumdrops" and w > 2.5 then
x = (h and h.Gumdrops) or af"Unlimited Gumdrops"~= nil
elseif u == "Stinger" and h then
x = (h.Stingers and w > 29) or (h.StarSaw and n and w > 10)
elseif u == "Enzymes" and h then
x = h.Enzymes and w > 600
elseif u == "Oil" and h then
x = h.Oil and w > 600
end
if not x and m and ad[t.Enabled] then
local y = ad[t.Interval]
local z = if type(y) == "number" then y else t.DefaultInterval
local A = z * t.Seconds
x = if ad[t.UseAfterInterval] then w >= A else nil
local B = u == "Stinger" and n
and ad[t.StarSaw] == true
local C = ad[t.Pop] == true
local D = ad[t.Scorch] == true
local E = ad[t.Gummy] == true
if
not x
and w >= (if B then 10 else A)
and (B or C or D or E)
then
if p == nil then
p = af"Pop Star Aura"~= nil
q = af"Scorching Star Aura"~= nil
r = af"Gummy Star Aura"~= nil
end
if B then
x = p or q or r
elseif (C and p) or (D and q) or (E and r) then
x = not e(u)
end
end
end
if x then
local y = ac.Console
y.Log("Using material:", u)
ae.Event.PlayerActivesCommand{ Name = u }
l[u] = o
end
end
return true
end
return {
List = ag,
EggType = b,
ConfigPrefix = c,
Run = f,
}
end a.bF=function()local ab=a.cache.bF if not ab then ab={c=aa()}a.cache.bF=ab end return ab.c end end do local function aa()
return {
mondo_prep = true,
mondo_prep_time = true,
windy_degrade = true,
planters_rewards_caustic = true,
planters_rewards_caustic_p = true,
planters_rewards_enabled = true,
planters_rewards_open = true,
planters_rewards_print_timers = true,
planters_rewards_swirled = true,
planters_rewards_swirled_p = true,
rbc_beepriority_open = true,
rbc_materials = true,
rbc_materials_open = true,
rbc_upgrades_open = true,
anonymous = true,
window_background = true,
bq_del = true,
bqs_del_open = true,
winds_farm = true,
winds_fields_bl = true,
dashboard = true,
dashboard_copy = true,
dashboard_key = true,
webhook_graph = true,
webhook_graph_test = true,
} end a.bG=function()local ab=a.cache.bG if not ab then ab={c=aa()}a.cache.bG=ab end return ab.c end end do local function aa()
local ab = [[
	best_field best_fields field_report_clear
	guidingfieldsbl follow follow_fields_bl follow_sprinkler_only badges_bl badges_prio
	smiley honey_tokens fuzzbombs leaves clouds scorching_score xflame_tokens combo_amount
	convert_wait convert_wait_time convert_precise_stand_at convert_coconut_stand convert_coconut_stand_at
	convert_coconut_use convert_coconut_use_at convert_allowed_instants convert_field convert_reset
	convert_balloon_at convert_balloon_every convert_balloon_size convert_balloon_least convert_enzymes convert_balloon_bag convert_balloon_bloat convert_honey_mask
	convert_honey_mask_wreath convert_cool_breeze convert_snowflake convert_snowflake_at
	sprouts_rarity_bl sprouts_plant_day sprouts_plant_night sprouts_amount
	puffs_maintain puffs_min_lvl puffs_max_lvl puffs_min_time puffs_min_rarity puffs_field_prio
	puffs_priority_fields puffs_hunt_rarity puffs_hunt_after
stingers_wl starsaw starsaw_wl amulet_kb_old vicious_daily vicious_gifted vicious_ignore vicious_min vicious_max
	windy_min windy_max windy_max_kills vials_donate vials_min crab_oil mondo_time amulet_snail_old amulet_ant_old
	roboparty_spawn roboparty_mobs_bl
quest_best_blue_field quest_best_red_field quest_best_white_field quest_goo_method quest_xmas_prio
	quest_rage_tokens quest_near_blooms quest_craft_keep quest_tools quest_allowed_planters
	quest_planters_ignore_smoking quest_treats_keep quest_treats_most quest_rj_keep quest_rj_bee_bl
planters_nectar_ignore_smoking planters_nectar_ignore_field_degradation planters_nectar_fields_bl
	planters_nectar_harvest_at_percentage planters_nectar_harvest_at planters_nectar_harvest_after_time
	planters_nectar_time_to_harvest
gummy_beacon_fields_bl memorymatch_bl_open check_gingerbread_house boosters_required boosters_fields_bl
	boosters_min boosters_wanted boosters_dice_time boosters_dice_keep windshrine_check_favour
	stacker_keep_tickets discard_keep printer_eggs dapper_keep_tickets bq_real_pot bq_wax_predictor
	condenser_nectars condenser_hours rune_fields_bl anomaly_fields_bl combo_runes combo_max_swaps
	combo_keep_swappers catalog_keep_snowflakes catalog_keep_gingerbread
rbc_pass_cooldown rbc_precise_min rbc_reroll_bees rbc_reroll_bees_max rbc_gold_cog_max rbc_booster_srbc
	rbc_boosters_round rbc_stacker_rbc rbc_stacker_round rbc_best_blue_field rbc_best_red_field
	rbc_best_white_field rbc_goo_method rbc_homepage rbc_homepage_min rbc_highest_cog rbc_cog_convert
	rbc_cog_max_round rbc_reroll_quests rbc_reroll_quests_min rbc_cog_upgrades rbc_reroll_upgrades
	rbc_reroll_upgrades_max rbc_upgrades rbc_mask_min_round rbc_tool_min_round rbc_blue_mask rbc_red_mask
	rbc_white_mask rbc_blue_tool rbc_red_tool rbc_white_tool amulet_cog_old
webhook_balloon webhook_nectars webhook_planters webhook_items webhook_console webhook_quest_done
	webhook_stickers webhook_beequips webhook_drives webhook_dappershop webhook_disconnect_id
	enable_websocket errors_copy show_unfinished slider_text_boxes start_minimized window_title color
	hide_honey_tokens hide_particles_bl
]]
local ac = { "face_", "planters_cycles_", "planters_manual_planter2", "planters_manual_planter3" }
local ad= {}
for ae in string.gmatch(ab, "%S+") do
ad[ae] = true
end
return {
IDs = ad,
Is = function(ae)
if ad[ae] then
return true
end
for af, ag in ac do
if string.sub(ae, 1, #ag) == ag then
return true
end
end
return false
end,
}
end a.bH=function()local ab=a.cache.bH if not ab then ab={c=aa()}a.cache.bH=ab end return ab.c end end do local function aa()a.g()
local ac = a.bG()
local ad = a.bH()
local ae = "show_unfinished"
local af = "show_all"
local function ag(b, c)
local d = if b then table.clone(b) else {}
local e= d.ShowIf
if not e then
d.ShowIf = { Id = c }
return d
end
local f = e.Also
local g= {}
if type(f) == "string" then
g = { f }
elseif f then
g = table.clone(f)
end
table.insert(g, c)
d.ShowIf = {
Id = e.Id,
Value = e.Value,
Also = if #g == 1 then g[1] else g,
}
return d
end
local function b(c, d)
if not d then
return c
elseif ac[d] then
return ag(c, ae)
end
return if ad.Is(d) then ag(c, af) else c
end
local function c(d, e)
return if e and ac[e] then `{d} (soon)` else d
end
local function d(e)
local f, g = false, false
for h, i in e do
if i.Kind ~= "space" and i.Kind ~= "label" then
local j = i.ID
if j and ac[j] then
f = true
elseif j and ad.Is(j) then
g = true
else
return nil
end
end
end
return if g then af elseif f then ae else nil
end
local function e(
f,
g,
h
)
return {
Kind = "tab",
Title = f,
Icon = g,
Children = h,
}
end
local function f(g, h)
return {
Kind = "navbar",
Title = g,
Children = h,
}
end
local function g(
h,
i,
j
)
local k = if i then d(i) else nil
return {
Kind = "folder",
Title = h,
Children = i,
Options = if k then ag(j, k) else j,
}
end
local function h(i)
return {
Kind = "space",
Height = i,
}
end
local function i(j, k, l)
return {
Kind = "label",
Text = j,
ID = k,
Options = l,
}
end
local function j(k, l, m)
return {
Kind = "button",
Title = c(k, l),
ID = l,
Options = b(m, l),
}
end
local function k(l, m, n, o)
return {
Kind = "switch",
Title = c(l, m),
ID = m,
Default = n,
Options = b(o, m),
}
end
local function l(
m,
n,
o,
p,
q
)
return {
Kind = "dropdown",
Title = c(m, n),
ID = n,
Values = o,
Default = p,
Options = b(q, n),
}
end
local function m(
n,
o,
p,
q,
r,
s
)
return {
Kind = "slider",
Title = c(n, o),
ID = o,
Min = p,
Max = q,
Default = r,
Options = b(s, o),
}
end
local function n(
o,
p,
q,
r
)
return {
Kind = "textbox",
Title = c(o, p),
ID = p,
Default = q,
Options = b(r, p),
}
end
local function o(
p,
q,
r,
s
)
return {
Kind = "colorpicker",
Title = c(p, q),
ID = q,
Default = r,
Options = b(s, q),
}
end
return {
Tab = e,
NavBar = f,
Folder = g,
Space = h,
Label = i,
Button = j,
Switch = k,
Dropdown = l,
Slider = m,
TextBox = n,
ColorPicker = o,
}
end a.bI=function()local ab=a.cache.bI if not ab then ab={c=aa()}a.cache.bI=ab end return ab.c end end do local function aa()a.g()
local ac = a.bI()
local ad = a.bF()
local ae = {
{ Suffix = "pop", Name = "Pop Star" },
{ Suffix = "scorch", Name = "Scorching Star" },
{ Suffix = "gummy", Name = "Gummy Star" },
}
local af= {}
for ag, b in ad.List do
local c = b.Name
local d = ad.ConfigPrefix(c)
local e = if b.Seconds then "secs" else "mins"
local f= {
ac.Switch(c, d, false),
ac.Slider(`Interval ({e})`, d .. "_interval", b.Seconds or 1, 60, b.DefaultInterval, {
Scale = true,
}),
ac.Switch("Use After Interval", d .. "_after_interval", false),
}
if c == "Stinger" then
table.insert(f, ac.Switch("Auto Star Saw", d .. "_star_saw", false, {
Tooltip = "Uses stingers when you have Star Saw and another SSA passive active.",
}))
else
for g, h in ae do
table.insert(f, ac.Switch("Use When " .. h.Name, `{d}_{h.Suffix}`, false))
end
end
table.insert(af, ac.Folder(c, f))
end
return ac.Tab("Materials", "", af)
end a.bJ=function()local ab=a.cache.bJ if not ab then ab={c=aa()}a.cache.bJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = ac.GetSliderValue
local ae = a.bz()
local af = a.a8()
local ag = af.AddCorner
local b = 56
local c
local function d()
if not c then
local e = Instance.new"Frame"
c = e
e.BackgroundColor3 = af.ObjectColor
e.BorderSizePixel = 0
e.Size = UDim2.new(1, -15, 0, 20)
ag(e, 4)
local f = Instance.new"Frame"
f.BackgroundColor3 = af.ObjectLightColor
f.BorderSizePixel = 0
f.Size = UDim2.fromOffset(0, 20)
ag(f, 4)
f.Parent = e
local g = Instance.new"TextLabel"
g.Name = "Title"
g.BackgroundTransparency = 1
g.Font = Enum.Font.GothamBold
g.TextColor3 = Color3.fromRGB(200, 200, 200)
g.TextSize = 13
g.TextXAlignment = Enum.TextXAlignment.Left
g.Position = UDim2.new(0, 0, 0.5, -10)
g.Size = UDim2.fromOffset(0, 20)
g.Parent = e
local h = g:Clone()
h.Name = "Value"
h.TextXAlignment = Enum.TextXAlignment.Right
h.Text = "0"
h.Position = UDim2.new(1, -50, 0.5, -10)
h.Size = UDim2.fromOffset(45, 20)
h.Parent = e
local i = Instance.new"Frame"
i.Name = "Drag"
i.BackgroundTransparency = 1
i.Size = UDim2.fromScale(1, 1)
i.Parent = e
local j = Instance.new"UIDragDetector"
j.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
j.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
j.Parent = i
local k = Instance.new"TextBox"
k.BackgroundColor3 = af.ObjectLightColor
k.BorderSizePixel = 0
k.ClearTextOnFocus = false
k.Font = g.Font
k.TextColor3 = g.TextColor3
k.TextSize = g.TextSize
k.Size = UDim2.fromOffset(b - 4, 16)
k.Position = UDim2.new(1, -b + 2, 0, 2)
ag(k, 4)
k.Parent = e
end
return (c
):Clone()
end
return function(
e,
f,
g,
h,
i,
j,
k,
l
)
local m = d()
local n = m.Frame
local o = m.Value
local p = m.Drag
local q = m.TextBox
local r = m.Title
r.Text = `   {f}`
local s = if l then l.Indent else nil
local t = if l then l.Scale else nil
local u = if l then l.Step else nil
local v
local w = 0
local function x()
if t then
n.Size = UDim2.new(w, p.Size.X.Offset * w, 0, 20)
else
n.Size = UDim2.fromOffset(w * p.AbsoluteSize.X, 20)
end
end
local function y(z, A)
local B = ad(z, h, i, u)
if B == v then return end
v = B
o.Text = tostring(B)
q.Text = o.Text
local C = if B == i then 1 else math.clamp((B - h) / (i - h), 0, 1)
w = C
x()
if A and k then
k(g, B)
end
end
local z = p.UIDragDetector
local A, B
z.DragStart:Connect(function()
A = p.AbsolutePosition.X
B = p.AbsoluteSize.X
end)
z.DragContinue:Connect(function(C)
if A and B and B > 0 then
local D = math.clamp((C.X - A) / B, 0, 1)
y(h + D * (i - h), true)
end
end)
q.FocusLost:Connect(function()
local C = tonumber(q.Text)
if C and math.abs(C) < math.huge then
y(C, true)
end
q.Text = o.Text
end)
if not t then
p:GetPropertyChangedSignal"AbsoluteSize":Connect(x)
end
y(j)
if not (l and l.NoTextBox) then
local function C(D)
local E = D == true
p.Size = UDim2.new(1, if E then -b - 2 else 0, 1, 0)
o.Visible = not E
q.Visible = E
x()
end
C(ac.State.slider_text_boxes)
m.Destroying:Once(ac.Subscribe("slider_text_boxes", C))
end
ac.BindUpdate(m, g, function(C)
if type(C) == "number" then
y(C)
end
end)
local C= m
if s then
C = Instance.new"Frame"
C.BackgroundTransparency = 1
C.Size = m.Size
local D = Instance.new"ImageLabel"
D.BackgroundTransparency = 1
D.Image = af.IndentIcon
D.Position = UDim2.fromOffset(5, 4)
D.Size = UDim2.fromOffset(12, 12)
D.Parent = C
m.Position = UDim2.fromOffset(22, 0)
m.Size = UDim2.new(1, -22, 1, 0)
m.Parent = C
end
ae.Bind(C, l and l.ShowIf)
C.Parent = e
return C
end
end a.bK=function()local ab=a.cache.bK if not ab then ab={c=aa()}a.cache.bK=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bF()
local ae = a.bJ().Children
local af = a.b()
.ReplicatedStorage.EggTypes
local ag = a.bv()
local b = a.bK()
local c = a.bA()
local d = a.a8()
local e = d.AddListLayout
local f = 4
local g
local function h(i, j, k)
ac.Set(i, j, k)
end
return function(i)
if g then
g:Destroy()
g = nil
return
end
local j = ag(i.Screen, i.Main, "Materials")
g = j.Instance
local k = j.Box
local l = k.TextBox
local m = {}
for n, o in ae do
local p = ad.List[n]
local q = o.Children
if not q or #q == 0 then
continue
end
local r = Instance.new"Frame"
r.BackgroundColor3 = d.ObjectColor
r.BorderSizePixel = 0
r.Size = UDim2.new(1, -20, 0, 2)
r.Visible = n ~= 1
r.Parent = k
local s = Instance.new"Frame"
s.BackgroundTransparency = 1
s.Size = UDim2.new(1, -20, 0, #q * (20 + f) - f)
e(s, f)
s.Parent = k
table.insert(m, {
Name = string.lower(o.Title),
Divider = r,
Frame = s,
})
for t, u in q do
local v = u.Kind
if v == "switch" or v == "slider" then
local w = u.ID
local x = ac.Values[w]
local y
if v == "switch" then
local z = c(s, u.Title, w, x == true, h, u.Options)
y = z
if t == 1 then
local A = ad.EggType(p.Name)
local B = af:FindFirstChild(A .. "Icon")
if B and B:IsA"Decal"then
local C = Instance.new"ImageLabel"
C.BackgroundTransparency = 1
C.Image = B.Texture
C.Position = UDim2.fromOffset(25, 0)
C.Size = UDim2.fromOffset(20, 20)
C.Parent = z
local D = z.TextButton.TextLabel
D.Position = UDim2.fromOffset(50, 0)
end
end
elseif v == "slider" then
local z = if type(x) == "number" then x else u.Default or u.Min
y = b(s, u.Title, w, u.Min, u.Max, z, h, u.Options)
end
y.Size = UDim2.new(1, 0, 0, 20)
end
end
end
l:GetPropertyChangedSignal"Text":Connect(function()
local n = string.lower(l.Text)
local o = true
for p, q in m do
local r = string.find(q.Name, n, 1, true) ~= nil
q.Frame.Visible = r
q.Divider.Visible = r and not o
if r then
o = false
end
end
end)
j.Instance.Destroying:Once(function()
g = nil
end)
end
end a.bL=function()local ab=a.cache.bL if not ab then ab={c=aa()}a.cache.bL=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.b()
local ae = ad.TweenService
local af = a.bz()
local ag = a.a8()
local b = ag.AddCorner
local c = ag.AddPadding
local d = ag.AddListLayout
local e
local f
local g = `  {utf8.char(10003)}  `
local h = {
["Dandelion Field"] = "rbxassetid://2908769047",
["Sunflower Field"] = "rbxassetid://2908769405",
["Mushroom Field"] = "rbxassetid://2908769124",
["Clover Field"] = "rbxassetid://2908768973",
["Blue Flower Field"] = "rbxassetid://2908768899",
["Bamboo Field"] = "rbxassetid://2908768829",
["Spider Field"] = "rbxassetid://2908769301",
["Strawberry Field"] = "rbxassetid://2908769330",
["Pineapple Patch"] = "rbxassetid://2908769153",
["Stump Field"] = "rbxassetid://2908769372",
["Cactus Field"] = "rbxassetid://2908768937",
["Pumpkin Patch"] = "rbxassetid://2908769220",
["Pine Tree Forest"] = "rbxassetid://2908769190",
["Rose Field"] = "rbxassetid://2908818982",
["Mountain Top Field"] = "rbxassetid://2908769086",
["Coconut Field"] = "rbxassetid://2908769010",
["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
None = "rbxassetid://10747384394",
}
local i = {
["Paper Planter"] = "rbxassetid://8310368347",
["Ticket Planter"] = "rbxassetid://8346910600",
["Sticker Planter"] = "rbxassetid://15742519363",
["Festive Planter"] = "rbxassetid://8310370747",
["Plastic Planter"] = "rbxassetid://8284642158",
["Candy Planter"] = "rbxassetid://8284643507",
["Red Clay Planter"] = "rbxassetid://8284644329",
["Blue Clay Planter"] = "rbxassetid://8284645953",
["Tacky Planter"] = "rbxassetid://8284648621",
["Pesticide Planter"] = "rbxassetid://8284650236",
["Petal Planter"] = "rbxassetid://8284657454",
["Heat-Treated Planter"] = "rbxassetid://8284652694",
["Hydroponic Planter"] = "rbxassetid://8284655951",
["The Planter Of Plenty"] = "rbxassetid://8310373847",
None = "rbxassetid://10747384394",
}
local j = {
Blue = "rbxassetid://11782096305",
Red = "rbxassetid://11782094454",
White = "rbxassetid://11782092199",
Glitched = "rbxassetid://11782097887",
}
local function k()
if not e then
local l = Instance.new"Frame"
e = l
l.BackgroundTransparency = 1
l.ClipsDescendants = false
l.Size = UDim2.fromOffset(200, 20)
local m = Instance.new"TextButton"
m.Text = ""
m.AutoButtonColor = false
m.BackgroundColor3 = ag.ObjectColor
m.BorderSizePixel = 0
m.Font = Enum.Font.GothamBold
m.TextColor3 = Color3.fromRGB(200, 200, 200)
m.TextSize = 13
m.TextXAlignment = Enum.TextXAlignment.Left
m.Size = UDim2.new(1, 0, 0, 20)
b(m, 4)
m.Parent = l
local n = Instance.new"ImageLabel"
n.BackgroundTransparency = 1
n.Image = ag.Indicator
n.Rotation = 180
n.Position = UDim2.new(1, -20, 0, 3)
n.Size = UDim2.fromOffset(15, 15)
n.Parent = m
local o = Instance.new"Frame"
o.AnchorPoint = Vector2.new(1, 0.5)
o.AutomaticSize = Enum.AutomaticSize.X
o.BackgroundColor3 = ag.ObjectLightColor
o.BorderSizePixel = 0
o.Position = UDim2.new(1, -25, 0.5, 0)
o.Size = UDim2.fromOffset(0, 14)
o.Visible = false
b(o, 4)
c(o, { Left = 5, Right = 5 })
o.Parent = m
local p = Instance.new"TextLabel"
p.AutomaticSize = Enum.AutomaticSize.X
p.BackgroundTransparency = 1
p.Font = Enum.Font.GothamBold
p.TextColor3 = Color3.fromRGB(200, 200, 200)
p.TextSize = 11
p.Text = "0/0"
p.Size = UDim2.new(1, 0, 1, 0)
p.Parent = o
local q = Instance.new"Frame"
q.BackgroundColor3 = ag.ObjectColor
q.BorderSizePixel = 0
q.Position = UDim2.fromOffset(0, 24)
q.Size = UDim2.new(1, 0, 1, -20)
b(q, 4)
q.Parent = l
local r = Instance.new"TextBox"
r.BackgroundColor3 = ag.ObjectLightColor
r.BorderSizePixel = 0
r.Font = Enum.Font.GothamMedium
r.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
r.PlaceholderText = "Search..."
r.TextColor3 = Color3.fromRGB(200, 200, 200)
r.TextSize = 13
r.TextXAlignment = Enum.TextXAlignment.Left
r.Text = ""
r.Position = UDim2.fromOffset(4, 4)
r.Size = UDim2.new(1, -8, 0, 20)
r.Visible = false
b(r, 4)
c(r, { Left = 7 })
r.Parent = q
local s = Instance.new"ScrollingFrame"
s.BackgroundTransparency = 1
s.BorderSizePixel = 0
s.CanvasSize = UDim2.new()
s.ScrollBarThickness = 6
s.ScrollingDirection = Enum.ScrollingDirection.Y
s.ScrollingEnabled = false
s.Size = UDim2.fromScale(1, 1)
s.Visible = false
b(s, 4)
d(s, 0)
s.Parent = q
end
return (e
):Clone()
end
local function l()
if f then
return f:Clone()
end
local m = Instance.new"TextButton"
m.Text = ""
m.AutoButtonColor = false
m.BackgroundTransparency = 1
m.BorderSizePixel = 0
m.Font = Enum.Font.GothamBold
m.TextColor3 = Color3.fromRGB(200, 200, 200)
m.TextSize = 14
m.TextXAlignment = Enum.TextXAlignment.Left
m.Size = UDim2.new(1, 0, 0, 20)
b(m, 4)
f = m
return m:Clone()
end
local function m(n, o)
local p= {}
local q = {}
if type(n) == "table" then
local r = #n > 0
for s, t in n do
local u = if r then t else s
if type(u) == "string" and not p[u] then
p[u] = true
table.insert(q, u)
end
end
if not r then
table.sort(q)
end
end
if o and not p[o] then
table.insert(q, 1, o)
end
return q
end
return function(
n,
o,
p,
q,
r,
s,
t,
u
)
local v= t or {}
local w = m(q, v.Start)
if #w == (v.Start and 1 or 0) and v.Values then
w = m(v.Values(), v.Start)
end
local x = v.Indent == true
local y = v.Multiple == true or v.Blacklist == true
local z = v.Blacklist == true
local A = v.Clear == true
local B = k()
af.Bind(B, v.ShowIf)
local C = B.TextButton
local D = C.ImageLabel
local E = C.Frame
local F = E.TextLabel
local G = B.Frame
local H = G.ScrollingFrame
local I = G.TextBox
if v.Full then
B.Size = UDim2.new(1, -20, 0, 20)
elseif v.Width then
B.Size = UDim2.fromOffset(v.Width, 20)
end
if x then
local J = Instance.new"ImageLabel"
J.BackgroundTransparency = 1
J.Image = ag.IndentIcon
J.Position = UDim2.fromOffset(5, 4)
J.Size = UDim2.fromOffset(12, 12)
J.Parent = B
G.Position = UDim2.fromOffset(22, 24)
C.Position = UDim2.fromOffset(22, 0)
end
local J = false
local K = ""
local L = if A then nil else r
local M= {}
local N= {}
local function O(P)
if y then
local Q = type(L) == "table" and L[P] == true
return if z then not Q else Q
end
return L == P
end
local function P()
if y then
local Q = 0
for R, S in w do
if O(S) then
Q += 1
end
end
E.Visible = true
F.Text = `{Q}/{#w}`
C.Text = `   {o}`
else
local Q = if type(L) == "string" then L else nil
C.Text = if Q then `   {o}: {Q}` else `   {o}`
end
for Q, R in M do
local S = R.Name
local T = O(S)
local U = R:FindFirstChildOfClass"ImageLabel"
local V = if T then g else "      "
local W = if U and T then "     " else ""
R.Text = V .. W .. S
if U then
U.Position = UDim2.new(0, if T then 20 else 5, 0.5, -7.5)
end
end
end
local Q = 0
local function R()
Q = 0
for S, T in M do
local U = K == "" or string.find(N[S], K, 1, true) ~= nil
T.Visible = U
if U then
Q += 1
end
end
end
local function S(T, U)
local V = math.max(0, T - U)
H.CanvasSize = UDim2.fromOffset(0, T)
H.ScrollingEnabled = V > 0
H.CanvasPosition = Vector2.new(0, math.clamp(H.CanvasPosition.Y, 0, V))
end
local function T(U)
if J == U then return end
J = U
if not U then
K = ""
I.Text = ""
if I:IsFocused() then
I:ReleaseFocus()
end
end
ae:Create(D, ag.Tween08, {
Rotation = if U then 90 else 180,
}):Play()
local V = #w > 8
local W = if U then Q * 20 else 0
local X = math.min(W, 160)
H.Size = UDim2.new(1, 0, 0, X)
S(W, X)
H.Position = UDim2.fromOffset(0, if V then 28 else 0)
I.Visible = U and V
H.Visible = U
local Y = (if V then 28 else 0) + X
G.Size = UDim2.new(1, 0, 0, if U then Y else 0)
local Z = if U then 24 + Y else 20
if u then u(Z) end
local _ = ae:Create(B, ag.LayoutTween, {
Size = UDim2.new(B.Size.X.Scale, B.Size.X.Offset, 0, Z),
})
_:Play()
end
local function U(V, W)
if L ~= V then
L = V
P()
end
if W and s then
s(p, V)
end
end
local function V(W)
local X = O(W)
if y then
local Y = if type(L) == "table" then table.clone(L) else {}
Y[W] = if z == X then true else nil
U(Y, true)
else
T(false)
if A then
if s then
s(p, W)
end
elseif not X then
U(W, true)
end
end
end
if v.Values or #w > 8 then
I:GetPropertyChangedSignal"Text":Connect(function()
if J then
K = string.lower(I.Text)
R()
S(Q * 20, H.Size.Y.Offset)
end
end)
I.FocusLost:Connect(function(W)
if W and J and not y then
for X, Y in M do
if Y.Visible then
V(w[X])
break
end
end
end
end)
end
P()
local W = true
C.Activated:Connect(function()
if J then
T(false)
return
end
if v.Values then
local X = v.Values()
local Y = m(X, v.Start)
local Z = #Y ~= #w
if not Z then
for _, ah in Y do
if w[_] ~= ah then
Z = true
break
end
end
end
if Z then
w = Y
W = true
end
end
if W then
local ah = #w > 8
local X= {}
for Y, Z in M do
X[Z.Name] = Z
end
table.clear(M)
table.clear(N)
for Y, Z in w do
if ah then
N[Y] = string.lower(Z)
end
local _ = X[Z]
if _ then
_.LayoutOrder = Y
M[Y] = _
X[Z] = nil
else
local ai = l()
M[Y] = ai
ai.Name = Z
ag.BindMainColor(ai)
ai.LayoutOrder = Y
ai.Parent = H
if v.Field or v.Planter or v.Drives then
local aj = if v.Field then h[Z]
elseif v.Planter then i[Z]
else j[Z]
if aj then
local ak = Instance.new"ImageLabel"
ak.BackgroundTransparency = 1
ak.Image = aj
ak.Position = UDim2.new(0, if O(Z) then 20 else 5, 0.5, -7.5)
ak.Size = UDim2.fromOffset(15, 15)
ak.ZIndex = 2
ak.Parent = ai
end
end
ai.MouseEnter:Connect(function() ai.BackgroundTransparency = 0 end)
ai.MouseLeave:Connect(function() ai.BackgroundTransparency = 1 end)
ai.Activated:Connect(function()
V(Z)
end)
end
end
for ai, aj in X do aj:Destroy() end
W = false
P()
end
if #w > 0 then
R()
T(true)
end
end)
local ah = ac.GetEvents(p)
ah.Update = function(ai)
if not A then
U(ai)
end
end
ah.DropdownClose = function()
T(false)
end
B.Parent = n
return B
end
end a.bM=function()local ab=a.cache.bM if not ab then ab={c=aa()}a.cache.bM=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.m()
.StickerTypes
local ae = a.a8()
local af = a.bv()
local ag = a.bM()
local ah = a.b()
local ai = ah.TextService
local aj = ah.TweenService
local ak = ah.GuiService
local b = 4
local c = UDim2.fromScale(1, 1)
local d = UDim2.fromScale(1.3, 1.3)
local e = 0
local f= {}
return function(g, h)
local i = f[h]
if i then
i:Destroy()
f[h] = nil
return
end
local j = h == "stacker"
local k = if j then "stacker_stickers" else "discard_stickers"
local l = g.Screen
local m = af(l, g.Main, if j then "Stacker Stickers" else "Discard Stickers")
f[h] = m.Instance
local n = m.Box
local o = n.TextBox
local p= {}
for q, r in ad do
if
r.CosmeticType == "Sticker"
and not (r.Test or r.System or r.HiddenFromIndex)
and not string.find(q, "Star Sign", 1, true)
and (not j or r.StackBuffDesc)
then
table.insert(p, q)
end
end
table.sort(p, function(q, r)
local s = ad[q].SortID or math.huge
local t = ad[r].SortID or math.huge
return if s == t then q < r else s < t
end)
local q = Instance.new"Frame"
q.AutomaticSize = Enum.AutomaticSize.XY
q.BackgroundTransparency = 1
q.LayoutOrder = 2
q.Parent = n
local r = Instance.new"UIGridLayout"
r.CellSize = UDim2.fromOffset(52, 52)
r.CellPadding = UDim2.fromOffset(4, 4)
r.FillDirectionMaxCells = 20
r.HorizontalAlignment = Enum.HorizontalAlignment.Center
r.SortOrder = Enum.SortOrder.LayoutOrder
r.Parent = q
local s = Instance.new"TextLabel"
s.BackgroundColor3 = Color3.fromRGB(1, 1, 1)
s.BackgroundTransparency = 0.3
s.BorderSizePixel = 0
s.Font = Enum.Font.Highway
s.TextColor3 = Color3.new(1, 1, 1)
s.TextSize = 20
s.TextWrapped = true
s.Visible = false
s.ZIndex = 10
ae.AddCorner(s, 4)
ae.AddPadding(s, { Left = 5, Right = 5, Top = 3, Bottom = 3 })
s.Parent = l
local function t(u)
aj:Create(u.Icon, ae.Tween10, { Size = c }):Play()
s.Visible = false
end
local function u(v)
aj:Create(v.Icon, ae.Tween16, {
Size = d,
}):Play()
local w = if v.Buff then `{v.Name}\n{v.Buff}` else v.Name
local x = ai:GetTextSize(w, s.TextSize, s.Font, Vector2.new(500, 200))
s.Size = UDim2.fromOffset(x.X + 10, x.Y + 6)
local y = v.Button
local z = ak:GetGuiInset()
local A = y.AbsolutePosition + z
s.Position = UDim2.fromOffset(
A.X + y.AbsoluteSize.X / 2 - s.Size.X.Offset / 2,
A.Y - s.Size.Y.Offset - b
)
s.Text = w
s.Visible = true
end
local v= {}
local w = "All"
local function x()
local y = ac.Values[k]
local _=type(y) == "table"
local z = string.lower(o.Text)
for A, B in v do
local C = y[B.Name] == true
local D = string.find(B.SearchName, z, 1, true) ~= nil
local E = D
and (w == "All" or w == "Enabled" and C or w == "Disabled" and not C)
B.Check.Visible = C
B.Button.Visible = E
end
end
e += 1
local y = `sticker_modal_filter_{e}`
ag(n, "Filter", y, { "All", "Enabled", "Disabled" }, w, function(z, A)
if type(A) == "string" then
w = A
n.CanvasPosition = Vector2.zero
x()
end
end, { Width = 150 })
for z, A in ad do
if
A.CosmeticType ~= "Sticker"
or A.Test
or A.System
or A.HiddenFromIndex
or string.find(z, "Star Sign", 1, true)
then
continue
end
local B = Instance.new"ImageButton"
B.BackgroundTransparency = 1
B.LayoutOrder = A.SortID
local C = Instance.new"ImageLabel"
C.AnchorPoint = Vector2.new(0.5, 0.5)
C.BackgroundTransparency = 1
C.Image = A.Image
C.Position = UDim2.fromScale(0.5, 0.5)
C.Size = c
C.Parent = B
local D = Instance.new"TextLabel"
D.AnchorPoint = Vector2.new(1, 1)
D.BackgroundTransparency = 1
D.TextScaled = true
D.Text = "✅"
D.Position = UDim2.fromScale(1, 1)
D.Size = UDim2.fromScale(0.3, 0.3)
D.Parent = B
D.ZIndex = 2
local E= {
Button = B,
Icon = C,
Check = D,
Name = z,
SearchName = string.lower(z),
Buff = A.StackBuffDesc,
}
v[z] = E
B.Parent = q
B.MouseEnter:Connect(function()
u(E)
end)
B.MouseLeave:Connect(function()
t(E)
end)
B.Activated:Connect(function()
local F = ac.Values[k]
local _=type(F) == "table"
local G = table.clone(F)
G[z] = not G[z] or nil
ac.Set(k, G)
end)
end
o:GetPropertyChangedSignal"Text":Connect(function()
n.CanvasPosition = Vector2.zero
x()
end)
local z = ac.Subscribe(k, x)
x()
m.Instance.Destroying:Once(function()
f[h] = nil
z()
s:Destroy()
end)
end
end a.bN=function()local ab=a.cache.bN if not ab then ab={c=aa()}a.cache.bN=ab end return ab.c end end do local function aa()
local ab= {
{ title = "Bear morph", value = "morph" },
{ title = "Baby love", value = "love" },
{ title = "Scorching star aura", value = "scorching" },
{ title = "Inspire", value = "inspire" },
{ title = "Focus", value = "focus" },
{ title = "Red boost", value = "red" },
{ title = "Blue boost", value = "blue" },
{ title = "Duped tokens in field", value = "duped" },
{ title = "Marks in field", value = "marks" },
}
return ab
end a.bO=function()local ab=a.cache.bO if not ab then ab={c=aa()}a.cache.bO=ab end return ab.c end end do local function aa()a.g()
local ac = a.bI()
local ad = a.bO()
local ae= {}
local af = "smiley_"
for ag, ah in ad do
local ai = ah.title
local aj = ah.value
local ak= {
ac.Switch(ai, af .. aj, false),
}
if aj ~= "love" and aj ~= "morph" then
local b = if aj == "scorching" then 1 else 0
local c = if aj == "scorching" then 250 else 10
local d = if aj == "scorching" then 100 else 2
table.insert(ak, ac.Slider("Minimum", af .. aj .. "_min", b, c, d, {
Scale = true,
Indent = true,
ShowIf = { Id = af .. aj }
}))
end
table.insert(ae, ac.Folder(ai, ak))
end
return ac.Tab("Smiley Conditions", "", ae)
end a.bP=function()local ab=a.cache.bP if not ab then ab={c=aa()}a.cache.bP=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bz()
local ae = a.a8()
local af
return function(ag, ah, ai, aj)
if not af then
local ak = Instance.new"TextLabel"
af = ak
ak.BackgroundTransparency = 1
ak.Font = Enum.Font.GothamMedium
ak.TextColor3 = Color3.new(1, 1, 1)
ak.TextSize = 13
ak.TextXAlignment = Enum.TextXAlignment.Left
ak.TextTruncate = Enum.TextTruncate.AtEnd
ak.Size = UDim2.new(1, 0, 0, 17)
end
local ak = af:Clone()
ak.Text = ah
if ai then
ac.GetEvents(ai).Update = function(b)
if type(b) == "string" then
ak.Text = b
end
end
end
local b = ak
if aj and aj.Indent then
b = Instance.new"Frame"
b.BackgroundTransparency = 1
b.Size = ak.Size
local c = Instance.new"ImageLabel"
c.BackgroundTransparency = 1
c.Image = ae.IndentIcon
c.Position = UDim2.fromOffset(5, 2.5)
c.Size = UDim2.fromOffset(12, 12)
c.Parent = b
ak.Position = UDim2.fromOffset(22, 0)
ak.Size = UDim2.new(1, -22, 1, 0)
ak.Parent = b
end
ad.Bind(b, aj and aj.ShowIf)
b.Parent = ag
return ak
end
end a.bQ=function()local ab=a.cache.bQ if not ab then ab={c=aa()}a.cache.bQ=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bP().Children
local ae = a.bv()
local af = a.bK()
local ag = a.bA()
local ah = a.bQ()
local ai = a.bz()
local aj = a.a8()
local ak = aj.AddListLayout
local b = 4
local c
local function d(e, f, g)
ac.Set(e, f, g)
end
return function(e)
if c then
c:Destroy()
c = nil
return
end
local f = ae(e.Screen, e.Main, "Smiley Conditions")
c = f.Instance
local g = f.Box
g.TextBox:Destroy()
for h, i in ad do
local j = i.Children
if not j or #j == 0 then
continue
end
local k = Instance.new"Frame"
k.AutomaticSize = Enum.AutomaticSize.Y
k.BackgroundTransparency = 1
k.Size = UDim2.new(1, -20, 0, 0)
ak(k, b)
k.Parent = g
if h == 1 then
local l = ah(k, "Will always collect if smiley expires in less than 6 seconds")
l.AutomaticSize = Enum.AutomaticSize.Y
l.TextWrapped = true
end
for l, m in j do
local n = m.Kind
if n == "switch" or n == "slider" then
local o = m.ID
local p = ac.Values[o]
local q
if n == "switch" then
q = ag(k, m.Title, o, p == true, d, m.Options)
elseif n == "slider" then
local r = if type(p) == "number" then p else m.Default or m.Min
q = af(k, m.Title, o, m.Min, m.Max, r, d, m.Options)
end
q.Size = UDim2.new(1, 0, 0, 20)
end
end
local l
local m = false
local function n()
if m then
return
end
m = true
task.defer(function()
m = false
if k.Parent then
l(true)
end
end)
end
l = ai.Track(k, n).ApplyPending
end
f.Instance.Destroying:Once(function()
c = nil
end)
end
end a.bR=function()local ab=a.cache.bR if not ab then ab={c=aa()}a.cache.bR=ab end return ab.c end end do local function aa()
return {
"Red",
"Blue",
"White",
"Green",
"Black",
"Yellow",
"Scarlet",
"Cyan",
"Grey",
"Violet",
"Pink",
"Merigold",
"Periwinkle",
}
end a.bS=function()local ab=a.cache.bS if not ab then ab={c=aa()}a.cache.bS=ab end return ab.c end end do local function aa()a.g()
local ac = a.bI()
local ad = a.bS()
local ae = #ad
local af= {}
local ag = "blooms_"
for ah, ai in ad do
local aj = string.lower(ai)
local ak= {
ac.Switch(ai, ag .. aj, true),
ac.Slider("Priority", ag .. aj .. "_prio", 1, ae, 1, {
Scale = true,
Indent = true,
ShowIf = { Id = ag .. aj },
}),
}
table.insert(af, ac.Folder(ai, ak))
end
return ac.Tab("Bloom Priorities", "", af)
end a.bT=function()local ab=a.cache.bT if not ab then ab={c=aa()}a.cache.bT=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bT().Children
local ae = a.bv()
local af = a.bK()
local ag = a.bA()
local ah = a.bQ()
local ai = a.bz()
local aj = a.a8()
local ak = aj.AddListLayout
local b = 4
local c
local function d(e, f, g)
ac.Set(e, f, g)
end
return function(e)
if c then
c:Destroy()
c = nil
return
end
local f = ae(e.Screen, e.Main, "Bloom Priorities")
c = f.Instance
local g = f.Box
g.TextBox:Destroy()
for h, i in ad do
local j = i.Children
if not j or #j == 0 then
continue
end
local k = Instance.new"Frame"
k.AutomaticSize = Enum.AutomaticSize.Y
k.BackgroundTransparency = 1
k.Size = UDim2.new(1, -20, 0, 0)
ak(k, b)
k.Parent = g
if h == 1 then
ah(k, "Higher priority is farmed first.")
end
for l, m in j do
local n = m.Kind
if n == "switch" or n == "slider" then
local o = m.ID
local p = ac.Values[o]
local q
if n == "switch" then
q = ag(k, m.Title, o, p == true, d, m.Options)
elseif n == "slider" then
local r = if type(p) == "number" then p else m.Default or m.Min
q = af(k, m.Title, o, m.Min, m.Max, r, d, m.Options)
end
q.Size = UDim2.new(1, 0, 0, 20)
end
end
local l
local m = false
local function n()
if m then
return
end
m = true
task.defer(function()
m = false
if k.Parent then
l(true)
end
end)
end
l = ai.Track(k, n).ApplyPending
end
f.Instance.Destroying:Once(function()
c = nil
end)
end
end a.bU=function()local ab=a.cache.bU if not ab then ab={c=aa()}a.cache.bU=ab end return ab.c end end do local function aa()a.g()
local ac = a.bI()
local ad = a.bS()
local ae = #ad
local af= {}
local ag = "petals_"
for ah, ai in ad do
local aj = string.lower(ai)
local ak= {
ac.Switch(ai, ag .. aj, true),
ac.Slider("Priority", ag .. aj .. "_prio", 1, ae, 1, {
Scale = true,
Indent = true,
ShowIf = { Id = ag .. aj },
}),
}
table.insert(af, ac.Folder(ai, ak))
end
return ac.Tab("Petal Priorities", "", af)
end a.bV=function()local ab=a.cache.bV if not ab then ab={c=aa()}a.cache.bV=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bV().Children
local ae = a.bv()
local af = a.bK()
local ag = a.bA()
local ah = a.bQ()
local ai = a.bz()
local aj = a.a8()
local ak = aj.AddListLayout
local b = 4
local c
local function d(e, f, g)
ac.Set(e, f, g)
end
return function(e)
if c then
c:Destroy()
c = nil
return
end
local f = ae(e.Screen, e.Main, "Petal Priorities")
c = f.Instance
local g = f.Box
g.TextBox:Destroy()
for h, i in ad do
local j = i.Children
if not j or #j == 0 then
continue
end
local k = Instance.new"Frame"
k.AutomaticSize = Enum.AutomaticSize.Y
k.BackgroundTransparency = 1
k.Size = UDim2.new(1, -20, 0, 0)
ak(k, b)
k.Parent = g
if h == 1 then
ah(k, "Higher priority is farmed first.")
end
for l, m in j do
local n = m.Kind
if n == "switch" or n == "slider" then
local o = m.ID
local p = ac.Values[o]
local q
if n == "switch" then
q = ag(k, m.Title, o, p == true, d, m.Options)
elseif n == "slider" then
local r = if type(p) == "number" then p else m.Default or m.Min
q = af(k, m.Title, o, m.Min, m.Max, r, d, m.Options)
end
q.Size = UDim2.new(1, 0, 0, 20)
end
end
local l
local m = false
local function n()
if m then
return
end
m = true
task.defer(function()
m = false
if k.Parent then
l(true)
end
end)
end
l = ai.Track(k, n).ApplyPending
end
f.Instance.Destroying:Once(function()
c = nil
end)
end
end a.bW=function()local ab=a.cache.bW if not ab then ab={c=aa()}a.cache.bW=ab end return ab.c end end do local function aa()
local ab= {
{ Name = "Inspire", Icon = "rbxassetid://2000457501" },
{ Name = "Glob", Icon = "rbxassetid://177997841" },
{ Name = "Red Boost", Icon = "rbxassetid://1442859163" },
{ Name = "Blue Boost", Icon = "rbxassetid://1442863423" },
{ Name = "White Boost", Icon = "http://www.roblox.com/asset/?id=3877732821" },
{ Name = "Buzz Bomb", Icon = "rbxassetid://1442725244" },
{ Name = "Buzz Bomb+", Icon = "rbxassetid://1442725244" },
{ Name = "Red Bomb", Icon = "" },
{ Name = "Red Bomb+", Icon = "" },
{ Name = "Blue Bomb", Icon = "" },
{ Name = "Blue Bomb+", Icon = "" },
{ Name = "Focus", Icon = "rbxassetid://1629649299" },
{ Name = "Rage", Icon = "rbxassetid://1442700745" },
{ Name = "Honey Gift", Icon = "rbxassetid://1472135114" },
{ Name = "SnowFlake", Icon = "rbxassetid://6087969886" },
{ Name = "Treats", Icon = "rbxassetid://2028574353" },
}
return ab
end a.bX=function()local ab=a.cache.bX if not ab then ab={c=aa()}a.cache.bX=ab end return ab.c end end do local function aa()a.g()
local ac = a.bI()
local ad = a.bX()
local ae = #ad
local af= {}
local ag = "lobs_"
for ah, ai in ad do
local aj = ai.Name
local ak = aj:gsub(" ", "_"):lower()
local b= {
ac.Switch(aj, ag .. ak, true),
ac.Slider("Priority", ag .. ak .. "_prio", 1, ae, 1, {
Scale = true,
Indent = true,
ShowIf = { Id = ag .. ak },
}),
}
table.insert(af, ac.Folder(aj, b))
end
return ac.Tab("Lob Priorities", "", af)
end a.bY=function()local ab=a.cache.bY if not ab then ab={c=aa()}a.cache.bY=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bY().Children
local ae = a.bv()
local af = a.bK()
local ag = a.bA()
local ah = a.bQ()
local ai = a.bz()
local aj = a.a8()
local ak = aj.AddListLayout
local b = 4
local c
local function d(e, f, g)
ac.Set(e, f, g)
end
return function(e)
if c then
c:Destroy()
c = nil
return
end
local f = ae(e.Screen, e.Main, "Lob Priorities")
c = f.Instance
local g = f.Box
g.TextBox:Destroy()
for h, i in ad do
local j = i.Children
if not j or #j == 0 then
continue
end
local k = Instance.new"Frame"
k.AutomaticSize = Enum.AutomaticSize.Y
k.BackgroundTransparency = 1
k.Size = UDim2.new(1, -20, 0, 0)
ak(k, b)
k.Parent = g
if h == 1 then
ah(k, "Higher priority is farmed first.")
end
for l, m in j do
local n = m.Kind
if n == "switch" or n == "slider" then
local o = m.ID
local p = ac.Values[o]
local q
if n == "switch" then
q = ag(k, m.Title, o, p == true, d, m.Options)
elseif n == "slider" then
local r = if type(p) == "number" then p else m.Default or m.Min
q = af(k, m.Title, o, m.Min, m.Max, r, d, m.Options)
end
q.Size = UDim2.new(1, 0, 0, 20)
end
end
local l
local m = false
local function n()
if m then
return
end
m = true
task.defer(function()
m = false
if k.Parent then
l(true)
end
end)
end
l = ai.Track(k, n).ApplyPending
end
f.Instance.Destroying:Once(function()
c = nil
end)
end
end a.bZ=function()local ab=a.cache.bZ if not ab then ab={c=aa()}a.cache.bZ=ab end return ab.c end end do local function aa()
local ab = a.bI()
local ac = a.bB()
local ad= {}
for ae, af in ac do
table.insert(ad, af.Name)
end
return ab.Tab("Duped Tokens", "", {
ab.Folder("Duped Tokens", {
ab.Dropdown("Allowed Duped Tokens", "duped_tokens_wl", ad, {
Inspire = true,
Scratch = true,
["Festive Mark"] = true,
}, {
Multiple = true,
}),
}),
})
end a.b_=function()local ab=a.cache.b_ if not ab then ab={c=aa()}a.cache.b_=ab end return ab.c end end do local function aa()a.g()
local ac = a.bI()
local ad = a.m()
.MemoryMatchGameTypes
local ae= {}
for af, ag in ad do
local ah = ac.Folder(af, {
ac.Dropdown("Blacklisted Items", `memorymatch_bl_{af}`, {}, nil, {
Multiple = true,
Width = 250,
}),
})
table.insert(ae, ah)
end
return ac.Tab("Memory Match Items Blacklist", "", ae)
end a.b0=function()local ab=a.cache.b0 if not ab then ab={c=aa()}a.cache.b0=ab end return ab.c end end do local function aa()local ab = a.bI()
return ab.Tab("Stickers", "", {
ab.Folder("Stickers", {
ab.Dropdown("Stacker Stickers", "stacker_stickers", {}, nil, { Multiple = true }),
ab.Dropdown("Discard Stickers", "discard_stickers", {}, nil, { Multiple = true }),
}),
})end a.b1=function()local ab=a.cache.b1 if not ab then ab={c=aa()}a.cache.b1=ab end return ab.c end end do local function aa()
return {
Changelogs = a.bx(),
DupedTokens = a.bC(),
MemoryMatch = a.bE(),
Materials = a.bL(),
Stickers = a.bN(),
Smiley = a.bR(),
Blooms = a.bU(),
Petals = a.bW(),
Lobs = a.bZ(),
Schemas = {
a.b_(),
a.b0(),
a.bJ(),
a.b1(),
a.bP(),
a.bT(),
a.bV(),
a.bY(),
},
}
end a.b2=function()local ab=a.cache.b2 if not ab then ab={c=aa()}a.cache.b2=ab end return ab.c end end do local function aa()a.g()
local ac = a.br()
local ad = a.b2()
local ae = a.j()
local af = ae.State
local ag = ae.OnChange
return function(ah)
local function ai(aj)
ah.SetTitle(if type(aj) == "string" then aj else nil)
end
ag("window_title", ai)
ai(af.window_title)
local function aj(ak)
ah.SetMobileToggle(ak == true)
end
ag("mobile_toggle", aj)
aj(af.mobile_toggle)
if af.mobile_toggle and af.start_minimized then
ah.Main.Visible = false
end
local function ak(b)
ah.SetStatusOverlay(b == true)
end
ag("status_overlay", ak)
ak(af.status_overlay)
ag("battery_saver", ac.Refresh)
ag("fps_limit", ac.Refresh)
ac.Refresh()
local function b(c)
ah.SetScale(if type(c) == "number" then math.clamp(c, 50, 200) / 100 else 1)
end
ag("window_scale", b)
b(af.window_scale)
ag("duped_tokens_open", function()
ad.DupedTokens(ah)
end)
ag("smiley_open", function()
ad.Smiley(ah)
end)
ag("blooms_open", function()
ad.Blooms(ah)
end)
ag("petals_open", function()
ad.Petals(ah)
end)
ag("lobs_open", function()
ad.Lobs(ah)
end)
ag("memorymatch_bl_open", function()
ad.MemoryMatch(ah)
end)
ag("materials_open", function()
ad.Materials(ah)
end)
ag("sticker_stacker_open", function()
ad.Stickers(ah, "stacker")
end)
ag("sticker_discard_open", function()
ad.Stickers(ah, "discard")
end)
ag("changelogs_open", function()
ad.Changelogs(ah)
end)
end
end a.b3=function()local ab=a.cache.b3 if not ab then ab={c=aa()}a.cache.b3=ab end return ab.c end end do local function aa()a.k()
a.s()
a.Z()
a._()
a.aa()
a.ai()
a.aj()
a.a7()
a.bi()
a.bq()
return a.b3()
end a.b4=function()local ab=a.cache.b4 if not ab then ab={c=aa()}a.cache.b4=ab end return ab.c end end do local function aa()local ab = a.bI()
local ac = Color3.fromRGB(46, 140, 80)
return ab.Tab("Home", "rbxassetid://10723415903", {
ab.Folder("Farm", {
ab.Button("Start Farming", "quick_start", {
Big = true,
Color = ac,
ShowIf = { Id = "autofarm", Value = false },
}),
ab.Button("Stop Farming", "quick_stop", { Big = true, ShowIf = { Id = "autofarm" } }),
ab.Label("Now: nothing", "home_status"),
ab.Slider("Stop After (hours, 0 = never)", "stop_after", 0, 24, 0),
}, { Enabled = true }),
ab.Folder("Session", {
ab.Label("Uptime: 00:00:00", "uptime"),
ab.Label("Server Uptime: 00:00:00", "server_uptime"),
ab.Label("Session Honey: 0?", "session_honey"),
ab.Label("Honey Per Hour: 0?", "honey_per_hour"),
ab.Label("Honey Last Hour: 0?", "honey_last_hour"),
ab.Label("Today: 0", "home_today"),
ab.Button("Reset stats", "reset_stats"),
}, { Enabled = true }),
ab.Folder("Codes", {
ab.TextBox("Codes", "promo_codes", "38217 BeesBuzz123 FOURtunate 15MMembers", { Width = 200 }),
ab.Button("Redeem Codes", "codes_redeem"),
ab.Label"Some only work for members of the game's club.",
}),
ab.Folder("Your Hive", {
ab.Label("Reading your hive...", "home_tip"),
ab.Label("", "home_combo"),
ab.Label("", "home_balloon"),
}, { Right = true, Enabled = true }),
ab.Folder("Next Up", {
ab.Label("Reading the timers...", "next_ready"),
ab.Label("", "next_up1"),
ab.Label("", "next_up2"),
ab.Label("", "next_up3"),
ab.Label("", "next_up4"),
ab.Label("", "next_up5"),
}, { Right = true, Enabled = true }),
ab.Folder("Honey Per Day", {
ab.Label("Nothing yet", "honey_day1"),
ab.Label("", "honey_day2"),
ab.Label("", "honey_day3"),
ab.Label("", "honey_day4"),
ab.Label("", "honey_day5"),
ab.Label("", "honey_day6"),
ab.Label("", "honey_day7"),
}, { Right = true }),
ab.Folder("Credits", {
ab.Label"Script by chris12089",
ab.Label"Dashboard by rosegoldisntgay",
ab.Label"Thanks to everyone who donated!",
ab.Button("Copy Discord", "discord_copy"),
}, { Right = true, Enabled_D = true }),
})
end a.b5=function()local ab=a.cache.b5 if not ab then ab={c=aa()}a.cache.b5=ab end return ab.c end end do local function aa()
local ab= {
["Baby Love"] = 1472256444,
["Blue Boost"] = 1442863423,
Fetch=2319100769,
["Festive Gift"] = 1874564120,
Focus=1629649299,
Haste=65867881,
["Inflate Balloon"] = 8083436978,
Inspire=2000457501,
Melody=253828517,
Rage=1442700745,
["Red Boost"] = 1442859163,
["Summon Frog"] = 4528414666,
["Surprise Party"] = 8083943936,
["White Boost"] = 3877732821,
}
local function ac()	local ad = {}
for ae in ab do
table.insert(ad, ae)
end
table.sort(ad)
return ad
end
local function ad(ae)	local af = string.match(ae, "%d+")
return if af then tonumber(af) else nil
end
local function ae(af, ag)	if not ag then
return false
end
for ah, ai in af do
if ai and ab[ah] == ag then
return true
end
end
return false
end
return {
ICONS = ab,
Names = ac,
AssetId = ad,
IsPriority = ae,
}
end a.b6=function()local ab=a.cache.b6 if not ab then ab={c=aa()}a.cache.b6=ab end return ab.c end end do local function aa()local ab = a.bI()
local ac = a.n()local ad = a.b6()
local ae = a.m()
.IsBeesmas
local af = a.b()
local ag = af.Players
local ah = af.LocalPlayer
local function ai()	local aj = {}
for ak, b in ag:GetPlayers() do
if b ~= ah then
table.insert(aj, b.Name)
end
end
return aj
end
return ab.Tab("Farming", "rbxassetid://10723407389", {
ab.NavBar("Features", {
ab.Folder("Farming", {
ab.Dropdown("Field", "field", nil, "Dandelion Field", {
Field = true,
Values = ac.List,
}),
ab.Switch("Autofarm", "autofarm", false),
}, { Enabled = true }),
ab.Folder("Field Report", {
ab.Label"Pollen and honey per minute, without boosts:",
ab.Label("", "field_report1"),
ab.Label("", "field_report2"),
ab.Label("", "field_report3"),
ab.Label("", "field_report4"),
ab.Label("", "field_report5"),
ab.Switch("Auto Best Field", "best_field", false, {
Tooltip = "Tries every field below for 5 minutes, then farms the one that earns most",
}),
ab.Dropdown("Fields To Compare", "best_fields", ac.AllFields, nil, {
Field = true,
Multiple = true,
Width = 250,
Indent = true,
ShowIf = { Id = "best_field" },
}),
ab.Button("Clear Field Report", "field_report_clear", { Confirm = "Forget what was measured?" }),
}, { Enabled = true }),
ab.Folder("Face Settings", {
ab.Switch("Face Balloons During Tidal Surge", "face_balloons", false),
ab.Switch("Face Golden Balloons During Tidal Surge", "face_gballoons", false),
ab.Switch("Face Bubbles", "face_bubbles", false),
ab.Switch("Face Golden Bubbles", "face_gbubbles", false),
ab.Switch("Face Blooms", "face_blooms", false),
ab.Switch("Face Center", "face_center", false),
ab.Switch("Face Direction", "face_direction", false),
ab.Dropdown("Direction To Face", "face_direction_dir", { "North", "West", "South", "East" }, "North", {
ShowIf = { Id = "face_direction" },
}),
ab.Switch("Face Fires", "face_fires", false),
ab.Switch("Refresh Flames", "face_refresh", false, { Indent = true }),
ab.Dropdown("Face Method", "face_method", { "Shift Lock", "BodyGyro" }, "Shift Lock"),
}, { Right = true, Enabled_D = true }),
ab.Folder("Guiding Star Settings", {
ab.Switch("Farm Guiding Star", "guiding", false),
ab.Dropdown(
"Allowed Fields",
"guidingfieldsbl",
ac.AllFields,
nil,
{ Field = true, Multiple = true, Blacklist = true, Width = 250 }
),
}, { Enabled_D = true }),
ab.Folder("Follow Player", {
ab.Label"This will not work if both are true:",
ab.Label"- Hide other players is enabled",
ab.Label"- Websocket is disabled",
ab.Dropdown("Follow Player", "follow", nil, "None", { Start = "None", Values = ai }),
ab.Dropdown(
"Allowed Fields",
"follow_fields_bl",
ac.AllFields,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
ab.Switch("Place Sprinkler Only", "follow_sprinkler_only", false),
}),
ab.Folder("Badges", {
ab.Switch("Farm Badges", "badges", false),
ab.Dropdown(
"Allowed Badges",
"badges_bl",
ac.AllFields,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
ab.Dropdown("Priority", "badges_prio", {
"Highest Level",
"Lowest Level",
"Lowest Pollen Needed",
}, "Lowest Pollen Needed"),
ab.Switch("Auto Claim Badges", "badges_claim", false),
}),
}),
ab.NavBar("Tokens", {
ab.Folder("Tokens", {
ab.Switch("Farm Digital Smiley", "smiley", true, { Settings = "smiley_open" }),
ab.Switch("Farm Digital Duped Tokens", "duped_tokens", false, { Settings = "duped_tokens_open" }),
ab.Switch("Farm Honey Tokens", "honey_tokens", false),
ab.Dropdown("Priority Tokens", "priority_tokens", ad.Names(), nil, { Multiple = true }),
}, { Enabled = true }),
ab.Folder("Farm Settings", {
ab.Switch("Auto Gummy Star", "gummy_star", true),
ab.Switch("Farm Blooms", "blooms", false, { Settings = "blooms_open" }),
ab.Switch("Farm Petals", "petals", true, { Settings = "petals_open" }),
ab.Switch("Farm Lobs", "lobs", true, { Settings = "lobs_open" }),
ab.Switch("Farm Fuzz Bombs", "fuzzbombs", false),
ab.Switch("Farm Leaves", "leaves", false),
ab.Switch("Farm Marks", "marks", false),
ab.Switch("Farm Under Clouds", "clouds", true),
ab.Switch("Farm Under Balloons", "balloons", false),
}, { Right = true, Enabled_D = true }),
ab.Folder("Red", {
ab.Switch("Auto Scorching Star (0 = no limit)", "scorching", true),
ab.Slider("Maximum Scorching Score", "scorching_score", 0, 250, 250, {
Indent = true,
ShowIf = { Id = "scorching" },
}),
ab.Switch("Auto Line Up X-Flame (When >= 18)", "xflame", false),
ab.Slider("Minimum Scorching Tokens To Line Up", "xflame_tokens", 0, 29, 25, {
Indent = true,
ShowIf = { Id = "xflame" },
}),
ab.Switch("Farm Fires", "flames", false),
ab.Switch("Farm Precise", "precise", true),
ab.Switch("Farm Precise Mark", "precise_mark", true, {
Indent = true,
ShowIf = { Id = "precise" },
}),
ab.Switch("Stand In Mark To Build Scorching Boost Tokens", "precise_mark_stand", false, {
Indent = true,
ShowIf = { Id = "precise" },
}),
}, { Enabled_D = true }),
ab.Folder("Blue", {
ab.Switch("Auto Pop Star", "pop_star", true),
ab.Switch("Farm Bubbles", "bubbles", false),
}, { Enabled_D = true }),
ab.Folder("Coconuts & Showers", {
ab.Switch("Farm Combo Coconuts", "combo", true),
ab.Slider("Maximum Combo Amount", "combo_amount", 1, 100, 100),
ab.Label"Set this to 100 to always farm",
ab.Switch("Farm Coconuts", "coconuts", true),
ab.Switch("Farm Showers", "showers", true),
}, { Right = true, Enabled_D = true }),
}),
ab.NavBar("Convert", {
ab.Folder("Convert Settings", {
ab.Switch("Convert Honey", "convert_honey", true),
ab.Slider("Convert Honey At", "convert_honey_at", 1, 100, 100, {
Indent = true,
ShowIf = { Id = "convert_honey" },
}),
ab.Switch("Wait Before Converting", "convert_wait", false),
ab.Slider("Time To Wait (seconds)", "convert_wait_time", 1, 60, 15, {
Indent = true,
ShowIf = { Id = "convert_wait" },
}),
ab.Switch("Stand In Precise Crosshair", "convert_precise_stand", true),
ab.Slider("Stand In Precise Crosshair At", "convert_precise_stand_at", 1, 100, 75, {
Indent = true,
ShowIf = { Id = "convert_precise_stand" },
}),
ab.Switch("Stand In Coconut To Convert", "convert_coconut_stand", false),
ab.Slider("Stand In Coconut At", "convert_coconut_stand_at", 1, 100, 85, {
Indent = true,
ShowIf = { Id = "convert_coconut_stand" },
}),
ab.Switch("Use Coconuts", "convert_coconut_use", false, {
Indent = true,
ShowIf = { Id = "convert_coconut_stand" },
}),
ab.Slider("Use Coconut At", "convert_coconut_use_at", 1, 100, 85, {
Indent = true,
ShowIf = { Id = "convert_coconut_stand" },
}),
ab.Switch("Instant Convert", "convert_instant", false),
ab.Dropdown("Instant Convert Type", "convert_allowed_instants", {
"Honey Wreath",
"Micro Converter",
"Ticket Converters",
"Whirligig",
}, nil, { Multiple = true, Width = 250, ShowIf = { Id = "convert_instant" } }),
ab.Switch("Collect Festive Blessing", "convert_festive_gift", false),
ab.Switch("Convert Only When In Field", "convert_field", false),
ab.Switch("Convert After Field Boost", "convert_after_boost", false),
ab.Switch("Reset When Converting", "convert_reset", false),
}, { Enabled = true }),
ab.Folder("Balloon Settings", {
ab.Label("Balloon: reading...", "balloon_now"),
ab.Label("", "balloon_blessing"),
ab.Label("", "balloon_next"),
ab.Label("", "balloon_last"),
ab.Switch("Convert Hive Balloon", "convert_balloon", false, {
Tooltip = "A fully converted balloon gives Balloon Blessing for an hour: up to x4 capacity and x2.5 honey at hive",
}),
ab.Dropdown("When", "convert_balloon_when", {
"Smart",
"Blessing Timer",
"Every N Minutes",
"Balloon Size",
}, "Smart", { Width = 200, ShowIf = { Id = "convert_balloon" } }),
ab.Label("Smart: before the blessing ends, or for 8 more stacks.", nil, {
ShowIf = { Id = "convert_balloon_when", Value = "Smart", Also = "convert_balloon" },
}),
ab.Slider("Blessing Minutes Left", "convert_balloon_at", 5, 55, 30, {
Indent = true,
ShowIf = { Id = "convert_balloon_when", Value = "Blessing Timer", Also = "convert_balloon" },
}),
ab.Slider("Minutes Between Balloons", "convert_balloon_every", 5, 60, 30, {
Indent = true,
ShowIf = { Id = "convert_balloon_when", Value = "Every N Minutes", Also = "convert_balloon" },
}),
ab.TextBox("Pollen In The Balloon", "convert_balloon_size", "1T", {
Width = 200,
ShowIf = { Id = "convert_balloon_when", Value = "Balloon Size", Also = "convert_balloon" },
}),
ab.TextBox("Ignore Balloons Under", "convert_balloon_least", "0", {
Width = 200,
ShowIf = { Id = "convert_balloon" },
}),
ab.Switch("Not During A Star Or x2 Boost", "convert_balloon_hold", true, {
Tooltip = "Waits until it is over, unless the blessing would end before",
ShowIf = { Id = "convert_balloon" },
}),
ab.Switch("Also Whenever The Bag Is Converted", "convert_balloon_bag", false, {
ShowIf = { Id = "convert_balloon" },
}),
ab.Switch("Require Max Bubble Bloat", "convert_balloon_bloat", false, {
Indent = true,
ShowIf = { Id = "convert_balloon_bag" },
}),
ab.Switch("Use Enzymes For Converting Balloon", "convert_enzymes", false),
ab.Switch("Auto Honey Mask For Balloon", "convert_honey_mask", false),
ab.Switch("Auto Honey Mask For Honey Wreath", "convert_honey_mask_wreath", false, {
Tooltip = "Instant Convert also needs to be enabled with Honey Wreath selected",
ShowIf = { Id = ae },
}),
ab.Dropdown("Default Mask", "convert_default_mask", {
"Demon Mask",
"Diamond Mask",
"Gummy Mask",
"Bubble Mask",
"Fire Mask",
}, "Diamond Mask", { Width = 250 }),
}, { Right = true, Enabled_D = true }),
ab.Folder("Beesmas Settings", {
ab.Switch("Maintain Cool Breeze When Converting", "convert_cool_breeze", false),
ab.Switch("Use Snowflake To Convert", "convert_snowflake", false),
ab.Slider("Use Snowflake At", "convert_snowflake_at", 1, 100, 95, {
Indent = true,
ShowIf = { Id = "convert_snowflake" },
}),
}, { Right = true, Enabled_D = true, ShowIf = { Id = ae } }),
}),
ab.NavBar("Sprouts & Puffs", {
ab.Folder("Sprout Settings", {
ab.Switch("Farm Sprouts", "sprouts_enabled", false),
ab.Dropdown(
"Allowed Fields",
"sprouts_fields_bl",
ac.AllFields,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
ab.Dropdown("Sprout Rarity", "sprouts_rarity_bl", {
"Basic",
"Rare",
"Moon",
"Gummy",
"Epic+",
}, nil, { Multiple = true, Blacklist = true }),
ab.Switch("Auto Plant Sprouts", "sprouts_plant", false),
ab.Switch("Day Only", "sprouts_plant_day", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
ab.Switch("Night Only", "sprouts_plant_night", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
ab.Switch("Collect Tokens", "sprouts_collect", true, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
ab.TextBox("Amount To Plant", "sprouts_amount", nil, {
Number = true,
Clear = true,
Width = 178,
Indent = true,
ShowIf = { Id = "sprouts_plant" },
}),
ab.Label("Amount Left: 0?", "sprouts_left", { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
}, { Enabled = true }),
ab.Folder("Puffshrooms", {
ab.Switch("Farm Puffshrooms", "puffs_enabled", false),
ab.Switch("High Level Priority", "puffs_high_lvl_priority", false),
ab.Switch("Maintain 100x Blessing", "puffs_maintain", false),
ab.Slider("Minimum Level", "puffs_min_lvl", 1, 35, 1),
ab.Slider("Maximum Level", "puffs_max_lvl", 1, 35, 15),
ab.Slider("Minimum Time (seconds)", "puffs_min_time", 1, 60, 30),
ab.Dropdown("Minimum Rarity", "puffs_min_rarity", {
"Common",
"Rare",
"Epic",
}, "Common"),
ab.Dropdown("Field Priority", "puffs_field_prio", {
"None",
"Blue",
"Red",
"White",
"Custom",
}, "None"),
ab.Dropdown("Priority Fields", "puffs_priority_fields", ac.AllFields, nil, {
Field = true,
Multiple = true,
Indent = true,
ShowIf = { Id = "puffs_field_prio", Value = "Custom" },
}),
ab.Dropdown("Rare Hunt Rarity", "puffs_hunt_rarity", {
"Rare",
"Epic",
"Legendary",
"Mythic",
}, "Epic"),
ab.Slider("Hunt Rare After (breaks)", "puffs_hunt_after", 0, 30, 0),
ab.Dropdown(
"Allowed Fields",
"puffs_fields_bl",
ac.AllFields,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
}, { Right = true, Enabled_D = true }),
}),
})
end a.b7=function()local ab=a.cache.b7 if not ab then ab={c=aa()}a.cache.b7=ab end return ab.c end end do local function aa()local ab = a.bI()
local function ac(ad)
return ab.Button(`Set Up For A {ad} Hive`, `hive_setup_{string.lower(ad)}`, {
Confirm = `Change your farming options to the ones for a {ad} hive? Undo puts yours back`,
})
end
return ab.Tab("Hive", "rbxassetid://1472135114", {
ab.Folder("Your Hive", {
ab.Label("Reading your hive...", "hive_color"),
ab.Label("", "hive_levels"),
ab.Label("", "hive_gifted"),
ab.Label("", "hive_combos"),
}, { Enabled = true }),
ab.Folder("What To Improve", {
ab.Label("", "hive_advice1"),
ab.Label("", "hive_advice2"),
ab.Label("", "hive_advice3"),
ab.Label("", "hive_advice4"),
ab.Label("", "hive_advice5"),
ab.Label("", "hive_advice6"),
ab.Button("Read In Full", "hive_read"),
}, { Right = true, Enabled = true }),
ab.Folder("Farming Setup", {
ab.Label"Sets field, tokens, stars, RBC and nectars.",
ab.Label"Never turns on anything that spends items.",
ac"Red",
ac"Blue",
ac"White",
ab.Button("Undo Setup", "hive_undo"),
}, { Enabled = true }),
})
end a.b8=function()local ab=a.cache.b8 if not ab then ab={c=aa()}a.cache.b8=ab end return ab.c end end do local function aa()local ab = a.bI()
local ac = a.m()
.IsBeesmas
return ab.Tab("Combat", "rbxassetid://10734975692", {
ab.Folder("Combat", {
ab.Switch("Auto Stingers", "stingers", false),
ab.Dropdown("Stingers Whitelist", "stingers_wl", {
"Ant Challenge",
"Coconut Crab",
"Commando Chick",
"King Beetle",
"Mondo Chick",
"Robo Party",
"Snowbear",
"Stick Bug",
"Stump Snail",
"Tunnel Bear",
}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "stingers" } }),
ab.Switch("Auto Star Saw", "starsaw", false),
ab.Dropdown("Star Saw Whitelist", "starsaw_wl", {
"Ant Challenge",
"Commando Chick",
"Mondo Chick",
"Robo Party",
"Snowbear",
"Stick Bug",
"Stump Snail",
}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "starsaw" } }),
}, { Enabled = true }),
ab.Folder("Boss Timers", {
ab.Label("Commando Chick: ...", "timer_commando"),
ab.Label("Coconut Crab: ...", "timer_crab"),
ab.Label("Tunnel Bear: ...", "timer_tunnel"),
ab.Label("King Beetle: ...", "timer_beetle"),
ab.Label("Stump Snail: ...", "timer_snail"),
}, { Right = true, Enabled_D = true }),
ab.Folder("Mob Timers", {
ab.Label("Next: ...", "mob_next"),
ab.Label("Ladybug: ...", "mob_ladybug"),
ab.Label("Rhino Beetle: ...", "mob_beetle"),
ab.Label("Spider: ...", "mob_spider"),
ab.Label("Mantis: ...", "mob_mantis"),
ab.Label("Scorpion: ...", "mob_scorpion"),
ab.Label("Werewolf: ...", "mob_werewolf"),
ab.Switch("Tell When A Boss Is Ready", "boss_notify", false),
}, { Right = true, Enabled_D = true }),
ab.Folder("Bosses", {
ab.Switch("Auto Kill Tunnel Bear", "tunnel_bear", false),
ab.Switch("Auto Kill King Beetle", "king_beetle", false),
ab.Switch("Auto King Beetle Amulet", "amulet_kb", false),
ab.Switch("Auto Keep Old", "amulet_kb_old", false),
}),
ab.Folder("Monsters", {
ab.Switch("Auto Avoid Mobs", "avoid_mobs", true),
ab.Switch("Auto Kill Aphid", "aphid", true),
ab.Switch("Auto Kill Ladybug", "ladybug", false),
ab.Switch("Auto Kill Rhino Beetle", "beetle", false),
ab.Switch("Auto Kill Spider", "spider", false),
ab.Switch("Auto Kill Mantis", "mantis", false),
ab.Switch("Auto Kill Scorpion", "scorpion", false),
ab.Switch("Auto Kill Werewolf", "werewolf", false),
}),
ab.Folder("Vicious Bee", {
ab.Switch("Auto Kill Vicious Bee", "vicious", false),
ab.Switch(
"Daily Reward Only",
"vicious_daily",
false,
{ Indent = true, Tooltip = "Uses kills recorded by Atlas on this device since midnight UTC" }
),
ab.Switch("Gifted Vicious Only", "vicious_gifted", false, { Indent = true }),
ab.Switch("Ignore Daily If Gifted", "vicious_ignore", false, { Indent = true }),
ab.Slider("Min Level", "vicious_min", 1, 12, 1),
ab.Slider("Max Level", "vicious_max", 1, 12, 12),
}),
ab.Folder("Windy Bee", {
ab.Switch("Auto Kill Windy Bee", "windy", false),
ab.Slider("Min Level", "windy_min", 1, 25, 1),
ab.Slider("Max Level", "windy_max", 1, 25, 25),
ab.Switch("Stop Farming Degraded Loot", "windy_degrade", false),
ab.Slider("Max Daily Kills", "windy_max_kills", 1, 20, 5),
ab.Switch("Auto Donate Cloud Vials", "vials_donate", false, { Tooltip = "Auto toys also needs to be enabled" }),
ab.Slider("Min Amount To Donate", "vials_min", 1, 10, 5),
}, { Right = true }),
ab.Folder("Coconut Crab", {
ab.Switch("Auto Kill Coconut Crab", "crab", false),
ab.Switch("Auto Oil", "crab_oil", false),
}),
ab.Folder("Amulets", {
ab.Label"For every amulet that is chosen automatically.",
ab.Dropdown("If Mixed, Decide By", "amulet_prefer", {
"Red Pollen",
"Blue Pollen",
"White Pollen",
"Pollen",
"Capacity",
"Bee Attack",
"Convert",
"Critical",
"Honey",
"Movespeed",
}, nil, { Multiple = true }),
ab.Label"A lost passive is up to you, unless the new one is a higher tier.",
}),
ab.Folder("Mondo Chick", {
ab.Switch("Auto Kill Mondo Chick", "mondo", false),
ab.Switch("Collect Mondo Chick Loot", "mondo_loot", false),
ab.Slider("Time To Kill Mondo Chick At (minutes)", "mondo_time", 1, 15, 15),
ab.Switch("Prepare To Kill Mondo Chick", "mondo_prep", false),
ab.Slider("Time Before Spawning (seconds)", "mondo_prep_time", 1, 60, 20),
}),
ab.Folder("Stump Snail", {
ab.Switch("Train Stump Snail", "snail", false),
ab.Switch("Auto Shell Amulet", "amulet_snail", false),
ab.Switch("Auto Keep Old", "amulet_snail_old", false),
}, { Right = true }),
ab.Folder("Ant Challenge", {
ab.Switch("Auto Ant Challenge", "ant", false),
ab.Switch("Auto Buy Ant Pass", "ant_buy_pass", false),
ab.Switch("Auto Ant Amulet", "amulet_ant", false),
ab.Switch("Auto Keep Old", "amulet_ant_old", false),
}, { Right = true }),
ab.Folder("Beesmas", {
ab.Switch("Auto Snowbear", "snowbear", false),
ab.Switch("Auto Robo Party", "roboparty", false),
ab.Switch("Auto Spawn Robo Party", "roboparty_spawn", false),
ab.Dropdown("Mobs To Kill", "roboparty_mobs_bl", {
"Party Cogmower",
"Party Cogturret",
"Party Mechsquito",
"Party Mega Mechsquito",
}, nil, { Multiple = true, Blacklist = true }),
}, { Right = true, ShowIf = { Id = ac } }),
})
end a.b9=function()local ab=a.cache.b9 if not ab then ab={c=aa()}a.cache.b9=ab end return ab.c end end do local function aa()
return {
"Paper Planter",
"Plastic Planter",
"Candy Planter",
"Red Clay Planter",
"Blue Clay Planter",
"Tacky Planter",
"Pesticide Planter",
"Petal Planter",
"Heat-Treated Planter",
"Hydroponic Planter",
"The Planter Of Plenty",
}
end a.ca=function()local ab=a.cache.ca if not ab then ab={c=aa()}a.cache.ca=ab end return ab.c end end do local function aa()
local ab = a.bI()
local ac = a.n()
local ad = a.ca()
local ae = a.m()
.IsBeesmas
local af = {
"Black Bear",
"Mother Bear",
"Panda Bear",
"Science Bear",
"Dapper Bear",
"Onett",
"Spirit Bear",
"Brown Bear",
"Bucko Bee",
"Riley Bee",
"Honey Bee",
"Polar Bear",
}
return ab.Tab("Quests", "rbxassetid://10709781824", {
ab.Folder("Quests", {
ab.Switch("Auto Complete Quests", "quest_enabled", false),
ab.Switch("Do Quests From Everyone", "quest_all_npcs", false, {
Tooltip = "Same as turning on every bear and bee below. Beesmas quests also need Do Xmas Quests",
}),
ab.Switch("Claim Quests From Everyone", "quest_claim_all", false),
ab.Dropdown("Auto Claim Quests", "quest_claim", {
"Bee Bear",
"Black Bear",
"Brown Bear",
"Bucko Bee",
"Dapper Bear",
"Honey Bee",
"Mother Bear",
"Onett",
"Panda Bear",
"Polar Bear",
"Riley Bee",
"Science Bear",
"Spirit Bear",
}, nil, { Multiple = true }),
}, { Enabled = true }),
ab.Folder("Quest Settings", {
ab.Dropdown("Best Blue Field", "quest_best_blue_field", nil, "Auto", {
Field = true,
Start = "Auto",
Width = 250,
Values = ac.ListBlue,
}),
ab.Dropdown("Best Red Field", "quest_best_red_field", nil, "Auto", {
Field = true,
Start = "Auto",
Width = 250,
Values = ac.ListRed,
}),
ab.Dropdown("Best White Field", "quest_best_white_field", nil, "Auto", {
Field = true,
Start = "Auto",
Width = 250,
Values = ac.ListWhite,
}),
ab.Dropdown("Goo Method", "quest_goo_method", {
"Passive",
"Gumdrops",
}, "Gumdrops"),
ab.Switch("Do Xmas Quests", "quest_xmas", false, { ShowIf = { Id = ae } }),
ab.Switch("Prioritise Xmas Quests", "quest_xmas_prio", false, { ShowIf = { Id = ae } }),
ab.Switch("Farm Pollen", "quest_pollen", true),
ab.Switch("Farm Goo", "quest_goo", true),
ab.Switch("Farm Mobs", "quest_mobs", true),
ab.Switch("Farm Ants", "quest_ants", false, { Tooltip = "This uses the settings in Combat > Ant Challenge" }),
ab.Switch("Farm Rage Tokens", "quest_rage_tokens", true),
ab.Switch("Farm Puffshrooms", "quest_puffs", true),
ab.Switch("Farm Petals", "quest_petals", false),
ab.Switch("Farm Near Blooms", "quest_near_blooms", false, { Indent = true, ShowIf = { Id = "quest_petals" } }),
ab.Switch("Do Duped Tokens", "quest_duped_tokens", false),
ab.Switch("Do Wind Shrine", "quest_windshrine", false),
ab.Switch("Do Memory Match", "quest_memory_match", true),
ab.Switch("Share Jelly Beans", "quest_share_beans", false),
ab.Switch("Craft Items", "quest_craft", false, {
Tooltip = "Uses the Blender for quests that ask for it, with the cheapest recipe you can make",
}),
ab.Slider("Keep Of Each Ingredient", "quest_craft_keep", 0, 1000, 100, {
Indent = true,
ShowIf = { Id = "quest_craft" },
}),
ab.Switch("Use Items", "quest_items", false, {
Tooltip = "Uses items you have for quests that ask for it. Never uses Magic Beans, Loaded Dice, Star Jellies or wax",
}),
ab.Switch("Use Toys", "quest_toys", false),
ab.Switch("Use Tools", "quest_tools", false),
ab.Switch("Plant Planters", "quest_planters", false),
ab.Dropdown("Allowed Planters", "quest_allowed_planters", ad, nil, {
ShowIf = { Id = "quest_planters" },
Planter = true,
Multiple = true,
Width = 250,
}),
ab.Switch("Don't Harvest Smoking", "quest_planters_ignore_smoking", false, {
ShowIf = { Id = "quest_planters" },
}),
ab.Switch("One Quest Giver First", "quest_bear_priority", false),
ab.Dropdown("First", "quest_first_bear", af, "Brown Bear", {
Indent = true,
ShowIf = { Id = "quest_bear_priority" },
}),
}, { Right = true, Enabled_D = true }),
ab.Folder("Main Quest Toggles", {
ab.Switch("Auto Bee Bear", "quest_beebear", false, { ShowIf = { Id = ae } }),
ab.Switch("Auto Gummy Bear", "quest_gummybear", false, { ShowIf = { Id = ae } }),
ab.Switch("Auto Black Bear", "quest_blackbear", false),
ab.Switch("Auto Mother Bear", "quest_motherbear", false),
ab.Switch("Auto Panda Bear", "quest_pandabear", false),
ab.Switch("Auto Science Bear", "quest_sciencebear", false),
ab.Switch("Auto Dapper Bear", "quest_dapperbear", false),
ab.Switch("Auto Onett", "quest_onett", false),
ab.Switch("Auto Spirit Bear", "quest_spiritbear", false),
}),
ab.Folder("Repeatable Quest Toggles", {
ab.Switch("Auto Black Bear", "quest_blackbear2", false),
ab.Switch("Auto Brown Bear", "quest_brownbear", false),
ab.Switch("Auto Bucko Bee", "quest_buckobee", false),
ab.Switch("Auto Riley Bee", "quest_rileybee", false),
ab.Switch("Auto Honey Bee", "quest_honeybee", false),
ab.Switch("Auto Polar Bear", "quest_polarbear", false),
}),
ab.Folder("Feed Settings", {
ab.Switch("Feed Bees", "quest_feed_bees", false, {
Tooltip = "Feeds the treats a quest asks for to your lowest level bee",
}),
ab.Switch("Level Up Bees", "quest_level_bees", false, {
Tooltip = "Feeds plain Treats to the bee that is closest to the level a quest asks for",
}),
ab.Slider("Keep Treats", "quest_treats_keep", 0, 10000, 500, {
Indent = true,
ShowIf = { Id = "quest_level_bees" },
}),
ab.Switch("Purchase Treats To Level Up", "quest_treats", false, {
Tooltip = "10000 honey each, never for more than 5% of your honey at once",
Indent = true,
ShowIf = { Id = "quest_level_bees" },
}),
ab.Slider("Most Treats At Once", "quest_treats_most", 10, 10000, 1000, {
Indent = true,
ShowIf = { Id = "quest_treats" },
}),
ab.Switch("Use Royal Jelly", "quest_rj", false, {
Confirm = "A Royal Jelly turns a bee into another one. Only the types below are used, never a gifted or mutated bee",
ConfirmOn = "Enable",
}),
ab.Slider("Keep Royal Jelly", "quest_rj_keep", 0, 1000, 0, { Indent = true, ShowIf = { Id = "quest_rj" } }),
ab.Dropdown("Allowed Bees To RJ", "quest_rj_bee_bl", {
"BasicBee",
"BomberBee",
"BraveBee",
"BumbleBee",
"CoolBee",
"HastyBee",
"LookerBee",
"RadBee",
"RascalBee",
"StubbornBee",
}, nil, { Multiple = true, Blacklist = true }),
}, { Right = true }),
})
end a.cb=function()local ab=a.cache.cb if not ab then ab={c=aa()}a.cache.cb=ab end return ab.c end end do local function aa()return {
"Paper Planter",
"Ticket Planter",
"Sticker Planter",
"Festive Planter",
"Plastic Planter",
"Candy Planter",
"Red Clay Planter",
"Blue Clay Planter",
"Tacky Planter",
"Pesticide Planter",
"Petal Planter",
"Heat-Treated Planter",
"Hydroponic Planter",
"The Planter Of Plenty",
}
end a.cc=function()local ab=a.cache.cc if not ab then ab={c=aa()}a.cache.cc=ab end return ab.c end end do local function aa()
return {
"Plastic Planter",
"Candy Planter",
"Red Clay Planter",
"Blue Clay Planter",
"Tacky Planter",
"Pesticide Planter",
"Heat-Treated Planter",
"Hydroponic Planter",
"Petal Planter",
}
end a.cd=function()local ab=a.cache.cd if not ab then ab={c=aa()}a.cache.cd=ab end return ab.c end end do local function aa()a.g()
local ac = a.bI()
local ad = a.n()
local ae = a.q()
local af = a.cc()
local ag = a.cd()
local ah = { "None" }
for ai, aj in af do
table.insert(ah, aj)
end
local function ai(aj, ak, b)
if b then
return ac.Dropdown(aj, ak, nil, "Dandelion Field", { Field = true, Width = 250, Values = ad.List })
end
return ac.Dropdown(aj, ak, nil, "None", { Field = true, Start = "None", Width = 250, Values = ad.List })
end
local function aj(ak)
local b = `planters_manual_planter{ak}_`
local c= {
ac.Switch("Auto Harvest", b .. "harvest", false),
ac.Switch("Auto Plant", b .. "plant", false),
}
if ak == 1 then
table.insert(c, ac.Switch("Farm In Field", "planters_manual_farm_field", false))
end
table.insert(c, ac.Switch("Don't Harvest Smoking", b .. "ignore_smoking", false))
table.insert(
c,
ac.Dropdown("Planter", b .. "planter", af, "Plastic Planter", { Planter = true, Width = 250 })
)
for d = 1, 4 do
table.insert(
c,
ai(`Field {d}`, b .. "field" .. d, d == 1)
)
end
table.insert(c, ac.Switch("Harvest At Percentage", b .. "harvest_at_percentage", true))
table.insert(c, ac.Slider("Harvest At", b .. "harvest_at", 1, 100, 100))
table.insert(c, ac.Switch("Harvest After Time", b .. "harvest_after_time", false))
table.insert(c, ac.Slider("Time To Harvest (hours)", b .. "time_to_harvest", 1, 16, 4))
return ac.Folder(`Planter {ak}`, c, {
ShowIf = { Id = "planters_method", Value = "Manual" },
})
end
local function ak(b)
local c = `planters_cycles_cycle{b}_`
local d= {
ac.Switch("Harvest At Percentage", c .. "harvest_at_percentage", true),
ac.Slider("Harvest At", c .. "harvest_at", 1, 100, 100),
ac.Switch("Harvest After Time", c .. "harvest_after_time", false),
ac.Slider("Time To Harvest (hours)", c .. "time_to_harvest", 1, 6, 2),
ac.Switch("Don't Harvest Smoking", c .. "ignore_smoking", false),
}
for e = 1, 3 do
table.insert(d, ac.Space(5))
table.insert(d, ac.Label(`Planter {e}`))
table.insert(
d,
ac.Dropdown("Planter", c .. "planter" .. e, ah, "None", {
Planter = true,
Width = 250,
})
)
table.insert(d, ai("Field", c .. "field" .. e, true))
end
return ac.Folder(`Cycle {b}`, d, {
ShowIf = { Id = "planters_method", Value = "Cycles" },
})
end
return ac.Tab("Planters", "rbxassetid://10747362748", {
ac.Folder("Planters", {
ac.Switch("Auto Planters", "planters_enabled", false),
ac.Dropdown("Method", "planters_method", { "Manual", "Nectar", "Cycles" }, "Manual", { Width = 250 }),
}, { Enabled = true }),
ac.Folder("Planter Timers", {
ac.Label("Planter 1: 0?", "planter_timer1"),
ac.Label("", "planter_info1", { Indent = true }),
ac.Label("Planter 2: 0?", "planter_timer2"),
ac.Label("", "planter_info2", { Indent = true }),
ac.Label("Planter 3: 0?", "planter_timer3"),
ac.Label("", "planter_info3", { Indent = true }),
ac.Label("", "planter_next"),
ac.Switch("Tell When A Planter Is Ready", "planters_notify", false),
}, { Right = true, Enabled = true }),
ac.Folder("Nectar Timers", {
ac.Label("Comforting: 0?", "nectar_comforting"),
ac.Label("Motivating: 0?", "nectar_motivating"),
ac.Label("Satisfying: 0?", "nectar_satisfying"),
ac.Label("Refreshing: 0?", "nectar_refreshing"),
ac.Label("Invigorating: 0?", "nectar_invigorating"),
}, { Right = true, Enabled_D = true }),
ac.Folder(
"Nectar",
(function()
local b= {
ac.Switch("Farm In Field", "planters_nectar_farm_field", false),
ac.Switch("Don't Harvest Smoking", "planters_nectar_ignore_smoking", false),
ac.Switch("Ignore Field Degradation", "planters_nectar_ignore_field_degradation", true),
ac.Dropdown("Preset", "planters_nectar_preset", { "Blue", "Red", "White", "Custom" }, "Custom", {
Width = 250,
}),
ac.Dropdown("Allowed Planters", "planters_nectar_allowed_planters", af, nil, {
Multiple = true,
Width = 250,
}),
ac.Dropdown("Allowed Fields", "planters_nectar_fields_bl", ad.AllFields, nil, {
Field = true,
Multiple = true,
Blacklist = true,
Width = 250,
}),
ac.Switch("Harvest At Percentage", "planters_nectar_harvest_at_percentage", false),
ac.Slider("Harvest At", "planters_nectar_harvest_at", 1, 100, 100),
ac.Switch("Harvest After Time", "planters_nectar_harvest_after_time", true),
ac.Slider("Time To Harvest (hours)", "planters_nectar_time_to_harvest", 1, 6, 2),
}
for c, d in ae do
local e = string.lower(d)
table.insert(b, ac.Switch(`Farm {d} Nectar`, `planters_nectar_{e}`, false))
table.insert(b, ac.Slider("Priority", `planters_nectar_{e}_p`, 1, 5, c))
table.insert(b, ac.Slider("Minimum (hours)", `planters_nectar_{e}_min`, 1, 24, 16))
end
table.insert(b, ac.Label"Priority 1 is more important")
return b
end)(),
{
ShowIf = { Id = "planters_method", Value = "Nectar" },
Enabled_D = true,
}
),
ac.Folder("Monthly Rewards", {
ac.Label"This is not done yet",
ac.Switch("Auto Monthly Rewards", "planters_rewards_enabled", false),
ac.Switch("Farm Swirled Wax", "planters_rewards_swirled", false),
ac.Dropdown("Swirled Wax Planters", "planters_rewards_swirled_p", ag, nil, {
Planter = true,
Multiple = true,
}),
ac.Switch("Farm Caustic Wax", "planters_rewards_caustic", false),
ac.Dropdown("Caustic Wax Planters", "planters_rewards_caustic_p", ag, nil, {
Planter = true,
Multiple = true,
}),
ac.Button("Configure Rewards", "planters_rewards_open"),
ac.Button("Print Timers", "planters_rewards_print_timers"),
}, { Right = true, Enabled_D = true }),
aj(1),
aj(2),
aj(3),
ak(1),
ak(2),
ak(3),
ak(4),
ak(5),
})
end a.ce=function()local ab=a.cache.ce if not ab then ab={c=aa()}a.cache.ce=ab end return ab.c end end do local function aa()
local ab = a.bI()
local ac = a.ah()
local ad = a.n()
local ae = a.q()
local af = a.m()
.IsBeesmas
return ab.Tab("Toys", "rbxassetid://10747361919", {
ab.NavBar("Toys", {
ab.Folder("Toys", {
ab.Switch("Auto Toys", "toys_enabled", false),
ab.Switch("Auto Honeystorm", "honeystorm", false),
ab.Switch("Auto Wealth Clock", "wealth_clock", false),
ab.Switch("Auto Sprout Summoner", "sprout_summoner", false),
ab.Switch("Auto Meteor Shower", "meteor", false, { Cannon = true }),
}, { Enabled = true }),
ab.Folder("Dispensers", {
ab.Switch("Auto Blueberry Dispenser", "dispenser_blueberry", false, { Group = true }),
ab.Switch("Auto Honey Dispenser", "dispenser_honey", false, { Group = true }),
ab.Switch("Auto Strawberry Dispenser", "dispenser_strawberry", false, { Group = true }),
ab.Switch("Auto Treat Dispenser", "dispenser_treat", false, { Group = true }),
ab.Switch("Auto Coconut Dispenser", "dispenser_coconut", false),
ab.Switch("Auto Ant Pass Dispenser", "dispenser_antpass", false),
ab.Switch("Auto Robo Pass Dispenser", "dispenser_robopass", false),
ab.Switch("Auto Royal Jelly Dispenser", "dispenser_royaljelly", false, { Cannon = true }),
ab.Switch("Auto Glue Dispenser", "dispenser_glue", false),
}, { Right = true, Enabled_D = true }),
ab.Folder("Beesmas", {
ab.Switch("Auto Beesmas Feast", "beesmas_feast", false, { ShowIf = { Id = af } }),
ab.Switch("Auto Candles", "candles", false),
ab.Switch("Auto Gingerbread House", "gingerbread_house", false),
ab.Switch("Auto Onett's Lid Art", "onett_lid_art", false),
ab.Switch("Auto Samovar", "samovar", false),
ab.Switch("Auto Stockings", "stockings", false),
ab.Switch("Auto Snow Machine", "snow_machine", false),
ab.Button("Check Gingerbread House", "check_gingerbread_house"),
}, { Right = true }),
ab.Folder("Memory Match", {
ab.Switch("Auto Memory Match", "memorymatch_basic", false),
ab.Switch("Auto Mega Memory Match", "memorymatch_mega", false),
ab.Switch("Auto Night Memory Match", "memorymatch_night", false),
ab.Switch("Auto Extreme Memory Match", "memorymatch_extreme", false),
ab.Switch("Auto Winter Memory Match", "memorymatch_winter", false, { ShowIf = { Id = af } }),
ab.Button("Configure Item Blacklist", "memorymatch_bl_open"),
}),
ab.Folder("Gummy Beacon", {
ab.Switch("Auto Gummy Beacon", "gummy_beacon", false),
ab.Switch("Auto Activate", "gummy_beacon_activate", false),
ab.Dropdown("Allowed Fields", "gummy_beacon_fields_bl", nil, {}, {
Field = true,
Multiple = true,
Blacklist = true,
Values = ad.List,
}),
}, { Right = true }),
}),
ab.NavBar("Field Boosts", {
ab.Folder("Boosters", {
ab.Switch("Auto Boosters", "boosters_enabled", false),
ab.Switch(
"Require Field Booster",
"boosters_required",
false,
{ Tooltip = "Requires a field booster before using any other boosters" }
),
ab.Dropdown(
"Allowed Fields",
"boosters_fields_bl",
nil,
{},
{ Field = true, Multiple = true, Blacklist = true, Values = ad.List }
),
ab.Dropdown("Allowed Boosters", "boosters_allowed", {
"Field Booster",
"Blue Field Booster",
"Red Field Booster",
"Loaded Dice",
"Smooth Dice",
"Field Dice",
"Glitter",
}, nil, { Multiple = true }),
ab.Switch("Farm Boosted Field", "boosters_farm", false, {
Tooltip = "Farms an allowed field while it has more boost stacks than the chosen field",
}),
ab.Switch("Strong Boost Before Errands", "boosters_first", false, {
Tooltip = "With 2 or more boost stacks, mobs, planters, toys, claims and quests wait until the boost ends",
}),
ab.Slider("Minimum Field Boost To Farm", "boosters_min", 1, 4, 1),
ab.Slider("Wanted Field Boost", "boosters_wanted", 1, 4, 1),
ab.Slider("Min Time Left To Roll Dice", "boosters_dice_time", 0, 120, 90),
ab.Slider("Keep Dice Of Each Kind", "boosters_dice_keep", 0, 100, 0),
ab.Label"Rolls the allowed dice, 12 in 15 minutes at most.",
}, { Enabled = true }),
ab.Folder("Wind Shrine", {
ab.Switch("Auto Wind Shrine", "windshrine", false),
ab.Switch("Farm Winds", "winds_farm", false),
ab.Dropdown(
"Allowed Fields",
"winds_fields_bl",
nil,
{},
{ Field = true, Multiple = true, Blacklist = true, Values = ad.List }
),
ab.TextBox("Item Name", "windshrine_item", "Gumdrops", { Width = 200 }),
ab.TextBox("Amount", "windshrine_amount", 1, { Width = 200, Number = true }),
ab.Button("Check Favour", "windshrine_check_favour"),
}, { Right = true, Enabled_D = true }),
}),
ab.NavBar("Items", {
ab.Folder("Stickers", {
ab.Switch("Auto Sticker Stacker", "stacker", false, {
Confirm = "Spend Tickets, and the stickers you chose, for the Sticker Stack boost?",
ConfirmOn = "Enable",
}),
ab.Switch(
"Use Tickets If No Sticker",
"stacker_tickets",
true,
{ Tooltip = "The boost costs 25 Tickets every time" }
),
ab.Slider("Keep Tickets", "stacker_keep_tickets", 0, 5000, 100),
ab.Button("Configure Stickers", "sticker_stacker_open"),
ab.Switch("Auto Discard Stickers", "stacker_discard", false, {
Confirm = "Permanently discard unplaced stickers selected in Configure Stickers (Discard)?",
}),
ab.Slider("Keep Of Each", "discard_keep", 0, 20, 1),
ab.Button("Configure Stickers (Discard)", "sticker_discard_open"),
ab.Switch("Collect Hidden Stickers", "hidden_stickers", false, {
Tooltip = "Walks to stickers that are hidden around the map and clicks them",
}),
ab.Switch("Auto Sticker Printer", "printer", false),
ab.Dropdown("Egg Types", "printer_eggs", {
"Basic Egg",
"Silver Egg",
"Gold Egg",
"Diamond Egg",
"Mythic Egg",
"Star Egg",
"Gifted Silver Egg",
"Gifted Gold Egg",
"Gifted Diamond Egg",
"Gifted Mythic Egg",
}, nil, { Multiple = true }),
}, { Enabled = true }),
ab.Folder("Dapper Bear Shop", {
ab.Switch("Auto Buy Beequips", "dapper", false, {
Confirm = "Buy the beequips you chose whenever Dapper Bear sells them?",
ConfirmOn = "Enable",
}),
ab.Dropdown("Beequips To Buy", "dapper_beequips", nil, {}, { Multiple = true, Values = ac.Names }),
ab.Slider("Keep Tickets", "dapper_keep_tickets", 0, 5000, 500),
ab.Button("Show What Is For Sale", "dapper_show"),
ab.Switch("Auto Delete Beequips", "bq_del", false),
ab.Button("Configure Delete", "bqs_del_open"),
ab.Switch("Show Real Potential", "bq_real_pot", false),
ab.Switch("Show Wax Predictor", "bq_wax_predictor", false),
}, { Right = true, Enabled_D = true }),
}),
ab.NavBar("Crafting", {
ab.Folder("Materials", {
ab.Switch("Auto Materials", "materials", false),
ab.Button("Configure Materials", "materials_open"),
}, { Enabled = true }),
ab.Folder("Nectar Condenser", {
ab.Switch("Auto Nectar Condenser", "condenser", false),
ab.Dropdown("Nectars", "condenser_nectars", ae, nil, { Multiple = true }),
ab.Slider("Only From (hours)", "condenser_hours", 12, 24, 23, {
Tooltip = "A vial takes 12 hours. Near 24 hours more nectar would be wasted anyway",
}),
}, { Right = true, Enabled_D = true }),
}),
})
end a.cf=function()local ab=a.cache.cf if not ab then ab={c=aa()}a.cache.cf=ab end return ab.c end end do local function aa()
local function ab(ac)
return ac.Limit ~= nil and ac.Bought >= ac.Limit
end
local function ac(
ad,
ae,
af
)
local ag = {}
for ah, ai in ad.Cost do
local aj = ai + (af[ah] or 0) - (ae[ah] or 0)
if aj > 0 then
ag[ah] = aj
end
end
return ag
end
local function ad(
ae,
af,
ag,
ah
)
for ai, aj in ae do
if af[aj.Name] and not ab(aj) and next(ac(aj, ag, ah)) == nil then
return aj
end
end
return nil
end
local function ae(af, ag)
local ah= {}
for ai, aj in af do
if ag[aj.Name] and not ab(aj) then
for ak, b in aj.Cost do
ah[ak] = (ah[ak] or 0) + b
end
end
end
return ah
end
return {
SoldOut = ab,
Shortage = ac,
Next = ad,
Total = ae,
}
end a.cg=function()local ab=a.cache.cg if not ab then ab={c=aa()}a.cache.cg=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.b()
local ae = a.ag()
local af = a.j().State
local ag = a.cg()
local ah= ae(ad.ReplicatedStorage:FindFirstChild"BundleTypes")
local function ai()
return if ah then ah.XMAS_SORTED_LIST_26 or {} else {}
end
local function aj()
local ak = ac.Cache().Totals.Bundles or {}
local b = workspace:GetServerTimeNow()
local c= {}
for d, e in ai() do
local f= ah.Get(e)
if not f or type(f.Cost) ~= "table" or f.Expiration and f.Expiration <= b then
continue
end
local g= {}
for h, i in f.Cost do
local j = i.Type or i.Category
g[j] = (g[j] or 0) + i.Amount
end
table.insert(c, {
ID = e,
Name = f.DisplayName,
Cost = g,
Limit = f.Limit,
Bought = ak[f.Tag] or 0,
})
end
return c
end
local function ak()
local b = {}
for c, d in aj() do
if not ag.SoldOut(d) then
b[d.Name] = true
end
end
return b
end
local function b()
return {
Snowflake = af.catalog_keep_snowflakes,
GingerbreadBear = af.catalog_keep_gingerbread,
}
end
local function c()
return ag.Next(aj(), af.catalog_items, ac.Cache().Eggs, b())
end
local function d()
return ag.Total(aj(), af.catalog_items)
end
local function e(f)
return ac.Event.ItemPackageEvent("Purchase", {
Category = "Bundle",
Type = f.ID,
Amount = 1,
}) == true
end
return {
Offers = aj,
Names = ak,
Next = c,
Total = d,
Buy = e,
}
end a.ch=function()local ab=a.cache.ch if not ab then ab={c=aa()}a.cache.ch=ab end return ab.c end end do local function aa()
local ab = 5
local ac = 10
local function ad(ae, af)
return ae * 100 + af
end
local function ae(af, ag)
return if af % 2 == 0 then ag * 2 + 1 else ag * 2
end
local function af(ag, ah)
local ai = {}
if ah.Gifted then
table.insert(ai, "Gifted")
end
if ag.Mutation then
table.insert(ai, ag.Mutation)
end
table.insert(ai, `{ah.Type} Bee`)
return table.concat(ai, " ")
end
local function ag(ah, ai, aj)
if not aj or aj.Type ~= ai.Type or ai.Gifted and not aj.Gifted then
return false
end
local ak = ah.Mutation
return not ak or aj.Mutations ~= nil and aj.Mutations[ak] == true
end
local function ah(
ai,
aj,
ak
)
local b = ai[1]
if not b then
return nil
end
local c = ae(aj, ak) - ae(b.X, b.Y)
local d = {}
for e, f in ai do
local g = aj + f.X - b.X
local h = ae(f.X, f.Y) + c
if g % 2 == 0 then
h -= 1
end
local i = h / 2
if i % 1 ~= 0 or g < 1 or g > ab or i < 1 or i > ac then
return nil
end
d[e] = { X = g, Y = i }
end
return d
end
local function ai(
aj,
ak,
b,
c
)
local d= {}
local e = {}
local f= { Name = ak.Name, Swaps = {}, Missing = {}, LowLevel = 0 }
for g, h in b do
local i = ad(h.X, h.Y)
if c[i] then
return nil
end
local j = aj[i]
if ag(ak, ak.Slots[g], j) then
d[i] = true
else
table.insert(e, g)
end
end
local g = table.clone(aj)
for h, i in e do
local j = b[i]
local k = ad(j.X, j.Y)
if ag(ak, ak.Slots[i], g[k]) then
d[k] = true
continue
end
local m ,l=(-1)
for n = 1, ab do
for o = 1, ac do
local p = ad(n, o)
local q = g[p]
if d[p] or c[p] or not ag(ak, ak.Slots[i], q) then
continue
end
local r = math.min((q ).Level, ak.Level)
if r > m then
l = p
m = r
end
end
end
if not l then
table.insert(f.Missing, af(ak, ak.Slots[i]))
continue
end
local n = g[l]
g[l] = g[k]
g[k] = n
d[k] = true
table.insert(f.Swaps, {
FromX = l // 100,
FromY = l % 100,
ToX = j.X,
ToY = j.Y,
Bee = n.Type,
})
end
for h, i in b do
local j = g[ad(i.X, i.Y)]
if j and j.Level < ak.Level and ag(ak, ak.Slots[h], j) then
f.LowLevel += 1
end
end
return f
end
local function aj(ak, b)
if not b then
return true
elseif #ak.Missing ~= #b.Missing then
return #ak.Missing < #b.Missing
elseif ak.LowLevel ~= b.LowLevel then
return ak.LowLevel < b.LowLevel
end
return #ak.Swaps < #b.Swaps
end
local function ak(b, c, d)
local e
for f = 1, ab do
for g = 1, ac do
local h = ah(c.Slots, f, g)
local i = if h then ai(b, c, h, d) else nil
if i and aj(i, e) then
e = i
end
end
end
return e
end
local function b(
c,
d,
e,
f
)
local g = {}
for h, i in d do
local j = if f[i.Name] then nil else ak(c, i, e)
if j then
table.insert(g, j)
end
end
table.sort(g, function(h, i)
if aj(h, i) then
return true
end
return not aj(i, h) and h.Name < i.Name
end)
return g
end
local function c(
d,
e,
f,
g,
h
)
local i = next(f) == nil
local j
for k, l in d do
local m = #l.Swaps
if
#l.Missing > 0
or l.LowLevel > 0
or m == 0
or m > e
or not (i or f[l.Name])
or j and not g[l.Name]
or h and not h(l)
then
continue
end
if g[l.Name] then
return l
end
j = l
end
return j
end
local function d(e, f, g, h)
local i = ad(g, h)
local j = 0
for k, l in e do
if not l[i] then
continue
end
local m, n = 0, 0
for o in l do
n += 1
if o == i or f[o] then
m += 1
end
end
j = math.max(j, m / n)
end
return j
end
local function e(f)
if #f.Missing > 0 then
return `{f.Name}: needs {table.concat(f.Missing, ", ")}`
elseif f.LowLevel > 0 then
return `{f.Name}: {f.LowLevel} {if f.LowLevel == 1 then "bee needs" else "bees need"} a higher level`
end
return `{f.Name}: {#f.Swaps} {if #f.Swaps == 1 then "swap" else "swaps"}`
end
return {
Key = ad,
Place = ah,
PlanCombo = ak,
PlanAll = b,
Choose = c,
Share = d,
Describe = e,
}
end a.ci=function()local ab=a.cache.ci if not ab then ab={c=aa()}a.cache.ci=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.b()
local ae = a.ag()
local af = a.ci()
local ag = ad.ReplicatedStorage
local ah = ad.LocalPlayer
local ai = ae(ag:FindFirstChild"HiveCombos")
local aj = ae(ag:FindFirstChild"SlotSwapper")
local ak = ag:FindFirstChild"BeeStats"
local b = ae(if ak then ak:FindFirstChild"BeeMutations"else nil)
local function c(d)
if type(d) ~= "table" or type(b) ~= "table" then
return nil
end
local e= {}
for f in d do
local g = b.GetMutationDef(f)
if g and g.Group then
e[g.Group] = true
end
end
return e
end
local function d(e)
local f= {}
if type(e) ~= "table" then
return f
end
for g, h in e do
local i = tonumber(string.sub(tostring(g), 2))
if not i or type(h) ~= "table" then
continue
end
for j, k in h do
local l = tonumber(string.sub(tostring(j), 2))
if l and type(k) == "table" and k.Type then
f[af.Key(i, l)] = {
Type = k.Type,
Level = k.Lvl or 1,
Gifted = type(k.Traits) == "table" and table.find(k.Traits, "Gifted") ~= nil,
Mutations = c(k.Mutas),
}
end
end
end
return f
end
local function e(f)
local g = {}
for h, i in f.Slots do
g[h] = { X = i[1], Y = i[2], Type = i[3], Gifted = (i ).Gifted }
end
return {
Name = f.PlainName or f.Name,
Level = f.Level or 1,
Mutation = f.Mutation,
Slots = g,
}
end
local function f(g)
local h = ah.Honeycomb.Value
local i = if h then (h ):GetAttribute"HiveCombos"else nil
if i then
local j, k = ai.DecodeShown(i)
if j == ah.UserId and type(k) == "table" then
return k
end
end
return ai.Resolve(g).Active
end
local g = 5
local h = 10
local function i(j)
local k = ((ac.Cache() )).UnlockedCells
if type(k) ~= "number" then
return
end
for l = 1, g do
for m = 1, h do
if (m - 1) * g + l > k then
j[af.Key(l, m)] = true
end
end
end
end
local function j()
return if ai then ai.GetVersion() else nil
end
local function k()
if not ai then
return nil
end
local l = ((ac.Cache() )).Honeycomb
local m= {}
local n= {}
local o = {}
for p, q in f(l) do
local r= ai.Get(q.Name)
local s = r and r.PlainName or q.Name
n[s] = true
table.insert(o, s)
for t, u in q.Slots do
m[af.Key(u[1], u[2])] = true
end
end
table.sort(o)
i(m)
local p= ai.GetAll()
local q = {}
for r, s in p do
if not s.Hidden then
table.insert(q, e(s))
end
end
return {
Total = #p,
Known = #q,
Active = o,
Plans = af.PlanAll(d(l), q, m, n),
}
end
local function l()
return if aj and aj.Enabled ~= false then ac.Cache().Eggs[aj.ItemName] or 0 else nil
end
local function m()
local n = {}
for o, p in if ai then ai.GetAll() else {} do
if not p.Hidden then
table.insert(n, p.PlainName or p.Name)
end
end
table.sort(n)
return n
end
local function n(o)
local p = {}
for q, r in o do
p[q] = if type(r) == "table" then table.clone(r) else r
end
return p
end
local function o(p)
if not aj then
return false
end
local q= ac.Cache()
local r = n(q.Honeycomb)
for s, t in p.Swaps do
if aj.Check(r, q.UnlockedCells, t.FromX, t.FromY, t.ToX, t.ToY) ~= true then
return false
end
local u, v = r[`x{t.FromX}`], r[`x{t.ToX}`]
local w, x = `y{t.FromY}`, `y{t.ToY}`
u[w], v[x] = v[x], u[w]
end
return true
end
local function p(q)
local r = d(((ac.Cache() )).Honeycomb)[af.Key(q.FromX, q.FromY)]
if not aj or not r or r.Type ~= q.Bee then
return false, "Changed"
end
local s, t, u, v = ac.Event.SwapHiveSlots(q.FromX, q.FromY, q.ToX, q.ToY)
if s ~= true then
return false, if type(t) == "string" then t else "Refused"
end
if type(t) == "number" then
ac.SetCache({ "Eggs", aj.ItemName }, t)
end
if type(u) == "table" then
ac.SetCache("Honeycomb", u)
end
if type(v) == "table" then
ac.SetCache({ "Totals", "EggUses" }, v)
end
return true, nil
end
local function q(r)
local s= {}
if ai then
for t, u in f(((ac.Cache() )).Honeycomb) do
local v= {}
for w, x in u.Slots do
v[af.Key(x[1], x[2])] = true
end
table.insert(s, v)
end
end
local t= {}
for u, v in if type(r) == "table" then r else {} do
local w = tonumber((string.gsub(tostring(u), "%D", "")))
for x in if w and type(v) == "table" then v else {} do
local y = tonumber((string.gsub(tostring(x), "%D", "")))
if w and y then
t[af.Key(w, y)] = true
end
end
end
return function(u)
return af.Share(s, t, u[1], u[2])
end
end
local function r()
local s= {}
if ai then
for t, u in f(((ac.Cache() )).Honeycomb) do
for v, w in u.Slots do
s[af.Key(w[1], w[2])] = true
end
end
end
return s
end
return {
BusySlots = r,
Version = j,
Summarize = k,
Swappers = l,
Names = m,
CanFinish = o,
Swap = p,
ShareWith = q,
}
end a.cj=function()local ab=a.cache.cj if not ab then ab={c=aa()}a.cache.cj=ab end return ab.c end end do local function aa()
local ab = a.bI()
local ac = a.m()
.IsBeesmas
local ad = a.ch()
local ae = a.cj()
local af = { "Sunflower Field", "Rose Field", "Bamboo Field" }
return ab.Tab("Beesmas", "rbxassetid://1436824376", {
ab.NavBar("Runes", {
ab.Folder("Rune Timers", {
ab.Label("Runes: loading", "rune_line1"),
ab.Label("", "rune_line2"),
ab.Label("", "rune_line3"),
ab.Switch("Notify When Ready", "rune_notify", true, {
Tooltip = "Tells you when a Rune wakes up and when an anomaly starts",
}),
}, { Enabled = true }),
ab.Folder("Automation", {
ab.Switch("Auto Activate Runes", "rune_auto", false, {
Tooltip = "Walks to a ready Rune when you have an active Hive Combo of its shape",
}),
ab.Dropdown(
"Allowed Runes",
"rune_fields_bl",
af,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
ab.Switch("Farm Anomalies", "anomaly_farm", false, {
Tooltip = "Farms the field of an anomaly until it ends. Bamboo shoots still need you to jump on them",
}),
ab.Dropdown(
"Allowed Anomalies",
"anomaly_fields_bl",
af,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
}, { Right = true, Enabled = true }),
}),
ab.NavBar("Hive Combos", {
ab.Folder("Your Combos", {
ab.Label("Discovered: loading", "combo_known"),
ab.Label("", "combo_active"),
ab.Label("", "combo_swappers"),
ab.Button("Check Again", "combo_refresh"),
}, { Enabled = true }),
ab.Folder("Auto Combo", {
ab.Switch("Auto Build Combos", "combo_auto", false, {
Confirm = "Spend Slot Swappers and move bees automatically?",
ConfirmOn = "Enable",
Tooltip = "Goes to your hive and swaps bees until a new combo is active. Never breaks a running one",
}),
ab.Dropdown("Only These Combos", "combo_allowed", nil, nil, {
Multiple = true,
Width = 250,
Values = ae.Names,
}),
ab.Switch("Combos For Awake Runes First", "combo_runes", true),
ab.Slider("Most Swaps For One Combo", "combo_max_swaps", 1, 15, 5),
ab.Slider("Keep Slot Swappers", "combo_keep_swappers", 0, 50, 0),
}, { Enabled = true }),
ab.Folder("Closest Combos", {
ab.Label("Nothing to suggest yet", "combo_plan1"),
ab.Label("", "combo_plan2"),
ab.Label("", "combo_plan3"),
ab.Label("", "combo_plan4"),
ab.Label("", "combo_plan5"),
ab.Button("Show Swaps For The Closest", "combo_show"),
ab.Button("Build One Now", "combo_build", { Confirm = "Spend Slot Swappers on the closest combo?" }),
}, { Right = true, Enabled = true }),
}),
ab.NavBar("Gifts & Catalog", {
ab.Folder("Gift Boxes", {
ab.Label("Decorations: loading", "gift_progress"),
ab.Label("", "gift_next"),
ab.Switch("Auto Open Gift Boxes", "gift_boxes", false),
}, { Enabled = true, ShowIf = { Id = ac } }),
ab.Folder("Bee Bear's Catalog", {
ab.Label("Balance: loading", "catalog_balance"),
ab.Label("", "catalog_total"),
ab.Dropdown("Items To Buy", "catalog_items", nil, nil, {
Multiple = true,
Width = 250,
Values = ad.Names,
}),
ab.Slider("Keep Snowflakes", "catalog_keep_snowflakes", 0, 5000, 0, { Step = 25 }),
ab.Slider("Keep Gingerbread Bears", "catalog_keep_gingerbread", 0, 200, 0),
ab.Switch("Auto Buy", "catalog_buy", false, {
Confirm = "Spend currency automatically?",
ConfirmOn = "Enable",
Tooltip = "Buys the chosen items one at a time and never goes below the amounts to keep",
}),
}, { Right = true, Enabled = true, ShowIf = { Id = ac } }),
}),
})
end a.ck=function()local ab=a.cache.ck if not ab then ab={c=aa()}a.cache.ck=ab end return ab.c end end do local function aa()local ab = a.bI()
local ac = a.n()
return ab.Tab("RBC", "rbxassetid://113324128574355", {
ab.Folder("Current Challenge", {
ab.Label("No challenge running", "rbc_status"),
ab.Label("", "rbc_task1"),
ab.Label("", "rbc_task2"),
ab.Label("", "rbc_task3"),
ab.Label("", "rbc_session"),
}, { Enabled = true }),
ab.Folder("Robo Bear Challenge", {
ab.Switch("Auto RBC", "rbc_enabled", false),
ab.Dropdown("Preset", "rbc_preset", {
"Blue",
"Red",
"White",
}, "Red"),
ab.Dropdown("Drives To Buy", "rbc_buy_drives", {
"Blue",
"Red",
"White",
"Glitched",
}, nil, { Drives = true, Multiple = true }),
ab.Switch("Quit When Reached Round", "rbc_quit_at_round", false),
ab.Switch(
"Disable RBC When Reached Round",
"rbc_disable_at_round",
false,
{ Tooltip = "This is useful for when you want to do the next round manually" }
),
ab.Slider("Minimum Round", "rbc_disable_at_round_min", 4, 25, 15),
ab.Switch("Auto Buy Robo Pass", "rbc_buy_pass", false),
ab.Slider("Purchase Cooldown (mins)", "rbc_pass_cooldown", 0, 120, 0),
ab.Switch("Maintain 10x Precision", "rbc_precise", false, { Remote = true }),
ab.Slider("Minimum Round (Precision)", "rbc_precise_min", 1, 15, 5),
ab.Switch("Reroll Bees For Digital", "rbc_reroll_bees", false),
ab.Slider("Maximum Rerolls (Bees)", "rbc_reroll_bees_max", 0, 5, 2),
ab.Switch("Kill Gold Cogmowers", "rbc_gold_cog", true),
ab.Slider("Maximum Round (Gold Cog)", "rbc_gold_cog_max", 1, 22, 6),
ab.Switch("Auto Use Materials", "rbc_materials", false),
ab.Button("Configure Materials (RBC)", "rbc_materials_open"),
ab.Button("Configure Bee Priority", "rbc_beepriority_open"),
}, { Enabled = true }),
ab.Folder("Toys", {
ab.Switch("Auto Boosters", "rbc_boosters", false),
ab.Switch("Only Use Boosters During RBC", "rbc_booster_srbc", false, { Indent = true }),
ab.Slider("Minimum Round (Boosters)", "rbc_boosters_round", 1, 25, 20),
ab.Switch("Auto Sticker Stacker", "rbc_stacker", false, {
Confirm = "Spend Tickets, and the stickers you chose in Toys > Stickers, for the Sticker Stack boost?",
ConfirmOn = "Enable",
}),
ab.Switch("Only Use Stacker During RBC", "rbc_stacker_rbc", false, { Indent = true }),
ab.Slider("Minimum Round (Stacker)", "rbc_stacker_round", 1, 25, 20),
}, { Enabled_D = true }),
ab.Folder("Quest Settings", {
ab.Dropdown(
"Best Blue Field",
"rbc_best_blue_field",
nil,
"None",
{ Field = true, Start = "None", Width = 250, Values = ac.ListBlue }
),
ab.Dropdown(
"Best Red Field",
"rbc_best_red_field",
nil,
"None",
{ Field = true, Start = "None", Width = 250, Values = ac.ListRed }
),
ab.Dropdown(
"Best White Field",
"rbc_best_white_field",
nil,
"None",
{ Field = true, Start = "None", Width = 250, Values = ac.ListWhite }
),
ab.Dropdown("Goo Method", "rbc_goo_method", { "Passive", "Gumdrops" }, "Gumdrops"),
ab.Switch("Auto Homepage", "rbc_homepage", false),
ab.Slider("Minimum Level (Homepage)", "rbc_homepage_min", 1, 10, 1),
ab.Switch("Choose Highest Cog Quest", "rbc_highest_cog", false),
ab.Switch("Allow Convert Quests", "rbc_cog_convert", false, { Indent = true }),
ab.Slider("Maximum Round For Cog Quest", "rbc_cog_max_round", 1, 15, 9),
ab.Switch("Reroll If Hive Color Not Met", "rbc_reroll_quests", false),
ab.Slider("Minimum Round For Reroll", "rbc_reroll_quests_min", 4, 25, 10),
}, { Right = true, Enabled_D = true }),
ab.Folder("Upgrade Settings", {
ab.Switch("Buy Cog Upgrades", "rbc_cog_upgrades", true),
ab.Switch("Reroll After Buying", "rbc_reroll_upgrades", false),
ab.Slider("Maximum Rerolls (Upgrades)", "rbc_reroll_upgrades_max", 0, 5, 2),
ab.Switch("Buy Custom Upgrades", "rbc_upgrades", false),
ab.Button("Configure Upgrades", "rbc_upgrades_open"),
}, { Right = true }),
ab.Folder("Equipment Settings", {
ab.Switch("Auto Equip Mask", "rbc_mask", false),
ab.Slider("Minimum Round (Mask)", "rbc_mask_min_round", 4, 25, 5),
ab.Dropdown(
"Best Blue Mask",
"rbc_blue_mask",
{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
"Diamond Mask",
{ Width = 250 }
),
ab.Dropdown(
"Best Red Mask",
"rbc_red_mask",
{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
"Demon Mask",
{ Width = 250 }
),
ab.Dropdown(
"Best White Mask",
"rbc_white_mask",
{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
"Gummy Mask",
{ Width = 250 }
),
ab.Switch("Auto Equip Tool", "rbc_tool", false),
ab.Slider("Minimum Round (Tool)", "rbc_tool_min_round", 4, 25, 4),
ab.Dropdown(
"Best Blue Tool",
"rbc_blue_tool",
{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
"Tide Popper",
{ Width = 250 }
),
ab.Dropdown(
"Best Red Tool",
"rbc_red_tool",
{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
"Dark Scythe",
{ Width = 250 }
),
ab.Dropdown(
"Best White Tool",
"rbc_white_tool",
{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
"Gummyballer",
{ Width = 250 }
),
}, { Right = true }),
ab.Folder("Amulet Settings", {
ab.Switch("Auto Cog Amulet", "amulet_cog", false),
ab.Switch("Auto Keep Old", "amulet_cog_old", false),
}, { Right = true }),
})
end a.cl=function()local ab=a.cache.cl if not ab then ab={c=aa()}a.cache.cl=ab end return ab.c end end do local function aa()
local ab = a.bI()
return ab.Tab("Webhook", "rbxassetid://10723426722", {
ab.Folder("Webhook", {
ab.Label"Periodic embeds: player, uptime, honey and pollen.",
ab.Switch("Enable Webhook", "webhook", false),
ab.TextBox("Webhook URL", "webhook_url", ""),
ab.Slider("Webhook Interval (minutes)", "webhook_interval", 1, 60, 5),
ab.Button("Send Test", "webhook_test"),
}, { Enabled = true }),
ab.Folder("Webhook Settings", {
ab.Label"Choose what the status messages contain.",
ab.Switch("Send Balloon Pollen", "webhook_balloon", true),
ab.Switch("Send Nectars", "webhook_nectars", true),
ab.Switch("Send Planters", "webhook_planters", true),
ab.Switch("Send Items", "webhook_items", true),
ab.Switch("Send Console", "webhook_console", false),
ab.Switch("Include Completed Quests", "webhook_quest_done", false),
ab.Switch("Send Stickers", "webhook_stickers", false),
ab.Switch("Send Beequips", "webhook_beequips", false),
ab.Switch("Send Digital Bee Drives", "webhook_drives", true),
ab.Switch("Send Dapper Bear Shop", "webhook_dappershop", true),
ab.Switch("Send Disconnect", "webhook_disconnect", false),
ab.TextBox("Disconnect Ping ID", "webhook_disconnect_id", ""),
}, { Right = true, Enabled_D = true }),
ab.Folder("Graph Settings", {
ab.Switch("Enabled", "webhook_graph", false),
ab.TextBox("Webhook URL", "webhook_graph_url", ""),
ab.Button("Send Test (Graph)", "webhook_graph_test"),
}),
ab.Folder("Dashboard", {
ab.Switch("Enable Dashboard", "dashboard", false),
ab.TextBox("API Key", "dashboard_key", ""),
ab.Button("Copy Link", "dashboard_copy"),
}),
})
end a.cm=function()local ab=a.cache.cm if not ab then ab={c=aa()}a.cache.cm=ab end return ab.c end end do local function aa()
local ab = a.bI()
local ac = a.a8()
local ad = a.b()
.UserInputService
local ae = ad.TouchEnabled and not ad.KeyboardEnabled
return ab.Tab("Settings", ac.SettingsIcon, {
ab.Folder("Movement", {
ab.Switch("Use Red Cannon", "cannon", false),
ab.Switch("Use Jump Shortcuts", "jump_shortcuts", false),
ab.Switch("Use Glider", "glider", false),
}, { Enabled = true }),
ab.Folder("Settings", {
ab.Switch("Anonymous Mode", "anonymous", false, {
Tooltip = "This hides names at hives and alerts (client side)",
}),
ab.Switch("Auto Rejoin", "auto_rejoin", false, {
Tooltip = "Joins again after the connection is lost, but not after a kick or a ban",
}),
ab.Switch("Stuck Recovery", "stuck_recovery", false, {
Tooltip = "Skips a task, then resets, when nothing was earned for a few minutes",
}),
ab.Switch("Enable Websocket", "enable_websocket", false, {
Confirm = "This will disable graphs and live field updates when following other atlas players.",
ConfirmOn = "Disable",
}),
ab.Switch("Tell About Updates", "update_check", true, {
Tooltip = "Looks at the version on GitHub every hour",
}),
ab.Button("Check For Updates", "update_ask"),
ab.Button("Update Now", "update_now"),
ab.Button("Open Changelogs", "changelogs_open"),
}, { Enabled_D = true }),
ab.Folder("Problems", {
ab.Label("No errors", "errors_count"),
ab.Button("Copy Report For Help", "report_copy"),
ab.Button("Copy Errors", "errors_copy"),
ab.Button("Run Self Check", "self_check"),
}, { Enabled = true }),
ab.Folder("User Interface", {
ab.Switch("Show All Options", "show_all", true, {
Tooltip = "Off: only the options most players need. Hidden ones keep working",
}),
ab.Switch("Show Unfinished Options", "show_unfinished", false, {
Tooltip = "Shows options that are planned but do nothing yet",
}),
ab.Switch("Slider Text Boxes", "slider_text_boxes", false),
ab.Switch("Mobile Toggle Button", "mobile_toggle", ae),
ab.Switch("Start Minimized", "start_minimized", false, { Indent = true, ShowIf = { Id = "mobile_toggle" } }),
ab.TextBox("Window Title", "window_title", ""),
ab.TextBox("Window Background", "window_background", ""),
ab.Switch("Status Overlay", "status_overlay", ae, {
Tooltip = "A small box with what is being done, honey per hour and a Start/Stop button",
}),
ab.Slider("Window Scale (%)", "window_scale", 50, 200, 100),
ab.ColorPicker("Configure Color", "color", `#{ac.OriginalColor:ToHex()}`),
}, { Enabled_D = true }),
ab.Folder("Anti Lag", {
ab.Label"All off after every start, until you turn them on.",
ab.Switch("Keep These After A Restart", "antilag_keep", false),
ab.Button("Phone Mode", "phone_mode", {
Confirm = "Hide particles, blooms, marks and duped tokens? Nothing is destroyed",
}),
ab.Switch("Battery Saver", "battery_saver", false, {
Tooltip = "The 3D world is not drawn any more, everything goes on. The Status Overlay shows what happens",
}),
ab.Slider("FPS Limit (0 = none)", "fps_limit", 0, 120, 0),
ab.Label"Below 20 the character would miss its turns.",
ab.Switch("Hide Tokens", "hide_tokens", false),
ab.Switch("Only Hide Honey Tokens", "hide_honey_tokens", false, { Indent = true }),
ab.Switch("Hide Particles", "hide_particles", false),
ab.Dropdown("Hidden Particles", "hide_particles_bl", {
"Precise Targets",
"Flames",
"Combo Coconuts",
"Coconuts",
"Lobs",
"Bubbles",
"Showers",
"Star Saw",
"Petals",
}, nil, { Multiple = true, Blacklist = true, Width = 250 }),
ab.Switch("Hide Duped Tokens", "hide_duped_tokens", false),
ab.Switch("Hide Blooms", "hide_blooms", false),
ab.Switch("Hide Marks", "hide_marks", false),
ab.Switch("Destroy Bees", "hide_bees", false),
ab.Switch("Destroy Flowers", "hide_flowers", false),
ab.Switch("Destroy Balloons", "hide_balloons", false),
ab.Switch("Destroy Textures", "hide_textures", false),
ab.Switch("Destroy Decorations", "hide_decorations", false),
ab.Switch("Hide Other Players", "hide_other_players", false),
ab.Switch("Hide BSS UI", "hide_bss_ui", false),
ab.Switch("Anti Lag", "hide_main", false),
}, { Right = true, Enabled_D = true }),
})
end a.cn=function()local ab=a.cache.cn if not ab then ab={c=aa()}a.cache.cn=ab end return ab.c end end do local function aa()local ab = a.bI()
local ac = a.i()
local ad = a.bk()
local ae = a.bm()
return ab.Tab("Config", "rbxassetid://10747372167", {
ab.Folder("Config", {
ab.Label("Loaded config: ?", "config_loaded"),
ab.Dropdown("Select config", "config_select", nil, nil, { Values = ae.ListConfigs }),
ab.Button("Load config", "config_load"),
ab.Button("Duplicate config", "config_duplicate"),
ab.Button("Save to config", "config_save", {
Confirm = function()
return `Press again to save to {ac.SelectedConfig}`
end,
}),
ab.Button("Delete config", "config_delete", {
Confirm = function()
return `Press again to delete {ac.SelectedConfig}`
end,
}),
}, { Enabled = true }),
ab.Folder("Ready-Made: Red 21", {
ab.Label"For red hives with bees around level 21.",
ab.Label"Pepper Patch, Precise, Scorching Star, X-Flame,",
ab.Label"red nectars with your planters, smart balloon.",
ab.Label"Spends no items. Your own config stays as it is.",
ab.Button("Load Red 21", "preset_red_load"),
ab.Button("Start With Red 21 Every Time", "preset_red_start"),
ab.Button("Make Red 21 New Again", "preset_red_new", {
Confirm = "Undo what you changed in Red 21 and load it?",
}),
}, { Enabled = true }),
ab.Folder("Create & Rename", {
ab.TextBox("Create new config", "config_create", nil, { Clear = true }),
ab.TextBox("Rename selected config", "config_rename", nil, { Clear = true }),
}, { Enabled = true }),
ab.Folder("Autoload", {
ab.Label("Autoload profile: ?", "profile_current"),
ab.Dropdown("Select profile", "profile_select", nil, nil, { Values = ad.GetMap }),
ab.TextBox("Add profile (username)", "profile_add", nil, { Clear = true }),
ab.Button("Set config for profile", "profile_set"),
ab.Button("Delete profile", "profile_delete", {
Confirm = function()
return `Press again to delete {ac.SelectedProfile.Username}`
end,
}),
}, { Right = true, Enabled_D = true }),
ab.Folder("Import & Export", {
ab.Label"Not shared on export/import:",
ab.Label"- Webhook and dashboard connection settings",
ab.Label"- Sticker discard and bq discard",
ab.Button("Export config to clipboard", "config_export"),
ab.Label"This will replace your loaded config",
ab.TextBox("Import config", "config_import", nil, { Clear = true }),
}, { Right = true, Enabled_D = true }),
})
end a.co=function()local ab=a.cache.co if not ab then ab={c=aa()}a.cache.co=ab end return ab.c end end do local function aa()
return {
a.b5(),
a.b7(),
a.b8(),
a.b9(),
a.cb(),
a.ce(),
a.cf(),
a.ck(),
a.cl(),
a.cm(),
a.cn(),
a.co(),
nil,
}
end a.cp=function()local ab=a.cache.cp if not ab then ab={c=aa()}a.cache.cp=ab end return ab.c end end do local function aa()
local ab = 6
local ac = 58
local function ad(ae, af, ag)
local ah = math.clamp(ae.X, ab, math.max(ab, af - ae.Width - ab))
local ai = math.clamp(ae.Y, ab, math.max(ab, ag - ae.Height - ab))
return ah, ai
end
local function ae(
af,
ag,
ah,
ai
)
local aj = (ag - ai) / 2
return ad(
{ X = (af - ah) / 2, Y = math.max(aj, ac), Width = ah, Height = ai },
af,
ag
)
end
local af, ag = 750, 407
local ah, ai = 450, 280
local aj, ak = 600, 240
local function b(c, d)
return math.clamp(c - 4 * ab, ah, af),
math.clamp(d - ac - 2 * ab, ai, ag)
end
local function c(d, e)
return d >= aj and e >= ak
end
local d = 230
local e = 150
local function f(g, h)
if not h then
return math.min(d, g - 2 * ab)
end
local i = g - h - 2 * ab
return if i < e then nil else math.min(i, d)
end
return {
WindowSize = b,
TwoColumns = c,
Clamp = ad,
WindowPosition = ae,
StatusWidth = f,
TopBar = ac,
}
end a.cq=function()local ab=a.cache.cq if not ab then ab={c=aa()}a.cache.cq=ab end return ab.c end end do local function aa()
local ab = a.a8()
local ac = Color3.fromRGB(44, 47, 61)
local ad = 8
local function ae(af, ag, ah, ai)
local aj = Instance.new"TextLabel"
aj.Name = ag
aj.BackgroundTransparency = 1
aj.Font = ah
aj.TextColor3 = Color3.new(1, 1, 1)
aj.TextSize = ai
aj.TextXAlignment = Enum.TextXAlignment.Left
aj.TextYAlignment = Enum.TextYAlignment.Top
aj.Text = ""
aj.Parent = af
return aj
end
local function af(ag, ah, ai)
local aj = Instance.new"Frame"
aj.Name = ah
aj.BackgroundTransparency = 1
aj.BorderSizePixel = 0
aj.Size = UDim2.new(1, 0, 0, ai)
aj.Parent = ag
return aj
end
local ag
local function ah()
if not ag then
local ai = Instance.new"Frame"
ag = ai
ai.Active = true
ai.AutomaticSize = Enum.AutomaticSize.Y
ai.BackgroundColor3 = ab.BackgroundColor
ai.BackgroundTransparency = 0.05
ai.BorderSizePixel = 0
ai.Size = UDim2.fromScale(1, 0)
ab.AddCorner(ai, 10)
ab.AddPadding(ai, { Top = 14, Bottom = 14, Left = 14, Right = 14 })
ab.AddListLayout(ai, 8)
local aj = af(ai, "Message", 0)
aj.AutomaticSize = Enum.AutomaticSize.Y
ab.AddListLayout(aj, 3)
local ak = af(aj, "Header", 18)
ak.AutomaticSize = Enum.AutomaticSize.Y
local b = ae(ak, "Title", Enum.Font.GothamBold, 14)
b.AutomaticSize = Enum.AutomaticSize.Y
b.Size = UDim2.fromScale(1, 0)
b.TextWrapped = true
local c = ae(ak, "Countdown", Enum.Font.GothamMedium, 11)
c.AnchorPoint = Vector2.new(1, 0)
c.TextXAlignment = Enum.TextXAlignment.Right
c.TextYAlignment = Enum.TextYAlignment.Center
c.Position = UDim2.new(1, -20, 0, -3)
c.Size = UDim2.fromOffset(56, 18)
local d = Instance.new"ImageButton"
d.AnchorPoint = Vector2.new(1, 0)
d.BackgroundTransparency = 1
d.Image = ab.Indicator
d.Rotation = 90
d.Position = UDim2.fromScale(1, 0)
d.Size = UDim2.fromOffset(16, 16)
d.Parent = ak
local e = ae(aj, "Description", Enum.Font.Gotham, 12)
e.AutomaticSize = Enum.AutomaticSize.Y
e.Size = UDim2.fromScale(1, 0)
e.TextWrapped = true
local f = af(ai, "Actions", 30)
ab.AddListLayout(f, ad).FillDirection = Enum.FillDirection.Horizontal
local g = af(ai, "Progress", 3)
g.BackgroundColor3 = ac
g.BackgroundTransparency = 0
ab.AddCorner(g, 2)
local h = af(g, "Fill", 3)
h.BackgroundTransparency = 0
ab.AddCorner(h, 2)
end
return (ag
):Clone()
end
local function ai(aj, ak, b)
local c = Instance.new"TextButton"
c.AutoButtonColor = true
c.BackgroundColor3 = if ak == 1 then ab.OriginalColor else ac
c.BorderSizePixel = 0
c.Font = Enum.Font.GothamMedium
c.TextColor3 = Color3.new(1, 1, 1)
c.TextSize = 12
c.Text = aj
c.TextTruncate = Enum.TextTruncate.AtEnd
local d = ad * (b - 1)
c.Size = UDim2.new(1 / b, -d / b, 1, 0)
ab.AddCorner(c, 6)
return c
end
return {
CloneNotification = ah,
CreateAction = ai,
}
end a.cr=function()local ab=a.cache.cr if not ab then ab={c=aa()}a.cache.cr=ab end return ab.c end end do local function aa()
local ab = a.cr()
local ac = a.b()
.RunService
local ad = {
info = Color3.fromRGB(86, 140, 214),
success = Color3.fromRGB(94, 196, 139),
warning = Color3.fromRGB(240, 177, 79),
error = Color3.fromRGB(234, 107, 112),
}
return function(ae)
local af = Instance.new"Frame"
af.AnchorPoint = Vector2.new(0, 1)
af.BackgroundTransparency = 1
af.Position = UDim2.new(0, 12, 1, -12)
af.Size = UDim2.new(1, -24, 1, -24)
af.Parent = ae
local ag = Instance.new"UISizeConstraint"
ag.MaxSize = Vector2.new(if ae.AbsoluteSize.X < 850 then 300 else 390, math.huge)
ag.Parent = af
local ah = Instance.new"UIListLayout"
ah.VerticalAlignment = Enum.VerticalAlignment.Bottom
ah.HorizontalAlignment = Enum.HorizontalAlignment.Left
ah.SortOrder = Enum.SortOrder.LayoutOrder
ah.Padding = UDim.new(0, 8)
ah.Parent = af
local function ai(aj, ak, b)
local c = ab.CloneNotification()
local d = c.Progress
local e = d.Fill
local f = (b and b.Type) or "info"
e.BackgroundColor3 = ad[f] or ad.info
local g = if b then b.Actions else nil
local h = if g then #g else 0
c.Actions.Visible = h > 0
local i = (b and b.Duration) or 4
local j = not (b and b.Persistent) and i > 0 and i < math.huge
d.Visible = j
local k = c.Message
k.Description.Text = ak
k.Description.Visible = ak ~= ""
local l = k.Header
l.Title.Text = aj
l.Title.Size = UDim2.new(1, if j then -84 else -23, 0, 18)
l.Countdown.Visible = j
local function m()
if c.Parent then
c:Destroy()
end
end
if g then
for n, o in g do
local p = ab.CreateAction(o.Text, n, h)
p.Parent = c.Actions
p.Activated:Once(function()
m()
local q, r = pcall(o.Callback)
if not q then
ai("Action Failed", `Notification action failed: {r}`, { Type = "error" })
end
end)
end
end
if j then
local n = os.clock() + i
local o = math.ceil(i)
l.Countdown.Text = `{o}s`
local p = ac.Heartbeat:Connect(function()
local p = n - os.clock()
if p <= 0 then
m()
return
end
e.Size = UDim2.fromScale(p / i, 1)
local q = math.ceil(p)
if q ~= o then
o = q
l.Countdown.Text = `{o}s`
end
end)
c.Destroying:Once(function()
p:Disconnect()
end)
end
l.ImageButton.Activated:Once(m)
c.Parent = af
return m
end
return ai
end
end a.cs=function()local ab=a.cache.cs if not ab then ab={c=aa()}a.cache.cs=ab end return ab.c end end do local function aa()
local ab = a.a8()
local ac = a.bu()
local ad = { "All", "Farm", "Boost", "Fights", "Errors" }
local ae
local function af(ag, ah, ai, aj)
local ak = ac(ag, ah, ai)
ak.Name = ah .. "Button"
ak.BackgroundTransparency = 0
ak.Size = UDim2.fromOffset(aj, 20)
return ak
end
local function ag()
local ah = Instance.new"Frame"
ah.Active = true
ah.BackgroundColor3 = ab.BackgroundColor
ah.BackgroundTransparency = 0.05
ah.BorderSizePixel = 0
ah.ClipsDescendants = true
ah.Visible = false
ab.AddCorner(ah, 5)
local ai = Instance.new"Frame"
ai.Name = "Controls"
ai.BackgroundTransparency = 1
ai.Position = UDim2.fromOffset(5, 29)
ai.Size = UDim2.new(1, -10, 0, 24)
ai.Parent = ah
local aj = Instance.new"TextLabel"
aj.BackgroundTransparency = 1
aj.Font = Enum.Font.GothamBold
aj.Text = ""
aj.TextColor3 = Color3.new(1, 1, 1)
aj.TextSize = 13
aj.TextTruncate = Enum.TextTruncate.AtEnd
aj.TextXAlignment = Enum.TextXAlignment.Left
aj.Position = UDim2.fromOffset(8, 55)
aj.Size = UDim2.new(1, -16, 0, 18)
aj.Parent = ah
local ak = Instance.new"ScrollingFrame"
ak.AutomaticCanvasSize = Enum.AutomaticSize.Y
ak.BackgroundTransparency = 1
ak.BorderSizePixel = 0
ak.CanvasSize = UDim2.new()
ak.ElasticBehavior = Enum.ElasticBehavior.Never
ak.ScrollBarThickness = 6
ak.ScrollingDirection = Enum.ScrollingDirection.Y
ak.Position = UDim2.fromOffset(8, 77)
ak.Size = UDim2.new(1, -13, 1, -82)
local b = ab.AddListLayout(ak, 4)
ak.Parent = ah
local c= {}
for d, e in ad do
c[e] = af(ai, e, UDim2.fromOffset((d - 1) * 52, 2), 48)
end
return {
Main = ah,
Box = ak,
Layout = b,
Status = aj,
FilterButtons = c,
CopyButton = af(ai, "Copy", UDim2.new(1, -96, 0, 2), 46),
ClearButton = af(ai, "Clear", UDim2.new(1, -46, 0, 2), 46),
}
end
local function ah()
local ai = ae
if ai then return ai:Clone() end
local aj = Instance.new"TextLabel"
aj.AutomaticSize = Enum.AutomaticSize.Y
aj.BackgroundTransparency = 1
aj.Font = Enum.Font.Ubuntu
aj.TextWrapped = true
aj.TextSize = 14
aj.TextXAlignment = Enum.TextXAlignment.Left
aj.Size = UDim2.new(1, -10, 0, 15)
ae = aj
return aj:Clone()
end
return {
CreateConsole = ag,
CloneLogLabel = ah,
}
end a.ct=function()local ab=a.cache.ct if not ab then ab={c=aa()}a.cache.ct=ab end return ab.c end end do local function aa()
local ab = 200
local ac =
{ "mob", "boss", "mondo", "vicious", "windy", "ants", "snail", "snowbear", "roboparty", "gummy", "stick" }
local ad = { "boost", "dice", "machines" }
local function ae(af, ag)
for ah, ai in af do
if string.find(ag, ai, 1, true) then
return true
end
end
return false
end
local function af(ag)
if not ag then
return "Info"
elseif ae(ac, ag) then
return "Fight"
elseif ae(ad, ag) then
return "Boost"
end
return "Info"
end
local function ag(ah, ai, aj, ak)
local b = ah[#ah]
if b and b.Kind == ai and b.Text == ak then
b.Count += 1
b.Time = aj
return b, false
end
local c= { Kind = ai, Time = aj, Text = ak, Count = 1 }
table.insert(ah, c)
while #ah > ab do
table.remove(ah, 1)
end
return c, true
end
local function ah(ai, aj)
return aj == "All"
or aj == "Farm" and (ai.Kind == "Farm" or ai.Kind == "Info")
or aj == "Boost" and ai.Kind == "Boost"
or aj == "Fights" and ai.Kind == "Fight"
or aj == "Errors" and (ai.Kind == "Warn" or ai.Kind == "Error")
end
local function ai(aj)
return if aj.Count > 1 then `{aj.Time}  {aj.Text}  x{aj.Count}` else `{aj.Time}  {aj.Text}`
end
local function aj()
local ak = false
return function(b, c)
local d = b ~= nil and b >= c
if d == ak then
return nil
end
ak = d
return if d then "up" else "down"
end
end
local function ak(b)
local c = b.Farm + b.Convert + b.Way
if c <= 0 then
return "no time measured"
end
local function d(e)
return `{math.floor(e / c * 100 + 0.5)}%`
end
return `{d(b.Farm)} in the field, {d(b.Convert)} converting, {d(b.Way)} on the way`
end
local function b(c, d)
local e, f = 0, 0
for g, h in c do
e += 1
f += if h then 1 else 0
end
if e == 0 then
return nil
end
return string.format("Precision x%.1f on average, %d of %d targets hit", d, f, e)
end
return {
PrecisionText = b,
Add = ag,
KindOf = af,
Shown = ah,
Line = ai,
Watch = aj,
ShareText = ak,
}
end a.cu=function()local ab=a.cache.cu if not ab then ab={c=aa()}a.cache.cu=ab end return ab.c end end do local function aa()
local ab = { spaces = 4, highlighting = true }
local ac = clonefunction
local ad = string
local ae = game
local af = ac(ad.sub)
local ag = ac(ad.format)
local ah = ac(ad.rep)
local ai = ac(ad.byte)
local aj = ac(ad.match)
local ak = ac(ae.GetFullName)
local b = ac(debug.getinfo)
local c = math.huge
local d = ac(typeof)
local e = ac(pairs)
local f = ac(assert)
local g = ac(tostring)
local h = ac(table.concat)
local i = ac(getmetatable)
local j = ac(rawget)
local k = ac(rawset)
local l = ah(" ", ab.spaces or 4)
local m
local n = {
Axes = true,
BrickColor = true,
CatalogSearchParams = true,
CFrame = true,
Color3 = true,
ColorSequence = true,
ColorSequenceKeypoint = true,
DateTime = true,
DockWidgetPluginGuiInfo = true,
Enum = true,
Faces = true,
Instance = true,
NumberRange = true,
NumberSequence = true,
NumberSequenceKeypoint = true,
OverlapParams = true,
PathWaypoint = true,
PhysicalProperties = true,
Random = true,
Ray = true,
RaycastParams = true,
RaycastResult = true,
Rect = true,
Region3 = true,
Region3int16 = true,
TweenInfo = true,
UDim = true,
UDim2 = true,
Vector2 = true,
Vector2int16 = true,
Vector3 = true,
Vector3int16 = true,
}
local function o(p)
local q, r, s = i(p)
if not q or d(q) ~= "table" then
return g(p)
end
s = j(q, "__tostring")
k(q, "__tostring", nil)
r = g(p)
k(q, "__tostring", s)
return r
end
local function p(...)
local q = {}
for r, s in e{ ... }do
local t = d(s)
local u = #q + 1
if t == "string" then
q[u] = ag('<font color="#00ff00">"%s"</font>', s)
elseif t == "table" then
q[u] = m(s, 0)
else
q[u] = o(s)
end
end
return h(q, ", ")
end
local function q(r)
if b then
local s = b(r)
local t = {}
if s.nparams then
for u = 1, s.nparams do
t[u] = ag("p%d", u)
end
if s.isvararg then
t[#t + 1] = "..."
end
end
return ag(
'function (%s) --[[ Function Name: "%s" ]] end',
h(t, ", "),
s.namewhat or s.name or ""
)
end
return "function () end"
end
local function r(s)
local t = 1
local u = {}
while t <= #s do
local v = af(s, t, t)
if v == "\n" then
u[t] = "\\n"
elseif v == "\t" then
u[t] = "\\t"
elseif v == '"' then
u[t] = '\\"'
else
local w = ai(v)
if w < 32 or w > 126 then
u[t] = ag("\\%d", w)
else
u[t] = v
end
end
t = t + 1
end
return h(u)
end
local function s(t)
if t == c then
return "math.huge"
elseif t == -c then
return "-math.huge"
end
return o(t)
end
local function t(u, v)
local w = d(u)
local x = u
if w == "string" then
if aj(u, "[^_%a%d]+") then
x =
ag(ab.highlighting and '<font color="#00ff00">"%s"</font>' or '"%s"', r(u))
else
return u
end
elseif w == "table" then
v = v + 1
x = m(u, v)
elseif w == "number" or w == "boolean" then
if ab.highlighting then
x = ag('<font color="#ffff00">%s</font>', s(u))
else
x = s(u)
end
elseif w == "function" then
x = q(u)
elseif w == "Instance" then
x = ak(u)
else
x = o(u)
end
return ag("[%s]", x)
end
m = function(u, v, w)
w = w or {}
if w[u] then
return ag('"%s -- recursive table"', o(u))
end
w[u] = true
v = v or 0
local x = {}
local y = ah(l, v)
local z = ah(l, v + 1)
local A = 0
for B, C in e(u) do
local D = A + 1 ~= B
local E = ag(D and "%s = " or "", t(B, v))
local F = d(C)
local G = #x + 1
if F == "string" then
x[G] = ag(
ab.highlighting and '%s%s<font color="#00ff00">"%s"</font>,\n' or '%s%s"%s",\n',
z,
E,
r(C)
)
elseif F == "number" or F == "boolean" then
x[G] = ag(
ab.highlighting and '%s%s<font color="#ffff00">%s</font>,\n' or "%s%s%s,\n",
z,
E,
s(C)
)
elseif F == "table" then
x[G] =
ag("%s%s%s,\n", z, E, m(C, v + 1, w))
elseif F == "userdata" then
x[G] = ag("%s%s newproxy(),\n", z, E)
elseif F == "function" then
x[G] = ag("%s%s%s,\n", z, E, q(C))
elseif F == "Instance" then
x[G] = ag("%s%s%s,\n", z, E, ak(C))
elseif n[F] then
x[G] = ag("%s%s%s.new(%s),\n", z, E, F, o(C))
else
x[G] = ag('%s%s"%s",\n', z, E, o(C))
end
A = A + 1
end
local B = x[#x]
if B then
x[#x] = `{af(B, 0, -3)}\n`
end
if A > 0 then
if v < 1 then
return ag("{\n%s}", h(x))
else
return ag("{\n%s%s}", h(x), y)
end
else
return "{}"
end
end
local u = {}
u.Serialize=function(v)
if d(v) ~= "table" then
error"invalid argument #1 to 'Serialize' (table expected)"
end
f(d(v) == "table", "")
return m(v)
end
u.FormatArguments=function(...)
return p(...)
end
u.FormatString=function(v)
if d(v) ~= "string" then
error"invalid argument #1 to 'FormatString' (string expected)"
end
return r(v)
end
u.UpdateConfig=function(v)
f(d(v) == "table", "invalid argument #1 to 'UpdateConfig' (table expected)")
ab.spaces = v.spaces or 4
ab.highlighting = v.highlighting
l = ah(" ", ab.spaces or 4)
end
return u
end a.cv=function()local ab=a.cache.cv if not ab then ab={c=aa()}a.cache.cv=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.RunService
local ad = a.cu()
local ae = a.cv()
local af = a.ct()
local ag = 80
local ah = 60
local ai = 30
local aj= {
Info = Color3.fromRGB(225, 225, 225),
Farm = Color3.fromRGB(140, 215, 140),
Boost = Color3.fromRGB(255, 200, 90),
Fight = Color3.fromRGB(255, 150, 130),
Warn = Color3.fromRGB(255, 230, 30),
Error = Color3.fromRGB(255, 80, 80),
}
local function ak(...)	local b = select("#", ...)
local c = table.create(b)
for d = 1, b do
c[d] = tostring((select(d, ...)))
end
return table.concat(c, " ")
end
return function(b, c, d, e)
local f= {}
local g= {}
local h= {}
local i= "All"
local j
local k = 0
local l = true
local m = false
c:GetPropertyChangedSignal"CanvasPosition":Connect(function()
l = c.CanvasPosition.Y >= c.AbsoluteCanvasSize.Y - c.AbsoluteWindowSize.Y - 4
end)
local function n()
if m then
return
end
m = true
ac.Heartbeat:Once(function()
m = false
local o = math.max(0, d.AbsoluteContentSize.Y - c.AbsoluteWindowSize.Y)
c.CanvasPosition = Vector2.new(0, o)
l = true
end)
end
local function o(p)
p.Label.Parent = nil
table.insert(h, p.Label)
end
local function p(q)
local r = table.remove(h) or af.CloneLogLabel()
k += 1
r.LayoutOrder = k
r.TextColor3 = aj[q.Kind]
r.Text = ad.Line(q)
r.Parent = c
table.insert(g, { Entry = q, Label = r })
if #g > ag then
o((table.remove(g, 1) ))
end
end
local function q()
for r, s in g do
o(s)
end
table.clear(g)
local r = {}
for s = #f, 1, -1 do
if ad.Shown(f[s], i) then
table.insert(r, f[s])
if #r == ag then
break
end
end
end
for s = #r, 1, -1 do
p(r[s])
end
e.Text = `Now: {j or "nothing"}`
n()
end
local function r(s, t)
local u, v = ad.Add(f, s, (os.date"%X"), t)
local w = ab.Log
if v then
table.insert(w, ad.Line(u))
while #w > ah do
table.remove(w, 1)
end
else
w[math.max(#w, 1)] = ad.Line(u)
end
if not b.Visible or not ad.Shown(u, i) then
return
end
local x = g[#g]
if not v and x and x.Entry == u then
x.Label.Text = ad.Line(u)
return
end
local y = l
p(u)
if y then
n()
end
end
local function s()
local t = ab.Task1
return ad.KindOf(if t then t.Name else nil)
end
local function t()
table.clear(f)
q()
end
local function u()
local v = ab.Notify
local w = {}
for x, y in f do
if ad.Shown(y, i) then
table.insert(w, ad.Line(y))
end
end
if #w == 0 then
v("Console", "There is nothing to copy", { Type = "warning" })
return
end
local x, y = pcall(setclipboard, table.concat(w, "\n"))
if x then
v("Console", "Console output copied", { Type = "success" })
else
v("Console", `Copy failed: {y}`, { Type = "error" })
end
end
local function v(w)
i = w
q()
end
local function w(...)
for x = 1, select("#", ...) do
local y = select(x, ...)
local z = tostring(if type(y) == "table" then ae.Serialize(y) else y)
local A = string.gsub(z, "</?font[^>]*>", ""):split"\n"
r("Info", table.concat(A, "\n", math.max(#A - ai + 1, 1)))
end
end
local function x(y, ...)
local z = ak(...)
if j == z then
return
end
j = z
ab.StatusText = z
if b.Visible then
e.Text = `Now: {z}`
end
if not y then
r(s(), z)
end
end
return {
Clear = t,
Copy = u,
Refresh = q,
SetFilter = v,
Log = function(...)
r(s(), ak(...))
end,
Warn = function(...)
r("Warn", ak(...))
end,
Error = function(...)
r("Error", ak(...))
end,
Event = r,
Table = w,
Status = x,
}
end
end a.cw=function()local ab=a.cache.cw if not ab then ab={c=aa()}a.cache.cw=ab end return ab.c end end do local function aa()
local ab = a.bt()
local ac = a.ct()
local ad = a.cw()
local ae = a.b()
local af = ae.GuiService
a.cu()
local ah = 8
return function(ai, aj)
local ak = ac.CreateConsole()
local b = ak.Main
local c = Vector2.new(450, aj.AbsoluteSize.Y)
local d = ab(b, "Atlas Console", ai, c, Vector2.new(380, 180))
local e = ad(b, ak.Box, ak.Layout, ak.Status)
ak.CopyButton.Activated:Connect(e.Copy)
ak.ClearButton.Activated:Connect(e.Clear)
local function f(g)
for h, i in ak.FilterButtons do
i.BackgroundTransparency = if h == g then 0 else 0.7
end
e.SetFilter(g )
end
for g, h in ak.FilterButtons do
h.Activated:Connect(function()
f(g)
end)
end
f"All"
local function g()
if b.Visible then
b.Visible = false
else
local h = d.SetSize(d.GetExpandedSize().X, aj.AbsoluteSize.Y)
local i = h.X
local j = ai.AbsoluteSize
local k = aj.AbsolutePosition.X + aj.AbsoluteSize.X + ah
local l = math.clamp(k, ah, math.max(ah, j.X - i - ah))
b.Position = UDim2.fromOffset(l, aj.AbsolutePosition.Y + af:GetGuiInset().Y)
b.Visible = true
e.Refresh()
end
end
local h= {
Toggle = g,
Log = e.Log,
Warn = e.Warn,
Error = e.Error,
Table = e.Table,
Event = e.Event,
Status = e.Status,
}
b.Parent = ai
return h
end
end a.cx=function()local ab=a.cache.cx if not ab then ab={c=aa()}a.cache.cx=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
.TweenService
local ae = a.a8()
local af = ae.AddCorner
local ag = ae.AddPadding
local ah = ae.AddListLayout
local ai = 95
local aj = 30
local ak = 23
local b
local c
local d
local e
local function f()
if b then
return b:Clone()
end
local g = (Instance.new"TextButton")
g.AutoButtonColor = false
g.BackgroundColor3 = Color3.new(1, 1, 1)
g.BackgroundTransparency = 0.96
g.BorderSizePixel = 0
g.Text = ""
g.Size = UDim2.new(1, 0, 0, 23)
af(g, 4)
local h = Instance.new"ImageLabel"
h.BackgroundTransparency = 1
h.Position = UDim2.fromOffset(6, 6)
h.Size = UDim2.fromOffset(12, 12)
h.Parent = g
local i = Instance.new"TextLabel"
i.BackgroundTransparency = 1
i.Font = Enum.Font.GothamBold
i.TextColor3 = Color3.fromRGB(237, 237, 237)
i.TextSize = 11.5
i.TextXAlignment = Enum.TextXAlignment.Left
i.Position = UDim2.fromOffset(22, 0)
i.Size = UDim2.new(1, -24, 1, 0)
i.Parent = g
b = g
return g:Clone()
end
local function g()
if c then
return c:Clone()
end
local h = (Instance.new"ScrollingFrame")
h.AutomaticCanvasSize = Enum.AutomaticSize.Y
h.BackgroundTransparency = 1
h.BorderSizePixel = 0
h.CanvasSize = UDim2.new()
h.ScrollBarThickness = 5
h.ScrollBarImageTransparency = 1
h.ScrollingDirection = Enum.ScrollingDirection.Y
h.VerticalScrollBarInset = Enum.ScrollBarInset.None
h.Position = UDim2.fromOffset(ai, aj)
h.Size = UDim2.new(1, -ai, 1, -aj)
ag(h, { Bottom = 5 })
local i = Instance.new"Frame"
i.BackgroundTransparency = 1
i.BorderSizePixel = 0
i.Size = UDim2.new(1, -5, 1, 0)
ah(i, 5)
i.Parent = h
c = h
return h:Clone()
end
local function h()
if d then
return d:Clone()
end
local i = Instance.new"Frame"
i.BackgroundTransparency = 1
i.BorderSizePixel = 0
i.ClipsDescendants = true
i.Position = UDim2.fromOffset(ai, aj)
i.Size = UDim2.new(1, -ai - 5, 0, ak)
i.Visible = false
ah(i, 4).FillDirection = Enum.FillDirection.Horizontal
d = i
return i:Clone()
end
local function i()
if e then
return e:Clone()
end
local j = Instance.new"TextButton"
j.Text = ""
j.AutoButtonColor = false
j.AutomaticSize = Enum.AutomaticSize.X
j.BackgroundColor3 = ae.FolderColor
j.BorderSizePixel = 0
j.Font = Enum.Font.GothamBold
j.TextColor3 = Color3.fromRGB(237, 237, 237)
j.TextSize = 12
j.Size = UDim2.fromOffset(0, ak)
af(j, 4)
ag(j, { Left = 9, Right = 9 })
e = j
return j:Clone()
end
local function j(k, l)
if not k.Parent then
return
end
ad:Create(k, ae.Tween16, {
BackgroundTransparency = l,
}):Play()
end
local function k(l, m, n)
l.Visible = n
l.Parent = if n then m else nil
end
return function(l, m, n, o, p)
local q = f()
q.TextLabel.Text = m
q.ImageLabel.Image = n or ""
q.Parent = l.TabButtons
local r = l.Tabs
local s = #r + 1
local t = if p then h() else nil
local u = if t then aj + ak + 4 else aj
if t then
t.Parent = l.Main
end
local v= {}
local w= {}
local x= {}
local y
local z = g()
z.Position = UDim2.fromOffset(ai, u)
z.Size = UDim2.new(1, -ai, 1, -u)
z.Visible = false
local A
if o then
local B = g()
B.Visible = false
A = B
end
l.Main.Destroying:Once(function()
z:Destroy()
if A then
A:Destroy()
end
end)
q.MouseEnter:Connect(function()
local B = ac.SelectedTab
if not B or B.Index ~= s then
j(q, 0.9)
end
end)
q.MouseLeave:Connect(function()
local B = ac.SelectedTab
if not B or B.Index ~= s then
j(q, 0.96)
end
end)
local function B(C)
if not A then
return
end
local D = C == true
local E = ai / 2
z.Size = if D
then UDim2.new(0.5, -E, 1, -u)
else UDim2.new(1, -ai, 1, -u)
A.Position = UDim2.new(0.5, E, 0, u)
A.Size = UDim2.new(0.5, -E, 1, -u)
k(A, l.Main, z.Visible and D)
for F, G in v do
G.SetLayout(D)
end
end
local function C(D)
if y == D then return end
y = D
for E, F in x do
local G = D == F
F.Button.BackgroundColor3 = if G then ae.ObjectLightColor else ae.FolderColor
F.Button.BackgroundTransparency = 0
for H, I in F.Folders do
I.SetFiltered(not G)
end
end
z.CanvasPosition = Vector2.new()
if A then
A.CanvasPosition = Vector2.new()
end
end
local function D()
for E, F in x do
if F.Button.Visible then
C(F)
return
end
end
C(nil)
end
local function E(F, G)
local H = i()
H.Text = F
H.Parent = t
local I= { Button = H, Folders = G }
table.insert(x, I)
H.MouseEnter:Connect(function()
if y ~= I then
ad:Create(H, ae.Tween16, {
BackgroundColor3 = ae.ObjectLightColor,
BackgroundTransparency = 0.3,
}):Play()
end
end)
H.MouseLeave:Connect(function()
if y ~= I then
ad:Create(H, ae.Tween16, {
BackgroundColor3 = ae.FolderColor,
BackgroundTransparency = 0,
}):Play()
end
end)
local function J()
local K = false
for L, M in G do
if not M.IsHidden() then
K = true
break
end
end
H.Visible = K
if (not K and y == I) or (K and not y) then
D()
end
end
for K, L in G do
w[L] = I
L.SetFiltered(true)
L.OnAvailabilityChanged(J)
end
J()
H.Activated:Connect(function()
C(I)
end)
end
local function F(G)
local H = w[G]
if H and not G.IsHidden() then
C(H)
end
end
local function G(H)
if t then
t.Visible = H
end
if A then
k(A, l.Main, H and ac.Desktop == true)
end
k(z, l.Main, H)
j(q, if H then 0.85 else 0.96)
end
local function H()
local I = ac.SelectedTab
B(ac.Desktop)
if I then
if I.Index ~= s then
local J = r[I.Index]
if J then
J.SetVisible(false)
end
end
I.Name = m
I.Index = s
else
ac.SelectedTab = {
Name = m,
Index = s,
}
end
G(true)
end
if #r == 1 then H() end
q.Activated:Connect(H)
local I= {
Folders = v,
Button = q,
Left = z,
Right = A,
AddNavGroup = E,
SelectGroup = F,
SetVisible = G,
SetLayout = B,
Select = H,
}
B(ac.Desktop)
table.insert(r, I)
return I
end
end a.cy=function()local ab=a.cache.cy if not ab then ab={c=aa()}a.cache.cy=ab end return ab.c end end do local function aa()
local ab = a.a8()
local ac = ab.AddCorner
local ad = ab.AddPadding
local ae
local function af(ag)
local ah = Instance.new"TextBox"
ah.BackgroundColor3 = ab.ObjectColor
ah.BorderSizePixel = 0
ah.ClearTextOnFocus = false
ah.Font = Enum.Font.GothamMedium
ah.PlaceholderColor3 = Color3.fromRGB(200, 200, 200)
ah.PlaceholderText = "Search"
ah.TextColor3 = Color3.fromRGB(200, 200, 200)
ah.TextSize = 13
ah.TextXAlignment = Enum.TextXAlignment.Left
ah.Size = UDim2.new(1, -15, 0, 30)
ac(ah, 4)
ad(ah, { Left = 7 })
ah.Parent = ag
local ai = Instance.new"TextLabel"
ai.BackgroundTransparency = 1
ai.Font = Enum.Font.GothamMedium
ai.TextColor3 = Color3.fromRGB(200, 200, 200)
ai.TextSize = 13
ai.TextXAlignment = Enum.TextXAlignment.Left
ai.Text = "Search settings by name or section."
ai.Size = UDim2.new(1, -15, 0, 16)
ai.Parent = ag
return {
TextBox = ah,
TextLabel = ai,
}
end
local function ag()
if not ae then
local ah = Instance.new"TextButton"
ah.AutoButtonColor = false
ah.BackgroundColor3 = ab.FolderColor
ah.BackgroundTransparency = 0
ah.BorderSizePixel = 0
ah.Text = ""
ah.Size = UDim2.new(1, -15, 0, 48)
ac(ah, 4)
local ai = Instance.new"UIStroke"
ai.Name = "SelectionOutline"
ai.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ai.Thickness = 2
ai.Enabled = false
ai.Parent = ah
local aj = Instance.new"TextLabel"
aj.Name = "Title"
aj.BackgroundTransparency = 1
aj.Font = Enum.Font.GothamMedium
aj.TextColor3 = Color3.fromRGB(200, 200, 200)
aj.TextSize = 15
aj.TextTruncate = Enum.TextTruncate.AtEnd
aj.TextXAlignment = Enum.TextXAlignment.Left
aj.Position = UDim2.fromOffset(10, 5)
aj.Size = UDim2.new(1, -190, 0, 18)
aj.Parent = ah
local ak = Instance.new"TextLabel"
ak.Name = "Path"
ak.BackgroundTransparency = 1
ak.Font = Enum.Font.Gotham
ak.TextColor3 = Color3.fromRGB(165, 165, 165)
ak.TextTransparency = 0.1
ak.TextSize = 13
ak.TextTruncate = Enum.TextTruncate.AtEnd
ak.TextXAlignment = Enum.TextXAlignment.Left
ak.Position = UDim2.fromOffset(10, 25)
ak.Size = UDim2.new(1, -190, 0, 16)
ak.Parent = ah
local b = Instance.new"TextLabel"
b.Name = "Value"
b.BackgroundColor3 = ab.ObjectLightColor
b.BorderSizePixel = 0
b.Font = Enum.Font.GothamMedium
b.TextColor3 = Color3.fromRGB(200, 200, 200)
b.TextSize = 14
b.TextTruncate = Enum.TextTruncate.AtEnd
b.Position = UDim2.new(1, -182, 0.25, 0)
b.Size = UDim2.new(0, 146, 0.5, 0)
ac(b, 4)
b.Parent = ah
local c = Instance.new"TextButton"
c.Name = "Back"
c.AutoButtonColor = false
c.BackgroundTransparency = 1
c.Text = ""
c.Position = UDim2.new(1, -26, 0.5, -8)
c.Size = UDim2.fromOffset(16, 16)
c.Parent = ah
for d = 1, 2 do
local e = Instance.new"Frame"
e.Name = "Stroke"
e.AnchorPoint = Vector2.new(0.5, 0.5)
e.BackgroundColor3 = Color3.fromRGB(165, 170, 178)
e.BorderSizePixel = 0
e.Rotation = if d == 1 then 231 else 129
e.Position = UDim2.fromOffset(8, if d == 1 then 6 else 10)
e.Size = UDim2.fromOffset(6, 1)
e.Parent = c
end
ae = ah
end
return (ae
):Clone()
end
return {
CreateContents = af,
CloneResult = ag,
}
end a.cz=function()local ab=a.cache.cz if not ab then ab={c=aa()}a.cache.cz=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.j().Values
local ae = a.b()
.UserInputService
local af = a.h()
local ag = a.cy()
local ah = a.bD()
local ai = a.a8()
local aj = a.cz()
local ak = 50
local function b()
local c = ac.SelectedTab
return c ~= nil and c.Name == "Search"
end
return function(c)
local d = ag(c, "Search")
d.Button:Destroy()
local e = d.Left
local f = ah(d, "Search Results", e.Frame, nil, { Enabled = true })
local g = f.Box
local h = aj.CreateContents(g)
local i = h.TextLabel
local j = h.TextBox
local k= {}
local l= {}
local m= {}
local n
local o, p = "", 0
local q = 0
local function r(s)
local t = p
p = s
if t ~= 0 then
k[t].SelectionOutline.Enabled = false
end
if s ~= 0 then
local u = k[s]
u.SelectionOutline.Color = ai.MainColor()
u.SelectionOutline.Enabled = true
local v = e.AbsoluteWindowSize.Y
local w = u.AbsolutePosition.Y - e.AbsolutePosition.Y
local x = w + u.AbsoluteSize.Y
if w < 0 or x > v then
local y = if w < 0 or u.AbsoluteSize.Y >= v then w else x - v
local z = math.max(0, e.AbsoluteCanvasSize.Y - v)
local A = e.CanvasPosition
e.CanvasPosition = Vector2.new(A.X, math.clamp(A.Y + y, 0, z))
end
end
end
local function s(t)
local u = l[t]
if u and u.IsAvailable() then
j:ReleaseFocus()
u.NavigateTo()
end
end
local function t()
r(0)
e.CanvasPosition = Vector2.new()
local u = q
q = 0
if o == "" then
i.Text = "Search settings by name or section"
else
local v = 0
for w, x in m do
if not x.IsAvailable() or not x.SearchText:find(o, 1, true) then
continue
end
v += 1
if v > ak then
continue
end
q = v
local y = q
local z = k[y]
if not z then
local A = aj.CloneResult()
z = A
A.LayoutOrder = y + 2
A.Parent = g
k[y] = A
local function B()
s(y)
end
A.Activated:Connect(B)
A.Back.Activated:Connect(B)
A.MouseEnter:Connect(function()
A.BackgroundTransparency = 0.4
end)
A.MouseLeave:Connect(function()
A.BackgroundTransparency = 0
end)
end
if l[y] ~= x then
l[y] = x
z.Visible = true
z.Path.Text = x.Path
z.Title.Text = x.Title
end
local A = x.ID
local B = if A then ad[A] else nil
if B == nil then
z.Value.Text = x.Kind
elseif type(B) == "boolean" then
z.Value.Text = if B then "On" else "Off"
elseif type(B) == "table" then
local C = {}
for D, E in B do
if E then
table.insert(C, D)
end
end
table.sort(C)
z.Value.Text = if #C > 0 then table.concat(C, ", ") else "None"
else
z.Value.Text = tostring(B)
end
end
i.Text = if q == 0
then "No matching pages or settings"
elseif v > q then `{q} of {v} result(s)`
else `{v} result(s) across the menu`
end
for v = q + 1, u do
k[v].Visible = false
l[v] = nil
end
end
local function u()
j:ReleaseFocus()
if b() and n then
local v = n
n = nil
v.Select()
end
end
j.FocusLost:Connect(function(v)
local w = if p == 0 then 1 else p
r(0)
if v and b() then
s(w)
end
end)
af.Add("search_navigation", ae.InputBegan:Connect(function(v)
if v.KeyCode == Enum.KeyCode.Tab and b() and j:IsFocused() then
local w = q
if w > 0 then
local x = ae:IsKeyDown(Enum.KeyCode.LeftShift)
or ae:IsKeyDown(Enum.KeyCode.RightShift)
if x then
r(if p <= 1 then w else p - 1)
else
r(p % w + 1)
end
end
end
end))
j:GetPropertyChangedSignal"Text":Connect(function()
local v = j.Text
local w, x = v:gsub("\t", "")
if x > 0 then
local y = j.CursorPosition
j.Text = w
if y > 0 then
local z, A =v:sub(1, y - 1):gsub("\t", "")
j.CursorPosition = y - A
end
end
local y = string.lower(w:match"^%s*(.-)%s*$"or "")
if y ~= o then
o = y
t()
end
end)
local function v()
if b() then
u()
else
local w = ac.SelectedTab
n = if w then c.Tabs[w.Index] else nil
d.Select()
j.Text = ""
j:CaptureFocus()
end
end
local function w(x)
m = x
t()
end
return {
TextBox = j,
IsOpen = b,
Close = u,
Toggle = v,
SetItems = w,
}
end
end a.cA=function()local ab=a.cache.cA if not ab then ab={c=aa()}a.cache.cA=ab end return ab.c end end do local function aa()
local ab = a.cq()
local ac = a.b()
.HttpService
local ad = "atlas/_layout.json"
local ae = 6
local af= {}
do
local ag, ah = pcall(function()
return if isfile(ad) then ac:JSONDecode(readfile(ad)) else nil
end)
if ag and type(ah) == "table" then
af = ah 	end
end
local function ag()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(ad, ac:JSONEncode(af))
end)
end
return function(
ah,
ai,
aj,
ak,
b,
c
)
ai.AnchorPoint = Vector2.zero
local function d(e)
local f = ah.AbsoluteSize
local g = ai.Size
local h = af[aj]
local i = if e then 1 elseif type(h) == "table" and type(h[1]) == "number" then h[1] else ak
local j = if type(h) == "table" and type(h[2]) == "number" then h[2] else b
local k, l = ab.Clamp({
X = i * f.X - g.X.Offset / 2,
Y = j * f.Y,
Width = g.X.Offset,
Height = g.Y.Offset,
}, f.X, f.Y)
ai.Position = UDim2.fromOffset(k, l)
end
local e = Instance.new"UIDragDetector"
e.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
e.Parent = ai
local f
local g
local h = false
local function i(j)
local k, l = f, g
if not k or not l then
return
end
local m = j - k
h = h or m.Magnitude >= ae
if not h then
return
end
local n, o = ah.AbsoluteSize, ai.Size
local p, q = ab.Clamp({
X = l.X.Offset + m.X,
Y = l.Y.Offset + m.Y,
Width = o.X.Offset,
Height = o.Y.Offset,
}, n.X, n.Y)
ai.Position = UDim2.fromOffset(p, q)
end
e.DragStart:Connect(function(j)
f, g, h = j, ai.Position, false
end)
e.DragContinue:Connect(i)
e.DragEnd:Connect(function(j)
i(j)
if h then
local k = ah.AbsoluteSize
local l = ai.Position.X.Offset + ai.Size.X.Offset / 2
af[aj] = { l / k.X, ai.Position.Y.Offset / k.Y }
ag()
elseif f and c then
c()
end
f, g = nil, nil
end)
d()
ah:GetPropertyChangedSignal"AbsoluteSize":Connect(function()
d()
end)
return d
end
end a.cB=function()local ab=a.cache.cB if not ab then ab={c=aa()}a.cache.cB=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j()
local ad = a.u()
local ae = a.an()
local af = a.cB()
local ag = a.cq()
local ah = a.a8()
local ai = Color3.fromRGB(200, 60, 60)
local aj = Color3.fromRGB(50, 160, 80)
return function(ak, b)
local c = Instance.new"Frame"
c.BackgroundColor3 = ah.BackgroundColor
c.BackgroundTransparency = 0.15
c.BorderSizePixel = 0
c.Size = UDim2.fromOffset(230, 44)
c.Visible = false
ah.AddCorner(c, 6)
local function d(e, f)
local g = Instance.new"TextLabel"
g.BackgroundTransparency = 1
g.Font = Enum.Font.GothamMedium
g.TextColor3 = Color3.new(1, 1, 1)
g.TextSize = f
g.TextTruncate = Enum.TextTruncate.AtEnd
g.TextXAlignment = Enum.TextXAlignment.Left
g.Position = UDim2.fromOffset(8, e)
g.Size = UDim2.new(1, -66, 0, 16)
g.Text = ""
g.Parent = c
return g
end
local e = d(5, 12)
local f = d(23, 11)
local g = Instance.new"TextButton"
g.Text = ""
g.AnchorPoint = Vector2.new(1, 0.5)
g.BorderSizePixel = 0
g.Font = Enum.Font.GothamBold
g.Position = UDim2.new(1, -6, 0.5, 0)
g.Size = UDim2.fromOffset(46, 32)
g.TextColor3 = Color3.new(1, 1, 1)
g.TextSize = 12
ah.AddCorner(g, 5)
g.Parent = c
g.Activated:Connect(function()
local h = ac.State.autofarm
ac.Set("autofarm", not h)
if h then
ab.Context.Cancelled = true
ab.Humanoid:Move(Vector3.zero, false)
end
end)
c.Parent = ak
local h = af(ak, c, "status", 1, 0.24)
local i, j = false, false
local function k()
local l = if b.Visible then b.Position.X.Offset + b.AbsoluteSize.X else nil
local m = ag.StatusWidth(ak.AbsoluteSize.X, l)
c.Visible = i and m ~= nil
if m and (math.abs(c.Size.X.Offset - m) > 1 or j ~= (l ~= nil)) then
j = l ~= nil
c.Size = UDim2.fromOffset(m, c.Size.Y.Offset)
h(j)
end
end
local function l()
k()
local m = ac.State.autofarm
e.Text = if m then ab.StatusText or "Starting" else "Stopped"
f.Text = `{ae.Rate or "0"}/h, session {ae.Gain or "0"}`
g.Text = if m then "Stop" else "Start"
g.BackgroundColor3 = if m then ai else aj
end
return function(m)
i = m
k()
if not m then
ad.Cancel"status_overlay"
elseif not ad.Get"status_overlay"then
ad.Add("status_overlay", function()
while true do
l()
task.wait(0.5)
end
end)
end
end
end
end a.cC=function()local ab=a.cache.cC if not ab then ab={c=aa()}a.cache.cC=ab end return ab.c end end do local function aa()
local ab = a.cB()
local ac = a.a8()
return function(ad, ae)
local af = Instance.new"ImageButton"
af.BackgroundTransparency = 1
af.Image = "rbxasset://textures/ui/TopBar/iconBase.png"
af.Size = UDim2.fromOffset(44, 44)
af.Visible = false
ac.AddCorner(af, 6)
local ag = Instance.new"ImageLabel"
ag.BackgroundTransparency = 1
ag.Image = "rbxassetid://120901539385431"
ag.Position = UDim2.fromOffset(8, 8)
ag.Size = UDim2.fromOffset(28, 28)
ag.Parent = af
af.Parent = ad
ab(ad, af, "toggle", 0.76, 0.02, function()
ae.Visible = not ae.Visible
end)
return function(ah)
if af.Visible and not ah then
ae.Visible = true
end
af.Visible = ah
end
end
end a.cD=function()local ab=a.cache.cD if not ab then ab={c=aa()}a.cache.cD=ab end return ab.c end end do local function aa()
local ab = a.b()
.TweenService
local ac = a.a8()
return function(ad)
local ae = Instance.new"UIStroke"	ae.Name = "SearchHighlight"
ae.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ae.Color = ac.MainColor()
ae.Thickness = 3
ae.Parent = ad
task.delay(0.9, function()
if not ae.Parent then
return
end
local af = ab:Create(ae, ac.Tween16, {
Transparency = 1,
})
af.Completed:Once(function() ae:Destroy() end)
af:Play()
end)
end
end a.cE=function()local ab=a.cache.cE if not ab then ab={c=aa()}a.cache.cE=ab end return ab.c end end do local function aa()
local ab
return function(ac, ad)
if not ab then
local ae = Instance.new"Frame"
ab = ae
ae.BackgroundTransparency = 1
ae.Size = UDim2.new(1, 0, 0, 20)
end
local ae = ab:Clone()
if ad then
ae.Size = UDim2.new(1, 0, 0, ad)
end
ae.Parent = ac
return ae
end
end a.cF=function()local ab=a.cache.cF if not ab then ab={c=aa()}a.cache.cF=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.bz()
local ae = a.a8()
local af = ae.AddCorner
local ag
local function ah()
if not ag then
local ai = Instance.new"Frame"
ag = ai
ai.BackgroundColor3 = ae.ObjectColor
ai.BorderSizePixel = 0
ai.Size = UDim2.new(1, -15, 0, 20)
af(ai, 4)
local aj = Instance.new"TextBox"
aj.BackgroundTransparency = 1
aj.ClearTextOnFocus = false
aj.Font = Enum.Font.GothamBold
aj.MultiLine = false
aj.PlaceholderColor3 = Color3.fromRGB(200, 200, 200)
aj.TextColor3 = Color3.fromRGB(200, 200, 200)
aj.TextSize = 13
aj.TextXAlignment = Enum.TextXAlignment.Left
aj.Text = ""
aj.Position = UDim2.fromOffset(10, 0)
aj.Size = UDim2.new(1, -10, 1, 0)
aj.Parent = ai
end
return (ag
):Clone()
end
return function(
ai,
aj,
ak,
b,
c,
d
)
local e = ah()
local f = e.TextBox
local g = if d then d.Width else nil
local h = if d then d.Number else nil
local i = if d then d.Clear else nil
if g then
e.Size = UDim2.fromOffset(g, 20)
end
local j = if b == nil then "" else tostring(b)
local function k(l)
f.Text = if l then j elseif j == "" then aj else `{aj}: {j}`
end
k(false)
f.Focused:Connect(function() k(true) end)
f.FocusLost:Connect(function()
local l = if h then tonumber(f.Text) else f.Text
if l then
j = tostring(l)
if c then
c(ak, l)
end
end
if i then j = "" end
k(false)
end)
ac.BindUpdate(e, ak, function(l)
if i then
return
end
if l == nil then
j = ""
elseif h then
local m = tonumber(l)
j = if m then tostring(m) else ""
else
j = tostring(l)
end
k(f:IsFocused())
end)
local l = e
if d and d.Indent then
l = Instance.new"Frame"
l.BackgroundTransparency = 1
l.Size = if g then UDim2.fromOffset(g + 22, 20) else e.Size
local m = Instance.new"ImageLabel"
m.BackgroundTransparency = 1
m.Image = ae.IndentIcon
m.Position = UDim2.fromOffset(5, 4)
m.Size = UDim2.fromOffset(12, 12)
m.Parent = l
e.Position = UDim2.fromOffset(22, 0)
e.Size = UDim2.new(1, -22, 1, 0)
e.Parent = l
end
ad.Bind(l, d and d.ShowIf)
l.Parent = ai
return l
end
end a.cG=function()local ab=a.cache.cG if not ab then ab={c=aa()}a.cache.cG=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.b()
local ae = ad.TextService
local af = ad.TweenService
local ag = a.by()
local ah = a.bz()
local ai = a.a8()
local aj = ai.AddCorner
local ak = "rbxassetid://266543268"
local b
return function(c, d, e, f)
if not b then
local g = Instance.new"TextButton"
g.Text = ""
b = g
g.AutoButtonColor = false
g.BorderSizePixel = 0
g.ClipsDescendants = true
g.Font = Enum.Font.GothamBold
g.TextColor3 = Color3.new(1, 1, 1)
g.TextSize = 13
g.Size = UDim2.fromOffset(91, 20)
aj(g, 4)
end
local g = b:Clone()
local h = if f then f.Color else nil
if h then
g.BackgroundColor3 = h
else
ai.BindMainColor(g)
end
g.Text = d
local i = if f then f.Confirm else nil
local j = if i then ag(d, i) else nil
local k = ae:GetTextSize(d, 13, Enum.Font.GothamBold, Vector2.new(300, 0)).X + 20
g.Size = UDim2.fromOffset(k, 20)
if f and f.Big then
g.Size = UDim2.new(1, -12, 0, 34)
g.TextSize = 15
end
g.Activated:Connect(function()
local l = Instance.new"ImageLabel"
l.BackgroundTransparency = 1
l.ImageTransparency = 0.5
l.Image = ak
l.Parent = g
local m = ad.UserInputService:GetMouseLocation()
l.Position = UDim2.fromOffset(m.X - l.AbsolutePosition.X, m.Y - l.AbsolutePosition.Y)
local n = g.AbsoluteSize.X * 1.5
local o = af:Create(l, ai.Tween16, {
Size = UDim2.fromOffset(n, n),
Position = UDim2.new(0.5, -n / 2, 0.5, -n / 2),
ImageTransparency = 1,
})
o.Completed:Once(function() l:Destroy() end)
o:Play()
if e and (not j or j()) then
ac.RunAction(e)
end
end)
ah.Bind(g, f and f.ShowIf)
g.Parent = c
return g
end
end a.cH=function()local ab=a.cache.cH if not ab then ab={c=aa()}a.cache.cH=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.b()
local ae = ad.GuiService
local af = a.bu()
local ag = a.cH()
local ah = a.bv()
local ai = a.bK()
local aj = a.cF()
local ak = a.cG()
local b = a.bz()
local c = a.a8()
local d = c.OriginalColor
local e
local function f(g)
return string.format("%d, %d, %d", math.round(g.R * 255), math.round(g.G * 255), math.round(g.B * 255))
end
local function g()
if not e then
local h = Instance.new"Frame"
e = h
h.BackgroundTransparency = 1
h.BorderSizePixel = 0
h.Size = UDim2.fromOffset(180, 180)
local i = Instance.new"UIDragDetector"
i.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
i.Parent = h
local j = Instance.new"ImageLabel"
j.BackgroundTransparency = 1
j.Image = "rbxassetid://102199950536953"
j.Size = UDim2.fromScale(1, 1)
j.Parent = h
local k = Instance.new"ImageLabel"
k.AnchorPoint = Vector2.new(0.5, 0.5)
k.BackgroundTransparency = 1
k.Image = "rbxassetid://93079291196574"
k.Size = UDim2.fromOffset(20, 20)
k.Parent = j
end
return (e
):Clone()
end
return function(
h,
i,
j,
k,
l,
m,
n
)
local o, p = pcall(Color3.fromHex, l)
local q = if o then p else c.MainColor()
local r = ag(i, j)
b.Bind(r, n and n.ShowIf)
local s
local t
local u = q
local v, w, x = q:ToHSV()
local y = `colorpicker:{k}:brightness`
local z = `colorpicker:{k}:hex`
local A = `colorpicker:{k}:rgb`
r.Activated:Connect(function()
if t then
t:Destroy()
t = nil
s = nil
return
end
local B = ah(h.Screen, h.Main, "Color Picker")
t = B.Instance
B.Box.TextBox:Destroy()
aj(B.Box, 10)
B.Instance.Destroying:Once(function()
t = nil
s = nil
end)
local C = ae:GetGuiInset()
local D
local E
local F = g()
local G = F.ImageLabel.ImageLabel
F.Parent = B.Box
local H = ai(B.Box, "", y, 0, 1, x, function(H, I)
if s then
s(v, w, I, true)
end
end, { Step = 0.01, NoTextBox = true })
local I = ac.GetUpdateEvent(y)
H.BackgroundColor3 = Color3.new(1, 1, 1)
for J, K in H:GetChildren() do
if K:IsA"GuiObject"and K.Name ~= "Drag" then
K.Visible = false
end
end
ak(B.Box, "Hex", z, "", function(J, K)
if s and type(K) == "string" then
local L, M = pcall(Color3.fromHex, K)
if L then
local N, O, P = M:ToHSV()
s(N, O, P, true)
else
D(`#{u:ToHex()}`)
end
end
end)
ak(B.Box, "RGB", A, "", function(J, K)
if s and type(K) == "string" then
local L, M, N = K:match"^(%d+),%s*(%d+),%s*(%d+)$"
L, M, N = tonumber(L), tonumber(M), tonumber(N)
if L and M and N and L <= 255 and M <= 255 and N <= 255 then
local O = Color3.fromRGB(L, M, N)
local P, Q, R = O:ToHSV()
s(P, Q, R, true)
else
E(f(u))
end
end
end)
D = ac.GetUpdateEvent(z)
E = ac.GetUpdateEvent(A)
ac.Events[y] = nil
ac.Events[z] = nil
ac.Events[A] = nil
local J = Instance.new"ImageLabel"
J.AnchorPoint = Vector2.new(0.5, 0.5)
J.BackgroundTransparency = 1
J.Image = "rbxassetid://15702060640"
J.Size = UDim2.fromOffset(20, 20)
J.Parent = H
local K = Instance.new"UIGradient"
K.Parent = H
s = function(L, M, N, O)
v, w, x = L, M, N
local P = Color3.fromHSV(L, M, N)
u = P
K.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(L, M, 1))
J.Position = UDim2.fromScale(N, 0.5)
local Q = M / 2
local R = L * 2 * math.pi - math.pi
G.Position = UDim2.fromScale(0.5 + math.cos(R) * Q, 0.5 - math.sin(R) * Q)
if I then
I(N)
end
local S = `#{P:ToHex()}`
D(S)
E(f(P))
if O and m then
m(k, S)
end
end
F.UIDragDetector.DragContinue:Connect(function(L)
if s then
local M = (L - C - F.AbsolutePosition) / F.AbsoluteSize - Vector2.new(0.5, 0.5)
local N = M * Vector2.new(1, -1)
local O = (math.atan2(N.Y, N.X) + math.pi) / (2 * math.pi)
local P = math.min(N.Magnitude * 2, 1)
s(O, P, x, true)
end
end)
s(v, w, x)
local L = af(B.Bar, "Reset", UDim2.new(1, -155, 0, 3.5))
L.Activated:Connect(function()
if s then
local M, N, O = d:ToHSV()
s(M, N, O, true)
end
end)
end)
ac.GetEvents(k).Update = function(B)
if type(B) == "string" then
local C, D = pcall(Color3.fromHex, B)
if C and D:ToHex() ~= u:ToHex() then
u = D
v, w, x = D:ToHSV()
if s then
s(v, w, x)
end
end
end
end
return r
end
end a.cI=function()local ab=a.cache.cI if not ab then ab={c=aa()}a.cache.cI=ab end return ab.c end end do local function aa()a.g()
local ac = a.j()
local ad = a.a8()
local ae = a.cE()
local af = a.cy()
local ag = a.bD()
local ah = a.cF()
local ai = a.bQ()
local aj = a.bA()
local ak = a.bM()
local b = a.bK()
local c = a.cG()
local d = a.cH()
local e = a.cI()
local function f(g, h, i)
ac.Set(g, h, i)
end
local function g(
h,
i,
j,
k,
l,
m,
n
)
local function o()
return l.Visible and not n.IsHidden()
end
local function p()
m.Select()
m.SelectGroup(n)
n.SetOpen(true)
task.delay(0.12, function()
local q = l.Parent
while q and not q:IsA"ScrollingFrame"do
q = q.Parent
end
if not q or not q:IsA"ScrollingFrame"then
return
end
local r = l.AbsolutePosition.Y - q.AbsolutePosition.Y + q.CanvasPosition.Y - 12
local s = math.max(0, q.AbsoluteCanvasSize.Y - q.AbsoluteWindowSize.Y)
q.CanvasPosition = Vector2.new(0, math.clamp(r, 0, s))
ae(l)
end)
end
return {
Title = h,
Path = i,
Kind = j,
ID = k,
SearchText = string.lower(`{h}{k or ""}`),
IsAvailable = o,
NavigateTo = p,
}
end
return function(h, i)
local j = {}
for k, l in i do
local m = false
local n = false
local o= {}
local p= {}
for q, r in l.Children do
if r.Kind == "navbar" then
m = true
p[r] = {}
for s, t in r.Children do
table.insert(o, {
Data = t,
Group = r,
})
end
else
table.insert(o, {
Data = r,
})
end
end
for q, r in o do
local s = r.Data.Options
if s and s.Right then
n = true
break
end
end
local q = af(h, l.Title, l.Icon, n, m)
for r, s in o do
local t = s.Data
local u = s.Group
local v = ag(
q,
t.Title,
q.Left.Frame,
if q.Right then q.Right.Frame else nil,
t.Options
)
if u then
table.insert(p[u], v)
end
if not t.Children then
continue
end
local w = if u and u.Title ~= t.Title
then `{l.Title} / {u.Title} / {t.Title}`
else `{l.Title} / {t.Title}`
for x, y in t.Children do
local z
local A
if y.Kind == "label" then
ai(v.Box, y.Text, y.ID, y.Options)
continue
elseif y.Kind == "space" then
ah(v.Box, y.Height)
continue
elseif y.Kind == "button" then
z = d(v.Box, y.Title, y.ID, y.Options)
A = "Button"
elseif y.Kind == "switch" then
local B = ac.Values[y.ID]
local C = if type(B) == "boolean" then B else y.Default
z = aj(v.Box, y.Title, y.ID, C, f, y.Options)
A = "Switch"
elseif y.Kind == "dropdown" then
local B = ac.Values[y.ID]
local C = if B ~= nil then B else y.Default
local D = y.Options
local E = if D and D.Clear then ac.RunAction else f
local F
F = ak(
v.Box,
y.Title,
y.ID,
y.Values,
C,
E,
D,
function(G)
v.SetChildHeight(F, G)
end
)
z = F
A = "Dropdown"
elseif y.Kind == "slider" then
A = "Slider"
local B = ac.Values[y.ID]
local C = if type(B) == "number"
and B <= y.Max
and B >= y.Min
then B
else (y.Default or y.Min)
z = b(
v.Box,
y.Title,
y.ID,
y.Min,
y.Max,
C,
f,
y.Options
)
elseif y.Kind == "textbox" then
local B = ac.Values[y.ID]
local C = if B ~= nil then B else y.Default
local D = y.Options
local E= if D and D.Clear
then ac.RunAction
else f
z = c(v.Box, y.Title, y.ID, C, E, D)
A = "TextBox"
elseif y.Kind == "colorpicker" then
local B = ac.Values[y.ID]
local C = if type(B) ~= "string"
then (y.Default or `#{ad.OriginalColor:ToHex()}`)
else B
z = e(h, v.Box, y.Title, y.ID, C, f, y.Options)
A = "ColorPicker"
else
warn(`Unknown item kind: {y.Kind}`)
continue
end
table.insert(j, g(y.Title, w, A, y.ID, z, q, v))
end
end
for r, s in l.Children do
if s.Kind == "navbar" then
q.AddNavGroup(s.Title, p[s])
end
end
end
return j
end
end a.cJ=function()local ab=a.cache.cJ if not ab then ab={c=aa()}a.cache.cJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
local ae = ad.CoreGui
local af = ad.UserInputService
local ag = ad.WaitWhile
local ah = a.h()
local ai = a.u()
local aj = a.M().List
local ak = a.bb()
.Close
local b = a.cq()
local c = a.a8()
local d = c.AddCorner
local e = c.AddPadding
local f = c.AddListLayout
local g = a.bu()
local h = a.cs()
local i = a.cx()
local j = a.cA()
local k = a.cC()
local l = a.br()
local m = a.cD()
local n = a.bt()
local o = a.cJ()
return function(p)	if _G.atlas then
_G.atlas:Destroy()
ag(function()
return _G.atlas ~= nil
end, 3)
end
local q = Instance.new"ScreenGui"
q.DisplayOrder = -1
q.ScreenInsets = Enum.ScreenInsets.None
local r = pcall(function()
q.Parent = if gethui then gethui() else ae
end)
if not r or not q.Parent then
q.ResetOnSpawn = false
q.Parent = ad.LocalPlayer.PlayerGui
end
_G.atlas = q
local s = Vector2.new(b.WindowSize(q.AbsoluteSize.X, q.AbsoluteSize.Y))
ac.Desktop = b.TwoColumns(s.X, s.Y)
local t= {}
local u = (Instance.new"Frame")
u.Active = true
u.BackgroundColor3 = c.BackgroundColor
u.BorderSizePixel = 0
u.ClipsDescendants = true
d(u, 5)
u.Parent = q
ac.Window = u
local v = Instance.new"Frame"
v.BackgroundColor3 = c.TabsBackColor
v.BorderSizePixel = 0
v.Position = UDim2.fromOffset(0, 25)
v.Size = UDim2.new(0, 90, 1, -25)
d(v, 5)
v.Parent = u
local w = Instance.new"ScrollingFrame"
w.AutomaticCanvasSize = Enum.AutomaticSize.Y
w.BackgroundTransparency = 1
w.BorderSizePixel = 0
w.CanvasSize = UDim2.new()
w.ScrollBarThickness = 0
w.ScrollingDirection = Enum.ScrollingDirection.Y
w.Position = UDim2.fromOffset(5, 5)
w.Size = UDim2.new(1, -5, 1, -10)
e(w, { Right = 10, Bottom = 10 })
f(w, 4)
w.Parent = v
local function x(y)
local z = b.TwoColumns(y.X, y.Y)
if z ~= ac.Desktop then
ac.Desktop = z
local A = ac.SelectedTab
local B = if A then t[A.Index] else nil
if B then
B.SetLayout(z)
end
end
end
local y = n(u, p, q, s, Vector2.new(450, 280), {
OnSizeChanged = x,
})
local z = y.Bar
local A = z.TextLabel
local function B(C)
local D = if C and C:match"%S"then C else nil
A.Text = D or p
end
local C, D = q.AbsoluteSize, y.GetExpandedSize()
u.Position = UDim2.fromOffset(b.WindowPosition(C.X, C.Y, D.X, D.Y))
local E = m(q, u)
local F = k(q, u)
ac.Notify = h(q)
local G
local H = i(q, u)
local I = g(z, "Console", UDim2.new(1, -90, 0.1, 0))
I.Activated:Connect(H.Toggle)
ac.Console = H
ah.Add("keybinds", af.InputBegan:Connect(function(J)
if J.KeyCode == Enum.KeyCode.Semicolon then
if af:GetFocusedTextBox() then
return
end
u.Visible = not u.Visible
return
end
if G then
if J.KeyCode == Enum.KeyCode.Escape and G.IsOpen() then
G.Close()
return
end
if J.KeyCode == Enum.KeyCode.F and (
af:IsKeyDown(Enum.KeyCode.LeftControl)
or af:IsKeyDown(Enum.KeyCode.RightControl)
) then
local K = af:GetFocusedTextBox()
if not K or K == G.TextBox then
u.Visible = true
y.SetCollapsed(false)
G.Toggle()
end
end
end
end))
q.Destroying:Connect(function()
ac.Active = false
l.Restore()
ak()
ah.DisconnectAll()
ai.CancelAll()
local J = ac.Gyro
local K = ac.Root
if J then
J:Destroy()
ac.Gyro = nil
end
ag(function()
return K.AssemblyLinearVelocity.Magnitude > 0.1
end, 2)
for L in aj do
restorefunction(L)
end
if _G.atlas == q then
_G.atlas = nil
end
end)
local J= function(J, K)
G = j(J)
local L = g(z, "Search", UDim2.new(1, -155, 0.1, 0))
L.Activated:Connect(G.Toggle)
local M = o(J, K)
G.SetItems(M)
end
return {
Screen = q,
Main = u,
TabButtons = w,
Tabs = t,
SetTitle = B,
SetMobileToggle = E,
SetScale = y.SetScale,
SetStatusOverlay = F,
Load = J,
}
end
end a.cK=function()local ab=a.cache.cK if not ab then ab={c=aa()}a.cache.cK=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
local ad = ac.RunService
local ae = ac.LocalPlayer
local af = ac.WaitWhile
local ag = a.m()
.Button
local ah = a.aW().Move
local function ai(aj)
local ak = (workspace.Honeycombs:FindFirstChild(`Hive{aj}`) )
if ak and not ak.Owner.Value then
for b = 1, 4 do
if ae:FindFirstChild"Honeycomb"then
return true
end
if ak.Owner.Value then
break
end
if ab.Humanoid.Health == 0 then
ae.CharacterAdded:Wait()
task.wait(1)
end
table.clear(ab.Context)
local c = ak.Platform.Value
if c and ah(ak.patharrow.Base.Position, `Hive{aj}`) then
local d, e = ag("Hives", true, ae, c)
if d == "Claim Hive" and e ~= "Red" then
ag("Hives", nil, ae, c)
af(function()
return not ae:FindFirstChild"Honeycomb"
end, 4)
if ae:FindFirstChild"Honeycomb"then
return true
end
end
end
end
end
return false
end
return function()
if _G.disable_hive then
return
end
local aj = _G.hive
local ak, b, c = 6, 1, -1
if aj then
ak, b, c = 1, 6, 1
end
while not ae:FindFirstChild"Honeycomb"and ad.Heartbeat:Wait() do
if aj and ai(aj) then
break
end
for d = ak, b, c do
if ae:FindFirstChild"Honeycomb"or ai(d) then
break
end
end
if ae:FindFirstChild"Honeycomb"then
break
end
end
af(function()
return ae.SpawnPos.Value.Position.Y < 0
end, 4)
end
end a.cL=function()local ab=a.cache.cL if not ab then ab={c=aa()}a.cache.cL=ab end return ab.c end end do local function aa()
local ab = 3
local ac= {
Ladybug = 10,
["Rhino Beetle"] = 10,
Spider = 14,
Mantis = 14,
Scorpion = 13,
Werewolf = 13,
}
return function(ad)
for ae, af in ac do
if string.find(ad, ae, 1, true) == 1 then
return af + ab
end
end
return nil
end
end a.cM=function()local ab=a.cache.cM if not ab then ab={c=aa()}a.cache.cM=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().State
local ad = a.M().Items
local ae = a.i()
local af = ae.Context
local ag = a.t()
local ah = ag.EnabledTasks
local ai = a.b()
.LocalPlayer
local aj = a.h()
local ak = a.cM()
local b = a.n().Find
local c = ad.Mob
local d= {}
local e= {
["Coconut Crab (Lvl 12)"] = "CocoCrab",
["King Beetle (Lvl 7)"] = "KingBeetle",
["Stump Snail (Lvl 6)"] = "StumpSnail",
["Tunnel Bear (Lvl 9)"] = "TunnelBear",
}
local f= {
Stick = ad.StickBug,
Snowbear = ad.Snowbear,
["Windy Bee"] = ad.WindyMob,
["Commando Chick"] = ad.Commando,
}
local function g(h)
for i, j in f do
if string.find(h, i, 1, true) then
return j
end
end
return nil
end
local function h(i, j)
ad[i] = j
if i == "StumpSnail" then
ah.avoidsnail = if j then true else nil
end
end
local function i(j)
if not j:IsA"Model"then
return
end
local k = j.Name
if k == "Mondo Chick (Lvl 8)" then
ad.Mondo = j
ah.avoidmondo = true
if ae.Task1 and ah.mondo then
af.Cancelled = true
elseif ae.Task2 then
af.Cancelled2 = true
end
return
end
local l = e[k]
if l then
local m = j:WaitForChild("Target", 2)
if not m or not m:IsA"ObjectValue"or not j.Parent or not ae.Active then
return
end
if m.Value == ai then
d[j] = l
h(l, j)
end
return
end
local m = g(k)
if m then
m[j] = true
return
end
local n = string.find(k, "Vicious", 1, true) ~= nil
local o = not n and string.find(k, "Aphid", 1, true) ~= nil
if n or o then
if o and not ac.aphid then
return
end
local p = j:WaitForChild("HumanoidRootPart", 2)
if not p or not p:IsA"BasePart"or not j.Parent or not ae.Active then
return
end
local q = b(p.Position)
if not q then
return
end
if n then
ad.Vicious = {
Instance = j,
Gifted = string.find(k, "Gifted Vicious", 1, true) ~= nil,
Lvl = tonumber(string.match(k, "%d+")) or 1,
Field = q,
Root = p,
}
ah.avoidvicious = true
else
ad.Aphid[j] = { Field = q, Root = p }
ah.avoidaphid = true
end
else
c[j] = true
local p = ae.Task1
if p and p.Name == "ants" then
af.Cancelled2 = true
end
if
ac.avoid_mobs and ak(k)
then
local q = j:WaitForChild("Target", 2)
if q and q:IsA"ObjectValue"and j.Parent and ae.Active then
local r = q.Value
if r and r.Name == ai.Name then
ag.Cancel("avoidmobs", true, ae.Task2, "Cancelled2")
end
end
end
end
end
local function j(k)
local l = d[k]
local m = ad.Vicious
if l then
d[k] = nil
h(l, nil)
elseif ad.Mondo == k then
ad.Mondo = nil
ah.avoidmondo = nil
elseif m and m.Instance == k then
ad.Vicious = nil
ah.avoidvicious = nil
elseif ad.Aphid[k] then
ad.Aphid[k] = nil
if not next(ad.Aphid) then
ah.avoidaphid = nil
end
elseif c[k] then
c[k] = nil
elseif k:IsA"Model"then
local n = g(k.Name)
if n then
n[k] = nil
end
end
end
local k = workspace.Monsters
aj.Add("monsters1", k.ChildAdded:Connect(i))
aj.Add("monsters2", k.ChildRemoved:Connect(j))
for l, m in k:GetChildren() do
task.spawn(i, m)
end
return true
end a.cN=function()local ab=a.cache.cN if not ab then ab={c=aa()}a.cache.cN=ab end return ab.c end end do local function aa()
local ab = a.j().State
local ac = a.M().Items
local ad = a.h()
local ae = a.i()
local af = ae.Context
local ag = a.t()
local ah = ag.EnabledTasks
local ai = ag.Cancel
local aj = ag.CancelTask2
local ak = ac.Avoid
local b = ac.Guiding
local c = ac.Fuzzbomb
local d = os.clock
local e = task.delay
local f= {}
local g= {}
local h = d() - 10
local function i(j)
if not j:IsA"BasePart"and not j:IsA"Folder"then
return
end
local k = j.Name
if k == "WarningDisk" then
if j:IsA"BasePart"and not f[j] then
local l = j.Position
f[j] = l
g[l] = (g[l] or 0) + 1
local m = math.max(j.Size.X, j.Size.Z) * 0.5 + 4
ak[l] = math.max(ak[l] or 0, m)
local n = ac.Vicious
if n and ae.Task2 and ae.Root and (ae.Root.Position - j.Position).Magnitude < m + 12 then
af.Cancelled2 = true
elseif j.Size.X == 10 and ae.Status == "farm" then
local o = d()
if o - h > 1 then
h = o
af.Cancelled2 = true
end
end
end
elseif k == "Guiding Star" then
b[j] = {}
ai("guiding", ab.guiding, ae.Task1, "Cancelled", true)
elseif k == "DustBunnyInstance" and ab.fuzzbombs and j:IsA"BasePart"then
local l = j:WaitForChild("Plane", 2)
if l and l:IsA"BasePart"and j.Parent and ae.Active then
c[j] = {
Plane = l,
}
ah.fuzzbombs = true
aj"fuzzbombs"
end
end
end
local function j(k)
if not k:IsA"BasePart"and not k:IsA"Folder"then
return
end
local l = k.Name
if l == "WarningDisk" then
if k:IsA"BasePart"then
local m = f[k]
if not m then return end
f[k] = nil
e(2, function()
local n = (g[m] or 1) - 1
if n == 0 then
g[m], ak[m] = nil, nil
else
g[m] = n
end
end)
end
elseif l == "Guiding Star" then
b[k] = nil
elseif l == "DustBunnyInstance" then
c[k] = nil
end
end
local k = workspace.Particles
ad.Add("particles1", k.ChildAdded:Connect(i))
ad.Add("particles2", k.ChildRemoved:Connect(j))
for l, m in k:GetChildren() do
if m.Name == "WarningDisk" then i(m) end
end
return true
end a.cO=function()local ab=a.cache.cO if not ab then ab={c=aa()}a.cache.cO=ab end return ab.c end end do local function aa()
local ab = a.U()
local ac = a.i()
local ad = a.m()
.Events
local ae = a.M()local af = ae.List
local ag = ae.Items
local ah = ab(ad.ReceiveAlert.OnClientEvent)
local ai
local function aj(ak, ...)
if ak == "The Gummy Bee wants Gumdrops" then
ag.GummyBee = os.clock()
task.spawn(function()
local b = ac.Root
local c = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local d = if c then c:FindFirstChild"Platform"else nil
if d and d:IsA"BasePart"then
while (b.Position - d.Position).Magnitude < 50 do
task.wait(1)
end
end
ag.GummyBee = nil
end)
end
return ai(ak, ...)
end
if ah then
ai = hookfunction(ah, newcclosure(aj))
af[ah] = true
end
return true
end a.cP=function()local ab=a.cache.cP if not ab then ab={c=aa()}a.cache.cP=ab end return ab.c end end do local function aa()
local ab = a.U()
a.g()
local ad = a.j().State
local ae = a.M()
local af = ae.List
local ag = ae.Items.KillTime
local ah = a.m()
.Events
local ai = ab(ah.ServerMonsterEvent.OnClientEvent)
local aj
local function ak(b, ...)
local c = b.Action
if c == "Kill" then
local d = b.Spawner
local e = b.KillTime
if d and e then
ag[d] = e
end
elseif c == "Damage" and ad.hide_main then
return
end
return aj(b, ...)
end
if ai then
aj = hookfunction(ai, newcclosure(ak))
af[ai] = true
end
return true
end a.cQ=function()local ab=a.cache.cQ if not ab then ab={c=aa()}a.cache.cQ=ab end return ab.c end end do local function aa()
local ab = a.i()
.Context
local ac = a.M().List
local ad = a.m()
.CameraTools.DisablePlayerMovement
local ae
local function af()
ab.Cancelled = true
return ae()
end
if ad then
ae = hookfunction(ad, newcclosure(af))
ac[ad] = true
end
return true
end a.cR=function()local ab=a.cache.cR if not ab then ab={c=aa()}a.cache.cR=ab end return ab.c end end do local function aa()local ab = a.U()
a.g()
local ad = a.t()
local ae = a.j().State
local af = a.b()
local ag = af.LocalPlayer
local ah = af.ReplicatedStorage
local ai = a.i()
local aj = ai.Context
local ak = a.n()
local b = ak.FieldNames
local c = ak.Find
local d = a.M()
local e = d.List
local f = d.Items
local g = ad.EnabledTasks
local h = ad.CancelTask2
local i = f.Shower
local j = f.Lob
local k = f.Bubble
local l = f.CogSaw
local m = f.Flame
local n = f.CrabCoconut
local o = f.ComboCoconut
local p = f.Coconut
local q = f.Precise
local r = f.PreciseGroup
local s = a.G().Gap
local t = 2.5
local u = 0.2
local v = (function()
local v = ah:FindFirstChild"Config"
local w = if v then v:FindFirstChild"TargetPracticeBeamDur"else nil
local x = if w and w:IsA"ValueBase"then (w ).Value else nil
return if type(x) == "number" and x >= 1 and x <= 15 then x else t
end)()
f.PreciseSeconds = v
local w
local x = 0
local y = f.Field
local z = workspace.ServerTime
local A = os.clock
local B = a.m()
.Events
local C = ab(B.LocalFX.OnClientEvent)
local D
local E = {
AquaWave = true,
BeamShot = true,
BubbleBloatCollect = true,
CCRocket = true,
CCRocketCrosshairs = true,
CCRocketCrosshairsOld = true,
DiamondDrain = true,
EggShield = true,
FallingCoal = true,
FallingSnowflake = true,
FieldRectPulses = true,
GoldenRake = true,
Gummyball = true,
GummyStar = true,
HoneyHammer = true,
InspireStar = true,
JellyBeanToss = true,
KickableCoconut = true,
KickedComboCoconut = true,
MechsquitoShot = true,
OrbExplode = true,
PartyPopper = true,
PetalShuriken = true,
PopStar = true,
PorcelainDipperAbility = true,
["Precise Shot"] = true,
RectPulse = true,
RingPulse = true,
ScorchingStar = true,
SnowballThrow = true,
SnowflakeBreeze = true,
SpitBubble = true,
SpotlightBeam = true,
StarShowerGuide = true,
StickerTokenBeam = true,
SweepArch = true,
WaterRipple = true,
}
local function F(G)
return ae.hide_particles and not ae.hide_particles_bl[G]
end
local function G(H, I)
if H == "FallingStar" or H == "BeesmasLightsFallingStar" or H == "MythicMeteor" then
local J = I
if (J.Target == nil or J.Target == ag) and ae.showers then
local K = A()
local L = J.Delay or (if H == "MythicMeteor" then 2.5 else 1.6)
local M = J.Dur or (if H == "MythicMeteor" then 0.8 else 0.4)
i[J.Pos] = {
Start = K,
End = K + L + M,
}
g.showers = true
h"showers"
end
if F"Showers"then
return
end
elseif H == "PluckedPetal" then
local J = I
if (ae.petals or ae.quest_petals) and b[J.ZoneName] then
local K = y[J.ZoneName]
K.Petal[J.GoalPos] = {
End = A() + J.Duration,
Color = J.Color,
}
g.petals = true
h"petals"
end
if F"Petals"then
return
end
elseif H == "Lob" then
local J = I
if J.Caught then
j[J.Caught] = nil
elseif ae.lobs and not J.Bounce and J.ID and J.Start and J.Goal and J.Icon then
local K = workspace:GetServerTimeNow()
local L = J.StartTime or K
j[J.ID] = {
End = A() + (L + (J.FlightTime or 2) - K),
Icon = J.Icon,
Pos = J.Goal,
}
g.lobs = true
h"lobs"
end
if F"Lobs"then
return
end
elseif H == "Bubble" then
local J = I
local K = J.Action or "Spawn"
if K == "Pop" then
k[J.ID] = nil
elseif K == "TurnGold" then
local L = k[J.ID]
if L then
L.Gold = true
end
elseif
K == "Spawn"
and (ae.bubbles or ae.pop_star or ae.face_bubbles or ae.face_gbubbles)
then
k[J.ID] = {
Position = J.Pos,
Gold = J.Gold,
End = A() + (J.Dur or 4),
}
g.bubbles = true
h"bubbles"
end
if F"Bubbles"then
return
end
elseif H == "CogSawProjectile" then
local J = I
local K = {
Start = J.Pos1,
EndPos = J.Pos2,
End = A() + (J.EndTime - z.Value),
}
l[K] = true
local L = ai.Task1
if ai.Status == "farm" and L and L.Name == "rbc" then
aj.Cancelled2 = true
end
elseif H == "FallingCoconut" then
local J = I
local K = J.Radius
if J.Target == ag or J.Combo then
if K == 20 then
n[J.Pos] = {
Start = A(),
End = A() + J.FallDuration,
}
if ai.Status == "farm" then
aj.Cancelled2 = true
end
elseif K == 13 and J.Friendly then
if J.Points and ae.combo then
o[J.Pos] = {
End = A() + J.Dur,
Points = J.Points,
}
g.combo = true
h"combo"
elseif ae.coconuts or ae.convert_coconut_stand then
p[J.Pos] = {
Start = A(),
End = A() + J.Dur,
}
g.coconuts = true
h"coconuts"
end
end
end
if K ~= 20 and F(J.Combo and "Combo Coconuts" or "Coconuts") then
return
end
elseif H == "PrecisionPopUp" then
local J = I
if J.Player ~= ag or F"Precise Targets"then
return
end
elseif H == "LocalTargetPracticeBeam" then
local J = I
local K = J.Action
if K == "Make" then
if
J.Player == ag
and (
ae.precise
or ae.precise_mark
or ae.convert_precise_stand
or ae.xflame
or ae.rbc_precise
)
then
local L = J.Pos
local M = c(L)
if M then
local N = J.ID
if J.FEID ~= w then
w = J.FEID
f.PreciseGap = s(f.PreciseGap, A() - x)
x = A()
end
r[N] = J.FEID
q[N] = {
Field = M,
Position = L,
End = A() + v - u,
Mark = J.Mark,
}
g.precise = true
g.preciseavoid = true
g.precisemaintain = true
local O = ai.Task2
local P = aj.Precise
if not (O and O.Name == "precise" and P and P.Action == "Collect") then
h"preciseavoid"
end
end
end
if J.Player ~= ag or F"Precise Targets"then
return
end
elseif K == "Touch" then
local L = q[J.ID]
if L and not L.Touched then
L.Touched = true
f.PreciseConfirm.Touched(J.ID, A())
end
if F"Precise Targets"then
return
end
elseif K == "TurnPurple" and F"Precise Targets"then
return
end
elseif H == "LocalFlames" then
local J = I
if J.PID == ag.UserId and (ae.flames or ae.scorching or ae.face_fires) then
local K = J.P
local L = m[K]
local M = A() + math.min(J.T, 12)
if not L then
m[K] = {
Active = true,
Position = K,
Dark = J.D,
End = M,
}
g.flames = true
if ae.scorching then
h"xflame"
end
h"flames"
else
L.Active = true
L.Dark = J.D
L.End = M
end
end
if F"Flames"then
return
end
elseif H == "PuffshroomSporeThrow" and ae.puffs_enabled then
elseif H == "Triangulate" then
elseif H == "StarSaw" then
if F"Star Saw"then
return
end
elseif E[H] and ae.hide_particles then
return
end
return D(H, I)
end
if C then
D = hookfunction(C, newcclosure(G))
e[C] = true
end
return true
end a.cS=function()local ab=a.cache.cS if not ab then ab={c=aa()}a.cache.cS=ab end return ab.c end end do local function aa()
return function(ab, ac, ad)
if ac and ad then
local ae = ab.X - ac.X
local af = ab.Z - ac.Z
local ag = ae * ae + af * af
if ag > ad * ad then
return false
end
end
return true
end
end a.cT=function()local ab=a.cache.cT if not ab then ab={c=aa()}a.cache.cT=ab end return ab.c end end do local function aa()
local ab = a.U()
a.g()
local ad = a.j().State
local ae = a.aS()
.State
local af = a.b6()
local ag = a.i()
local ah = ag.Context
local ai = a.t()
local aj = a.n().Find
local ak = a.cT()
local b = a.M()local c = b.List
local d = b.Items
local e = d.Field
local f = d.TokensIdMap
local g = os.clock
local h
= {}
local i= {
["rbxassetid://1629649299"] = "Focus",
["rbxassetid://1472256444"] = "Baby Love",
["rbxassetid://4097473201"] = "Dark Heat",
["http://www.roblox.com/asset/?id=253828517"] = "Melody",
["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
["rbxassetid://8173559749"] = "Precision",
["rbxassetid://1442859163"] = "Red Boost",
["rbxassetid://1442863423"] = "Blue Boost",
}
local j = a.m()
.Events
local k = ab(j.CollectibleEvent.OnClientEvent)
local l
local function m(n, o)
if n == "Spawn" then
local p = o
local q, r, s, t = p.Dur, p.Pos, p.ID, p.Icon
local u = p.Rainbow
if not q or not r or not s or not t then
return l(n, p)
end
local v = aj(r) or "None"
local w = e[v]
if w then
local x = h[t]
if x == nil then
x = af.AssetId(t) or false
h[t] = x
end
if x == af.ICONS["Festive Gift"] then
d.FestiveGift[s] = r
end
local y
local z
if t == "rbxassetid://1472135114" or t == "rbxassetid://2028574353" then
local A = w.TreatToken
A[s] = r
y = A
elseif t == "rbxassetid://1629547638" then
local A = w.TokenLink
A[s] = r
y = A
else
local A = i[t]
if
x
and (
af.IsPriority(ad.priority_tokens, x)
or ae.RageTokens and x == af.ICONS.Rage
)
then
local B = w.PriorityToken
B[s] = r
y = B
elseif A then
local B = w.BuffToken
B[s] = { Pos = r, Name = A }
y = B
else
if u then
local B = w.PriorityToken
local C = w.PriorityTokenLoot
B[s] = r
C[s] = r
y = B
z = C
else
local B = w.Token
B[s] = r
y = B
end
end
end
f[s] = {
End = g() + q,
Bucket1 = y,
Bucket2 = z,
}
local A = ag.Task2
if
A
and A.Name == "flower"
and v == ag.FieldName
and (y ~= w.TreatToken or ad.honey_tokens)
and not ad.balloons
and not ad.marks
and ak(r, ah.Origin, ah.Range)
then
ai.CancelTask2"token"
end
end
if not ad.hide_tokens or ad.hide_honey_tokens and t ~= "rbxassetid://1472135114" then
return l(n, p)
end
elseif n == "Collect" then
local p = o
local q = p.ID
local r = f[q]
d.FestiveGift[q] = nil
if r then
f[q] = nil
r.Bucket1[q] = nil
local s = r.Bucket2
if s then
s[q] = nil
end
end
end
if n ~= "Spawn" then
return l(n, o)
end
end
if k then
l = hookfunction(k, newcclosure(m))
c[k] = true
end
return true
end a.cU=function()local ab=a.cache.cU if not ab then ab={c=aa()}a.cache.cU=ab end return ab.c end end do local function aa()
local ab = a.M().Items
local ac = a.h()
local ad = a.u()
local ae = a.b()
local af = ae.LocalPlayer
local ag = {
ab.Shower,
ab.Bubble,
ab.CrabCoconut,
ab.ComboCoconut,
ab.Coconut,
ab.Lob,
}
ac.Add("antiafk", af.Idled:Connect(function()
ae.VirtualUser:ClickButton2(Vector2.new())
end))
ad.Add("items", function()
local ah = os.clock
local ai = task.wait
local aj = math.min
local ak = math.clamp
local b = ab.DupedIdMap
local c = ab.TokensIdMap
local d = ab.Field
local e = ab.Precise
local f = ab.PreciseGroup
local g = ab.PreciseConfirm
local h = ab.Flame
local i = ab.CogSaw
while true do
local j = ah()
local k = 1
for l, m in h do
local n = m.End - j
if n <= 0 then
h[l] = nil
elseif n <= 1 then
m.Active = false
k = aj(k, n)
else
k = aj(k, n - 1)
end
end
for l, m in c do
local n = m.End - j
if n <= 0 then
c[l] = nil
m.Bucket1[l] = nil
local o = m.Bucket2
if o then
o[l] = nil
end
else
k = aj(k, n)
end
end
for l, m in e do
local n = m.End - j
if n <= 0 then
e[l] = nil
f[l] = nil
g.Forget(l)
else
k = aj(k, n)
end
end
for l, m in b do
local n = m.End - j
if n <= 0 then
b[l] = nil
m.Bucket[l] = nil
else
k = aj(k, n)
end
end
for l, m in ag do
for n, o in m do
local p = o.End - j
if p <= 0 then
m[n] = nil
else
k = aj(k, p)
end
end
end
for l in i do
local m = l.End - j
if m <= 0 then
i[l] = nil
else
k = aj(k, m)
end
end
for l, m in d do
local n = m.Petal
for o, p in n do
local q = p.End - j
if q <= 0 then
n[o] = nil
else
k = aj(k, q)
end
end
end
ai(ak(k, 0.05, 1))
end
end)
a.cN()
a.cO()
a.cP()
a.cQ()
a.cR()
a.cS()
a.cU()
local ah = a.Q()
ah()
local ai = a.Y()
ai()
local aj = a.S()
aj()
local ak = a.X()
ak()
local b = a.bb()
b.Connect()
return true
end a.cV=function()local ab=a.cache.cV if not ab then ab={c=aa()}a.cache.cV=ab end return ab.c end end do local function aa()
local ab = a.an()
local ac = a.b()
.LocalPlayer
local ad = a.u()
local ae = a.j()local af = ae.GetUpdateEvent
local ag = ae.OnChange
local ah = a.ad()
local ai = ah.FormatNum
local aj = ah.FormatTime
local ak = af"uptime"
local b = af"server_uptime"
local c = af"session_honey"
local d = af"honey_per_hour"
local e = af"honey_last_hour"
if not ak or not b or not c or not d or not e then
return false
end
local f = ac.CoreStats.Honey
local g = workspace.ServerTime
local h = 3600
local i= {}
local j= {}
local k = 1
local l = 0
local m = 0
local n = f.Value
local o = 0
local p = os.clock()
ad.Add("home", function()
while true do
local q = os.clock()
local r = q - p
local s = f.Value
local t = s - n
n = s
if t > 0 then
l += 1
i[l] = q
j[l] = t
m += t
o += t
end
local u = q - h
while k <= l and i[k] <= u do
m -= j[k]
i[k] = nil
j[k] = nil
k += 1
end
if k > l then
k = 1
l = 0
m = 0
end
ab.Uptime = aj(r)
ab.Server = aj(g.Value)
ab.Gain = ai(o)
ab.Rate = ai(o / math.max(r, 1) * 3600)
ab.Hour = ai(math.max(0, m))
ak("Uptime: " .. ab.Uptime)
b("Server Uptime: " .. ab.Server)
c("Session Honey: " .. ab.Gain)
d("Honey Per Hour: " .. ab.Rate)
e("Honey Last Hour: " .. ab.Hour)
task.wait(1)
end
end)
ag("reset_stats", function()
m = 0
o = 0
p = os.clock()
n = f.Value
table.clear(ab)
ab.Uptime = aj(0)
table.clear(i)
table.clear(j)
k = 1
l = 0
end)
return true
end a.cW=function()local ab=a.cache.cW if not ab then ab={c=aa()}a.cache.cW=ab end return ab.c end end do local function aa()a.g()
local ac = a.u()
local ad = a.t()
local ae = a.j()
local af = ae.State
local ag = a.i()
local ah = ag.Context
local ai = a.m()
local aj = ai.SecureCall
local ak = ai.LocalCollect
local b = ai.ClickManager
local function c(d)
ah.Cancelled = true
if type(d) == "boolean" then
ad.Cancel("sprinklers", d, ag.Task2, "Cancelled2", true)
end
if d and not ac.Get"autodig"then
ac.Add("autodig", function()
while true do
if ag.StopDig then
task.wait(0.1)
continue
end
aj(ak.Run, b)
local e = aj(ak.GetCollectorCooldown, b)
task.wait(e)
end
end)
elseif not d then
ac.Cancel"autodig"
end
end
ae.OnChange("autofarm", c)
c(af.autofarm)
return true
end a.cX=function()local ab=a.cache.cX if not ab then ab={c=aa()}a.cache.cX=ab end return ab.c end end do local function aa()
local ab = a.i()
return function(ac)
local ad = ab.Window
local ae = ab.SelectedTab
return ad ~= nil and ad.Visible and ae ~= nil and ae.Name == ac
end
end a.cY=function()local ab=a.cache.cY if not ab then ab={c=aa()}a.cache.cY=ab end return ab.c end end do local function aa()
local ab= {
MushroomBush = { Setting = "ladybug", Field = "Mushroom Field" },
["Ladybug Bush"] = { Setting = "ladybug", Field = "Clover Field" },
["Ladybug Bush 2"] = { Setting = "ladybug", Field = "Strawberry Field" },
["Ladybug Bush 3"] = { Setting = "ladybug", Field = "Strawberry Field" },
["Rhino Bush"] = { Setting = "beetle", Field = "Clover Field" },
["Rhino Cave 1"] = { Setting = "beetle", Field = "Blue Flower Field" },
["Rhino Cave 2"] = { Setting = "beetle", Field = "Bamboo Field" },
["Rhino Cave 3"] = { Setting = "beetle", Field = "Bamboo Field" },
PineappleBeetle = { Setting = "beetle", Field = "Pineapple Patch" },
PineappleMantis1 = { Setting = "mantis", Field = "Pineapple Patch" },
ForestMantis1 = { Setting = "mantis", Field = "Pine Tree Forest" },
ForestMantis2 = { Setting = "mantis", Field = "Pine Tree Forest" },
["Spider Cave"] = { Setting = "spider", Field = "Spider Field" },
RoseBush = { Setting = "scorpion", Field = "Rose Field" },
RoseBush2 = { Setting = "scorpion", Field = "Rose Field" },
WerewolfCave = { Setting = "werewolf", Field = "Cactus Field" },
}
local ac= {
Ladybug = "ladybug",
["Rhino Beetle"] = "beetle",
Spider = "spider",
Mantis = "mantis",
Scorpion = "scorpion",
Werewolf = "werewolf",
}
local function ad(ae)
local af = {}
for ag, ah in ae do
if ah.Type == "Mob" and ah.MonsterType then
local ai = ac[ah.MonsterType]
if ai then
af[ai] = true
end
end
end
return af
end
local ae= {
{ Id = "ladybug", Name = "Ladybug" },
{ Id = "beetle", Name = "Rhino Beetle" },
{ Id = "spider", Name = "Spider" },
{ Id = "mantis", Name = "Mantis" },
{ Id = "scorpion", Name = "Scorpion" },
{ Id = "werewolf", Name = "Werewolf" },
}
local function af(ag)
local ah= {}
for ai, aj in ae do
local ak= { Id = aj.Id, Name = aj.Name, Ready = 0, Total = 0 }
for b, c in ab do
local d = if c.Setting == aj.Id then ag(b) else nil
if not d then
continue
end
ak.Total += 1
if d <= 0 then
ak.Ready += 1
elseif not ak.Next or d < ak.Next then
ak.Next = d
ak.Field = c.Field
end
end
ah[ai] = ak
end
return ah
end
local ag = 40
local ah = 8
local function ai(
aj,
ak,
b,
c,
d,
e
)
local f= {}
for g, h in ab do
if (aj[h.Setting] == true or ak[h.Setting]) and not c[g] and b(g) then
local i = f[h.Field] or {}
f[h.Field] = i
table.insert(i, g)
end
end
local g
local h = -math.huge
for i, j in f do
local k = e(i)
if k then
local l, m = k.X - d.X, k.Z - d.Z
local n = math.sqrt(l * l + m * m) / ag
local o = #j / (n + ah * #j)
if o > h or o == h and g and i < g.Field then
table.sort(j)
h = o
g = { Field = i, Spawners = j }
end
end
end
return g
end
return {
SPAWNERS = ab,
Next = ai,
Timers = af,
WantedMobs = ad,
}
end a.cZ=function()local ab=a.cache.cZ if not ab then ab={c=aa()}a.cache.cZ=ab end return ab.c end end do local function aa()
local ab = a.j()
local ac = a.u()
local ad = a.cY()
local ae = a.i()
local af = a.cZ().Timers
local ag = a.m()
.MobTimeLeft
local ah = a.ad().FormatTime
local ai = {
{ "Commando Chick", "Commando Chick", "timer_commando" },
{ "Coconut Crab", "CoconutCrab", "timer_crab" },
{ "Tunnel Bear", "TunnelBear", "timer_tunnel" },
{ "King Beetle", "King Beetle Cave", "timer_beetle" },
{ "Stump Snail", "StumpSnail", "timer_snail" },
}
local function aj(ak, b)	local c = ak and ak:FindFirstChild(b)
local d = c and (c:FindFirstChild"TimerAttachment"or c:FindFirstChild"Attachment")
local e = d and d:FindFirstChild"TimerGui"
local f = e and e:FindFirstChild"TimerLabel"
if not f or not f:IsA"TextLabel"then
return "Unavailable"
end
if not f.Visible then
return "Ready"
end
local g = string.gsub(f.Text, "^[^:0-9]+:%s*", "")
return if g ~= "" then g else "Unavailable"
end
local ak= {}
local function b()
local c = workspace:FindFirstChild"MonsterSpawners"
for d, e in ai do
local f = e[1]
local g = aj(c, e[2])
local h = ab.GetUpdateEvent(e[3])
if h then
h(`{f}: {g}`)
end
local i = ak[f]
ak[f] = g
local j = ae.Notify
if
g == "Ready"
and i
and i ~= "Ready"
and i ~= "Unavailable"
and ab.State.boss_notify
and j
then
j("Boss Ready", `{f} can be fought now`, { Type = "info", Duration = 10 })
end
end
end
local function c()
local d, e
for f, g in af(ag) do
local h = g.Next
local i = if h then `, next {ah(h)}` else ""
local j = ab.GetUpdateEvent(`mob_{g.Id}`)
if j then
j(
if g.Total == 0
then `{g.Name}: not in this map`
else `{g.Name}: {g.Ready} of {g.Total} ready{i}`
)
end
if h and (not d or h < d) then
d = h
e = `{g.Name} in {g.Field}`
end
end
local f = ab.GetUpdateEvent"mob_next"
if f then
f(if d then `Next: {e}, {ah(d)}` else "Next: all ready")
end
end
ac.Add("boss_timers", function()
while true do
local d = ad"Combat"
if d or ab.State.boss_notify then
b()
end
if d then
pcall(c)
end
task.wait(1)
end
end)
return true
end a.c_=function()local ab=a.cache.c_ if not ab then ab={c=aa()}a.cache.c_=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.m()
.GetPlanters
local ae = a.j()local af = ae.State
local ag = ae.Values
local ah = a.ap()
local ai = ah.State
local aj = a.a_()
local ak = a.a1()
local b = a.a0()
local c = a.m()
.PlanterTypes
local d = a.ao()
local e = a.q()
local function f()	if not next(af.planters_nectar_allowed_planters) then
return "You must select at least one planter"
end
if not af.planters_nectar_harvest_at_percentage and not af.planters_nectar_harvest_after_time then
return "You must select a harvest condition"
end
for g, h in e do
if ag[`planters_nectar_{string.lower(h)}`] then
return nil
end
end
return "You must select at least one nectar type"
end
local function g(h)
local i = {
AtPercentage = af.planters_nectar_harvest_at_percentage,
Percentage = af.planters_nectar_harvest_at,
AfterTime = af.planters_nectar_harvest_after_time,
Hours = af.planters_nectar_time_to_harvest,
IgnoreSmoking = af.planters_nectar_ignore_smoking,
}
for j, k in h do
if
aj.CanHarvest(k, i)
and aj.IsGrown(k, i)
and aj.Harvest(k)
then
return true
end
end
return false
end
local function h(i)
local j = 1
if af.planters_nectar_harvest_at_percentage then
j = math.min(j, af.planters_nectar_harvest_at / 100)
end
if af.planters_nectar_harvest_after_time then
j = math.min(j, af.planters_nectar_time_to_harvest * 3600 / i.MaxGrowth)
end
return j
end
local function i()
local j, k = {}, {}
for l, m in ad() do
local n = ac.Find(m.Pos)
local o = if n then ah.GetNectar(n) else nil
local p = c[m.Type]
if o and p then
local q = math.max(m.GrowthPercent, h(p))
local r = p.NectarMultipliers[o] or 1
j[o] = (j[o] or 0) + p.MaxGrowth * q * r / 3600
k[o] = (k[o] or 0) + 1
end
end
return j, k
end
local function j()
local k= {}
local l, m = i()
for n, o in e do
local p = `planters_nectar_{string.lower(o)}`
if not ag[p] then continue end
table.insert(k, {
Name = o,
Hours = ah.GetNectarHours(o),
Coming = l[o] or 0,
Growing = m[o] or 0,
Minimum = ag[p .. "_min"] ,
Priority = ag[p .. "_p"] ,
})
end
local n = ah.GetAvailable(af.planters_nectar_allowed_planters)
for o, p in b.Wanted(k) do
local q = {}
for r, s in b.Rested(d[p] or {}, ai.UsedAt) do
if
not af.planters_nectar_fields_bl[s]
and (af.planters_nectar_ignore_field_degradation or ai.LastFields[p] ~= s)
then
table.insert(q, s)
end
end
local r, s = ah.FindBest(n, q, p)
if r and s then
return r, s, p
end
end
return nil, nil, nil
end
local function k()
local l, m, n = j()
local o = if l then c[l] else nil
return if o then o.DisplayName else nil, m, n
end
local function l()
while ak.CanPlant() do
local m, n, o = j()
if not m or not n then
break
end
if not ak.Plant(m, n, o) then
return false
end
end
return true
end
return {
Coming = i,
Next = k,
Check = f,
Harvest = g,
Plant = l,
}
end a.c0=function()local ab=a.cache.c0 if not ab then ab={c=aa()}a.cache.c0=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.cY()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = a.ap()
local ah = a.a4()
local ai = a.a5()
local aj = a.c0()
local ak = a.q()
local b = 5
local c = 3
local function d(e, f)
local g = ad.GetUpdateEvent(e)
if g then
g(f)
end
end
local function e()
local f = ah.List()
for g = 1, c do
local h = f[g]
d(`planter_timer{g}`, if h then ai(h) else `Planter {g}: empty`)
d(
`planter_info{g}`,
if h then `{h.Nectar or "No"} nectar{if h.Smoking then ", smoking" else ""}` else ""
)
end
local g = aj.Coming()
for h, i in ak do
local j = ag.GetNectarHours(i)
local k = g[i] or 0
local l = if k > 0 then string.format(", %.1f h growing", k) else ""
d(`nectar_{string.lower(i)}`, `{i}: {string.format("%.1f", j)} h{l}`)
end
local h = ""
if ae.planters_enabled and ae.planters_method == "Nectar" then
local i, j, k = aj.Next()
h = if i then `Next: {i} in {j} ({k})` else "Next: nothing to plant now"
end
d("planter_next", h)
end
local f= {}
local function g()
for h, i in ah.List() do
if i.Left > 0 then
f[i.ID] = nil
elseif not f[i.ID] then
f[i.ID] = true
local j = af.Notify
if j then
j("Planter Ready", `{i.Name} in {i.Field}`, { Type = "success", Duration = 10 })
end
end
end
end
ab.Add("planter_tracker", function()
while true do
ah.Sample()
if ae.planters_notify then
g()
end
task.wait(b)
end
end)
ab.Add("planter_timers", function()
while true do
if ac"Planters"then
pcall(e)
task.wait(1)
else
task.wait(0.5)
end
end
end)
return true
end a.c1=function()local ab=a.cache.c1 if not ab then ab={c=aa()}a.cache.c1=ab end return ab.c end end do local function aa()a.g()
local ac = a.u()
local ad = a.j()
local ae = a.m()
local af = a.cY()
local ag = a.aT()
local ah = a.ad().FormatTime
local ai = 3
local aj = 300
local ak, b = 0, 0
local c
local function d(e, f)
local g = ad.GetUpdateEvent(e)
if g then
g(f)
end
end
local function e(f, g)
local h = if g then math.floor(g[1] * 100) else 0
local i = f.Zone or f.Color or f.MonsterType
return `{h}%  {f.Type}{if i then ` ({i})` else ""}`
end
local function f()
local g = ae.Cache()
local h = ag.Active(g)
if not h then
c = nil
d("rbc_status", `No challenge running, {g.Eggs.RoboPass or 0} Robo Passes`)
for i = 1, ai do
d(`rbc_task{i}`, "")
end
return
end
local i = h.Round
if h.RoundState == "Complete" and c ~= i then
c = i
b += 1
ak = math.max(ak, i)
d("rbc_session", `This session: {b} rounds done, best round {ak}`)
end
if not af"RBC"then
return
end
local j = ag.Running(h)
local k = ag.State.RoundStartedAt
local l = if j and k then math.max(aj - (os.clock() - k), 0) else nil
local m = if l then `, {ah(l)} left` else ""
d("rbc_status", `Round {i}{m}, {g.Eggs.Cog or 0} Cogs`)
local n = if j then h.ActiveQuest else nil
local o = if n then ae.QuestProgress(n.Tasks, g) else {}
for p = 1, ai do
local q = if n then n.Tasks[p] else nil
d(`rbc_task{p}`, if q then e(q, o[p]) else "")
end
end
ac.Add("rbc_labels", function()
while true do
pcall(f)
task.wait(1)
end
end)
return true
end a.c2=function()local ab=a.cache.c2 if not ab then ab={c=aa()}a.cache.c2=ab end return ab.c end end do local function aa()
local ab = a.a7()
ab()
return true
end a.c3=function()local ab=a.cache.c3 if not ab then ab={c=aa()}a.cache.c3=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
.LocalPlayer
local ad = a.m()
.Events
local ae = a.j()local af = ae.State
local function ag(ah)
if not ah then
return
end
local ai = ac.Honeycomb.Value
local aj = workspace:FindFirstChild"Collectibles"	local ak = workspace.Particles
local b = workspace.Planters
local c = workspace.Sprouts
local d = workspace.Toys
for e, f in workspace:GetDescendants() do
if
f:IsA"BasePart"
or f:IsA"Part"
or f:IsA"WedgePart"
or f:IsA"TrussPart"
or f:IsA"UnionOperation"
or f:IsA"SpawnLocation"
then
if f.CollisionGroup == "BoostBallBarrier" then
f:Destroy()
else
f.Material = Enum.Material.Plastic
f.Reflectance = 0
end
elseif
(f:IsA"Decal"or f:IsA"Texture")
and f.Texture ~= "rbxassetid://3581259086"
and not f:IsDescendantOf(d)
and (not ai or not f:IsDescendantOf(ai))
and (not aj or not f:IsDescendantOf(aj))
and not f:IsDescendantOf(ak)
then
f:Destroy()
elseif
f.ClassName == "ParticleEmitter"
and f.Name ~= "PuffshroomSpores"
and not f:IsDescendantOf(ak)
and not f:IsDescendantOf(b)
and not f:IsDescendantOf(c)
then
f:Destroy()
end
end
end
local function ah(ai)
if not ai then
return
end
for aj, ak in getconnections(ad.LocalAmuletEvent.OnClientEvent) do
ak:Disable()
end
for aj, ak in
{
"Amulets",
"Shell Amulets",
"Stickbug Amulets",
"BallArrowFolder",
"BoostBalls",
"Campsite",
"ClassicMinigame",
"Cubs",
"Faces",
"FieldDecos",
"Frame",
"Frogs",
"Goo",
"Paths",
"Invisible Walls",
"Leaderboards",
"Territories",
"TheGamesEvent",
"TheGames_WideBanners",
"Bee Bear Hive",
"Noob Bear",
"OnettNPC",
"Pro Bear",
"Top Bear",
"BuckoAtHQ",
"RileyAtHQ",
"Honey",
"Lion",
}
do
local b = workspace:FindFirstChild(ak)
if b then
b:Destroy()
end
end
local aj = workspace:FindFirstChild"Map"
local ak = if aj then aj:FindFirstChild"Fences"else nil
if ak then
ak:Destroy()
end
local b = workspace:FindFirstChild"HiveDeco"
local c = if b then b:FindFirstChild"HiveModels"else nil
if c then
c:Destroy()
end
local d = workspace:FindFirstChild"HivePlatforms"
if d then
for e, f in d:GetChildren() do
for g, h in f:GetChildren() do
if h.Name == "Platform" and h:IsA"Part"then
h.CanCollide = false
elseif h.Name ~= "Hive" and h.Name ~= "PlayerRef" then
h:Destroy()
end
end
end
end
local e = workspace:FindFirstChild"Decorations"
if e then
local f = e:FindFirstChild"Misc"
if f then
for g, h in f:GetChildren() do
if
string.find(h.Name, "Blue Flower", 1, true)
or h.Name == "Bamboo"
or h.Name == "Bush"
or h.Name == "Mushroom"
then
h:Destroy()
end
end
end
for g, h in
{
"35ZoneCave",
"BubbleWandChimney",
"TreatBooth",
"Coconut Field",
"Pepper Patch",
"Pine Tree",
"SpiderCave",
"Petal Shop",
"JumpGames",
"PEggMaze",
}
do
local i = e:FindFirstChild(h)
if i then
i:Destroy()
end
end
for g, h in e:GetChildren() do
local i = h.Name
if
i == "ShopWord"
or string.find(i, "Dandelion", 1, true)
or string.find(i, "Clover", 1, true)
or string.find(i, "Rose", 1, true)
or string.find(i, "Sign", 1, true)
or string.find(i, "Glider", 1, true)
then
h:Destroy()
end
end
end
for f, g in workspace:GetChildren() do
if g:IsA"Part"and g.CollisionGroup == "BoostBallBarrier" then
g:Destroy()
end
end
end
ae.OnChange("hide_textures", ag)
ag(af.hide_textures)
ae.OnChange("hide_decorations", ah)
ah(af.hide_decorations)
return nil
end a.c4=function()local ab=a.cache.c4 if not ab then ab={c=aa()}a.cache.c4=ab end return ab.c end end do local function aa()
local ab = a.bq()
ab()
return true
end a.c5=function()local ab=a.cache.c5 if not ab then ab={c=aa()}a.cache.c5=ab end return ab.c end end do local function aa()
local ab = 43200
local function ac(ad, ae)
local af = ad.LastUsed
if type(af) ~= "number" then
return 0
end
local ag = ad.Cooldown
local ah = if type(ag) == "number" and ag >= 0 then ag else ab
return math.max(0, af + ah - ae)
end
local function ad(ae, af, ag)
local ah = ac(ae, ag)
if ae.Busy then
return "Busy", ah
elseif ah > 0 then
return "Cooldown", ah
elseif ae.Closed or ae.Sunk then
return "Busy", 0
elseif not af then
return "NoCombo", 0
end
return "Ready", 0
end
local function ae(
af,
ag,
ah,
ai
)
local ak ,aj=(ai * ai
)	for b, c in ah do
local d, e = c.X - af, c.Z - ag
local f = d * d + e * e
if f <= ak then
aj = b
ak = f
end
end
return aj
end
local function af()
local ag= {}
return function(ah, ai)
if ai > 0 then
ag[ah] = true
return false
end
local aj = ag[ah] == true
ag[ah] = nil
return aj
end
end
return {
CooldownLeft = ac,
GetStatus = ad,
NearestField = ae,
WakeWatch = af,
}
end a.c6=function()local ab=a.cache.c6 if not ab then ab={c=aa()}a.cache.c6=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.i()
local ae = a.b()
local af = a.ag()
local ag = a.c6()
local ah = ae.ReplicatedStorage
local ai = ae.LocalPlayer
local aj= {
["Sunflower Field"] = "SunflowerBeamsAnomaly",
["Rose Field"] = "BrambleAnomaly",
["Bamboo Field"] = "BambooMinigame",
}
local ak = 160
local b = 5
local c = af(ah:FindFirstChild"LocalRunes")
local d = af(ah:FindFirstChild"Runes")
local e= {}
for f in aj do
local g = workspace.FlowerZones:FindFirstChild(f)
if g and g:IsA"BasePart"then
e[f] = g.Position
end
end
local f
local function g()
if f or not c then
return f
end
for h, i in debug.getupvalues(c.FindRune) do
if type(i) ~= "table" then
continue
end
local j, k=next(i)
local l= if type(k) == "table" then rawget(k, "Entry") else nil
if type(l) == "table" and type(rawget(l, "Shape")) == "string" then
f = i
return i
end
end
return nil
end
local function h(i)
local j = {}
local k = 0
if d then
for l, m in d.GetCombosOfShape(i) do
if m.Hidden then
k += 1
else
table.insert(j, m.PlainName or m.Name)
end
end
end
return j, k
end
local function i()
local j = g()
local k= {}
if not j then
return k
end
local l = workspace:GetServerTimeNow()
for m, n in j do
local o, p = n.Entry, n.Model
if not o then
continue
end
local q = p ~= nil and c.FindCombo(ai, p) ~= nil
local r, s = ag.GetStatus(o, q, l)
local t = n.Hold or n.Sunk
local u= if t and r ~= "Cooldown" then "Busy" else r
local v = o.CFrame.Position
local w, x = h(o.Shape)
table.insert(k, {
ID = m,
Field = ag.NearestField(v.X, v.Z, e, ak),
Position = v,
Out = o.CFrame.ZVector,
Model = p,
Status = u,
Left = s,
Combos = w,
Unknown = x,
})
end
table.sort(k, function(m, n)
return if m.Left == n.Left then m.ID < n.ID else m.Left < n.Left
end)
return k
end
local function j(k, l)
return d ~= nil and d.IsInReach(k.Position, l)
end
local function k(l)
local m = Vector3.new(l.Out.X, 0, l.Out.Z)
local n = l.Position + (if m.Magnitude > 0.01 then m.Unit * b else Vector3.zero)
local o = RaycastParams.new()
o.FilterType = Enum.RaycastFilterType.Exclude
o.FilterDescendantsInstances = { ad.Character }
o.RespectCanCollide = true
local p = workspace:Raycast(n, Vector3.new(0, -40, 0), o)
return if p then p.Position + Vector3.new(0, 3, 0) else n
end
local function l(m)
if m.Model then
ac.Button("Runes", false, ai, m.Model)
end
end
return {
ANOMALIES = aj,
Available = c ~= nil and d ~= nil,
List = i,
InReach = j,
StandAt = k,
Press = l,
}
end a.c7=function()local ab=a.cache.c7 if not ab then ab={c=aa()}a.cache.c7=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.h()
local ad = a.t()
local ae = a.i()
local af = a.j().State
local ag = a.c7()
local ah = 300
local ai= {}
local function aj(ak)
local b = workspace:GetServerTimeNow()
if type(ak.EndTime) == "number" then
return ak.EndTime
elseif type(ak.TimeLeft) == "number" then
return b + ak.TimeLeft
end
return b + ah
end
local function ak(b, c)
if type(c) ~= "table" then
return
end
local d = c
if d.Action == "Start" then
ai[b] = aj(d)
if af.anomaly_farm and not af.anomaly_fields_bl[b] then
ad.CancelTask1"anomaly"
end
local e = ae.Notify
if e and af.rune_notify then
e("Anomaly", `Started in the {b}`, { Type = "info", Duration = 8 })
end
elseif d.Action == "End" then
ai[b] = nil
local e = ae.Task1
if e and e.Name == "anomaly" then
ae.Context.Cancelled = true
end
end
end
local function b()
local c = workspace:GetServerTimeNow()
local d = af.anomaly_fields_bl
local f ,e= 0
for g, h in ai do
local i = (h ) - c
if i <= 0 then
ai[g] = nil
elseif not d[g] then
if g == ae.FieldName then
return g, i
elseif i > f then
e = g
f = i
end
end
end
return e, f
end
local function c(d)
local e = ai[d]
local f = if e then e - workspace:GetServerTimeNow() else 0
return if f > 0 then f else nil
end
local function d()
for e, f in ag.ANOMALIES do
local g = ab.Events:FindFirstChild(`{f}Event`)
if g and g:IsA"RemoteEvent"then
ac.Add(
`anomaly_{f}`,
g.OnClientEvent:Connect(function(h)
ak(e, h)
end)
)
end
end
end
return {
Start = d,
Current = b,
LeftIn = c,
}
end a.c8=function()local ab=a.cache.c8 if not ab then ab={c=aa()}a.cache.c8=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = " Gift Box"
local function ad(ae)
return string.sub(ae, -#ac) == ac
end
local function ae()
return ab.Cache().Eggs.Xmas2026Tracker or 0
end
local function af()
local ag = ab.Cache().Totals.ToyUses or {}
local ah= {}
for ai, aj in workspace.Toys:GetChildren() do
local ak = if ad(aj.Name) then aj:FindFirstChild"DecoCount"else nil
if ak and (ak:IsA"IntValue"or ak:IsA"NumberValue") then
table.insert(ah, {
Name = aj.Name,
Needed = ak.Value,
Opened = (ag[aj.Name] or 0) > 0,
})
end
end
table.sort(ah, function(ai, aj)
return if ai.Needed == aj.Needed then ai.Name < aj.Name else ai.Needed < aj.Needed
end)
return ah
end
return {
IsGiftBox = ad,
Decorated = ae,
List = af,
}
end a.c9=function()local ab=a.cache.c9 if not ab then ab={c=aa()}a.cache.c9=ab end return ab.c end end do local function aa()a.g()
local ac = a.u()
local ad = a.j()
local ae = a.cY()
local af = ad.State
local ag = ad.GetUpdateEvent
local ah = a.i()
local ai = a.m()
local aj = a.ad()
local ak = a.c7()
local b = a.c6()
.WakeWatch
local c = a.c8()
local d = a.cj()
local e = a.ci()
.Describe
local f = a.c9()
local g = a.ch()
local h = 5
local i = 3
local j = 30
local k = 5
local l = 120
local function m(n, o)
local p = ag(n)
if p then
p(o)
end
end
local function n(o)	return if o then (string.gsub(o, " Field$", "")) else "Unknown"
end
local function o(p)	local q = n(p.Field)
local r = if p.Field then c.LeftIn(p.Field) else nil
if r then
return `{q}: anomaly, {aj.FormatTime(r)} left`
elseif p.Status == "Ready" then
return `{q}: ready to activate`
elseif p.Status == "Cooldown" then
return `{q}: {aj.FormatTime(p.Left)}`
elseif p.Status == "Busy" then
return `{q}: busy`
end
local s = if #p.Combos > 0 then table.concat(p.Combos, " or ") else nil
if s then
return `{q}: awake, needs {s}`
end
return `{q}: awake, needs a new combo ({p.Unknown} fit)`
end
local p = b()
local function q()
if not ak.Available then
m("rune_line1", "Runes are not in the game now")
return
end
local r = ak.List()
for s, t in r do
local u = ah.Notify
if p(t.ID, t.Left) and af.rune_notify and u then
u("Rune", o(t), { Type = "success", Duration = 10 })
end
end
for s = 1, i do
local t = r[s]
m(`rune_line{s}`, if t then o(t) else "")
end
if #r == 0 then
m("rune_line1", "No Runes on this server")
end
end
local function r()
local s = f.List()
if #s == 0 then
m("gift_progress", "No gift boxes on this server")
m("gift_next", "")
return
end
local t = f.Decorated()
local u = 0
local v
for w, x in s do
if x.Opened then
u += 1
elseif not v then
v = x
end
end
m("gift_progress", `Decorations: {t}, opened {u} of {#s}`)
if not v then
m("gift_next", "All opened")
elseif t >= v.Needed then
m("gift_next", `Ready: {v.Name}`)
else
m("gift_next", `Next: {v.Name} at {v.Needed}`)
end
end
local function s()
local t = ai.Cache().Eggs
local u, v = t.Snowflake or 0, t.GingerbreadBear or 0
m(
"catalog_balance",
`You have {aj.FormatNum(u)} Snowflakes, {aj.FormatNum(v)} Gingerbread`
)
local w = g.Total()
if next(w) == nil then
m("catalog_total", "Choose what to buy below")
return
end
local x = {}
if w.Snowflake then
table.insert(x, `{aj.FormatNum(w.Snowflake)} Snowflakes`)
end
if w.GingerbreadBear then
table.insert(x, `{aj.FormatNum(w.GingerbreadBear)} Gingerbread`)
end
m("catalog_total", `Chosen: {table.concat(x, ", ")}`)
end
ac.Add("beesmas_labels", function()
while true do
local t = ae"Beesmas"
for u, v in { q, r, s } do
if not t and v ~= q then
continue
end
local w, x = pcall(v )
if not w and false then
warn("Beesmas labels:", x)
end
end
task.wait(1)
end
end)
local t
local function u()
local v, w = pcall(d.Summarize)
t = if v then w else nil
if not t then
m("combo_known", if v then "Hive Combos are not in the game now" else "Could not read your hive")
return
end
local x = d.Swappers()
m("combo_swappers", if x then `Slot Swappers: {x}` else "")
m("combo_known", `Discovered: {t.Known} of {t.Total}`)
m(
"combo_active",
if #t.Active > 0 then `Active: {table.concat(t.Active, ", ")}` else "None active"
)
for y = 1, h do
local z = t.Plans[y]
m(`combo_plan{y}`, if z then e(z) elseif y == 1 then "Nothing to suggest yet" else "")
end
end
ac.Add("beesmas_combos", function()
while true do
if ae"Beesmas"or not t then
u()
end
task.wait(j)
end
end)
ad.OnChange("combo_refresh", u)
ad.OnChange("combo_show", function()
local v = if t then t.Plans[1] else nil
local w = ah.Notify
if not w then
return
elseif not v then
w("Hive Combos", "No combo to suggest", { Type = "info" })
return
end
local x = {}
for y, z in v.Swaps do
table.insert(
x,
`{y}. {z.Bee} Bee: column {z.FromX}, row {z.FromY} to column {z.ToX}, row {z.ToY}`
)
end
if #v.Missing > 0 then
table.insert(x, `Missing: {table.concat(v.Missing, ", ")}`)
end
if v.LowLevel > 0 then
table.insert(x, `Bees below the needed level: {v.LowLevel}`)
end
w(v.Name, table.concat(x, "\n"), { Type = "info", Persistent = true })
end)
local v = -l
ac.Add("beesmas_catalog", function()
while true do
task.wait(k)
if not af.catalog_buy or os.clock() - v < l then
continue
end
local w = g.Next()
if not w then
continue
end
local x = ah.Console
if g.Buy(w) then
x.Log("Bought", w.Name)
else
v = os.clock()
x.Warn("The game refused to sell", w.Name)
end
end
end)
return true
end a.da=function()local ab=a.cache.da if not ab then ab={c=aa()}a.cache.da=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j()
local ad = a.i()
local ae = a.cY()
local af = a.r()
local ag = a.cj()
local ah = a.ci()
.Describe
local ai = 6
local aj = 5
local function ak(b, c)
local d = ac.GetUpdateEvent(b)
if d then
d(c)
end
end
local function b()	local c, d = af.Read()
local e = c.Colors
ak("hive_color", `{c.Color} hive: {e.Red} red, {e.Blue} blue, {e.White} white bees`)
ak(
"hive_levels",
`Levels: average {string.format("%.1f", c.Average)}, from {c.Lowest} to {c.Highest}`
)
ak("hive_gifted", `Gifted: {c.Gifted} of {c.Bees}, mutated: {c.Mutated}`)
local f = "Hive Combos are not in the game now"
local g, h = pcall(ag.Summarize)
if g and h then
f = if #h.Active > 0 then `Combos: {table.concat(h.Active, ", ")}` else "No Hive Combo active"
local i = h.Plans[1]
if i then
table.insert(d, `Closest Hive Combo: {ah(i)}`)
end
end
ak("hive_combos", f)
return d, c.Color
end
local function c()
local d = b()
for e = 1, ai do
local f = d[e]
ak(
`hive_advice{e}`,
if f then `{e}. {f}` elseif e == 1 then "Nothing, your hive looks good" else ""
)
end
end
ab.Add("hive_labels", function()
while true do
if ae"Hive"then
local d = pcall(c)
if not d then
ak("hive_color", "Could not read your hive")
end
task.wait(aj)
else
task.wait(0.5)
end
end
end)
ac.OnChange("hive_read", function()
local d, e = b()
local f = {}
for g, h in d do
f[g] = `{g}. {h}`
end
local g = ad.Notify
g(
`{e} hive`,
if #f > 0 then table.concat(f, "\n") else "Nothing to improve found",
{ Type = "info", Persistent = true }
)
end)
for d, e in { "Red", "Blue", "White" } do
ac.OnChange(`hive_setup_{string.lower(e)}`, function()
local f, g = af.Apply(e)
local h = ad.Notify
h(
"Farming Setup",
g or `Changed {f} options for a {e} hive. Undo Setup puts yours back`,
{ Type = if g then "info" else "success", Duration = 8 }
)
end)
end
ac.OnChange("hive_undo", function()
local d = af.Undo()
local e = ad.Notify
e(
"Farming Setup",
if d then `Put back {d} options` else "There is no setup to undo",
{ Type = if d then "success" else "info" }
)
end)
return true
end a.db=function()local ab=a.cache.db if not ab then ab={c=aa()}a.cache.db=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.f()
local ad = a.cY()
local ae = a.j().GetUpdateEvent
ab.Add("errors_label", function()
while true do
local af = ae"errors_count"
if af and ad"Settings"then
local ag = ac.Count()
af(if ag == 0 then "No errors" else `{ag} different errors since the start`)
end
task.wait(1)
end
end)
return true
end a.dc=function()local ab=a.cache.dc if not ab then ab={c=aa()}a.cache.dc=ab end return ab.c end end do local function aa()
local ab = 60
local function ac(ad, ae)
local af = {}
for ag, ah in ad do
local ai = string.match(ag, "^Zone:(.-),?$")
if not ai then
continue
end
for aj, ak in ah.Mods do
if ak.Src == `{ai} Boost` and not ak.Removed then
local b = (ak.Start or 0) + (ak.Dur or 0) - ae
if b > 0 then
af[ai] = { Stacks = ak.Combo or ak.Value or 1, Left = b }
end
end
end
end
return af
end
local function ad(
ae,
af,
ag,
ah,
ai,
aj
)
local ak = ac(ae, af)
local b = if ak[ah] then ak[ah].Stacks else 0
local c
local d = math.max(b, ag - 1)
local e = 0
for f, g in ak do
local h = g.Left >= ab or f == ai
if f == ah or not h or not aj(f) then
continue
end
if g.Stacks > d or c and g.Stacks == d and g.Left > e then
c = f
d = g.Stacks
e = g.Left
end
end
return c
end
local function ae(af, ag, ah)
local ai = ac(af, ag)
local aj
local ak = 0
for b, c in ah do
local d = ai[c]
if d and d.Left >= ab and d.Stacks > ak then
aj = c
ak = d.Stacks
end
end
return aj
end
local function af(ag, ah)
local ai= {}
for aj in ag do
local ak = ah(`{aj} Boost`)
if ak and ak.TimerStart and ak.TimerDur then
ai[`Zone:{aj},`] = {
Mods = { { Src = `{aj} Boost`, Combo = ak.Combo, Start = ak.TimerStart, Dur = ak.TimerDur } },
}
end
end
return ai
end
local ag = 2
local function ah(ai, aj, ak)
local b = ac(ai, aj)[ak]
return b ~= nil and b.Stacks >= ag and b.Left >= 20
end
local ai = 300
local function aj(ak, b, c, d)
local e = if c then ac(ak, b)[c] else nil
if not e or e.Left < 20 then
return false
end
return not d or d > e.Left + ai
end
local ak = 6
local b = 1.002
local function c()
local d, e, f = 0, 0, -math.huge
return function(g, h, i)
local j = i - f >= ak
f = i
if j or g > d * b or g < h then
e = i
d = g
end
d = math.min(d, g)
return i - e >= ak
end
end
local d = 600
local e = 0.1
local function f(g, h, i)
return g > h * e and i < d
end
local function g(h)
local i = {}
for j, k in h do
for l, m in k.Mods do
table.insert(i, `{j}{m.Combo}@{m.Start}`)
end
end
table.sort(i)
return table.concat(i, ";")
end
return {
Strongest = ae,
Signature = g,
WaitForConvert = f,
BagWatch = c,
DelayConvert = aj,
FromTiles = af,
Hold = ah,
Running = ac,
Pick = ad,
}
end a.dd=function()local ab=a.cache.dd if not ab then ab={c=aa()}a.cache.dd=ab end return ab.c end end do local function aa()
local ab = a.j().State
local ac = a.m()
local ad = a.i()
local ae = a.n()
local af = a.dd()
local function ag()
return af.FromTiles(ae.FieldNames, ac.GetBuffTile )
end
local function ah()
if not ab.boosters_enabled or not ab.boosters_farm then
return nil
end
local ai= ab.boosters_fields_bl
return af.Pick(
ag(),
workspace:GetServerTimeNow(),
ab.boosters_min,
ab.field,
ad.FieldName,
function(aj)
return not ai[aj]
end
)
end
local function ai()
return af.Running(ag(), workspace:GetServerTimeNow())
end
local function aj(ak)
return af.Strongest(ag(), workspace:GetServerTimeNow(), ak)
end
local function ak()
if not ab.convert_after_boost then
return false
end
local b = workspace:GetServerTimeNow()
local c = ac.GetBuffInfo"Balloon Blessing"
return af.DelayConvert(ag(), b, ad.FieldName, if c then 3600 - (b - c) else nil)
end
local function b()
if not ab.boosters_enabled or not ab.boosters_first then
return nil
end
local c = ah() or ab.field
return if af.Hold(ag(), workspace:GetServerTimeNow(), c) then c else nil
end
local function c()
return af.Signature(ag())
end
return {
BagWatch = af.BagWatch,
WaitForConvert = af.WaitForConvert,
Signature = c,
HoldField = b,
DelayConvert = ak,
FarmField = ah,
Strongest = aj,
Running = ai,
}
end a.de=function()local ab=a.cache.de if not ab then ab={c=aa()}a.cache.de=ab end return ab.c end end do local function aa()
local ab = 18E2
local ac = 300
local ad = 2592E2
local ae = 1.1
local function af(ag, ah, ai, aj, ak)
if aj <= 0 then
return
end
local b = ai / aj * 60
local c = ag[ah]
if not c or ak - c.At > ad then
ag[ah] = { Rate = b, Seconds = aj, At = ak }
return
end
c.Rate = (c.Rate * c.Seconds + b * aj) / (c.Seconds + aj)
c.Seconds = math.min(c.Seconds + aj, ab)
c.At = ak
end
local function ag(ah, ai)
return ah ~= nil and ah.Seconds >= ac and ai - ah.At <= ad
end
local function ah(
ai,
aj,
ak,
b,
c
)
local d = {}
local e
for f, g in aj do
if ag(ai[g], b) then
table.insert(d, g)
elseif c and c[g] then
continue
elseif g == ak then
return g
else
e = e or g
end
end
if e then
return e
end
table.sort(d, function(f, g)
return ai[f].Rate > ai[g].Rate
end)
local f = d[1]
if f and ak and table.find(d, ak) and ai[f].Rate < ai[ak].Rate * ae then
return ak
end
return f
end
local function ai(aj)
local ak = {}
for b in aj do
table.insert(ak, b)
end
table.sort(ak, function(b, c)
return aj[b].Rate > aj[c].Rate
end)
return ak
end
return {
Add = af,
Known = ag,
Choose = ah,
Ranking = ai,
}
end a.df=function()local ab=a.cache.df if not ab then ab={c=aa()}a.cache.df=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j().State
local ad = a.u()
local ae = a.n()
local af = a.de()
local ag = a.df()
local ah = a.b()
local ai = ah.HttpService
local aj = ah.LocalPlayer
local ak = `atlas/_fields_{aj.UserId}.json`
local b = 30
local c = 120
local d = 300
local e= {}
do
local f, g = pcall(function()
return if isfile(ak) then ai:JSONDecode(readfile(ak)) else nil
end)
for h, i in if f and type(g) == "table" then g else {} do
if type(i) == "table" and tonumber(i.Rate) and tonumber(i.Seconds) and tonumber(i.At) then
e[h] = i
end
end
end
local function f()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(ak, ai:JSONEncode(e))
end)
end
local function g()
local h = ab.FieldName
if not h or ae.Find(ab.Root.Position) ~= h then
return nil
end
return if af.Strongest{ h }then nil else h
end
ad.Add("field_report", function()
local h = aj.CoreStats
local i, j = h.Pollen.Value, h.Honey.Value
local k
local l, m = 0, 0
local n = os.clock()
local o = os.clock()
local p = false
while true do
task.wait(1)
local q = os.clock()
local r = q - n
n = q
local s, t = h.Pollen.Value, h.Honey.Value
local u = math.max(s - i, 0) + math.max(t - j, 0)
local v = s >= h.Capacity.Value and s <= i
i, j = s, t
local w = g()
if not w or w ~= k then
k = w
l, m = 0, 0
continue
elseif v or ab.Status ~= "farm" then
continue
end
l += u
m += r
if m >= b then
ag.Add(e, w, l, m, os.time())
l, m = 0, 0
p = true
end
if p and q - o > c then
o = q
p = false
f()
end
end
end)
local h
local i = 0
local j = 900
local k= {}
local function l()
if not ac.best_field then
h = nil
return nil
end
local m = os.clock()
if h and m - i < d and ac.best_fields[h] and ae.FieldNames[h] then
return h
end
if h then
k[h] = (k[h] or 0) + math.min(m - i, d * 2)
end
local n= {}
for o, p in k do
n[o] = p >= j
end
local o = {}
for p, q in ac.best_fields do
if q and ae.FieldNames[p] then
table.insert(o, p)
end
end
table.sort(o)
h = ag.Choose(e, o, h or ac.field, os.time(), n)
i = m
return h
end
local function m()
e = {}
h = nil
table.clear(k)
f()
end
local function n()
local o = {}
for p, q in ag.Ranking(e) do
local r = e[q]
o[p] = {
Name = q,
Rate = r.Rate,
Seconds = r.Seconds,
At = r.At,
Known = ag.Known(r, os.time()),
}
end
return o
end
return {
Choose = l,
Clear = m,
Lines = n,
}
end a.dg=function()local ab=a.cache.dg if not ab then ab={c=aa()}a.cache.dg=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j()
local ad = a.cY()
local ae = a.ad().FormatNum
local af = a.dg()
local ag = 5
local function ah()
local ai = af.Lines()
for aj = 1, ag do
local ak = ac.GetUpdateEvent(`field_report{aj}`)
local b = ai[aj]
if ak then
ak(
if b
then `{aj}. {b.Name}: {ae(b.Rate)}/min{if b.Known then "" else " (still measuring)"}`
elseif aj == 1 then "Farm for a minute to see the first field"
else ""
)
end
end
end
ab.Add("field_report_labels", function()
while true do
if ad"Farming"then
ah()
end
task.wait(1)
end
end)
ac.OnChange("field_report_clear", function()
af.Clear()
ah()
end)
return true
end a.dh=function()local ab=a.cache.dh if not ab then ab={c=aa()}a.cache.dh=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.b()
.WaitWhile
local ae = a.aW().Move
local af = a.aO().GetPath
local ag = a.j().State
local ah = a.b()
.LocalPlayer
local ai = 4
return function(aj, ak)
local b = ah.SpawnPos.Value.Position
if
(b - aj).Magnitude > 9
and not af(b, aj, ag.cannon, ag.jump_shortcuts)
then
return false
end
for c = 1, ai do
if ab.Humanoid.Health > 0 and ae(aj, ak) then
return true
end
if ac.Cancelled or c == ai then
return false
end
ad(function()
return not ac.Cancelled
end, 0.5 * c)
if ac.Cancelled then
return false
end
end
return false
end
end a.di=function()local ab=a.cache.di if not ab then ab={c=aa()}a.cache.di=ab end return ab.c end end do local function aa()a.g()
local ac = a.M().Items.Sprout
local ad = a.i()
local ae = ad.Context
local af = a.j().State
local ag = a.m()
local ah = a.ae()
local ai = a.aW()
local aj = a.di()
local ak = a.de()
local b = a.n()
local c = a.aZ().Farm
local d = a.b()
local e = d.LocalPlayer
local f = d.Lighting
local g = d.RunService.Heartbeat
local h = d.WaitWhile
local i= {}
local j= {}
local k= {
Samovar = 10,
["Snow Machine"] = 10,
["Treat Dispenser"] = 10,
["Memory Match"] = 10,
["Sprout Summoner"] = 15,
["Mythic Meteor Shower"] = 15,
["Mega Memory Match"] = 15,
["Beesmas Feast"] = 15,
["Strawberry Dispenser"] = 15,
["Honeyday Candles"] = 15,
["Glue Dispenser"] = 20,
["Free Ant Pass Dispenser"] = 20,
["Sticker Printer"] = 25,
["Onett's Lid Art"] = 30,
["Night Memory Match"] = 30,
["Free Robo Pass Dispenser"] = 30,
["Extreme Memory Match"] = 35,
["Coconut Dispenser"] = 35,
}
local l= {
["Honey Wreath"] = true,
["Beesmas Feast"] = true,
["Honeyday Candles"] = true,
Samovar = true,
Stockings = true,
["Onett's Lid Art"] = true,
}
local function m(n, o)
local p = k[n]
if p and ad.Bees < p then
return false
elseif n == "Coconut Dispenser" and ag.IsMobReady"CoconutCrab"then
return false
elseif
n == "Night Memory Match"
and (f.ClockTime < 19 and f.ClockTime > 5 or ad.Humanoid.WalkSpeed > 50)
then
return false
elseif
(n == "Mythic Meteor Shower" or n == "Free Royal Jelly Dispenser" or n == "Gummy Beacon")
and not af.cannon
then
return false
end
local q
if n == "Strawberry Dispenser" or n == "Honeyday Candles" then
q = "Red HQ"
elseif n == "Blueberry Dispenser" then
q = "Blue HQ"
end
if q and not ag.IsGateOpen(q, o) then
return false
end
return true
end
local function n(o)
for p in af.printer_eggs do
local q = p:gsub(" Egg", ""):gsub(" ", "")
local r = o.Eggs[q] or 0
if r > 0 then
return p
end
end
return nil
end
local function o(p, q, r)
if not m(p, r) or p == "Glue Dispenser" and (r.Eggs.Gumdrops or 0) <= 0 then
return 30
end
if p == "Wind Shrine" then
return ah.GetCooldown(r)
end
local s = workspace:GetServerTimeNow()
if p == "Sticker Printer" then
local t = r.SystemTimes.StickerPrinter
if t and s - t < 3600 then
return 3600 - (s - t)
end
if not n(r) then
return 30
end
else
local t = i[p]
local u = if not t then j[p] else nil
if not t and not u then
local v = q:FindFirstChild"Cooldown"
local w = if not t then q:FindFirstChild"PlaytimeCooldown"else nil
if v and v:IsA"NumberValue"then
local x = v.Value
t = x
i[p] = x
elseif w and w:IsA"NumberValue"then
local x = w.Value
u = x
j[p] = x
else
return 300
end
end
if not t and not u then
return 300
end
local v = r.ToyTimes[p]
if t and v and math.floor(s) - v < t then
return t - (math.floor(s) - v)
end
if u then
local w = ag.StatTools.GetTotalPlaytime(r, true)
if not w then
return 30
end
local x = r.ToyPlaytimes
local y = w - (x and x[p] or 0)
if y < u then
return u - y
end
end
end
local t, u = ag.Button("Toys", true, e, q)
return if t and u ~= "Red" then 0 else 30
end
local function p(q)
local r = if q == "Snow Machine" then "Blue Flower Field"
elseif q == "Honeystorm" then "Clover Field"
else nil
if r then
b.Set(r)
end
local s= {
Loot = true,
Loot2 = q ~= "Snow Machine",
IgnoreMask = true,
IgnoreMats = true,
IgnoreConvert = true,
IgnoreSprinklers = true,
IgnoreStatus = true,
}
if not r then
s.Origin = ad.Root.Position
s.Range = 25
s.IgnoreField = true
s.IgnoreFlower = true
s.IgnorePrio = true
s.IgnoreHeight = q ~= "Onett's Lid Art"
end
local t = table.clone(ae)
local u = os.clock() + (if r then 35 else 5)
while not ae.Cancelled and ad.Active and af.autofarm and os.clock() < u do
c(s)
g:Wait()
end
if ae.Cancelled then
return false
end
table.clear(ae)
for v, w in t do
ae[v] = w
end
return true
end
local function q(r)
if r == "Stockings" then
return
end
local s = tick()
local t
h(function()
local u = debug.getupvalue(ag.CameraCutScenes, 3)
local v = if type(u) == "table" then u[1] else nil
if v and not v.Completed and v.StartTick >= s - 1 then
if r ~= "Beesmas Feast" or v.ShowDur == 0.41 then
t = v
return false
end
end
return not ae.Cancelled
end, if r == "Beesmas Feast" then 10 else 5)
if t then
h(function()
return not ae.Cancelled and not t.Completed
end, 5)
end
end
local function r(s, t, u)
local v = ad.Console
v.Status(true, "Doing", s)
if not ai.Move(t.Position, s, u, true) then
if ae.Cancelled or not aj(t.Position, s) then
return false
end
end
local w = ag.Cache()
local x = t.Instance
if o(s, x, w) > 0 then
return true
end
if s == "Wind Shrine" then
return ah.Donate()
elseif s == "Sticker Printer" then
local y = n(w)
local z = ag.StickerPrinterAnimator
if y and not z.IsAnimating then
v.Status(nil, "Doing", s, `({y})`)
ag.Event.StickerPrinterActivate(y)
h(function()
return not ae.Cancelled and not z.IsAnimating
end, 5)
end
return not ae.Cancelled
end
local y = s == "Sprout Summoner" and af.sprouts_enabled
local z= {}
if y then
for A in ac do
z[A] = true
end
end
local A = s:find("Field Booster", 1, true) ~= nil
local B = if A then ak.Signature() else ""
v.Status(nil, "Doing", s)
ag.Button("Toys", false, e, x)
local C = h(function()
if ae.Cancelled then
return false
end
local
C, D =ag.Button("Toys", true, e, x)
return D ~= "Red"
end, 5)
if ae.Cancelled then
return false
end
if not C then
return true
end
if A then
h(function()
return not ae.Cancelled and ak.Signature() == B
end, 4)
elseif l[s] then
q(s)
return not ae.Cancelled and p(s)
elseif s == "Snow Machine" or s == "Honeystorm" then
return p(s)
elseif s:find("Memory Match", 1, true) then
h(function()
return not ae.Cancelled
end, 2)
return false
elseif y then
local D = h(function()
if ae.Cancelled then
return false
end
for D in ac do
if not z[D] then
return false
end
end
return true
end, 2)
return D and not ae.Cancelled
end
return true
end
return {
DoToy = r,
GetCooldown = o,
}
end a.dj=function()local ab=a.cache.dj if not ab then ab={c=aa()}a.cache.dj=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.cZ().Timers
local ad = a.a4()
local ae = a.dj()
local af = {
{ Name = "Coconut Crab", Spawner = "CoconutCrab" },
{ Name = "Tunnel Bear", Spawner = "TunnelBear" },
{ Name = "King Beetle", Spawner = "King Beetle Cave" },
{ Name = "Stump Snail", Spawner = "StumpSnail" },
}
local ag = { "Field Booster", "Blue Field Booster", "Red Field Booster", "Wealth Clock" }
return function()
local ah= {}
local ai= {}
local function aj(ak, b)
if not b or b == math.huge then
return
elseif b <= 0 then
table.insert(ah, ak)
else
table.insert(ai, { Name = ak, Left = b })
end
end
for ak, b in ad.List() do
aj(b.Name, b.Left)
end
for ak, b in af do
aj(b.Name, ab.MobTimeLeft(b.Spawner))
end
for ak, b in ac(ab.MobTimeLeft) do
if b.Ready > 0 then
aj(if b.Ready > 1 then `{b.Ready} {b.Name}s` else b.Name, 0)
else
aj(b.Name, b.Next)
end
end
local ak = ab.Cache()
for b, c in ag do
local d = workspace.Toys:FindFirstChild(c)
if d then
aj(c, ae.GetCooldown(c, d, ak))
end
end
table.sort(ai, function(b, c)
return b.Left < c.Left
end)
return ah, ai
end
end a.dk=function()local ab=a.cache.dk if not ab then ab={c=aa()}a.cache.dk=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j().GetUpdateEvent
local ad = a.cY()
local ae = a.ad().FormatTime
local af = a.dk()
local ag = 5
local function ah(ai, aj)
local ak = ac(ai)
if ak then
ak(aj)
end
end
ab.Add("next_up_labels", function()
while true do
if ad"Home"then
local ai, aj, ak = pcall(af)
if ai then
ah("next_ready", if #aj > 0 then `Ready: {table.concat(aj, ", ")}` else "Nothing is ready")
for b = 1, ag do
local c = ak[b]
ah(`next_up{b}`, if c then `{ae(c.Left)}  {c.Name}` else "")
end
end
task.wait(2)
end
task.wait(1)
end
end)
return true
end a.dl=function()local ab=a.cache.dl if not ab then ab={c=aa()}a.cache.dl=ab end return ab.c end end do local function aa()
local ab = 10
local ac = 300
local ad = { "ban", "kicked", "moderat", "another device", "same account", "different device", "273", "267" }
local function ae(af)
return math.min(ab * 2 ^ (af - 1), ac)
end
local function af(ag)
local ah = string.lower(ag)
for ai, aj in ad do
if string.find(ah, aj, 1, true) then
return false
end
end
return ah ~= ""
end
local function ag(ah)
return table.concat({
`local ok, code = pcall(function() return game:HttpGet("{ah}") end)`,
"local start = ok and loadstring(code)",
'if not start then pcall(function() start = loadstring(readfile("atlas/_script.lua")) end) end',
'if start then start() else warn("Atlas BSS Plus could not be downloaded after the rejoin") end',
}, "\n")
end
return { Wait = ae, May = af, StartCode = ag }
end a.dm=function()local ab=a.cache.dm if not ab then ab={c=aa()}a.cache.dm=ab end return ab.c end end do local function aa()
local ab = a.j().State
local ac = a.i()
local ad = a.u()
local ae = a.f()
local af = a.h()
local ag = a.dm()
local ah = a.a6()
local ai = a.bd()
local aj = a.b()
local ak = aj.GuiService
local b = aj.TeleportService
local c = aj.LocalPlayer
local d= queue_on_teleport
local e
local function f()
local g = false
local h = 0
while ab.auto_rejoin do
h += 1
task.wait(ag.Wait(h))
if not ab.auto_rejoin then
return
end
if not g and type(d) == "function" then
g = pcall(d, ag.StartCode(ai))
end
pcall(function()
(b ):Teleport(game.PlaceId, c)
end)
end
end
local function g(h)
if h == "" or e then
return
end
e = h
ah.Disconnected(h)
if not ab.auto_rejoin then
return
elseif not ag.May(h) then
warn("Atlas BSS Plus: not joining again after:", h)
return
end
ad.Add("rejoin", f)
end
return function()
local h, i = pcall(function()
local h= (ak ).ErrorMessageChanged
af.Add("disconnected", h:Connect(g))
end)
if not h then
ae.Record("auto rejoin", tostring(i))
end
if ab.auto_rejoin and type(d) ~= "function" then
local j = ac.Notify
if j then
j(
"Auto Rejoin",
"Your executor can't start the script again by itself. Put the loadstring in its autoexec folder",
{ Type = "warning", Duration = 10 }
)
end
end
end
end a.dn=function()local ab=a.cache.dn if not ab then ab={c=aa()}a.cache.dn=ab end return ab.c end end do local function aa()
local ab = a.dn()
ab()
a.j().OnChange("auto_rejoin", function(ac)
if ac then
ab()
end
end)
return true
end a.dp=function()local ab=a.cache.dp if not ab then ab={c=aa()}a.cache.dp=ab end return ab.c end end do local function aa()
local ab= { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
local function ac(ad)
local ae = string.match(ad, "^%a+")
return if ae then ab[ae] or 0 else 0
end
local function ad(ae)
local af= {}
for ag in string.gmatch(ae, "[^\n]+") do
local ah = string.match(ag, "%-?[%d%.,]+")
local ai = string.gsub(ag, "%-?[%d%.,]+", "")
local aj = if ah then tonumber((string.gsub(ah, ",", ""))) else nil
af[ai] = (af[ai] or 0) + (aj or 1)
end
return af
end
local function ae(
af,
ag,
ah
)
for ai in ag do
if string.find(ai, "Passive", 1, true) and not af[ai] then
return "ask"
end
end
local ai, aj = false, false
local function ak(b)
for c, d in ah do
if d and string.find(b, c, 1, true) then
local e, f = af[b] or 0, ag[b] or 0
ai = ai or e > f
aj = aj or e < f
end
end
end
for b in af do
ak(b)
end
for b in ag do
ak(b)
end
return if ai and not aj then "new" elseif aj and not ai then "old" else "ask"
end
local function af(
ag,
ah,
ai,
aj,
ak
)
local b = ad(aj)
if not ai or not next(b) or string.find(aj, "^%s*None%s*$") then
return "new"
end
local c = ad(ah)
local d, e = false, false
for f, g in c do
local h = b[f] or 0
d = d or g > h
e = e or g < h
end
for f, g in b do
e = e or not c[f] and g > 0
end
if not e then
return if d then "new" else "old"
elseif not d then
return "old"
end
local f, g = ac(ag), ac(ai)
if f ~= g and f > 0 and g > 0 then
return if f > g then "new" else "old"
end
return ae(c, b, ak or {})
end
return { Compare = af }
end a.dq=function()local ab=a.cache.dq if not ab then ab={c=aa()}a.cache.dq=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.i()
local ad = a.j().Values
local ae = a.dq()
local af = a.ag()
local ag = a.b()
local ah = ag.LocalPlayer
local ai = ag.ReplicatedStorage
local aj = af(ai:FindFirstChild"Amulets")
local ak= {
Ant = "amulet_ant",
["King Beetle"] = "amulet_kb",
Shell = "amulet_snail",
Cog = "amulet_cog",
}
local function b(c, d)
local e = c:FindFirstChild(d)
return if e and e:IsA"TextLabel"then e.Text else ""
end
local function c()
local d = ah.PlayerGui:FindFirstChild"ScreenGui"
local e = if d then d:FindFirstChild"RewardsPopUp"else nil
if not aj or not e or not e:IsA"GuiObject"or not e.Visible then
return nil
end
local f = e:FindFirstChild"AmuletFrame"
local g = if f then b(f, "InfoNew") else ""
local h = if f then b(f, "Title") else ""
local i = if g ~= "" then aj.GetGroup(h) else nil
if not f or not i then
return nil
end
local j = ((ab.Cache() )).Amulets
local k = if j then j[i] else nil
return { Type = h, Group = i, New = g, Old = b(f, "InfoOld"), OldType = k and k.Type }
end
local function d()
local e= ai.Gui.RewardsPopUp
ab.SecureCall((require )(e).Close, e)
end
local e
local function f()
local g = c()
if not g then
e = nil
return
end
local h = ak[g.Group]
if not h then
return
end
local i, j = ad[h] == true, ad[`{h}_old`] == true
if not i and not j then
return
end
local k= ad.amulet_prefer
local l = if i
then ae.Compare(
g.Type,
g.New,
g.OldType,
g.Old,
if type(k) == "table" then k else nil
)
else "old"
local m = ac.Console
if l == "new" then
ab.Event.ClientAcceptAmulet(g.Group, g.Type, g.New)
d()
m.Log("Equipped the new", g.Type)
elseif l == "old" or j then
ab.Event.ClientRejectAmulet(g.Group, g.Type)
d()
m.Log("Kept the old amulet instead of the new", g.Type)
elseif e ~= g.New then
e = g.New
local n = ac.Notify
if n then
n(
g.Type,
"Better in some lines and worse in others. Choose yourself",
{ Type = "info", Duration = 15 }
)
end
end
end
return { Offer = c, Answer = f }
end a.dr=function()local ab=a.cache.dr if not ab then ab={c=aa()}a.cache.dr=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.dr()
local ad = 1
ab.Add("amulets", function()
while true do
task.wait(1)
if ac.Offer() then
task.wait(ad)
ac.Answer()
task.wait(2)
end
end
end)
return true
end a.ds=function()local ab=a.cache.ds if not ab then ab={c=aa()}a.cache.ds=ab end return ab.c end end do local function aa()
local ab = {
{ Item = "LoadedDice", Name = "Loaded Dice" },
{ Item = "SmoothDice", Name = "Smooth Dice" },
{ Item = "FieldDice", Name = "Field Dice" },
}
local function ac(
ad,
ae,
af,
ag,
ah
)
local ai = 0
local aj = false
for ak, b in ad do
if b.Left <= ah.Time then
continue
end
aj = true
if ae(ak) then
ai = math.max(ai, b.Stacks)
end
end
if ai >= ah.Wanted or ah.Required and not aj then
return nil
end
for ak, b in ab do
if af[b.Name] and (ag[b.Item] or 0) > ah.Keep then
return b.Item
end
end
return nil
end
local ad = 900
local function ae(af)
local ag= {}
return function(ah)
while ag[1] and ah - ag[1] > ad do
table.remove(ag, 1)
end
if #ag >= af then
return false
end
table.insert(ag, ah)
return true
end
end
return { Choose = ac, Limit = ae }
end a.dt=function()local ab=a.cache.dt if not ab then ab={c=aa()}a.cache.dt=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.de()
local ah = a.dt()
local ai = a.n()
local aj = 4
local ak = 12
local b = ah.Limit(ak)
local function c()
if not ad.boosters_enabled or not ad.autofarm then
return
end
local d = af.Cache()
if af.StatTools.CheckIfRoboBearChallengeIsActive(d) then
return
end
local e = ah.Choose(
ag.Running(),
function(e)
return ai.FieldNames[e] == true and not ad.boosters_fields_bl[e]
end,
ad.boosters_allowed,
d.Eggs,
{
Wanted = ad.boosters_wanted,
Time = ad.boosters_dice_time,
Keep = ad.boosters_dice_keep,
Required = ad.boosters_required,
}
)
if not e or not b(os.clock()) then
return
end
local f = af.EggTypes[e].DisplayName
local g = ae.Console
g.Log("Rolling", f)
af.Event.PlayerActivesCommand{ Name = f }
end
ab.Add("dice", function()
while true do
task.wait(aj)
pcall(c)
end
end)
return true
end a.du=function()local ab=a.cache.du if not ab then ab={c=aa()}a.cache.du=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j()
local ad = ac.State
local ae = a.i()
ab.Add("stop_timer", function()
local af = 0
local ag = os.clock()
while true do
task.wait(5)
local ah = os.clock()
local ai = ah - ag
ag = ah
if not ad.autofarm then
af = 0
continue
end
af += ai
local aj = ad.stop_after
if aj > 0 and af >= aj * 3600 then
af = 0
ac.Set("autofarm", false)
ae.Context.Cancelled = true
local ak = ae.Console
ak.Log(`Stopped after {aj} hours, like you chose on Home`)
local b = ae.Notify
if b then
b("Stop Timer", `Stopped after {aj} hours`, { Type = "info", Persistent = true })
end
end
end
end)
return true
end a.dv=function()local ab=a.cache.dv if not ab then ab={c=aa()}a.cache.dv=ab end return ab.c end end do local function aa()
local function ab(ac, ad, ae)
local af= {}
for ag, ah in ac do
af[ah.Name] = (af[ah.Name] or 0) + 1
end
local ag = {}
for ah, ai in ac do
if ad[ai.Name] and ai.Kind == "Sticker" and not ai.Placed and af[ai.Name] > ae then
af[ai.Name] -= 1
table.insert(ag, ai.Key)
end
end
return ag
end
return { Extra = ab }
end a.dw=function()local ab=a.cache.dw if not ab then ab={c=aa()}a.cache.dw=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.m()
local ad = a.j()
local ae = ad.State
local af = a.dw()
local ag= {}
local function ah()
local ai= ad.Values.discard_stickers
if type(ai) ~= "table" or not next(ai) then
return false
end
local aj= ad.Values.stacker_stickers
local ak= {}
for b, c in ai do
ak[b] = c and not (type(aj) == "table" and aj[b])
end
local b= {}
local c= {}
for d, e in ((ac.Cache() )).Stickers.Book do
local f = e:GetTypeDef()
local g = `{e.CreatorID}/{e.CreationID}/{e.RandomID}`
if f and not ag[g] and not b[g] then
b[g] = e
table.insert(c, {
Key = g,
Name = f.Name,
Kind = e:GetCosmeticType(),
Placed = e:IsPlaced(),
})
end
end
local d = af.Extra(c, ak, ae.discard_keep)[1]
if not d then
return false
end
ag[d] = true
local e = ab.Console
e.Log("Discarded", b[d]:GetDisplayName())
ac.Event.StickerDiscard(b[d], false)
return true
end
return { Once = ah }
end a.dx=function()local ab=a.cache.dx if not ab then ab={c=aa()}a.cache.dx=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j().State
local ad = a.dx()
local ae = a.f()
ab.Add("stickers", function()
while true do
local af = false
if ac.stacker_discard then
local ag, ah = pcall(ad.Once)
if ag then
af = ah
else
ae.Record("discard stickers", tostring(ah))
end
end
task.wait(if af then 3 else 30)
end
end)
return true
end a.dy=function()local ab=a.cache.dy if not ab then ab={c=aa()}a.cache.dy=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j().State
local ad = a.bf()
local ae = 3600
ab.Add("updates", function()
task.wait(20)
while true do
if ac.update_check then
ad.Check()
end
task.wait(ae)
end
end)
return true
end a.dz=function()local ab=a.cache.dz if not ab then ab={c=aa()}a.cache.dz=ab end return ab.c end end do local function aa()
local ab = 30
local function ac(ad, ae, af)
if af <= 0 or af ~= af or af == math.huge then
return
end
ad[ae] = (ad[ae] or 0) + af
local ag = {}
for ah in ad do
table.insert(ag, ah)
end
table.sort(ag)
for ah = 1, #ag - ab do
ad[ag[ah] ] = nil
end
end
local function ad(ae, af)
local ag= {}
for ah, ai in ae do
table.insert(ag, { Day = ah, Honey = ai })
end
table.sort(ag, function(ah, ai)
return ah.Day > ai.Day
end)
while #ag > af do
table.remove(ag)
end
return ag
end
return { Add = ac, Latest = ad }
end a.dA=function()local ab=a.cache.dA if not ab then ab={c=aa()}a.cache.dA=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.i()
local ad = a.j()
local ae = a.ad()
local af = a.dA()
local ag = a.b()
local ah = ag.HttpService
local ai = ag.LocalPlayer
local aj = `atlas/_honey_{ai.UserId}.json`
local ak = 60
local b = 7
local c= {}
do
local d, e = pcall(function()
return if isfile(aj) then ah:JSONDecode(readfile(aj)) else nil
end)
for f, g in if d and type(e) == "table" then e else {} do
if type(f) == "string" and string.find(f, "^%d+%-%d+%-%d+$") and tonumber(g) then
af.Add(c, f, (tonumber(g) ))
end
end
end
local function d()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(aj, ah:JSONEncode(c))
end)
end
local function e()
local f = af.Latest(c, b)
local g = ad.GetUpdateEvent"home_today"
if g then
g(`Today: {ae.FormatNum(c[(os.date"%Y-%m-%d")] or 0)}`)
end
for h = 1, b do
local i = ad.GetUpdateEvent(`honey_day{h}`)
local j = f[h]
if i then
i(if j then `{j.Day}: {ae.FormatNum(j.Honey)}` elseif h == 1 then "Nothing yet" else "")
end
end
end
ab.Add("honey_days", function()
local f = ai.CoreStats.Honey
local g = f.Value
local h = os.clock()
local i = false
while true do
local j = f.Value
if j > g then
af.Add(c, (os.date"%Y-%m-%d"), j - g)
i = true
end
g = j
local k = ac.SelectedTab
if k and k.Name == "Home" then
e()
end
if i and os.clock() - h >= ak then
h = os.clock()
i = false
d()
end
task.wait(2)
end
end)
return true
end a.dB=function()local ab=a.cache.dB if not ab then ab={c=aa()}a.cache.dB=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.i()
local ad = a.j().State
local ae = a.m()
local af = a.de()
local ag = a.n()
local ah = a.cu()
local ai = a.ad()
local aj = a.f()
local ak = a.M().Items
local b = a.b()
.LocalPlayer
local c = 0.5
local d = 600
local e = 10
local f = 250
local g = 1
local h, i = ai.FormatNum, ai.FormatTime
local function j(k, l)
local m = ac.Console
if m then
m.Event(k, l)
end
end
local k = b.CoreStats
local l, m = ah.Watch(), ah.Watch()
local n = 0
local o, p = false, false
local q local r
local s = 0
local t= {}
local u = os.clock() + d
local v = k.Honey.Value
local w= { Farm = 0, Convert = 0, Way = 0 }
local x= {}
local y, z = 0, 0
local function A()
local B, C =ae.GetBuffInfo"Precision"
local D = l(C, e)
if D then
j("Farm", if D == "up" then "Precision x10" else "Precision is below x10")
end
local E, F = ae.GetBuffInfo"Scorching Star Aura"
local G = m(if E then 1 else nil, 1)
n = math.max(n, F or 0)
if G == "up" then
n = F or 0
j("Farm", "Scorching Star started")
elseif G == "down" then
j(
"Farm",
`Scorching Star ended at {n} of {f}, x{string.format(
"%.1f",
2 + 3 * n / f
)} red pollen`
)
end
local H = af.Running()
for I, J in H do
local K = t[I] or 0
if J.Stacks > K and J.Stacks >= g then
j("Boost", `{I} is boosted x{J.Stacks} for {i(J.Left)}`)
end
t[I] = J.Stacks
end
for I in t do
if not H[I] then
t[I] = nil
j("Boost", `The boost of {I} is over`)
end
end
end
local function B()
local C= b.Honeycomb.Value
local D = if C then C:FindFirstChild"Phase"else nil
return D ~= nil and D.Value ~= "Idle"
end
local function C(D)
if ad.autofarm ~= o then
o = ad.autofarm
j("Info", if o then "Started farming" else "Stopped farming")
end
local E = ac.Humanoid.Health <= 0
if E and not p then
j("Fight", if ac.FieldName then `Died in {ac.FieldName}` else "Died")
end
p = E
local F = os.clock()
local G = B()
if G and not r then
r = F
s = k.Honey.Value
elseif r and not G then
local H = k.Honey.Value - s
local I = F - r
r = nil
if H > 0 and I >= 1 then
j("Farm", `Converted {h(H)} honey in {math.floor(I + 0.5)}s`)
end
end
A()
if not o then
return
end
local H = ac.FarmingFieldName
if H ~= q then
q = H
if H then
j("Farm", `Going to {H}`)
end
end
if G then
w.Convert += D
elseif ac.FieldName and ag.Find(ac.Root.Position) == ac.FieldName then
w.Farm += D
else
w.Way += D
end
local
I, J =ae.GetBuffInfo"Precision"
y += (J or 0) * D
z += D
for K, L in ak.Precise do
if L.Field == ac.FieldName then
x[K] = x[K] or L.Touched == true
end
end
if F >= u then
local K = k.Honey.Value
local L = math.max(K - v, 0)
j("Farm", `10 minutes: {h(L)} honey, {ah.ShareText(w)}`)
local M = ah.PrecisionText(x, y / math.max(z, 1))
if M then
j("Farm", `{M}, {math.floor(ak.PreciseConfirm.Sure() * 100 + 0.5)}% at the first try`)
end
table.clear(x)
y, z = 0, 0
u = F + d
v = K
w = { Farm = 0, Convert = 0, Way = 0 }
end
end
ab.Add("journal", function()
local D = os.clock()
while true do
task.wait(c)
local E = os.clock()
local F, G = pcall(C, E - D)
if not F then
aj.Record("journal", tostring(G))
end
D = E
end
end)
return true
end a.dC=function()local ab=a.cache.dC if not ab then ab={c=aa()}a.cache.dC=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j()
local ad = a.i()
local ae = a.cY()
local af = a.r()
local ag = a.cj()
local ah = a.ci()
.Describe
local ai = 30
local function aj(ak, b)
local c = ac.GetUpdateEvent(ak)
if c then
c(b)
end
end
local function ak()
local b, c, d = pcall(af.Read)
if not b then
aj("home_tip", "Your hive could not be read")
return
end
aj("home_tip", if d[1] then `{c.Color} hive. {d[1]}` else `{c.Color} hive, looks good`)
local e, f = pcall(ag.Summarize)
local g = if e and f then f.Plans[1] else nil
aj("home_combo", if g then `Closest combo: {ah(g)}` else "")
end
ab.Add("home_lines", function()
local b = 0
while true do
if ae"Home"then
local c = ac.State.autofarm
aj("home_status", if c then `Now: {ad.StatusText or "starting"}` else "Stopped")
if os.clock() >= b then
b = os.clock() + ai
ak()
end
end
task.wait(0.5)
end
end)
return true
end a.dD=function()local ab=a.cache.dD if not ab then ab={c=aa()}a.cache.dD=ab end return ab.c end end do local function aa()
local ab = 100
local ac = 1e13
local ad= { { Pollen = 1.65e11, Stacks = 50 }, { Pollen = ac, Stacks = ab } }
local ae = 300
local af = 45
local ag = 60
local ah = 8
local ai = 3
local aj = 1500
local ak= { k = 1e3, m = 1e6, b = 1e9, t = 1e12, qd = 1e15, qn = 1e18 }
local function b(c)
local d, e = string.match(string.lower(c), "^%s*([%d%.]+)%s*(%a*)%s*$")
local f = if d then tonumber(d) else nil
if not f then
return nil
elseif e == "" then
return f
end
local g = ak[e or ""]
return if g then f * g else nil
end
local function c(d, e)
local f = table.clone(e)
for g, h in ad do
local i = true
for j, k in e do
if (k.Pollen >= h.Pollen) ~= (k.Stacks >= h.Stacks) then
i = false
break
end
end
if i then
table.insert(f, h)
end
end
table.sort(f, function(g, h)
return g.Pollen < h.Pollen
end)
local g
for h, i in f do
if i.Pollen > d then
if not g then
return nil
end
local j = math.log(d / g.Pollen) / math.log(i.Pollen / g.Pollen)
return math.floor(g.Stacks + (i.Stacks - g.Stacks) * j)
end
g = i
end
return if g then g.Stacks else nil
end
local function d(e, f, g)
if f <= 0 or g <= 0 then
return
end
for h = #e, 1, -1 do
local i = e[h].Pollen / f
if i > 0.8 and i < 1.25 then
table.remove(e, h)
end
end
table.insert(e, { Pollen = f, Stacks = g })
if #e > 20 then
table.remove(e, 1)
end
end
local function e(f)
return if f.Rate and f.Rate > 0 then math.clamp(f.Pollen / f.Rate, 10, 1200) else ae
end
local function f(g)
return `{math.max(math.ceil(g / 60), 0)} min`
end
local function g(h, i)
if h.Pollen <= 0 then
return false, "no balloon at the hive"
end
local j = e(h) + af + ag
local k = h.Stacks > 0 and h.Left > 0
if k and h.Left <= j and (i.When == "Smart" or i.When == "Blessing Timer") then
return true, "the blessing is about to end"
elseif h.Pollen < i.Least then
return false, "the balloon is too small"
elseif i.Hold and h.Busy then
return false, "after the star or boost"
end
if i.When == "Blessing Timer" then
if not k then
return true, "there is no blessing"
elseif h.Left <= i.Timer then
return true, `the blessing has {f(h.Left)} left`
end
return false, `in {f(h.Left - i.Timer)}`
elseif i.When == "Every N Minutes" then
if not h.Since or h.Since >= i.Every then
return true, "it is time"
end
return false, `in {f(i.Every - h.Since)}`
elseif i.When == "Balloon Size" then
if h.Pollen >= i.Size then
return true, "the balloon is big enough"
end
return false, `at {math.floor(h.Pollen / i.Size * 100)}% of the size you chose`
end
if not k then
return true, "there is no blessing"
end
local l = c(h.Pollen, h.Pairs)
local m = if l then l - h.Stacks else 0
if m >= ah then
return true, `about {m} more stacks`
elseif h.AtHive and (m >= ai or h.Left <= aj) then
return true, "you are at the hive anyway"
end
return false, `in {f(h.Left - j)}, or with {ah} more stacks`
end
return {
ParseAmount = b,
Estimate = c,
Learn = d,
ConvertSeconds = e,
Decide = g,
}
end a.dE=function()local ab=a.cache.dE if not ab then ab={c=aa()}a.cache.dE=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j().State
local ad = a.m()
local ae = a.de()
local af = a.dE()
local ag = a.b()
local ah = ag.HttpService
local ai = ag.LocalPlayer
local aj = `atlas/_balloon_{ai.UserId}.json`
local ak = "Balloon Blessing"
local b = 3600
local c = 30
local d = 2
local e = { "Scorching Star Aura", "Pop Star Aura", "Gummy Star Aura" }
local f= { Pairs = {} }
do
local g, h = pcall(function()
return if isfile(aj) then ah:JSONDecode(readfile(aj)) else nil
end)
if g and type(h) == "table" then
for i, j in if type(h.Pairs) == "table" then h.Pairs else {} do
if type(j) == "table" and tonumber(j.Pollen) and tonumber(j.Stacks) then
af.Learn(f.Pairs, j.Pollen, j.Stacks)
end
end
f.Rate, f.At = tonumber(h.Rate), tonumber(h.At)
f.Pollen, f.Seconds = tonumber(h.Pollen), tonumber(h.Seconds)
f.Stacks = tonumber(h.Stacks)
end
end
local function g()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(aj, ah:JSONEncode(f))
end)
end
local function h()
local i = ad.Cache().HiveBalloon
return if i and type(i.Pollen) == "number" then i.Pollen else 0
end
local function i()
local j, k = ad.GetBuffInfo(ak)
if not j then
return 0, 0
end
return k or 1, math.max(b - (workspace:GetServerTimeNow() - j), 0)
end
local function j()
for k, l in e do
if ad.GetBuffInfo(l) then
return true
end
end
local k = ab.FieldName
local l = if k then ae.Running()[k] else nil
return l ~= nil and l.Stacks >= d
end
local function k()
local l, m = i()
return {
Pollen = h(),
Stacks = l,
Left = m,
Since = if f.At then math.max(workspace:GetServerTimeNow() - f.At, 0) else nil,
Rate = f.Rate,
Busy = j(),
AtHive = (ai.SpawnPos.Value.Position - ab.Root.Position).Magnitude <= c,
Pairs = f.Pairs,
}
end
local function l(m)
return af.Decide(m or k(), {
When = ac.convert_balloon_when,
Timer = ac.convert_balloon_at * 60,
Every = ac.convert_balloon_every * 60,
Size = af.ParseAmount(tostring(ac.convert_balloon_size)) or 1e12,
Least = af.ParseAmount(tostring(ac.convert_balloon_least)) or 0,
Hold = ac.convert_balloon_hold,
})
end
local m, n = false, -math.huge
local function o()
local p = os.clock()
if p - n >= 1 then
n = p
m = (l())
end
return m
end
local function p(q, r, s)
local t = i()
f.At = workspace:GetServerTimeNow()
f.Pollen, f.Seconds, f.Stacks = q, r, t
if r >= 3 then
local u = q / r
f.Rate = if f.Rate then f.Rate * 0.5 + u * 0.5 else u
end
if t > s then
af.Learn(f.Pairs, q, t)
end
g()
return t
end
return {
Record = f,
Pollen = h,
Blessing = i,
Look = k,
Decide = l,
Wanted = o,
Finished = p,
}
end a.dF=function()local ab=a.cache.dF if not ab then ab={c=aa()}a.cache.dF=ab end return ab.c end end do local function aa()
local ab = a.u()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.cY()
local ag = a.f()
local ah = a.ad()
local ai = a.dF()
local aj = a.dE()
local ak = a.b()
.LocalPlayer
local b = ah.FormatNum
local c = 2
local function d(e, f)
local g = ac.GetUpdateEvent(e)
if g then
g(f)
end
end
local function e(f)	return string.format("%d:%02d", f // 60, f % 60)
end
local function f()
local g = ai.Look()
local h, i = ai.Decide(g)
local j = "Balloon: none at your hive"
if g.Pollen > 0 then
j = `Balloon: {b(g.Pollen)} pollen`
if g.Rate then
j ..= `, about {e(aj.ConvertSeconds(g))} to convert`
end
local k = aj.Estimate(g.Pollen, g.Pairs)
if k then
j ..= `, about x{k}`
end
end
local k = if g.Stacks > 0
then `Blessing: x{g.Stacks}, {e(g.Left)} left`
else "Blessing: none"
local l = if h then `Converts now: {i}` else `Converts: {i}`
if not ad.convert_balloon then
l = "Convert Hive Balloon is off"
end
d("balloon_now", j)
d("balloon_blessing", k)
d("balloon_next", l)
local m = ai.Record
d(
"balloon_last",
if m.Pollen and m.Seconds
then `Last: {b(m.Pollen)} in {e(m.Seconds)} gave x{m.Stacks or 0}`
else "Last: none converted yet"
)
d("home_balloon", `{k}. {j}`)
end
local g, h = 0, 0
local i = 0
local j = 0
local function k()
local l= ak.Honeycomb.Value
local m = if l then l:FindFirstChild"Phase"else nil
local n = m ~= nil and m.Value ~= "Idle"
local o = ai.Pollen()
local p = os.clock()
if n and o > 0 and o < j and g == 0 then
g, h = j, p
i = ai.Blessing()
elseif g > 0 and o == 0 then
local q, r = g, p - h
g = 0
task.wait(c)
local s = ai.Finished(q, r, i)
local t = ae.Console
if t then
t.Event(
"Farm",
`Converted a balloon of {b(q)} in {e(r)}, blessing x{s}`
)
end
elseif g > 0 and not n then
g = 0
end
j = o
end
ab.Add("balloon", function()
while true do
local l, m = pcall(k)
if not l then
ag.Record("balloon", tostring(m))
task.wait(10)
end
if af"Farming"or af"Home"then
pcall(f)
end
task.wait(1)
end
end)
return true
end a.dG=function()local ab=a.cache.dG if not ab then ab={c=aa()}a.cache.dG=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.m()
local ai = a.M().Items
local aj = a.n()
local ak = a.de()
local b = a.aS()
local c = a.di()
local d = a.dj()
local e = a.aW().FarmParticle
local f = a.bF()
.Run
local g = a.R()
local h = a.b()
local i = h.LocalPlayer
local j = h.WaitWhile
local k = "Ant Field"
local l = "Ant Challenge"
local m = 20
local n = 5
local o = 600
local p = 300
local q = 310
local r = 15
local s = 8
local t = 5
local u = 0
local v = 0
local w = -math.huge
local function x()	if ah.GetBuffInfo(l) then
return true
end
return os.clock() - w < q and aj.Find(af.Root.Position) == k
end
local function y()
if not ae.quest_enabled or not ae.quest_ants then
return false
end
b.Refresh()
for z, A in b.State.Priority do
if A.Type == "Ant" then
return true
end
end
return false
end
local function z(A)
local B = workspace.Toys:FindFirstChild(A)
local C = if B then B:FindFirstChild"Platform"else nil
return B, if C and C:IsA"BasePart"then C else nil
end
local function A()
local B, C = z"Ant Pass Dispenser"
v = os.clock() + p
if not B or not C or d.GetCooldown("Ant Pass Dispenser", B, ah.Cache()) > 30 then
return false
end
return d.DoToy("Ant Pass Dispenser", { Instance = B, Position = C.Position })
end
local function B()
local C, D = z"Ant Challenge"
if not C or not D then
u = os.clock() + o
return true
end
local E = af.Console
E.Status(nil, "Starting the Ant Challenge")
if not c(D.Position, "Ant Challenge") then
if not ag.Cancelled then
u = os.clock() + o
end
return false
end
aj.Include(k)
w = os.clock()
ah.Button("Toys", false, i, C)
j(function()
return not ag.Cancelled and not x()
end, 10)
if not x() and not ag.Cancelled then
w = -math.huge
u = os.clock() + o
E.Warn"The Ant Challenge did not start"
end
return false
end
local function C()
local D= {}
for E in ai.Mob do
if string.find(E.Name, "Ant", 1, true) then
local F = E:FindFirstChild"HumanoidRootPart"
if F and F:IsA"BasePart"then
D[F] = if string.find(E.Name, "Giant", 1, true) then r else s
end
end
end
for E in ai.AntFire do
if E:IsA"BasePart"then
D[E.Position] = t
end
end
return if next(D) then D else nil
end
local function D(E)
local F = af.Console
F.Status(true, "Ant Challenge")
aj.Include(k)
if af.FieldName ~= k then
aj.Set(k)
end
local G = af.FieldPosition
if aj.Find(af.Root.Position) ~= k then
e(G, 8)
return false
end
f(E, {
Skip = true,
Stingers = ae.stingers and ae.stingers_wl["Ant Challenge"],
StarSaw = ae.starsaw and ae.starsaw_wl["Ant Challenge"],
})
E.IgnoreConvert = true
E.IgnoreMask = true
E.IgnoreSprinklers = af.SprinklersField == k or nil
E.Avoid = C()
return "farm"
end
ac.Add("ants", function(E)
if x() then
return D(E)
end
if os.clock() < u then
return true
end
u = os.clock() + n
local F = ah.Cache()
if
af.Bees < m
or ak.HoldField()
or ah.StatTools.CheckIfRoboBearChallengeIsActive(F)
or not ae.ant and not y()
then
return true
end
if (F.Eggs.AntPass or 0) < 1 then
if ae.ant_buy_pass and os.clock() >= v and (F.Eggs.Ticket or 0) > 0 then
A()
return false
end
return true
end
return B()
end)
local function E()
u, v = 0, 0
g()
local F = ae.ant or ae.quest_enabled and ae.quest_ants
ac.Cancel("ants", F, af.Task1, "Cancelled", true)
end
E()
ad.OnChange("ant", E)
ad.Subscribe("quest_ants", E)
ad.OnChange("ant_buy_pass", E)
ad.Subscribe("quest_enabled", E)
return nil
end a.dH=function()local ab=a.cache.dH if not ab then ab={c=aa()}a.cache.dH=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.n()
local ae = a.de()
ab.Add("boostfirst", function()
local af = ae.HoldField()
if not af then
return true
end
if af ~= ac.FieldName then
ad.Set(af, true, true)
end
local ag = ac.Console
ag.Status(true, `Farming boosted {af}`)
return "farm"
end)
ab.EnabledTasks.boostfirst = true
return nil
end a.dI=function()local ab=a.cache.dI if not ab then ab={c=aa()}a.cache.dI=ab end return ab.c end end do local function aa()
local ab = 40
local ac = 6
local ad = 1.5
local function ae(af, ag)
local ah= {}
local ai= {}
for aj, ak in af do
ah[ak.Field] = (ah[ak.Field] or 0) + 1
ai[ak.Field] = math.min(ai[ak.Field] or math.huge, ak.Distance)
end
local aj
local ak = 0
for b, c in ah do
local d = c / (ai[b] / ab + ac * c)
if b == ag then
d *= ad
end
if d > ak or d == ak and aj and b < aj then
aj = b
ak = d
end
end
return aj
end
return { Choose = ae }
end a.dJ=function()local ab=a.cache.dJ if not ab then ab={c=aa()}a.cache.dJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.m()
local ai = a.M().Items
local aj = a.n()
local ak = a.dj()
local b = a.dJ()
local c = "Gummy Beacon"
local d = 15
local e = 300
local f = 0.5
local g = 9
local h = { "Goo Ghost", "Slime" }
local i, j = 0, 0
local k= {}
local function l()
j = os.clock() + f
table.clear(k)
local m = af.Root.Position
for n in ai.Mob do
local o = false
for p, q in h do
o = o or string.find(n.Name, q, 1, true) ~= nil
end
local p = if o and n.Parent then n:FindFirstChild"HumanoidRootPart"else nil
local q = if p and p:IsA"BasePart"then aj.Find(p.Position) else nil
if p and p:IsA"BasePart"and q and aj.FieldNames[q] then
if not ae.gummy_beacon_fields_bl[q] then
table.insert(
k,
{ Name = n.Name, Field = q, Distance = (p.Position - m).Magnitude, Part = p }
)
end
end
end
end
local function m()
local n = workspace.Toys:FindFirstChild(c)
local o = if n then n:FindFirstChild"Platform"else nil
if not n or not o or not o:IsA"BasePart"then
i = os.clock() + e
return true
end
local p = ak.GetCooldown(c, n, ah.Cache())
if p > 0 then
i = os.clock() + math.min(p, e)
return true
end
if not ak.DoToy(c, { Instance = n, Position = o.Position }) and not ag.Cancelled then
i = os.clock() + e
end
return false
end
ac.Add("gummy", function(n)
if ae.gummy_beacon then
if os.clock() >= j then
l()
end
local o = b.Choose(k , af.FieldName)
if o then
if af.FieldName ~= o then
aj.Set(o)
end
local p = af.Console
p.Status(true, `Gummy Invasion: {#k} left, fighting in {o}`)
local q= {}
for r, s in k do
if s.Field == o then
q[s.Part] = g
end
end
n.Avoid = q
n.IgnoreConvert = true
n.IgnoreSprinklers = true
return "farm"
end
end
if not ae.gummy_beacon_activate or os.clock() < i then
return true
end
i = os.clock() + d
return m()
end)
local function n()
i, j = 0, 0
local o = ae.gummy_beacon or ae.gummy_beacon_activate
ac.Cancel("gummy", o, af.Task1, "Cancelled", true)
end
n()
for o, p in { "gummy_beacon", "gummy_beacon_activate", "gummy_beacon_fields_bl" } do
ad.OnChange(p, n)
end
return nil
end a.dK=function()local ab=a.cache.dK if not ab then ab={c=aa()}a.cache.dK=ab end return ab.c end end do local function aa()a.g()
local _=a.j()
.State
local ad = a.i()
local ae = ad.Context
local af = a.m()
local ag = a.aR().ShopMap
local ah = a.aW().Move
local ai
local function aj(ak, b)
if ai then
if os.clock() < ai then
return true
end
ai = nil
end
local c = ag[ak]
local d
if not c then
return true
end
local e = af.Cache()
local f = string.find(ak, "Mask") ~= nil
local g = if f then e.Accessories else e.Collectors
for h, i in g do
if i == ak then
d = true
break
end
end
if not d then
return true
end
if not b then
local h = ad.Console
h.Status(nil, "Equiping", ak)
end
for h = 1, 4 do
if ah(c, ak) then
task.wait(0.25)
break
end
if ae.Cancelled or ae.Cancelled2 then
return false
end
if h == 4 then
ai = os.clock() + 60
return true
end
end
local h= {
Type = ak,
Category = if f then "Accessory" else "Collector",
}
if af.Event.ItemPackageEvent("Equip", h) then
task.wait(0.25)
return true
else
local i = ad.Console
i.Error("Failed to equip", ak)
ai = os.clock() + 60
return true
end
end
return {
Equip = aj,
}
end a.dL=function()local ab=a.cache.dL if not ab then ab={c=aa()}a.cache.dL=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.j()
local ad = ac.State
local ae = a.ag()
local af = a.b()
.ReplicatedStorage
local ag = ae(af:FindFirstChild"StickerStack")
local ah = 25
local function ai()	local aj = ab.Cache()
if not ag or not ag.IsOffCooldown(aj) then
return nil, nil
end
local ak= ac.Values.stacker_stickers
if type(ak) == "table" and next(ak) then
for b, c in ag.GetDonatableStickerFiles(aj) do
local d = c:GetTypeDef()
if d and ak[d.Name] and c:GetCosmeticType() == "Sticker" and not c:IsPlaced() then
return c, c:GetDisplayName()
end
end
end
if ad.stacker_tickets and (aj.Eggs.Ticket or 0) >= ah + ad.stacker_keep_tickets then
return "Tickets", `{ah} Tickets`
end
return nil, nil
end
return { Available = ag ~= nil, Next = ai }
end a.dM=function()local ab=a.cache.dM if not ab then ab={c=aa()}a.cache.dM=ab end return ab.c end end do local function aa()
local ab = a.i()
.Context
local ac = a.h()
local ad = a.aT()local ae = a.m()
.Events
ac.Add(
"rbc_quest",
ae.RoboBearQuestSelect.OnClientEvent:Connect(function(af, ag)
ad.SetPhase("quest", af, ag, os.clock())
end)
)
ac.Add(
"rbc_bee",
ae.RoboBearBeeSelect.OnClientEvent:Connect(function(af)
ad.SetPhase("bee", af, nil, os.clock())
end)
)
ac.Add(
"rbc_upgrade",
ae.RoboBearUpgradeSelect.OnClientEvent:Connect(function(af)
ad.SetPhase("upgrade", af, nil, os.clock())
end)
)
ac.Add(
"rbc_start",
ae.RoboBearRoundStart.OnClientEvent:Connect(function()
ad.Reset()
ad.State.RoundStartedAt = os.clock()
ad.State.Answer = true
ab.Cancelled = true
end)
)
ac.Add(
"rbc_end",
ae.RoboBearRoundEnd.OnClientEvent:Connect(function()
ad.Reset()
ad.State.Answer = true
ab.Cancelled = true
end)
)
ac.Add(
"rbc_challenge_end",
ae.RoboBearChallengeEnd.OnClientEvent:Connect(function()
ad.Reset()
ad.SetPhase("end", nil, nil, os.clock())
ab.Cancelled = true
end)
)
return nil
end a.dN=function()local ab=a.cache.dN if not ab then ab={c=aa()}a.cache.dN=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = ad.Values
local ag = a.i()
local ah = a.b()
.LocalPlayer
local ai = a.M().Items
local aj = a.m()
local ak = aj.Event
local b = a.aW().Move
local c = a.aq()
local d = a.n()local e = a.dL().Equip
local f = a.aT()
local g = a.dj()
local h = a.dM()
local i = a.de()
local j = a.cj()
.ShareWith
local k = f.State
a.dN()
local l = 0.5
local m = 1
local n = 15
local o = 4
local p = 120
local q = 5
local r = 210
local s = 150
local t = ah.PlayerGui.ScreenGui
local u = 0
local v = false
local w = 0
local x
local y
local function z(A, B)
u = os.clock() + A
v = B == true
end
local function A(B)
if x ~= B then
x = B
local C = ag.Notify
C("Robo Bear Challenge", B, { Type = "warning", Persistent = true })
end
end
local function B(C)
local D = ag.Console
D.Status(true, C)
end
local function C()
local D = t:FindFirstChild"RoboBearPrompt"
return D ~= nil and D:IsA"GuiObject"and D.Visible
end
local function D()
local E = t:FindFirstChild"RewardsPopUp"
if not E or not E:IsA"GuiObject"or not E.Visible then
return false
end
local F = E:FindFirstChild"AmuletFrame"
local G = if F then F:FindFirstChild"InfoNew"else nil
return G ~= nil and G:IsA"TextLabel"and G.Text ~= ""
end
local function E(F)
return d.FieldNames[F] == true
end
local function F(G)
return if table.find(d.ListBlue(), G)
then "Blue"
elseif table.find(d.ListRed(), G) then "Red"
elseif table.find(d.ListWhite(), G) then "White"
else nil
end
local function G(H)
return H == "Stump Field" and aj.IsMobReady"StumpSnail"
or H == "Coconut Field" and aj.IsMobReady"CoconutCrab"
or H == "Mountain Top Field" and ai.Mondo ~= nil
end
local function H(I)
local J = if I == "Blue"
then ae.rbc_best_blue_field
elseif I == "Red" then ae.rbc_best_red_field
else ae.rbc_best_white_field
local K= if I == "Blue"
then d.ListBlue()
elseif I == "Red" then d.ListRed()
else d.ListWhite()
local L = if ae.rbc_boosters then i.Strongest(K) else nil
if L and E(L) and not G(L) then
return L
elseif E(J) then
return J
end
for M = #K, 1, -1 do
if E(K[M]) and not G(K[M]) then
return K[M]
end
end
return nil
end
local I= {
["Golden Cogmower"] = "Gold Cogmower",
}
local function J(K)
local L = workspace:FindFirstChild(I[K] or K)
local M = if L and L:IsA"Model"then L.PrimaryPart else nil
return if M then d.Find(M.Position) else nil
end
local function K()
return {
available = E,
best = H,
monster = J,
color = F,
current = ag.FieldName,
}
end
local function L(M)
local N = k.Options
local O = f.ShouldRerollQuest(N, ae, M, k.MaxRerolls, F)
local P = f.ChooseQuest(N, ae, M.Round, E, F) or 1
f.Answered(os.clock())
if O then
ak.RoboBearReroll()
else
ak.RoboBearQuestSelect(P)
end
end
local function M(N, O)
if not aj.StatTools.HasEventBee(N, "Digital") then
return false
end
for P, Q in O.ActiveBees or {} do
for R in Q do
local S = aj.StatTools.GetBeeFile(N, P, R)
if S and S.Type == "Digital" then
return false
end
end
end
return true
end
local function N(O, P)
local Q, R = f.ChooseBee(k.Options, ae.rbc_preset, function(Q)
local R = aj.StatTools.GetBeeFile(O, Q[1], Q[2])
local S = if R then aj.BeeTypes:Get(R.Type) else nil
return R, if S then S.ColorType else nil
end, j(P.ActiveBees))
local S = P.RoundBeeRerolls or 0
local T = ae.rbc_reroll_bees
and not R
and k.Retries == 0
and S < ae.rbc_reroll_bees_max
and (O.Eggs.Cog or 0) >= f.RerollCost(S, P.Round)
and M(O, P)
f.Answered(os.clock())
if T then
ak.RoboBearReroll()
else
ak.RoboBearBeeSelect(Q or 1)
end
end
local function O(P, Q, R)
local S = P.Eggs.Cog or 0
local T = Q.RoundUpgradeRerolls or 0
local U
local V = false
if not R and k.Retries == 0 then
U = f.ChooseUpgrade(k.Options, Q, S, ae, aj.RBCUpgrades.GetUpgrades())
V = ae.rbc_reroll_upgrades
and k.Bought == true
and T < ae.rbc_reroll_upgrades_max
and S >= f.RerollCost(T, Q.Round)
end
f.Answered(os.clock())
if U then
k.Bought = true
ak.RoboBearUpgradeSelect(U)
elseif V then
ak.RoboBearReroll()
else
ak.RoboBearRoundStart()
end
end
local function P(Q)
local R = os.clock()
if not ae.rbc_buy_pass or R < w then
return false
end
local S = workspace.Toys:FindFirstChild"Robo Pass Dispenser"
local T = if S then S:FindFirstChild"Platform"else nil
local U = if S then S:FindFirstChild"CostAmount"else nil
if
not S
or not T
or not T:IsA"BasePart"
or not U
or not U:IsA"IntValue"
or (Q.Eggs.Ticket or 0) < U.Value
then
return false
end
B"Buying a Robo Pass"
if not b(T.Position, S.Name) then
z(5)
return true
end
local V, W = aj.Button("Toys", true, ah, S)
if V and W ~= "Red" then
aj.Button("Toys", nil, ah, S)
w = R + math.max(ae.rbc_pass_cooldown * 60, 5)
else
w = R + 60
end
z(3)
return true
end
local Q= {}
local function R(S)
local T = ah.CoreStats.Honey.Value
for U, V in { "Glitched", "Blue", "Red", "White" } do
local W = Q[V]
if
ae.rbc_buy_drives[V]
and (not W or os.clock() - W > 60)
and f.CanBuyDrive(V, S, T)
then
Q[V] = os.clock()
B(`Buying a {V} Drive`)
if b(c.DigitalBeeShop, "Digital Bee Shop") then
local X= {
Type = `Robo Bear {V} Drive`,
Category = "Bundle",
}
ak.ItemPackageEvent("Purchase", X)
end
z(1)
return true
end
end
return false
end
local S = 0
local function T(U)
if k.Attempts >= o then
k.Attempts = 0
A"Couldn't start a round. Talk to Robo Bear yourself to see what they say, trying again in 2 minutes"
z(120, true)
return true
end
local V = workspace.NPCs:FindFirstChild"Robo Bear"
local W = if V then V:FindFirstChild"Platform"else nil
if not V or not W or not W:IsA"BasePart"then
A"Robo Bear isn't in this server's map, looking again in 15 seconds"
z(15, true)
return true
end
B(U)
if not b(W.Position, "Robo Bear") then
if not ag.Context.Cancelled then
S += 1
end
if S >= o then
S = 0
A"Couldn't walk to Robo Bear, trying again in 1 minute. Standing next to them first can help"
z(60, true)
return true
end
z(1)
return false
end
S = 0
k.Starting = true
k.StartedAt = os.clock()
k.Attempts += 1
aj.Button("NPCs", nil, ah, V)
return false
end
local function U(V)
local W = string.lower(ae.rbc_preset)
for X, Y in { "mask", "tool" } do
local Z = af[`rbc_{W}_{Y}`]
local _ = af[`rbc_{Y}_min_round`]
if
af[`rbc_{Y}`] == true
and type(Z) == "string"
and type(_) == "number"
and V >= _
and not ag.Character:FindFirstChild(Z)
and not e(Z)
then
return false
end
end
return true
end
local function V(W)
for X, Y in ac.Fallback do
if Y.Name == "convert" then
return Y.FN(W, true) == true
end
end
return true
end
local function W(
X,
Y,
Z
)
local _ = ah.CoreStats
local al = _.Pollen.Value
local am, an, ao = f.ConvertLeft(Y, Z)
if am + an > 0 and al > 0 then
local ap = k.RoundStartedAt
local aq = if ap then os.clock() - ap else math.huge
local ar
if am > 0 then
ar = al >= am or al >= _.Capacity.Value * 0.98 or ao and aq > r
else
ar = ao and aq > s
end
if ar then
V(X)
return false
end
end
if ae.convert_honey or al < _.Capacity.Value * 0.98 then
return true
end
return V(X)
end
local al = 150
local am= {
Blue = "Blue Field Booster",
Red = "Red Field Booster",
White = "Field Booster",
}
local an = 0
local function ao(ap, aq, ar)
local X = k.RoundStartedAt
local Y = os.clock()
if
not ae.rbc_boosters
or ar < ae.rbc_boosters_round
or Y < an
or not X
or Y - X > al
then
return true
end
local Z = am[ae.rbc_preset]
local _ = workspace.Toys:FindFirstChild(Z)
local as = if _ then _:FindFirstChild"Platform"else nil
if not _ or not as or not as:IsA"BasePart"then
an = math.huge
return true
end
local at = g.GetCooldown(Z, _, aq)
if at > 0 then
an = Y + math.min(at, 60)
return true
end
if not g.DoToy(Z, { Instance = _, Position = as.Position }) and not ap.Cancelled then
an = os.clock() + 120
end
return false
end
local ap = 0
local function aq(ar, as)
local at = k.RoundStartedAt
local X = os.clock()
if
not ae.rbc_stacker
or as < ae.rbc_stacker_round
or X < ap
or not at
or X - at > al
then
return true
end
ap = X + 30
local Y, Z = h.Next()
local _ = if Y then workspace.Toys:FindFirstChild"Sticker Stack"else nil
local au = if _ then _:FindFirstChild"Platform"else nil
if not Y or not au or not au:IsA"BasePart"then
return true
end
B(`Activating the Sticker Stack with {Z}`)
if b(au.Position, "Sticker Stack") then
aj.Event.StickerStackActivate(Y)
ap = os.clock() + 60
elseif not ar.Cancelled then
ap = os.clock() + 120
end
return false
end
local ar = 3
local as = 0
local at = -math.huge
local function au(X, Y, Z)
if as ~= X or os.clock() - at >= ar then
as = X
at = os.clock()
B(Z)
ak.RoboBearRoundEnd(Y)
end
z(m)
return false
end
local function X(
Y,
Z,
_
)
local av = _.ActiveQuest
if not av or #av.Tasks == 0 then
return false
end
local aw = _.Round
if ae.rbc_quit_at_round and f.Completed(_, false) >= ae.rbc_disable_at_round_min then
return au(aw, true, "Quitting RBC")
end
local ax = k.RoundStartedAt
local ay = if ae.rbc_gold_cog
and aw <= ae.rbc_gold_cog_max
and ax
and os.clock() - ax < p
then J"Golden Cogmower"
else nil
local az = aj.QuestProgress(av.Tasks, Z)
if not ay and f.QuestDone(av, az) then
return au(aw, false, `Finishing RBC round {aw}`)
end
if
not U(aw)
or not ao(Y, Z, aw)
or not aq(Y, aw)
or not W(Y, av, az)
then
return false
end
local aA = ay or f.ChooseField(av, az, ae.rbc_preset, K())
if not aA then
A"No unlocked field works for this quest"
return false
end
if aA ~= ag.FieldName then
d.Set(aA, true, true)
end
if ae.rbc_mask and aw >= ae.rbc_mask_min_round then
Y.IgnoreMask = true
end
for aB, aC in av.Tasks do
local aD = az[aB]
if (aC.Type == "Collect Tokens" or aC.Type == "Make Honey") and not (aD and aD[1] >= 1) then
Y.Loot2 = true
break
end
end
if ae.rbc_goo_method == "Gumdrops" then
for aB, aC in av.Tasks do
local aD = az[aB]
if aC.Type == "Collect Goo" and not (aD and aD[1] >= 1) then
Y.Gumdrops = true
ac.EnabledTasks.materials = true
break
end
end
end
B(if ay then `RBC round {aw}: Golden Cogmower in {aA}` else `RBC round {aw}: {aA}`)
return "farm"
end
ac.Add("rbc", function(av)
local aw = aj.Cache()
local ax = f.Active(aw)
local ay = if ax and ax.RoundState ~= "Lost" then ax else nil
local az = os.clock()
if k.Phase then
u = 0
elseif k.Answer then
k.Answer = nil
u = math.min(u, az + m)
end
if az < u then
return v
end
if k.Phase == "end" then
if az - k.PhaseAt < l then
return false
end
f.ClearMenu()
B"RBC is over, claiming the rewards"
ak.RoboBearClaimRewards()
aj.CloseRBCPrompt()
z(3)
return false
end
local aA = k.Phase ~= nil or C()
local aB = ae.rbc_disable_at_round_min
local aC = ay ~= nil and not aA and f.Running(ay)
local aD = ay ~= nil and f.Completed(ay, aA) >= aB
if
aD
and not aC
and not k.Starting
and ae.rbc_disable_at_round
and not ae.rbc_quit_at_round
then
A(`Finished round {aB}, turned Auto RBC off`)
ad.Set("rbc_enabled", false)
return true
end
if aA then
if not k.Phase and not f.Recover(az) then
local Y = y or az
y = Y
local Z = if k.Sent then q * 6 else q
if az - Y > Z then
A"Pick this one yourself, Auto RBC continues from the next menu"
end
return false
end
y = nil
if not ay or az - k.PhaseAt < l then
return false
end
local Y = k.Phase
if Y == "quest" then
L(ay)
elseif Y == "bee" then
N(aw, ay)
elseif Y == "upgrade" then
O(aw, ay, aD)
end
return false
end
y = nil
if k.Starting then
if az - k.StartedAt < n then
return false
end
k.Starting = nil
end
if aj.IsPlayerFrozen() then
return false
end
if ay and aC then
return X(av, aw, ay)
end
if ay then
return if R(aw)
then false
else T(`RBC round {ay.Round} is over, starting the next one`)
end
if D() then
A"Keep or replace your amulet first, then Auto RBC starts the next challenge"
return true
end
if not table.find(aw.Quests.Completed, "Robo1") then
A(`{ah.Name} hasn't done the Repairing Robo Bear quest, it needs one of each drive`)
return true
end
if (aw.Eggs.RoboPass or 0) <= 0 then
if P(aw) then
return false
end
A(`{ah.Name} has no Robo Passes, Auto RBC starts once there is one`)
return true
end
return T"Starting RBC"
end)
local function av()
u, w, an = 0, 0, 0
x = nil
k.Starting = nil
k.Attempts = 0
S = 0
ac.Cancel("rbc", ae.rbc_enabled, ag.Task1, "Cancelled", true)
end
av()
ad.OnChange("rbc_enabled", av)
ad.OnChange("rbc_preset", function()
an = 0
end)
return nil
end a.dO=function()local ab=a.cache.dO if not ab then ab={c=aa()}a.cache.dO=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.m()
local ai = a.n()
local aj = a.dj()
local ak = a.bF()
.Run
local al = a.dJ()
local am = a.b()
.LocalPlayer
local an = "Robo Party Cake"
local ao = 15
local ap = 300
local aq = 0.5
local ar = 9
local as, at = 0, 0
local au= {}
local function av()	local aw = am.PlayerGui:FindFirstChild"ScreenGui"	local ax = if aw then aw:FindFirstChild"RoboPartyInfo"else nil
return ax ~= nil and ax:IsA"GuiObject"and ax.Visible
end
local function aw()
at = os.clock() + aq
table.clear(au)
local ax = af.Root.Position
for ay, az in workspace:GetChildren() do
if not az:IsA"Model"or not string.find(az.Name, "Party ", 1, true) then
continue
end
local aA = az.PrimaryPart
local aB = if aA then ai.Find(aA.Position) else nil
if aA and aB and not ae.roboparty_mobs_bl[az.Name] then
table.insert(au, {
Name = az.Name,
Field = aB,
Distance = (aA.Position - ax).Magnitude,
Part = aA,
})
end
end
end
local function ax()
local ay = workspace.Toys:FindFirstChild(an)
local az = if ay then ay:FindFirstChild"Platform"else nil
if not ay or not az or not az:IsA"BasePart"then
as = os.clock() + ap
return true
end
local aA = aj.GetCooldown(an, ay, ah.Cache())
if aA > 0 then
as = os.clock() + math.min(aA, ap)
return true
end
if not aj.DoToy(an, { Instance = ay, Position = az.Position }) and not ag.Cancelled then
as = os.clock() + ap
end
return false
end
ac.Add("roboparty", function(ay)
if not av() then
if not ae.roboparty_spawn or os.clock() < as then
return true
end
as = os.clock() + ao
return ax()
elseif not ae.roboparty then
return true
end
if os.clock() >= at then
aw()
end
local az = al.Choose(au , af.FieldName)
if not az then
return true
end
if af.FieldName ~= az then
ai.Set(az)
end
local aA = af.Console
aA.Status(true, `Robo Party: {#au} robots, fighting in {az}`)
ak(ay, {
Skip = true,
Stingers = ae.stingers and ae.stingers_wl["Robo Party"],
StarSaw = ae.starsaw and ae.starsaw_wl["Robo Party"],
})
local aB= {}
for aC, aD in au do
if aD.Field == az then
aB[aD.Part] = ar
end
end
ay.Avoid = aB
ay.IgnoreConvert = true
ay.IgnoreSprinklers = true
return "farm"
end)
local function ay()
as, at = 0, 0
local az = ae.roboparty or ae.roboparty_spawn
ac.Cancel("roboparty", az, af.Task1, "Cancelled", true)
end
ay()
for az, aA in { "roboparty", "roboparty_spawn", "roboparty_mobs_bl" } do
ad.OnChange(aA, ay)
end
return nil
end a.dP=function()local ab=a.cache.dP if not ab then ab={c=aa()}a.cache.dP=ab end return ab.c end end do local function aa()
local ab = a.b()
local ac = `atlas/_vicious_{ab.LocalPlayer.UserId}.txt`
local function ad()
return math.floor(workspace:GetServerTimeNow() / 86400)
end
local ae
if isfile(ac) then
local af, ag = pcall(readfile, ac)
if af then ae = tonumber(ag) end
end
local function af()
ae = ad()
local ag, ah = pcall(writefile, ac, tostring(ae))
if not ag then warn(`Atlas could not save the Vicious Bee kill: {ah}`) end
end
return {
Record = af,
Claimed = function()return ae == ad() end,
}
end a.dQ=function()local ab=a.cache.dQ if not ab then ab={c=aa()}a.cache.dQ=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.M().Items
local ah = a.aW()
local ai = a.dQ()
local aj = a.h()
local ak = a.m()
.Events
a.g()
local am
local an = 0
local ao
local ap = 0
local aq = setmetatable({} , { __mode = "k" })
aj.Add("viciousKills", ak.ServerMonsterEvent.OnClientEvent:Connect(function(ar)
if ar.Action ~= "Kill" or type(ar.MonsterType) ~= "string"
or not string.find(ar.MonsterType, "Vicious Bee", 1, true) then return end
if am and ae.Root and af.Find(ae.Root.Position) == am.field then
an = os.clock() + 6
end
ai.Record()
end))
local function ar(as, at)
if not as or not as.Parent or not as:IsA"BasePart"then return nil end
if (aq[as] or 0) > os.clock() then return nil end
local au = af.Find(as.Position)
if not au then return nil end
return { part = as, field = au, dormant = at }
end
local function as()
local at = ad.vicious_daily and ai.Claimed()
local au = ag.Vicious
if au then
if not au.Instance.Parent or au.Lvl < ad.vicious_min or au.Lvl > ad.vicious_max
or (ad.vicious_gifted and not au.Gifted)
or (at and not (au.Gifted and ad.vicious_ignore)) then return nil end
return ar(au.Root, false)
end
if at and not ad.vicious_ignore then return nil end
local av = workspace:FindFirstChild"Particles"
local aw = av and av:FindFirstChild"WTs"
return ar(aw and aw:FindFirstChild"WaitingThorn", true)
end
ab.Add("huntvicious", function(at)
local au = os.clock()
local av = am
if av and au < an and af.Find(ae.Root.Position) == av.field then
af.Set(av.field)
at.Loot = true
at.IgnoreFlower = true
at.IgnoreConvert = true
at.IgnoreSprinklers = true
at.IgnoreMats = true
return "farm"
end
an = 0
local aw = as()
am = aw
if not aw then
ao = nil
return true
end
if aw.dormant or af.Find(ae.Root.Position) ~= aw.field then
if ao ~= aw.part then
ao, ap = aw.part, au
elseif au - ap > 30 then
aq[aw.part] = au + 45
ao, am = nil, nil
return true
end
else
ao = nil
end
af.Set(aw.field)
local ax = ae.Console
ax.Status(true, if aw.dormant then "Waking" else "Fighting",
"Vicious Bee in", aw.field)
at.IgnoreConvert = true
at.IgnoreSprinklers = true
at.IgnoreMats = true
at.IgnoreMask = true
at.Origin = aw.part.Position
at.Range = if aw.dormant then 10 else 30
if aw.dormant and af.Find(ae.Root.Position) == aw.field then
ah.FarmParticle(aw.part.Position, 4)
return false
end
return "farm"
end)
local function at()
if not ad.vicious then
am, ao, an = nil, nil, 0
end
ab.Cancel("huntvicious", ad.vicious, ae.Task1, "Cancelled", true)
end
ac.Subscribe("vicious", at)
at()
return nil
end a.dR=function()local ab=a.cache.dR if not ab then ab={c=aa()}a.cache.dR=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j().State
local ae = a.i()
local af = ae.Context
local ag = a.M().Items
local ah = ag.Sprout
local ai = a.b()
local aj = ai.Lighting
local ak = ai.RunService
local al = ai.LocalPlayer
local am = ai.WaitWhile
local an = a.m()
local ao = an.IsMobReady
local ap = an.Cache
local aq = a.n()
local ar = aq.Find
local as = aq.Set
local at = a.aW()
local au = a.aO().Pathfind
local av = a.aZ().Farm
local aw = a.j()
local ax = 0
local ay
local az
local function aA()
local aB = aw.GetUpdateEvent"sprouts_left"
if aB then
aB(`Amount Left: {ax}`)
end
end
aw.OnChange("sprouts_amount", function(aB)
if type(aB) == "number" and aB >= 0 and aB % 1 == 0 then
ax = aB
aA()
if aB > 0 and ad.sprouts_plant then
ac.EnabledTasks.sprouts = true
end
end
end)
local function aB()
local aC = 0
for aD in ah do
aC += 1
end
return aC
end
local function aC(aD)
for b, c in ah do
if c.Field == aD then
return true
end
end
return false
end
local function aD(b, c, d)
as(c.Field, true)
while b.Parent and ak.Heartbeat:Wait() and not af.Cancelled do
av()
end
if af.Cancelled then
return false
end
ag.SproutLooting = true
af.Priority = 0
local e = os.clock()
local f, g
local h= {
Loot = true,
}
while not af.Cancelled and os.clock() - e < 20 and ak.Heartbeat:Wait() do
if ae.Humanoid.Health == 0 then
af.Cancelled = nil
al.CharacterAdded:Wait()
task.wait(1)
continue
end
if not d or ad.sprouts_collect then
if av(h) then
f = os.clock()
end
if f and os.clock() - f > 1.5 then
break
end
end
if g then
for i, j in ah do
if j.Field == c.Field then
ag.SproutLooting = nil
ay = i
az = j
local k = ae.Console
k.Status(nil, "Farming", j.RarityName, "Sprout in", j.Field)
return aD(i, j, true)
end
end
end
if
ad.sprouts_plant
and ad.field == c.Field
and ax > 0
and (c.Field ~= "Stump Field" or not ao"StumpSnail")
and (c.Field ~= "Coconut Field" or not ao"CoconutCrab")
and (c.Field ~= "Mountain Top Field" or not ag.Mondo)
and (not ad.sprouts_plant_day and not ad.sprouts_plant_night or ad.sprouts_plant_night and (aj.ClockTime >= 19 or aj.ClockTime <= 5) or ad.sprouts_plant_day and aj.ClockTime < 19 and aj.ClockTime > 5)
and not aC(c.Field)
then
local i = ap()
local j = i.PlayerActiveTimes["Magic Bean"]
local k = i.Eggs.MagicBean
if k and k > 0 and (not j or workspace:GetServerTimeNow() - j > 5) then
ax -= 1
aA()
an.Event.PlayerActivesCommand{
Name = "Magic Bean",
}
local l = ae.Console
l.Log("Planting sprout in", c.Field)
e = os.clock()
f = nil
g = true
end
end
end
ag.SproutLooting = nil
return true
end
local function b()
local c = ap()
local d = c.Eggs.MagicBean
local e = aB()
if d and d > 0 then
local f = ae.Console
f.Status(nil, "Planting sprout in", ad.field)
as(ad.field)
if ar(ae.Root.Position) ~= ad.field then
if not at.GummyLeave() then
return false
end
if not au(ae.FieldPosition, ad.field) then
return false
end
end
local g = c.PlayerActiveTimes["Magic Bean"]
if g and workspace:GetServerTimeNow() - g < 5 then
am(function()
return not af.Cancelled and aB() <= e
end, 5)
if af.Cancelled then
return false
end
if aB() > e then
return true
end
end
ax -= 1
aA()
an.Event.PlayerActivesCommand{
Name = "Magic Bean",
}
am(function()
return not af.Cancelled and aB() <= e
end, 5)
if af.Cancelled then
return false
end
if aB() > e then
return true
end
end
return true
end
ac.Add("sprouts", function(c)
if not next(ah) and not (ad.sprouts_plant and ax > 0) then
ac.EnabledTasks.sprouts = nil
return true
end
if ay and (not ay.Parent or not ag.SproutCurrentRarity) then
ay = nil
az = nil
ag.SproutCurrentRarity = nil
end
local d = ay ~= nil
if not d then
local e
local f, g
local h = ae.Root.Position
for i, j in ah do
local k = j.Field
local l = j.Rarity
if
(
k == ad.field
or ad.sprouts_enabled and not ad.sprouts_rarity_bl[j.RarityName]
)
and not (
k ~= ad.field and ad.sprouts_fields_bl[k]
or k == "Stump Field" and ao"StumpSnail"
or k == "Coconut Field" and ao"CoconutCrab"
or k == "Mountain Top Field" and ag.Mondo
)
then
local m = j.Pos
local n = m.X - h.X
local o = m.Z - h.Z
local p = n * n + o * o
if
not f
or not g
or l > f.Rarity
or l == f.Rarity and p < g
then
e = i
f = j
g = p
end
end
end
if e and f then
ay = e
az = f
ag.SproutCurrentRarity = f.Rarity
end
end
local e = ay
local f = az
if not e or not f then
if
ad.sprouts_plant
and ax > 0
and (ad.field ~= "Stump Field" or not ao"StumpSnail")
and (ad.field ~= "Coconut Field" or not ao"CoconutCrab")
and (ad.field ~= "Mountain Top Field" or not ag.Mondo)
and (
not ad.sprouts_plant_day and not ad.sprouts_plant_night
or ad.sprouts_plant_night and (aj.ClockTime >= 19 or aj.ClockTime <= 5)
or ad.sprouts_plant_day and aj.ClockTime < 19 and aj.ClockTime > 5
)
then
return b()
end
return true
end
if not d then
local g = ae.Console
g.Status(nil, "Farming", f.RarityName, "Sprout in", f.Field)
end
return aD(e, f)
end)
return nil
end a.dS=function()local ab=a.cache.dS if not ab then ab={c=aa()}a.cache.dS=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.j().State
local ae = a.h()
local af = a.n().Find
local ag = a.t()
local ah = ag.EnabledTasks
local ai = a.M().Items
local aj = ai.Puffshroom
local ak= {
PuffballMushroomModelCommon = 1,
PuffballMushroomModelRare = 2,
PuffballMushroomModelEpic = 3,
PuffballMushroomModelLegendary = 4,
PuffballMushroomModelMythic = 5,
}
local al= {
"Common",
"Rare",
"Epic",
"Legendary",
"Mythic",
}
local am= {
Rare = 2,
Epic = 3,
Legendary = 4,
Mythic = 5,
}
local function an(ao)
local ap = ao:FindFirstChild"Puffball Top"
local aq = if ap then ap:FindFirstChild"Attachment"else nil
return if aq then aq:FindFirstChild"Gui"else nil
end
local function ao(ap)
local aq = an(ap) or ap
local ar = 1
local as
for at, au in aq:GetDescendants() do
if not au:IsA"TextLabel"then
continue
end
local av = au.Text
local aw = string.match(av, "Lvl%s*(%d+)")
if aw then
ar = tonumber(aw) or ar
end
local ax = string.match(av, "^%d+:%d+$")
or string.match(av, "^%d+s$")
or string.find(au.Name, "Time", 1, true)
if not as and ax then
as = au
end
end
return ar, as
end
local function ap(aq)
local ar = ab.Task1
if not ar then
return false
end
local as = ag.Priorities.puffshrooms
if ar.Name ~= "puffshrooms" then
return as ~= nil and as < ar.Priority
end
local at = ai.PuffshroomCurrentPrio
local au = am[ad.puffs_hunt_rarity] or 3
return at ~= nil and aq >= au and 4 + aq > at
end
local function aq(ar)
local as = ak[ar.Name]
if not as then
return
end
local at = ar:WaitForChild("Puffball Stem", 2)
if not at or not at:IsA"BasePart"or not ar.Parent or not ab.Active then
return
end
local au = at.Position
local av = af(au)
if not av then
return
end
local aw, ax = ao(ar)
if not ax then
task.wait()
if not ar.Parent or not ab.Active then
return
end
aw, ax = ao(ar)
end
aj[ar] = {
Pos = au,
Field = av,
Rarity = as,
RarityName = al[as],
Level = aw,
TimeLabel = ax,
}
ah.puffshrooms = true
if ap(as) then
ai.PuffshroomCurrentPrio = nil
ac.Cancelled = true
end
end
local function ar(as)
aj[as] = nil
end
return function()
local as = ad.puffs_enabled or ad.quest_enabled and ad.quest_puffs
if as and not ae.Get"puffs1"then
local at = workspace:FindFirstChild"Happenings"
local au = if at then at:FindFirstChild"Puffshrooms"else nil
if au then
ae.Add("puffs1", au.ChildAdded:Connect(aq))
ae.Add("puffs2", au.ChildRemoved:Connect(ar))
for av, aw in au:GetChildren() do
task.spawn(aq, aw)
end
end
elseif not as then
table.clear(aj)
ah.puffshrooms = nil
ai.PuffshroomCurrentPrio = nil
ae.Disconnect"puffs1"
ae.Disconnect"puffs2"
end
local at = ab.Task1
ag.Cancel("puffshrooms", ah.puffshrooms, at, "Cancelled")
if not as and at and at.Name == "puffshrooms" then
ac.Cancelled = true
end
end
end a.dT=function()local ab=a.cache.dT if not ab then ab={c=aa()}a.cache.dT=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.M().Items
local ai = ah.Puffshroom
local aj = a.dT()
local ak = a.aS()
.State
local al = a.b()
.RunService
local am = a.m()
local an = am.GetBuffTile
local ao = am.IsMobReady
local ap = a.n()local aq = ap.Find
local ar = ap.Set
local as = a.aZ().Farm
local at= {
Common = 1,
Rare = 2,
Epic = 3,
}
local au= {
Rare = 2,
Epic = 3,
Legendary = 4,
Mythic = 5,
}
local av= {
Blue = ap.ListBlue,
Red = ap.ListRed,
White = ap.ListWhite,
}
local aw = 300
local ax = 120
local ay = 5
local az = 24
local aA= {}
local aB= {}
local aC= {}
local aD = 0
local b = 0
local function c()
table.clear(aB)
local d = ae.puffs_field_prio
local e = av[d]
if e then
for f, g in e() do
aB[g] = true
end
elseif d == "Custom" then
for f in ae.puffs_priority_fields do
aB[f] = true
end
end
end
local function d()
table.clear(aC)
if not ae.quest_enabled or not ae.quest_puffs then
return
end
for e, f in ak.Puffshrooms do
if f.Field then
aC[f.Field] = true
end
end
end
local function e(f)	if not f or not f.Parent then
return nil
end
local g = f.Text
local h, i = string.match(g, "(%d+):(%d+)")
if h and i then
return (tonumber(h) or 0) * 60 + (tonumber(i) or 0)
end
local j = string.match(g, "(%d+)s")
if j then
return tonumber(j)
end
return nil
end
local function f(g)
return g == "Stump Field" and ao"StumpSnail"
or g == "Coconut Field" and ao"CoconutCrab"
or g == "Mountain Top Field" and ah.Mondo ~= nil
end
local function g()
if not ae.puffs_maintain then
return false
end
local h = an"Puffshroom Blessing"
if not h then
return true
end
local i = workspace:GetServerTimeNow() - h.TimerStart
return h.TimerDur - i < aw
end
local function h(i, j, k)
local l = i.Field
local m = aC[l] == true
if f(l) then
return false
end
if k then
if not m then
return false
end
elseif not m and ae.puffs_fields_bl[l] then
return false
end
if i.Level < ae.puffs_min_lvl or i.Level > ae.puffs_max_lvl then
return false
end
if not m and i.Rarity < j then
return false
end
local n = e(i.TimeLabel)
if n and n < ae.puffs_min_time then
return false
end
return true
end
local function i(
j,
k,
l,
m,
n,
o,
p,
q,
r,
s
)
if j ~= o then
return j > o
end
if k ~= p then
return k > p
end
if l ~= q then
return l > q
end
if ae.puffs_high_lvl_priority and m ~= r then
return m > r
end
return n < s
end
local function j()
if aD > 0 and os.clock() - b > ax then
aD = 0
end
d()
table.clear(aA)
local k = at[ae.puffs_min_rarity] or 1
local l = not ae.puffs_enabled
for m, n in ai do
if h(n, k, l) then
local o = n.Field
aA[o] = (aA[o] or 0) + 1
end
end
local m = af.Root.Position
local n = aq(m)
local o = g()
local p = au[ae.puffs_hunt_rarity] or 3
local q = ae.puffs_hunt_after
local r
local s
local t = -1
local u = 0
local v = 0
local w = 0
local x = 0
for y, z in ai do
if not h(z, k, l) then
continue
end
local A = z.Field
local B = z.Rarity
local C = z.Level
local D = z.Pos
local E = D.X - m.X
local F = D.Z - m.Z
local G = E * E + F * F
if o then
local H = if A == n then 1 else 0
local I = not s
or H > t
or H == t and (C < w or C == w and G < x)
if I then
r = y
s = z
t = H
w = C
x = G
end
continue
end
local H = B >= p or q > 0 and aD >= q and B >= 2
local I = aB[A] == true or aC[A] == true
local J = if H
then 4 + B
elseif I and A == n then 3
elseif I then 2
elseif A == n then 1
else 0
local K = aA[A] or 1
if
not s
or i(
J,
K,
B,
C,
G,
t,
u,
v,
w,
x
)
then
r = y
s = z
t = J
u = K
v = B
w = C
x = G
end
end
return r, s, t
end
local function k(l, m)
ar(m.Field, true)
local n = af.Console
n.Status(true, `Farming Lvl {m.Level} {m.RarityName} Puffshroom in {m.Field}`)
local o= {
Origin = m.Pos,
Range = az,
}
while l.Parent and al.Heartbeat:Wait() and not ag.Cancelled do
as(o)
end
if ag.Cancelled then
return false
end
aD += 1
b = os.clock()
local p= {
Loot = true,
Origin = m.Pos,
Range = az,
}
local q = os.clock()
local r
while not ag.Cancelled and os.clock() - q < ay and al.Heartbeat:Wait() do
if as(p) then
r = os.clock()
end
if r and os.clock() - r > 1.5 then
break
end
end
return not ag.Cancelled
end
ac.Add("puffshrooms", function()
if not next(ai) then
ac.EnabledTasks.puffshrooms = nil
ah.PuffshroomCurrentPrio = nil
return true
end
local l, m, n = j()
if not l or not m then
ah.PuffshroomCurrentPrio = nil
return true
end
ah.PuffshroomCurrentPrio = n
local o = k(l, m)
ah.PuffshroomCurrentPrio = nil
return o
end)
ad.OnChange("puffs_enabled", aj)
ad.OnChange("quest_puffs", aj)
ad.Subscribe("quest_enabled", aj)
ad.OnChange("puffs_field_prio", c)
ad.OnChange("puffs_priority_fields", c)
c()
aj()
return nil
end a.dU=function()local ab=a.cache.dU if not ab then ab={c=aa()}a.cache.dU=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.M().Items
local af = a.m()
.GetBuffInfo
ab.Add("interrupt", function(ag)
local ah = ac.FarmingField
local ai = ac.Root
if not ah or (ai.Position - ah.Position).Magnitude > 200 then
return true
end
if
ad.scorching and (ae.Scorching and ae.Scorching >= 26 or af"Scorching Star Aura")
or ad.pop_star and af"Pop Star Aura"		or ad.gummy_star and af"Gummy Star Aura"
then
ag.Passive = true
return true
end
return true
end)
ab.EnabledTasks.interrupt = ad.scorching or ad.pop_star or ad.gummy_star or nil
return nil
end a.dV=function()local ab=a.cache.dV if not ab then ab={c=aa()}a.cache.dV=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.b()
.RunService
local ae = a.aP()
local af = 3
local ag = 3
local ah = 0.7
return function(ai, aj)
local ak, al = ab.FieldPosition, ab.FieldSize
local am = ab.Root
if not ak or not al or ae.Closest(am.Position, am.Position, ai.Position) >= aj then
return true
end
local an = os.clock()
local ao = false
local ap
while ai.Parent and os.clock() - an < af and ab.Humanoid.Health > 0 and not ac.Cancelled do
local aq = am.Position
if ae.Closest(aq, aq, ai.Position) >= aj + ag then
break
end
local ar = ai.Position + ai.AssemblyLinearVelocity * ah
local as = ap
if not as or not ae.Good(aq, as, ar, aj) then
as = ae.Escape(aq, ar, ak, al, aj + ag)
ap = as
end
local at = Vector3.new(as.X - aq.X, 0, as.Z - aq.Z)
if at.Magnitude < 2 then
break
end
ao = true
ab.Humanoid:Move(at.Unit, false)
ad.PreRender:Wait()
end
return not ao
end
end a.dW=function()local ab=a.cache.dW if not ab then ab={c=aa()}a.cache.dW=ab end return ab.c end end do local function aa()
local ab = a.b()
.LocalPlayer.UserId
local ac = `atlas/_windy_{ab}.txt`
local function ad()	return math.floor(workspace:GetServerTimeNow() / 86400)
end
local ae, af = 0, 0
if isfile(ac) then
local ag, ah = pcall(readfile, ac)
if ag then
local ai, aj = string.match(ah, "^(%d+) (%d+)$")
ae, af = tonumber(ai) or 0, tonumber(aj) or 0
end
end
local function ag()
return if ae == ad() then af else 0
end
local function ah()
af = ag() + 1
ae = ad()
pcall(writefile, ac, `{ae} {af}`)
end
return { Count = ag, Record = ah }
end a.dX=function()local ab=a.cache.dX if not ab then ab={c=aa()}a.cache.dX=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = a.n()
local ah = a.M().Items
local ai = a.h()
local aj = a.m()
.Events
local ak = a.dW()
local al = a.dX()
local am = a.b()
.LocalPlayer
local an = 14
local ao = 45
local ap = 2
local aq = 1800
local ar = 8
local as
local at = 0
local au
local av = 0
local aw = 0
ai.Add(
"windyKills",
aj.ServerMonsterEvent.OnClientEvent:Connect(function(ax)
if ax.Action ~= "Kill" or type(ax.MonsterType) ~= "string" then
return
elseif not string.find(ax.MonsterType, "Windy Bee", 1, true) or not au then
return
end
as = au
at = os.clock() + ar
av = 0
al.Record()
end)
)
ai.Add(
"windyDeaths",
am.CharacterAdded:Connect(function()
if not au then
return
end
au = nil
av += 1
if av >= ap then
av = 0
aw = os.clock() + aq
local ax = af.Console
ax.Warn"Died to Windy Bee twice, leaving it alone for 30 minutes"
end
end)
)
local function ax()
for ay in ah.WindyMob do
local az = tonumber(string.match(ay.Name, "Lvl (%d+)")) or 1
if not ay.Parent or az < ae.windy_min or az > ae.windy_max then
continue
end
local aA = ay:FindFirstChild"HumanoidRootPart"
local aB = if aA and aA:IsA"BasePart"then ag.Find(aA.Position) else nil
if aA and aA:IsA"BasePart"and aB and ag.FieldNames[aB] then
return { Root = aA, Field = aB }
end
end
return nil
end
ac.Add("huntwindy", function(ay)
local az = os.clock()
ay.IgnoreConvert = true
ay.IgnoreSprinklers = true
ay.IgnoreMats = true
local aA = as
if aA and az < at then
if af.FieldName ~= aA then
ag.Set(aA)
end
ay.Loot = true
ay.IgnoreFlower = true
return "farm"
end
as = nil
local aB = if az >= aw and al.Count() < ae.windy_max_kills then ax() else nil
if not aB then
au = nil
ay.IgnoreConvert = nil
ay.IgnoreSprinklers = nil
ay.IgnoreMats = nil
return true
end
au = aB.Field
if af.FieldName ~= aB.Field then
ag.Set(aB.Field)
end
local aC = af.Console
aC.Status(true, "Fighting Windy Bee in", aB.Field)
if ag.Find(af.Root.Position) == aB.Field and not ak(aB.Root, an) then
return false
end
ay.Avoid = { [aB.Root] = an }
ay.Origin = aB.Root.Position
ay.Range = ao
return "farm"
end)
local function ay()
aw, av = 0, 0
ac.Cancel("huntwindy", ae.windy, af.Task1, "Cancelled", true)
end
ay()
ad.Subscribe("windy", ay)
return nil
end a.dY=function()local ab=a.cache.dY if not ab then ab={c=aa()}a.cache.dY=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().Values
local ad = a.ap()
local ae = ad.State
local af = a.a_()
local ag = a.a1()
local ah = 5
local ai
local function aj(ak, al)
local am = ac[`planters_cycles_cycle{ak}_planter{al}`]
return if type(am) == "string" and am ~= "None" then am else nil
end
local function ak(al)
for am = 1, 3 do
if aj(al, am) then
return true
end
end
return false
end
local function al(am)
local an = am
for ao = 1, ah do
an = an % ah + 1
if ak(an) then
return an
end
end
return nil
end
local function am(an, ao)
local ap = af.GetConfig(`planters_cycles_cycle{an}_`)
if ap.AfterTime and os.time() - (ae.CycleStarted or 0) > ap.Hours * 3600 then
return true
elseif not ap.AtPercentage then
return false
end
for aq, ar in ao do
if ar.GrowthPercent * 100 < ap.Percentage then
return false
end
end
return true
end
local function an()
if not al(0) then
return "You must select at least one planter"
end
for ao = 1, ah do
local ap = af.GetConfig(`planters_cycles_cycle{ao}_`)
if ak(ao) and not ap.AtPercentage and not ap.AfterTime then
return `You must select a harvest condition for cycle {ao}`
end
end
return nil
end
local function ao(ap)
local aq = ae.Cycle
local ar = if aq and ak(aq) then aq else nil
local as = not ar or am(ar, ap)
ai = if as then al(aq or 0) else ar
local at = ar or ai
if not as or not at then
return false
end
local au = af.GetConfig(`planters_cycles_cycle{at}_`)
for av, aw in ap do
if
af.CanHarvest(aw, au)
and af.IsGrown(aw, au)
and af.Harvest(aw)
then
return true
end
end
return false
end
local function ap()
local aq = ai
if not aq then
return true
end
for ar = 1, 3 do
if not ag.CanPlant() then
break
end
local as = aj(aq, ar)
local at = ac[`planters_cycles_cycle{aq}_field{ar}`]
if not as or type(at) ~= "string" then
continue
end
local au, av = ad.FindSpecific(as, at)
if not au or not av then
continue
end
if not ag.Plant(au, av, `Cycle {aq}`) then
return false
end
ae.Cycle = aq
ae.CycleStarted = os.time()
ad.SaveState()
end
return true
end
return {
Check = an,
Harvest = ao,
Plant = ap,
}
end a.dZ=function()local ab=a.cache.dZ if not ab then ab={c=aa()}a.cache.dZ=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().Values
local ad = a.i()
local ae = a.n()
local af = a.ap()
local ag = af.State
local ah = a.a_()
local ai = a.a1()
local function aj()
local ak, al = false, false
for am = 1, 3 do
local an = `planters_manual_planter{am}_`
al = al or ac[an .. "plant"] == true
if ac[an .. "harvest"] then
local ao = ah.GetConfig(an)
if not ao.AtPercentage and not ao.AfterTime then
return `You must select a harvest condition for planter {am}`
end
ak = true
end
end
if not ak then
return "You must enable at least one planter to harvest"
elseif not al then
return "You must enable at least one planter to plant"
end
return nil
end
local function ak(al)
for am, an in al do
local ao = ah.GetName(an)
for ap = 1, 3 do
local aq = `planters_manual_planter{ap}_`
if not ac[aq .. "harvest"] or ac[aq .. "planter"] ~= ao then
continue
end
local ar = ah.GetConfig(aq)
if
ah.CanHarvest(an, ar)
and ah.IsGrown(an, ar)
and ah.Harvest(an)
then
return true
end
end
end
return false
end
local function al()
local am= {}
for an = 1, 3 do
local ao = `planters_manual_planter{an}_`
local ap = ac[ao .. "planter"]
if not ac[ao .. "plant"] or type(ap) ~= "string" then
continue
end
local aq= {}
for ar = 1, 4 do
local as = ac[`{ao}field{ar}`]
if type(as) == "string" and as ~= "None" then
table.insert(aq, as)
end
end
local ar = ag.LastFields[ap]
local as = if ar then table.find(aq, ar) else nil
local at = aq[(as or 0) + 1] or aq[1]
if not at then continue end
local au, av = af.FindSpecific(ap, at)
if au and av then
table.insert(am, { Type = au, Field = av })
end
end
local an = ae.Find(ad.Root.Position)
for ao, ap in am do
if ap.Field == an then
table.insert(am, 1, table.remove(am, ao))
break
end
end
for ao, ap in am do
if not ai.CanPlant() then
break
elseif af.IsFree(ap.Type, ap.Field) and not ai.Plant(ap.Type, ap.Field) then
return false
end
end
return true
end
return {
Check = aj,
Harvest = ak,
Plant = al,
}
end a.d_=function()local ab=a.cache.d_ if not ab then ab={c=aa()}a.cache.d_=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.i()
local ae = ad.Context
local af = a.j()
local ag = af.State
local ah = a.m()
.GetPlanters
local ai = a.ap()
.RetryAt
local aj = a.aS()
local ak = a.a3()
local al = a.q()
local am = a.bo()
local an= {
Nectar = a.c0()
,
Cycles = a.dZ(),
Manual = a.d_(),
}
local ao = 1
local ap = 0
local function aq(ar, as, at)
af.Set(ar, false)
local au = ad.Notify	au(as, at)
end
ac.Add("planters", function()
if os.clock() < ap then
return true
end
local ar = if ag.planters_enabled then an[ag.planters_method] else nil
local as = ag.quest_enabled and ag.quest_planters
local at = if ar then ar.Check() else nil
if at then
aq("planters_enabled", "Auto Planters", at)
return false
end
if as and not next(ag.quest_allowed_planters) then
aq("quest_planters", "Auto Quest Planters", "You must select at least one planter")
return false
end
local au= {}
if as then
aj.Refresh()
au = aj.State.Planters
end
if ak.Harvest(au) then
return false
end
if ar then
local av= {}
for aw, ax in ah() do
if not ak.IsForQuests(ax, au) then
table.insert(av, ax)
end
end
local aw = ad.Root.Position
table.sort(av, function(ax, ay)
return (ax.Pos - aw).Magnitude < (ay.Pos - aw).Magnitude
end)
if ar.Harvest(av) then
return false
end
end
if not ak.Plant(au) or ar and not ar.Plant() or ae.Cancelled then
return false
end
ap = os.clock() + ao
return true
end, nil, { "Passive" })
local function ar()
ap = 0
table.clear(ai)
local as = ag.planters_enabled
local at = ag.planters_method
local au = at == "Nectar" and ag.planters_nectar_farm_field
or at == "Manual" and ag.planters_manual_farm_field
local av = ad.Task1
ac.Cancel("planters", as or ag.quest_planters, av, "Cancelled", true)
ac.Cancel("planter_field", as and au, av, "Cancelled", true)
end
af.OnChange("quest_planters", ar)
af.OnChange("quest_allowed_planters", ar)
for as in af.Defaults do
if
as == "planters_enabled"
or as == "planters_method"
or as:find"planters_manual_"
or as:find"planters_cycles_"
or as:find"planters_nectar_"
then
af.OnChange(as, ar)
end
end
af.OnChange("planters_nectar_preset", function(as, at, au)
if not au then
local av = if type(as) == "string" then am[as] else nil
if av then
for aw, ax in av do
local ay = `planters_nectar_{string.lower(ax.Name)}`
af.Set(ay, true, true)
af.Set(ay .. "_p", aw, true)
af.Set(ay .. "_min", ax.Minimum, true)
end
end
end
ar()
end)
local function as(at, au, av)
if not av then
af.Set("planters_nectar_preset", "Custom", true)
end
ar()
end
for at, au in al do
local av = `planters_nectar_{string.lower(au)}`
af.OnChange(av, as)
af.OnChange(av .. "_p", as)
af.OnChange(av .. "_min", as)
end
ar()
return nil
end a.d0=function()local ab=a.cache.d0 if not ab then ab={c=aa()}a.cache.d0=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.i()
local ae = ad.Context
local af = a.j()
local ag = af.State
local ah = a.b()
local ai = ah.LocalPlayer
local aj = ah.WaitWhile
local ak = a.m()
local al = a.aW().Move
local am = a.aV()
.Dialog
local an = 1
local ao = 60
local ap = 0
local aq= {}
local ar= {
["Panda Bear"] = { Bees = 5 },
["Science Bear"] = { Bees = 10 },
["Dapper Bear"] = { Bees = 10, Gate = "Dapper Shop" },
["Polar Bear"] = { Bees = 15 },
["Honey Bee"] = { Bees = 15 },
["Riley Bee"] = { Bees = 15, Gate = "Red HQ" },
["Bucko Bee"] = { Gate = "Blue HQ" },
Onett = { Bees = 30 },
["Spirit Bear"] = { Bees = 35 },
}
local as= {
["Bee Bear"] = true,
["Black Bear"] = true,
["Brown Bear"] = true,
["Bucko Bee"] = true,
["Dapper Bear"] = true,
["Honey Bee"] = true,
["Mother Bear"] = true,
Onett = true,
["Panda Bear"] = true,
["Polar Bear"] = true,
["Riley Bee"] = true,
["Science Bear"] = true,
["Spirit Bear"] = true,
}
local function at(au, av)	local aw = ar[au]
if not aw then
return true
end
if aw.Bees and ad.Bees < aw.Bees then
return false
end
return not aw.Gate or ak.IsGateOpen(aw.Gate, av)
end
local function au(av)
if av ~= "Bee Bear" then
return ak.NPCData[av ]
end
for aw, ax in ak.NPCData do
if ax.DisplayName == "Bee Bear" and ax.Model then
return ax
end
end
return nil
end
local function av(aw)
local ax = ak.QuestData[aw]
local ay = if ax then ax.DisplayName else nil
return if type(ay) == "string" then ay else aw
end
local function aw(ax, ay)
local az, aA = ak.GetNextEventPhase(ax.Name, ay)
local aB = if az then ax.Events[az] else nil
if aB and (aA == "Start" or aA == "Finish") then
if aB.Type == "Single Quest" then
return aA, av(aB.Quest)
elseif aB.Type == "Repeat Quest" then
return aA, nil
end
end
local aC, aD = ak.ResolveOverrideEvent(ax.Name)
if aC and aC.Type == "Single Quest" and (aD == "Start" or aD == "Finish") then
return aD, av(aC.Quest)
end
return nil, nil
end
local function ax(ay, az, aA, aB)
local aC = az.Model
local aD = if aC then aC:FindFirstChild"Platform"else nil
if not aC or not aD or not aD:IsA"BasePart"then
return false
end
local b = ad.Console
b.Status(nil, if aA == "Start" then "Starting" else "Claiming", aB or "quest", "from", ay)
if not al(aD.Position, ay) then
return false
end
ak.Button("NPCs", nil, ai, aC)
aj(function()
return not ae.Cancelled and not am.Visible
end, 4)
if ae.Cancelled then
return false
end
if not am.Visible then
b.Error("Failed to open", ay, "dialog")
return false
end
task.wait(0.2)
return true
end
ac.Add("claim_quests", function(ay)
if os.clock() < ap then
return true
end
local az = ak.Cache()
local aA = ad.Root.Position
local aB
local aC = math.huge
for aD in if ag.quest_claim_all then as else ag.quest_claim do
if os.clock() < (aq[aD] or 0) or not at(aD, az) then
continue
end
local b = au(aD)
local c = if b and b.Model then b.Model:FindFirstChild"Platform"else nil
if not b or not c or not c:IsA"BasePart"then
continue
end
local d = (c.Position - aA).Magnitude
if d >= aC then
continue
end
local e, f = aw(b, az)
if e then
aB = { Name = aD, NPC = b, Phase = e, Title = f }
aC = d
end
end
if aB then
if not ax(aB.Name, aB.NPC, aB.Phase, aB.Title) and not ae.Cancelled then
aq[aB.Name] = os.clock() + ao
end
return false
end
ap = os.clock() + an
return true
end, nil, { "Passive" })
local function ay()
table.clear(aq)
ap = 0
ac.Cancel(
"claim_quests",
ag.quest_claim_all or next(ag.quest_claim) ~= nil,
ad.Task1,
"Cancelled",
true
)
end
ay()
af.OnChange("quest_claim", ay)
af.OnChange("quest_claim_all", ay)
return nil
end a.d1=function()local ab=a.cache.d1 if not ab then ab={c=aa()}a.cache.d1=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.j().State
local ad = ab.Context
local ae = a.b()
local af = ae.RunService
local ag = ae.LocalPlayer
local ah = a.M().Items
local ai = a.n()
local aj = a.aZ().Farm
local ak = { "Token", "BuffToken", "TreatToken", "PriorityToken", "PriorityTokenLoot", "TokenLink" }
local function al(am)
local an = (ah.Field )[am]
if an then
for ao, ap in ak do
if an[ap] and next(an[ap]) ~= nil then
return true
end
end
end
return false
end
return function(am, an, ao)
ai.Set(am)
local ap = os.clock()
local aq = ap
while os.clock() - ap < an and af.Heartbeat:Wait() do
if not ab.Active or not ac.autofarm or ad.Cancelled and ab.Humanoid.Health > 0 then
return false
end
if ab.Humanoid.Health == 0 then
ag.CharacterAdded:Wait()
task.wait(1)
return false
end
aj{
Loot = true,
Loot2 = true,
IgnorePrio = true,
IgnoreFlower = true,
IgnoreConvert = true,
IgnoreSprinklers = true,
IgnoreMats = true,
}
if ad.Cancelled and ab.Humanoid.Health > 0 then
return false
end
if al(am) then
aq = os.clock()
elseif os.clock() - aq > ao then
break
end
end
return true
end
end a.d2=function()local ab=a.cache.d2 if not ab then ab={c=aa()}a.cache.d2=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.b()
local ah = ag.RunService
local ai = ag.LocalPlayer
local aj = a.M().Items
local ak = a.n()
local al = a.aZ().Farm
local am = a.d2()
local an = "Mountain Top Field"
local ao = 900
local ap = 25
local aq = 3
local ar
local as = 0
local at = 0
local function au(av)
if ar ~= av then
ar = av
as = os.clock()
at = 0
end
return ao - (os.clock() - as) <= ad.mondo_time * 60
end
ab.Add("mondo", function(av)
local aw = aj.Mondo
if not aw or not aw.Parent or (ae.Bees or 0) < ap or not au(aw) or at >= aq then
return true
end
local ax = ae.Console
ax.Status(nil, "Killing Mondo Chick")
ak.Set(an)
while aw.Parent and ah.Heartbeat:Wait() do
if ae.Humanoid.Health == 0 then
at += 1
ax.Warn(if at < aq then "Died to Mondo Chick" else "Died to Mondo Chick too often, leaving it alone")
ai.CharacterAdded:Wait()
task.wait(1)
return false
end
al{ IgnoreConvert = true }
if af.Cancelled then
return false
end
end
local ay = os.clock() - as < ao - 5
if ay then
ax.Log"Mondo Chick is dead"
if ad.mondo_loot then
am(an, 40, 4)
end
end
return false
end)
local function av()
ab.Cancel("mondo", ad.mondo, ae.Task1, "Cancelled", true)
end
av()
ac.OnChange("mondo", av)
return nil
end a.d3=function()local ab=a.cache.d3 if not ab then ab={c=aa()}a.cache.d3=ab end return ab.c end end do local function aa()
local ab = 7
local function ac(ad, ae, af, ag)
local ah= {}
local ai= {}
local aj = ad[af]
local function ak(al, am, an)
local ao= { X = al, Y = am, Z = an, Links = {}, Lengths = {}, Open = 0 }
table.insert(ah, ao)
return #ah
end
local function al(am, an)
local ao, ap = ah[am], ah[an]
local aq = math.sqrt((ao.X - ap.X) ^ 2 + (ao.Z - ap.Z) ^ 2)
table.insert(ao.Links, an)
table.insert(ao.Lengths, aq)
table.insert(ap.Links, am)
table.insert(ap.Lengths, aq)
end
ai[af] = ak(aj.X, aj.Y, aj.Z)
local am = { af }
local an= {}
local ao = 1
while am[ao] do
local ap = am[ao]
ao += 1
local aq = ad[ap]
for ar, as in ae[ap] or {} do
local at = ad[ar]
if as ~= "" or not at or (at.X - aj.X) ^ 2 + (at.Z - aj.Z) ^ 2 > ag * ag then
continue
end
if not ai[ar] then
ai[ar] = ak(at.X, at.Y, at.Z)
table.insert(am, ar)
end
local au = `{math.min(ap, ar)}-{math.max(ap, ar)}`
if an[au] then
continue
end
an[au] = true
local av = math.sqrt((aq.X - at.X) ^ 2 + (aq.Z - at.Z) ^ 2)
local aw = math.max(math.round(av / ab), 1)
local ax = ai[ap]
for ay = 1, aw - 1 do
local az = ay / aw
local aA = ak(
aq.X + (at.X - aq.X) * az,
aq.Y + (at.Y - aq.Y) * az,
aq.Z + (at.Z - aq.Z) * az
)
al(ax, aA)
ax = aA
end
al(ax, ai[ar])
end
end
for ap, aq in ah do
local ar = 0
for as, at in ah do
local au = math.sqrt((aq.X - at.X) ^ 2 + (aq.Z - at.Z) ^ 2)
if au < 30 then
ar += 1
end
end
aq.Open = ar
end
local ap = 1
for aq, ar in ah do
ap = math.max(ap, ar.Open)
end
for aq, ar in ah do
ar.Open /= ap
end
return ah
end
local function ad(ae, af)
local ag
local ah = math.huge
for ai, aj in ae do
local ak = (aj.X - af.X) ^ 2 + (aj.Z - af.Z) ^ 2
if ak < ah then
ag = ai
ah = ak
end
end
return ag
end
local ae = 0.15
local af = 40
local ag = 0.8
local function ah(ai, aj, ak, al)
local am = ad(ai, aj)
local an = al.Speed
if not am or an <= 0 then
return nil
end
local ao= { [am] = 0 }
local ap= {}
local aq= {}
local ar= {}
while true do
local as
for at, au in ao do
if not aq[at] and (not as or au < ao[as]) then
as = at
end
end
if not as then
break
end
aq[as] = true
table.insert(ar, as)
local at = ai[as]
for au, av in at.Links do
if aq[av] then
continue
end
local aw = ai[av]
local ax = math.sqrt((aw.X - ak.X) ^ 2 + (aw.Z - ak.Z) ^ 2)
local ay = math.max(af - ax, 0) / af
local az = ao[as] + at.Lengths[au] * (1 + ay * ay * 12)
if not ao[av] or az < ao[av] then
ao[av] = az
ap[av] = as
end
end
end
local as
local at = -math.huge
local au = an * al.Horizon * 1.1
local av= { [am] = 0 }
for aw, ax in ar do
local ay = ap[ax]
if ay then
local az, aA = ai[ay], ai[ax]
av[ax] = av[ay] + math.sqrt((az.X - aA.X) ^ 2 + (az.Z - aA.Z) ^ 2)
if av[ay] > au then
continue
end
end
local az = { ax }
while ap[az[#az] ] do
table.insert(az, ap[az[#az] ])
end
local aA, aB, aC, aD = aj.X, aj.Z, ak.X, ak.Z
local b = math.huge
local c = #az
local d = 0
while d < al.Horizon do
d += ae
local e = an * ae
while c >= 1 and e > 0 do
local f = ai[az[c] ]
local g, h = f.X - aA, f.Z - aB
local i = math.sqrt(g * g + h * h)
if i <= e then
aA, aB = f.X, f.Z
e -= i
c -= 1
else
aA += g / i * e
aB += h / i * e
e = 0
end
end
local f, g = aA - aC, aB - aD
local h = math.sqrt(f * f + g * g)
b = math.min(b, h)
if al.JumpX and al.JumpZ and d <= ag then
aC += al.JumpX * ae
aD += al.JumpZ * ae
elseif h > 1 then
local i = math.min(al.BossSpeed * ae / h, 1)
aC += f * i
aD += g * i
end
end
local e = math.sqrt((aA - aC) ^ 2 + (aB - aD) ^ 2)
local f = math.min(b, al.Keep) * 3
+ math.min(e, al.Far)
- math.max(e - al.Far, 0) * 0.5
+ ai[ax].Open * al.Open
if f > at + 0.5 then
as = ax
at = f
end
end
if not as then
return nil
end
local aw = ai[am]
if as == am then
return if math.abs(aw.X - aj.X) + math.abs(aw.Z - aj.Z) > 2 then aw else nil
end
local ax = as
while ap[ax] ~= am do
ax = ap[ax]
end
local ay = ai[ax]
local az = (ay.X - aw.X) * (aj.X - aw.X) + (ay.Z - aw.Z) * (aj.Z - aw.Z)
local aA = math.sqrt((aw.X - aj.X) ^ 2 + (aw.Z - aj.Z) ^ 2)
return if az < 0 and aA > 2 then aw else ay
end
return {
Build = ac,
Nearest = ad,
Step = ah,
}
end a.d4=function()local ab=a.cache.d4 if not ab then ab={c=aa()}a.cache.d4=ab end return ab.c end end do local function aa()
local ab = 4
local ac = 0.25
local ad = 4
local ae = 6
local af = 1
local function ag(ah, ai, aj, ak)
if ak <= 0 then
return nil
end
local al= {}
for am, an in ah do
local ao, ap = an.X - ai, an.Z - aj
local aq = math.sqrt(ao * ao + ap * ap)
an.Distance = aq
if an.Left - ac < math.max(aq - ab, 0) / ak then
continue
end
local ar = #al + 1
while ar > 1 and al[ar - 1].Distance > aq do
ar -= 1
end
if ar <= ae then
table.insert(al, ar, an)
al[ae + 1] = nil
end
end
local am
local an = 0
local ao= {}
local function ap(
aq,
ar,
as,
at,
au,
av
)
for aw, ax in al do
if ao[aw] then
continue
end
local ay, az = ax.X - aq, ax.Z - ar
local aA = as + math.max(math.sqrt(ay * ay + az * az) - ab, 0) / ak
if ax.Left - ac < aA then
continue
end
local aB = at + ax.Value
local aC = aB / (aA + af)
local aD = av or ax
if aC > an then
am = aD
an = aC
end
if au < ad then
ao[aw] = true
ap(ax.X, ax.Z, aA, aB, au + 1, aD)
ao[aw] = false
end
end
end
ap(ai, aj, 0, 0, 1, nil)
return am
end
return {
Pick = ag,
}
end a.d5=function()local ab=a.cache.d5 if not ab then ab={c=aa()}a.cache.d5=ab end return ab.c end end do local function aa()a.g()
return function(ac, ad, ae)
local af, ag, ah = ad.X, ad.Y, ad.Z
local ai = ae.X - af
local aj = ae.Y - ag
local ak = ae.Z - ah
local al = ai * ai + aj * aj + ak * ak
for am, an in ac do
local ao = if typeof(am) == "Vector3" then am else am.Position
local ap = an * an
local aq, ar, as = ao.X - af, ao.Y - ag, ao.Z - ah
local at, au, av = aq - ai, ar - aj, as - ak
if at * at + au * au + av * av < ap then return true end
local aw = aq * aq + ar * ar + as * as
if aw <= ap then continue end
local ax = aq * ai + ar * aj + as * ak
if ax > 0 and ax < al then
local ay = ax / al
local az = aq - ai * ay
local aA = ar - aj * ay
local aB = as - ak * ay
if az * az + aA * aA + aB * aB < ap then
return true
end
end
end
return false
end
end a.d6=function()local ab=a.cache.d6 if not ab then ab={c=aa()}a.cache.d6=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.M().Items.TokensIdMap
local ae = a.d5().Pick
local af = a.cT()
local ag = a.d6()
local ah = 6
local ai = 60
return function(
aj,
ak,
al
)
local am = ac.Root.Position
local an = ac.Humanoid.WalkSpeed
local ao = os.clock()
local ap = aj.Avoid
local aq= {}
for ar, as in ak do
local at = as.Filter
for au, av in as.Bucket do
local aw= if typeof(av) == "Vector3" then av else av.Pos
if
not aj.IgnoreHeight and math.abs(aw.Y - am.Y) > ah
or not al and not af(aw, aj.Origin, aj.Range)
or ap and ag(ap, am, aw)
or at and not at(aw, av)
then
continue
end
local ax = ad[au]
table.insert(aq, {
X = aw.X,
Z = aw.Z,
Left = if ax then ax.End - ao else ai,
Value = as.Value,
Distance = 0,
Bucket = as.Bucket,
ID = au,
Position = aw,
})
end
end
local ar = (ae(aq , am.X, am.Z, an) )
if not ar then
return nil, nil, nil, nil
end
return ar.Bucket, ar.ID, ar.Position, ar.Distance
end
end a.d7=function()local ab=a.cache.d7 if not ab then ab={c=aa()}a.cache.d7=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = ac.Context
local ae = a.j().State
local af = a.d4()
local ag = a.M().Items
local ah = a.bF()
.Run
local ai = a.d7()
local aj = a.aW().FarmParticle
local ak = a.b()
.RunService
local al= a.ax().Waypoints
local am = a.ax().Connections
local an = 0.2
local ao = 40
local ap = 32
local aq = 65
local ar = 2
local as = 10
local at = 170
local au = 20
local av = 3
local aw = 70
local ax= {}
local function ay(az)
local aA = ax[az.Start] or af.Build(al , am, az.Start, az.Radius)
ax[az.Start] = aA
return aA
end
local az = 60
local function aA(aB, aC, aD)
local b, c = 1, math.huge
for d, e in al do
local f = (e - aB).Magnitude
if f < c then
b = d
c = f
end
end
if c > az then
warn"Atlas BSS Plus: no known ground near the fight"
end
return { Start = b, Radius = aC, WalkSpeed = aD }
end
local function aB(aC, aD, b)
local c = ay(aC)
local d = al[aC.Start]
local e = math.huge
for f, g in c do
local h = math.abs(math.sqrt((g.X - aD.X) ^ 2 + (g.Z - aD.Z) ^ 2) - b)
if h < e then
d = Vector3.new(g.X, g.Y, g.Z)
e = h
end
end
return d
end
local function aC(aD, b, c)
local d = c:FindFirstChild"HumanoidRootPart"or c.PrimaryPart
if not d or not d:IsA"BasePart"then
return "gone"
end
local e = ay(aD)
local f = os.clock()
local g = 0
local h
while c.Parent and d.Parent do
if ac.Humanoid.Health <= 0 then
return "died"
elseif ad.Cancelled or not ac.Active or not ae.autofarm then
return "stopped"
elseif os.clock() - f > at then
return "gone"
end
local i = os.clock()
local j = ac.Root.Position
if i >= g then
g = i + an
local k = d.AssemblyLinearVelocity
local l = math.sqrt(k.X * k.X + k.Z * k.Z)
local m = l > aD.WalkSpeed * 1.6
local n = l < 2
h = af.Step(e, j, d.Position, {
Speed = ac.Humanoid.WalkSpeed,
BossSpeed = if n then 0 else aD.WalkSpeed,
JumpX = if m then k.X else nil,
JumpZ = if m then k.Z else nil,
Keep = if n then ao else ap,
Far = aq,
Horizon = ar,
Open = as,
})
if ae.stingers and ae.stingers_wl[b] then
ah(ad, { Skip = true, Stingers = true })
end
end
if h then
local k = Vector3.new(h.X - j.X, 0, h.Z - j.Z)
ac.Humanoid:Move(if k.Magnitude > 1 then k.Unit else Vector3.zero, false)
else
ac.Humanoid:Move(Vector3.zero, false)
end
ak.PreRender:Wait()
end
ac.Humanoid:Move(Vector3.zero, false)
return "won"
end
local function aD(b)
local c = os.clock()
local d = c
local e= { Origin = b, Range = aw, IgnoreHeight = true }
local f= {}
while os.clock() - c < au and os.clock() - d < av do
if ac.Humanoid.Health <= 0 or ad.Cancelled then
return
end
local g= {}
for h, i in ag.Field do
for j, k in { "Token", "TreatToken", "BuffToken", "PriorityToken", "PriorityTokenLoot", "TokenLink" } do
table.insert(g, { Bucket = (i )[k], Value = 1 })
end
end
local h, i, j = ai(e, g)
if h and i and j then
d = os.clock()
if not aj(j, 4, h, i, true) then
if f[i] then
h[i] = nil
end
f[i] = true
ak.Heartbeat:Wait()
end
else
ak.Heartbeat:Wait()
end
end
end
return {
PlaceNear = aA,
Entrance = aB,
Fight = aC,
LootAround = aD,
}
end a.d8=function()local ab=a.cache.d8 if not ab then ab={c=aa()}a.cache.d8=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local function ad(ae, af)
local ag = math.huge
for ah, ai in af do
local aj = if typeof(ah) == "Vector3" then ah else ah.Position
local ak, al = ae.X - aj.X, ae.Z - aj.Z
ag = math.min(ag, math.sqrt(ak * ak + al * al) - ai)
end
return ag
end
local function ae(af, ag, ah)
local ai = ad(af, ah)
if ai > 0 then return nil end
local aj
for ak = 0, 15 do
local al = ak * math.pi / 8
local am = Vector3.new(math.cos(al), 0, math.sin(al))
local an = af + am * 12
if ac.Find(an) ~= ag then continue end
local ao = math.min(ad(an, ah), ad(af + am * 5, ah) + 3)
if ao > ai then
ai, aj = ao, am
end
end
return aj
end
return ae
end a.d9=function()local ab=a.cache.d9 if not ab then ab={c=aa()}a.cache.d9=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.b()
local ai = ah.LocalPlayer
local aj = ah.WaitWhile
local ak = ah.RunService
local al = a.m()
local am = a.M().Items
local an = a.n()
local ao = a.aZ().Farm
local ap = a.d2()
local aq = a.di()
local ar = a.d8()
local as = a.d9()
local at = a.dW()
local au = a.bF()
.Run
local av= {
{
Name = "King Beetle",
Setting = "king_beetle",
Spawner = "King Beetle Cave",
Get = function()
return am.KingBeetle
end,
Bees = 5,
Place = { Start = 2727, Radius = 75, WalkSpeed = 20 },
},
{
Name = "Tunnel Bear",
Setting = "tunnel_bear",
Spawner = "TunnelBear",
Get = function()
return am.TunnelBear
end,
Bees = 10,
Place = { Start = 2994, Radius = 140, WalkSpeed = 6 },
},
{
Name = "Coconut Crab",
Setting = "crab",
Spawner = "CoconutCrab",
Get = function()
return am.CocoCrab
end,
Bees = 35,
Field = "Coconut Field",
},
}
local aw = 5
local ax = 2
local ay = 3600
local az = 600
local aA = { 45, 30, 18 }
local aB = 5
local aC = 32
local aD = 23
local b = 600
local c = 0
local d= {}
local e= {}
local function f(g)
local h = af.Console
local i = (d[g.Name] or 0) + 1
d[g.Name] = i
if i >= ax then
d[g.Name] = 0
e[g.Name] = os.clock() + ay
h.Warn(`Died to {g.Name} {ax} times, leaving it alone for an hour`)
else
h.Warn("Died to", g.Name)
end
if af.Humanoid.Health <= 0 then
ai.CharacterAdded:Wait()
task.wait(1)
end
end
local function g(h)
local i = af.Console
local j = al.MobTimeLeft(h.Spawner)
if j and j > 0 then
d[h.Name] = 0
i.Log("Killed", h.Name)
else
e[h.Name] = os.clock() + az
i.Warn(h.Name, "got away")
end
end
local function h(i, j, k)
local l = i.Get()
for m, n in aA do
if l then
break
elseif not aq(ar.Entrance(j, k.Position, n), i.Name) then
if not ag.Cancelled then
e[i.Name] = os.clock() + az
local o = af.Console
o.Warn("Could not reach", i.Name)
end
return false
end
aj(function()
return not i.Get() and not ag.Cancelled
end, aB)
l = i.Get()
end
if not l then
if not ag.Cancelled then
e[i.Name] = os.clock() + az
end
return false
end
local m = ar.Fight(j, i.Name, l)
if m == "died" then
f(i)
elseif m ~= "stopped" then
g(i)
ar.LootAround(af.Root.Position)
end
return false
end
local function i(j, k)
an.Set(k)
local l = os.clock()
local m = j.Get() ~= nil
while os.clock() - l < b and ak.Heartbeat:Wait() do
if af.Humanoid.Health <= 0 then
f(j)
return false
elseif ag.Cancelled or not af.Active or not ae.autofarm then
return false
end
local n = j.Get()
if n then
m = true
elseif m then
g(j)
ap(k, 30, 4)
return false
elseif an.Find(af.Root.Position) == k and os.clock() - l > 90 then
e[j.Name] = os.clock() + az
return false
end
local o= {}
local p = os.clock()
for q, r in am.CrabCoconut do
if r.End > p then
o[q] = aD
end
end
local q = an.Find(af.Root.Position) == k
local r = if q then as(af.Root.Position, k, o) else nil
if r then
af.Humanoid:Move(r, false)
continue
end
local s = if n then n:FindFirstChild"HumanoidRootPart"else nil
if s and s:IsA"BasePart"then
if q and not at(s, aC) then
continue
end
o[s] = aC
au(ag, {
Skip = true,
Oil = ae.crab_oil,
Stingers = ae.stingers and ae.stingers_wl[j.Name],
})
end
ao{
IgnoreConvert = true,
IgnoreSprinklers = true,
IgnoreMats = true,
Avoid = if next(o) then o else nil,
}
if ag.Cancelled and af.Humanoid.Health > 0 then
return false
end
end
return false
end
ac.Add("bosses", function()
local j = os.clock()
if j < c then
return true
end
c = j + aw
for k, l in av do
if
not ad.Values[l.Setting]
or af.Bees < l.Bees
or j < (e[l.Name] or 0)
or not l.Get() and not al.IsMobReady(l.Spawner)
then
continue
end
local m = workspace:FindFirstChild"MonsterSpawners"
local n = if m then m:FindFirstChild(l.Spawner) else nil
if not n or not n:IsA"BasePart"then
e[l.Name] = j + az
continue
end
local o = af.Console
o.Status(nil, "Fighting", l.Name)
c = 0
if l.Place then
return h(l, l.Place, n)
elseif l.Field and an.FieldNames[l.Field] then
return i(l, l.Field)
end
end
return true
end, nil, { "Passive" })
local function j()
c = 0
table.clear(e)
local k = ae.king_beetle or ae.tunnel_bear or ae.crab
ac.Cancel("bosses", k, af.Task1, "Cancelled", true)
end
j()
for k, l in av do
ad.OnChange(l.Setting, j)
end
return nil
end a.ea=function()local ab=a.cache.ea if not ab then ab={c=aa()}a.cache.ea=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.M().Items
local ad = a.b()
.LocalPlayer
local ae = a.cM()
local af = 90
return function()	local ag = ab.Root.Position
local ah
for ai in ac.Mob do
local aj = ae(ai.Name)
local ak = if aj then ai:FindFirstChild"Target"else nil
local al = if ak then ai:FindFirstChild"HumanoidRootPart"else nil
local am = if ak and ak:IsA"ObjectValue"then ak.Value else nil
if
aj
and am
and am.Name == ad.Name
and al
and al:IsA"BasePart"
and (al.Position - ag).Magnitude < af
then
ah = ah or {}
(ah )[al] = aj
end
end
return ah
end
end a.eb=function()local ab=a.cache.eb if not ab then ab={c=aa()}a.cache.eb=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.b()
local ah = ag.RunService
local ai = ag.LocalPlayer
local aj = a.m()
local ak = a.n()
local al = a.aZ().Farm
local am = a.d2()
local an = a.cZ()
local ao = a.eb()
local ap = a.aS()
local aq = an.WantedMobs
local ar = 3
local as = 90
local at = 10
local au = 180
local av = 900
local aw = 60
local ax = { "ladybug", "beetle", "spider", "mantis", "scorpion", "werewolf" }
local ay= {}
local az = 0
local function aA()
local aB = os.clock()
local aC = {}
for aD, b in ay do
aC[aD] = if b and b > aB then true else nil
end
return aC
end
ab.Add("mobs", function(aB)
if os.clock() < az then
return true
end
az = os.clock() + ar
local aC = {}
if ad.quest_enabled and ad.quest_mobs then
ap.Refresh()
aC = aq(ap.State.Priority )
end
local aD = an.Next(
ad ,
aC,
aj.IsMobReady,
aA(),
ae.Root.Position,
function(aD)
local b = if ak.FieldNames[aD] then workspace.FlowerZones:FindFirstChild(aD) else nil
return if b and b:IsA"BasePart"then b.Position else nil
end
)
if not aD then
return true
end
local b = ae.Console
local c = aD.Field
b.Status(nil, "Killing mobs in", c)
ak.Set(c)
local d = os.clock()
local e = d
local f = 0
local g = table.clone(aD.Spawners)
local function h()
if ae.Humanoid.Health > 0 then
return false
end
b.Warn("Died while killing mobs in", c)
for i, j in g do
ay[j] = os.clock() + av
end
ai.CharacterAdded:Wait()
task.wait(1)
return true
end
while #g > 0 and os.clock() - d < as and ah.Heartbeat:Wait() do
if h() or af.Cancelled or not ae.Active or not ad.autofarm then
return false
end
local i = ao()
if i or ak.Find(ae.Root.Position) ~= c then
e = os.clock()
elseif os.clock() - e > at then
break
end
al{ IgnoreConvert = true, IgnoreSprinklers = true, IgnoreMats = true, Avoid = i }
if h() or af.Cancelled then
return false
end
for j = #g, 1, -1 do
if not aj.IsMobReady(g[j]) then
table.remove(g, j)
f += 1
end
end
end
for i, j in g do
ay[j] = os.clock() + au
end
if f > 0 then
b.Log("Killed", f, "mobs in", c)
am(c, 12, 2)
az = 0
else
az = os.clock() + aw
end
return false
end, nil, { "Passive" })
local function aB()
az = 0
local aC = ad.quest_enabled and ad.quest_mobs
for aD, b in ax do
aC = aC or (ad )[b] == true
end
ab.Cancel("mobs", aC, ae.Task1, "Cancelled", true)
end
aB()
for aC, aD in ax do
ac.OnChange(aD, aB)
end
ac.Subscribe("quest_enabled", aB)
ac.OnChange("quest_mobs", aB)
return nil
end a.ec=function()local ab=a.cache.ec if not ab then ab={c=aa()}a.cache.ec=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.di()
local ah = a.aq()
local ai = a.ah()
local aj = a.af()
local ak = a.b()
.LocalPlayer
local al = 30
local am = 900
local an = 0
local ao= {}
ab.Add("dapper", function(ap)
if os.clock() < an then
return true
end
an = os.clock() + al
local aq = aj.Pick(
ai.Offers(),
ad.dapper_beequips,
ao,
ak.CoreStats.Honey.Value,
af.Cache().Eggs,
ad.dapper_keep_tickets
)
if not aq then
return true
end
local ar = ae.Console	ar.Status(nil, "Buying", aq.Beequip, "from Dapper Bear")
if not ag(ah.DapperBeequipShop, "Dapper Bear's Shop") then
if not ap.Cancelled then
an = os.clock() + am
ar.Warn"Could not get into Dapper Bear's shop. It needs a nice hat and cool boots"
end
return false
end
ao[aq.Key] = true
if af.Event.ItemPackageEvent("Purchase", { Type = aq.Bundle, Category = "Bundle" }) then
ar.Log("Bought", aq.Beequip)
else
ar.Warn("The game refused to sell", aq.Beequip)
end
return false
end, nil, { "Passive" })
local function ap()
an = 0
table.clear(ao)
ab.Cancel("dapper", ad.dapper, ae.Task1, "Cancelled", true)
end
ap()
for aq, ar in { "dapper", "dapper_beequips", "dapper_keep_tickets" } do
ac.OnChange(ar, ap)
end
return nil
end a.ed=function()local ab=a.cache.ed if not ab then ab={c=aa()}a.cache.ed=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.m()
local ae = a.ad().FormatTime
local af = "Gingerbread House"
return function()
local ag = ac.Notify
local ah = ad.Cache()
local ai = workspace.Toys:FindFirstChild(af)
local aj = if ai then ai:FindFirstChild"PlaytimeCooldown"else nil
local ak = if ai then ai:FindFirstChild"Requirements"else nil
local al = ad.StatTools.GetTotalPlaytime(ah, true)
if not aj or not aj:IsA"NumberValue"or not ak or not al then
ag(af, "Could not be checked", { Type = "error" })
return
end
if not ad.StatTools.CheckReqs(ah, (require(ak) )) then
ag(af, "It is not built yet")
return
end
local am = al - (if ah.ToyPlaytimes then ah.ToyPlaytimes[af] or 0 else 0)
if am < aj.Value then
ag(af, `Ready in {ae(aj.Value - am)}`)
return
end
local an = ah.SystemTimes.GingerbreadPlaytime or al
local ao = (al - an + 10) / aj.Value + (ah.Totals.GBCRem or 0)
local ap = math.max(ao // 1, 1)
local aq = ae((ap + 1 - ao) * aj.Value)
ag(af, `Gingerbread Bears ready: {ap}\nNext one in {aq}`)
end
end a.ee=function()local ab=a.cache.ee if not ab then ab={c=aa()}a.cache.ee=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.i()
local ae = a.j()
local af = ae.State
local ag = a.aW()
local ah = a.aO().GetPath
local ai = a.aq()
local aj = a.m()
local ak = a.dj()
local al = a.ae()
local am = a.de()
local an = a.aS()
local ao = a.b()
.LocalPlayer
local ap, aq = 0, 0
local ar
local as= {}
local at= {}
local function au(av)
local aw = (as[av] or 0) + 1
as[av] = aw
local ax = if av:find("Field Booster", 1, true) then 240 else 1800
local ay = math.min(60 * 2 ^ (aw - 1), ax)
at[av] = os.clock() + ay
assert(ad.Console).Warn(`Could not use {av}, next try in {ay} seconds`)
end
local av= {}
local function aw(ax)
if not af.convert_after_boost or not af.convert_honey then
return false
end
local ay = av[ax] or os.clock()
av[ax] = ay
local az = ao.CoreStats
return am.WaitForConvert(az.Pollen.Value, az.Capacity.Value, os.clock() - ay)
end
local function ax()
table.clear(as)
table.clear(at)
end
local ay= {
["Wealth Clock"] = "wealth_clock",
Honeystorm = "honeystorm",
["Sprout Summoner"] = "sprout_summoner",
["Mythic Meteor Shower"] = "meteor",
["Beesmas Feast"] = "beesmas_feast",
["Honeyday Candles"] = "candles",
["Gingerbread House"] = "gingerbread_house",
["Onett's Lid Art"] = "onett_lid_art",
Samovar = "samovar",
Stockings = "stockings",
["Snow Machine"] = "snow_machine",
["Blueberry Dispenser"] = "dispenser_blueberry",
["Honey Dispenser"] = "dispenser_honey",
["Strawberry Dispenser"] = "dispenser_strawberry",
["Treat Dispenser"] = "dispenser_treat",
["Coconut Dispenser"] = "dispenser_coconut",
["Free Ant Pass Dispenser"] = "dispenser_antpass",
["Free Robo Pass Dispenser"] = "dispenser_robopass",
["Free Royal Jelly Dispenser"] = "dispenser_royaljelly",
["Glue Dispenser"] = "dispenser_glue",
["Memory Match"] = "memorymatch_basic",
["Mega Memory Match"] = "memorymatch_mega",
["Night Memory Match"] = "memorymatch_night",
["Extreme Memory Match"] = "memorymatch_extreme",
["Winter Memory Match"] = "memorymatch_winter",
["Sticker Printer"] = "printer",
["Wind Shrine"] = "windshrine",
["Field Booster"] = "boosters_enabled",
["Blue Field Booster"] = "boosters_enabled",
["Red Field Booster"] = "boosters_enabled",
}
local az = {
["Wealth Clock"] = ay["Wealth Clock"],
}
local aA = { "Memory Match", "Mega Memory Match", "Extreme Memory Match", "Winter Memory Match" }
local function aB()
return af.quest_enabled
and (af.quest_toys or af.quest_memory_match or af.quest_windshrine)
end
local function aC()
local aD= {}
al.Request()
if not aB() then
return aD
end
an.Refresh()
for b, c in an.State.Priority do
if c.Type == "Toy" and c.Toy then
aD[c.Toy] = true
elseif c.Type == "Match" then
for d, e in aA do
aD[e] = true
end
elseif c.Type == "Donate" and c.Item and not aD["Wind Shrine"] then
local d = math.min(c.Left or 0, aj.Cache().Eggs[c.Item] or 0)
if d >= 1 then
al.Request(c.Item, d)
aD["Wind Shrine"] = true
end
end
end
return aD
end
local function aD(b, c)
local d = {}
local e = 300
local f = if c then az else ay
local g= if c then {} else aC()
local h = b.Eggs.CloudVial or 0
if not c and af.vials_donate and not g["Wind Shrine"] and h >= af.vials_min then
al.Request("CloudVial", h)
g["Wind Shrine"] = af.toys_enabled or nil
end
for i, j in f do
local k = ae.Values[j] and (c or af.toys_enabled)
if not k and not g[i] then
continue
elseif k and j == "boosters_enabled" and not af.boosters_allowed[i] then
continue
elseif
j == "boosters_enabled"
and af.rbc_enabled
and af.rbc_boosters
and af.rbc_booster_srbc
then
continue
end
local l = if i == "Wind Shrine" then workspace.NPCs else workspace.Toys
local m = l:FindFirstChild(i)
local n = if m then m:FindFirstChild"Platform"else nil
local o = if n and n:IsA"BasePart"then n else nil
if m and o then
local p = math.max(ak.GetCooldown(i, m, b), (at[i] or 0) - os.clock())
local q = j == "boosters_enabled"
if p > 0 then
e = math.min(e, p)
if q then
av[i] = nil
end
elseif q and aw(i) then
e = math.min(e, 3)
else
d[i] = {
Instance = m,
Position = o.Position,
}
end
end
end
return d, e
end
local function b(c)
local d = ad.Root.Position
local e
local f = math.huge
for g, h in c do
local i = g == "Glue Dispenser"
local j = i and (d - h.Position).Magnitude > 500
if j and not ar then
local k = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local l = if k then k:FindFirstChild"Platform"else nil
if l and l:IsA"BasePart"then
ar = l
else
continue
end
end
local k = if j and ar then assert(ar).Position else h.Position
local l = (d - k).Magnitude
local m
local n = l
if l > 9 and not (i and k == h.Position) then
m = ah(d, k, af.cannon, af.jump_shortcuts)
if not m then
au(g)
c[g] = nil
continue
end
n = 0
local o = d
for p, q in m do
n += (q.Position - o).Magnitude
o = q.Position
end
end
if g == "Night Memory Match" then
return {
Name = g,
Waypoints = m,
}
end
if n < f then
local o= {
Name = g,
Waypoints = if i then nil else m,
}
f = n
e = o
end
end
return e
end
ac.Add("toys", function(c, d)
local e = d == true
local f = if e then aq else ap
if os.clock() < f then
return true
end
local g = aj.Cache()
local h, i = aD(g, e)
while next(h) and not c.Cancelled do
local j = (ad.Root.Position - ai.GummyBearShop).Magnitude < 500
if j and not h["Glue Dispenser"] and not ag.GummyLeave() then
return false
end
local k= if j and h["Glue Dispenser"]
then { Name = "Glue Dispenser" }
else b(h)
if not k then
break
end
local l = h[k.Name]
local m = k.Name
h[m] = nil
if not ak.DoToy(m, l, k.Waypoints) then
if not c.Cancelled then
au(m)
end
return false
end
as[m] = nil
end
if c.Cancelled then
return false
end
if e then
aq = os.clock() + i
else
ap = os.clock() + i
end
return true
end, nil, { "Passive" })
local function c(d, e, f)
if d == true and not f then
ae.Set("toys_enabled", true, true)
end
ax()
ap, aq = 0, 0
ac.Cancel("toys", af.toys_enabled or aB(), ad.Task1, "Cancelled", true)
end
c()
ae.OnChange("toys_enabled", c)
for d, e in ay do
ae.OnChange(e, c)
end
local function d()
ap, aq = 0, 0
ac.Cancel("toys", af.toys_enabled or aB(), ad.Task1, "Cancelled", true)
end
for e, f in { "quest_enabled", "quest_toys", "quest_memory_match", "quest_windshrine", "quest_all_npcs" } do
ae.Subscribe(f, d)
end
ae.OnChange("printer_eggs", d)
ae.OnChange("boosters_allowed", d)
ae.OnChange("windshrine_amount", d)
ae.OnChange("windshrine_item", function(e, f, g)
local h = ad.Notify
if not g and h and not al.FindItem() then
h("Wind Shrine", `"{e}" can't be donated`, { Type = "error" })
end
d()
end)
ae.OnChange("check_gingerbread_house", a.ee())
return nil
end a.ef=function()local ab=a.cache.ef if not ab then ab={c=aa()}a.cache.ef=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = a.c7()
local ah = a.di()
local ai = a.b()
.WaitWhile
local aj = 5
local ak = 300
local al = 0
local am= {}
local function an()	for ao, ap in ag.List() do
local aq = ap.Field
if
ap.Status == "Ready"
and aq
and not ae.rune_fields_bl[aq]
and os.clock() >= (am[ap.ID] or 0)
then
return ap
end
end
return nil
end
local function ao(ap)
for aq, ar in ag.List() do
if ar.ID == ap then
return ar.Status
end
end
return nil
end
ac.Add("runes", function(ap)
if os.clock() < al then
return true
end
al = os.clock() + aj
local aq = an()
if not aq then
return true
end
local ar = af.Console
ar.Status(true, "Activating the Rune in", aq.Field or "a field")
if not ah(ag.StandAt(aq), "Rune") or not ag.InReach(aq, af.Root.Position) then
if not ap.Cancelled then
ar.Warn("Could not reach the Rune in", aq.Field or "a field")
am[aq.ID] = os.clock() + ak
end
return false
end
if ao(aq.ID) == "Ready" then
ag.Press(aq)
local as = ai(function()
return not ap.Cancelled and ao(aq.ID) == "Ready"
end, 4)
if not as then
am[aq.ID] = os.clock() + ak
end
end
return false
end, nil, { "Passive" })
local function ap()
al = 0
table.clear(am)
ac.Cancel("runes", ag.Available and ae.rune_auto, af.Task1, "Cancelled", true)
end
ad.OnChange("rune_auto", ap)
ad.OnChange("rune_fields_bl", ap)
ap()
return nil
end a.eg=function()local ab=a.cache.eg if not ab then ab={c=aa()}a.cache.eg=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j().State
local ad = a.i()
local ae = a.m()
.Cache
local af = a.dj()
local ag = a.dL().Equip
local ah = a.aW().GummyLeave
local ai = "Honey Wreath"
local aj = 60
local ak = 0
local function al()	local am = workspace.Toys:FindFirstChild(ai)
local an = if am then am:FindFirstChild"Platform"else nil
if am and an and an:IsA"BasePart"then
return { Instance = am, Position = an.Position }
end
return nil
end
local function am()
if not ac.convert_instant or not ac.convert_allowed_instants[ai] or os.clock() < ak then
return false
end
local an = al()
return an ~= nil and af.GetCooldown(ai, an.Instance, ae()) <= 0
end
ab.Add("wreath", function(an)
ab.EnabledTasks.wreath = nil
local ao = al()
if not ao or not am() then
return true
end
if
ac.convert_honey_mask_wreath
and not ad.Character:FindFirstChild"Honey Mask"
and not ag"Honey Mask"
then
return false
end
local ap = ah() and af.DoToy(ai, ao)
if not an.Cancelled then
ak = os.clock() + aj
end
return ap
end, nil, { "Passive" })
return {
Ready = am,
}
end a.eh=function()local ab=a.cache.eh if not ab then ab={c=aa()}a.cache.eh=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = a.m()
local ah = a.c9()
local ai = a.di()
local aj = a.b()
local ak = aj.LocalPlayer
local al = aj.WaitWhile
local am = 15
local an = 600
local ao = 0
local ap= {}
local function aq(ar)
for as, at in ah.List() do
if at.Name == ar then
return at
end
end
return nil
end
local function ar(as)
if as.Opened or ah.Decorated() < as.Needed or os.clock() < (ap[as.Name] or 0) then
return nil, nil
end
local at = workspace.Toys:FindFirstChild(as.Name)
local au = if at then at:FindFirstChild"Platform"else nil
if not at or not au or not au:IsA"BasePart"then
return nil, nil
end
local av, aw = ag.Button("Toys", true, ak, at)
if not av or aw == "Red" then
return nil, nil
end
return at, au
end
ac.Add("gift_boxes", function(as)
if os.clock() < ao then
return true
end
ao = os.clock() + am
local at = af.Console
for au, av in ah.List() do
local aw, ax = ar(av)
if not aw or not ax then
continue
end
at.Status(true, "Opening", av.Name)
if ai(ax.Position, av.Name) then
ag.Button("Toys", false, ak, aw)
al(function()
local ay = aq(av.Name)
return not as.Cancelled and ay ~= nil and not ay.Opened
end, 6)
end
local ay = aq(av.Name)
if not as.Cancelled and ay and not ay.Opened then
at.Warn("Could not open", av.Name)
ap[av.Name] = os.clock() + an
end
ao = 0
return false
end
return true
end, nil, { "Passive" })
local function as()
ao = 0
table.clear(ap)
ac.Cancel("gift_boxes", ae.gift_boxes, af.Task1, "Cancelled", true)
end
ad.OnChange("gift_boxes", as)
as()
return nil
end a.ei=function()local ab=a.cache.ei if not ab then ab={c=aa()}a.cache.ei=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = a.m()
local ah = a.di()
local ai = a.c7()
local aj = a.cj()
local ak = a.ci()
.Choose
local al = a.b()
local am = al.LocalPlayer
local an = al.WaitWhile
local ao = 30
local ap = 600
local aq = 1.2
local ar = 40
local as= {
Rolling = "Auto-Jelly is running",
Challenge = "not possible in a challenge",
NoItem = "no Slot Swappers left",
NoHive = "you have no hive",
Far = "too far from the hive",
Changed = "the hive changed",
}
local at = 0
local au = false
local function av()	local aw= {}
if ae.combo_runes and ai.Available then
for ax, ay in ai.List() do
if ay.Status == "NoCombo" then
for az, aA in ay.Combos do
aw[aA] = true
end
end
end
end
return aw
end
local function aw()
local ax = aj.Swappers()
if not ax then
return nil, "Slot Swappers are not in the game now"
elseif ag.StatTools.CheckIfRoboBearChallengeIsActive(ag.Cache()) then
return nil, "Bees can't be swapped during a Robo Bear Challenge"
end
local ay = math.min(ax - ae.combo_keep_swappers, ae.combo_max_swaps)
if ay <= 0 then
return nil, "No Slot Swappers to spend"
end
local az = aj.Summarize()
if not az then
return nil, "Hive Combos are not in the game now"
end
local aA = ak(az.Plans, ay, ae.combo_allowed, av(), aj.CanFinish)
if not aA then
return nil, `No combo can be built with {ay} Slot Swappers`
end
return aA, nil
end
local function ax(ay)
local az = aj.Summarize()
return az ~= nil and table.find(az.Active, ay) ~= nil
end
local function ay()
local az = am.SpawnPos.Value.Position
local aA = af.Root.Position
return Vector2.new(az.X - aA.X, az.Z - aA.Z).Magnitude < ar
end
ac.Add("auto_combo", function(az)
if os.clock() < at then
return true
end
at = os.clock() + ao
local aA = au
local aB, aC = aw()
if not aB then
au = false
local aD = af.Notify
if aA and aD then
aD("Hive Combos", aC or "Nothing to build", { Type = "warning" })
end
ac.EnabledTasks.auto_combo = ae.combo_auto or nil
return true
end
local aD = af.Console
aD.Status(true, `Building Hive Combo {aB.Name}`)
if not ay() and not ah(am.SpawnPos.Value.Position, "your hive") then
if az.Cancelled then
at = 0
else
au = false
at = os.clock() + ap
aD.Warn("Could not reach the hive to build", aB.Name)
end
return false
end
au = false
for b, c in aB.Swaps do
if az.Cancelled then
aD.Warn(`Stopped after {b - 1} of {#aB.Swaps} swaps for {aB.Name}`)
return false
end
local d, e = aj.Swap(c)
if not d then
at = os.clock() + ap
aD.Warn(`Could not swap for {aB.Name}:`, e and (as[e] or e) or "refused")
return false
end
task.wait(aq)
end
local b = an(function()
return not ax(aB.Name)
end, 5)
if b then
aD.Log("Built Hive Combo", aB.Name)
else
at = os.clock() + ap
aD.Warn(aB.Name, "did not become active after the swaps")
end
ac.EnabledTasks.auto_combo = ae.combo_auto or nil
return false
end, nil, { "Passive" })
local function az()
at = 0
ac.Cancel("auto_combo", ae.combo_auto or au, af.Task1, "Cancelled", true)
end
for aA, aB in { "combo_auto", "combo_allowed", "combo_keep_swappers", "combo_max_swaps", "combo_runes" } do
ad.OnChange(aB, az)
end
ad.OnChange("combo_build", function()
au = true
az()
end)
az()
return nil
end a.ej=function()local ab=a.cache.ej if not ab then ab={c=aa()}a.cache.ej=ab end return ab.c end end do local function aa()
local ab= {
MagicBean = true,
LoadedDice = true,
StarJelly = true,
RoyalJelly = true,
RedDrive = true,
BlueDrive = true,
WhiteDrive = true,
GlitchedDrive = true,
AtomicTreat = true,
StarTreat = true,
["Slot-Swapper"] = true,
Whirligig = true,
}
local function ac(
ad,
ae,
af,
ag,
ah
)
for ai, aj in ad do
local ak = aj.Type
local al = if ak == "Share" then "JellyBeans" else aj.Item
local am = aj.Left or 0
if not al or am < 1 or ab[al] or ak ~= "Feed" and ak ~= "Items" and ak ~= "Share" then
continue
end
local an = ae[al] or 0
local ao = af(al)
if an < 1 or not ao then
continue
end
if ak == "Feed" then
if ah then
return { Kind = "feed" , Item = al, Amount = math.min(an, am) }
end
elseif ao.Usable then
local ap = ag(al)
if not ap or ap > (ao.UseCooldown or 1) + 1 then
return { Kind = "use" , Item = al, Amount = 1 }
end
end
end
return nil
end
local function ad(ae, af)
local ag
for ah, ai in ae do
if af and ai.Mutated then
continue
end
if
not ag
or ai.Level < ag.Level
or ai.Level == ag.Level and (ai.Y < ag.Y or ai.Y == ag.Y and ai.X < ag.X)
then
ag = ai
end
end
return ag
end
local function ae(af, ag)
local ah
for ai, aj in af do
if not ag[aj.Type] or aj.Gifted or aj.Mutated or aj.Busy then
continue
end
if
not ah
or aj.Level < ah.Level
or aj.Level == ah.Level and (aj.Y < ah.Y or aj.Y == ah.Y and aj.X < ah.X)
then
ah = aj
end
end
return ah
end
local function af(ag, ah)
local ai
for aj, ak in ag do
if
ak.Level < ah
and (
not ai
or ak.Level > ai.Level
or ak.Level == ai.Level and (ak.Y < ai.Y or ak.Y == ai.Y and ak.X < ai.X)
)
then
ai = ak
end
end
return ai
end
local function ag(ah, ai, aj, ak, al)
local am = math.max(ak - al, 0)
if not ah or ah <= 0 or aj <= 0 then
return 0
end
return math.min(math.ceil(ah / (aj * (ai or 1))), am)
end
return {
PickJelly = ae,
PickLevel = af,
TreatsFor = ag,
Next = ac,
PickBee = ad,
}
end a.ek=function()local ab=a.cache.ek if not ab then ab={c=aa()}a.cache.ek=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = a.m()
local ah = a.aq()
local ai = a.di()
local aj = a.aS()
local ak = a.ek()
local al = a.cj()
local am = a.ci()
.Key
local an = a.b()
.LocalPlayer
local ao = 3
local ap = 300
local aq = 40
local ar, as = 0, 0
local function at(au)	local av= {}
local aw, ax = pcall(al.BusySlots)
for ay, az in if type(au) == "table" then au else {} do
local aA = tonumber(string.sub(tostring(ay), 2))
if not aA or type(az) ~= "table" then
continue
end
for aB, aC in az do
local aD = tonumber(string.sub(tostring(aB), 2))
if aD and type(aC) == "table" and aC.Type and aC.Type ~= "Empty" then
table.insert(av, {
X = aA,
Y = aD,
Type = aC.Type,
Level = aC.Lvl or 1,
Gifted = type(aC.Traits) == "table" and table.find(aC.Traits, "Gifted") ~= nil,
Mutated = type(aC.Mutas) == "table" and next(aC.Mutas) ~= nil,
Busy = not aw or ax[am(aA, aD)] == true,
})
end
end
end
return av
end
local function au(av)	local aw = an.SpawnPos.Value.Position
if (aw - af.Root.Position).Magnitude <= aq or ai(aw, "your hive") then
return true
end
if not av.Cancelled then
as = os.clock() + ap
end
return false
end
local function av(aw, ax, ay)
local az, aA, aB, aC, aD = ag.Event.ConstructHiveCellFromEgg(aw.X, aw.Y, ax, ay)
if not aA then
as = os.clock() + ap
local b = af.Console
b.Warn("The game refused to use", ag.EggTypes[ax].DisplayName)
return false
end
ag.SetCache({ "Eggs", ax }, az)
ag.SetCache("DiscoveredBees", aC)
ag.SetCache("Honeycomb", aB)
ag.SetCache({ "Totals", "EggUses" }, aD)
return true
end
local aw = "RoyalJelly"
local ax = "Treat"
local ay = { "Basic", "Bomber", "Brave", "Bumble", "Cool", "Hasty", "Looker", "Rad", "Rascal", "Stubborn" }
local az= {
RollToBeeTypeIgnoreHigher = true,
RollToBeeTypeStopRarity = true,
}
local aA = false
local function aB()
for aC, aD in ag.Cache().Settings do
local b = not aD
or aD == ""
or aD == "Any"
or aD == "None"
or type(aD) == "table" and next(aD) == nil
if string.find(aC, "^RollTo") and not b and not az[aC] then
local c = af.Notify
if not aA and c then
aA = true
c(
"Use Royal Jelly",
"Auto-Jelly is on in the game, that could use up all of them. Turn it off for this quest",
{ Type = "warning", Duration = 15 }
)
end
return true
end
end
return false
end
local aC = 10000
local aD = 0.05
local b = 0
local function c(d, e)
local f = an.CoreStats.Honey.Value
local g = math.min(e, ae.quest_treats_most, f * aD // aC)
if g < 1 or os.clock() < b then
return false
end
b = os.clock() + ap
local h = af.Console
h.Status(nil, "Buying", g, "Treats")
if ai(ah.TreatShop, "Treat Shop") then
if ag.Event.ItemPackageEvent("Purchase", { Type = ax, Category = "Eggs", Amount = g }) then
h.Log("Bought", g, "Treats")
b = 0
else
h.Warn"The game refused to sell Treats"
end
elseif d.Cancelled then
b = 0
end
return true
end
local function d(e)
local f = ag.Cache()
for g, h in aj.State.Priority do
if h.Type == "RJ" and (f.Eggs[aw] or 0) > ae.quest_rj_keep and not aB() then
local i= {}
for j, k in ay do
i[k] = not ae.quest_rj_bee_bl[`{k}Bee`]
end
local j = ak.PickJelly(at((f ).Honeycomb), i)
if j and (h.Left or 0) >= 1 then
local k = af.Console
k.Status(true, "Using a Royal Jelly for a quest")
if au(e) and av(j, aw, 1) then
k.Log(`Used a Royal Jelly on {j.Type} Bee, level {j.Level} (column {j.X}, row {j.Y})`)
end
return false
end
elseif h.Type == "Level" and h.Level and (h.Left or 0) >= 1 then
local i = ak.PickLevel((at((f ).Honeycomb) ), h.Level)
local j = f.Eggs[ax] or 0
if not i or j <= ae.quest_treats_keep and not ae.quest_treats then
continue
end
local k = af.Console
k.Status(true, `Feeding a bee to level {h.Level} for a quest`)
if not au(e) then
return false
end
local l, m = ag.Event.GetBondToLevel(i.X, i.Y, ax)
local n = ag.EggTypes[ax].TreatValue or 0
local o = ak.TreatsFor(l, m, n, math.huge, 0)
local p = ak.TreatsFor(l, m, n, j, ae.quest_treats_keep)
if p < o and ae.quest_treats and c(e, o - p) then
return false
end
if p < 1 then
as = os.clock() + ap
elseif av(i, ax, p) then
k.Log(`Fed {p} Treats to the bee in column {i.X}, row {i.Y}`)
end
return false
end
end
return nil
end
local function e(f, g)
local h = ag.EggTypes[f.Item]
local i = ak.PickBee((at(((ag.Cache() )).Honeycomb) ), (h.MutationRate or 0) > 0)
if not i then
as = os.clock() + ap
return true
end
local j = af.Console
j.Status(true, `Feeding {f.Amount} {h.DisplayName} for a quest`)
if not au(g) or not av(i, f.Item, f.Amount) then
return false
end
j.Log(`Fed {f.Amount} {h.DisplayName} to the bee in column {i.X}, row {i.Y}`)
return false
end
ac.Add("quest_items", function(f)
if os.clock() < ar then
return true
end
ar = os.clock() + ao
aj.Refresh()
local g = ag.Cache()
local h = workspace:GetServerTimeNow()
local i = os.clock() >= as and not ag.StatTools.CheckIfRoboBearChallengeIsActive(g)
if i then
local j = d(f)
if j ~= nil then
return j
end
end
local j = ak.Next(aj.State.Priority , g.Eggs, function(j)
return ag.EggTypes[j]
end, function(j)
local k = g.PlayerActiveTimes[ag.EggTypes[j].DisplayName]
return if k then h - k else nil
end, i)
if not j then
return true
elseif j.Kind == "feed" then
return e(j, f)
end
local k = ag.EggTypes[j.Item].DisplayName
local l = af.Console
l.Log(`Using {k} for a quest`)
ag.Event.PlayerActivesCommand{ Name = k }
g.PlayerActiveTimes[k] = h
return true
end, nil, { "Passive" })
local function f()
ar, as = 0, 0
ac.Cancel(
"quest_items",
ae.quest_enabled
and (
ae.quest_items
or ae.quest_feed_bees
or ae.quest_share_beans
or ae.quest_rj
or ae.quest_level_bees
),
af.Task1,
"Cancelled",
true
)
end
f()
for g, h in { "quest_items", "quest_feed_bees", "quest_share_beans", "quest_rj", "quest_level_bees" } do
ad.OnChange(h, f)
end
ad.Subscribe("quest_enabled", f)
return nil
end a.el=function()local ab=a.cache.el if not ab then ab={c=aa()}a.cache.el=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.c8()
ab.Add("anomaly", function()
local ah = ag.Current()
if not ah or not af.FieldNames[ah] then
return true
end
if ah ~= ae.FieldName then
af.Set(ah, true, true)
end
local ai = ae.Console
ai.Status(true, `Farming {ah} (anomaly)`)
return "farm"
end)
ag.Start()
local function ah()
ab.Cancel("anomaly", ad.anomaly_farm, ae.Task1, "Cancelled", true)
end
ac.OnChange("anomaly_farm", ah)
ac.OnChange("anomaly_fields_bl", ah)
ah()
return nil
end a.em=function()local ab=a.cache.em if not ab then ab={c=aa()}a.cache.em=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.t()
local ad = a.n()
local ae = a.j()
local af = ae.State
local ag = a.b()
.Players
local ah = a.ba()
local ai = a.bb()
ac.Add("follow", function(aj)
if not ah.Field or not ah.Following then
local ak = ag:FindFirstChild(af.follow)
local al = if ak and ak:IsA"Player"then ak.Character else nil
local am = if al then al:FindFirstChild"HumanoidRootPart"else nil
local an = if am and am:IsA"BasePart"then ad.Find(am.Position) else nil
if an and an ~= ah.Field and not af.follow_fields_bl[an] then
ah.Field = an
end
end
local ak = ah.Field
if ak then
if not af.follow_sprinkler_only or ab.SprinklersField ~= ak then
if ak ~= ab.FieldName then
ad.Set(ak, true)
end
local al = ab.Console			al.Status(true, "Following player in", ak)
return "farm"
elseif af.follow_sprinkler_only then
aj.IgnoreSprinklers = true
end
end
return true
end)
local function aj()
ac.Cancel("follow", af.follow ~= "None", ab.Task1, "Cancelled", true)
end
aj()
ae.OnChange("follow", function()
ah.Field = nil
ah.Following = nil
aj()
ai.Follow()
end)
return nil
end a.en=function()local ab=a.cache.en if not ab then ab={c=aa()}a.cache.en=ab end return ab.c end end do local function aa()
local ab = { "Gumdrops", "MoonCharm", "RedExtract", "BlueExtract", "Enzymes", "Oil", "Glue" }
local ac = 24
local function ad(ae, af, ag)
local ah = math.huge
for ai, aj in ae.Ingredients do
if aj.Category ~= "Eggs" then
return 0
end
ah = math.min(ah, (math.max((af[aj.Type] or 0) - ag, 0)) // aj.Amount)
end
return if ah == math.huge then 0 else ah
end
local function ae(
af,
ag,
ah,
ai
)
local aj
local ak = 0
for al, am in ab do
local an = af(am)
local ao = if an then math.min(ad(an, ag, ai), ah, ac) else 0
if ao > ak then
aj = am
ak = ao
end
if ak >= math.min(ah, ac) then
break
end
end
return aj, ak
end
local function af(ag, ah, ai)
if not ah or ah.Time <= 0 then
return 0
end
return math.clamp((ai - ag.StartTime) // ah.Time, 0, ag.Count)
end
return {
Affordable = ad,
Choose = ae,
Done = af,
}
end a.eo=function()local ab=a.cache.eo if not ab then ab={c=aa()}a.cache.eo=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.aS()
local ah = a.di()
local ai = a.eo()
local aj = a.ag()
local ak = a.b()
.ReplicatedStorage
local al = aj(ak:FindFirstChild"BlenderRecipes")
local am = 10
local an = 300
local ao = 0
local function ap(aq)	local ar, as = aq.PlaytimeAtLoad, aq.LoadTime
if type(ar) ~= "number" or type(as) ~= "number" then
return nil
end
return ar + (aq.OfflineProgressTime or 0) + workspace:GetServerTimeNow() - as
end
local function aq(ar)
local as = if al then al.Get(ar) else nil
return if as and af.StatTools.CheckReqs(nil, as.Requirements or {}) then as else nil
end
local function ar()
local as = 0
for at, au in ag.State.Priority do
if au.Type == "Craft" then
as = math.max(as, au.Left or 0)
end
end
return as
end
local function as()
local at = workspace.Toys:FindFirstChild"Blender"
local au = if at then at:FindFirstChild"Platform"else nil
return au ~= nil and au:IsA"BasePart"and ah(au.Position, "Blender")
end
ab.Add("crafting", function(at)
if os.clock() < ao then
return true
end
ao = os.clock() + am
ag.Refresh()
local au = ar()
local av= af.Cache()
local aw = ap(av)
if au <= 0 or not al or not aw then
return true
end
local ax = ae.Console
local ay= av.BlenderState
if ay then
local az = ai.Done(ay, al.Get(ay.Recipe), aw)
if az < ay.Count then
return true
end
ax.Status(nil, "Collecting", ay.Count, ay.Recipe, "from the Blender")
if not as() then
if not at.Cancelled then
ao = os.clock() + an
end
return false
end
af.Event.BlenderCommand"StopOrder"
af.SetCache("BlenderState", nil)
ax.Log("Collected", ay.Count, ay.Recipe)
return false
end
local az, aA = ai.Choose(aq, av.Eggs, au, ad.quest_craft_keep)
if not az then
ao = os.clock() + an
return true
end
ax.Status(nil, "Crafting", aA, az, "for a quest")
if not as() then
if not at.Cancelled then
ao = os.clock() + an
end
return false
end
local aB = af.Event.BlenderCommand("PlaceOrder", { Recipe = az, Count = aA })
if type(aB) == "table" then
af.SetCache("BlenderState", aB)
ax.Log(`Blending {aA} {az}, {aA * 5} minutes`)
else
ao = os.clock() + an
ax.Warn("The Blender refused", az)
end
return false
end, nil, { "Passive" })
local function at()
ao = 0
local au = ad.quest_enabled and ad.quest_craft
ab.Cancel("crafting", au, ae.Task1, "Cancelled", true)
end
at()
ac.OnChange("quest_craft", at)
ac.OnChange("quest_craft_keep", at)
ac.Subscribe("quest_enabled", at)
return nil
end a.ep=function()local ab=a.cache.ep if not ab then ab={c=aa()}a.cache.ep=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.m()
local ah = a.M().Items
local ai = a.dj()
local aj = a.d8()
local ak = a.b()
.LocalPlayer
local al = a.b()
.WaitWhile
local am = "Snowbear"
local an = 15
local ao = 300
local ap = 3600
local aq = 60
local ar = 25
local as = 0
local function at()	for au in ah.Snowbear do
if au.Parent and au:IsA"Model"then
return au
end
end
return nil
end
ab.Add("snowbear", function()
if os.clock() < as then
return true
end
as = os.clock() + an
local au = workspace.Toys:FindFirstChild(am)
local av = if au then au:FindFirstChild"Platform"else nil
if not au or not av or not av:IsA"BasePart"then
as = os.clock() + ao
return true
end
local aw = ae.Console	local ax = av.Position
local ay = at()
if not ay then
local az = ai.GetCooldown(am, au, ag.Cache())
if az > 0 then
as = os.clock() + math.min(az, ao)
return true
end
if not ai.DoToy(am, { Instance = au, Position = ax }) then
if not af.Cancelled then
as = os.clock() + ao
end
return false
end
al(function()
return not af.Cancelled and not at()
end, 8)
ay = at()
end
if not ay or af.Cancelled then
return false
end
aw.Status(nil, "Fighting", ay.Name)
local az = aj.Fight(aj.PlaceNear(ax, aq, ar), am, ay)
if az == "died" then
as = os.clock() + ap
aw.Warn"Died to the Snowbear, leaving it alone for an hour"
if ae.Humanoid.Health <= 0 then
ak.CharacterAdded:Wait()
task.wait(1)
end
elseif az ~= "stopped" then
aw.Log"The Snowbear is gone, collecting its loot"
aj.LootAround(ax)
end
return false
end, nil, { "Passive" })
local function au()
as = 0
ab.Cancel("snowbear", ad.snowbear, ae.Task1, "Cancelled", true)
end
au()
ac.OnChange("snowbear", au)
return nil
end a.eq=function()local ab=a.cache.eq if not ab then ab={c=aa()}a.cache.eq=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.di()
local ah = a.ap()
local ai = a.dM()
local aj = a.q()
local ak = 20
local al = 600
local am = 35
local an = 15
local ao = 12
local ap = 0
local function aq(ar)
local as = workspace.Toys:FindFirstChild(ar)
local at = if as then as:FindFirstChild"Platform"else nil
return at ~= nil and at:IsA"BasePart"and ag(at.Position, ar)
end
local function ar()
local as
local at = math.max(ad.condenser_hours, ao)
for au, av in aj do
local aw = ah.GetNectarHours(av)
if ad.condenser_nectars[av] and aw >= at then
as = av
at = aw
end
end
return as
end
ab.Add("machines", function(as)
if os.clock() < ap then
return true
end
ap = os.clock() + ak
local at = ae.Console
if
ad.stacker
and not ad.rbc_stacker_rbc
and ai.Available
and ae.Bees >= an
then
local au, av = ai.Next()
if au then
at.Status(nil, "Activating the Sticker Stack with", av)
if aq"Sticker Stack"then
af.Event.StickerStackActivate(au)
at.Log("Used", av, "for the Sticker Stack")
ap = os.clock() + 60
elseif not as.Cancelled then
ap = os.clock() + al
end
return false
end
end
local au = if ad.condenser and ae.Bees >= am then ar() else nil
if au then
at.Status(nil, "Condensing", au, "Nectar")
if aq"Nectar Condenser"then
af.Event.NectarCondenser(au)
at.Log("Made a", au, "Vial")
ap = os.clock() + 60
elseif not as.Cancelled then
ap = os.clock() + al
end
return false
end
return true
end, nil, { "Passive" })
local function as()
ap = 0
ab.Cancel("machines", ad.stacker or ad.condenser, ae.Task1, "Cancelled", true)
end
as()
for at, au in { "stacker", "stacker_tickets", "condenser", "condenser_nectars", "condenser_hours" } do
ac.OnChange(au, as)
end
return nil
end a.er=function()local ab=a.cache.er if not ab then ab={c=aa()}a.cache.er=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.di()
local ag = a.b()
local ah = ag.LocalPlayer
local ai = ag.WaitWhile
local aj = 15
local ak = 45
local al = 1800
local am = 0
local an= (setmetatable({}, { __mode = "k" }) )
local function ao(ap)
return (ap.Position - ae.Root.Position).Magnitude
end
local function ap()
local aq = workspace:FindFirstChild"HiddenStickers"
local ar
for as, at in if aq then aq:GetChildren() else {} do
local au = at:FindFirstChildOfClass"ClickDetector"
if not at:IsA"BasePart"or not au or au.MaxActivationDistance <= 0 then
continue
elseif os.clock() < (an[at] or 0) then
continue
end
local av = ao(at)
if not ar or av < ar.Distance then
ar = { Part = at, Click = au, Distance = av }
end
end
return ar
end
local function aq(ar)
if type(fireclickdetector) == "function" then
fireclickdetector(ar.Click)
else
firesignal(ar.Click.MouseClick, ah)
end
end
ab.Add("hidden_stickers", function(ar)
if os.clock() < am then
return true
end
local as = ap()
if not as then
am = os.clock() + aj
return true
end
local at = ae.Console
if as.Distance > ak then
at.Status(nil, "Going to a hidden sticker")
local au = af(as.Part.Position, "a hidden sticker") or ao(as.Part) <= ak
if ar.Cancelled then
return false
elseif not au then
an[as.Part] = os.clock() + al
return false
end
end
pcall(aq, as)
ai(function()
return as.Part.Parent ~= nil and not ar.Cancelled
end, 3)
if as.Part.Parent then
an[as.Part] = os.clock() + al
else
at.Log"Collected a hidden sticker"
end
return false
end, nil, { "Passive" })
local function ar()
am = 0
ab.Cancel("hidden_stickers", ad.hidden_stickers, ae.Task1, "Cancelled", true)
end
ar()
ac.OnChange("hidden_stickers", ar)
return nil
end a.es=function()local ab=a.cache.es if not ab then ab={c=aa()}a.cache.es=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.M().Items
local function ah(ai)
local aj = ag.Guiding[ai]
if aj and aj.Field then
return aj.Field
end
local ak = if ai:IsA"BasePart"then ai else ai:FindFirstChildWhichIsA("BasePart", true)
local al = if ak then af.Find(Vector3.new(ak.Position.X, ak.Position.Y, ak.Position.Z)) else nil
if aj then
aj.Field = al
end
return al
end
ab.Add("guiding", function()
for ai in ag.Guiding do
if not ai.Parent then
ag.Guiding[ai] = nil
continue
end
local aj = ah(ai)
if not aj or not af.FieldNames[aj] or ad.guidingfieldsbl[aj] then
continue
end
if ae.FieldName ~= aj then
af.Set(aj, true, true)
end
local ak = ae.Console
ak.Status(true, `Farming {aj} (Guiding Star)`)
return "farm"
end
return true
end)
local function ai()
ab.Cancel("guiding", ad.guiding, ae.Task1, "Cancelled", true)
end
ai()
ac.OnChange("guiding", ai)
ac.OnChange("guidingfieldsbl", ai)
return nil
end a.et=function()local ab=a.cache.et if not ab then ab={c=aa()}a.cache.et=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.m()
local af = a.n()
ab.Add("planter_field", function()
local ag = ad.planters_method == "Nectar"
local ah = ad.planters_manual_planter1_planter
for ai, aj in ae.GetPlanters() do
local ak = ae.PlanterTypes[aj.Type]
if aj.GrowthPercent < 1 and ak and (ag or ak.DisplayName == ah) then
local al = af.Find(aj.Pos)
if al then
if al ~= ac.FieldName then
af.Set(al, true, true)
end
local am = ac.Console
am.Status(true, `Farming {al} ({ak.DisplayName})`)
return "farm"
end
end
end
return true
end)
return nil
end a.eu=function()local ab=a.cache.eu if not ab then ab={c=aa()}a.cache.eu=ab end return ab.c end end do local function aa()
local ab= {
White = { "Dandelion Field", "Spider Field", "Coconut Field" },
Red = { "Pepper Patch", "Mushroom Field", "Strawberry Field", "Rose Field" },
Blue = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field", "Stump Field" },
Green = { "Cactus Field", "Clover Field" },
Pink = { "Strawberry Field" },
Black = { "Cactus Field" },
Yellow = { "Sunflower Field", "Pineapple Patch" },
Grey = { "Dandelion Field", "Rose Field", "Pumpkin Patch" },
Cyan = { "Stump Field", "Pumpkin Patch", "Pineapple Patch", "Blue Flower Field" },
Scarlet = { "Pepper Patch", "Mountain Top Field", "Rose Field" },
Violet = { "Rose Field", "Clover Field" },
Merigold = { "Sunflower Field", "Mountain Top Field" },
}
return ab
end a.ev=function()local ab=a.cache.ev if not ab then ab={c=aa()}a.cache.ev=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.i()
local ae = a.j()
local af = ae.State
local ag = a.aS()
local ah = ag.State
local ai = a.aQ()
.Rank
local aj = ah.Tasks
local ak = a.n()local al = ak.FieldNames
local am = a.M().Items
local an = a.m()
local ao = an.IsMobReady
local ap = an.Cache
local aq = a.dL().Equip
local ar = a.aR().CanSwitchTo
local as = a.ev()
local at= {
["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
["Coconut Field"] = { "Spider Field" },
}
local function au(av)
return al[av] == true
and (av ~= "Stump Field" or not ao"StumpSnail")
and (av ~= "Coconut Field" or not ao"CoconutCrab")
and (av ~= "Mountain Top Field" or not am.Mondo)
end
local function av(aw)
if aw then
for ax, ay in aw do
if au(ay) then
return ay
end
end
end
return nil
end
local function aw(ax)
local ay
local az
if ax == "Blue" then
ay, az = af.quest_best_blue_field, ak.ListBlue()
elseif ax == "Red" then
ay, az = af.quest_best_red_field, ak.ListRed()
elseif ax == "White" then
ay, az = af.quest_best_white_field, ak.ListWhite()
else
return nil
end
if not al[ay] then
ay = az[#az]
end
if not ay then
return nil
end
return if au(ay) then ay else av(at[ay])
end
local function ax(ay)
local az = ay.Field
if az then
return if au(az) then az else nil
end
local aA = ay.Color
if not aA then
return nil
end
if ay.Type ~= "Petals" then
return aw(aA)
end
return if aA == "Any" then af.field else av(as[aA])
end
local function ay(az)
if az.Type == "Duped" then
return "duped tokens"
elseif az.Type == "Goo" then
return "goo"
end
local aA = if az.Type == "Petals" then "petals" else "pollen"
return if az.Color then `{string.lower(az.Color)} {aA}` else aA
end
local az = 300
local aA
local aB = 0
local function aC(aD)
local b = ap().EquippedCollector
if b == aD then
return true
elseif os.clock() < aB or not b or not ar(b) then
return false
end
aq(aD)
if ap().EquippedCollector == aD then
aA = aA or b
return true
end
if not ad.Context.Cancelled then
aB = os.clock() + az
end
return false
end
local function aD()
local b = aA
if not b or os.clock() < aB then
return
end
if ap().EquippedCollector ~= b then
aq(b)
end
if ap().EquippedCollector == b then
aA = nil
else
aB = os.clock() + az
end
end
local function b()
local c= {}
for d, e in ah.List do
local f = ax(e)
if f then
table.insert(c, {
Index = d,
Field = f,
Color = if e.Type ~= "Petals" and not e.Field then e.Color else nil,
Tool = e.Tool,
Score = ag.Score(e),
Amount = e.Amount or math.huge,
Current = ag.IsCurrent(e),
})
end
end
return c
end
local function c(d)
return ak.FieldColors[d]
end
ac.Add("quests", function(d)
ag.Refresh()
table.clear(aj)
for e, f in ai(b(), c) do
local g = f.Field
local h = ah.List[f.Leader]
if f.Tool then
if not aC(f.Tool) then
if d.Cancelled then
return false
end
continue
end
else
aD()
if d.Cancelled then
return false
end
end
if g ~= ad.FieldName then
ak.Set(g, true, true)
end
for i, j in f.Matched do
local k = ah.List[j].Type
if k == "Duped" then
aj.DupedTokens = true
elseif k == "Petals" then
aj.Petals = true
aj.Blooms = af.quest_near_blooms or nil
elseif k == "Goo" and af.quest_goo_method == "Gumdrops" then
d.Gumdrops = true
ac.EnabledTasks.materials = true
end
end
ah.Current = h
local i = #f.Matched - 1
local j = if i > 0 then ` and {i} more` else ""
local k = ad.Console
k.Status(true, `Auto Quest: Collecting {ay(h)} in {g} ({h.Title}{j})`)
return "farm"
end
ah.Current = nil
aD()
return not d.Cancelled
end)
local d = a.R()
ae.OnChange("quest_ants", d)
d()
local e = a.V()
ae.OnChange("quest_near_blooms", e)
e()
local function f()
ag.Reset()
ac.Cancel("quests", af.quest_enabled, ad.Task1, "Cancelled", true)
end
for g, h in
{
"quest_enabled",
"quest_all_npcs",
"quest_rage_tokens",
"quest_best_blue_field",
"quest_best_red_field",
"quest_best_white_field",
"quest_goo_method",
"quest_tools",
"quest_xmas",
"quest_xmas_prio",
"quest_pollen",
"quest_goo",
"quest_petals",
}
do
ae.OnChange(h, f)
end
f()
return nil
end a.ew=function()local ab=a.cache.ew if not ab then ab={c=aa()}a.cache.ew=ab end return ab.c end end do local function aa()
local function ab(ac, ad)
local function ae(af)
return af.Goal - af.Current
end
local af
for ag, ah in ac do
if ae(ah) <= 0 then
continue
elseif not af then
af = ah
continue
end
local ai
if ad ~= "Lowest Pollen Needed" and ah.Tier ~= af.Tier then
ai = if ad == "Highest Level" then ah.Tier > af.Tier else ah.Tier < af.Tier
elseif ae(ah) ~= ae(af) then
ai = ae(ah) < ae(af)
else
ai = ah.Name < af.Name
end
if ai then
af = ah
end
end
return af
end
return { Choose = ab }
end a.ex=function()local ab=a.cache.ex if not ab then ab={c=aa()}a.cache.ex=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.b()
.ReplicatedStorage
local ad = a.ag()
a.ex()
local af = ad(ac:FindFirstChild"Badges")
local function ag(ah)
if not af then
return
end
local ai = ab.Cache()
for aj in af.GetSets() do
local ak, al = pcall(ab.SecureCall, af.GetSetData, ac.ClientStatTools, aj, ai)
if ak and type(al) == "table" then
ah(aj, al )
end
end
end
local function ah()
local ai = {}
ag(function(aj, ak)
if ak.Collectible then
table.insert(ai, aj)
end
end)
table.sort(ai)
return ai
end
local function ai(aj)
ab.Event.BadgeEvent("Collect", aj)
end
local function aj(ak)
local al= {}
ag(function(am, an)
local ao = if an.Set then an.Set.Task else nil
local ap = if ao then ao.Zone else nil
if ap and an.NextTier and an.GoalAmount and ak(ap) then
table.insert(al, {
Name = am,
Field = ap,
Tier = an.LastTier or 0,
Current = an.CurrentAmount or 0,
Goal = an.GoalAmount,
})
end
end)
return al
end
return {
Available = af ~= nil,
Ready = ah,
Claim = ai,
InFields = aj,
}
end a.ey=function()local ab=a.cache.ey if not ab then ab={c=aa()}a.cache.ey=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.u()
local ag = a.n()
local ah = a.ey()
local ai = a.ex()
local aj = 60
local ak = 60
local al
local am = 0
ab.Add("badges", function()
if os.clock() >= am then
am = os.clock() + aj
al = ai.Choose(
ah.InFields(function(an)
return ag.FieldNames[an] == true and not ad.badges_bl[an]
end),
ad.badges_prio
)
end
local an = al
if not an then
return true
end
if ae.FieldName ~= an.Field then
ag.Set(an.Field, true, true)
end
local ao = ae.Console
ao.Status(true, `Farming {an.Field} for the {an.Name} Badge`)
return "farm"
end)
local function an()
for ao, ap in ah.Ready() do
if not ad.badges_claim then
return
end
ah.Claim(ap)
local aq = ae.Console
if aq then
aq.Log("Claimed the next", ap, "Badge")
end
task.wait(2)
end
end
local function ao()
am = 0
ab.Cancel("badges", ad.badges, ae.Task1, "Cancelled", true)
end
local function ap()
if not ad.badges_claim then
af.Cancel"badges_claim"
elseif not af.Get"badges_claim"then
af.Add("badges_claim", function()
while true do
an()
task.wait(ak)
end
end)
end
end
ao()
ap()
for aq, ar in { "badges", "badges_bl", "badges_prio" } do
ac.OnChange(ar, ao)
end
ac.OnChange("badges_claim", ap)
return nil
end a.ez=function()local ab=a.cache.ez if not ab then ab={c=aa()}a.cache.ez=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.m()
local ah = a.M().Items
local ai = "Stump Field"
ab.Add("snail", function()
if not af.FieldNames[ai] or not ah.StumpSnail and not ag.IsMobReady"StumpSnail"then
return true
end
if ae.FieldName ~= ai then
af.Set(ai, true, true)
end
local aj = ae.Console
aj.Status(true, "Farming Stump Field and training the Stump Snail")
return "farm"
end)
local function aj()
ab.Cancel("snail", ad.snail, ae.Task1, "Cancelled", true)
end
aj()
ac.OnChange("snail", aj)
return nil
end a.eA=function()local ab=a.cache.eA if not ab then ab={c=aa()}a.cache.eA=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j().State
local ad = a.n()
local ae = a.i()
local af = a.de()
local ag = a.dg()
ab.Add("set_field", function()
local ah = af.FarmField() or ag.Choose() or ac.field
if ah ~= ae.FieldName then
ad.Set(ah, true, true)
end
local ai = ae.Console
ai.Status(true, `Farming {ah}`)
return "farm"
end)
ab.EnabledTasks.set_field = true
return true
end a.eB=function()local ab=a.cache.eB if not ab then ab={c=aa()}a.cache.eB=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j().State
local ae = a.m()
local af = ae.Cache
local ag = a.aq()
local ah = a.bF()
.Run
local ai = a.n().Find
local aj = a.dL().Equip
local ak = a.de()
local al = a.dF()
local am = a.aW()local an = am.Move
local ao = am.FarmParticle
local ap = a.aK()
.HasObstacle
local aq = a.M().Items
local ar = a.eh()
.Ready
local as = a.i()
local at = as.Context
local au = a.b()
local av = au.WaitWhile
local aw = au.RunService
local ax = au.LocalPlayer
local ay = ak.BagWatch()
local az local function aA()	local aB = ax.CoreStats.Pollen.Value
local aC = ax.CoreStats.Capacity.Value
local aD = aB / aC * 100
if ad.convert_wait then
local b = math.min(ad.convert_honey_at, 95)
if not az and aD >= b then
az = os.clock()
elseif aD < b then
az = nil
end
end
return aD
end
local function aB()
as.Humanoid.Health = 0
ax.CharacterAdded:Wait()
at.Cancelled = nil
task.wait(1)
end
local function aC(aD)
local b = ax.SpawnPos.Value.Position
local c = as.Root
local d = workspace:GetServerTimeNow()
local e = aD.Whirligig
if (not e or d - e > 180) and (b - c.Position).Magnitude > 9 then
ae.Event.PlayerActivesCommand{
Name = "Whirligig",
}
local function f()
if at.Cancelled or at.Cancelled2 then
return false
end
local g = b.X - c.Position.X
local h = b.Z - c.Position.Z
local i = g * g + h * h
return i >= 81
end
if not av(f, 4) or at.Cancelled or at.Cancelled2 then
return false
end
end
return true
end
local function aD()
if not ad.convert_balloon_bag then
return false
elseif not ad.convert_balloon_bloat then
return true
end
local b = ae.GetBuffTile"Bubble Bloat"
local c = if b then b.Obj:FindFirstChild"BG"else nil
local d = if c then c:FindFirstChild"Bar"else nil
return d ~= nil and d:IsA"Frame"and d.Size.Y.Scale > 0.8
end
local function b(
c,
d,
e,
f,
g
)
local h = as.FieldName
if not h or ae.GetBuffInfo"Festive Blessing"then
return false
end
local i = c.Eggs
local j = ad.convert_snowflake
and e >= ad.convert_snowflake_at
and (i.Snowflake or 0) > 0
and (not d.Snowflake or f - d.Snowflake> 3)
and not ae.GetBuffInfo"Cool Breeze"
local k = ad.convert_coconut_stand
and ad.convert_coconut_use
and e >= ad.convert_coconut_use_at
and (i.Coconut or 0) > 0
and (not d.Coconut or f - d.Coconut> 10)
if not (j or k) or ai(g.Position) ~= h then
return false
end
if j then
ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
d.Snowflake= f
return true
end
if k then
ae.Event.PlayerActivesCommand{ Name = "Coconut" }
d.Coconut= f
return true
end
return false
end
local function c(d, e, f)
if
d
and ad.convert_honey_mask
and not e:FindFirstChild"Honey Mask"
and not aj"Honey Mask"
then
return "restart"
end
if d and ad.convert_reset then
aB()
elseif d and ad.convert_instant and ad.convert_allowed_instants.Whirligig then
aC(f or af().PlayerActiveTimes)
end
return "balloon"
end
local d
local e = 1500
local function f(g, h)
if at.Cancelled or at.Cancelled2 then
return nil
end
local i = aA()
local j = if g then af() else nil
local k = if j then j.PlayerActiveTimes else nil
local l = workspace:GetServerTimeNow()
if k then
local m = k["Micro-Converter"]
local n = k.Coconut
if m and l - m < 5 or n and l - n < 10 then
return nil
end
end
local m = as.Character
local n = as.Root
if j and k and b(j, k, i, l, n) then
return nil
end
local o = ax.CoreStats
local p = ad.convert_after_boost
and ai(n.Position) ~= nil
and ay(o.Pollen.Value, o.Capacity.Value, os.clock())
if
g
and (
ae.GetBuffInfo"Festive Blessing"
or not p
and (ad.pop_star and (ae.GetBuffInfo"Pop Star Aura"or ae.GetBuffInfo
"Tidal Surge"
) or ad.scorching and ae.GetBuffInfo"Scorching Star Aura"or ad.gummy_star and ae.GetBuffInfo
"Gummy Star Aura"
)
)
then
return nil
end
if g and not h and not p and ak.DelayConvert() then
return nil
end
if h and i > 0 then
return "honey"
end
local q = if ad.convert_balloon then af().HiveBalloon else nil
if not q or d and os.clock() - d > e then
d = nil
end
if h and d then
return "balloon"
end
if h and ak.DelayConvert() then
return nil
end
if h and q and aD() then
return "balloon"
end
if q and (d or al.Wanted()) then
d = d or os.clock()
return c(g, m, k)
end
if ad.convert_wait and (not az or os.clock() - az < ad.convert_wait_time) then
return nil
end
if
(q or ad.convert_honey)
and i >= ad.convert_honey_at
and (
not ad.convert_field
or az == 0
or as.FieldName and ai(n.Position) == as.FieldName
or (n.Position - ag.MasterRoomShop).Magnitude < 20
)
then
if q and aD() then
return c(g, m, k)
end
if ad.convert_honey and not ae.GetBuffInfo"Festive Blessing"then
if g and ar() then
return "wreath"
end
if ad.convert_reset then
aB()
end
return "honey"
end
end
return nil
end
local g = 70
local function h()
local i = as.Root.Position
for j, k in aq.FestiveGift do
local l = aq.TokensIdMap[j]
local m = (k - i).Magnitude
if not l or l.End < os.clock() then
aq.FestiveGift[j] = nil
continue
elseif m > g or l.End - os.clock() < m / as.Humanoid.WalkSpeed + 0.5 then
continue
elseif math.abs(k.Y - i.Y) > 8 or ap(i, k) then
continue
end
local n = as.Console
n.Status(true, "Collecting a Festive Gift")
ao(k, 3, l.Bucket1, j, true)
aq.FestiveGift[j] = nil
return not at.Cancelled and not at.Cancelled2
end
return true
end
local i
ac.Add("convert", function(j, k)
if not i then
i = ax.Honeycomb.Value
end
if not i or (not k and not ad.convert_honey and not ad.convert_balloon) then
return true
end
local l = i.Phase
local m = i.Platform.Value
local n = f(true, l.Value ~= "Idle")
if not n and not k then
return true
elseif n == "restart" then
return false
elseif n == "wreath" and not k then
ac.EnabledTasks.wreath = true
return false
end
local o = as.Console
o.Status(true, "Converting", if k then "honey for rbc" else n)
while f(nil, true) and aw.Heartbeat:Wait() do
if not an(ax.SpawnPos.Value.Position, "Hive") then
return false
end
if ad.convert_balloon and ad.convert_enzymes and af().HiveBalloon then
ah(j, { Skip = true, Enzymes = true })
end
if ad.convert_cool_breeze and not ae.GetBuffInfo"Cool Breeze"then
local p = af()
local q = p.PlayerActiveTimes
local r = workspace:GetServerTimeNow()
if (p.Eggs.Snowflake or 0) > 0 and (not q.Snowflake or r - q.Snowflake> 3) then
ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
q.Snowflake= r
end
end
if m and l.Value == "Idle" then
ae.Button("Hives", nil, ax, m)
av(function()
return l.Value == "Idle"
end, 2)
if l.Value == "Idle" then
o.Error"Failed to press convert button"
end
end
if ad.convert_festive_gift and not h() then
return false
end
av(function()
return not at.Cancelled
end, 1)
end
if not ak.DelayConvert() then
av(function()
return not at.Cancelled
end, 5)
end
return not at.Cancelled
end, true, { "ComboField", "IgnoreField", "IgnoreConvert" })
ac.EnabledTasks.convert = true
return nil
end a.eC=function()local ab=a.cache.eC if not ab then ab={c=aa()}a.cache.eC=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.dL().Equip
local ad = a.i()
local ae = a.j()
local af = ae.State
ab.Add("mask", function(ag)
local ah = af.convert_default_mask
local ai = ad.Character
local aj = not ai:FindFirstChild(ah) and not ac(ah)
return not aj
end, true, { "ComboField", "IgnoreMask" })
local function ag()
local ah = af.convert_honey_mask or af.convert_honey_mask_wreath
ab.Cancel("mask", ah, ad.Task2, "Cancelled2", true)
end
ag()
ae.OnChange("convert_honey_mask", ag)
ae.OnChange("convert_honey_mask_wreath", ag)
return nil
end a.eD=function()local ab=a.cache.eD if not ab then ab={c=aa()}a.cache.eD=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.aW()
local ae = a.aO().Pathfind
local af = a.n()
ab.Add("movetofield", function(ag)
local ah = ac.Root
local ai = ah.Position
local aj = ac.FieldName
local ak = ac.FieldPosition
if not aj or not ak then
return false
end
if af.Find(ai) == aj then
return true
end
if not ad.GummyLeave() then
return false
end
if aj == "Coconut Field" then
ak += Vector3.new(0, 0, -10)
end
if not ae(ak, aj) then
return false
end
return af.Find(ah.Position) == aj
end, true, { "IgnoreField" })
ab.EnabledTasks.movetofield = true
return nil
end a.eE=function()local ab=a.cache.eE if not ab then ab={c=aa()}a.cache.eE=ab end return ab.c end end do local function aa()a.g()
return function(ac)
local ad = ac.Avoid or {}
ac.Avoid = ad
ac.IgnoreMask = true
ac.IgnoreMats = true
ac.IgnoreConvert = true
ac.IgnoreSprinklers = true
ac.IgnoreAvoidMobs = true
ac.IgnoreStatus = true
return ad
end
end a.eF=function()local ab=a.cache.eF if not ab then ab={c=aa()}a.cache.eF=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.M().Items
local af = a.bF()
.Run
local ag = a.eF()
local ah = a.dW()
local ai = 40
local aj
ab.Add("avoidmondo", function(ak)
if ac.FieldName ~= "Mountain Top Field" then
aj = nil
return true
end
local al = ae.Mondo
if not al then
ab.EnabledTasks.avoidmondo = nil
aj = nil
return true
end
if not aj or not aj.Parent then
local am = al:FindFirstChild"HumanoidRootPart"
aj = if am and am:IsA"BasePart"then am else nil
end
if not aj then
return true
end
local am = if ad.stingers then ad.stingers_wl["Mondo Chick"] else nil
local an = if ad.starsaw then ad.starsaw_wl["Mondo Chick"] else nil
if am or an then
af(ak, {
Skip = true,
Stingers = am,
StarSaw = an,
})
end
local ao = ag(ak)
ao[aj] = ai
ak.AvoidMob = aj
ak.Range = nil
return ah(aj, ai)
end, true, { "IgnoreField" })
return nil
end a.eG=function()local ab=a.cache.eG if not ab then ab={c=aa()}a.cache.eG=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.M().Items
local af = a.b()
.LocalPlayer
local ag = a.bF()
.Run
local ah = a.eF()
local ai
ab.Add("avoidsnail", function(aj)
local ak = ae.StumpSnail
if not ak then
ab.EnabledTasks.avoidsnail = nil
ai = nil
return true
end
if ac.FieldName ~= "Stump Field" then
ai = nil
return true
end
if ai and not ai.Parent then
ai = nil
end
if not ai then
local al = ak:FindFirstChild"Target"		local am = ak:FindFirstChild"HumanoidRootPart"
if am and am:IsA"BasePart"and al and al:IsA"ObjectValue"then
local an = al.Value
if an and an.Name == af.Name then
ai = am
end
end
end
if not ai then
return true
end
local al = if ad.stingers then ad.stingers_wl["Stump Snail"] else nil
local am = if ad.starsaw then ad.starsaw_wl["Stump Snail"] else nil
if al or am then
ag(aj, {
Skip = true,
Stingers = al,
StarSaw = am,
})
end
local an = ah(aj)
an[ai] = 25
aj.Range = nil
return true
end, true, { "IgnoreField" })
return nil
end a.eH=function()local ab=a.cache.eH if not ab then ab={c=aa()}a.cache.eH=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.n()
local ae = a.M().Items
local af = a.d9()
local ag = a.h()
local ah = a.j().State
local ai = a.b()
.RunService
ag.Add("viciousSpikes", ai.PreSimulation:Connect(function()
local aj = ae.Vicious
if not aj or not ac.Active or not ah.autofarm or not next(ae.Avoid) then return end
local ak, al = ac.Root, ac.Humanoid
if not ak or not al or al.Health <= 0 or al.Sit then return end
local am = ak.Position
local an = ad.Find(am)
if not an or an ~= (ad.Find(aj.Root.Position) or aj.Field) then return end
local ao = af(am, an, ae.Avoid)
if not ao then return end
if ac.Task2 then ac.Context.Cancelled2 = true end
al:Move(ao, false)
end))
ab.Add("avoidvicious", function(aj)
local ak = ae.Vicious
if not ak then
ab.EnabledTasks.avoidvicious = nil
return true
end
if not ak.Instance.Parent or not ak.Root.Parent then return true end
local al = ad.Find(ak.Root.Position) or ak.Field
if al ~= ac.FieldName or ad.Find(ac.Root.Position) ~= al then return true end
local am = aj.Avoid or {}
aj.Avoid = am
am[ak.Root] = 12
for an, ao in ae.Avoid do
am[an] = ao
end
local an = af(ac.Root.Position, al, ae.Avoid) or af(ac.Root.Position, al, am)
if an then
ac.Humanoid:Move(an, false)
return false
end
return true
end, true, { "IgnoreField" })
return nil
end a.eI=function()local ab=a.cache.eI if not ab then ab={c=aa()}a.cache.eI=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.i()
local ae = a.eF()
local af = a.M().Items.Aphid
local ag
local ah
ac.Add("avoidaphid", function(ai)
if ag and ah and (not ag.Parent or ah.Field ~= ad.FieldName) then
ag = nil
ah = nil
end
if not ag then
for aj, ak in af do
if ak.Field == ad.FieldName then
ag = aj
ah = ak
break
end
end
end
local aj = ag
local ak = ah
if not aj or not ak then
return true
end
local al = ae(ai)
al[ak.Root] = 20
ai.Origin = ak.Root.Position
ai.Range = 60
return true
end, true, { "IgnoreField" })
return nil
end a.eJ=function()local ab=a.cache.eJ if not ab then ab={c=aa()}a.cache.eJ=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.j()
local ad = ac.State
local ae = a.i()
local af = a.M().Items
local ag = a.n()
local ah = a.eb()
local ai = a.d9()
ab.Add("avoidmobs", function(aj)
local ak = ae.FieldName
if not ak or not next(af.Mob) or ag.Find(ae.Root.Position) ~= ak then
return true
end
local al = ah()
if not al then
return true
end
local am = aj.Avoid or {}
aj.Avoid = am
for an, ao in al do
am[an] = math.max(am[an] or 0, ao)
end
local an = ai(ae.Root.Position, ak, am)
if an then
ae.Humanoid:Move(an, false)
return false
end
return true
end, true, { "IgnoreField", "IgnoreAvoidMobs" })
local function aj()
ab.EnabledTasks.avoidmobs = ad.avoid_mobs or nil
end
aj()
ac.OnChange("avoid_mobs", aj)
return nil
end a.eK=function()local ab=a.cache.eK if not ab then ab={c=aa()}a.cache.eK=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
.RunService
return function(
ae,
af,
ag,
ah,
ai)
local aj, ak = ac.Root, ac.Humanoid
local al = aj.Position
local am = os.clock()
local an = 0
while true do
if ae.Cancelled or ae.Cancelled2 or not af[ag] then
return false
end
local ao = aj.Position
local ap = ag.X - ao.X
local aq = ag.Z - ao.Z
local ar = ap * ap + aq * aq
if ar < ah then
break
end
ak:Move(Vector3.new(ap, 0, aq).Unit, false)
local as = ad.PreRender:Wait()
local at = aj.Position
local au = at - al
if os.clock() - am > 0.2 and au:Dot(au) < 0.01 then
an += as
if an > 0.1 then
return true
end
else
al = at
an = 0
end
end
while not ae.Cancelled and not ae.Cancelled2 and af[ag] do
if ai then
ak:Move(Vector3.zero, false)
ad.PreRender:Wait()
else
ad.Heartbeat:Wait()
end
end
return true
end
end a.eL=function()local ab=a.cache.eL if not ab then ab={c=aa()}a.cache.eL=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.M().Items.ComboCoconut
local af = a.x()
local ag = a.d6()
local ah = a.m()
.GetBuffInfo
local ai = a.eL()
ab.Add("combo", function(aj, ak)
if not next(ae) then
ab.EnabledTasks.combo = nil
return true
end
local al = ac.FieldName
if not al then return false end
if ad.combo_amount < 100 then
local am, an = ah"Coconut Combo"
if am and an and workspace:GetServerTimeNow() - am < 10 and an >= ad.combo_amount then
return true
end
end
local am = ac.Humanoid.WalkSpeed
local an = ac.Root.Position
local ao = os.clock()
local ap
for aq, ar in ae do
if af(aq, ar, ae, aq) ~= al then
continue
end
if ak then
local as = aq.X - an.X
local at = aq.Z - an.Z
local au = as * as + at * at
local av = math.sqrt(au) / am
local aw = ao + av
if ar.End - aw > 1 then
continue
end
end
if aj.Avoid and ag(aj.Avoid, an, aq) then
continue
end
ap = aq
break
end
if not ap then
return true
end
return ai(aj, ae, ap, 64, ak)
end, true, { "Loot", "NoWait" })
return nil
end a.eM=function()local ab=a.cache.eM if not ab then ab={c=aa()}a.cache.eM=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.j()
local ae = ad.State
local af = a.i()
local ag = a.M().Items
local ah = a.m()
.GetBuffInfo
local ai = a.x()
local aj = a.aW().FarmParticle
local ak = a.d6()
local al = 30
local am = 2
ac.Add("markstand", function(an)
local ao = af.FieldName
if
not ao
or an.XFlame
or ah"Scorching Star Aura"		or ag.Scorching and ag.Scorching >= al
then
return true
end
local ap = af.Root.Position
local aq
local ar = math.huge
for as in ag.PreciseMark do
local at = ag.Mark[as]
if not at or ai(at.Position, at, ag.Mark, as) ~= ao then
continue
end
local au, av = at.Position.X - ap.X, at.Position.Z - ap.Z
local aw = au * au + av * av
if aw < ar then
aq = at
ar = aw
end
end
if not aq then
return true
end
local as = math.max(aq.Radius - am, 2)
an.Origin = aq.Position
an.Range = as
if ar <= as * as or an.Avoid and ak(an.Avoid, ap, aq.Position) then
return true
end
return aj(aq.Position, math.max(as * 0.6, 2))
end, true, { "Loot", "Range", "Origin" })
local function an()
ac.EnabledTasks.markstand = ae.precise_mark_stand or nil
end
an()
ad.Subscribe("precise_mark_stand", an)
return nil
end a.eN=function()local ab=a.cache.eN if not ab then ab={c=aa()}a.cache.eN=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.ba()
local af = a.v()
local ag = a.aW().FarmParticle
local ah = a.m()
local ai = ah.Event
local aj = ah.Cache
local ak= {
["Silver Soakers"] = {
Vector3.new(-12, 0, -12),
Vector3.new(12, 0, 12),
},
["Golden Gushers"] = {
Vector3.new(12, 0, -12),
Vector3.new(-16, 0, -12),
Vector3.new(0, 0, 12),
},
["Diamond Drenchers"] = {
Vector3.new(-16, 0, 0),
Vector3.new(16, 0, 0),
Vector3.new(0, 0, 16),
Vector3.new(0, 0, -16),
},
}
ab.Add("sprinklers", function(al)
local am = ac.FieldName
local an = ac.FieldPosition
if not am or not an then
return true
end
local ao = ad.follow ~= "None" and ad.follow_sprinkler_only
if ac.SprinklersField == am or ao and ae.Field ~= am then
return true
end
local ap = aj().EquippedSprinkler
local aq
if al.OneSprinkler and al.Origin then
aq = { al.Origin }
elseif ap == "The Supreme Saturator" or ap == "Basic Sprinkler" then
aq = { an }
else
local ar = if ap then ak[ap] else nil
if not ar then return true end
aq = {}
for as, at in ar do
aq[as] = an + at
end
end
local ar = #aq
for as, at in aq do
if al.Cancelled or al.Cancelled2 or not ag(at, 4) then
return false
end
task.wait(0.1)
if as > 1 then
af.Jump()
task.wait(0.2)
end
af.WaitUntilLanded(ac.Character, ac.Humanoid)
if al.Cancelled or al.Cancelled2 then
return false
end
ai.PlayerActivesCommand{
Name = "Sprinkler Builder",
}
if as < ar then
task.wait(0.8)
end
end
ac.SprinklersField = am
return true
end, true, { "ComboField", "Loot", "IgnoreSprinklers" })
return nil
end a.eO=function()local ab=a.cache.eO if not ab then ab={c=aa()}a.cache.eO=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.bF()
.Run
local ad = a.i()
local ae = a.j()local af = ae.State
ab.Add("materials", function(ag)
if not af.materials and not ag.Gumdrops then
ab.EnabledTasks.materials = nil
return true
end
return ac(ag, {
Gumdrops = ag.Gumdrops,
})
end, true, { "IgnoreMats" })
local function ag()
ab.Cancel("materials", af.materials, ad.Task2, "Cancelled2", true)
end
ag()
ae.OnChange("materials", ag)
return nil
end a.eP=function()local ab=a.cache.eP if not ab then ab={c=aa()}a.cache.eP=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.j().State
local ae = a.M().Items
local af = a.m()
local ag = a.aT()
local ah = a.G()
local ai = a.x()
local aj = a.cT()
local ak = a.d6()
local al = 15
local am = 24
local function an()
if ad.precise then
return true
elseif not ad.rbc_precise then
return false
end
local ao = ag.Active(af.Cache())
return ao ~= nil and ao.Round >= ad.rbc_precise_min
end
local function ao()
local ap, aq = af.GetBuffInfo"Precision"
return ah.NeedsPrecision(ap, aq, workspace:GetServerTimeNow(), ae.PreciseGap)
end
local function ap()
local aq, ar = af.GetBuffInfo"Precision"
return ah.CanSpareForMark(aq, ar, workspace:GetServerTimeNow(), ae.PreciseGap)
end
local function aq(ar, as)
local at = ac.Root.Position
local au = os.clock()
local av= {}
local aw= {}
for ax, ay in ae.Precise do
if ay.Touched or ay.Field ~= as or ae.PreciseConfirm.Waiting(ax, au) then
continue
end
local az = ay.Position
local aA = ae.PreciseGroup[ax] or 0
aw[aA] = (aw[aA] or 0) + 1
if ar.XFlame and not aj(az, ar.Origin, ar.Range) then
continue
end
table.insert(av, { ID = ax, Group = aA, X = az.X, Z = az.Z, Left = ay.End - au })
end
if #av == 0 then
return nil, nil
end
local ax = ar.Avoid
local ay = if ax
then function(ay, az, aA, aB)
return ak(ax, Vector3.new(ay, at.Y, az), Vector3.new(aA, at.Y, aB))
end
else nil
local az = ah.Route(at.X, at.Z, ac.Humanoid.WalkSpeed, av, aw, ay)
local aA = az[1]
local aB = if aA then ae.Precise[aA] else nil
return aA, if aB then aB.Position else nil
end
local function ar(as)
local at, au, av = ac.FieldName, ac.FieldPosition, ac.FieldSize
if not at or not au or not av then
return nil
end
local aw= {}
local ax = ae.Flame
for ay, az in ax do
if ai(ay, az, ax, ay) == at and aj(ay, as.Origin, as.Range) then
table.insert(aw, { X = ay.X, Z = ay.Z })
if #aw == am then
break
end
end
end
local ay = ac.Root.Position
local az, aA = av.X / 2, av.Z / 2
local aB = ah.BestSpot(aw, al, function(aB, aC)
return math.abs(aB - au.X) <= az
and math.abs(aC - au.Z) <= aA
and not (as.Avoid and ak(as.Avoid, ay, Vector3.new(aB, ay.Y, aC)))
end)
return if aB then Vector3.new(aB.X, 0, aB.Z) else nil
end
return {
WantsPrecise = an,
NeedsPrecision = ao,
CanSpareForMark = ap,
NextTarget = aq,
FlameSpot = ar,
}
end a.eQ=function()local ab=a.cache.eQ if not ab then ab={c=aa()}a.cache.eQ=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items
local ae = a.eQ()
local af = a.d6()
local ag = a.j().State
local ah = a.m()
.GetBuffInfo
local ai = a.aW().FarmParticle
ab.Add("xflame", function(aj)
local ak = ac.FieldName
if not ak then
return false
end
local al, am =ah"Scorching Star Aura"
if not am or ag.scorching_score ~= 0 and am > ag.scorching_score then
return true
end
local an, ao = ah"Precision"
local ap = an ~= nil and ao == 10 and ae.WantsPrecise() and ae.NeedsPrecision()
if ap then
if ab.EnabledTasks.precise then
local aq = ad.Precise
if not next(aq) then
ab.EnabledTasks.preciseavoid = nil
ab.EnabledTasks.precisemaintain = nil
ab.EnabledTasks.precise = nil
else
local ar, as = ae.NextTarget(aj, ak)
if ar and as then
ai(as, 2, aq, ar, nil, true)
return false
end
end
end
local aq = ad.Field[ak]
if not aq then
return false
end
local ar = aq.BuffToken
local as = ac.Root.Position
local at
local au, av
for aw, ax in ar do
local ay = ax.Pos
if ax.Name ~= "Precision" or not aj.IgnoreHeight and math.abs(ay.Y - as.Y) > 6 then
continue
end
local az = ay.X - as.X
local aA = ay.Z - as.Z
local aB = az * az + aA * aA
if av and aB >= av or aj.Avoid and af(aj.Avoid, as, ay) then
continue
end
at = aw
au = ay
av = aB
end
if au and not ai(au, 4, ar, at, true) then
return true
end
end
local aq = ae.FlameSpot(aj)
return if aq then ai(aq, 5) else true
end, true, { "Loot" })
return nil
end a.eR=function()local ab=a.cache.eR if not ab then ab={c=aa()}a.cache.eR=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items
local ae = ad.Precise
local af = a.j().State
local ag = a.d6()
local ah = a.aW().FarmParticle
local ai = a.m()
.GetBuffInfo
local aj = a.b()
.WaitWhile
ab.Add("xflamelineup", function(ak)
local al = ac.FieldName
local am = ac.FieldPosition
if not al or not am then
return false
end
local an = ad.XFlame
local ao = ad.Scorching
if
not an or an < 18
or not ai"Scorching Star Aura"and (not ao or ao < af.xflame_tokens)
then
return true
end
local ap = if an >= 22 then 30 else 40
ak.Range = ap
ak.Origin = am
ak.XFlame = true
if not ab.EnabledTasks.precise then
return true
end
if not next(ae) then
ab.EnabledTasks.preciseavoid = nil
ab.EnabledTasks.precisemaintain = nil
ab.EnabledTasks.precise = nil
return false
end
local aq = ac.Humanoid.WalkSpeed
local ar = ac.Root.Position
local as
local at, au
for av, aw in ae do
if aw.Field ~= al then
continue
end
local ax = aw.Position
local ay = ax.X - am.X
local az = ax.Z - am.Z
local aA = ay * ay + az * az
local aB = Vector3.new(ax.X - ar.X, 0, ax.Z - ar.Z).Magnitude
if aw.End - os.clock() - 0.5 < aB / aq then
continue
end
if
au and aA >= au
or aA > ap * ap
or ak.Avoid and ag(ak.Avoid, ar, ax)
then
continue
end
as = av
at = ax
au = aA
end
if not at or not as or not ah(at, 2, ae, as) then
return true
end
ad.PreciseConfirm.Reached(as, os.clock())
aj(function()
return not ak.Cancelled and not ak.Cancelled2 and as ~= nil and ae[as] ~= nil
end, 4)
return true
end, true, { "Avoid", "Loot", "Range", "Origin" })
return nil
end a.eS=function()local ab=a.cache.eS if not ab then ab={c=aa()}a.cache.eS=ab end return ab.c end end do local function aa()local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.m()
.GetBuffInfo
local af = a.M().Items
local ag = af.PreciseConfirm
local ah = af.PreciseGroup
local ai = af.Precise
local aj = a.cT()
local ak = a.d6()
local al = a.eQ()
local am = a.b()
local an = am.LocalPlayer.CoreStats
local ao = an.Capacity
local ap = an.Pollen
ab.Add("preciseavoid", function(aq)
if not next(ai) then
ab.EnabledTasks.preciseavoid = nil
ab.EnabledTasks.precisemaintain = nil
ab.EnabledTasks.precise = nil
return false
end
local ar = ac.FieldName
if not ar then return false end
local as = ad.convert_precise_stand
and ap.Value / ao.Value * 100 >= ad.convert_precise_stand_at
local at = al.WantsPrecise()
if not at and not as then
return true
end
local au = if ad.scorching then ae"Scorching Star Aura"else nil
if au then
local av = 0
for aw in af.PreciseMark do
av += 1
end
if av < 3 then
au = false
end
end
local av = not au and ad.precise_mark and al.CanSpareForMark()
if not av then
local aw, ax = al.NextTarget(aq, ar)
if aw and ax then
aq.Precise = { ID = aw, Action = "Collect", Pos = ax }
end
return true
end
local aw = ac.Humanoid.WalkSpeed
local ax = ac.Root.Position
local ay, az
local aA, aB
for aC, aD in ai do
if aD.Touched or aD.Field ~= ar or ag.Waiting(aC, os.clock()) then
continue
end
local b
local c = 0
local d = ah[aC]
for e, f in ah do
if d == f then
c += 1
local g = ai[e]
if g and not g.Mark and g.Touched then
b = "Collect"
end
end
end
if not b then
if c == 3 and aD.Mark then
b = "Purple"
else
local e = aq.Avoid or {}
aq.Avoid = e
e[aD.Position] = 8
end
end
if b then
local e = aD.Position
local f = e.X - ax.X
local g = e.Z - ax.Z
local h = f * f + g * g
if aD.End - os.clock() - 0.5 < math.sqrt(h) / aw then
continue
end
if
aB and h >= aB
or aq.XFlame and not aj(e, aq.Origin, aq.Range)
or aq.Avoid and ak(aq.Avoid, ax, e)
then
continue
end
ay = aC
aA = e
aB = h
az = b
end
end
if ay and az and aA then
aq.Precise = {
ID = ay,
Action = az,
Pos = aA,
}
end
return true
end, true, { "Loot" })
return nil
end a.eT=function()local ab=a.cache.eT if not ab then ab={c=aa()}a.cache.eT=ab end return ab.c end end do local function aa()local ab = a.t()
local ac = a.i()
local ad = a.eQ()
ab.Add("precisemaintain", function(ae)
if not ae.Precise then
return true
end
if not ad.NeedsPrecision() then
return true
end
for af, ag in ab.Fallback do
if ag.Name == "precise" then
ac.Task2 = ag
return ag.FN(ae)
end
end
return true
end, true, { "Loot" })
return nil
end a.eU=function()local ab=a.cache.eU if not ab then ab={c=aa()}a.cache.eU=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.eL()
local ae = a.x()
local af = a.cT()
local ag = a.d6()
local function ah(ai, aj)
local ak, al = aj.X - ai.X, aj.Z - ai.Z
return math.sqrt(ak * ak + al * al)
end
local function ai(aj, ak, al)
return ak < aj.ArriveTime and (not al or aj.EndTime - ak <= 1)
end
local function aj(ak, al, am, an)
return ak > am or (ak == am and al < an)
end
return function(
ak,
al,
am,
an,
ao,
ap,
aq,
ar
)
local as = math.sqrt(ao)
while not ak.Cancelled and not ak.Cancelled2 do
local at = ac.Root.Position
local au = ac.Humanoid.WalkSpeed
local av = os.clock()
local aw = ak.Avoid
local ax= {}
for ay, az in al do
local aA = math.min(az.Start + an, az.End)
if aA <= av or (ap and not af(ay, ak.Origin, ak.Range)) then
continue
end
if ae(ay, az, al, ay) == am then
ax[#ax + 1] = { Pos = ay, ArriveTime = aA, EndTime = az.End }
end
end
table.sort(ax, function(ay, az)
return ay.EndTime < az.EndTime
end)
local ay = #ax
local az, aA, aB = 0, math.huge, math.huge
local aC = table.create(ay, 1)
local aD = table.create(ay, 0)
local b
for c = ay, 1, -1 do
local d = ax[c]
local e = d.Pos
local f = d.EndTime
local g = 1
if au > 0 then
for h = c + 1, ay do
local i = ax[h]
if i.ArriveTime <= d.EndTime then
continue
end
local j = 1 + aC[h]
local k = aD[h]
if not aj(j, k, g, f) then
continue
end
local l = ah(e, i.Pos)
local m = d.EndTime + l / au
if
not ai(i, m, aq)
or aw and ag(aw, e, i.Pos)
then
continue
end
g = j
f = k
end
end
aC[c] = g
aD[c] = f
if aj(az, aA, g, f) then
continue
end
local h = az == g and aA == f
local i = ah(at, e)
local j = if i < as
then av
elseif au > 0 then av + (i - as + 0.1) / au
else math.huge
if
not ai(d, j, aq)
or (h and j >= aB)
or aw and ag(aw, at, e)
then
continue
end
b = e
az = g
aA = f
aB = j
end
if not b then
return true
end
if ar then
ak.Priority = ar
end
if not ad(ak, al, b, ao, aq) then
return false
end
end
return true
end
end a.eV=function()local ab=a.cache.eV if not ab then ab={c=aa()}a.cache.eV=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items.Shower
local ae = a.eV()
ab.Add("showers", function(af, ag)
if not next(ad) then
ab.EnabledTasks.showers = nil
return true
end
local ah = ac.FieldName
if not ah then return false end
return ae(af, ad, ah, 5, 25, true, ag)
end, true, { "Loot", "NoWait" })
return nil
end a.eW=function()local ab=a.cache.eW if not ab then ab={c=aa()}a.cache.eW=ab end return ab.c end end do local function aa()a.g()
local ac = 3
local ad = (ac * 2) ^ 2
local ae = 1
local function af(ag, ah, ai)
ag[ah][ai] = ""
ag[ai][ah] = ""
end
local function ag(ah, ai)
local aj = if ai > ac then ai - ac else ai
local ak = aj // ac
local al = ah - (ak * ac) * 0.5
return al, ak + 1
end
local function ah(ai, aj)
local ak, al, am = aj.X, aj.Y, aj.Z
for an, ao in ai do
local ap = ao.X - ak
local aq = ao.Y - al
local ar = ao.Z - am
if ap * ap + aq * aq + ar * ar < ao.RadiusSquared then
return true
end
end
return false
end
return function(ai, aj, ak)
local al, am = ag(ai.X, aj.X)
local an, ao = ag(ai.Z, aj.Z)
local ap = math.floor(ai.Y - aj.Y * 0.5 + ae)
local aq= {}
local ar= {}
local as= {}
local at= {}
if ak then
for au, av in ak do
local aw = if typeof(au) == "Vector3" then au else au.Position
table.insert(at, {
X = aw.X,
Y = aw.Y,
Z = aw.Z,
RadiusSquared = av * av,
})
end
end
local au = #at > 0
local av = 1
for aw = 1, am do
local ax = math.floor(al + ac * (aw - 1))
local ay= {}
for az = 1, ao do
local aA = math.floor(an + ac * (az - 1))
local aB = Vector3.new(ax, ap, aA)
if not au or not ah(at, aB) then
local aC = av
av += 1
aq[aC] = aB
ar[aC] = {}
ay[az] = aC
end
end
as[aw] = ay
end
for aw = 1, am do
local ax = as[aw - 1]
local ay = as[aw]
local az = as[aw + 1]
for aA = 1, ao do
local aB = ay[aA]
if not aB then continue end
local aC = ay[aA + 1]
if aC then
af(ar, aB, aC)
end
if az then
local aD = az[aA]
if aD then
af(ar, aB, aD)
end
local b = az[aA + 1]
if b then
af(ar, aB, b)
end
end
if ax then
local aD = ax[aA + 1]
if aD then
af(ar, aB, aD)
end
end
end
end
local aw= {}
local ax = 0
for ay = 1, am do
local az = as[ay]
local aA = ay == 1 or ay == am
for aB = 1, ao do
local aC = az[aB]
if not aC then continue end
if not next(ar[aC]) then
aq[aC] = nil
ar[aC] = nil
elseif aA or aB == 1 or aB == ao then
ax += 1
aw[ax] = aC
end
end
end
for ay = 1, ax - 1 do
local az = aw[ay]
local aA = ar[az]
local aB = aq[az]
local aC, aD, b = aB.X, aB.Y, aB.Z
for c = ay + 1, ax do
local d = aw[c]
if not aA[d] then
local e = aq[d]
local f = e.X - aC
local g = e.Y - aD
local h = e.Z - b
if f * f + g * g + h * h < ad then
af(ar, az, d)
end
end
end
end
return aq, ar
end
end a.eX=function()local ab=a.cache.eX if not ab then ab={c=aa()}a.cache.eX=ab end return ab.c end end do local function aa()a.g()
local ac = a.eX()
local ad
local function ae(af, ag, ah, ai)
if af.FieldPosition ~= ag or af.FieldSize ~= ah then
return false
end
local aj = 0
if ai then
for ak, al in ai do
aj += 1
if
af.Avoid[ak] ~= al
or typeof(ak) ~= "Vector3" and af.Positions[ak] ~= ak.Position
then
return false
end
end
end
return aj == af.AvoidCount
end
return function(af, ag, ah)
local ai = ad
if ai and ae(ai, af, ag, ah) then
return ai
end
local aj= {}
local ak = 0
if ah then
for al in ah do
ak += 1
if typeof(al) ~= "Vector3" then
aj[al] = al.Position
end
end
end
local al, am = ac(af, ag, ah)
local an = {}
for ao in al do
table.insert(an, ao)
end
local ao= {
FieldPosition = af,
FieldSize = ag,
Avoid = if ah then table.clone(ah) else {},
Positions = aj,
AvoidCount = ak,
Waypoints = al,
Connections = am,
PointIds = an,
}
ad = ao
return ao
end
end a.eY=function()local ab=a.cache.eY if not ab then ab={c=aa()}a.cache.eY=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.aW().FarmParticle
local af = a.d6()
local ag = a.M().Items
local ah = ag.Precise
local ai = ag.PreciseConfirm
local aj = a.eY()
local ak = a.aO().GetPath
local al = a.m()
.GetBuffInfo
local am = a.b()
local an = am.RunService
local ao = am.WaitWhile
local ap = am.LocalPlayer.CoreStats
local aq = ap.Capacity
local ar = ap.Pollen
local as = 2
ab.Add("precise", function(at)
local au = at.Precise
if not au then
return true
end
local av = ad.convert_precise_stand
and ar.Value / aq.Value * 100 >= ad.convert_precise_stand_at
local aw = au.ID
local ax = au.Pos
if au.Action == "Purple" then
local ay = ac.FieldPosition
local az = ac.FieldSize
if not ay or not az then
return true
end
local aA = aj(ay, az, at.Avoid)
local aB = ak(ac.Root.Position, ax, nil, nil, aA.Waypoints, aA.Connections)
if at.Cancelled or at.Cancelled2 then
return false
elseif not aB then
local aC = ac.Console			aC.Warn"No path to precise found"
ai.Reached(aw, os.clock())
return false
else
for aC, aD in ipairs(aB) do
if not ae(aD.Position, 4, ah, aw) then
return false
end
end
av = ad.convert_precise_stand
and ar.Value / aq.Value * 100 >= ad.convert_precise_stand_at
ai.Reached(aw, os.clock())
if av or ad.convert_precise_stand and not al"Scorching Star Aura"then
at.Priority = ab.Priorities.preciseavoid
local aC = os.clock() + 4
while not at.Cancelled and not at.Cancelled2 and ah[aw] and os.clock() < aC do
an.Heartbeat:Wait()
end
end
return true
end
elseif av then
local ay = ac.FieldName
if not ay then return false end
local az = ac.Root
local aA = ac.Humanoid.WalkSpeed
local aB = os.clock() + 4
while ax and os.clock() < aB and an.Heartbeat:Wait() do
if not ae(ax, 6, ah, aw, nil, true) then
return false
end
local aC, aD = 0, 0
local b, c, d
for e, f in ah do
aD += 1
if
not f.Touched
and f.Field == ay
and not ai.Waiting(e, os.clock())
and not (at.Avoid and af(at.Avoid, az.Position, f.Position))
then
local g = f.Position.X - az.Position.X
local h = f.Position.Z - az.Position.Z
local i = g * g + h * h
if f.End - os.clock() - 0.5 < math.sqrt(i) / aA then
continue
end
aC += 1
if not d or i < d then
c = f.Position
d = i
b = e
end
end
end
if aD > 2 and aC == 0 then
at.Priority = ab.Priorities.preciseavoid
ao(function()
return not at.Cancelled and not at.Cancelled2 and aw ~= nil and ah[aw] ~= nil
end, 4)
return true
else
ax = c
aw = b
end
end
elseif ae(ax, as, ah, aw, nil, true) then
return "again"
else
return not at.Cancelled2
end
return true
end, true, { "Loot" })
return nil
end a.eZ=function()local ab=a.cache.eZ if not ab then ab={c=aa()}a.cache.eZ=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items
local ae = ad.DupedSmiley
local af = a.j()
local ag = a.bO()
local ah = a.W()
local ai = a.aW().FarmParticle
local aj = a.m()
.GetBuffInfo
local ak = a.x()
local al = a.cT()
local am = a.d6()
local an = a.b()
local ao = an.RunService
local ap = an.WaitWhile
local aq = {
scorching = "Scorching Star Aura",
inspire = "Inspire",
focus = "Focus",
red = "Red Boost",
blue = "Blue Boost",
}
ab.Add("dupedsmiley", function(ar)
if not next(ae) then
ab.EnabledTasks.dupedsmiley = nil
return false
end
local as = ac.FieldName
if not as then return false end
local at = true
if af.State.smiley then
for au, av in ag do
local aw = av.value
if not af.Values[`smiley_{aw}`] then
continue
end
if aw == "morph" then
for ax in ah do
if aj(ax) then
at = false
break
end
end
if not at then
break
end
elseif aw == "love" and not aj"Baby Love"then
at = false
break
elseif aq[aw] then
local ax = af.Values[`smiley_{aw}_min`]
if type(ax) ~= "number" then
continue
end
local ay, az =aj(aq[aw])
if not az or az < ax then
at = false
break
end
elseif aw == "duped" then
local ax = 0
for ay, az in { ad.DupedBear, ad.DupedSmiley, ad.DupedTokens } do
for aA in az do
ax += 1
end
end
if ax < af.State.smiley_duped_min then
at = false
break
end
elseif aw == "marks" then
local ax = 0
for ay in ad.Mark do
ax += 1
end
if ax < af.State.smiley_marks_min then
at = false
break
end
end
end
end
local au = ac.Root.Position
local av
local aw, ax
for ay, az in ae do
if not at and az.End - os.clock() > 6 then
continue
end
local aA = az.Position
if ak(aA, az, ae, ay) ~= as then
continue
end
local aB = aA.X - au.X
local aC = aA.Z - au.Z
local aD = aB * aB + aC * aC
if
ax and aD >= ax
or ar.XFlame and not al(aA, ar.Origin, ar.Range)
or ar.Avoid and am(ar.Avoid, au, aA)
then
continue
end
av = ay
aw = az
ax = aD
end
if not aw then
return true
end
if not ai(aw.Position, 4, ae, av) then
return false
end
ap(function()
return not ar.Cancelled
and not ar.Cancelled2
and aw ~= nil
and not aw.ChargeStart
and av ~= nil
and ae[av] ~= nil
end, 1.5)
while
not ar.Cancelled
and not ar.Cancelled2
and aw.ChargeStart
and os.clock() - aw.ChargeStart < 1
do
ao.Heartbeat:Wait()
end
return not ar.Cancelled and not ar.Cancelled2
end, true, { "Loot" })
return nil
end a.e_=function()local ab=a.cache.e_ if not ab then ab={c=aa()}a.cache.e_=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.aS()
.State.Tasks
local af = a.M().Items.DupedBear
local ag = a.W()
local ah = a.aW().FarmParticle
local ai = a.m()
.GetBuffInfo
local aj = a.x()
local ak = a.cT()
local al = a.d6()
local am = a.b()
local an = am.RunService
local ao = am.WaitWhile
local ap = {}
for aq, ar in ag do
ap[ar] = aq
end
ab.Add("dupedbear", function(aq)
if not next(af) then
ab.EnabledTasks.dupedbear = nil
return false
end
if not ad.duped_tokens and not ae.DupedTokens then
return true
end
local ar = ac.FieldName
if not ar then return false end
local as = ac.Root.Position
local at
local au, av
for aw, ax in af do
if ax.End - os.clock() > 6 and ai(ap[ax.Icon]) then
continue
end
local ay = ax.Position
if aj(ay, ax, af, aw) ~= ar then
continue
end
local az = ay.X - as.X
local aA = ay.Z - as.Z
local aB = az * az + aA * aA
if
av and aB >= av
or aq.XFlame and not ak(ay, aq.Origin, aq.Range)
or aq.Avoid and al(aq.Avoid, as, ay)
then
continue
end
at = aw
au = ax
av = aB
end
if not au then
return true
end
if not ah(au.Position, 4, af, at) then
return false
end
ao(function()
return not aq.Cancelled
and not aq.Cancelled2
and au ~= nil
and not au.ChargeStart
and at ~= nil
and af[at] ~= nil
end, 1.5)
while
not aq.Cancelled
and not aq.Cancelled2
and au.ChargeStart
and os.clock() - au.ChargeStart < 1
do
an.Heartbeat:Wait()
end
return true
end, true, { "Loot" })
return nil
end a.e0=function()local ab=a.cache.e0 if not ab then ab={c=aa()}a.cache.e0=ab end return ab.c end end do local function aa()local ab = a.t()
local ac = a.j().Values
local ad = a.i()
local ae = a.aS()
.State.Tasks
local af = a.M().Items.Field
local ag = a.aW().FarmParticle
local ah = a.cT()
local ai = a.d6()
ab.Add("petals", function(aj)
local ak = ae.Petals
if not ac.petals and not ak then
return true
end
local al = ad.FieldName
local am = if al then af[al] else nil
local an = if am then am.Petal else nil
if not an then
return false
end
local ao = ad.Root
local ap = ao.Position
local aq
local ar, as
local at = -1
for au, av in an do
local aw = if av.Color then string.lower(av.Color) else nil
if aw and not ak and not ac[`petals_{aw}`] then
continue
end
local ax = if aw then ac[`petals_{aw}_prio`] else nil
local ay = if type(ax) == "number" then ax else 0
local az = au.X - ap.X
local aA = au.Z - ap.Z
local aB = az * az + aA * aA
if
ay < at
or (ay == at and as and aB >= as)
or not ah(au, aj.Origin, aj.Range)
or aj.Avoid and ai(aj.Avoid, ap, au)
then
continue
end
aq = au
ar = au
at = ay
as = aB
end
return if ar and aq then ag(ar, 5, an, aq, true) and "again" else true
end, true, { "Loot" })
return nil
end a.e1=function()local ab=a.cache.e1 if not ab then ab={c=aa()}a.cache.e1=ab end return ab.c end end do local function aa()local ab = a.t()
local ac = a.i()
local ad = a.aS()
.State.Tasks
local ae = a.M().Items.DupedTokens
local af = a.bB()
local ag = a.aW().FarmParticle
local ah = a.j().State
local ai = a.x()
local aj = a.cT()
local ak = a.d6()
local al = a.b()
local am = al.RunService
local an = al.WaitWhile
local ao= {}
for ap, aq in af do
ao[aq.Icon] = aq.Name
end
ab.Add("dupedtokens", function(ap)
if not next(ae) then
ab.EnabledTasks.dupedtokens = nil
return true
end
if not ah.duped_tokens and not ad.DupedTokens then
return true
end
local aq = ac.FieldName
if not aq then return false end
local ar = ac.Root.Position
local as
local at, au
for av, aw in ae do
if not ad.DupedTokens then
local ax = if aw.IconId then ao[aw.IconId] else nil
if not ax or not ah.duped_tokens_wl[ax] then
ae[av] = nil
continue
end
end
local ax = aw.Position
if ai(ax, aw, ae, av) ~= aq then
continue
end
local ay = ax.X - ar.X
local az = ax.Z - ar.Z
local aA = ay * ay + az * az
if
au and aA >= au
or ap.XFlame and not aj(ax, ap.Origin, ap.Range)
or ap.Avoid and ak(ap.Avoid, ar, ax)
then
continue
end
as = av
at = aw
au = aA
end
if not at then
return true
end
if not ag(at.Position, 4, ae, as) then
return false
end
an(function()
return not ap.Cancelled
and not ap.Cancelled2
and at ~= nil
and not at.ChargeStart
and as ~= nil
and ae[as] ~= nil
end, 1.5)
while
not ap.Cancelled
and not ap.Cancelled2
and at.ChargeStart
and os.clock() - at.ChargeStart < 1
do
am.Heartbeat:Wait()
end
return true
end, true, { "Loot" })
return nil
end a.e2=function()local ab=a.cache.e2 if not ab then ab={c=aa()}a.cache.e2=ab end return ab.c end end do local function aa()local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.M().Items.Coconut
local af = a.eV()
local ag = a.b()
local ah = ag.LocalPlayer.CoreStats
local ai = ah.Capacity
local aj = ah.Pollen
ab.Add("coconuts", function(ak)
if not next(ae) then
ab.EnabledTasks.coconuts = nil
return false
end
local al = ac.FieldName
if not al then return false end
local am = ad.convert_coconut_stand
and aj.Value / ai.Value * 100 >= ad.convert_coconut_stand_at
if not am and not ad.coconuts then
return true
end
return af(
ak,
ae,
al,
2.5,
64,
ak.XFlame == true,
nil,
if am then ab.Priorities.preciseavoid else nil
)
end, true, { "Loot", "NoWait" })
return nil
end a.e3=function()local ab=a.cache.e3 if not ab then ab={c=aa()}a.cache.e3=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items.Lob
local ae = a.bX()
local af = a.b()
.WaitWhile
local ag = a.aW().FarmParticle
local ah = a.j().Values
local ai = a.x()
local aj = a.cT()
local ak = a.d6()
local al= {}
for am, an in ae do
al[an.Icon] = an.Name:gsub(" ", "_"):lower()
end
ab.Add("lobs", function(am)
if not next(ad) then
ab.EnabledTasks.lobs = nil
return true
end
local an = ac.FieldName
if not an then return false end
local ao = ac.Root
local ap = ao.Position
local aq
local ar, as
local at = -1
for au, av in ad do
local aw = if av.Icon then al[av.Icon] else nil
if not aw or not ah[`lobs_{aw}`] then
ad[au] = nil
continue
end
local ax = av.Pos
if ai(ax, av, ad, au) ~= an then
continue
end
local ay = ah[`lobs_{aw}_prio`]
local az = if type(ay) == "number" then ay else 0
local aA = ax.X - ap.X
local aB = ax.Z - ap.Z
local aC = aA * aA + aB * aB
if
az < at
or (az == at and as and aC >= as)
or not aj(ax, am.Origin, am.Range)
or am.Avoid and ak(am.Avoid, ap, ax)
then
continue
end
aq = au
ar = ax
at = az
as = aC
end
if ar and aq then
if not ag(ar, 4, ad, aq) then
return false
end
af(function()
return not am.Cancelled and not am.Cancelled2 and aq ~= nil and ad[aq] ~= nil
end, 4)
end
return not am.Cancelled and not am.Cancelled2
end, true, { "Loot" })
return nil
end a.e4=function()local ab=a.cache.e4 if not ab then ab={c=aa()}a.cache.e4=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.aW().FarmParticle
local ae = a.d7()
local af = a.M().Items.Field
ab.Add("tokenlink", function(ag)
local ah = ac.FieldName
local ai = if ah then af[ah] else nil
if not ai then
return false
end
local aj, ak, al = ae(ag, { { Bucket = ai.TokenLink, Value = 1 } }, not ag.XFlame)
return if al and ak then ad(al, 4, aj, ak, true) and "again" else true
end, true, { "IgnorePrio" })
ab.EnabledTasks.tokenlink = true
return nil
end a.e5=function()local ab=a.cache.e5 if not ab then ab={c=aa()}a.cache.e5=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.i()
local ae = a.aW().FarmParticle
local af = a.cT()
local ag = a.d6()
local ah = a.d7()
local ai = a.m()
local aj = ai.GetBuffTile
local ak = ai.GetBuffInfo
local al = a.eQ()
local am = a.M().Items
local an = am.Field
local ao = am.TokensIdMap
local ap = "Precision"
local aq = 4
local ar = 10
local function as(at, au)
return au.Name == ap
end
local function at()
if not al.WantsPrecise() then
return false
end
local au, av =ak(ap)
return (av or 0) < ar
end
ac.Add("prioritytoken", function(au, av)
local aw = ad.FieldName
local ax = if aw then an[aw] else nil
if not ax then
return false
end
local ay = ad.Root
local az = ay.Position
local aA = ad.Humanoid.WalkSpeed
local aB = os.clock()
local aC= { { Bucket = ax.PriorityTokenLoot, Value = 1 } }
if not av then
table.insert(aC, { Bucket = ax.PriorityToken, Value = 1 })
if at() then
table.insert(aC, { Bucket = ax.BuffToken, Value = aq, Filter = as })
end
end
local aD, b, c, d = ah(au, aC, not au.XFlame)
if not av then
local e = ax.BuffToken
local f, g
local h = workspace:GetServerTimeNow()
local i = if d then d * d else nil
for j, k in e do
local l = k.Pos
if not au.IgnoreHeight and math.abs(l.Y - az.Y) > 6 then
continue
end
local m = l.X - az.X
local n = l.Z - az.Z
local o = m * m + n * n
if i and o >= i then
continue
end
local p = aj(k.Name)
local q = if p then (p.TimerDur - (h - p.TimerStart)) else 0
local r = if p then (q / p.TimerDur) else 0
if
q > 4
or f and r > f
or f and r == f and g and o >= g
or not af(l, au.Origin, au.Range)
or au.Avoid and ag(au.Avoid, az, l)
then
continue
end
local s = ao[j]
if s and s.End - aB - 0.5 < math.sqrt(o) / aA then
continue
end
f = r
g = o
aD = e
b = j
c = l
end
end
return if c and b then ae(c, 4, aD, b, true) and "again" else true
end, true, { "IgnorePrio" })
ac.EnabledTasks.prioritytoken = true
return nil
end a.e6=function()local ab=a.cache.e6 if not ab then ab={c=aa()}a.cache.e6=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items.Cloud
local ae = a.x()
local af = a.cT()
local ag = a.d6()
local ah = a.aW().FarmParticle
local ai = a.m()
.GetBuffInfo
local function aj()	local ak = workspace:GetServerTimeNow()
local al = ai"Cloud Boost"
if al and ak - al < 3 then
return true
end
local am = ai"Cloud Boost+"
return am ~= nil and ak - am < 3
end
ab.Add("clouds", function(ak)
if not next(ad) then
ab.EnabledTasks.clouds = nil
return true
end
local al = ac.FieldName
if not al or aj() then return true end
local am = ac.Root
local an = am.Position
local ao
local ap, aq
for ar, as in ad do
local at = as.Plane.Position
if ae(at, as, ad, ar) ~= al then
continue
end
local au = at.X - an.X
local av = at.Z - an.Z
local aw = au * au + av * av
if
aq and aw >= aq
or not af(at, ak.Origin, ak.Range)
or ak.Avoid and ag(ak.Avoid, an, at)
then
continue
end
ao = ar
ap = as.Plane
aq = aw
end
return if ap and ao then ah(ap, 8, ad, ao, nil, nil, true, true) else true
end, true, { "Loot" })
return nil
end a.e7=function()local ab=a.cache.e7 if not ab then ab={c=aa()}a.cache.e7=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.aS()
.State.Tasks
local ae = a.M().Items.Bloom
local af = a.j().Values
local ag = a.x()
local ah = a.d6()
local function ai(aj)	if not aj or #aj == 0 then
return 0
end
local ak
for al, am in aj do
local an = string.lower(am)
if not af[`blooms_{an}`] then
continue
end
local ao = af[`blooms_{an}_prio`]
local ap = if type(ao) == "number" then ao else 1
if not ak or ap > ak then
ak = ap
end
end
return ak
end
ab.Add("blooms", function(aj)
if not next(ae) then
ab.EnabledTasks.blooms = nil
return true
end
if not af.blooms and not ad.Blooms then
return true
end
local ak = ac.FieldName
if not ak then return false end
local al = ac.Root
local am = al.Position
local an, ao
local ap = -1
for aq, ar in ae do
local as = ar.Position
if ag(as, ar, ae, aq) ~= ak then
continue
end
local at = ai(ar.Petals)
if not at then
continue
end
local au = as.X - am.X
local av = as.Z - am.Z
local aw = au * au + av * av
if
at < ap
or (at == ap and ao and aw >= ao)
or aj.Avoid and ah(aj.Avoid, am, as)
then
continue
end
an = as
ap = at
ao = aw
end
if an then
aj.Origin = an
aj.Range = 25
end
return true
end, true, { "Avoid", "Loot", "Range", "Origin", "Passive" })
return nil
end a.e8=function()local ab=a.cache.e8 if not ab then ab={c=aa()}a.cache.e8=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.x()
local ae = a.cT()
local af = a.d6()
local ag = a.M().Items.Fuzzbomb
local ah = a.aW().FarmParticle
ab.Add("fuzzbombs", function(ai)
if not next(ag) then
ab.EnabledTasks.fuzzbombs = nil
return true
end
local aj = ac.Root
local ak = aj.Position
local al = ac.FieldName
if not al then return false end
local am
local an, ao
for ap, aq in ag do
local ar = aq.Plane.Position
if ad(ar, aq, ag, ap) ~= al then
continue
end
local as = ar.X - ak.X
local at = ar.Z - ak.Z
local au = as * as + at * at
if
ao and au >= ao
or not ae(ar, ai.Origin, ai.Range)
or ai.Avoid and af(ai.Avoid, ak, ar)
then
continue
end
am = ap
an = aq.Plane
ao = au
end
return if an and am then ah(an, 2, ag, am, true, nil, true) and "again" else true
end, true, { "Loot" })
return nil
end a.e9=function()local ab=a.cache.e9 if not ab then ab={c=aa()}a.cache.e9=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items.Bubble
local ae = a.j().State
local af = a.aW().FarmParticle
local ag = a.m()
.GetBuffInfo
local ah = a.x()
local ai = a.cT()
local aj = a.d6()
local ak = 8.5
ab.Add("bubbles", function(al)
if not next(ad) then
ab.EnabledTasks.bubbles = nil
return true
end
local am = ac.FieldName
if not am then return false end
if
not ae.bubbles
and not (ae.pop_star and (ag"Pop Star Aura"or ag"Tidal Surge"))
then
return true
end
local an = ac.Root
local ao = an.Position
local ap = ac.Humanoid.WalkSpeed
local aq = os.clock()
local ar
local as, at
for au, av in ad do
local aw = av.Position
if ah(aw, av, ad, au) ~= am then
continue
end
local ax = aw.X - ao.X
local ay = aw.Z - ao.Z
local az = ax * ax + ay * ay
if
at and az >= at
or av.End - aq < (math.sqrt(az) - ak) / ap
or not ai(aw, al.Origin, al.Range)
or al.Avoid and aj(al.Avoid, ao, aw)
then
continue
end
ar = au
as = aw
at = az
end
return if as and ar then af(as, ak, ad, ar, true) and "again" else true
end, true, { "Loot" })
return nil
end a.fa=function()local ab=a.cache.fa if not ab then ab={c=aa()}a.cache.fa=ab end return ab.c end end do local function aa()local ab = a.t()
local ac = a.i()
local ad = a.M().Items.Flame
local ae = a.j().State
local af = a.eQ()
local ag = a.m()
.GetBuffInfo
local ah = a.aW().FarmParticle
ab.Add("flames", function(ai)
if not next(ad) then
ab.EnabledTasks.flames = nil
return true
end
local aj = ac.FieldName
if not aj then
return false
end
local ak = if ae.flames then ag"Flame Heat"else nil
local al, am
if ae.scorching then
al, am = ag"Scorching Star Aura"	end
if
(not ak or workspace:GetServerTimeNow() - ak <= 4)
and (not am or ae.scorching_score ~= 0 and am >= ae.scorching_score)
then
return true
end
local an = af.FlameSpot(ai)
return if an then ah(an, 5) else true
end, true, { "Loot" })
return nil
end a.fb=function()local ab=a.cache.fb if not ab then ab={c=aa()}a.cache.fb=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.j().State
local ae = a.x()
local af = a.M().Items
local ag = af.Balloon
local ah = af.Mark
local ai = 10
local aj = 0.25
local ak
local al = 0
local function am(an, ao)
local ap = math.huge
local aq = an.X
local ar = an.Z
for as, at in ao do
local au = at.x - aq
local av = at.z - ar
local aw = au * au + av * av
if aw < ap then
ap = aw
end
end
return ap
end
local function an(ao, ap, aq)
local ar = ao.count + 1
ao.count = ar
ao.x[ar] = ap.X
ao.z[ar] = ap.Z
ao.r[ar] = aq
ao.counts[ar] = 1
end
local function ao(ap)
local aq = {
x = {},
z = {},
r = {},
counts = {},
count = 0,
}
if ad.balloons then
for ar, as in ag do
local at = as.Body.Position
if ae(at, as, ag, ar) == ap then
an(aq, at, ai)
end
end
end
if ad.marks then
for ar, as in ah do
local at = as.Position
if ae(at, as, ah, ar) == ap then
an(aq, at, as.Radius)
end
end
end
return aq
end
local function ap(aq, ar, as)
local at, au, av = aq.x, aq.z, aq.r
local aw = at[ar]
local ax = au[ar]
local ay = av[ar]
local az = {
{ x = aw, z = ax, radius_sq = ay * ay },
}
if as <= 1 then
return az
end
local aA = 1
for aB = 1, aq.count do
if aB == ar then
continue
end
local aC = aw - at[aB]
local aD = ax - au[aB]
local b = aC * aC + aD * aD
local c = av[aB]
local d = ay + c
if b < d * d then
aA += 1
az[aA] = { x = at[aB], z = au[aB], radius_sq = c * c }
end
end
return az
end
local function aq(ar)
local as = ar.count
if as == 0 then
return nil
end
local at = ar.x
local au = ar.z
local av = ar.r
local aw = ar.counts
if as == 1 then
local ax = av[1]
return { { x = at[1], z = au[1], radius_sq = ax * ax } }
end
local ax = 0
local ay = 1
local az = 0
for aA = 1, as do
local aB = at[aA]
local aC = au[aA]
local aD = av[aA]
local b = aw[aA]
for c = aA + 1, as do
local d = aB - at[c]
local e = aC - au[c]
local f = d * d + e * e
local g = aD + av[c]
if f < g * g then
b += 1
aw[c] += 1
end
end
aw[aA] = b
if b > ax then
ax = b
ay = aA
az = 1
elseif b == ax then
az += 1
end
end
if az == 1 then
return ap(ar, ay, ax)
end
local aA = ac.Root.Position
local aB = math.huge
local aC
for aD = 1, as do
if aw[aD] ~= ax then
continue
end
local b = ap(ar, aD, ax)
local c = am(aA, b)
if not aC or c < aB then
aB = c
aC = b
end
end
return aC
end
local function ar(as)
if not ak then
return true
end
local at = as.X
local au = as.Z
for av, aw in ak do
local ax = at - aw.x
local ay = au - aw.z
if ax * ax + ay * ay < aw.radius_sq then
return true
end
end
return false
end
ab.Add("overlap", function()
local as = os.clock()
if as < al then
return true
end
al = as + aj
local at = ac.FieldName
if not at then
return false
end
ak = aq(ao(at))
return true
end, true, { "Loot" })
return ar
end a.fc=function()local ab=a.cache.fc if not ab then ab={c=aa()}a.cache.fc=ab end return ab.c end end do local function aa()a.g()
local ac = a.t()
local ad = a.i()
local ae = a.j().State
local af = a.fc()
local ag = a.aW().FarmParticle
local ah = a.d7()
local ai = a.M().Items.Field
local aj = 1.5
local ak = 1
local al = 0.5
local am = 2
ac.Add("token", function(an)
local ao= {}
local ap = if an.Loot
or an.Avoid
or not ae.balloons and not ae.marks
then nil
else af
local function aq(ar)
if an.Loot2 or not an.Loot and ae.honey_tokens then
table.insert(ao, { Bucket = ar.TreatToken, Value = al, Filter = ap })
end
table.insert(ao, { Bucket = ar.BuffToken, Value = aj, Filter = ap })
table.insert(ao, { Bucket = ar.Token, Value = ak, Filter = ap })
if an.IgnorePrio then
for as, at in { ar.PriorityToken, ar.PriorityTokenLoot, ar.TokenLink } do
table.insert(ao, { Bucket = at, Value = am })
end
end
end
if an.IgnoreField then
for ar, as in ai do
aq(as)
end
else
local ar = ad.FieldName
local as = if ar then ai[ar] else nil
if not as then
return false
end
aq(as)
end
local ar, as, at = ah(an, ao)
return if at and as then ag(at, 4, ar, as, true) and "again" else true
end, true)
ac.EnabledTasks.token = true
return nil
end a.fd=function()local ab=a.cache.fd if not ab then ab={c=aa()}a.cache.fd=ab end return ab.c end end do local function aa()
local ab = a.t()
local ac = a.i()
local ad = a.M().Items.Leaves
local ae = a.j().State
local af = a.aW().FarmParticle
local ag = a.b()
.RunService
local ah = a.fc()
local ai = a.cT()
local aj = a.x()
local ak = a.d6()
ab.Add("leaves", function(al)
if not next(ad) then
ab.EnabledTasks.leaves = nil
return true
end
local am = ac.FieldName
if not am then return false end
local an = ac.Root
local ao = an.Position
local ap
local aq, ar
for as, at in ad do
local au = as.Position
if aj(au, at, ad, as) ~= am then
continue
end
local av = au.X - ao.X
local aw = au.Z - ao.Z
local ax = av * av + aw * aw
if
ar and ax >= ar
or not ai(au, al.Origin, al.Range)
or al.Avoid and ak(al.Avoid, ao, au)
then
continue
end
if al.Loot or al.Avoid or not ae.balloons and not ae.marks or ah(au) then
ap = as
aq = au
ar = ax
end
end
if not aq then
return true
end
if not af(aq, 4, ad, ap) then
return false
end
while not al.Cancelled and not al.Cancelled2 and ap and ad[ap] do
ag.Heartbeat:Wait()
end
return true
end, true, { "Loot" })
return nil
end a.fe=function()local ab=a.cache.fe if not ab then ab={c=aa()}a.cache.fe=ab end return ab.c end end do local function aa()local ab = a.t()
local ac = a.i()
local ad = a.fc()
local ae = a.cT()
local af = a.b()
.WaitWhile
local ag = a.eY()
local ah = a.aO().GetPath
local ai = a.aW().FarmParticle
local aj = a.j().State
local ak = 100
ab.Add("flower", function(al)
local am = ac.FieldName
local an = ac.FieldPosition
local ao = ac.FieldSize
if not am or not an or not ao then
return false
end
local ap = ac.Root.Position
local aq, ar = ao.X, ao.Z
if al.Avoid then
local as = ag(an, ao, al.Avoid)
local at = as.PointIds
local au = #at
if au > 0 then
for av = 1, ak do
local aw = as.Waypoints[at[math.random(1, au)] ]
local ax = aw.X - ap.X
local ay = aw.Z - ap.Z
local az = ax * ax + ay * ay
if az < 36 or not ae(aw, al.Origin, al.Range) then
continue
end
local aA = ah(ap, aw, nil, nil, as.Waypoints, as.Connections)
if al.Cancelled or al.Cancelled2 then
return false
end
if not aA then
continue
end
for aB, aC in aA do
if not ai(aC.Position, 4) then
return false
end
end
return true
end
end
else
local as = if al.Origin then al.Range else nil
local at = if as then as * as else math.huge
local au = if as then al.Origin or ap else ap
local av = not al.Loot and (aj.balloons or aj.marks)
local aw, ax = aq / 2, ar / 2
for ay = 1, ak do
local az = an.X + math.random(-aw, aw)
local aA = an.Z + math.random(-ax, ax)
local aB = az - au.X
local aC = aA - au.Z
local aD = aB * aB + aC * aC
if aD > 36 and aD < at then
local b = Vector3.new(az, 0, aA)
if not av or ad(b) then
return ai(b, 4)
end
end
end
end
al.Priority = ab.Priorities.preciseavoid
af(function()
return not al.Cancelled and not al.Cancelled2
end, 0.25)
return true
end, true, { "IgnoreFlower" })
ab.EnabledTasks.flower = true
return nil
end a.ff=function()local ab=a.cache.ff if not ab then ab={c=aa()}a.cache.ff=ab end return ab.c end end do local function aa()
local ab = a.f()
.Load
ab("tabs/1.home", function()
return a.cW()
end)
ab("tabs/2.farming", function()
return a.cX()
end)
ab("tabs/3.combat", function()
return a.c_()
end)
ab("tabs/5.planters", function()
return a.c1()
end)
ab("tabs/7.rbc", function()
return a.c2()
end)
ab("tabs/8.webhook", function()
return a.c3()
end)
ab("tabs/9.settings", function()
return a.c4()
end)
ab("tabs/10.config", function()
return a.c5()
end)
ab("tabs/12.beesmas", function()
return a.da()
end)
ab("tabs/13.hive", function()
return a.db()
end)
ab("tabs/14.errors", function()
return a.dc()
end)
ab("tabs/15.field_report", function()
return a.dh()
end)
ab("tabs/16.next_up", function()
return a.dl()
end)
ab("tabs/17.rejoin", function()
return a.dp()
end)
ab("tabs/18.amulets", function()
return a.ds()
end)
ab("tabs/19.boosts", function()
return a.du()
end)
ab("tabs/20.stop_timer", function()
return a.dv()
end)
ab("tabs/21.stickers", function()
return a.dy()
end)
ab("tabs/22.updates", function()
return a.dz()
end)
ab("tabs/23.honey_days", function()
return a.dB()
end)
ab("tabs/24.journal", function()
return a.dC()
end)
ab("tabs/25.home", function()
return a.dD()
end)
ab("tabs/26.balloon", function()
return a.dG()
end)
ab("main/2.menus", function()
return a.aV()
end)
ab("main/4.ants", function()
return a.dH()
end)
ab("main/5.boostfirst", function()
return a.dI()
end)
ab("main/9.gummy", function()
return a.dK()
end)
ab("main/10.rbc", function()
return a.dO()
end)
ab("main/11.roboparty", function()
return a.dP()
end)
ab("main/12.vicious", function()
return a.dR()
end)
ab("main/13.sprouts", function()
return a.dS()
end)
ab("main/14.puffshrooms", function()
return a.dU()
end)
ab("main/15.passives", function()
return a.dV()
end)
ab("main/16.windy", function()
return a.dY()
end)
ab("main/17.planters", function()
return a.d0()
end)
ab("main/18.claim_quests", function()
return a.d1()
end)
ab("main/19.mondo", function()
return a.d3()
end)
ab("main/20.bosses", function()
return a.ea()
end)
ab("main/21.mobs", function()
return a.ec()
end)
ab("main/22.dapper", function()
return a.ed()
end)
ab("main/23.toys", function()
return a.ef()
end)
ab("main/24.runes", function()
return a.eg()
end)
ab("main/25.wreath", function()
return a.eh()
end)
ab("main/26.gift_boxes", function()
return a.ei()
end)
ab("main/27.auto_combo", function()
return a.ej()
end)
ab("main/28.quest_items", function()
return a.el()
end)
ab("main/29.anomaly", function()
return a.em()
end)
ab("main/30.follow", function()
return a.en()
end)
ab("main/31.crafting", function()
return a.ep()
end)
ab("main/32.snowbear", function()
return a.eq()
end)
ab("main/33.machines", function()
return a.er()
end)
ab("main/34.hidden_stickers", function()
return a.es()
end)
ab("main/35.guiding", function()
return a.et()
end)
ab("main/36.planter_field", function()
return a.eu()
end)
ab("main/37.quests", function()
return a.ew()
end)
ab("main/38.badges", function()
return a.ez()
end)
ab("main/39.snail", function()
return a.eA()
end)
ab("main/40.set_field", function()
return a.eB()
end)
ab("farm/1.convert", function()
return a.eC()
end)
ab("farm/2.mask", function()
return a.eD()
end)
ab("farm/3.movetofield", function()
return a.eE()
end)
ab("farm/avoid/4.mondo", function()
return a.eG()
end)
ab("farm/avoid/5.snail", function()
return a.eH()
end)
ab("farm/avoid/6.vicious", function()
return a.eI()
end)
ab("farm/avoid/7.aphid", function()
return a.eJ()
end)
ab("farm/avoid/8.mobs", function()
return a.eK()
end)
ab("farm/falling/9.combo", function()
return a.eM()
end)
ab("farm/red/10.markstand", function()
return a.eN()
end)
ab("farm/11.sprinklers", function()
return a.eO()
end)
ab("farm/12.materials", function()
return a.eP()
end)
ab("farm/red/13.xflame", function()
return a.eR()
end)
ab("farm/red/14.xflamelineup", function()
return a.eS()
end)
ab("farm/red/15.preciseavoid", function()
return a.eT()
end)
ab("farm/red/16.precisemaintain", function()
return a.eU()
end)
ab("farm/falling/17.showers", function()
return a.eW()
end)
ab("farm/red/18.precise", function()
return a.eZ()
end)
ab("farm/duped/19.dupedsmiley", function()
return a.e_()
end)
ab("farm/duped/20.dupedbear", function()
return a.e0()
end)
ab("farm/particles/21.petals", function()
return a.e1()
end)
ab("farm/duped/22.dupedtokens", function()
return a.e2()
end)
ab("farm/falling/23.coconuts", function()
return a.e3()
end)
ab("farm/particles/24.lobs", function()
return a.e4()
end)
ab("farm/tokens/25.tokenlink", function()
return a.e5()
end)
ab("farm/tokens/26.prioritytoken", function()
return a.e6()
end)
ab("farm/plane/27.clouds", function()
return a.e7()
end)
ab("farm/particles/28.blooms", function()
return a.e8()
end)
ab("farm/plane/29.fuzzbombs", function()
return a.e9()
end)
ab("farm/particles/30.bubbles", function()
return a.fa()
end)
ab("farm/red/31.flames", function()
return a.fb()
end)
ab("farm/avoid/32.overlap", function()
return a.fc()
end)
ab("farm/tokens/33.token", function()
return a.fd()
end)
ab("farm/particles/34.leaves", function()
return a.fe()
end)
ab("farm/avoid/35.flower", function()
return a.ff()
end)
return true
end a.fg=function()local ab=a.cache.fg if not ab then ab={c=aa()}a.cache.fg=ab end return ab.c end end do local function aa()
local ab = a.a()
ab.Step"waiting for the game"
while not game:IsLoaded() do
task.wait()
end
local ac = a.b()
local ad = ac.LocalPlayer
local ae= ad:WaitForChild("PlayerGui", 60)
ac.WaitWhile(function()
local af = ae:FindFirstChild"LoadingScreenGui"
local ag = if af then af:FindFirstChild("LoadingMessage", true) else nil
return not ae:FindFirstChild"ScreenGui"or ag ~= nil and ag.Visible
end, 60)
if not ae:FindFirstChild"ScreenGui"then
ab.Fail("This is not Bee Swarm Simulator", "The menus of the game were not found. Join the game first.")
return false
end
local af = a.c()()
if af then
ab.Fail("Your executor can't run this", af)
return false
end
ab.Step"reading the game"
local ag = a.f()
local ah = a.b4()
a.n().Load()
local ai = a.cp()
local aj = a.j()
aj.GenerateDefaults(ai)
aj.GenerateDefaults(a.b2()
.Schemas)
a.bk()
.LoadPlayerConfig(a.bm()
.LoadConfig)
ab.Step"building the window"local ak = a.e()
local al = a.cK()(ak)
al:Load(ai)
ah(al)
_G.loading = nil
ab.Step"looking for your hive"
local am = a.cL()
am()
ab.Step"starting the tasks"a.cV()
a.fg()
local an = a.aZ()
an.Start()
a.aY()
.Start(an.Start)
local ao = ag.Count()
local ap = a.i()
.Notify
if ao > 0 and ap then
ap(
"Some parts did not start",
`{ao} errors, the rest works. Settings > Copy Errors`,
{ Type = "warning", Persistent = true }
)
end
return true
end a.fh=function()local ab=a.cache.fh if not ab then ab={c=aa()}a.cache.fh=ab end return ab.c end end end
local aa = 45
local ab = _G.loading
if type(ab) == "number" and os.clock() - ab < aa then
return
end
_G.loading = os.clock()
local ac = a.a()
ac.Step"loading"
local ad, ae = xpcall(function()
return a.fh()
end, function(ad)
return debug.traceback(tostring(ad), 2)
end)
_G.loading = nil
if ad then
if ae then
ac.Done()
end
else
ac.Fail("Atlas BSS Plus could not start", tostring(ae))
pcall(function()
local af = a.f()
af.Record("start", tostring(ae))
af.Save()
end)
end
