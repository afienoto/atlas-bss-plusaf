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
local function event_handler(signal)
local ours = _G.atlas_replaced
if not ours then
for _, connection in getconnections(signal) do
local ok, fn = pcall(function()
return connection.Function
end)
if ok and type(fn) == "function" then
return fn
end
end
end
local own
own = function(...)
local handler = if ours then ours[own] else nil
if handler then
return handler(...)
end
return nil
end
signal:Connect(function(...)
own(...)
end)
return own
end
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
Lighting = (c"Lighting"),
TeleportService = (c"TeleportService"),
ExperienceService = (c"ExperienceService"),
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
local e = 260
local function f(g, h)
local i = string.sub(g, 1, h)
local j, k = utf8.len(i)
if not j and k then
i = string.sub(i, 1, k - 1)
end
local l = string.find(i, "\237[\160-\191]")
return l and string.sub(i, 1, l - 1) or i
end
local g = "[private line removed]"
local h = {
"authorization[:=]", "cookie[:=]", "webhook[:=]", "password[:=]", "token[:=]",
"apikey[:=]", "secret[:=]", "sessionid[:=]", "roblosecurity[:=]",
"sessionkey[:=]", "accesskey[:=]", "accesskeyid[:=]", "webhookurl[:=]",
"auth[:=]", "privatekey[:=]", "passwd[:=]",
}
local function i(j)
local k = string.gsub(j, "[%s\"'_-]+", "")
if not string.find(k, "%a[:=]") then
return nil
end
local l
for m, n in ipairs(h) do
if string.find(k, n) then
if
string.find(k, n .. "$")
or string.find(k, n .. "bearer$")
or string.find(k, n .. "basic$")
then
return true
end
l = false
end
end
return l
end
local function j(k, l)
local m = string.lower(k)
if l and string.find(m, "^%s*basic%s*$") then
return g, true
end
if string.find(m, "\\/", 1, true) then
m = string.gsub(m, "\\/", "/")
end
if string.find(m, ":", 1, true) or string.find(m, "=", 1, true) then
local n = i(m)
if n ~= nil then
return g, n
end
end
if string.find(m, "bearer", 1, true) then
if string.find(m, "^%s*bearer%s*$") then
return g, true
elseif string.find(m, "bearer%s+%S") then
return g, false
end
end
if
string.find(m, "http://", 1, true)
or string.find(m, "https://", 1, true)
or string.find(m, "ws://", 1, true)
or string.find(m, "wss://", 1, true)
or string.find(m, ".roblosecurity", 1, true)
then
return g, false
end
return k, false
end
local function k()
local l = false
return function(m)
if l and not string.find(m, "%S") then
return m
end
local n = l
local o, p = j(m, l)
l = p
return n and g or o
end
end
local function l(m)
return (string.gsub(m, "[^\r\n]+", k()))
end
local function m(n)
local o = string.find(n, "%S")
return o and string.match(n, ".*%S", o) or ""
end
local function n(o, p)
local q = {}
local r = k()
for s in string.gmatch(o, "[^\r\n]+") do
local t = r(m(s))
if t ~= "" and not string.find(t, "^stack traceback") then
table.insert(q, string.sub(t, 1, p))
if #q == 3 or #t >= p then
break
end
end
end
return f(table.concat(q, " < "), p)
end
local function o(p)
return n(p, e)
end
local p = 5
local q = 60
local r = 180
local s = 1800
local function t(u)
local v= {}
local w = {}
w.Clean=function(x)
x = l(x)
for y, z in u or {} do
if #z > 2 then
local A = string.gsub(z, "%W", "%%%0")
x = string.gsub(x, A, "<player>")
end
end
return x
end
local function x(y)
return f(w.Clean(y), d)
end
w.Record=function(y, z, A)
local B = x(z)
local C = x(y)
local D = x(A)
for E, F in v do
if F.Source == C and F.Message == B then
F.Count += 1
F.At = D
table.remove(v, E)
table.insert(v, F)
return false
end
end
table.insert(v, { Source = C, Message = B, Count = 1, At = D })
if #v > c then
table.remove(v, 1)
end
return true
end
w.Count=function()
return #v
end
w.Text=function(y)
local z = { w.Clean(y), `{#v} different errors (warnings not included)` }
for A = #v, 1, -1 do
local B = v[A]
table.insert(z, "")
table.insert(z, `[{B.Source}] x{B.Count}, last at {B.At}`)
table.insert(z, B.Message)
end
return table.concat(z, "\n")
end
return w
end
local function u()
local v= {}
local w= {}
local x= {}
local y = {}
y.Fail=function(z, A)
local B = v[z] or {}
v[z] = B
table.insert(B, A)
while B[1] and A - B[1] > q do
table.remove(B, 1)
end
if #B < p then
return nil
end
table.clear(B)
x[z] = (x[z] or 0) + 1
local C = math.min(r * 2 ^ (x[z] - 1), s)
w[z] = A + C
return C
end
y.Paused=function(z, A)
local B = w[z]
return B ~= nil and A < B
end
return y
end
return {
NewLog = t,
NewBreaker = u,
Short = o,
}
end a.d=function()local c=a.cache.d if not c then c={c=b()}a.cache.d=c end return c.c end end do local function b()
return "Atlas BSS Plus v2.6.0"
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
local function o(p)
return c.Short(h.Clean(p))
end
return {
Path = f,
Short = o,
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
i.SprinklersSpot = nil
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
end a.i=function()local c=a.cache.i if not c then c={c=b()}a.cache.i=c end return c.c end end do local function b()
local c = getthreadidentity()
local d = 2
local function e(f, g, ...)
local h = getthreadidentity()
setthreadidentity(f)
local i = table.pack(pcall(g , ...))
setthreadidentity(h)
if not i[1] then
error(i[2], 0)
end
return (table.unpack )(i, 2, i.n)
end
local function f(g)
return function(...)
if getthreadidentity() == c then
return g(...)
end
return e(c, g, ...)
end
end
local function g(h)
return function(...)
return e(d, h, ...)
end
end
return {
Own = f,
Game = g,
}
end a.j=function()local c=a.cache.j if not c then c={c=b()}a.cache.j=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.b()
.HttpService
local f = a.j().Own
local g = a.f()
local h= {}
local i= {}
local j= {}
local k= {}
local l= {}
local m= {
private_server_link = true,
webhook_url = true,
webhook_graph_url = true,
webhook_disconnect_id = true,
dashboard_key = true,
stacker_discard = true,
discard_stickers = true,
}
local function n(o)
return m[o] == true
end
local function o(p, q)
if p == q then
return true
end
if type(p) ~= "table" or type(q) ~= "table" then
return false
end
for r, s in p do
if q[r] ~= s then
return false
end
end
for r in q do
if p[r] == nil then
return false
end
end
return true
end
local function p(q, r, s, t)
local u = math.clamp(q, r, s)
local v = if t then math.floor(u / t + 0.5) * t else math.floor(u)
return math.clamp(v, r, s)
end
local function q(r)
for s, t in r do
local u= {}
for v, w in t.Children do
if w.Kind == "navbar" then
for x, y in w.Children do
table.insert(u, y)
end
else
table.insert(u, w)
end
end
for v, w in u do
if not w.Children then
continue
end
for x, y in w.Children do
local z
local A
if y.Kind == "slider" then
z = y.ID
j[z] = y
local B = y.Default or y.Min
local C = if y.Options then y.Options.Step else nil
A = p(B, y.Min, y.Max, C)
elseif y.Kind == "dropdown" then
z = y.ID
A = y.Default
if A == nil and y.Options and (y.Options.Multiple or y.Options.Blacklist) then
A = {}
end
elseif y.Kind == "switch" or y.Kind == "textbox" or y.Kind == "colorpicker" then
z = y.ID
A = y.Default
else
continue
end
if A ~= nil then
local _=i[z] == nil
h[z] = A
i[z] = A
end
end
end
end
end
local function r(s)
local t = {}
for u, v in i do
local w = h[u]
if (s or not n(u)) and not o(w, v) then
t[u] = w
end
end
return e:JSONEncode(t)
end
local function s(t, u)
local v, w = pcall(function()
if not isfolder"atlas"then makefolder"atlas"end
writefile(`atlas/{t}.json`, u or r(true))
end)
return v, if v then nil else tostring(w)
end
local t
local u = false
local function v(w, x)
if t then
task.cancel(t)
t = nil
end
if w then
u = u or x == true
if not u then return true, nil end
local y, z = s(d.ActiveConfig)
if not y then return false, z end
u = false
else
u = true
t = task.delay(1, function()
t = nil
local y, z = v(true)
if not y and z then
local A = d.Notify
if A then
A("Failed to save config", z, { Type = "error" })
else
warn(`Failed to save config: {z}`)
end
end
end)
end
return true, nil
end
local function w(x, y, z, A)
local B = k[x]
if not B then return end
local C, D = pcall(B, y, z, A)
if not C then
g.Record(`option {x}`, tostring(D))
local E = d.Notify
if E then
E(`Action Failed: {x}`, tostring(D), { Type = "error" })
else
warn(`Config action failed for {x}: {D}`)
end
end
end
local function x(y, z, A)
w(y, z, A)
end
local function y(z, A, B)
w(z, A, B, true)
end
local function z(A, B, C)
local D = h[A]
if o(D, B) then
return false
end
h[A] = B
local E = l[A]
if E then
local F = E.Update
if F then F(B) end
for G, H in E.Listeners do
H(B, C)
end
end
if not C then
x(A, B, D)
if i[A] ~= nil then
v()
end
end
return true
end
local function A(B)
local C = l[B]
return C and C.Update
end
local function B(C)
local D = l[C]
if D then
return D
else
local E= { Listeners = {} }
l[C] = E
return E
end
end
local function C(D, E, F)
local G = B(E)
G.Update = f(F)
D.Destroying:Once(function()
G.Update = nil
end)
end
local function D(E, F)
k[E] = F
end
local function E(F, G)
local H = B(F).Listeners
table.insert(H, G)
return function()
local I = table.find(H, G)
if I then
table.remove(H, I)
end
end
end
return {
State = h ,
Values = h,
Defaults = i,
Sliders = j,
Events = l,
IsPrivate = n,
GenerateDefaults = q,
GetSliderValue = p,
SaveConfig = v,
WriteConfig = s,
Export = r,
RunAction = x,
RunLoadedAction = y,
Set = z,
GetUpdateEvent = A,
GetEvents = B,
BindUpdate = C,
OnChange = D,
Subscribe = E,
}
end a.k=function()local c=a.cache.k if not c then c={c=b()}a.cache.k=c end return c.c end end do local function b()
local c = a.k().OnChange
local d = a.i()
c("discord_copy", function()
local e = d.Notify
e("Discord", "Copied the invite! (discord.gg/KevBAZ3SE9)")
setclipboard"discord.gg/KevBAZ3SE9"
end)
return nil
end a.l=function()local c=a.cache.l if not c then c={c=b()}a.cache.l=c end return c.c end end do local function b()
return {
main = {
"graph_status",
"menus",
"boost_mode",
"rbc",
"stick_bug",
"hive",
"field_boost",
"errands",
"anomaly",
"ant_challenge",
"amulet",
"crab",
"tunnel_bear",
"king_beetle",
"bosses",
"rare",
"snowbear",
"roboparty",
"gummy",
"boosters",
"mondo",
"vicious",
"windy",
"sprouts",
"puffshrooms",
"interrupt",
"mobs",
"planters",
"claim_quests",
"presents",
"progression",
"hidden_stickers",
"quests_priority",
"toys",
"dapper_shop",
"nectar_condenser",
"stacker",
"machines",
"runes",
"auto_combo",
"quest_items",
"rune_shards",
"rbc_start",
"combo_field",
"follow",
"field_winds",
"guiding",
"gummy_beacon",
"stump_snail",
"planter_field",
"quests",
"badges",
"set_field",
},
farm = {
"convert",
"mask",
"move_to_field",
"avoid_mondo",
"avoid_snail",
"avoid_vicious",
"avoid_aphid",
"avoid_windy",
"farm_graph_status",
"combo",
"anomaly_spot",
"markstand",
"avoid_mobs",
"sprinklers",
"materials",
"xflame",
"xflame_lineup",
"precise_avoid",
"precise_maintain",
"plan",
"showers",
"precise",
"duped_smiley",
"duped_bear",
"petals",
"duped_tokens",
"coconuts",
"lobs",
"token_link",
"prio_token",
"clouds",
"blooms",
"collect",
"fuzz_bombs",
"bubbles",
"flames",
"overlap",
"token",
"leaves",
"flower",
},
}
end a.m=function()local c=a.cache.m if not c then c={c=b()}a.cache.m=c end return c.c end end do local function b()a.g()
local d = a.m()
local e = a.i()
local f = e.Context
local g= {}
local h= {}
local i= {}
local j= {}
local function k(l)
local m= {}
for n, o in l do
m[o] = m[o] or n
end
return m
end
local l = k(d.farm)
local m = k(d.main)
local function n(o, p, q, r)
local s = 1
while s <= q do
local t = bit32.rshift(s + q, 1)
local u = o[t].Priority
if u < p or (r and u == p) then
s = t + 1
else
q = t - 1
end
end
return s
end
local function o(
p,
q,
r
)
local s = l[p]
local t = s or m[p]
local u = if s then h else g
j[p] = t
local v = {
Name = p,
SkipConditions = r,
Priority = t,
FN = q,
}
local w = #u
if w == 0 or u[w].Priority <= t then
u[w + 1] = v
return
end
local x = n(u, t, w - 1, true)
table.insert(u, x, v)
end
local function p(q)
local r = j[q]
if not r then return end
j[q] = nil
local s = if l[q] then h else g
local t = n(s, r, #s, false)
for u = t, #s do
local v = s[u]
if v.Priority ~= r then
break
end
if v.Name == q then
table.remove(s, u)
break
end
end
end
local function q(r)
local s = k(r)
local t= {}
local u= {}
local v= {}
for w, x in h do
if s[x.Name] then
table.insert(t, w)
table.insert(u, x.Priority)
v[x.Name] = x
end
end
local w = 0
for x, y in r do
local z = v[y]
if not z then
continue
end
w += 1
z.Priority = u[w]
j[z.Name] = u[w]
h[t[w] ] = z
end
end
local function r(
s,
t,
u,
v,
w
)
if w then
i[s] = t or nil
end
if not u or f[v] then
return
end
local x
if t then
local y = j[s]
x = if y then y <= u.Priority else nil
else
x = u.Name == s and j[s] == u.Priority
end
if x then
f[v] = true
end
end
local function s(t)
local u = e.Task1
local v = j[t]
if u and v and v < u.Priority then
f.Cancelled = true
end
end
local function t(u)
local v = e.Task2
local w = j[u]
if v and w and not f.Avoid and not f.Arriving and w < (f.Priority or v.Priority) then
f.Cancelled2 = true
end
end
return {
Queue = g,
Fallback = h,
EnabledTasks = i,
Priorities = j,
Add = o,
Remove = p,
SetOrder = q,
Cancel = r,
CancelTask1 = s,
CancelTask2 = t,
}
end a.n=function()local c=a.cache.n if not c then c={c=b()}a.cache.n=c end return c.c end end do local function b()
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
end a.o=function()local c=a.cache.o if not c then c={c=b()}a.cache.o=c end return c.c end end do local function b()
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
w = w or 4
local x = p(r, s, t, w, false, u, v)
local y = 0
for z = 1, 12 do
local A = s.Position.Y
if x or y >= 3 or k(r) or t.Y < A + 3 then
break
end
l()
x = p(r, s, t, w, false, u, v)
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
end a.p=function()local c=a.cache.p if not c then c={c=b()}a.cache.p=c end return c.c end end do local function b()
local c = a.i()
local d = a.p().Stopped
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
end a.q=function()local c=a.cache.q if not c then c={c=b()}a.cache.q=c end return c.c end end do local function b()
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
end a.r=function()local c=a.cache.r if not c then c={c=b()}a.cache.r=c end return c.c end end do local function b()a.g()
local d = a.b()
local e = a.f()
local f = a.r()
local g = game:GetService"ReplicatedStorage"
local h = d.ReplicatedFirst.IsBeesmas.Value
local i = g.Activatables
local j = g.Events
local k = require(j).ClientCall
local l = require(g.ClientStatCache)
local m = require(g.StatTools)
local n = require(g.Gui.TileDisplay.BuffTile)
local o = require(g.ClientMonsterTools)
local p = require(g.LocalPlanters).CheckForNearbyHarvestablePlanters
local q = require(g.Stickers.StickerTypes)
local r = require(g.CameraTools)
local s = require(g.LocalFlyingEntity).new
local t = g.LocalAnimation
local function u(v, w, x)
local y, z = pcall(w)
if y and z ~= nil then
return z
end
e.Record(`game {v}`, if y then "it is empty" else tostring(z))
return x
end
local v = u("LocalBees", function()
return (require(t.LocalBees) )
end, { UpdateAppearance = function() end, GetOwnerBeeArrays = function() end, CreateBody = function() end })
local w = require(g.Quests)
local x = require(g.NPCs)
local y = {}
local z = {
Hives = require(i.Hives),
NPCs = require(i.NPCs),
Shops = require(i.Shops),
Toys = require(i.Toys),
}
local A= function(A, B, ...)
local C = if B then "ButtonText" else "ButtonEffect"
return f(z[A][C], i, ...)
end
local function B()
return debug.getupvalue(l.Get, 1)
end
local C= (setmetatable({}, {
__index = function(C, D)
return function(E, ...)
local F = (m )[D]
return f(F, g.ClientStatCache, E or B(), ...)
end
end,
}) )
local D= (setmetatable({}, {
__index = function(D, E)
return function(...)
return f(k, g.ClientStatTools, E, ...)
end
end,
}) )
local E = debug.getupvalue(n.GetBuffTile, 1).TilesByTag
local F = debug.getupvalue(n.GetBuffTile, 2).TilesByTag
local function G(H, I)
if I then
local J = F[H]
if J then
return J.TimerStart, J.Combo
end
else
local J = E[H]
if J then
return J.TimerStart, J.Combo
end
end
return nil, nil
end
local function H(I)
return E[I]
end
local function I()
return r.PlayerFrozen
end
local function J(K, L)
local M = y[K]
if not M then
local N = workspace.Toys:FindFirstChild(K)
local O = if N
then N:FindFirstChild"Requirements"or N:FindFirstChild"HideRequirements"
else nil
if O then
local P = (require(O) )
M = P
y[K] = P
end
end
if M then
return C.CheckReqs(L, M)
end
return false
end
local function K(L)
local M = f(
o.GetSpawnerCooldown,
g.ClientScripts.Listeners.MonsterListener,
L
)
if not M then
return nil
end
local N = B().MonsterTimes[L]
if type(N) ~= "number" then
return 0
end
local O = workspace:GetServerTimeNow()
return math.max(0, M - (O - N))
end
local function L(M)
local N = K(M)
return N ~= nil and N <= 0
end
local function M(
N,
O,
P,
Q
)
return f(
w.GetProgression,
g.Quests,
w.GetProgression,
N,
O,
P,
Q
)
end
local function N(O, P)
return f(x.GetNextEventPhase, g.NPCs, O, P)
end
local function O(P, Q)
return f(x.ResolveOverrideEvent, g.NPCs, P, Q)
end
local function P()
return debug.getupvalue(p, 1)
end
local function Q(
R,
S,
T,
U
)
return f(s, g.LocalFlyingEntity, R, S, T, U)
end
return {
SecureCall = f,
IsBeesmas = h,
Events = j,
Button = A,
Cache = B,
StatTools = C,
Event = D,
GetBuffInfo = G,
GetBuffTile = H,
IsPlayerFrozen = I,
IsGateOpen = J,
GetMobCooldown = K,
IsMobReady = L,
LocalAnimation = t,
CreateLocalFlyingEntity = Q,
FlyingEntitiesByID = u("FlyingEntities", function()
return debug.getupvalue(require(g.LocalFlyingEntity).new, 1)
end, {}),
GetPlanters = P,
PlanterTypes = (debug.getupvalue(require(g.PlanterTypes).GetTypes, 1) ),
LocalCollect = require(g.Collectors.LocalCollect),
CameraTools = require(g.CameraTools),
CameraCutScenes = u("CameraCutScenes", function()
return require(g.CameraTools.CameraCutScenes).ZoomDisplay
end, nil),
MemoryMatchManager = u("MemoryMatchManager", function()
return require(g.MemoryMatchManager).SetActiveGame
end, nil),
MemoryMatchGameTypes = u("MemoryMatchGameTypes", function()
return require(g.MemoryMatchGameTypes)
end, {}),
StickerModule = q,
StickerTypes = (u("StickerTypes", function()
return debug.getupvalue(q.GetTypes, 1)
end, {}) ),
StickerPrinterAnimator = u("StickerPrinterAnimator", function()
return require(g.Stickers.StickerPrinters.StickerPrinterAnimator)
end, nil),
EggTypes = (debug.getupvalue(require(g.EggTypes).Get, 1) ),
BeequipTypes = (u("BeequipTypes", function()
return debug.getupvalue(require(g.Beequips.BeequipTypes).GetTypes, 1)
end, {}) ),
CyclingShop = (u("CyclingShops", function()
return debug.getupvalue(require(g.ShopTools.CyclingShopTools).GetCache, 1)
end, {}) ),
Collectors = (debug.getupvalue(require(g.Collectors).Get, 1) ),
NPCData = (debug.getupvalue(x.Get, 1) ),
QuestData = (debug.getupvalue(w.Get, 1) ),
StickersTaken = u("StickerGiveWarning", function()
return require(g.Gui.StickerGiveWarning).StickersTaken
end, function()
return nil
end),
GetNextEventPhase = N,
ResolveOverrideEvent = O,
QuestProgress = M,
LocalBees = v,
UpdateFieldBoostParticles = u("LocalFlowerTools", function()
return require(g.LocalFlowerTools).UpdateFieldBoostParticles
end, function() end),
}
end a.s=function()local c=a.cache.s if not c then c={c=b()}a.cache.s=c end return c.c end end do local function b()
local c
= {}
return c
end a.t=function()local c=a.cache.t if not c then c={c=b()}a.cache.t=c end return c.c end end do local function b()
local c = a.i()
local d = a.s()
local e = workspace.FlowerZones
local f= {}
local g= {}
local h = a.t()
local i
local j
= {}
local k= {}
local l= {}
local m= {}
local n= {}
local o = Vector3.new(-4, 0, -4)
local p= {
["Ant Field"] = Vector3.new(1, 0, 9),
["Bamboo Field"] = Vector3.new(-11, 0, -4),
["Blue Flower Field"] = Vector3.new(-4, 0, -5),
["Coconut Field"] = Vector3.new(-10, 0, -6),
["Rose Field"] = Vector3.new(-10, 0, -6),
["Spider Field"] = Vector3.new(-4, 0, -10),
["Strawberry Field"] = Vector3.new(-10, 0, -4),
["Stump Field"] = Vector3.new(-25, 0, -25),
}
local q = 10
local r = Vector3.new(5, 100, 5)
local s= {
["Clover Field"] = Vector3.new(2, 100, 5),
["Blue Flower Field"] = Vector3.new(5, 100, 2),
["Stump Field"] = Vector3.new(2, 100, 2),
["Pepper Patch"] = Vector3.new(5, 100, 15),
}
local t= {
["Clover Field"] = true,
["Cactus Field"] = true,
["Mountain Top Field"] = true,
}
local u = {
{ req = 0, fields = { "Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field" } },
{ req = 5, fields = { "Bamboo Field", "Spider Field", "Strawberry Field" } },
{ req = 10, fields = { "Pineapple Patch", "Stump Field" } },
{ req = 15, fields = { "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" } },
{ req = 25, fields = { "Mountain Top Field" } },
{ req = 35, fields = { "Coconut Field", "Pepper Patch" } },
}
local function v(w, x, y)
local z = p[w] or o
local A = e[w]
local B = A.Size
c.Field = A
c.FieldPosition = A.Position
c.FieldName = w
c.FieldSize = Vector3.new(B.X + z.X, 0, B.Z + z.Z)
if x then
c.FarmingField = A
c.FarmingFieldName = w
end
if y and i and h.Followed then
i(w)
end
end
local function w(x)
if c.FieldName ~= x or c.FarmingFieldName ~= x then
v(x, true, true)
end
end
local function x(y)
local z, A, B = y.X, y.Y, y.Z
local C
local D = math.huge
for E, F in j do
local G, H = F.min, F.max
if z >= G.X and z <= H.X and A >= G.Y and A <= H.Y and B >= G.Z and B <= H.Z then
local I = math.abs(A - F.height)
if I < D then
C, D = F.name, I
end
end
end
return C
end
local function y(z)
local A = e[z]
local B = A.Size * 0.5 + (s[z] or r)
local C = A.Position
table.insert(j, {
name = z,
height = C.Y,
min = Vector3.new(C.X - B.X, C.Y - q, C.Z - B.Z),
max = C + B,
})
end
local function z(A)
for B, C in j do
if C.name == A then
return
end
end
if e:FindFirstChild(A) then
y(A)
end
end
local function A()
table.clear(j)
table.clear(k)
table.clear(l)
table.clear(m)
table.clear(n)
local B = d.StatTools.CountBees() or 0
c.Bees = B
for C, D in u do
table.move(D.fields, 1, #D.fields, #k + 1, k)
local E = D.req
if B < E then
break
end
for F, G in D.fields do
f[G] = true
if not t[G] then
local H= e[G]:FindFirstChild"ColorGroup"
local I = if H then H.Value else "White"
g[G] = I
if I == "Blue" then
table.insert(l, G)
elseif I == "Red" then
table.insert(m, G)
else
table.insert(n, G)
end
end
end
end
for C in f do
y(C)
end
end
return {
FieldSearch = j,
FieldNames = f,
FieldColors = g,
AllFields = k,
Set = v,
Farm = w,
Find = x,
Load = A,
Include = z,
List = function() return f end,
ListBlue = function() return l end,
ListRed = function() return m end,
ListWhite = function() return n end,
OnFollow = function(B) i = B end,
}
end a.u=function()local c=a.cache.u if not c then c={c=b()}a.cache.u=c end return c.c end end do local function b()
local c = a.u().Find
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
end a.v=function()local c=a.cache.v if not c then c={c=b()}a.cache.v=c end return c.c end end do local function b()
return nil
end a.w=function()local c=a.cache.w if not c then c={c=b()}a.cache.w=c end return c.c end end do local function b()a.g()
return function(d)
d.Balloon = {}
end
end a.x=function()local c=a.cache.x if not c then c={c=b()}a.cache.x=c end return c.c end end do local function b()a.g()
return function(d)
d.Bloom = {}
end
end a.y=function()local c=a.cache.y if not c then c={c=b()}a.cache.y=c end return c.c end end do local function b()a.g()
return function(d)
d.Cloud = {}
end
end a.z=function()local c=a.cache.z if not c then c={c=b()}a.cache.z=c end return c.c end end do local function b()a.g()
return function(d)
d.DupedIdMap = {}
d.DupedTokens = {}
d.DupedBear = {}
d.DupedSmiley = {}
end
end a.A=function()local c=a.cache.A if not c then c={c=b()}a.cache.A=c end return c.c end end do local function b()a.g()
return function(d)
d.Leaves = {}
d.Sparkles = {}
d.AntFire = {}
end
end a.B=function()local c=a.cache.B if not c then c={c=b()}a.cache.B=c end return c.c end end do local function b()a.g()
return function(d)
d.Mark = {}
d.PreciseMark = {}
end
end a.C=function()local c=a.cache.C if not c then c={c=b()}a.cache.C=c end return c.c end end do local function b()a.g()
return function(d)
d.KillTime = {}
d.Mob = {}
d.Aphid = {}
d.StickBug = {}
d.Snowbear = {}
d.WindyMob = {}
d.Commando = {}
end
end a.D=function()local c=a.cache.D if not c then c={c=b()}a.cache.D=c end return c.c end end do local function b()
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
r.Delay=function()
return n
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
end a.E=function()local c=a.cache.E if not c then c={c=b()}a.cache.E=c end return c.c end end do local function b()
local c = a.b()
.ReplicatedStorage
local d = a.E()
local e = 2.5
local f = 0.2
local g = (function()	local g = c:FindFirstChild"Config"
local h = if g then g:FindFirstChild"TargetPracticeBeamDur"else nil
local i = if h and h:IsA"ValueBase"then (h ).Value else nil
return if type(i) == "number" and i >= 1 and i <= 15 then i else e
end)()
local h = d.NewConfirm()
local i
local j
local k = 0
local function l(m)
if m ~= j then
local n = os.clock()
j = m
i = d.Gap(i, n - k)
k = n
end
end
local m= (setmetatable({}, {
__index = function(m, n)
return h.Waiting(n, os.clock()) or nil
end,
__newindex = function(m, n, o)
if o then
h.Reached(n, os.clock())
else
h.Forget(n)
end
end,
}) )
return {
Seconds = g,
Usable = g - f,
Confirm = h,
Collected = m,
Made = l,
Gap = function()
return i
end,
}
end a.F=function()local c=a.cache.F if not c then c={c=b()}a.cache.F=c end return c.c end end do local function b()a.g()
return function(d)
d.Avoid = {}
d.Shower = {}
d.Lob = {}
d.Bubble = {}
d.CogSaw = {}
d.Flame = {}
d.CrabCoconut = {}
d.ComboCoconut = {}
d.Coconut = {}
d.Precise = {}
d.PreciseGroup = {}
d.PreciseCollected = a.F().Collected
d.Guiding = {}
d.Fuzzbomb = {}
end
end a.G=function()local c=a.cache.G if not c then c={c=b()}a.cache.G=c end return c.c end end do local function b()a.g()
return function(d)
d.Puffshroom = {}
d.PuffshroomSpore = {}
end
end a.H=function()local c=a.cache.H if not c then c={c=b()}a.cache.H=c end return c.c end end do local function b()a.g()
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
end a.I=function()local c=a.cache.I if not c then c={c=b()}a.cache.I=c end return c.c end end do local function b()a.g()
return function(d)
d.Sprout = {}
end
end a.J=function()local c=a.cache.J if not c then c={c=b()}a.cache.J=c end return c.c end end do local function b()a.g()
local function d()
return {
Token = {},
TokenLink = {},
PriorityToken = {},
BuffToken = {},
Sticker = {},
TreatToken = {},
ItemToken = {},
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
e.TaskPrioTokens = {}
end
end a.K=function()local c=a.cache.K if not c then c={c=b()}a.cache.K=c end return c.c end end do local function b()a.g()
local d= (setmetatable({}, { __mode = "k" }) )
local e= {}
local f = {
a.w(),
a.x(),
a.y(),
a.z(),
a.A(),
a.B(),
a.C(),
a.D(),
a.G(),
a.H(),
a.I(),
a.J(),
a.K(),
}
for g, h in f do
h(e)
end
return {
Items = e,
List = d,
}
end a.L=function()local c=a.cache.L if not c then c={c=b()}a.cache.L=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.k().State
local f = a.o()
local g = a.b()
local h = g.RunService
local i = g.UserInputService
local j = a.q().ShiftLock
local k = a.s().GetBuffInfo
local l = a.v()
local m = a.L().Items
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
local t = d.Gyro
if t then
d.Humanoid.AutoRotate = true
t:Destroy()
d.Gyro = nil
end
end
local function t()
local u = false
local v = 0
while h.Heartbeat:Wait() do
if d.Status == "farm" then
d.StopDig = nil
local w = i.MouseBehavior == Enum.MouseBehavior.LockCenter
if u and not w then
v = os.clock() + 2
end
u = w
local x = d.FieldName
local y = d.FieldPosition
if not x or not y then
continue
end
local z = d.Root
local A = z.Position
local B, C
local D = e.face_bubbles
local E = e.face_gbubbles
if D or E then
for F, G in n do
if not D and not G.Gold then
continue
end
local H = G.Position
if l(H, G, n, F) ~= x then
continue
end
local I = H.X - A.X
local J = H.Z - A.Z
local K = I * I + J * J
if K > 36 and (not C or K > C) then
B = H
C = K
end
end
end
local F = e.face_balloons
local G = e.face_gballoons
if (F or G) and k"Tidal Surge"then
for H, I in o do
if not F and I.Body.BrickColor.Name ~= "Gold" then
continue
end
local J = I.Body.Position
if l(J, I, o, H) ~= x then
continue
end
local K = J.X - A.X
local L = J.Z - A.Z
local M = K * K + L * L
if M > 25 and (not C or M > C) then
B = J
C = M
end
end
end
if e.face_blooms then
for H, I in p do
local J = I.Position
if l(J, I, p, H) ~= x then
continue
end
local K = J.X - A.X
local L = J.Z - A.Z
local M = K * K + L * L
if M > 36 and (not C or M > C) then
B = J
C = M
end
end
end
if e.face_fires then
if e.face_refresh then
local H = false
local I
for J, K in q do
if not K.Active or K.Dark or l(J, K, q, J) ~= x then
continue
end
local L = K.End - os.clock()
local M = J.X - A.X
local N = J.Z - A.Z
local O = M * M + N * N
if L > 3 and O < 900 then
H = true
end
if O > 25 then
if
L < 3
and O < 900
and (not C or not I or O < C)
then
I = true
B = J
C = O
elseif not C or not I and O < C then
I = nil
B = J
C = O
end
end
end
if B and I then
d.StopDig = nil
else
d.StopDig = H
end
else
for H, I in q do
if not I.Active or I.Dark or l(H, I, q, H) ~= x then
continue
end
local J = H.X - A.X
local K = H.Z - A.Z
local L = J * J + K * K
if L > 25 and (not C or L > C) then
B = H
C = L
end
end
end
end
if not B and e.face_center then
local H = y.X - A.X
local I = y.Z - A.Z
local J = H * H + I * I
if J > 36 then
B = y
end
end
if e.face_method ~= "BodyGyro" then
s()
end
if e.face_method == "BodyGyro" then
local H = d.Gyro
if not H or not H.Parent then
j(false)
H = Instance.new"BodyGyro"
d.Gyro = H
H.D = 0
H.P = 5000
H.Parent = z
end
if B or e.face_direction then
local I = if B
then B
else A + (r[e.face_direction_dir] or r.North)
d.Humanoid.AutoRotate = false
H.MaxTorque = Vector3.new(0, math.huge, 0)
H.CFrame = CFrame.new(A, I)
else
d.Humanoid.AutoRotate = true
H.MaxTorque = Vector3.new(0, 0, 0)
end
elseif (B or e.face_direction) and os.clock() >= v then
local H = if B
then Vector3.new(B.X - A.X, 0, B.Z - A.Z).Unit
else r[e.face_direction_dir] or r.North
local I = z.Position
local J = I - H * 12 + Vector3.new(0, 8, 0)
j(true)
local K = workspace.CurrentCamera
K.CFrame = CFrame.lookAt(J, I)
end
else
u = false
d.StopDig = nil
s()
j(false)
end
end
end
return function(u)
if u and not f.Get"face"then
f.Add("face", t)
elseif
not u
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
d.StopDig = false
s()
j(false)
end
end
end a.M=function()local c=a.cache.M if not c then c={c=b()}a.cache.M=c end return c.c end end do local function b()
local c = a.L().Items
local d = a.h()
local e = a.b()
.LocalPlayer.PlayerGui.ScreenGui.Alerts
local f = a.u().FieldNames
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
end a.N=function()local c=a.cache.N if not c then c={c=b()}a.cache.N=c end return c.c end end do local function b()
local c = a.h()
local d = a.k().State
local e = a.b()
.LocalPlayer.Name
local f = a.L().Items
local g = f.Balloon
local function h(i)
local j = i:WaitForChild("PlayerName", 2)
if not j or not j:IsA"StringValue"or j.Value ~= e or not i.Parent or not c.Get"balloons1"then return end
local k = i:WaitForChild("BalloonBody", 2)
if not k or not k:IsA"Part"or not i.Parent or not c.Get"balloons1"then return end
g[i] = {
Body = k,
}
end
local function i(j)
g[j] = nil
end
return function()
local j = d.balloons
or d.face_balloons
or d.face_gballoons
or d.hide_balloons
if j and not c.Get"balloons1"then
local k = workspace.Balloons:FindFirstChild"FieldBalloons"
if k then
c.Add("balloons1", k.ChildAdded:Connect(h))
c.Add("balloons2", k.ChildRemoved:Connect(i))
for l, m in k:GetChildren() do
task.spawn(h, m)
end
end
elseif not j then
c.Disconnect"balloons1"
c.Disconnect"balloons2"
table.clear(g)
end
end
end a.O=function()local c=a.cache.O if not c then c={c=b()}a.cache.O=c end return c.c end end do local function b()
local c = a.n()
local d = a.h()
local e = a.k().State
local f = a.L().Items
local g = f.Cloud
local function h(i)
local j = i:WaitForChild("Plane", 2)
if not j or not j:IsA"Part"or not i.Parent or not d.Get"clouds1"then return end
g[i] = {
Plane = j,
}
c.EnabledTasks.clouds = true
c.CancelTask2"clouds"
end
local function i(j)
g[j] = nil
end
return function()
local j = e.clouds
if j and not d.Get"clouds1"then
local k = workspace:FindFirstChild"Clouds"
if k then
d.Add("clouds1", k.ChildAdded:Connect(h))
d.Add("clouds2", k.ChildRemoved:Connect(i))
for l, m in k:GetChildren() do
task.spawn(h, m)
end
end
elseif not j then
d.Disconnect"clouds1"
d.Disconnect"clouds2"
table.clear(g)
c.EnabledTasks.clouds = nil
end
end
end a.P=function()local c=a.cache.P if not c then c={c=b()}a.cache.P=c end return c.c end end do local function b()
local c= { LobNames = {}, Anomalies = {} }
local function d()
c.Lobs, c.LobBounces, c.Honey, c.Leaves = nil, nil, nil, nil
c.Coconuts, c.Showers, c.Bubbles, c.Flames = nil, nil, nil, nil
table.clear(c.LobNames)
table.clear(c.Anomalies)
end
local function e(f)
return c.Lobs == true or c.LobBounces == true or c.LobNames[f] == true
end
local function f()
return c.Lobs == true or c.LobBounces == true or next(c.LobNames) ~= nil
end
return { Now = c, Clear = d, Lob = e, AnyLob = f }
end a.Q=function()local c=a.cache.Q if not c then c={c=b()}a.cache.Q=c end return c.c end end do local function b()
local c = a.k().State
local d = a.Q().Now
local e = a.L().Items
local f = a.h()
local g = a.n()
local h = e.Leaves
local i = e.Sparkles
local j = e.AntFire
local function k(l)
local m = l.Name
local n = l.Parent
if not n then
return
end
if m == "FireParticles" then
j[n] = true
elseif n:IsA"BasePart"then
if m == "LeafBurst" then
h[n] = {}
if c.leaves or d.Leaves then
g.EnabledTasks.leaves = true
g.CancelTask2"leaves"
end
elseif m == "Sparkles" then
i[n] = {}
end
end
end
local function l(m)
local n = m.Name
local o = m.Parent
if not o then
return
end
if n == "FireParticles" then
j[o] = nil
elseif o:IsA"BasePart"then
if n == "LeafBurst" then
h[o] = nil
elseif n == "Sparkles" then
i[o] = nil
end
end
end
return function()
if not c.leaves and not d.Leaves then
table.clear(h)
table.clear(i)
g.EnabledTasks.leaves = nil
end
if not c.ant and not c.quest_ants then
table.clear(j)
end
local m = c.leaves or c.ant or c.quest_ants or d.Leaves
if m and not f.Get"flowers1"then
local n = workspace:FindFirstChild"Flowers"
if n then
f.Add("flowers1", n.DescendantAdded:Connect(k))
f.Add("flowers2", n.DescendantRemoving:Connect(l))
for o, p in n:QueryDescendants"#FireParticles,#LeafBurst,#Sparkles"do
k(p)
end
end
elseif not m then
f.Disconnect"flowers1"
f.Disconnect"flowers2"
end
end
end a.R=function()local c=a.cache.R if not c then c={c=b()}a.cache.R=c end return c.c end end do local function b()a.g()
local d = a.s().Events
local e = a.h()
local f = a.k().State
local g = a.L().Items
local h = a.n()
local i = h.CancelTask2
local function j()
if f.xflame then
i"xflame_lineup"
end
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
h.EnabledTasks.xflame_lineup = f.xflame or nil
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
end a.S=function()local c=a.cache.S if not c then c={c=b()}a.cache.S=c end return c.c end end do local function b()a.g()
local d = a.s()
local e = a.b()
.ReplicatedStorage
local f = d.SecureCall
local g = (require(e.ClientStatCache) )local h = e.Activatables:FindFirstChild"Runes"
local function i(j, k)
local l, m = pcall(j)
return if l then m else k
end
local j= i(function()
return (require )(h)
end, nil)
local function k(l, m, ...)
if l == "Runes" then
local n = if m then "ButtonText" else "ButtonEffect"
return f(j[n], e.Activatables, ...)
end
return (d.Button )(l, m, ...)
end
local function l(m, n)
local o = m:FindFirstChild"Requirements"or m:FindFirstChild"HideRequirements"
if not o or not o:IsA"ModuleScript"then
return true
end
return d.StatTools.CheckReqs(n, (require(o) ))
end
local function m(n, o)
f(g.Set, e.ClientStatTools, g, n, o)
end
local function n(o)
return d.GetMobCooldown(o)
end
local function o()
local p = e.Gui.RoboBearGui
f(((require(p) )).ClosePromptBox, p)
local q = e.MusicPlayer
f(((require(q) )).SetClientOverrideSong, q, nil)
end
local p = {
Button = k,
MeetsRequirements = l,
SetCache = m,
MobTimeLeft = n,
CloseRBCPrompt = o,
BeeTypes = (require(e.BeeTypes) )
,
RBCUpgrades = (i(function()
return require((e ).RBCUpgrades)
end, {
GetUpgrades = function()
return {}
end,
}) )
,
}
return ((setmetatable(p, { __index = d }) )) end a.T=function()local c=a.cache.T if not c then c={c=b()}a.cache.T=c end return c.c end end do local function b()
local c = 3
local function d(e, f, g, h)
if e.Tool and e.Tool ~= g then
return false
end
return e.Field == f or e.Color ~= nil and e.Color == h(f)
end
local function e(f, g)
if not g then
return true
elseif f.Current ~= g.Current then
return f.Current
elseif f.Score ~= g.Score then
return f.Score > g.Score
end
return f.Amount < g.Amount
end
local function f(g, h)
local i= {}
local j= {}
for k, l in g do
local m = `{l.Field}|{l.Tool or ""}`
if j[m] then
continue
end
j[m] = true
local n
local o = 0
local p = {}
for q, r in g do
if not d(r, l.Field, l.Tool, h) then
continue
end
table.insert(p, r.Index)
o += 1
if e(r, n) then
n = r
end
end
if n then
o += n.Score + (if n.Current then c else 0)
table.insert(i, {
Spot = { Field = l.Field, Tool = l.Tool, Leader = n.Index, Matched = p },
Value = o,
Amount = n.Amount,
})
end
end
table.sort(i, function(k, l)
if k.Value ~= l.Value then
return k.Value > l.Value
elseif k.Amount ~= l.Amount then
return k.Amount < l.Amount
end
return k.Spot.Leader < l.Spot.Leader
end)
local k = {}
for l, m in i do
k[l] = m.Spot
end
return k
end
local function g(h)
if not h then
return 0
end
local i, j = h[2], h[3]
return if i and j then math.max(math.ceil(j - i), 0) else 0
end
local h= {
SunflowerBeamsLevelUps = "Sunflower Field",
SunflowerBeamsReachedLevel = "Sunflower Field",
BambooShootsGrown = "Bamboo Field",
BramblesDefeated = "Rose Field",
TenaciousBramblesDefeated = "Rose Field",
RosebudReachedLevel = "Rose Field",
}
local i= {
["Make Honey"] = true,
["Convert Pollen"] = true,
["Collect Items"] = true,
}
local j= {
["Catch Falling Coconuts"] = "Coconuts",
["Catch Falling Beesmas Lights"] = "Showers",
["Pop Bubbles"] = "Bubbles",
["Spawn Flames"] = "Flames",
["Collect Flame Heat"] = "Flames",
}
local k= {
LobBounces = "LobBounces",
BubblegumGrenadeLobsCaught = "Lobs",
["Inspire BuffStacks"] = "Showers",
["Conversion Links"] = "Nothing",
}
local l= {
["Defeat Snowbear"] = "snowbear",
["Complete Robo Party Rank"] = "roboparty",
["Complete RBC Quests"] = "rbc_enabled",
["Complete RBC Round"] = "rbc_enabled",
["Pick Bees In RBC"] = "rbc_enabled",
["Give Presents"] = "presents_give",
}
local m= {
["RBCRound5+Completions"] = "rbc_enabled",
RBCHiveCombosActivated = "rbc_enabled",
RoboPartiesCompleted = "roboparty",
["Robo Party Blessing BuffStacks"] = "roboparty",
["Mondo Chick Blessing BuffStacks"] = "mondo",
["Puffshroom Blessing BuffStacks"] = "puffs_enabled",
DamageToPuffshrooms = "puffs_enabled",
StickerStackActivations = "stacker",
FieldBoostStacks = "boosters_enabled",
}
local n= {
["Stick Bug"] = "stick_bug",
["Defense Totem"] = "stick_bug",
["Windy Bee"] = "windy",
["Vicious Bee"] = "vicious",
["Mondo Chick"] = "mondo",
["Coconut Crab"] = "crab",
Sprout = "sprouts_enabled",
Honeystorm = "honeystorm",
Puffshroom = "puffs_enabled",
}
local o= {
Lob = "Lobs",
Honey = "Honey",
["Honey In Hub Field"] = "Honey",
Treat = "Honey",
Leaves = "Leaves",
}
local function p(q)
return string.match(q, "^(.+) Lob$")
end
local function q(r, s, t)
local u = j[r]
if u then
return { Kind = u }
elseif i[r] then
return { Kind = "Nothing" }
elseif l[r] then
return { Kind = "Option", Option = l[r] }
end
if r == "Have Total" then
local v= if type(s) == "table" then s else nil
if v and v[1] == "RuneAnomalies" then
local w = h[v[2] or ""]
return { Kind = "Anomaly", Names = if w then { w } else nil }
end
local w = if type(s) == "string" then m[s] else nil
if w then
return { Kind = "Option", Option = w }
end
local x = if type(s) == "string" then k[s] else nil
return if x then { Kind = x } else nil
elseif r ~= "Collect Tokens" then
return nil
end
if type(t) == "table" then
local v = {}
for w, x in t do
local y = if type(x) == "string" then p(x) else nil
if y then
table.insert(v, y)
end
end
return if #v > 0 then { Kind = "Lobs", Names = v } else nil
elseif type(s) ~= "string" then
return { Kind = "Nothing" }
end
local v = n[s]
if v then
return { Kind = "Option", Option = v }
end
local w = o[s]
if w then
return { Kind = w }
end
local x = p(s)
if x then
return { Kind = "Lobs", Names = { x } }
elseif string.find(s, "Ability$") then
return { Kind = "Nothing" }
elseif string.find(s, "^In ") or string.find(s, "Planter", 1, true) then
return nil
end
return { Kind = "Token", Names = { s } }
end
local function r(s)
return if type(s) == "string" then string.match(s, "^In (.+)$") else nil
end
return {
Extra = q,
TokenField = r,
Rank = f,
Left = g,
}
end a.U=function()local c=a.cache.U if not c then c={c=b()}a.cache.U=c end return c.c end end do local function b()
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
end a.V=function()local c=a.cache.V if not c then c={c=b()}a.cache.V=c end return c.c end end do local function b()
local c = a.T()
local d = a.V()
local e= {
["Gummy Mask"] = d.GummyBearShop,
Gummyballer=d.GummyBearShop,
["Bubble Mask"] = d.BlueHQ,
["Tide Popper"] = d.BlueHQ,
["Fire Mask"] = d.RedHQ,
["Dark Scythe"] = d.RedHQ,
["Diamond Mask"] = d.DiamondMaskShop,
["Demon Mask"] = d.LavaShop,
["Honey Mask"] = d.MasterRoomShop,
["Petal Wand"] = d["Petal Shop"],
Scooper=
d.BasicShop,
Rake=d.BasicShop,
Clippers=d.BasicShop,
Magnet=d.BasicShop,
Vacuum=d.BasicShop,
["Super-Scooper"] = d.ProShop,
Pulsar=d.ProShop,
["Electro-Magnet"] = d.ProShop,
Scissors=d.ProShop,
["Honey Dipper"] = d.ProShop,
["Bubble Wand"] = d.BlueHQ,
Scythe=d.RedHQ,
["Golden Rake"] = d.Mountaintop,
["Spark Staff"] = d.Mountaintop,
["Porcelain Dipper"] = d.Mountaintop,
}
local function f(g)
return e[g] ~= nil and table.find(c.Cache().Collectors, g) ~= nil
end
return {
ShopMap = e,
CanSwitchTo = f,
}
end a.W=function()local c=a.cache.W if not c then c={c=b()}a.cache.W=c end return c.c end end do local function b()a.g()
local d = a.k().State
local e = a.u().FieldNames
local f = a.L().Items
local g = a.r()
local h = a.b()
.ReplicatedStorage
local i = a.T()
local j = i.Cache
local k = a.U()
local l = a.Q()local m = a.W().CanSwitchTo
local n = 1
local o = 0
local p= {
List = {},
Priority = {},
Planters = {},
Puffshrooms = {},
Left = {},
Tasks = {},
}
local function q(r, s)
return d.quest_all_npcs
or r == "Black Bear" and not s and d.quest_blackbear
or r == "Mother Bear" and d.quest_motherbear
or r == "Panda Bear" and d.quest_pandabear
or r == "Science Bear" and d.quest_sciencebear
or r == "Dapper Bear" and d.quest_dapperbear
or r == "Onett" and d.quest_onett
or r == "Spirit Bear" and d.quest_spiritbear
or r == "Black Bear" and s and d.quest_blackbear2
or r == "Brown Bear" and d.quest_brownbear
or r == "Bucko Bee" and d.quest_buckobee
or r == "Riley Bee" and d.quest_rileybee
or r == "Honey Bee" and d.quest_honeybee
or r == "Polar Bear" and d.quest_polarbear
or r == "Stick Bug" and d.quest_stickbug
or string.find(r, "Gummy Bear", 1, true) and d.quest_gummybear
or string.find(r, "Bee Bear", 1, true) and d.quest_beebear
end
local function r(s)
if s.Type == "Collect Pollen" then
if s.Zone == "Ant Field" then
return d.quest_ants and "Ant" or nil
else
return if d.quest_pollen then "Farm" else nil
end
elseif s.Type == "Collect Goo" then
if s.Zone == "Ant Field" then
return d.quest_ants and "Ant" or nil
else
return if d.quest_goo then "Goo" else nil
end
elseif s.Type == "Defeat Monsters" then
if string.find(s.MonsterType, "Ant", 1, true) then
return d.quest_ants and "Ant" or nil
else
return if d.quest_mobs then "Mob" else nil
end
elseif s.Type == "Collect Tokens" then
if d.quest_duped_tokens and s.Tag == "Duped Ability" then
return "Duped"
elseif d.quest_rage_tokens and s.Tag == "Rage" then
return "Rage"
elseif d.quest_planters and s.Tag and string.find(s.Tag, "Planter", 1, true) then
return "Planter Tokens"
elseif d.quest_pollen and e[k.TokenField(s.Tag) or ""] then
return "Farm"
end
elseif s.Type == "Use Toy" then
return if d.quest_toys then "Toy" else nil
elseif s.Type == "Match Pairs" then
return if d.quest_memory_match then "Match" else nil
elseif s.Type == "Donate To Wind Shrine" then
return if d.quest_windshrine then "Donate" else nil
elseif s.Type == "Craft Ingredients" then
return if d.quest_craft then "Craft" else nil
elseif s.Type == "Share Jelly Beans" then
return if d.quest_share_beans then "Share" else nil
elseif s.Type == "Defeat Puffshrooms" then
return if d.quest_puffs then "Puffshrooms" else nil
elseif s.Type == "Have Total" then
local t = s.Tag
if d.quest_petals and type(t) == "table" and t[1] == "Petals" then
return "Petals"
end
elseif s.Type == "Use Items" then
if s.Item == "RoyalJelly" then
return if d.quest_rj then "RJ" else nil
else
return if d.quest_items or d.quest_feed_bees then "Items" else nil
end
elseif s.Type == "Feed Treats" then
return if d.quest_feed_bees then "Feed" else nil
elseif s.Type == "Have Bees" then
return if d.quest_level_bees and s.Level then "Level" else nil
elseif s.Type == "Collect Items" then
return if d.quest_planters and s.Source == "Planter" then "Planter Items" else nil
elseif s.Type == "Collect Nectar" then
return if d.quest_planters and s.NectarType then "Planter Nectar" else nil
end
return nil
end
local s = f.TaskPrioTokens
local t= {}
local function u(v)
local w = k.Extra(v.Type, v.Tag, v.Tags)
if not w then
return false
elseif w.Kind == "Option" then
return (d )[w.Option] == true
end
local x, y = l.Now, w.Names
if w.Kind == "Lobs" then
if y then
for z, A in y do
x.LobNames[A] = true
end
else
x.Lobs = true
end
elseif w.Kind == "Token" then
for z, A in y or {} do
t[A] = true
s[A] = true
end
elseif w.Kind == "Anomaly" then
for z, A in y or { "Sunflower Field", "Bamboo Field", "Rose Field" } do
x.Anomalies[A] = true
end
return d.rune_auto or d.anomaly_farm
elseif w.Kind ~= "Nothing" then
(x )[w.Kind] = true
end
return true
end
local function v()
l.Clear()
for w in t do
s[w] = nil
end
table.clear(t)
end
local function w(x)
local y = p.Current
return y ~= nil and x.Title == y.Title and x.Description == y.Description
end
local function x(y)
local z = 0
if y.Type == "Duped" then
z += 20
elseif y.Type2 == "Field" then
z += 2
elseif y.Type2 == "Color" then
z += 1
end
if y.Type == "Goo" then
z += 5
end
if d.quest_bear_priority and y.NPC and y.NPC == d.quest_first_bear then
z += 50
end
if d.quest_xmas_prio and y.Theme == "Xmas" then
z += 10
end
return z
end
local function y(z, A)
local B, C = w(z), w(A)
if B ~= C then
return B
end
local D, E = x(z), x(A)
if D ~= E then
return D > E
end
return (z.Amount or math.huge) < (A.Amount or math.huge)
end
local function z()
if os.clock() - o < n then
return
end
local A = j()
local B, C = p.List, p.Priority
local D, E = p.Planters, p.Puffshrooms
table.clear(B)
table.clear(C)
table.clear(D)
table.clear(E)
table.clear(p.Left)
v()
local F
for G, H in A.Quests.Active do
local I = i.QuestData[H.Name]
if
I
and I.NPC
and not I.Hidden
and (d.quest_xmas and I.Theme == "Xmas" or I.Theme ~= "Xmas")
and q(I.NPC, I.Repeatable)
then
local J = I.Tasks
local K = i.QuestProgress(J, A, H.StartValues, I.Name)
if type(J) == "function" then
J = g(J, h.Quests, A)
end
if type(J) == "table" then
for L, M in K do
if M[1] >= 1 then
continue
end
local N = J[L]
local O = r(N)
local P = d.quest_anywhere and u(N)
if not O then
if not P then
table.insert(p.Left, { Quest = I, Task = N })
end
continue
end
local Q = N.Description
if type(Q) == "function" then
Q = g(Q, h.Gui.QuestMenu.QuestMenuData, A)
end
if type(Q) ~= "string" then
continue
end
local R = I.DisplayName
if R then
if type(R) == "function" then
R = g(R, h.Gui.QuestMenu.QuestMenuData, A)
end
if type(R) ~= "string" then
continue
end
end
local S= {
Type = O,
Title = R or I.Name,
Description = Q,
Theme = I.Theme,
NPC = I.NPC,
}
if O == "Farm" or O == "Goo" then
local T = if N.Tag then i.Collectors[N.Tag] else nil
if T and not T.Restricted then
local U = N.Tag
if
U ~= A.EquippedCollector and not (d.quest_tools and m(U))
then
continue
end
S.Tool = U
end
local U = N.Zone or k.TokenField(N.Tag)
local V = U and e[U] ~= nil
local W = N.Color
if not V and not W then
continue
end
local X = N.Amount
if type(X) == "function" then
X = g(X, h.Quests, A)
end
if type(X) ~= "number" then
continue
end
S.Amount = X
S.NPC = I.NPC
if V then
S.Type2 = "Field"
S.Field = U
elseif W then
S.Type2 = "Color"
S.Color = W
end
table.insert(B, S)
elseif O == "Duped" then
local T = f.CorruptedField
if not T then
continue
end
S.NPC = I.NPC
S.Field = T
table.insert(B, S)
elseif O == "Petals" then
local T = if (N.Tag[3] == "InByColor" or N.Tag[3] == "In")
then N.Tag[4]
else nil
local U = if T then N.Tag[5] else N.Tag[3]
if T and e[T] then
S.Field = T
S.NPC = I.NPC
table.insert(B, S)
elseif not T and U then
S.Color = U
S.NPC = I.NPC
table.insert(B, S)
end
elseif O == "Items" or O == "Feed" then
local T = N.Item or "Treat"
local U = i.EggTypes[T]
local V = U ~= nil and U.TreatValue ~= nil
if U and (if V then d.quest_feed_bees else d.quest_items) then
S.Type = if V then "Feed" else "Items"
S.Item = T
S.Left = k.Left(M)
S.Progress = M
table.insert(C, S)
end
elseif
O == "Craft"
or O == "Share"
or O == "RJ"
or O == "Donate"
or O == "Level"
then
S.Level = N.Level
S.Progress = M
S.Item = N.Item
S.Left = k.Left(M)
table.insert(C, S)
elseif O == "Puffshrooms" then
S.Field = N.Zone
table.insert(E, S)
elseif O == "Ant" or O == "Rage" or O == "Match" then
if O == "Rage" then
F, t.Rage, s.Rage = true, true, true
end
table.insert(C, S)
elseif O == "Mob" then
S.MonsterType = N.MonsterType
table.insert(C, S)
elseif O == "Toy" then
S.Toy = N.Toy
table.insert(C, S)
elseif O == "Planter Tokens" then
local T, U = string.gsub(N.Tag, "Planter In ", "")
if e[T] then
S.Field = T
elseif U == 0 then
S.Planter = N.Tag
end
if S.Field or S.Planter then
table.insert(D, S)
end
elseif O == "Planter Items" then
S.Item = N.Item
table.insert(D, S)
elseif O == "Planter Nectar" then
S.NectarType = N.NectarType
S.Progress = M
table.insert(D, S)
end
end
end
end
end
o = os.clock()
p.RageTokens = F
table.sort(B, y)
table.sort(D, function(G, H)
return G.Type ~= "Planter Nectar" and H.Type == "Planter Nectar"
end)
end
local function A()
o = 0
p.Current = nil
if not d.quest_enabled then
v()
end
table.clear(p.Tasks)
end
return {
State = p,
Refresh = z,
Reset = A,
Score = x,
IsCurrent = w,
}
end a.X=function()local c=a.cache.X if not c then c={c=b()}a.cache.X=c end return c.c end end do local function b()
local c = a.u().FieldNames
local d = a.L().Items
local e = a.s().IsMobReady
return function(f)
return c[f] == true
and (f ~= "Stump Field" or not e"StumpSnail")
and (f ~= "Coconut Field" or not e"CoconutCrab")
and (f ~= "Mountain Top Field" or not d.Mondo)
end
end a.Y=function()local c=a.cache.Y if not c then c={c=b()}a.cache.Y=c end return c.c end end do local function b()a.g()
local d = a.k().State
local e = a.X().State
local f = a.Y()
local g = a.s().GetBuffInfo
local h= {
Common = 1,
Rare = 2,
Epic = 3,
Legendary = 4,
Mythic = 5,
}
local i = 75E2
local function j(k)
if not (d.quest_enabled and d.quest_puffs) then
return false
end
for l, m in e.Puffshrooms do
if not m.Field or m.Field == k then
return true
end
end
return false
end
local function k()
if not d.puffs_maintain then
return false
end
local l, m = g"Puffshroom Blessing"
return l ~= nil and m == 100 and workspace:GetServerTimeNow() - l < i
end
local function l(m)
local n, o = string.match(m, "(%d+):(%d+)")
if n and o then
return (tonumber(n) or 0) * 60 + (tonumber(o) or 0)
end
return tonumber(string.match(m, "(%d+)s")) or 0
end
local function m(n)
if d.puffs_priority_fields[n] then
return true
end
if d.quest_enabled and d.quest_puffs then
for o, p in e.Puffshrooms do
if p.Field == n then
return true
end
end
end
return false
end
local function n(o)
if d.puffs_fields_bl[o] or not f(o) then
return false
end
return d.puffs_enabled and not k() or j(o)
end
local function o(p)
return p.Level >= d.puffs_min_lvl
and p.Level <= d.puffs_max_lvl
and p.Rarity >= (h[d.puffs_min_rarity] or 1)
and l(p.TimeLabel.Text) >= d.puffs_min_time
and n(p.Field)
end
return {
Rarities = h,
IsPriorityField = m,
IsFieldAllowed = n,
IsAllowed = o,
}
end a.Z=function()local c=a.cache.Z if not c then c={c=b()}a.cache.Z=c end return c.c end end do local function b()
local c = a.i()
local d = c.Context
local e = a.k().State
local f = a.h()
local g = a.u().Find
local h = a.n()
local i = h.EnabledTasks
local j = a.Z()
local k = j.Rarities
local l = a.L().Items
local m = l.Puffshroom
local function n(o)
for p, q in o:GetChildren() do
if q.Name ~= "BarRow" then
continue
end
local r = q:WaitForChild("Bar", 2)
local s = if r then r:WaitForChild("FillBar", 2) else nil
local t = if r then r:WaitForChild("NumberLabel", 2) else nil
if
s
and t
and s:IsA"Frame"
and t:IsA"TextLabel"
and s.BackgroundColor3 == Color3.fromRGB(157, 114, 73)
then
return t
end
end
return nil
end
local function o(p)
local q = p:WaitForChild("Puffball Stem", 2)
if not q or not q:IsA"BasePart"then
return
end
local r = p:WaitForChild("Puffball Top", 2)
local s = if r then r:WaitForChild("Attachment", 2) else nil
local t = if s then s:WaitForChild("Gui", 2) else nil
local u = if t then t:WaitForChild("NameRow", 2) else nil
local v = if u then u:WaitForChild("TextLabel", 2) else nil
if not t or not v or not v:IsA"TextLabel"then
return
end
local w = n(t)
if not w then
return
end
local x = q.Position
local y = g(x)
if not y or not p.Parent or not f.Get"puffshrooms1"then
return
end
local z = string.match(p.Name, "Model(%a+)") or "Common"
local A = k[z] or 1
local B = {
Rarity = A,
RarityName = z,
Level = tonumber(string.match(v.Text, "Lvl (%d+)")) or 1,
TimeLabel = w,
Pos = x,
Field = y,
}
m[p] = B
i.puffshrooms = true
local C = c.Task1
if l.PuffshroomLooting or not C then
return
end
local D = l.PuffshroomCurrent
local E = if D then m[D] else nil
local F = h.Priorities.puffshrooms
if
(
C.Name ~= "puffshrooms" and F and F < C.Priority
or C.Name == "puffshrooms" and E and A > E.Rarity
) and j.IsAllowed(B)
then
l.PuffshroomCurrent = nil
d.Cancelled = true
end
end
local function p(q)
m[q] = nil
end
return function()
local q = e.puffs_enabled or e.quest_enabled and e.quest_puffs
if q and not f.Get"puffshrooms1"then
local r = workspace:FindFirstChild"Happenings"
local s = if r then r:FindFirstChild"Puffshrooms"else nil
if s then
f.Add("puffshrooms1", s.ChildAdded:Connect(o))
f.Add("puffshrooms2", s.ChildRemoved:Connect(p))
for t, u in s:GetChildren() do
task.spawn(o, u)
end
end
elseif not q then
f.Disconnect"puffshrooms1"
f.Disconnect"puffshrooms2"
table.clear(m)
table.clear(l.PuffshroomSpore)
end
l.PuffshroomCurrent = nil
l.PuffshroomLooting = nil
h.Cancel("puffshrooms", q, c.Task1, "Cancelled", true)
end
end a._=function()local c=a.cache._ if not c then c={c=b()}a.cache._=c end return c.c end end do local function b()
local c = a.i()
local d = c.Context
local e = a.k().State
local f = a.h()
local g = a.u().Find
local h = a.n()
local i = h.EnabledTasks
local j = a.L().Items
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
local t = j.SproutCurrent
local u = if t then k[t] else nil
local v = h.Priorities.sprouts
if
s.Name ~= "sprouts" and v and v < s.Priority
or s.Name == "sprouts" and u and r > u.Rarity
then
j.SproutCurrent = nil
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
j.SproutCurrent = nil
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
end a.aa=function()local c=a.cache.aa if not c then c={c=b()}a.cache.aa=c end return c.c end end do local function b()a.g()
local d = a.n()
local e = a.k().State
local f = a.L()
local g = f.List
local h = f.Items.Bloom
local i = a.s().Events
local j = event_handler(i.PoppablePlant_Spawn.OnClientEvent)
local k = event_handler(i.PoppablePlant_Update.OnClientEvent)
local l = event_handler(i.PoppablePlant_Remove.OnClientEvent)
local m
local n
local o
local function p(q, ...)
local r = e.blooms or e.quest_near_blooms
if r or e.face_blooms then
h[q.ID] = {
Position = q.Pos,
Petals = q.Petals,
}
if r then
d.EnabledTasks.blooms = true
d.CancelTask2"blooms"
end
end
if not e.hide_blooms then
return m(q, ...)
end
end
local function q(...)
if not e.hide_blooms then
return n(...)
end
end
local function r(s, ...)
h[s] = nil
return o(s, ...)
end
return function()
if j and k and l then
local s = isfunctionhooked(j)
if
not e.blooms
and not e.quest_near_blooms
and not e.face_blooms
and not e.hide_blooms
then
if s then
for t, u in { j, k, l } do
restorefunction(u)
g[u] = nil
end
end
table.clear(h)
elseif not s then
m = hookfunction(j, newcclosure(p))
g[j] = true
n = hookfunction(k, newcclosure(q))
g[k] = true
o = hookfunction(l, newcclosure(r))
g[l] = true
end
end
end
end a.ab=function()local c=a.cache.ab if not c then c={c=b()}a.cache.ab=c end return c.c end end do local function b()
local c= {
{
Name = "Inspire",
Icon = "2000457501",
Default = true,
Color = Color3.fromRGB(95, 76, 98),
IconColor = Color3.fromRGB(252, 253, 10),
},
{
Name = "Scratch",
Icon = "1104415222",
Default = true,
Color = Color3.fromRGB(0, 0, 0),
IconColor = Color3.fromRGB(249, 157, 39),
},
{ Name = "Festive Mark", Icon = "6077288982", Default = true, Color = Color3.fromRGB(232, 68, 71) },
{ Name = "Blue Boost", Icon = "1442863423", Color = Color3.fromRGB(144, 255, 142) },
{ Name = "Red Boost", Icon = "1442859163", Color = Color3.fromRGB(144, 255, 142) },
{ Name = "Haste", Icon = "65867881", Color = Color3.fromRGB(240, 240, 240) },
{ Name = "Focus", Icon = "1629649299", Color = Color3.fromRGB(34, 255, 6), IconColor = Color3.fromRGB(20, 20, 20) },
{
Name = "Melody",
Icon = "253828517",
Color = Color3.fromRGB(240, 240, 240),
IconColor = Color3.fromRGB(20, 20, 20),
},
{ Name = "Baby Love", Icon = "1472256444", Color = Color3.fromRGB(141, 228, 243) },
{
Name = "Inflate Balloon",
Icon = "8083436978",
Color = Color3.fromRGB(250, 253, 56),
IconColor = Color3.fromRGB(35, 75, 255),
},
{ Name = "Surprise Party", Icon = "8083943936", Color = Color3.fromRGB(250, 253, 56) },
{ Name = "Fuzz Bombs", Icon = "4889322534", Color = Color3.fromRGB(171, 129, 99) },
{ Name = "Pollen Haze", Icon = "4889470194", Color = Color3.fromRGB(139, 180, 120) },
{ Name = "Target Practice", Icon = "8173559749", Color = Color3.fromRGB(123, 61, 159) },
{
Name = "Flame Fuel",
Icon = "4528208186",
Color = Color3.fromRGB(183, 42, 24),
IconColor = Color3.fromRGB(20, 20, 20),
},
{
Name = "Summon Frog",
Icon = "4528414666",
Color = Color3.fromRGB(79, 217, 168),
IconColor = Color3.fromRGB(61, 110, 63),
},
{ Name = "Pollen Mark", Icon = "2499540966", Color = Color3.fromRGB(250, 250, 250) },
{ Name = "Honey Mark", Icon = "2499514197", Color = Color3.fromRGB(250, 250, 250) },
{ Name = "Mark Surge", Icon = "4528379338", Color = Color3.fromRGB(145, 149, 159) },
{ Name = "Festive Gift", Icon = "1874564120", DisplayIcon = "2652424740", Color = Color3.fromRGB(100, 3, 1) },
{
Name = "Inferno",
Icon = "4519549299",
Color = Color3.fromRGB(183, 42, 24),
IconColor = Color3.fromRGB(255, 219, 12),
},
{ Name = "Triangulate", Icon = "4519523935", Color = Color3.fromRGB(183, 188, 200) },
{ Name = "Tornado", Icon = "3582519526", Color = Color3.fromRGB(159, 177, 197) },
}
return c
end a.ac=function()local c=a.cache.ac if not c then c={c=b()}a.cache.ac=c end return c.c end end do local function b()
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
end a.ad=function()local c=a.cache.ad if not c then c={c=b()}a.cache.ad=c end return c.c end end do local function b()a.g()
local d = a.n()
local e = a.k().State
local f = a.ac()
local g = a.ad()
local h = a.L()
local i = h.List
local j = h.Items
local k = a.s().Events
local l = event_handler(k.DupedTokenCreate.OnClientEvent)
local m = event_handler(k.DupedTokenDestroy.OnClientEvent)
local n = event_handler(k.DupedTokenCharge.OnClientEvent)
local o = event_handler(k.DupedTokenUncharge.OnClientEvent)
local p
local q
local r
local s
local t = j.DupedIdMap
local u = j.DupedTokens
local v = j.DupedBear
local w = j.DupedSmiley
local x= {
Bucket = v,
Task = "duped_bear",
}
local y= {
Bucket = w,
Task = "duped_smiley",
}
local z= {
Bucket = u,
Task = "duped_tokens",
}
local A= {
["rbxassetid://5877939956"] = y,
}
for B, C in g do
A[C] = x
end
local B= {}
for C, D in f do
B[`rbxassetid://{D.Icon}`] = D.Name
B[`http://www.roblox.com/asset/?id={D.Icon}`] = D.Name
end
local function C(D, ...)
if e.duped_tokens or e.quest_duped_tokens or e.smiley then
local E = A[D.Icon] or z
local F = E.Bucket
local G = E.Task
local H = D.ID
local I = os.clock()
local J = I + (D.EndTime - workspace.ServerTime.Value)
local K= {
Position = D.Pos,
Icon = D.Icon,
Name = B[D.Icon],
Start = I,
End = J,
Bucket = F,
}
F[H] = K
t[H] = K
local L = if E == y
then e.smiley
else e.duped_tokens or e.quest_duped_tokens
if L then
d.EnabledTasks[G] = true
if E ~= z then
task.delay(J - I - 4, function()
d.CancelTask2(G)
end)
else
d.CancelTask2(G)
end
end
end
if not e.hide_duped_tokens then
return p(D, ...)
end
end
local function D(E, F, ...)
local G = t[E]
if G then
t[E] = nil
local H = G.Bucket
H[E] = nil
end
return q(E, F, ...)
end
local function E(F, ...)
local G = t[F]
if G and not G.ChargeStart then
G.ChargeStart = os.clock()
end
if not e.hide_duped_tokens then
return r(F, ...)
end
end
local function F(G, ...)
local H = t[G]
if H then
H.ChargeStart = nil
end
if not e.hide_duped_tokens then
return s(G, ...)
end
end
return function()
if l and m and n and o then
local G = isfunctionhooked(l)
local H = e.duped_tokens or e.quest_duped_tokens
if not H then
d.EnabledTasks.duped_bear = nil
d.EnabledTasks.duped_tokens = nil
end
if not e.smiley then
d.EnabledTasks.duped_smiley = nil
end
if not H and not e.smiley and not e.hide_duped_tokens then
if G then
for I, J in { l, m, n, o } do
restorefunction(J)
i[J] = nil
end
end
table.clear(t)
table.clear(u)
table.clear(v)
table.clear(w)
elseif not G then
p = hookfunction(l, newcclosure(C))
i[l] = true
q = hookfunction(m, newcclosure(D))
i[m] = true
r = hookfunction(n, newcclosure(E))
i[n] = true
s = hookfunction(o, newcclosure(F))
i[o] = true
end
end
end
end a.ae=function()local c=a.cache.ae if not c then c={c=b()}a.cache.ae=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.k().State
local f = a.b()
.LocalPlayer
local g = a.L()local h = g.List
local i = g.Items.Mark
local j = g.Items.PreciseMark
local k = "http://www.roblox.com/asset/?id=8173559749"
local l = a.s().Events
local m = event_handler(l.StationEvent.OnClientEvent)
local n
local function o(p, q, ...)
if q == "Spawn" then
if not e.hide_marks then
n(p, q, ...)
end
local r = p
local s = r.Model
local t = r.Id
if r.Targets then
local u = false
for v, w in r.Targets do
if w == f then
u = true
break
end
end
if not u then
if e.hide_marks then
s:Destroy()
end
return
end
end
local u = s:WaitForChild("Base", 1)
if not u or not u:IsA"Part"or not d.Active then
if e.hide_marks then
s:Destroy()
end
return
end
i[t] = {
Position = u.Position,
Radius = r.Radius,
Model = if e.hide_marks then nil else s,
}
local v = s:WaitForChild("Sign", 1)
local w = if v then v:WaitForChild("FrontDecal", 1) else nil
if w and w:IsA"Decal"and d.Active and w.Texture == k then
j[t] = true
end
if e.hide_marks then
s:Destroy()
end
else
if q == "AnimDestroy" then
local r = p
local s = r.Id
i[s] = nil
j[s] = nil
end
if q == "AnimDestroy" or not e.hide_marks then
return n(p, q, ...)
end
end
end
return function()
if m then
if e.hide_marks then
for p, q in i do
if q then
local r = q.Model
if r then
r:Destroy()
q.Model = nil
end
end
end
end
local p = isfunctionhooked(m)
if
not e.marks
and not e.hide_marks
and not e.smiley_marks
and not e.scorching
then
if p then
restorefunction(m)
h[m] = nil
end
table.clear(i)
table.clear(j)
elseif not p then
n = hookfunction(m, newcclosure(o))
h[m] = true
end
end
end
end a.af=function()local c=a.cache.af if not c then c={c=b()}a.cache.af=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = d.OnChange
local f = d.State
local g = a.i()
local h = g.Context
local i = a.n()
local j = i.EnabledTasks
local k = a.M()
local l = a.N()
local m = a.O()
local n = a.P()
local o = a.R()
local p = a.S()
local q = a._()
local r = a.aa()
local s = a.ab()
local t = a.ae()
local u = a.af()
do
e("field", function(v)
local w = g.Task1
if v and w and w.Name == "set_field" then
h.Cancelled = true
end
end)
do
local function v(w)
m()
k(w)
end
for w, x in { "face_balloons", "face_gballoons" } do
e(x, v)
end
for w, x in { "face_bubbles", "face_gbubbles", "face_center", "face_direction", "face_fires" } do
e(x, k)
end
e("face_blooms", function(w)
s()
k(w)
end)
end
end
do
local v = {
"fuzz_bombs",
"combo",
"coconuts",
"showers",
}
for w, x in v do
e(x, function(y)
if not y then
j[x] = nil
end
end)
end
local function w()
j.interrupt = f.scorching or f.pop_star or f.gummy_star or nil
end
local function x()
if not f.bubbles and not f.pop_star then
j.bubbles = nil
end
end
e("gummy_star", w)
e("bubbles", x)
e("pop_star", function()
x()
w()
end)
e("clouds", n)
e("leaves", o)
local function y()
j.overlap = f.balloons or f.marks or nil
end
e("balloons", function()
m()
y()
end)
e("marks", function()
u()
y()
end)
for z, A in { "hide_marks", "smiley_marks" } do
e(A, u)
end
e("scorching", function()
p()
u()
w()
end)
e("xflame", p)
for z, A in { "smiley", "duped_tokens", "hide_duped_tokens" } do
e(A, t)
end
e("quest_duped_tokens", function()
t()
l(f.quest_duped_tokens)
end)
e("blooms", function(z)
s()
if not z and not f.quest_near_blooms then
j.blooms = nil
end
end)
e("hide_blooms", s)
end
e("sprouts_enabled", r)
e("sprouts_plant", r)
for v, w in
{
"puffs_enabled",
"puffs_high_lvl_priority",
"puffs_maintain",
"puffs_min_lvl",
"puffs_max_lvl",
"puffs_min_time",
"puffs_min_rarity",
"puffs_fields_bl",
"puffs_priority_fields",
}
do
e(w, q)
end
return nil
end a.ag=function()local c=a.cache.ag if not c then c={c=b()}a.cache.ag=c end return c.c end end do local function b()
return nil
end a.ah=function()local c=a.cache.ah if not c then c={c=b()}a.cache.ah=c end return c.c end end do local function b()
return nil
end a.ai=function()local c=a.cache.ai if not c then c={c=b()}a.cache.ai=c end return c.c end end do local function b()
return nil
end a.aj=function()local c=a.cache.aj if not c then c={c=b()}a.cache.aj=c end return c.c end end do local function b()
return nil
end a.ak=function()local c=a.cache.ak if not c then c={c=b()}a.cache.ak=c end return c.c end end do local function b()
local c = a.i()
local d = a.k()
local e = d.OnChange
for f, g in { "webhook_url", "webhook_graph_url" } do
e(g, function(h)
if
type(h) == "string"
and h ~= ""
and not string.find(h, "discord.com/api/webhooks/", 1, true)
and not string.find(h, "discordapp.com/api/webhooks/", 1, true)
then
d.Set(g, "")
local i = c.Notify
i("Webhook", "Invalid webhook URL", { Type = "error" })
end
end)
end
e("webhook_disconnect_id", function(f)
if type(f) == "string" and string.find(f, "%D") then
d.Set("webhook_disconnect_id", "")
local g = c.Notify
g("Webhook", "Disconnect ID can only have numbers", { Type = "error" })
end
end)
return nil
end a.al=function()local c=a.cache.al if not c then c={c=b()}a.cache.al=c end return c.c end end do local function b()a.g()
local d = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
local e = "rbxassetid://10734950309"
local f = "rbxassetid://10709812485"
local g = Color3.fromRGB(125, 5, 0)
local h = g
local i = Color3.fromRGB(21, 22, 23)
local j = Color3.fromRGB(27, 27, 29)
local k = Color3.fromRGB(30, 30, 30)
local l = Color3.fromRGB(33, 33, 33)
local m = Color3.fromRGB(42, 42, 42)
local n = Color3.fromRGB(52, 53, 56)
local o = Color3.fromRGB(65, 67, 71)
local function p(q, r)
local s = Instance.new"UICorner"
s.CornerRadius = UDim.new(0, r)
s.Parent = q
return s
end
local function q(r, s)
local t = Instance.new"UIListLayout"
t.SortOrder = Enum.SortOrder.LayoutOrder
t.Padding = UDim.new(0, s)
t.Parent = r
return t
end
local function r(s, t)
local u = Instance.new"UIPadding"
if t.Top then    u.PaddingTop = UDim.new(0, t.Top) end
if t.Bottom then u.PaddingBottom = UDim.new(0, t.Bottom) end
if t.Left then   u.PaddingLeft = UDim.new(0, t.Left) end
if t.Right then  u.PaddingRight = UDim.new(0, t.Right) end
u.Parent = s
return u
end
local function s(t, u)
local v = Instance.new"ImageLabel"
v.BackgroundTransparency = 1
v.Image = u
v.Position = UDim2.fromOffset(25, 0)
v.Size = UDim2.fromOffset(20, 20)
v.Parent = t
local w = t.TextButton.TextLabel
w.Position = UDim2.fromOffset(50, 0)
return v
end
local function t(u, v)
return UDim2.fromOffset(
math.max(8, (u.X - v.X) / 2),
math.max(8, (u.Y - v.Y) / 2)
)
end
local u
= setmetatable({}, { __mode = "k" })
local function v(w)
w.BackgroundColor3 = g
u[w] = true
w.Destroying:Once(function()
u[w] = nil
end)
end
local function w(x)
if x ~= g then
g = x
for y in u do
y.BackgroundColor3 = x
end
end
end
return {
Indicator = d,
SettingsIcon = e,
IndentIcon = f,
OriginalColor = h,
BackgroundColor = i,
ModalBackgroundColor = j,
TabsBackColor = k,
ModalTabsBackColor = l,
FolderColor = m,
ObjectColor = n,
ObjectLightColor = o,
MainColor = function()
return g
end,
SetMainColor = w,
BindMainColor = v,
AddCorner = p,
AddListLayout = q,
AddPadding = r,
AddSwitchIcon = s,
CenteredPosition = t,
Tween08 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween10 = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween12 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween16 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
LayoutTween = TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
}
end a.am=function()local c=a.cache.am if not c then c={c=b()}a.cache.am=c end return c.c end end do local function b()
local function c(d, e)
if d == "script.lua" then
return `loadstring(game:HttpGet("https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/script.lua"))()`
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
end a.an=function()local c=a.cache.an if not c then c={c=b()}a.cache.an=c end return c.c end end do local function b()
local c = a.k().State
local d = a.t()
local e = a.o()
local f = a.u()
local g = f.FieldNames
local h = a.an()
local i = h.GetUrl
local j = a.i()
local k = j.Context
local l = a.b()
local m = l.Players
local n = l.LocalPlayer
local o = l.HttpService
local p = l.WaitWhile
local q
local r= {}
local function s(t)
if not q then
return
end
task.spawn(function()
local u = o:JSONEncode(t)
if q then
q:Send(u)
end
end)
end
local function t(u)
if not q then
return nil
end
local v = math.random(1, 1000000)
r[v] = false
s{
type = "honey_image",
data = u,
id = v,
}
p(function()
return q ~= nil and r[v] == false
end, 5)
local w = r[v]
r[v] = nil
if not w then
local x = j.Console
x.Error"Failed to get honey image"
return nil
end
return w
end
f.OnFollow(function(u)
s{ type = "farm_field", field = u }
end)
local function u()
if not q then
return
end
local v = c.follow
local w = if v ~= "None" then m:FindFirstChild(v) else nil
s{
type = "follow",
data = if v ~= "None" and w and w:IsA"Player"then w.UserId else nil,
}
end
local function v()
d.Field = nil
d.Following = nil
d.Followed = nil
local w = j.Task1
if w and w.Name == "set_field" then
k.Cancelled = true
end
end
local function w()
local x = os.clock()
local y, z = pcall(WebSocket.connect, i(tostring(n.UserId), "websocket"))
if not j.Active then
return false
end
local A = j.Console
if y then
A.Log("Connected to websocket in", math.floor((os.clock() - x) * 100) / 100, "seconds")
q = z
else
A.Error("Failed to connect to websocket:", z)
task.wait(15)
w()
return false
end
q.OnMessage:Connect(function(B)
if not j.Active then return end
local C = string.sub(B, 1, 1)
if C == "{" then
local D, E = pcall(o.JSONDecode, o, B)
if not D or not E.type then
return
end
if E.type == "farm_field" then
d.Following = true
local F = j.Task1
if F and F.Name == "set_field" then
k.Cancelled = true
end
if g[E.field] and not c.follow_fields_bl[E.field] then
d.Field = E.field
end
elseif E.type == "follow_stop" then
d.Following = nil
elseif E.type == "followed" then
d.Followed = E.value
elseif E.type == "planter_times" then
end
if q then
q:Send(o:JSONEncode{
_id = E._id,
type = "ack",
})
end
elseif C == "h" then
local D, E, F = pcall(string.unpack, ">I8", B, 2)
if D and type(E) == "number" and type(F) == "number" and r[E] == false then
r[E] = string.sub(B, F)
end
end
end)
q.OnClose:Connect(function()
if q ~= z then return end
q = nil
if not j.Active then
return
end
A.Warn"Connection to websocket closed"
v()
e.Add("websocket", function()
task.wait(15)
w()
end)
end)
u()
return true
end
local function x()
local y = q
if y then
q = nil
y:Close()
v()
end
end
local function y()
e.Cancel"websocket"
x()
if c.enable_websocket then
e.Add("websocket", w)
end
end
return {
Close = x,
Connect = y,
FollowPlayer = u,
GetHoneyImage = t,
Send = s,
}
end a.ao=function()local c=a.cache.ao if not c then c={c=b()}a.cache.ao=c end return c.c end end do local function b()a.g()
local d = a.k().State
local e = a.i()
local f = e.Context
local g = a.s()
local h = g.LocalAnimation
local i = g.Events
local j = a.L()
local k = j.List
local l = j.Items
local m = event_handler(i.FlyingEntityMove.OnClientEvent)
local n = event_handler(i.FlyingEntityMoveToPart.OnClientEvent)
local o = event_handler(i.FlyingEntityCreate.OnClientEvent)
local p = event_handler(i.FlyingEntityDestroy.OnClientEvent)
local q = l.RbcMobsIdToBucket
local r = l.GoldCog
local s = l.Cog
local t = l.CogTurret
local u = l.Mech
local v = l.MegaMech
local w = l.PartyCog
local x = l.PartyCogTurret
local y = l.PartyMech
local z = l.PartyMegaMech
local function A(B, ...)
local C = g.FlyingEntitiesByID[B]
if C then
local D = C.TypeName
if D ~= "Bee" or not d.hide_bees then
(C ):MoveTo(...)
end
if (D == "Cogmower" or D == "Cogturret") and e.Status == "farm" then
local E = e.Task1
if E and E.Name == "rbc" then
f.Cancelled2 = true
end
end
end
end
local function B(
C,
D,
E,
F,
G,
...
)
local H = g.FlyingEntitiesByID[C]
if H then
local I = H.TypeName
if I ~= "Bee" or not d.hide_bees then
(H ):MoveToPart(D, E, G, F, ...)
end
if (I == "Cogmower" or I == "Cogturret") and e.Status == "farm" then
local J = e.Task1
if J and J.Name == "rbc" then
f.Cancelled2 = true
end
end
end
end
local function C(D, E, F, G)
local H = g.CreateLocalFlyingEntity(D, E, F, G)
local I = G.TypeName
if I ~= "Bee" then
local J = G.ClientParams
local K = (
I == "Cogmower" and (J and (J.Gold and r or (J.Party and w)) or s)
or I == "Cogturret" and (J and (J.Party and x) or t)
or I == "Mechsquito" and (J and (J.Party and y or u) or u)
or I == "Mega Mechsquito" and (J and (J.Party and z or v) or v)
)
if K then
K[D] = H
q[D] = K
end
end
end
local function D(E)
local F = g.FlyingEntitiesByID[E]
if F then
if F.TypeName ~= "Bee" then
local G = q[E]
if G then
G[E] = nil
q[E] = nil
end
end
(F ):Destroy()
end
end
local E, F = {}, {
"LocalCogmowers",
"LocalCogturrets",
"LocalMechsquitos",
"LocalMegaMechsquitos",
}
for G, H in F do
local I = (require )((h )[H])
E[H] = debug.getupvalue(I.Init, 1)
end
local function G()
for H, I in E do
for J, K in I do
local L = K.Model.Name
local M = string.find(L, "Party")
local N = string.find(L, "Gold")
local O = (
string.find(L, "Cogmower") and (N and r or (M and w) or s)
or string.find(L, "Cogturret") and (M and x or t)
or string.find(L, "Mechsquito") and (M and y or u)
or string.find(L, "Mega Mechsquito") and (M and z or v)
)
if O then
local P = K.Entity.ID
O[P] = K
q[P] = O
end
end
end
end
return function(H)
if m and n and o and p then
local I = isfunctionhooked(m)
if not H then
if I then
for J, K in { m, n, o, p } do
restorefunction(K)
k[K] = nil
end
end
table.clear(q)
table.clear(r)
table.clear(s)
table.clear(t)
table.clear(u)
table.clear(v)
table.clear(w)
table.clear(x)
table.clear(y)
table.clear(z)
elseif not I then
G()
hookfunction(m, newcclosure(A))
k[m] = true
hookfunction(n, newcclosure(B))
k[n] = true
hookfunction(o, newcclosure(C))
k[o] = true
hookfunction(p, newcclosure(D))
k[p] = true
end
end
end
end a.ap=function()local c=a.cache.ap if not c then c={c=b()}a.cache.ap=c end return c.c end end do local function b()
local c = a.k().OnChange
local d = a.L().List
local e = a.h()
local f = a.am()
local g = a.b()
local h = g.Players
local i = g.LocalPlayer
local j = g.RunService
local k = g.Lighting
local l = a.s()
local m = l.SecureCall
local n = a.b()
.ReplicatedStorage.LocalBees
local o = a.ao()
local p = a.ap()
c("enable_websocket", o.Connect)
c("color", function(q)
if type(q) == "string" then
f.SetMainColor(Color3.fromHex(q))
end
end)
do
c("hide_bees", function(q)
p(q)
local r = l.LocalBees
local s = r.UpdateAppearance
if q and not e.Get"hide_bees"then
local t = workspace.Bees.ChildAdded:Connect(function(t)
j.Heartbeat:Wait()
t:Destroy()
end)
workspace.Bees:ClearAllChildren()
e.Add("hide_bees", t)
if not isfunctionhooked(s) then
hookfunction(s, function() end)
d[s] = true
end
elseif not q then
e.Disconnect"hide_bees"
if isfunctionhooked(s) then
restorefunction(s)
d[s] = nil
for t, u in m(r.GetOwnerBeeArrays, n) do
for v, w in u do
if w.Body and not w.Body.Parent then
m(r.CreateBody, n, w)
end
end
end
end
end
end)
c("hide_flowers", function(q)
if q then
local r = workspace:FindFirstChild"Flowers"
if r then
r:Destroy()
end
local s = l.UpdateFieldBoostParticles
if not isfunctionhooked(s) then
hookfunction(s, function() end)
end
end
end)
c("hide_balloons", function(q)
if q then
local r = workspace.Balloons:FindFirstChild"FieldBalloons"
if r then
r:Destroy()
end
end
end)
c("hide_other_players", function(q)
if q and not e.Get"hide_other_players"then
local function r(s)
if s ~= i then
local t = s.Character
if t then
t:Destroy()
end
e.Add(s.Name, s.CharacterAdded:Connect(function(u)
u:Destroy()
end))
end
end
for s, t in h:GetPlayers() do
r(t)
end
e.Add("hide_other_players", h.PlayerAdded:Connect(r))
elseif not q then
e.Disconnect"hide_other_players"
for r, s in h:GetPlayers() do
e.Disconnect(s.Name)
end
end
end)
c("hide_bss_ui", function(q)
i.PlayerGui.ScreenGui.Enabled = not q
end)
c("hide_main", function(q)
local r= _G.atlas_snapshot
if q and not e.Get"hide_main"then
local s = l.Cache()
local t = workspace.Terrain
local u = s.Settings.PollenPopUps ~= false
if not r then
_G.atlas_snapshot = {
Graphics = {
[t] = {
WaterWaveSize = t.WaterWaveSize,
WaterWaveSpeed = t.WaterWaveSpeed,
WaterReflectance = t.WaterReflectance,
WaterTransparency = t.WaterTransparency,
},
[k] = {
GlobalShadows = k.GlobalShadows,
FogEnd = k.FogEnd,
FogStart = k.FogStart,
Brightness = k.Brightness,
},
},
Quality = settings().Rendering.QualityLevel,
Popups = u,
}
end
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
if u then
s.Settings.PollenPopUps = false
l.Event.PlayerSettingsEvent("PollenPopUps", false)
end
t.WaterWaveSize = 0
t.WaterWaveSpeed = 0
t.WaterReflectance = 0
t.WaterTransparency = 0
k.GlobalShadows = false
k.FogEnd = math.huge
k.FogStart = math.huge
k.Brightness = 0
e.Add("hide_main", k.Changed:Connect(function()
k.GlobalShadows = false
k.FogEnd = math.huge
k.FogStart = math.huge
k.Brightness = 0
end))
elseif not q and r then
e.Disconnect"hide_main"
for s, t in r.Graphics do
for u, v in t do
(s )[u] = v
end
end
_G.atlas_snapshot = nil
settings().Rendering.QualityLevel = r.Quality
local s = l.Cache()
if s.Settings.PollenPopUps ~= r.Popups then
s.Settings.PollenPopUps = r.Popups
l.Event.PlayerSettingsEvent("PollenPopUps", r.Popups)
end
end
end)
end
return nil
end a.aq=function()local c=a.cache.aq if not c then c={c=b()}a.cache.aq=c end return c.c end end do local function b()
local c = a.i()
local d = a.k()
local e = a.b()
local f = e.LocalPlayer
local g = e.HttpService
local h = "default"
local i = "atlas/_autoload.json"
local j = "atlas/_autoload_backup.json"
local k = tostring(f.UserId)
if not isfile(`atlas/{h}.json`) then
local l, m = d.WriteConfig(h, "{}")
if not l then warn(`Failed to create default config: {m}`) end
end
local l= {}
local m
if isfile(i) then
local n, o = pcall(readfile, i)
local p, q = pcall(g.JSONDecode, g, o)
if p and type(q) == "table" then
for r, s in q do
if type(r) == "string" and r ~= "" and type(s) == "table" then
local t, u = s[1], s[2]
if type(t) == "string" and t ~= "" and type(u) == "string" and u ~= "" then
l[r] = { t, u }
end
end
end
else
m = "Autoload profiles could not be read"
if n and pcall(writefile, j, o) then
m = `Autoload profiles are corrupted, copy saved to {j}`
end
end
end
local n = l[k]
local o = l[f.Name]
local function p(q)
local r, s = pcall(function()
writefile(i, g:JSONEncode(q))
end)
return r, if r then nil else tostring(s)
end
if not n or n[2] ~= f.Name or o then
local q = n or o
l[k] = {
if q then q[1] else h,
f.Name,
}
if o then
l[f.Name] = nil
end
if not m then
local r, s = p(l)
if not r then warn(`Failed to save autoload map: {s}`) end
end
end
local function q()
local r = {}
for s, t in l do
table.insert(r, t[2])
end
return r
end
local function r(s)
local t, u = p(s)
if t then
l = s
end
return t, u
end
local function s(t, u)
local v = table.clone(l)
v[t] = u
return r(v)
end
local function t(u)
if u == "" then
return false, "Username cannot be empty"
elseif u == f.Name then
return false, "Cannot add your own username"
elseif l[u] then
return false, "Username already added"
else
for v, w in l do
if w[2] == u then
return false, "Username already added"
end
end
end
local v = c.SelectedConfig
local w, x = s(u, { v, u })
if not w then return false, x end
c.SelectedProfile = {
UserId = nil,
Username = u,
Autoload = v,
}
return true, nil
end
local function u()
local v = c.SelectedProfile
local w = v.UserId or v.Username
if w == k then
return false, "Cannot delete your own autoload profile"
end
local x, y = s(w, nil)
if not x then return false, y end
local z = l[k]
c.SelectedProfile = {
UserId = k,
Username = f.Name,
Autoload = if z then z[1] else c.ActiveConfig,
}
return true, nil
end
local function v(w)
for x, y in l do
if y[2] == w then
c.SelectedProfile = {
UserId = x,
Username = w,
Autoload = y[1],
}
return true, nil
end
end
return false, `Autoload not found for {w}`
end
local function w()
local x = c.SelectedConfig
local y = c.SelectedProfile
local z = y.UserId or y.Username
local A, B = s(z, { x, y.Username })
if not A then return false, B end
y.Autoload = x
return true, nil
end
local function x(y)
local z = l[k]
if not z then return nil end
local A = z[1]
local B, C = y(A)
if B then
c.SelectedProfile.Autoload = A
c.SelectedConfig = A
else
m = m or `Failed to load autoload config "{A}": {C}`
local D, E = y(h)
if not D then
warn(`Failed to load default config: {E}`)
end
end
if m then
d.Set("autofarm", false, true)
end
return m
end
local function y(z, A)
local B = l
local C
for D, E in B do
if E and E[1] == z then
local F = C or table.clone(B)
F[D] = { A, E[2] }
C = F
end
end
if C then
if not isfile(`atlas/{A}.json`) then
return false, "Cannot redirect to a missing config"
end
local D, E = r(C)
if not D then return false, E end
end
local D = c.SelectedProfile
local E, F = pcall(delfile, `atlas/{z}.json`)
if not E and C then
local G, H = r(B)
if not G then
if D.Autoload == z then
D.Autoload = A
end
return false, `{F}\n{H}`
end
elseif E and C and D.Autoload == z then
D.Autoload = A
end
return E, if E then nil else `Failed to delete config file: {F}`
end
return {
GetMap = q,
Add = t,
Delete = u,
Select = v,
Set = w,
LoadPlayerConfig = x,
Redirect = y,
}
end a.ar=function()local c=a.cache.ar if not c then c={c=b()}a.cache.ar=c end return c.c end end do local function b()
local c = "atlas/_plus_v2.txt"
local d = "_plus30_"
local e= {
fuzzbombs = "fuzz_bombs",
}
local function f()
local g
pcall(function()
if isfile(c) then
return
end
local h = 0
for i, j in if isfolder"atlas"then listfiles"atlas"else {} do
local k = string.match(j, "([^/\\]+)%.json$")
if k and string.sub(k, 1, 1) ~= "_" then
local l = readfile(j)
if l ~= "{}" then
writefile(`atlas/{d}{k}.json`, l)
h += 1
end
end
end
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(c, "2")
g = h
end)
return g
end
local function g(h)
for i, j in e do
if h[j] == nil then
h[j] = h[i]
end
end
end
return { Backup = f, Rename = g }
end a.as=function()local c=a.cache.as if not c then c={c=b()}a.cache.as=c end return c.c end end do local function b()
return {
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
} end a.at=function()local c=a.cache.at if not c then c={c=b()}a.cache.at=c end return c.c end end do local function b()
local c = a.i()
local d = a.k()
local e = a.ar()
local f = a.u().FieldNames
local g = a.b()
.HttpService
local h = a.as().Rename
local i = a.at()
local j = d.Values
local k = d.Defaults
local l = d.Sliders
local m = d.WriteConfig
local n = "default"
local function o()	if not isfolder"atlas"then
return { n }
end
local p, q = pcall(listfiles, "atlas")
if not p or type(q) ~= "table" then return { n } end
local r = {}
for s, t in q do
local u = t:match"([^/\\]+)%.json$"
if u and u:sub(1, 1) ~= "_" then
table.insert(r, u)
end
end
if #r == 0 then
table.insert(r, n)
end
return r
end
local function p(q)
if q:sub(1, 1) == "_" then
return false, "Config name cannot start with an underscore"
elseif q:match"[/\\]"then
return false, "Config name cannot contain slashes"
elseif q:match"%.json$"then
return false, "Config name cannot end with .json"
elseif q == "" then
return false, "Config name cannot be empty"
end
return true, nil
end
local function q(r)
if isfile(`atlas/{r}.json`) then
return false, "Config already exists"
end
local s, t = p(r)
if not s then return false, t end
local u, v = m(r, "{}")
if not u then return false, v end
c.SelectedConfig = r
return true, nil
end
local function r(s)
if s == c.ActiveConfig then
return false, "Cannot delete the active config"
end
local t = `atlas/{s}.json`
if not isfile(t) then return false, "Config file not found" end
local u, v = e.Redirect(s, c.ActiveConfig)
if not u then return false, v end
c.SelectedConfig = c.ActiveConfig
return true, nil
end
local function s(t, u)
local v = `atlas/{t}.json`
if not isfile(v) then return nil, "Config file not found" end
if u then
local w, x = d.SaveConfig(true)
if not w then return nil, x end
end
local w, x = pcall(readfile, v)
if not w then return nil, `Failed to read config file: {x}` end
return x, nil
end
local function t(u, v)
local w, x = s(u, u == c.ActiveConfig)
if not w then
return false, x
end
return m(v, w)
end
local function u(v)
local w = `{v}_copy`
while isfile(`atlas/{w}.json`) do
w = `{w}_copy`
end
local x, y = t(v, w)
if not x then return false, y end
c.SelectedConfig = w
return true, nil
end
local function v(w, x)
if isfile(`atlas/{x}.json`) then
return false, "Config already exists"
end
local y, z = p(x)
if not y then return false, z end
local A, B = t(w, x)
if not A then return false, B end
local C, D = e.Redirect(w, x)
if not C then return false, D end
if c.ActiveConfig == w then
c.ActiveConfig = x
end
c.SelectedConfig = x
return true, nil
end
local function w(x)
if not isfile(`atlas/{x}.json`) then
return false, "Config file not found"
end
return m(x)
end
local function x(y, z)
local A, B = pcall(g.JSONDecode, g, y)
if not A or type(B) ~= "table" then return false, `Failed to decode JSON: {B}` end
h(B)
if z then
c.ActiveConfig = z
end
local C
= {}
for D, E in k do
if not z and d.IsPrivate(D) then
continue
end
if i[D] and B.antilag_keep ~= true then
continue
end
local F = j[D]
local G= B[D]
local H = E
if type(G) == "table" and type(E) == "table" then
local I= {}
for J, K in G do
if type(J) == "string" and K == true then
I[J] = true
end
end
H = I
elseif type(G) == "number" and type(E) == "number" and G == G then
local I = l[D]
if I then
local J = if I.Options then I.Options.Step else nil
H = d.GetSliderValue(G, I.Min, I.Max, J)
else
H = G
end
elseif type(G) == "string" and type(E) == "string" then
if D == "field" then
if f[G] then
H = G
end
elseif D ~= "color" or pcall(Color3.fromHex, G) then
H = G
end
elseif type(G) == "boolean" and type(E) == "boolean" then
H = G
end
if d.Set(D, H, true) then
table.insert(C, {
Id = D,
Value = H,
Old = F,
})
end
end
for D, E in C do
task.spawn(d.RunLoadedAction, E.Id, E.Value, E.Old)
end
if not z then
return d.SaveConfig(true, true)
end
return true, nil
end
local function y(z)
local A, B = s(z, true)
if A == nil then
return false, B
end
return x(A, z)
end
return {
ListConfigs = o,
CreateConfig = q,
DeleteConfig = r,
DuplicateConfig = u,
RenameConfig = v,
SaveToConfig = w,
ImportJSON = x,
LoadConfig = y,
}
end a.au=function()local c=a.cache.au if not c then c={c=b()}a.cache.au=c end return c.c end end do local function b()
local c = a.i()
local d = a.k()
local e = d.GetUpdateEvent
local f = d.OnChange
local g = a.ar()
local h = a.au()
local function i()
d.Set("config_select", c.SelectedConfig, true)
d.Set("profile_select", c.SelectedProfile.Username, true)
local j = e"config_loaded"
local k = e"profile_current"
if j and k then
j(`Loaded config: {c.ActiveConfig}`)
k(`Config to autoload: {c.SelectedProfile.Autoload}`)
end
end
local function j(k, l, m, n)
local o = c.Notify
if not l then
o("Error", m or "Config action failed", { Type = "error" })
return
end
if n then
local p = n.CloseDropdown
if p then
local q = d.Events[p]
local r = if q then q.DropdownClose else nil
if r then
r()
end
end
local q = n.Message
if q then
o(k, if type(q) == "string" then q else q(), {
Type = "success",
})
end
end
if not (n and n.SkipRefresh) then
i()
end
end
local function k(l, m, n, o)
f(l, function()
local p, q = n()
j(m, p, q, o)
end)
end
local function l(
m,
n,
o,
p
)
f(m, function(q)
if type(q) == "string" then
local r, s = o(q)
j(n, r, s, p)
end
end)
end
f("config_select", function(m)
if type(m) == "string" then
c.SelectedConfig = m
i()
end
end)
k("config_load", "Config Loaded", function()
return h.LoadConfig(c.SelectedConfig)
end, {
Message = function()
return `Loaded config: {c.ActiveConfig}`
end,
})
k("config_duplicate", "Config Duplicated", function()
return h.DuplicateConfig(c.SelectedConfig)
end, { CloseDropdown = "config_select" })
k("config_save", "Config Saved", function()
return h.SaveToConfig(c.SelectedConfig)
end, {
Message = function()
return `Saved to config: {c.SelectedConfig}`
end,
})
k("config_delete", "Config Deleted", function()
return h.DeleteConfig(c.SelectedConfig)
end, { Message = "Deleted config", CloseDropdown = "config_select" })
l("config_create", "Config Created", h.CreateConfig, { CloseDropdown = "config_select" })
l("config_rename", "Config Renamed", function(m)
return h.RenameConfig(c.SelectedConfig, m)
end, { CloseDropdown = "config_select" })
k("config_export", "Config Exported", function()
setclipboard(d.Export())
return true, nil
end, { Message = "Copied config to clipboard", SkipRefresh = true })
l("config_import", "Config Imported", function(m)
return h.ImportJSON(m)
end, {
Message = "Imported config from JSON",
SkipRefresh = true,
})
l("profile_select", "Profile Selected", g.Select)
l("profile_add", "Profile Added", g.Add, { CloseDropdown = "profile_select" })
k("profile_set", "Profile Set", g.Set, { Message = "Set config for profile" })
k(
"profile_delete",
"Profile Deleted",
g.Delete,
{ Message = "Deleted autoload profile", CloseDropdown = "profile_select" }
)
return i
end a.av=function()local c=a.cache.av if not c then c={c=b()}a.cache.av=c end return c.c end end do local function b()
local c = a.am()
local d = c.AddCorner
local e = a.b()
local f = e.TweenService
local g = e.RunService.PreRender
local h
local function i()
if h then
return h:Clone()
end
local j = (Instance.new"Frame")
j.Name = "Bar"
j.Active = true
j.BorderSizePixel = 0
j.ClipsDescendants = true
local k = d(j, 4)
k.BottomLeftRadius = UDim.new(0, 0)
k.BottomRightRadius = UDim.new(0, 0)
j.Size = UDim2.new(1, 0, 0, 25)
local l = Instance.new"TextLabel"
l.BackgroundTransparency = 1
l.Font = Enum.Font.GothamBold
l.TextColor3 = Color3.new(1, 1, 1)
l.TextSize = 14
l.TextXAlignment = Enum.TextXAlignment.Left
l.Position = UDim2.fromOffset(10, -1.5)
l.Size = UDim2.new(1, -45, 1, 0)
l.Parent = j
local m = Instance.new"ImageButton"
m.BackgroundTransparency = 1
m.Image = c.Indicator
m.Rotation = 90
m.Position = UDim2.new(1, -25, 0, 2.5)
m.Size = UDim2.fromOffset(20, 20)
m.Parent = j
h = j
return j:Clone()
end
return function(j, k, l)
local m = i()
c.BindMainColor(m)
local n = m.TextLabel
n.Text = k
do
local o = Instance.new"UIDragDetector"
o.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
o.Parent = m
local p
local q
local r
local function s(t)
if p and q then
local u = t - p
return q + UDim2.fromOffset(u.X, u.Y)
end
return nil
end
local function t()
if r then
j.Position = r
r = nil
end
end
o.DragStart:Connect(function(u)
p = u
q = j.Position
r = nil
end)
o.DragContinue:Connect(function(u)
local v = r ~= nil
r = s(u)
if r and not v then
g:Once(t)
end
end)
o.DragEnd:Connect(function(u)
r = s(u)
t()
p = nil
q = nil
end)
end
local o = false
local p = m.UICorner
local q = m.ImageButton
local function r(s)
if o == s then return end
o = s
f:Create(q, c.Tween12, {
Rotation = if o then 180 else 90,
}):Play()
p.BottomLeftRadius = UDim.new(0, if o then 4 else 0)
p.BottomRightRadius = UDim.new(0, if o then 4 else 0)
l(o)
end
q.Activated:Connect(function()
r(not o)
end)
m.Parent = j
return m, r
end
end a.aw=function()local c=a.cache.aw if not c then c={c=b()}a.cache.aw=c end return c.c end end do local function b()
local c = a.b()
.TweenService
local d = a.aw()
local e = a.am()
local function f(g, h, i)	local j = math.max(120, g.X - 16)
local k = math.max(120, g.Y - 16)
local l = math.min(h.X, j)
local m = math.min(h.Y, k)
return Vector2.new(
math.clamp(i.X, l, j),
math.clamp(i.Y, m, k)
)
end
return function(
g,
h,
i,
j,
k,
l
)
local m = f(i.AbsoluteSize, k, j)
local n = false
local function o()
return UDim2.fromOffset(m.X, if n then 25 else m.Y)
end
local p = if l then l.OnSizeChanged else nil
g.Size = o()
local q = Instance.new"Frame"
q.AnchorPoint = Vector2.new(1, 1)
q.BackgroundTransparency = 1
q.Position = UDim2.fromScale(1, 1)
q.Size = UDim2.fromOffset(20, 20)
q.Parent = g
local r, s = d(g, h, function(r)
n = r
q.Visible = not n
local s = c:Create(g, e.Tween10, {
Size = o(),
})
s:Play()
return s
end)
local function t(u, v)
m = f(i.AbsoluteSize, k, Vector2.new(u, v))
g.Size = o()
if p then p(m) end
return m
end
local u = Instance.new"UIDragDetector"
u.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
u.Parent = q
local function v()
local w = g:FindFirstChildOfClass"UIScale"
return if w then w.Scale else 1
end
local w
local x
u.DragStart:Connect(function(y)
w = y
x = g.AbsoluteSize / v()
end)
u.DragContinue:Connect(function(y)
local z = x + (y - w) / v()
t(z.X, z.Y)
end)
local function y()
return m
end
return {
Bar = r,
SetCollapsed = s,
SetSize = t,
GetExpandedSize = y,
}
end
end a.ax=function()local c=a.cache.ax if not c then c={c=b()}a.cache.ax=c end return c.c end end do local function b()
local c = a.am()
local d
return function(e, f, g)
if not d then
local h = Instance.new"TextButton"
d = h
h.AutoButtonColor = true
h.BackgroundColor3 = c.ObjectColor
h.BackgroundTransparency = 0.35
h.BorderSizePixel = 0
h.Font = Enum.Font.GothamBold
h.TextColor3 = Color3.new(1, 1, 1)
h.TextSize = 12
h.Size = UDim2.new(0, 60, 0.8, 0)
c.AddCorner(h, 4)
end
local h = d:Clone()
h.Text = f
h.Position = g
h.Parent = e
return h
end
end a.ay=function()local c=a.cache.ay if not c then c={c=b()}a.cache.ay=c end return c.c end end do local function b()
local c = a.b()
local d = c.GuiService
local e = a.am()
local f = e.AddCorner
local g = e.AddPadding
local h = e.AddListLayout
local i = a.ax()
local j = a.ay()
local k = 8
local l
local function m()
if not l then
local n = Instance.new"Frame"
n.Name = "Modal"
n.Active = true
n.BackgroundColor3 = e.ModalBackgroundColor
n.BorderSizePixel = 0
n.ClipsDescendants = true
f(n, 4)
local o = Instance.new"ScrollingFrame"
o.AutomaticCanvasSize = Enum.AutomaticSize.Y
o.BackgroundTransparency = 1
o.BorderSizePixel = 0
o.CanvasSize = UDim2.new()
o.ScrollBarThickness = 6
o.ScrollingDirection = Enum.ScrollingDirection.Y
o.Size = UDim2.fromScale(1, 1)
local p = h(o, 4)
p.HorizontalAlignment = Enum.HorizontalAlignment.Center
g(o, { Left = 10, Right = 10, Top = 35, Bottom = 10 })
o.Parent = n
local q = Instance.new"TextBox"
q.BackgroundColor3 = e.ObjectColor
q.BorderSizePixel = 0
q.ClearTextOnFocus = true
q.Font = Enum.Font.GothamBold
q.TextColor3 = Color3.new(1, 1, 1)
q.TextSize = 13
q.PlaceholderText = "Search"
q.Text = ""
q.Size = UDim2.fromOffset(150, 20)
f(q, 4)
g(q, { Bottom = 4 })
q.Parent = o
l = n
end
return (l
):Clone()
end
return function(n, o, p, q)
local r = m()
local s = r.ScrollingFrame
q = q or Vector2.new(300, 200)
local t = Vector2.new(q.X, if o then o.AbsoluteSize.Y else 520)
local u = i(r, p, n, t, q)
local v = u.GetExpandedSize().X
local w = n.AbsoluteSize
local x = if o then o.AbsolutePosition.X + o.AbsoluteSize.X + k else k
if x + v > w.X then
x = math.max(8, w.X - v - k)
end
local y = if o then o.AbsolutePosition.Y + d:GetGuiInset().Y else k
r.Position = UDim2.fromOffset(x, y)
r.Parent = n
local z = j(u.Bar, "Close", UDim2.new(1, -90, 0, 3.5))
z.Activated:Once(function()
r:Destroy()
end)
return {
Instance = r,
Box = s,
Bar = u.Bar,
}
end
end a.az=function()local c=a.cache.az if not c then c={c=b()}a.cache.az=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.b()
.TweenService
local f = a.am()
local g= setmetatable({}, { __mode = "k" })
local function h(i, j, k)
local l = i.Parent
local m = if l then g[l] else nil
if m then
m(i, j, k)
else
i.Visible = j
end
end
local function i(j, k, l)
if not k then
return
end
local m = k.Id
local n = if k.Value ~= nil then k.Value else true
local function o(p, q)
if l then
l(p)
else
h(j, p, q)
end
end
if type(m) == "boolean" then
o(m == n, false)
else
o(d.Values[m] == n, false)
j.Destroying:Once(d.Subscribe(m, function(p)
o(p == n, true)
end))
end
end
local function j(k, l)
local m= {}
local function n(o)
local p = o.Animation
o.Animation = nil
if p then
p.Tween:Cancel()
p.Tween:Destroy()
end
end
local function o(p)
local q = m[p]
if not q then
return
end
m[p] = nil
n(q)
p.ClipsDescendants = q.Clipped
p.Size = q.Size
p.Visible = q.Visible
end
g[k] = function(p, q, r)
local s = m[p]
if not r then
if s then
s.Visible = q
o(p)
elseif p.Visible ~= q then
p.Visible = q
else
return
end
elseif s then
if s.Visible == q then
return
end
s.Visible = q
elseif p.Visible ~= q then
m[p] = {
Visible = q,
Size = p.Size,
Clipped = p.ClipsDescendants,
}
else
return
end
l()
end
local function p(q)
local r = m[q]
return if r
then if r.Visible then r.Size.Y.Offset else nil
else if q.Visible then q.Size.Y.Offset else nil
end
local function q(r)
for s, t in m do
if not r or s.Parent ~= k then
o(s)
continue
end
local u = t.Visible
local v = t.Animation
local w = if v then v.Visible else s.Visible
if w == u then
if not v then
o(s)
end
continue
end
n(t)
local x = UDim2.new(t.Size.X.Scale, t.Size.X.Offset, 0, 0)
s.ClipsDescendants = true
if not s.Visible then
s.Size = x
s.Visible = true
end
local y = e:Create(s, f.LayoutTween, {
Size = if u then t.Size else x,
})
y.Completed:Once(function()
local z = t.Animation
if z and z.Tween == y and t.Visible == u then
t.Animation = nil
y:Destroy()
o(s)
end
end)
t.Animation = { Tween = y, Visible = u }
y:Play()
end
end
k.ChildAdded:Connect(l)
k.ChildRemoved:Connect(function(r)
if r:IsA"GuiObject"then
o(r)
end
l()
end)
k.Destroying:Once(function()
g[k] = nil
q(false)
end)
return {
GetTargetHeight = p,
ApplyPending = q,
FinishTransition = o,
}
end
return {
Bind = i,
Track = j,
SetVisible = h,
}
end a.aA=function()local c=a.cache.aA if not c then c={c=b()}a.cache.aA=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = d.GetSliderValue
local f = a.aA()
local g = a.am()
local h = g.AddCorner
local i = 56
local j
local function k()
if not j then
local l = Instance.new"Frame"
j = l
l.BackgroundColor3 = g.ObjectColor
l.BorderSizePixel = 0
l.Size = UDim2.new(1, -15, 0, 20)
h(l, 4)
local m = Instance.new"Frame"
m.BackgroundColor3 = g.ObjectLightColor
m.BorderSizePixel = 0
m.Size = UDim2.fromOffset(0, 20)
h(m, 4)
m.Parent = l
local n = Instance.new"TextLabel"
n.Name = "Title"
n.BackgroundTransparency = 1
n.Font = Enum.Font.GothamBold
n.TextColor3 = Color3.fromRGB(200, 200, 200)
n.TextSize = 13
n.TextXAlignment = Enum.TextXAlignment.Left
n.Position = UDim2.new(0, 0, 0.5, -10)
n.Size = UDim2.fromOffset(0, 20)
n.Parent = l
local o = n:Clone()
o.Name = "Value"
o.TextXAlignment = Enum.TextXAlignment.Right
o.Text = "0"
o.Position = UDim2.new(1, -50, 0.5, -10)
o.Size = UDim2.fromOffset(45, 20)
o.Parent = l
local p = Instance.new"Frame"
p.Name = "Drag"
p.BackgroundTransparency = 1
p.Size = UDim2.fromScale(1, 1)
p.Parent = l
local q = Instance.new"UIDragDetector"
q.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
q.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
q.Parent = p
local r = Instance.new"TextBox"
r.BackgroundColor3 = g.ObjectLightColor
r.BorderSizePixel = 0
r.ClearTextOnFocus = false
r.Font = n.Font
r.TextColor3 = n.TextColor3
r.TextSize = n.TextSize
r.Size = UDim2.fromOffset(i - 4, 16)
r.Position = UDim2.new(1, -i + 2, 0, 2)
h(r, 4)
r.Parent = l
end
return (j
):Clone()
end
return function(
l,
m,
n,
o,
p,
q,
r,
s
)
local t = k()
local u = t.Frame
local v = t.Value
local w = t.Drag
local x = t.TextBox
t.Title.Text = `   {m}`
local y = if s then s.Indent else nil
local z = if s then s.Scale else nil
local A = if s then s.Step else nil
local B = if s then s.Release else nil
local C
local D = 0
local function E()
if z then
u.Size = UDim2.new(D, w.Size.X.Offset * D, 0, 20)
else
u.Size = UDim2.fromOffset(D * w.AbsoluteSize.X, 20)
end
end
local function F(G, H)
local I = e(G, o, p, A)
if I == C then return end
C = I
v.Text = tostring(I)
x.Text = v.Text
D = if I == p then 1 else math.clamp((I - o) / (p - o), 0, 1)
E()
if H and r then
r(n, I)
end
end
local G = w.UIDragDetector
local H, I
G.DragStart:Connect(function()
H = w.AbsolutePosition.X
I = w.AbsoluteSize.X
end)
G.DragContinue:Connect(function(J)
if H and I and I > 0 then
local K = math.clamp((J.X - H) / I, 0, 1)
F(o + K * (p - o), not B)
end
end)
if B and r then
G.DragEnd:Connect(function()
r(n, C or o)
end)
end
x.FocusLost:Connect(function()
local J = tonumber(x.Text)
if J and math.abs(J) < math.huge then
F(J, true)
end
x.Text = v.Text
end)
if not z then
w:GetPropertyChangedSignal"AbsoluteSize":Connect(E)
end
F(q)
if not (s and s.NoTextBox) then
local function J(K)
local L = K == true
w.Size = UDim2.new(1, if L then -i - 2 else 0, 1, 0)
v.Visible = not L
x.Visible = L
E()
end
J(d.State.slider_text_boxes)
t.Destroying:Once(d.Subscribe("slider_text_boxes", J))
end
d.BindUpdate(t, n, function(J)
if type(J) == "number" then
F(J)
end
end)
local J= t
if y then
J = Instance.new"Frame"
J.BackgroundTransparency = 1
J.Size = t.Size
local K = Instance.new"ImageLabel"
K.BackgroundTransparency = 1
K.Image = g.IndentIcon
K.Position = UDim2.fromOffset(5, 4)
K.Size = UDim2.fromOffset(12, 12)
K.Parent = J
t.Position = UDim2.fromOffset(22, 0)
t.Size = UDim2.new(1, -22, 1, 0)
t.Parent = J
end
f.Bind(J, s and s.ShowIf)
J.Parent = l
return J
end
end a.aB=function()local c=a.cache.aB if not c then c={c=b()}a.cache.aB=c end return c.c end end do local function b()a.g()
local d = a.i()
return function(e, f, g)
local h = 0
return function(i)
if (g == "Enable" and i == false) or (g == "Disable" and i == true) then
h = 0
return true
end
local j = if type(f) == "function" then f() else f
local k = os.clock()
if k < h then
h = 0
return true
end
local l = math.max(4, #j / 14)
h = k + l
local m = d.Notify
m(e, j, { Type = "warning", Duration = l })
return false
end
end
end a.aC=function()local c=a.cache.aC if not c then c={c=b()}a.cache.aC=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.s().Cache
local f = a.b()
.TweenService
local g = a.k()local h = g.State
local i = a.aC()
local j = a.aA()
local k = a.am()
local l = k.AddCorner
local m = 3982592
local n
local function o()
if n then
return n:Clone()
end
local p = (Instance.new"Frame")
p.BackgroundTransparency = 1
p.Size = UDim2.new(1, -20, 0, 20)
local q = Instance.new"TextButton"
q.AutoButtonColor = false
q.Text = ""
q.BackgroundTransparency = 0.4
q.BorderSizePixel = 0
q.Font = Enum.Font.SourceSans
q.TextColor3 = Color3.new(1, 1, 1)
q.TextSize = 18
q.Size = UDim2.fromOffset(20, 20)
l(q, 4)
q.Parent = p
local r = Instance.new"TextLabel"
r.BackgroundTransparency = 1
r.Font = Enum.Font.GothamMedium
r.TextColor3 = Color3.fromRGB(200, 200, 200)
r.TextSize = 13
r.TextXAlignment = Enum.TextXAlignment.Left
r.Position = UDim2.fromOffset(25, 0)
r.Size = UDim2.fromOffset(0, 20)
r.Parent = q
n = p
return p:Clone()
end
return function(
p,
q,
r,
s,
t,
u
)
local v = o()
local w = s == true
local x = if u then u.Confirm else nil
local y = if u then u.ConfirmOn else nil
local z = if x then i(q, x, y) else nil
local A = v.TextButton
k.BindMainColor(A)
local B = A.TextLabel
B.Text = q
local C = if u then u.Indent else nil
local D = if u then u.Tooltip else nil
local E = if u then u.Settings else nil
if C then
local F = Instance.new"ImageLabel"
F.BackgroundTransparency = 1
F.Image = k.IndentIcon
F.Position = UDim2.fromOffset(5, 4)
F.Size = UDim2.fromOffset(12, 12)
F.Parent = v
A.Position = UDim2.fromOffset(22, 0)
end
if D then
local F = Instance.new"ImageButton"
F.AutoButtonColor = false
F.BackgroundTransparency = 1
F.Image = "rbxassetid://10723415903"
F.ImageTransparency = 0.5
F.Position = UDim2.new(1, if E then -39 else -15, 0, 2.5)
F.Size = UDim2.fromOffset(15, 15)
F.Parent = v
F.Activated:Connect(function()
local G = d.Notify
G(q, D)
end)
end
if E then
local F = if C then 47 else 25
local G = if D then 43 else 24
B.Position = UDim2.fromOffset(F, 0)
B.Size = UDim2.new(1, -F - G, 0, 20)
B.Parent = v
local H = Instance.new"TextButton"
H.AutoButtonColor = false
H.BackgroundColor3 = k.ObjectColor
H.BackgroundTransparency = 0.35
H.BorderSizePixel = 0
H.Text = ""
H.Position = UDim2.new(1, -13, 0, 0)
H.Size = UDim2.fromOffset(20, 20)
l(H, 4)
H.Parent = v
local I = Instance.new"ImageLabel"
I.BackgroundTransparency = 1
I.Image = k.SettingsIcon
I.ImageColor3 = Color3.fromRGB(200, 200, 200)
I.Position = UDim2.fromOffset(3, 3)
I.Size = UDim2.fromOffset(14, 14)
I.Parent = H
H.Activated:Connect(function()
g.RunAction(E)
end)
H.MouseEnter:Connect(function()
f:Create(H, k.Tween16, {
BackgroundColor3 = k.ObjectLightColor,
BackgroundTransparency = 0,
}):Play()
end)
H.MouseLeave:Connect(function()
f:Create(H, k.Tween16, {
BackgroundColor3 = k.ObjectColor,
BackgroundTransparency = 0.35,
}):Play()
end)
end
local function F() A.Text = if w then utf8.char(10003) else "" end
F()
local function G()
if not u then
return true
end
local H
if u.Cannon and not h.cannon then
H = "You must enable the red cannon"
elseif u.Bee then
elseif u.Group then
local I
for J, K in e().Groups do
if K == m then
I = true
break
end
end
if not I then
H = "You must join the bss group"
end
end
if H then
local I = d.Notify
I(q, H, { Type = "warning" })
return false
end
return true
end
local function H(I, J)
if w == I or I and J and not G() then
return
end
w = I
F()
if J and t then
t(r, w)
end
end
A.Activated:Connect(function()
local I = not w
if not z or z(I) then
H(I, true)
end
end)
g.BindUpdate(v, r, function(I)
if type(I) == "boolean" then
H(I)
end
end)
j.Bind(v, u and u.ShowIf)
v.Parent = p
return v
end
end a.aD=function()local c=a.cache.aD if not c then c={c=b()}a.cache.aD=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.aA()
local f = a.am()
local g = a.j().Own
local h
return function(i, j, k, l)
if not h then
local m = Instance.new"TextLabel"
h = m
m.BackgroundTransparency = 1
m.Font = Enum.Font.GothamMedium
m.TextColor3 = Color3.new(1, 1, 1)
m.TextSize = 13
m.TextXAlignment = Enum.TextXAlignment.Left
m.TextTruncate = Enum.TextTruncate.AtEnd
m.Size = UDim2.new(1, 0, 0, 17)
end
local m = h:Clone()
m.Text = j
if l and l.Color then
m.TextColor3 = l.Color
end
if k then
d.GetEvents(k).Update = g(function(n)
if type(n) == "string" then
m.Text = n
end
end)
end
local n = m
if l and l.Indent then
n = Instance.new"Frame"
n.BackgroundTransparency = 1
n.Size = m.Size
local o = Instance.new"ImageLabel"
o.BackgroundTransparency = 1
o.Image = f.IndentIcon
o.Position = UDim2.fromOffset(5, 2.5)
o.Size = UDim2.fromOffset(12, 12)
o.Parent = n
m.Position = UDim2.fromOffset(22, 0)
m.Size = UDim2.new(1, -22, 1, 0)
m.Parent = n
end
e.Bind(n, l and l.ShowIf)
n.Parent = i
return m
end
end a.aE=function()local c=a.cache.aE if not c then c={c=b()}a.cache.aE=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.az()
local f = a.aB()
local g = a.aD()
local h = a.aE()
local i = a.aA()
local j = a.am()
local k = j.AddListLayout
local l = 4
local function m(n, o, p)
d.Set(n, o, p)
end
return function(n, o)
local p
return function(q)
if p then
p:Destroy()
p = nil
return
end
local r = e(q.Screen, q.Main, n.Title)
p = r.Instance
local s = r.Box
s.TextBox:Destroy()
for t, u in n.Children do
local v = u.Children
if not v or #v == 0 then
continue
end
local w = Instance.new"Frame"
w.AutomaticSize = Enum.AutomaticSize.Y
w.BackgroundTransparency = 1
w.Size = UDim2.new(1, -20, 0, 0)
k(w, l)
w.Parent = s
if t == 1 then
local x = h(w, o or "Higher priority is farmed first.")
if o then
x.AutomaticSize = Enum.AutomaticSize.Y
x.TextWrapped = true
end
end
for x, y in v do
local z = y.Kind
if z == "switch" or z == "slider" then
local A = y.ID
local B = d.Values[A]
local C
if z == "switch" then
C = g(w, y.Title, A, B == true, m, y.Options)
elseif z == "slider" then
local D = if type(B) == "number" then B else y.Default or y.Min
C = f(w, y.Title, A, y.Min, y.Max, D, m, y.Options)
end
C.Size = UDim2.new(1, 0, 0, 20)
end
end
local x
local y = false
local function z()
if y then
return
end
y = true
task.defer(function()
y = false
if w.Parent then
x(true)
end
end)
end
x = i.Track(w, z).ApplyPending
end
r.Instance.Destroying:Once(function()
p = nil
end)
end
end
end a.aF=function()local c=a.cache.aF if not c then c={c=b()}a.cache.aF=c end return c.c end end do local function b()a.g()
local function d(
e,
f,
g
)
return {
Kind = "tab",
Title = e,
Icon = f,
Children = g,
}
end
local function e(f, g)
return {
Kind = "navbar",
Title = f,
Children = g,
}
end
local function f(
g,
h,
i
)
return {
Kind = "folder",
Title = g,
Children = h,
Options = i,
}
end
local function g(h)
return {
Kind = "space",
Height = h,
}
end
local function h(i, j, k)
return {
Kind = "label",
Text = i,
ID = j,
Options = k,
}
end
local function i(j, k, l)
return {
Kind = "button",
Title = j,
ID = k,
Options = l,
}
end
local function j(k, l, m, n)
return {
Kind = "switch",
Title = k,
ID = l,
Default = m,
Options = n,
}
end
local function k(
l,
m,
n,
o,
p
)
return {
Kind = "dropdown",
Title = l,
ID = m,
Values = n,
Default = o,
Options = p,
}
end
local function l(
m,
n,
o,
p,
q,
r
)
return {
Kind = "slider",
Title = m,
ID = n,
Min = o,
Max = p,
Default = q,
Options = r,
}
end
local function m(
n,
o,
p,
q
)
return {
Kind = "textbox",
Title = n,
ID = o,
Default = p,
Options = q,
}
end
local function n(
o,
p,
q,
r
)
return {
Kind = "colorpicker",
Title = o,
ID = p,
Default = q,
Options = r,
}
end
local function o(p)
return {
Kind = "hivemap",
ID = p,
}
end
return {
HiveMap = o,
Tab = d,
NavBar = e,
Folder = f,
Space = g,
Label = h,
Button = i,
Switch = j,
Dropdown = k,
Slider = l,
TextBox = m,
ColorPicker = n,
}
end a.aG=function()local c=a.cache.aG if not c then c={c=b()}a.cache.aG=c end return c.c end end do local function b()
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
end a.aH=function()local c=a.cache.aH if not c then c={c=b()}a.cache.aH=c end return c.c end end do local function b()a.g()
local d = a.aG()
local e = a.aH()
local f = #e
local function g(h, i)
local j= {}
for k, l in e do
local m = string.lower(l)
local n= {
d.Switch(l, i .. m, true),
d.Slider("Priority", i .. m .. "_prio", 1, f, 1, {
Scale = true,
Indent = true,
ShowIf = { Id = i .. m },
}),
}
table.insert(j, d.Folder(l, n))
end
return d.Tab(h, "", j)
end
return {
g("Bloom Priorities", "blooms_"),
g("Petal Priorities", "petals_"),
}
end a.aI=function()local c=a.cache.aI if not c then c={c=b()}a.cache.aI=c end return c.c end end do local function b()
return {
{
Version = "Plus v2.6.0",
Changes = {
"Hive > Meta Hive, new: how far your hive is from the hives of guides. It lists the bees to get, which of yours goes for each, what to make gifted, mutations and beequips. For red: Red Meta, Red Combos, Red Endgame and Red Robo Bear, and one hive for blue and white",
"Whole Hive Combo Maker: fits as many good combos into one hive as it can with your bees and the swaps you allow, shows each in its own color, and builds all of them with one button",
"Red Combos is a red meta hive with eight bees changed, so that 8 combos run at once. Nobody has measured it yet",
"The Combo Maker knows all 204 combos with their places, also the ones you have not discovered. Before it was ten for red",
"Combos are rated better: Unique Instant Conversion counts, capacity for other fields does not, and effects without a number count after the discovery too",
"Runes show the two easiest combos that fit",
"Long advice on Hive and Home gets more lines instead of being cut off",
},
},
{
Version = "Plus v2.5.1",
Changes = {
"Load Red Farm and the other ready-made configs always load the new settings. Before, an empty, broken or older file of that name was loaded instead. A file you changed is kept as a copy, like Red 21 before",
"Red Farm and Red 21 also start by themselves the next time",
"The console says what was loaded, or why not. Home shows the name of the loaded config",
},
},
{
Version = "Plus v2.5.0",
Changes = {
"New config Red Farm, for honey: stays in Pepper Patch and leaves it once every 45 minutes for the Wealth Clock, the booster and planters",
"Red 21 makes fewer, longer trips and may use items for quests: nothing rare, and 25 of every item are kept. Config > Make It New Again",
"Quests > Use Items has Keep Of Every Item, and a switch for rare ones",
"Monsters: runs away at once and in one direction. Before, it stood still when Windy Bee was on top of it",
"Windy Bee is also avoided in Boost Mode and when it is not fought. Before, it farmed next to it and died again and again",
"Vicious Bee: steps out of the thorns at once, and stays closer so the bees can fight",
"Mobs: steps aside before one touches you, and goes on collecting",
"Puffshrooms: stays next to them until they are gone",
"Precise Marks are off for red hives: they took a tenth of the time and hardly helped",
},
},
{
Version = "Plus v2.4.0",
Changes = {
"One plan for everything in the field: targets, falling stars, coconuts, lobs, tokens, petals, bubbles, clouds and flames. Before, every one of them had its own task and they interrupted each other",
"Tokens are worth what they give right now: a Red Boost that keeps your stacks, Baby Love when it is not active, Boost tokens while a star waits for them, a Token Link when many tokens are around",
"No more stopping under stars, coconuts and lobs: the character keeps walking slowly to the next thing and is there when they land",
"Three complete targets count instead of single ones, because only those give Precision and collect all tokens",
"In a Scorching Star it stays near flames while it collects, instead of standing in them",
"Farming Priorities now say how much more something is worth",
"Boost Mode: waiting for Precision starts when you are in the field, and the status says how long it still waits",
},
},
{
Version = "Plus v2.3.1",
Changes = {
"No more standing under coconuts: targets, stars and tokens are collected until just before they land",
"Combo Coconuts are caught in the blue circle, so the combo goes on in your field instead of ending after the first",
"Items for quests are only used in the field you farm, never on the way, at the hive or in Boost Mode",
"Stick Bug: the free entry waits for a trip. Hide Decorations no longer removes the steps up to him",
"Stars: no more waiting in one Precise target until it is over",
"The console tells when the character stood still for over 2 seconds, and why. Farming Check adds it up, with the coconuts",
},
},
{
Version = "Plus v2.3.0",
Changes = {
"Beesmas quests are claimed while you have a Present. Before, the Present was in the way and nothing was claimed",
"Gummy Bear: talks about the quest instead of going back to the hive",
"Auto Give Presents: one for everybody who did not get one yet, they give an ornament for it. Off until you turn it on",
"Trips plan the order of all toys, a fifth less time for the same ones",
"A trip no longer leaves for the field of a quest when a star is about to shine in yours",
"Quests > Left For You names the switch that does a task, like Auto Snowbear",
},
},
{
Version = "Plus v2.2.0",
Changes = {
"Auto RBC works again: since version 2 it pressed Cancel at Robo Bear and answered none of the menus",
"RBC chooses quests and fields by how long they take, and locks the best upgrade you can't afford yet",
"Smoother walking: no stop between two targets, later to lobs, no standing around in Precise Marks",
"Quests count lobs, falling lights and coconuts, honey tokens, leaves, bubbles, flames, Rage tokens and anomalies, also when their switch is off",
"Quests from Stick Bug and Gummy Bear, and cannons and the Honey Wreath for quests",
"Quests > Left For You shows what the script can't do",
"The Stick Bug Challenge is back, in the Combat tab",
"Red 21 does the quests of everyone. Config > Make It New Again",
},
},
{
Version = "Plus v2.1.0",
Changes = {
"Precise targets and falling stars are walked in one way, early enough for the server to see it",
"Star Shower and Beesmas Lights: goes where the stars fall and waits until they are down",
"Scorching Star no longer leaves the Precise targets out while Precision is needed",
"New ready-made configs: Red Boost and Red RBC, next to Red 21 for every day",
"Red 21 also fights Mondo Chick and Vicious Bee and farms Puffshrooms. Config > Make It New Again",
"Ticket Converters can be kept for Boost Mode, and one that is further away than the hive is left alone",
"Auto RBC with all passes starts at once instead of waiting for the next trip",
"Farming Check and the report show walk speed, complete target groups, falling stars and how late the server is",
},
},
{
Version = "Plus v2.0.1",
Changes = {
"Boost Mode does not go to the hive any more when the bag is nearly empty",
},
},
{
Version = "Plus v2.0.0",
Changes = {
"Started again from Atlas of 1 January 2027, with everything that is new there",
"Farming Priorities and Priority Tokens with pictures, glider, Honey Wreath, winds, new Puffshrooms and Sprouts",
"Red 21 has new settings. Config > Make Red 21 New Again. It uses nothing up outside of Boost Mode",
"Precise targets and lobs of Plus are kept: in the same simulated games they hit twice as many targets as Atlas",
"Boost Mode, Hive Combos, Runes, anomalies, Stay In The Field, Farming Check and the journal are kept",
"Snowbear, bosses, Vicious Bee, Mondo Chick, ants, RBC and boosters work, their code is not public in Atlas",
"A copy of your old config is kept",
"Not in this version: Stick Bug, the smart balloon, catalog, gift boxes, crafting, codes, Status Overlay",
},
},
{
Version = "v1.3.0",
Changes = {
"Initial release - basically all features are missing",
},
},
}
end a.aJ=function()local c=a.cache.aJ if not c then c={c=b()}a.cache.aJ=c end return c.c end end do local function b()a.g()
local d = a.az()
local e = a.aJ()
local function f(g, h, i)
local j = Instance.new"TextLabel"
j.AutomaticSize = Enum.AutomaticSize.Y
j.BackgroundTransparency = 1
j.Font = if i then Enum.Font.GothamBold else Enum.Font.GothamMedium
j.TextColor3 = Color3.new(1, 1, 1)
j.TextSize = if i then 14 else 13
j.TextXAlignment = Enum.TextXAlignment.Left
j.TextWrapped = true
j.Text = h
j.Size = UDim2.new(1, 0, 0, if i then 22 else 17)
j.Parent = g
end
local g
return function(h)
if g then
g:Destroy()
g = nil
return
end
local i = d(h.Screen, h.Main, "Changelogs")
g = i.Instance
local j = i.Box
j.TextBox:Destroy()
for k, l in e do
f(j, l.Version, true)
for m, n in l.Changes do
f(j, `• {n}`, false)
end
end
end
end a.aK=function()local c=a.cache.aK if not c then c={c=b()}a.cache.aK=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.az()
local f = a.aD()
local g = a.ac()
local h
return function(i)
if h then
h:Destroy()
h = nil
return
end
local j = d.State.duped_tokens_wl
local k = e(i.Screen, i.Main, "Allowed Duped Tokens")
h = k.Instance
local l = k.Box
local m = l.TextBox
local n= {}
local o= {}
for p, q in g do
local r = q.Name
local s = `duped_tokens_wl_{r}`
local t = type(j) == "table" and j[r] == true
local u = f(l, r, s, t, function(u, v)
local w = table.clone(d.State.duped_tokens_wl)
w[r] = if v then true else nil
d.Set("duped_tokens_wl", w)
end)
o[r] = d.GetUpdateEvent(s)
n[u] = string.lower(r)
end
m:GetPropertyChangedSignal"Text":Connect(function()
local p = string.lower(m.Text)
for q, r in n do
q.Visible = string.find(r, p, 1, true) ~= nil
end
end)
local p = d.Subscribe("duped_tokens_wl", function(p)
if type(p) == "table" then
for q, r in o do
r(p[q] == true)
end
end
end)
k.Instance.Destroying:Once(function()
h = nil
p()
end)
end
end a.aL=function()local c=a.cache.aL if not c then c={c=b()}a.cache.aL=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.b()
local f = e.TextService
local g = e.TweenService
local h = a.aC()
local i = a.aA()
local j = a.am()
local k = j.AddCorner
local l = "rbxassetid://266543268"
local m
return function(n, o, p, q)
if not m then
local r = Instance.new"TextButton"
m = r
r.AutoButtonColor = false
r.Text = ""
r.BorderSizePixel = 0
r.ClipsDescendants = true
r.Font = Enum.Font.GothamBold
r.TextColor3 = Color3.new(1, 1, 1)
r.TextSize = 13
r.Size = UDim2.fromOffset(91, 20)
k(r, 4)
end
local r = m:Clone()
j.BindMainColor(r)
r.Text = o
local s = if q then q.Confirm else nil
local t = if s then h(o, s) else nil
local u = f:GetTextSize(o, 13, Enum.Font.GothamBold, Vector2.new(300, 0)).X + 20
r.Size = UDim2.fromOffset(u, 20)
r.Activated:Connect(function()
local v = Instance.new"ImageLabel"
v.BackgroundTransparency = 1
v.ImageTransparency = 0.5
v.Image = l
v.Parent = r
local w = e.UserInputService:GetMouseLocation()
v.Position = UDim2.fromOffset(w.X - v.AbsolutePosition.X, w.Y - v.AbsolutePosition.Y)
local x = r.AbsoluteSize.X * 1.5
local y = g:Create(v, j.Tween16, {
Size = UDim2.fromOffset(x, x),
Position = UDim2.new(0.5, -x / 2, 0.5, -x / 2),
ImageTransparency = 1,
})
y.Completed:Once(function() v:Destroy() end)
y:Play()
if p and (not t or t()) then
d.RunAction(p)
end
end)
i.Bind(r, q and q.ShowIf)
r.Parent = n
return r
end
end a.aM=function()local c=a.cache.aM if not c then c={c=b()}a.cache.aM=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.b()
local f = e.TweenService
local g = a.aA()
local h = a.am()
local i = h.AddCorner
local j = h.AddPadding
local k = h.AddListLayout
local l
local function m()
if not l then
local n = Instance.new"Frame"
l = n
n.BackgroundColor3 = h.TabsBackColor
n.BackgroundTransparency = 1
n.BorderSizePixel = 0
n.ClipsDescendants = true
n.Size = UDim2.new(1, 0, 0, 23)
i(n, 4)
local o = Instance.new"TextButton"
o.AutoButtonColor = false
o.Text = ""
o.BackgroundColor3 = h.FolderColor
o.BorderSizePixel = 0
o.ClipsDescendants = true
o.Size = UDim2.new(1, 0, 0, 23)
i(o, 4)
o.Parent = n
local p = Instance.new"TextLabel"
p.BackgroundTransparency = 1
p.Font = Enum.Font.GothamBold
p.TextColor3 = Color3.fromRGB(200, 200, 200)
p.TextSize = 13
p.TextXAlignment = Enum.TextXAlignment.Left
p.Position = UDim2.fromOffset(9, 0)
p.Size = UDim2.new(1, -38, 1, 0)
p.Parent = o
local q = Instance.new"ImageLabel"
q.BackgroundTransparency = 1
q.Image = h.Indicator
q.Rotation = 180
q.Position = UDim2.new(1, -25, 0, 1)
q.Size = UDim2.fromOffset(20, 20)
q.Parent = o
local r = Instance.new"Frame"
r.Name = "Box"
r.BackgroundTransparency = 1
r.ClipsDescendants = true
r.Position = UDim2.fromOffset(0, 21)
r.Size = UDim2.new(1, 0, 1, -21)
r.Visible = false
i(r, 4)
k(r, 4)
j(r, { Top = 12, Left = 12 })
r.Parent = n
end
return (l
):Clone()
end
return function(
n,
o,
p,
q,
r
)
local s = m()
local t = s.Box
local u = t.UIPadding
local v = t.UIListLayout
local w = s.TextButton
local x = w.UICorner
local y = w.ImageLabel
local z = if r then r.Right else nil
local A = if r then r.Enabled else nil
local B = if r then r.Enabled_D else nil
w.TextLabel.Text = o
s.Parent = if d.Desktop and z then q else p
local C = false
local D= {}
setmetatable(D, { __mode = "k" })
local function E(F, G)
local H = f:Create(s, h.LayoutTween, {
Size = UDim2.new(1, 0, 0, F),
BackgroundTransparency = if G then 1 else 0,
})
if G then
H.Completed:Once(function(I)
if I == Enum.PlaybackState.Completed and not C then
t.Visible = false
x.BottomLeftRadius = UDim.new(0, 4)
x.BottomRightRadius = UDim.new(0, 4)
end
end)
end
H:Play()
end
local F
local G = g.Track(t, function()
F()
end)
local function H()
local I = 31+ u.PaddingTop.Offset + u.PaddingBottom.Offset
local J = 0
for K, L in t:GetChildren() do
if L:IsA"GuiObject"then
local M = G.GetTargetHeight(L)
if M ~= nil then
I += D[L] or M
J += 1
end
end
end
if J > 1 then
I += (J - 1) * v.Padding.Offset
end
return I
end
local I = false
F = function()
if I then return end
I = true
task.defer(function()
I = false
if C and s.Parent then
local J = H()
G.ApplyPending(true)
E(J)
else
G.ApplyPending(false)
end
end)
end
local function J(K, L)
G.FinishTransition(K)
D[K] = L
F()
end
local function K(L)
s.Parent = if d.Desktop and z then q else p
end
local function L(M)
if C == M then return end
C = M
if M then
t.Visible = true
x.BottomLeftRadius = UDim.new(0, 0)
x.BottomRightRadius = UDim.new(0, 0)
end
E(if M then H() else 23, not M)
f:Create(y, h.Tween08, {
Rotation = if M then 90 else 180,
}):Play()
end
w.Activated:Connect(function()
L(not C)
end)
if A or B and d.Desktop then
L(true)
end
local M = false
local N = false
local O
local function P(Q)
O = Q
end
local function Q()
return M
end
local function R(S)
N = S
s.Visible = not M and not N
end
g.Bind(s, r and r.ShowIf, function(S)
local T = M == S
M = not S
s.Visible = not M and not N
if T and O then
O()
end
end)
local S= {
Instance = s,
Box = t,
IsHidden = Q,
OnAvailabilityChanged = P,
SetFiltered = R,
SetLayout = K,
SetOpen = L,
SetChildHeight = J,
}
if n then
table.insert(n.Folders, S)
end
return S
end
end a.aN=function()local c=a.cache.aN if not c then c={c=b()}a.cache.aN=c end return c.c end end do local function b()
local c= {
{
Name = "Impale",
Icon = "2319083910",
Color = Color3.fromRGB(2, 2, 5),
IconColor = Color3.fromRGB(152, 211, 255),
},
{ Name = "Festive Nymph Blessing", Icon = "6299503651", Color = Color3.fromRGB(71, 172, 83) },
{ Name = "Festive Blessing", Icon = "2652424740", Default = true, Color = Color3.fromRGB(23, 181, 45) },
{ Name = "Beesmas Cheer", Icon = "2652364563", Default = true, Color = Color3.fromRGB(23, 181, 45) },
}
local d= {
{ Name = "Ticket", Icon = "1674871631" },
{ Name = "Cog", Icon = "11804999942" },
{ Name = "Snowflake", Icon = "6087969886" },
{ Name = "Gingerbread Bear", Icon = "6077173317" },
{ Name = "Silver Egg", Icon = "1471848094" },
{ Name = "Gold Egg", Icon = "1471849394" },
{ Name = "Diamond Egg", Icon = "1471850677" },
{ Name = "Mythic Egg", Icon = "4520739302", Default = true },
{ Name = "Gifted Silver Egg", Icon = "1987253833" },
{ Name = "Gifted Gold Egg", Icon = "1987255318" },
{ Name = "Gifted Diamond Egg", Icon = "1987257040", Default = true },
{ Name = "Gifted Mythic Egg", Icon = "6134473023", Default = true },
{ Name = "Star Jelly", Icon = "2319943273" },
{ Name = "Star Treat", Icon = "2028603146", Default = true },
{ Name = "Hard Wax", Icon = "8277780065" },
{ Name = "Caustic Wax", Icon = "8277781666" },
{ Name = "Swirled Wax", Icon = "8277783113" },
{ Name = "Turpentine", Icon = "8310376128", Default = true },
{ Name = "Marshmallow Bee", Icon = "3027672238", Default = true },
{ Name = "Red Extract", Icon = "2495935291" },
{ Name = "Blue Extract", Icon = "2495936060" },
{ Name = "Glue", Icon = "2504978518" },
{ Name = "Oil", Icon = "2545746569" },
{ Name = "Enzymes", Icon = "2584584968" },
{ Name = "Glitter", Icon = "2542899798" },
{ Name = "Magic Bean", Icon = "2529092020" },
{ Name = "Cloud Vial", Icon = "3030569073" },
{ Name = "Smooth Dice", Icon = "8054996680" },
}
local e= {
{ Name = "Sunflower Seed", Icon = "1952682401" },
{ Name = "Strawberry", Icon = "1952740625" },
{ Name = "Pineapple", Icon = "1952796032" },
{ Name = "Blueberry", Icon = "2028453802" },
{ Name = "Coconut", Icon = "3012679515" },
{ Name = "Neonberry", Icon = "4483267595" },
{ Name = "Bitterberry", Icon = "4483236276" },
{ Name = "Moon Charm", Icon = "2306224708" },
}
return {
Ability = c,
Loot = d,
Treats = e,
}
end a.aO=function()local c=a.cache.aO if not c then c={c=b()}a.cache.aO=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.aA()
local f = a.am()
local g = a.aM()
local h = a.az()
local i = a.aN()
local j = a.aD()
local k = a.ac()
local l = a.aO()
local m = {
{ Title = "Ability Tokens", Lists = { k, l.Ability } },
{ Title = "Loot", Lists = { l.Loot } },
{ Title = "Treats", Lists = { l.Treats } },
}
local n
local function o(p, q)
local r = Instance.new"Frame"
r.BackgroundTransparency = 1
r.Size = UDim2.new(1, 0, 0, 20)
f.AddListLayout(r, 4).FillDirection = Enum.FillDirection.Horizontal
r.Parent = p
local function s(t, u)
g(r, t).Activated:Connect(function()
local v = table.clone(d.State.priority_tokens)
for w, x in q do
for y, z in x do
v[z.Name] = u(z.Default)
end
end
d.Set("priority_tokens", v)
end)
end
s("Enable All", function() return true end)
s("Disable All", function() return nil end)
s("Reset", function(t) return t end)
end
return function(p)
if n then
n:Destroy()
n = nil
return
end
local q = d.State.priority_tokens
local r = h(p.Screen, p.Main, "Priority Tokens", Vector2.new(270, 200))
n = r.Instance
local s = r.Box
local t = s.TextBox
local u= {}
local v= {}
for w, x in m do
local y = i(nil, x.Title, s, nil, { Enabled = true })
y.Instance.BackgroundColor3 = f.ModalTabsBackColor
o(y.Box, x.Lists)
for z, A in x.Lists do
for B, C in A do
local D = C.Name
local E = `priority_tokens_{D}`
local F = type(q) == "table" and q[D] == true
local G = j(y.Box, D, E, F, function(G, H)
local I = table.clone(d.State.priority_tokens)
I[D] = if H then true else nil
d.Set("priority_tokens", I)
end)
local H = f.AddSwitchIcon(G, `rbxassetid://{C.DisplayIcon or C.Icon}`)
if w == 1 then
if C.Color then
H.BackgroundTransparency = 0
H.BackgroundColor3 = C.Color
end
if C.IconColor then
H.ImageColor3 = C.IconColor
end
local I = Instance.new"UICorner"
I.CornerRadius = UDim.new(0.5, 0)
I.Parent = H
end
v[D] = d.GetUpdateEvent(E)
u[G] = string.lower(D)
end
end
end
t:GetPropertyChangedSignal"Text":Connect(function()
local w = string.lower(t.Text)
for x, y in u do
e.SetVisible(x, string.find(y, w, 1, true) ~= nil, false)
end
end)
local w = d.Subscribe("priority_tokens", function(w)
if type(w) == "table" then
for x, y in v do
y(w[x] == true)
end
end
end)
r.Instance.Destroying:Once(function()
n = nil
w()
end)
end
end a.aP=function()local c=a.cache.aP if not c then c={c=b()}a.cache.aP=c end return c.c end end do local function b()a.g()
local d = a.m()
local e= {
showers = "Showers",
precise = "Precise",
duped_smiley = "Digital Smiley",
duped_bear = "Digital Bear Morphs",
petals = "Petals",
duped_tokens = "Digital Duped Tokens",
coconuts = "Coconuts",
lobs = "Lobs",
token_link = "Token Link",
prio_token = "Priority Tokens",
clouds = "Clouds",
blooms = "Blooms",
fuzz_bombs = "Fuzz Bombs",
bubbles = "Bubbles",
flames = "Fires",
token = "Other Tokens",
leaves = "Leaves",
flower = "Flowers",
}
local f= {}
local g= {}
for h, i in d.farm do
local j = e[i]
if j then
table.insert(f, { Name = i, Title = j })
table.insert(g, i)
end
end
local function h(i)
local j= {}
for k in string.gmatch(i, "[^,]+") do
if table.find(g, k) and not table.find(j, k) then
table.insert(j, k)
end
end
for k, l in g do
if not table.find(j, l) then
local m = if k > 1 then table.find(j, g[k - 1]) else nil
table.insert(j, (m or 0) + 1, l)
end
end
return j
end
return {
Tasks = f,
Default = table.concat(g, ","),
Parse = h,
}
end a.aQ=function()local c=a.cache.aQ if not c then c={c=b()}a.cache.aQ=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.aQ()
local f = a.ay()
local g = a.az()
local h = a.aB()
local i
return function(j)
if i then
i:Destroy()
i = nil
return
end
local k = g(j.Screen, j.Main, "Farming Priorities")
i = k.Instance
local l = k.Box
l.TextBox:Destroy()
local m = f(k.Bar, "Reset", UDim2.new(1, -155, 0, 3.5))
m.Activated:Connect(function()
d.Set("farm_priorities", e.Default)
end)
local n = e.Parse(d.State.farm_priorities)
local o= {}
local function p()
for q, r in n do
local s = d.GetUpdateEvent(`farm_priorities_{r}`)
o[r].LayoutOrder = q
if s then
s(q)
end
end
end
for q, r in e.Tasks do
local s = r.Name
local t = table.find(n, s) or 1
local u = h(l, r.Title, `farm_priorities_{s}`, 1, #n, t, function(u, v)
local w = table.clone(n)
table.remove(w, table.find(w, s))
table.insert(w, v, s)
d.Set("farm_priorities", table.concat(w, ","))
end, { Scale = true, Release = true })
u.Size = UDim2.new(1, -20, 0, 20)
o[s] = u
end
p()
local q = d.Subscribe("farm_priorities", function(q)
if type(q) == "string" then
n = e.Parse(q)
p()
end
end)
k.Instance.Destroying:Once(function()
i = nil
q()
end)
end
end a.aR=function()local c=a.cache.aR if not c then c={c=b()}a.cache.aR=c end return c.c end end do local function b()a.g()
local d = a.i()
local e = a.k().Values
local f = a.T()
local g = f.GetBuffInfo
local h= {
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
local i= {
{ Name = "Red Drive", DefaultInterval = 5, Drive = true },
{ Name = "Blue Drive", DefaultInterval = 5, Drive = true },
{ Name = "White Drive", DefaultInterval = 5, Drive = true },
{ Name = "Glitched Drive", DefaultInterval = 5, Drive = true },
}
for j, k in h do
if k.Name ~= "Snowflake" then
table.insert(i, k)
end
end
local function j(k)
return (string.gsub(k, " ", ""))
end
local function k(l)
return "materials_" .. string.lower(j(l))
end
local function l(m)
return "rbc_materials_" .. string.lower(j(m))
end
local function m(n, o)
local p = {}
for q, r in n do
local s = o(r.Name)
p[q] = {
Name = r.Name,
EggType = j(r.Name),
Seconds = if r.Seconds then 1 else 60,
DefaultInterval = r.DefaultInterval,
Drive = r.Drive == true,
Enabled = s,
Interval = s .. "_interval",
UseAfterInterval = s .. "_after_interval",
Keep = s .. "_keep",
StarSaw = s .. "_star_saw",
Pop = s .. "_pop",
Scorch = s .. "_scorch",
Gummy = s .. "_gummy",
}
end
return p
end
local n = m(h, k)
local o = m(i, l)
local p = 330
local q= {}
local function r(s, t, u, v, w)
local x = q[s]
return u > (if type(v) == "number" then v else 0)
and not (x and x.Round == t and w - x.At < p)
and g(s) == nil
end
local function s(t)
if t == "Cloud Vial" then
return g"Cloud Boost"~= nil or g"Cloud Boost+"~= nil
elseif t == "Snowflake" then
return g"Cool Breeze"~= nil
end
return g(t) ~= nil
end
local function t(
u,
v,
w,
x
)
local y = w or f.Cache()
local z = y.PlayerActiveTimes
local A = if v then v.Round else nil
local B = A ~= nil and v ~= nil and v.RBC == true
local C = (e.materials or B) and not (v and v.Skip)
local D = y.Abilities and y.Abilities["Star Saw"] ~= nil
local E = workspace:GetServerTimeNow()
local F, G, H
for I, J in if B then o else n do
local K = y.Eggs[J.EggType] or 0
local L = J.Name
if K <= 0 or A and L == "Snowflake" then
continue
end
local M = z[L]
local N = if M then E - M else math.huge
local O = false
if L == "Gumdrops" and N > 2.5 then
O = v ~= nil and v.Gumdrops == true and (A ~= nil or K > e.quest_items_keep)
or g"Unlimited Gumdrops"~= nil
elseif L == "Stinger" and v then
O = (v.Stingers and N > 29) or (v.StarSaw and D and N > 10)
elseif L == "Enzymes" and v then
O = v.Enzymes and N > 600
elseif L == "Oil" and v then
O = v.Oil and N > 600
end
if J.Drive then
O = A ~= nil
and C
and e[J.Enabled] == true
and r(L, A, K, e[J.Keep], E)
if O and A then
q[L] = { Round = A, At = E }
end
elseif not O and C and e[J.Enabled] then
local P = e[J.Interval]
local Q = if type(P) == "number" then P else J.DefaultInterval
local R = Q * J.Seconds
O = if e[J.UseAfterInterval] then N >= R else nil
local S = L == "Stinger" and D
and e[J.StarSaw] == true
local T = e[J.Pop] == true
local U = e[J.Scorch] == true
local V = e[J.Gummy] == true
if
not O
and N >= (if S then 10 else R)
and (S or T or U or V)
then
if F == nil then
F = g"Pop Star Aura"~= nil
G = g"Scorching Star Aura"~= nil
H = g"Gummy Star Aura"~= nil
end
if S then
O = F or G or H
elseif (T and F) or (U and G) or (V and H) then
O = not s(L)
end
end
end
if O then
local P = d.Console
P.Log("Using material:", L)
f.Event.PlayerActivesCommand{ Name = L }
z[L] = E
end
end
return true
end
return {
List = h,
ListRBC = i,
EggType = j,
ConfigPrefix = k,
ConfigPrefixRBC = l,
Run = t,
}
end a.aS=function()local c=a.cache.aS if not c then c={c=b()}a.cache.aS=c end return c.c end end do local function b()a.g()
local d = a.aG()
local e = a.aS()
local f = {
{ Suffix = "pop", Name = "Pop Star" },
{ Suffix = "scorch", Name = "Scorching Star" },
{ Suffix = "gummy", Name = "Gummy Star" },
}
local g= {}
for h, i in e.List do
local j = i.Name
local k = e.ConfigPrefix(j)
local l = if i.Seconds then "secs" else "mins"
local m= {
d.Switch(j, k, false),
d.Slider(`Interval ({l})`, k .. "_interval", i.Seconds or 1, 60, i.DefaultInterval, {
Scale = true,
}),
d.Switch("Use After Interval", k .. "_after_interval", false),
}
if j == "Stinger" then
table.insert(m, d.Switch("Auto Star Saw", k .. "_star_saw", false, {
Tooltip = "Uses stingers when you have Star Saw and another SSA passive active.",
}))
else
for n, o in f do
table.insert(m, d.Switch("Use When " .. o.Name, `{k}_{o.Suffix}`, false))
end
end
table.insert(g, d.Folder(j, m))
end
return d.Tab("Materials", "", g)
end a.aT=function()local c=a.cache.aT if not c then c={c=b()}a.cache.aT=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.aS()
local f = a.aT().Children
local g = a.b()
.ReplicatedStorage.EggTypes
local h = a.az()
local i = a.aB()
local j = a.aD()
local k = a.am()
local l = k.AddListLayout
local m = 4
local n
local function o(p, q, r)
d.Set(p, q, r)
end
return function(p)
if n then
n:Destroy()
n = nil
return
end
local q = h(p.Screen, p.Main, "Materials")
n = q.Instance
local r = q.Box
local s = r.TextBox
local t = {}
for u, v in f do
local w = e.List[u]
local x = v.Children
if not x or #x == 0 then
continue
end
local y = Instance.new"Frame"
y.BackgroundColor3 = k.ObjectColor
y.BorderSizePixel = 0
y.Size = UDim2.new(1, -20, 0, 2)
y.Visible = u ~= 1
y.Parent = r
local z = Instance.new"Frame"
z.BackgroundTransparency = 1
z.Size = UDim2.new(1, -20, 0, #x * (20 + m) - m)
l(z, m)
z.Parent = r
table.insert(t, {
Name = string.lower(v.Title),
Divider = y,
Frame = z,
})
for A, B in x do
local C = B.Kind
if C == "switch" or C == "slider" then
local D = B.ID
local E = d.Values[D]
local F
if C == "switch" then
local G = j(z, B.Title, D, E == true, o, B.Options)
F = G
if A == 1 then
local H = e.EggType(w.Name)
local I = g:FindFirstChild(H .. "Icon")
if I and I:IsA"Decal"then
k.AddSwitchIcon(G, I.Texture)
end
end
elseif C == "slider" then
local G = if type(E) == "number" then E else B.Default or B.Min
F = i(z, B.Title, D, B.Min, B.Max, G, o, B.Options)
end
F.Size = UDim2.new(1, 0, 0, 20)
end
end
end
s:GetPropertyChangedSignal"Text":Connect(function()
local u = string.lower(s.Text)
local v = true
for w, x in t do
local y = string.find(x.Name, u, 1, true) ~= nil
x.Frame.Visible = y
x.Divider.Visible = y and not v
if y then
v = false
end
end
end)
q.Instance.Destroying:Once(function()
n = nil
end)
end
end a.aU=function()local c=a.cache.aU if not c then c={c=b()}a.cache.aU=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.b()
.ReplicatedStorage.EggTypes
local f = a.s()local g = f.MemoryMatchGameTypes
local h = f.StickerTypes
local i = a.aA()
local j = a.am()
local k = a.az()
local l = a.aN()
local m = a.aD()
local n = {
Basic = "Memory Match",
BadgeGuild = "Mega Memory Match",
Night = "Night Memory Match",
["35Zone"] = "Extreme Memory Match",
Winter = "Winter Memory Match",
}
local o = {
"Basic",
"BadgeGuild",
"Night",
"35Zone",
"Winter",
}
local p
return function(q)
if p then
p:Destroy()
p = nil
return
end
local r = k(q.Screen, q.Main, "Memory Match Items Blacklist")
p = r.Instance
local s = r.Box
local t = s.TextBox
local u= {}
local v= {}
for w, x in g do
local y = n[w]
if not y then
continue
end
local z = l(
nil,
y,
s,
nil,
if w == "Basic"
then {
Enabled = true,
}
else nil
)
local A = z.Box
z.Instance.BackgroundColor3 = j.ModalTabsBackColor
z.Instance.LayoutOrder = table.find(o, w) or 10
local B = `memorymatch_bl_{w}`
local C = d.Values[B]
local D= {}
for E, F in x.Pool do
local G = F.Name
local H = `memorymatch_bl_{w}_{G}`
local I = type(C) == "table" and C[G] == true
local J = m(A, G, H, I, function(J, K)
local L = d.Values[B]
local _=type(L) == "table"
local M = table.clone(L)
M[G] = if K then true else nil
d.Set(B, M)
end)
local K = F.Prize.Category
local L = if K == "Sticker" then h[F.Prize.Type ] else nil
local M = if K == "Eggs" then e:FindFirstChild(F.Prize.Type .. "Icon") else nil
local N = if L
then L.Image
elseif M and M:IsA"Decal"then M.Texture
else nil
if N then
j.AddSwitchIcon(J, N)
end
u[J] = string.lower(F.Prize.Type) .. string.lower(w)
D[G] = d.GetUpdateEvent(H)
end
local E = d.Subscribe(B, function(E)
if type(E) == "table" then
for F, G in D do
G(E[F] == true)
end
end
end)
table.insert(v, E)
end
t:GetPropertyChangedSignal"Text":Connect(function()
local w = string.lower(t.Text)
for x, y in u do
i.SetVisible(x, string.find(y, w, 1, true) ~= nil, false)
end
end)
r.Instance.Destroying:Once(function()
p = nil
for w, x in v do
x()
end
end)
end
end a.aV=function()local c=a.cache.aV if not c then c={c=b()}a.cache.aV=c end return c.c end end do local function b()a.g()
local d = a.k()
local e = a.b()
local f = e.TweenService
local g = a.aA()
local h = a.am()
local i = h.AddCorner
local j = h.AddPadding
local k = h.AddListLayout
local l
local m
local n = `  {utf8.char(10003)}  `
local o = {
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
local p = {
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
local q = {
Blue = "rbxassetid://11782096305",
Red = "rbxassetid://11782094454",
White = "rbxassetid://11782092199",
Glitched = "rbxassetid://11782097887",
}
local function r()
if not l then
local s = Instance.new"Frame"
l = s
s.BackgroundTransparency = 1
s.ClipsDescendants = false
s.Size = UDim2.fromOffset(200, 20)
local t = Instance.new"TextButton"
t.AutoButtonColor = false
t.Text = ""
t.BackgroundColor3 = h.ObjectColor
t.BorderSizePixel = 0
t.Font = Enum.Font.GothamBold
t.TextColor3 = Color3.fromRGB(200, 200, 200)
t.TextSize = 13
t.TextXAlignment = Enum.TextXAlignment.Left
t.Size = UDim2.new(1, 0, 0, 20)
i(t, 4)
t.Parent = s
local u = Instance.new"ImageLabel"
u.BackgroundTransparency = 1
u.Image = h.Indicator
u.Rotation = 180
u.Position = UDim2.new(1, -20, 0, 3)
u.Size = UDim2.fromOffset(15, 15)
u.Parent = t
local v = Instance.new"Frame"
v.AnchorPoint = Vector2.new(1, 0.5)
v.AutomaticSize = Enum.AutomaticSize.X
v.BackgroundColor3 = h.ObjectLightColor
v.BorderSizePixel = 0
v.Position = UDim2.new(1, -25, 0.5, 0)
v.Size = UDim2.fromOffset(0, 14)
v.Visible = false
i(v, 4)
j(v, { Left = 5, Right = 5 })
v.Parent = t
local w = Instance.new"TextLabel"
w.AutomaticSize = Enum.AutomaticSize.X
w.BackgroundTransparency = 1
w.Font = Enum.Font.GothamBold
w.TextColor3 = Color3.fromRGB(200, 200, 200)
w.TextSize = 11
w.Text = "0/0"
w.Size = UDim2.new(1, 0, 1, 0)
w.Parent = v
local x = Instance.new"Frame"
x.BackgroundColor3 = h.ObjectColor
x.BorderSizePixel = 0
x.Position = UDim2.fromOffset(0, 24)
x.Size = UDim2.new(1, 0, 1, -20)
i(x, 4)
x.Parent = s
local y = Instance.new"TextBox"
y.BackgroundColor3 = h.ObjectLightColor
y.BorderSizePixel = 0
y.Font = Enum.Font.GothamMedium
y.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
y.PlaceholderText = "Search..."
y.TextColor3 = Color3.fromRGB(200, 200, 200)
y.TextSize = 13
y.TextXAlignment = Enum.TextXAlignment.Left
y.Text = ""
y.Position = UDim2.fromOffset(4, 4)
y.Size = UDim2.new(1, -8, 0, 20)
y.Visible = false
i(y, 4)
j(y, { Left = 7 })
y.Parent = x
local z = Instance.new"ScrollingFrame"
z.BackgroundTransparency = 1
z.BorderSizePixel = 0
z.CanvasSize = UDim2.new()
z.ScrollBarThickness = 6
z.ScrollingDirection = Enum.ScrollingDirection.Y
z.ScrollingEnabled = false
z.Size = UDim2.fromScale(1, 1)
z.Visible = false
i(z, 4)
k(z, 0)
z.Parent = x
end
return (l
):Clone()
end
local function s()
if m then
return m:Clone()
end
local t = Instance.new"TextButton"
t.AutoButtonColor = false
t.Text = ""
t.BackgroundTransparency = 1
t.BorderSizePixel = 0
t.Font = Enum.Font.GothamBold
t.TextColor3 = Color3.fromRGB(200, 200, 200)
t.TextSize = 14
t.TextXAlignment = Enum.TextXAlignment.Left
t.Size = UDim2.new(1, 0, 0, 20)
i(t, 4)
m = t
return t:Clone()
end
local function t(u, v)
local w= {}
local x = {}
if type(u) == "table" then
local y = #u > 0
for z, A in u do
local B = if y then A else z
if type(B) == "string" and not w[B] then
w[B] = true
table.insert(x, B)
end
end
if not y then
table.sort(x)
end
end
if v and not w[v] then
table.insert(x, 1, v)
end
return x
end
return function(
u,
v,
w,
x,
y,
z,
A,
B
)
local C= A or {}
local D = t(x, C.Start)
if #D == (C.Start and 1 or 0) and C.Values then
D = t(C.Values(), C.Start)
end
local E = C.Indent == true
local F = C.Multiple == true or C.Blacklist == true
local G = C.Blacklist == true
local H = C.Clear == true
local I = C.Field or C.Planter or C.Drives
local J = r()
g.Bind(J, C.ShowIf)
local K = J.TextButton
local L = K.ImageLabel
local M = K.Frame
local N = M.TextLabel
local O = J.Frame
local P = O.ScrollingFrame
local Q = O.TextBox
if C.Full then
J.Size = UDim2.new(1, -20, 0, 20)
elseif C.Width then
J.Size = UDim2.fromOffset(C.Width, 20)
end
if E then
local R = Instance.new"ImageLabel"
R.BackgroundTransparency = 1
R.Image = h.IndentIcon
R.Position = UDim2.fromOffset(5, 4)
R.Size = UDim2.fromOffset(12, 12)
R.Parent = J
O.Position = UDim2.fromOffset(22, 24)
K.Position = UDim2.fromOffset(22, 0)
end
local R = false
local S = ""
local T = if H then nil else y
local U= {}
local V= {}
local function W(X)
if F then
local Y = type(T) == "table" and T[X] == true
return if G then not Y else Y
end
return T == X
end
local function X()
if F then
local Y = 0
for Z, _ in D do
if W(_) then
Y += 1
end
end
M.Visible = true
N.Text = `{Y}/{#D}`
K.Text = `   {v}`
else
local Y = if type(T) == "string" then T else nil
K.Text = if Y then `   {v}: {Y}` else `   {v}`
end
for Y, Z in U do
local _ = Z.Name
local aa = W(_)
local ab = if I then Z:FindFirstChildOfClass"ImageLabel"else nil
local ac = if aa then n else "      "
local ad = if ab and aa then "     " else ""
Z.Text = ac .. ad .. _
if ab then
ab.Position = UDim2.new(0, if aa then 20 else 5, 0.5, -7.5)
end
end
end
local aa = 0
local function ab()
aa = 0
for ac, ad in U do
local Y = S == "" or string.find(V[ac], S, 1, true) ~= nil
ad.Visible = Y
if Y then
aa += 1
end
end
end
local function ac(ad, Y)
local Z = math.max(0, ad - Y)
P.CanvasSize = UDim2.fromOffset(0, ad)
P.ScrollingEnabled = Z > 0
P.CanvasPosition = Vector2.new(0, math.clamp(P.CanvasPosition.Y, 0, Z))
end
local function ad(Y)
if R == Y then return end
R = Y
if not Y then
S = ""
Q.Text = ""
if Q:IsFocused() then
Q:ReleaseFocus()
end
end
f:Create(L, h.Tween08, {
Rotation = if Y then 90 else 180,
}):Play()
local Z = #D > 8
local _ = if Y then aa * 20 else 0
local ae = math.min(_, 160)
P.Size = UDim2.new(1, 0, 0, ae)
ac(_, ae)
P.Position = UDim2.fromOffset(0, if Z then 28 else 0)
Q.Visible = Y and Z
P.Visible = Y
local af = (if Z then 28 else 0) + ae
O.Size = UDim2.new(1, 0, 0, if Y then af else 0)
local ag = if Y then 24 + af else 20
if B then B(ag) end
local ah = f:Create(J, h.LayoutTween, {
Size = UDim2.new(J.Size.X.Scale, J.Size.X.Offset, 0, ag),
})
ah:Play()
end
local function ae(af, ag)
if T ~= af then
T = af
X()
end
if ag and z then
z(w, af)
end
end
local function af(ag)
local ah = W(ag)
if F then
local Y = if type(T) == "table" then table.clone(T) else {}
Y[ag] = if G == ah then true else nil
ae(Y, true)
else
ad(false)
if H then
if z then
z(w, ag)
end
elseif not ah then
ae(ag, true)
end
end
end
if C.Values or #D > 8 then
Q:GetPropertyChangedSignal"Text":Connect(function()
if R then
S = string.lower(Q.Text)
ab()
ac(aa * 20, P.Size.Y.Offset)
end
end)
Q.FocusLost:Connect(function(ag)
if ag and R and not F then
for ah, Y in U do
if Y.Visible then
af(D[ah])
break
end
end
end
end)
end
X()
local ag = true
K.Activated:Connect(function()
if R then
ad(false)
return
end
if C.Values then
local ah = C.Values()
local Y = t(ah, C.Start)
local Z = #Y ~= #D
if not Z then
for _, ai in Y do
if D[_] ~= ai then
Z = true
break
end
end
end
if Z then
D = Y
ag = true
end
end
if ag then
local ah = #D > 8
local ai= {}
for Y, Z in U do
ai[Z.Name] = Z
end
table.clear(U)
table.clear(V)
for Y, Z in D do
if ah then
V[Y] = string.lower(Z)
end
local _ = ai[Z]
if _ then
_.LayoutOrder = Y
U[Y] = _
ai[Z] = nil
else
local aj = s()
U[Y] = aj
aj.Name = Z
h.BindMainColor(aj)
aj.LayoutOrder = Y
aj.Parent = P
if I then
local ak = if C.Field then o[Z]
elseif C.Planter then p[Z]
else q[Z]
if ak then
local al = Instance.new"ImageLabel"
al.BackgroundTransparency = 1
al.Image = ak
al.Size = UDim2.fromOffset(15, 15)
al.ZIndex = 2
al.Parent = aj
end
end
aj.MouseEnter:Connect(function() aj.BackgroundTransparency = 0 end)
aj.MouseLeave:Connect(function() aj.BackgroundTransparency = 1 end)
aj.Activated:Connect(function()
af(Z)
end)
end
end
for aj, ak in ai do ak:Destroy() end
ag = false
X()
end
if #D > 0 then
ab()
ad(true)
end
end)
local ah = d.GetEvents(w)
ah.Update = function(ai)
if not H then
ae(ai)
end
end
ah.DropdownClose = function()
ad(false)
end
J.Parent = u
return J
end
end a.aW=function()local aa=a.cache.aW if not aa then aa={c=b()}a.cache.aW=aa end return aa.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.s().StickerTypes
local ae = a.am()
local af = a.az()
local ag = a.aW()
local ah = a.b()
local ai = ah.TextService
local aj = ah.TweenService
local ak = ah.GuiService
local al = 4
local b = UDim2.fromScale(1, 1)
local c = UDim2.fromScale(1.3, 1.3)
local d = 0
local e= {}
return function(f, g)
local h = e[g]
if h then
h:Destroy()
e[g] = nil
return
end
local i = g == "stacker"
local j = if i then "stacker_stickers" else "discard_stickers"
local k = f.Screen
local l = af(k, f.Main, if i then "Stacker Stickers" else "Discard Stickers")
e[g] = l.Instance
local m = l.Box
local n = m.TextBox
local o= {}
for p, q in ad do
if
q.CosmeticType == "Sticker"
and not (q.Test or q.System or q.HiddenFromIndex)
and not string.find(p, "Star Sign", 1, true)
and (not i or q.StackBuffDesc)
then
table.insert(o, p)
end
end
table.sort(o, function(p, q)
local r = ad[p].SortID or math.huge
local s = ad[q].SortID or math.huge
return if r == s then p < q else r < s
end)
local p = Instance.new"Frame"
p.AutomaticSize = Enum.AutomaticSize.XY
p.BackgroundTransparency = 1
p.LayoutOrder = 2
p.Parent = m
local q = Instance.new"UIGridLayout"
q.CellSize = UDim2.fromOffset(52, 52)
q.CellPadding = UDim2.fromOffset(4, 4)
q.FillDirectionMaxCells = 20
q.HorizontalAlignment = Enum.HorizontalAlignment.Center
q.SortOrder = Enum.SortOrder.LayoutOrder
q.Parent = p
local r = Instance.new"TextLabel"
r.BackgroundColor3 = Color3.fromRGB(1, 1, 1)
r.BackgroundTransparency = 0.3
r.BorderSizePixel = 0
r.Font = Enum.Font.Highway
r.TextColor3 = Color3.new(1, 1, 1)
r.TextSize = 20
r.TextWrapped = true
r.Visible = false
r.ZIndex = 10
ae.AddCorner(r, 4)
ae.AddPadding(r, { Left = 5, Right = 5, Top = 3, Bottom = 3 })
r.Parent = k
local function s(t)
aj:Create(t.Icon, ae.Tween10, { Size = b }):Play()
r.Visible = false
end
local function t(u)
aj:Create(u.Icon, ae.Tween16, {
Size = c,
}):Play()
local v = if u.Buff then `{u.Name}\n{u.Buff}` else u.Name
local w = ai:GetTextSize(v, r.TextSize, r.Font, Vector2.new(500, 200))
r.Size = UDim2.fromOffset(w.X + 10, w.Y + 6)
local x = u.Button
local y = ak:GetGuiInset()
local z = x.AbsolutePosition + y
r.Position = UDim2.fromOffset(
z.X + x.AbsoluteSize.X / 2 - r.Size.X.Offset / 2,
z.Y - r.Size.Y.Offset - al
)
r.Text = v
r.Visible = true
end
local u= {}
local v = "All"
local function w()
local x = ac.Values[j]
local _=type(x) == "table"
local y = string.lower(n.Text)
for z, A in u do
local B = x[A.Name] == true
local C = string.find(A.SearchName, y, 1, true) ~= nil
local D = C
and (v == "All" or v == "Enabled" and B or v == "Disabled" and not B)
A.Check.Visible = B
A.Button.Visible = D
end
end
d += 1
local x = `sticker_modal_filter_{d}`
ag(m, "Filter", x, { "All", "Enabled", "Disabled" }, v, function(y, z)
if type(z) == "string" then
v = z
m.CanvasPosition = Vector2.zero
w()
end
end, { Width = 150 })
for y, z in ad do
if
z.CosmeticType ~= "Sticker"
or z.Test
or z.System
or z.HiddenFromIndex
or string.find(y, "Star Sign", 1, true)
then
continue
end
local A = Instance.new"ImageButton"
A.BackgroundTransparency = 1
A.LayoutOrder = z.SortID
local B = Instance.new"ImageLabel"
B.AnchorPoint = Vector2.new(0.5, 0.5)
B.BackgroundTransparency = 1
B.Image = z.Image
B.Position = UDim2.fromScale(0.5, 0.5)
B.Size = b
B.Parent = A
local C = Instance.new"TextLabel"
C.AnchorPoint = Vector2.new(1, 1)
C.BackgroundTransparency = 1
C.TextScaled = true
C.Text = "✅"
C.Position = UDim2.fromScale(1, 1)
C.Size = UDim2.fromScale(0.3, 0.3)
C.Parent = A
C.ZIndex = 2
local D= {
Button = A,
Icon = B,
Check = C,
Name = y,
SearchName = string.lower(y),
Buff = z.StackBuffDesc,
}
u[y] = D
A.Parent = p
A.MouseEnter:Connect(function()
t(D)
end)
A.MouseLeave:Connect(function()
s(D)
end)
A.Activated:Connect(function()
local E = ac.Values[j]
local _=type(E) == "table"
local F = table.clone(E)
F[y] = not F[y] or nil
ac.Set(j, F)
end)
end
n:GetPropertyChangedSignal"Text":Connect(function()
m.CanvasPosition = Vector2.zero
w()
end)
local y = ac.Subscribe(j, w)
w()
l.Instance.Destroying:Once(function()
e[g] = nil
y()
r:Destroy()
end)
end
end a.aX=function()local ab=a.cache.aX if not ab then ab={c=aa()}a.cache.aX=ab end return ab.c end end do local function aa()
local ab= {
{ Name = "Inspire", Ids = { 2000457501 } },
{ Name = "Glob", Ids = { 177997841 } },
{ Name = "Red Boost", Ids = { 1442859163 } },
{ Name = "Blue Boost", Ids = { 1442863423 } },
{ Name = "White Boost", Ids = { 3877732821 } },
{ Name = "Buzz Bomb" },
{ Name = "Buzz Bomb+" },
{ Name = "Red Bomb" },
{ Name = "Red Bomb+" },
{ Name = "Blue Bomb" },
{ Name = "Blue Bomb+" },
{ Name = "Focus", Ids = { 1629649299 } },
{ Name = "Rage", Ids = { 1442700745 } },
{ Name = "Haste", Ids = { 65867881 } },
{ Name = "Melody", Ids = { 253828517 } },
{ Name = "Baby Love", Ids = { 1472256444 } },
{ Name = "Honey Gift", Ids = { 1472135114 } },
{ Name = "Inferno", Ids = { 4519549299 } },
{ Name = "Flame Fuel", Ids = { 4528208186 } },
{ Name = "Target Practice", Ids = { 8173559749 } },
{ Name = "Mark Surge", Ids = { 4528379338 } },
{ Name = "Triangulate", Ids = { 4519523935 } },
{ Name = "Pollen Mark", Ids = { 2499540966 } },
{ Name = "Honey Mark", Ids = { 2499514197 } },
{ Name = "Token Link", Ids = { 1629547638 } },
{ Name = "Scratch", Ids = { 1104415222 } },
{ Name = "Beamstorm" },
{ Name = "Pulse" },
{ Name = "Impale" },
{ Name = "Tornado", Ids = { 3582519526 } },
{ Name = "Fuzz Bombs", Ids = { 4889322534 } },
{ Name = "Summon Frog", Ids = { 4528414666 } },
{ Name = "Festive Gift", Ids = { 1874564120 } },
{ Name = "Snowglobe Shake" },
{ Name = "SnowFlake", Ids = { 6087969886 } },
{ Name = "Treats", Ids = { 2028574353 } },
{ Name = "Other Items" },
{ Name = "Other Lobs" },
}
return ab
end a.aY=function()local ab=a.cache.aY if not ab then ab={c=aa()}a.cache.aY=ab end return ab.c end end do local function aa()
local ab = 0.15
local function ac(ad)
return math.max(ad, 0) / 2
end
local function ad(ae)
return tonumber((string.match(ae, "%d+")))
end
local function ae(af, ag)
return if af > ag + 0.25 then "Red" elseif ag > af + 0.25 then "Blue" else "Buzz"
end
local function af(ag, ah, ai, aj, ak)
local al = ad(ah)
local b = if al then ag[al] else nil
if b == "Bomb" or b == "Bomb+" then
return `{ae(aj, ak)} {b}`
end
return b or (if ai then "Other Items" else "Other Lobs")
end
local function ag(ah)
return `lobs_{string.lower((string.gsub(ah, " ", "_")))}`
end
local function ah(ai, aj, ak, al, b)
local c, d = ak.X - ai, ak.Z - aj
return math.max(math.sqrt(c * c + d * d) - al, 0) / b
end
local function ai(
aj,
ak,
al,
b,
c,
d
)
for e, f in aj do
if b + ah(ak, al, f, c, d) + ab <= f.At then
return f
end
end
return nil
end
local function aj(
ak,
al,
b,
c,
d,
e
)
if e <= 0 then
return nil
end
local f= {}
for g, h in ak do
local i = ai(h.Landings, al, b, c, d, e)
if i then
table.insert(f, { ID = h.ID, Landing = i, Worth = h.Priority, Total = 0 })
end
end
table.sort(f, function(g, h)
return g.Landing.At < h.Landing.At
end)
local g
for h = #f, 1, -1 do
local i = f[h]
local j = i.Landing
local k = 0
for l = h + 1, #f do
local m = f[l]
if
m.Total > k
and j.At + ah(j.X, j.Z, m.Landing, d, e) + ab <= m.Landing.At
then
k = m.Total
end
end
i.Total = i.Worth + k
if not g or i.Total >= g.Total then
g = i
end
end
if not g then
return nil
end
local h = g.Landing
return {
ID = g.ID,
At = h.At,
X = h.X,
Z = h.Z,
Slack = h.At - ab - c - ah(al, b, h, d, e),
}
end
local ak, al = 5, 60
local function b()
local c, d = 0, -math.huge
return {
Caught = function()
c = 0
end,
Missed = function(e)
c += 1
if c >= ak then
c = 0
d = e + al
end
end,
Paused = function(e)
return e < d
end,
}
end
return {
AssetId = ad,
Name = af,
Key = ag,
Pick = aj,
Spare = ac,
NewLuck = b,
}
end a.aZ=function()local ab=a.cache.aZ if not ab then ab={c=aa()}a.cache.aZ=ab end return ab.c end end do local function aa()a.g()
local ac = a.aG()
local ad = a.aY()
local ae = a.aZ().Key
local af = 20
local ag= {}
for ah, ai in ad do
local aj = ai.Name
local ak = ae(aj)
local al= {
ac.Switch(aj, ak, true),
ac.Slider("Priority", `{ak}_prio`, 1, af, 1, {
Scale = true,
Indent = true,
ShowIf = { Id = ak },
}),
}
table.insert(ag, ac.Folder(aj, al))
end
return ac.Tab("Lob Priorities", "", ag)
end a.a_=function()local ab=a.cache.a_ if not ab then ab={c=aa()}a.cache.a_=ab end return ab.c end end do local function aa()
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
end a.a0=function()local ab=a.cache.a0 if not ab then ab={c=aa()}a.cache.a0=ab end return ab.c end end do local function aa()a.g()
local ac = a.aG()
local ad = a.a0()
local ae= {}
local af = "smiley_"
for ag, ah in ad do
local ai = ah.title
local aj = ah.value
local ak= {
ac.Switch(ai, af .. aj, false),
}
if aj ~= "love" and aj ~= "morph" then
local al = if aj == "scorching" then 1 else 0
local b = if aj == "scorching" then 250 else 10
local c = if aj == "scorching" then 100 else 2
table.insert(ak, ac.Slider("Minimum", af .. aj .. "_min", al, b, c, {
Scale = true,
Indent = true,
ShowIf = { Id = af .. aj }
}))
end
table.insert(ae, ac.Folder(ai, ak))
end
return ac.Tab("Smiley Conditions", "", ae)
end a.a1=function()local ab=a.cache.a1 if not ab then ab={c=aa()}a.cache.a1=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.ac()
local ad= {}
local ae= {}
for af, ag in ac do
table.insert(ad, ag.Name)
if ag.Default then
ae[ag.Name] = true
end
end
return ab.Tab("Duped Tokens", "", {
ab.Folder("Duped Tokens", {
ab.Dropdown("Allowed Duped Tokens", "duped_tokens_wl", ad, ae, {
Multiple = true,
}),
}),
})
end a.a2=function()local ab=a.cache.a2 if not ab then ab={c=aa()}a.cache.a2=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.aQ()
.Default
return ab.Tab("Farming Priorities", "", {
ab.Folder("Farming Priorities", {
ab.TextBox("Farming Priorities", "farm_priorities", ac),
}),
})
end a.a3=function()local ab=a.cache.a3 if not ab then ab={c=aa()}a.cache.a3=ab end return ab.c end end do local function aa()a.g()
local ac = a.aG()
local ad = a.s().MemoryMatchGameTypes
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
end a.a4=function()local ab=a.cache.a4 if not ab then ab={c=aa()}a.cache.a4=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.ac()
local ad = a.aO()
local ae= {}
local af= {}
for ag, ah in { ac, ad.Ability, ad.Loot, ad.Treats } do
for ai, aj in ah do
table.insert(ae, aj.Name)
if aj.Default then
af[aj.Name] = true
end
end
end
return ab.Tab("Priority Tokens", "", {
ab.Folder("Priority Tokens", {
ab.Dropdown("Priority Tokens", "priority_tokens", ae, af, {
Multiple = true,
}),
}),
})
end a.a5=function()local ab=a.cache.a5 if not ab then ab={c=aa()}a.cache.a5=ab end return ab.c end end do local function aa()
local ab = a.aG()
return ab.Tab("Stickers", "", {
ab.Folder("Stickers", {
ab.Dropdown("Stacker Stickers", "stacker_stickers", {}, nil, { Multiple = true }),
ab.Dropdown("Discard Stickers", "discard_stickers", {}, nil, { Multiple = true }),
}),
})
end a.a6=function()local ab=a.cache.a6 if not ab then ab={c=aa()}a.cache.a6=ab end return ab.c end end do local function aa()
local ab = a.aF()
local ac, ad = unpack(a.aI())
return {
Changelogs = a.aK(),
DupedTokens = a.aL(),
PriorityTokens = a.aP(),
FarmPriorities = a.aR(),
Materials = a.aU(),
MemoryMatch = a.aV(),
Stickers = a.aX(),
Blooms = ab(ac),
Lobs = ab(a.a_()),
Petals = ab(ad),
Smiley = ab(
a.a1(),
"Will always collect if smiley expires in less than 6 seconds"
),
Schemas = {
ac,
a.a2(),
a.a3(),
a.a_(),
a.aT(),
a.a4(),
ad,
a.a5(),
a.a1(),
a.a6(),
},
}
end a.a7=function()local ab=a.cache.a7 if not ab then ab={c=aa()}a.cache.a7=ab end return ab.c end end do local function aa()a.g()
local ac = a.a7()
local ad = a.k()
local ae = ad.State
local af = ad.OnChange
return function(ag)
local function ah(ai)
ag.SetTitle(if type(ai) == "string" then ai else nil)
end
af("window_title", ah)
ah(ae.window_title)
local function ai(aj)
ag.SetMobileToggle(aj == true)
end
af("mobile_toggle", ai)
ai(ae.mobile_toggle)
if ae.mobile_toggle and ae.start_minimized then
ag.Main.Visible = false
end
af("duped_tokens_open", function()
ac.DupedTokens(ag)
end)
af("smiley_open", function()
ac.Smiley(ag)
end)
af("priority_tokens_open", function()
ac.PriorityTokens(ag)
end)
af("farm_priorities_open", function()
ac.FarmPriorities(ag)
end)
af("blooms_open", function()
ac.Blooms(ag)
end)
af("petals_open", function()
ac.Petals(ag)
end)
af("lobs_open", function()
ac.Lobs(ag)
end)
af("memorymatch_bl_open", function()
ac.MemoryMatch(ag)
end)
af("materials_open", function()
ac.Materials(ag)
end)
af("sticker_stacker_open", function()
ac.Stickers(ag, "stacker")
end)
af("sticker_discard_open", function()
ac.Stickers(ag, "discard")
end)
af("changelogs_open", function()
ac.Changelogs(ag)
end)
end
end a.a8=function()local ab=a.cache.a8 if not ab then ab={c=aa()}a.cache.a8=ab end return ab.c end end do local function aa()a.l()
a.ag()
a.ah()
a.ai()
a.aj()
a.ak()
a.al()
a.aq()
a.av()
return a.a8()
end a.a9=function()local ab=a.cache.a9 if not ab then ab={c=aa()}a.cache.a9=ab end return ab.c end end do local function aa()
local function ab(ac, ad)	local ae = table.clone(ac)
if ad then
ae.Children = ad
end
return ae
end
local function ac(ad, ae, af)	for ag, ah in ad do
if ah.Kind == ae and ah.Title == af then
return ag
end
end
return nil
end
local function ad(ae, af, ag)	local ah = table.clone(ae)
for ai, aj in af do
local ak = if aj.Title and aj.Children then ac(ah, aj.Kind, aj.Title) else nil
if ak then
ah[ak] = ab(ah[ak], ad(ah[ak].Children or {}, aj.Children, ag))
else
local al = if aj.Title then ag[aj.Title] else nil
table.insert(ah, math.min(al or math.huge, #ah + 1), aj)
end
end
return ah
end
local function ae(af, ag)	local ah = {}
for ai, aj in af do
if aj.ID and ag[aj.ID] or aj.Text and ag[aj.Text] then
continue
elseif aj.Children then
local ak = ae(aj.Children, ag)
if #ak > 0 then
table.insert(ah, ab(aj, ak))
end
else
table.insert(ah, aj)
end
end
return ah
end
local function af(
ag,
ah,
ai,
aj,
ak)	local al = table.clone(ag)
for b, c in ah do
local d = ac(al, "tab", c.Title)
if d then
al[d] = ab(al[d], ad(al[d].Children, c.Children, aj))
else
local e = ac(al, "tab", ai[c.Title])
table.insert(al, if e then e + 1 else #al + 1, c)
end
end
return ae(al, ak)
end
return { Merge = af }
end a.ba=function()local ab=a.cache.ba if not ab then ab={c=aa()}a.cache.ba=ab end return ab.c end end do local function aa()local ab = a.aG()
return ab.Tab("Home", "rbxassetid://10723415903", {
ab.Folder("Home", {
ab.Label("Uptime: 00:00:00", "uptime"),
ab.Label("Server Uptime: 00:00:00", "server_uptime"),
ab.Label("Total Honey: 0?", "total_honey"),
ab.Label("Session Honey: 0?", "session_honey"),
ab.Label("Honey Per Hour: 0?", "honey_per_hour"),
ab.Label("Honey Last Hour: 0?", "honey_last_hour"),
ab.Button("Reset stats", "reset_stats"),
}, { Enabled = true }),
ab.Folder("Credits", {
ab.Label"Script by chris12089",
ab.Label"Dashboard by rosegoldisntgay",
ab.Label"Thanks to everyone who donated!",
ab.Button("Copy Discord", "discord_copy"),
}, { Right = true, Enabled = true }),
})
end a.bb=function()local ab=a.cache.bb if not ab then ab={c=aa()}a.cache.bb=ab end return ab.c end end do local function aa()local ab = a.aG()
local ac = a.u()
local ad = a.s().IsBeesmas
local ae = a.b()
local af = ae.Players
local ag = ae.LocalPlayer
local function ah()
local ai = {}
for aj, ak in af:GetPlayers() do
if ak ~= ag then
table.insert(ai, ak.Name)
end
end
return ai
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
ab.Dropdown("Follow Player", "follow", nil, "None", { Start = "None", Values = ah }),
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
ab.Button("Priority Tokens", "priority_tokens_open"),
}, { Enabled = true }),
ab.Folder("Farm Settings", {
ab.Button("Farming Priorities", "farm_priorities_open"),
ab.Label"All of it is planned in one way. One place up is worth a third more",
ab.Switch("Auto Gummy Star", "gummy_star", true),
ab.Switch("Farm Blooms", "blooms", false, { Settings = "blooms_open" }),
ab.Switch("Farm Petals", "petals", true, { Settings = "petals_open" }),
ab.Switch("Farm Lobs", "lobs", true, { Settings = "lobs_open" }),
ab.Switch("Farm Fuzz Bombs", "fuzz_bombs", false),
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
ab.Switch("Change Field (Alt)", "combo_field", false, { Indent = true }),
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
}, nil, { Multiple = true, Width = 250, Indent = true, ShowIf = { Id = "convert_instant" } }),
ab.Switch("Collect Festive Blessing", "convert_festive_gift", false),
ab.Switch("Convert Only When In Field", "convert_field", false),
ab.Switch("Reset When Converting", "convert_reset", false),
}, { Enabled = true }),
ab.Folder("Balloon Settings", {
ab.Switch("Convert Hive Balloon", "convert_balloon", false),
ab.Slider(
"Convert Balloon At (blessing minutes)",
"convert_balloon_at",
5,
55,
30,
{ Indent = true, ShowIf = { Id = "convert_balloon" } }
),
ab.Switch("Use Enzymes For Converting Balloon", "convert_enzymes", false),
ab.Switch("Convert Balloon When Bag Full", "convert_balloon_bag", false),
ab.Switch("Require Max Bubble Bloat", "convert_balloon_bloat", false, {
Indent = true,
ShowIf = { Id = "convert_balloon_bag" },
}),
ab.Switch("Auto Honey Mask For Balloon", "convert_honey_mask", false),
ab.Switch("Auto Honey Mask For Honey Wreath", "convert_honey_mask_wreath", false, {
Tooltip = "Instant Convert also needs to be enabled with Honey Wreath selected",
ShowIf = { Id = ad },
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
}, { Right = true, Enabled_D = true, ShowIf = { Id = ad } }),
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
ab.Slider("Minimum Level", "puffs_min_lvl", 1, 30, 1),
ab.Slider("Maximum Level", "puffs_max_lvl", 1, 30, 15),
ab.Slider("Minimum Time (seconds)", "puffs_min_time", 1, 60, 30),
ab.Dropdown("Minimum Rarity", "puffs_min_rarity", {
"Common",
"Rare",
"Epic",
}, "Common"),
ab.Dropdown(
"Allowed Fields",
"puffs_fields_bl",
ac.AllFields,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
ab.Dropdown(
"Priority Fields",
"puffs_priority_fields",
ac.AllFields,
nil,
{ Field = true, Multiple = true }
),
}, { Right = true, Enabled_D = true }),
}),
})
end a.bc=function()local ab=a.cache.bc if not ab then ab={c=aa()}a.cache.bc=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.s().IsBeesmas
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
ab.Label("Commando Chick: 0?", "boss_timer_commando"),
ab.Label("Coconut Crab: 0?", "boss_timer_crab"),
ab.Label("Tunnel Bear: 0?", "boss_timer_tunnel"),
ab.Label("King Beetle: 0?", "boss_timer_kb"),
ab.Label("Stump Snail: 0?", "boss_timer_snail"),
}, { Right = true, Enabled_D = true }),
ab.Folder("Bosses", {
ab.Switch("Wait For Baby Love", "baby_love", false),
ab.Switch("Farm Baby Love", "baby_love_farm", false, { Indent = true, ShowIf = { Id = "baby_love" } }),
ab.Switch("Auto Kill Tunnel Bear", "tunnel_bear", false),
ab.Switch("Auto Kill King Beetle", "king_beetle", false),
ab.Switch("Auto King Beetle Amulet", "amulet_kb", false),
ab.Switch("Auto Keep Old", "amulet_kb_old", false),
ab.Button("Configure Amulet", "amulet_kb_open"),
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
ab.Switch("Daily Reward Only", "vicious_daily", false, { Indent = true }),
ab.Switch("Gifted Vicious Only", "vicious_gifted", false, { Indent = true }),
ab.Switch("Ignore Daily If Gifted", "vicious_ignore", false, { Indent = true }),
ab.Slider("Min Level", "vicious_min", 1, 12, 1, { Indent = true }),
ab.Slider("Max Level", "vicious_max", 1, 12, 12, { Indent = true }),
}),
ab.Folder("Windy Bee", {
ab.Label"This is not done yet",
ab.Switch("Auto Kill Windy Bee", "windy", false),
ab.Slider("Min Level", "windy_min", 1, 25, 1, { Indent = true }),
ab.Slider("Max Level", "windy_max", 1, 25, 25, { Indent = true }),
ab.Switch("Stop Farming Degraded Loot", "windy_degrade", false, { Indent = true }),
ab.Slider("Max Daily Kills", "windy_max_kills", 1, 20, 5, { Indent = true, ShowIf = { Id = "windy_degrade" } }),
ab.Switch("Auto Donate Cloud Vials", "vials_donate", false, {
Indent = true,
Tooltip = "Auto toys also needs to be enabled",
}),
ab.Slider("Min Amount To Donate", "vials_min", 1, 10, 5, { Indent = true, ShowIf = { Id = "vials_donate" } }),
}, { Right = true }),
ab.Folder("Coconut Crab", {
ab.Switch("Auto Kill Coconut Crab", "crab", false),
ab.Switch("Auto Oil", "crab_oil", false, { Indent = true }),
}),
ab.Folder("Mondo Chick", {
ab.Switch("Auto Kill Mondo Chick", "mondo", false),
ab.Switch("Collect Mondo Chick Loot", "mondo_loot", false),
ab.Slider("Time To Kill Mondo Chick At (minutes)", "mondo_time", 1, 15, 15),
ab.Switch("Prepare To Kill Mondo Chick", "mondo_prep", false),
ab.Slider("Time Before Spawning (seconds)", "mondo_prep_time", 1, 60, 20, {
Indent = true,
ShowIf = { Id = "mondo_prep" },
}),
}),
ab.Folder("Stump Snail", {
ab.Switch("Train Stump Snail", "snail", false),
ab.Switch("Auto Shell Amulet", "amulet_snail", false),
ab.Switch("Auto Keep Old", "amulet_snail_old", false),
ab.Button("Configure Amulet", "amulet_snail_open"),
}, { Right = true }),
ab.Folder("Ant Challenge", {
ab.Switch("Auto Ant Challenge", "ant", false),
ab.Switch("Auto Buy Ant Pass", "ant_buy_pass", false),
ab.Switch("Auto Ant Amulet", "amulet_ant", false),
ab.Switch("Auto Keep Old", "amulet_ant_old", false),
ab.Button("Configure Amulet", "amulet_ant_open"),
}, { Right = true }),
ab.Folder("Beesmas", {
ab.Switch("Auto Snowbear", "snowbear", false),
ab.Switch("Auto Robo Party", "roboparty", false),
ab.Switch("Auto Spawn Robo Party", "roboparty_spawn", false, {
Indent = true,
ShowIf = { Id = "roboparty" },
}),
ab.Dropdown("Mobs To Kill", "roboparty_mobs_bl", {
"Party Cogmower",
"Party Cogturret",
"Party Mechsquito",
"Party Mega Mechsquito",
}, nil, { Multiple = true, Blacklist = true, Indent = true, ShowIf = { Id = "roboparty" } }),
}, { Right = true, ShowIf = { Id = ac } }),
})
end a.bd=function()local ab=a.cache.bd if not ab then ab={c=aa()}a.cache.bd=ab end return ab.c end end do local function aa()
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
end a.be=function()local ab=a.cache.be if not ab then ab={c=aa()}a.cache.be=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.u()
local ad = a.be()
local ae = a.s().IsBeesmas
return ab.Tab("Quests", "rbxassetid://10709781824", {
ab.Folder("Quests", {
ab.Switch("Auto Complete Quests", "quest_enabled", false),
ab.Dropdown("Auto Claim Quests", "quest_claim", {
"Bee Bear",
"Black Bear",
"Brown Bear",
"Bucko Bee",
"Dapper Bear",
"Gummy Bear",
"Honey Bee",
"Mother Bear",
"Onett",
"Panda Bear",
"Polar Bear",
"Riley Bee",
"Science Bear",
"Spirit Bear",
"Stick Bug",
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
ab.Switch("Craft Items", "quest_craft", false),
ab.Switch("Use Items", "quest_items", false),
ab.Slider("Keep Of Every Item", "quest_items_keep", 0, 200, 0, { Indent = true, ShowIf = { Id = "quest_items" } }),
ab.Switch("Rare Items Too", "quest_items_rare", false, { Indent = true, ShowIf = { Id = "quest_items" } }),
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
ab.Switch("Prioritise Bears", "quest_bear_priority", false),
ab.Button("Configure Bear Priority", "quest_bear_priority_open"),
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
ab.Switch("Feed Bees", "quest_feed_bees", false),
ab.Switch("Level Up Bees", "quest_level_bees", false),
ab.Switch("Purchase Treats To Level Up", "quest_treats", false),
ab.Switch("Use Royal Jelly", "quest_rj", false),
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
end a.bf=function()local ab=a.cache.bf if not ab then ab={c=aa()}a.cache.bf=ab end return ab.c end end do local function aa()
return {
"Comforting",
"Motivating",
"Satisfying",
"Refreshing",
"Invigorating",
}
end a.bg=function()local ab=a.cache.bg if not ab then ab={c=aa()}a.cache.bg=ab end return ab.c end end do local function aa()
return {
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
end a.bh=function()local ab=a.cache.bh if not ab then ab={c=aa()}a.cache.bh=ab end return ab.c end end do local function aa()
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
end a.bi=function()local ab=a.cache.bi if not ab then ab={c=aa()}a.cache.bi=ab end return ab.c end end do local function aa()a.g()
local ac = a.aG()
local ad = a.u()
local ae = a.bg()
local af = a.bh()
local ag = a.bi()
local ah = { "None" }
for ai, aj in af do
table.insert(ah, aj)
end
local function ai(aj, ak, al)
if al then
return ac.Dropdown(aj, ak, nil, "Dandelion Field", { Field = true, Width = 250, Values = ad.List })
end
return ac.Dropdown(aj, ak, nil, "None", { Field = true, Start = "None", Width = 250, Values = ad.List })
end
local function aj(ak)
local al = `planters_manual_planter{ak}_`
local b= {
ac.Switch("Auto Harvest", al .. "harvest", false),
ac.Switch("Auto Plant", al .. "plant", false),
}
if ak == 1 then
table.insert(b, ac.Switch("Farm In Field", "planters_manual_farm_field", false))
end
table.insert(b, ac.Switch("Don't Harvest Smoking", al .. "ignore_smoking", false))
table.insert(
b,
ac.Dropdown("Planter", al .. "planter", af, "Plastic Planter", { Planter = true, Width = 250 })
)
for c = 1, 4 do
table.insert(
b,
ai(`Field {c}`, al .. "field" .. c, c == 1)
)
end
table.insert(b, ac.Switch("Harvest At Percentage", al .. "harvest_at_percentage", true))
table.insert(b, ac.Slider("Harvest At", al .. "harvest_at", 1, 100, 100))
table.insert(b, ac.Switch("Harvest After Time", al .. "harvest_after_time", false))
table.insert(b, ac.Slider("Time To Harvest (hours)", al .. "time_to_harvest", 1, 16, 4))
return ac.Folder(`Planter {ak}`, b, {
ShowIf = { Id = "planters_method", Value = "Manual" },
})
end
local function ak(al)
local b = `planters_cycles_cycle{al}_`
local c= {
ac.Switch("Harvest At Percentage", b .. "harvest_at_percentage", true),
ac.Slider("Harvest At", b .. "harvest_at", 1, 100, 100),
ac.Switch("Harvest After Time", b .. "harvest_after_time", false),
ac.Slider("Time To Harvest (hours)", b .. "time_to_harvest", 1, 6, 2),
ac.Switch("Don't Harvest Smoking", b .. "ignore_smoking", false),
}
for d = 1, 3 do
table.insert(c, ac.Space(5))
table.insert(c, ac.Label(`Planter {d}`))
table.insert(
c,
ac.Dropdown("Planter", b .. "planter" .. d, ah, "None", {
Planter = true,
Width = 250,
})
)
table.insert(c, ai("Field", b .. "field" .. d, true))
end
return ac.Folder(`Cycle {al}`, c, {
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
ac.Label("Planter 2: 0?", "planter_timer2"),
ac.Label("Planter 3: 0?", "planter_timer3"),
}, { Right = true, Enabled_D = true }),
ac.Folder(
"Nectar",
(function()
local al= {
ac.Switch("Farm In Field", "planters_nectar_farm_field", false),
ac.Switch("Don't Harvest Smoking", "planters_nectar_ignore_smoking", false),
ac.Switch("Ignore Field Degradation", "planters_nectar_ignore_field_degradation", true),
ac.Dropdown("Preset", "planters_nectar_preset", { "Blue", "Red", "White", "Custom" }, "Custom", {
Width = 250,
}),
ac.Dropdown("Allowed Planters", "planters_nectar_allowed_planters", af, nil, {
Planter = true,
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
for b, c in ae do
local d = string.lower(c)
table.insert(al, ac.Switch(`Farm {c} Nectar`, `planters_nectar_{d}`, false))
table.insert(al, ac.Slider("Priority", `planters_nectar_{d}_p`, 1, 5, b))
table.insert(al, ac.Slider("Minimum (hours)", `planters_nectar_{d}_min`, 1, 24, 16))
end
table.insert(al, ac.Label"Priority 1 is more important")
return al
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
end a.bj=function()local ab=a.cache.bj if not ab then ab={c=aa()}a.cache.bj=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.u()
local ad = a.bg()
local ae = a.s().IsBeesmas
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
ab.Switch("Auto Beesmas Feast", "beesmas_feast", false, { ShowIf = { Id = ae } }),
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
ab.Switch("Auto Winter Memory Match", "memorymatch_winter", false, { ShowIf = { Id = ae } }),
ab.Button("Configure Item Blacklist", "memorymatch_bl_open"),
}),
ab.Folder("Gummy Beacon", {
ab.Switch("Auto Gummy Beacon", "gummy_beacon", false),
ab.Switch("Auto Activate", "gummy_beacon_activate", false),
ab.Dropdown("Allowed Fields", "gummy_beacon_fields_bl", nil, {}, {
Field = true,
Multiple = true,
Blacklist = true,
Values = ac.List,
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
{ Field = true, Multiple = true, Blacklist = true, Values = ac.List }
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
ab.Slider("Minimum Field Boost To Farm", "boosters_min", 1, 4, 1),
ab.Slider("Wanted Field Boost", "boosters_wanted", 1, 4, 1),
ab.Slider("Min Time Left To Roll Dice", "boosters_dice_time", 0, 120, 90),
}, { Enabled = true }),
ab.Folder("Wind Shrine", {
ab.Switch("Auto Wind Shrine", "windshrine", false),
ab.Switch("Farm Winds", "winds_farm", false),
ab.Dropdown("Allowed Fields", "winds_fields_bl", nil, {}, {
Field = true,
Multiple = true,
Blacklist = true,
Values = ac.List,
}),
ab.TextBox("Item Name", "windshrine_item", "Gumdrops", { Width = 200 }),
ab.TextBox("Amount", "windshrine_amount", 1, { Width = 200, Number = true }),
ab.Button("Check Favour", "windshrine_check_favour"),
}, { Right = true, Enabled_D = true }),
}),
ab.NavBar("Items", {
ab.Folder("Stickers", {
ab.Switch("Auto Sticker Stacker", "stacker", false),
ab.Switch("Use Tickets If No Sticker", "stacker_tickets", true, {
Indent = true,
ShowIf = { Id = "stacker" },
}),
ab.Button("Configure Stickers", "sticker_stacker_open"),
ab.Switch("Auto Discard Stickers", "stacker_discard", false, {
Confirm = "Permanently discard unplaced stickers selected in Configure Stickers (Discard)?",
}),
ab.Button("Configure Stickers (Discard)", "sticker_discard_open"),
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
}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "printer" } }),
}, { Enabled = true }),
ab.Folder("Dapper Bear Shop", {
ab.Switch("Auto Buy Beequips", "dapper", false),
ab.Slider("Allowed Slots", "dapper_slots", 1, 5, 5),
ab.Button("Beequips To Buy", "bqs_buy_open"),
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
ab.Dropdown("Nectars", "condenser_nectars", ad, nil, { Multiple = true }),
}, { Right = true, Enabled_D = true }),
}),
})
end a.bk=function()local ab=a.cache.bk if not ab then ab={c=aa()}a.cache.bk=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.u()
return ab.Tab("RBC", "rbxassetid://113324128574355", {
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
ab.Switch("Auto Sticker Stacker", "rbc_stacker", false),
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
ab.Button("Configure Amulet (Cog)", "amulet_cog_open"),
}, { Right = true }),
})
end a.bl=function()local ab=a.cache.bl if not ab then ab={c=aa()}a.cache.bl=ab end return ab.c end end do local function aa()
local ab = a.aG()
return ab.Tab("Webhook", "rbxassetid://10723426722", {
ab.Folder("Webhook", {
ab.Switch("Enable Webhook", "webhook", false),
ab.TextBox("Webhook URL", "webhook_url", ""),
ab.Slider("Webhook Interval (minutes)", "webhook_interval", 1, 60, 5),
ab.Button("Send Test", "webhook_test"),
}, { Enabled = true }),
ab.Folder("Webhook Settings", {
ab.Switch("Send Balloon Pollen", "webhook_balloon", true),
ab.Switch("Send Nectars", "webhook_nectars", true),
ab.Switch("Send Planters", "webhook_planters", true),
ab.Switch("Send Items", "webhook_items", true),
ab.Switch("Send Console", "webhook_console", false),
ab.Switch("Send Quest Done", "webhook_quest_done", false),
ab.Switch("Send Stickers", "webhook_stickers", false),
ab.Switch("Send Beequips", "webhook_beequips", false),
ab.Switch("Send Digital Bee Drives", "webhook_drives", true),
ab.Switch("Send Stump Snail Health", "webhook_snail", true),
ab.Switch("Only While Fighting", "webhook_snail_fighting", false, {
Indent = true,
ShowIf = { Id = "webhook_snail" },
}),
ab.Switch("Send Commando Chick Health", "webhook_commando", true),
ab.Switch("Only While Fighting", "webhook_commando_fighting", false, {
Indent = true,
ShowIf = { Id = "webhook_commando" },
}),
ab.Switch("Send Dapper Bear Shop", "webhook_dappershop", true),
ab.Switch("Send Disconnect", "webhook_disconnect", false),
ab.TextBox("Disconnect Ping ID", "webhook_disconnect_id", "", {
Indent = true,
ShowIf = { Id = "webhook_disconnect" },
}),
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
end a.bm=function()local ab=a.cache.bm if not ab then ab={c=aa()}a.cache.bm=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.am()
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
ab.Switch("Enable Websocket", "enable_websocket", false, {
Confirm = "This will disable graphs and live field updates when following other atlas players.",
ConfirmOn = "Disable",
}),
ab.Button("Open Changelogs", "changelogs_open"),
}, { Enabled_D = true }),
ab.Folder("Auto Rejoin", {
ab.Switch("Auto Rejoin", "auto_rejoin", false),
ab.Switch("Public Server Fallback", "auto_rejoin_public_fallback", true, {
Tooltip = "Join a public server if the private server is unavailable or the original server cannot be rejoined.",
}),
ab.TextBox("Private Server Link", "private_server_link", ""),
ab.Button("Join Private Server", "private_server_join"),
}, { Enabled_D = true }),
ab.Folder("User Interface", {
ab.Switch("Slider Text Boxes", "slider_text_boxes", false),
ab.Switch("Mobile Toggle Button", "mobile_toggle", ae),
ab.Switch("Start Minimized", "start_minimized", false, { Indent = true, ShowIf = { Id = "mobile_toggle" } }),
ab.TextBox("Window Title", "window_title", ""),
ab.TextBox("Window Background (image ID)", "window_background", ""),
ab.Slider("Window Scale (%)", "window_scale", 50, 200, 100),
ab.ColorPicker("Configure Color", "color", `#{ac.OriginalColor:ToHex()}`),
}, { Enabled_D = true }),
ab.Folder("Anti Lag", {
ab.Switch("Hide Tokens", "hide_tokens", false),
ab.Switch("Only Hide Honey Tokens", "hide_honey_tokens", false, {
Indent = true,
ShowIf = { Id = "hide_tokens" },
}),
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
"Triangulate",
}, nil, { Multiple = true, Blacklist = true, Width = 250 }),
ab.Switch("Hide Duped Tokens", "hide_duped_tokens", false),
ab.Switch("Hide Blooms", "hide_blooms", false),
ab.Switch("Hide Marks", "hide_marks", false),
ab.Switch("Destroy Bees", "hide_bees", false),
ab.Switch("Destroy Flowers", "hide_flowers", false),
ab.Switch("Destroy Balloons", "hide_balloons", false),
ab.Switch("Destroy Textures", "hide_textures", false, {
Confirm = "Turn this off and rejoin to restore textures. Press again within 4 seconds to confirm.",
ConfirmOn = "Enable",
}),
ab.Switch("Destroy Decorations", "hide_decorations", false, {
Confirm = "Turn this off and rejoin to restore decorations. Press again within 4 seconds to confirm.",
ConfirmOn = "Enable",
}),
ab.Switch("Hide Other Players", "hide_other_players", false),
ab.Switch("Hide BSS UI", "hide_bss_ui", false),
ab.Switch("Anti Lag", "hide_main", false),
}, { Right = true, Enabled_D = true }),
})
end a.bn=function()local ab=a.cache.bn if not ab then ab={c=aa()}a.cache.bn=ab end return ab.c end end do local function aa()local ab = a.aG()
local ac = a.i()
local ad = a.ar()
local ae = a.au()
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
ab.Label"Not saved/imported:",
ab.Label"- Webhook URL, Dashboard API key",
ab.Label"- Sticker discard and bq discard",
ab.Button("Export config to clipboard", "config_export"),
ab.Label"This will replace your loaded config",
ab.TextBox("Import config", "config_import", nil, { Clear = true }),
}, { Right = true, Enabled_D = true }),
})
end a.bo=function()local ab=a.cache.bo if not ab then ab={c=aa()}a.cache.bo=ab end return ab.c end end do local function aa()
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
local al = (ak.Start or 0) + (ak.Dur or 0) - ae
if al > 0 then
af[ai] = { Stacks = ak.Combo or ak.Value or 1, Left = al }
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
local al = if ak[ah] then ak[ah].Stacks else 0
local b
local c = math.max(al, ag - 1)
local d = 0
for e, f in ak do
local g = f.Left >= ab or e == ai
if e == ah or not g or not aj(e) then
continue
end
if f.Stacks > c or b and f.Stacks == c and f.Left > d then
b = e
c = f.Stacks
d = f.Left
end
end
return b
end
local function ae(af, ag, ah)
local ai = ac(af, ag)
local aj
local ak = 0
for al, b in ah do
local c = ai[b]
if c and c.Left >= ab and c.Stacks > ak then
aj = b
ak = c.Stacks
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
local al = ac(ai, aj)[ak]
return al ~= nil and al.Stacks >= ag and al.Left >= 20
end
local ai = 300
local function aj(ak, al, b, c)
local d = if b then ac(ak, al)[b] else nil
if not d or d.Left < 20 then
return false
end
return not c or c > d.Left + ai
end
local ak = 6
local al = 1.002
local function b()
local c, d, e = 0, 0, -math.huge
return function(f, g, h)
local i = h - e >= ak
e = h
if i or f > c * al or f < g then
d = h
c = f
end
c = math.min(c, f)
return h - d >= ak
end
end
local c = 600
local d = 0.1
local function e(f, g, h)
return f > g * d and h < c
end
local function f(g)
local h = {}
for i, j in g do
for k, l in j.Mods do
table.insert(h, `{i}{l.Combo}@{l.Start}`)
end
end
table.sort(h)
return table.concat(h, ";")
end
return {
Strongest = ae,
Signature = f,
WaitForConvert = e,
BagWatch = b,
DelayConvert = aj,
FromTiles = af,
Hold = ah,
Running = ac,
Pick = ad,
}
end a.bp=function()local ab=a.cache.bp if not ab then ab={c=aa()}a.cache.bp=ab end return ab.c end end do local function aa()
local ab = a.k().State
local ac = a.T()
local ad = a.i()
local ae = a.u()
local af = a.bp()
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
local al = workspace:GetServerTimeNow()
local b = ac.GetBuffInfo"Balloon Blessing"
return af.DelayConvert(ag(), al, ad.FieldName, if b then 3600 - (al - b) else nil)
end
local function al()
if not ab.boosters_enabled or not ab.boosters_first then
return nil
end
local b = ah() or ab.field
return if af.Hold(ag(), workspace:GetServerTimeNow(), b) then b else nil
end
local function b()
return af.Signature(ag())
end
return {
BagWatch = af.BagWatch,
WaitForConvert = af.WaitForConvert,
Signature = b,
HoldField = al,
DelayConvert = ak,
FarmField = ah,
Strongest = aj,
Running = ai,
}
end a.bq=function()local ab=a.cache.bq if not ab then ab={c=aa()}a.cache.bq=ab end return ab.c end end do local function aa()a.g()
local function ac(ad)
for ae, af in ad do
if string.find(af, "Spend 1 Robo Pass", 1, true) or string.find(af, "Start Round", 1, true) then
return ae
end
end
return nil
end
local ad = 6
local ae = 3
local af= {
Options = {},
PhaseAt = 0,
Retries = 0,
StartedAt = 0,
Attempts = 0,
}
local function ag()
af.Phase = nil
af.Options = {}
af.MaxRerolls = nil
af.Sent = nil
af.Retries = 0
af.Starting = nil
end
local function ah()
ag()
af.Attempts = 0
af.StartedAt = 0
af.Bought = nil
af.RoundStartedAt = nil
end
local function ai(aj, ak, al, b)
ag()
af.Phase = aj
af.Options = if type(ak) == "table" then ak else {}
af.MaxRerolls = al
af.PhaseAt = b
af.Attempts = 0
if aj == "quest" then
af.Bought = nil
af.RoundStartedAt = nil
end
end
local function aj(ak)
local al = af.Phase
if al then
af.Sent = {
Phase = al,
Options = af.Options,
MaxRerolls = af.MaxRerolls,
At = ak,
}
af.Phase = nil
end
end
local function ak(al)
local b = af.Sent
if not b or af.Phase or al - b.At < ad or af.Retries >= ae then
return false
end
af.Phase = b.Phase
af.Options = b.Options
af.MaxRerolls = b.MaxRerolls
af.PhaseAt = al
af.Sent = nil
af.Retries += 1
return true
end
local function al(b)
local c = b.RoboChallenges
return if c then c.ActiveChallenge else nil
end
local function b(c)
local d = c.RoundState
return d ~= nil and d ~= false and d ~= "Complete" and d ~= "Lost"
end
local function c(d, e)
return if d.RoundState == "Complete" and not e then d.Round else d.Round - 1
end
local function d(e)
return if e == "Blue" or e == "Red" then e else "White"
end
local function e(f, g)
for h, i in f.Tasks do
if i.Color then
return d(i.Color)
end
local j = i.Zone
local k = if j then g(j) else nil
if k then
return k
end
end
return nil
end
local function f(g)
for h, i in g.Tasks do
if i.Type == "Convert Pollen" then
return true
end
end
return false
end
local g = 5
local h, i = 15, 250
local j = 4
local k = 3
local function l(
m,
n,
o,
p,
q,
r
)
local s = n.rbc_highest_cog and o <= n.rbc_cog_max_round
local t = n.rbc_preset
local u
local v = -math.huge
for w, x in m do
if type(x) ~= "table" or type(x.Tasks) ~= "table" then
continue
end
local y = x
local z = y.Reward or 0
if r then
local A = r(y)
z -= A / (if s then h * 2 else h)
if A > i then
z -= 1000 + A
end
elseif not s and e(y, q) == t then
z += 1000
end
local A= {}
local B = 0
for C, D in y.Tasks do
local E = D.Zone
if E then
if not p(E) then
z -= 100000
end
if r then
continue
end
if not A[E] then
A[E] = true
B += 1
end
elseif D.MonsterType then
z -= k
end
end
z -= if r then 0 else math.max(B - 1, 0) * j
if not (s and n.rbc_cog_convert) and f(y) then
z -= 10000
end
if z > v then
u = w
v = z
end
end
return u
end
local function m(
n,
o,
p,
q,
r
)
if
not o.rbc_reroll_quests
or p.Round < o.rbc_reroll_quests_min
or not q
or (p.QuestRerolls or 0) >= q
then
return false
end
for s, t in n do
if
type(t) == "table"
and type(t.Tasks) == "table"
and e(t, r) == o.rbc_preset
and not f(t)
then
return false
end
end
return #n > 0
end
local function n(o, p)
local q = 4 + 8 * (p - 1) / 24
return math.floor(q + q * 0.5 * o + 0.5)
end
local o = 300
local p = 10000
local function q(
r,
s,
t,
u,
v
)
local w
local x = -math.huge
for y, z in r do
if type(z) ~= "table" then
continue
end
local A, B = t(z)
if not A then
continue
elseif A.Type == "Digital" then
return y, true
end
local C = d(B)
local D = (A.Lvl or 0)
+ (if C == s then 1000 elseif C == "White" then 500 else 0)
+ (if u then u(z) * o else 0)
+ (if v then (v(A.Type) - g) * p else 0)
if D > x then
w = y
x = D
end
end
return w, false
end
local function r(s, t)
for u, v in s.ActiveUpgrades or {} do
if v[1] == t then
return v[2]
end
end
return 0
end
local s = 25
local t= { Red = true, Blue = true, White = true }
local u= {
["Bee Gather"] = 0.2,
["Bee Ability"] = 0.25,
Tool = 0.15,
Bomb = 0.1,
}
local v= { Red = "Flame", Blue = "Bubble" }
local w = 0.35
local x = 0.05
local y = 0.25
local z = 0.15
local A= { Red = 0.6, Blue = 0.35, White = 0.35 }
local B = 0.002
local function C(D, E, F)
local G, H = D.MinValue or D.Value, D.MaxValue
if G and H and F > 1 then
return G + (H - G) / (F - 1) * (E - 1)
end
return G
end
local function D(E, F, G)
local H = C(E, F + 1, G)
if not H then
return 0
end
local I = if F > 0 then C(E, F, G) else nil
if E.Op == "Mul" then
return H / math.max(I or 1, 0.01) - 1
end
return H - (I or 0)
end
local function E(F, G, H)
local I = F.Params
if not I then
return 1
end
local J = I.Tag
local K = I.Color or if J and t[J] then J else nil
if K then
return if K == G then 1 else 0
elseif I.Zone then
return H(I.Zone)
elseif J then
return if J == v[G] then w else u[J] or x
end
return 1
end
local function F(
G,
H,
I,
J,
K
)
local L, M = G.MaxStacks or 1, A[I] or 0
local N = 1
for O, P in G.BuffMods or {} do
local Q = D(P, H, L)
if P.Type == "PollenBonus" then
N *= 1 + Q * E(P, I, K)
elseif P.Type == "ContainerSpaceMultiplier" then
N *= 1 + math.min(Q * E(P, I, K) * y, z)
elseif P.Type == "CriticalPower" or P.Type == "CriticalChance" and P.Op ~= "Mul" then
N *= 1 + Q * M * 0.5
elseif P.Type == "CriticalChance" then
N *= 1 + Q * M
elseif P.Type == "CogsPerRound" then
N *= 1 + Q * B * math.max(s - J, 0)
end
end
return N - 1
end
local function G(
H,
I,
J,
K,
L,
M,
N
)
local O
local P = 0
for Q, R in H do
if type(R) ~= "table" then
continue
end
local S, T = R[1], R[2]
local U = L[S]
if not U or type(T) ~= "number" or T > J then
continue
end
local V = r(I, S)
if V >= (U.MaxStacks or math.huge) then
continue
end
local W = if K.rbc_upgrades then M(S) else g
if W <= 0 then
continue
end
local X = 0
if K.rbc_homepage and S == "Homepage" and V < K.rbc_homepage_min then
X = 1000
end
if K.rbc_cog_upgrades then
for Y, Z in U.BuffMods or {} do
local _ = Z.Value or Z.MinValue or 0
if (Z.Type == "CogsPerRound" or Z.Type == "RBCMonetize") and _ > 0 then
X = math.max(X, 100 + _)
end
end
end
if K.rbc_upgrades then
local Y = F(U, V, K.rbc_preset, I.Round, N)
X = math.max(X, Y * 10 / math.max(T, 1))
if W > g then
X = math.max(X, 0) + (W - g) * 10000
elseif W < g then
X *= 0.001 * W
end
end
if X > P then
O = Q
P = X
end
end
return O, P
end
local H = 10
local function I(
J,
K,
L,
M,
N,
O,
P
)
if K.Round >= s then
return nil
end
local Q = {}
for R, S in J do
local T = if type(S) == "table" then S[2] else nil
Q[R] = if type(T) == "number" and T > L then S else "None"
end
local R = G(Q, K, L + H, M, N, O, P)
return if R and not J[R][3] then R else nil
end
local J = 4
local K = 2
local L = 1
local function M(
N,
O,
P,
Q
)
local R= {}
local S= {}
local function T(U)
if U and Q.available(U) and not table.find(S, U) then
table.insert(S, U)
end
end
for U, V in N.Tasks do
local W = O[U]
if W and W[1] >= 1 then
continue
end
table.insert(R, V)
T(V.Zone)
if V.Color and not V.Zone then
T(Q.best(d(V.Color)))
end
if V.MonsterType then
T(Q.monster(V.MonsterType))
end
end
local U
local V = 0
for W, X in S do
local Y = 0
for Z, _ in R do
if _.Zone then
Y += if _.Zone == X then J else 0
elseif _.Color then
Y += if Q.color(X) == d(_.Color) then K else 0
elseif _.MonsterType and Q.monster(_.MonsterType) == X then
Y += L
end
end
if Y > V or Y == V and Y > 0 and X == Q.current then
U = X
V = Y
end
end
return U or S[1] or Q.best(P)
end
local function N(O, P)
for Q in O.Tasks do
local R = P[Q]
if not R or R[1] < 1 then
return false
end
end
return #O.Tasks > 0
end
local function O(P, Q)
local R = 0
local S = 0
local T = true
for U, V in P.Tasks do
local W = Q[U]
local X = if W then W[1] else 0
if X < 1 then
local Y = (V.Amount or 0) * (1 - X)
if V.Type == "Convert Pollen" then
R += Y
elseif V.Type == "Make Honey" then
S += Y
else
T = false
end
end
end
return R, S, T
end
local P= {
Blue = { Tag = "RBBDrive", Item = "BlueDrive", Honey = 250000, Cogs = 50 },
Red = { Tag = "RBRDrive", Item = "RedDrive", Honey = 250000, Cogs = 50 },
White = { Tag = "RBWDrive", Item = "WhiteDrive", Honey = 250000, Cogs = 50 },
Glitched = { Tag = "RBGDrive", Item = "GlitchedDrive", Honey = 1000000, Cogs = 100 },
}
local function Q(R, S, T)
local U = P[R]
local V = S.Eggs
if not U or (V[U.Item] or 0) > 0 or (V.Cog or 0) < U.Cogs then
return false
end
local W = if S.Totals then (S.Totals ).Bundles else nil
local X = (if W then W[U.Tag] or 0 else 0) + 1
if T < U.Honey * X * X then
return false
end
if R == "Glitched" then
return (V.RedDrive or 0) >= 5 and (V.WhiteDrive or 0) >= 5 and (V.BlueDrive or 0) >= 5
end
return true
end
return {
State = af,
StartOption = ac,
Reset = ah,
ClearMenu = ag,
SetPhase = ai,
Answered = aj,
Recover = ak,
Active = al,
Running = b,
Completed = c,
NormalColor = d,
ChooseQuest = l,
ShouldRerollQuest = m,
RerollCost = n,
ChooseBee = q,
ChooseUpgrade = G,
ChooseLock = I,
UpgradeWorth = F,
AUTOMATIC = g,
ChooseField = M,
QuestDone = N,
ConvertLeft = O,
CanBuyDrive = Q,
}
end a.br=function()local ab=a.cache.br if not ab then ab={c=aa()}a.cache.br=ab end return ab.c end end do local function aa()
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
end a.bs=function()local ab=a.cache.bs if not ab then ab={c=aa()}a.cache.bs=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
.Context
return function(ad, ae, af)	local ag, ah, ai = ae.X, ae.Y, ae.Z
local aj = af.X - ag
local ak = af.Y - ah
local al = af.Z - ai
local b = aj * aj + ak * ak + al * al
for c, d in ad do
local e = if typeof(c) == "Vector3" then c else c.Position
local f = d * d
local g, h, i = e.X - ag, e.Y - ah, e.Z - ai
local j, k, l = g - aj, h - ak, i - al
if j * j + k * k + l * l < f then
return true
end
local m = f
local n = g * g + h * h + i * i
if n <= f then
local o = if ac.AvoidMobs and typeof(c) ~= "Vector3" then d - 5 else 0
m = o * o
if n <= m then
continue
end
end
local o = g * aj + h * ak + i * al
if o > 0 and o < b then
local p = o / b
local q = g - aj * p
local r = h - ak * p
local s = i - al * p
if q * q + r * r + s * s < m then
return true
end
end
end
return false
end
end a.bt=function()local ab=a.cache.bt if not ab then ab={c=aa()}a.cache.bt=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k().State
local ae = a.T()
local af = a.br()
local ag = a.E()
local ah = a.F()
local ai = a.L().Items
local aj = a.bs()
local ak = a.bt()
local function al()
if ad.precise then
return true
elseif not ad.rbc_precise then
return false
end
local b = af.Active(ae.Cache())
return b ~= nil and b.Round >= ad.rbc_precise_min
end
local function b()
local c, d = ae.GetBuffInfo"Precision"
return ag.NeedsPrecision(c, d, workspace:GetServerTimeNow(), ah.Gap())
end
local function c()
local d, e = ae.GetBuffInfo"Precision"
return ag.CanSpareForMark(d, e, workspace:GetServerTimeNow(), ah.Gap())
end
local function d(e, f)
local g = ac.Root.Position
local h = os.clock()
local i= {}
local j= {}
for k, l in ai.Precise do
if l.Touched or l.Field ~= f or ah.Confirm.Waiting(k, h) then
continue
end
local m = l.Position
local n = ai.PreciseGroup[k] or 0
j[n] = (j[n] or 0) + 1
if e.XFlame and not aj(m, e.Origin, e.Range) then
continue
end
table.insert(i, { ID = k, Group = n, X = m.X, Z = m.Z, Left = l.End - h })
end
if #i == 0 then
return nil, nil
end
local k = e.Avoid
local l = if k
then function(l, m, n, o)
return ak(k, Vector3.new(l, g.Y, m), Vector3.new(n, g.Y, o))
end
else nil
local m = ag.Route(g.X, g.Z, ac.Humanoid.WalkSpeed, i, j, l)
local n = m[1]
local o = if n then ai.Precise[n] else nil
return n, if o then o.Position else nil
end
return {
WantsPrecise = al,
NeedsPrecision = b,
CanSpareForMark = c,
NextTarget = d,
}
end a.bu=function()local ab=a.cache.bu if not ab then ab={c=aa()}a.cache.bu=ab end return ab.c end end do local function aa()
local ab= {
Easy = {
Drink = "Red Extract",
Extras = { "Glue", "Enzymes", "Oil" },
Dice = {},
Glitter = false,
Stacks = 1,
Saw = false,
},
Medium = {
Drink = "Purple Potion",
Extras = { "Enzymes", "Oil", "Tropical Drink" },
Dice = { "Smooth Dice", "Field Dice" },
Glitter = true,
Stacks = 2,
Saw = false,
Lower = "Easy",
},
Max = {
Drink = "Super Smoothie",
Extras = {},
Dice = { "Loaded Dice", "Smooth Dice" },
Glitter = true,
Stacks = 4,
Saw = true,
Lower = "Medium",
},
}
local ac= { "Easy", "Medium", "Max" }
local ad= {
["Red Extract"] = 600,
["Blue Extract"] = 600,
Glue = 600,
Enzymes = 600,
Oil = 600,
["Tropical Drink"] = 600,
["Purple Potion"] = 900,
["Super Smoothie"] = 1200,
["Marshmallow Bee"] = 1800,
}
local ae= {
["Red Extract"] = { "Purple Potion", "Super Smoothie" },
["Blue Extract"] = { "Purple Potion", "Super Smoothie" },
Glue = { "Purple Potion", "Super Smoothie" },
Enzymes = { "Super Smoothie" },
Oil = { "Super Smoothie" },
["Tropical Drink"] = { "Super Smoothie" },
["Purple Potion"] = { "Super Smoothie" },
}
local af= {
["Field Dice"] = { Fields = 1, Stacks = 1 },
["Smooth Dice"] = { Fields = 2, Stacks = 2 },
["Loaded Dice"] = { Fields = 3, Stacks = 3 },
}
local ag = 17
local ah= {
Red = {
Toy = "Red Field Booster",
Fields = { ["Mushroom Field"] = 3, ["Strawberry Field"] = 1, ["Rose Field"] = 1, ["Pepper Patch"] = 1 },
},
Blue = {
Toy = "Blue Field Booster",
Fields = { ["Blue Flower Field"] = 3, ["Bamboo Field"] = 1, ["Pine Tree Forest"] = 1, ["Stump Field"] = 1 },
},
White = {
Toy = "Field Booster",
Fields = {
["Sunflower Field"] = 3,
["Dandelion Field"] = 3,
["Clover Field"] = 2,
["Spider Field"] = 2,
["Pineapple Patch"] = 2,
["Pumpkin Patch"] = 2,
["Cactus Field"] = 1,
},
},
}
local ai = 905
local aj = 30
local ak = 90
local al = 3.5
local b = 8
local c = 3
local d = 0.4
local e = 10
local f = 45
local function g(h, i)
local j = ab[h].Drink
return if j == "Red Extract" and i then "Blue Extract" else j
end
local function h(i, j)
local k = ae[i]
if k then
for l, m in k do
if j(m) then
return true
end
end
end
return false
end
local function i(j)
local k = 0
for l in af do
k += j[l] or 0
end
return k
end
local function j(k, l)
return k.Glitter
and (l.Have.Glitter or 0) > 0
and (l.Since.Glitter or math.huge) >= ai
and (l.Failed.Glitter or 0) < c
and (l.Stacks < k.Stacks or l.StacksLeft < aj)
and l.Left >= ak
end
local function k(l, m, n)
if m.Stacks >= l.Stacks or m.Left < ak or i(m.Used) >= n.MostDice then
return nil
end
for o, p in l.Dice do
if n.DiceAllowed[p] and (m.Have[p] or 0) > 0 then
return p
end
end
return nil
end
local function l(m)
for n in af do
if (m.Since[n] or math.huge) < al then
return true
end
end
return false
end
local function m(n, o, p)
local q = ab[n]
return j(q, o) or k(q, o, p) ~= nil or l(o)
end
local function n(o, p, q)
local r = ab[o]
local function s(t)
local u = p.Since[t] or math.huge
return (p.Have[t] or 0) > 0 and u >= b and (p.Failed[t] or 0) < c
end
local function t(u)
return (p.Buffs[u] or 0) > 2
end
local function u(v)
return not t(v)
and not h(v, t)
and s(v)
and ((p.Used[v] or 0) == 0 or p.Left >= ad[v] * d)
end
if p.Left <= 0 then
return nil
end
if j(r, p) then
return if p.InField and s"Glitter"then "Glitter" else nil
elseif l(p) then
return nil
end
local v = k(r, p, q)
if v then
return v
end
local w = g(o, q.Blue)
if p.Stacks >= q.DrinkFrom then
if u(w) then
return w
end
end
for x, y in r.Extras do
if u(y) and not h(y, function(z)
return z == w and s(w)
end) then
return y
end
end
if q.Marshmallow and u"Marshmallow Bee"then
return "Marshmallow Bee"
end
if p.Star and p.InField then
if
r.Saw
and p.Saw
and (p.Have.Stinger or 0) > 0
and (p.Used.Stinger or 0) < q.MostStingers
and (p.Since.Stinger or math.huge) >= e
then
return "Stinger"
elseif
q.Beans
and (p.Have["Jelly Beans"] or 0) > 0
and (p.Since["Jelly Beans"] or math.huge) >= f
then
return "Jelly Beans"
end
end
return nil
end
local function o(p, q)
local r, s = 1, q - p
while s >= p * d do
r += 1
s -= p
end
return r
end
local function p(q, r, s, t)
local u = ab[q]
local v= {}
local function w(x, y)
local z = r[x] or 0
if z > 0 and y > 0 then
table.insert(v, { Item = x, Most = math.min(y, z), Have = z })
end
end
local x = g(q, s.Blue)
w(x, o(ad[x], s.Length))
for y, z in u.Extras do
w(z, o(ad[z], s.Length))
end
if u.Glitter then
w("Glitter", 1 + math.max(s.Length - 1, 0) // ai)
end
local y = s.MostDice
for z, A in u.Dice do
if s.DiceAllowed[A] then
local B = math.min(y, r[A] or 0)
w(A, B)
y -= B
end
end
if s.Marshmallow then
w("Marshmallow Bee", o(ad["Marshmallow Bee"], s.Length))
end
if u.Saw and t then
w("Stinger", s.MostStingers)
end
if s.Beans then
w("Jelly Beans", math.ceil(s.Length / f))
end
return v
end
local function q(r, s, t)
local u = g(r, t)
if (s[u] or 0) > 0 then
return nil, nil
end
local v = ab[r].Lower
while v and (s[g(v, t)] or 0) <= 0 do
v = ab[v].Lower
end
return u, v
end
local function r(s)
local t = 1
for u, v in s do
local w = af[u]
if w then
t *= (1 - w.Fields / ag) ^ v
end
end
return 1 - t
end
local function s(t)
for u, v in ah do
local w = v.Fields[t]
if w then
local x = 0
local y = {}
for z, A in v.Fields do
x += A
table.insert(y, z)
end
return v.Toy, w / x, y
end
end
return nil, 0, {}
end
local t = 0.2
local u, v, w, x = 240, 150, 240, 300
local function y(z, A, B, C)
if z == "Convert" then
return if A.Bag <= t or A.Since >= u then "Booster" else z
elseif z == "Booster" then
return if A.BoosterDone or A.Since >= v then "Prepare" else z
elseif z == "Prepare" then
if A.InField and A.Sprinklers and A.Ready then
return "Dice"
end
return if A.InField and A.Here >= C then "Dice" else z
elseif z == "Dice" then
return if not A.Rolling or A.Since >= w then "Boost" else z
elseif z == "Boost" then
return if A.Since >= B then "Finish" else z
end
return if not A.Star and A.Bag <= t or A.Since >= x then nil else z
end
return {
EMPTY = t,
Levels = ab,
Names = ac,
Dice = af,
Seconds = ad,
DrinkOf = g,
Next = n,
Rolling = m,
Preview = p,
Missing = q,
DiceChance = r,
BoosterOf = s,
NextPhase = y,
}
end a.bv=function()local ab=a.cache.bv if not ab then ab={c=aa()}a.cache.bv=ab end return ab.c end end do local function aa()
local ab = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N" }
local function ac(ad)
ad = math.round(ad)
if ad == 0 then
return "0"
end
local ae = math.abs(ad)
if ae < 1000 then
return tostring(ad)
end
local af = 1
local ag = 1000
while ae >= ag * 1000 do
af += 1
ag *= 1000
end
local ah = if ad < 0 then "-" else ""
local ai = math.floor(ae / (ag / 100)) / 100
return `{ah}{ai}{ab[af] or "?"}`
end
local function ad(ae)
return string.format("%02i:%02i:%02i", ae // 3600, (ae // 60) % 60, math.floor(ae) % 60)
end
return {
FormatNum = ac,
FormatTime = ad,
}
end a.bw=function()local ab=a.cache.bw if not ab then ab={c=aa()}a.cache.bw=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = ac.State
local ae = a.T()
local af = a.bq()
local ag = a.bu()
local ah = a.bv()
local ai = a.u()
local aj = a.n()
local ak = a.bw()
local al = a.b()
.LocalPlayer
local b = ak.FormatNum
local c = al.CoreStats
local d = { "Scorching Star Aura", "Pop Star Aura", "Gummy Star Aura" }
local e = 10
local f = 7
local g, h = 60, 20
local i= {
["Red Extract"] = "RedExtract",
["Blue Extract"] = "BlueExtract",
["Purple Potion"] = "PurplePotion",
["Super Smoothie"] = "SuperSmoothie",
Glue = "Glue",
Enzymes = "Enzymes",
Oil = "Oil",
["Tropical Drink"] = "TropicalDrink",
Glitter = "Glitter",
["Field Dice"] = "FieldDice",
["Smooth Dice"] = "SmoothDice",
["Loaded Dice"] = "LoadedDice",
Stinger = "Stinger",
["Jelly Beans"] = "JellyBeans",
["Marshmallow Bee"] = "MarshmallowBee",
}
local j
local k = "Micro-Converter"
local function l(m)
local n = (ac.Values )["boost_keep_" .. string.lower(i[m])]
return if type(n) == "number" then n else 0
end
local function m()
local n = ae.Cache().Eggs
local o = j
local p = {}
for q, r in i do
local s = n[r] or 0
if o then
s = math.min(s, o.Count[q] - (o.Sent[q] or 0))
end
p[q] = math.max(s - l(q), 0)
end
return p
end
local function n()
return {
Length = if j then j.Length else ad.boost_length * 60,
DiceAllowed = ad.boost_dice ,
MostDice = ad.boost_dice_most,
DrinkFrom = ad.boost_drink_from,
MostStingers = if ad.boost_stingers then ad.boost_stingers_most else 0,
Beans = ad.boost_beans,
Marshmallow = ad.boost_marshmallow,
Blue = ai.FieldColors[if j then j.Field else ad.field] == "Blue",
}
end
local function o()
local p = ae.Cache().Abilities
return p ~= nil and p["Star Saw"] ~= nil
end
local function p()
for q, r in d do
if ae.GetBuffInfo(r) then
return true
end
end
return false
end
local function q(r)
local s = ae.GetBuffTile(r)
if not s or not s.TimerStart then
return nil
end
local t = s.TimerDur or ah.Seconds[r] or 0
return math.max(s.TimerStart + t - workspace:GetServerTimeNow(), 0)
end
local function r(s)
local t = af.Running()[s]
if not t then
return 0, 0
end
return t.Stacks, t.Left
end
local s = 2
local function t(u)
local v = u.Level == "Easy"
local w = if v then u.Phase == "Convert" else u.Phase ~= "Boost" and u.Phase ~= "Finish"
if not ad.boost_follow or w then
return u.Field
end
local x, y, z =ah.BoosterOf(u.Field)
local A = {}
for B, C in z do
if ai.FieldNames[C] then
table.insert(A, C)
end
end
local B = af.Strongest(A)
if not B or B == u.Field then
return u.Field
elseif v then
return B
end
return if r(B) >= r(u.Field) + s then B else u.Field
end
local function u(v, w)
local y = t(v)
local z, A = r(y)
local B = {}
for C in ah.Seconds do
B[C] = q(C)
end
local C= {}
for D, E in v.Last do
C[D] = w - E
end
local D = ae.Cache().PlayerActiveTimes.Glitter
if D then
local E = math.max(workspace:GetServerTimeNow() - D, 0)
C.Glitter = math.min(C.Glitter or math.huge, E)
end
return {
Left = if v.Phase == "Boost" then v.Length - (w - v.PhaseAt) else v.Length,
Buffs = B,
Have = m(),
Stacks = z,
StacksLeft = A,
InField = ai.Find(ab.Root.Position) == y,
Since = C,
Used = v.Used,
Failed = v.Failed,
Star = p(),
Saw = o(),
}
end
local function v(w)
local y = ab.Console
if y then
y.Event("Boost", w)
end
end
local function w(y)
local z = {}
for A, B in y do
if B > 0 then
table.insert(z, `{B} {A}`)
end
end
table.sort(z)
return table.concat(z, ", ")
end
local function y(z)
return string.format("%d:%02d", z // 60, z % 60)
end
local z= {}
local function A(B)
local C = z[#z]
if C and B - C.At < g then
return
end
table.insert(z, { At = B, Honey = c.Honey.Value })
if #z > h then
table.remove(z, 1)
end
end
local function B(C)
local D = z[1]
if not D or C - D.At < 300 then
return 0
end
return math.max(c.Honey.Value - D.Honey, 0) / (C - D.At) * 3600
end
local function C(D)
local E = j
if not E then
return
end
j = nil
local F = ab.BoostMicros or 0
if F > 0 then
E.Used[k] = F
end
ab.Boosting, ab.ConvertNow, ab.BoostMicros = nil, nil, nil
table.clear(z)
aj.Cancel("boost_mode", false, ab.Task1, "Cancelled", true)
local G = math.max(os.clock() - E.StartedAt, 1)
local H = math.max(c.Honey.Value - E.Honey, 0)
local I = `{b(H)} honey in {y(G)}, {b(H / G * 3600)} per hour`
if E.Before > 0 then
I ..= ` (before: {b(E.Before)})`
end
if E.BoostSeconds > 0 then
I ..= string.format(". Field boost x%.1f on average", E.StackSeconds / E.BoostSeconds)
end
local J = w(E.Used)
I ..= if J ~= "" then `. Used {J}` else ". Used nothing"
local K = if D then `Boost stopped, {D}` else `{E.Level} boost is over`
v(`{K}: {I}`)
local L = ab.Notify
if L then
L(K, I, { Type = if D then "info" else "success", Duration = 20 })
end
end
local function D(E)
local F = ad.field
if j then
return "A boost is running already"
elseif type(F) ~= "string" or not ai.FieldNames[F] then
return "Choose a field you can enter first, on the Farming tab"
elseif ae.StatTools.CheckIfRoboBearChallengeIsActive(ae.Cache()) then
return "Finish the Robo Bear Challenge first"
elseif ae.GetBuffInfo"Ant Challenge"then
return "Finish the Ant Challenge first"
end
local G, H = ah.Missing(E, m(), n().Blue)
if G then
local I = l(G)
return `You have no {G} to use{if I > 0 then ` (you keep {I})` else ""}. `
.. (if H then `{H} works, choose it and start again` else "No level can start")
end
return nil
end
local function E(F)
local G = D(F)
if G then
return false, G
end
local H = os.clock()
local I = ae.Cache().Eggs
local J = {}
for K, L in i do
J[K] = I[L] or 0
end
j = {
Level = F,
Field = ad.field,
Length = ad.boost_length * 60,
Phase = "Convert",
PhaseAt = H,
StartedAt = H,
Honey = c.Honey.Value,
Before = B(H),
Count = J,
Sent = {},
Used = {},
Failed = {},
Last = {},
Pending = {},
BoosterDone = false,
StackSeconds = 0,
BoostSeconds = 0,
LookedAt = H,
}
ab.Boosting, ab.ConvertNow, ab.BoostMicros = F, true, 0
ac.Set("autofarm", true)
aj.Cancel("boost_mode", true, ab.Task1, "Cancelled", true)
v(`{F} boost started in {ad.field}, {ad.boost_length} minutes`)
return true, `{F} boost in {ad.field}. First the bag gets emptied`
end
local function F(G, H, I, J)
G.Sent[H] = (G.Sent[H] or 0) + 1
G.Used[H] = (G.Used[H] or 0) + 1
G.Last[H] = J
if ah.Seconds[H] or H == "Glitter" then
G.Pending[H] = { At = J, Stacks = I.Stacks, Left = I.StacksLeft }
end
ae.Event.PlayerActivesCommand{ Name = H }
v(`Using {H}, {math.max((I.Have[H] or 0) - 1, 0)} left to use`)
end
local function G(H, I, J)
for K, L in H.Pending do
if not L then
continue
end
local M = if K == "Glitter"
then I.Stacks > L.Stacks or I.StacksLeft > L.Left + 1
else I.Buffs[K] ~= nil
if M then
H.Pending[K] = nil
H.Failed[K] = 0
elseif J - L.At >= f then
H.Pending[K] = nil
H.Failed[K] = (H.Failed[K] or 0) + 1
H.Used[K] -= 1
H.Last[K] = nil
v(`{K} did not work, try {H.Failed[K]} of 3`)
end
end
end
local function H()
if not ad.boost_precision or not ag.WantsPrecise() then
return true
end
local I, J =ae.GetBuffInfo"Precision"
return (J or 0) >= e
end
local function I()
local J = os.clock()
local K = j
if not K then
A(J)
return
elseif not ad.autofarm then
C"farming was turned off"
return
end
local L = u(K, J)
G(K, L, J)
local M = math.min(J - K.LookedAt, 5)
K.LookedAt = J
if K.Phase == "Boost" then
K.BoostSeconds += M
K.StackSeconds += M * L.Stacks
end
if K.Phase == "Prepare" and L.InField then
K.CameAt = K.CameAt or J
end
local N = n()
local O = math.max(c.Capacity.Value, 1)
local P = ah.NextPhase(K.Phase, {
Since = J - K.PhaseAt,
Bag = c.Pollen.Value / O,
BoosterDone = K.BoosterDone,
InField = L.InField,
Here = if K.CameAt then J - K.CameAt else 0,
Sprinklers = ab.SprinklersField == ab.FieldName,
Ready = H(),
Rolling = ah.Rolling(K.Level, L, N),
Star = L.Star,
}, K.Length, ad.boost_prepare)
if not P then
C()
return
elseif P ~= K.Phase then
K.Phase, K.PhaseAt = P, J
ab.ConvertNow = if P == "Finish" then true else nil
local Q = ab.Task1
if Q and Q.Name == "boost_mode" and P ~= "Boost" and P ~= "Dice" then
ab.Context.Cancelled = true
end
if P == "Boost" then
v(`The field is ready with x{L.Stacks}, the boost starts now`)
end
return
end
if K.Phase == "Dice" or K.Phase == "Boost" then
local Q = ah.Next(K.Level, L, N)
if Q and (K.Phase == "Boost" or Q == "Glitter" or ah.Dice[Q]) then
F(K, Q, L, J)
end
end
end
local function J()
C"you pressed Stop"
end
local K= {
Convert = "emptying the bag",
Booster = "going to the field booster",
Prepare = "getting the field ready",
Dice = "boosting the field",
Finish = "converting the last bag",
}
local function L()
local M = j
if not M then
return ""
elseif M.Phase == "Boost" then
local N = math.max(M.Length - (os.clock() - M.PhaseAt), 0)
return `{y(N)} left`
elseif M.Phase == "Prepare" and M.CameAt and not H() then
local N, O =ae.GetBuffInfo"Precision"
local P = math.max(ad.boost_prepare - (os.clock() - M.CameAt), 0)
return `waiting for Precision x{e}, it has x{O or 0}, {y(P)} at most`
end
return K[M.Phase]
end
local function M(N)
local O = D(N)
if O then
return O
end
local P = n()
local Q = {}
for R, S in ah.Preview(N, m(), P, o()) do
table.insert(Q, `{S.Most} of {S.Have} {S.Item}`)
end
if ad.convert_instant and ad.convert_allowed_instants["Micro Converter"] then
local R = ae.Cache().Eggs[k] or 0
local S = math.min(ad.boost_micros_most, R - ad.convert_micro_keep)
if S > 0 then
table.insert(Q, `{S} of {R} {k}`)
end
end
return `{ad.boost_length} minutes in {ad.field}. Uses at most {table.concat(Q, ", ")}. Press again to start`
end
local function N(O)
local P = j
if P then
local Q, R = r(t(P))
local S = w(P.Used)
return {
`{P.Level}: {L()}`,
if Q > 0 then `Field boost x{Q}, {y(R)} left` else "No field boost now",
if S ~= "" then `Used {S}` else "Nothing used yet",
"",
}
end
local Q = D(O)
local R = n()
local S = ah.DrinkOf(O, R.Blue)
local T = m()
local U, V = {}, {}
for W, X in ah.Preview(O, T, R, o()) do
if ah.Dice[X.Item] then
V[X.Item] = X.Most
elseif X.Item ~= S then
table.insert(U, `{X.Most} {X.Item}`)
end
end
local W = ah.Levels[O]
local X, Y = ah.BoosterOf(ad.field)
local Z = "Field: no dice for this level"
if next(V) then
Z = `Field: {w(V)}, about {math.floor(ah.DiceChance(V) * 100 + 0.5)}% to hit`
elseif #W.Dice > 0 then
Z = "Field: no dice to use"
end
return {
if (T[S] or 0) > 0 then `Drink: {S}, {T[S]} to use` else Q or "",
if #U > 0 then `Also: {table.concat(U, ", ")}` else "Also: nothing",
Z,
if X and ad.boost_booster then `{X}: {math.floor(Y * 100 + 0.5)}% for your field` else "",
}
end
return {
Items = i,
Start = E,
Stop = J,
Step = I,
Question = M,
Describe = L,
Lines = N,
Current = function()
return j
end,
FieldOf = t,
}
end a.bx=function()local ab=a.cache.bx if not ab then ab={c=aa()}a.cache.bx=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.k()
return ab.Tab("Home", "", {
ab.Folder("Boost", {
ab.Dropdown("Level", "boost_level", { "Easy", "Medium", "Max" }, "Easy", { Width = 200 }),
ab.Button("Start Boost", "boost_start", {
Confirm = function()
return a.bx().Question(ac.State.boost_level)
end,
}),
ab.Button("Stop Boost", "boost_stop"),
ab.Label("Reading your items...", "boost_line1", { Wrap = true }),
ab.Label("", "boost_line2", { Wrap = true }),
ab.Label("", "boost_line3", { Wrap = true }),
ab.Label("", "boost_line4", { Wrap = true }),
ab.Label"Settings and limits: Toys > Boost Mode",
}, { Enabled = true }),
ab.Folder("Now", {
ab.Label("Now: nothing", "home_status", { Wrap = true }),
ab.Label("", "home_config", { Wrap = true }),
ab.Label("", "home_errands", { Wrap = true }),
ab.Label("Reading your hive...", "home_tip", { Wrap = true }),
ab.Label("", "home_combo", { Wrap = true }),
}, { Right = true, Enabled = true }),
ab.Folder("Farming Check", {
ab.Label("Measures while you farm...", "check_line1", { Wrap = true }),
ab.Label("", "check_line2", { Wrap = true }),
ab.Label("", "check_line3", { Wrap = true }),
ab.Button("What Can Be Better", "check_read"),
ab.Button("Copy Farming Check", "check_copy"),
ab.Button("Measure Again", "check_reset"),
}, { Right = true, Enabled = true }),
})
end a.by=function()local ab=a.cache.by if not ab then ab={c=aa()}a.cache.by=ab end return ab.c end end do local function aa()
local ab = a.aG()
return ab.Tab("Farming", "", {
ab.NavBar("Features", {
ab.Folder("Stay In The Field", {
ab.Label"Farms your field, then does what is ready:",
ab.Label"Toys, mobs, planters and quests in one trip",
ab.Slider("Stay For (minutes)", "errands_stay", 0, 60, 15),
ab.Slider("Then Quest Fields For (min)", "errands_quests", 0, 60, 5),
ab.Label"0 minutes: go as soon as something is ready",
ab.Label("", "errands_line"),
ab.Button("Start A Trip Now", "errands_go"),
}, { Enabled = true }),
}),
ab.NavBar("Convert", {
ab.Folder("Convert Settings", {
ab.Switch("Convert After Field Boost", "convert_after_boost", false, {
Tooltip = "Waits with converting while your field has a strong boost",
}),
ab.Slider("Keep Micro-Converters", "convert_micro_keep", 0, 15, 2, {
Indent = true,
ShowIf = { Id = "convert_instant" },
}),
ab.Switch("Micro-Converters Only In Boost Mode", "convert_micro_boost", false, {
Indent = true,
ShowIf = { Id = "convert_instant" },
Tooltip = "The rest of the time the hive converts. Toys > Boost Mode has the most per boost",
}),
ab.Switch("Ticket Converters Only In Boost Mode", "convert_ticket_boost", false, {
Indent = true,
ShowIf = { Id = "convert_instant" },
}),
ab.Slider("Keep Tickets For Other Things", "convert_ticket_keep", 0, 5000, 100, {
Indent = true,
ShowIf = { Id = "convert_instant" },
}),
}),
}),
})
end a.bz=function()local ab=a.cache.bz if not ab then ab={c=aa()}a.cache.bz=ab end return ab.c end end do local function aa()
local ab = a.j().Game
return function(ac)
if not ac or not ac:IsA"ModuleScript"then
return nil, nil
end
local ad, ae = pcall(require , ac)
if not ad then
return nil, nil
elseif type(ae) ~= "table" then
return ae, ae
end
local af= (setmetatable({}, { __mode = "k" }) )
local ag= {}
return setmetatable(
ag,
{
__index = function(ah, ai)
local aj = (ae )[ai]
if type(aj) ~= "function" then
return aj
end
if not af[aj] then
local ak = ab(aj)
af[aj] = function(al, ...)
if rawequal(al, ag) then
return ak(ae, ...)
end
return ak(al, ...)
end
end
return af[aj]
end,
__iter = function()
return next, ae
end,
__len = function()
return #(ae )
end,
}
),
ae
end
end a.bA=function()local ab=a.cache.bA if not ab then ab={c=aa()}a.cache.bA=ab end return ab.c end end do local function aa()
local ab = 5
local ac = 10
local ad = 3
local function ae(af, ag)
return af * 100 + ag
end
local function af(ag, ah)
return if ag % 2 == 0 then ah * 2 + 1 else ah * 2
end
local function ag(ah)
local ai= {}
for aj, ak in ah do
table.insert(ai, { X = ak.X, Height = af(ak.X, ak.Y) })
end
table.sort(ai, function(aj, ak)
return if aj.X == ak.X then aj.Height < ak.Height else aj.X < ak.X
end)
local aj = {}
for ak, al in ai do
aj[ak] = `{al.X - ai[1].X}:{al.Height - ai[1].Height}`
end
return table.concat(aj, " ")
end
local function ah(ai
)
local aj= {}
for ak, al in ai.Slots do
local b, c = 1 + al.Column, 10 + al.Height
local d = (if b % 2 == 0 then c - 1 else c) / 2
if d % 1 ~= 0 then
return nil
end
aj[ak] = { X = b, Y = d, Type = al.Type, Gifted = if al.Gifted then true else nil }
end
return { Name = ai.Name, Level = 1, Mutation = ai.Mutation, Slots = aj }
end
local function ai(aj, ak)
local al = {}
if ak.Gifted then
table.insert(al, "Gifted")
end
if aj.Mutation then
table.insert(al, aj.Mutation)
end
table.insert(al, `{ak.Type} Bee`)
return table.concat(al, " ")
end
local function aj(ak, al, b)
if not b or b.Type ~= al.Type or al.Gifted and not b.Gifted then
return false
end
local c = ak.Mutation
return not c or b.Mutations ~= nil and b.Mutations[c] == true
end
local function ak(
al,
b,
c
)
local d = al[1]
if not d then
return nil
end
local e = af(b, c) - af(d.X, d.Y)
local f = {}
for g, h in al do
local i = b + h.X - d.X
local j = af(h.X, h.Y) + e
if i % 2 == 0 then
j -= 1
end
local k = j / 2
if k % 1 ~= 0 or i < 1 or i > ab or k < 1 or k > ac then
return nil
end
f[g] = { X = i, Y = k }
end
return f
end
local function al(
b,
c,
d,
e
)
local f= {}
local g = {}
local h= { Name = c.Name, Swaps = {}, Slots = d, Missing = {}, LowLevel = 0 }
for i, j in d do
local k = ae(j.X, j.Y)
if e[k] then
return nil
end
local l = b[k]
if aj(c, c.Slots[i], l) then
f[k] = true
else
table.insert(g, i)
end
end
local i = table.clone(b)
for j, k in g do
local l = d[k]
local m = ae(l.X, l.Y)
if aj(c, c.Slots[k], i[m]) then
f[m] = true
continue
end
local o ,n=(-1)
for p = 1, ab do
for q = 1, ac do
local r = ae(p, q)
local s = i[r]
if f[r] or e[r] or not aj(c, c.Slots[k], s) then
continue
end
local t = math.min((s ).Level, c.Level)
if t > o then
n = r
o = t
end
end
end
if not n then
table.insert(h.Missing, ai(c, c.Slots[k]))
continue
end
local p = i[n]
i[n] = i[m]
i[m] = p
f[m] = true
table.insert(h.Swaps, {
FromX = n // 100,
FromY = n % 100,
ToX = l.X,
ToY = l.Y,
Bee = p.Type,
})
end
for j, k in d do
local l = i[ae(k.X, k.Y)]
if l and l.Level < c.Level and aj(c, c.Slots[j], l) then
h.LowLevel += 1
end
end
return h
end
local function b(c, d)
if not d then
return true
elseif #c.Missing ~= #d.Missing then
return #c.Missing < #d.Missing
elseif c.LowLevel ~= d.LowLevel then
return c.LowLevel < d.LowLevel
end
return #c.Swaps < #d.Swaps
end
local function c(d, e, f)
local g= {}
for h = 1, ab do
for i = 1, ac do
local j = ak(e.Slots, h, i)
if not j then
continue
end
local k = 0
for l, m in j do
local n = ae(m.X, m.Y)
if f[n] then
k = math.huge
break
elseif not aj(e, e.Slots[l], d[n]) then
k += 1
end
end
if k < math.huge then
table.insert(g, { Placed = j, Wrong = k })
end
end
end
table.sort(g, function(h, i)
return h.Wrong < i.Wrong
end)
local h
for i, j in g do
if h then
local k = #h.Missing == 0 and h.LowLevel == 0
if if k then math.ceil(j.Wrong / 2) >= #h.Swaps else i > ad then
break
end
end
local k = al(d, e, j.Placed, f)
if k and b(k, h) then
h = k
end
end
return h
end
local function d(
e,
f,
g,
h,
i
)
local j = {}
for k, l in f do
if i then
i()
end
local m = if h[l.Name] then nil else c(e, l, g)
if m then
table.insert(j, m)
end
end
table.sort(j, function(k, l)
if b(k, l) then
return true
end
return not b(l, k) and k.Name < l.Name
end)
return j
end
local function e(
f,
g,
h,
i,
j
)
local k = next(h) == nil
local l
for m, n in f do
local o = #n.Swaps
if
#n.Missing > 0
or n.LowLevel > 0
or o == 0
or o > g
or not (k or h[n.Name])
or l and not i[n.Name]
or j and not j(n)
then
continue
end
if i[n.Name] then
return n
end
l = n
end
return l
end
local function f(g, h, i, j)
local k = ae(i, j)
local l = 0
for m, n in g do
if not n[k] then
continue
end
local o, p = 0, 0
for q in n do
p += 1
if q == k or h[q] then
o += 1
end
end
l = math.max(l, o / p)
end
return l
end
local g = 6
local function h(
i,
j,
k,
l
)
local m = table.clone(i)
local n= {}
local o= {}
for p, q in if j then j.Swaps else {} do
local r, s = ae(q.FromX, q.FromY), ae(q.ToX, q.ToY)
m[r], m[s] = m[s], m[r]
n[r], n[s] = p, p
o[r] = "From"
end
for p, q in if j then j.Slots else {} do
o[ae(q.X, q.Y)] = "Combo"
end
local p= {}
for q = 1, ab do
for r = 1, ac do
local s = ae(q, r)
local t = m[s]
local u = if t then string.sub(t.Type, 1, g) else ""
p[s] = {
Text = if n[s] then `{n[s]} {u}` else u,
Color = if t then k(t.Type) elseif l(q, r) then "Locked" else "Empty",
Mark = o[s],
}
end
end
return p
end
local i = 8
local function j(
k,
l,
m,
n,
o
)
local p= {}
for q, r in l do
for s, t in r.Slots do
p[ae(t.X, t.Y)] = `Combo{(q - 1) % i + 1}`
end
end
local q= {}
for r = 1, ab do
for s = 1, ac do
local t = ae(r, s)
local u = k[t]
local v = if u then string.sub(u.Type, 1, g) else ""
q[t] = {
Text = if m[t] then `+{v}` else v,
Color = if u then n(u.Type) elseif o(r, s) then "Locked" else "Empty",
Mark = p[t],
}
end
end
return q
end
local function k(l)
if #l.Missing > 0 then
return `{l.Name}: needs {table.concat(l.Missing, ", ")}`
elseif l.LowLevel > 0 then
return `{l.Name}: {l.LowLevel} {if l.LowLevel == 1 then "bee needs" else "bees need"} a higher level`
end
return `{l.Name}: {#l.Swaps} {if #l.Swaps == 1 then "swap" else "swaps"}`
end
return {
Key = ae,
ShapeKey = ag,
FromGuide = ah,
Place = ak,
PlanCombo = c,
PlanAll = d,
Choose = e,
Share = f,
Picture = h,
LayoutPicture = j,
Describe = k,
}
end a.bB=function()local ab=a.cache.bB if not ab then ab={c=aa()}a.cache.bB=ab end return ab.c end end do local function aa()
local ab= {
PollenValue = 1,
HoneyAtHive = 0.7,
HoneymakingSpeed = 0.3,
ContainerSpaceMultiplier = 0.3,
PollenCapacity = 0.3,
PollenConversion = 0.25,
HoneyFromInstantConversion = 0.5,
CriticalChance = 0.8,
CriticalPower = 0.35,
SuperCritChance = 0.6,
SuperCritPower = 0.15,
BeeAbilityRate = 0.4,
AbilityTokenLifespan = 0.1,
AbilityDupeChance = 0.3,
BuffDuration = 0.1,
BaseProductionRate = 0.15,
ProductionRate = 0.15,
ConversionAtHive = 0.15,
ConversionLinks = 0.1,
HoneyFromTokens = 0.1,
BeeMovespeedMultiplier = 0.15,
PlayerMovespeed = 0.15,
CollectorPollenMultiplier = 0.1,
CollectorSpeed = 0.05,
Luck = 0.05,
NectarMultiplier = 0.1,
BeeAttack = 0.02,
BeeAttackMultiplier = 0.02,
MarkDurationMultiplier = 0.1,
ColorBoostDuration = 0.25,
}
local ac= {
Red = {
FlameHeat = 0.3,
FlameDurationMultiplier = 0.15,
FlameGlobs = 0.02,
GatheringFlamesChance = 0.1,
PollenFromFlames = 0.2,
BombPower = 0.15,
BombPollen = 0.15,
},
Blue = {
PollenFromBubbles = 0.3,
BubbleDurationMultiplier = 0.15,
TidePower = 0.3,
TidalSurge = 0.2,
BalloonPollen = 0.3,
BalloonBlessing = 0.1,
},
White = { GooAmount = 0.3, GooConversion = 0.15, HoneyPerGoo = 0.2, GummyPower = 0.2 },
}
local ad = {
{ "Duped", 0.05 },
{ "Gather", 0.25 },
{ "Tool", 0.1 },
{ "Bomb", 0.15 },
{ "Flame", 0.15 },
{ "Precise", 0.15 },
{ "Ability", 0.3 },
{ "Triangulate", 0.1 },
{ "Bubble", 0.02 },
}
local ae= { Mythic = 0.5, Legendary = 0.15, Event = 0.15, Epic = 0.1, Rare = 0.1 }
local af = 0.05
local ag = 0.01
local ah, ai, aj = 0.85, 0.12, 0.03
local ak= {
Red = { ["Red Boost"] = 0.05, Focus = 0.02, Haste = 0.01, Precision = 0.02 },
Blue = { ["Blue Boost"] = 0.05, Focus = 0.02, Haste = 0.01 },
White = { ["White Boost"] = 0.05, Focus = 0.02, Haste = 0.01 },
}
local al, b = "Color Boost", 0.05
local c = 0.1
local d= {
GatherAmount = 0.35,
AbilityPollen = 0.5,
AbilityRate = 0.5,
CriticalChance = 0.4,
InstantConversion = 0.3,
ConvertAmount = 0.15,
Movespeed = 0.15,
GatherSpeed = 0.35,
AttackAdd = 0.02,
AttackMul = 0.02,
}
local e= {
PollenBonus = true,
BeePollenBonus = true,
ContainerSpaceMultiplier = true,
BeeAbilityRate = true,
BaseProductionRate = true,
CriticalPower = true,
SuperCritPower = true,
HoneyFromTokens = true,
BombPower = true,
}
local f= { CriticalChance = true, SuperCritChance = true, PollenConversion = true }
local function g(h, i)
if h == i then
return ah
elseif h == "White" then
return ai
end
return if i == "Mixed" then 0.4 else aj
end
local function h(i, j)
if not i then
return 1
elseif i.Zone then
return if i.Zone == j.Field then 1 else 0
elseif i.Color then
return g(tostring(i.Color), j.Color)
elseif i.Tag then
local k = tostring(i.Tag)
for l, m in ad do
if string.find(k, m[1] , 1, true) then
return m[2]
end
end
return af
end
return 1
end
local function i(j, k, l)
local m = k.Value
if type(m) ~= "number" then
return 0
elseif k.Op == "Mul" then
return m - 1
end
local n, o
if l.Now and j ~= "PollenPreserved" then
n, o = l.Now(j, k.Params)
end
if f[j] then
return if m > 0 then math.min(m, math.max(1 - (n or 0), 0)) else m
elseif e[j] then
return m / math.max(o or 1, 1)
end
return math.clamp(m, -1, 1) * 0.1
end
local function j(k, l, m)
local n = l.Params
if k == "PollenBonus" then
return h(n, m)
elseif k == "PollenConversion" then
return ab.PollenConversion * h(n, m)
elseif k == "BeePollenBonus" then
for o, p in n or {} do
if ae[tostring(p)] then
return ae[tostring(p)]
end
end
return 1 / math.max(m.Bees, 1)
elseif k == "PollenPreserved" then
return -ab.PollenConversion * h(n, m)
elseif k == "ContainerSpaceMultiplier" and n and n.Zone and n.Zone ~= m.Field then
return 0
elseif k == "ContainerSpaceMultiplier" and n and n.Color then
return ab[k] * (if n.Color == m.Color then 1 else c)
end
local o = ac[m.Color]
return o and o[k] or ab[k] or ag
end
local function k(l, m)
local n = 0
for o, p in l.HiveBonus or {} do
local q = p.Type or ""
if q == "MaxComboStacks" then
local r = if p.Params then tostring(p.Params.Buff) else ""
local s = ak[m.Color]
local t = if r == al then b else s and s[r] or 0.005
n += t * (p.Value or 1)
else
n += i(q, p, m) * j(q, p, m)
end
end
local o = math.max(m.Bees, 1)
local function p(q, r)
for s, t in q or {} do
local u = t.Value
if type(u) == "number" then
local v = if t.Op == "Mul" then u - 1 else math.clamp(u, -1, 1)
n += v * (d[t.Stat or ""] or 0.1) * math.min(r / o, 1)
end
end
end
p(l.BeeBonus, m.Slots)
p(l.NeighborBonus, m.Slots * 2)
return n
end
local function l(m)
if m >= 0.04 then
return "great"
elseif m >= 0.015 then
return "good"
end
return if m > 0.0005 then "small" else "bad"
end
local m= {
great = "great for your hive",
good = "good for your hive",
small = "small effect",
bad = "not for your hive",
}
local n, o, p = 0.004, 0.03, 0.01
local function q(r, s)
local t= {}
for u, v in r do
local w = s(v.Name)
local y = #v.Missing == 0 and v.LowLevel == 0
t[v.Name] = {
Tier = if l(w) == "bad" then 3 elseif y then 1 else 2,
Value = w - #v.Swaps * n - #v.Missing * o - v.LowLevel * p,
}
end
local u = table.clone(r)
table.sort(u, function(v, w)
local y, z = t[v.Name], t[w.Name]
if y.Tier ~= z.Tier then
return y.Tier < z.Tier
elseif y.Value ~= z.Value then
return y.Value > z.Value
end
return v.Name < w.Name
end)
return u
end
local function r(
s,
t
)
local u= {}
local v = {}
for w, y in s.Slots do
local z = if y.Gifted then `Gifted {y.Type}` else y.Type
if not u[z] then
u[z] = { Bee = y.Type, Gifted = y.Gifted, Count = 0 }
table.insert(v, z)
end
u[z].Count += 1
end
local w = {}
for y, z in v do
local A = u[z]
local B = A.Count - t(A.Bee, A.Gifted)
if B > 0 then
table.insert(w, if B > 1 then `{B} {z}` else z)
end
end
return w
end
return {
Score = k,
Grade = l,
GradeText = m,
Order = q,
TipMissing = r,
}
end a.bC=function()local ab=a.cache.bC if not ab then ab={c=aa()}a.cache.bC=ab end return ab.c end end do local function aa()
local ab = { "Red", "Blue", "White" }
local function ac(ad, ae)
local af = {}
for ag, ah in string.split(ad, ae) do
table.insert(af, (string.match(ah, "^%s*(.-)%s*$") ))
end
return af
end
local function ad(ae)
local af = ac(ae, "|")
if #af ~= 5 then
return nil
end
local ag= {}
for ah, ai in ac(af[3], ",") do
local aj, ak, al, b = string.match(ai, "^(%a+)(%*?) (-?%d+) (-?%d+)$")
if not aj then
return nil
end
table.insert(ag, {
Type = aj ,
Gifted = ak == "*",
Column = (tonumber(al) ),
Height = (tonumber(b) ),
})
end
return {
Name = af[1],
Mutation = if af[2] ~= "" then af[2] else nil,
Slots = ag,
Gives = ac(af[4], ";"),
Reward = af[5],
}
end
local ae= {
{ "^Critical Chance$", "CriticalChance" },
{ "^Critical Power$", "CriticalPower" },
{ "^Super%-Crit Power$", "SuperCritPower" },
{ "^Convert Rate [Aa]t Hive$", "ConversionAtHive" },
{ "^Convert Rate$", "ConversionAtHive" },
{ "^Honey At Hive$", "HoneyAtHive" },
{ "^Honey From Tokens$", "HoneyFromTokens" },
{ "^Honey From Instant Conversion$", "HoneyFromInstantConversion" },
{ "^Honey Per Goo$", "HoneyPerGoo" },
{ "^Ability Token Lifespan$", "AbilityTokenLifespan" },
{ "^Loot Luck$", "Luck" },
{ "Nectar$", "NectarMultiplier" },
{ "^Collector Speed$", "CollectorSpeed" },
{ "^Bee Movespeed$", "BeeMovespeedMultiplier" },
{ "^Bee Attack$", "BeeAttackMultiplier" },
{ "Color Boost [Dd]uration$", "ColorBoostDuration" },
{ " Duration$", "BuffDuration" },
}
local function af(ag)
for ah, ai in ab do
if string.find(ag, ai, 1, true) then
return ai
end
end
return nil
end
local function ag(ah)
local ai, aj, ak = string.match(ah, "^([%+%-])(%d+%.?%d*)%% (.+)$")
local al, b = string.match(ah, "^x(%d+%.?%d*) (.+)$")
local c, d = string.match(ah, "^%+(%d+) Max (.+) Stacks$")
if c and d then
return { Type = "MaxComboStacks", Op = "Add", Value = tonumber(c), Params = { Buff = d } }
end
local e = (ak or b)
if not e or string.find(e, "chance", 1, true) then
return nil
end
local f, g = 0, "Mul"
if ak then
f = (tonumber(aj) or 0) / 100 * (if ai == "-" then -1 else 1)
g = "Add"
else
f = tonumber(al) or 1
end
local h = af(e)
if string.find(e, "Instant.*Conversion$") and e ~= "Honey From Instant Conversion" then
local i = string.match(e, "Instant (.+) Conversion$")
local j = if h then { Color = h } elseif i then { Tag = i } else nil
return { Type = "PollenPreserved", Op = "Mul", Value = 1 - f, Params = j }
elseif string.find(e, "Capacity$") then
local i = if h then { Color = h } else nil
return { Type = "ContainerSpaceMultiplier", Op = g, Value = f, Params = i }
elseif string.find(e, "Field Pollen$") then
return { Type = "PollenBonus", Op = g, Value = f, Params = { Zone = string.gsub(e, " Pollen$", "") } }
elseif string.find(e, "^%a+ Bee Pollen$") then
return { Type = "BeePollenBonus", Op = g, Value = f, Params = { Kind = string.match(e, "^%a+") } }
elseif string.find(e, "Pollen$") then
local i = string.match(e, "^(.+) Pollen$")
local j= if i and i == h
then { Color = h }
elseif i then { Tag = i }
else nil
return { Type = "PollenBonus", Op = g, Value = f, Params = j }
end
for i, j in ae do
if string.find(e, j[1]) then
return { Type = j[2], Op = g, Value = f }
end
end
return nil
end
local function ah(ai)
local aj = {}
for ak, al in ai do
local b = ag(al)
if b then
table.insert(aj, b)
end
end
return { HiveBonus = aj }
end
local ai= {
Red = {
["Flames of Fury"] = 0.06,
["Cosmic Coconuts"] = 0.045,
["Fervent Wish"] = 0.045,
["Rock Star"] = 0.045,
["Forest Fire"] = 0.035,
["The Kindlers"] = 0.025,
["Red Buds"] = 0.025,
Candlestack=0.02,
["My Mixtape"] = 0.02,
["Anger Unmanagement"] = 0.02,
["The Furious"] = 0.02,
["Red Riches"] = 0.02,
["Rascal Traps"] = 0.01,
Pyronado=0.01,
},
Blue = {
["Emboldening Song"] = 0.07,
["Floating Wish"] = 0.05,
["Dazzling Drain"] = 0.03,
["Hot Air Balloon"] = 0.03,
["Fleeting Marks"] = 0.03,
["Blue Barrage"] = 0.02,
["Hyper Pop"] = 0.02,
["Blue Buds"] = 0.015,
},
White = {
["Gummy Force"] = 0.05,
["Wish Upon a Mark"] = 0.04,
["Wishful Wealth"] = 0.03,
["Winds Of Wealth"] = 0.03,
["Honey Fountain"] = 0.02,
["Teddy Toss"] = 0.02,
},
Any = {
["Wish Upon A Star"] = 0.035,
["Leader's Wish"] = 0.01,
["Chain Of Stars"] = 0.03,
["Fertile Fields"] = 0.05,
["The Accelerators"] = 0.14,
["Tenuous Collaboration"] = 0.08,
["Walk On The Wild Side"] = 0.03,
["Double Time"] = 0.02,
},
}
local aj= {
{ "Shooting Star", 0.02 },
{ "Inspire", 0.015 },
{ "Crit", 0.015 },
{ "Mark Stacks", 0.015 },
{ "Color Boost", 0.01 },
{ "Focus", 0.008 },
{ "Red Boost", 0.01, "Red" },
{ "Blue Boost", 0.01, "Blue" },
{ "White Boost", 0.01, "White" },
{ "Buzz Bomb", 0.004 },
{ "Bomb", 0.004 },
}
local ak= {
Red = { "Flame", "Inferno", "Red Bomb", "Rage" },
Blue = { "Bubble", "Tidal Wave", "Balloon", "Frog", "Diamond Drain", "Blue Bomb", "Blue Boost" },
White = { "Goo", "Glob", "Gummyball", "White Boost" },
}
local function al(b, c)
local d = false
for e, f in ak do
for g, h in f do
if string.find(b, h, 1, true) then
if e == c then
return true
end
d = true
end
end
end
return not d
end
local function b(c, d, e)
local f = ai[e]
local g = f and f[c] or ai.Any[c]
if g then
return g
end
local h = 0
for i, j in d do
if ag(j) or not al(j, e) then
continue
end
for k, l in aj do
if string.find(j, l[1], 1, true) and (not l[3] or l[3] == e) then
h = math.max(h, l[2])
end
end
end
return h
end
return {
Read = ad,
Bonuses = ah,
Extra = b,
}
end a.bD=function()local ab=a.cache.bD if not ab then ab={c=aa()}a.cache.bD=ab end return ab.c end end do local function aa()
local ab, ac = 5, 10
local ad = 9000
local ae, af = 0.02, 0.0005
local ag = 50
local ah = 0.0005
local function ai(aj, ak)
return aj * 100 + ak
end
local function aj(ak, al, b)
if not b or b.Type ~= al.Type or al.Gifted and not b.Gifted or b.Level < ak.Level then
return false
end
local c = ak.Mutation
return not c or b.Mutations ~= nil and b.Mutations[c] == true
end
local function ak(al, b, c)
local d = { al }
if b then
table.insert(d, al .. "*")
end
if c then
table.insert(d, `{al}|{c}`)
if b then
table.insert(d, `{al}*|{c}`)
end
end
return d
end
local function al(
b,
c,
d,
e
)
local f= d.Locked or {}
local g= {}
for h, i in c do
local j = d.Worth(i.Name)
if j < ah then
continue
end
local k= {}
for l, m in i.Slots do
for n, o in ak(m.Type, m.Gifted == true, i.Mutation) do
k[o] = (k[o] or 0) + 1
end
end
local l = {}
local m = true
for n, o in k do
table.insert(l, { Kind = n, Count = o })
if (e[n] or 0) < o then
m = false
end
end
if not m then
continue
end
local n= {}
for o = 1, ab do
for p = 1, ac do
local q = d.Place(i.Slots, o, p)
if not q then
continue
end
local r= {}
local s, t = 0, true
for u, v in q do
local w = ai(v.X, v.Y)
r[u] = w
if f[w] or not b[w] then
t = false
break
elseif not aj(i, i.Slots[u], b[w]) then
s += 1
end
end
if t then
table.insert(n, { Keys = r, Spots = q, Wrong = s })
end
end
end
if #n > 0 then
table.insert(g, { Combo = i, Worth = j, Needs = l, Places = n })
end
end
table.sort(g, function(h, i)
return if h.Worth == i.Worth then h.Combo.Name < i.Combo.Name else h.Worth > i.Worth
end)
return g
end
local function b(c, d, e)
local f = d.Seed or 7
local function g(h)
f = f * 16807 % 2147483647
return f % h + 1
end
local h= {}
local i= {}
local j= {}
local k, l = 0, 0
local m = 0
local n= {}
local function o(p, q, r)
local s = c[p]
for t, u in s.Needs do
j[u.Kind] = (j[u.Kind] or 0) + u.Count * r
end
for t, u in q.Keys do
i[u] = if r > 0 then p else nil
end
h[p] = if r > 0 then q else nil
k += q.Wrong * r
l += (s.Worth - q.Wrong * d.SwapCost) * r
end
local p = d.Tries or ad
local q = d.Pause
for r = 1, p do
if q and r % ag == 0 then
q()
end
local s = g(#c)
local t = c[s]
local u = t.Places[g(#t.Places)]
local v = l
local w= {}
local y = h[s]
if y then
table.insert(w, { Index = s, Place = y })
o(s, y, -1)
end
for z, A in u.Keys do
local B = i[A]
local C = if B then h[B] else nil
if B and C then
table.insert(w, { Index = B, Place = C })
o(B, C, -1)
end
end
local z = k + u.Wrong <= d.MaxSwaps
for A, B in t.Needs do
if (j[B.Kind] or 0) + B.Count > e[B.Kind] then
z = false
break
end
end
if z then
o(s, u, 1)
local A = ae * (af / ae) ^ (r / p)
local B = v - l
if B > 0 and g(1000000) / 1000000 > math.exp(-B / A) then
o(s, u, -1)
z = false
end
end
if not z then
for A, B in w do
o(B.Index, B.Place, 1)
end
elseif l > m + 1e-9 then
m = l
n = table.clone(h)
end
end
return n
end
local function c(
d,
e,
f
)
local g= {}
local h= {}
local i= {}
for j, k in e do
i[k.Key] = j
if aj(k.Combo, k.Slot, d[k.Key]) then
g[j], h[k.Key] = k.Key, j
end
end
local function j(k)
local l = e[k]
local m = d[l.Key]
local n= {}
for o, p in d do
if f[o] or not aj(l.Combo, l.Slot, p) then
continue
end
local q = i[o]
local r = 1
if q and aj(e[q].Combo, e[q].Slot, m) then
r = 0
end
if (p ).Gifted and not l.Slot.Gifted then
r += 2
end
if
(p ).Mutations
and next((p ).Mutations )
and not l.Combo.Mutation
then
r += 2
end
if h[o] then
r += 100
end
table.insert(n, { Key = o, Cost = r })
end
table.sort(n, function(o, p)
return if o.Cost == p.Cost then o.Key < p.Key else o.Cost < p.Cost
end)
local o = {}
for p, q in n do
o[p] = q.Key
end
return o
end
local k= {}
local function l(m)
for n, o in j(m) do
if k[o] then
continue
end
k[o] = true
local p = h[o]
if not p or l(p) then
g[m], h[o] = o, m
return true
end
end
return false
end
for m in e do
if not g[m] then
k = {}
if not l(m) then
return nil
end
end
end
return g
end
local function d(e, f, g)
local h= g.Locked or {}
local i= {}
for j, k in e do
if h[j] or not k then
continue
end
local l= {}
for m, n in k.Mutations or {} do
if n then
table.insert(l, m)
end
end
local function m(n)
i[n] = (i[n] or 0) + 1
end
m(k.Type)
for n, o in l do
m(`{k.Type}|{o}`)
end
if k.Gifted then
m(k.Type .. "*")
for n, o in l do
m(`{k.Type}*|{o}`)
end
end
end
local j = al(e, f, g, i)
if #j == 0 then
return nil
end
local k = b(j, g, i)
local l= {}
for m, n in k do
if n then
table.insert(l, { Entry = j[m], Place = n })
end
end
table.sort(l, function(m, n)
local o, p = m.Entry, n.Entry
return if o.Worth == p.Worth then o.Combo.Name < p.Combo.Name else o.Worth > p.Worth
end)
local m= {}
local n
while #l > 0 do
m = {}
for o, p in l do
for q, r in p.Place.Keys do
table.insert(m, { Key = r, Combo = p.Entry.Combo, Slot = p.Entry.Combo.Slots[q] })
end
end
n = c(e, m, h)
if n then
break
end
table.remove(l)
end
if not n then
return nil
end
local o = table.clone(e)
local p= {}
for q in e do
p[q] = q
end
local q = table.clone(p)
local r= {}
for s, t in m do
local u = p[n[s] ]
if u == t.Key then
continue
end
table.insert(r, {
FromX = u // 100,
FromY = u % 100,
ToX = t.Key // 100,
ToY = t.Key % 100,
Bee = (o[u] ).Type,
})
local v, w = q[u], q[t.Key]
o[u], o[t.Key] = o[t.Key], o[u]
q[u], q[t.Key] = w, v
p[v], p[w] = t.Key, u
end
if #r > g.MaxSwaps then
return nil
end
local s= {}
local t = 0
for u, v in l do
s[u] = { Name = v.Entry.Combo.Name, Slots = v.Place.Spots, Worth = v.Entry.Worth }
t += v.Entry.Worth
end
return { Combos = s, Swaps = r, Worth = t, Hive = o }
end
return { Make = d }
end a.bE=function()local ab=a.cache.bE if not ab then ab={c=aa()}a.cache.bE=ab end return ab.c end end do local function aa()
return {
"Anger Unmanagement|Attack|Rage 0 0, Looker 0 -2, Rage 0 -4|Rage grants +10% Critical Power per stack|5 Stinger",
"Aphid Hunters||Lion 0 0, Looker 0 -2, Commander 1 -1|+5% Bee Attack; x2 Damage to Aphids; Aphids drop a Stinger|5 Stinger",
"Baby Hate|Convert Rate|Demon 0 0, Demon 1 1, Baby 1 -1|Baby Love grants +25% Unique Instant Conversion|5 Stinger",
"Balloon Barrage|Gather Amount|Bomber 0 0, Buoyant 1 1, Exhausted 2 2|+10% Bomb Pollen; +10% Lob Pollen; Hitting a Balloon with a Tidal Wave always lobs a Buzz Bomb+|5 Whirligig",
"Basic Squad||Basic 0 0, Basic 1 1, Basic 2 0, Basic 3 1, Basic 4 0|+20% Basic Bee Pollen|1 Star Jelly",
"Battle Momentum||Lion 0 0, Ninja 0 -2, Hasty 0 -4|Haste grants +2% Bee Attack Speed per stack|5 Stinger",
"Bet It All On Boosts|Ability Rate|Riley* 0 0, Honey* 1 3, Hasty* 1 1, Bucko* 2 0|+3 Max Color Boost Stacks; x0.5 Color Boost duration|1 Atomic Treat",
"Better Off Alone||Diamond* 0 0, Lion* 1 -1, Demon* 2 0|+5% Pollen; +5% Red Pollen; +5% White Pollen; +5% Blue Pollen; +5% Capacity; +5% Convert Rate; +5% Convert Rate At Hive; +5% Honey At Hive; +5% Honey From Tokens; +5% Unique Instant Conversion|1 Star Jelly",
"Big Brothers||Ninja* 0 0, Baby* 1 -1, Brave* 2 -2|+10% Pollen; +10% Bee Attack|5 Stinger",
"Big Jug||Carpenter 0 0, Bumble 1 1, Bomber 2 2|+20% White Field Capacity|1 Tropical Drink",
"Big Snowman||Looker 0 0, Frosty 1 1, Frosty 1 -1|+20% Blue Field Capacity|3 Soft Wax",
"Bleached Boosters||Bomber* 0 0, Lion* 0 -2, Baby* 1 -1, Fuzzy* 1 -3, Carpenter* 2 -2|x1.05 White Pollen; x1.05 Bomb Pollen; x1.05 Coconut Field Pollen|1 Tropical Drink",
"Blitzkrieg Pop|Movespeed|Precise 0 0, Demo 0 -2, Ninja 1 -1, Tadpole 1 -3, Hasty 2 -2|Haste lobs Buzz Bomb; Haste spawns a Bubble on the Field|1 Black Balloon",
"Bloat Buddies||Shocked 0 0, Bumble 1 1, Bubble 2 2|+20% Capacity|3 Blue Extract",
"Blue Barrage|Gather Amount|Buoyant 0 0, Demo 0 -2, Buoyant 0 -4|+10% Bomb Pollen; +10% Blue Bomb Pollen; Balloons lobs Blue Bomb when hit by a Lob|3 Blue Extract",
"Blue Buds||Shy 0 0, Bumble 0 -2, Bucko 0 -4|Blooms lob Blue Bomb+|1 Bloom Shaker",
"Blue Team Go!||Bucko 0 0, Bumble 1 1, Cool 2 0|+15% Blue Pollen|3 Blue Extract",
"Bluems||Basic 0 0, Shy 1 1, Cool 1 -1|Blooms lob Blue Boost|1 Bloom Shaker",
"Blunter Gatherers|Gather Amount|Cool 0 0, Fuzzy 1 1, Bubble 2 2|+10% Blue Pollen; +10% Bee Gather Pollen; +5% Blue Bee Attack|3 Blue Extract",
"Boom, Boom, Boom, Boom!!||Commander* 0 0, Buoyant 1 1, Bomber* 2 2, Demo* 3 3|+10% Bomb Pollen; +10% Unique Instant Bomb Conversion; Bombs lob small copies of themselves|1 Black Balloon",
"Boosted Bombs|Ability Rate|Bucko 0 0, Demo 1 -1, Riley 2 0|+10% Bomb Pollen; Buzz Bombs have a 25-75% chance to lob Red or Blue Boost at random. Chance scales with bee lvl.|3 Smooth Dice",
"Bounce Brigade||Demo 0 0, Buoyant 0 -2, Precise 1 -1, Bomber 1 -3|+2 Lob Bounces; +20% Lob Pollen|5 Jelly Beans",
"Boundary Bouncers||Rascal 0 0, Carpenter 1 -1, Exhausted 2 -2|+1 Lob Field Boundary Bounce; +20% Lob Pollen|5 Jelly Beans",
"Brave Bomber||Demo 0 0, Brave 0 -2, Brave 1 1, Demo 1 -1|Brave Bee lobs Buzz Bomb+ when Gathering|5 Field Dice",
"Brilliant Blend|Ability Rate|Fuzzy 0 0, Diamond 1 -1, Commander 1 -3|+5% Motivating Nectar|1 Motivating Vial",
"Brilliant Bombs||Demo* 0 0, Diamond* 1 1, Bucko* 1 -1|+10% Blue Pollen; +10% Bomb Pollen; Honey Gift lobs Buzz Bomb+|1 Glitter",
"Bubblegum Grenades||Bubble 0 0, Gummy 1 1, Stubborn* 1 -1, Demo 2 0|+5% Honey Per Goo; Bubbles popped over Goo are empowered. They consume the Goo to collect more pollen, lob a Buzz Bomb+, and deal damage to nearby enemies.|1 Glue",
"Bullies|Attack|Rascal 0 0, Baby 1 1, Rascal 2 0|x1.2 Bomb Pollen; +10% Unique Instant Conversion; +10% Bee Attack; -25% Baby Love Duration|5 Stinger",
"Bumble Buddies||Bumble 0 0, Basic 1 1, Bumble 2 0|+10% Capacity|3 Pink Balloon",
"Buzz Buds||Shy 0 0, Demo 1 -1, Shocked 1 -3|Blooms lob Buzz Bomb+|1 Bloom Shaker",
"Buzzble Buddies||Bubble 0 0, Demo 0 -2, Demo 1 -1, Bubble 1 -3|Bubbles have a 5% chance to lob Buzz Bomb+|5 Field Dice",
"Call of The Pride||Lion 0 0, Tabby 1 1, Lion 2 2|Scratch causes every Lion Bee to lob a Buzz Bomb+|3 Smooth Dice",
"Candlestack||Fire 0 0, Fire 0 -2, Fire 0 -4|Bomb Combo grants +10% Flame Pollen per stack|1 Red Balloon",
"Cat Nap||Exhausted* 0 0, Stubborn* 0 -2, Tabby* 1 1|+25% Tabby Bee Pollen; Tabby Love lobs 2 Inspires|1 Night Bell",
"Cayennester||Spicy 0 0, Bumble 0 -2, Spicy 0 -4|x1.1 Red Field Capacity|3 Red Balloon",
"Chain Of Command||Commander* 0 0, Shocked* 1 -1, Commander* 2 -2|Token Links lob Buzz Bomb|1 Tropical Drink",
"Chain Of Stars||Diamond* 0 0, Basic* 1 1, Photon* 2 0, Rad* 3 1|Inspire has a 25% chance to spawn a Shooting Star|1 Star Jelly",
"Chubby Cheeks||Bumble* 0 0, Bumble* 1 -1, Bumble* 2 0|+25% Capacity|3 Blue Extract",
"Colors Of The World Unite||Crimson 0 0, Lion 1 1, Demo 1 -1, Cobalt 2 0|Red and Blue Pulse each lob a Colorless Pulse; +25% Pulse Pollen; +25% Instant Pulse Conversion|1 Super Smoothie",
"Cool Catchers||Puppy 0 0, Frosty 1 3, Cool 1 1|+1 Lob Bounce; +10% Lob Size; -10% Lob Speed|3 Jelly Beans",
"Cosmic Coconuts||Carpenter* 0 0, Fuzzy* 0 -2, Looker* 0 -4|Catching a Coconut has a 50% chance to spawn a Shooting Star|10 Coconut",
"Courage||Brave 0 0, Brave 1 1, Brave 1 -1, Brave 2 0|+4 Brave Bee Attack|5 Stinger",
"Crater Conversion||Exhausted 0 0, Demo 1 1, Exhausted 2 0, Demo 3 1|+50% Unique Instant Buzz Bomb Conversion|5 Enzymes",
"Crystal Snowballs|Convert Rate|Diamond 0 0, Diamond 0 -2, Frosty 1 -1|+10% Convert Rate; +10% Blue Pollen; Honey Gift lobs Blue Bomb+|1 Glitter",
"Culling Polygons|Energy|Spicy 0 0, Vector 1 1, Bubble 2 0|+20% Triangulate Pollen; Every Flame or Bubble caught in a Triangulate is consumed to lob a Buzz Bomb+|5 Micro-Converter",
"Dazzling Drain||Buoyant* 0 0, Diamond* 1 -1, Vector* 2 -2, Diamond* 3 -3|x1.05 Convert Rate; Diamond Drain lobs 3 Blue Bomb+; Diamond Drain lobs 3 Buzz Bomb+; Diamond Drain lobs 3 Inspires|1 Glitter",
"Degunkulation|Ability Rate|Vector* 0 0, Vector* 0 -2, Honey* 1 -3|+10% White Pollen; Triangulates consume Goo to gain between x1.1-x2 Pollen|2 Glue",
"Demo Derby||Demo 0 0, Hasty 1 1, Demo 1 -1, Hasty 1 -3|Haste lobs Buzz Bomb|5 Field Dice",
"Detonation Marks||Honey 0 0, Demo 0 -2, Carpenter 1 1, Bomber 1 -1|Marks lob Buzz Bomb when first activated|5 Micro-Converter",
"Detonation Team||Commander 0 0, Bomber 1 1, Demo 1 -1|+1 Max Bomb Combo Stacks|5 Micro-Converter",
"Distraction||Looker 0 0, Demo 0 -2, Demo 0 -4, Looker 1 -3|Focus lobs Buzz Bomb|5 Field Dice",
"Double Time||Stubborn* 0 0, Digital* 1 1, Looker* 1 -1|All Ability Tokens have a 10% chance to lob copies of themselves; x0.5 Ability Token Lifespan|5 Jelly Beans",
"Duping Dippers|Ability Rate|Digital 0 0, Shy 1 1, Basic 1 -1|Bees lob one of their abilities when sipping from a Planter|1 Caustic Wax",
"Emboldening Song||Bumble 0 0, Buoyant 0 -2, Music 1 -3|Melody grants +25% Capacity|5 Whirligig",
"Epic Jugglers|Ability Rate|Commander 0 0, Exhausted 0 -2, Frosty 0 -4, Shocked 0 -6|+10% Lob Pollen; +10% Unique Lob Instant Conversion; +100% Epic Bee Ability Rate; Epic Bees lob Abilities instead of making Ability Tokens|1 Loaded Dice",
"Epic Squad||Bubble 0 0, Riley 1 1, Honey 2 0, Bucko 3 1, Fire 4 0|+20% Epic Bee Pollen|1 Star Jelly",
"Epic Winners||Frosty* 0 0, Commander* 1 1, Honey* 2 0, Exhausted* 3 1, Rage* 4 0|Epic Bees have a 5% chance to lob Inspire when gathering|1 Star Jelly",
"Evapor-Hate||Cool 0 0, Demon 1 1, Bucko 2 2|Blue Boost grants +5% Unique Instant Conversion per Stack|5 Micro-Converter",
"Explosively Cool||Cool 0 0, Bomber 1 -1, Cool 2 0|+10% chance for Blue Boost to lob Buzz Bomb|2 Blue Extract",
"Extra Oomphers||Rascal* 0 0, Ninja* 0 -2, Frosty* 1 -1|+25% Bomb Pollen|2 Hard Wax",
"Fast Fetchers|Movespeed|Hasty 0 0, Puppy 1 -1, Demo 2 -2|+50% Lob Pollen; +25% Lob Speed|3 Oil",
"Feel The Force|Gather Amount|Lion 0 0, Ninja 1 3, Bomber 1 1|+25% Bomb Pollen; +25% Unique Instant Bomb Conversion|5 Micro-Converter",
"Fertile Fields|Gather Amount|Basic 0 0, Bear 1 1, Festive 2 2, Fuzzy 3 3|+1 Max Field Boost Stacks|1 Glitter",
"Fervent Wish|Ability Rate|Spicy* 0 0, Fire* 0 -2, Diamond* 1 -3, Spicy* 2 -2|+10% Dark Flame Pollen; Dark Flames have a 5% chance to summon a Shooting Star when spawned|1 Caustic Wax",
"Fighter Jet|Movespeed|Vector* 0 0, Precise* 1 -1, Carpenter* 1 -3, Commander* 1 -5, Vector* 2 0|+10% White Pollen; +10% White Field Capacity; +10% Unique Instant Conversion; Triangulates lob Buzz Bomb+|1 White Balloon",
"Flames of Fury|Critical Chance|Spicy* 0 0, Rage* 1 1, Spicy* 2 0|+10% Flame Pollen; Inferno lobs Rage; Rage grants +10% Flame Pollen per stack|3 Red Balloon",
"Fleeting Focus|Ability Rate|Baby 0 0, Hasty 1 3, Looker 1 1|+2 Max Focus Stacks; x0.5 Focus Duration|5 Whirligig",
"Fleeting Marks|Movespeed|Carpenter* 0 0, Precise* 1 -1, Vector* 2 2, Hasty* 2 0|+2 Max Pollen Mark Stacks; +2 Max Honey Mark Stacks; x0.75 Pollen Mark Duration; x0.75 Honey Mark Duration|20 Whirligig",
"Fleeting Tune||Exhausted 0 0, Hasty 0 -2, Music 1 -3|Melody grants an additional +50% Critical Power; x0.5 Melody Duration|2 Oil",
"Floating Wish|Ability Rate|Buoyant* 0 0, Tadpole* 0 -4, Shocked* 1 -1, Bumble* 1 -3|+10% Capacity; Hitting a Balloon with a Tidal Wave spawns a Shooting Star|1 Black Balloon",
"Flow State|Energy|Music* 0 0, Commander* 1 -1, Looker* 2 -2|+10% Focus Duration|1 Purple Potion",
"Flower Power||Fuzzy* 0 0, Shy* 0 -2, Baby* 1 -1, Shy* 2 0, Fuzzy* 2 -2|Blooms may summon a Shooting Star. Chance increases with Bloom level.|3 Bloom Shaker",
"Forest Fire||Demon 0 0, Bear 1 1, Fire 2 0|Bear Morphs grant +25% Unique Instant Conversion; Bear Morph grants +25% Flame Pollen|3 Hard Wax",
"Forever Young|Ability Rate|Basic* 0 0, Diamond* 1 3, Basic* 1 1, Baby* 1 -1, Basic* 2 0|Gifted Basic Bees with Ability Rate Mutations lob Inspire when gathering; x0.75 Pollen; x0.75 Inspire Duration; x0.75 Lob Size|1 Swirled Wax",
"Frisbee Team||Bucko 0 0, Commander 1 1, Puppy 2 0|+20% chance for Blue Boost to lob Buzz Bomb|1 Atomic Treat",
"Frog's Farewell|Gather Amount|Tadpole 0 0, Tadpole 0 -2, Bomber 1 1, Tadpole 1 -1|+10% Bubble Pollen; +10% Bomb Pollen; Frogs lob Blue Bomb+ when they despawn; Gifted Frogs have a 5% chance to lob Inspire when they despawn|1 Swirled Wax",
"Furry Frenzy||Fuzzy 0 0, Bear 1 1, Lion 2 0|+20% chance for Buzz Bomb to lob Buzz Bomb|1 Bloom Shaker",
"Furry Friends||Tabby 0 0, Bear 1 -1, Puppy 2 0|+10% Event Bee Pollen; +10% Capacity|1 Smooth Dice",
"Fusion Bomb||Bubble 0 0, Bomber 1 1, Fire 2 0|+20% Unique Instant Bomb Conversion; +20% Bomb Pollen|1 Swirled Wax",
"Getting Revenge||Vector 0 0, Precise 0 -2, Bucko 1 -1|+15% White Pollen; +15% Red Pollen; +5% Unique Instant Conversion; -30% Blue Pollen|10 Stinger",
"Goo Unit||Honey 0 0, Brave 1 1, Gummy 2 2|+5% Honey Per Goo; +5% Honey From Tokens|25 Gumdrops",
"Gotta Go Fast|Movespeed|Hasty 0 0, Ninja 1 1, Lion 2 2|+1% Bee Movespeed; +5% Bee Attack Speed|3 Oil",
"Greyscale||Brave 0 0, Vector 1 -1, Shy 2 -2|+10% White Pollen; +10% White Field Capacity; +10% Bomb Pollen|1 Tropical Drink",
"Gummy Force||Precise* 0 0, Commander* 0 -2, Gummy* 1 1, Bomber* 1 -3|+5% Honey Per Goo; Bombs lob Globs|3 Glue",
"Happy Cat||Tabby* 0 0, Fuzzy* 1 1, Rascal* 1 -1|Scratch Pollinates flowers; Scratch lobs Inspire|1 Atomic Treat",
"Hateful Heart||Bumble 0 0, Demon 1 1, Demon 1 -1|+20% Red Field Capacity|5 Micro-Converter",
"Hive Hustle|Convert Rate|Honey 0 0, Basic 1 1, Festive 1 -1|x1.2 Convert Rate at Hive|3 Enzymes",
"Honey Buds||Shy 0 0, Honey 1 -1, Stubborn 1 -3|+10% Honey From Tokens; Blooms lob Honey Gift|3 Enzymes",
"Honey Fountain||Carpenter 0 0, Honey 1 3, Stubborn 1 1|Honey Marks lob Honey Gift when first activated|3 Oil",
"Hot Air Balloon||Fire* 0 0, Demon* 0 -2, Buoyant 1 1, Fire* 2 0|Balloons over Flames lob 1 Buzz Bomb every 5 seconds; x1.2 Hive Balloon Convert Rate|3 Red Balloon",
"Hot Potato||Fire* 0 0, Demon* 0 -2, Demon* 1 -1, Fuzzy* 1 -3|Fuzz Bombs lob Inferno|3 Red Extract",
"Hot Shot||Demon 0 0, Crimson 1 1, Precise 2 2|+5% Critical Power; +15% Unique Instant Red Conversion|3 Red Extract",
"Hyper Pop|Energy|Stubborn* 0 0, Tadpole* 0 -2, Music* 1 -3|Melody grants +20% Bubble Pollen; Melody spawns 2 Bubbles on the field|5 Pink Balloon",
"I Want My Honey And I Want It Now|Convert Rate|Honey* 0 0, Diamond* 1 1, Stubborn* 1 -1, Gummy* 2 0|+10% Honey From Tokens; x1.2 Convert Rate|3 Enzymes",
"Imploders||Bubble 0 0, Commander 1 1, Hasty 1 -1|+10% Bomb Pollen; +10% Bubble Pollen|5 Field Dice",
"Inciner-Hate||Photon 0 0, Demon 0 -2, Demon 0 -4|+20% Unique Instant Conversion|5 Micro-Converter",
"Instant Gratification|Instant Conversion|Honey* 0 0, Precise* 1 1, Vector* 1 -1, Demon* 2 0|+10% White Pollen; +10% Unique Instant Conversion; +10% Honey From Instant Conversion|1 Caustic Wax",
"Jugglers||Bomber 0 0, Puppy 0 -2, Bomber 0 -4|+1 Lob Bounce; Fetch lobs Buzz Bomb|1 Atomic Treat",
"King Of Fighters|Attack|Lion* 0 0, Rage* 0 -2, Brave* 0 -4|+1 Bee Attack|10 Stinger",
"Knock On Wood||Carpenter 0 0, Basic 1 3, Commander 1 1|+10% Bomb Pollen; Catching a Coconut lobs a Buzz Bomb+|10 Coconut",
"Leader's Wish||Bucko* 0 0, Carpenter* 0 -2, Commander* 1 1, Riley* 2 0, Lion* 2 -2|x1.2 Tool Pollen; Every 40th Collector Swing spawns a Shooting Star|3 Glue",
"Leafy Landmines||Looker 0 0, Bomber 0 -2, Rascal 1 -1|Leaves lob Buzz Bomb+|3 Jelly Beans",
"Legendary Squad||Music 0 0, Lion 1 1, Baby 2 0, Ninja 3 1, Carpenter 4 0|+20% Legendary Bee Pollen|1 Star Jelly",
"Lickity Split||Bomber 0 0, Tadpole 1 -1, Demo 2 -2, Buoyant 3 -3|+25% Unique Instant Bomb Conversion; Frogs lob Buzz Bomb+ when they lick a Balloon|1 Black Balloon",
"Limit Breakers||Windy 0 0, Diamond 0 -2, Shy 1 -1|+1 Max Color Boost Stacks|1 Glitter",
"Liquid Gold||Diamond* 0 0, Honey* 1 3, Tadpole* 1 1|+1 Lob Field Boundary Bounce; Golden Bubbles lob Honey Gift|2 Oil",
"Little Legion||Stubborn 0 0, Hasty 1 3, Brave 1 1, Bomber 2 0|+1 Bee Attack|5 Stinger",
"Lobbing Links||Rage 0 0, Music 1 -1, Exhausted 1 -3, Shocked 2 0|Token Link lobs Buzz Bomb|5 Whirligig",
"Lobflation||Honey 0 0, Buoyant 0 -2, Buoyant 1 1|+10% Capacity; +25% Lob Size|1 White Balloon",
"Locked In||Looker 0 0, Photon 1 1, Precise 2 2|+1 Max Focus Stacks|1 Tropical Drink",
"Loose Tooth|Critical Chance|Shocked 0 0, Lion 1 1, Lion 1 -1|+1 Lion Bee Attack; Lion Bee has a tiny chance to lob a Stinger when attacking (increases with bee lvl)|10 Stinger",
"Lucky Stars||Diamond* 0 0, Baby* 1 1, Festive* 1 -1, Honey* 2 0|+10% Loot Luck|1 Star Jelly",
"Malice||Vicious 0 0, Demon 0 -2, Demon 1 -3|+25% Unique Instant Bomb Conversion|10 Stinger",
"Meal Replacement|Convert Rate|Honey 0 0, Rad 0 -2, Fuzzy 1 1|+5% Satisfying Nectar|1 Satisfying Vial",
"Melting Malice||Demon* 0 0, Demon* 1 -1, Demon* 2 0|+20% Unique Instant Conversion|3 Hard Wax",
"Melting Point|Convert Rate|Frosty 0 0, Honey 1 -1, Demon 2 -2|+20% Unique Instant Conversion|5 Soft Wax",
"Microboosters||Cool 0 0, Basic 1 -1, Rad 2 0|+5% Pollen|3 Field Dice",
"Mischief Maker||Rascal 0 0, Rascal 0 -2, Rascal 1 -1|+1 Lob Bounce; Defeating an enemy on a field lobs a Red Bomb|1 Red Balloon",
"Molotovers||Rascal 0 0, Demo 1 -1, Demon 2 0|+20% chance for Red Bomb to lob Red Bomb|1 Loaded Dice",
"Money Mark||Honey 0 0, Stubborn 0 -2, Honey 0 -4|Pollen Marks lob Honey Gift when first activated|10 Honeysuckle",
"My Mixtape||Fire 0 0, Spicy 0 -2, Music 1 -3|Melody has a 5% chance to lob Inferno|3 Red Balloon",
"Myth-O-Logy||Tadpole 0 0, Precise 0 -2, Vector 1 1, Fuzzy 1 -3, Spicy 2 0, Buoyant 2 -2|x1.1 Capacity; Mythic Bees have a 5% chance to lob copies of their ability when spawning an Ability Token|1 Super Smoothie",
"Mythic Trio||Tadpole 0 0, Vector 1 -1, Spicy 2 0|+5% Mythic Bee Pollen|1 Super Smoothie",
"Natural Disaster||Demo 0 0, Windy 1 3, Demon 1 1|Tornado lobs Buzz Bombs+|5 Stinger",
"Nectar Of The Gods|Convert Rate|Shy* 0 0, Fuzzy* 1 1, Shy* 2 0|+5% Nectar|1 Nectar Shower Vial",
"Normies||Brave 0 0, Bumble 0 -2, Bomber 0 -4, Stubborn 0 -6, Hasty 0 -8|+10% Pollen; +10% Capacity|5 Field Dice",
"On The Mark||Carpenter* 0 0, Carpenter* 1 1, Fuzzy* 2 2|Hitting a Mark with a Petal Shuriken, Gummyball, or Tidal Wave lobs Buzz Bomb|3 Glue",
"Out Of Reach||Exhausted* 0 0, Shocked* 0 -2, Rage* 1 1|+25% Lob Pollen; Token Link no longer collects Tokens; Token Link lobs Buzz Bomb+ twice|1 Atomic Treat",
"Peekaboo||Shocked 0 0, Baby 1 -1, Looker 2 -2|Baby Love lobs Buzz Bomb|5 Field Dice",
"Pentamarks|Gather Amount|Stubborn* 0 0, Vector* 0 -2, Basic* 1 -1, Vector* 2 0, Hasty* 2 -2|+5% Mark Ability Pollen; Catching 5 or more Marks in a Triangulate spawns a Shooting Star|1 Loaded Dice",
"Petals in the Wind||Shy* 0 0, Fuzzy* 0 -2, Windy* 1 1|Blooms have a 5%-75% chance to lob White Boost. Chance increases with Bloom Level.|1 Bloom Shaker",
"Popular Pupil||Cool 0 0, Cool 1 1, Cobalt 2 2|+20% Instant Blue Bomb Conversion|3 Blue Extract",
"Prairie Dogs||Puppy 0 0, Commander 0 -2, Looker 0 -4|Fetch lobs Focus|1 Atomic Treat",
"Pre-Workout|Attack|Fuzzy 0 0, Lion 1 3, Rage 1 1|+5% Invigorating Nectar|1 Invigorating Vial",
"Puddle Buddies||Bumble 0 0, Bubble 1 -1, Tadpole 2 -2, Cool 3 -3|+10% Blue Field Capacity; +10% Blue Pollen|3 Blue Extract",
"Pyronado||Demon 0 0, Fire 1 3, Windy 1 1, Spicy 2 0|Flames hit by Tornado lob Red Bombs|1 Atomic Treat",
"Quick Converters|Convert Rate|Honey 0 0, Diamond 0 -2, Brave 0 -4|x1.1 Convert Rate|5 Enzymes",
"Rare Squad||Brave 0 0, Cool 1 1, Stubborn 2 0, Rad 3 1, Looker 4 0|+20% Rare Bee Pollen|1 Star Jelly",
"Rascal Traps||Shy 0 0, Rascal 0 -2, Basic 1 -1|+1 Lob Field Boundary Bounce; +10% Red Bomb Pollen; Blooms lob Red Bomb|1 Bloom Shaker",
"Ray Of Light||Fuzzy 0 0, Photon* 0 -2, Fuzzy 0 -4|Beamstorm fully Pollinates hit flowers|2 Glue",
"Reaction Time||Looker* 0 0, Bucko* 1 1, Stubborn* 1 -1, Hasty* 2 0|x1.25 Capacity; x0.5 Ability Token Lifespan|10 Whirligig",
"Red Buds||Shy 0 0, Rad 0 -2, Riley 0 -4|Blooms lob Red Boost|1 Bloom Shaker",
"Red Faction||Riley* 0 0, Precise* 0 -2, Rad* 1 1|+1 Max Red Boost Stacks|5 Red Extract",
"Red Handed||Shy 0 0, Bumble 0 -2, Shy 1 -1|+20% Red Field Capacity|3 Red Extract",
"Red Riches|Convert Rate|Diamond 0 0, Diamond 1 1, Riley 2 2|+10% Red Pollen; +10% Honey From Tokens; Honey Gift lobs Red Boost|3 Red Balloon",
"Red Team Go!||Rad 0 0, Rascal 1 -1, Riley 2 0|+15% Red Pollen|3 Blue Extract",
"Rest Azured|Gather Amount|Exhausted 0 0, Diamond 0 -2, Ninja 0 -4|+10% Blue Pollen; +10% Blue Bomb Pollen; +10% Bee Energy|1 Night Bell",
"Rock Star|Critical Chance|Vector* 0 0, Spicy* 0 -2, Buoyant* 0 -4, Music* 1 -3, Music* 1 -5|Melody grants +25% Super-Crit Power; Melody has a 50% chance to spawn a Shooting Star|1 Star Jelly",
"Safari||Hasty 0 0, Looker 1 -1, Shocked 2 0, Lion 3 -1|+10% Pollen|5 Field Dice",
"Secret Assault||Ninja 0 0, Ninja 0 -2, Ninja 1 1|Ninja Bees have a 50% chance to lob Blue Bomb when gathering|5 Stinger",
"Sensei's Speed||Brave 0 0, Ninja 1 1, Brave 2 0|+100% Brave Bee Attack Speed; +25% Brave Bee Movespeed; +2 Brave Bee Attack|5 Stinger",
"Shuriken Shards||Ninja* 0 0, Bubble* 1 1, Ninja* 2 2|Popping a Bubble with a Petal Shuriken or Tidal Wave lobs a Blue Bomb|3 Blue Extract",
"Sillies||Rascal 0 0, Basic 1 1, Bubble 2 2, Bumble 2 0|+25% Capacity|5 Jelly Beans",
"Sip Of Life|Gather Amount|Shy* 0 0, Gummy* 1 -1, Shy* 2 0|+5% Honey Per Goo; Bees have a 10% chance to lob Inspire when sipping from Planters|1 Ticket Planter",
"Sleepy-Time Tea|Convert Rate|Baby 0 0, Fuzzy 1 -1, Exhausted 1 -3|+5% Comforting Nectar|1 Night Bell",
"Snowball Fighters||Bumble 0 0, Frosty 1 1, Ninja 2 0|+20% chance for Blue Bomb to lob Blue Bomb|3 Blue Extract",
"Soda Sippers|Convert Rate|Stubborn 0 0, Bubble 0 -2, Fuzzy 1 -3|+5% Refreshing Nectar|1 Refreshing Vial",
"Spelunky Pup||Honey 0 0, Puppy 1 1, Rascal 2 0|Puppy Love lobs Treats|1 Atomic Treat",
"Sprout Slayers|Gather Amount|Lion 0 0, Riley 0 -2, Looker 0 -4|+10% Bee Gather Pollen; x2 Damage to Sprouts|3 Magic Bean",
"Static Fur|Gather Amount|Lion 0 0, Fuzzy 1 1, Basic 2 2|+25% Bee Gather Pollen; +25% Instant Bee Gather Conversion|3 Glue",
"Stuck In Our Ways||Stubborn 0 0, Demo 1 -1, Stubborn 2 -2|Pollen Marks lob Buzz Bomb+ when first activated|1 Glue",
"Super Rangers||Crimson* 0 0, Photon* 1 -1, Cobalt* 2 0|Photon Bee learns Colorless Pulse; Colorless Pulse lobs Red and Blue Pulse; +25% Instant Pulse Conversion|1 Super Smoothie",
"Swift Scooper||Hasty 0 0, Hasty 1 -1, Hasty 1 -3|+10% Collector Speed|3 Oil",
"TNT Time||Bomber 0 0, Demo 1 -1, Bomber 1 -3|+20% Bomb Pollen|3 Oil",
"Teddy Toss||Shy* 0 0, Bear* 1 1, Exhausted* 1 -1, Baby* 2 0|Bear Morph lobs Inspire|10 Jelly Beans",
"Tenuous Collaboration||Bucko 0 0, Rad 1 1, Cool 1 -1, Riley 2 0|Color Boosts grant +1% Pollen per stack; x0.75 Color Boost Duration|1 Purple Potion",
"The Accelerators||Rad* 0 0, Hasty* 1 -1, Cool* 2 0|Color Boosts grant an additional 10% Pollen of their color per stack; x0.5 Color Boost Duration|1 Purple Potion",
"The Defenders||Brave 0 0, Brave 1 1, Basic 1 -1|+2 Rare Bee Attack|5 Stinger",
"The Diligent|Gather Amount|Vector 0 0, Demon 0 -2, Fuzzy 0 -4|+50% Unique Instant Bee Gather Conversion|5 Micro-Converter",
"The Furious|Critical Chance|Precise* 0 0, Rage* 1 1, Rage* 1 -1|Rage grants +1% Super Crit Chance per stack|3 Hard Wax",
"The Handsome||Honey 0 0, Honey 1 -1, Honey 2 -2|Honey Gift has a 75% chance to lob Honey Gift|25 Honeysuckle",
"The Infants||Baby* 0 0, Tadpole* 0 -2, Puppy* 0 -4|+10% Baby Love Duration|1 Star Jelly",
"The Kindlers|Gather Amount|Shy* 0 0, Fire* 1 -1, Carpenter* 1 -3|Catching a Bloom Petal has a 50% chance to spawn a Flame on the field|3 Red Balloon",
"The Main Event||Tabby 0 0, Gummy 0 -2, Photon 1 1, Bear 1 -3, Puppy 2 0, Festive 2 -2|x1.05 Event Bee Pollen; x1.05 Bee Gather Pollen; x1.05 Capacity; x1.05 Convert Rate|1 Super Smoothie",
"The Non-Chalanters||Bucko 0 0, Cool 1 3, Cool 1 1, Cool 1 -1|+1 Max Blue Boost Stacks|3 Blue Extract",
"The Observed||Looker 0 0, Basic 0 -2, Looker 1 -1|+10% Critical Power|2 Oil",
"The Overclockers||Ninja* 0 0, Digital* 0 -2, Hasty* 0 -4|x2 Duped Ability Pollen; +50% Unique Instant Duped Ability Conversion; x0.5 Duped Ability Token Duration|1 Robo Pass",
"The Pluckers||Shy* 0 0, Tadpole 1 -1, Tadpole 1 -3, Stubborn* 2 -4|+10% Bubble Pollen; Catching a Bloom Petal spawns a Bubble on the field|5 Pink Balloon",
"The Radicals||Rad 0 0, Rad 0 -2, Rad 0 -4, Riley 1 -1|+1 Max Red Boost Stacks|3 Red Extract",
"The Sprinters|Ability Rate|Ninja 0 0, Shy 0 -2, Hasty 1 1|+2 Max Haste Stacks; x0.5 Haste Duration|5 Whirligig",
"The Synthesizers||Digital 0 0, Music 1 -1, Music 1 -3, Cool 2 -4|+20% Melody Duration|5 Micro-Converter",
"The Three Kings||Lion 0 0, Lion 0 -2, Lion 1 -1|+10% Pollen; +10% Capacity|100 Pineapple",
"The Undyed||Hasty 0 0, Brave 1 -1, Bomber 2 0|+10% White Pollen|5 Gumdrops",
"Timmy's Wish||Lion* 0 0, Lion* 1 3, Lion* 1 1|Lion Bees have a 10% chance to spawn a Shooting Star when gathering|1 Star Jelly",
"Tiny Dancers|Gather Amount|Precise 0 0, Baby 1 -1, Bomber 2 -2|+50% Lob Pollen; -40% Lob Size|1 Tropical Drink",
"Tis The Season||Frosty* 0 0, Festive* 1 1, Frosty* 1 -1, Frosty* 2 0|Festive Gift lobs Snowflakes (during Beesmas Only)|10 Snowflake",
"Tough Crowd||Looker 0 0, Commander 1 1, Rage 2 2|Focus has a 20% chance to lob Rage|5 Stinger",
"Traffic Jam||Rage 0 0, Stubborn 1 1, Stubborn 1 -1|+1 Max Rage Stacks|50 Strawberry",
"Traitor||Demon 0 0, Riley 1 -1, Bubble 2 -2|Bubbles have a 10% chance to lob Red Bomb|3 Hard Wax",
"Trampoline||Vector 0 0, Demo 0 -2, Vector 0 -4|+1 Lob Field Boundary Bounce; +10% Triangulate Pollen; Lobs bounce off of Triangulates|10 Coconut",
"Tri-Top Triad||Bucko* 0 0, Vector* 1 1, Riley* 2 0|Triangulates spawn a Shooting Star for every Red or Blue Boost they collect|1 Purple Potion",
"Tri-Toss||Vector 0 0, Demo 0 -2, Commander 1 -1|+10% White Pollen; Buzz Bombs collected with Triangulate lob Buzz Bomb+|1 Loaded Dice",
"Triangle Trap||Vector 0 0, Vector 1 3, Vicious 1 1, Vector 2 0|Enemies caught in a Triangulate are Impaled|10 Stinger",
"True Blue||Frosty 0 0, Diamond 0 -2, Bucko 1 -1, Cool 1 -3, Bubble 2 0, Ninja 2 -2|+10% Blue Pollen; +10% Blue Bomb Pollen; +10% Blue Field Capacity|3 Blue Extract",
"Unbelievable Bloat||Shocked 0 0, Bumble 1 1, Bumble 1 -1, Shocked 2 0|+20% Capacity|3 Pink Balloon",
"Unexpected Surprise|Critical Chance|Shy* 0 0, Buoyant 1 -1, Shocked* 2 0|+20% Capacity; Bombs have a 0.5% chance to lob Inspire|1 White Balloon",
"Viscous Bee|Attack|Honey 0 0, Vicious 1 -1, Honey 2 -2|+1 Blue Bee Attack; Honey Mark lobs Blue Bomb+|10 Stinger",
"Walk On The Wild Side||Spicy* 0 0, Lion* 0 -2, Vicious* 0 -4, Ninja* 1 -3, Music* 1 -5|x1.2 Capacity; Haste grants x1.05 Pollen per Stack; x0.5 Haste Duration|1 Caustic Wax",
"White Out|Instant Conversion|Vector 0 0, Fuzzy 1 -1, Bomber 2 -2|+20% Unique Instant Triangulate Conversion; +20% Unique Instant Bomb Conversion; Catching a lobbed Bomb has a 5% chance to lob White Boost|2 Glue",
"Winds Of Wealth||Diamond* 0 0, Windy* 0 -2, Honey* 0 -4|Honey Gift lobs White Boost|1 Glitter",
"Wish Upon A Star||Music* 0 0, Music* 0 -2, Music* 1 -3|Melody has a 25% chance to spawn a Shooting Star|1 Glitter",
"Wish Upon a Mark||Carpenter* 0 0, Cool* 0 -2, Shocked* 0 -4, Stubborn* 0 -6|+10% White Pollen; Standing in a Mark for 5 seconds spawns a Shooting Star|1 Glitter",
"Wishful Wealth||Honey* 0 0, Honey* 1 1, Honey* 2 2|Honey Gifts spawns a Shooting Star|50 Honeysuckle",
"Yellow Magic Orchestra||Honey 0 0, Hasty 0 -2, Music 1 -3|Melody grants +25% Honey From Tokens; Melody has a 25% chance to lob Honey Gift|3 Enzymes",
}
end a.bF=function()local ab=a.cache.bF if not ab then ab={c=aa()}a.cache.bF=ab end return ab.c end end do local function aa()
local ab = 1.5
local ac = 0.25
local ad = 0.12
local ae = 0.6
local af = 2
local ag = 45
local ah, ai = 9, 12
local aj = 4
local ak= { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Event = 5, Mythic = 6 }
local al= {
Red = { "Precise", "Spicy" },
Blue = { "Buoyant", "Tadpole" },
White = { "Fuzzy", "Vector" },
}
local function b(c, d)
local e = { Red = 0, Blue = 0, White = 0 }
local f, g, h, i, j = 0, math.huge, 0, 0, 0
for k, l in c do
e[l.Color] = (e[l.Color] or 0) + 1
f += l.Level
g = math.min(g, l.Level)
h = math.max(h, l.Level)
i += if l.Gifted then 1 else 0
j += if l.Mutated then 1 else 0
end
local k = #c
local l = if e.Red >= e.Blue then "Red" else "Blue"
local m = if l == "Red" then e.Blue else e.Red
local n = 0
for o, p in c do
n += if table.find(al[l], p.Type) then 1 else 0
end
local o = if k > 0 then e[l] / k else 0
local p = if n >= 2 then ad else ac
local q = "Mixed"
if o >= p and e[l] >= m * ab then
q = l
elseif k > 0 and e.White / k > ae then
q = "White"
end
return {
Bees = k,
Empty = math.max(d - k, 0),
Color = q,
Colors = e,
Average = if k > 0 then f / k else 0,
Lowest = if k > 0 then g else 0,
Highest = h,
Gifted = i,
Mutated = j,
}
end
local function c(d)
if #d <= aj then
return table.concat(d, ", ")
end
return `{table.concat(d, ", ", 1, aj)} and {#d - aj} more`
end
local function d(e, f)
local g= {}
if f.Bees == 0 then
return { "No bees found in your hive" }
end
if f.Empty > 0 then
table.insert(g, `Hatch eggs: {f.Empty} slots are empty`)
end
local h= {}
local i= {}
local j= {}
for k, l in e do
h[l.Type] = true
j[l.Type] = l.Rarity
if l.Gifted then
i[l.Type] = true
end
end
local k = {}
for l, m in al[f.Color] or {} do
if not h[m] then
table.insert(k, `{m} Bee`)
end
end
if #k > 0 then
table.insert(g, `Missing for a {f.Color} hive: {c(k)}`)
end
if f.Color == "Red" and f.Bees >= ag then
for l, m in al.Red do
local n = 0
for o, p in e do
n += if p.Type == m then 1 else 0
end
if n > 0 and n < ah then
table.insert(g, `Red hive guides use {ah} to {ai} {m} Bees, you have {n}`)
end
end
end
local l = {}
for m, n in e do
if n.Level <= f.Average - af then
table.insert(l, n)
end
end
table.sort(l, function(m, n)
if m.Level ~= n.Level then
return m.Level < n.Level
end
return m.Y < n.Y or m.Y == n.Y and m.X < n.X
end)
if #l > 0 then
local m = {}
for n, o in l do
m[n] = `{o.Type} {o.Level} (column {o.X}, row {o.Y})`
end
table.insert(g, `Feed treats to your weakest: {c(m)}`)
end
if f.Color == "Red" or f.Color == "Blue" then
local m = if f.Color == "Red" then "Blue" else "Red"
local n = {}
for o, p in e do
if p.Color == m and p.Rarity ~= "Event" then
table.insert(n, `{p.Type} (column {p.X}, row {p.Y})`)
end
end
if #n > 0 then
table.insert(g, `{m} bees that don't fit a {f.Color} hive: {c(n)}`)
end
end
local m = {}
for n in h do
if not i[n] then
table.insert(m, n)
end
end
table.sort(m, function(n, o)
local p, q = ak[j[n] ] or 0, ak[j[o] ] or 0
if p ~= q then
return p > q
end
return n < o
end)
if #m > 0 then
table.insert(g, `No gifted one yet: {c(m)}`)
end
if f.Mutated == 0 then
table.insert(g, "No mutations yet: Neonberries and Bitterberries can give them")
end
return g
end
local function e(f, g)
if type(f) ~= "table" or type(g) ~= "table" then
return f == g
end
for h, i in f do
if g[h] ~= i then
return false
end
end
for h, i in g do
if f[h] ~= i then
return false
end
end
return true
end
local function f(g, h)
local i = {}
for j, k in g do
if h[j] ~= nil and not e(h[j], k) then
table.insert(i, j)
end
end
table.sort(i)
return i
end
return {
Summarize = b,
Advice = d,
Changes = f,
}
end a.bG=function()local ab=a.cache.bG if not ab then ab={c=aa()}a.cache.bG=ab end return ab.c end end do local function aa()
local ab= {
Red = {
Options = {
precise = true,
precise_mark = false,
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
["Red Boost"] = true,
["Blue Boost"] = true,
Focus = true,
Haste = true,
Melody = true,
Inspire = true,
["Baby Love"] = true,
["Flame Fuel"] = true,
Inferno = true,
["Mark Surge"] = true,
Scratch = true,
["Festive Mark"] = true,
["Festive Gift"] = true,
["Festive Blessing"] = true,
["Beesmas Cheer"] = true,
["Mythic Egg"] = true,
["Gifted Mythic Egg"] = true,
["Gifted Diamond Egg"] = true,
["Star Treat"] = true,
["Star Jelly"] = true,
Turpentine = true,
["Marshmallow Bee"] = true,
},
convert_honey = true,
convert_honey_at = 100,
convert_after_boost = true,
boosters_first = true,
amulet_prefer = { ["Red Pollen"] = true },
lobs = true,
lobs_inspire_prio = 8,
lobs_inferno_prio = 6,
lobs_rage_prio = 5,
lobs_target_practice_prio = 5,
lobs_mark_surge_prio = 5,
lobs_flame_fuel_prio = 4,
lobs_red_boost_prio = 4,
lobs_focus_prio = 4,
lobs_token_link_prio = 4,
lobs_triangulate_prio = 3,
lobs_melody_prio = 3,
lobs_haste_prio = 3,
lobs_festive_gift_prio = 3,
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
return ab
end a.bH=function()local ab=a.cache.bH if not ab then ab={c=aa()}a.cache.bH=ab end return ab.c end end do local function aa()
local function ab(ac)
local ad = {}
for ae in string.gmatch(ac, "[^,]+") do
local af, ag = string.match(ae, "(%a+) ?(%d*)")
table.insert(ad, { Bee = af , Count = tonumber(ag) or 1 })
end
return ad
end
local ac= {
["Red Meta"] = {
Color = "Red",
About = "The hive red guides start with",
Bees = ab[[Precise 11,Spicy 11,Vector 9,Riley 2,Carpenter 3,Rad,Crimson,Photon,Tabby,Digital,Bear,Stubborn,Basic,Shocked,Lion,Baby 2,Tadpole 2]]
,
},
["Red Combos"] = {
Color = "Red",
About = "Red Meta with room for 8 combos, new and not measured",
Bees = ab[[Precise 11,Spicy 11,Vector 8,Riley,Rad,Rage,Fire,Diamond,Bucko,Demon,Crimson,Carpenter,Looker,Fuzzy,Bumble,Tadpole,Photon,Tabby,Digital,Bear,Basic,Shocked,Baby]]
,
Combos = {
{ Bee = "Spicy", Count = 2, Mutation = "Critical Chance" },
{ Bee = "Rage", Count = 1, Mutation = "Critical Chance" },
{ Bee = "Spicy", Count = 2, Mutation = "Ability Rate" },
{ Bee = "Fire", Count = 1, Mutation = "Ability Rate" },
{ Bee = "Diamond", Count = 1, Mutation = "Ability Rate" },
},
},
["Red Endgame"] = {
Color = "Red",
About = "For 13 beequips and more, with two Honey Mark Smileys",
Bees = ab[[Precise 11,Spicy 12,Vector 11,Riley 2,Carpenter,Rad,Crimson,Photon,Tabby,Digital,Bear,Stubborn,Basic,Commander,Baby 2,Tadpole 2]]
,
},
["Red Robo Bear"] = {
Color = "Red",
About = "Vector Bees for the Robo Bear Challenge",
Bees = ab[[Precise 10,Vector 14,Spicy 5,Tadpole 5,Riley,Brave,Carpenter,Commander,Rage,Lion,Music,Stubborn,Hasty,Buoyant,Basic,Tabby,Digital,Bear,Windy,Vicious]]
,
},
["Blue Meta"] = {
Color = "Blue",
About = "The blue hive without alts",
Bees = ab[[Buoyant 15,Tadpole 8,Music 3,Diamond 10,Bucko,Ninja,Bubble,Commander,Bumble,Cool,Exhausted,Looker,Stubborn,Basic,Bear,Festive,Tabby,Puppy]]
,
},
["White Meta"] = {
Color = "White",
About = "The usual white hive, one slot is free",
Bees = ab[[Vector 19,Precise 7,Baby 4,Honey,Carpenter,Hasty,Music,Looker,Lion,Brave,Demo,Shocked,Commander,Stubborn,Basic,Digital,Gummy,Photon,Tabby,Windy,Puppy,Bear]]
,
},
}
local ad= {
Red = {
Mutations = {
Precise = { "Movespeed", "Attack", "Ability Rate", "Critical Chance", "Instant Conversion" },
Spicy = { "Ability Rate", "Attack", "Movespeed", "Convert Rate" },
Vector = { "Movespeed", "Ability Rate", "Instant Conversion" },
Digital = { "Gather Amount" },
Bear = { "Ability Rate" },
Tabby = { "Ability Rate", "Movespeed" },
Any = { "Movespeed", "Ability Rate" },
},
Beequips = {
{ Name = "Camphor Lip Balm", On = { "Stubborn", "Crimson" }, Want = "x1.06 Pepper Patch Pollen" },
{ Name = "Sweatband", On = { "Digital" }, Want = "24% Red Gather Amount, 1% Red Pollen" },
{ Name = "Pink Shades", On = { "Rad", "Basic" }, Want = "Super-Crit Power or Chance" },
{ Name = "Kazoo", On = { "Shocked" }, Want = "3% Critical Power or Super-Crit Power" },
{ Name = "Toy Horn", On = { "Crimson", "Lion" }, Want = "1% Ability Pollen" },
{ Name = "Toy Drum", On = { "Riley" }, Want = "2% Ability Pollen" },
{ Name = "Whistle", On = { "Commander", "Rage" }, Want = "Super-Crit Power" },
{ Name = "Paper Angel", On = { "Photon", "Shy" }, Want = "1% Ability Pollen" },
{ Name = "Paperclip", On = { "Hasty", "Fire" }, Want = "Token Link" },
{ Name = "Poinsettia", On = { "Tadpole" }, Want = "6% Red Pollen" },
{ Name = "Smiley Sticker", On = { "Spicy" }, Want = "Honey Mark" },
},
},
Blue = {
Mutations = {},
Beequips = {
{ Name = "Pinecone", On = { "Bear", "Bumble" }, Want = "15% Pine Tree Capacity, 8% Pine Tree Pollen" },
{ Name = "Camphor Lip Balm", On = { "Bubble" }, Want = "13% Bubble Pollen, Gold Bubble Pollen" },
{ Name = "Candy Ring", On = { "Diamond" }, Want = "5% Honey At Hive" },
{ Name = "Snow Tiara", On = { "Diamond", "Shocked" }, Want = "5% Blue Field Capacity" },
{ Name = "Elf Cap", On = { "Diamond" }, Want = "Honey At Hive" },
},
},
White = { Mutations = {}, Beequips = {} },
}
return { Goals = ac, Guides = ad }
end a.bI=function()local ab=a.cache.bI if not ab then ab={c=aa()}a.cache.bI=ab end return ab.c end end do local function aa()
local ab, ac = 5, 10
local ad= { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Event = 5, Mythic = 6 }
local ae= { Event = true, Mythic = true }
local function af(ag, ah)
return ag * 100 + ah
end
local function ag(ah)
return ah.Groups ~= nil and next(ah.Groups ) ~= nil
end
local function ah(ai, aj)
if ai.Gifted ~= aj.Gifted then
return ai.Gifted
elseif ag(ai) ~= ag(aj) then
return ag(ai)
elseif ai.Level ~= aj.Level then
return ai.Level > aj.Level
end
return af(ai.X, ai.Y) < af(aj.X, aj.Y)
end
local function ai(
aj,
ak,
al,
b
)
local c= {}
for d, e in aj do
local f = c[e.Type] or {}
c[e.Type] = f
table.insert(f, e)
end
local d, e = 0, 0
local f= {}
local g= {}
local h= {}
local i= {}
for j, k in ak.Bees do
local l = c[k.Bee] or {}
table.sort(l, ah)
e += k.Count
local m= {}
local n = 0
for o = 1, math.min(k.Count, #l) do
m[o] = l[o]
f[l[o] ] = true
n += if l[o].Gifted then 0 else 1
end
g[k.Bee] = m
d += #m
if #m < k.Count then
table.insert(h, { Bee = k.Bee, Count = k.Count - #m, Rarity = b(k.Bee) })
end
if n > 0 then
table.insert(i, { Bee = k.Bee, Count = n })
end
end
local j = {}
for k, l in { false, true } do
for m, n in h do
if (ae[n.Rarity] == true) == l then
table.insert(j, n)
end
end
end
local k= {}
for l, m in aj do
if not f[m] then
table.insert(k, m)
end
end
local function l(m)
local n = (ad[m.Rarity] or 0) * 10 + math.min(m.Level, 30) / 3
if m.Gifted then
n += 15
end
if ag(m) then
n += 15
end
if m.Color ~= ak.Color and m.Color ~= "White" and m.Rarity ~= "Event" then
n -= 10
end
return n
end
table.sort(k, function(m, n)
local o, p = l(m), l(n)
return if o == p then af(m.X, m.Y) < af(n.X, n.Y) else o < p
end)
local m= {}
for n, o in aj do
local p= {
Type = o.Type,
Level = o.Level,
Gifted = o.Gifted or f[o] == true,
Mutations = if o.Groups then table.clone(o.Groups) else {},
}
m[af(o.X, o.Y)] = p
end
local n= {}
local o= {}
local p = 1
for q, r in j do
for s = 1, r.Count do
local t = k[p]
if not t then
break
end
p += 1
table.insert(n, { X = t.X, Y = t.Y, Type = t.Type, Level = t.Level, With = r.Bee })
local u = af(t.X, t.Y)
o[u] = true
local v= { Type = r.Bee, Level = t.Level, Gifted = true, Mutations = {} }
m[u] = v
end
end
local q= {}
local r= {}
for s, t in ak.Combos or {} do
local u = t.Count
for v = 1, 2 do
for w = 0, ab * ac - 1 do
local y = m[af(w % ab + 1, w // ab + 1)]
if u == 0 then
break
end
local z = if y then y.Mutations else nil
if not y or not z or y.Type ~= t.Bee or r[y] then
continue
elseif z[t.Mutation] or v == 2 and not next(z ) then
r[y] = true
u -= 1
if not z[t.Mutation] then
z[t.Mutation] = true
local A = q[#q]
if A and A.Bee == t.Bee and A.Mutation == t.Mutation then
A.Count += 1
else
table.insert(q, {
Bee = t.Bee,
Count = 1,
Mutation = t.Mutation,
Combo = true,
})
end
end
end
end
end
end
for s, t in ak.Bees do
local u = al[t.Bee] or al.Any
if not u then
continue
end
local v = 0
for w, y in g[t.Bee] do
if not ag(y) and not r[m[af(y.X, y.Y)] ] then
v += 1
end
end
if v > 0 then
table.insert(q, { Bee = t.Bee, Count = v, Mutation = u[1], Combo = false })
end
end
return {
Have = d,
Total = e,
Missing = j,
Changes = n,
Plain = i,
Mutations = q,
Hive = m,
New = o,
}
end
local function aj(ak)
return if ak.Count > 1 then `{ak.Count} {ak.Bee}` else ak.Bee
end
local function ak(al, b)
if #al <= b then
return table.concat(al, ", ")
end
return `{table.concat(al, ", ", 1, b)} and {#al - b} more`
end
local function al(b, c, d)
local e = {}
local f, g, h = {}, {}, {}
for i, j in b.Missing do
local k = if j.Rarity == "Mythic" then h elseif j.Rarity == "Event" then g else f
table.insert(k, aj(j))
end
if #f > 0 then
table.insert(e, `Hatch: {ak(f, c)}`)
end
if #g > 0 then
table.insert(e, `Event bees: {ak(g, c)}`)
end
if #h > 0 then
table.insert(e, `Mythic bees: {ak(h, c)}`)
end
local i = {}
for j, k in b.Changes do
i[j] = `{k.Type} (column {k.X}, row {k.Y}) to {k.With}`
end
if d and #i > 0 then
table.insert(e, `Change: {ak(i, c)}`)
end
local j = {}
for k, l in b.Plain do
j[k] = aj(l)
end
if #j > 0 then
table.insert(e, `Make gifted: {ak(j, c)}`)
end
for k, l in { true, false } do
local m = {}
for n, o in b.Mutations do
if o.Combo == l then
table.insert(m, `{aj(o)} {o.Mutation}`)
end
end
if #m > 0 then
table.insert(
e,
`{if l then "Mutations for combos" else "Mutations"}: {ak(m, math.max(c - 1, 2))}`
)
end
end
return e
end
return { Compare = ai, Steps = al }
end a.bJ=function()local ab=a.cache.bJ if not ab then ab={c=aa()}a.cache.bJ=ab end return ab.c end end do local function aa()
local ab = a.bA()
local ac = a.b()
.ReplicatedStorage:FindFirstChild"BeeStats"local ad = ab(if ac then ac:FindFirstChild"BeeMutations"else nil)
return function(ae)
if type(ae) ~= "table" or type(ad) ~= "table" then
return nil
end
local af= {}
for ag in ae do
local ah = ad.GetMutationDef(ag)
if ah and ah.Group then
af[ah.Group] = true
end
end
return af
end
end a.bK=function()local ab=a.cache.bK if not ab then ab={c=aa()}a.cache.bK=ab end return ab.c end end do local function aa()a.g()
local ac = a.T()
local ad = a.k()
local ae = a.u().FieldNames
local af = a.b()
.HttpService
local ag = a.bG()
local ah = a.bH()
local ai = a.bg()
local aj = a.bI()
local ak = a.bJ()
local al = a.bK()
local b = "atlas/_hive_setup.json"
local c = 25
local function d()
local e= {}
local f = ((ac.Cache() )).Honeycomb
for g, h in if type(f) == "table" then f else {} do
local i = tonumber(string.sub(tostring(g), 2))
if not i or type(h) ~= "table" then
continue
end
for j, k in h do
local l = tonumber(string.sub(tostring(j), 2))
if not l or type(k) ~= "table" or not k.Type or k.Type == "Empty" then
continue
end
local m= ac.BeeTypes:Get(k.Type)
local n = if m then m.ColorType else nil
table.insert(e, {
X = i,
Y = l,
Type = k.Type,
Level = k.Lvl or 1,
Gifted = type(k.Traits) == "table" and table.find(k.Traits, "Gifted") ~= nil,
Color = if n == "Red" or n == "Blue" then n else "White",
Rarity = m and m.Rarity or "Common",
Mutated = type(k.Mutas) == "table" and next(k.Mutas) ~= nil,
Groups = al(k.Mutas),
})
end
end
return e
end
local function e()
local f= d()
local g = ((ac.Cache() )).UnlockedCells
local h = ag.Summarize(f, if type(g) == "number" then g else c)
return h, ag.Advice(f, h)
end
local function f()
local g = {}
for h in aj.Goals do
table.insert(g, h)
end
table.sort(g)
return g
end
local function g(h)
local i = h or ""
if not aj.Goals[i] then
local j = e().Color
i = `{if j == "Mixed" then "Red" else j} Meta`
end
local j = aj.Goals[i]
local k = aj.Guides[j.Color]
return i,
ak.Compare((d() ), j, k.Mutations, function(l)
local m= ac.BeeTypes:Get(l)
return m and m.Rarity or "Common"
end)
end
local function h(i)
local j = ah[i]
local k= table.clone(j.Options)
for l, m in j.Fields do
if ae[m] then
k.field = m
break
end
end
for l, m in j.Masks do
if table.find(ac.Cache().Accessories, m) then
k.convert_default_mask = m
break
end
end
return k
end
local function i()
local j = {}
for k, l in ai do
local m = `planters_nectar_{string.lower(l)}`
table.insert(j, m)
table.insert(j, m .. "_p")
table.insert(j, m .. "_min")
end
return j
end
local function j()
local k, l = pcall(function()
return if isfile(b) then af:JSONDecode(readfile(b)) else nil
end)
return if k and type(l) == "table" and next(l) then l else nil
end
local function k(l)
local m = h(l)
local n = ag.Changes(m, ad.Values )
if #n == 0 then
return 0, `Everything is already set for a {l} hive`
end
local o = j() or {}
local p = table.clone(n)
if table.find(n, "planters_nectar_preset") then
table.move(i(), 1, #ai * 3, #p + 1, p)
end
for q, r in p do
if o[r] == nil then
o[r] = ad.Values[r]
end
end
local q, r = pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(b, af:JSONEncode(o))
end)
if not q then
return 0, `Nothing changed, your settings could not be saved first: {r}`
end
for s, t in n do
ad.Set(t, m[t])
end
return #n, nil
end
local function l()
local m = j()
if not m then
return nil
end
local n = 0
local o = m.planters_nectar_preset
for p, q in m do
if ad.Defaults[p] ~= nil and p ~= "planters_nectar_preset" and ad.Set(p, q) then
n += 1
end
end
if type(o) == "string" and ad.Set("planters_nectar_preset", o, true) then
n += 1
ad.SaveConfig()
end
pcall(writefile, b, "{}")
return n
end
return {
List = d,
Resolve = h,
Read = e,
GoalNames = f,
ReadGoal = g,
Apply = k,
Undo = l,
}
end a.bL=function()local ab=a.cache.bL if not ab then ab={c=aa()}a.cache.bL=ab end return ab.c end end do local function aa()a.g()
local ac = a.T()
local ad = a.b()
local ae = a.bA()
local af = a.bB()
local ag = a.bC()
local ah = a.bD()
local ai = a.bE()
local aj= a.bF()
local ak = a.k()
local al, b = ak.State, ak.Values
local c = a.bL()
local d = a.bK()
local e = ad.ReplicatedStorage
local f = ad.LocalPlayer
local g = ae(e:FindFirstChild"HiveCombos")
local h = ae(e:FindFirstChild"HiveComboText")
local i = ae(e:FindFirstChild"StatModifiers")
local j = ae(e:FindFirstChild"SlotSwapper")
local function k(l)
local m= {}
if type(l) ~= "table" then
return m
end
for n, o in l do
local p = tonumber(string.sub(tostring(n), 2))
if not p or type(o) ~= "table" then
continue
end
for q, r in o do
local s = tonumber(string.sub(tostring(q), 2))
if s and type(r) == "table" and r.Type then
m[af.Key(p, s)] = {
Type = r.Type,
Level = r.Lvl or 1,
Gifted = type(r.Traits) == "table" and table.find(r.Traits, "Gifted") ~= nil,
Mutations = d(r.Mutas),
}
end
end
end
return m
end
local function l(m)
local n = {}
for o, p in m.Slots do
n[o] = { X = p[1], Y = p[2], Type = p[3], Gifted = (p ).Gifted }
end
return {
Name = m.PlainName or m.Name,
Level = m.Level or 1,
Mutation = m.Mutation,
Slots = n,
}
end
local function m(n)
local o = f.Honeycomb.Value
local p = if o then (o ):GetAttribute"HiveCombos"else nil
if p then
local q, r = g.DecodeShown(p)
if q == f.UserId and type(r) == "table" then
return r
end
end
return g.Resolve(n).Active
end
local n = 5
local o = 10
local p, q = 0.004, 0.0005
local r = 0.004
local function s(t)
local u = ((ac.Cache() )).UnlockedCells
if type(u) ~= "number" then
return
end
for v = 1, n do
for w = 1, o do
if (w - 1) * n + v > u then
t[af.Key(v, w)] = true
end
end
end
end
local function t()
return if g then g.GetVersion() else nil
end
local function u(v, w)
if not i then
return nil, nil
end
local y, z, A = pcall(function()
return i.Resolve(ac.Cache(), nil, v, i.ParamsTag(w))
end)
if not y or type(z) ~= "number" then
return nil, nil
end
return z, if type(A) == "number" then A else nil
end
local function v(w)
for y, z in if g then g.GetAll() else {} do
if not z.Hidden and (z.PlainName or z.Name) == w then
return z
end
end
return nil
end
local w= {}
for y, z in aj do
local A = ah.Read(z)
if A then
w[A.Name] = A
end
end
local y= {}
local z = 0
local A= {}
local B
local function C()
local D = if g then `{g.GetVersion()} {z}` else ""
if not g or D == B then
return A
end
B = D
local E= {}
local F, G= {}, {}
for H, I in g.GetAll() do
if I.Hidden then
G[af.ShapeKey(((l(I) )).Slots)] = true
else
F[I.PlainName or I.Name] = true
end
end
for H, I in w do
local J = if F[H] or y[H] then nil else af.FromGuide(I)
if J and G[af.ShapeKey(J.Slots )] then
E[H] = J
end
end
A = E
return E
end
local function D(E)
return C()[E] ~= nil
end
local function E(F)
y[F] = true
z += 1
end
local function F(G)
local H = {}
local I = ae(e:FindFirstChild"Runes")
if I then
for J, K in C() do
local L = {}
for M, N in K.Slots do
L[M] = { N.X, N.Y }
end
local M = I.ShapeFromSlots(L)
if M and M.Key == G then
table.insert(H, J)
end
end
table.sort(H)
end
return H
end
local G = 20
local H, I, J = "Mixed", 25, -math.huge
local K= {}
local function L()
if os.clock() - J < G then
return
end
J = os.clock()
K = {}
local M, N = pcall(c.Read)
if M then
H, I = N.Color, N.Bees
end
end
local function M(N)
L()
local O = K[N]
if O then
return O
end
local P = v(N)
local Q = w[N]
local R = 0
if P or Q then
local S= P or ah.Bonuses(Q.Gives)
R = ag.Score(S, {
Color = H,
Field = al.field,
Bees = I,
Slots = if P then #P.Slots else #Q.Slots,
Now = u,
})
if Q then
R += ah.Extra(N, Q.Gives, H)
end
end
K[N] = R
return R
end
local function N(O)
local P = v(O)
local Q = if P then nil else w[O]
if Q then
local R = table.clone(Q.Gives)
table.insert(R, `First time: {Q.Reward}. The recipe is from player guides`)
return R
elseif not P or not h then
return {}
end
local R, S = pcall(h.GetLines, P, false)
local T = {}
for U, V in if R and type(S) == "table" then S else {} do
if type(V.Text) == "string" then
table.insert(T, (string.gsub(V.Text, "^%[Hive Bonus%] ", "")))
end
end
return T
end
local function O()
local P = {}
for Q, R in if g then m(((ac.Cache() )).Honeycomb) else {} do
local S= g.Get(R.Name)
table.insert(P, S and S.PlainName or R.Name)
end
return P
end
local function P()
local Q = os.clock()
return function()
if os.clock() - Q > r then
task.wait()
Q = os.clock()
end
end
end
local Q = 15
local R
local S, T = "", -math.huge
local function U(V)
if not g then
return nil
end
local W = ((ac.Cache() )).Honeycomb
local X = `{tostring(W)} {g.GetVersion()} {z} {table.concat(O(), ",")}`
if R and not V and X == S and os.clock() - T < Q then
return R
end
local Y= {}
local Z= {}
local _ = {}
for am, an in m(W) do
local ao= g.Get(an.Name)
local ap = ao and ao.PlainName or an.Name
Z[ap] = true
table.insert(_, ap)
for aq, ar in an.Slots do
Y[af.Key(ar[1], ar[2])] = true
end
end
table.sort(_)
s(Y)
local am= g.GetAll()
local an = {}
for ao, ap in am do
if not ap.Hidden then
table.insert(an, l(ap))
end
end
local ao = #an
for ap, aq in C() do
table.insert(an, aq)
end
local ap = af.PlanAll(k(W), an, Y, Z, P())
S, T = X, os.clock()
R = {
Total = #am,
Known = ao,
Active = _,
Plans = ap,
Suggested = ag.Order(ap, M),
}
return R
end
local function am(an, ao)
local ap = U()
local aq = {}
for ar, V in if ap then ap.Plans else {} do
if #aq < ao and table.find(an, V.Name) then
table.insert(aq, af.Describe(V))
end
end
return aq
end
local function an()
return if j and j.Enabled ~= false then ac.Cache().Eggs[j.ItemName] or 0 else nil
end
local function ao()
local ap = {}
for aq, ar in if g then g.GetAll() else {} do
if not ar.Hidden then
table.insert(ap, ar.PlainName or ar.Name)
end
end
for aq in C() do
table.insert(ap, aq)
end
table.sort(ap)
return ap
end
local function ap(aq)
local ar = {}
for V, W in aq do
ar[V] = if type(W) == "table" then table.clone(W) else W
end
return ar
end
local function aq(ar)
local V= ac.BeeTypes:Get(ar)
local W = if V then V.ColorType else nil
return if W == "Red" or W == "Blue" then W else "White"
end
local function ar(V, W)
local X = ((ac.Cache() )).UnlockedCells
return (W - 1) * n + V > (if type(X) == "number" then X else n * o)
end
local function V(W)
return af.Picture(k(((ac.Cache() )).Honeycomb), W, aq, ar)
end
local function W(X)
local Y, Z = {}, {}
for _, as in k(((ac.Cache() )).Honeycomb) do
Y[as.Type] = (Y[as.Type] or 0) + 1
if as.Gifted then
Z[as.Type] = (Z[as.Type] or 0) + 1
end
end
local as= {}
for _ in C() do
if ag.Grade(M(_)) ~= "bad" then
local at = w[_]
table.insert(as, {
Name = _,
Missing = ag.TipMissing(at, function(au, av)
return (if av then Z else Y)[au] or 0
end),
Recipe = at,
})
end
end
table.sort(as, function(at, au)
local av, _ = M(at.Name), M(au.Name)
return if av == _ then at.Name < au.Name else av > _
end)
return table.move(as, 1, math.min(X, #as), 1, {})
end
local function as(at, au)
if not g then
return nil
end
local av = ((ac.Cache() )).Honeycomb
local X = {}
for Y, Z in g.GetAll() do
if not Z.Hidden then
table.insert(X, l(Z))
end
end
for Y, Z in C() do
table.insert(X, Z)
end
local Y= {}
for Z, _ in m(av) do
local aw= g.Get(_.Name)
Y[aw and aw.PlainName or _.Name] = true
end
local aw= {}
s(aw)
local Z= {}
for _, ax in X do
local ay = M(ax.Name)
Z[ax.Name] = if Y[ax.Name] and not au then math.max(ay, p) else ay
end
local ax = ai.Make(au or k(av), X, {
Worth = function(ax)
return Z[ax]
end,
Place = af.Place,
Locked = aw,
MaxSwaps = at,
SwapCost = q,
Pause = P(),
})
if not ax then
return nil
end
local ay = {}
for _ in Y do
local az = false
for aA, aB in ax.Combos do
az = az or aB.Name == _
end
if not az then
table.insert(ay, _)
end
end
table.sort(ay)
return { Combos = ax.Combos, Swaps = ax.Swaps, Worth = ax.Worth, Hive = ax.Hive, Lost = ay }
end
local function at(au, av)
return af.LayoutPicture(au.Hive , au.Combos , av, aq, ar)
end
local function au(av)
if not j then
return false
end
local aw= ac.Cache()
local ax = ap(aw.Honeycomb)
for ay, az in av.Swaps do
if j.Check(ax, aw.UnlockedCells, az.FromX, az.FromY, az.ToX, az.ToY) ~= true then
return false
end
local aA, aB = ax[`x{az.FromX}`], ax[`x{az.ToX}`]
local X, Y = `y{az.FromY}`, `y{az.ToY}`
aA[X], aB[Y] = aB[Y], aA[X]
end
return true
end
local av = "Best Suggestion"
local function aw()
local ax = U()
if not ax then
return nil, "Hive Combos are not in the game now"
end
local ay = b.combo_pick
if type(ay) ~= "string" or ay == av then
local az = (an() or 0) - al.combo_keep_swappers
local aA = math.min(if az > 0 then az else math.huge, al.combo_max_swaps)
local aB = af.Choose(ax.Suggested, aA, al.combo_allowed, {}, au)
or ax.Suggested[1]
return aB, if aB then nil else "No combo fits into your hive"
elseif table.find(ax.Active, ay) then
return nil, `{ay} is active already`
end
for az, aA in ax.Plans do
if aA.Name == ay then
return aA, nil
end
end
return nil, `{ay} does not fit next to your active combos`
end
local function ax(ay)
local az = k(((ac.Cache() )).Honeycomb)[af.Key(ay.FromX, ay.FromY)]
if not j or not az or az.Type ~= ay.Bee then
return false, "Changed"
end
local aA, aB, X, Y = ac.Event.SwapHiveSlots(ay.FromX, ay.FromY, ay.ToX, ay.ToY)
if aA ~= true then
return false, if type(aB) == "string" then aB else "Refused"
end
R = nil
if type(aB) == "number" then
ac.SetCache({ "Eggs", j.ItemName }, aB)
end
if type(X) == "table" then
ac.SetCache("Honeycomb", X)
end
if type(Y) == "table" then
ac.SetCache({ "Totals", "EggUses" }, Y)
end
return true, nil
end
local function ay(az)
local aA= {}
if g then
for aB, X in m(((ac.Cache() )).Honeycomb) do
local Y= {}
for Z, _ in X.Slots do
Y[af.Key(_[1], _[2])] = true
end
table.insert(aA, Y)
end
end
local aB= {}
for X, Y in if type(az) == "table" then az else {} do
local Z = tonumber((string.gsub(tostring(X), "%D", "")))
for _ in if Z and type(Y) == "table" then Y else {} do
local aC = tonumber((string.gsub(tostring(_), "%D", "")))
if Z and aC then
aB[af.Key(Z, aC)] = true
end
end
end
return function(aC)
return af.Share(aA, aB, aC[1], aC[2])
end
end
local function az()
local aA= {}
if g then
for aB, aC in m(((ac.Cache() )).Honeycomb) do
for X, Y in aC.Slots do
aA[af.Key(Y[1], Y[2])] = true
end
end
end
return aA
end
return {
BusySlots = az,
Version = t,
Active = O,
Summarize = U,
Closest = am,
Swappers = an,
Names = ao,
IsGuide = D,
GuideFailed = E,
GuidesOfShape = F,
Score = M,
Gives = N,
Picture = V,
Undiscovered = W,
MakeLayout = as,
LayoutPicture = at,
CanFinish = au,
BEST = av,
Picked = aw,
Swap = ax,
ShareWith = ay,
}
end a.bM=function()local ab=a.cache.bM if not ab then ab={c=aa()}a.cache.bM=ab end return ab.c end end do local function aa()
return {
Color3.fromRGB(255, 205, 60),
Color3.fromRGB(90, 235, 120),
Color3.fromRGB(90, 220, 255),
Color3.fromRGB(255, 130, 220),
Color3.fromRGB(255, 150, 60),
Color3.fromRGB(190, 150, 255),
Color3.fromRGB(235, 255, 130),
Color3.fromRGB(255, 255, 255),
} end a.bN=function()local ab=a.cache.bN if not ab then ab={c=aa()}a.cache.bN=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.T()
local ae = a.bM()
local af = a.bL()
local ag = a.bB()
.Key
local ah = "My Bees"
local ai
local aj = false
local function ak(al, am)
local an = ((ad.Cache() )).Honeycomb[`x{al}`]
local ao = if type(an) == "table" then an[`y{am}`] else nil
return if type(ao) == "table" then ao.Type else nil
end
local function al()
if aj then
return nil, "Still looking for a layout"
end
aj = true
local am, an, ao = pcall(function()
if ac.layout_from ~= ah then
local am, an = af.ReadGoal(ac.hive_goal)
local ao = ae.MakeLayout(math.huge, an.Hive )
if not ao then
return nil, "No combo fits into that hive"
end
local ap= {}
for aq in an.New do
ap[an.Hive[aq] ] = true
end
local aq= {}
for ar, as in ao.Hive do
aq[ar] = ap[as]
end
return { Layout = ao, New = aq, Goal = am }, nil
end
local am = ae.MakeLayout(ac.layout_swaps)
if not am then
return nil, "No useful combo fits with your bees. See what to get on the left"
end
local an= {}
for ao, ap in am.Swaps do
for aq, ar in { ag(ap.FromX, ap.FromY), ag(ap.ToX, ap.ToY) } do
local as = am.Hive[ar]
an[ar] = if as and as.Type ~= ak(ar // 100, ar % 100) then true else nil
end
end
return { Layout = am, New = an }, nil
end)
aj = false
if not am then
return nil, `Could not read your hive: {an}`
end
ai = an
return an, ao
end
local function am()
return ai
end
local function an()
ai = nil
end
local function ao()
return math.max((ae.Swappers() or 0) - ac.combo_keep_swappers, 0)
end
local function ap()
local aq = ai
if not aq then
return "Press Find The Best Layout first"
elseif aq.Goal then
return "This is the goal hive. Choose My Bees to build a layout now"
elseif #aq.Layout.Swaps == 0 then
return "Your bees are in this layout already"
elseif #aq.Layout.Swaps > ao() then
return `It takes {#aq.Layout.Swaps} Slot Swappers, {ao()} may be spent. Lower Most Swaps`
elseif not ae.CanFinish(aq.Layout) then
return "Your hive is another one now. Press Find The Best Layout again"
end
return nil
end
local function aq()
local ar = ap()
local as = ai
if ar or not as then
return ar or ""
end
local at = 0
for au, av in as.Layout.Combos do
at += if ae.IsGuide(av.Name) then 1 else 0
end
local au = if at > 0 then `. {at} of them are from player guides, not discovered yet` else ""
local av = as.Layout.Lost
local aw = if #av > 0 then `. Stops {table.concat(av, ", ")}` else ""
return `Spend {#as.Layout.Swaps} Slot Swappers for {#as.Layout.Combos} combos?{au}{aw}`
end
return {
Find = al,
Current = am,
Clear = an,
Problem = ap,
Question = aq,
}
end a.bO=function()local ab=a.cache.bO if not ab then ab={c=aa()}a.cache.bO=ab end return ab.c end end do local function aa()
local ab = a.bM()
local ac = a.aG()
local ad = a.bB()
.Describe
local ae = a.bL()
local af = a.bN()
local ag = ab.BEST
local ah = 10
local function ai(aj)
return ac.Label("", aj, { Wrap = true })
end
local function aj(ak)
return ac.Button(`Set Up For A {ak} Hive`, `hive_setup_{string.lower(ak)}`, {
Confirm = `Change your farming options to the ones for a {ak} hive? Undo puts yours back`,
})
end
local function ak()	local al, am = ab.Picked()
if not al then
return am or ""
end
local an = if ab.IsGuide(al.Name)
then ". Its bees are from player guides, the game shows them only after the discovery"
else ""
return `{ad(al)}. Spend them for it? The picture shows every swap{an}`
end
local function al()
return a.bO().Question()
end
local am= {
ac.Dropdown("Made Of", "layout_from", { "My Bees", "The Goal Hive" }, "My Bees", {
Width = 200,
Tooltip = [[My Bees can be built with Slot Swappers now. The Goal Hive shows where every bee should go once you have them]]
,
}),
ac.Slider("Most Swaps", "layout_swaps", 1, 50, 15, {
Tooltip = "Fewer swaps find a smaller layout close to the hive you have",
}),
ac.Button("Find The Best Layout", "layout_find"),
ac.Label("Press it to fit many combos into one hive.", "layout_text1", { Wrap = true }),
ai"layout_text2",
ac.HiveMap"layout_map",
}
for an = 1, ah do
table.insert(am, ac.Label("", `layout_combo{an}`, { Color = af[(an - 1) % #af + 1], Wrap = true }))
end
table.insert(am, ac.Button("List The Swaps", "layout_show"))
table.insert(am, ac.Button("Build This Layout", "layout_build", { Confirm = al }))
return ac.Tab("Hive", "rbxassetid://1472135114", {
ac.NavBar("Bees", {
ac.Folder("Your Hive", {
ac.Label("Reading your hive...", "hive_color"),
ac.Label("", "hive_levels"),
ac.Label("", "hive_gifted"),
ai"hive_combos",
}, { Enabled = true }),
ac.Folder("What To Improve", {
ai"hive_advice1",
ai"hive_advice2",
ai"hive_advice3",
ai"hive_advice4",
ai"hive_advice5",
ai"hive_advice6",
ac.Button("Read In Full", "hive_read"),
}, { Right = true, Enabled = true }),
ac.Folder("Farming Setup", {
ac.Label"Sets field, tokens, stars, RBC and nectars.",
ac.Label"Never turns on anything that spends items.",
aj"Red",
aj"Blue",
aj"White",
ac.Button("Undo Setup", "hive_undo"),
}, { Enabled = true }),
}),
ac.NavBar("Meta Hive", {
ac.Folder("Goal", {
ac.Dropdown("Work Towards", "hive_goal", nil, "Automatic", {
Width = 200,
Start = "Automatic",
Values = ae.GoalNames,
}),
ac.Label("Reading your hive...", "goal_have", { Wrap = true }),
ai"goal_about",
}, { Enabled = true }),
ac.Folder("What To Get", {
ai"goal_step1",
ai"goal_step2",
ai"goal_step3",
ai"goal_step4",
ai"goal_step5",
ai"goal_step6",
ai"goal_step7",
ac.Button("Read The Whole Plan", "goal_read"),
}, { Enabled = true }),
ac.Folder("Bee Changes", {
ai"goal_change1",
ai"goal_change2",
ai"goal_change3",
ai"goal_change4",
ai"goal_change5",
ai"goal_change6",
ac.Label"The weakest bee goes first. Nothing is",
ac.Label"hatched or fed for you, this is a list.",
}, { Enabled = true }),
ac.Folder("Beequips Of The Guides", {
ai"goal_beequip1",
ai"goal_beequip2",
ai"goal_beequip3",
ai"goal_beequip4",
ai"goal_beequip5",
ai"goal_beequip6",
ai"goal_beequip7",
ai"goal_beequip8",
ai"goal_beequip9",
ai"goal_beequip10",
ai"goal_beequip11",
}, { Enabled = true }),
ac.Folder("Whole Hive Combo Maker", am, { Right = true, Enabled = true }),
}),
ac.NavBar("Hive Combos", {
ac.Folder("Your Combos", {
ac.Label("Discovered: loading", "combo_known"),
ai"combo_active",
ac.Label("", "combo_swappers"),
ac.Button("Check Again", "combo_refresh"),
}, { Enabled = true }),
ac.Folder("Combo Suggestions", {
ac.Label("Nothing to suggest yet", "combo_plan1"),
ai"combo_plan2",
ai"combo_plan3",
ai"combo_plan4",
ai"combo_plan5",
ac.Button("What They Give", "combo_explain"),
}, { Enabled = true }),
ac.Folder("Worth Discovering", {
ai"combo_tip1",
ai"combo_tip2",
ai"combo_tip3",
ai"combo_tip4",
ai"combo_tip5",
ai"combo_tip6",
ai"combo_tip7",
ai"combo_tip8",
ai"combo_tip9",
ai"combo_tip10",
ac.Button("Read The Recipes", "combo_tips_read"),
}, { Enabled = true }),
ac.Folder("Combo Maker", {
ac.Dropdown("Combo", "combo_pick", nil, ag, { Width = 200, Start = ag, Values = ab.Names }),
ai"combo_pick_name",
ai"combo_pick_grade",
ai"combo_gives1",
ai"combo_gives2",
ai"combo_gives3",
ac.HiveMap"combo_map",
ac.Label"Yellow: the combo. White: where a bee left.",
ac.Label"(new): from player guides, not discovered yet.",
ac.Button("List The Swaps", "combo_show"),
ac.Button("Build This Combo", "combo_build", { Confirm = ak }),
}, { Right = true, Enabled = true }),
ac.Folder("Auto Combo", {
ac.Switch("Auto Build Combos", "combo_auto", false, {
Confirm = "Spend Slot Swappers and move bees automatically?",
ConfirmOn = "Enable",
Tooltip = "Goes to your hive and swaps bees until a new combo is active. Never breaks a running one",
}),
ac.Switch("Only Combos That Help My Hive", "combo_good_only", true, {
Tooltip = "Skips combos for other colors. Combos for an awake Rune are built anyway",
}),
ac.Switch("Also New Combos From Guides", "combo_guides", false, {
Tooltip = [[Combos you have not discovered, built like player guides show them. Their form is compared with the game first]]
,
}),
ac.Dropdown("Only These Combos", "combo_allowed", nil, nil, {
Multiple = true,
Width = 250,
Values = ab.Names,
}),
ac.Switch("Combos For Awake Runes First", "combo_runes", true),
ac.Slider("Most Swaps For One Combo", "combo_max_swaps", 1, 15, 5),
ac.Slider("Keep Slot Swappers", "combo_keep_swappers", 0, 50, 0),
}, { Right = true, Enabled = true }),
}),
})
end a.bP=function()local ab=a.cache.bP if not ab then ab={c=aa()}a.cache.bP=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = { "Sunflower Field", "Rose Field", "Bamboo Field" }
return ab.Tab("Beesmas", "rbxassetid://1436824376", {
ab.NavBar("Runes", {
ab.Folder("Rune Timers", {
ab.Label("Runes: loading", "rune_line1", { Wrap = true }),
ab.Label("", "rune_line2", { Wrap = true }),
ab.Label("", "rune_line3", { Wrap = true }),
ab.Switch("Notify When Ready", "rune_notify", true, {
Tooltip = "Tells you when a Rune wakes up and when an anomaly starts",
}),
}, { Enabled = true }),
ab.Folder("Automation", {
ab.Switch("Auto Activate Runes", "rune_auto", false, {
Tooltip = "Walks to a ready Rune when you have an active Hive Combo of its shape. Uses no items",
}),
ab.Switch("Change Runes That Don't Fit", "rune_change", true, {
Indent = true,
Tooltip = "A Rune without a combo for two hours can get another shape for free, which may fit yours",
ShowIf = { Id = "rune_auto" },
}),
ab.Dropdown(
"Allowed Runes",
"rune_fields_bl",
ac,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
ab.Switch("Farm Anomalies", "anomaly_farm", false, {
Tooltip = "Leaves for the field of an anomaly at once and farms it until it ends",
}),
ab.Switch("Farm In The Right Place", "anomaly_spot", true, {
Tooltip = "Stays near a Bramble, in the good light or near a Bamboo Shoot. Climbing up is still for you",
}),
ab.Dropdown(
"Allowed Anomalies",
"anomaly_fields_bl",
ac,
nil,
{ Field = true, Multiple = true, Blacklist = true }
),
}, { Right = true, Enabled = true }),
ab.Folder("Rune Shards", {
ab.Label("Rune Shards: loading", "shards_label"),
ab.Switch("Start Anomalies With Rune Shards", "shards_use", false, {
Confirm = "Use Rune Shards automatically? Every anomaly takes one",
ConfirmOn = "Enable",
Tooltip = "Goes to the field, uses one and farms the anomaly",
}),
ab.Dropdown("Field", "shards_field", ac, "Rose Field"),
ab.Slider("Minutes Between Two", "shards_every", 4, 120, 30),
ab.Slider("Keep Rune Shards", "shards_keep", 0, 100, 0),
ab.Button("Use One Now", "shards_now", {
Confirm = "Go to the field above and use one Rune Shard?",
}),
}, { Enabled = true }),
}),
})
end a.bQ=function()local ab=a.cache.bQ if not ab then ab={c=aa()}a.cache.bQ=ab end return ab.c end end do local function aa()
local ab = a.aG()
return ab.Tab("Combat", "", {
ab.Folder("Stick Bug", {
ab.Label("Free challenge: ...", "stick_line"),
ab.Switch("Join Stick Bug Challenge", "stick_bug", false, {
Tooltip = "Fights along in a challenge that runs, whoever started it",
}),
ab.Switch("Start With Free Entry", "stick_start", false, {
Tooltip = "Once in 36 hours, with his Translator. Tickets are never paid",
}),
ab.Switch("Break Defense Totems", "stick_totems", true, { ShowIf = { Id = "stick_bug" } }),
ab.Switch("Convert During The Challenge", "stick_convert", false, { ShowIf = { Id = "stick_bug" } }),
ab.Slider("Leave After Deaths", "stick_deaths", 1, 20, 5, { ShowIf = { Id = "stick_bug" } }),
ab.Switch("Auto Stick Bug Amulet", "amulet_stick", false),
ab.Switch("Auto Keep Old", "amulet_stick_old", false),
}, { Enabled = true }),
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
})
end a.bR=function()local ab=a.cache.bR if not ab then ab={c=aa()}a.cache.bR=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = {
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
"Stick Bug",
"Gummy Bear",
"Bee Bear",
}
return ab.Tab("Quests", "", {
ab.Folder("Plus", {
ab.Switch("Do Quests From Everyone", "quest_all_npcs", false, {
Tooltip = "Same as turning on every bear and bee. Beesmas quests also need Do Xmas Quests",
}),
ab.Switch("Auto Stick Bug", "quest_stickbug", false),
ab.Switch("Collect What Quests Count", "quest_anywhere", true, {
Tooltip = "Lobs, falling lights and coconuts, honey tokens, leaves, bubbles, flames and anomalies, in the field you farm",
}),
ab.Switch("Auto Give Presents", "presents_give", false, {
Tooltip = "Brings one Present to everybody who did not get one yet. They give an ornament for it",
}),
ab.Slider("Keep Presents", "presents_keep", 0, 20, 0, { Indent = true, ShowIf = { Id = "presents_give" } }),
ab.Dropdown("First Quest Giver", "quest_first_bear", ac, "Brown Bear", {
ShowIf = { Id = "quest_bear_priority" },
}),
ab.Switch("Give Stickers", "quest_give_stickers", true, {
Tooltip = "Some quests take stickers when they are claimed. Off: those are left for you",
}),
ab.Slider("Keep Treats", "quest_treats_keep", 0, 10000, 500, { ShowIf = { Id = "quest_level_bees" } }),
ab.Slider("Most Treats At Once", "quest_treats_most", 10, 10000, 1000, { ShowIf = { Id = "quest_treats" } }),
ab.Slider("Keep Royal Jelly", "quest_rj_keep", 0, 1000, 0, { ShowIf = { Id = "quest_rj" } }),
}, { Right = true, Enabled_D = true }),
ab.Folder("Left For You", {
ab.Label("Nothing is read yet", "quest_left1"),
ab.Label("", "quest_left2"),
ab.Label("", "quest_left3"),
ab.Label("", "quest_left4"),
ab.Label("", "quest_left5"),
}, { Right = true }),
})
end a.bS=function()local ab=a.cache.bS if not ab then ab={c=aa()}a.cache.bS=ab end return ab.c end end do local function aa()
local function ab(ac)
local ad= {}
for ae = 1, 6 do
local af = `Dapper Bundle {ae}`
local ag = ac[af]
if not ag or not ag.Packs or not ag.Cost or (ag.CycleCount or 0) >= (ag.CycleLimit or 1) then
continue
end
for ah, ai in ag.Packs do
local aj = if ai.File and ai.File.T then ai.File.T else ai.Type
if ai.Category == "Beequip" and aj then
local ak = { af, aj }
for al, am in ag.Cost do
table.insert(ak, `{am.Type or am.Category} {am.Amount or 1}`)
end
table.insert(ad, {
Bundle = af,
Beequip = aj,
Cost = ag.Cost,
Key = table.concat(ak, "|"),
})
break
end
end
end
return ad
end
local function ac(ad, ae, af, ag)
for ah, ai in ad do
local aj = ai.Amount or 1
if ai.Category == "Honey" then
if ae < aj then
return false
end
elseif ai.Category == "Eggs" and ai.Type then
local ak = if ai.Type == "Ticket" then ag else 0
if (af[ai.Type] or 0) - ak < aj then
return false
end
else
return false
end
end
return #ad > 0
end
local function ad(
ae,
af,
ag,
ah,
ai,
aj
)
for ak, al in ae do
if af[al.Beequip] and not ag[al.Key] and ac(al.Cost, ah, ai, aj) then
return al
end
end
return nil
end
return { Offers = ab, CanPay = ac, Pick = ad }
end a.bT=function()local ab=a.cache.bT if not ab then ab={c=aa()}a.cache.bT=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.T()
local ad = a.bw()
local ae = a.bT()
local af = a.bA()
local ag = a.b()
.ReplicatedStorage
local function ah(ai, aj)	return if ai then ai:FindFirstChild(aj) else nil
end
local ai = af(ah(ag:FindFirstChild"ShopTools", "CyclingShopTools"))
local aj = af(ah(ag:FindFirstChild"Beequips", "BeequipTypes"))
local function ak()
local al, am = pcall(function()
return ai.GetCache()
end)
return if al and type(am) == "table" then ae.Offers(am ) else {}
end
local function al()
local am= {}
pcall(function()
for an in aj.GetTypes() do
am[an] = true
end
end)
return am
end
local function am(an)
local ao = {}
for ap, aq in an do
local ar = if aq.Type then ac.EggTypes[aq.Type] else nil
local as = if aq.Category == "Honey" then "Honey" else if ar then ar.DisplayName else aq.Type
table.insert(ao, `{ad.FormatNum(aq.Amount or 1)} {as or "?"}`)
end
return table.concat(ao, ", ")
end
local function an()
local ao = {}
for ap, aq in ak() do
ao[ap] = `{aq.Beequip}: {am(aq.Cost)}`
end
local ap = ab.Notify
ap(
"Dapper Bear's Shop",
if #ao > 0 then table.concat(ao, "\n") else "No beequips for sale, or the game did not send them yet",
{ Type = "info", Duration = 12 }
)
end
return { Offers = ak, Names = al, Show = an }
end a.bU=function()local ab=a.cache.bU if not ab then ab={c=aa()}a.cache.bU=ab end return ab.c end end do local function aa()
local ab = a.aG()
local ac = a.bU()
return ab.Tab("Toys", "", {
ab.NavBar("Field Boosts", {
ab.Folder("Boosters", {
ab.Switch("Farm Boosted Field", "boosters_farm", false, {
Tooltip = "Farms an allowed field while it has more boost stacks than the chosen field",
}),
ab.Switch("Strong Boost Before Errands", "boosters_first", false, {
Tooltip = "With 2 or more boost stacks, mobs, planters, toys, claims and quests wait until the boost ends",
}),
ab.Slider("Keep Of Each Kind", "boosters_dice_keep", 0, 100, 0),
ab.Label"Rolls the allowed dice, 12 in 15 minutes at most.",
}),
}),
ab.NavBar("Boost Mode", {
ab.Folder("The Boost", {
ab.Label"Only runs when you press Start Boost on Home.",
ab.Label"Easy: Red Extract, Glue, Enzymes, Oil",
ab.Label"Medium: Purple Potion, Glitter, dice to x2",
ab.Label"Max: Super Smoothie, Glitter, dice to x4",
ab.Slider("Length (minutes)", "boost_length", 5, 60, 15, {
Tooltip = "The time starts when the field is ready. Glitter can be used again after 15 minutes",
}),
ab.Slider("Wait For Precision (seconds)", "boost_prepare", 0, 300, 90),
ab.Switch("Start With Precision x10", "boost_precision", true, {
Tooltip = "Only while Farm Precise is on",
}),
ab.Switch("Use The Field Booster First", "boost_booster", true, {
Tooltip = "It is free, but picks its field by luck: Pepper Patch 1 in 6 times",
}),
ab.Switch("Follow The Boost", "boost_follow", false, {
Tooltip = "Easy farms the field the booster picked. Medium and Max go to another field of its color when the dice gave it 2 more stacks than yours",
}),
}, { Enabled = true }),
ab.Folder("Dice And Drink", {
ab.Dropdown("Allowed Dice", "boost_dice", { "Field Dice", "Smooth Dice", "Loaded Dice" }, {
["Field Dice"] = true,
["Smooth Dice"] = true,
["Loaded Dice"] = true,
}, { Multiple = true }),
ab.Slider("Most Dice Per Boost", "boost_dice_most", 0, 50, 10),
ab.Slider("Drink Only From Field Boost", "boost_drink_from", 0, 4, 0, {
Tooltip = "Keeps the Purple Potion or Super Smoothie when the dice had no luck. 0 always drinks",
}),
}, { Enabled = true }),
ab.Folder("Extras", {
ab.Switch("Stingers For The Star Saw", "boost_stingers", true, {
Tooltip = "Only on Max, during a star, and only when you wear the Star Saw item",
}),
ab.Slider("Most Stingers Per Boost", "boost_stingers_most", 0, 200, 30),
ab.Slider("Most Micro-Converters Per Boost", "boost_micros_most", 0, 50, 5),
ab.Switch("Jelly Beans During Stars", "boost_beans", false),
ab.Switch("Marshmallow Bee", "boost_marshmallow", false),
}, { Enabled = true }),
ab.Folder("Always Keep", {
ab.Label"Boost Mode never goes below these.",
ab.Slider("Red Extract", "boost_keep_redextract", 0, 200, 0),
ab.Slider("Blue Extract", "boost_keep_blueextract", 0, 200, 0),
ab.Slider("Purple Potion", "boost_keep_purplepotion", 0, 100, 0),
ab.Slider("Super Smoothie", "boost_keep_supersmoothie", 0, 100, 0),
ab.Slider("Glue", "boost_keep_glue", 0, 200, 5),
ab.Slider("Enzymes", "boost_keep_enzymes", 0, 200, 5),
ab.Slider("Oil", "boost_keep_oil", 0, 200, 5),
ab.Slider("Tropical Drink", "boost_keep_tropicaldrink", 0, 200, 5),
ab.Slider("Glitter", "boost_keep_glitter", 0, 100, 0),
ab.Slider("Field Dice", "boost_keep_fielddice", 0, 200, 5),
ab.Slider("Smooth Dice", "boost_keep_smoothdice", 0, 200, 5),
ab.Slider("Loaded Dice", "boost_keep_loadeddice", 0, 100, 1),
ab.Slider("Stinger", "boost_keep_stinger", 0, 500, 50),
ab.Slider("Jelly Beans", "boost_keep_jellybeans", 0, 200, 10),
ab.Slider("Marshmallow Bee", "boost_keep_marshmallowbee", 0, 50, 1),
}, { Right = true, Enabled = true }),
}),
ab.NavBar("Items", {
ab.Folder("Stickers", {
ab.Slider("Keep Tickets (Stacker)", "stacker_keep_tickets", 0, 5000, 100),
ab.Switch("Collect Hidden Stickers", "hidden_stickers", false, {
Tooltip = "Walks to stickers that are hidden around the map and clicks them",
}),
}),
ab.Folder("Dapper Bear Shop", {
ab.Dropdown("Beequips To Buy", "dapper_beequips", nil, {}, { Multiple = true, Values = ac.Names }),
ab.Slider("Keep Tickets", "dapper_keep_tickets", 0, 5000, 500),
ab.Button("Show What Is For Sale", "dapper_show"),
}),
}),
ab.NavBar("Crafting", {
ab.Folder("Nectar Condenser", {
ab.Slider("Only From (hours)", "condenser_hours", 12, 24, 23, {
Tooltip = "A vial takes 12 hours. Near 24 hours more nectar would be wasted anyway",
}),
}),
}),
})
end a.bV=function()local ab=a.cache.bV if not ab then ab={c=aa()}a.cache.bV=ab end return ab.c end end do local function aa()
local ab = a.aG()
return ab.Tab("RBC", "", {
ab.Folder("Current Challenge", {
ab.Label("No challenge running", "rbc_status"),
ab.Label("", "rbc_task1"),
ab.Label("", "rbc_task2"),
ab.Label("", "rbc_task3"),
ab.Label("", "rbc_session"),
}, { Enabled = true }),
ab.Folder("Robo Bear Challenge", {
ab.Slider("Most A Day (0 = all passes)", "rbc_daily", 0, 10, 0),
ab.Slider("Minimum Round (Materials)", "rbc_materials_min", 1, 25, 10),
}),
ab.Folder("Upgrade Settings", {
ab.Switch("Lock What Is Too Expensive", "rbc_lock", true, {
Tooltip = "The best upgrade you can't afford yet stays on offer for the next round",
}),
}, { Right = true }),
})
end a.bW=function()local ab=a.cache.bW if not ab then ab={c=aa()}a.cache.bW=ab end return ab.c end end do local function aa()
local ab = a.aG()
return ab.Tab("Settings", "", {
ab.Folder("Problems", {
ab.Label("No errors", "errors_count"),
ab.Button("Copy Report For Help", "report_copy"),
ab.Button("Copy Errors", "errors_copy"),
ab.Button("Run Self Check", "self_check"),
}, { Enabled = true }),
ab.Folder("Anti Lag", {
ab.Label"All off after every start, until you turn them on.",
ab.Switch("Keep These After A Restart", "antilag_keep", false),
}),
})
end a.bX=function()local ab=a.cache.bX if not ab then ab={c=aa()}a.cache.bX=ab end return ab.c end end do local function aa()
local function ab(ac)
return if type(ac) == "table" then table.clone(ac) else ac
end
local function ac(ad, ae, af, ag)
local ah= {}
for ai, aj in ae do
local ak = ad[ai]
if af[ai] ~= nil and type(af[ai]) == type(aj) then
ak = af[ai]
end
if ag[ai] then
ak = false
end
if ak ~= nil then
ah[ai] = ab(ak)
end
end
return ah
end
local function ad(ae)
local af= {}
for ag, ah in ae do
local ai = `planters_nectar_{string.lower(ah.Name)}`
af[ai] = true
af[ai .. "_p"] = ag
af[ai .. "_min"] = ah.Minimum
end
return af
end
return { Merge = ac, Nectars = ad }
end a.bY=function()local ab=a.cache.bY if not ab then ab={c=aa()}a.cache.bY=ab end return ab.c end end do local function aa()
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
end a.bZ=function()local ab=a.cache.bZ if not ab then ab={c=aa()}a.cache.bZ=ab end return ab.c end end do local function aa()
local ab= {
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
return ab
end a.b_=function()local ab=a.cache.b_ if not ab then ab={c=aa()}a.cache.b_=ab end return ab.c end end do local function aa()
local ab= {
convert_snowflake = false,
convert_cool_breeze = false,
convert_coconut_use = false,
convert_enzymes = false,
sprouts_plant = false,
stingers = false,
starsaw = false,
crab_oil = false,
vials_donate = false,
ant_buy_pass = false,
quest_items = false,
quest_give_stickers = false,
quest_goo_method = "Passive",
quest_feed_bees = false,
quest_level_bees = false,
quest_treats = false,
quest_rj = false,
quest_share_beans = false,
quest_windshrine = false,
materials = false,
windshrine = false,
printer = false,
stacker = false,
condenser = false,
dapper = false,
rbc_materials = false,
rbc_goo_method = "Passive",
rbc_stacker = false,
rbc_buy_pass = false,
rbc_buy_drives = {},
combo_auto = false,
shards_use = false,
}
return ab
end a.b0=function()local ab=a.cache.b0 if not ab then ab={c=aa()}a.cache.b0=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = a.T()
local ae = a.u().FieldNames
local af = a.bL()
local ag = a.bY()
local ah = a.bZ()
local ai = a.at()
local aj = a.b_()
local ak = a.b0()
local al = a.au()
local am = a.ar()
local an = a.b()
local ao = an.HttpService
local ap = an.LocalPlayer
local aq = an.UserInputService.TouchEnabled
local ar = "Dark Scythe"
local as = 25
local at = { "Demon Mask", "Fire Mask" }
local function au()
local av= ad.Cache().Accessories
for aw, ax in at do
if av and table.find(av, ax) then
return ax
end
end
return at[1]
end
local function av()
local aw= {}
for ax, ay in ad.PlanterTypes do
if ay.Reusable and ax ~= "Plastic" then
aw[ay.DisplayName] = true
end
end
return aw
end
local aw = {
"Wealth Clock",
"Blueberry Dispenser",
"Strawberry Dispenser",
"Honey Dispenser",
"Treat Dispenser",
"Coconut Dispenser",
"Glue Dispenser",
"Free Ant Pass Dispenser",
"Free Robo Pass Dispenser",
"Memory Match",
"Mega Memory Match",
"Night Memory Match",
"Extreme Memory Match",
}
local ax = { "Winter Memory Match", "Beesmas Feast", "Samovar", "Stockings", "Onett's Lid Art" }
local function ay(az)
local aA = workspace.Toys:FindFirstChild(az)
local aB = if aA then aA:FindFirstChild"CostAmount"else nil
return aA ~= nil and not (aB and (aB:IsA"IntValue"or aB:IsA"NumberValue") and aB.Value > 0)
end
local az= {
["Gummy Beacon"] = "gummy_beacon_activate",
["Robo Party Cake"] = "roboparty_spawn",
}
local function aA(aB)
for aC, b in ak do
aB[aC] = b
end
for aC, b in aj do
if b ~= "boosters_enabled" and not ay(aC) then
aB[b] = false
end
end
for aC, b in az do
if not ay(aC) then
aB[b] = false
end
end
local aC, b = av(), {}
local c= ac.Values.quest_allowed_planters
for d in c do
b[d] = aC[d]
end
aB.quest_allowed_planters = b
aB.convert_instant = true
aB.convert_allowed_instants = { ["Micro Converter"] = true }
aB.convert_micro_boost = true
end
local function aB(aC)
aC.toys_enabled = true
for b, c in aw do
aC[aj[c] ] = ay(c)
end
if ad.IsBeesmas then
for b, c in ax do
aC[aj[c] ] = ay(c)
end
aC.rune_auto = true
aC.rune_change = true
aC.anomaly_farm = true
aC.anomaly_spot = true
aC.anomaly_fields_bl = { ["Sunflower Field"] = true, ["Bamboo Field"] = true }
end
aC.dispenser_royaljelly = ac.Values.cannon == true and ay"Free Royal Jelly Dispenser"
aC.boosters_enabled = true
aC.boosters_allowed = { ["Red Field Booster"] = true }
aC.ant = true
aC.amulet_ant = true
aC.rbc_enabled = true
aC.rbc_daily = 1
aC.rbc_upgrades = true
aC.rbc_cog_upgrades = true
aC.amulet_cog = true
aC.errands_stay = 20
aC.errands_quests = 5
end
local function aC()
local b= (af.Resolve"Red")
for c, d in ag.Nectars(ah.Red) do
b[c] = d
end
b.planters_enabled = true
b.planters_method = "Nectar"
b.planters_nectar_preset = "Red"
b.planters_nectar_allowed_planters = av()
b.convert_balloon = true
b.convert_balloon_at = 10
if ad.Cache().EquippedCollector == ar then
b.face_fires = true
b.face_refresh = true
end
if aq then
b.face_method = "BodyGyro"
end
local c = b.field
if type(c) == "string" then
b.quest_best_red_field = c
b.rbc_best_red_field = c
end
aB(b)
return b
end
local b = {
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
"Stick Bug",
}
local function c(d)
d.mondo = true
d.vicious = true
d.puffs_enabled = true
d.errands_stay = 30
d.errands_quests = 10
d.quest_enabled = true
d.quest_all_npcs = true
d.quest_anywhere = true
local e = {}
for f, g in b do
e[g] = true
end
d.quest_claim = e
if ad.IsBeesmas then
d.quest_xmas = true
d.quest_xmas_prio = true
end
end
local d = {
"quest_enabled",
"ant",
"rbc_enabled",
"rune_auto",
"anomaly_farm",
"mondo",
"vicious",
"windy",
"crab",
"snail",
"king_beetle",
"tunnel_bear",
"aphid",
"ladybug",
"beetle",
"spider",
"mantis",
"scorpion",
"werewolf",
"snowbear",
"roboparty",
"puffs_enabled",
"sprouts_enabled",
"guiding",
"winds_farm",
"honeystorm",
"hidden_stickers",
}
local function e(f)
for g, h in d do
f[h] = false
end
end
local f = { "Wealth Clock" }
local function g(h)
e(h)
for i, j in aj do
if type(h[j]) == "boolean" and j ~= "boosters_enabled" then
h[j] = false
end
end
for i, j in f do
h[aj[j] ] = ay(j)
end
h.errands_stay = 45
h.errands_quests = 0
end
local function h(i)
e(i)
i.errands_stay = 30
i.convert_allowed_instants = { ["Micro Converter"] = true, ["Ticket Converters"] = true }
i.convert_ticket_boost = true
i.boost_micros_most = 15
i.boost_level = "Medium"
i.boost_length = 15
i.boost_precision = true
i.boost_booster = true
end
local function i(j)
e(j)
j.rbc_enabled = true
j.rbc_daily = 0
j.rbc_quit_at_round = false
j.rbc_disable_at_round = false
j.rbc_preset = "Red"
j.rbc_precise = true
j.rbc_precise_min = 1
j.rbc_highest_cog = true
j.rbc_cog_convert = false
j.rbc_cog_max_round = 6
j.rbc_reroll_quests = true
j.rbc_reroll_quests_min = 10
j.rbc_gold_cog = true
j.rbc_gold_cog_max = 8
j.rbc_lock = true
j.rbc_best_red_field = "None"
j.rbc_best_blue_field = "None"
j.rbc_best_white_field = "None"
j.rbc_boosters = true
j.rbc_booster_srbc = true
j.rbc_boosters_round = 12
local k = j.rbc_red_mask
local l= ad.Cache().Accessories
if type(k) == "string" and l and table.find(l, k) then
j.rbc_mask = true
j.rbc_mask_min_round = 4
else
j.rbc_mask = false
end
end
local j = "Red 21"
local k= {
["Red Farm"] = { Version = 1, Change = g },
["Red 21"] = { Version = 8, Change = c },
["Red Boost"] = { Version = 1, Change = h },
["Red RBC"] = { Version = 2, Change = i },
}
local function l()
local m = ab.SelectedConfig
return if type(m) == "string" and k[m] then m else j
end
local function m(n)
local o = k[n or j]
local p = aC()
p.rbc_red_mask = au()
o.Change(p)
local q, r = p.convert_allowed_instants, p.convert_ticket_boost
aA(p)
if p.quest_enabled == true then
p.quest_items = true
p.quest_items_keep = as
p.quest_goo_method = "Gumdrops"
end
if r == true then
p.convert_allowed_instants = q
end
return p
end
local function n(o)
return `atlas/_preset_{string.gsub(string.lower(o), " ", "_")}.txt`
end
local function o(p)
local q = p or j
if not isfile(`atlas/{q}.json`) then
return false
end
local r = n(q)
local s, t = pcall(function()
return if isfile(r) then readfile(r) else nil
end)
return (if s and t then tonumber(t) or 1 else 1) < assert(k[q]).Version
end
local function p(q)
local r = q or j
local s = ag.Merge(ac.Values , ac.Defaults , m(r), ai)
local t, u = ac.WriteConfig(r, ao:JSONEncode(s))
if t then
pcall(writefile, n(r), tostring(assert(k[r]).Version))
end
return if t then s else nil, u
end
local function q(r)
if not isfile(`atlas/{r}.json`) then
local s, t = p(r)
if not s then
return false, t
end
end
local s, t = ab.SelectedConfig, ab.SelectedProfile
local u, v = am.Select(ap.Name)
if not u then
return false, v
end
ab.SelectedConfig = r
local w, y = am.Set()
local z = ab.SelectedProfile
ab.SelectedConfig = s
ab.SelectedProfile = if t.UserId == z.UserId then z else t
return w, y
end
local function r(s)
local t = `atlas/{s}.json`
local u, v = pcall(function()
return if isfile(t) then readfile(t) else nil
end)
if not u or type(v) ~= "string" then
return nil
end
local w, y = pcall(ao.JSONDecode, ao, v)
return if w and type(y) == "table" and next(y) ~= nil then v else nil
end
local function s(t)
local u = {}
for v, w in ac.Defaults do
local y, z= t[v], ac.Values[v]
if y == nil or type(y) ~= type(w) or ai[v] then
continue
end
local A = z == y
if type(y) == "table" and type(z) == "table" then
A = true
for B, C in y do
A = A and (C ~= true or z[B] == true)
end
for B in z do
A = A and y[B] == true
end
elseif type(y) == "number" and type(z) == "number" then
A = math.abs(y - z) < 1
end
if not A then
table.insert(u, v)
end
end
table.sort(u)
return u
end
local t= { ["Red Farm"] = true, ["Red 21"] = true }
local function u(v, w)
ac.SaveConfig(true)
local y = r(v)
local z
if w or not y or o(v) then
if y then
z = `{v} before`
pcall(writefile, `atlas/{z}.json`, y)
end
local A, B = p(v)
if not A then
return nil, B
end
y = ao:JSONEncode(A)
end
local A = y
local B, C = al.ImportJSON(A, v)
if not B then
return nil, C
end
ab.SelectedConfig = v
local D= ao:JSONDecode(A)
local E = 0
for F in D do
E += 1
end
local F = t[v] == true and (q(v)) == true
return { Options = E, Kept = z, Stays = F, Wrong = s(D) }, nil
end
local function v()
local w = ac.Values.field
if not ae["Pepper Patch"] and w ~= "Pepper Patch" then
return `{w}, because you can't enter Pepper Patch yet`
end
return tostring(w)
end
return {
Names = { "Red Farm", "Red 21", "Red Boost", "Red RBC" },
Current = l,
Options = m,
Create = p,
Load = u,
StartWith = q,
FieldText = v,
}
end a.b1=function()local ab=a.cache.b1 if not ab then ab={c=aa()}a.cache.b1=ab end return ab.c end end do local function aa()
local ab = a.aG()
return ab.Tab("Config", "", {
ab.Folder("Ready-Made Configs", {
ab.Label"Red Farm, for honey: stays in Pepper Patch,",
ab.Label"one short trip every 45 minutes.",
ab.Button("Load Red Farm", "preset_farm_load"),
ab.Label"Red 21, a bit of everything: trips for toys,",
ab.Label"planters, fights and the quests of everyone.",
ab.Button("Load Red 21", "preset_red_load"),
ab.Label"Red Boost: stays in the field, free toys,",
ab.Label"converts on the spot while a boost runs.",
ab.Button("Load Red Boost", "preset_boost_load"),
ab.Label"Red RBC: Robo Bear Challenges, one after",
ab.Label"another, until no Robo Pass is left.",
ab.Button("Load Red RBC", "preset_rbc_load"),
}, { Enabled = true }),
ab.Folder("The Loaded One", {
ab.Label"Items are only used in Boost Mode. Red 21",
ab.Label"uses some for quests, and keeps 25 of each.",
ab.Label"Your own configs stay as they are. Red Farm",
ab.Label"and Red 21 also start by themselves next time.",
ab.Button("Start With It Every Time", "preset_start"),
ab.Button("Make It New Again", "preset_new", {
Confirm = function()
local ac = a.b1().Current()
return `Undo what you changed in {ac} and load it?`
end,
}),
}, { Enabled = true }),
})
end a.b2=function()local ab=a.cache.b2 if not ab then ab={c=aa()}a.cache.b2=ab end return ab.c end end do local function aa()
local ab= {}
local ac = [[
	combo_field
	baby_love baby_love_farm
	amulet_kb_open amulet_snail_open amulet_ant_open amulet_cog_open
	quest_bear_priority_open quest_craft
	planters_rewards_enabled planters_rewards_swirled planters_rewards_swirled_p planters_rewards_caustic
	planters_rewards_caustic_p planters_rewards_open planters_rewards_print_timers
	stacker_discard sticker_discard_open
	dapper_slots bqs_buy_open bq_del bqs_del_open bq_real_pot bq_wax_predictor
	webhook_graph webhook_graph_url webhook_graph_test
	dashboard dashboard_key dashboard_copy
	anonymous
]]
for ad in string.gmatch(ac, "%S+") do
ab[ad] = true
end
ab["This is not done yet"] = true
return ab
end a.b3=function()local ab=a.cache.b3 if not ab then ab={c=aa()}a.cache.b3=ab end return ab.c end end do local function aa()
local ab = a.ba().Merge
local ac = {
a.bb(),
a.bc(),
a.bd(),
a.bf(),
a.bj(),
a.bk(),
a.bl(),
a.bm(),
a.bn(),
a.bo(),
nil,
}
return ab(ac, {
a.by(),
a.bz(),
a.bP(),
a.bQ(),
a.bR(),
a.bS(),
a.bV(),
a.bW(),
a.bX(),
a.b2(),
}, { Hive = "Farming", Beesmas = "Toys" }, {
Boost = 2,
Now = 3,
["Farming Check"] = 4,
["Stay In The Field"] = 2,
["Boost Mode"] = 3,
["Current Challenge"] = 1,
["Ready-Made Config"] = 2,
Problems = 2,
}, a.b3())
end a.b4=function()local ab=a.cache.b4 if not ab then ab={c=aa()}a.cache.b4=ab end return ab.c end end do local function aa()
local ab = a.T()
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
local function ah()
return ag
end
return ((debug.getupvalues(ah) ))[1] == ag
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
local ah= {}
local ai = 0
for aj, ak in ag do
local al, am = pcall(ak.Run)
local an = al and am ~= nil and am ~= false
if not an then
ai += 1
end
ah[aj] = {
Name = ak.Name,
Feature = ak.Feature,
OK = an,
Error = if al then nil else tostring(am),
}
end
return ah, ai
end
end a.b5=function()local ab=a.cache.b5 if not ab then ab={c=aa()}a.cache.b5=ab end return ab.c end end do local function aa()
local function ab(ac)
return type(ac) == "number" and ac >= 0 and ac < math.huge
end
local function ac(ad, ae)
return math.floor(ad / ae * 100 + 0.5)
end
local function ad(ae, af, ag, ah)
if not (ab(ae) and ab(af) and ab(ag) and ab(ah)) then
return nil, "invalid time data"
end
local ai = (0.0 + ae) + af
local aj = ai + ((0.0 + ag) + ah)
if aj == 0 then
return nil, "no time measured"
elseif not ab(aj) then
return nil, "invalid time data"
end
local ak = ac(ae, aj)
local al = ac(ai, aj)
local am = ac(ai + ag, aj)
return { field = ak, convert = al - ak, travel = am - al, other = 100 - am, active = ai, seconds = aj }, ""
end
local function ae(af, ag, ah)
local ai, aj = ad(af, ag, ah, 0)
if not ai then
return aj
end
return string.format("%d%% in the field, %d%% converting, %d%% travel and other activities",
ai.field, ai.convert, ai.travel)
end
local function af(ag, ah, ai, aj, ak)
local al, am = ad(ag, ah, ai, aj)
if not al then
return am, 0
end
local an = "selected field unavailable"
if ab(ak) and ak <= al.active + al.seconds * 1e-12 then
an = string.format("selected field %d%% (overlaps)", ac(ak, al.seconds))
end
return string.format("%d%% field, %d%% converting, %d%% estimated travel, %d%% other | %s",
al.field, al.convert, al.travel, al.other, an), al.seconds
end
local function ag(ah)
if not ab(ah) or ah == 0 then
return "time unavailable"
elseif ah < 1 then
return "under 1 second"
end
local ai = math.floor(ah)
local aj, ak = math.floor(ai / 60), ai % 60
local al = string.format("%.0f minute%s", aj, aj == 1 and "" or "s")
local am = string.format("%d second%s", ak, ak == 1 and "" or "s")
if aj == 0 then
return am
end
return ak == 0 and al or al .. " " .. am
end
return { Summary = ae, Detail = af, Duration = ag }
end a.b6=function()local ab=a.cache.b6 if not ab then ab={c=aa()}a.cache.b6=ab end return ab.c end end do local function aa()
local ab = 200
local function ac(ad, ae, af, ag)
local ah = #ad
local ai = ad[ah]
local aj = ai and ai.Kind == ae and ai.Text == ag
local ak = aj and ab or ab - 1
if ah > ak then
table.move(ad, ah - ak + 1, ah, 1)
for al = ah, ab + 1, -1 do
ad[al] = nil
end
ah = ak
end
if aj then
ai.Count = ai.Count + 1
ai.Time = af
return ai, false
end
local al = ai and ai.AfterStop
if ae == "Info" then
if ag == "Stopped farming" then
al = true
elseif ag == "Started farming" then
al = nil
end
end
local am = { Kind = ae, Time = af, Text = ag, Count = 1 }
if al then
am.AfterStop = true
end
ad[ah + 1] = am
return am, true
end
local function ad(ae)
local af = ae.Text
if ae.Kind == "Farm" then
if string.sub(af, 1, 11) == "Precision x" and string.find(af, " targets hit", 1, true) then
af = string.gsub(af, ", (%d%d?%d?%%) at the first try$", ", %1 first-try confirmations")
end
if ae.AfterStop then
af = "[after stop] " .. af
end
end
local ag = ae.Count > 1 and ("  x" .. ae.Count) or ""
return ae.Time .. "  " .. af .. ag
end
local function ae(af, ag)
if type(af) ~= "number" or type(ag) ~= "number"
or af < 0 or af > ag or ag >= 9007199254740992 or af % 1 ~= 0 or ag % 1 ~= 0
then
return "target data unavailable"
end
if ag == 0 then
return "no targets recorded"
end
return string.format("%.0f of %.0f targets hit (%.1f%%)", af, ag, af / ag * 100)
end
local af = "Group data unavailable"
local function ag(ah)
local ai = {}
local aj, ak, al, am, an = 0, 0, 0, 0.0, 0.0
local ao, ap = -math.huge, math.huge
local ar ,aq= 0
for as, at in pairs(ah) do
local au, av, aw, ax = at.Group, at.Hit, at.Away, at.Speed
if au ~= aq or al == 0 then
if not (au > ao and au < ap) then
return af
end
if aq then
ai[aq] = ar
end
aq = au
ar = ai[au]
if ar == nil then
aj = aj + 1
ar = 0
end
end
if av == true then
ar = ar + 1
if ar == 3 then
ak = ak + 1
end
elseif av ~= false then
return af
end
if aw < 0 or ax < 0 then
return af
end
al = al + 1
am = am + aw
an = an + ax
end
if al == 0 then
return nil
end
if not (am < ap and an < ap) then
return af
end
return string.format(
"Precise: groups with at least 3 hits %d of %d, %.0f studs away on average, walking speed %.0f",
ak, aj, am / al, an / al
)
end
local function ah(ai)
local aj, ak = pcall(ag, ai)
if not aj then
return af
end
return ak
end
return { Add = ac, Line = ad, HitText = ae, GroupText = ah }
end a.b7=function()local ab=a.cache.b7 if not ab then ab={c=aa()}a.cache.b7=ab end return ab.c end end do local function aa()
local ab = 2
local ac = 1.5
local ad= {
combo = "a Combo Coconut",
coconuts = "coconuts",
showers = "falling stars",
precise = "Precise targets",
precise_maintain = "Precise targets",
markstand = "a Precise Mark",
xflame = "flames",
flames = "flames",
lobs = "lobs",
token = "tokens",
prio_token = "priority tokens",
token_link = "Token Link",
sprinklers = "sprinklers",
flower = "flowers",
convert = "converting",
clouds = "a cloud",
duped_tokens = "duped tokens",
duped_bear = "a Bear Morph",
duped_smiley = "a Smiley",
avoid_mobs = "mobs around it",
move_to_field = "the way into the field",
}
local function ae()
return { X = math.huge, Z = 0, Since = 0, Tasks = {}, Last = 0 }
end
local function af(ag, ah, ai, aj, ak)
local al, am = ai - ag.X, aj - ag.Z
if ak and al * al + am * am <= ac * ac then
ag.Tasks[ak] = (ag.Tasks[ak] or 0) + ah - ag.Last
ag.Last = ah
return nil
end
local an = ag.Last - ag.Since
local ao, ap = nil , 0
for aq, ar in ag.Tasks do
if ar > ap or ar == ap and ao and aq < ao then
ao, ap = aq, ar
end
end
ag.X, ag.Z, ag.Since, ag.Last = if ak then ai else math.huge, aj, ah, ah
table.clear(ag.Tasks)
return if ao and an >= ab then { Seconds = an, What = ao } else nil
end
local function ag(ah)
return ad[ah] or ah
end
return { New = ae, Look = af, Name = ag, LeastSeconds = ab }
end a.b8=function()local ab=a.cache.b8 if not ab then ab={c=aa()}a.cache.b8=ab end return ab.c end end do local function aa()
local ab = a.b6()
local ac = a.b7()
local ad = a.b8()
local ae = 300
local af = 20
local ag, ah, ai = 0.2, 0.08, 0.25
local aj = 15
local ak, al = 8, 0.35
local am, an = 9, 12
local ao = 0.4
local ap = 2
local aq = 120
local ar= {
toys = "toys and boosters",
planters = "planters",
mobs = "mobs",
bosses = "bosses",
vicious = "Vicious Bee",
windy = "Windy Bee",
mondo = "Mondo Chick",
claim_quests = "claiming quests",
quest_items = "quest items",
sprouts = "sprouts",
puffshrooms = "puffshrooms",
ant_challenge = "the Ant Challenge",
snowbear = "the Snowbear",
roboparty = "Robo Party",
gummy = "Gummy Bee",
dapper_shop = "Dapper Bear",
planter_field = "planters",
runes = "Runes",
anomaly = "anomalies",
rbc = "the Robo Bear Challenge",
}
local as = 0.4
local function at()
return {
Farm = 0,
Convert = 0,
Way = 0,
Errands = {},
Trips = 0,
Full = 0,
Frames = 0,
Own = 0,
PrecisionSum = 0,
Targets = 0,
Hit = 0,
Groups = 0,
Complete = 0,
Fallen = 0,
Caught = 0,
Nuts = 0,
NutsCaught = 0,
Stood = {},
SpeedSum = 0,
Stars = 0,
StarSum = 0,
Heat = 0,
Deaths = 0,
Honey = 0,
}
end
local function au(av)
local aw = 0
for ax, ay in av.Errands do
aw += ay
end
return aw
end
local function av(aw)
return aw.Farm + aw.Convert + aw.Way + au(aw)
end
local function aw(ax)
return `{math.floor(ax * 100 + 0.5)}%`
end
local function ax(ay, az)
local aA = av(ay)
if aA < ae then
return nil
end
local aB= {}
local function aC(b, c)
table.insert(aB, { Share = b, Text = c })
end
local b = math.max(ay.Farm, 1)
local c = ay.Frames / aA
if ay.Frames > 0 and c < af then
aC(
0.3 * (1 - c / af) + 0.1,
`Your device runs at {math.floor(c + 0.5)} FPS, targets are missed because of that. Lower the graphics of Roblox, or choose something under Settings > Anti Lag yourself`
)
end
local d = math.max(ay.Trips, 1)
local e = (ay.Convert + ay.Way) / aA
if e >= ag and ay.Trips > 0 then
local f = math.floor((ay.Convert + ay.Way) / d + 0.5)
local g = `{aw(e)} of the time goes to converting, {f} seconds for every bag`
if not az.Micro and az.Micros > 0 then
g ..= `. You have {az.Micros} Micro-Converters: turn on Instant Convert with Micro Converter`
elseif not az.Cannon and az.CannonField then
g ..= `. Use Red Cannon makes the way to {az.Field} shorter`
else
g ..= ". A bigger bag or Micro-Converters help"
end
aC(e, g)
end
local f = ay.Full / b
if f >= ah then
aC(
f,
`The bag was full for {aw(f)} of the farming`
.. (
if not az.Micro
then ". It waits for the end of a star or boost. Instant Convert with Micro Converter empties it at once"
elseif
az.AfterBoost
then ". Convert After Field Boost makes it wait, turn it off if you rarely boost"
else ". Convert Honey At can be lower"
)
)
end
if az.Precise and ay.Targets >= aj then
local g = ay.PrecisionSum / b
local h = if ay.Groups > 0 then ay.Complete / ay.Groups else ay.Hit / ay.Targets
if g < ak then
local i = string.format("Precision was x%.1f on average", g)
if h < al then
i ..= `, all three targets were hit for {aw(h)} of the bees. More speed (Haste, Oil) or a faster connection helps`
elseif az.PreciseBees < am then
i ..= `. You have {az.PreciseBees} Precise Bees, red hives use {am} to {an}`
else
i ..= ", although the targets were hit. It grows while you stay in the field"
end
aC(0.2 * (1 - g / 10), i)
end
elseif not az.Precise and az.PreciseBees >= 2 then
aC(0.2, `Farm Precise is off, but you have {az.PreciseBees} Precise Bees`)
end
if az.Color == "Red" then
local g = ay.Heat / b
if g < ao and not az.Flames then
aC(0.2 * (1 - g), `Flame Heat was on for {aw(g)} of the farming. Farm Fires is off`)
end
if az.Scorching then
local h = ay.Stars / aA * 600
if h < ap then
aC(
0.15 * (1 - h / 5),
`{ay.Stars} Scorching Stars in {math.floor(aA / 60)} minutes. 30 Boost tokens start one`
.. (
if az.RedBoostFirst
then ", so more bees with Red Boost help"
else ": put Red Boost in Priority Tokens"
)
)
elseif ay.Stars > 0 and ay.StarSum / ay.Stars < aq and not (az.Flames and az.XFlame) then
aC(
0.12,
`Scorching Stars ended at {math.floor(ay.StarSum / ay.Stars)} of 250. They grow near flames: turn on Farm Fires and Auto Line Up X-Flame`
)
end
end
end
local g, h = au(ay), ay.Own / aA
if h < as then
aC(
1 - h,
`Only {aw(h)} of the time was spent in {az.Field}, where a hive earns most. Quests and errands take the rest: `
.. (
if az.Stay
then "Farming > Stay In The Field can be longer, or turn off quests for other fields"
else "Farming > Stay In The Field is off, 15 minutes there keep you in the field"
)
)
elseif g / aA >= ai then
local i= {}
for j, k in ay.Errands do
table.insert(i, { Name = ar[j] or j, Seconds = k })
end
table.sort(i, function(j, k)
return if j.Seconds ~= k.Seconds then j.Seconds > k.Seconds else j.Name < k.Name
end)
local j = {}
for k = 1, math.min(#i, 2) do
j[k] = `{i[k].Name} {aw(i[k].Seconds / aA)}`
end
aC(g / aA, `{aw(g / aA)} of the time went to other things: {table.concat(j, ", ")}`)
end
if ay.Deaths >= 2 then
aC(
math.min(ay.Deaths * 20 / aA, 0.5),
`Died {ay.Deaths} times` .. (if az.AvoidMobs then "" else ". Auto Avoid Mobs is off")
)
end
table.sort(aB, function(i, j)
return if i.Share ~= j.Share then i.Share > j.Share else i.Text < j.Text
end)
return aB
end
local function ay(az, aA)
local aB, aC = ab.Detail(az.Farm, az.Convert, az.Way, au(az), az.Own)
if aC == 0 then
return {
"time unavailable, hourly rate unavailable",
aB,
"FPS and bag data unavailable",
"Target data unavailable",
"Star data unavailable",
}
end
local b = math.max(aC, 1)
local c = math.max(az.Farm, 1)
local d = {
if aC >= 1
then `{ab.Duration(aC)}, {aA(az.Honey / b * 3600)} honey per hour`
else `{ab.Duration(aC)}, hourly rate unavailable`,
aB,
`{math.floor(az.Frames / b + 0.5)} FPS, {az.Trips} bags at the hive, bag full {aw(az.Full / c)}`,
string.format("Precision x%.1f, %s", az.PrecisionSum / c, ac.HitText(az.Hit, az.Targets)),
`{az.Stars} stars, {if az.Stars > 0 then math.floor(az.StarSum / az.Stars) else 0} of 250 on average, Flame Heat {aw(
az.Heat / c
)}`,
}
local e = string.format("Walk speed %.0f", az.SpeedSum / c)
if az.Groups > 0 then
e ..= `, {az.Complete} of {az.Groups} target groups complete`
end
if az.Fallen > 0 then
e ..= `, {az.Caught} of {az.Fallen} falling stars caught`
end
if az.Nuts > 0 then
e ..= `, {az.NutsCaught} of {az.Nuts} coconuts caught`
end
if az.Answer and az.Stay then
e ..= string.format(", targets stay %.1f s, the server answers after %.2f s", az.Stay, az.Answer)
end
table.insert(d, e)
local f= {}
local g = 0
for h, i in az.Stood do
table.insert(f, { What = h, Seconds = i })
g += i
end
if #f > 0 then
table.sort(f, function(h, i)
return if h.Seconds ~= i.Seconds then h.Seconds > i.Seconds else h.What < i.What
end)
local h = {}
for i = 1, math.min(#f, 3) do
h[i] = string.format("%s %.0f s", ad.Name(f[i].What), f[i].Seconds)
end
table.insert(
d,
string.format("Stood still for %.1f%% of the farming: %s", g / c * 100, table.concat(h, ", "))
)
end
if az.Deaths > 0 then
table.insert(d, `{az.Deaths} deaths`)
end
return d
end
return { New = at, Total = av, Advice = ax, Numbers = ay, LeastSeconds = ae }
end a.b9=function()local ab=a.cache.b9 if not ab then ab={c=aa()}a.cache.b9=ab end return ab.c end end do local function aa()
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
end a.ca=function()local ab=a.cache.ca if not ab then ab={c=aa()}a.cache.ca=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = ac.State
local ae = a.T()
local af = a.bL()
local ag = a.b9()
local ah = a.F()
local ai = a.bw()
.FormatNum
local aj = a.h()
local ak = a.ca()
local al = a.b()
local am = "Micro-Converter"
local an= {
set_field = true,
boostfirst = true,
boost_mode = true,
planter_field = true,
quests = true,
badges = true,
guiding = true,
follow = true,
anomaly = true,
interrupt = true,
menus = true,
}
local ao= {}
for ap, aq in ak do
for ar, as in aq do
ao[as] = true
end
end
local ap = ag.New()
local aq = al.LocalPlayer.CoreStats.Honey.Value
local ar = 0
local as = 0.25
local at, au, av = 0, 0, os.clock()
aj.Add(
"fps",
al.RunService.Heartbeat:Connect(function(aw)
ar += 1
at += 1
if aw > as then
au += 1
end
end)
)
local function aw()	local ax = os.clock() - av
local ay, az = if ax > 0 then at / ax else 0, au
at, au, av = 0, 0, os.clock()
return ay, az
end
local function ax()
ap = ag.New()
aq = al.LocalPlayer.CoreStats.Honey.Value
ar = 0
end
local function ay(az, aA)
local aB = ab.Task1
if aA == "Way" and aB and not an[aB.Name] then
ap.Errands[aB.Name] = (ap.Errands[aB.Name] or 0) + az
elseif aA == "Farm" then
ap.Farm += az
elseif aA == "Convert" then
ap.Convert += az
else
ap.Way += az
end
if ab.FieldName == ad.field and aA ~= "Way" then
ap.Own += az
end
ap.Frames += ar
ar = 0
ap.Honey = math.max(al.LocalPlayer.CoreStats.Honey.Value - aq, 0)
if aA == "Farm" then
local aC = al.LocalPlayer.CoreStats
if aC.Pollen.Value >= aC.Capacity.Value * 0.995 then
ap.Full += az
end
if ae.GetBuffInfo"Flame Heat"then
ap.Heat += az
end
local b, c =ae.GetBuffInfo"Precision"
ap.PrecisionSum += (c or 0) * az
ap.SpeedSum += ab.Humanoid.WalkSpeed * az
end
end
local function az()
ar = 0
end
local function aA(aB)
ap.Stars += 1
ap.StarSum += aB
end
local aB= {}
local function aC(b, c)
ap.Targets += 1
ap.Hit += if b then 1 else 0
if not c then
return
end
local d = aB[c] or { Seen = 0, Hit = 0 }
aB[c] = d
d.Seen += 1
d.Hit += if b then 1 else 0
if d.Seen == 3 then
ap.Groups += 1
ap.Complete += if d.Hit == 3 then 1 else 0
aB[c] = nil
end
end
local function b(c)
ap.Fallen += 1
ap.Caught += if c then 1 else 0
end
local function c(d)
ap.Nuts += 1
ap.NutsCaught += if d then 1 else 0
end
local function d(e, f)
ap.Stood[e] = (ap.Stood[e] or 0) + f
end
local function e()
ap.Trips += 1
end
local function f()
ap.Deaths += 1
end
local function g()local
h, i =pcall(af.Read)
local j = if type(i) == "table" then i.Color else "Mixed"
local k = 0
for l, m in af.List() do
k += if m.Type == "Precise" then 1 else 0
end
local l = if type(ad.field) == "string" then ad.field else "your field"
local m= ad.priority_tokens
return {
Color = j,
Field = l,
Precise = ad.precise,
PreciseBees = k,
Flames = ad.flames,
XFlame = ad.xflame,
Scorching = ad.scorching,
RedBoostFirst = type(m) == "table" and m["Red Boost"] == true,
Cannon = ad.cannon,
CannonField = ao[l] == true,
Micro = ad.convert_instant and ad.convert_allowed_instants["Micro Converter"] == true,
Micros = math.max((ae.Cache().Eggs[am] or 0) - ad.convert_micro_keep, 0),
AvoidMobs = ad.avoid_mobs,
AfterBoost = ad.convert_after_boost,
Stay = ad.errands_stay > 0,
}
end
local function h()
ap.Stay = ah.Seconds
ap.Answer = if ap.Hit > 0 then ah.Confirm.Delay() else nil
local i = ag.Numbers(ap, ai)
local j = ag.Advice(ap, g())
if not j then
return i, nil
end
local k = {}
for l, m in j do
k[l] = m.Text
end
return i, k
end
local function i()
local j, k = h()
local l = table.clone(j)
for m, n in k or {} do
table.insert(l, `{m}. {n}`)
end
return table.concat(l, "\n")
end
local function j()
return math.max(ag.LeastSeconds - ag.Total(ap), 0)
end
return {
Smoothness = aw,
Add = ay,
Skip = az,
Star = aA,
Target = aC,
Fallen = b,
Nut = c,
Stood = d,
Trip = e,
Died = f,
Reset = ax,
Read = h,
Text = i,
Wait = j,
}
end a.cb=function()local ab=a.cache.cb if not ab then ab={c=aa()}a.cache.cb=ab end return ab.c end end do local function aa()a.g()
local ac = a.aG()
local ad = {
{ Suffix = "pop", Name = "Pop Star" },
{ Suffix = "scorch", Name = "Scorching Star" },
{ Suffix = "gummy", Name = "Gummy Star" },
}
return function(ae, af)
local ag= {}
for ah, ai in ae do
local aj = ai.Name
local ak = af(aj)
local al = if ai.Seconds then "secs" else "mins"
if ai.Drive then
table.insert(
ag,
ac.Folder(aj, {
ac.Switch(aj, ak, false, {
Tooltip = "Uses one in every round. It boosts pollen, capacity and attack until the round ends",
}),
ac.Slider("Keep", ak .. "_keep", 0, 100, 5, { Scale = true }),
})
)
continue
end
local am= {
ac.Switch(aj, ak, false),
ac.Slider(
`Interval ({al})`,
ak .. "_interval",
ai.Seconds or 1,
60,
ai.DefaultInterval,
{
Scale = true,
}
),
ac.Switch("Use After Interval", ak .. "_after_interval", false),
}
if aj == "Stinger" then
table.insert(am, ac.Switch("Auto Star Saw", ak .. "_star_saw", false, {
Tooltip = "Uses stingers when you have Star Saw and another SSA passive active.",
}))
else
for an, ao in ad do
table.insert(am, ac.Switch("Use When " .. ao.Name, `{ak}_{ao.Suffix}`, false))
end
end
table.insert(ag, ac.Folder(aj, am))
end
return ag
end
end a.cc=function()local ab=a.cache.cc if not ab then ab={c=aa()}a.cache.cc=ab end return ab.c end end do local function aa()
local ab = a.aS()
local ac = a.cc()
local ad = a.aG()
return ad.Tab("Materials (RBC)", "", ac(ab.ListRBC, ab.ConfigPrefixRBC))
end a.cd=function()local ab=a.cache.cd if not ab then ab={c=aa()}a.cache.cd=ab end return ab.c end end do local function aa()
local ab= {
{
Rarity = "Common",
Names = {
"Botnet",
"Credit",
"Defragment",
"Homepage",
"Iterate",
"Overfit: Blue",
"Overfit: Red",
"Overfit: White",
"Sharpen",
},
},
{
Rarity = "Rare",
Names = {
"APM",
"Blue Screen",
"Commit",
"Crypto",
"Dynamo",
"Equalize",
"Expansion",
"GPU",
"Monetize",
"Multithread",
"Nullify",
"Outsource",
"RAM",
"Router",
"Saturate",
"SSD: Blue",
"SSD: Red",
"SSD: White",
"Subscribe",
"Virus",
"VPN",
},
},
{
Rarity = "Epic",
Names = {
"Autocomplete",
"Bandwidth",
"Base-15",
"beeBay",
"Client-Side",
"DDoS",
"Demarcate",
"F5",
"Fission",
"FOV",
"Furnace",
"HDD",
"Inject",
"Invert",
"Malware",
"Network",
"NFT",
"Normalize",
"Pop-Up",
"Proxy",
"Refactor",
"Respec: Blue",
"Respec: Red",
"Respec: White",
"RGB",
"Synchronize",
"Torrent",
"Trojan",
"Virtual Pet",
"White Noise",
},
},
{
Rarity = "Legendary",
Names = {
"Bluetooth",
"Bruteforce",
"Codec",
"Corrupt",
"Fluid Simulation",
"Multi-Core",
"Optimize",
"Overclock",
"Pseudo-RNG",
"Reboot",
"Stack Overflow",
"The Cloud",
"Wifi",
},
},
}
return {
Groups = ab,
Id = function(ac)
return "rbc_upgrade_" .. (string.gsub(string.lower(ac), "[^%w]+", "_"))
end,
}
end a.ce=function()local ab=a.cache.ce if not ab then ab={c=aa()}a.cache.ce=ab end return ab.c end end do local function aa()a.g()
local ac = a.aG()
local ad = a.ce()
local ae= {}
for af, ag in ad.Groups do
local ah= {}
for ai, aj in ag.Names do
table.insert(ah, ac.Slider(aj, ad.Id(aj), 0, 10, 5, { Scale = true }))
end
table.insert(ae, ac.Folder(ag.Rarity, ah))
end
return ac.Tab("Upgrade Priorities", "", ae)
end a.cf=function()local ab=a.cache.cf if not ab then ab={c=aa()}a.cache.cf=ab end return ab.c end end do local function aa()
local ab= {
{ Rarity = "Mythic", Names = { "Buoyant", "Fuzzy", "Precise", "Spicy", "Tadpole", "Vector" } },
{
Rarity = "Event",
Names = { "Bear", "Cobalt", "Crimson", "Festive", "Gummy", "Photon", "Puppy", "Tabby", "Vicious", "Windy" },
},
{
Rarity = "Legendary",
Names = { "Baby", "Carpenter", "Demon", "Diamond", "Lion", "Music", "Ninja", "Shy" },
},
{
Rarity = "Epic",
Names = {
"Bubble",
"Bucko",
"Commander",
"Demo",
"Exhausted",
"Fire",
"Frosty",
"Honey",
"Rage",
"Riley",
"Shocked",
},
},
{
Rarity = "Rare",
Names = { "Bomber", "Brave", "Bumble", "Cool", "Hasty", "Looker", "Rad", "Rascal", "Stubborn" },
},
{ Rarity = "Common", Names = { "Basic" } },
}
return {
Groups = ab,
Id = function(ac)
return "rbc_bee_" .. string.lower(ac)
end,
}
end a.cg=function()local ab=a.cache.cg if not ab then ab={c=aa()}a.cache.cg=ab end return ab.c end end do local function aa()a.g()
local ac = a.aG()
local ad = a.cg()
local ae= {}
for af, ag in ad.Groups do
local ah= {}
for ai, aj in ag.Names do
table.insert(ah, ac.Slider(aj, ad.Id(aj), 0, 10, 5, { Scale = true }))
end
table.insert(ae, ac.Folder(ag.Rarity, ah))
end
return ac.Tab("Bee Priorities", "", ae)
end a.ch=function()local ab=a.cache.ch if not ab then ab={c=aa()}a.cache.ch=ab end return ab.c end end do local function aa()a.g()
local ac = a.s()
local ad= {
Start = os.clock(),
Honey = 0,
Inventory = {},
}
local function ae()
local af= {}
for ag, ah in ac.Cache().Eggs do
local ai = ac.EggTypes[ag ]
if
not ai.Hidden
and not ai.System
and not ai.HideRow
and not ai.PlanterTypeDef
and ai.DisplayName
and ah > 0
then
af[ai.DisplayName] = ah
end
end
return af
end
local function af()
ad.Start = os.clock()
ad.Honey = 0
ad.Inventory = ae()
end
return {
State = ad,
GetInventory = ae,
Reset = af,
}
end a.ci=function()local ab=a.cache.ci if not ab then ab={c=aa()}a.cache.ci=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = a.f()
local ae = a.b5()
local af = a.ci().State
local ag = a.bw()
local ah = a.bL()
local ai = a.cb()
local aj = "atlas/_report.txt"
local function ak()
local al = {}
for am, an in ac.Defaults do
local ao = ac.Values[am]
if type(an) == "boolean" and type(ao) == "boolean" and ao ~= an then
table.insert(al, if ao then am else `not {am}`)
end
end
table.sort(al)
return if #al > 0 then table.concat(al, ", ") else "all as they came"
end
local function al()
local am = {}
for an, ao in (ae()) do
if not ao.OK then
table.insert(am, `{ao.Name} ({ao.Feature}): {ao.Error or "missing"}`)
end
end
return if #am > 0 then table.concat(am, "\n") else "nothing"
end
local function am()
local an, ao = pcall(ah.Read)
local ap, aq = pcall(ai.Text)
local ar = ab.SelectedConfig
local as = math.max(os.clock() - af.Start, 1)
local at = `{ab.StatusText or "nothing"}, field {tostring(ab.FieldName)}, {ab.Bees or 0} bees`
return ad.Clean(table.concat({
ad.Text(),
"\n== Now",
`{at}, {if an then ao.Color else "unknown"} hive, config {if type(ar) == "string" and ar ~= "" then ar else "none"}`,
`uptime {ag.FormatTime(as)}, {ag.FormatNum(af.Honey / as * 3600)} honey per hour`,
"\n== Farming Check",
if ap then aq else "could not be read",
"\n== Missing",
al(),
"\n== Changed options",
ak(),
"\n== Console",
table.concat(ab.Log, "\n"),
}, "\n"))
end
local function an()
local ao = am()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(aj, ao)
end)
local ap = pcall(setclipboard, ao)
local aq = ab.Notify
aq(
"Report",
if ap then "Copied, paste it where you ask for help" else `Your executor can't copy. It is in {aj}`,
{ Type = if ap then "success" else "warning", Duration = 8 }
)
end
return { Text = am, Copy = an }
end a.cj=function()local ab=a.cache.cj if not ab then ab={c=aa()}a.cache.cj=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = ac.State
local ae = a.am()
.AddCorner
return function(af)
local ag = af.Main
local ah = Instance.new"UIScale"	ah.Parent = ag
local ai
local function aj(ak)
ah.Scale = if type(ak) == "number" then math.clamp(ak, 50, 200) / 100 else 1
end
local function ak(al)
if ai then
ai:Destroy()
ai = nil
end
local am = if type(al) == "string" then string.match(al, "%d%d%d%d+") else nil
if not am then
return
end
local an = Instance.new"ImageLabel"
an.BackgroundTransparency = 1
an.Image = `rbxassetid://{am}`
an.ImageColor3 = Color3.fromRGB(150, 150, 150)
an.ImageTransparency = 0.55
an.ScaleType = Enum.ScaleType.Crop
an.Size = UDim2.fromScale(1, 1)
an.ZIndex = 0
ae(an, 5)
an.Parent = ag
ai = an
end
ac.OnChange("window_scale", aj)
ac.OnChange("window_background", ak)
aj(ad.window_scale)
ak(ad.window_background)
end
end a.ck=function()local ab=a.cache.ck if not ab then ab={c=aa()}a.cache.ck=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = ac.OnChange
local ae = a.i()
local af = a.f()
local ag = a.b5()
local ah = a.bx()
local ai = a.cb()
local aj = a.b1()
local ak = a.aF()
local al = a.av()
local am = {
a.cd(),
a.cf(),
a.ch(),
}
local an= {
rbc_materials_open = ak(am[1], "Used in the rounds from Minimum Round (Materials) on."),
rbc_upgrades_open = ak(am[2], "0 never, 5 automatic, 10 first. Needs Buy Custom Upgrades."),
rbc_beepriority_open = ak(am[3], "0 last, 5 automatic (your color, combos, level), 10 first."),
}
local function ao(ap, aq, ar)
assert(ae.Notify)(ap, aq, ar)
end
local function ap(aq, ar, as)
local at = pcall(setclipboard, ar)
ao(aq, if at then "Copied" else `Your executor can't copy{as or ""}`, {
Type = if at then "success" else "warning",
Duration = 8,
})
end
ad("boost_start", function()
local aq, ar = ah.Start(ac.State.boost_level)
ao(if aq then "Boost" else "Boost not started", ar, {
Type = if aq then "success" else "warning",
Duration = 8,
})
end)
ad("boost_stop", ah.Stop)
ad("check_read", function()
local aq, ar = ai.Read()
local as = table.clone(aq)
if not ar then
table.insert(as, `Farm {math.ceil(ai.Wait() / 60)} minutes more for advice`)
elseif #ar == 0 then
table.insert(as, "Nothing stands out, it goes well")
end
for at, au in ar or {} do
table.insert(as, `{at}. {au}`)
end
ao("Farming Check", table.concat(as, "\n"), { Type = "info", Persistent = true })
end)
ad("check_copy", function()
ap("Farming Check", ai.Text())
end)
ad("check_reset", function()
ai.Reset()
ao("Farming Check", "Measuring from now on", { Type = "info" })
end)
ad("errors_copy", function()
if af.Count() == 0 then
ao("Errors", "Nothing went wrong so far", { Type = "success" })
return
end
af.Save()
ap("Errors", af.Text(), `. They are in {af.Path}`)
end)
ad("report_copy", a.cj().Copy)
ad("dapper_show", a.bU()
.Show)
ad("self_check", function()
local aq, ar = ag()
local as = ae.Console	for at, au in aq do
if au.OK then
as.Log("OK", au.Name)
else
as.Warn("MISSING", `{au.Name}: {au.Feature}`)
af.Record(`check {au.Name}`, `{au.Error or "missing"}. Needed for: {au.Feature}`)
end
end
ao(
"Self Check",
if ar == 0
then `All {#aq} checks passed`
else `{ar} of {#aq} checks failed, see the console or Copy Errors`,
{ Type = if ar == 0 then "success" else "warning", Duration = 10 }
)
end)
local function aq(ar, as, at, au)
ao(if as then ar else "Error", if as then au else at or "That did not work", {
Type = if as then "success" else "error",
Duration = 8,
})
al()
end
local ar= {
["Red Boost"] = ". Press Start Boost on Home when you are ready",
["Red RBC"] = ". The first challenge starts now, when you have a Robo Pass",
}
local as = 3
local function at(au, av)
local aw, ax, ay = pcall(aj.Load, au, av)
local az = ae.Console
if not aw or not ax then
local aA = tostring(if aw then ay else ax)
if az then
az.Error(`Config {au} was not loaded: {aA}`)
end
aq(au, false, aA, "")
return
end
local aA = { `Farming {aj.FieldText()}` }
if ax.Kept then
table.insert(aA, `your changed one is kept as "{ax.Kept}"`)
end
table.insert(
aA,
if ax.Stays
then "it also starts by itself from now on"
else "until you leave, Start With It Every Time keeps it"
)
if not ac.State.autofarm then
table.insert(aA, "turn on Auto Farm to begin")
end
if #ax.Wrong > 0 then
table.insert(aA, `{#ax.Wrong} options did not change: {table.concat(
ax.Wrong,
", ",
1,
math.min(#ax.Wrong, as)
)}`)
end
local aB = table.concat(aA, ", ")
if az then
az.Log(`Config {au} loaded, {ax.Options} options. {aB}`)
end
aq(au, true, nil, `{aB}{ar[au] or ""}`)
end
ad("preset_farm_load", function()
at"Red Farm"
end)
ad("preset_red_load", function()
at"Red 21"
end)
ad("preset_boost_load", function()
at"Red Boost"
end)
ad("preset_rbc_load", function()
at"Red RBC"
end)
ad("preset_new", function()
at(aj.Current(), true)
end)
ad("preset_start", function()
local au = aj.Current()
local av, aw = aj.StartWith(au)
aq(au, av, aw, "Used from the next start on. Load it to use it now")
end)
return {
Schemas = am,
Setup = function(au)
a.ck()(au)
for av, aw in an do
ad(av, function()
aw(au)
end)
end
end,
}
end a.cl=function()local ab=a.cache.cl if not ab then ab={c=aa()}a.cache.cl=ab end return ab.c end end do local function aa()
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
local function al(am, an)
return math.clamp(am - 4 * ab, ah, af),
math.clamp(an - ac - 2 * ab, ai, ag)
end
local function am(an, ao)
return an >= aj and ao >= ak
end
return {
WindowSize = al,
TwoColumns = am,
Clamp = ad,
WindowPosition = ae,
TopBar = ac,
}
end a.cm=function()local ab=a.cache.cm if not ab then ab={c=aa()}a.cache.cm=ab end return ab.c end end do local function aa()
local ab = a.am()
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
local al = ae(ak, "Title", Enum.Font.GothamBold, 14)
al.AutomaticSize = Enum.AutomaticSize.Y
al.Size = UDim2.fromScale(1, 0)
al.TextWrapped = true
local am = ae(ak, "Countdown", Enum.Font.GothamMedium, 11)
am.AnchorPoint = Vector2.new(1, 0)
am.TextXAlignment = Enum.TextXAlignment.Right
am.TextYAlignment = Enum.TextYAlignment.Center
am.Position = UDim2.new(1, -20, 0, -3)
am.Size = UDim2.fromOffset(56, 18)
local an = Instance.new"ImageButton"
an.AnchorPoint = Vector2.new(1, 0)
an.BackgroundTransparency = 1
an.Image = ab.Indicator
an.Rotation = 90
an.Position = UDim2.fromScale(1, 0)
an.Size = UDim2.fromOffset(16, 16)
an.Parent = ak
local ao = ae(aj, "Description", Enum.Font.Gotham, 12)
ao.AutomaticSize = Enum.AutomaticSize.Y
ao.Size = UDim2.fromScale(1, 0)
ao.TextWrapped = true
local ap = af(ai, "Actions", 30)
ab.AddListLayout(ap, ad).FillDirection = Enum.FillDirection.Horizontal
local aq = af(ai, "Progress", 3)
aq.BackgroundColor3 = ac
aq.BackgroundTransparency = 0
ab.AddCorner(aq, 2)
local ar = af(aq, "Fill", 3)
ar.BackgroundTransparency = 0
ab.AddCorner(ar, 2)
end
return (ag
):Clone()
end
local function ai(aj, ak, al)
local am = Instance.new"TextButton"
am.AutoButtonColor = true
am.BackgroundColor3 = if ak == 1 then ab.OriginalColor else ac
am.BorderSizePixel = 0
am.Font = Enum.Font.GothamMedium
am.TextColor3 = Color3.new(1, 1, 1)
am.TextSize = 12
am.Text = aj
am.TextTruncate = Enum.TextTruncate.AtEnd
local an = ad * (al - 1)
am.Size = UDim2.new(1 / al, -an / al, 1, 0)
ab.AddCorner(am, 6)
return am
end
return {
CloneNotification = ah,
CreateAction = ai,
}
end a.cn=function()local ab=a.cache.cn if not ab then ab={c=aa()}a.cache.cn=ab end return ab.c end end do local function aa()
local ab = a.cn()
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
local function ai(aj, ak, al)
local am = ab.CloneNotification()
local an = am.Progress
local ao = an.Fill
local ap = (al and al.Type) or "info"
ao.BackgroundColor3 = ad[ap] or ad.info
local aq = if al then al.Actions else nil
local ar = if aq then #aq else 0
am.Actions.Visible = ar > 0
local as = (al and al.Duration) or 4
local at = not (al and al.Persistent) and as > 0 and as < math.huge
an.Visible = at
local au = am.Message
au.Description.Text = ak
au.Description.Visible = ak ~= ""
local av = au.Header
av.Title.Text = aj
av.Title.Size = UDim2.new(1, if at then -84 else -23, 0, 18)
av.Countdown.Visible = at
local function aw()
if am.Parent then
am:Destroy()
end
end
if aq then
for ax, ay in aq do
local az = ab.CreateAction(ay.Text, ax, ar)
az.Parent = am.Actions
az.Activated:Once(function()
aw()
local aA, aB = pcall(ay.Callback)
if not aA then
ai("Action Failed", `Notification action failed: {aB}`, { Type = "error" })
end
end)
end
end
if at then
local ax = os.clock() + as
local ay = math.ceil(as)
av.Countdown.Text = `{ay}s`
local az = ac.Heartbeat:Connect(function()
local az = ax - os.clock()
if az <= 0 then
aw()
return
end
ao.Size = UDim2.fromScale(az / as, 1)
local aA = math.ceil(az)
if aA ~= ay then
ay = aA
av.Countdown.Text = `{ay}s`
end
end)
am.Destroying:Once(function()
az:Disconnect()
end)
end
av.ImageButton.Activated:Once(aw)
am.Parent = af
return aw
end
return ai
end
end a.co=function()local ab=a.cache.co if not ab then ab={c=aa()}a.cache.co=ab end return ab.c end end do local function aa()
local ab = a.am()
local ac = a.ay()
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
local al = ab.AddListLayout(ak, 4)
ak.Parent = ah
local am= {}
for an, ao in ad do
am[ao] = af(ai, ao, UDim2.fromOffset((an - 1) * 52, 2), 48)
end
return {
Main = ah,
Box = ak,
Layout = al,
Status = aj,
FilterButtons = am,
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
end a.cp=function()local ab=a.cache.cp if not ab then ab={c=aa()}a.cache.cp=ab end return ab.c end end do local function aa()
local ab = a.b6()
local ac = a.b7()
local ad =
{ "mob", "boss", "mondo", "vicious", "windy", "ant_challenge", "snail", "snowbear", "roboparty", "gummy" }
local ae = { "boost", "dice", "machines" }
local function af(ag, ah)
for ai, aj in ag do
if string.find(ah, aj, 1, true) then
return true
end
end
return false
end
local function ag(ah)
if not ah then
return "Info"
elseif af(ad, ah) then
return "Fight"
elseif af(ae, ah) then
return "Boost"
end
return "Info"
end
local function ah(ai, aj, ak, al)
return ac.Add(ai, aj, ak, al)
end
local function ai(aj, ak)
return ak == "All"
or ak == "Farm" and (aj.Kind == "Farm" or aj.Kind == "Info")
or ak == "Boost" and aj.Kind == "Boost"
or ak == "Fights" and aj.Kind == "Fight"
or ak == "Errors" and (aj.Kind == "Warn" or aj.Kind == "Error")
end
local function aj(ak)
return ac.Line(ak)
end
local function ak()
local al = false
return function(am, an)
local ao = am ~= nil and am >= an
if ao == al then
return nil
end
al = ao
return if ao then "up" else "down"
end
end
local function al(am)
return ab.Summary(am.Farm, am.Convert, am.Way)
end
local function am(an, ao)
local ap, aq = 0, 0
for ar, as in an do
ap += 1
aq += if as then 1 else 0
end
if ap == 0 then
return nil
end
return string.format("Precision x%.1f on average, %s", ao, ac.HitText(aq, ap))
end
local function an(ao)
return ac.GroupText(ao)
end
return {
GroupText = an,
PrecisionText = am,
Add = ah,
KindOf = ag,
Shown = ai,
Line = aj,
Watch = ak,
ShareText = al,
}
end a.cq=function()local ab=a.cache.cq if not ab then ab={c=aa()}a.cache.cq=ab end return ab.c end end do local function aa()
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
local al = ac(debug.getinfo)
local am = math.huge
local an = ac(typeof)
local ao = ac(pairs)
local ap = ac(assert)
local aq = ac(tostring)
local ar = ac(table.concat)
local as = ac(getmetatable)
local at = ac(rawget)
local au = ac(rawset)
local av = ah(" ", ab.spaces or 4)
local aw
local ax = {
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
local function ay(az)
local aA, aB, aC = as(az)
if not aA or an(aA) ~= "table" then
return aq(az)
end
aC = at(aA, "__tostring")
au(aA, "__tostring", nil)
aB = aq(az)
au(aA, "__tostring", aC)
return aB
end
local function az(...)
local aA = {}
for aB, aC in ao{ ... }do
local b = an(aC)
local c = #aA + 1
if b == "string" then
aA[c] = ag('<font color="#00ff00">"%s"</font>', aC)
elseif b == "table" then
aA[c] = aw(aC, 0)
else
aA[c] = ay(aC)
end
end
return ar(aA, ", ")
end
local function aA(aB)
if al then
local aC = al(aB)
local b = {}
if aC.nparams then
for c = 1, aC.nparams do
b[c] = ag("p%d", c)
end
if aC.isvararg then
b[#b + 1] = "..."
end
end
return ag(
'function (%s) --[[ Function Name: "%s" ]] end',
ar(b, ", "),
aC.namewhat or aC.name or ""
)
end
return "function () end"
end
local function aB(aC)
local b = 1
local c = {}
while b <= #aC do
local d = af(aC, b, b)
if d == "\n" then
c[b] = "\\n"
elseif d == "\t" then
c[b] = "\\t"
elseif d == '"' then
c[b] = '\\"'
else
local e = ai(d)
if e < 32 or e > 126 then
c[b] = ag("\\%d", e)
else
c[b] = d
end
end
b = b + 1
end
return ar(c)
end
local function aC(b)
if b == am then
return "math.huge"
elseif b == -am then
return "-math.huge"
end
return ay(b)
end
local function b(c, d)
local e = an(c)
local f = c
if e == "string" then
if aj(c, "[^_%a%d]+") then
f =
ag(ab.highlighting and '<font color="#00ff00">"%s"</font>' or '"%s"', aB(c))
else
return c
end
elseif e == "table" then
d = d + 1
f = aw(c, d)
elseif e == "number" or e == "boolean" then
if ab.highlighting then
f = ag('<font color="#ffff00">%s</font>', aC(c))
else
f = aC(c)
end
elseif e == "function" then
f = aA(c)
elseif e == "Instance" then
f = ak(c)
else
f = ay(c)
end
return ag("[%s]", f)
end
aw = function(c, d, e)
e = e or {}
if e[c] then
return ag('"%s -- recursive table"', ay(c))
end
e[c] = true
d = d or 0
local f = {}
local g = ah(av, d)
local h = ah(av, d + 1)
local i = 0
for j, k in ao(c) do
local l = i + 1 ~= j
local m = ag(l and "%s = " or "", b(j, d))
local n = an(k)
local o = #f + 1
if n == "string" then
f[o] = ag(
ab.highlighting and '%s%s<font color="#00ff00">"%s"</font>,\n' or '%s%s"%s",\n',
h,
m,
aB(k)
)
elseif n == "number" or n == "boolean" then
f[o] = ag(
ab.highlighting and '%s%s<font color="#ffff00">%s</font>,\n' or "%s%s%s,\n",
h,
m,
aC(k)
)
elseif n == "table" then
f[o] =
ag("%s%s%s,\n", h, m, aw(k, d + 1, e))
elseif n == "userdata" then
f[o] = ag("%s%s newproxy(),\n", h, m)
elseif n == "function" then
f[o] = ag("%s%s%s,\n", h, m, aA(k))
elseif n == "Instance" then
f[o] = ag("%s%s%s,\n", h, m, ak(k))
elseif ax[n] then
f[o] = ag("%s%s%s.new(%s),\n", h, m, n, ay(k))
else
f[o] = ag('%s%s"%s",\n', h, m, ay(k))
end
i = i + 1
end
local j = f[#f]
if j then
f[#f] = `{af(j, 0, -3)}\n`
end
if i > 0 then
if d < 1 then
return ag("{\n%s}", ar(f))
else
return ag("{\n%s%s}", ar(f), g)
end
else
return "{}"
end
end
local c = {}
c.Serialize=function(d)
if an(d) ~= "table" then
error"invalid argument #1 to 'Serialize' (table expected)"
end
ap(an(d) == "table", "")
return aw(d)
end
c.FormatArguments=function(...)
return az(...)
end
c.FormatString=function(d)
if an(d) ~= "string" then
error"invalid argument #1 to 'FormatString' (string expected)"
end
return aB(d)
end
c.UpdateConfig=function(d)
ap(an(d) == "table", "invalid argument #1 to 'UpdateConfig' (table expected)")
ab.spaces = d.spaces or 4
ab.highlighting = d.highlighting
av = ah(" ", ab.spaces or 4)
end
return c
end a.cr=function()local ab=a.cache.cr if not ab then ab={c=aa()}a.cache.cr=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k().State
local ad = a.b()
.HttpService
local ae = a.an()
local af = ae.Req
local ag = ae.GetUrl
local function ah()
return ab.Active and ac.webhook and ac.webhook_url ~= ""
end
local function ai(aj, ak)
return {
author = { name = aj, icon_url = ag"icon.png"},
description = ak,
}
end
local function aj(ak, al, am)
local an = ad:JSONEncode{
username = "Atlas BSS",
avatar_url = ag"icon.png",
content = am,
embeds = ak,
}
local ao = "application/json"
local ap = an
if al then
ao = "multipart/form-data; boundary=boundary"
ap = '--boundary\nContent-Disposition: form-data; name="payload_json"\n\n'
.. an
.. "\n"
.. '--boundary\nContent-Disposition: form-data; name="file[0]"; filename="image.png"\n'
.. "Content-Type: image/png\n\n"
.. al
.. "\n--boundary--"
end
return af({
Method = "POST",
Url = ac.webhook_url,
Headers = { ["Content-Type"] = ao },
Body = ap,
}, "Failed to send webhook:") ~= nil
end
local function ak(al, am)
return aj{ ai(al, am) }
end
return {
CanSend = ah,
CreateEmbed = ai,
Post = aj,
SendEmbed = ak,
}
end a.cs=function()local ab=a.cache.cs if not ab then ab={c=aa()}a.cache.cs=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.RunService
local ad = a.j().Own
local ae = a.cq()
local af = a.cr()
local ag = a.cp()
local ah = a.k().State
local ai = a.cs()
local aj = 80
local ak = 60
local al = 30
local am= {
Info = Color3.fromRGB(225, 225, 225),
Farm = Color3.fromRGB(140, 215, 140),
Boost = Color3.fromRGB(255, 200, 90),
Fight = Color3.fromRGB(255, 150, 130),
Warn = Color3.fromRGB(255, 230, 30),
Error = Color3.fromRGB(255, 80, 80),
}
local function an(...)	local ao = select("#", ...)
local ap = table.create(ao)
for aq = 1, ao do
ap[aq] = tostring((select(aq, ...)))
end
return table.concat(ap, " ")
end
local ao = 20
local ap = 4000
local aq= {}
local function ar(as)
if not ah.webhook_console or not ai.CanSend() then
return
end
table.insert(aq, as)
if #aq >= ao then
local at = string.sub(table.concat(aq, "\n"), 1, ap)
table.clear(aq)
task.spawn(ai.SendEmbed, `Atlas Console - {identifyexecutor()}`, `\`\`\`{at}\`\`\``)
end
end
return function(as, at, au, av)
local aw= {}
local ax= {}
local ay= {}
local az= "All"
local aA
local aB = 0
local aC = true
local b = false
at:GetPropertyChangedSignal"CanvasPosition":Connect(function()
aC = at.CanvasPosition.Y >= at.AbsoluteCanvasSize.Y - at.AbsoluteWindowSize.Y - 4
end)
local function c()
if b then
return
end
b = true
ac.Heartbeat:Once(function()
b = false
local d = math.max(0, au.AbsoluteContentSize.Y - at.AbsoluteWindowSize.Y)
at.CanvasPosition = Vector2.new(0, d)
aC = true
end)
end
local function d(e)
e.Label.Parent = nil
table.insert(ay, e.Label)
end
local function e(f)
local g = table.remove(ay) or ag.CloneLogLabel()
aB += 1
g.LayoutOrder = aB
g.TextColor3 = am[f.Kind]
g.Text = ae.Line(f)
g.Parent = at
table.insert(ax, { Entry = f, Label = g })
if #ax > aj then
d((table.remove(ax, 1) ))
end
end
local function f()
for g, h in ax do
d(h)
end
table.clear(ax)
local g = {}
for h = #aw, 1, -1 do
if ae.Shown(aw[h], az) then
table.insert(g, aw[h])
if #g == aj then
break
end
end
end
for h = #g, 1, -1 do
e(g[h])
end
av.Text = `Now: {aA or "nothing"}`
c()
end
local function g(h, i)
local j, k = ae.Add(aw, h, (os.date"%X"), i)
local l = ab.Log
if k then
table.insert(l, ae.Line(j))
ar(ae.Line(j))
while #l > ak do
table.remove(l, 1)
end
else
l[math.max(#l, 1)] = ae.Line(j)
end
if not as.Visible or not ae.Shown(j, az) then
return
end
local m = ax[#ax]
if not k and m and m.Entry == j then
m.Label.Text = ae.Line(j)
return
end
local n = aC
e(j)
if n then
c()
end
end
local function h()
local i = ab.Task1
return ae.KindOf(if i then i.Name else nil)
end
local function i()
table.clear(aw)
f()
end
local function j()
local k = ab.Notify
local l = {}
for m, n in aw do
if ae.Shown(n, az) then
table.insert(l, ae.Line(n))
end
end
if #l == 0 then
k("Console", "There is nothing to copy", { Type = "warning" })
return
end
local m, n = pcall(setclipboard, table.concat(l, "\n"))
if m then
k("Console", "Console output copied", { Type = "success" })
else
k("Console", `Copy failed: {n}`, { Type = "error" })
end
end
local function k(l)
az = l
f()
end
local function l(...)
for m = 1, select("#", ...) do
local n = select(m, ...)
local o = tostring(if type(n) == "table" then af.Serialize(n) else n)
local p = string.gsub(o, "</?font[^>]*>", ""):split"\n"
g("Info", table.concat(p, "\n", math.max(#p - al + 1, 1)))
end
end
local function m(n, ...)
local o = an(...)
if aA == o then
return
end
aA = o
ab.StatusText = o
if as.Visible then
av.Text = `Now: {o}`
end
if not n then
g(h(), o)
end
end
local n, o = ad(g), ad(m)
return {
Clear = i,
Copy = j,
Refresh = ad(f),
SetFilter = k,
Log = function(...)
n(h(), an(...))
end,
Warn = function(...)
n("Warn", an(...))
end,
Error = function(...)
n("Error", an(...))
end,
Event = n,
Table = ad(l),
Status = o,
}
end
end a.ct=function()local ab=a.cache.ct if not ab then ab={c=aa()}a.cache.ct=ab end return ab.c end end do local function aa()
local ab = a.ax()
local ac = a.cp()
local ad = a.ay()
local ae = a.ct()
local af = a.b()
local ag = af.GuiService
a.cq()
local ai = 8
return function(aj, ak)
local al = ac.CreateConsole()
local am = al.Main
local an = Vector2.new(450, ak.AbsoluteSize.Y)
local ao = ab(am, "Atlas Console", aj, an, Vector2.new(380, 180))
local ap = ad(ao.Bar, "Close", UDim2.new(1, -90, 0, 3.5))
ap.Activated:Connect(function()
am.Visible = false
end)
local aq = ae(am, al.Box, al.Layout, al.Status)
al.CopyButton.Activated:Connect(aq.Copy)
al.ClearButton.Activated:Connect(aq.Clear)
local function ar(as)
for at, au in al.FilterButtons do
au.BackgroundTransparency = if at == as then 0 else 0.7
end
aq.SetFilter(as )
end
for as, at in al.FilterButtons do
at.Activated:Connect(function()
ar(as)
end)
end
ar"All"
local function as()
if am.Visible then
am.Visible = false
else
local at = ao.SetSize(ao.GetExpandedSize().X, ak.AbsoluteSize.Y)
local au = at.X
local av = aj.AbsoluteSize
local aw = ak.AbsolutePosition.X + ak.AbsoluteSize.X + ai
local ax = math.clamp(aw, ai, math.max(ai, av.X - au - ai))
am.Position = UDim2.fromOffset(ax, ak.AbsolutePosition.Y + ag:GetGuiInset().Y)
am.Visible = true
aq.Refresh()
end
end
local at= {
Toggle = as,
Log = aq.Log,
Warn = aq.Warn,
Error = aq.Error,
Table = aq.Table,
Event = aq.Event,
Status = aq.Status,
}
am.Parent = aj
return at
end
end a.cu=function()local ab=a.cache.cu if not ab then ab={c=aa()}a.cache.cu=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
.TweenService
local ae = a.am()
local af = ae.AddCorner
local ag = ae.AddPadding
local ah = ae.AddListLayout
local ai = 95
local aj = 30
local ak = 23
local al
local am
local an
local ao
local function ap()
if al then
return al:Clone()
end
local aq = (Instance.new"TextButton")
aq.AutoButtonColor = false
aq.BackgroundColor3 = Color3.new(1, 1, 1)
aq.BackgroundTransparency = 0.96
aq.BorderSizePixel = 0
aq.Text = ""
aq.Size = UDim2.new(1, 0, 0, 23)
af(aq, 4)
local ar = Instance.new"ImageLabel"
ar.BackgroundTransparency = 1
ar.Position = UDim2.fromOffset(6, 6)
ar.Size = UDim2.fromOffset(12, 12)
ar.Parent = aq
local as = Instance.new"TextLabel"
as.BackgroundTransparency = 1
as.Font = Enum.Font.GothamBold
as.TextColor3 = Color3.fromRGB(237, 237, 237)
as.TextSize = 11.5
as.TextXAlignment = Enum.TextXAlignment.Left
as.Position = UDim2.fromOffset(22, 0)
as.Size = UDim2.new(1, -24, 1, 0)
as.Parent = aq
al = aq
return aq:Clone()
end
local function aq()
if am then
return am:Clone()
end
local ar = (Instance.new"ScrollingFrame")
ar.AutomaticCanvasSize = Enum.AutomaticSize.Y
ar.BackgroundTransparency = 1
ar.BorderSizePixel = 0
ar.CanvasSize = UDim2.new()
ar.ScrollBarThickness = 5
ar.ScrollBarImageTransparency = 1
ar.ScrollingDirection = Enum.ScrollingDirection.Y
ar.VerticalScrollBarInset = Enum.ScrollBarInset.None
ar.Position = UDim2.fromOffset(ai, aj)
ar.Size = UDim2.new(1, -ai, 1, -aj)
ag(ar, { Bottom = 5 })
local as = Instance.new"Frame"
as.BackgroundTransparency = 1
as.BorderSizePixel = 0
as.Size = UDim2.new(1, -5, 1, 0)
ah(as, 5)
as.Parent = ar
am = ar
return ar:Clone()
end
local function ar()
if an then
return an:Clone()
end
local as = Instance.new"Frame"
as.BackgroundTransparency = 1
as.BorderSizePixel = 0
as.ClipsDescendants = true
as.Position = UDim2.fromOffset(ai, aj)
as.Size = UDim2.new(1, -ai - 5, 0, ak)
as.Visible = false
ah(as, 4).FillDirection = Enum.FillDirection.Horizontal
an = as
return as:Clone()
end
local function as()
if ao then
return ao:Clone()
end
local at = Instance.new"TextButton"
at.AutoButtonColor = false
at.AutomaticSize = Enum.AutomaticSize.X
at.BackgroundColor3 = ae.FolderColor
at.BorderSizePixel = 0
at.Font = Enum.Font.GothamBold
at.Text = ""
at.TextColor3 = Color3.fromRGB(237, 237, 237)
at.TextSize = 12
at.Size = UDim2.fromOffset(0, ak)
af(at, 4)
ag(at, { Left = 9, Right = 9 })
ao = at
return at:Clone()
end
local function at(au, av)
if not au.Parent then
return
end
ad:Create(au, ae.Tween16, {
BackgroundTransparency = av,
}):Play()
end
local function au(av, aw, ax)
av.Visible = ax
av.Parent = if ax then aw else nil
end
return function(av, aw, ax, ay, az)
local aA = ap()
aA.TextLabel.Text = aw
aA.ImageLabel.Image = ax or ""
aA.Parent = av.TabButtons
local aB = av.Tabs
local aC = #aB + 1
local b = if az then ar() else nil
local c = if b then aj + ak + 4 else aj
if b then
b.Parent = av.Main
end
local d= {}
local e= {}
local f= {}
local g
local h = aq()
h.Position = UDim2.fromOffset(ai, c)
h.Size = UDim2.new(1, -ai, 1, -c)
h.Visible = false
local i
if ay then
local j = aq()
j.Visible = false
i = j
end
av.Main.Destroying:Once(function()
h:Destroy()
if i then
i:Destroy()
end
end)
aA.MouseEnter:Connect(function()
local j = ac.SelectedTab
if not j or j.Index ~= aC then
at(aA, 0.9)
end
end)
aA.MouseLeave:Connect(function()
local j = ac.SelectedTab
if not j or j.Index ~= aC then
at(aA, 0.96)
end
end)
local function j(k)
if not i then
return
end
local l = k == true
local m = ai / 2
h.Size = if l
then UDim2.new(0.5, -m, 1, -c)
else UDim2.new(1, -ai, 1, -c)
i.Position = UDim2.new(0.5, m, 0, c)
i.Size = UDim2.new(0.5, -m, 1, -c)
au(i, av.Main, h.Visible and l)
for n, o in d do
o.SetLayout(l)
end
end
local function k(l)
if g == l then return end
g = l
for m, n in f do
local o = l == n
n.Button.BackgroundColor3 = if o then ae.ObjectLightColor else ae.FolderColor
n.Button.BackgroundTransparency = 0
for p, q in n.Folders do
q.SetFiltered(not o)
end
end
h.CanvasPosition = Vector2.new()
if i then
i.CanvasPosition = Vector2.new()
end
end
local function l()
for m, n in f do
if n.Button.Visible then
k(n)
return
end
end
k(nil)
end
local function m(n, o)
local p = as()
p.Text = n
p.Parent = b
local q= { Button = p, Folders = o }
table.insert(f, q)
p.MouseEnter:Connect(function()
if g ~= q then
ad:Create(p, ae.Tween16, {
BackgroundColor3 = ae.ObjectLightColor,
BackgroundTransparency = 0.3,
}):Play()
end
end)
p.MouseLeave:Connect(function()
if g ~= q then
ad:Create(p, ae.Tween16, {
BackgroundColor3 = ae.FolderColor,
BackgroundTransparency = 0,
}):Play()
end
end)
local function r()
local s = false
for t, u in o do
if not u.IsHidden() then
s = true
break
end
end
p.Visible = s
if (not s and g == q) or (s and not g) then
l()
end
end
for s, t in o do
e[t] = q
t.SetFiltered(true)
t.OnAvailabilityChanged(r)
end
r()
p.Activated:Connect(function()
k(q)
end)
end
local function n(o)
local p = e[o]
if p and not o.IsHidden() then
k(p)
end
end
local function o(p)
if b then
b.Visible = p
end
if i then
au(i, av.Main, p and ac.Desktop == true)
end
au(h, av.Main, p)
at(aA, if p then 0.85 else 0.96)
end
local function p()
local q = ac.SelectedTab
j(ac.Desktop)
if q then
if q.Index ~= aC then
local r = aB[q.Index]
if r then
r.SetVisible(false)
end
end
q.Name = aw
q.Index = aC
else
ac.SelectedTab = {
Name = aw,
Index = aC,
}
end
o(true)
end
if #aB == 1 then p() end
aA.Activated:Connect(p)
local q= {
Folders = d,
Button = aA,
Left = h,
Right = i,
AddNavGroup = m,
SelectGroup = n,
SetVisible = o,
SetLayout = j,
Select = p,
}
j(ac.Desktop)
table.insert(aB, q)
return q
end
end a.cv=function()local ab=a.cache.cv if not ab then ab={c=aa()}a.cache.cv=ab end return ab.c end end do local function aa()
local ab = a.am()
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
local al = Instance.new"TextLabel"
al.Name = "Value"
al.BackgroundColor3 = ab.ObjectLightColor
al.BorderSizePixel = 0
al.Font = Enum.Font.GothamMedium
al.TextColor3 = Color3.fromRGB(200, 200, 200)
al.TextSize = 14
al.TextTruncate = Enum.TextTruncate.AtEnd
al.Position = UDim2.new(1, -182, 0.25, 0)
al.Size = UDim2.new(0, 146, 0.5, 0)
ac(al, 4)
al.Parent = ah
local am = Instance.new"TextButton"
am.Name = "Back"
am.AutoButtonColor = false
am.BackgroundTransparency = 1
am.Text = ""
am.Position = UDim2.new(1, -26, 0.5, -8)
am.Size = UDim2.fromOffset(16, 16)
am.Parent = ah
for an = 1, 2 do
local ao = Instance.new"Frame"
ao.Name = "Stroke"
ao.AnchorPoint = Vector2.new(0.5, 0.5)
ao.BackgroundColor3 = Color3.fromRGB(165, 170, 178)
ao.BorderSizePixel = 0
ao.Rotation = if an == 1 then 231 else 129
ao.Position = UDim2.fromOffset(8, if an == 1 then 6 else 10)
ao.Size = UDim2.fromOffset(6, 1)
ao.Parent = am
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
end a.cw=function()local ab=a.cache.cw if not ab then ab={c=aa()}a.cache.cw=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k()
local ae = ad.Values
local af = a.b()
.UserInputService
local ag = a.h()
local ah = a.cv()
local ai = a.aN()
local aj = a.am()
local ak = a.cw()
local al = 50
local function am()
local an = ac.SelectedTab
return an ~= nil and an.Name == "Search"
end
return function(an)
local ao = ah(an, "Search")
ao.Button:Destroy()
local ap = ao.Left
local aq = ai(ao, "Search Results", ap.Frame, nil, { Enabled = true })
local ar = aq.Box
local as = ak.CreateContents(ar)
local at = as.TextLabel
local au = as.TextBox
local av= {}
local aw= {}
local ax= {}
local ay
local az, aA = "", 0
local aB = 0
local function aC(b)
local c = aA
aA = b
if c ~= 0 then
av[c].SelectionOutline.Enabled = false
end
if b ~= 0 then
local d = av[b]
d.SelectionOutline.Color = aj.MainColor()
d.SelectionOutline.Enabled = true
local e = ap.AbsoluteWindowSize.Y
local f = d.AbsolutePosition.Y - ap.AbsolutePosition.Y
local g = f + d.AbsoluteSize.Y
if f < 0 or g > e then
local h = if f < 0 or d.AbsoluteSize.Y >= e then f else g - e
local i = math.max(0, ap.AbsoluteCanvasSize.Y - e)
local j = ap.CanvasPosition
ap.CanvasPosition = Vector2.new(j.X, math.clamp(j.Y + h, 0, i))
end
end
end
local function b(c)
local d = aw[c]
if d and d.IsAvailable() then
au:ReleaseFocus()
d.NavigateTo()
end
end
local function c()
aC(0)
ap.CanvasPosition = Vector2.new()
local d = aB
aB = 0
if az == "" then
at.Text = "Search settings by name"
else
local e = 0
local f
for g, h in ax do
if not h.IsAvailable() or not h.SearchText:find(az, 1, true) then
continue
end
e += 1
if e > al then
continue
end
aB = e
local i = aB
local j = av[i]
if not j then
local k = ak.CloneResult()
j = k
k.LayoutOrder = i + 2
k.Parent = ar
av[i] = k
local function l()
b(i)
end
k.Activated:Connect(l)
k.Back.Activated:Connect(l)
k.MouseEnter:Connect(function()
k.BackgroundTransparency = 0.4
end)
k.MouseLeave:Connect(function()
k.BackgroundTransparency = 0
end)
end
if aw[i] ~= h then
aw[i] = h
j.Visible = true
j.Path.Text = h.Path
j.Title.Text = h.Title
end
local k = h.ID
local l = if k then ae[k] else nil
if k and ad.IsPrivate(k) then
j.Value.Text = "Hidden"
elseif l == nil then
j.Value.Text = h.Kind
elseif type(l) == "boolean" then
j.Value.Text = if l then "On" else "Off"
elseif type(l) == "table" then
f = f or {}
for m, n in l do
if n then
table.insert(f, m)
end
end
table.sort(f)
local m = table.concat(f, ", ")
table.clear(f)
if h.Blacklist then
j.Value.Text = if m == "" then "All" else `All except {m}`
else
j.Value.Text = if m == "" then "None" else m
end
else
j.Value.Text = tostring(l)
end
end
at.Text = if aB == 0
then "No matching pages or settings"
elseif e > aB then `{aB} of {e} result(s)`
else `{e} result(s) across the menu`
end
for e = aB + 1, d do
av[e].Visible = false
aw[e] = nil
end
end
local function d()
au:ReleaseFocus()
if am() and ay then
local e = ay
ay = nil
e.Select()
end
end
au.FocusLost:Connect(function(e)
local f = if aA == 0 then 1 else aA
aC(0)
if e and am() then
b(f)
end
end)
ag.Add("search_navigation", af.InputBegan:Connect(function(e)
if e.KeyCode == Enum.KeyCode.Tab and am() and au:IsFocused() then
local f = aB
if f > 0 then
local g = af:IsKeyDown(Enum.KeyCode.LeftShift)
or af:IsKeyDown(Enum.KeyCode.RightShift)
if g then
aC(if aA <= 1 then f else aA - 1)
else
aC(aA % f + 1)
end
end
end
end))
au:GetPropertyChangedSignal"Text":Connect(function()
local e = au.Text
local f, g = e:gsub("\t", "")
if g > 0 then
local h = au.CursorPosition
au.Text = f
if h > 0 then
local i, j =e:sub(1, h - 1):gsub("\t", "")
au.CursorPosition = h - j
end
end
local h = string.lower(f:match"^%s*(.-)%s*$"or "")
if h ~= az then
az = h
c()
end
end)
local function e()
if am() then
d()
else
local f = ac.SelectedTab
ay = if f then an.Tabs[f.Index] else nil
ao.Select()
au.Text = ""
au:CaptureFocus()
end
end
local function f(g)
ax = g
c()
end
return {
TextBox = au,
IsOpen = am,
Close = d,
Toggle = e,
SetItems = f,
}
end
end a.cx=function()local ab=a.cache.cx if not ab then ab={c=aa()}a.cache.cx=ab end return ab.c end end do local function aa()
local ab = a.am()
return function(ac, ad)
local ae = Instance.new"ImageButton"
ae.BackgroundTransparency = 1
ae.Image = "rbxasset://textures/ui/TopBar/iconBase.png"
ae.Position = UDim2.new(0.76, 0, 0.02, 0)
ae.Size = UDim2.fromOffset(44, 44)
ae.Visible = false
ab.AddCorner(ae, 6)
local af = Instance.new"ImageLabel"
af.BackgroundTransparency = 1
af.Image = "rbxassetid://120901539385431"
af.Position = UDim2.fromOffset(8, 8)
af.Size = UDim2.fromOffset(28, 28)
af.Parent = ae
local ag = Instance.new"UIDragDetector"
ag.Parent = ae
local ah
local ai= {}
local function aj()
for ak, al in ai do
al.Visible = true
end
table.clear(ai)
ad.Visible = true
end
local function ak()
for al, am in ac:GetChildren() do
if am:IsA"GuiObject"and am ~= ae and am.Visible then
am.Visible = false
table.insert(ai, am)
end
end
end
ag.DragStart:Connect(function(al)
ah = al
end)
ag.DragEnd:Connect(function(al)
if ah and (al - ah).Magnitude < 4 then
if ad.Visible then
ak()
else
aj()
end
end
ah = nil
end)
ae.Parent = ac
return function(al)
if ae.Visible and not al then
aj()
end
ae.Visible = al
end
end
end a.cy=function()local ab=a.cache.cy if not ab then ab={c=aa()}a.cache.cy=ab end return ab.c end end do local function aa()
local ab = a.b()
.TweenService
local ac = a.am()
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
end a.cz=function()local ab=a.cache.cz if not ab then ab={c=aa()}a.cache.cz=ab end return ab.c end end do local function aa()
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
end a.cA=function()local ab=a.cache.cA if not ab then ab={c=aa()}a.cache.cA=ab end return ab.c end end do local function aa()
local ab = a.k()
local ac = a.am()
local ad, ae = 5, 10
local af, ag = 18, 2
local ah = (af + ag) / 2
local ai= {
Red = Color3.fromRGB(120, 38, 34),
Blue = Color3.fromRGB(38, 70, 122),
White = Color3.fromRGB(92, 92, 92),
Empty = Color3.fromRGB(48, 48, 48),
Locked = Color3.fromRGB(28, 28, 28),
}
local aj= {
Combo = Color3.fromRGB(255, 205, 60),
From = Color3.fromRGB(255, 255, 255),
}
for ak, al in a.bN()
do
aj[`Combo{ak}`] = al
end
return function(ak, al)
local am = Instance.new"Frame"
am.BackgroundTransparency = 1
am.Size = UDim2.new(1, -6, 0, ae * (af + ag) + ah)
local an= {}
for ao = 1, ad do
for ap = 1, ae do
local aq = Instance.new"TextLabel"
aq.BackgroundColor3 = ai.Locked
aq.BorderSizePixel = 0
aq.Font = Enum.Font.GothamMedium
aq.Text = ""
aq.TextColor3 = Color3.new(1, 1, 1)
aq.TextSize = 10
aq.TextTruncate = Enum.TextTruncate.AtEnd
local ar = (ae - ap) * (af + ag) + (if ao % 2 == 0 then 0 else ah)
aq.Position = UDim2.new((ao - 1) / ad, 1, 0, ar + 1)
aq.Size = UDim2.new(1 / ad, -ag - 1, 0, af - 1)
ac.AddCorner(aq, 4)
local as = Instance.new"UIStroke"
as.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
as.Thickness = 1.5
as.Enabled = false
as.Parent = aq
aq.Parent = am
an[ao * 100 + ap] = { Label = aq, Stroke = as }
end
end
ab.GetEvents(al).Update = function(ao)
if type(ao) ~= "table" then
return
end
for ap, aq in an do
local ar= ao[ap]
aq.Label.Text = if ar then ar.Text else ""
aq.Label.BackgroundColor3 = ai[if ar then ar.Color else "Locked"] or ai.White
local as = if ar and ar.Mark then aj[ar.Mark] else nil
aq.Stroke.Enabled = as ~= nil
if as then
aq.Stroke.Color = as
end
end
end
am.Parent = ak
return am
end
end a.cB=function()local ab=a.cache.cB if not ab then ab={c=aa()}a.cache.cB=ab end return ab.c end end do local function aa()
local ab = a.b()
.TextService
local ac = a.k()
local ad, ae = 17, 3
local af = 1000
return function(ag, ah)
ag.TextWrapped = true
ag.TextTruncate = Enum.TextTruncate.None
ag.TextYAlignment = Enum.TextYAlignment.Top
local ai = ad
local function aj()
local ak = ag.Text
local al = ak ~= ""
local am = ad
local an = ac.Values.window_scale
local ao = if type(an) == "number" then math.clamp(an, 50, 200) / 100 else 1
local ap = ag.AbsoluteSize.X / ao
if al and ap > ad then
local aq = ab:GetTextSize(ak, ag.TextSize, ag.Font, Vector2.new(ap, af))
am = math.max(math.ceil(aq.Y) + ae, ad)
end
if am ~= ai or al ~= ag.Visible then
ai = am
ag.Visible = al
ag.Size = UDim2.new(1, 0, 0, am)
ah(ag, am)
end
end
ag:GetPropertyChangedSignal"Text":Connect(aj)
ag:GetPropertyChangedSignal"AbsoluteSize":Connect(aj)
aj()
end
end a.cC=function()local ab=a.cache.cC if not ab then ab={c=aa()}a.cache.cC=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.aA()
local ae = a.am()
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
al,
am,
an
)
local ao = ah()
local ap = ao.TextBox
local aq = if an then an.Width else nil
local ar = if an then an.Number else nil
local as = if an then an.Clear else nil
if aq then
ao.Size = UDim2.fromOffset(aq, 20)
end
local at = if al == nil then "" else tostring(al)
local function au(av)
ap.Text = if av
then at
elseif at == "" then aj
elseif ac.IsPrivate(ak) then `{aj}: [hidden]`
else `{aj}: {at}`
end
au(false)
ap.Focused:Connect(function() au(true) end)
ap.FocusLost:Connect(function()
local av = if ar then tonumber(ap.Text) else ap.Text
if av then
at = tostring(av)
if am then
am(ak, av)
end
end
if as then at = "" end
au(false)
end)
ac.BindUpdate(ao, ak, function(av)
if as then
return
end
if av == nil then
at = ""
elseif ar then
local aw = tonumber(av)
at = if aw then tostring(aw) else ""
else
at = tostring(av)
end
au(ap:IsFocused())
end)
local av = ao
if an and an.Indent then
av = Instance.new"Frame"
av.BackgroundTransparency = 1
av.Size = if aq then UDim2.fromOffset(aq + 22, 20) else ao.Size
local aw = Instance.new"ImageLabel"
aw.BackgroundTransparency = 1
aw.Image = ae.IndentIcon
aw.Position = UDim2.fromOffset(5, 4)
aw.Size = UDim2.fromOffset(12, 12)
aw.Parent = av
ao.Position = UDim2.fromOffset(22, 0)
ao.Size = UDim2.new(1, -22, 1, 0)
ao.Parent = av
end
ad.Bind(av, an and an.ShowIf)
av.Parent = ai
return av
end
end a.cD=function()local ab=a.cache.cD if not ab then ab={c=aa()}a.cache.cD=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.b()
local ae = ad.GuiService
local af = a.ay()
local ag = a.aM()
local ah = a.az()
local ai = a.aB()
local aj = a.cA()
local ak = a.cD()
local al = a.aA()
local am = a.am()
local an = am.OriginalColor
local ao
local function ap(aq)
return string.format("%d, %d, %d", math.round(aq.R * 255), math.round(aq.G * 255), math.round(aq.B * 255))
end
local function aq()
if not ao then
local ar = Instance.new"Frame"
ao = ar
ar.BackgroundTransparency = 1
ar.BorderSizePixel = 0
ar.Size = UDim2.fromOffset(180, 180)
local as = Instance.new"UIDragDetector"
as.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
as.Parent = ar
local at = Instance.new"ImageLabel"
at.BackgroundTransparency = 1
at.Image = "rbxassetid://102199950536953"
at.Size = UDim2.fromScale(1, 1)
at.Parent = ar
local au = Instance.new"ImageLabel"
au.AnchorPoint = Vector2.new(0.5, 0.5)
au.BackgroundTransparency = 1
au.Image = "rbxassetid://93079291196574"
au.Size = UDim2.fromOffset(20, 20)
au.Parent = at
end
return (ao
):Clone()
end
return function(
ar,
as,
at,
au,
av,
aw,
ax
)
local ay, az = pcall(Color3.fromHex, av)
local aA = if ay then az else am.MainColor()
local aB = ag(as, at)
al.Bind(aB, ax and ax.ShowIf)
local aC
local b
local c = aA
local d, e, f = aA:ToHSV()
local g = `colorpicker:{au}:brightness`
local h = `colorpicker:{au}:hex`
local i = `colorpicker:{au}:rgb`
aB.Activated:Connect(function()
if b then
b:Destroy()
b = nil
aC = nil
return
end
local j = ah(ar.Screen, ar.Main, "Color Picker")
b = j.Instance
j.Box.TextBox:Destroy()
aj(j.Box, 10)
j.Instance.Destroying:Once(function()
b = nil
aC = nil
end)
local k = ae:GetGuiInset()
local l
local m
local n = aq()
local o = n.ImageLabel.ImageLabel
n.Parent = j.Box
local p = ai(j.Box, "", g, 0, 1, f, function(p, q)
if aC then
aC(d, e, q, true)
end
end, { Step = 0.01, NoTextBox = true })
local q = ac.GetUpdateEvent(g)
p.BackgroundColor3 = Color3.new(1, 1, 1)
for r, s in p:GetChildren() do
if s:IsA"GuiObject"and s.Name ~= "Drag" then
s.Visible = false
end
end
ak(j.Box, "Hex", h, "", function(r, s)
if aC and type(s) == "string" then
local t, u = pcall(Color3.fromHex, s)
if t then
local v, w, y = u:ToHSV()
aC(v, w, y, true)
else
l(`#{c:ToHex()}`)
end
end
end)
ak(j.Box, "RGB", i, "", function(r, s)
if aC and type(s) == "string" then
local t, u, v = s:match"^(%d+),%s*(%d+),%s*(%d+)$"
t, u, v = tonumber(t), tonumber(u), tonumber(v)
if t and u and v and t <= 255 and u <= 255 and v <= 255 then
local w = Color3.fromRGB(t, u, v)
local y, z, A = w:ToHSV()
aC(y, z, A, true)
else
m(ap(c))
end
end
end)
l = ac.GetUpdateEvent(h)
m = ac.GetUpdateEvent(i)
ac.Events[g] = nil
ac.Events[h] = nil
ac.Events[i] = nil
local r = Instance.new"ImageLabel"
r.AnchorPoint = Vector2.new(0.5, 0.5)
r.BackgroundTransparency = 1
r.Image = "rbxassetid://15702060640"
r.Size = UDim2.fromOffset(20, 20)
r.Parent = p
local s = Instance.new"UIGradient"
s.Parent = p
local t
local u
aC = function(v, w, y, z)
d, e, f = v, w, y
local A = Color3.fromHSV(v, w, y)
c = A
if v ~= t or w ~= u then
t, u = v, w
s.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(v, w, 1))
local B = w / 2
local C = v * 2 * math.pi - math.pi
o.Position = UDim2.fromScale(0.5 + math.cos(C) * B, 0.5 - math.sin(C) * B)
end
r.Position = UDim2.fromScale(y, 0.5)
if q then
q(y)
end
local B = `#{A:ToHex()}`
l(B)
m(ap(A))
if z and aw then
aw(au, B)
end
end
n.UIDragDetector.DragContinue:Connect(function(v)
if aC then
local w = (v - k - n.AbsolutePosition) / n.AbsoluteSize - Vector2.new(0.5, 0.5)
local y = w * Vector2.new(1, -1)
local z = (math.atan2(y.Y, y.X) + math.pi) / (2 * math.pi)
local A = math.min(y.Magnitude * 2, 1)
aC(z, A, f, true)
end
end)
aC(d, e, f)
local v = af(j.Bar, "Reset", UDim2.new(1, -155, 0, 3.5))
v.Activated:Connect(function()
if aC then
local w, y, z = an:ToHSV()
aC(w, y, z, true)
end
end)
end)
ac.GetEvents(au).Update = function(j)
if type(j) == "string" then
local k, l = pcall(Color3.fromHex, j)
if k and l:ToHex() ~= c:ToHex() then
c = l
d, e, f = l:ToHSV()
if aC then
aC(d, e, f)
end
end
end
end
return aB
end
end a.cE=function()local ab=a.cache.cE if not ab then ab={c=aa()}a.cache.cE=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.am()
local ae = a.cz()
local af = a.cv()
local ag = a.aN()
local ah = a.cA()
local ai = a.cB()
local aj = a.cC()
local ak = a.aE()
local al = a.aD()
local am = a.aW()
local an = a.aB()
local ao = a.cD()
local ap = a.aM()
local aq = a.cE()
local function ar(as, at, au)
ac.Set(as, at, au)
end
local function as(
at,
au,
av,
aw,
ax,
ay,
az,
aA
)
local function aB()
return ay.Visible and not aA.IsHidden()
end
local function aC()
az.Select()
az.SelectGroup(aA)
aA.SetOpen(true)
task.delay(0.12, function()
local b = ay.Parent
while b and not b:IsA"ScrollingFrame"do
b = b.Parent
end
if not b or not b:IsA"ScrollingFrame"then
return
end
local c = ay.AbsolutePosition.Y - b.AbsolutePosition.Y + b.CanvasPosition.Y - 12
local d = math.max(0, b.AbsoluteCanvasSize.Y - b.AbsoluteWindowSize.Y)
b.CanvasPosition = Vector2.new(0, math.clamp(c, 0, d))
ae(ay)
end)
end
return {
Title = at,
Path = au,
Kind = av,
ID = aw,
Blacklist = ax,
SearchText = string.lower(`{at}{aw or ""}`),
IsAvailable = aB,
NavigateTo = aC,
}
end
return function(at, au)
local av = {}
for aw, ax in au do
local ay = false
local az = false
local aA= {}
local aB= {}
for aC, b in ax.Children do
if b.Kind == "navbar" then
ay = true
aB[b] = {}
for c, d in b.Children do
table.insert(aA, {
Data = d,
Group = b,
})
end
else
table.insert(aA, {
Data = b,
})
end
end
for aC, b in aA do
local c = b.Data.Options
if c and c.Right then
az = true
break
end
end
local aC = af(at, ax.Title, ax.Icon, az, ay)
for b, c in aA do
local d = c.Data
local e = c.Group
local f = ag(
aC,
d.Title,
aC.Left.Frame,
if aC.Right then aC.Right.Frame else nil,
d.Options
)
if e then
table.insert(aB[e], f)
end
if not d.Children then
continue
end
local g = if e and e.Title ~= d.Title
then `{ax.Title} / {e.Title} / {d.Title}`
else `{ax.Title} / {d.Title}`
for h, i in d.Children do
local j
local k
local l = false
if i.Kind == "label" then
local m = ak(f.Box, i.Text, i.ID, i.Options)
if i.Options and i.Options.Wrap then
aj(m, f.SetChildHeight)
end
continue
elseif i.Kind == "space" then
ah(f.Box, i.Height)
continue
elseif i.Kind == "hivemap" then
ai(f.Box, i.ID)
continue
elseif i.Kind == "button" then
j = ap(f.Box, i.Title, i.ID, i.Options)
k = "Button"
elseif i.Kind == "switch" then
local m = ac.Values[i.ID]
local n = if type(m) == "boolean" then m else i.Default
j = al(f.Box, i.Title, i.ID, n, ar, i.Options)
k = "Switch"
elseif i.Kind == "dropdown" then
local m = ac.Values[i.ID]
local n = if m ~= nil then m else i.Default
local o = i.Options
local p = if o and o.Clear then ac.RunAction else ar
l = o ~= nil and o.Blacklist == true
local q
q = am(
f.Box,
i.Title,
i.ID,
i.Values,
n,
p,
o,
function(r)
f.SetChildHeight(q, r)
end
)
j = q
k = "Dropdown"
elseif i.Kind == "slider" then
k = "Slider"
local m = ac.Values[i.ID]
local n = if type(m) == "number"
and m <= i.Max
and m >= i.Min
then m
else (i.Default or i.Min)
j = an(
f.Box,
i.Title,
i.ID,
i.Min,
i.Max,
n,
ar,
i.Options
)
elseif i.Kind == "textbox" then
local m = ac.Values[i.ID]
local n = if m ~= nil then m else i.Default
local o = i.Options
local p= if o and o.Clear
then ac.RunAction
else ar
j = ao(f.Box, i.Title, i.ID, n, p, o)
k = "TextBox"
elseif i.Kind == "colorpicker" then
local m = ac.Values[i.ID]
local n = if type(m) ~= "string"
then (i.Default or `#{ad.OriginalColor:ToHex()}`)
else m
j = aq(at, f.Box, i.Title, i.ID, n, ar, i.Options)
k = "ColorPicker"
else
warn(`Unknown item kind: {i.Kind}`)
continue
end
table.insert(
av,
as(i.Title, g, k, i.ID, l, j, aC, f)
)
end
end
for b, c in ax.Children do
if c.Kind == "navbar" then
aC.AddNavGroup(c.Title, aB[c])
end
end
end
return av
end
end a.cF=function()local ab=a.cache.cF if not ab then ab={c=aa()}a.cache.cF=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.j().Own
local ae = a.h()
local af = a.b()
local ag = af.CoreGui
local ah = af.UserInputService
local ai = af.WaitWhile
local aj = a.cm()
local ak = a.am()
local al = ak.AddCorner
local am = ak.AddPadding
local an = ak.AddListLayout
local ao = a.ay()
local ap = a.co()
local aq = a.cu()
local ar = a.cx()
local as = a.cy()
local at = a.ax()
local au = a.cF()
return function(av)
if _G.atlas then
_G.atlas:Destroy()
ai(function()
return _G.atlas ~= nil
end, 3)
end
local aw = Instance.new"ScreenGui"
aw.DisplayOrder = -1
aw.ScreenInsets = Enum.ScreenInsets.None
local ax = pcall(function()
aw.Parent = if gethui then gethui() else ag
end)
if not ax or not aw.Parent then
aw.ResetOnSpawn = false
aw.Parent = af.LocalPlayer.PlayerGui
end
_G.atlas = aw
local ay = Vector2.new(aj.WindowSize(aw.AbsoluteSize.X, aw.AbsoluteSize.Y))
ac.Desktop = aj.TwoColumns(ay.X, ay.Y)
local az= {}
local aA = (Instance.new"Frame")
aA.Active = true
aA.BackgroundColor3 = ak.BackgroundColor
aA.BorderSizePixel = 0
aA.ClipsDescendants = true
al(aA, 5)
aA.Parent = aw
ac.Window = aA
local aB = Instance.new"Frame"
aB.BackgroundColor3 = ak.TabsBackColor
aB.BorderSizePixel = 0
aB.Position = UDim2.fromOffset(0, 25)
aB.Size = UDim2.new(0, 90, 1, -25)
al(aB, 5)
aB.Parent = aA
local aC = Instance.new"ScrollingFrame"
aC.AutomaticCanvasSize = Enum.AutomaticSize.Y
aC.BackgroundTransparency = 1
aC.BorderSizePixel = 0
aC.CanvasSize = UDim2.new()
aC.ScrollBarThickness = 0
aC.ScrollingDirection = Enum.ScrollingDirection.Y
aC.Position = UDim2.fromOffset(5, 5)
aC.Size = UDim2.new(1, -5, 1, -10)
am(aC, { Right = 10, Bottom = 10 })
an(aC, 4)
aC.Parent = aB
local function b(c)
local d = aj.TwoColumns(c.X, c.Y)
if d ~= ac.Desktop then
ac.Desktop = d
local e = ac.SelectedTab
local f = if e then az[e.Index] else nil
if f then
f.SetLayout(d)
end
end
end
local c = at(aA, av, aw, ay, Vector2.new(450, 280), {
OnSizeChanged = b,
})
local d = c.Bar
local e = d.TextLabel
local function f(g)
local h = if g and g:match"%S"then g else nil
e.Text = h or av
end
local g, h = aw.AbsoluteSize, c.GetExpandedSize()
aA.Position = UDim2.fromOffset(aj.WindowPosition(g.X, g.Y, h.X, h.Y))
local i = as(aw, aA)
ac.Notify = ad(ap(aw))
local j
local k = aq(aw, aA)
local l = ao(d, "Console", UDim2.new(1, -90, 0.1, 0))
l.Activated:Connect(k.Toggle)
ac.Console = k
ae.Add("keybinds", ah.InputBegan:Connect(function(m)
if m.KeyCode == Enum.KeyCode.Semicolon then
if ah:GetFocusedTextBox() then
return
end
aA.Visible = not aA.Visible
return
end
if j then
if m.KeyCode == Enum.KeyCode.Escape and j.IsOpen() then
j.Close()
return
end
if m.KeyCode == Enum.KeyCode.F and (
ah:IsKeyDown(Enum.KeyCode.LeftControl)
or ah:IsKeyDown(Enum.KeyCode.RightControl)
) then
local n = ah:GetFocusedTextBox()
if not n or n == j.TextBox then
aA.Visible = true
c.SetCollapsed(false)
j.Toggle()
end
end
end
end))
local m= function(m, n)
j = ar(m)
local o = ao(d, "Search", UDim2.new(1, -155, 0.1, 0))
o.Activated:Connect(j.Toggle)
local p = au(m, n)
j.SetItems(p)
end
return {
Screen = aw,
Main = aA,
TabButtons = aC,
Tabs = az,
SetTitle = f,
SetMobileToggle = i,
Load = m,
}
end
end a.cG=function()local ab=a.cache.cG if not ab then ab={c=aa()}a.cache.cG=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.L().List
local ad = a.h()
local ae = a.o()
local af = a.b()
.WaitWhile
local ag = a.ao()
.Close
return function(ah)
ab.Active = false
ab.Context.Cancelled = true
ag()
ad.DisconnectAll()
ae.CancelAll()
local ai = ab.Gyro
local aj = ab.Root
if ai then
ai:Destroy()
ab.Gyro = nil
end
af(function()
return aj.AssemblyLinearVelocity.Magnitude > 0.1
end, 2)
for ak in ac do
restorefunction(ak)
end
if _G.atlas == ah then
_G.atlas = nil
end
end
end a.cH=function()local ab=a.cache.cH if not ab then ab={c=aa()}a.cache.cH=ab end return ab.c end end do local function aa()
local function ab(ac, ad, ae)
local af
if ac == "BluePortal" or ac == "RedPortal" then
af = 1.5
elseif ac == "BlueCannon" or ac == "YellowCannon" or ac == "Slingshot" then
af = 2 + ad / 90
else
af = 0.6 + ad / 110
end
return af * ae
end
return ab
end a.cI=function()local ab=a.cache.cI if not ab then ab={c=aa()}a.cache.cI=ab end return ab.c end end do local function aa()a.g()
local ac = a.cI()
return function(
ad,
ae,
af,
ag
)
local ah= {}
local ai= {}
for aj, ak in ae do
local al = ad[aj]
if not al then
continue
end
local am= { Position = al, Left = math.huge }
table.insert(ah, am)
for an, ao in ak do
local ap = ad[an]
if ap and ao then
local aq = ac(ao, (ap - al).Magnitude, ag)
table.insert(ai, { Entrance = am, Landing = ap, Cost = aq })
am.Left = math.min(am.Left, aq + (ap - af).Magnitude)
end
end
end
for aj = 2, #ah do
local ak = false
for al, am in ai do
for an, ao in ah do
local ap = am.Cost + (am.Landing - ao.Position).Magnitude + ao.Left
if ap < am.Entrance.Left then
am.Entrance.Left = ap
ak = true
end
end
end
if not ak then
break
end
end
local aj= {}
for ak, al in ah do
if al.Left < (al.Position - af).Magnitude then
table.insert(aj, al)
end
end
return function(ak)
local al = (ak - af).Magnitude
for am, an in aj do
local ao = (ak - an.Position).Magnitude + an.Left
if ao < al then
al = ao
end
end
return al
end
end
end a.cJ=function()local ab=a.cache.cJ if not ab then ab={c=aa()}a.cache.cJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.cJ()
local ae = a.cI()
local function af(ag, ah)
return ag.Priority < ah.Priority or (ag.Priority == ah.Priority and ag.Serial < ah.Serial)
end
local function ag(ah, ai)
local aj = ai.Index
while aj > 1 do
local ak = aj // 2
local al = ah[ak]
if not af(ai, al) then
break
end
ah[aj] = al
al.Index = aj
aj = ak
end
ah[aj] = ai
ai.Index = aj
end
local function ah(ai)
local aj = ai[1]
local ak = table.remove(ai)
local al = #ai
if al > 0 and ak then
local am = 1
while am * 2 <= al do
local an = am * 2
if an < al and af(ai[an + 1], ai[an]) then
an += 1
end
local ao = ai[an]
if not af(ao, ak) then break end
ai[am] = ao
ao.Index = am
am = an
end
ai[am] = ak
ak.Index = am
end
return aj
end
local function ai(
aj,
ak,
al,
am,
an,
ao
)
local ap= {}
local aq = am
local ar = aj[aq]
while ar do
local as = ar.Parent
if not as then break end
local at = {
Position = ak[aq],
Label = ar.Label,
}
aq = as
ar = aj[aq]
ap[#ap + 1] = at
end
local as = #ap
for at = 1, as // 2 do
local au = as - at + 1
ap[at], ap[au] = ap[au], ap[at]
end
local at = {
Position = an,
Label = "",
}
ap[as + 1] = at
local au = ap[1]
if au and (au.Label ~= "" or (ao and ao(au.Position))) then
local av = {
Position = ak[al],
Label = "",
}
table.insert(ap, 1, av)
end
return ap
end
return function(
aj,
ak,
al,
am,
an,
ao,
ap,
aq,
ar
)
local as = if aq then aq.Edges else nil
local at = if aq then aq.Nodes else nil
if at and (at[al] or at[am]) then
return nil
end
local au = aj[am]
local av = if ap and ac.Humanoid then math.max(ac.Humanoid.WalkSpeed, 16) else 16
local aw = if ap then ad(aj, ap, au, av) else nil
local ax= {
Serial = al,
Cost = 0,
Heuristic = 0,
Priority = 0,
Index = 1,
Label = "",
}
local ay = { ax }
local az= { [al] = ax }
while #ay > 0 do
local aA = ah(ay)
local aB = aA.Serial
if aB == am then
return ai(az, aj, al, aB, ao, ar)
end
aA.Index = 0
local aC = ak[aB]
local b = if as then as[aB] else nil
if not aC then
continue
end
local c = aj[aB]
local d = if ap then ap[aB] else nil
for e, f in aC do
if (b and b[e]) or (at and at[e]) then
continue
end
local g = az[e]
local h = aj[e]
if (g and g.Index == 0) or not h then
continue
end
local i = (h - c).Magnitude
if d and d[e] == f then
i = ae(f, i, av)
end
local j = aA.Cost + i
if g then
if j >= g.Cost then
continue
end
g.Cost = j
g.Priority = j + g.Heuristic
g.Parent = aB
g.Label = f
ag(ay, g)
else
local k = if aw then aw(h) else (h - au).Magnitude
local l= {
Serial = e,
Cost = j,
Heuristic = k,
Priority = j + k,
Index = #ay + 1,
Parent = aB,
Label = f,
}
az[e] = l
ag(ay, l)
end
end
end
return nil
end
end a.cK=function()local ab=a.cache.cK if not ab then ab={c=aa()}a.cache.cK=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = ac.State.hide_decorations == true
ac.Subscribe("hide_decorations", function(ae)
if ae == true then
ad = true
end
end)
local ae= {
Requires35Bees = function()
return not (ab.Bees >= 35)
end,
RequiresDecorationsDestroyed = function()
return not (ad or ac.State.hide_decorations)
end,
}
local function af(ag, ah, ai)
local aj = ag[ah]
if not aj then
aj = {}
ag[ah] = aj
end
aj[ai] = true
end
return function(ag, ah)
local ai= {}
local aj= {}
local ak= {}
local function al(am)
local an = ak[am]
if an ~= nil then
return an
end
local ao = ae[am]
local ap = true
if ao then
ap = ao()
end
ak[am] = ap
return ap
end
for am, an in ag do
if #an == 0 or not al(am) then
continue
end
for ao, ap in an do
af(ai, ap.From, ap.To)
if ap.BothWays then
af(ai, ap.To, ap.From)
end
end
end
for am, an in ah do
if #an > 0 and al(am) then
for ao, ap in an do
aj[ap] = true
end
end
end
local am = if next(ai) then ai else nil
local an = if next(aj) then aj else nil
return if am or an then { Edges = am, Nodes = an } else nil
end
end a.cL=function()local ab=a.cache.cL if not ab then ab={c=aa()}a.cache.cL=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.LocalPlayer
local ad = a.s().Button
local ae = a.p().WalkTo
return function(af)	local ag = ab.Humanoid
local ah = ab.Root
local ai = workspace.Toys:FindFirstChild(af)
local aj = if ai then ai:FindFirstChild"Platform"else nil
if not ai or not aj or not aj:IsA"BasePart"then
return false
end
local ak = aj.Position
local al = ah.Position - ak
if al:Dot(al) > 144 and not ae(ag, ah, ak, 8, true) then
return false
end
local
am, an =ad("Toys", true, ac, ai)
if an == "Red" then
return false
end
ad("Toys", nil, ac, ai)
task.wait(if af == "Red Cannon" then 0.1 else 1)
return true
end
end a.cM=function()local ab=a.cache.cM if not ab then ab={c=aa()}a.cache.cM=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.WaitWhile
local ad = a.cM()
local ae = a.p()local af = ae.HorizontalDistanceSquared
local ag = ae.Stopped
local ah = ae.MoveTowardFor
local ai = ae.WaitUntilLanded
return function(aj, ak, al)
if not ad"Red Cannon"then
return false
end
local am = ab.Character
local an = ab.Humanoid
local ao = ab.Root
if al == 0 then
ac(function()
return af(ao.Position, aj) > 16
and not ag(an)
end, ak)
else
task.wait(ak)
if ag(an) then
return false
end
an.Jump = true
an.Jump = false
an.Jump = true
an.Jump = false
if not ah(an, ao, aj, al) then
return false
end
an.Jump = true
end
return ai(am, an)
end
end a.cN=function()local ab=a.cache.cN if not ab then ab={c=aa()}a.cache.cN=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.p()
local ad = ac.Stopped
local ae = ac.WalkTo
local af = ac.Jump
local ag = Vector3.new(219, 4, 125)
local ah = Vector3.new(227, 4, 120)
local ai = Vector3.new(219, 18, 132)
return function(aj)
local ak, al = ab.Humanoid, ab.Root
local am = workspace.Decorations.Misc:FindFirstChild"Blue Flower 5"
if not ae(ak, al, if am then ah else ag, 2) then
return false
end
task.wait(0.35)
if ad(ak) then return false end
af()
if am and not ae(ak, al, ai, 2) then
return false
end
return ae(ak, al, aj, 2)
end
end a.cO=function()local ab=a.cache.cO if not ab then ab={c=aa()}a.cache.cO=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.s()
local ae = a.b()
.RunService.PreRender
local af = a.q().ShiftLock
local ag = a.p()local ah = ag.HorizontalDistanceSquared
local ai = ag.Stopped
local aj = 70
local ak = 24
local al = 0.24
local am = 0.65
local an = 0.11
local ao = 145
local ap = 3
local aq = RaycastParams.new()
aq.RespectCanCollide = true
local ar = 0
local function as(at, au)
return math.sqrt(ah(at, au))
end
local function at()
if ad.Cache().EquippedParachute ~= "Glider" then
return nil
end
local au = ac.Humanoid
local av = workspace.Gravity
return {
WalkSpeed = au.WalkSpeed,
JumpSpeed = if au.UseJumpPower then au.JumpPower else math.sqrt(2 * av * au.JumpHeight),
Gravity = av,
RootHeight = au.HipHeight + ac.Root.Size.Y / 2,
}
end
local function au()
aq.ExcludeInstances = { ac.Character }
aq.CollisionGroup = ac.Root.CollisionGroup
end
local function av(aw, ax)
local ay = math.min(ax, math.max(aj - aw.WalkSpeed, 0) / ao)
return aj * ay - ao / 2 * ay * ay + aw.WalkSpeed * (ax - ay)
end
local function aw(ax, ay)
local az, aA = ak, ax.Gravity
return (math.sqrt(az * az + 2 * aA * math.max(ay, 0)) - az) / aA
end
local function ax(ay, az, aA)
local aB, aC, b = ay.WalkSpeed, ay.JumpSpeed, ay.Gravity
local c = aC / b
local d = ak / aj
local e = (aj - aB) / ao
local f = al
while true do
local g = az - aB * f
if g <= 0 then
return nil
end
local h = aC * f - b / 2 * f * f - aA
local i = h - g * d - 3
if i >= 0 then
local j = math.sqrt(i / (b / 2 + d * ao / 2))
if j > e then
local k = ak - d * aB
local l = av(ay, e) - aB * e
local m = i + d * l
j = (math.sqrt(k * k + 2 * b * m) - k) / b
end
local k = av(ay, j)
if k < g then
local l = g - k
return {
Time = f + an + l / aj + j,
OpenTime = f,
CoastDistance = k,
CloseHeight = h - l * d,
}
end
return nil
end
if f >= c then
return nil
end
f = math.min(f + 0.04, c)
end
end
local function ay(az, aA, aB)
local aC = workspace:Raycast(az + Vector3.new(0, 3, 0), Vector3.new(0, -aA - aB - 3, 0), aq)
return if aC then Vector3.new(az.X, aC.Position.Y + aB, az.Z) else nil
end
local function az(aA, aB, aC, b)
local c = Vector3.new(aB.X - aA.X, 0, aB.Z - aA.Z).Unit
if not ay(aB + c * 6, ap, b.RootHeight) then
return false
end
local function d(e)
local f = b.JumpSpeed * e - b.Gravity / 2 * e * e
return aA + c * b.WalkSpeed * e + Vector3.new(0, f, 0)
end
local e = {
d(aC.OpenTime / 2),
d(aC.OpenTime),
aB - c * aC.CoastDistance + Vector3.new(0, aC.CloseHeight, 0),
aB + Vector3.yAxis,
}
local f = CFrame.lookAlong(Vector3.zero, c)
local g = aA
for h, i in e do
local j = i - g
if
workspace:Raycast(g, j, aq)
or workspace:Blockcast(f + g, Vector3.new(3, 4, 3), j, aq)
then
return false
end
g = i
end
return true
end
local function aA(aB, aC, b)
local c = aB.Y - aC.Y + ap
local d = Vector3.new(aC.X, aB.Y, aC.Z)
local e, f = 0, 1
for g = 1, 4 do
local h = (e + f) / 2
local i = ay(aB:Lerp(d, h), c, b.RootHeight)
if i and aB.Y - i.Y < ap then
e = h
else
f = h
end
end
return aB:Lerp(d, e)
end
local function aB(
aC,
b,
c,
d,
e
)
local f = aC[#aC]
if f then
local g = f.Position
local h = g.Y - b.Y > ap
local i = if h then as(g, b) else (b - g).Magnitude
f.WalkTime = i / e.WalkSpeed
end
table.insert(aC, {
Position = b,
Usable = c,
PathIndex = d,
WalkTime = 0,
})
end
local function aC(b, c, d, e)
local f = math.max(c.Y, d.Y)
local g = math.abs(c.Y - d.Y) + ap
local h = math.ceil(as(c, d) / 5)
local i = c
for j = 1, h do
local k = c:Lerp(d, j / h)
local l = Vector3.new(k.X, f, k.Z)
local m = if j == h then d else ay(l, g, e.RootHeight)
if m and i.Y - m.Y > ap then
local n = aA(i, m, e)
if as(i, n) > 1 then
aB(b, n, true, nil, e)
end
end
if j < h then
aB(b, m or k, m ~= nil, nil, e)
i = m or i
end
end
end
local function b(c, d)
local e = #c
local f= {}
local g= {
[e] = 0,
}
local h= {}
for i = e - 1, 1, -1 do
local j = c[i]
local k = j.Position
local l = j.WalkTime + g[i + 1]
if j.Usable then
table.clear(h)
local m = 0
for n = i + 1, e do
m += c[n - 1].WalkTime * d.WalkSpeed
if m > 400 then
break
end
if not c[n].Usable then
continue
end
local o = c[n].Position
local p = as(k, o)
local q = g[n] + 0.15
if p / aj + al + an + q >= l then
continue
end
local r = ax(d, p, o.Y - k.Y)
if r and r.Time + q < l then
table.insert(h, { Landing = n, TotalTime = r.Time + q, Flight = r })
end
end
table.sort(h, function(n, o)
return n.TotalTime < o.TotalTime
end)
for n = 1, math.min(#h, 12) do
local o = h[n]
if az(k, c[o.Landing].Position, o.Flight, d) then
l = o.TotalTime
f[i] = o.Landing
break
end
end
end
g[i] = l
end
return f
end
local function c(
d,
e,
f,
g
)
local h = b(f, g)
local i = 1
while i <= #f do
local j = h[i]
if j then
table.insert(d, { Position = f[i].Position, Label = "" })
table.insert(d, { Position = f[j].Position, Label = "Glide" })
i = j
else
i += 1
local k = f[i]
if k and k.PathIndex then
table.insert(d, e[k.PathIndex])
end
end
end
end
local function d(e, f)
local g = at()
if not g or g.WalkSpeed <= 0 or aj <= g.WalkSpeed or os.clock() < ar then
return f
end
au()
local h= {}
local i= {}
local function j(k, l, m)
local n = ay(k, ap, g.RootHeight)
local o = n or k
if m then
aC(i, m, o, g)
end
aB(i, o, n ~= nil, l, g)
return o
end
local k = j(e)
for l, m in f do
local n = m.Label
if n == "" then
k = j(m.Position, l, k)
elseif n == "Jump" or n == "Jump1" then
k = j(m.Position, l)
else
c(h, f, i, g)
table.insert(h, m)
i = {}
k = j(m.Position)
end
end
c(h, f, i, g)
return h
end
local function e(f, g)
local h = os.clock() + g
while not ai(f) and os.clock() < h do
if f:GetState() == Enum.HumanoidStateType.Running then
return true
end
ae:Wait()
end
return false
end
local function f(g, h, i)
g.Jump = false
if (h:FindFirstChild"SteeringVelocity"~= nil) == i then
return true
end
g.Jump = true
return false
end
local function g(h, i, j, k)
local l = i.Position
local m = os.clock() + 1
while not ai(h) and os.clock() < m and ah(l, i.Position) < 36 do
local n = i.Position
local o = ax(k, as(n, j), j.Y - n.Y)
if o and az(n, j, o, k) then
return o
end
local p = Vector3.new(j.X - n.X, 0, j.Z - n.Z)
if p.Magnitude < 4 then
break
end
h:Move(p.Unit, false)
ae:Wait()
end
return nil
end
local function h(
i,
j,
k,
l,
m
)
local n = os.clock()
local o = n + m.Time + 2
local p = j.Position
local q = Vector3.new(k.X - p.X, 0, k.Z - p.Z).Unit
local r = m.OpenTime
local s, t, u, v = false, false, false, false
local w, y = false, false
ag.Jump()
while os.clock() < o do
if ai(i) then
i.Jump = false
return false
end
local z = j.Position
local A = Vector3.new(k.X - z.X, 0, k.Z - z.Z)
local B = os.clock() - n
if i.FloorMaterial == Enum.Material.Air then
w = true
elseif B > (if w then al else am) then
break
end
local C = A.Magnitude
local D = if C > 0 then A.Unit else Vector3.zero
i:Move(if C > 1 then D else Vector3.zero, false)
if not t and w then
if not s and B >= r then
s = j.CFrame.LookVector:Dot(D) > 0.97
end
if s or not y and B < al then
y = true
t = f(i, j, true)
end
elseif t and not v then
if not u then
local E = aw(l, z.Y - k.Y)
u = A:Dot(q) <= av(l, E)
end
if u then
v = f(i, j, false)
end
end
ae:Wait()
end
i.Jump = false
if not t and os.clock() - n > r + 0.5 then
ar = os.clock() + 30
end
return e(i, 2) and ag.WalkTo(i, j, k, 4, false)
end
local function i(j)
local k, l = ac.Humanoid, ac.Root
local m = at()
if not e(k, 2) then
return false
end
au()
local n = if m then g(k, l, j, m) else nil
if not m or not n then
return ag.WalkTo(k, l, j, 4, false)
end
return h(k, l, j, m, n)
end
local function j(k)
local l, m = ac.Humanoid, ac.Root
local n = at()
if not n or not af(false) or not e(l, 2) then
return false
end
au()
local o = ay(k, ap, n.RootHeight)
local p = if o then g(l, m, o, n) else nil
if not o or not p then
return false
end
return h(l, m, o, n, p) and math.abs(m.Position.Y - o.Y) < ap
end
return {
GetRoute = d,
Glide = i,
GlideOnly = j,
}
end a.cP=function()local ab=a.cache.cP if not ab then ab={c=aa()}a.cache.cP=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.p().WalkTo
local ad = a.cP().GlideOnly
local ae = Vector3.new(-340, 132, -378)
return {
DiamondGlider = ad,
Diamond1 = ad,
Diamond2 = function(af)
return ac(ab.Humanoid, ab.Root, ae, 5) and ad(af)
end,
Diamond3 = ad,
}
end a.cQ=function()local ab=a.cache.cQ if not ab then ab={c=aa()}a.cache.cQ=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.RunService.PreRender
local ad = a.p()local ae = ad.Stopped
local af = ad.MoveTowardFor
local ag = ad.Jump
local ah = ad.WaitUntilLanded
local ai = ad.HorizontalDistanceSquared
local aj = RaycastParams.new()
aj.RespectCanCollide = true
local function ak(al)
task.wait(0.5)
return ah(ab.Character, ab.Humanoid)
end
local function al(am)
task.wait(0.2)
local an, ao = ab.Humanoid, ab.Root
return af(an, ao, am, 0.2)
and af(an, ao, am + Vector3.new(0, 0, 2), 0.2)
end
local function am(an)
local ao, ap, aq = ab.Character, ab.Humanoid, ab.Root
aj.ExcludeInstances = { ao }
local ar = os.clock() + 1
local as = 1.6666666666666665E-2
while not ae(ap) and os.clock() < ar do
local at = aq.Position
local au = Vector3.new(an.X - at.X, 0, an.Z - at.Z)
if au.Magnitude < 4 then
return true
end
local av = au.Unit
ap:Move(av, false)
if ap.FloorMaterial == Enum.Material.Air then
break
end
local aw = math.max(0.1, ap.WalkSpeed * math.min(as, 0.05))
local ax = at + av * aw
if not workspace:Raycast(ax, Vector3.new(0, -6, 0), aj) then
break
end
as = ac:Wait()
end
if ae(ap) then
return false
end
local at = math.sqrt(ai(aq.Position, an))
local au = math.max(1, at / math.max(ap.WalkSpeed, 1) + 0.5)
ag()
return af(ap, aq, an, au)
and ah(ao, ap)
and ai(aq.Position, an) <= 144
and aq.Position.Y >= an.Y - 6
end
return {
DropWait = ak,
TunnelBearDrop = al,
Night = am,
}
end a.cR=function()local ab=a.cache.cR if not ab then ab={c=aa()}a.cache.cR=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
local ad = ac.RunService
local ae = ac.LocalPlayer
local af = a.p()
local ag = af.Stopped
local ah = af.Jump
local function ai(aj)
ab.Humanoid.Health = 0
ae.CharacterAdded:Wait()
task.wait(1)
return not ag(ab.Humanoid)
end
local function aj(ak, al)
local am, an = ab.Humanoid, ab.Root
local ao, ap, aq = ak.X, ak.Y, ak.Z + (if al then 10 else 0)
local ar = os.clock() + 2
while not ag(am) and os.clock() < ar do
local as = an.Position
local at = math.abs(as.Y - ap)
local au = ao - as.X
local av = aq - as.Z
local aw = au * au + av * av
if
al and at < 2 and am:GetState() == Enum.HumanoidStateType.Landed
or not al and aw < 16
then
return true
end
if al or at > 2 then
ah()
end
am:Move(Vector3.new(au, 0, av).Unit, false)
ad.PreRender:Wait()
end
return false
end
local function ak(al)
return aj(al, false)
end
local function al(am)
return aj(am, true)
end
return {
Reset = ai,
MultiJump = ak,
CoconutJump = al,
}
end a.cS=function()local ab=a.cache.cS if not ab then ab={c=aa()}a.cache.cS=ab end return ab.c end end do local function aa()
local ab = a.cN()
local ac = a.cM()
local ad= {
KingBeetle = a.cO(),
Glide = a.cP().Glide,
}
local ae = {
a.cQ(),
a.cR(),
a.cS(),
}
for af, ag in ae do
for ah, ai in ag do
ad[ah] = ai
end
end
local af= {
BluePortal = "Blue Portal",
RedPortal = "Red Portal",
BlueCannon = "Blue Cannon",
YellowCannon = "Yellow Cannon",
Slingshot = "Slingshot",
}
local ag= {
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
return function(ah, ai)
local aj = ad[ah]
if aj then
return aj(ai)
end
local ak = ag[ah]
if ak then
return ab(ai, ak.Delay, ak.Duration)
end
local al = af[ah]
if al then
return ac(al)
end
return nil
end
end a.cT=function()local ab=a.cache.cT if not ab then ab={c=aa()}a.cache.cT=ab end return ab.c end end do local function aa()a.g()
local function ac(ad, ae, af, ag, ah)
while af < ag do
local ai = ae[(af + ag) // 2]
local aj, ak = af, ag
while aj <= ak do
while ae[aj] < ai do
aj += 1
end
while ae[ak] > ai do
ak -= 1
end
if aj <= ak then
ae[aj], ae[ak] = ae[ak], ae[aj]
ad[aj], ad[ak] = ad[ak], ad[aj]
aj += 1
ak -= 1
end
end
if ah <= ak then
ag = ak
elseif ah >= aj then
af = aj
else
return
end
end
end
local function ad(ae, af, ag, ah)
if ag > ah then
return nil
elseif ag == ah then
return { Entry = ae[ag], Axis = "X" }
end
local ai = ae[ag].Position
local aj, ak, al = ai.X, ai.Y, ai.Z
local am, an, ao = aj, ak, al
for ap = ag + 1, ah do
local aq = ae[ap].Position
local ar, as, at = aq.X, aq.Y, aq.Z
aj, ak, al = math.min(aj, ar), math.min(ak, as), math.min(al, at)
am, an, ao = math.max(am, ar), math.max(an, as), math.max(ao, at)
end
local ap, aq, ar = am - aj, an - ak, ao - al
local as= if ap >= aq and ap >= ar then "X" elseif aq >= ar then "Y" else "Z"
for at = ag, ah do
local au = ae[at].Position
af[at] = if as == "X" then au.X elseif as == "Y" then au.Y else au.Z
end
local at = (ag + ah) // 2
ac(ae, af, ag, ah, at)
return {
Entry = ae[at],
Axis = as,
Left = ad(ae, af, ag, at - 1),
Right = ad(ae, af, at + 1, ah),
}
end
local function ae(
af,
ag,
ah,
ai,
aj,
ak
)
local al, am = af.Entry, af.Axis
local an, ao = af.Left, af.Right
local ap= (ag )[am] - (al ).Position[am]
local aq = ap * ap
if ap > 0 then
an, ao = ao, an
end
if an then
ah, ai = ae(an, ag, ah, ai, aj, ak)
end
if not (aq <= ai) then
return ah, ai
end
local ar = al.Position - ag
local as = ar:Dot(ar)
if
as < ai
and not (ak and ak[al.Id])
and not (aj and workspace:Raycast(ag, ar, aj))
then
ah, ai = al.Id, as
end
if ao and aq <= ai then
return ae(ao, ag, ah, ai, aj, ak)
end
return ah, ai
end
return function(af)
local ag= {}
for ah, ai in af do
ag[#ag + 1] = { Id = ah, Position = ai }
end
local ah = ad(ag, table.create(#ag, 0), 1, #ag)
return function(ai, aj, ak, al)
if not ah then
return nil
end
local am = aj or math.huge
return (ae(ah, ai, nil, am * am, ak, al))
end
end
end a.cU=function()local ab=a.cache.cU if not ab then ab={c=aa()}a.cache.cU=ab end return ab.c end end do local function aa()
return {
Points = "47,30,479;47,30,492;47,30,505;47,30,518;47,30,531;47,30,544;47,30,557;60,30,479;60,30,492;60,30,505;60,30,518;60,30,531;60,30,544;60,30,557;73,30,479;73,30,492;73,30,505;73,30,518;73,30,531;73,30,544;73,30,557;86,30,479;86,30,492;86,30,505;86,30,518;86,30,531;86,30,544;86,30,557;31=99,30,505;99,30,518;99,30,531;99,30,544;99,30,557;38=112,30,505;112,30,518;112,30,531;112,30,544;112,30,557;89,18,-61;89,18,-48;89,18,-35;89,18,-22;89,18,-9;89,18,4;102,18,-61;102,18,-48;102,18,-35;102,18,-22;102,18,-9;102,18,4;115,18,-61;115,18,-48;115,18,-35;115,18,-22;115,18,-9;115,18,4;128,18,-61;128,18,-48;128,18,-35;128,18,-22;128,18,-9;128,18,4;141,18,-61;141,18,-48;141,18,-35;141,18,-22;141,18,-9;141,18,4;154,18,-61;154,18,-48;154,18,-35;154,18,-22;154,18,-9;154,18,4;167,18,-61;167,18,-48;167,18,-35;167,18,-22;167,18,-9;167,18,4;180,18,-61;180,18,-48;180,18,-35;180,18,-22;180,18,-9;180,18,4;193,18,-61;193,18,-48;193,18,-35;193,18,-22;193,18,-9;193,18,4;206,18,-61;206,18,-48;206,18,-35;206,18,-22;206,18,-9;206,18,4;29,18,-48;29,18,-35;29,18,-22;29,18,-9;29,18,4;29,18,17;29,18,30;29,18,43;112=42,18,-48;42,18,-35;42,18,-22;42,18,-9;42,18,4;42,18,17;42,18,30;42,18,43;121=55,18,-48;55,18,-35;55,18,-22;55,18,-9;55,18,4;55,18,17;55,18,30;55,18,43;130=68,18,-48;68,18,-35;68,18,-22;68,18,-9;68,18,4;68,18,17;68,18,30;68,18,43;139=81,18,-48;81,18,-35;81,18,-22;81,18,-9;81,18,4;82,18,8;146=81,18,43;81,18,56;-132,18,4;-132,18,17;151=-132,18,43;-132,18,56;-119,18,4;-119,18,17;-119,18,30;-119,18,43;-119,18,56;-106,18,4;-106,18,17;-106,18,30;-106,18,43;-106,18,56;169,18,20;169,18,33;169,18,46;169,18,59;182,18,20;182,18,33;182,18,46;171=195,18,20;195,18,33;195,18,46;195,18,59;176=92,34,36;92,34,49;92,34,62;105,34,23;105,34,36;105,34,49;105,34,62;118,34,23;118,34,36;118,34,49;118,34,62;188=131,34,36;131,34,49;131,34,62;192=144,34,36;144,34,49;144,34,62;157,34,23;157,34,36;157,34,49;157,34,62;121,2,149;121,2,162;121,2,175;121,2,188;121,2,201;121,2,214;121,2,227;121,2,240;134,2,149;134,2,162;134,2,175;134,2,188;134,2,201;134,2,214;134,2,227;134,2,240;147,2,149;147,2,162;147,2,175;147,2,188;147,2,201;147,2,214;147,2,227;147,2,240;160,2,149;160,2,162;160,2,175;160,2,188;160,2,201;160,2,214;160,2,227;160,2,240;173,2,149;173,2,162;173,2,175;173,2,188;173,2,201;173,2,214;173,2,227;173,2,240;186,2,149;186,2,162;186,2,175;186,2,188;186,2,201;186,2,214;186,2,227;186,2,240;199,2,149;199,2,162;199,2,175;199,2,188;199,2,201;199,2,214;199,2,227;199,2,240;212,2,149;212,2,162;212,2,175;212,2,188;212,2,201;212,2,214;212,2,227;212,2,240;225,2,149;225,2,162;225,2,175;225,2,188;225,2,201;225,2,214;225,2,227;225,2,240;238,2,149;238,2,162;238,2,175;238,2,188;238,2,201;238,2,214;238,2,227;238,2,240;29,2,68;29,2,81;29,2,94;29,2,107;29,2,120;42,2,68;42,2,81;42,2,94;42,2,107;42,2,120;55,2,68;55,2,81;55,2,94;55,2,107;55,2,120;68,2,68;68,2,81;68,2,94;68,2,107;68,2,120;81,2,68;81,2,81;81,2,94;81,2,107;81,2,120;94,2,68;94,2,81;94,2,94;94,2,107;94,2,120;107,2,68;107,2,81;107,2,94;107,2,107;107,2,120;120,2,68;120,2,81;120,2,94;120,2,107;120,2,120;133,2,68;133,2,81;133,2,94;133,2,107;133,2,120;146,2,68;146,2,81;146,2,94;146,2,107;146,2,120;159,2,68;159,2,81;159,2,94;159,2,107;159,2,120;172,2,68;172,2,81;172,2,94;172,2,107;172,2,120;185,2,68;185,2,81;185,2,94;185,2,107;185,2,120;198,2,68;198,2,81;198,2,94;198,2,107;198,2,120;211,2,68;211,2,81;211,2,94;211,2,107;211,2,120;224,2,68;224,2,81;224,2,94;224,2,107;224,2,120;237,2,68;237,2,81;237,2,94;237,2,107;237,2,120;272,2,82;272,2,95;272,2,108;272,2,121;285,2,82;285,2,95;285,2,108;285,2,121;298,2,82;298,2,95;298,2,108;298,2,121;311,2,82;311,2,95;311,2,108;311,2,121;324,2,82;324,2,95;324,2,108;324,2,121;337,2,82;337,2,95;337,2,108;337,2,121;287,56,63;287,56,76;287,56,89;300,56,63;300,56,76;300,56,89;313,56,63;313,56,76;313,56,89;326,56,63;326,56,76;326,56,89;-372,66,-214;-372,66,-201;-372,66,-188;-372,66,-175;-372,66,-162;-372,66,-149;-372,66,-136;-372,66,-123;-372,66,-110;-372,66,-97;-372,66,-84;-372,66,-71;-359,66,-214;-359,66,-201;-359,66,-188;-359,66,-175;-359,66,-162;-359,66,-149;-359,66,-136;-359,66,-123;-359,66,-110;-359,66,-97;-359,66,-84;-359,66,-71;-346,66,-214;-346,66,-201;-346,66,-188;-346,66,-175;-346,66,-162;-346,66,-149;-346,66,-136;-346,66,-123;-346,66,-110;-346,66,-97;-346,66,-84;-346,66,-71;-333,66,-214;-333,66,-201;-333,66,-188;-333,66,-175;-333,66,-162;-333,66,-149;-333,66,-136;-333,66,-123;-333,66,-110;-333,66,-97;-333,66,-84;-333,66,-71;-320,66,-214;-320,66,-201;-320,66,-188;-320,66,-175;-320,66,-162;-320,66,-149;-320,66,-136;-320,66,-123;-320,66,-110;-320,66,-97;-320,66,-84;-320,66,-71;-307,66,-214;-307,66,-201;-307,66,-188;-307,66,-175;-307,66,-162;-307,66,-149;-307,66,-136;-307,66,-123;-307,66,-110;-307,66,-97;-307,66,-84;-307,66,-71;-294,66,-214;-294,66,-201;-294,66,-188;-294,66,-175;-294,66,-162;-294,66,-149;-294,66,-136;-294,66,-123;-294,66,-110;-294,66,-97;-294,66,-84;-294,66,-71;-281,66,-214;-281,66,-201;-281,66,-188;-281,66,-175;-281,66,-162;-281,66,-149;-281,66,-136;-281,66,-123;-281,66,-110;-281,66,-97;-281,66,-84;-281,66,-71;-268,66,-214;-268,66,-201;-268,66,-188;-268,66,-175;-268,66,-162;-268,66,-149;-268,66,-136;-268,66,-123;-268,66,-110;-268,66,-97;-268,66,-84;-268,66,-71;509=-255,66,-201;-255,66,-188;-255,66,-175;-255,66,-162;514=-255,66,-136;-255,66,-123;-255,66,-110;-255,66,-97;-255,66,-84;-255,66,-71;-242,66,-214;-242,66,-201;-242,66,-188;-242,66,-175;-242,66,-162;-242,66,-149;-242,66,-136;-242,66,-123;-242,66,-110;-242,66,-97;-242,66,-84;-242,66,-71;-229,66,-214;-229,66,-201;-229,66,-188;-229,66,-175;-229,66,-162;-229,66,-149;-229,66,-136;-229,66,-123;-229,66,-110;-229,66,-97;-229,66,-84;-227,66,-68;-216,66,-214;-216,66,-201;-216,66,-188;-216,66,-175;-216,66,-162;-216,66,-149;-216,66,-136;-216,66,-123;-216,66,-110;-216,66,-97;-223,66,-82;556=-203,66,-214;-203,66,-201;-203,66,-188;-203,66,-175;-203,66,-162;-203,66,-149;-203,66,-136;-203,66,-123;-203,66,-110;-203,66,-97;-203,66,-84;568=-190,66,-214;-190,66,-201;-190,66,-188;-190,66,-175;-190,66,-162;-190,66,-149;-190,66,-136;-190,66,-123;-190,66,-110;-190,66,-97;-190,66,-84;-190,66,-71;-177,66,-214;-177,66,-201;-177,66,-188;-177,66,-175;-177,66,-162;-177,66,-149;-177,66,-136;-177,66,-123;-177,66,-110;-177,66,-97;-177,66,-84;-177,66,-71;-164,66,-214;-164,66,-201;-164,66,-188;-164,66,-175;-164,66,-162;-164,66,-149;-164,66,-136;-164,66,-123;-164,66,-110;-164,66,-97;-164,66,-84;-164,66,-71;-151,66,-214;-151,66,-201;-151,66,-188;-151,66,-175;-151,66,-162;-151,66,-149;-151,66,-136;-151,66,-123;-151,66,-110;-151,66,-97;-151,66,-84;-151,66,-71;-138,66,-214;-138,66,-201;-138,66,-188;-138,66,-175;-138,66,-162;-138,66,-149;-138,66,-136;-138,66,-123;-138,66,-110;-138,66,-97;-138,66,-84;-138,66,-71;-125,66,-214;-125,66,-201;-125,66,-188;-125,66,-175;-125,66,-162;-125,66,-149;-125,66,-136;-125,66,-123;637=-125,66,-97;-125,66,-84;640=108,31,137;108,31,150;108,31,163;108,31,176;108,31,189;108,31,202;108,31,215;108,31,228;108,31,241;108,31,254;121,31,137;121,31,150;121,31,163;121,31,176;121,31,189;121,31,202;121,31,215;121,31,228;121,31,241;121,31,254;134,31,137;134,31,150;134,31,163;134,31,176;134,31,189;134,31,202;134,31,215;134,31,228;134,31,241;134,31,254;147,31,137;147,31,150;147,31,163;147,31,176;147,31,189;147,31,202;147,31,215;147,31,228;147,31,241;147,31,254;160,31,137;160,31,150;160,31,163;160,31,176;160,31,189;160,31,202;160,31,215;160,31,228;160,31,241;160,31,254;173,31,137;173,31,150;173,31,163;173,31,176;173,31,189;173,31,202;173,31,215;173,31,228;173,31,241;173,31,254;186,31,137;186,31,150;186,31,163;186,31,176;186,31,189;186,31,202;186,31,215;186,31,228;186,31,241;186,31,254;199,31,137;199,31,150;199,31,163;199,31,176;199,31,189;199,31,202;199,31,215;199,31,228;199,31,241;199,31,254;212,31,137;212,31,150;212,31,163;212,31,176;212,31,189;212,31,202;212,31,215;212,31,228;212,31,241;212,31,254;225,31,137;225,31,150;225,31,163;225,31,176;225,31,189;225,31,202;225,31,215;225,31,228;225,31,241;740=238,31,137;238,31,150;238,31,163;238,31,176;238,31,189;238,31,202;238,31,215;238,31,228;238,31,241;750=251,31,137;251,31,150;251,31,163;251,31,176;251,31,189;251,31,202;251,31,215;251,31,228;251,31,241;760=272,31,159;272,31,172;285,31,159;285,31,172;298,31,159;298,31,172;311,31,159;311,31,172;324,31,159;324,31,172;337,31,159;337,31,172;350,31,159;350,31,172;363,31,159;363,31,172;291,49,185;291,49,198;304,49,185;304,49,198;317,49,185;317,49,198;330,49,185;330,49,198;786=300,59,209;300,59,222;313,59,209;313,59,222;326,59,209;326,59,222;339,59,209;339,59,222;308,71,228;308,71,241;308,71,254;321,71,228;321,71,241;321,71,254;334,71,228;802=334,71,254;347,71,228;347,71,241;347,71,254;-310,69,430;-310,69,443;-310,69,456;-310,69,469;-310,69,482;-310,69,495;-310,69,508;-297,69,430;-297,69,443;-297,69,456;-297,69,469;-297,69,482;-297,69,495;-297,69,508;-284,69,430;-284,69,443;-284,69,456;-284,69,469;-284,69,482;-284,69,495;-284,69,508;-271,69,430;-271,69,443;-271,69,456;-271,69,469;-271,69,482;-271,69,495;-271,69,508;-258,69,430;-258,69,443;-258,69,456;-258,69,469;-258,69,482;-258,69,495;-258,69,508;-245,69,430;-245,69,443;-245,69,456;-245,69,469;-245,69,482;-245,69,495;-245,69,508;-232,69,430;-232,69,443;-232,69,456;-232,69,469;-232,69,482;-232,69,495;-232,69,508;-219,69,430;-219,69,443;-219,69,456;-219,69,469;-219,69,482;-219,69,495;-219,69,508;-206,69,430;-206,69,443;-206,69,456;-206,69,469;-206,69,482;-206,69,495;-206,69,508;-118,2,214;-118,2,227;-118,2,240;-118,2,253;-105,2,214;-105,2,227;-105,2,240;-105,2,253;-92,2,214;-92,2,227;-92,2,240;-92,2,253;-79,2,214;-79,2,227;-79,2,240;-79,2,253;-66,2,214;-66,2,227;-66,2,240;-66,2,253;-53,2,214;-53,2,227;-53,2,240;-53,2,253;-40,2,214;-40,2,227;-40,2,240;-40,2,253;-27,2,214;-27,2,227;-27,2,240;-27,2,253;-14,2,214;-14,2,227;-14,2,240;-14,2,253;-1,2,214;-1,2,227;-1,2,240;-1,2,253;12,2,214;12,2,227;12,2,240;12,2,253;25,2,214;25,2,227;25,2,240;25,2,253;38,2,214;38,2,227;38,2,240;38,2,253;51,2,214;51,2,227;51,2,240;51,2,253;20,174,-241;929=20,174,-189;20,174,-176;20,174,-163;20,174,-150;20,174,-137;20,174,-124;20,174,-111;33,174,-241;33,174,-228;33,174,-215;33,174,-202;33,174,-189;33,174,-176;33,174,-163;33,174,-150;33,174,-137;33,174,-124;33,174,-111;46,174,-241;46,174,-228;46,174,-215;46,174,-202;46,174,-189;46,174,-176;46,174,-163;46,174,-150;46,174,-137;46,174,-124;46,174,-111;59,174,-241;59,174,-228;59,174,-215;59,174,-202;59,174,-189;59,174,-176;59,174,-163;59,174,-150;59,174,-137;59,174,-124;59,174,-111;72,174,-241;72,174,-228;72,174,-215;72,174,-202;72,174,-189;72,174,-176;72,174,-163;72,174,-150;72,174,-137;72,174,-124;72,174,-111;85,174,-241;85,174,-228;85,174,-215;85,174,-202;85,174,-189;85,174,-176;85,174,-163;85,174,-150;85,174,-137;85,174,-124;85,174,-111;98,174,-241;98,174,-228;98,174,-215;98,174,-202;98,174,-189;98,174,-176;98,174,-163;98,174,-150;98,174,-137;98,174,-124;98,174,-111;1003=111,174,-228;111,174,-215;111,174,-202;111,174,-189;111,174,-176;111,174,-163;111,174,-150;111,174,-137;111,174,-124;111,174,-111;1015=124,174,-215;124,174,-202;124,174,-189;124,174,-176;124,174,-163;124,174,-150;124,174,-137;124,174,-124;124,174,-111;1027=-44,174,-129;-44,174,-116;-44,174,-103;-31,174,-168;-31,174,-155;-31,174,-142;-31,174,-129;-31,174,-116;-31,174,-103;-18,174,-168;-18,174,-155;-18,174,-142;-18,174,-129;-18,174,-116;-18,174,-103;1048=-50,230,-591;-50,230,-578;-50,230,-565;-50,230,-552;-50,230,-539;-50,230,-526;-50,230,-513;-50,230,-500;-50,230,-487;-50,230,-474;-50,230,-461;-37,230,-591;-37,230,-578;-37,230,-565;-37,230,-552;-37,230,-539;-37,230,-526;-37,230,-513;-37,230,-500;-37,230,-487;-37,230,-474;-37,230,-461;-24,230,-591;-24,230,-578;-24,230,-565;-24,230,-552;-24,230,-539;-24,230,-526;-24,230,-513;-24,230,-500;-24,230,-487;-24,230,-474;-24,230,-461;-11,230,-591;-11,230,-578;-11,230,-565;-11,230,-552;-11,230,-539;-11,230,-526;-11,230,-513;-11,230,-500;-11,230,-487;-11,230,-474;-11,230,-461;2,230,-591;2,230,-578;2,230,-565;2,230,-552;2,230,-539;2,230,-526;2,230,-513;2,230,-500;2,230,-487;2,230,-474;2,230,-461;1110=15,230,-500;15,230,-487;15,230,-474;15,230,-461;1121=28,230,-500;28,230,-487;28,230,-474;28,230,-461;1132=41,230,-500;41,230,-487;41,230,-474;41,230,-461;1143=54,230,-500;54,230,-487;54,230,-474;54,230,-461;67,230,-591;67,230,-578;67,230,-565;67,230,-552;67,230,-539;67,230,-526;67,230,-513;67,230,-500;67,230,-487;67,230,-474;67,230,-461;80,230,-591;80,230,-578;80,230,-565;80,230,-552;80,230,-539;80,230,-526;80,230,-513;80,230,-500;80,230,-487;80,230,-474;80,230,-461;93,230,-591;93,230,-578;93,230,-565;93,230,-552;93,230,-539;93,230,-526;93,230,-513;93,230,-500;93,230,-487;93,230,-474;93,230,-461;106,230,-591;106,230,-578;106,230,-565;106,230,-552;106,230,-539;106,230,-526;106,230,-513;106,230,-500;106,230,-487;106,230,-474;106,230,-461;119,230,-591;119,230,-578;119,230,-565;119,230,-552;119,230,-539;119,230,-526;119,230,-513;119,230,-500;119,230,-487;119,230,-474;119,230,-461;-157,1,71;-157,1,84;-157,1,97;-157,1,110;-157,1,123;-157,1,136;-157,1,149;-157,1,162;-157,1,175;-157,1,188;1213=-144,1,71;-144,1,84;-144,1,97;-144,1,110;-144,1,123;-144,1,136;-144,1,149;-144,1,162;-144,1,175;-144,1,188;-144,1,201;-131,1,71;-131,1,84;-131,1,97;-131,1,110;-131,1,123;1231=-131,1,162;-131,1,175;-131,1,188;-131,1,201;-118,1,71;-118,1,84;-118,1,97;-118,1,110;-118,1,123;-118,1,136;-118,1,149;-118,1,162;-118,1,175;-118,1,188;-118,1,201;-105,1,71;-105,1,84;-105,1,97;-105,1,110;-105,1,123;-105,1,136;-105,1,149;-105,1,162;-105,1,175;-105,1,188;-105,1,201;-92,1,71;-92,1,84;-92,1,97;-92,1,110;-92,1,123;-92,1,136;-92,1,149;-92,1,162;-92,1,175;-92,1,188;-92,1,201;-79,1,71;-79,1,84;-79,1,97;-79,1,110;-79,1,123;-79,1,136;-79,1,149;-79,1,162;-79,1,175;-79,1,188;-79,1,201;-66,1,71;-66,1,84;-66,1,97;-66,1,110;-66,1,123;-66,1,136;-66,1,149;-66,1,162;-66,1,175;-66,1,188;-66,1,201;-53,1,71;-53,1,84;-53,1,97;1294=-53,1,123;-53,1,136;-53,1,149;-53,1,162;-53,1,175;-53,1,188;-53,1,201;-40,1,71;-40,1,84;-40,1,97;-40,1,110;-40,1,123;-40,1,136;-40,1,149;-40,1,162;-40,1,175;-40,1,188;-40,1,201;-27,1,71;-27,1,84;-27,1,97;-27,1,110;-27,1,123;-27,1,136;-27,1,149;-27,1,162;-27,1,175;-27,1,188;-27,1,201;-535,121,470;-535,121,483;-535,121,496;-535,121,509;-535,121,522;-535,121,535;-535,121,548;-535,121,561;-535,121,574;-535,121,587;-535,121,600;-522,121,470;-522,121,483;-522,121,496;-522,121,509;-522,121,522;-522,121,535;-522,121,548;-522,121,561;-522,121,574;-522,121,587;-522,121,600;-509,121,470;-509,121,483;-509,121,496;-509,121,509;-509,121,522;-509,121,535;-509,121,548;-509,121,561;-509,121,574;-509,121,587;-509,121,600;-496,121,470;-496,121,483;-496,121,496;-496,121,509;-496,121,522;-496,121,535;-496,121,548;-496,121,561;-496,121,574;-496,121,587;-496,121,600;-483,121,470;-483,121,483;-483,121,496;-483,121,509;-483,121,522;-483,121,535;-483,121,548;-483,121,561;-483,121,574;-483,121,587;-483,121,600;-470,121,470;-470,121,483;-470,121,496;-470,121,509;-470,121,522;-470,121,535;-470,121,548;-470,121,561;-470,121,574;-470,121,587;-470,121,600;-457,121,470;-457,121,483;-457,121,496;-457,121,509;-457,121,522;-457,121,535;-457,121,548;-457,121,561;-457,121,574;-457,121,587;-457,121,600;-444,121,470;-444,121,483;-444,121,496;-444,121,509;-444,121,522;-444,121,535;-444,121,548;-444,121,561;-444,121,574;-444,121,587;-444,121,600;-544,136,369;-544,136,382;-544,136,395;-544,136,408;-544,136,421;-544,136,434;-544,136,447;-544,136,460;-531,136,369;-531,136,382;-531,136,395;-531,136,408;-531,136,421;-531,136,434;-531,136,447;-531,136,460;-518,136,369;-518,136,382;-518,136,395;-518,136,408;-518,136,421;-518,136,434;-518,136,447;-518,136,460;-505,136,369;1437=-505,136,395;-505,136,408;-505,136,421;1442=-505,136,460;-492,136,369;-492,136,382;-492,136,395;1448=-492,136,434;-492,136,447;-492,136,460;-479,136,369;-479,136,382;-479,136,395;1456=-479,136,434;-479,136,447;-479,136,460;-466,136,369;-466,136,382;-466,136,395;-466,136,408;-466,136,421;-466,136,434;-466,136,447;-466,136,460;-453,136,369;-453,136,382;-453,136,395;-453,136,408;-453,136,421;-453,136,434;-453,136,447;-453,136,460;-440,136,369;-440,136,382;-440,136,395;-440,136,408;-440,136,421;-440,136,434;-440,136,447;-440,136,460;-372,66,-252;-372,66,-239;-372,66,-226;-359,66,-252;-359,66,-239;-359,66,-226;-346,66,-252;-346,66,-239;-346,66,-226;-333,66,-252;-333,66,-239;-333,66,-226;-320,66,-252;-320,66,-239;-320,66,-226;-307,66,-252;-307,66,-239;-307,66,-226;-294,66,-252;-294,66,-239;-294,66,-226;-281,66,-252;-281,66,-239;-281,66,-226;-268,66,-252;-268,66,-239;-268,66,-226;-255,66,-252;-255,66,-239;-255,66,-226;-242,66,-252;-242,66,-239;-242,66,-226;1517=-435,66,-48;-435,66,-35;-435,66,-22;-435,66,-9;-435,66,4;-435,66,17;-435,66,30;1526=-422,66,-61;-422,66,-48;-422,66,-35;-422,66,-22;-422,66,-9;-422,66,4;-422,66,17;-422,66,30;-422,66,43;1536=-409,66,-61;-409,66,-48;-409,66,-35;-409,66,-22;-409,66,-9;-409,66,4;-409,66,17;-409,66,30;-409,66,43;-409,66,56;-396,66,-61;-396,66,-48;-396,66,-35;-396,66,-22;-396,66,-9;-396,66,4;-396,66,17;-396,66,30;-396,66,43;-396,66,56;-383,66,-61;-383,66,-48;-383,66,-35;-383,66,-22;-383,66,-9;-383,66,4;-383,66,17;-383,66,30;-383,66,43;-383,66,56;-474,66,-110;-474,66,-97;-474,66,-84;-461,66,-110;-461,66,-97;-461,66,-84;1573=-448,66,-97;-448,66,-84;1576=-435,66,-97;-435,66,-84;1580=-422,66,-84;1583=-409,66,-84;1585=-396,66,-97;-396,66,-84;-383,66,-110;-383,66,-97;-383,66,-84;-474,88,-129;-474,88,-116;-461,88,-129;-461,88,-116;-448,88,-129;-448,88,-116;-435,88,-129;-435,88,-116;-422,88,-129;-422,88,-116;-409,88,-129;-409,88,-116;-396,88,-129;-396,88,-116;-383,88,-129;-383,88,-116;-396,88,-245;-396,88,-232;-396,88,-219;-396,88,-206;-396,88,-193;-396,88,-180;-396,88,-167;-396,88,-154;-396,88,-141;-383,88,-245;-383,88,-232;-383,88,-219;-383,88,-206;-383,88,-193;-383,88,-180;-383,88,-167;-383,88,-154;-383,88,-141;-472,102,-247;-472,102,-234;-472,102,-221;-472,102,-208;-459,102,-247;-459,102,-234;-459,102,-221;-459,102,-208;-446,102,-247;-446,102,-234;-446,102,-221;-446,102,-208;-470,109,-188;-470,109,-175;-470,109,-162;-470,109,-149;-470,109,-136;-457,109,-188;1644=-457,109,-149;-457,109,-136;-444,109,-188;1649=-444,109,-149;-444,109,-136;-431,109,-188;-431,109,-175;1655=-431,109,-136;-418,109,-188;-418,109,-175;-418,109,-162;-418,109,-149;-418,109,-136;-405,109,-188;-405,109,-175;-405,109,-162;-405,109,-149;-405,109,-136;1667=-531,66,-10;-531,66,3;-531,66,16;1671=-518,66,-23;1675=-518,66,29;-505,66,-23;1680=-505,66,29;-492,66,-23;-492,66,-10;-492,66,3;-492,66,16;-492,66,29;-479,66,-23;-479,66,-10;-479,66,3;-479,66,16;-479,66,29;-466,66,-23;-466,66,-10;-466,66,3;-466,66,16;-466,66,29;197,66,-247;197,66,-234;197,66,-221;197,66,-208;197,66,-195;197,66,-182;197,66,-169;210,66,-247;210,66,-234;210,66,-221;210,66,-208;210,66,-195;210,66,-182;210,66,-169;223,66,-247;223,66,-234;223,66,-221;223,66,-208;223,66,-195;223,66,-182;223,66,-169;236,66,-247;236,66,-234;236,66,-221;236,66,-208;236,66,-195;236,66,-182;236,66,-169;249,66,-247;249,66,-234;249,66,-221;249,66,-208;249,66,-195;249,66,-182;249,66,-169;262,66,-247;262,66,-234;262,66,-221;262,66,-208;262,66,-195;262,66,-182;262,66,-169;275,66,-247;275,66,-234;275,66,-221;275,66,-208;275,66,-195;275,66,-182;275,66,-169;288,66,-247;288,66,-234;288,66,-221;288,66,-208;288,66,-195;288,66,-182;288,66,-169;301,66,-247;301,66,-234;301,66,-221;301,66,-208;301,66,-195;301,66,-182;301,66,-169;314,66,-247;314,66,-234;314,66,-221;314,66,-208;314,66,-195;314,66,-182;314,66,-169;130,66,-139;130,66,-126;130,66,-113;130,66,-100;130,66,-87;143,66,-139;143,66,-126;143,66,-113;143,66,-100;143,66,-87;156,66,-139;156,66,-126;156,66,-113;156,66,-100;156,66,-87;169,66,-139;169,66,-126;169,66,-113;169,66,-100;169,66,-87;182,66,-139;182,66,-126;182,66,-113;182,66,-100;182,66,-87;1792=195,66,-126;195,66,-113;195,66,-100;195,66,-87;1797=208,66,-126;208,66,-113;208,66,-100;208,66,-87;221,66,-139;221,66,-126;221,66,-113;221,66,-100;221,66,-87;234,66,-139;234,66,-126;234,66,-113;234,66,-100;234,66,-87;247,66,-139;247,66,-126;247,66,-113;247,66,-100;247,66,-87;260,66,-139;260,66,-126;260,66,-113;260,66,-100;260,66,-87;273,66,-139;273,66,-126;273,66,-113;273,66,-100;273,66,-87;286,66,-139;286,66,-126;286,66,-113;286,66,-100;286,66,-87;-389,18,90;-389,18,103;-389,18,116;1838=-376,18,90;-376,18,103;-376,18,116;-376,18,129;-376,18,142;-376,18,155;-376,18,168;-363,18,90;-363,18,103;-363,18,116;-363,18,129;-363,18,142;-363,18,155;-363,18,168;-350,18,90;-350,18,103;-350,18,116;-350,18,129;-350,18,142;-350,18,155;-350,18,168;-337,18,90;-337,18,103;-337,18,116;-337,18,129;-337,18,142;-337,18,155;-337,18,168;-324,18,90;-324,18,103;-324,18,116;-324,18,129;-324,18,142;-324,18,155;-324,18,168;-311,18,90;-311,18,103;-311,18,116;-311,18,129;-311,18,142;-311,18,155;-311,18,168;-298,18,90;-298,18,103;-298,18,116;-298,18,129;-298,18,142;-298,18,155;-298,18,168;-285,18,90;-285,18,103;-285,18,116;-285,18,129;-285,18,142;-285,18,155;-285,18,168;-272,18,90;-272,18,103;-272,18,116;-272,18,129;-272,18,142;-272,18,155;-272,18,168;1906=-379,18,188;-379,18,201;-379,18,214;-379,18,227;-379,18,240;-366,18,188;-366,18,201;-366,18,214;-366,18,227;-366,18,240;-353,18,188;-353,18,201;-353,18,214;-353,18,227;-353,18,240;-340,18.210371017456055,190;-340,18,201;-340,18,214;-340,18,227;-340,18,240;-327,18.210371017456055,190;-327,18,201;-327,18,214;-327,18,227;-327,18,240;-314,18.210371017456055,193;-305,18.210371017456055,206;-314,18,214;-314,18,227;-314,18,240;-423,44,264;-423,44,277;-423,44,290;-423,44,303;-410,44,264;1943=-410,44,303;-397,44,264;-397,44,277;-397,44,290;-397,44,303;-384,44,264;-384,44,277;-384,44,290;-384,44,303;-371,44,264;-371,44,277;-371,44,290;-371,44,303;-358,44,264;-358,44,277;-358,44,290;-358,44,303;1961=-345,44,277;-345,44,290;-345,44,303;1965=-332,44,277;-332,44,290;-332,44,303;1969=-319,44,277;-319,44,290;-319,44,303;1973=-306,44,277;-306,44,290;-306,44,303;1977=-293,44,277;-293,44,290;-293,44,303;-385,18,317;-385,18,330;-372,18,317;1984=-359,18,317;-359,18,330;-346,18,317;-346,18,330;-333,18,317;-333,18,330;-320,18,317;-320,18,330;-307,18,317;-307,18,330;-294,18,317;-294,18,330;-281,18,317;-281,18,330;-382,66,175;-382,66,188;2005=-369,66,175;-369,66,188;2010=-369,66,240;-369,66,253;-356,66,175;-356,66,188;2017=-356,66,240;-356,66,253;-343,66,175;-343,66,188;-343,66,201;-343,66,214;-343,66,227;-343,66,240;2026=-330,66,175;-330,66,188;-330,66,201;-330,66,214;-330,66,227;-330,66,240;2033=-317,66,175;-317,66,188;-317,66,201;-317,66,214;-317,66,227;-316,66,237;-317,66,253;-304,66,175;-304,66,188;-304,66,201;-304,66,214;-304,66,227;-304,66,240;-304,66,253;-379,48,359;-379,48,372;-379,48,385;-379,48,398;-366,48,359;-366,48,372;-366,48,385;-366,48,398;-353,48,359;-353,48,372;-353,48,385;2059=-340,48,359;-340,48,372;-340,48,385;-340,48,398;-327,48,359;-327,48,372;-327,48,385;-327,48,398;-314,48,359;-314,48,372;-314,48,385;-314,48,398;-301,48,359;-301,48,372;-301,48,385;-301,48,398;-523,48,384;-523,48,397;-523,48,410;-510,48,384;-510,48,397;-510,48,410;-497,48,384;-497,48,397;2084=-484,48,384;-484,48,397;2087=-471,48,384;-471,48,397;2090=-458,48,384;-458,48,397;2093=-445,48,384;-445,48,397;2096=-432,48,384;-432,48,397;2099=-419,48,384;-419,48,397;2103=-406,48,397;2105=-393,48,384;-393,48,397;-393,48,410;2120=-496,48,427;-496,48,440;-496,48,453;-496,48,466;-496,48,479;-496,48,492;-496,48,505;-496,48,518;-496,48,531;-496,48,544;-496,48,557;-496,48,570;2144=-432,70,426;-432,70,439;-432,70,452;-432,70,465;-419,70,426;-419,70,439;-419,70,452;-419,70,465;-406,70,426;-406,70,439;-406,70,452;-406,70,465;-393,70,426;-393,70,439;-393,70,452;-393,70,465;2168=-358,80,449;-358,80,462;-345,80,436;-345,80,449;-345,80,462;-332,80,436;-332,80,449;-332,80,462;-319,80,436;-319,80,449;-319,80,462;-14,2,162;-14,2,175;-14,2,188;-14,2,201;-1,2,162;-1,2,175;-1,2,188;-1,2,201;12,2,162;12,2,175;12,2,188;12,2,201;25,2,162;25,2,175;25,2,188;25,2,201;38,2,162;38,2,175;38,2,188;38,2,201;51,2,162;51,2,175;51,2,188;51,2,201;-196,2,267;-196,2,280;-196,2,293;-196,2,306;-196,2,319;-196,2,332;2210=-183,2,267;-183,2,280;-183,2,293;-183,2,306;-183,2,319;-183,2,332;2217=-170,2,267;-170,2,280;-170,2,293;-170,2,306;-170,2,319;-170,2,332;2224=-157,2,267;-157,2,280;-157,2,293;-157,2,306;-157,2,319;-157,2,332;2231=-144,2,267;-144,2,280;-144,2,293;-144,2,306;-144,2,319;-144,2,332;2238=-131,2,267;-131,2,280;-131,2,293;-131,2,306;-131,2,319;-131,2,332;2245=-118,2,267;-118,2,280;-118,2,293;-118,2,306;-118,2,319;-118,2,332;2252=-105,2,267;-105,2,280;-105,2,293;-105,2,306;-105,2,319;-105,2,332;2259=-92,2,267;-92,2,280;-92,2,293;-92,2,306;-92,2,319;-92,2,332;2267=-79,2,280;-79,2,293;-79,2,306;-79,2,319;-79,2,332;2273=-66,2,267;-66,2,280;-66,2,293;-66,2,306;-66,2,319;-66,2,332;2280=-53,2,267;2282=-53,2,293;-53,2,306;-53,2,319;-53,2,332;2287=-40,2,267;2289=-40,2,293;-40,2,306;-40,2,319;-40,2,332;2294=-27,2,267;-27,2,280;-27,2,293;-27,2,306;-27,2,319;-27,2,332;2302=-14,2,280;-14,2,293;-14,2,306;-14,2,319;-14,2,332;2309=-1,2,280;-1,2,293;-1,2,306;-1,2,319;-1,2,332;2315=12,2,267;12,2,280;12,2,293;12,2,306;12,2,319;12,2,332;12,2,345;25,2,267;25,2,280;25,2,293;25,2,306;25,2,319;2329=38,2,267;38,2,280;38,2,293;38,2,306;38,2,319;2336=51,2,267;51,2,280;51,2,293;51,2,306;51,2,319;2343=-273,2,288;-273,2,301;2346=-260,2,288;-260,2,301;-260,2,314;-247,2,288;-247,2,301;-247,2,314;-234,2,288;-234,2,301;-234,2,314;-221,2,288;-221,2,301;-221,2,314;-208,2,288;-208,2,301;-208,2,314;25,2,133;25,2,146;38,2,133;38,2,146;2366=51,2,146;67,17,167;67,17,180;67,17,193;67,17,206;67,17,219;67,17,232;67,17,245;80,17,167;80,17,180;80,17,193;80,17,206;80,17,219;80,17,232;80,17,245;93,17,167;93,17,180;93,17,193;93,17,206;93,17,219;93,17,232;2388=-94,18,-61;-94,18,-48;-94,18,-35;-94,18,-22;-94,18,-9;-94,18,4;-94,18,17;-94,18,30;-94,18,43;-81,18,-61;-81,18,-48;-81,18,-35;-81,18,-22;-81,18,-9;-81,18,4;-81,18,17;-81,18,30;-81,18,43;-68,18,-61;-68,18,-48;-68,18,-35;-68,18,-22;-68,18,-9;-68,18,4;-68,18,17;-68,18,30;-68,18,43;-55,18,-61;-55,18,-48;-55,18,-35;-55,18,-22;-55,18,-9;-55,18,4;-55,18,17;-55,18,30;-55,18,43;-42,18,-61;-42,18,-48;-42,18,-35;-42,18,-22;-42,18,-9;-42,18,4;-42,18,17;-42,18,30;-42,18,43;-29,18,-61;-29,18,-48;-29,18,-35;-29,18,-22;-29,18,-9;-29,18,4;-29,18,17;-29,18,30;-29,18,43;-16,18,-61;-16,18,-48;-16,18,-35;-16,18,-22;-16,18,-9;-16,18,4;-16,18,17;-16,18,30;-16,18,43;-3,18,-61;-3,18,-48;-3,18,-35;-3,18,-22;-3,18,-9;-3,18,4;-3,18,17;-3,18,30;-3,18,43;10,18,-61;10,18,-48;10,18,-35;10,18,-22;10,18,-9;10,18,4;10,18,17;10,18,30;10,18,43;2470=64,63,272;64,63,285;2473=64,63,311;64,63,324;77,63,259;77,63,272;77,63,285;77,63,298;77,63,311;77,63,324;90,63,259;90,63,272;90,63,285;90,63,298;90,63,311;90,63,324;103,63,259;103,63,272;103,63,285;103,63,298;103,63,311;2493=-218,18,-61;-218,18,-48;-218,18,-35;-218,18,-22;-218,18,-9;-218,18,4;-218,18,17;-218,18,30;-218,18,43;-205,18,-61;-205,18,-48;-205,18,-35;-205,18,-22;-205,18,-9;-205,18,4;-205,18,17;-205,18,30;-205,18,43;-192,18,-61;-192,18,-48;-192,18,-35;-192,18,-22;-192,18,-9;-192,18,4;-192,18,17;-192,18,30;-192,18,43;-179,18,-61;-179,18,-48;-179,18,-35;-179,18,-22;-179,18,-9;-179,18,4;-179,18,17;-179,18,30;-179,18,43;-166,18,-61;-166,18,-48;-166,18,-35;-166,18,-22;-166,18,-9;-166,18,4;-166,18,17;-166,18,30;-166,18,43;-153,18,-61;-153,18,-48;-153,18,-35;-153,18,-22;-153,18,-9;-153,18,4;-153,18,17;-153,18,30;-153,18,43;-140,18,-61;-140,18,-48;-140,18,-35;-140,18,-22;-140,18,-9;-140,18,4;-140,18,17;-140,18,30;-140,18,43;378,94,-221;378,94,-208;378,94,-195;378,94,-182;378,94,-169;378,94,-156;378,94,-143;378,94,-130;391,94,-221;391,94,-208;391,94,-195;391,94,-182;391,94,-169;391,94,-156;391,94,-143;391,94,-130;404,94,-221;404,94,-208;404,94,-195;404,94,-182;404,94,-169;404,94,-156;404,94,-143;404,94,-130;417,94,-221;417,94,-208;417,94,-195;417,94,-182;417,94,-169;417,94,-156;417,94,-143;417,94,-130;430,94,-221;430,94,-208;430,94,-195;430,94,-182;430,94,-169;430,94,-156;430,94,-143;430,94,-130;443,94,-221;443,94,-208;443,94,-195;443,94,-182;443,94,-169;443,94,-156;443,94,-143;443,94,-130;456,94,-221;456,94,-208;456,94,-195;456,94,-182;456,94,-169;456,94,-156;456,94,-143;456,94,-130;469,94,-221;469,94,-208;469,94,-195;469,94,-182;469,94,-169;469,94,-156;469,94,-143;469,94,-130;-246,2,71;-246,2,84;-246,2,97;-246,2,110;-246,2,123;-246,2,136;-246,2,149;-246,2,162;-246,2,175;-246,2,188;-246,2,201;-246,2,214;-246,2,227;-246,2,240;2635=-233,2,71;-233,2,84;-233,2,97;-233,2,110;-233,2,123;-233,2,136;-233,2,149;-233,2,162;-233,2,175;-233,2,188;-233,2,201;-233,2,214;-233,2,227;-233,2,240;-232,2,247;-220,2,71;-220,2,84;-220,2,97;-220,2,110;-220,2,123;-220,2,136;-220,2,149;-220,2,162;-220,2,175;-220,2,188;-220,2,201;-220,2,214;-220,2,227;-220,2,240;-220,2,253;-207,2,71;-207,2,84;-207,2,97;-207,2,110;-207,2,123;-207,2,136;-207,2,149;-207,2,162;-207,2,175;-207,2,188;-207,2,201;-207,2,214;-207,2,227;-207,2,240;-207,2,253;-194,2,71;-194,2,84;-194,2,97;-194,2,110;-194,2,123;-194,2,136;-194,2,149;-194,2,162;-194,2,175;-194,2,188;-194,2,201;-194,2,214;-194,2,227;-194,2,240;-194,2,253;-181,2,71;-181,2,84;-181,2,97;-181,2,110;-181,2,123;-181,2,136;-181,2,149;-181,2,162;-181,2,175;-181,2,188;-181,2,201;-181,2,214;-181,2,227;-181,2,240;-181,2,253;-168,2,71;-168,2,84;-168,2,97;-168,2,110;-168,2,123;-168,2,136;-168,2,149;-168,2,162;-168,2,175;-168,2,188;-168,2,201;-168,2,214;-168,2,227;-168,2,240;-168,2,253;-283,17,380;314,134,20;219,2,150;123,2,140;34,6,336;31,14,350;18,14,360;87,12,332;69,12,335;59,14,343;61,14,357;50,14,373;27,14,397;5,14,406;29,14,374;82,25,348;74,26,367;63,25,384;40,33,426;3,32,418;52,32,458;68,32,452;226,45,481;206,45,464;186,45,445;152,45,443;169,45,461;190,45,484;169,45,503;148,45,480;131,45,462;140,32,405;151,32,417;129,33,437;114,33,426;96,32,440;107,32,457;95,32,468;96,32,488;121,33,495;137,33,512;119,43,468;81,32,447;76,32,466;165,32,521;176,32,545;170,32,573;166,32,706;107,32,701;19,32,692;16,50,627;14,66,554;14,66,535;14,72,515;14,73,484;8,72,461;-7,63,460;32,72,492;146,32,527;150,32,557;166,32,558;135,32,557;123,32,556;122,32,544;133,32,544;122,33,530;132,32,530;33,22,414;27,11,348;16,11,353;75,5,293;-213,13,341;2798=-230.31602478027344,15.47502326965332,345.19586181640625;2800=-247,18,341;-245,18,351;-233,17,365;-233,18,387;-261,17,326;-232,4,278;2807=-222,4,270;-207,2,261;-131,5,254;-131,5,239;-131,5,227;-144,5,253;-144,5,238;-157,4,253;-155,5,238;-152,4,219;-141,5,223;11,8,146;-1,8,146;-14,8,146;11,11,132;-1,11,132;-14,11,132;11,14,117;-1,14,117;-14,14,117;11,17,102;-1,17,102;-14,17,102;11,20,87;-1,20,87;-14,20,87;11,20,72;-1,20,72;-11,20,75;10,20,58;-2,20,57;-21,20,70;-15,20,57;-281,17,362;-290,19,351;-281,19,343;-261,17,364;-259,17,342;-238,17,356;-200,6,337;-47,5,287;-52,5,278;-42,5,278;2851=-225,4,319;-256,17,337;-265,17,343;55,2,128;-206,5,323;-202,3,328;-221.02188110351562,14.73867130279541,350.0121765136719;-216,4,319;56,5,218;104,34,180;78,23,149;256,34,156;259,33,184;282,33,183;261,45,252;261,45,240;261,45,227;261,45,215;261,40,202;278,45,252;278,46,240;278,46,227;282,40,204;292,48,219;102,19,173;102,19,186;60,4,218;288,47,202;247,4,107;247,4,94;262,4,94;262,4,107;279,4,133;291,4,133;304,4,133;345,4,77;331,4,66;345,13,101;344,24,131;289,48,132;266,58,131;268,58,118;319,58,133;286,58,112;304,62,105;273,58,85;256,58,77;256,58,91;256,58,115;256,58,131;247,49,103;-76,20,56;-95,20,56;167,20,51;205,28,6;206,36,32;209,41,51;217,41,49;216,41,55;234,41,55;217,48,27;217,54,9;217,61,-14;217,68,-37;217,68,-60;236,49,27;237,54,8;238,62,-16;239,68,-38;241,68,-63;217,68,-81;250,68,-36;251,68,-15;251,68,14;251,75,24;251,71,35;256,67,52;250,64,62;262,70,66;275,70,66;289,70,66;303,70,66;317,70,66;317,84,80;303,83,80;289,83,80;275,83,80;262,83,80;275,92,93;289,92,93;303,92,93;317,92,93;317,92,116;303,92,116;289,92,116;275,92,116;262,83,128;275,83,128;289,83,128;303,83,128;317,83,128;317,70,142;303,70,142;289,70,142;275,70,142;251,20,61;252,20,49;254,20,37;258,29,36;266,29,37;266,29,49;279,29,49;279,29,37;294,37,49;294,37,37;314,37,49;314,37,37;-124,20,20;-106,33,-23;-115,33,-23;-122,33,-23;-130,33,-23;-129,33,-34;-122,33,-34;-115,33,-34;-106,33,-34;-129,28,-13;-118,26,-14;-112,25,-13;-113,20,-4;163,20,50;107,22,-64;69,19,48;62,19,52;66,19,62;52,19,56;72,19,61;37,19,59;31,19,53;284,66,-72;284,88,-51;284,88,-46;284,6,-46;403,6,-37;166,67,-158;166,66,-68;148,66,-68;223,66,-154;234,66,-154;247,66,-154;260,66,-154;273,66,-154;286,66,-154;299,66,-154;312,66,-154;325,66,-154;338,66,-154;310,66,-142;326,66,-142;342,66,-142;296,66,-133;296,66,-120;296,66,-107;296,66,-94;296,66,-81;296,66,-72;272,66,-72;272,66,-62;279,66,-62;302,66,-35;283,66,-35;261,66,-36;261,66,-53;302,66,-62;293,82,-45;270,82,-45;342,66,-126;342,66,-112;359,66,-126;359,66,-112;374,66,-106;374,66,-84;395,66,-71;418,66,-74;431,70,-81;310,74,-120;326,74,-120;326,79,-104;310,79,-104;310,84,-90;326,84,-90;326,89,-75;310,89,-75;310,94,-60;326,94,-60;326,99,-45;310,99,-45;310,103,-28;326,103,-28;336,91,-76;336,91,-90;349,92,-84;364,91,-76;363,92,-90;349,91,-98;326,103,-18;310,103,-18;310,103,-5;326,103,-5;287,103,-25;287,103,-14;287,103,-2;275,103,0;263,103,0;285,103,12;275,103,12;263,103,12;284,103,26;275,103,26;263,103,26;275,109,-10;275,110,-30;264,110,-30;265,109,-11;264,110,-21;314,133,4;314,135,31;296,122,12;296,122,39;329,69,-184;329,72,-199;365,93,-215;370,85,-240;372,88,-250;374,88,-269;392,88,-271;411,88,-273;430,88,-275;447,88,-276;394,88,-259;413,88,-259;436,88,-259;478,88,-253;487,88,-240;443,101,-288;421,101,-286;400,101,-284;387,101,-283;402,101,-302;384,101,-323;404,117,-316;389,116,-331;384,115,-340;401,116,-358;417,117,-374;432,117,-389;448,117,-405;455,123,-413;461,130,-408;462,130,-381;402,130,-334;417,130,-353;432,130,-372;447,130,-391;417,130,-323;423,131,-333;431,130,-314;485,130,-406;457,130,-356;445,133,-303;444,130,-338;447,130,-332;460,137,-320;461,137,-313;494,138,-345;504,138,-324;496,138,-365;523,138,-316;554,142,-363;535,138,-384;464,130,-295;475,130,-289;514,130,-276;562,130,-300;609,130,-324;613,123,-332;609,112,-340;600,104,-352;599,104,-362;617,104,-372;603,104,-382;-304,66,-65;-396,66,-107;-402,66,-96;-447,68,-103;-422,68,-91;-405,79,-110;-411,79,-110;-424,79,-110;-437,79,-110;-416,79,-102;-407,88,-206;-418,88,-206;-407,88,-219;-418,88,-219;-428,89,-225;-417,89,-233;-415,89,-246;-423,96,-247;-424,96,-235;-431,96,-236;-433,96,-245;-441,103,-233;-436,103,-206;-432,110,-196;-406,110,-196;-194,87,-224;-141,110,-224;-116,118,-224;-117,118,-186;-117,118,-169;-95,118,-166;-87,118,-147;-87,118,-95;-79,118,-86;-103,119,-81;17,148,-83;84,176,-81;99,177,-71;45,161,-71;17,148,-71;-34,125,-71;17,148,-60;17,88,-60;-88,118,-125;-97,127,-103;-97,127,-122;-105,128,-114;-118,127,-114;-113,119,-81;-113,119,-71;-103,119,-71;-454,66,-8;-454,66,6;-365,68,-66;-360,68,-55;-358,68,55;-358,68,73;-378,68,70;-414,63,81;-327,68,-70;-351,68,-69;-317,68,-65;-328,54,-26;-328,36,21;-328,20,77;-350,54,-26;-350,36,21;-350,20,77;-445,42,111;-392,20,111;-392,20,97;-419,25,103;-420,23,154;-420,25,140;-435,41,131;-436,37,157;-460,41,132;-472,47,130;-474,60,112;-449,41,143;-477,48,143;-446,37,160;-462,37,158;-483,37,162;-446,30,172;-464,30,168;-491,30,172;-456,30,165;-429,30,95;-439,37,91;-450,37,86;-464,37,86;-483,37,83;-426,30,85;-414,26,90;-407,26,126;-438,30,79;-458,30,81;-468,30,81;-263,18,159;-263,18,174;-278,18,174;-263,18,189;-278,18,189;-263,18,204;-278,18,204;-263,18,219;-278,18,219;-263,18,234;-278,18,234;-285,18,189;-285,18,204;-285,18,221;-268,18,247;-262,18,245;-268,27,262;-249,27,270;-251,27,253;-282,20,245;-263,30,134;-263,50,88;-238,34,77;-206,34,77;-194,29,63;-269,51,70;-275,51,58;-293,51,52;-312,51,52;-312,69,36;-315,68,5;-308,68,5;-280,74,0;-268,74,0;-251,55,-1;-228,55,-1;-260,45,-52;-260,45,-23;-260,45,3;-259,45,23;-267,51,81;-276,51,74;-287,51,73;-298,51,80;-311,51,80;-306,68,-13;-298,74,4;-285,74,22;-317,68,-26;-339,44,271;-321,44,271;-339,66,253;-397,28,128;-353,73,222;-353,73,213;-353,73,204;-184,28,53;-229,35,50;-227,68,-54;-318,51,45;-307,51,44;-304,52,52;-340,46,256;-331,46,259;-350,46,259;-467,47,125;-471,47,125;-483,47,125;-483,47,130;-477,47,133;-468,47,134;-471,116,-71;-456,116,-71;-441,116,-71;-426,116,-71;-411,116,-71;-396,116,-71;3320=-471,116,-56;-456,116,-56;-441,116,-56;-426,116,-56;-411,116,-56;-396,116,-56;-381,116,-56;3328=-471,116,-41;-456,116,-41;-441,116,-41;-426,116,-41;-411,116,-41;-396,116,-41;-381,116,-41;-366,116,-41;-471,116,-26;-456,116,-26;-441,116,-26;-426,116,-26;-411,116,-26;-396,116,-26;-381,116,-26;-366,116,-26;-471,116,-11;-456,116,-11;-441,116,-11;-426,116,-11;-411,116,-11;-396,116,-11;-381,116,-11;-366,116,-11;-471,116,4;-456,116,4;-441,116,4;-426,116,4;-411,116,4;-396,116,4;-381,116,4;-366,116,4;-471,116,19;-456,116,19;-441,116,19;-426,116,19;-411,116,19;-396,116,19;-381,116,19;-366,116,19;-471,116,34;3370=-441,116,34;-426,116,34;-411,116,34;-396,116,34;-381,116,34;-366,116,34;-471,116,49;-456,116,49;-441,116,49;-426,116,49;-411,116,49;-396,116,49;-381,116,49;-366,116,49;-471,116,64;-456,116,64;-441,116,64;-426,116,64;-411,116,64;-396,116,64;-381,116,64;3392=-463,116,40;-451,116,28;-457,116,33;16,176,-88;-17,176,-179;-39,177,-189;-4,176,-189;-51,184,-210;-29,184,-210;-2,184,-210;-2,184,-224;-34,184,-227;-11,184,-238;-39,194,-241;-38,206,-250;-130,232,-250;-340,134,-250;-340,132,-265;-340,132,-292;-340,132,-301;-340,132,-338;-340,132,-349;-340,132,-380;-20,176,-188;-25,176,-198;10,179,-232;10,179,-208;142,182,-219;125,182,-232;201,162,-199;132,170,-179;132,170,-187;144,169,-182;153,160,-185;163,160,-154;200,160,-162;225,160,-196;147,160,-162;49,229,-408;44,232,-418;23,229,-409;21,232,-418;94,229,-424;140,229,-455;152,231,-450;163,231,-444;173,241,-429;182,241,-422;187,248,-398;187,248,-387;186,256,-368;185,256,-354;184,263,-340;179,263,-329;172,273,-318;163,273,-309;154,279,-295;144,279,-289;131,285,-277;119,285,-278;90,310,-284;34,304,-298;-18,310,-283;-17,313,-270;34,304,-325;35,199,-330;21,192,-300;11,195,-301;-46,195,-303;-86,183,-323;-92,183,-296;-60,183,-305;33,236,-512;-494,52,410;-300,17,343;-324,33,349;-413,50,412;-434,50,407;-380,72,458;-381,72,446;-406,50,387;-320,95,471;-320,95,481;-320,95,491;-320,95,501;-320,95,511;-328,95,471;-328,95,481;-328,95,491;-328,95,501;-328,95,511;-328,95,521;-336,95,471;-336,95,481;-336,95,491;-336,95,501;-336,95,511;-336,95,521;-344,95,471;-344,95,481;-344,95,491;-344,95,501;-344,95,511;-344,95,521;-352,95,471;-352,95,481;-352,95,491;-352,95,501;-352,95,511;-352,95,521;-360,95,471;-360,95,481;-360,95,491;-360,95,501;-360,95,511;-360,95,521;-368,95,471;-368,95,481;-368,95,491;-368,95,501;-368,95,511;-376,95,471;-376,95,481;-376,95,491;-376,95,501;-376,95,511;-384,95,471;-384,95,481;-384,95,491;-384,95,501;-392,95,471;-392,95,481;-392,95,491;-392,95,501;-400,95,471;-400,95,481;-400,95,491;-400,95,501;-408,95,471;-408,95,481;-408,95,491;-416,95,471;-416,95,481;-416,95,491;-424,95,471;-424,95,481;-432,95,471;-432,95,481;-344,95,528;-433,109,604;-433,109,594;-433,109,584;-433,109,574;-433,109,564;-433,109,554;-433,109,544;-433,109,534;-433,109,524;-433,109,514;-433,109,504;-433,109,494;-423,109,604;-423,109,594;-423,109,584;-423,109,574;-423,109,564;-423,109,554;-423,109,544;-423,109,534;-423,109,524;-423,109,514;-423,109,504;-413,109,594;-413,109,584;-413,109,574;3568=-413,109,554;-413,109,544;-413,109,534;-413,109,524;-413,109,514;-403,109,584;-403,109,574;3576=-403,109,554;-403,109,544;-403,109,534;-403,109,524;-403,109,514;-393,109,574;3583=-393,109,554;-393,109,544;-393,109,534;-393,109,524;-393,109,514;-383,109,564;-383,109,554;-383,109,544;-383,109,534;-383,109,524;-373,109,554;-373,109,544;-373,109,534;-373,109,524;-363,109,544;-363,109,534;-353,109,534;-413,109,504;-184,72,509;-138,72,499;-178,73,533;-368,81,459;-368,81,449;-483,142,411;-543,123,462;-534,123,462;-525,123,462;-516,123,462;-507,123,462;-498,123,462;-489,123,462;-480,123,462;-471,123,462;-462,123,462;-453,123,462;-444,123,462;-204,17,370;-315,82,415;-285,79,416;-370,88,436;-352,89,431;-334,89,423;-335,88,406;-350,88,411;-371,87,420;-378,81,410;-387,81,395;-393,81,374;-398,92,361;-410,101,349;-394,91,348;-394,90,308;-353,46,350;-458,122,347;131,65,281;142,65,270;114,65,296;152,65,259;121,65,259;127,65,311;146,65,297;129,65,335;173,66,309;175,65,329;157,65,345;165,71,353;182,71,338;192,71,351;177,71,364;197,77,357;183,77,370;204,77,391;216,77,381;221,84,387;209,84,397;236,84,407;228,84,414;242,89,414;234,89,420;252,91,435;158,65,327;276,25251,-715;284,25253,-723;277,25255,-730;271,25257,-725;263,25255,-730;256,25253,-723;264,25251,-714;271,25283,-837;271,25292,-844;258,25285,-846;263,25292,-848;285,25285,-846;280,25292,-848;286,25290,-866;258,25290,-866;271,25292,-866;3681=172,66,-83;74,19,38;3686=-326,66,253;3689=-228,2,266;-220.18682861328125,9.702600479125977,338.8411560058594",
Links = "1:1,7,8,2744;2:1,6,7,8;3:1,6,7,8;4:1,6,7,8;5:1,6,7,8;6:1,6,7,8;7:6,7;8:1,7,8,2737,2760;9:1,6,7,8;10:1,6,7,8;11:1,6,7,8;12:1,6,7,8;13:1,6,7,8;14:6,7;15:1,7,8,2730,2753;16:1,6,7,8;17:1,6,7,8;18:1,6,7,8;19:1,6,7,8;20:1,6,7,8;21:6,7;22:1,2740,2741,2746;23:1,8,2740;24:1,7,8;25:1,6,7,8;26:1,6,7,8;27:1,6,7,8;28:6,7;31:1,7,8,2732;32:1,6,7,8;33:1,6,7,8;34:1,6,7,8;35:6,7;38:1,2725,2726,2727,2752,2753;39:1,2726,2751,2752;40:1,2725,2748,2750;41:1,2746,2747,2749;42:2745,2746;43:1,6,7;44:1,6,7,86,95,96;45:1,5,6,7,85,94,95,96;46:1,5,6,7,94,95,96;47:1,5,6,7,94,95,96;48:5,6,94,95,96;49:1,7,2933;50:1,6,7;51:1,5,6,7;52:1,5,6,7;53:1,5,6,7;54:5,6,88,89,90;55:1,6,7;56:1,5,6,7;57:1,5,6,7;58:1,5,6,7;59:1,5,6,7;60:5,6;61:1,6,7;62:1,5,6,7;63:1,5,6,7;64:1,5,6,7;65:1,5,6,7;66:5,6;67:1,6,7;68:1,5,6,7;69:1,5,6,7;70:1,5,6,7;71:1,5,6,7;72:5,6;73:1,6,7;74:1,5,6,7;75:1,5,6,7;76:1,5,6,7;77:1,5,6,7;78:5,6,85;79:1,6,7;80:1,5,6,7;81:1,5,6,7;82:1,5,6,7;83:1,5,6,7;84:5,6,79,83;85:1,6;86:1,6,7;87:1,5,6,7;88:1,5,6,7;89:1,5,6,7;90:5,6,73,77,81;91:1,6;92:1,6,7;93:1,5,6,7;94:1,5,6,7;95:1,5,6,7;96:5,6,71,75;97:1;98:1;99:1;100:1,2805;101:1;102:69;103:1,9,10,2357,2358,2359;104:1,8,9,10,2357,2358,2359;105:1,8,9,10,2357,2358,2359;106:1,8,9,10,2357,2358,2359;107:1,8,9,10,2357,2358,2359;108:1,8,9,10,2357,2358,2359;109:1,8,9,10,2357,2358,2359;110:8,9,2357,2358,2879;112:1,9,10;113:1,8,9,10;114:1,8,9,10;115:1,8,9,10;116:1,8,9,10;117:1,8,9,10;118:1,8,9,10;119:8,9;121:1,9,10;122:1,8,9,10;123:1,8,9,10;124:1,8,9,10;125:1,8,9,10;126:1,8,9,10;127:1,8,9,10,3555;128:8,9;130:1,9,10;131:1,8,9,10;132:1,8,9,10;133:1,8,9,10;134:1,8,9,10;135:1,8,9;136:1,8,3546;137:3545;139:1;140:1;141:1;142:1;143:1;146:1,2837,2841;147:2836,2840;148:1,5,6,2403,2404,2405,2832;149:4,5,2403,2404,2405,2819;151:1,5,6,2395,2404;152:4,5,2394,2403,3145;153:1,5,6,2240,2398,2399,2400,2827;154:1,4,5,6,2814;155:1,4,5,6,2813;156:1,4,5,6;157:4,5,2398;158:1,2234,2235,2236,2822;159:1,2234,2235,2236;160:1,2234,2235,2236;161:1,2234,2235,2244,2742;162:2234,2741;163:1,4,5;164:1,3,4,5;165:1,3,4,2739;166:3,2738;167:1,4,5;168:1,3,4,5;169:3,4,5,2735;171:1;172:1;173:1;176:1,4,5;177:1,3,4,5;178:3,4;179:1,4,5;180:1,3,4,5;181:1,3,4,5;182:3,4;183:1,5;184:1,4,5;185:1,3,4,5;186:3,4;188:1,4,5;189:1,3,4,5;190:3,4;192:1,4,5;193:1,3,4,5;194:3,4;195:1;196:1;197:1,2707;199:1,8,9,2529;200:1,7,8,9;201:1,7,8,9;202:1,7,8,9;203:1,7,8,9;204:1,7,8,9;205:1,7,8,9;206:7,8;207:1,8,9,2521;208:1,7,8,9;209:1,7,8,9;210:1,7,8,9;211:1,7,8,9;212:1,7,8,9;213:1,7,8,9;214:7,8;215:1,8,9;216:1,7,8,9;217:1,7,8,9;218:1,7,8,9;219:1,7,8,9;220:1,7,8,9;221:1,7,8,9;222:7,8;223:1,8,9;224:1,7,8,9;225:1,7,8,9;226:1,7,8,9;227:1,7,8,9;228:1,7,8,9;229:1,7,8,9;230:7,8;231:1,8,9;232:1,7,8,9;233:1,7,8,9;234:1,7,8,9;235:1,7,8,9;236:1,7,8,9;237:1,7,8,9;238:7,8;239:1,8,9;240:1,7,8,9;241:1,7,8,9;242:1,7,8,9;243:1,7,8,9;244:1,7,8,9;245:1,7,8,9;246:7,8;247:1,8,9;248:1,7,8,9;249:1,7,8,9;250:1,7,8,9;251:1,7,8,9;252:1,7,8,9;253:1,7,8,9;254:7,8;255:1,8,9,2472;256:1,7,8,9,2471;257:1,7,8,9;258:1,7,8,9;259:1,7,8,9;260:1,7,8,9;261:1,7,8,9;262:7,8;263:1,8,9,2464;264:1,7,8,9,2463;265:1,7,8,9;266:1,7,8,9;267:1,7,8,9;268:1,7,8,9;269:1,7,8,9;270:7,8;271:1;272:1;273:1;274:1;275:1;276:1;277:1;279:1,5,6;280:1,4,5,6;281:1,4,5,6;282:1,4,5,6;283:4,5,2078,2080;284:1,5,6;285:1,4,5,6;286:1,4,5,6;287:1,4,5,6;288:4,5,2073,2075,2566;289:1,5,6;290:1,4,5,6;291:1,4,5,6;292:1,4,5,6;293:4,5,2070,2561;294:1,5,6;295:1,4,5,6;296:1,4,5,6;297:1,4,5,6;298:4,5,2556;299:1,5,6;300:1,4,5,6;301:1,4,5,6;302:1,4,5,6;303:4,5;304:1,5,6;305:1,4,5,6;306:1,4,5,6;307:1,4,5,6;308:4,5;309:1,5,6;310:1,4,5,6;311:1,4,5,6;312:1,4,5,6;313:4,5;314:1,5,6;315:1,4,5,6;316:1,4,5,6;317:1,4,5,6;318:4,5;319:1,5,6;320:1,4,5,6;321:1,4,5,6;322:1,4,5,6;323:4,5;324:1,5,6;325:1,4,5,6;326:1,4,5,6;327:1,4,5,6;328:4,5;329:1,5,6;330:1,4,5,6;331:1,4,5,6;332:1,4,5,6;333:4,5;334:1,5,6;335:1,4,5,6;336:1,4,5,6;337:1,4,5,6;338:4,5;339:1,5,6;340:1,4,5,6;341:1,4,5,6;342:1,4,5,6;343:4,5;344:1,5,6;345:1,4,5,6;346:1,4,5,6;347:1,4,5,6;348:4,5;349:1,5,6;350:1,4,5,6;351:1,4,5,6;352:1,4,5,6;353:4,5;354:1,5,6;355:1,4,5,6;356:1,4,5,6;357:1,4,5,6;358:4,5;359:1;360:1,2520;361:1,2518,2519;362:1,2517,2518;363:2516;364:1,4,5,2517;365:1,3,4,5,2516,2517;366:1,3,4,5,2515,2516;367:3,4,2516;368:1,4,5;369:1,3,4,5;370:1,3,4,5;371:3,4,2512,2513;372:1,4,5;373:1,3,4,5,2512;374:1,3,4,5;375:3,4,2509,2510;376:1,4,5;377:1,3,4,5;378:1,3,4,5;379:3,4,2506;380:1,4,5,2507;381:1,3,4,5;382:1,3,4;384:1,2502,2503;385:1;386:1;388:1,3,4;389:1,2,3,4;390:2,3,2502,2504,2506;391:1,3,4;392:1,2,3,4;393:2,3;394:1,3,4;395:1,2,3,4;396:2,3;397:1;398:1;400:1,12,13,1084,1085,1088;401:1,11,12,13,1084;402:1,11,12,13;403:1,11,12,13;404:1,11,12,13;405:1,11,12,13;406:1,11,12,13;407:1,11,12,13,1180;408:1,11,12,13,1179,1180;409:1,11,12,13,1178,1179,1180;410:1,11,12,13,1146,1176,1178,1179;411:11,12,1145,1146,1178,2784;412:1,12,13,1073,1076,1079;413:1,11,12,13;414:1,11,12,13;415:1,11,12,13;416:1,11,12,13;417:1,11,12,13;418:1,11,12,13;419:1,11,12,13;420:1,11,12,13;421:1,11,12,13;422:1,11,12,13;423:11,12,1133,2772,2773,2779;424:1,12,13,1064,1067,1070;425:1,11,12,13;426:1,11,12,13;427:1,11,12,13;428:1,11,12,13;429:1,11,12,13;430:1,11,12,13;431:1,11,12,13;432:1,11,12,13;433:1,11,12,13;434:1,11,12,13;435:11,12,2767;436:1,12,13,1055,1058,1061;437:1,11,12,13;438:1,11,12,13;439:1,11,12,13;440:1,11,12,13;441:1,11,12,13;442:1,11,12,13;443:1,11,12,13;444:1,11,12,13;445:1,11,12,13;446:1,11,12,13;447:11,12,2754;448:1,12,13,1046,1049,1052;449:1,11,12,13;450:1,11,12,13;451:1,11,12,13;452:1,11,12,13;453:1,11,12,13;454:1,11,12,13;455:1,11,12,13;456:1,11,12,13;457:1,11,12,13;458:1,11,12,13;459:11,12,2742,2744;460:1,12,13,1037,1040,1043;461:1,11,12,13;462:1,11,12,13;463:1,11,12,13;464:1,11,12,13;465:1,11,12,13;466:1,11,12,13;467:1,11,12,13;468:1,11,12,13;469:1,11,12,13;470:1,11,12,13;471:11,12,2671,2732;472:1,12,13,1028,1031,1034;473:1,11,12,13;474:1,11,12,13;475:1,11,12,13;476:1,11,12,13;477:1,11,12,13;478:1,11,12,13;479:1,11,12,13;480:1,11,12,13;481:1,11,12,13;482:1,11,12,13;483:11,12,2659;484:1,12,13,1019,1022,1025;485:1,11,12,13;486:1,11,12,13;487:1,11,12,13;488:1,11,12,13;489:1,11,12,13;490:1,11,12,13;491:1,11,12,13;492:1,11,12,13;493:1,11,12,13;494:1,11,12,13;495:11,12,2647;496:1,13,1010,1013,1016;497:1,12,13;498:1,11,12,13;499:1,11,12,13;500:1,11,12;501:1,11,13;502:1,12,13;503:1,11,12,13;504:1,12,13;505:1,11,12,13;506:1,11,12;509:1,11,12,13;510:1,11,12,13;511:1,11,12,13;512:11,12;514:1,11,12,13;515:11,12;516:1,11,12,13;517:1,11,12,13;518:1,11,12,13;519:11,12,2756;520:1,12,13,992,994,995;521:1,11,12,13;522:1,11,12,13;523:1,11,12,13;524:1,11,12,13;525:1,11,12,13;526:1,11,12,13;527:1,11,12,13;528:1,11,12,13;529:1,11,12,13;530:1,11,12,13;531:11,12,2744,2768;532:1,12,13,983;533:1,11,12,13;534:1,11,12,13;535:1,11,12,13;536:1,11,12,13;537:1,11,12,13;538:1,11,12,13;539:1,11,12,13;540:1,11,12,13;541:1,11,12,13;542:1,11,12;543:11,2732,2756;544:1,12,13;545:1,11,12,13;546:1,11,12,13;547:1,11,12,13;548:1,11,12,13;549:1,11,12,13;550:1,11,12,13;551:1,11,12,13;552:1,11,12,13;553:1,11,12,13;554:11,12;556:1,12,13;557:1,11,12,13;558:1,11,12,13;559:1,11,12,13;560:1,11,12,13;561:1,11,12,13;562:1,11,12,13;563:1,11,12,13;564:1,11,12,13;565:1,11,12,13;566:11,12,13;568:1,12,13;569:1,11,12,13;570:1,11,12,13;571:1,11,12,13;572:1,11,12,13;573:1,11,12,13;574:1,11,12,13;575:1,11,12,13;576:1,11,12,13;577:1,11,12,13;578:1,11,12,13;579:11,12;580:1,12,13;581:1,11,12,13;582:1,11,12,13;583:1,11,12,13;584:1,11,12,13;585:1,11,12,13;586:1,11,12,13;587:1,11,12,13;588:1,11,12,13;589:1,11,12,13;590:1,11,12,13;591:11,12;592:1,12,13;593:1,11,12,13;594:1,11,12,13;595:1,11,12,13;596:1,11,12,13;597:1,11,12,13;598:1,11,12,13;599:1,11,12,13;600:1,11,12,13;601:1,11,12,13;602:1,11,12,13;603:11,12;604:1,12,13;605:1,11,12,13;606:1,11,12,13;607:1,11,12,13;608:1,11,12,13;609:1,11,12,13;610:1,11,12,13;611:1,11,12,13;612:1,11,12,13;613:1,11,12,13;614:1,11,12,13;615:11,12;616:1,12,13;617:1,11,12,13;618:1,11,12,13;619:1,11,12,13;620:1,11,12,13;621:1,11,12,13;622:1,11,12,13;623:1,11,12;624:1,11,13;625:1,12,13;626:1,11,12;627:11;628:1;629:1;630:1;631:1;632:1;633:1;634:1;637:1;640:1,10,11;641:1,9,10,11;642:1,9,10,11;643:1,9,10,11,2217;644:1,9,10,11,2216;645:1,9,10,11;646:1,9,10,11;647:1,9,10,11;648:1,9,10,11;649:9,10;650:1,10,11;651:1,9,10,11;652:1,9,10,11;653:1,9,10,11,2207;654:1,9,10,11,2206;655:1,9,10,11;656:1,9,10,11;657:1,9,10,11;658:1,9,10,11;659:9,10;660:1,10,11;661:1,9,10,11;662:1,9,10,11;663:1,9,10,11;664:1,9,10,11;665:1,9,10,11;666:1,9,10,11;667:1,9,10,11;668:1,9,10,11;669:9,10;670:1,10,11;671:1,9,10,11;672:1,9,10,11;673:1,9,10,11;674:1,9,10,11;675:1,9,10,11;676:1,9,10,11;677:1,9,10,11;678:1,9,10,11;679:9,10;680:1,10,11;681:1,9,10,11;682:1,9,10,11;683:1,9,10,11;684:1,9,10,11;685:1,9,10,11;686:1,9,10,11;687:1,9,10,11;688:1,9,10,11;689:9,10;690:1,10,11;691:1,9,10,11;692:1,9,10,11;693:1,9,10,11;694:1,9,10,11;695:1,9,10,11;696:1,9,10,11;697:1,9,10,11;698:1,9,10,11;699:9,10;700:1,10,11;701:1,9,10,11;702:1,9,10,11;703:1,9,10,11;704:1,9,10,11;705:1,9,10,11;706:1,9,10,11;707:1,9,10,11;708:1,9,10,11;709:9,10;710:1,10,11;711:1,9,10,11;712:1,9,10,11;713:1,9,10,11;714:1,9,10,11;715:1,9,10,11;716:1,9,10,11;717:1,9,10,11;718:1,9,10,11;719:9,10;720:1,10,11;721:1,9,10,11;722:1,9,10,11;723:1,9,10,11;724:1,9,10,11;725:1,9,10,11;726:1,9,10,11;727:1,9,10,11;728:1,9,10;729:9;730:1,10,11;731:1,9,10,11;732:1,9,10,11;733:1,9,10,11;734:1,9,10,11;735:1,9,10,11;736:1,9,10,11;737:1,9,10,11;738:9,10;740:1,10,11;741:1,9,10;742:1,10,11;743:1,9,10,11;744:1,9,10,11;745:1,9,10,11;746:1,9,10,11;747:1,9,10,11;748:9,10;750:1;751:1,9,2111;752:1,8,9,2110;753:1,8,2110;754:1,2109;755:1;756:1;757:1;760:1,2,3,2102;761:1,2,2101,2102,2103;762:1,2,3;763:1,2,2101;764:1,2,3;765:1,2;766:1,2,3;767:1,2;768:1,2,3;769:1,2;770:1,2,3;771:1,2;772:1,2,3;773:1,2;774:1;776:1,2,3;777:1,2,2097,2101;778:1,2,3;779:1,2,2099;780:1,2,3;781:1,2;782:1;786:1,2,3;787:1,2;788:1,2,3;789:1,2;790:1,2,3;791:1,2;792:1;794:1,3,4;795:1,2,3,4;796:2,3;797:1,3;798:1,2,4;799:3;800:3,4;802:3;803:1;804:1;806:1,7,8;807:1,6,7,8;808:1,6,7,8;809:1,6,7,8;810:1,6,7,8;811:1,6,7,8;812:6,7;813:1,7,8;814:1,6,7,8;815:1,6,7,8;816:1,6,7,8;817:1,6,7,8;818:1,6,7,8;819:6,7;820:1,7,8;821:1,6,7,8;822:1,6,7,8;823:1,6,7,8;824:1,6,7,8;825:1,6,7,8;826:6,7;827:1,7,8;828:1,6,7,8;829:1,6,7,8;830:1,6,7,8;831:1,6,7,8;832:1,6,7,8;833:6,7;834:1,7,8;835:1,6,7,8;836:1,6,7,8;837:1,6,7,8;838:1,6,7,8;839:1,6,7,8;840:6,7;841:1,7,8;842:1,6,7,8;843:1,6,7,8;844:1,6,7,8;845:1,6,7,8;846:1,6,7,8;847:6,7;848:1,7,8;849:1,6,7,8;850:1,6,7,8;851:1,6,7,8;852:1,6,7,8;853:1,6,7,8;854:6,7;855:1,7,8;856:1,6,7,8;857:1,6,7,8;858:1,6,7,8;859:1,6,7,8;860:1,6,7,8;861:6,7;862:1;863:1;864:1;865:1,2736;866:1,2735,2736;867:1,2734,2735;868:2733,2734;869:1,4,5,365,376,387,1942;870:1,3,4,5,1940,1941;871:1,3,4,5,1939,1940;872:3,4,1366,1373,1380,1937,1938;873:1,4,5,372,383,394;874:1,3,4,5;875:1,3,4,5;876:3,4,1369,1376;877:1,4,5,379,390,401;878:1,3,4,5;879:1,3,4,5;880:3,4;881:1,4,5,386,397,408;882:1,3,4,5;883:1,3,4,5;884:3,4;885:1,4,5,393,404,415;886:1,3,4,5;887:1,3,4,5;888:3,4;889:1,4,5,400,411,422;890:1,3,4,5;891:1,3,4,5;892:3,4,1381,1388,1395;893:1,4,5,407,418,429;894:1,3,4,5;895:1,3,4,5;896:3,4,1384,1391,1398;897:1,4,5,414,425,1285;898:1,3,4,5;899:1,3,4,5;900:3,4,1387,1394;901:1,4,5,421,1281,1285;902:1,3,4,5;903:1,3,4,5;904:3,4;905:1,4,5,1277,1281,1285;906:1,3,4,5;907:1,3,4,5;908:3,4;909:1,4,5,1277,1281,1285;910:1,3,4,5;911:1,3,4,5;912:3,4;913:1,4,5,1277,1281,1285;914:1,3,4,5;915:1,3,4,5;916:3,4;917:1,4,5,1277,1281,1285;918:1,3,4,5;919:1,3,4,5;920:3,4;921:1,1277,1281,1938;922:1,1937;923:1;925:11,12,2532,2533;929:1,10,11,12,2467,2469;930:1,10,11,12,2466;931:1,10,11,12;932:1,10,11,12;933:1,10,11,12;934:1,10,11,12;935:10,11;936:1,11,12,2521,2522;937:1,10,11,12;938:1,10,11,12;939:1,10,11,12;940:1,10,11,12;941:1,10,11,12;942:1,10,11,12;943:1,10,11,12;944:1,10,11,12;945:1,10,11,12;946:10,11;947:1,11,12,2483,2510,2511;948:1,10,11,12;949:1,10,11,12;950:1,10,11,12;951:1,10,11,12;952:1,10,11,12;953:1,10,11,12;954:1,10,11,12;955:1,10,11,12;956:1,10,11,12;957:10,11;958:1,11,12;959:1,10,11,12;960:1,10,11,12;961:1,10,11,12;962:1,10,11,12;963:1,10,11,12;964:1,10,11,12;965:1,10,11,12;966:1,10,11,12;967:1,10,11,12;968:10,11;969:1,11,12;970:1,10,11,12;971:1,10,11,12;972:1,10,11,12;973:1,10,11,12;974:1,10,11,12;975:1,10,11,12;976:1,10,11,12;977:1,10,11,12;978:1,10,11,12;979:10,11;980:1,11,12;981:1,10,11,12;982:1,10,11,12;983:1,10,11,12;984:1,10,11,12;985:1,10,11,12;986:1,10,11,12;987:1,10,11,12;988:1,10,11,12;989:1,10,11,12;990:10,11,2188,2189;991:1,12;992:1,11,12;993:1,10,11,12;994:1,10,11,12;995:1,10,11,12;996:1,10,11,12;997:1,10,11,12;998:1,10,11,12;999:1,10,11,12;1000:1,10,11,12;1001:10,11,2177,2178;1003:1,12;1004:1,11,12;1005:1,10,11,12;1006:1,10,11,12;1007:1,10,11,12;1008:1,10,11,12;1009:1,10,11,12;1010:1,10,11,12;1011:1,10,11,12;1012:10,11,2166,2167;1015:1;1016:1;1017:1;1018:1;1019:1;1020:1;1021:1;1022:1;1027:1,5,6,7;1028:1,5,6,7;1029:5,6;1030:1,6,7;1031:1,5,6,7;1032:1,5,6,7;1033:1,5,6,7;1034:1,5,6,7;1035:5,6;1036:1,2360;1037:1;1038:1;1039:1;1040:1;1048:1,11,12;1049:1,10,11,12;1050:1,10,11,12;1051:1,10,11,12;1052:1,10,11,12;1053:1,10,11,12;1054:1,10,11,12;1055:1,10,11,12;1056:1,10,11,12;1057:1,10,11,12;1058:10,11;1059:1,11,12;1060:1,10,11,12;1061:1,10,11,12;1062:1,10,11,12;1063:1,10,11,12;1064:1,10,11,12;1065:1,10,11,12;1066:1,10,11,12;1067:1,10,11,12;1068:1,10,11,12;1069:10,11;1070:1,11,12;1071:1,10,11,12;1072:1,10,11,12;1073:1,10,11,12;1074:1,10,11,12;1075:1,10,11,12;1076:1,10,11,12;1077:1,10,11,12;1078:1,10,11,12;1079:1,10,11,12;1080:10,11;1081:1,11,12;1082:1,10,11,12;1083:1,10,11,12;1084:1,10,11,12;1085:1,10,11,12;1086:1,10,11,12;1087:1,10,11,12;1088:1,10,11,12;1089:1,10,11,12;1090:1,10,11,12;1091:10,11;1092:1;1093:1;1094:1;1095:1;1096:1;1097:1;1098:1,12;1099:1,11,12;1100:1,10,11,12;1101:1,10,11,12;1102:10,11,2331;1110:1,11,12;1111:1,10,11,12;1112:1,10,11,12;1113:10,11,2318,2320;1121:1,11,12;1122:1,10,11,12;1123:1,10,11,12;1124:10,11,2307,2309;1132:1,11,12;1133:1,10,11,12;1134:1,10,11,12;1135:10,11,2296,2298;1143:1,10,11,12;1144:1,10,11,12;1145:1,10,11,12;1146:10,11,2285;1147:1,11,12;1148:1,10,11,12;1149:1,10,11,12;1150:1,10,11,12;1151:1,10,11,12;1152:1,10,11,12;1153:1,10,11,12;1154:1,10,11,12;1155:1,10,11,12;1156:1,10,11,12;1157:10,11,2274;1158:1,11,12;1159:1,10,11,12;1160:1,10,11,12;1161:1,10,11,12;1162:1,10,11,12;1163:1,10,11,12;1164:1,10,11,12;1165:1,10,11,12;1166:1,10,11,12;1167:1,10,11,12;1168:10,11;1169:1,11,12;1170:1,10,11,12;1171:1,10,11,12;1172:1,10,11,12;1173:1,10,11,12;1174:1,10,11,12;1175:1,10,11,12;1176:1,10,11,12;1177:1,10,11,12;1178:1,10,11,12;1179:10,11;1180:1,11,12;1181:1,10,11,12;1182:1,10,11,12;1183:1,10,11,12;1184:1,10,11,12;1185:1,10,11,12;1186:1,10,11,12;1187:1,10,11,12;1188:1,10,11,12;1189:1,10,11,12;1190:10,11;1191:1;1192:1;1193:1;1194:1;1195:1;1196:1;1197:1;1198:1;1199:1;1200:1;1202:1,11,12;1203:1,10,11,12;1204:1,10,11,12;1205:1,10,11,12;1206:1,10,11,12;1207:1,10,11,12;1208:1,10,11,12,1508,1509;1209:1,10,11,12,1507,1508,1509;1210:1,10,11,12,1507,1508;1211:10,11,12;1213:1,11,12;1214:1,10,11,12;1215:1,10,11,12;1216:1,10,11,12;1217:1,10,11;1218:1,10;1219:1,12;1220:1,11,12;1221:1,10,11,12;1222:1,10,11,12;1223:10,11;1224:1,11,12;1225:1,10,11,12;1226:1,10,11,12;1227:1,10,11,12;1228:10,11,12;1231:1,10,11,12;1232:1,10,11,12;1233:1,10,11,12;1234:10,11;1235:1,11,12;1236:1,10,11,12;1237:1,10,11,12;1238:1,10,11,12;1239:1,10,11,12;1240:1,10,11,12;1241:1,10,11,12;1242:1,10,11,12;1243:1,10,11,12;1244:1,10,11,12;1245:10,11;1246:1,11,12;1247:1,10,11,12;1248:1,10,11,12;1249:1,10,11,12;1250:1,10,11,12;1251:1,10,11,12;1252:1,10,11,12;1253:1,10,11,12;1254:1,10,11,12;1255:1,10,11,12;1256:10,11;1257:1,11,12;1258:1,10,11,12;1259:1,10,11,12;1260:1,10,11,12;1261:1,10,11,12;1262:1,10,11,12;1263:1,10,11,12;1264:1,10,11,12;1265:1,10,11,12;1266:1,10,11,12;1267:10,11;1268:1,11,12;1269:1,10,11,12;1270:1,10,11,12;1271:1,10,11,12;1272:1,10,11,12;1273:1,10,11,12;1274:1,10,11,12;1275:1,10,11,12;1276:1,10,11,12;1277:1,10,11,12;1278:10,11;1279:1,11,12;1280:1,10,11,12;1281:1,10,11;1282:1,12;1283:1,11,12;1284:1,10,11,12;1285:1,10,11,12;1286:1,10,11,12;1287:1,10,11,12;1288:1,10,11,12;1289:10,11;1290:1,11,12;1291:1,10,11,12;1292:10,11,12;1294:1,10,11,12;1295:1,10,11,12;1296:1,10,11,12;1297:1,10,11,12;1298:1,10,11,12;1299:1,10,11,12;1300:10,11;1301:1,11,12;1302:1,10,11,12;1303:1,10,11,12;1304:1,10,11,12;1305:1,10,11,12;1306:1,10,11,12;1307:1,10,11,12;1308:1,10,11,12;1309:1,10,11,12;1310:1,10,11,12;1311:10,11;1312:1;1313:1;1314:1;1315:1;1316:1;1317:1;1318:1;1319:1,860,861,1501;1320:1,859,860,861;1321:1,859,860,861;1322:859,860;1323:1,11,12,2284,2285,2286;1324:1,10,11,12;1325:1,10,11,12;1326:1,10,11,12;1327:1,10,11,12;1328:1,10,11,12;1329:1,10,11,12;1330:1,10,11,12;1331:1,10,11,12;1332:1,10,11,12;1333:10,11;1334:1,11,12,2274,2275,2276,2277;1335:1,10,11,12;1336:1,10,11,12;1337:1,10,11,12;1338:1,10,11,12;1339:1,10,11,12;1340:1,10,11,12;1341:1,10,11,12;1342:1,10,11,12;1343:1,10,11,12;1344:10,11;1345:1,11,12,2265,2266,2267;1346:1,10,11,12;1347:1,10,11,12;1348:1,10,11,12;1349:1,10,11,12;1350:1,10,11,12;1351:1,10,11,12;1352:1,10,11,12;1353:1,10,11,12;1354:1,10,11,12;1355:10,11;1356:1,11,12,2255,2256,2257,2258;1357:1,10,11,12;1358:1,10,11,12;1359:1,10,11,12;1360:1,10,11,12;1361:1,10,11,12;1362:1,10,11,12;1363:1,10,11,12;1364:1,10,11,12;1365:1,10,11,12;1366:10,11;1367:1,11,12,2245,2246,2247,2248;1368:1,10,11,12;1369:1,10,11,12;1370:1,10,11,12;1371:1,10,11,12;1372:1,10,11,12;1373:1,10,11,12;1374:1,10,11,12;1375:1,10,11,12;1376:1,10,11,12;1377:10,11;1378:1,11,12,2236,2237,2238,2239;1379:1,10,11,12;1380:1,10,11,12;1381:1,10,11,12;1382:1,10,11,12;1383:1,10,11,12;1384:1,10,11,12;1385:1,10,11,12;1386:1,10,11,12;1387:1,10,11,12;1388:10,11;1389:1,11,12,2226,2227,2228,2229;1390:1,10,11,12;1391:1,10,11,12;1392:1,10,11,12;1393:1,10,11,12;1394:1,10,11,12;1395:1,10,11,12;1396:1,10,11,12;1397:1,10,11,12;1398:1,10,11,12;1399:10,11;1400:1,2217,2218;1401:1;1402:1;1403:1;1404:1;1405:1;1406:1;1407:1;1408:1;1409:1;1411:1,8,9;1412:1,7,8,9;1413:1,7,8,9;1414:1,7,8,9;1415:1,7,8,9;1416:1,7,8,9;1417:1,7,8,9;1418:7,8;1419:1,8,9;1420:1,7,8,9;1421:1,7,8,9;1422:1,7,8,9;1423:1,7,8,9;1424:1,7,8,9;1425:1,7,8,9;1426:7,8;1427:1,8;1428:1,7,9;1429:1,8,9;1430:1,7,8,9;1431:1,7,8;1432:1,7;1433:1,9;1434:8;1435:8,9;1437:1,7,8,2169;1438:1,7,2168;1439:9,2167;1442:7,8;1443:1,8,9;1444:1,7,8,9;1445:7,8,2161;1448:1,8,9,2158;1449:1,7,8,9;1450:7,8;1451:1,8,9;1452:1,7,8,9;1453:7,8,9,2153;1456:1,7,8,9,2150;1457:1,7,8,9;1458:7,8;1459:1,8,9;1460:1,7,8,9;1461:1,7,8,9,2145;1462:1,7,8,9,2144;1463:1,7,8,9,2143;1464:1,7,8,9,2142;1465:1,7,8,9;1466:7,8;1467:1,8,9;1468:1,7,8,9;1469:1,7,8,9;1470:1,7,8,9;1471:1,7,8,9;1472:1,7,8,9;1473:1,7,8,9;1474:7,8;1475:1;1476:1;1477:1;1478:1;1479:1;1480:1;1481:1;1483:1,3,4;1484:1,2,3,4;1485:2,3;1486:1,3,4;1487:1,2,3,4;1488:2,3;1489:1,3,4;1490:1,2,3,4;1491:2,3;1492:1,3,4;1493:1,2,3,4;1494:2,3;1495:1,3,4;1496:1,2,3,4;1497:2,3;1498:1,3,4;1499:1,2,3,4;1500:2,3;1501:1,3,4;1502:1,2,3,4;1503:2,3;1504:1,3,4;1505:1,2,3,4;1506:2,3;1507:1,3,4;1508:1,2,3,4;1509:2,3;1510:1,3,4;1511:1,2,3,4;1512:2,3;1513:1;1514:1,1653;1515:1652;1517:1,9,10,11;1518:1,9,10,11;1519:1,9,10,11;1520:1,9,10,11,1673,1674;1521:1,9,10,11,1672,1673;1522:1,9,10,11;1523:9,10,11;1526:1,10,11;1527:1,9,10,11;1528:1,9,10,11;1529:1,9,10,11;1530:1,9,10,11;1531:1,9,10,11;1532:1,9,10,11;1533:1,9,10,11;1534:9,10,11;1536:1,10,11;1537:1,9,10,11;1538:1,9,10,11;1539:1,9,10,11;1540:1,9,10,11;1541:1,9,10,11;1542:1,9,10,11;1543:1,9,10,11;1544:1,9,10,11;1545:9,10;1546:1,10,11;1547:1,9,10,11;1548:1,9,10,11;1549:1,9,10,11;1550:1,9,10,11;1551:1,9,10,11;1552:1,9,10,11;1553:1,9,10,11;1554:1,9,10,11;1555:9,10;1556:1,1639;1557:1,1638;1558:1;1559:1;1560:1;1561:1;1562:1;1563:1;1564:1;1566:1,3,4;1567:1,2,3,4;1568:2,3;1569:1,4,1576;1570:1,3,4;1571:2,3;1573:1,3,4,1572;1574:2,3;1576:1,4,1569,1570;1577:3;1580:3,1566;1583:2,3,1561,1563;1585:1,2,3,4,1558,1559;1586:2,3;1587:1,1556;1588:1;1590:1,2,3;1591:1,2;1592:1,2,3;1593:1,2;1594:1,2,3;1595:1,2;1596:1,2,3;1597:1,2;1598:1,2,3;1599:1,2;1600:1,2,3,14;1601:1,2;1602:1,2,3,11,12,21;1603:1,2,11;1604:1,10,18,19;1605:18;1606:1,9,10,1551,1552;1607:1,8,9,10,1550,1551;1608:1,8,9,10,1544,1546,1549,1550;1609:1,8,9,10,1543,1545,1546,1549;1610:1,8,9,10;1611:1,8,9,10;1612:1,8,9,10;1613:1,8,9,10;1614:8,9;1615:1;1616:1;1617:1;1618:1;1619:1;1620:1;1621:1;1622:1;1624:1,4,5;1625:1,3,4,5;1626:1,3,4,5;1627:3,4,14;1628:1,4,5;1629:1,3,4,5;1630:1,3,4,5;1631:3,4,5,15;1632:1,1531;1633:1,1530;1634:1,1529,1530;1635:6,16,1529;1636:1,5;1637:1,4;1638:1,6;1639:1,5,6;1640:4,5;1641:5;1644:1,5,6;1645:4,5;1646:5,6,1519;1649:1,6;1650:5;1651:1,5,6,1514,1515;1652:4,5,6;1655:4,5;1656:1,5,6,1509,1510;1657:1,4,5,6;1658:1,4,5,6;1659:1,4,5,6;1660:4,5;1661:1,1505;1662:1;1663:1;1664:1;1667:1,4;1668:1;1669:6;1671:5;1675:5;1676:5,6;1680:4,5;1681:1,5,6;1682:1,4,5,6;1683:1,4,5,6;1684:1,4,5,6;1685:4,5;1686:1,5,6;1687:1,4,5,6;1688:1,4,5,6;1689:1,4,5,6;1690:4,5;1691:1,1502;1692:1,1501,1502;1693:1,1500,1501;1694:1,1500;1695:1499;1696:1,7,8;1697:1,6,7,8;1698:1,6,7,8;1699:1,6,7,8;1700:1,6,7,8;1701:1,6,7,8;1702:6,7;1703:1,7,8;1704:1,6,7,8;1705:1,6,7,8;1706:1,6,7,8;1707:1,6,7,8;1708:1,6,7,8;1709:6,7,1289;1710:1,7,8;1711:1,6,7,8;1712:1,6,7,8;1713:1,6,7,8;1714:1,6,7,8;1715:1,6,7,8;1716:6,7,1282,1283;1717:1,7,8;1718:1,6,7,8;1719:1,6,7,8;1720:1,6,7,8;1721:1,6,7,8;1722:1,6,7,8;1723:6,7,1275,1276,1277;1724:1,7,8;1725:1,6,7,8;1726:1,6,7,8;1727:1,6,7,8;1728:1,6,7,8;1729:1,6,7,8;1730:6,7,1269,1270,1271;1731:1,7,8;1732:1,6,7,8;1733:1,6,7,8;1734:1,6,7,8;1735:1,6,7,8;1736:1,6,7,8;1737:6,7,1263,1264,1265;1738:1,7,8;1739:1,6,7,8;1740:1,6,7,8;1741:1,6,7,8;1742:1,6,7,8;1743:1,6,7,8;1744:6,7,1257,1258,1259;1745:1,7,8;1746:1,6,7,8;1747:1,6,7,8;1748:1,6,7,8;1749:1,6,7,8;1750:1,6,7,8;1751:6,7,1251,1252,1253;1752:1,7,8;1753:1,6,7,8;1754:1,6,7,8;1755:1,6,7,8;1756:1,6,7,8;1757:1,6,7,8;1758:6,7,1245,1246,1247;1759:1;1760:1;1761:1;1762:1,1319;1763:1,1317,1318;1764:1,1316;1765:1239,1240;1766:1,5,6;1767:1,4,5,6;1768:1,4,5,6;1769:1,4,5,6;1770:4,5,1227;1771:1,5,6;1772:1,4,5,6;1773:1,4,5,6;1774:1,4,5,6;1775:4,5,1221,1222;1776:1,5,6;1777:1,4,5,6;1778:1,4,5,6;1779:1,4,5,6;1780:4,5,1216,1217;1781:1,5,6,1214;1782:1,4,5,6;1783:1,4,5,6;1784:1,4,5,6;1785:4,5,1211,1212,1896;1786:1;1787:1,5,6;1788:1,4,5,6;1789:1,4,5,6;1790:4,5,1891;1792:1,5,6;1793:1,4,5,6;1794:1,4,5,6;1795:4,5;1797:1,4,5,6;1798:1,4,5,6;1799:1,4,5,6;1800:4,5,1121;1801:1,5,6,1197,1198;1802:1,4,5,6;1803:1,4,5,6;1804:1,4,5,6;1805:4,5,1115,1116;1806:1,5,6,1192,1193,1194;1807:1,4,5,6;1808:1,4,5,6;1809:1,4,5,6;1810:4,5,1105,1110,1111;1811:1,5,6,1188,1189,1190;1812:1,4,5,6;1813:1,4,5,6;1814:1,4,5,6;1815:4,5,1100,1105;1816:1,5,6,1184,1185,1186;1817:1,4,5,6;1818:1,4,5,6;1819:1,4,5,6;1820:4,5,1197,1203;1821:1,5,6,1180,1181,1182;1822:1,4,5,6;1823:1,4,5,6;1824:1,4,5,6;1825:4,5,1192,1198;1826:1,1176,1177,1178,1182,1185;1827:1,1184,1185;1828:1,1184,1185;1829:1,1184,1185;1830:1160,1184,1185,1187;1831:1,7,8,1381;1832:1,6,7,8,1379,1380;1833:6,7,8,1378;1838:1,7,8,1374;1839:1,6,7,8,1372,1373;1840:1,6,7,8,1371;1841:1,6,7,8;1842:1,6,7,8;1843:1,6,7,8;1844:6,7;1845:1,7,8,1364;1846:1,6,7,8;1847:1,6,7,8;1848:1,6,7,8;1849:1,6,7,8;1850:1,6,7,8;1851:6,7;1852:1,7,8,1354,1357;1853:1,6,7,8;1854:1,6,7,8;1855:1,6,7,8;1856:1,6,7,8;1857:1,6,7,8;1858:6,7;1859:1,7,8,1347,1350;1860:1,6,7,8;1861:1,6,7,8;1862:1,6,7,8;1863:1,6,7,8;1864:1,6,7,8;1865:6,7;1866:1,7,8,1340;1867:1,6,7,8;1868:1,6,7,8;1869:1,6,7,8;1870:1,6,7,8;1871:1,6,7,8;1872:6,7;1873:1,7,8;1874:1,6,7,8;1875:1,6,7,8;1876:1,6,7,8;1877:1,6,7,8;1878:1,6,7,8;1879:6,7;1880:1,7,8;1881:1,6,7,8;1882:1,6,7,8;1883:1,6,7,8;1884:1,6,7,8;1885:1,6,7,8;1886:6,7;1887:1,7,8;1888:1,6,7,8;1889:1,6,7,8;1890:1,6,7,8;1891:1,6,7,8;1892:1,6,7,8;1893:6,7,1350,1359;1894:1;1895:1;1896:1;1897:1;1898:1;1899:1,1342;1900:1341,1342,1343;1906:1,5,6;1907:1,4,5,6;1908:1,4,5,6;1909:1,4,5,6;1910:4,5;1911:1,5,6;1912:1,4,5,6;1913:1,4,5,6;1914:1,4,5,6;1915:4,5,37;1916:1,5,6;1917:1,4,5,6;1918:1,4,5,6;1919:1,4,5,6;1920:4,5;1921:1,5,6;1922:1,4,5,6;1923:1,4,5,6;1924:1,4,5,6;1925:4,5;1926:1,5,6;1927:1,4,5,6;1928:1,4,5,6;1929:1,4,5,6;1930:4,5;1931:1;1932:1,1321,1322;1933:1,1320,1321;1934:1,1319,1320;1936:1,4;1937:1;1938:1,5;1939:4;1940:4,5;1943:3,4;1944:1,4,5;1945:1,3,4,5;1946:1,3,4,5;1947:3,4;1948:1,4,5;1949:1,3,4,5;1950:1,3,4,5;1951:3,4;1952:1,4,5;1953:1,3,4,5;1954:1,3,4,5;1955:3,4;1956:1,5,1334,1349;1957:1,4,5;1958:1,3,4,5;1959:3,4;1961:1,4,5,1329,1344;1962:1,3,4,5;1963:3,4;1965:1,4,5,1325,1326,1339;1966:1,3,4,5;1967:3,4;1969:1,4,5,1322;1970:1,3,4,5;1971:3,4;1973:1,4,5,1318;1974:1,3,4,5;1975:3,4;1977:1;1978:1;1980:1,2;1981:1;1982:2,3;1984:1,2,3;1985:1,2;1986:1,2,3;1987:1,2;1988:1,2,3;1989:1,2;1990:1,2,3;1991:1,2;1992:1,2,3;1993:1,2,1473;1994:1,2,3;1995:1,2,847,1471;1996:1,808;1997:807,845;1998:1,7,8;1999:6,7;2005:1,7,8;2006:6,7;2010:1,7,8;2011:6,7;2012:1,7,8;2013:6,7;2017:1,6,7,1275;2018:6,1274;2019:1,7,8;2020:1,6,7,8;2021:1,6,7,8;2022:1,6,7,8;2023:1,6,7,8;2024:6,7,1268;2026:1,7,8;2027:1,6,7,8;2028:1,6,7,8;2029:1,6,7,8;2030:1,6,7,8;2031:6,7,1261,1655;2033:1,7,8;2034:1,6,7,8;2035:1,6,7,8;2036:1,6,7,8;2037:1,6,7,8;2038:6,7;2039:7,1647;2040:1;2041:1;2042:1;2043:1;2044:1;2045:1;2047:1,4,5;2048:1,3,4,5,57;2049:1,3,4,5,56,57;2050:3,4,55,56,57;2051:1,4,5;2052:1,3,4,5;2053:1,3,4;2054:3;2055:1,4,5;2056:1,3,4,5;2057:3,4,5;2059:1,4,5,1409;2060:1,3,4,5;2061:1,3,4,5;2062:3,4;2063:1,4,5;2064:1,3,4,5;2065:1,3,4,5;2066:3,4;2067:1,4,5;2068:1,3,4,5;2069:1,3,4,5;2070:3,4;2071:1;2072:1;2073:1;2075:1,3,4;2076:1,2,3,4;2077:2,3;2078:1,3,4;2079:1,2,3,1386;2080:2,40,1385;2081:1,3,4;2082:2,3,1383;2084:1,3,4;2085:2,3,1380;2087:1,3,4;2088:2,3,1377;2090:1,3,4;2091:2,3;2093:1,3,4;2094:2,3,1375;2096:1,3,4;2097:2,3,1372;2099:1,4,1373;2100:3,1368,1369,1372;2103:2,3,4,1365,1369;2105:1,1367;2106:1,1362,1366;2107:1361;2120:1,1345;2121:1;2122:1;2123:1;2124:1;2125:1;2126:1;2127:1;2128:1;2129:1;2130:1;2144:1,4,5;2145:1,3,4,5;2146:1,3,4,5;2147:3,4;2148:1,4,5,1322,1323;2149:1,3,4,5;2150:1,3,4,5;2151:3,4;2152:1,4,5;2153:1,3,4,5;2154:1,3,4,5;2155:3,4;2156:1;2157:1,1313,1314;2158:1,1312,1313;2159:1311,1312;2168:1,2,3,4,1436,1437;2169:2,3,1435,1436;2170:1,3,4;2171:1,2,3,4;2172:2,3;2173:1,3,4,1447;2174:1,2,3,4;2175:2,3;2176:1,1444;2177:1;2179:1,4,5,640,641;2180:1,3,4,5;2181:1,3,4,5;2182:3,4;2183:1,4,5,635,636;2184:1,3,4,5;2185:1,3,4,5;2186:3,4;2187:1,4,5,631,632;2188:1,3,4,5;2189:1,3,4,5;2190:3,4;2191:1,4,5,171,173;2192:1,3,4,5;2193:1,3,4,5;2194:3,4;2195:1,4,5,167,169,171;2196:1,3,4,5;2197:1,3,4,5;2198:3,4;2199:1,165,167;2200:1;2201:1;2203:1,7,8,155,605;2204:1,6,7,8,154,155,604;2205:1,6,7,8,150,153,154,155;2206:1,6,7,8,152,153,154;2207:1,6,7,8,150,152,153,648,649;2208:6,7,152,638,648;2210:1,7,8;2211:1,6,7,8;2212:1,6,7,8;2213:1,6,7,8;2214:1,6,7,8;2215:6,7,631;2218:1,6,7,8;2219:1,6,7,8;2220:1,6,7,8;2221:1,6,7,8;2222:6,7;2224:1,7,8,588;2225:1,6,7,8;2226:1,6,7,8;2227:1,6,7,8;2228:1,6,7,8;2229:6,7;2231:1,7,8,581,583;2232:1,6,7,8;2233:1,6,7,8;2234:1,6,7,8;2235:1,6,7,8;2236:6,7;2238:1,7,8,571,574;2239:1,6,7,8;2240:1,6,7,8;2241:1,6,7,8;2242:1,6,7,8;2243:6,7;2245:1,7,8,564;2246:1,6,7,8;2247:1,6,7,8;2248:1,6,7,8;2249:1,6,7,8;2250:6,7;2252:1,7,8;2253:1,6,7,8;2254:1,6,7,8;2255:1,6,7,8;2256:1,6,7,8;2257:6,7;2259:1,8;2260:1,7,8;2261:1,6,7,8;2262:1,6,7,8;2263:1,6,7,8;2264:6,7;2267:1,7,8;2268:1,6,7,8;2269:1,6,7,8;2270:1,6,7,8;2271:6,7;2273:1,7,575;2274:1,6,8,574;2275:1,7,8;2276:1,6,7,8;2277:1,6,7,8;2278:6,7;2280:7,568,569;2282:1,7,8,565;2283:1,6,7,8;2284:1,6,7,8;2285:6,7;2287:7,8,561,562;2289:1,6,7,8,558;2290:1,6,7,8;2291:1,6,7,8;2292:6,7;2294:1,8,555;2295:1,7,8,554;2296:1,6,7,8;2297:1,6,7,8;2298:1,6,7,8;2299:6,7;2302:1,7,8;2303:1,6,7,8;2304:1,6,7,8;2305:1,6,7,8;2306:6,7;2309:1,6,7,8;2310:1,6,7,8;2311:1,6,7,8;2312:1,6,7,8;2313:6,7,8;2315:1,7,8;2316:1,6,7,8;2317:1,6,7,8;2318:1,6,7,8;2319:1,6,7;2320:1,6;2322:1,7,8;2323:1,6,7,8;2324:1,6,7,8;2325:1,6,7,8;2326:6,7;2329:1,7,8;2330:1,6,7,8;2331:1,6,7,8;2332:1,6,7,8;2333:6,7;2336:1;2337:1;2338:1,457;2339:1;2343:1,3,4;2344:2,3,4;2346:1,3,4;2347:1,2,3,4;2348:2,3;2349:1,3,4,456;2350:1,2,3,4;2351:2,3;2352:1,3,4,453;2353:1,2,3,4;2354:2,3,497,504;2355:1,3,4,450,452,453;2356:1,2,3,4;2357:2,3,494,501;2358:1,449,450;2359:1;2360:436,495,497,498,1330;2361:1,2,3;2362:1,2;2363:1,3,491;2364:2,490;2366:488;2367:1,7,8;2368:1,6,7,8;2369:1,6,7,8;2370:1,6,7,8;2371:1,4,6,7,8,11,488;2372:1,6,7,8;2373:6,7;2374:1,7,8;2375:1,6,7,8;2376:1,6,7,8;2377:1,6,7,8;2378:1,6,7,8;2379:1,6,7;2380:6;2381:1,494;2382:1,478;2383:1,493;2384:1;2385:1;2388:1,9,10;2389:1,8,9,10;2390:1,8,9,10;2391:1,8,9,10;2392:1,8,9,10,588;2393:1,8,9,10,587;2394:1,8,9,10;2395:1,8,9,10;2396:8,9,506,507;2397:1,9,10;2398:1,8,9,10;2399:1,8,9,10;2400:1,8,9,10;2401:1,8,9,10;2402:1,8,9,10;2403:1,8,9,10;2404:1,8,9,10;2405:8,9,497,498;2406:1,9,10;2407:1,8,9,10;2408:1,8,9,10;2409:1,8,9,10;2410:1,8,9,10;2411:1,8,9,10;2412:1,8,9,10;2413:1,8,9,10;2414:8,9,488;2415:1,9,10;2416:1,8,9,10;2417:1,8,9,10;2418:1,8,9,10;2419:1,8,9,10;2420:1,8,9,10;2421:1,8,9,10;2422:1,8,9,10;2423:8,9,479;2424:1,9,10;2425:1,8,9,10;2426:1,8,9,10;2427:1,8,9,10;2428:1,8,9,10;2429:1,8,9,10;2430:1,8,9,10;2431:1,8,9,10;2432:8,9,470;2433:1,9,10;2434:1,8,9,10;2435:1,8,9,10;2436:1,8,9,10;2437:1,8,9,10;2438:1,8,9,10;2439:1,8,9,10;2440:1,8,9,10;2441:8,9;2442:1,9,10;2443:1,8,9,10;2444:1,8,9,10;2445:1,8,9,10;2446:1,8,9,10;2447:1,8,9,10;2448:1,8,9,10;2449:1,8,9,10;2450:8,9,387,389;2451:1,9,10;2452:1,8,9,10;2453:1,8,9,10;2454:1,8,9,10;2455:1,8,9,10;2456:1,8,9,10;2457:1,8,9,10;2458:1,8,9,10;2459:8,9,377,378,380;2460:1;2461:1;2462:1;2463:1;2464:1;2465:1;2466:1;2467:1;2468:368,369;2470:1,5,6,7;2471:5,6,7;2473:1,6,7;2474:5,6;2475:1,6,7;2476:1,5,6,7;2477:1,5,6,7;2478:1,5,6,7;2479:1,5,6,7;2480:5,6;2481:1,6,7;2482:1,5,6,7;2483:1,5,6,7;2484:1,5,6,7;2485:1,5,6;2486:5;2487:1,1150,1154;2488:1,1149,1151,1152,1153,1175;2489:1,1148,1150,1151,1152;2490:1,1149;2491:1148;2493:1,9,10;2494:1,8,9,10;2495:1,8,9,10;2496:1,8,9,10;2497:1,8,9,10;2498:1,8,9,10;2499:1,8,9,10;2500:1,8,9,10;2501:8,9;2502:1,9,10;2503:1,8,9,10;2504:1,8,9,10;2505:1,8,9,10;2506:1,8,9,10;2507:1,8,9,10;2508:1,8,9,10;2509:1,8,9,10;2510:8,9;2511:1,9,10;2512:1,8,9,10;2513:1,8,9,10;2514:1,8,9,10;2515:1,8,9,10;2516:1,8,9,10;2517:1,8,9,10;2518:1,8,9,10;2519:8,9;2520:1,9,10;2521:1,8,9,10;2522:1,8,9,10;2523:1,8,9,10;2524:1,8,9,10;2525:1,8,9,10;2526:1,8,9,10;2527:1,8,9,10;2528:8,9;2529:1,9,10;2530:1,8,9,10;2531:1,8,9,10;2532:1,8,9,10;2533:1,8,9,10;2534:1,8,9,10;2535:1,8,9,10;2536:1,8,9,10;2537:8,9;2538:1,9,10;2539:1,8,9,10;2540:1,8,9,10;2541:1,8,9,10;2542:1,8,9,10;2543:1,8,9,10;2544:1,8,9,10;2545:1,8,9,10;2546:8,9;2547:1;2548:1;2549:1;2550:1;2551:1;2552:1;2553:1;2554:1;2556:1,8,9,526;2557:1,7,8,9,525;2558:1,7,8,9,524;2559:1,7,8,9;2560:1,7,8,9;2561:1,7,8,9;2562:1,7,8,9;2563:7,8;2564:1,8,9;2565:1,7,8,9;2566:1,7,8,9;2567:1,7,8,9;2568:1,7,8,9;2569:1,7,8,9;2570:1,7,8,9;2571:7,8;2572:1,8,9;2573:1,7,8,9;2574:1,7,8,9;2575:1,7,8,9;2576:1,7,8,9;2577:1,7,8,9;2578:1,7,8,9;2579:7,8;2580:1,8,9;2581:1,7,8,9;2582:1,7,8,9;2583:1,7,8,9;2584:1,7,8,9;2585:1,7,8,9;2586:1,7,8,9;2587:7,8;2588:1,8,9;2589:1,7,8,9;2590:1,7,8,9;2591:1,7,8,9;2592:1,7,8,9;2593:1,7,8,9;2594:1,7,8,9;2595:7,8;2596:1,8,9;2597:1,7,8,9;2598:1,7,8,9;2599:1,7,8,9;2600:1,7,8,9;2601:1,7,8,9;2602:1,7,8,9;2603:7,8;2604:1,8,9;2605:1,7,8,9;2606:1,7,8,9;2607:1,7,8,9;2608:1,7,8,9;2609:1,7,8,9;2610:1,7,8,9;2611:7,8;2612:1;2613:1;2614:1;2615:1;2616:1;2617:1;2618:1;2620:1,15,16;2621:1,14,15,16;2622:1,14,15,16;2623:1,14,15,16;2624:1,14,15,16;2625:1,14,15,16;2626:1,14,15,16;2627:1,14,15,16;2628:1,14,15,16;2629:1,14,15,16;2630:1,14,15,16;2631:1,14,15,16;2632:1,14,15,16;2633:14,15,16;2635:1,15,16;2636:1,14,15,16;2637:1,14,15,16;2638:1,14,15,16;2639:1,14,15,16;2640:1,14,15,16;2641:1,14,15,16;2642:1,14,15,16;2643:1,14,15,16;2644:1,14,15,16;2645:1,14,15,16;2646:1,14,15,16;2647:1,14,15,16;2648:1,14,15,16;2649:14,15,158,1040;2650:1,15,16;2651:1,14,15,16;2652:1,14,15,16;2653:1,14,15,16;2654:1,14,15,16;2655:1,14,15,16;2656:1,14,15,16;2657:1,14,15,16;2658:1,14,15,16;2659:1,14,15,16;2660:1,14,15,16;2661:1,14,15,16;2662:1,14,15,16;2663:1,14,15,16;2664:14,15,143,144,1025;2665:1,15,16;2666:1,14,15,16;2667:1,14,15,16;2668:1,14,15,16;2669:1,14,15,16;2670:1,14,15,16;2671:1,14,15,16;2672:1,14,15,16;2673:1,14,15,16;2674:1,14,15,16;2675:1,14,15,16;2676:1,14,15,16;2677:1,14,15,16;2678:1,14,15,16;2679:14,15,128,129;2680:1,15,16;2681:1,14,15,16;2682:1,14,15,16;2683:1,14,15,16;2684:1,14,15,16;2685:1,14,15,16;2686:1,14,15,16;2687:1,14,15,16;2688:1,14,15,16;2689:1,14,15,16;2690:1,14,15,16;2691:1,14,15,16;2692:1,14,15,16;2693:1,14,15,16;2694:14,15;2695:1,15,16;2696:1,14,15,16;2697:1,14,15,16;2698:1,14,15,16;2699:1,14,15,16;2700:1,14,15,16;2701:1,14,15,16;2702:1,14,15,16;2703:1,14,15,16;2704:1,14,15,16;2705:1,14,15,16;2706:1,14,15,16;2707:1,14,15,16;2708:1,14,15,16;2709:14,15;2710:1;2711:1;2712:1;2713:1;2714:1;2715:1;2716:1;2717:1;2718:1;2719:1;2720:1;2721:1;2722:1;2723:1;2725:79,115,118;2726:350,351;2730:1,4,6,8,9;2731:7,8;2732:1;2733:1,2;2734:1,5;2735:1;2736:1,3;2737:1,2;2738:1,6;2741:1;2743:1,2,3;2744:1,2;2745:1,23;2746:0,21,22;2747:1,5;2748:1,3,4;2749:2;2750:1,4,5;2751:1,2,3,4;2752:1,2;2753:1;2754:1;2755:11;2756:1,3;2757:1;2758:1,2,3;2759:1,2;2760:1,7;2761:1,6;2762:1,5,6;2763:1,3;2764:1,26,27;2765:18,25,26;2767:1;2769:1,14;2770:1,15;2771:1,14;2772:1;2773:1;2774:1;2775:1;2776:1;2778:1,4;2779:1,3;2780:2;2783:1,6,8;2784:1,5,7;2785:1;2786:1,3;2787:1;2788:1,2;2789:1;2790:1;2796:59,823,894;2798:2,3,46,47,59,821;2800:1,44;2801:1,42,43,44;2802:1,41,43,55,817;2804:38,40,48,49;2805:2,884;2807:1,882;2809:1,3,4;2810:1,2,3,7;2811:2,6;2812:1,2,3;2813:1,2;2814:1;2815:1;2816:1;2818:1,3,4;2819:1,2,3,4;2820:2,3;2821:1,3,4;2822:1,2,3,4;2823:2,3;2824:1,3,4;2825:1,2,3,4;2826:2,3;2827:1,3,4;2828:1,2,3,4;2829:2,3;2830:1,3,4;2831:1,2,3,4;2832:2,3;2833:1,3,4;2834:1,2,3,5;2835:2,3;2836:1;2837:2;2838:1;2840:1,2,3,4;2841:1,625;2842:1,2,3,624;2843:1,2;2844:9;2845:12,774;2847:1,2;2848:1;2851:7;2852:1;2855:835;2857:762,833;2858:832;2863:1,6,9,10;2864:5,8,9;2865:1,5,6;2866:1,4,5,6;2867:1,4,5,6;2868:1,4,5;2869:4;2870:1;2871:1;2872:1;2879:1,2;2880:1;2881:1;2883:1;2884:1;2886:1,2;2888:1;2889:1;2890:1;2891:1,3;2892:2,4;2894:2;2902:1;2905:1;2906:1;2907:1,2;2908:1,3,8;2909:1;2910:6;2911:1,5,6;2912:1,5,6;2913:1,4,5,6;2914:1,4,5,6;2915:4,5,6,7;2916:1;2917:1;2918:1,4;2919:1,3;2920:1,2;2921:1;2922:1;2923:1;2925:1;2926:1,2;2927:1,2;2929:1,8,9;2930:1,6,7,8;2931:1,4,5,6;2932:1,2,3,4;2933:1,2;2934:1,7,8;2935:1,5,6,7;2936:1,3,4,5;2937:1,2,3;2938:1;2939:1,6,7;2940:1,4,5,6;2941:1,2,3,4;2942:1,2;2943:1,2,7,8;2944:1,5,6,7;2945:1,3,4,5;2946:1,2,3;2947:1,2,8;2948:1,6,7;2949:1,3,4,5,6;2950:1,2,3,4;2951:1,2;2952:1;2953:1;2954:1;2956:1;2957:1;2959:1,2;2960:1,2,3;2961:1,2;2962:1;2964:1,2,3;2965:1,2;2966:1;2969:1,6,7;2970:1,4,5,6;2971:1,2,3,4;2972:1,2;2973:1;2974:2;2975:1;2977:1;2978:1;2983:4;2984:1,2;2985:1;2988:1;2990:1,26,27;2993:1;2996:1,685;2997:684;2998:1;2999:1;3000:1;3001:1;3002:1;3003:1;3004:1,4;3005:1,3,4;3006:1,2,3,4;3007:2,3;3008:1,3,28;3009:1,28;3010:17,19;3011:1;3012:1;3013:1;3014:1;3015:1;3016:8;3017:1,6;3018:1,5;3020:1,4;3021:1;3022:1;3027:1,2,3;3028:1,2;3029:1,2;3030:1;3031:1,2,3,4;3032:1;3033:1;3034:1;3036:1,2,3;3037:1,2;3038:1,2,3;3039:1,2;3040:1,2,3;3041:1,2;3042:1,2,3;3043:1,2;3044:1,2,3;3045:1,2;3046:1,2,3;3047:1,2;3048:1,8,9,12,13,14;3049:7,8;3050:1,2;3051:1,4;3052:1,2,3;3053:1;3054:1;3056:1,2,3;3057:1,2,3,4,5;3058:1,3,4;3060:1;3061:1;3062:1,3,4;3063:1,2,3,4;3064:2,3;3065:1,3;3066:1,2,3,4;3067:2,3;3068:1;3069:1;3071:1,2,3,4;3072:1,2,3;3073:2;3074:1;3078:1;3080:1;3082:1;3084:1,6;3085:1,5;3086:1,4,5;3087:1,3,4,5;3088:1,3,4;3089:3,4;3090:1;3091:1;3092:1;3093:1;3095:1,4;3096:1,3;3097:1,2,3;3098:1,2;3099:1;3101:1;3102:1;3103:1;3104:1;3105:1;3106:1;3109:1,5,9;3110:4,8,9;3111:1,4,5;3112:1,4;3113:1;3115:1,2,6,7;3116:1,5;3117:3,4,6,7;3119:2;3120:3,4,9;3121:1;3123:1,2,3,6;3124:1,2;3125:1,2,4,5;3126:2,3;3127:1,2,3;3128:1;3131:1;3132:1;3133:1;3134:1;3138:1;3139:1,2;3140:1;3142:61,144,147;3143:1;3147:1,4;3148:1,3;3149:1,2;3150:1;3152:1,2,3;3153:1,2,3;3154:1,2,3,4;3155:1,2;3157:1;3159:1,2,3;3160:1,2;3161:1;3163:1;3165:1;3167:1;3168:1;3169:1,3;3170:1,2;3171:1;3172:1;3173:2,12;3174:1,2,11,18;3175:1,2,7,10,17;3176:6,14,15,16;3177:1,3,4,5;3178:1,2;3179:1;3180:1;3181:1,2;3182:10;3186:1,2;3187:1;3188:1;3190:1,2;3191:1;3193:1;3195:1;3196:1;3197:1,2;3198:1;3201:1,2,3,6;3202:2,5;3203:83,86;3204:1;3205:1,4;3206:2,3;3207:1;3208:1;3210:6,8;3211:1;3213:23,24;3215:22,78;3216:2,5;3217:6;3218:3;3219:1,3,91,92;3220:90;3222:87,88;3223:1;3224:1;3226:1,3;3227:2;3230:5;3231:1;3232:1;3233:1;3235:3;3236:1;3237:56;3239:1;3241:1,20;3242:1,2,3;3243:1,2,9;3244:1,2,3;3245:1,2,7,8;3246:1,2,3;3247:1,2,5,6,7;3248:1,2,3;3249:1,2,4,5;3250:1,5,6;3251:3,4,9;3252:1;3253:1;3255:1,5;3257:1,2;3258:1;3261:1;3262:4,19;3263:1,12,17,34,35;3264:16,34;3265:32;3266:1,15,16;3267:1,15;3268:1,15,16,17,34;3269:1,14,15,16,33;3270:1,2;3271:1,15,18;3272:14,17;3273:1,14,15;3275:1,23;3276:22,23;3277:1;3278:1;3279:1;3281:1,2,3;3282:1,2;3283:1;3284:1;3287:1;3290:1,2;3291:13;3292:394;3294:1;3295:1;3297:1;3300:1;3301:1;3303:1,2;3306:5;3308:1;3309:1;3312:1,8,9;3313:1,7,8,9;3314:1,7,8,9;3315:1,7,8,9;3316:1,7,8,9;3317:7,8,9;3320:1,8,9;3321:1,7,8,9;3322:1,7,8,9;3323:1,7,8,9;3324:1,7,8,9;3325:1,7,8,9;3326:7,8,9;3328:1,8,9;3329:1,7,8,9;3330:1,7,8,9;3331:1,7,8,9;3332:1,7,8,9;3333:1,7,8,9;3334:1,7,8,9;3335:7,8;3336:1,8,9;3337:1,7,8,9;3338:1,7,8,9;3339:1,7,8,9;3340:1,7,8,9;3341:1,7,8,9;3342:1,7,8,9;3343:7,8;3344:1,8,9;3345:1,7,8,9;3346:1,7,8,9;3347:1,7,8,9;3348:1,7,8,9;3349:1,7,8,9;3350:1,7,8,9;3351:7,8;3352:1,8,9;3353:1,7,8,9;3354:1,7,8,9;3355:1,7,8,9;3356:1,7,8,9;3357:1,7,8,9;3358:1,7,8,9;3359:7,8;3360:1,8,32;3361:1,7,9,31,32;3362:1,8,9,31;3363:1,7,8,9;3364:1,7,8,9;3365:1,7,8,9;3366:1,7,8,9;3367:7,8;3368:8,9,24,25;3370:1,7,8,9,23;3371:1,7,8,9;3372:1,7,8,9;3373:1,7,8,9;3374:1,7,8,9;3375:7,8;3376:1,8,9,16;3377:1,7,8,9,15;3378:1,7,8,9;3379:1,7,8,9;3380:1,7,8,9;3381:1,7,8,9;3382:1,7,8;3383:7;3384:1;3385:1;3386:1;3387:1;3388:1;3389:1;3392:2;3393:1;3396:1,2,19;3397:18,19;3398:17;3399:1,4;3400:1,2,3,4;3401:1,2;3402:1,2;3403:1;3406:1;3408:1;3410:1;3412:1;3415:1;3417:1;3419:1;3421:4,5,6,7,8;3422:1,2;3425:1,2,3;3426:1,3;3427:1,2;3428:1;3430:2,4,27,28;3431:2;3432:25,26;3434:1;3436:1;3438:1;3440:1;3442:1;3444:1;3446:1;3448:1;3450:1;3452:1;3453:1;3454:1;3457:1;3459:1;3461:1,2;3462:1;3470:1;3473:1,5,6;3474:1,4,5,6;3475:1,4,5,6;3476:1,4,5,6;3477:4,5,6;3478:1,6,7;3479:1,5,6,7;3480:1,5,6,7;3481:1,5,6,7;3482:1,5,6,7;3483:5,6,57;3484:1,6,7;3485:1,5,6,7;3486:1,5,6,7;3487:1,5,6,7;3488:1,5,6,7;3489:5,6,51;3490:1,6,7;3491:1,5,6,7;3492:1,5,6,7;3493:1,5,6,7;3494:1,5,6,7;3495:5,6,45;3496:1,6,7;3497:1,5,6,7;3498:1,5,6,7;3499:1,5,6,7;3500:1,5,6,7;3501:5,6,39;3502:1,6,7;3503:1,5,6,7;3504:1,5,6,7;3505:1,5,6,7;3506:1,5,6;3507:5,10,33;3508:1,5,6;3509:1,4,5,6;3510:1,4,5,6;3511:1,4,5,6;3512:4,5;3513:1,5,6;3514:1,4,5,6;3515:1,4,5,6;3516:1,4,5;3517:4,8,12;3518:1,4,5;3519:1,3,4,5;3520:1,3,4,5;3521:3,4;3522:1,4,5;3523:1,3,4,5;3524:1,3,4,5;3525:3,4;3526:1,4,5;3527:1,3,4,5;3528:1,3,4;3529:3,6;3530:1,3,4;3531:1,2,3,4;3532:2,3;3533:1,3,4;3534:1,2,3;3535:2,4;3536:1,2,3;3537:1,2;3538:1;3541:1,12,13;3542:1,11,12,13;3543:1,11,12,13;3544:1,11,12,13;3545:1,11,12,13;3546:1,11,12,13;3547:1,11,12,13;3548:1,11,12,13;3549:1,11,12,13;3550:1,11,12,13;3551:1,11,12;3552:11;3553:1,11;3554:1,10,11;3555:1,9,10,11;3556:1,9,10;3557:1,9,11;3558:1,10,11;3559:1,9,10,11;3560:1,9,10,11;3561:1,9,10,11;3562:1,9,10,38;3563:37;3564:1,9;3565:1,8,9;3566:7,8;3568:1,8,9;3569:1,7,8,9;3570:1,7,8,9;3571:1,7,8,9;3572:7,8,28;3573:1,8;3574:7;3576:1,7,8;3577:1,6,7,8;3578:1,6,7,8;3579:1,6,7,8;3580:6,7,20;3581:7;3583:1,5,6,7;3584:1,5,6,7;3585:1,5,6,7;3586:1,5,6;3588:1,5;3589:1,4,5;3590:1,3,4,5;3591:1,3,4,5;3592:3,4;3593:1,4;3594:1,3,4;3595:1,3;3597:1,2;3598:1;3601:1,2;3602:1;3604:1;3607:1;3608:1;3609:1;3610:1;3611:1;3612:1;3613:1;3614:1;3615:1;3616:1;3617:1;3620:1;3622:1,3,4,5;3623:1,2,3,4;3624:1,3;3625:1;3626:1;3628:1;3629:1;3631:2;3633:1;3637:1,2,4,5,6,26;3638:2,3;3639:3,4,24;3640:1;3642:1,2,3,4,5,21;3643:1,2,3,4,20;3644:1,2,3;3645:1,2;3646:1;3648:1,2,3;3649:1,2;3650:1;3652:1,2,3;3653:1,2;3654:1;3656:1,2,3;3657:1,2;3658:1;3660:1,2;3661:1;3664:1;3665:1,6;3666:1,2,5;3667:1,4;3668:1,3;3669:1,2;3671:2,4;3672:2,4,7;3673:5;3674:5;3675:2;3676:3;3677:2;3678:1",
Special = "147>290=;147>295=;147>300=;152>1213=;152>1224=;157>1224=;157>1235=;157>1246=;162>1235=;162>1246=;162>1257=;166>329=;166>330=;166>334=;166>335=;166>339=;166>340=;166>345=;174>335=;174>339=;174>340=;174>344=;174>345=;174>349=;174>350=;176>135=;176>146=;177>146=;177>147=;177>290=;177>3682=;178>147=;178>295=;178>300=;178>305=;178>310=;179>48=;179>54=;182>305=;182>310=;182>315=;183>54=;183>60=;183>66=;186>310=;186>315=;186>320=;190>315=;190>320=;190>325=;194>320=;194>325=;194>330=;195>72=;195>78=;195>90=;195>163=;195>164=;195>165=;195>167=;195>168=;196>90=;196>163=;196>164=;196>165=;196>167=;196>168=;196>169=;197>164=;197>165=;197>166=;197>168=;198>165=;198>166=;198>169=;198>325=;198>330=;198>335=;358>2727=KingBeetle;390>2895=Jump1;393>2895=Jump1;396>2895=Jump1;603>2522=;603>2531=;603>2540=;603>2541=;603>2551=;615>2531=;615>2540=;615>2549=;627>2531=;627>2540=;627>2548=;627>2549=;640>308=;640>313=;640>318=;642>2381=;642>2861=;643>2381=;643>2382=;644>2382=;644>2383=;645>2383=;645>2384=;646>2384=;646>2385=;647>2385=;647>2386=;648>2386=;650>313=;650>318=;650>323=;660>318=;660>323=;660>328=;670>323=;670>328=;670>333=;680>328=;680>333=;680>338=;690>333=;690>338=;690>343=;700>338=;700>343=;700>348=;730>2879=;740>352=;740>357=;740>363=;740>2879=;750>363=;750>2879=;776>761=;776>763=;776>765=;776>2863=;777>2863=;778>765=;778>767=;780>767=;780>769=;782>769=;782>771=;786>777=;786>779=;786>781=;788>779=;788>781=;788>783=;790>781=;790>783=;792>783=;794>786=;794>787=;794>788=;794>789=;794>791=;795>787=;795>789=;797>787=;797>788=;797>789=;797>790=;797>791=;797>793=;800>789=;800>790=;800>791=;800>792=;800>793=;803>791=;803>792=;803>793=;804>793=;806>2176=Jump1;806>3620=Jump;806>3621=Jump;807>2176=Jump1;807>2177=Jump1;808>2177=Jump1;808>2178=Jump1;809>2178=Jump1;813>3620=Jump;813>3621=Jump;820>3621=Jump;827>2840=;827>2843=;834>2840=;834>2843=;841>2840=;841>2843=;841>3619=;848>2840=;848>2843=;848>3619=;855>3619=;862>3619=;925>3417=Jump;935>3395=;938>3418=Jump;939>3418=Jump;1015>3419=Jump;1016>3424=;1017>3423=;1017>3424=;1018>3422=;1018>3424=;1019>3429=;1020>3426=;1020>3429=;1110>3464=Jump;1121>3464=Jump;1132>3464=Jump;1143>3464=Jump;1201>3435=;1345>1442=Jump1;1356>1450=Jump1;1367>1450=Jump1;1367>1458=Jump1;1378>1458=Jump1;1378>1466=Jump1;1389>1466=Jump1;1389>1474=Jump1;1390>3551=;1391>3550=;1391>3551=;1392>3549=;1392>3550=;1392>3551=;1393>3547=;1393>3548=;1393>3549=;1393>3550=;1393>3551=;1394>3546=;1394>3547=;1394>3548=;1394>3549=;1395>3545=;1395>3546=;1395>3547=;1395>3548=;1396>3544=;1396>3545=;1396>3546=;1396>3547=;1397>3542=;1397>3543=;1397>3544=;1398>3541=;1398>3542=;1400>2152=;1400>2153=;1400>2158=;1400>3533=;1400>3534=;1400>3535=;1401>2152=;1401>2153=;1401>3533=;1401>3534=;1401>3535=;1401>3536=;1402>2153=;1402>3531=;1402>3536=;1402>3537=;1402>3563=;1403>3524=;1403>3561=;1403>3562=;1403>3563=;1404>3560=;1404>3561=;1404>3562=;1405>3559=;1405>3560=;1405>3561=;1406>3558=;1406>3559=;1406>3560=;1407>3558=;1407>3559=;1408>3556=;1408>3558=;1409>3557=;1409>3566=;1410>3554=;1410>3555=;1410>3565=;1418>1323=;1426>1323=;1426>1334=;1434>1323=;1434>1334=;1434>1345=;1442>1334=;1442>1345=;1442>1356=;1450>1345=;1450>1356=;1450>1367=;1458>1356=;1458>1367=;1458>1378=;1466>1367=;1466>1378=;1466>1389=;1474>1378=;1474>1389=;1474>1400=;1475>3472=;1475>3631=;1475>3632=;1476>2103=;1476>3472=;1477>2103=;1477>2105=;1477>2106=;1477>3468=;1477>3472=;1478>2103=;1478>2105=;1478>2106=;1478>2107=;1478>3468=;1478>3472=;1479>2103=;1479>2105=;1479>2106=;1479>2107=;1479>2148=;1479>2149=;1479>3468=;1479>3472=;1480>2106=;1480>2148=;1480>2149=;1480>2153=;1480>2158=;1480>3468=;1481>2107=;1481>2152=;1481>2153=;1481>2154=;1481>2156=;1481>2158=;1482>1389=;1482>1400=;1482>2107=;1482>2153=;1482>2154=;1482>2155=;1482>2156=;1482>2158=;1482>2159=;1576>3149=Jump;1583>3151=Jump;1591>1566=;1593>1569=;1597>3150=;1599>3149=;1601>3148=;1602>3147=;1604>406=;1604>407=;1605>407=;1605>408=;1605>1587=;1615>1483=;1615>1484=;1616>1484=;1616>1485=;1617>400=;1617>1485=;1618>400=;1618>401=;1619>401=;1619>402=;1620>402=;1620>403=;1621>403=;1621>404=;1622>404=;1622>405=;1623>405=;1623>406=;1627>1636=Jump;1631>1641=Jump;1632>3159=;1632>3160=;1634>3155=;1635>1646=Jump;1636>1627=;1640>1590=;1640>1592=;1641>1631=;1645>1592=;1645>1594=;1646>1635=;1650>1594=;1650>1596=;1655>1596=;1655>1598=;1660>1598=;1660>1600=;1661>1610=;1661>1611=;1662>1611=;1662>1612=;1663>1612=;1663>1613=;1664>1613=;1664>1614=;1665>1600=;1665>1602=;1665>1614=;1833>3237=Jump1;1833>3293=Jump;1955>1982=;1955>1984=;1959>1982=;1959>1984=;1959>1986=;1963>1984=;1963>1986=;1963>1988=;1967>1986=;1967>1988=;1967>1990=;1971>1988=;1971>1990=;1971>1992=;1975>1990=;1975>1992=;1975>1994=;1977>3257=;1977>3260=;1978>2343=;1978>2344=;1979>1994=;1979>1996=;1979>2343=;1979>2344=;1996>2347=;1996>2348=;1998>1843=;1998>1850=;2005>1843=;2005>1850=;2005>1857=;2011>1952=;2011>1956=;2012>1850=;2012>1857=;2012>1864=;2018>1956=;2018>1961=;2019>1857=;2019>1864=;2019>1871=;2021>3296=Jump1;2022>3295=Jump1;2023>3294=Jump1;2026>1864=;2026>1871=;2026>1878=;2033>1871=;2033>1878=;2033>1885=;2039>1969=;2039>1973=;2040>1878=;2040>1885=;2046>1973=;2046>1977=;2052>3635=;2059>3467=;2067>3466=;2071>2842=;2148>3468=;2148>3469=;2152>2107=;2152>3468=;2156>2050=;2156>2100=;2168>3622=Jump1;2168>3623=Jump1;2170>3623=Jump1;2170>3624=Jump1;2171>3623=Jump1;2173>3623=Jump1;2173>3624=Jump1;2176>806=;2176>807=;2176>3624=Jump1;2177>807=;2177>808=;2178>808=;2178>809=;2321>2730=MultiJump;2321>2731=MultiJump;2326>2729=Jump;2333>2729=Jump;2367>2199=;2367>2200=;2367>2861=Jump;2368>2200=;2368>2201=;2369>2201=;2369>2202=;2370>921=;2370>2202=;2371>921=;2371>922=;2372>922=;2372>923=;2373>923=;2373>924=;2374>2861=Jump;2381>2861=Jump;2470>2329=;2470>2330=;2470>2331=;2471>2329=;2471>2330=;2471>2331=;2471>2332=;2473>2331=;2473>2332=;2473>2333=;2474>2332=;2474>2333=;2474>2734=;2475>923=;2475>2372=;2475>2373=;2475>2379=;2480>2734=;2480>2740=;2481>2372=;2481>2373=;2481>2379=;2486>2733=;2486>2740=;2487>648=;2487>658=;2487>2379=;2487>2385=;2528>3265=Jump1;2528>3297=Jump1;2537>3297=Jump;2551>2977=Jump;2556>3090=;2557>3080=;2558>3080=;2558>3081=;2559>3007=;2559>3080=;2559>3081=;2560>3007=;2560>3080=;2561>3010=;2562>3010=;2562>3029=;2563>3010=;2563>3029=;2564>3090=;2572>3090=;2572>3091=;2580>3091=;2580>3092=;2588>3091=;2588>3092=;2596>3092=;2604>3093=;2612>3093=;2612>3094=;2726>3078=;2726>3079=;2728>318=Jump;2729>2319=;2729>2326=;2729>2333=;2729>2730=Jump;2730>2321=;2730>2729=;2731>2321=;2731>2793=;2731>2794=;2734>2729=;2735>2729=;2740>2732=;2740>2734=;2740>2735=;2741>2735=;2741>2736=;2741>2740=;2742>2735=;2742>2736=;2743>2737=;2745>2737=;2753>2769=;2753>2770=;2766>38=;2766>2762=;2766>2764=;2776>4=;2776>5=;2776>6=;2777>4=;2777>5=;2777>6=;2777>2778=Jump1;2778>2=;2778>3=;2778>4=;2778>5=;2778>2777=;2779>2781=;2780>2737=;2780>2744=;2780>2781=;2781>2744=;2781>2779=Jump;2782>8=;2782>9=;2782>10=;2782>11=;2793>2320=;2793>2321=;2793>2333=;2793>2731=Jump;2794>2321=;2794>2731=Jump;2796>2798=Jump;2796>2846=;2796>2856=;2798>2796=;2804>2347=;2804>2350=;2804>2351=;2804>2353=;2804>2354=;2818>2191=;2818>2361=;2820>1318=;2821>283=;2821>2362=;2823>1305=;2823>1307=;2824>282=;2824>283=;2824>2362=;2826>1305=;2826>1306=;2827>282=;2827>283=;2827>2361=;2829>1304=;2829>1305=;2830>281=;2830>283=;2832>1303=;2832>1304=;2833>280=;2833>281=;2838>1302=;2846>2796=Jump;2846>2857=Jump;2856>2796=Jump;2857>2846=;2861>2367=;2861>2374=;2861>2381=;2865>758=;2866>757=;2866>758=;2867>756=;2867>757=;2867>758=;2868>755=;2868>756=;2868>757=;2869>754=;2869>755=;2869>756=;2872>2874=Jump1;2873>2878=Jump1;2874>2871=;2874>2872=;2874>2873=;2877>2859=Reset;2878>2873=;2888>381=;2888>382=;2890>2894=Jump;2893>2890=;2894>2890=;2894>2895=Jump1;2895>390=;2895>393=;2895>396=;2895>2890=;2895>2894=;2897>355=;2897>356=;2897>360=;2898>355=;2898>356=;2898>357=;2899>356=;2899>357=;2899>358=;2900>362=;2900>363=;2900>741=;2900>750=;2900>751=;2901>355=;2901>356=;2901>357=;2902>1257=;2902>1268=;2902>1279=;2903>1246=;2903>1257=;2903>1268=;2905>95=;2905>96=;2905>171=;2906>90=;2906>169=;2907>167=;2907>340=;2907>345=;2907>350=;2907>355=;2907>360=;2907>2904=;2909>345=;2909>350=;2909>355=;2909>360=;2910>350=;2910>355=;2910>360=;2923>2917=;2923>2918=;2923>2919=;2924>2917=;2924>2918=;2924>2925=Jump;2925>2908=;2925>2910=;2925>2911=;2925>2912=;2925>2917=;2925>2918=;2925>2924=;2926>2908=;2926>2910=;2926>2911=;2926>2912=;2928>354=;2928>360=;2928>2910=;2928>2916=;2956>359=;2956>360=;2958>2959=Jump;2959>2957=;2959>2958=;2964>2962=;2964>2963=;2965>2962=;2965>2963=;2969>2390=;2969>2391=;2969>2392=;2970>2978=;2970>2979=;2971>2977=;2971>2978=;2972>2549=;2972>2550=;2972>2551=;2972>2977=;2973>2549=;2973>2550=;2976>2390=;2976>2391=;2977>148=;2977>153=;2977>2551=;2977>2552=;2977>2971=Jump;2977>2972=Jump;2978>2970=Jump;2978>2971=Jump;2978>2980=;2979>2980=;2980>2978=Jump;2980>2979=Jump;2981>2904=Reset;2985>295=;2985>300=;2987>290=;2987>295=;2987>300=;2987>305=;2991>2992=TunnelBearDrop;2992>2993=DropWait;2996>69=;2996>74=;2996>75=;2996>80=;2996>81=;2996>86=;2996>87=;2996>93=;2997>63=;2997>68=;2997>69=;2997>74=;2997>75=;2997>80=;2997>81=;2997>87=;3007>2559=MultiJump;3007>2560=MultiJump;3025>3024=;3026>1820=;3026>3018=;3036>3011=;3036>3012=;3036>3013=;3037>3007=;3037>3010=;3038>3007=;3038>3010=;3039>3012=;3039>3013=;3039>3014=;3040>3013=;3040>3014=;3041>3051=Jump;3042>3050=Jump;3043>3014=;3043>3015=;3044>3015=;3044>3016=;3050>3042=;3051>3041=;3054>3028=;3054>3030=;3055>3027=;3055>3028=;3055>3030=;3060>3072=Jump1;3061>3071=Jump;3061>3072=Jump;3062>3071=Jump;3063>3071=Jump;3063>3074=Jump;3064>2917=Jump;3064>3074=Jump;3067>2916=Jump;3067>2917=Jump;3070>2910=Jump;3070>2916=Jump;3070>2917=Jump;3070>2927=Jump;3071>3061=;3071>3062=;3071>3063=;3072>3026=;3072>3060=;3072>3061=;3073>3026=;3074>3063=;3074>3064=;3076>3057=;3076>3061=;3076>3062=;3077>2931=Jump;3077>2932=Jump;3077>2933=Jump;3077>3079=;3078>3048=;3078>3061=;3078>3062=;3078>3066=;3078>3076=;3079>2930=Jump;3079>2931=Jump;3079>2932=Jump;3080>2557=MultiJump;3080>2558=MultiJump;3080>2559=MultiJump;3080>2560=MultiJump;3081>2558=MultiJump;3081>2559=MultiJump;3081>3082=;3082>3081=MultiJump;3083>3084=Jump;3084>3083=;3089>3095=MultiJump;3090>2556=Jump;3090>2564=Jump;3090>2572=Jump;3090>3082=;3090>3083=;3091>2572=Jump;3091>2580=Jump;3091>2588=Jump;3092>2580=Jump;3092>2588=Jump;3092>2596=Jump;3093>2604=Jump;3093>2612=Jump;3094>2612=Jump;3095>3089=;3096>3087=;3096>3088=;3097>3086=;3097>3087=;3098>3085=;3098>3086=;3100>3103=MultiJump;3101>3099=;3103>3100=;3107>3108=Jump;3108>3107=;3108>3109=Jump;3109>3108=;3111>3097=;3111>3098=;3111>3101=;3112>3103=;3112>3104=;3112>3105=;3113>3104=;3113>3105=;3113>3106=;3114>3105=;3114>3106=;3114>3107=;3115>3096=;3115>3097=;3115>3098=;3117>3096=;3117>3097=;3120>3091=;3120>3092=;3120>3096=;3120>3131=;3122>3123=Jump;3123>3116=;3123>3122=;3124>3116=;3124>3131=;3131>3091=;3131>3092=;3131>3120=Jump;3131>3124=Jump;3132>3091=;3132>3092=;3135>3136=;3136>3135=Jump;3136>3137=;3137>3136=Jump;3137>3138=;3138>3137=Jump;3143>3147=Jump;3144>3147=Jump;3144>3151=Jump;3145>3150=Jump;3146>3151=Jump;3147>1602=Jump;3147>3143=;3147>3144=;3148>1601=Jump;3149>1576=;3149>1599=Jump;3150>1597=Jump;3150>3145=;3151>1583=;3151>3144=;3151>3146=;3156>3160=Jump;3156>3161=Jump;3157>3160=Jump;3158>3159=Jump;3159>3158=;3160>3156=;3160>3157=;3161>3156=;3161>3163=Jump;3162>3163=Jump;3163>3161=;3163>3162=;3164>3153=;3164>3155=;3164>3165=Jump;3165>3164=;3166>1609=;3166>1610=;3174>3186=Jump1;3179>46=;3179>52=;3179>58=;3179>141=;3180>105=;3180>114=;3180>123=;3180>132=;3182>2417=;3182>2426=;3182>2435=;3182>2444=;3183>3184=DropWait;3185>3187=Jump1;3186>3174=;3187>3185=;3189>611=;3189>612=;3189>623=;3189>624=;3190>612=Jump;3190>613=Jump;3190>614=Jump;3190>615=Jump;3191>148=Jump;3191>2392=Jump;3191>2400=Jump;3191>2401=Jump;3191>2540=Jump;3191>2551=Jump;3191>2552=Jump;3192>2392=Jump;3192>2400=Jump;3192>2401=Jump;3197>1859=;3197>1866=;3198>1838=;3198>1839=;3198>1853=;3198>1861=;3198>1866=;3198>1867=;3198>3200=;3199>3200=;3200>3210=Jump;3210>3213=;3210>3230=;3210>3231=;3210>3232=;3210>3233=;3210>3237=;3211>3213=Jump1;3211>3237=Jump1;3212>3213=Jump1;3212>3236=Jump1;3213>3210=MultiJump;3213>3211=;3213>3212=;3213>3230=Jump;3214>3215=Jump1;3214>3217=MultiJump;3215>3214=;3215>3216=MultiJump;3216>3211=;3216>3212=;3216>3215=;3216>3217=;3216>3237=;3217>3214=;3217>3215=;3217>3216=Jump1;3217>3221=Jump1;3218>3219=Jump1;3218>3224=;3219>3218=;3220>3210=;3220>3213=;3220>3216=;3221>3217=;3221>3223=;3221>3224=;3222>3221=;3222>3225=;3223>3221=Jump1;3223>3226=;3223>3229=;3224>3218=Jump1;3224>3221=Jump1;3224>3227=;3224>3229=;3225>3222=Jump1;3225>3227=;3225>3228=;3226>3223=Jump1;3227>3224=Jump1;3228>3225=Jump1;3229>3223=Jump1;3229>3224=Jump1;3230>3210=MultiJump;3230>3213=;3230>3231=Jump1;3230>3236=;3231>3210=Jump1;3231>3230=;3231>3235=;3231>3238=;3232>3210=Jump1;3232>3238=;3232>3239=;3233>3210=Jump1;3233>3240=;3235>3231=Jump1;3235>3236=;3236>1831=;3236>3212=;3236>3230=Jump1;3236>3235=Jump1;3237>1833=;3237>3211=;3238>3231=Jump1;3238>3232=Jump1;3239>3232=Jump1;3240>3233=Jump1;3241>2628=;3241>2641=;3241>2642=;3241>3243=;3242>2628=;3242>2629=;3242>2643=;3242>2644=;3244>2628=;3244>2629=;3244>2630=;3244>2643=;3244>2644=;3244>2645=;3246>2629=;3246>2630=;3246>2631=;3246>2644=;3246>2645=;3246>2646=;3248>2630=;3248>2631=;3248>2632=;3248>2645=;3248>2646=;3248>2647=;3250>2632=;3250>2633=;3250>2647=;3250>2648=;3250>2649=;3255>3257=Jump1;3256>3257=Jump1;3256>3259=Jump1;3257>3255=;3257>3256=;3257>3260=;3258>2349=;3258>2352=;3258>2649=;3258>2805=;3259>2648=;3259>2649=;3259>3256=;3260>3257=Jump1;3262>1888=;3262>2638=;3262>3263=;3263>2623=;3263>2638=;3263>2653=;3264>2653=;3264>2668=;3264>2683=;3264>3265=;3265>2528=;3265>3264=Jump;3270>3288=Jump;3271>3204=;3271>3206=;3271>3209=;3272>3287=Jump;3272>3288=Jump;3274>3275=Jump;3275>3279=;3275>3280=;3276>2505=;3276>2506=;3276>2507=;3276>2508=;3279>3275=Jump;3280>3275=Jump;3281>3263=;3284>1874=;3284>1881=;3284>1888=;3285>1867=;3285>1874=;3285>1881=;3286>3287=Jump;3287>3272=;3287>3286=;3288>3270=;3288>3272=;3289>3205=;3289>3208=;3292>1961=;3292>1965=;3293>1833=;3294>2017=;3294>2023=;3294>2024=;3295>2022=;3296>2006=;3296>2013=;3296>2020=;3296>2021=;3297>2528=;3297>2537=;3299>2504=;3306>3218=;3307>3306=Reset;3308>3307=Reset;3312>3145=;3313>1576=;3313>3145=;3313>3146=;3314>1576=;3314>1583=;3314>3145=;3314>3146=;3315>1576=;3315>1583=;3315>1585=;3315>1586=;3315>3146=;3316>1585=;3316>1586=;3316>3144=;3316>3146=;3317>408=;3317>421=;3317>422=;3317>423=;3317>3144=;3326>409=;3326>421=;3326>422=;3326>423=;3326>434=;3335>422=;3335>434=;3335>447=;3335>459=;3343>435=;3343>447=;3343>459=;3343>3205=;3343>3207=;3343>3208=;3351>435=;3351>447=;3351>459=;3351>3205=;3351>3206=;3351>3208=;3359>447=;3359>459=;3359>3206=;3367>3206=;3375>1866=;3375>3198=;3375>3206=;3383>1866=;3383>3198=;3383>3211=;3388>1846=;3388>1853=;3389>1846=;3389>1852=;3389>1853=;3389>3200=;3390>1853=;3390>1866=;3390>3198=;3390>3200=;3395>3177=DropWait;3399>3169=;3399>3170=;3399>3171=;3399>3173=;3400>3416=;3401>3418=;3402>937=;3402>938=;3402>939=;3402>3417=;3403>3405=Jump;3404>3417=;3405>3399=;3405>3400=;3405>3401=;3405>3403=;3405>3406=Jump;3406>3405=;3407>3408=DiamondGlider;3408>424=;3408>436=;3408>448=;3408>460=;3408>472=;3408>1503=;3408>1506=;3409>3410=Diamond1;3410>3409=Diamond3;3411>3412=Diamond1;3412>3411=Diamond3;3413>3414=Diamond1;3414>3413=Diamond2;3416>3400=Jump;3417>925=;3417>3402=Jump;3418>938=;3418>939=;3418>3401=Jump;3419>1015=;3419>3421=;3419>3423=;3419>3426=;3419>3427=;3420>1003=;3420>1004=;3422>1018=Jump;3423>1017=Jump;3424>3425=;3425>3424=Jump;3426>1777=;3426>1782=;3426>1787=;3427>1806=;3427>2999=;3428>1734=;3428>1736=;3428>1737=;3428>3000=;3430>3431=Jump;3431>3430=;3431>3432=;3432>3433=Jump;3433>3430=;3433>3432=;3435>1201=Jump;3435>3436=Night;3436>3435=Night;3437>3438=Night;3438>3437=Night;3439>3440=Night;3440>3439=Night;3441>3442=Night;3442>3441=Night;3443>3444=Night;3444>3443=Night;3445>3446=Night;3446>3445=Night;3447>3448=Night;3448>3447=Night;3449>3450=Night;3450>3449=Night;3451>3452=Night;3452>3451=Night;3453>3456=;3455>3453=;3456>3457=;3458>3459=Jump1;3459>3458=;3460>3461=;3460>3462=;3460>3463=;3463>3460=Jump;3464>1097=;3464>1098=;3464>1110=;3464>1121=;3464>1132=;3464>1143=;3464>1152=;3464>1153=;3466>3467=Jump1;3467>2059=Jump1;3467>3466=;3468>2148=CoconutJump;3469>2148=CoconutJump;3470>3604=Jump1;3470>3605=Jump1;3471>3604=Jump1;3471>3605=Jump1;3473>814=;3473>815=;3473>816=;3473>817=;3473>2173=;3473>2176=;3474>816=;3474>817=;3474>818=;3475>817=;3475>818=;3476>817=;3476>818=;3476>819=;3477>818=;3477>819=;3478>2171=;3478>2173=;3478>2174=;3478>2176=;3478>2177=;3484>2171=;3484>2174=;3484>2177=;3490>2168=;3490>2171=;3490>2173=;3490>2174=;3496>2171=;3496>2173=;3496>3604=;3502>2168=;3502>2171=;3507>3595=Jump1;3508>2168=;3508>3604=;3513>2157=;3513>3604=;3517>3586=Jump1;3517>3592=Jump1;3518>2158=;3519>3604=;3522>2154=;3522>2158=;3526>2154=;3526>2158=;3529>3572=Jump1;3530>2150=;3530>2154=;3530>2158=;3533>2146=;3533>2150=;3533>2154=;3535>3563=Jump1;3536>2146=;3536>2150=;3536>2154=;3538>2146=;3538>2150=;3541>1398=Jump1;3542>1397=Jump1;3542>1398=Jump1;3543>1397=Jump1;3544>1396=Jump1;3544>1397=Jump1;3545>1395=Jump1;3545>1396=Jump1;3546>1394=Jump1;3546>1395=Jump1;3546>1396=Jump1;3547>1393=Jump1;3547>1394=Jump1;3547>1395=Jump1;3547>1396=Jump1;3548>1393=Jump1;3548>1394=Jump1;3548>1395=Jump1;3549>1392=Jump1;3549>1393=Jump1;3549>1394=Jump1;3550>1391=Jump1;3550>1392=Jump1;3550>1393=Jump1;3551>1390=Jump1;3551>1391=Jump1;3551>1392=Jump1;3551>1393=Jump1;3552>3534=;3552>3537=;3552>3539=;3563>3535=;3572>3529=;3586>3517=;3587>3516=;3587>3520=;3587>3521=;3587>3524=;3592>3517=;3595>3507=;3596>3500=;3596>3501=;3596>3506=;3596>3511=;3596>3516=;3599>3483=;3599>3488=;3599>3489=;3599>3494=;3599>3500=;3599>3506=;3600>3523=;3600>3524=;3600>3527=;3600>3528=;3600>3531=;3600>3532=;3600>3534=;3600>3535=;3600>3537=;3604>3470=;3604>3471=;3604>3508=Jump1;3604>3513=Jump1;3604>3519=Jump1;3605>3470=;3605>3471=;3605>3622=Jump1;3620>806=;3620>813=;3620>2061=;3620>2065=;3620>2069=;3620>2073=;3620>2843=;3621>806=;3621>813=;3621>820=;3621>2066=;3621>2070=;3621>2840=;3621>2843=;3622>2168=;3622>3605=;3623>2168=;3623>2170=;3623>2171=;3623>2173=;3624>2170=;3624>2173=;3624>2176=;3624>3620=;3625>2057=;3625>2061=;3625>2065=;3625>2069=;3626>2061=;3626>2062=;3626>2065=;3627>3628=;3628>2056=;3628>2100=;3628>3627=Jump1;3630>2051=;3630>2052=;3630>2055=;3630>3631=Jump1;3631>2051=;3631>2052=;3631>2096=;3631>2097=;3631>3468=;3631>3630=;3631>3632=Jump1;3632>1987=;3632>2047=;3632>2096=;3632>2097=;3632>2100=;3632>2103=;3632>3631=;3632>3634=;3633>1987=;3634>1946=;3634>1950=;3634>1954=;3634>1955=;3635>2052=Jump1;3636>3631=;3636>3632=;3640>668=;3640>678=;3640>688=;3640>698=;3640>708=;3641>648=;3641>658=;3641>668=;3641>678=;3641>688=;3641>2386=;3646>3649=Jump1;3647>3648=Jump1;3648>3647=;3649>3646=;3650>3652=Jump1;3651>3653=Jump1;3652>3650=;3653>3651=;3654>3657=Jump1;3655>3656=Jump1;3656>3655=;3657>3654=;3658>3660=Jump1;3659>3661=Jump1;3660>3658=;3661>3659=;3662>3663=;3671>3672=Jump1;3672>3671=;3673>3674=Jump1;3674>3673=;3675>3676=Jump1;3676>3675=;3686>1965=;3686>1969=",
}
end a.cV=function()local ab=a.cache.cV if not ab then ab={c=aa()}a.cache.cV=ab end return ab.c end end do local function aa()a.g()
local ac = a.cV()
local ad= {}
local ae= {}
do
local af = 0
for ag in string.gmatch(ac.Points, "[^;]+") do
local ah = string.match(ag, "^(%d+)=")
af = if ah then (tonumber(ah) )else af + 1
local ai, aj, ak= string.match(ag, "([^=,]+),([^,]+),([^,]+)$")
ad[af] = Vector3.new(tonumber(ai), tonumber(aj), tonumber(ak))
ae[af] = {}
end
for ag, ah in string.gmatch(ac.Links, "(%d+):([%d,]+)") do
local ai = (tonumber(ag) )
for aj in string.gmatch(ah , "%d+") do
local ak = ai + (tonumber(aj) )
ae[ai][ak] = ""
ae[ak][ai] = ""
end
end
for ag, ah, ai in string.gmatch(ac.Special, "(%d+)>(%d+)=([^;]*)") do
ae[(tonumber(ag) )][(tonumber(ah) )] = ai
end
end
return {
Waypoints = ad,
Connections = ae,
}
end a.cW=function()local ab=a.cache.cW if not ab then ab={c=aa()}a.cache.cW=ab end return ab.c end end do local function aa()a.g()
local ac = a.cU()
local ad= a.cW().Waypoints
local ae
local af= {
workspace.Map,
workspace.Gates,
workspace:FindFirstChild"Leaderboards",
}
for ag, ah in workspace.Decorations:QueryDescendants"Model"do
table.insert(af, ah)
end
local ag = RaycastParams.new()
ag.IncludeInstances = af
ag.RespectCanCollide = true
local ah = 100
local ai = ah * ah
local function aj(
ak,
al,
am,
an
)
if am == ad then
local ao = ae or ac(ad)
ae = ao
local ap = ao(ak, ah, ag, an)
return ap, if ap and al then ao(al, nil, nil, an) else nil
end
local ao
local ap = ai
local aq
local ar = math.huge
for as, at in am do
if an and an[as] then
continue
end
local au = at - ak
local av = au:Dot(au)
if av < ap and not workspace:Raycast(ak, au, ag) then
ao = as
ap = av
end
if al then
local aw = al - at
local ax = aw:Dot(aw)
if ax < ar then
aq = as
ar = ax
end
end
end
return ao, aq
end
local function ak(al, am)
return workspace:Raycast(al, am - al, ag) ~= nil
end
return {
Find = aj,
HasObstacle = ak,
}
end a.cX=function()local ab=a.cache.cX if not ab then ab={c=aa()}a.cache.cX=ab end return ab.c end end do local function aa()
return {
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
RequiresDecorationsDestroyed = {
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
}
end a.cY=function()local ab=a.cache.cY if not ab then ab={c=aa()}a.cache.cY=ab end return ab.c end end do local function aa()
return {
RequiresDecorationsDestroyed = {
3263,
3264,
3265,
},
}
end a.cZ=function()local ab=a.cache.cZ if not ab then ab={c=aa()}a.cache.cZ=ab end return ab.c end end do local function aa()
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
[3250] = "Jump1",
},
[2737] = {
[2792] = "Jump1",
},
[2792] = {
[2743] = "Jump",
},
}
end a.c_=function()local ab=a.cache.c_ if not ab then ab={c=aa()}a.cache.c_=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k().State
local ae = a.cK()
local af = a.cL()
local ag = a.cT()
local ah = a.cP().GetRoute
local ai = a.cX()
local aj = ai.Find
local ak = ai.HasObstacle
local al = a.p()
local am = al.HorizontalDistanceSquared
local an = al.Stopped
local ao = al.InAir
local ap = al.Jump
local aq = al.WalkRoute
local ar = a.b()
local as = ar.WaitWhile
local at = ar.LocalPlayer
local au = a.cW()
local av= au.Waypoints
local aw= au.Connections
local ax = (a.cY() )
local ay = (a.cZ() )
local az = (a.ca()
)local aA = (a.c_() )
local aB = false
local aC = false
local function b(c, d)
for e, f in c do
local g = aw[e]
for h, i in f do
g[h] = if d then i else nil
end
end
end
local function c(
d,
e,
f,
g,
h,
i
)
if not i then
local j = f == true
if aB ~= j then
aB = j
b(az, j)
end
local k = g == true
if aC ~= k then
aC = k
b(aA, k)
end
end
local j = h or av
local k = i or aw
local l = if not i then af(ax, ay) else nil
local m, n = aj(d, e, j, l and l.Nodes)
if not m or not n then return nil end
local o = if f and not i then az else nil
local p = if not i
then function(p)
return ak(d, p)
end
else nil
return ae(j, k, m, n, d, e, o, l, p)
end
local function d(e, f, g)
local h = ac.Character
local i = ac.Humanoid
local j = ac.Root
local k = nil
for l = 0, if g then 0 else 2 do
al.WaitUntilLanded(h, i)
if an(i) then return false end
local m = g or c(j.Position, e, ad.cannon, ad.jump_shortcuts)
if not m then
if l == 0 then
local n = ac.Notify
n("No path found", f or "<no name>", { Type = "error" })
if am(j.Position, at.SpawnPos.Value.Position) > 81 then
i.Health = 0
at.CharacterAdded:Wait()
ac.Context.Cancelled = nil
end
task.wait(1)
end
return false
end
local n = if ad.glider then ah(j.Position, m) else m
local o = if k then k.Draw(j.Position, n) else nil
local p = true
for q, r in n do
if an(i) then
p = false
break
end
local s = r.Label
local t = s == "Jump" or s == "Jump1"
if s ~= "" and not t then
if ag(s, r.Position) == false then
p = false
break
end
else
local u = r.Position
local v = j.Position.Y
if t then
if s == "Jump1" and i.WalkSpeed > 55 then
task.wait(0.1)
end
local w
as(function()
w = am(j.Position, u)
return w > 16 and not an(i) and ao(h, i)
end, 4)
if an(i) then
p = false
break
end
if w > 16 or math.abs(v - u.Y) > 2 then
ap()
end
end
local w = n[q + 1]
local y = w ~= nil and w.Label == "Night"
local z = if w and not y then w.Position else nil
local A = if y then 1.2 else nil
if not aq(i, j, u, z, v, A) then
p = false
break
end
end
end
i:Move(Vector3.zero, false)
if k then
k.Clear(o)
end
if p or an(i) then
return p
end
end
return false
end
return {
GetPath = c,
Pathfind = d,
}
end a.c0=function()local ab=a.cache.c0 if not ab then ab={c=aa()}a.cache.c0=ab end return ab.c end end do local function aa()
return function(ab, ac, ad)
local ae = ac * ad
return if ab < ae * ae then math.sqrt(ab) / ae else 1
end
end a.c1=function()local ab=a.cache.c1 if not ab then ab={c=aa()}a.cache.c1=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.b()
local ae = ad.RunService
local af = ad.LocalPlayer
local ag = af.PlayerGui.ScreenGui.NPC
local ah = ag.OptionFrame
local ai = a.r()
local aj = af.PlayerGui.Camera.Controllers.NPC
local ak = 10
local al
local am = 15
local function an(ao, ap)
al = { NPC = ao, Choose = ap, Until = os.clock() + am }
end
local function ao()
local ap = al
al = nil
if not ap or os.clock() > ap.Until then
return nil
end
local aq = aj:FindFirstChild"ActiveNPC"
local ar = if aq and aq:IsA"ObjectValue"then aq.Value else nil
return if not ar or ar.Name == ap.NPC then ap.Choose else nil
end
local function ap(aq)
local ar= {}
local as= {}
for at, au in ah:GetChildren() do
if au:IsA"TextButton"and au.Visible then
table.insert(ar, au)
table.insert(as, au.Text)
end
end
local at = aq(as)
return if at then ar[at] else nil
end
local function aq()
local ar = ao()
local as = ag.TextBox.Text
local at = ah.Visible
local au = os.clock()
while ag.Visible and ae.Heartbeat:Wait() do
if ac.Cancelled then
return false
end
local av = ag.TextBox.Text
local aw = ah.Visible
if av ~= as or aw ~= at then
as = av
at = aw
au = os.clock()
elseif os.clock() - au >= ak then
local ax = ab.Console
ax.Warn"NPC dialog stalled"
return false
end
if ah.Visible then
local ax = if ar then ap(ar) else nil
if not ax then
for ay, az in ah:GetChildren() do
if az:IsA"TextButton"and az.Visible and string.find(az.Text, "Cancel", 1, true) then
ax = az
break
end
end
end
if not ax then
ax = if ah.Option3.Visible
then ah.Option3
elseif ah.Option2.Visible then ah.Option2
else ah.Option1
end
local ay = getconnections((ax ).MouseButton1Click)
for az, aA in ay do
local aB = aA.Function
if aB then
ai(aB, aj)
end
end
else
local ax = getconnections(ag.ButtonOverlay.MouseButton1Click)
for ay, az in ax do
local aA = az.Function
if aA then
ai(aA, aj)
end
end
end
end
return true
end
return {
Gui = ag,
Run = aq,
Want = an,
}
end a.c2=function()local ab=a.cache.c2 if not ab then ab={c=aa()}a.cache.c2=ab end return ab.c end end do local function aa()a.g()
local ac = a.L().Items
local ad = a.i()
local ae = ad.Context
local af = a.b()
local ag = af.RunService
local ah = af.LocalPlayer
local ai = af.WaitWhile
local aj = a.s()
local ak = a.V()
local al = a.c0().Pathfind
local am = a.bt()
local an = a.p()
local ao = a.F()
local ap = a.c1()
local aq = an.Stopped
local ar = a.c2()
local as = ar.Run
local at = 500
local au = Vector3.new(-2, 0, 8)
local av = RaycastParams.new()
av.IncludeInstances = { workspace.Cave }
local aw
local ax
local function ay(az, aA, aB, aC)
if aA == "Glue Dispenser" or aA == "Gummy Mask" or aA == "Gummyballer" then
return ax(az)
end
if not aC and (ad.Root.Position - az).Magnitude > 9 and not aw() then
return false
end
local b = ad.Root
if (b.Position - az).Magnitude > 9 then
if not al(az, aA, aB) then
return false
end
ai(function()
return b.AssemblyLinearVelocity.Magnitude > 0.1
end, 2)
if (b.Position - az).Magnitude > 9 then
return false
end
end
return true
end
ax = function(az)
local aA = ad.Character
local aB = ad.Humanoid
local aC = ad.Root
if (aC.Position - az).Magnitude > at then
local b = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local c = if b then b:FindFirstChild"Platform"else nil
if
not c
or not c:IsA"BasePart"
or not ay(c.Position + au, "Gummy Bee Claimer", nil, true)
then
return false
end
local d = workspace:GetServerTimeNow()
local e = aj.Cache().PlayerActiveTimes.Gumdrops
local f = if type(e) == "number" then math.clamp(2 - (d - e), 0, 2) else 0
while f > 0 and not aq(aB) do
f -= ag.Heartbeat:Wait()
end
if not an.WaitUntilLanded(aA, aB) then
return false
end
an.Jump()
local g = os.clock() + 4
while not ac.GummyBee and os.clock() < g and ag.Heartbeat:Wait() do
if aq(aB) then
return false
end
end
aj.Event.PlayerActivesCommand{
Name = "Gumdrops",
}
if
not ai(function()
return not aq(aB) and (aC.Position - az).Magnitude > at
end, 4) or aq(aB)
then
return false
end
if not an.WaitUntilLanded(aA, aB) then
return false
end
end
return an.WalkTo(aB, aC, az, 8, true)
end
aw = function()
if (ad.Root.Position - ak.GummyBearShop).Magnitude >= at then
return true
end
if table.find(aj.Cache().Accessories, "Gummy Mask") then
local az = workspace.NPCs["Gummy Bear"]
if not ay(az.Platform.Position, "Gummy Bear", nil, true) then
return false
end
aj.Button("NPCs", nil, ah, az)
local aA = ai(function() return not ar.Gui.Visible end, 4)
if not aA then
return false
end
local aB = ad.Root
local aC = as()
if not aC then
return false
end
if
not ai(function()
return (aB.Position - az.Platform.Position).Magnitude < at
end, 4)
then
return false
end
else
ad.Humanoid.Health = 0
ah.CharacterAdded:Wait()
task.wait(1)
end
return not ae.Cancelled
end
local az = 100
local aA = {
"Cloud Boost",
"Cloud Boost+",
}
local function aB(
aC,
b,
c,
d,
e,
f,
g,
h
)
local i = ad.Root
local j = ad.Humanoid
local k = b * b
local l = os.clock()
local m, n = i.Position
local o = 0
local p
local q = 1.6666666666666665E-2
while true do
if ae.Cancelled or ae.Cancelled2 or c and d and not c[d] then
return false
end
local r = i.Position
local s = if g then aC.Position else aC
local t = s.X - r.X
local u = s.Z - r.Z
local v = t * t + u * u
local w= if f and c and d then c[d] else nil
if v < k or w and w.Touched then
if h then
local y = workspace:GetServerTimeNow()
for z, A in aA do
local B = aj.GetBuffInfo(A)
if B and y - B < 1 then
h = nil
break
end
end
if not (n and v > 9) then
n = nil
ag.Heartbeat:Wait()
continue
end
else
if f and d then
if w and not w.Touched then
local y = os.clock()
p = p or y
if y - p < ao.Confirm.Stay() then
j:Move(if v > 0.25 then Vector3.new(t, 0, u).Unit else Vector3.zero, false)
ag.PreRender:Wait()
continue
end
ao.Confirm.Reached(d, y)
end
elseif e and c and d then
c[d] = nil
ae.Collected = true
end
return true
end
end
local y = if ae.AvoidMobs then ae.Avoid else nil
if y and am(y, r, s) then
return false
end
ae.Arriving = e and v < az or nil
n = true
j:Move(Vector3.new(t, 0, u).Unit * ap(v, j.WalkSpeed, q), false)
local z = ag.PreRender:Wait()
q = z
if os.clock() - l > 0.2 and (i.Position - m).Magnitude < 0.1 then
o += z
if o > 0.1 then
return false
end
else
m = i.Position
o = 0
end
end
end
return {
Move = ay,
GummyLeave = aw,
FarmParticle = aB,
}
end a.c3=function()local ab=a.cache.c3 if not ab then ab={c=aa()}a.cache.c3=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
local ad = ac.RunService
local ae = ac.LocalPlayer
local af = ac.WaitWhile
local ag = a.s().Button
local ah = a.c3().Move
local function ai(aj)
local ak = (workspace.Honeycombs:FindFirstChild(`Hive{aj}`) )
if ak and not ak.Owner.Value then
for al = 1, 4 do
if ae:FindFirstChild"Honeycomb"then
return true
end
if ak.Owner.Value then
break
end
while ab.Active and ab.Humanoid.Health == 0 do
task.wait(1)
end
if not ab.Active then
return false
end
table.clear(ab.Context)
local am = ak.Platform.Value
if am and ah(ak.patharrow.Base.Position, `Hive{aj}`) then
local an, ao = ag("Hives", true, ae, am)
if an == "Claim Hive" and ao ~= "Red" then
ag("Hives", nil, ae, am)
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
local ak, al, am = 6, 1, -1
if aj then
ak, al, am = 1, 6, 1
end
while ab.Active and not ae:FindFirstChild"Honeycomb"and ad.Heartbeat:Wait() do
if aj and ai(aj) then
break
end
for an = ak, al, am do
if ae:FindFirstChild"Honeycomb"or ai(an) then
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
end a.c4=function()local ab=a.cache.c4 if not ab then ab={c=aa()}a.cache.c4=ab end return ab.c end end do local function aa()
local ab = a.L().Items
local ac = a.h()
local ad = a.o()
local ae = a.b()
local af = ae.LocalPlayer
local ag = {
ab.Shower,
ab.Bubble,
ab.CrabCoconut,
ab.ComboCoconut,
ab.Coconut,
ab.Lob,
ab.PuffshroomSpore,
}
ac.Add("antiafk", af.Idled:Connect(function()
ae.VirtualUser:ClickButton2(Vector2.new())
end))
ad.Add("items", function()
local ah = os.clock
local ai = task.wait
local aj = math.min
local ak = math.clamp
local al = ab.DupedIdMap
local am = ab.TokensIdMap
local an = ab.Field
local ao = ab.Precise
local ap = ab.PreciseGroup
local aq = ab.PreciseCollected
local ar = ab.Flame
local as = ab.CogSaw
while true do
local at = ah()
local au = 1
for av, aw in ar do
local ax = aw.End - at
if ax <= 0 then
ar[av] = nil
elseif ax <= 1 then
aw.Active = false
au = aj(au, ax)
else
au = aj(au, ax - 1)
end
end
for av, aw in am do
local ax = aw.End - at
if ax <= 0 then
am[av] = nil
aw.Bucket1[av] = nil
local ay = aw.Bucket2
if ay then
ay[av] = nil
end
else
au = aj(au, ax)
end
end
for av, aw in ao do
local ax = aw.End - at
if ax <= 0 then
ao[av] = nil
ap[av] = nil
aq[av] = nil
else
au = aj(au, ax)
end
end
for av, aw in al do
local ax = aw.End - at
if ax <= 0 then
al[av] = nil
aw.Bucket[av] = nil
else
au = aj(au, ax)
end
end
for av, aw in ag do
for ax, ay in aw do
local az = ay.End - at
if az <= 0 then
aw[ax] = nil
else
au = aj(au, az)
end
end
end
for av in as do
local aw = av.End - at
if aw <= 0 then
as[av] = nil
else
au = aj(au, aw)
end
end
for av, aw in an do
local ax = aw.Petal
for ay, az in ax do
local aA = az.End - at
if aA <= 0 then
ax[ay] = nil
else
au = aj(au, aA)
end
end
end
ai(ak(au, 0.05, 1))
end
end)
return nil
end a.c5=function()local ab=a.cache.c5 if not ab then ab={c=aa()}a.cache.c5=ab end return ab.c end end do local function aa()
local ab = a.h()
local ac = a.o()
local ad = a.k()
local ae = ad.State
local af = ad.OnChange
local ag = a.i()
local ah = ag.Context
local ai = a.an()
.GetUrl
local aj = a.cs()
local ak = a.b()
local al = ak.GuiService local am = ak.TeleportService
local an = ak.ExperienceService
local ao = ak.LocalPlayer
local ap = ak.WaitWhile
local aq = 3
local ar = 5
local as = 60
local at = 15
local au = 30
local av = false
local aw = false
local function ax(ay)
for az, aA in ipairs(ay) do
local aB = getgenv()[aA]
if type(aB) == "function" then
return aB
end
end
return nil
end
local ay = ax{
"clear_teleport_queue",
"clearteleportqueue",
"clearqueueonteleport",
}
local az = ax{
"queue_on_teleport",
"queueonteleport",
"queueteleport",
}
local aA = "local ExperienceService = game:GetService(\"ExperienceService\") :: any\
local GuiService = game:GetService(\"GuiService\") :: any\
local source, loader, atlas, retries, place_id, link = ...\
\
local env = getgenv()\
local queue = env.queue_on_teleport or env.queueonteleport or env.queueteleport\
\
while not game:IsLoaded() do\
task.wait(1)\
local ok, code = pcall(function()\
return GuiService:GetErrorCode().Value\
end)\
\
if ok and code >= 512 and code < 768 then\
task.wait(5)\
queue(atlas)\
\
local params = {\
placeId = place_id,\
}\
\
--524 =	PlacelaunchUnauthorized\
if retries > 1 and code ~= 524 then\
params.linkCode = link\
queue(loader:format(source, loader, atlas, retries - 1, place_id, link))\
end\
\
ExperienceService:LaunchExperience(params)\
return\
end\
end\
"
local aB = "const source = %q loadstring(source)(source, %q, %q, %d, %d, %q)"
local function aC(b)
return b:match"[?&]privateServerLinkCode=([%w_%-]+)"
or b:match"[?&]linkCode=([%w_%-]+)"
or b:match"^%s*(%d+)%s*$"
end
local function b()
local c = aC(ae.private_server_link)
if not c then
return false
end
if ae.auto_rejoin_public_fallback then
if ay then
ay()
end
if az then
local d = ai"script.lua"
az(d)
az(aB:format(aA, aB, d, ar, game.PlaceId, c))
end
end
local d, e = pcall(an.LaunchExperience, an, {
placeId = game.PlaceId,
linkCode = c,
})
if d and typeof(e) == "string" then
pcall(function()
am:TeleportToPlaceInstance(game.PlaceId, e, ao)
end)
end
if not d then
local f = ag.Notify
f("Private Server", `Failed to join private server: {e}`, { Type = "error" })
end
return d
end
local function c(d, e)
local f = 5
for g = 1, d do
task.wait(f)
f = math.min(f * 2, as)
if not ae.auto_rejoin then
return
end
am:TeleportCancel()
av = false
local h, i = pcall(e)
if h then
ap(function()
return not av
end, at)
else
warn("Rejoin failed:", i)
end
end
end
local function d()
av = false
local e = game.PlaceId
local f = game.JobId
if ae.auto_rejoin and b() then
ap(function()
return not av
end, au)
end
c(aq, function()
am:TeleportToPlaceInstance(e, f, ao)
end)
if ae.auto_rejoin and ae.auto_rejoin_public_fallback then
c(ar, function()
am:Teleport(e, ao)
end)
end
if ae.auto_rejoin then
aw = true
am:TeleportCancel()
ak.StarterGui:SetCore("DevConsoleVisible", true)
end
end
local function e(f)
if not f or f == "" then
return
end
if aw or ac.Get"rejoin"then
return
end
if
f ~= "DisconnectClientRequest"
and ag.Active
and (
ae.webhook and ae.webhook_disconnect and ae.webhook_url ~= ""
or ae.dashboard and ae.dashboard_key ~= ""
)
then
task.spawn(function()
if ae.webhook and ae.webhook_disconnect and ae.webhook_url ~= "" then
local g = ae.webhook_disconnect_id
local h = if g ~= "" then `<@{g}> {f}` else f
aj.Post(nil, nil, h)
end
end)
end
ag.Active = false
ah.Cancelled = true
if ae.auto_rejoin then
if ay then
ay()
end
if az then
az(ai"script.lua")
end
ac.Add("rejoin", d)
end
end
af("private_server_link", function(f)
if type(f) ~= "string" or f == "" then
return
end
if aC(f) then
return
end
local g = if f:find"share"and f:find"code="
then "Open this link in a browser first and copy the address that has privateServerLinkCode in it"
else "The link needs to have privateServerLinkCode in it"
local h = ag.Notify
h("Private Server", g, { Type = "error" })
end)
af("private_server_join", function()
if ae.private_server_link == "" then
local f = ag.Notify
f("Private Server", "Add a private server link first", { Type = "error" })
return
end
if not aC(ae.private_server_link) then
local f = ag.Notify
f("Private Server", "The link needs to have privateServerLinkCode in it", { Type = "error" })
return
end
b()
end)
ab.Add("teleport_failed", am.TeleportInitFailed:Connect(function(f)
if f == ao then
av = true
end
end))
ab.Add("disconnect", al.ErrorMessageChanged:Connect(e))
return nil
end a.c6=function()local ab=a.cache.c6 if not ab then ab={c=aa()}a.cache.c6=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.L().Items
local ae = a.i()
local af = ae.Context
local ag = a.n()
local ah = ag.EnabledTasks
local ai = a.b()
.LocalPlayer
local aj = a.h()
local ak = a.u().Find
local al = ad.Mob
local am= {}
local an= {
["Coconut Crab (Lvl 12)"] = "CocoCrab",
["King Beetle (Lvl 7)"] = "KingBeetle",
["Stump Snail (Lvl 6)"] = "StumpSnail",
["Tunnel Bear (Lvl 9)"] = "TunnelBear",
}
local ao= {
Stick = ad.StickBug,
Snowbear = ad.Snowbear,
["Windy Bee"] = ad.WindyMob,
["Commando Chick"] = ad.Commando,
}
local function ap(aq)
for ar, as in ao do
if string.find(aq, ar, 1, true) then
return as
end
end
return nil
end
local function aq(ar, as)
ad[ar] = as
if ar == "StumpSnail" then
ah.avoid_snail = if as then true else nil
end
end
local function ar(as)
if not as:IsA"Model"then
return
end
local at = as.Name
if at == "Mondo Chick (Lvl 8)" then
ad.Mondo = as
ah.avoid_mondo = true
if ae.Task1 and ah.mondo then
af.Cancelled = true
elseif ae.Task2 then
af.Cancelled2 = true
end
return
end
local au = an[at]
if au then
local av = as:WaitForChild("Target", 2)
if not av or not av:IsA"ObjectValue"or not as.Parent or not aj.Get"monsters1"then
return
end
if av.Value == ai then
am[as] = au
aq(au, as)
end
return
end
local av = ap(at)
if av then
av[as] = true
return
end
local aw = string.find(at, "Vicious", 1, true) ~= nil
local ax = not aw and string.find(at, "Aphid", 1, true) ~= nil
if aw or ax then
if ax and not ac.aphid then
return
end
local ay = as:WaitForChild("HumanoidRootPart", 2)
if not ay or not ay:IsA"BasePart"or not as.Parent or not aj.Get"monsters1"then
return
end
local az = ak(ay.Position)
if not az then
return
end
if aw then
ad.Vicious = {
Instance = as,
Gifted = string.find(at, "Gifted Vicious", 1, true) ~= nil,
Lvl = tonumber(string.match(at, "%d+")) or 1,
Field = az,
Root = ay,
}
ah.vicious = ac.vicious
ah.avoid_vicious = true
else
ad.Aphid[as] = { Field = az, Root = ay }
ah.avoid_aphid = true
end
else
al[as] = true
local ay = ae.Task1
if ay and ay.Name == "ant_challenge" then
af.Cancelled = true
end
if
ac.avoid_mobs
and (
string.find(at, "Ladybug", 1, true)
or string.find(at, "Rhino", 1, true)
or at == "Spider (Lvl 4)"
or string.find(at, "Mantis", 1, true)
or string.find(at, "Scorpion", 1, true)
or at == "Werewolf (Lvl 7)"
)
then
local az = as:WaitForChild("Target", 2)
if az and az:IsA"ObjectValue"and as.Parent and aj.Get"monsters1"then
local aA = az.Value
if aA and aA.Name == ai.Name then
ag.Cancel("avoid_mobs", true, ae.Task2, "Cancelled2", true)
end
end
end
end
end
local function as(at)
local au = am[at]
local av = ad.Vicious
if au then
am[at] = nil
aq(au, nil)
elseif ad.Mondo == at then
ad.Mondo = nil
ah.avoid_mondo = nil
elseif av and av.Instance == at then
ad.Vicious = nil
ah.avoid_vicious = nil
ah.vicious = nil
elseif ad.Aphid[at] then
ad.Aphid[at] = nil
if not next(ad.Aphid) then
ah.avoid_aphid = nil
end
elseif al[at] then
al[at] = nil
elseif at:IsA"Model"then
local aw = ap(at.Name)
if aw then
aw[at] = nil
end
end
end
local at = workspace.Monsters
aj.Add("monsters1", at.ChildAdded:Connect(ar))
aj.Add("monsters2", at.ChildRemoved:Connect(as))
for au, av in at:GetChildren() do
task.spawn(ar, av)
end
return nil
end a.c7=function()local ab=a.cache.c7 if not ab then ab={c=aa()}a.cache.c7=ab end return ab.c end end do local function aa()
local ab = a.k().State
local ac = a.L().Items
local ad = a.h()
local ae = a.i()
local af = ae.Context
local ag = a.n()
local ah = ag.EnabledTasks
local ai = ag.Cancel
local aj = ag.CancelTask2
local ak = ac.Avoid
local al = ac.Guiding
local am = ac.Fuzzbomb
local an = os.clock
local ao = task.delay
local ap = an() - 10
local function aq(ar)
if not ar:IsA"BasePart"and not ar:IsA"Folder"then
return
end
local as = ar.Name
if as == "WarningDisk" then
if ar.Size.X == 10 then
ak[ar.Position] = 8
if ae.Status == "farm" then
local at = an()
if at - ap > 1 then
ap = at
af.Cancelled2 = true
end
end
end
elseif as == "Guiding Star" then
al[ar] = {}
ai("guiding", ab.guiding, ae.Task1, "Cancelled", true)
elseif as == "DustBunnyInstance" and ab.fuzz_bombs and ar:IsA"BasePart"then
local at = ar:WaitForChild("Plane", 2)
if at and at:IsA"BasePart"and ar.Parent and ad.Get"particles1"then
am[ar] = {
Plane = at,
}
ah.fuzz_bombs = true
aj"fuzz_bombs"
end
end
end
local function ar(as)
if not as:IsA"BasePart"and not as:IsA"Folder"then
return
end
local at = as.Name
if at == "WarningDisk" then
if as.Size.X == 10 then
local au = as.Position
ao(2, function()
ak[au] = nil
end)
end
elseif at == "Guiding Star" then
al[as] = nil
elseif at == "DustBunnyInstance" then
am[as] = nil
end
end
local as = workspace.Particles
ad.Add("particles1", as.ChildAdded:Connect(aq))
ad.Add("particles2", as.ChildRemoved:Connect(ar))
return nil
end a.c8=function()local ab=a.cache.c8 if not ab then ab={c=aa()}a.cache.c8=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.s().Events
local ad = a.L()
local ae = ad.List
local af = ad.Items
local ag = event_handler(ac.ReceiveAlert.OnClientEvent)
local ah
local function ai(aj, ...)
if aj == "The Gummy Bee wants Gumdrops" then
af.GummyBee = os.clock()
task.spawn(function()
local ak = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local al = if ak then ak:FindFirstChild"Platform"else nil
if al and al:IsA"BasePart"then
while (ab.Root.Position - al.Position).Magnitude < 50 do
task.wait(1)
end
end
af.GummyBee = nil
end)
end
return ah(aj, ...)
end
if ag then
ah = hookfunction(ag, newcclosure(ai))
ae[ag] = true
end
return nil
end a.c9=function()local ab=a.cache.c9 if not ab then ab={c=aa()}a.cache.c9=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.L()
local ae = ad.List
local af = ad.Items.KillTime
local ag = a.s().Events
local ah = event_handler(ag.ServerMonsterEvent.OnClientEvent)
local ai
local function aj(ak, ...)
local al = ak.Action
if al == "Kill" then
local am = ak.Spawner
local an = ak.KillTime
if am and an then
af[am] = an
end
elseif al == "Damage" and ac.hide_main then
return
end
return ai(ak, ...)
end
if ah then
ai = hookfunction(ah, newcclosure(aj))
ae[ah] = true
end
return nil
end a.da=function()local ab=a.cache.da if not ab then ab={c=aa()}a.cache.da=ab end return ab.c end end do local function aa()
local ab = a.i()
.Context
local ac = a.L().List
local ad = a.s().CameraTools.DisablePlayerMovement
local ae
local function af()
ab.Cancelled = true
return ae()
end
if ad then
ae = hookfunction(ad, newcclosure(af))
ac[ad] = true
end
return nil
end a.db=function()local ab=a.cache.db if not ab then ab={c=aa()}a.cache.db=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
local ad = a.i()
local ae = a.n()
local af = a.L().Items.Lob
local ag = a.bA()
local ah = a.aZ()
local ai = a.aY()
local aj = ac.ReplicatedStorage
local ak = ag(aj:FindFirstChild"LobPath")
local al = 5
local am = 2
local an, ao = 24, 12
local ap= {}
for aq, ar in ai do
for as, at in ar.Ids or {} do
ap[at] = ar.Name
end
end
local function aq(ar, as, at)
local au = ar:FindFirstChild(as)
local av = if au then (au ).Texture else nil
local aw = if type(av) == "string" then ah.AssetId(av) else nil
if aw and not ap[aw] then
ap[aw] = at
end
end
ap[1442725244] = "Bomb"
pcall(function()
local ar = aj.Collectibles
local as = ar:FindFirstChild"PollenBomb"
if as then
aq(as, "Icon", "Bomb")
aq(as, "IconPlus", "Bomb+")
end
for at, au in ai do
local av = ar:FindFirstChild(au.Name)
if av then
aq(av, "Icon", au.Name)
end
end
end)
local function ar(
as,
at,
au,
av,
aw,
ax
)
local ay= {}
local az = os.clock() - workspace:GetServerTimeNow()
local aA = at
local function aB(aC, b, c)
table.insert(ay, { At = aC + az, X = b, Z = c })
end
for aC = 1, an do
if aA - at > ao then
break
end
local b, c = ak.NextTurn(as, au, av, ax > 0)
if not b then
aB(aA + as.TimeFloor, as.GoalX, as.GoalZ)
break
end
local d, e
if b == "Land" then
local f, g, h =ak.Rebound(as, au)
d, e = g, h
ax -= 1
aB(aA + c, d.X, d.Z)
else
d, e = ak.Reflect(as, c, av, au)
if aw then
aw -= 1
if aw <= 0 then
av = nil
end
end
end
aA += c
as = ak.MakeFrom(d, e, as.Gravity, as.FloorY, as.TopY)
end
return ay
end
local function as(at)
if type(at) ~= "table" then
return false
end
for au, av in { "MinX", "MaxX", "MinZ", "MaxZ" } do
if type(at[av]) ~= "number" then
return false
end
end
return true
end
local function at(au)
return if type(au) == "number" and au >= 1 then math.floor(au) else nil
end
local function au(av)
local aw = if av and av > 0 then av elseif ak then ak.BALL_DIAMETER else 3.85
return aw / 2
end
local function av(aw, ax)
local ay = ax[#ax]
if not ay then
return false
end
aw.Landings = ax
aw.End = ay.At + 0.5
return true
end
local function aw(ax)
local ay, az = ax.Start, ax.Goal
local aA = ax.Icon
if typeof(ay) ~= "Vector3" or typeof(az) ~= "Vector3" or type(aA) ~= "string" then
return nil
end
local aB = workspace:GetServerTimeNow()
local aC = ax.StartTime or aB
local b = ax.IconColor
local c= {
End = 0,
Pos = az,
Name = ah.Name(
ap,
aA,
if ax.Item then true else nil,
if b then b.R else 1,
if b then b.B else 1
),
Radius = au(ax.Size),
Walls = if as(ax.Walls) then ax.Walls else nil,
WallBounces = at(ax.WallBounces),
Bounces = at(ax.GroundBounces) or 0,
Floor = ax.FloorY or ay.Y - 3,
Top = ax.TopY,
Landings = {},
}
if ak then
local d, e = pcall(function()
local d = ak.Make(ay, az, c.Floor, ax.TopY, ax.PeakHeight, ax.FlightTime)
c.Floor, c.Top = d.FloorY, d.TopY
return ar(d, aC, c.Radius, c.Walls, c.WallBounces, c.Bounces)
end)
if d then
return if av(c, e) then c else nil
end
end
local d = os.clock() + aC + (ax.FlightTime or am) - aB
av(c, { { At = d, X = az.X, Z = az.Z } })
return c
end
local function ax(ay, az)
local aA, aB, aC = az.Pos, az.Velocity, az.Gravity
if not ak or not aA or not aB or not aC then
return true
end
local b = az.WallBounces
if type(b) == "number" then
ay.WallBounces = at(b)
if not ay.WallBounces then
ay.Walls = nil
end
end
if type(az.GroundBounces) == "number" then
ay.Bounces = at(az.GroundBounces) or 0
end
local c, d = pcall(function()
local c = ak.MakeFrom(aA, aB, aC, az.FloorY or ay.Floor, az.TopY or ay.Top)
return ar(
c,
az.StartTime or workspace:GetServerTimeNow(),
ay.Radius,
ay.Walls,
ay.WallBounces,
ay.Bounces
)
end)
return not c or av(ay, d)
end
local ay
local az = math.huge
local function aA(aB, aC)
local b = os.clock() + aB
if ay then
if az <= b then
return
end
task.cancel(ay)
end
az = b
ay = task.delay(aB, function()
ay = nil
if af[aC] then
ae.CancelTask2"lobs"
end
end)
end
local function aB(aC)
local b = ad.Root.Position
return ah.Pick(aC, b.X, b.Z, os.clock(), al, ad.Humanoid.WalkSpeed)
end
local function aC(b, c)
local d = aB{ { ID = b, Landings = c.Landings, Priority = 1 } }
if d then
aA(ah.Spare(d.Slack), b)
end
end
return {
REACH = al,
WakeIn = aA,
Pick = aB,
Notice = aC,
Read = aw,
Bounce = ax,
Luck = ah.NewLuck(),
}
end a.dc=function()local ab=a.cache.dc if not ab then ab={c=aa()}a.cache.dc=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.cb()
local ad = a.F().Confirm
local ae, af = 2, 4
local ag = 3
local ah, ai = 3, 20
local aj, ak = 0, 0
local al = 0
local am
local an
local function ao(ap, aq)
local ar, as = ap.X - aq.X, ap.Z - aq.Z
return math.sqrt(ar * ar + as * as)
end
local function ap()
if os.clock() - al < ag or aj == 0 then
return
end
local aq = ab.Console
if aq and aj >= 3 then
local ar = if an then `, the first one fell {math.floor(an + 0.5)} studs from the guide` else ""
aq.Event("Farm", `Star Shower: stood under {ak} of {aj} stars{ar}`)
end
aj, ak, an = 0, 0, nil
end
local function aq(ar, as)
if typeof(ar) ~= "Vector3" or typeof(as) ~= "Vector3" or ao(ar, ab.Root.Position) > ai then
return false
end
am = { Pos = as, Until = os.clock() + ah }
return true
end
local function ar()
local as = am
local at = if as then as.Until - os.clock() else 0
if not as or at <= 0 then
am = nil
return nil, 0
end
return as.Pos, at
end
local function as(at)
if am then
an = ao(am.Pos, at)
am = nil
end
task.delay(math.max(ae - ad.Delay(), 0), function()
local au = ao(at, ab.Root.Position) <= af
aj += 1
ak += if au then 1 else 0
al = os.clock()
ac.Fallen(au)
task.delay(ag + 0.1, ap)
end)
end
return { Guide = aq, Hint = ar, Count = as }
end a.dd=function()local ab=a.cache.dd if not ab then ab={c=aa()}a.cache.dd=ab end return ab.c end end do local function aa()
local ab = a.k().State
local ac = a.s()
local ad = a.Q().Now
local ae = a.b()
.LocalPlayer.CoreStats
local af = a.i()
local ag = a.u().Find
local ah = a.cb()
local ai = a.F().Confirm
local aj = 10
local ak = 11.7
local function al()	return ab.convert_coconut_stand
and ae.Pollen.Value / ae.Capacity.Value * 100 >= ab.convert_coconut_stand_at
end
local function am()
return ab.coconuts or ad.Coconuts == true or al()
end
local function an()
if not ab.combo then
return false
elseif ab.combo_amount >= 100 then
return true
end
local ao, ap = ac.GetBuffInfo"Coconut Combo"
return not (
ao
and ap
and workspace:GetServerTimeNow() - ao < aj
and ap >= ab.combo_amount
)
end
local function ao(ap, aq)
task.delay(math.max(aq - ai.Delay(), 0), function()
if not af.FieldName or ag(ap) ~= af.FieldName then
return
end
local ar, as = ap.X - af.Root.Position.X, ap.Z - af.Root.Position.Z
ah.Nut(ar * ar + as * as <= ak * ak)
end)
end
return { Count = ao, Wanted = am, ComboWanted = an }
end a.de=function()local ab=a.cache.de if not ab then ab={c=aa()}a.cache.de=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k().State
local ae = a.b()
.LocalPlayer
local af = a.i()
local ag = af.Context
local ah = a.u()local ai = ah.FieldNames
local aj = ah.Find
local ak = a.L()
local al = ak.List
local am = ak.Items
local an = a.Z()
local ao = a.F()
local ap = a.dc()
local aq = a.dd()
local ar = a.de().Count
local as = a.Q()
local at = a.aZ().Key
local au = ac.EnabledTasks
local av = ac.CancelTask1
local aw = ac.CancelTask2
local ax = am.Shower
local ay = am.Lob
local az = am.Bubble
local aA = am.CogSaw
local aB = am.Flame
local aC = am.CrabCoconut
local b = am.ComboCoconut
local c = am.Coconut
local d = am.Precise
local e = am.PreciseGroup
local f = am.Field
local g = workspace.ServerTime
local h = os.clock
local i = a.s().Events
local j = event_handler(i.LocalFX.OnClientEvent)
local k
local l = {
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
StickerTokenBeam = true,
SweepArch = true,
WaterRipple = true,
}
local function m(n)
return ad.hide_particles and not ad.hide_particles_bl[n]
end
local function n(o, p)
if o == "FallingStar" or o == "BeesmasLightsFallingStar" then
local q = p
if (q.Target == ae or q.Target == nil) and (ad.showers or as.Now.Showers) then
local r = h()
ax[q.Pos] = {
Start = r,
End = r + 2,
}
au.showers = true
aq.Count(q.Pos)
if ag.Following then
ag.Changed = true
else
aw"showers"
end
end
if m"Showers"then
return
end
elseif o == "StarShowerGuide" then
local q = p
if (ad.showers or as.Now.Showers) and aq.Guide(q.Pos1, q.Pos2) then
au.showers = true
if ag.Following then
ag.Changed = true
else
aw"showers"
end
end
if m"Showers"then
return
end
elseif o == "PluckedPetal" then
local q = p
if (ad.petals or ad.quest_petals) and ai[q.ZoneName] then
local r = f[q.ZoneName]
r.Petal[q.GoalPos] = {
End = h() + q.Duration,
Color = q.Color,
}
au.petals = true
aw"petals"
end
if m"Petals"then
return
end
elseif o == "Lob" then
local q = p
if q.Caught then
if ay[q.Caught] and (p ).By == ae.UserId then
ap.Luck.Caught()
end
ay[q.Caught] = nil
elseif q.Bounce then
local r = ay[q.Bounce]
if r and not ap.Bounce(r, q) then
ay[q.Bounce] = nil
end
elseif (ad.lobs or as.AnyLob()) and q.ID then
local r = ap.Read(q)
local s = r and ad.lobs and (ad )[at(r.Name)] ~= false
if r and (s or as.Lob(r.Name)) then
ay[q.ID] = r
au.lobs = true
ap.Notice(q.ID, r)
end
end
if m"Lobs"then
return
end
elseif o == "Bubble" then
local q = p
local r = q.Action or "Spawn"
if r == "Pop" then
az[q.ID] = nil
elseif r == "TurnGold" then
local s = az[q.ID]
if s then
s.Gold = true
end
elseif
r == "Spawn"
and (
ad.bubbles
or ad.pop_star
or ad.face_bubbles
or ad.face_gbubbles
or as.Now.Bubbles
)
then
az[q.ID] = {
Position = q.Pos,
Gold = q.Gold,
End = h() + (q.Dur or 4),
}
au.bubbles = true
aw"bubbles"
end
if m"Bubbles"then
return
end
elseif o == "CogSawProjectile" then
local q = p
local r = {
Start = q.Pos1,
EndPos = q.Pos2,
End = h() + (q.EndTime - g.Value),
}
aA[r] = true
local s = af.Task1
if af.Status == "farm" and s and s.Name == "rbc" then
ag.Cancelled2 = true
end
elseif o == "FallingCoconut" then
local q = p
local r = q.Radius
if q.Target == ae or q.Combo then
if r == 20 then
aC[q.Pos] = {
Start = h(),
End = h() + q.FallDuration,
}
if af.Status == "farm" then
ag.Cancelled2 = true
end
elseif r == 13 and q.Friendly then
if q.Points and ad.combo then
b[q.Pos] = {
End = h() + q.Dur,
Points = q.Points,
First = q.Combo == 0,
}
ar(q.Pos, q.Dur)
au.combo = true
if ad.combo_field then
au.combo_field = true
av"combo_field"
elseif ag.Following then
ag.Changed = true
else
aw"combo"
end
elseif ad.coconuts or ad.convert_coconut_stand or as.Now.Coconuts then
c[q.Pos] = {
Start = h(),
End = h() + q.Dur,
}
ar(q.Pos, q.Dur)
au.coconuts = true
if ag.Following then
ag.Changed = true
else
aw"coconuts"
end
end
end
end
if r ~= 20 and m(q.Combo and "Combo Coconuts" or "Coconuts") then
return
end
elseif o == "PrecisionPopUp" then
local q = p
if q.Player ~= ae or m"Precise Targets"then
return
end
elseif o == "LocalTargetPracticeBeam" then
local q = p
local r = q.Action
if r == "Make" then
if
q.Player == ae
and (
ad.precise
or ad.precise_mark
or ad.convert_precise_stand
or ad.xflame
or ad.rbc_precise
)
then
local s = q.Pos
local t = aj(s)
if t then
local u = q.ID
e[u] = q.FEID
ao.Made(q.FEID)
d[u] = {
Field = t,
Position = s,
End = h() + ao.Usable,
Mark = q.Mark,
}
au.precise = true
au.precise_avoid = true
au.precise_maintain = true
if ag.Following then
ag.Changed = true
else
aw"precise_avoid"
end
end
end
if q.Player ~= ae or m"Precise Targets"then
return
end
elseif r == "Touch" then
local s = d[q.ID]
if s then
if not s.Touched then
ao.Confirm.Touched(q.ID, h())
end
s.Touched = true
end
if m"Precise Targets"then
return
end
elseif r == "TurnPurple" and m"Precise Targets"then
return
end
elseif o == "LocalFlames" then
local q = p
if
q.PID == ae.UserId
and (ad.flames or ad.scorching or ad.face_fires or as.Now.Flames)
then
local r = q.P
local s = aB[r]
local t = h() + math.min(q.T, 12)
if not s then
aB[r] = {
Active = true,
Position = r,
Dark = q.D,
End = t,
}
au.flames = true
if ad.scorching then
aw"xflame"
end
aw"flames"
else
s.Active = true
s.Dark = q.D
s.End = t
end
end
if m"Flames"then
return
end
elseif
o == "PuffshroomSporeThrow"
and (ad.puffs_enabled or ad.quest_enabled and ad.quest_puffs)
then
local q = p
local r, s = q.Start, q.End
for t, u in am.Puffshroom do
if u.Pos.X ~= r.X or u.Pos.Z ~= r.Z then
continue
end
local v = aj(s)
if v and an.IsAllowed(u) and an.IsFieldAllowed(v) then
local w = math.pow((s - r).Magnitude, 0.7) / 6 + 0.2
am.PuffshroomSpore[s] = {
End = h() + w,
Field = v,
}
au.puffshrooms = true
av"puffshrooms"
end
break
end
elseif o == "MythicMeteor" then
elseif o == "Triangulate" then
if m"Triangulate"then
return
end
elseif o == "StarSaw" then
if m"Star Saw"then
return
end
elseif l[o] and ad.hide_particles then
return
end
return k(o, p)
end
if j then
k = hookfunction(j, newcclosure(n))
al[j] = true
end
return nil
end a.df=function()local ab=a.cache.df if not ab then ab={c=aa()}a.cache.df=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.u().Find
local ae = a.ad()
local af = a.ac()
local ag = a.aO()
local ah = a.i()
local ai = ah.Context
local aj = a.n()
local ak = a.bs()
local al = a.L()
local am = al.List
local an = al.Items
local ao = an.Field
local ap = an.TokensIdMap
local aq = an.TaskPrioTokens
local ar = a.Q().Now
local as= {}
for at, au in { af, ag.Ability, ag.Loot, ag.Treats } do
for av, aw in au do
as[`rbxassetid://{aw.Icon}`] = aw.Name
as[`http://www.roblox.com/asset/?id={aw.Icon}`] = aw.Name
end
end
local at= {}
for au, av in ae do
at[av] = true
end
local au= {}
for av, aw in a.b()
.ReplicatedStorage.EggTypes:GetChildren() do
if aw:IsA"Decal"then
au[aw.Texture] = true
end
end
local av= {
["rbxassetid://1629649299"] = "Focus",
["rbxassetid://1472256444"] = "Baby Love",
["rbxassetid://4097473201"] = "Dark Heat",
["http://www.roblox.com/asset/?id=253828517"] = "Melody",
["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
["rbxassetid://8173559749"] = "Precision",
["rbxassetid://1442859163"] = "Red Boost",
["rbxassetid://1442863423"] = "Blue Boost",
}
local aw = "rbxassetid://1472135114"
local ax = "rbxassetid://2028574353"
local ay = "rbxassetid://1629547638"
local az = a.s().Events
local aA = event_handler(az.CollectibleEvent.OnClientEvent)
local aB
local function aC(b, c)
if b == "Spawn" then
local d = c
local e, f, g, h = d.Dur, d.Pos, d.ID, d.Icon
local i = d.Rainbow
if not e or not f or not g or not h then
return aB(b, d)
end
local j = ad(f) or "None"
local k = ao[j]
if k then
local l= k.Token
local m
local n= f
if h == aw or h == ax then
l = k.TreatToken
elseif h == ay then
l = k.TokenLink
elseif i then
l = k.PriorityToken
m = k.Sticker
elseif at[h] then
l = k.PriorityToken
else
local o = av[h]
local p = as[h]
if p and (ac.priority_tokens[p] or aq[p]) then
l = k.PriorityToken
elseif o then
l = k.BuffToken
n = { Pos = f, Name = o }
end
if au[h] then
m = k.ItemToken
end
end
l[g] = n
if m then
m[g] = f
end
ap[g] = {
End = os.clock() + e,
Bucket1 = l,
Bucket2 = m,
Name = as[h]
or av[h]
or (if at[h] then "Bear Morph" else nil),
}
local o = ah.Task2
if
o
and o.Name == "flower"
and j == ah.FieldName
and (l ~= k.TreatToken or ac.honey_tokens or ar.Honey)
and not ac.balloons
and not ac.marks
and ak(f, ai.Origin, ai.Range)
then
aj.CancelTask2"token"
end
end
if not ac.hide_tokens or ac.hide_honey_tokens and h ~= aw then
return aB(b, d)
end
elseif b == "Collect" then
local d = c
local e = d.ID
local f = ap[e]
if f then
ap[e] = nil
f.Bucket1[e] = nil
local g = f.Bucket2
if g then
g[e] = nil
end
end
end
if b ~= "Spawn" then
return aB(b, c)
end
end
if aA then
aB = hookfunction(aA, newcclosure(aC))
am[aA] = true
end
return nil
end a.dg=function()local ab=a.cache.dg if not ab then ab={c=aa()}a.cache.dg=ab end return ab.c end end do local function aa()
local ab = a.f()
.Load
ab("listeners/expire_items", function()
return a.c5()
end)
ab("listeners/events/disconnect", function()
return a.c6()
end)
ab("listeners/events/monsters", function()
return a.c7()
end)
ab("listeners/events/particles", function()
return a.c8()
end)
ab("listeners/events/clouds", function()
local ac = a.P()
ac()
return nil
end)
ab("listeners/events/passives", function()
local ac = a.S()
ac()
return nil
end)
ab("listeners/hooks/alerts", function()
return a.c9()
end)
ab("listeners/hooks/monsters", function()
return a.da()
end)
ab("listeners/hooks/movement", function()
return a.db()
end)
ab("listeners/hooks/particles", function()
return a.df()
end)
ab("listeners/hooks/tokens", function()
return a.dg()
end)
ab("listeners/hooks/marks", function()
local ac = a.af()
ac()
return nil
end)
ab("listeners/hooks/duped", function()
local ac = a.ae()
ac()
return nil
end)
ab("integrations/websocket", function()
local ac = a.ao()
.Connect
ac()
return nil
end)
return nil
end a.dh=function()local ab=a.cache.dh if not ab then ab={c=aa()}a.cache.dh=ab end return ab.c end end do local function aa()local ab = a.b()
.LocalPlayer
local ac = a.o()
local ad = a.k()local ae = ad.GetUpdateEvent
local af = ad.OnChange
local ag = a.ci()local ah = ag.State
local ai = a.bw()
local aj = ai.FormatNum
local ak = ai.FormatTime
local al = ae"uptime"
local am = ae"server_uptime"
local an = ae"total_honey"
local ao = ae"session_honey"
local ap = ae"honey_per_hour"
local aq = ae"honey_last_hour"
if
not al
or not am
or not an
or not ao
or not ap
or not aq
then
return nil
end
local ar = ab.CoreStats.Honey
local as = workspace.ServerTime
local at = 3600
local au= {}
local av= {}
local aw = 1
local ax = 0
local ay = 0
local az = ar.Value
ag.Reset()
ac.Add("home", function()
while true do
local aA = os.clock()
local aB = aA - ah.Start
local aC = ar.Value
local b = aC - az
az = aC
if b > 0 then
ax += 1
au[ax] = aA
av[ax] = b
ay += b
ah.Honey += b
end
local c = aA - at
while aw <= ax and au[aw] <= c do
ay -= av[aw]
au[aw] = nil
av[aw] = nil
aw += 1
end
if aw > ax then
aw = 1
ax = 0
ay = 0
end
local d = ah.Honey
al(`Uptime: {ak(aB)}`)
am(`Server Uptime: {ak(as.Value)}`)
an(`Total Honey: {aj(aC)}`)
ao(`Session Honey: {aj(d)}`)
ap(`Honey Per Hour: {aj(d / math.max(aB, 1) * 3600)}`)
aq(`Honey Last Hour: {aj(math.max(0, ay))}`)
task.wait(1)
end
end)
af("reset_stats", function()
ag.Reset()
ay = 0
az = ar.Value
table.clear(au)
table.clear(av)
aw = 1
ax = 0
end)
return nil
end a.di=function()local ab=a.cache.di if not ab then ab={c=aa()}a.cache.di=ab end return ab.c end end do local function aa()a.g()
local ac = a.o()
local ad = a.n()
local ae = a.k()
local af = ae.State
local ag = a.i()
local ah = ag.Context
local ai = a.s()
local aj = ai.SecureCall
local ak = ai.LocalCollect
local al = a.b()
.ReplicatedStorage.ClickManager
local function am(an)
ah.Cancelled = true
ah.Cancelled2 = true
if not an and ag.Humanoid then
ag.Humanoid:Move(Vector3.zero, false)
end
if type(an) == "boolean" then
ad.Cancel("sprinklers", an, ag.Task2, "Cancelled2", true)
end
if not an then
ac.Cancel"autodig"		return
end
if not ac.Get"autodig"then
ac.Add("autodig", function()
while true do
if ag.StopDig then
task.wait(0.1)
continue
end
aj(ak.Run, al)
local ao = aj(ak.GetCollectorCooldown, al)
task.wait(ao)
end
end)
end
end
ae.OnChange("autofarm", am)
am(af.autofarm)
return nil
end a.dj=function()local ab=a.cache.dj if not ab then ab={c=aa()}a.cache.dj=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k().GetUpdateEvent
local ad = a.s().GetMobCooldown
local ae = a.bw()
.FormatTime
local af = {
{ Name = "Commando Chick", Spawner = "Commando Chick", Update = ac"boss_timer_commando"},
{ Name = "Coconut Crab", Spawner = "CoconutCrab", Update = ac"boss_timer_crab"},
{ Name = "Tunnel Bear", Spawner = "TunnelBear", Update = ac"boss_timer_tunnel"},
{ Name = "King Beetle", Spawner = "King Beetle Cave", Update = ac"boss_timer_kb"},
{ Name = "Stump Snail", Spawner = "StumpSnail", Update = ac"boss_timer_snail"},
}
local function ag(ah)	if not ah then
return "?"
end
return if ah > 0 then ae(ah) else "✅"
end
ab.Add("boss_timers", function()
while true do
for ah, ai in af do
local aj = ai.Update
if aj then
aj(`{ai.Name}: {ag(ad(ai.Spawner))}`)
end
end
task.wait(1)
end
end)
return nil
end a.dk=function()local ab=a.cache.dk if not ab then ab={c=aa()}a.cache.dk=ab end return ab.c end end do local function aa()
local ab= {
Comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
Motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
Satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
Refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
Invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
}
return ab
end a.dl=function()local ab=a.cache.dl if not ab then ab={c=aa()}a.cache.dl=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.dl()
local ae = a.b()
local af = ae.LocalPlayer
local ag = ae.HttpService
local ah = a.s()
local ai = ah.PlanterTypes
local aj = a.u()
local ak = aj.FieldNames
local al = aj.FieldColors
local am= {
LastFields = {},
QuestFields = {},
}
local an= {}
local ao = `atlas/_planters_{af.UserId}.json`
if isfile(ao) then
local ap, aq = pcall(function()
return ag:JSONDecode(readfile(ao))
end)
if ap and type(aq) == "table" then
local ar = aq.Cycle
local as = aq.CycleStarted
local at = aq.LastFields
if type(ar) == "number" and type(as) == "number" then
am.Cycle = ar
am.CycleStarted = as
end
if type(at) == "table" then
for au, av in at do
if type(au) == "string" and type(av) == "string" then
am.LastFields[au] = av
end
end
end
if type(aq.QuestFields) == "table" then
for au, av in aq.QuestFields do
if type(au) == "string" and type(av) == "string" then
am.QuestFields[au] = av
end
end
end
end
end
local function ap()
local aq, ar = pcall(function()
writefile(ao, ag:JSONEncode(am))
end)
if not aq then
local as = ac.Notify
as("Failed to save planters", tostring(ar), { Type = "error" })
end
end
local function aq(ar)
for as, at in ad do
if table.find(at, ar) then
return as
end
end
return nil
end
local function ar(as)
local at = ah.GetBuffTile(`{as} Nectar`)
if not at then
return 0
end
local au = at.TimerDur - (workspace:GetServerTimeNow() - at.TimerStart)
return math.max(au, 0) / 3600
end
local function as(at, au)
local av = at.GrowthMultipliers
local aw = av.Zones[au]
if aw then
return aw
end
local ax = al[au]
local ay = if ax then av.Colors[ax] else nil
return ay or 1
end
local function at(au)
local av = ah.Cache().Eggs
local aw= {}
for ax, ay in ai do
if au[ay.DisplayName] and (av[`{ax}Planter` ] or 0) > 0 then
aw[ax] = ay
end
end
for ax, ay in ah.GetPlanters() do
aw[ay.Type] = nil
end
return aw
end
local function au(av)
if os.clock() < (an[av] or 0) then
return false
end
for aw, ax in ah.GetPlanters() do
if aj.Find(ax.Pos) == av then
return false
end
end
return true
end
local function av(
aw,
ax,
ay
)
local az, aA
local aB, aC = 0, false
for b, c in ax do
if not ak[c] or not au(c) then
continue
end
for d, e in aw do
local f = as(e, c)
if ay then
f *= e.NectarMultipliers[ay] or 1
end
if f > aB or f == aB and e.Reusable and not aC then
az = d
aA = c
aB = f
aC = e.Reusable
end
end
end
return az, aA
end
local function aw(ax, ay)
return av(at{ [ax] = true }, { ay })
end
return {
State = am,
SaveState = ap,
GetNectar = aq,
GetNectarHours = ar,
RetryAt = an,
GetAvailable = at,
FindBest = av,
FindSpecific = aw,
}
end a.dm=function()local ab=a.cache.dm if not ab then ab={c=aa()}a.cache.dm=ab end return ab.c end end do local function aa()
local ab = 600
local ac = 120
local ad = 120
local function ae()
return { Phase = "Home", Since = 0, Trips = 0 }
end
local function af(ag, ah, ai)
ag.Phase = ah
ag.Since = ai
if ah == "Trip" then
ag.Trips += 1
end
end
local function ag(ah, ai)
af(ah, "Trip", ai)
end
local function ah(
ai,
aj,
ak,
al,
am,
an
)
if ai.Since == 0 then
ai.Since = aj
end
if ak <= 0 then
ai.Phase = "Trip"
return true, nil
end
local ao = aj - ai.Since
if ai.Phase == "Trip" then
if ao >= ab then
af(ai, "Quests", aj)
return false, nil
end
return true, nil
elseif ai.Phase == "Quests" then
if ao >= al then
af(ai, "Home", aj)
return false, "Home"
end
return false, nil
end
local ap = if am then math.min(ac, ak) else ak
if ao >= ap + (if an then ad else 0) then
af(ai, "Trip", aj)
return true, "Trip"
end
return false, nil
end
local function ai(aj, ak, al)
if al <= 0 or aj.Phase ~= "Trip" then
return false
end
af(aj, "Quests", ak)
return true
end
local function aj(ak, al, am)
if am <= 0 or ak.Phase ~= "Quests" then
return false
end
af(ak, "Home", al)
return true
end
local function ak(al, am, an)
return if al.Phase == "Home" and an > 0 then math.max(an - (am - al.Since), 0) else nil
end
return { New = ae, Go = ag, Look = ah, Passed = ai, Home = aj, Left = ak }
end a.dn=function()local ab=a.cache.dn if not ab then ab={c=aa()}a.cache.dn=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k().State
local ad = a.L().Items
local ae = a.T()
.GetBuffInfo
local af = 200
local ag = 26
return function()	local ah = ab.FarmingField
if not ah or (ab.Root.Position - ah.Position).Magnitude > af then
return false
end
return ac.scorching
and (ad.Scorching ~= nil and ad.Scorching >= ag or ae"Scorching Star Aura"~= nil)
or ac.pop_star and ae"Pop Star Aura"~= nil
or ac.gummy_star and ae"Gummy Star Aura"~= nil
end
end a.dp=function()local ab=a.cache.dp if not ab then ab={c=aa()}a.cache.dp=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k().State
local ad = a.dn()
local ae = a.dp()
local af = a.bw()
.FormatTime
local ag = ad.New()
local ah
local function ai()
return ac.errands_stay * 60
end
local function aj(ak)
local al = ab.Console
if al then
al.Event("Farm", ak)
end
end
local function ak(al)
local am = ah
ah = nil
local an = if am then `The trip took {af(al - am)}. ` else ""
aj(`{an}Staying in {ac.field} for {ac.errands_stay} minutes`)
end
local function al(am)
local an = os.clock()
local ao, ap = ad.Look(ag, an, ai(), ac.errands_quests * 60, am, ae())
if ap == "Trip" then
ah = an
aj(if am then "A field booster is ready, time for a trip" else "Time for a trip: toys, mobs, quests")
elseif ap == "Home" then
ak(an)
end
return ao
end
local function am()
ad.Passed(ag, os.clock(), ai())
end
local function an()
return if ai() <= 0 then 0 elseif ag.Phase == "Trip" then ag.Trips else nil
end
local function ao()
return ag.Phase == "Quests" or ai() <= 0
end
local function ap()
local aq = os.clock()
if ad.Home(ag, aq, ai()) then
ak(aq)
end
end
local function aq()
ad.Go(ag, os.clock())
ah = os.clock()
end
local function ar()
if ai() <= 0 then
return "Errands are done as soon as they are ready"
end
local as = ad.Left(ag, os.clock(), ai())
return if as
then `Next trip in {af(as)}`
elseif ag.Phase == "Quests" then "Doing quests in other fields"
else "On a trip"
end
return {
Allowed = al,
Passed = am,
Trip = an,
QuestFields = ao,
Home = ap,
Go = aq,
Describe = ar,
}
end a.dq=function()local ab=a.cache.dq if not ab then ab={c=aa()}a.cache.dq=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.i()
local ae = ad.Context
local af = a.n()
local ag = af.EnabledTasks
local ah = af.Queue
local ai = af.Fallback
local aj = a.o()
local ak = a.s().IsPlayerFrozen
local al = a.b()
.RunService
local am = a.h()
local an = a.f()
local ao = a.dq()
local ap = "field_winds"
local aq = a.d()
.NewBreaker()
local ar= { menus = true, set_field = true, move_to_field = true }
local function as(at)	for au, av in at do
if ae[av] then
return true
end
end
return false
end
local function at()	return ad.Active and ac.autofarm and ad.Humanoid.Health > 0
end
local function au(av, aw)
ae.Cancelled = nil
ae.Cancelled2 = nil
ae.Arriving = nil
ae.Collected = nil
if aw then
ad.Task2 = av
local ax = af.Priorities.move_to_field
if ax and av.Priority > ax then
ad.Status = "farm"
end
else
ad.Task1 = av
ad.Task2 = nil
end
local ax = getthreadidentity()
local ay, az = xpcall(av.FN, function(ay)
return debug.traceback(tostring(ay), 2)
end, ae)
setthreadidentity(ax)
ad.Status = nil
if aw then
ad.Task2 = nil
ae.Priority = nil
end
if ay then
return az
end
local aA = tostring(az)
local aB = ad.Notify
if an.Record(`task {av.Name}`, aA) and aB then
aB(`Task Error: {av.Name}`, aA, { Type = "error", Persistent = true })
end
local aC = if ar[av.Name] then nil else aq.Fail(av.Name, os.clock())
local b = ad.Console
if aC and b then
b.Warn(`"{av.Name}" keeps failing, pausing it for {aC // 60} minutes. Settings > Copy Errors`)
b.Error(`{av.Name}: {an.Short(aA)}`)
end
return nil
end
local function av()
for aw, ax in ai do
if not at() or ae.Cancelled then
return false
end
if
ag[ax.Name]
and not aq.Paused(ax.Name, os.clock())
and not (ax.SkipConditions and as(ax.SkipConditions))
then
local ay = au(ax, true)
if not ay then
return false
elseif ay == "again" or ae.Collected then
return true
end
end
end
return true
end
local function aw(ax)
table.clear(ae)
if ax then
for ay, az in ax do
ae[ay] = az
end
end
return av()
end
local ax = 0
local function ay()
am.Add(
"task_frames",
al.Heartbeat:Connect(function()
ax += 1
end)
)
aj.Add("farm", function()
local az = -1
while true do
if ax == az then
al.Heartbeat:Wait()
end
az = ax
if ad.Humanoid.Health == 0 then
task.wait(1)
continue
end
if at() then
table.clear(ae)
for aA, aB in ah do
if not at() then
break
end
if aB.Name == ap and not ae.Passive then
ao.Passed()
end
if
ag[aB.Name]
and not aq.Paused(aB.Name, os.clock())
and (aB.Name == "menus" or aB.Name == "rbc" or not ak())
and not (aB.SkipConditions and as(aB.SkipConditions))
then
local aC = au(aB, false)
if aC == "farm" then av() end
ad.Task1 = nil
if not aC or aC == "farm" or ae.Cancelled then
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
Farm = aw,
Start = ay,
}
end a.dr=function()local ab=a.cache.dr if not ab then ab={c=aa()}a.cache.dr=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
.Context
local ad = a.L().Items
local ae = a.b()
.RunService.Heartbeat
local af = a.u()
local ag = a.bs()
local ah = a.dr().Farm
local ai= {
NoFarm = true,
LootOnly = true,
LootTreats = true,
IgnorePrioBuff = true,
SkipFlower = true,
SkipMask = true,
SkipMats = true,
SkipConvert = true,
SkipStatus = true,
SkipAvoidMobs = true,
}
local aj = table.clone(ai)
aj.NoField = true
aj.IgnorePrio = true
aj.IgnoreTokenLink = true
aj.IgnoreHeight = true
local ak = 60
aj.Range = ak
local function al(am)	for an, ao in ad.Field do
for ap, aq in { ao.Sticker, ao.ItemToken } do
for ar, as in aq do
if ag(as, am, ak) then
return true
end
end
end
end
return false
end
return function(am, an, ao, ap)
af.Set(am)
local aq = ad.Field[am]
local ar = if ap then aj else ai
aj.Origin = if ap then ap[1] else nil
local as = os.clock()
local at = as + (ao or math.huge)
local au = as + an
while not ac.Cancelled and os.clock() < at do
local av = false
if ap then
for aw, ax in ap do
if al(ax) then
aj.Origin = ax
av = true
break
end
end
else
av = next(aq.Sticker) ~= nil or next(aq.ItemToken) ~= nil
end
if av then
au = os.clock() + 2
elseif os.clock() >= au then
break
end
ah(ar)
ae:Wait()
end
end
end a.ds=function()local ab=a.cache.ds if not ab then ab={c=aa()}a.cache.ds=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().Values
local ad = a.i()
local ae = ad.Context
local af = a.dm()
local ag = af.State
local ah = af.RetryAt
local ai = a.b()
.WaitWhile
local aj = a.s()local ak = aj.PlanterTypes
local al = a.u()
local am = a.c3().Move
local an = a.ds()
local ao= {
Ticket = true,
Sticker = true,
Festive = true,
}
local function ap(aq)
local ar = ak[aq.Type]
return if ar then ar.DisplayName else aq.Type
end
local function aq(ar)
return {
AtPercentage = ac[ar .. "harvest_at_percentage"] == true,
Percentage = ac[ar .. "harvest_at"] ,
AfterTime = ac[ar .. "harvest_after_time"] == true,
Hours = ac[ar .. "time_to_harvest"] ,
IgnoreSmoking = ac[ar .. "ignore_smoking"] == true,
}
end
local function ar(as)
return as.Puffshroom or as.BulbPart.PuffshroomSpores.Enabled
end
local function as(at, au)
local av = at.GrowthPercent
if av >= 1 then
return true
end
if au.AtPercentage and av * 100 >= au.Percentage then
return true
end
if au.AfterTime then
local aw = ak[at.Type]
if aw then
local ax = av * aw.MaxGrowth / 3600
return ax >= au.Hours
end
end
return false
end
local function at(au, av)
if av.IgnoreSmoking and ar(au) then
return false
end
if ao[au.Type] then
return au.GrowthPercent >= 1
end
return true
end
local function au(av)
if ae.Cancelled or os.clock() < (ah[av.ActorID] or 0) then
return false
end
local aw = ap(av)
local ax = al.Find(av.Pos)
if not ax then
local ay = ad.Console
ay.Warn("Failed to find field for", aw)
ah[av.ActorID] = os.clock() + 60
return false
end
local ay = ad.Console
ay.Status(nil, "Harvesting", aw, "in", ax)
if not am(av.Pos, aw) then
if not ae.Cancelled then
ah[av.ActorID] = os.clock() + 60
ay.Warn("Failed to reach", aw, "in", ax)
end
return false
end
if av.Active then
av.Collected = true
aj.Event.PlanterModelCollect(av.ActorID)
ai(function()
return not ae.Cancelled and av.Active == true
end, 10)
end
if av.Active then
if not ae.Cancelled then
ah[av.ActorID] = os.clock() + 60
ay.Warn("Failed to harvest", aw, "in", ax)
end
av.Collected = nil
return false
end
ag.LastFields[aw] = ax
ag.QuestFields[av.Type] = nil
local az = af.GetNectar(ax)
if az then
ag.LastFields[az] = ax
end
af.SaveState()
an(ax, 8)
return true
end
return {
GetName = ap,
GetConfig = aq,
IsSmoking = ar,
IsGrown = as,
FullyGrownOnly = ao,
CanHarvest = at,
Harvest = au,
}
end a.dt=function()local ab=a.cache.dt if not ab then ab={c=aa()}a.cache.dt=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
.WaitWhile
local ad = a.c3().Move
local ae = a.i()
local af = ae.Context
local ag = a.s()local ah = ag.PlanterTypes
local ai = a.dm().RetryAt
local aj = a.u()
local function ak()
return not af.Cancelled and #ag.GetPlanters() < 3 and os.clock() >= (ai.Plant or 0)
end
local function al(am)
for an, ao in ag.GetPlanters() do
if ao.Type == am then
return true
end
end
return false
end
local function am(an, ao, ap)
local aq = (workspace.FlowerZones:FindFirstChild(ao) )
local ar = aq.Position
if ao == "Coconut Field" then
ar += Vector3.new(0, 0, -10)
end
local as = ae.Console
local at = ah[an].DisplayName
as.Status(nil, "Planting", at, "in", ao, if ap then `({ap})` else "")
ad(ar, ao)
if not af.Cancelled and aj.Find(ae.Root.Position) == ao then
ag.Event.PlayerActivesCommand{
Name = at,
}
ac(function()
return not af.Cancelled and not al(an)
end, 10)
end
if al(an) then
return true
elseif not af.Cancelled then
ai.Plant = os.clock() + 60
ai[ao] = os.clock() + 300
as.Warn("Failed to plant", at, "in", ao)
end
return false
end
return {
CanPlant = ak,
Plant = am,
}
end a.du=function()local ab=a.cache.du if not ab then ab={c=aa()}a.cache.du=ab end return ab.c end end do local function aa()a.g()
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
end a.dv=function()local ab=a.cache.dv if not ab then ab={c=aa()}a.cache.dv=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.u()
local ae = a.s()
local af = ae.PlanterTypes
local ag = ae.GetPlanters
local ah = a.dm()
local ai = ah.State.QuestFields
local aj = a.dt()
local ak = a.du()
local al = a.dv()
local am = a.dl()
local function an(ao, ap)
local aq = ad.Find(ao.Pos)
if ap.Type == "Planter Items" then
local ar = if ap.Item then al[ap.Item] else nil
if ar then
for as, at in ar do
if
(not at.Planter or at.Planter == ao.Type)
and (not at.Fields or aq and table.find(at.Fields, aq))
then
return true
end
end
end
elseif ap.Type == "Planter Tokens" then
local ar = ap.Planter
local as = af[ao.Type]
local at = not ap.Field or ap.Field == aq
local au = not ar or ar == "Planter" or as ~= nil and as.DisplayName == ar
return at and au
elseif ap.Type == "Planter Nectar" then
return aq ~= nil and ah.GetNectar(aq) == ap.NectarType
end
return false
end
local function ao(ap)
return ap.GrowthPercent >= 1
and not (ac.quest_planters_ignore_smoking and aj.IsSmoking(ap))
end
local function ap(aq, ar)
return an(aq, ar)
or ar.Type == "Planter Tokens" and ao(aq)
end
local function aq(ar, as)
for at, au in as do
if ap(ar, au) then
return true
end
end
return false
end
local function ar(as)
for at, au in as do
for av, aw in ag() do
if ao(aw) and ap(aw, au) and aj.Harvest(aw) then
return true
end
end
end
for at, au in ag() do
local av = ai[au.Type]
if av and av == ad.Find(au.Pos) and ao(au) and aj.Harvest(au) then
return true
end
end
return false
end
local function as(at, au)
local av = al[at]
if not av then
return nil, nil
end
for aw, ax in av do
local ay = ax.Planter
local az = ax.Fields or ad.AllFields
local aA = if ay then { [ay] = au[ay] } else au
local aB, aC = ah.FindBest(aA, az)
if aB then
return aB, aC
end
end
return nil, nil
end
local function at(
au,
av
)
local aw, ax = au.NectarType, au.Progress
local ay = if aw then am[aw] else nil
if not aw or not ax or not ay then
return nil, nil
end
local az = ax[3] - ax[2]
for aA, aB in ag() do
local aC = af[aB.Type]
if aC and an(aB, au) then
local b = aC.NectarMultipliers[aw] or 1
az -= aC.MaxGrowth * b
end
end
if az <= 0 then
return nil, nil
end
return ah.FindBest(av, ay, aw)
end
local function au(
av,
aw
)
local ax, ay
local az
if av.Type == "Planter Items" and av.Item then
az = av.Item
ax, ay = as(av.Item, ah.GetAvailable(aw))
elseif av.Type == "Planter Tokens" then
local aA = aw
local aB = av.Planter
if aB and aB ~= "Planter" then
aA = { [aB ] = aw[aB] }
end
local aC = ah.GetAvailable(aA)
local b = if av.Field then { av.Field } else ad.AllFields
az = "Tokens"
ax, ay = ah.FindBest(aC, b)
elseif av.Type == "Planter Nectar" and av.NectarType then
az = av.NectarType
ax, ay = at(av, ah.GetAvailable(aw))
end
return ax, ay, az
end
local function av(aw)
for ax, ay in aw do
for az = 1, if ay.Type == "Planter Nectar" then 3 else 1 do
if not ak.CanPlant() then
return true
end
local aA, aB, aC = au(ay, ac.quest_allowed_planters)
if not aA or not aB then
break
end
if not ak.Plant(aA, aB, `{ay.Title}: {aC}`) then
return false
end
ai[aA] = aB
ah.SaveState()
end
end
return true
end
return {
IsForQuests = aq,
Harvest = ar,
Plant = av,
}
end a.dw=function()local ab=a.cache.dw if not ab then ab={c=aa()}a.cache.dw=ab end return ab.c end end do local function aa()a.g()
local ac = a.bw()
.FormatTime
local ad = a.k()local ae = ad.State
local af = ad.Values
local ag = a.s().PlanterTypes
local ah = a.u()
local ai = a.dm().State
local aj = a.dt()
local ak = a.X()
local al = a.dw()
local function am(an)
local ao = ae.planters_method
if ao == "Nectar" then
return aj.GetConfig"planters_nectar_"
elseif ao == "Manual" then
local ap = aj.GetName(an)
for aq = 1, 3 do
local ar = `planters_manual_planter{aq}_`
if af[ar .. "harvest"] and af[ar .. "planter"] == ap then
return aj.GetConfig(ar)
end
end
end
return nil
end
local function an(ao)
if not ae.planters_enabled then
return nil
end
if
ae.quest_enabled
and ae.quest_planters
and al.IsForQuests(ao, ak.State.Planters)
then
return nil
end
if ae.planters_method == "Cycles" then
local ap, aq = ai.Cycle, ai.CycleStarted
if not ap or not aq then
return nil
end
local ar = aj.GetConfig(`planters_cycles_cycle{ap}_`)
if not ar.AfterTime or ar.IgnoreSmoking and aj.IsSmoking(ao) then
return nil
end
return math.max(ar.Hours * 3600 - (os.time() - aq), 0)
end
local ap = am(ao)
local aq = ag[ao.Type]
if not ap or not ap.AfterTime or not aq then
return nil
end
if ap.IgnoreSmoking and aj.IsSmoking(ao) then
return nil
end
if aj.CanHarvest(ao, ap) and aj.IsGrown(ao, ap) then
return nil
end
local ar = aj.FullyGrownOnly[ao.Type] == true
local as = if ar then aq.MaxGrowth else math.min(ap.Hours * 3600, aq.MaxGrowth)
if ap.AtPercentage and not ar then
as = math.min(as, aq.MaxGrowth * ap.Percentage / 100)
end
return math.max(as - ao.GrowthPercent * aq.MaxGrowth, 0)
end
local function ao(ap)
local aq = an(ap)
if aq then
return `{ac(aq)} left`
end
local ar = math.floor(ap.GrowthPercent * 1000) / 10
return `{string.format("%.1f", ar)}%`
end
local function ap(aq)
local ar = aj.GetName(aq)
local as = ah.Find(aq.Pos) or "Unknown Field"
return `{ar}: {ao(aq)} ({as})`
end
return {
GetTimer = ao,
GetText = ap,
}
end a.dx=function()local ab=a.cache.dx if not ab then ab={c=aa()}a.cache.dx=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k().GetUpdateEvent
local ad = a.s().GetPlanters
local ae = a.dx().GetText
local af = {
ac"planter_timer1",
ac"planter_timer2",
ac"planter_timer3",
}
ab.Add("planter_timers", function()
while true do
local ag = ad()
for ah, ai in af do
local aj = ag[ah]
ai(if aj then ae(aj) else `Planter {ah}: 0?`)
end
task.wait(1)
end
end)
return nil
end a.dy=function()local ab=a.cache.dy if not ab then ab={c=aa()}a.cache.dy=ab end return ab.c end end do local function aa()
local ab= {
Comforting = "<:Comforting:1281650571295719465>",
Motivating = "<:Motivating:1281650572386107473>",
Satisfying = "<:Satisfying:1281650573606781039>",
Refreshing = "<:Refreshing:1281650568460242985>",
Invigorating = "<:Invigorating:1281650569735442462>",
}
local ac= {
["Paper Planter"] = "<:Paper:1304867679072555012>",
["Ticket Planter"] = "<:Ticket:1277726200524963996>",
["Sticker Planter"] = "<:Sticker:1277726199069540353>",
["Festive Planter"] = "<:Festive:1301689282469171272>",
["Plastic Planter"] = "<:Plastic:1276233244626522176>",
["Candy Planter"] = "<:Candy:1276233242848133203>",
["Red Clay Planter"] = "<:RedClay:1276233241229131927>",
["Blue Clay Planter"] = "<:BlueClay:1276233239769387090>",
["Tacky Planter"] = "<:Tacky:1276233237815103518>",
["Pesticide Planter"] = "<:Pesticide:1276233235676008500>",
["Petal Planter"] = "<:Petal:1276233230927794216>",
["Heat-Treated Planter"] = "<:HeatTreated:1276233234224517282>",
["Hydroponic Planter"] = "<:Hydroponic:1276233232794255463>",
["The Planter Of Plenty"] = "<:ThePlanterOfPlenty:1276233229178896386>",
}
local ad= {
["Bamboo Field"] = "<:Bamboo:1291117918691528704>",
["Blue Flower Field"] = "<:BlueFlower:1291117953722486835>",
["Cactus Field"] = "<:Cactus:1291117876631175221>",
["Clover Field"] = "<:Clover:1291117828887285902>",
["Coconut Field"] = "<:Coconut:1291117831596806296>",
["Dandelion Field"] = "<:Dandelion:1291117956574478336>",
["Mountain Top Field"] = "<:MountainTop:1291117830389108768>",
["Mushroom Field"] = "<:Mushroom:1291117955387494400>",
["Pepper Patch"] = "<:PepperPatch:1291117871178715318>",
["Pine Tree Forest"] = "<:PineTreeForest:1291117872419962981>",
["Pineapple Patch"] = "<:Pineapple:1291117915721957437>",
["Pumpkin Patch"] = "<:PumpkinPatch:1291117875117031467>",
["Rose Field"] = "<:Rose:1291117873724522546>",
["Spider Field"] = "<:Spider:1291117919920722083>",
["Strawberry Field"] = "<:Strawberry:1291117952434966580>",
["Stump Field"] = "<:Stump:1291117917261266985>",
["Sunflower Field"] = "<:Sunflower:1291117957660807300>",
}
local ae = {
"<:RedDrive:1324186975573508126>",
"<:WhiteDrive:1324187006598905876>",
"<:BlueDrive:1324186900382351421>",
"<:GlitchedDrive:1324186946313912381>",
}
local af= {
["Autumn Sunhat"] = "<:AutumnSunhat:1348657007359561768>",
Bandage = "<:Bandage:1348657008995471523>",
["Bang Snap"] = "<:BangSnap:1348657010756816966>",
["Bead Lizard"] = "<:BeadLizard:1348657012212502528>",
Beret = "<:Beret:1348657013613396048>",
["Bottle Cap"] = "<:BottleCap:1348657048434249818>",
["Camo Bandana"] = "<:CamoBandana:1348657049910906920>",
["Camphor Lip Balm"] = "<:CamphorLipBalm:1348657051542224916>",
["Candy Ring"] = "<:CandyRing:1348657052917960756>",
["Charm Bracelet"] = "<:CharmBracelet:1348657054402875523>",
["Demon Talisman"] = "<:DemonTalisman:1348657121482248282>",
Kazoo = "<:Kazoo:1348657122895859734>",
Paperclip = "<:Paperclip:1348657124795875388>",
["Pink Eraser"] = "<:PinkEraser:1348657127152943195>",
["Rose Headband"] = "<:RoseHeadband:1348657128839188511>",
["Smiley Sticker"] = "<:SmileySticker:1348657156324593728>",
Sweatband = "<:Sweatband:1349055477534691420>",
Thimble = "<:Thimble:1348657158639583352>",
Thumbtack = "<:Thumbtack:1348657159835222037>",
Whistle = "<:Whistle:1348657161697497200>",
}
return {
Nectars = ab,
Planters = ac,
Fields = ad,
Drives = ae,
Beequips = af,
PolarPower = "<:PolarPower:1290695100439072798>",
}
end a.dz=function()local ab=a.cache.dz if not ab then ab={c=aa()}a.cache.dz=ab end return ab.c end end do local function aa()
local ab = a.ci()
local ac= {
Treat="Treats",
["Sunflower Seed"] = "Treats",
Strawberry="Treats",
Pineapple="Treats",
Blueberry="Treats",
Bitterberry="Treats",
Neonberry="Treats",
["Moon Charm"] = "Treats",
["Gingerbread Bear"] = "Rares",
["Tropical Drink"] = "Rares",
["Marshmallow Bee"] = "Rares",
["Super Smoothie"] = "Rares",
["Purple Potion"] = "Rares",
["Loaded Dice"] = "Rares",
["Blue Extract"] = "Rares",
["Red Extract"] = "Rares",
["Atomic Treat"] = "Rares",
["Star Treat"] = "Rares",
["Magic Bean"] = "Rares",
Enzymes="Rares",
Glitter="Rares",
Glue="Rares",
Oil="Rares",
["Soft Wax"] = "Waxes",
["Hard Wax"] = "Waxes",
["Caustic Wax"] = "Waxes",
["Debug Wax"] = "Waxes",
["Swirled Wax"] = "Waxes",
Turpentine="Waxes",
}
local ad = {
"Eggs",
"Treats",
"Waxes",
"Rares",
"Others",
}
local function ae(af)
local ag = ac[af]
if ag then
return ag
end
if
string.find(af, "Egg", 1, true)
or string.find(af, "Jelly", 1, true) and not string.find(af, "Bean", 1, true)
then
return "Eggs"
end
return "Others"
end
return function()
local af = ab.State.Inventory
local ag = ab.GetInventory()
local ah= {}
local ai= {}
local function aj(ak, al)
if al == 0 then
return
end
local am = ae(ak)
local an = ah[am] or {}
ah[am] = an
table.insert(an, `{ak}: {al}`)
end
for ak, al in ag do
aj(ak, al - (af[ak] or 0))
end
for ak, al in af do
if not ag[ak] then
aj(ak, -al)
end
end
for ak, al in ad do
local am = ah[al]
if am then
table.sort(am)
table.insert(ai, `{al}:\n{table.concat(am, "\n")}`)
end
end
return if #ai > 0 then table.concat(ai, "\n\n") else nil
end
end a.dA=function()local ab=a.cache.dA if not ab then ab={c=aa()}a.cache.dA=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.b()
.LocalPlayer
local ae = a.s()
local af = a.bw()
local ag = af.FormatNum
local ah = af.FormatTime
local ai = a.dz()
local aj = a.bg()
local ak = a.cs()
local al = a.ao()
.GetHoneyImage
local am = a.ci().State
local an = a.dA()
local ao = a.u().Find
local ap = a.dm()local aq = a.dt()
.GetName
local ar = a.dx().GetTimer
local as = 3800
local at = 1000
local function au()	local av= {}
for aw, ax in aj do
local ay = ap.GetNectarHours(ax)
if ay > 0 then
table.insert(av, `{ai.Nectars[ax] or ax} {ah(ay * 3600)}`)
end
end
return if #av > 0 then table.concat(av, "\n") else nil
end
local function av()
local aw= {}
for ax, ay in ae.GetPlanters() do
local az = ao(ay.Pos)
if not az then continue end
local aA = if ac.planters_method == "Nectar" then ap.GetNectar(az) else nil
local aB = if aA then ai.Nectars[aA] or "" else ""
local aC = aq(ay)
local b = ai.Planters[aC] or ` {aC}`
local c = ai.Fields[az] or `{az} `
table.insert(aw, `{c}{aB}{b} {ar(ay)}`)
end
return if #aw > 0 then table.concat(aw, "\n") else nil
end
local function aw(ax, ay)
local az = ax:FindFirstChild(ay, true)
local aA = if az then az:FindFirstChild"TextLabel"else nil
return if aA and aA:IsA"TextLabel"then aA.Text else nil
end
local function ax()
local ay = ad.SpawnPos.Value.Position.X
for az, aA in workspace.Balloons.HiveBalloons:GetChildren() do
local aB = aA:FindFirstChild"BalloonRoot"
local aC = aA:FindFirstChild"BalloonBody"
if aB and aC and aB:IsA"BasePart"and math.abs(aB.Position.X - ay) < 1 then
local b = string.gsub(aw(aC, "Bar") or "", ",", "")
local c = string.match(aw(aC, "BlessingBar") or "", "%d+")
return tonumber(b) or 0, if c then tonumber(c) else nil
end
end
return 0, nil
end
local function ay()
local az= {}
local aA, aB = ax()
if aA > 0 then
local aC = if aB then ` (x{aB})` else ""
table.insert(az, `Balloon Pollen: {ag(aA)}{aC}`)
end
local aC, b = ae.GetBuffInfo"Balloon Blessing"
if b then
local c = if aC then math.max(3600 - (workspace:GetServerTimeNow() - aC), 0) else nil
local d = if c then ` ({ah(c)})` else ""
table.insert(az, `Balloon Blessing: x{b + 1}{d}`)
end
return if #az > 0 then table.concat(az, "\n") else nil
end
local function az()
local aA = ae.Cache().MiscInfo
local aB = if aA then aA.DBDrives else nil
if not aB then
return nil
end
local aC= {}
for b, c in ai.Drives do
table.insert(aC, `{c} x{math.min(aB.Counts[b] or 0, 500)}`)
end
return table.concat(aC, "\n")
end
local function aA(aB)
return false
end
local function aB()
if ac.webhook_snail_fighting and not aA"Stump Snail"then
return nil
end
local aC = ae.Cache().MonsterHPs
local b = if aC then aC["Stump Snail"] else nil
return if b then ag(b) else nil
end
local function aC()
local b = ae.Cache().Totals.Kills["Commando Chick"] or 0
if b < 2 then
return 3
end
local c = 3
local d = 1
while b >= d do
b -= d
c += 1
d += 0.75
end
return math.min(c, 25)
end
local function b()
if ac.webhook_commando_fighting and not aA"Commando Chick"then
return nil
end
local c = ae.Cache().MonsterHPs
local d = if c then c["Commando Chick"] else nil
local e = if d then `\nHealth: {ag(d)}` else ""
return `Level: {aC()}{e}`
end
local function c()
local d= {}
for e = 1, 6 do
local f = ae.CyclingShop[`Dapper Bundle {e}` ]
if not f then
continue
end
if e == 1 then
table.insert(d, `Resets <t:{math.floor(f.NextUpdate)}:R>`)
end
local g = ai.Beequips[f.DisplayName]
local h = math.round(f.Packs[1].Quality * 50) / 10
table.insert(d, `{if g then `{g} ` else ""}{f.DisplayName} - {h} potential`)
end
return if #d > 0 then table.concat(d, "\n") else nil
end
local function d(e, f)
local g= {}
local h
for i, j in string.split(e, "\n") do
if not h then
h = j
elseif #h + #j + 1 > f then
table.insert(g, h)
h = j
else
h = `{h}\n{j}`
end
end
if h then
table.insert(g, h)
end
return g
end
return function(e)
if not ak.CanSend() then
return
end
local f = math.max(os.clock() - am.Start, 1)
local g= {}
local function h(i, j)
if j then
table.insert(g, { name = i, value = j, inline = true })
end
end
h("Honey Per Hour:", ag(am.Honey / f * 3600))
h("Session Honey:", ag(am.Honey))
h("Uptime:", ah(f))
h("Nectars:", if ac.webhook_nectars then au() else nil)
h("Planters:", if ac.webhook_planters then av() else nil)
h("Balloon:", if ac.webhook_balloon then ay() else nil)
h("Drives:", if ac.webhook_drives then az() else nil)
h("Stump Snail:", if ac.webhook_snail then aB() else nil)
h("Commando Chick:", if ac.webhook_commando then b() else nil)
h("Dapper Shop:", if ac.webhook_dappershop then c() else nil)
if #g == 5 or #g == 8 then
h(utf8.char(8203), utf8.char(8203))
end
local i = if ac.webhook_items then an() else nil
local j = i ~= nil and #i <= at
if i and j then
table.insert(g, {
name = "Items:",
value = `\`\`\`{i}\`\`\``,
inline = false,
})
end
local k = if e then "Webhook Test" else "Honey Update"
local l = ak.CreateEmbed(`{k} - {identifyexecutor()}`)
l.fields = g
local m = ad.CoreStats
local n = ad.PlayerGui.ScreenGui.MeterHUD
local o = al{
honey = math.floor(m.Honey.Value),
pollen = math.floor(m.Pollen.Value),
backpack = math.floor(m.Capacity.Value),
honeypersec = n.HoneyMeter.Bar.PerSecLabel.Text,
pollenpersec = n.PollenMeter.Bar.PerSecLabel.Text,
}
local p = false
if o then
l.image = { url = "attachment://image.png" }
p = ak.Post({ l }, o)
l.image = nil
end
if not p and not ak.Post{ l }then
return
end
if i and not j then
for q, r in d(i, as) do
ak.SendEmbed("Items", `\`\`\`{r}\`\`\``)
end
end
end
end a.dB=function()local ab=a.cache.dB if not ab then ab={c=aa()}a.cache.dB=ab end return ab.c end end do local function aa()a.g()
local ac = a.s()
local ad = a.cs()
local ae = a.dz()
local af= {
["Black Bear"] = true,
["Mother Bear"] = true,
["Panda Bear"] = true,
["Science Bear"] = true,
["Dapper Bear"] = true,
["Spirit Bear"] = true,
}
local function ag(ah)
local ai = ah.DisplayName
return if type(ai) == "string" then ai else ah.Name
end
local function ah(ai, aj)
if af[ai] then
for ak, al in ac.NPCData[ai ].Events do
if al.Type == "Single Quest" and al.Quest == aj then
return ak
end
end
end
return nil
end
local function ai(aj, ak, al)
local am = ""
if ak == "Polar Bear" then
local an, ao = ac.GetBuffInfo"Polar Power"
if not ao then
an, ao = ac.GetBuffInfo("Polar Power", true)
end
am = `Polar Power: {ao or 0} {ae.PolarPower}\n`
elseif al then
local an = string.gsub(ak, "Bear 2", "Bear")
am = `Total {an} Quests: {al}\n`
end
ad.SendEmbed(aj, `{am}Timestamp: <t:{os.time()}:R>`)
end
local aj= {}
local ak= {}
local function al(am)
local an = ac.Cache()
for ao, ap in an.Quests.Completed do
if aj[ap] then continue end
aj[ap] = true
if not am then
continue
end
local aq = ac.QuestData[ap]
local ar = if aq then aq.NPC else nil
if aq and ar and not aq.Hidden and not aq.Pool then
ai(`{ar}: {ag(aq)}`, ar, ah(ar, ap))
end
end
for ao, ap in an.Totals.QuestPoolCounts or {} do
local aq = ap > (ak[ao] or 0)
ak[ao] = ap
if am and aq then
local ar = an.Quests.PoolLastQuests[ao]
local as = if ar then ac.QuestData[ar] else nil
local at = if as then ag(as) else ao
ai(at, ao, ap)
end
end
end
return function()
al(false)
while true do
task.wait(1)
al(ad.CanSend())
end
end
end a.dC=function()local ab=a.cache.dC if not ab then ab={c=aa()}a.cache.dC=ab end return ab.c end end do local function aa()a.g()
local ac = a.h()
local ad = a.k().State
local ae = a.cs()
local af = a.s()
local ag = af.Events
local ah = af.BeequipTypes
local ai = af.StickerModule
local aj = af.SecureCall
local ak = a.b()
.ReplicatedStorage.Stickers.StickerTypes
local al = 8192
local am = 1
local an= {}
local function ao(ap)
local aq = ap.File
if not aq then
return nil
end
local ar = math.round(aq.Q * 50) / 10
return `{ah[aq.T].DisplayName} - {ar} potential`
end
local function ap(aq)
local ar = (aq.File or aq.LastGivenFile)
if not ar then
return nil
end
local as = (aj(ai.GetByID, ak, ar[1] % al) )
return if as then `+{aq.Amount or 1} {aj(ai.DisplayName, ak, as.Name)}` else nil
end
local function aq(ar, as)
local at = an[ar]
if at then
table.insert(at, as)
return
end
local au = { as }
an[ar] = au
task.delay(am, function()
an[ar] = nil
local av = `Collected {ar}{if #au > 1 then "s" else ""}`
ae.SendEmbed(av, `{table.concat(au, "\n")}\nTimestamp: <t:{os.time()}:R>`)
end)
end
local function ar(as, at)
if as ~= "Give" or not ae.CanSend() then
return
end
local au = at.Category or at.C
local av
if au == "Beequip" and ad.webhook_beequips then
av = ao(at)
elseif au == "Sticker" and ad.webhook_stickers then
av = ap(at)
end
if au and av then
aq(au, av)
end
end
return function()
local as = ad.webhook and (ad.webhook_beequips or ad.webhook_stickers)
if not as then
ac.Disconnect"item_packs"
elseif not ac.Get"item_packs"then
ac.Add("item_packs", ag.ServerItemPackEvent.OnClientEvent:Connect(ar))
end
end
end a.dD=function()local ab=a.cache.dD if not ab then ab={c=aa()}a.cache.dD=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.o()
local ad = a.k()
local ae = ad.State
local af = ad.OnChange
local ag = a.dB()
local ah = a.dC()
local ai = a.dD()
local function aj(ak)
ac.Cancel"webhook"
if ae.webhook then
ac.Add("webhook", function()
task.wait(ak)
while true do
ag()
task.wait(ae.webhook_interval * 60)
end
end)
end
end
local function ak()
ai()
local al = ae.webhook and ae.webhook_quest_done
if not al then
ac.Cancel"webhook_quests"
return
end
if not ac.Get"webhook_quests"then
ac.Add("webhook_quests", ah)
end
end
af("webhook", function()
aj(4)
ak()
end)
af("webhook_interval", function()
aj(ae.webhook_interval * 60)
end)
af("webhook_beequips", ai)
af("webhook_stickers", ai)
af("webhook_quest_done", ak)
af("webhook_test", function()
if ae.webhook_url == "" then
local al = ab.Notify
al("Webhook", "Add a webhook URL first", { Type = "error" })
return
end
ac.Add("webhook_test", function()
ag(true)
end)
end)
aj(4)
ak()
return nil
end a.dE=function()local ab=a.cache.dE if not ab then ab={c=aa()}a.cache.dE=ab end return ab.c end end do local function aa()
local ab = 60
local function ac()
local ad = workspace:FindFirstChild"Decorations"
local ae = if ad then ad:FindFirstChild"JumpGames"else nil
local af = if ae then ae:FindFirstChild"Mushroom"else nil
local ag= {}
for ah, ai in if af then af:GetChildren() else {} do
if ai:IsA"BasePart"then
table.insert(ag, ai)
end
end
return ag
end
local function ad(ae)
local af = workspace:FindFirstChild"NPCs"
local ag = if af then af:FindFirstChild"Stick Bug"else nil
local ah = if ag then ag:FindFirstChild"Platform"else nil
if not ah or not ah:IsA"BasePart"then
return false
end
local ai = if ae:IsA"Model"
then ae:GetPivot().Position
elseif ae:IsA"BasePart"then ae.Position
else nil
if not ai then
return true
end
local aj, ak = ai.X - ah.Position.X, ai.Z - ah.Position.Z
return aj * aj + ak * ak <= ab * ab
end
return { Steps = ac, IsPart = ad }
end a.dF=function()local ab=a.cache.dF if not ab then ab={c=aa()}a.cache.dF=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
.LocalPlayer
local ad = a.s().Events
local ae = a.dF()
local af = a.k()local ag = af.State
local function ah(ai)
if not ai then
return
end
local aj = ac:FindFirstChild"Honeycomb"
local ak = if aj and aj:IsA"ObjectValue"then aj.Value else nil
local al = workspace:FindFirstChild"Collectibles"
local am = workspace.Particles
local an = workspace.Planters
local ao = workspace.Sprouts
local ap = workspace.Toys
for aq, ar in workspace:GetDescendants() do
if ar:IsA"BasePart"then
if ar.CollisionGroup == "BoostBallBarrier" then
ar:Destroy()
else
ar.Material = Enum.Material.Plastic
ar.Reflectance = 0
end
elseif
(ar:IsA"Decal"or ar:IsA"Texture")
and ar.Texture ~= "rbxassetid://3581259086"
and not ar:IsDescendantOf(ap)
and (not ak or not ar:IsDescendantOf(ak))
and (not al or not ar:IsDescendantOf(al))
and not ar:IsDescendantOf(am)
then
ar:Destroy()
elseif
ar.ClassName == "ParticleEmitter"
and ar.Name ~= "PuffshroomSpores"
and not ar:IsDescendantOf(am)
and not ar:IsDescendantOf(an)
and not ar:IsDescendantOf(ao)
then
ar:Destroy()
end
end
end
local function ai(aj)
if not aj then
return
end
for ak, al in getconnections(ad.LocalAmuletEvent.OnClientEvent) do
al:Disable()
end
for ak, al in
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
local am = workspace:FindFirstChild(al)
if am then
am:Destroy()
end
end
local ak = workspace:FindFirstChild"Map"
local al = if ak then ak:FindFirstChild"Fences"else nil
if al then
al:Destroy()
end
local am = workspace:FindFirstChild"HiveDeco"
local an = if am then am:FindFirstChild"HiveModels"else nil
if an then
an:Destroy()
end
local ao = workspace:FindFirstChild"HivePlatforms"
if ao then
for ap, aq in ao:GetChildren() do
for ar, as in aq:GetChildren() do
if as.Name == "Platform" and as:IsA"Part"then
as.CanCollide = false
elseif as.Name ~= "Hive" and as.Name ~= "PlayerRef" then
as:Destroy()
end
end
end
end
local ap = workspace:FindFirstChild"Decorations"
if ap then
local aq = ap:FindFirstChild"Misc"
if aq then
for ar, as in aq:GetChildren() do
if
string.find(as.Name, "Blue Flower", 1, true)
or as.Name == "Bamboo"
or as.Name == "Bush"
or as.Name == "Mushroom" and not ae.IsPart(as)
then
as:Destroy()
end
end
end
for ar, as in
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
local at = ap:FindFirstChild(as)
if at and as == "JumpGames" then
for au, av in at:GetChildren() do
if av.Name ~= "Mushroom" then
av:Destroy()
end
end
elseif at then
at:Destroy()
end
end
for ar, as in ap:GetChildren() do
local at = as.Name
if
at == "ShopWord"
or string.find(at, "Dandelion", 1, true)
or string.find(at, "Clover", 1, true)
or string.find(at, "Rose", 1, true)
or string.find(at, "Sign", 1, true)
or string.find(at, "Glider", 1, true)
then
as:Destroy()
end
end
end
for aq, ar in workspace:GetChildren() do
if ar:IsA"Part"and ar.CollisionGroup == "BoostBallBarrier" then
ar:Destroy()
end
end
end
af.OnChange("hide_textures", ah)
ah(ag.hide_textures)
af.OnChange("hide_decorations", ai)
ai(ag.hide_decorations)
return nil
end a.dG=function()local ab=a.cache.dG if not ab then ab={c=aa()}a.cache.dG=ab end return ab.c end end do local function aa()
local ab = a.av()
ab()
return nil
end a.dH=function()local ab=a.cache.dH if not ab then ab={c=aa()}a.cache.dH=ab end return ab.c end end do local function aa()
local ab = a.i()
return function(ac)
local ad = ab.Window
local ae = ab.SelectedTab
return ad ~= nil and ad.Visible and ae ~= nil and ae.Name == ac
end
end a.dI=function()local ab=a.cache.dI if not ab then ab={c=aa()}a.cache.dI=ab end return ab.c end end do local function aa()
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
local function ae(af, ag, ah, ai)
if af == "Ready" then
return "Press"
elseif af == "NoCombo" and ah and ag and ag <= 0 and ai > 0 then
return "Change"
end
return nil
end
local function af(ag, ah, ai, aj)
local ak = {}
for al, am in { { 5, 0 }, { 8, 0 }, { 5, 5 }, { 5, -5}, { 10, 0 } } do
local an, ao = am[1], am[2]
table.insert(ak, { X = ag + ai * an - aj * ao, Z = ah + aj * an + ai * ao })
end
return ak
end
local function ag(
ah,
ai,
aj,
ak
)
local am ,al=(ak * ak
)	for an, ao in aj do
local ap, aq = ao.X - ah, ao.Z - ai
local ar = ap * ap + aq * aq
if ar <= am then
al = an
am = ar
end
end
return al
end
local function ah()
local ai= {}
return function(aj, ak)
if ak > 0 then
ai[aj] = true
return false
end
local al = ai[aj] == true
ai[aj] = nil
return al
end
end
return {
CooldownLeft = ac,
GetStatus = ad,
Action = ae,
Stands = af,
NearestField = ag,
WakeWatch = ah,
}
end a.dJ=function()local ab=a.cache.dJ if not ab then ab={c=aa()}a.cache.dJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.T()
local ad = a.i()
local ae = a.b()
local af = a.h()
local ag = a.bA()
local ah = a.dJ()
local ai = a.bM()
.GuidesOfShape
local aj = ae.ReplicatedStorage
local ak = ae.LocalPlayer
local al= {
["Sunflower Field"] = "SunflowerBeamsAnomaly",
["Rose Field"] = "BrambleAnomaly",
["Bamboo Field"] = "BambooMinigame",
}
local am = 160
local an, ao = ag(aj:FindFirstChild"LocalRunes")
local ap = ag(aj:FindFirstChild"Runes")
local aq = ag(aj:FindFirstChild"HiveCombos")
local ar= {}
for as in al do
local at = workspace.FlowerZones:FindFirstChild(as)
if at and at:IsA"BasePart"then
ar[as] = at.Position
end
end
local as
local at= {}
local au = 0
local function av(aw)
local ax = workspace:FindFirstChild"PlayerRunes"
for ay, az in if ax then ax:GetChildren() else {} do
if az:IsA"Model"and az:GetAttribute"ID"== aw then
return az
end
end
return nil
end
local function aw(ax, ay)
if ax ~= "List" or type(ay) ~= "table" then
return
end
table.clear(at)
for az, aA in ay do
if type(aA) == "table" and type(aA.ID) == "number" and type(aA.Shape) == "string" then
at[aA.ID] = { Entry = aA, Model = nil, Hold = nil, Sunk = nil }
end
end
end
local function ax()
for ay, az in debug.getupvalues(ao.FindRune) do
if type(az) ~= "table" then
continue
end
local aA, aB=next(az)
local aC= if type(aB) == "table" then rawget(aB, "Entry") else nil
if type(aC) == "table" and type(rawget(aC, "Shape")) == "string" then
return az
end
end
return nil
end
local function ay()
if as or not an then
return as
end
local az, aA = pcall(ax)
if az and aA then
as = aA
return aA
end
if next(at) == nil then
if os.clock() >= au then
au = os.clock() + 30
local aB = ac.Events:FindFirstChild"RuneEvent"
if aB and aB:IsA"RemoteEvent"then
aB:FireServer"List"
end
end
return nil
end
for aB, aC in at do
aC.Model = av(aB)
end
return at
end
local function az(aA)
local aB = {}
local aC = 0
if ap then
for b, c in ap.GetCombosOfShape(aA) do
if c.Hidden then
aC += 1
else
table.insert(aB, c.PlainName or c.Name)
end
end
end
return aB, aC
end
local function aA(aB, aC, b)
local c, d = aC.Entry, aC.Model
if type(c) ~= "table" or typeof(c.CFrame) ~= "CFrame" then
return nil
end
local e = d ~= nil and an.FindCombo(ak, d) ~= nil
local f, g = ah.GetStatus(c, e, b)
local h = aC.Hold or aC.Sunk
local i = c.CFrame.Position
local j, k = az(c.Shape)
local l = ap.GetChangeLeft
return {
ID = aB,
Field = ah.NearestField(i.X, i.Z, ar, am),
Position = i,
Out = c.CFrame.ZVector,
Model = d,
Status = if h and f ~= "Cooldown" then "Busy" else f,
Left = g,
Shape = c.Shape,
ChangeLeft = if l then l(c.SilentSince) else nil,
Combos = j,
Unknown = k,
Guides = if f == "NoCombo" then ai(c.Shape) else {},
}
end
local function aB()
local aC = ay()
local b= {}
if not aC then
return b
end
local c = workspace:GetServerTimeNow()
local d
for e, f in aC do
local g, h = pcall(aA, e, f, c)
if not g then
d = h
elseif h then
table.insert(b, h )
end
end
if d and #b == 0 then
error(d, 0)
end
table.sort(b, function(e, f)
return if e.Left == f.Left then e.ID < f.ID else e.Left < f.Left
end)
return b
end
local function aC()
local b = if ap then ap.GetHive(ak) else nil
local c = if b then b:GetAttribute"HiveCombos"else nil
if not c or not aq then
return 0
end
local d, e = aq.DecodeShown(c)
return if d == ak.UserId and type(e) == "table" then #e else 0
end
local function b(c, d)
return ap ~= nil and ap.IsInReach(c.Position, d)
end
local function c(d)
local e = Vector3.new(d.Out.X, 0, d.Out.Z)
local f = if e.Magnitude > 0.01 then e.Unit else Vector3.zero
local g = RaycastParams.new()
g.FilterType = Enum.RaycastFilterType.Exclude
g.FilterDescendantsInstances = { ad.Character }
g.RespectCanCollide = true
local h = {}
for i, j in ah.Stands(d.Position.X, d.Position.Z, f.X, f.Z) do
local k = Vector3.new(j.X, d.Position.Y, j.Z)
local l = workspace:Raycast(k, Vector3.new(0, -40, 0), g)
local m = if l then l.Position + Vector3.new(0, 3, 0) else k
if b(d, m) then
table.insert(h, m)
end
end
return h
end
local function d(e)
if e.Model then
ac.Button("Runes", false, ak, e.Model)
end
end
local e = ac.Events:FindFirstChild"RuneOwnEvent"
if e and e:IsA"RemoteEvent"then
af.Add("rune_list", e.OnClientEvent:Connect(aw))
end
return {
ANOMALIES = al,
Available = an ~= nil and ap ~= nil,
List = aB,
RunningCombos = aC,
InReach = b,
StandAt = c,
Press = d,
}
end a.dK=function()local ab=a.cache.dK if not ab then ab={c=aa()}a.cache.dK=ab end return ab.c end end do local function aa()
local ab = 1.6666666666666665E-2
local ac = 0.35
local function ad(ae, af, ag, ah)
local aj ,ai= math.huge
for ak, al in ae do
if al.Done >= 1 then
continue
end
local am, an = al.X - af, al.Z - ag
local ao = (1 - math.max(al.Done, 0))
+ math.sqrt(am * am + an * an) * ab
- (if al.ID == ah then ac else 0)
if ao < aj then
ai, aj = al, ao
end
end
return ai
end
local ae = 0.5
local af, ag = 2, 2
local ah = 16
local function ai(aj, ak, al)
local am = math.huge
for an, ao in aj do
if ao.Good or not ao.Lit then
continue
end
for ap, aq in { 0, ae } do
local ar = ao.X + ao.VelX * aq - ak
local as = ao.Z + ao.VelZ * aq - al
am = math.min(am, math.sqrt(ar * ar + as * as) - ao.Radius - ag)
end
end
return am
end
local function aj(ak)
local al
for am, an in ak do
if an.Good then
al = an
end
end
if not al then
return nil
end
local am, an = al.X + al.VelX * ae, al.Z + al.VelZ * ae
local ao = math.max(al.Radius - af, 2)
local ap = ai(ak, am, an)
if ap >= ao then
return { X = am, Z = an, Range = ao }
end
local aq, ar = { X = am, Z = an, Range = math.max(ap, 2) }, ap
for as, at in { 0.4, 0.8 } do
for au = 1, ah do
local av = au / ah * 2 * math.pi
local aw = am + math.cos(av) * ao * at
local ax = an + math.sin(av) * ao * at
local ay = math.min(ai(ak, aw, ax), ao * (1 - at) + af)
if ay > ar then
ar = ay
aq = { X = aw, Z = ax, Range = math.max(ay, 2) }
end
end
end
return aq
end
local function ak(
al,
am,
an,
ao,
ap,
aq
)
return al > am and not aq and (not an or ap - an >= ao)
end
return {
PickGoal = ad,
PickLight = aj,
MayUseShards = ak,
}
end a.dL=function()local ab=a.cache.dL if not ab then ab={c=aa()}a.cache.dL=ab end return ab.c end end do local function aa()a.g()
local ac = a.T()
local ad = a.h()
local ae = a.n()
local af = a.i()
local ag = a.k().State
local ah = a.dK()
local ai = a.dL()
local aj = a.Q().Now
local ak = 300
local al = 15
local am= {}
local an
local function ao(ap)
return ap == an
or ag.anomaly_farm and (not ag.anomaly_fields_bl[ap] or aj.Anomalies[ap] == true)
end
local function ap(aq)
an = aq
ae.EnabledTasks.anomaly = true
end
local function aq(ar)
local as = workspace:FindFirstChild"Happenings"
return if as then as:FindFirstChild(ah.ANOMALIES[ar]) else nil
end
local function ar(as, at)
local au = as:GetAttribute(at)
return if type(au) == "number" then au else nil
end
local function as(at)
local au = workspace:GetServerTimeNow()
if type(at.EndTime) == "number" then
return at.EndTime
elseif type(at.TimeLeft) == "number" then
return au + at.TimeLeft
end
return au + ak
end
local function at(au)
local av = aq(au)
return if av then ar(av, "RosebudLevel") or ar(av, "Level") else nil
end
local function au()
return ac.StatTools.CheckIfRoboBearChallengeIsActive(ac.Cache()) == true
end
local function av(aw, ax)
if type(ax) ~= "table" then
return
end
local ay = ax
if ay.Action == "Start" then
am[aw] = { End = as(ay), Seen = os.clock() }
if ao(aw) and not au() then
ae.CancelTask1"anomaly"
end
local az = af.Notify
if az and ag.rune_notify then
az("Anomaly", `Started in the {aw}`, { Type = "info", Duration = 8 })
end
elseif ay.Action == "End" then
am[aw] = nil
an = if an == aw then nil else an
local az = af.Task1
if az and az.Name == "anomaly" then
af.Context.Cancelled = true
end
end
end
local function aw()
local ax = os.clock()
for ay in ah.ANOMALIES do
local az = aq(ay)
local aA = am[ay]
if az and not aA then
am[ay] = { End = workspace:GetServerTimeNow() + ak, Seen = ax }
elseif aA and az then
aA.Seen = ax
elseif aA and ax - aA.Seen > al then
am[ay] = nil
end
end
end
local function ax(ay)
aw()
local az = am[ay]
local aA = if az then az.End - workspace:GetServerTimeNow() else 0
return if aA > 0 then aA else nil
end
local function ay()
aw()
local az = workspace:GetServerTimeNow()
local aB ,aA= 0
for aC, b in am do
local c = (b ).End - az
if c <= 0 or not ao(aC) then
continue
elseif aC == af.FieldName then
return aC, c
elseif c > aB then
aA = aC
aB = c
end
end
return aA, aB
end
local function az()
aw()
return next(am) ~= nil
end
local aA = 14
local aB, aC = 10, 20
local function b(c)
local d = c:FindFirstChild"Top"
return if d and d:IsA"BasePart"then d else c:FindFirstChildWhichIsA"BasePart"
end
local function c(d)
local e= {}
for f, g in d:GetChildren() do
local h = ar(g, "Need")
local i = g:GetAttribute"State"
if not h or h <= 0 or g:GetAttribute"Locked"== true or i ~= nil and i ~= "Up" then
continue
end
local j = b(g)
if not j then
continue
end
local k = aA
if i == "Up" and g:IsA"Model"then
local l = g:GetExtentsSize()
k = math.clamp(math.max(l.X, l.Z) / 2, aB, aC)
end
table.insert(e, {
ID = g.Name,
X = j.Position.X,
Z = j.Position.Z,
Done = (ar(g, "Meter") or 0) / h,
Reach = k,
})
end
return e
end
local function d(e)
local f= {}
local g = ar(e, "Good")
for h, i in e:GetChildren() do
local j = tonumber((string.match(i.Name, "^Beam(%d+)$")))
local k, l = i:GetAttribute"Pos", i:GetAttribute"Vel"
if j and typeof(k) == "Vector3" then
local m = if typeof(l) == "Vector3" then l else Vector3.zero
table.insert(f, {
Good = j == g,
X = k.X,
Z = k.Z,
VelX = m.X,
VelZ = m.Z,
Radius = ar(i, "Radius") or 12,
Lit = i:GetAttribute"On"== true and i:GetAttribute"Dark"~= true,
})
end
end
return f
end
local e
local function f(g)
local h = if ah.ANOMALIES[g] then aq(g) else nil
if not h then
return nil
end
local i = ai.PickLight(d(h))
if i then
return i
end
local j = af.Root.Position
local k = ai.PickGoal(c(h), j.X, j.Z, e)
e = if k then k.ID else nil
return if k then { X = k.X, Z = k.Z, Range = k.Reach } else nil
end
local function g()
for h, i in ah.ANOMALIES do
local j = ac.Events:FindFirstChild(`{i}Event`)
if j and j:IsA"RemoteEvent"then
ad.Add(
`anomaly_{i}`,
j.OnClientEvent:Connect(function(k)
av(h, k)
end)
)
end
end
end
return {
Start = g,
Current = ay,
LeftIn = ax,
Level = at,
Any = az,
Claim = ap,
Spot = f,
InRoboBear = au,
}
end a.dM=function()local ab=a.cache.dM if not ab then ab={c=aa()}a.cache.dM=ab end return ab.c end end do local function aa()
local ab = a.T()
local ac = a.i()
local ad = a.b()
local ae = a.bA()
local af = a.dM()
local ag, ah = "Rune Shards", "RuneShards"
local ai = 20
local aj = ad.ReplicatedStorage:FindFirstChild"Gui"local
ak, al =ae(if aj then aj:FindFirstChild"QuestionBox"else nil)
local function am()
return ab.Cache().Eggs[ah] or 0
end
local function an()
return ab.Cache().PlayerActiveTimes[ag]
end
local function ao()
local ap= ab.EggTypes[ah]
return if type(ap) == "table" and type(ap.UseCooldown) == "number" then ap.UseCooldown else 240
end
local function ap()
local aq = if al then al.Ask else nil
if type(aq) ~= "function" then
return function() end
end
local ar = false
pcall(function()
al.Ask = function(as, ...)
local at = string.lower(tostring(as))
if not ar and (string.find(at, "rune", 1, true) or string.find(at, "anomal", 1, true)) then
ar = true
return true
end
return aq(as, ...)
end
end)
return function()
pcall(function()
al.Ask = aq
end)
end
end
local function aq(ar)
local as = ac.Context
local at = ap()
ab.Event.PlayerActivesCommand{ Name = ag }
local au = ad.WaitWhile(function()
return not as.Cancelled and not af.LeftIn(ar)
end, ai)
at()
if not au or as.Cancelled and not af.LeftIn(ar) then
return false
end
af.Claim(ar)
return true
end
return {
Amount = am,
LastUse = an,
Cooldown = ao,
Use = aq,
}
end a.dN=function()local ab=a.cache.dN if not ab then ab={c=aa()}a.cache.dN=ab end return ab.c end end do local function aa()a.g()
local ac = a.o()
local ad = a.k()
local ae = a.dI()
local af = ad.State
local ag = ad.GetUpdateEvent
local ah = a.i()
local ai = a.bw()
local aj = a.dK()
local ak = a.dJ()
.WakeWatch
local al = a.dM()
local am = a.dN()
local an = a.bM()
local ao = 3
local ap = 2
local function aq(ar, as)
local at = ag(ar)
if at then
at(as)
end
end
local function ar(as)	return if as then (string.gsub(as, " Field$", "")) else "Unknown"
end
local function as(at)
local au = ar(at.Field)
local av = if at.Field then al.LeftIn(at.Field) else nil
if av then
local aw = al.Level(at.Field )
return `{au}: anomaly{if aw then ` level {aw}` else ""}, {ai.FormatTime(av)} left`
elseif at.Status == "Ready" then
return `{au}: ready to activate`
elseif at.Status == "Cooldown" then
return `{au}: {ai.FormatTime(at.Left)}`
elseif at.Status == "Busy" then
return `{au}: busy`
end
local aw = at.ChangeLeft
local ax = if not aw
then ""
elseif aw <= 0 then ". Its shape can be changed"
else `. New shape in {ai.FormatTime(aw)}`
local ay = table.clone(at.Combos)
table.move(at.Guides, 1, #at.Guides, #ay + 1, ay)
local az = an.Closest(ay, ap)
if #az > 0 then
local aA = if #ay > #az then `, {#ay - #az} more fit` else ""
return `{au}: awake. {table.concat(az, " or ")}{aA}{ax}`
elseif #ay > 0 then
return `{au}: awake, {#ay} combos fit, but not next to your active ones{ax}`
end
return `{au}: awake, needs a new combo ({at.Unknown} fit){ax}`
end
local at = ak()
local function au()
if not aj.Available then
aq("rune_line1", "Runes are not in the game now")
return
end
local av = aj.List()
for aw, ax in av do
local ay = ah.Notify
if at(ax.ID, ax.Left) and af.rune_notify and ay then
ay("Rune", as(ax), { Type = "success", Duration = 10 })
end
end
for aw = 1, ao do
local ax = av[aw]
aq(`rune_line{aw}`, if ax then as(ax) else "")
end
if #av == 0 then
aq("rune_line1", "No Runes on this server")
end
end
local function av()
local aw = am.Amount()
aq("shards_label", `Rune Shards: {aw}`)
end
ac.Add("beesmas_labels", function()
while true do
local aw = ae"Beesmas"
for ax, ay in { au, av } do
if not aw and ay ~= au then
continue
end
local az, aA = pcall(ay )
if not az and false then
warn("Beesmas labels:", aA)
end
end
task.wait(1)
end
end)
return true
end a.dO=function()local ab=a.cache.dO if not ab then ab={c=aa()}a.cache.dO=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k()
local ad = a.i()
local ae = a.dI()
local af = a.bL()
local ag = a.bM()
local ah = a.bB()
.Describe
local ai = 6
local aj = 5
local function ak(al, am)
local an = ac.GetUpdateEvent(al)
if an then
an(am)
end
end
local function al()	local am, an = af.Read()
local ao = am.Colors
ak("hive_color", `{am.Color} hive: {ao.Red} red, {ao.Blue} blue, {ao.White} white bees`)
ak(
"hive_levels",
`Levels: average {string.format("%.1f", am.Average)}, from {am.Lowest} to {am.Highest}`
)
ak("hive_gifted", `Gifted: {am.Gifted} of {am.Bees}, mutated: {am.Mutated}`)
local ap = "Hive Combos are not in the game now"
local aq, ar = pcall(ag.Summarize, false)
if aq and ar then
ap = if #ar.Active > 0 then `Combos: {table.concat(ar.Active, ", ")}` else "No Hive Combo active"
local as = ar.Suggested[1]
if as then
table.insert(an, `Best Hive Combo to build: {ah(as)}`)
end
end
ak("hive_combos", ap)
return an, am.Color
end
local function am()
local an = al()
for ao = 1, ai do
local ap = an[ao]
ak(
`hive_advice{ao}`,
if ap then `{ao}. {ap}` elseif ao == 1 then "Nothing, your hive looks good" else ""
)
end
end
ab.Add("hive_labels", function()
while true do
if ae"Hive"then
local an = pcall(am)
if not an then
ak("hive_color", "Could not read your hive")
end
task.wait(aj)
else
task.wait(0.5)
end
end
end)
ac.OnChange("hive_read", function()
local an, ao = al()
local ap = {}
for aq, ar in an do
ap[aq] = `{aq}. {ar}`
end
local aq = ad.Notify
aq(
`{ao} hive`,
if #ap > 0 then table.concat(ap, "\n") else "Nothing to improve found",
{ Type = "info", Persistent = true }
)
end)
for an, ao in { "Red", "Blue", "White" } do
ac.OnChange(`hive_setup_{string.lower(ao)}`, function()
local ap, aq = af.Apply(ao)
local ar = ad.Notify
ar(
"Farming Setup",
aq or `Changed {ap} options for a {ao} hive. Undo Setup puts yours back`,
{ Type = if aq then "info" else "success", Duration = 8 }
)
end)
end
ac.OnChange("hive_undo", function()
local an = af.Undo()
local ao = ad.Notify
ao(
"Farming Setup",
if an then `Put back {an} options` else "There is no setup to undo",
{ Type = if an then "success" else "info" }
)
end)
return true
end a.dP=function()local ab=a.cache.dP if not ab then ab={c=aa()}a.cache.dP=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.f()
local ad = a.dI()
local ae = a.k().GetUpdateEvent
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
end a.dQ=function()local ab=a.cache.dQ if not ab then ab={c=aa()}a.cache.dQ=ab end return ab.c end end do local function aa()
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
local function ak(al)
for am, an in ah do
if an and string.find(al, am, 1, true) then
local ao, ap = af[al] or 0, ag[al] or 0
ai = ai or ao > ap
aj = aj or ao < ap
end
end
end
for al in af do
ak(al)
end
for al in ag do
ak(al)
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
local al = ad(aj)
if not ai or not next(al) or string.find(aj, "^%s*None%s*$") then
return "new"
end
local am = ad(ah)
local an, ao = false, false
for ap, aq in am do
local ar = al[ap] or 0
an = an or aq > ar
ao = ao or aq < ar
end
for ap, aq in al do
ao = ao or not am[ap] and aq > 0
end
if not ao then
return if an then "new" else "old"
elseif not an then
return "old"
end
local ap, aq = ac(ag), ac(ai)
if ap ~= aq and ap > 0 and aq > 0 then
return if ap > aq then "new" else "old"
end
return ae(am, al, ak or {})
end
return { Compare = af }
end a.dR=function()local ab=a.cache.dR if not ab then ab={c=aa()}a.cache.dR=ab end return ab.c end end do local function aa()
local ab = a.T()
local ac = a.i()
local ad = a.k().Values
local ae = a.dR()
local af = a.bA()
local ag = a.b()
local ah = ag.LocalPlayer
local ai = ag.ReplicatedStorage
local aj = af(ai:FindFirstChild"Amulets")
local ak= {
Ant = "amulet_ant",
["King Beetle"] = "amulet_kb",
Shell = "amulet_snail",
Cog = "amulet_cog",
["Stick Bug"] = "amulet_stick",
}
local function al(am, an)
local ao = am:FindFirstChild(an)
return if ao and ao:IsA"TextLabel"then ao.Text else ""
end
local function am()
local an = ah.PlayerGui:FindFirstChild"ScreenGui"
local ao = if an then an:FindFirstChild"RewardsPopUp"else nil
if not aj or not ao or not ao:IsA"GuiObject"or not ao.Visible then
return nil
end
local ap = ao:FindFirstChild"AmuletFrame"
local aq = if ap then al(ap, "InfoNew") else ""
local ar = if ap then al(ap, "Title") else ""
local as = if aq ~= "" then aj.GetGroup(ar) else nil
if not ap or not as then
return nil
end
local at = ((ab.Cache() )).Amulets
local au = if at then at[as] else nil
return { Type = ar, Group = as, New = aq, Old = al(ap, "InfoOld"), OldType = au and au.Type }
end
local function an()
local ao= ai.Gui.RewardsPopUp
ab.SecureCall((require )(ao).Close, ao)
end
local ao
local function ap()
local aq = am()
if not aq then
ao = nil
return
end
local ar = ak[aq.Group]
if not ar then
return
end
local as, at = ad[ar] == true, ad[`{ar}_old`] == true
if not as and not at then
return
end
local au= ad.amulet_prefer
local av = if as
then ae.Compare(
aq.Type,
aq.New,
aq.OldType,
aq.Old,
if type(au) == "table" then au else nil
)
else "old"
local aw = ac.Console
if av == "new" then
ab.Event.ClientAcceptAmulet(aq.Group, aq.Type, aq.New)
an()
aw.Log("Equipped the new", aq.Type)
elseif av == "old" or at then
ab.Event.ClientRejectAmulet(aq.Group, aq.Type)
an()
aw.Log("Kept the old amulet instead of the new", aq.Type)
elseif ao ~= aq.New then
ao = aq.New
local ax = ac.Notify
if ax then
ax(
aq.Type,
"Better in some lines and worse in others. Choose yourself",
{ Type = "info", Duration = 15 }
)
end
end
end
return { Offer = am, Answer = ap }
end a.dS=function()local ab=a.cache.dS if not ab then ab={c=aa()}a.cache.dS=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.dS()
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
end a.dT=function()local ab=a.cache.dT if not ab then ab={c=aa()}a.cache.dT=ab end return ab.c end end do local function aa()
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
for ak, al in ad do
if al.Left <= ah.Time then
continue
end
aj = true
if ae(ak) then
ai = math.max(ai, al.Stacks)
end
end
if ai >= ah.Wanted or ah.Required and not aj then
return nil
end
for ak, al in ab do
if af[al.Name] and (ag[al.Item] or 0) > ah.Keep then
return al.Item
end
end
return nil
end
local ad = 905
local ae = 30
local function af(ag, ah, ai, aj)
if ah <= aj.Keep or ai and ai < ad then
return false
elseif not ag then
return not aj.Required
end
return ag.Stacks < aj.Wanted or ag.Left < ae
end
local ag = 900
local function ah(ai)
local aj= {}
return function(ak)
while aj[1] and ak - aj[1] > ag do
table.remove(aj, 1)
end
if #aj >= ai then
return false
end
table.insert(aj, ak)
return true
end
end
return { Choose = ac, WantsGlitter = af, Limit = ah }
end a.dU=function()local ab=a.cache.dU if not ab then ab={c=aa()}a.cache.dU=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.T()
local ag = a.bq()
local ah = a.dU()
local ai = a.u()
local aj = 4
local ak = 12
local al = 60
local am = ah.Limit(ak)
local an = -math.huge
local function ao()
if not ad.boosters_enabled or not ad.autofarm or ae.Boosting then
return
end
local ap = af.Cache()
if af.StatTools.CheckIfRoboBearChallengeIsActive(ap) then
return
end
local aq = ag.Running()
local ar = {
Wanted = ad.boosters_wanted,
Time = ad.boosters_dice_time,
Keep = ad.boosters_dice_keep,
Required = ad.boosters_required,
}
local as = ae.FarmingFieldName
local at = ap.PlayerActiveTimes.Glitter
if
ad.boosters_allowed.Glitter
and as
and not ad.boosters_fields_bl[as]
and ai.Find(ae.Root.Position) == as
and ah.WantsGlitter(
aq[as],
ap.Eggs.Glitter or 0,
if at then workspace:GetServerTimeNow() - at else nil,
ar
)
and os.clock() - an > al
then
an = os.clock()
assert(ae.Console).Log"Using Glitter"
af.Event.PlayerActivesCommand{ Name = "Glitter" }
return
end
local au = ah.Choose(aq, function(au)
return ai.FieldNames[au] == true and not ad.boosters_fields_bl[au]
end, ad.boosters_allowed, ap.Eggs, ar)
if not au or not am(os.clock()) then
return
end
local av = af.EggTypes[au].DisplayName
local aw = ae.Console
aw.Log("Rolling", av)
af.Event.PlayerActivesCommand{ Name = av }
end
ab.Add("dice", function()
while true do
task.wait(aj)
pcall(ao)
end
end)
return true
end a.dV=function()local ab=a.cache.dV if not ab then ab={c=aa()}a.cache.dV=ab end return ab.c end end do local function aa()a.g()
local ac = a.o()
local ad = a.k()
local ae = a.T()
local af = a.dI()
local ag = a.br()
local ah = a.bw()
.FormatTime
local ai = 3
local aj = 300
local ak, al = 0, 0
local am
local function an(ao, ap)
local aq = ad.GetUpdateEvent(ao)
if aq then
aq(ap)
end
end
local function ao(ap, aq)
local ar = if aq then math.floor(aq[1] * 100) else 0
local as = ap.Zone or ap.Color or ap.MonsterType
return `{ar}%  {ap.Type}{if as then ` ({as})` else ""}`
end
local function ap()
local aq = ae.Cache()
local ar = ag.Active(aq)
if not ar then
am = nil
an("rbc_status", `No challenge running, {aq.Eggs.RoboPass or 0} Robo Passes`)
for as = 1, ai do
an(`rbc_task{as}`, "")
end
return
end
local as = ar.Round
if ar.RoundState == "Complete" and am ~= as then
am = as
al += 1
ak = math.max(ak, as)
an("rbc_session", `This session: {al} rounds done, best round {ak}`)
end
if not af"RBC"then
return
end
local at = ag.Running(ar)
local au = ag.State.RoundStartedAt
local av = if at and au then math.max(aj - (os.clock() - au), 0) else nil
local aw = if av then `, {ah(av)} left` else ""
an("rbc_status", `Round {as}{aw}, {aq.Eggs.Cog or 0} Cogs`)
local ax = if at then ar.ActiveQuest else nil
local ay = if ax then ae.QuestProgress(ax.Tasks, aq) else {}
for az = 1, ai do
local aA = if ax then ax.Tasks[az] else nil
an(`rbc_task{az}`, if aA then ao(aA, ay[az]) else "")
end
end
ac.Add("rbc_labels", function()
while true do
pcall(ap)
task.wait(1)
end
end)
return true
end a.dW=function()local ab=a.cache.dW if not ab then ab={c=aa()}a.cache.dW=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k()
local ad = a.dI()
local ae = a.X()
local af = a.T()
local ag = a.U()
.Extra
local ah = ac.State
local ai= {
snowbear = "Combat > Auto Snowbear",
roboparty = "Combat > Auto Robo Party",
rbc_enabled = "RBC > Auto RBC",
presents_give = "Quests > Auto Give Presents",
mondo = "Combat > Auto Kill Mondo Chick",
puffs_enabled = "Farming > Farm Puffshrooms",
stacker = "Toys > Auto Sticker Stacker",
boosters_enabled = "Toys > Auto Boosters",
stick_bug = "Combat > Join Stick Bug Challenge",
windy = "Combat > Auto Kill Windy Bee",
vicious = "Combat > Auto Kill Vicious Bee",
crab = "Combat > Auto Kill Coconut Crab",
sprouts_enabled = "Farming > Farm Sprouts",
honeystorm = "Toys > Auto Honeystorm",
}
local aj, ak = 5, 3
local function al(am, an)
local ao = ac.GetUpdateEvent(am)
if ao then
ao(an)
end
end
local function am(an)	local ao = an
if type(ao) == "function" then
local ap, aq = pcall(ao, af.Cache())
ao = if ap then aq else nil
end
return if type(ao) == "string" then ao else nil
end
local function an()
if not ah.quest_enabled then
al("quest_left1", "Auto Complete Quests is off")
for ao = 2, aj do
al(`quest_left{ao}`, "")
end
return
end
ae.Refresh()
local ao = ae.State.Left
for ap = 1, aj do
local aq = ao[ap]
local ar = if ap == 1 and not aq then "Nothing, the script does all of them" else ""
if aq then
local as = am(aq.Task.Description) or aq.Task.Type
local at= aq.Task
local au = ag(at.Type, at.Tag, at.Tags)
local av = if au and au.Option then ai[au.Option] else nil
ar = `{am(aq.Quest.DisplayName) or aq.Quest.Name}: {as}`
if av then
ar ..= ` Turn on {av}`
end
if ap == aj and #ao > aj then
ar ..= ` and {#ao - aj} more`
end
end
al(`quest_left{ap}`, ar)
end
end
ab.Add("quest_labels", function()
while true do
if ad"Quests"then
pcall(an)
end
task.wait(ak)
end
end)
return true
end a.dX=function()local ab=a.cache.dX if not ab then ab={c=aa()}a.cache.dX=ab end return ab.c end end do local function aa()
local ab = 129600
local ac = 21
local ad = 7.5
local ae = 35
local af = 10
local function ag(ah)
local ai, aj = string.match(ah, "^Lvl (%d+) at (.+)$")
return if ai then tonumber(ai) else nil, aj
end
local function ah(ai)
local aj
for ak in string.gmatch(ai, "%d+") do
aj = (aj or 0) * 60 + ((tonumber(ak) ))
end
return aj
end
local function ai(aj)
return tonumber((string.gsub(aj, "[^%d]", "")))
end
local function aj(ak)
if string.find(ak, "Stick Bug", 1, true) then
return ac
elseif string.find(ak, "Nymph", 1, true) then
return ad
end
return nil
end
local function ak(al, am)
return am >= 4 * (2 * al / ae + af)
end
local function al(
am,
an,
ao,
ap,
aq,
ar
)
if aq then
local as
for at, au in ao do
if
ak(au.Distance, ap)
and ar(au.Field)
and (not as or au.Distance < as.Distance)
then
as = au
end
end
if as then
return as.Field, as
end
end
if am and ar(am) then
return am, nil
end
return if an and ar(an) then an else nil, nil
end
local function am(an)
for ao, ap in an do
if
string.find(ap, "Use free entry to start the challenge", 1, true)
and not string.find(ap, "(", 1, true)
then
return ao
end
end
for ao, ap in an do
if string.find(ap, "Talk to Stick Bug", 1, true) then
return ao
end
end
return nil
end
local function an(
ao,
ap,
aq,
ar,
as
)
local function at(au, av)
local aw = math.sqrt((av.X - au.X) ^ 2 + (av.Z - au.Z) ^ 2) - au.Half - av.Half
return av.Y - au.Y <= ar and aw <= as
end
local au= {}
local av= {}
local aw= {}
if at(ap, aq) then
return {}
end
for ax, ay in ao do
if at(ap, ay) then
aw[ax] = true
table.insert(av, ax)
end
end
local ax = 1
while av[ax] do
local ay = av[ax]
ax += 1
if at(ao[ay], aq) then
local az = { ay }
local aA= au[ay]
while aA do
table.insert(az, 1, aA)
aA = au[aA]
end
return az
end
for az, aA in ao do
if not aw[az] and at(ao[ay], aA) then
aw[az] = true
au[az] = ay
table.insert(av, az)
end
end
end
return nil
end
local function ao(ap, aq, ar)
local as = ap * ap / (2 * aq)
return as * 0.9, ar * (2 * ap / aq) * 0.7
end
return {
FreeEntry = ab,
ParseTarget = ag,
ParseClock = ah,
ParseScore = ai,
Radius = aj,
TotemPays = ak,
Goal = al,
Choice = am,
Climb = an,
Jump = ao,
}
end a.dY=function()local ab=a.cache.dY if not ab then ab={c=aa()}a.cache.dY=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.T()
local ae = a.h()
local af = a.u()
local ag = a.dY()
local ah = a.L().Items
local ai = a.b()
.LocalPlayer
local aj = "Stick Bug"
local ak= { { Type = "Have Flags", Flags = { "StickBugTranslated" } } }
local al = {
EndsAt = nil ,
Score = 0,
Level = 1,
Target = nil ,
}
local function am(an)
if an.Action == "Start" then
al.EndsAt = os.clock() + (an.TimeLeft or 600)
al.Score, al.Level = an.Score or 0, 1
al.Target = an.Target
elseif an.Action == "Close" then
al.EndsAt = nil
elseif an.Action == "UpdateScore" then
al.Score = an.Score or al.Score
elseif an.Action == "UpdateTarget" then
al.Target = an.Target or al.Target
al.Level = an.Level or al.Level
local ao = ac.Task1
if ao and ao.Name == "stick_bug" and an.Target ~= ac.FieldName then
ac.Context.Cancelled = true
end
end
end
local an = ad.Events:FindFirstChild"StickBugEvent"
if an and an:IsA"RemoteEvent"then
ae.Add("stick_bug", an.OnClientEvent:Connect(am))
end
local function ao(ap, aq)
local ar = ap:FindFirstChild(aq)
return if ar and ar:IsA"TextLabel"then ar.Text else ""
end
local function ap()
local aq = ai.PlayerGui:FindFirstChild"ScreenGui"
local ar = if aq then aq:FindFirstChild"ChallengeInfo"else nil
local as = if ar then ar:FindFirstChild"SBChallengeInfo"else nil
if not as or not as:IsA"GuiObject"or not as.Visible then
return
end
local at = ag.ParseClock(ao(as, "TimeValue"))
local au, av = ag.ParseTarget(ao(as, "TargetValue"))
if at and at > 0 and at <= 900 and av then
al.EndsAt = os.clock() + at
al.Level, al.Target = au or 1, av
al.Score = ag.ParseScore(ao(as, "ScoreValue")) or 0
end
end
pcall(ap)
local function aq()
local ar = al.EndsAt
if not ar then
return nil
end
local as = ar - os.clock()
if as <= 0 then
al.EndsAt = nil
return nil
end
return as
end
local function ar()
local as = ad.Cache()
if not ad.StatTools.CheckReqs(as, ak) then
return nil
end
local at = as.SystemTimes.StickBugFreeEntry
if type(at) ~= "number" then
return 0
end
return math.max(ag.FreeEntry - (workspace:GetServerTimeNow() - at), 0)
end
local function as(at)
local au = at:FindFirstChild"HumanoidRootPart"
return if au and au:IsA"BasePart"then au else nil
end
local function at()
local au= {}
local av
local function aw(ax)
for ay in ax do
local az = if ay.Parent then ag.Radius(ay.Name) else nil
local aA = if az then as(ay) else nil
if az and aA then
au[aA] = az
if string.find(ay.Name, aj, 1, true) then
av = aA
end
end
end
end
aw(ah.StickBug)
aw(ah.Mob)
return av, au
end
local function au(av)
if av:IsA"BasePart"then
return av.Position
elseif av:IsA"Model"then
local aw = av.PrimaryPart or av:FindFirstChildWhichIsA("BasePart", true)
return if aw and aw:IsA"BasePart"then aw.Position else nil
end
return nil
end
local function av()
local aw = {}
local ax = ac.Root.Position
for ay, az in { workspace, workspace:FindFirstChild"Monsters", workspace:FindFirstChild"Happenings"} do
if not az then
continue
end
for aA, aB in (az ):GetChildren() do
if not string.find(aB.Name, "Totem", 1, true) then
continue
end
local aC = au(aB)
local b = if aC then af.Find(aC) else nil
if aC and b then
table.insert(aw, {
Name = aB:GetFullName(),
Field = b,
Distance = (aC - ax).Magnitude,
Position = aC,
Key = aB ,
})
end
end
end
return aw
end
return {
Challenge = al,
OnEvent = am,
Left = aq,
FreeEntry = ar,
Monsters = at,
Totems = av,
NPC = aj,
}
end a.dZ=function()local ab=a.cache.dZ if not ab then ab={c=aa()}a.cache.dZ=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k()
local ad = a.dI()
local ae = a.dZ()
local af = a.bw()
.FormatTime
local function ag()	local ah = ae.Left()
if ah then
return `A challenge runs: {af(ah)} left`
end
local ai = ae.FreeEntry()
return if not ai
then "Free challenge: needs his Translator"
elseif ai <= 0 then "Free challenge: ready"
else `Free challenge: {af(ai)}`
end
ab.Add("stick_label", function()
while true do
local ah = ac.GetUpdateEvent"stick_line"
if ah and ad"Combat"then
pcall(function()
ah(ag())
end)
end
task.wait(1)
end
end)
return true
end a.d_=function()local ab=a.cache.d_ if not ab then ab={c=aa()}a.cache.d_=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.i()
local ad = a.k().State
local ae = a.T()
local af = a.bq()
local ag = a.u()
local ah = a.X()
local ai = a.cq()
local aj = a.b8()
local ak = a.bw()
local al = a.f()
local am = a.L().Items
local an = a.cb()
local ao = a.b()
.LocalPlayer
local ap = 0.5
local aq = 600
local ar = 10
local as = 250
local at = 1
local au= {
puffshrooms = " for a Puffshroom",
sprouts = " for a Sprout",
guiding = " for a Guiding Star",
anomaly = " for an anomaly",
boostfirst = " because it is boosted",
planter_field = " for a planter",
follow = " to follow a player",
}
local av, aw = ak.FormatNum, ak.FormatTime
local function ax(ay, az)
local aA = ac.Console
if aA then
aA.Event(ay, az)
end
end
local ay = ao.CoreStats
local az, aA = ai.Watch(), ai.Watch()
local aB = 0
local aC, b = false, false
local c local d
local e = 0
local f= {}
local g = os.clock() + aq
local h = ay.Honey.Value
local i= h
local j= { Farm = 0, Convert = 0, Way = 0 }
local k= {}
local l= {}
local m, n = 0, 0
local o = aj.New()
local p= {}
local q= {}
local function r()
local s, t =ae.GetBuffInfo"Precision"
local u = az(t, ar)
if u then
ax("Farm", if u == "up" then "Precision x10" else "Precision is below x10")
end
local v, w = ae.GetBuffInfo"Scorching Star Aura"
local y = aA(if v then 1 else nil, 1)
aB = math.max(aB, w or 0)
if y == "up" then
aB = w or 0
ax("Farm", "Scorching Star started")
elseif y == "down" then
an.Star(aB)
ax(
"Farm",
`Scorching Star ended at {aB} of {as}, x{string.format(
"%.1f",
2 + 3 * aB / as
)} red pollen`
)
end
local z = af.Running()
for A, B in z do
local C = f[A] or 0
if B.Stacks > C and B.Stacks >= at then
ax("Boost", `{A} is boosted x{B.Stacks} for {aw(B.Left)}`)
end
f[A] = B.Stacks
end
for A in f do
if not z[A] then
f[A] = nil
ax("Boost", `The boost of {A} is over`)
end
end
end
local function s()
local t= ao.Honeycomb.Value
local u = if t then t:FindFirstChild"Phase"else nil
return u ~= nil and u.Value ~= "Idle"
end
local function t(u)
if ad.autofarm ~= aC then
aC = ad.autofarm
if aC and i then
h += ay.Honey.Value - i
end
i = if aC then nil else ay.Honey.Value
ax("Info", if aC then "Started farming" else "Stopped farming")
end
local v = ac.Humanoid.Health <= 0
if v and not b then
an.Died()
ax("Fight", if ac.FieldName then `Died in {ac.FieldName}` else "Died")
end
b = v
local w = os.clock()
local y = s()
if y and not d then
d = w
e = ay.Honey.Value
elseif d and not y then
local z = ay.Honey.Value - e
local A = w - d
d = nil
if z > 0 and A >= 1 then
an.Trip()
ax("Farm", `Converted {av(z)} honey in {math.floor(A + 0.5)}s`)
end
end
r()
if not aC then
g += u
an.Skip()
return
end
local z = ac.FarmingFieldName
if z ~= c then
c = z
if z then
local A, B = ac.Task1, ah.State.Current
local C = if A then A.Name else ""
local D = if B and C == "quests" then ` for "{B.Title}"` else au[C] or ""
ax("Farm", `Going to {z}{D}`)
end
end
local A = if y
then "Convert"
elseif ac.FieldName and ag.Find(ac.Root.Position) == ac.FieldName then "Farm"
else "Way"
if A == "Farm" then
j.Farm += u
elseif A == "Convert" then
j.Convert += u
else
j.Way += u
end
an.Add(u, A)
local B = ac.Task2
local C = ac.Root.Position
local D = aj.Look(
o,
w,
C.X,
C.Z,
if A == "Farm" and ac.Status == "farm" and not v and B then B.Name else nil
)
if D then
an.Stood(D.What, D.Seconds)
ax("Farm", string.format("Stood still for %.1f s, because of %s", D.Seconds, aj.Name(D.What)))
end
local
E, F =ae.GetBuffInfo"Precision"
m += (F or 0) * u
n += u
for G, H in am.Precise do
if H.Field == ac.FieldName then
k[G] = k[G] or H.Touched == true
p[G] = k[G]
q[G] = q[G] or am.PreciseGroup[G]
local I = l[G]
if I then
I.Hit = k[G]
else
local J, K = H.Position.X - C.X, H.Position.Z - C.Z
l[G] = {
Group = am.PreciseGroup[G] or 0,
Away = math.sqrt(J * J + K * K),
Speed = ac.Humanoid.WalkSpeed,
Hit = k[G],
}
end
end
end
for G, H in p do
if not am.Precise[G] then
p[G] = nil
an.Target(H, q[G])
q[G] = nil
end
end
if w >= g then
local G = ay.Honey.Value
local H = math.max(G - h, 0)
ax("Farm", `10 minutes: {av(H)} honey, {ai.ShareText(j)}`)
local I = ai.PrecisionText(k, m / math.max(n, 1))
if I then
ax("Farm", I)
end
local J = ai.GroupText(l)
if J then
ax("Farm", J)
end
local K, L = an.Smoothness()
ax("Farm", `{math.floor(K + 0.5)} FPS, froze {L} times`)
table.clear(k)
table.clear(l)
m, n = 0, 0
g = w + aq
h = G
j = { Farm = 0, Convert = 0, Way = 0 }
end
end
ab.Add("journal", function()
local u = os.clock()
while true do
task.wait(ap)
local v = os.clock()
local w, y = pcall(t, v - u)
if not w then
al.Record("journal", tostring(y))
end
u = v
end
end)
return true
end a.d0=function()local ab=a.cache.d0 if not ab then ab={c=aa()}a.cache.d0=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k()
local ad = a.dq()
local ae = a.i()
local af = a.dI()
local ag = a.bL()
local ah = a.cb()
local ai = a.bM()
local aj = a.bB()
.Describe
local ak, al = 30, 5
local function am(an, ao)
local ap = ac.GetUpdateEvent(an)
if ap then
ap(ao)
end
end
local function an()
local ao, ap, aq = pcall(ag.Read)
if not ao then
am("home_tip", "Your hive could not be read")
return
end
am("home_tip", if aq[1] then `{ap.Color} hive. {aq[1]}` else `{ap.Color} hive, looks good`)
local ar, as = pcall(ai.Summarize, false)
local at = if ar and as then as.Suggested[1] else nil
am("home_combo", if at then `Best combo: {aj(at)}` else "")
end
local function ao()
local ap, aq, ar = pcall(ah.Read)
if not ap then
return
end
am("check_line1", aq[1] or "")
am("check_line2", aq[2] or "")
local as = ah.Wait()
am(
"check_line3",
if not ar
then `Advice in {math.ceil(as / 60)} minutes of farming`
elseif #ar == 0 then "Nothing stands out, it goes well"
else `{#ar} things can be better`
)
end
ab.Add("home_lines", function()
local ap = 0
local aq = 0
while true do
if af"Farming"then
am("errands_line", ad.Describe())
end
if af"Home"then
am("home_errands", if ac.State.autofarm then ad.Describe() else "")
local ar = ac.State.autofarm
am("home_config", `Config: {ae.ActiveConfig}`)
am("home_status", if ar then `Now: {ae.StatusText or "starting"}` else "Stopped")
if os.clock() >= aq then
aq = os.clock() + al
ao()
end
if os.clock() >= ap then
ap = os.clock() + ak
an()
end
end
task.wait(0.5)
end
end)
return true
end a.d1=function()local ab=a.cache.d1 if not ab then ab={c=aa()}a.cache.d1=ab end return ab.c end end do local function aa()
local ab = a.o()
local ac = a.k()
local ad = a.f()
local ae = a.dI()
local af = a.bx()
local ag = 0.5
local ah = 4
local function ai()
local aj = af.Lines(ac.State.boost_level)
for ak = 1, ah do
local al = ac.GetUpdateEvent(`boost_line{ak}`)
if al then
al(aj[ak] or "")
end
end
end
ab.Add("boost_mode", function()
while true do
local aj, ak = pcall(af.Step)
if not aj then
ad.Record("boost mode", tostring(ak))
end
if ae"Home"then
local al, am = pcall(ai)
if not al then
ad.Record("boost lines", tostring(am))
end
end
task.wait(ag)
end
end)
return true
end a.d2=function()local ab=a.cache.d2 if not ab then ab={c=aa()}a.cache.d2=ab end return ab.c end end do local function aa()a.g()
local ac = a.o()
local ad = a.k()
local ae = a.i()
local af = a.dI()
local ag = a.bM()
local ah = a.bB()
local ai = a.bC()
local aj, ak, al = 5, 10, 3
local am = 20
local an = 30
local function ao(ap, aq)
local ar = ad.GetUpdateEvent(ap)
if ar then
(ar )(aq)
end
end
local ap
local function aq(ar)
return ai.GradeText[ai.Grade(ag.Score(ar))]
end
local function ar(as)
return ah.Describe(as) .. (if ag.IsGuide(as.Name) then " (new)" else "")
end
local function as()
local at, au = ag.Picked()
local av = if at then ag.Gives(at.Name) else {}
ao("combo_pick_name", if at then ar(at) else au or "")
ao("combo_pick_grade", if at then `{at.Name}: {aq(at.Name)}` else "")
for aw = 1, al do
ao(`combo_gives{aw}`, av[aw] or "")
end
ao("combo_map", ag.Picture(at))
end
local function at(au)
local av, aw = pcall(ag.Summarize, au)
ap = if av then aw else nil
local ax = ap
if not ax then
ao("combo_known", if av then "Hive Combos are not in the game now" else "Could not read your hive")
return
end
local ay = ag.Swappers()
ao("combo_swappers", if ay then `Slot Swappers: {ay}` else "")
ao("combo_known", `Discovered: {ax.Known} of {ax.Total}`)
ao(
"combo_active",
if #ax.Active > 0 then `Active: {table.concat(ax.Active, ", ")}` else "None active"
)
for az = 1, aj do
local aA = ax.Suggested[az]
ao(
`combo_plan{az}`,
if aA
then `{az}. {ar(aA)}, {aq(aA.Name)}`
elseif az == 1 then "Nothing to suggest, discover a combo first"
else ""
)
end
local az = ag.Undiscovered(ak)
for aA = 1, ak do
local aB = az[aA]
ao(
`combo_tip{aA}`,
if aB
then `{aB.Name}: {if #aB.Missing > 0
then `needs {table.concat(aB.Missing, ", ")}`
else "you have the bees"}`
elseif aA == 1 then "Nothing new that helps your hive"
else ""
)
end
as()
end
ac.Add("combos", function()
local au = 0
while true do
if af"Hive"or not ap then
if os.clock() >= au then
au = os.clock() + an
pcall(at, false)
end
else
au = 0
end
task.wait(1)
end
end)
local function au(av, aw, ax)
local ay = ae.Notify
if ay then
ay(
av,
if #aw > 0 then table.concat(aw, "\n") else ax,
{ Type = "info", Persistent = #aw > 0 }
)
end
end
ad.OnChange("combo_refresh", function()
pcall(at, true)
end)
ad.OnChange("combo_pick", function()
pcall(as)
end)
ad.OnChange("combo_explain", function()
local av = {}
local aw = ap
for ax = 1, aj do
local ay = if aw then aw.Suggested[ax] else nil
if ay then
table.insert(av, `{ax}. {ar(ay)}, {aq(ay.Name)}`)
for az, aA in ag.Gives(ay.Name) do
table.insert(av, `    {aA}`)
end
end
end
au("Combo Suggestions", av, "No combo to suggest")
end)
ad.OnChange("combo_show", function()
local av, aw = ag.Picked()
if not av then
au("Combo Maker", {}, aw or "No combo to show")
return
end
local ax = {}
for ay, az in av.Swaps do
table.insert(
ax,
`{ay}. {az.Bee} Bee: column {az.FromX}, row {az.FromY} to column {az.ToX}, row {az.ToY}`
)
end
if #av.Missing > 0 then
table.insert(ax, `Missing: {table.concat(av.Missing, ", ")}`)
end
if av.LowLevel > 0 then
table.insert(ax, `Bees below the needed level: {av.LowLevel}`)
end
au(av.Name, ax, "Nothing has to move")
end)
ad.OnChange("combo_tips_read", function()
local av = {}
for aw, ax in ag.Undiscovered(am) do
local ay = ax.Recipe
local az = {}
for aA, aB in ay.Slots do
az[aA] = if aB.Gifted then `Gifted {aB.Type}` else aB.Type
end
table.insert(
av,
`{ay.Name}: {table.concat(ay.Gives, ", ")}. Bees: {table.concat(az, ", ")}`
.. (if ay.Mutation then `, all with {ay.Mutation}` else "")
.. (if #ax.Missing > 0
then `. You need {table.concat(ax.Missing, ", ")}`
else ". You have the bees")
.. `. First time: {ay.Reward}`
)
end
if #av > 0 then
table.insert(av, "From player guides, the Combo Maker shows where every bee goes.")
end
au("Worth Discovering", av, "Nothing new that helps your hive")
end)
return true
end a.d3=function()local ab=a.cache.d3 if not ab then ab={c=aa()}a.cache.d3=ab end return ab.c end end do local function aa()
local ab = a.k()
local ac = a.o()
local ad = a.i()
local ae = a.dI()
local af = a.bL()
local ag = a.bJ()
.Steps
local ah = a.bI()
local ai = a.bM()
local aj = a.bO()
local ak, al, am, an = 7, 6, 11, 10
local ao, ap = 4, 50
local aq = 10
local ar = 2
local function as(at, au)
local av = ab.GetUpdateEvent(at)
if av then
(av )(au)
end
end
local function at(au, av, aw)
local ax = ad.Notify
if ax then
local ay = if #av > 0 then table.concat(av, "\n") else aw
ax(au, ay, { Type = "info", Persistent = #av > 0 })
end
end
local function au()
local av, aw = af.ReadGoal(ab.State.hive_goal)
local ax = ah.Goals[av]
as("goal_have", `{av}: you have {aw.Have} of {aw.Total} bees of it`)
as("goal_about", ax.About)
local ay = ag(aw, ao, false)
for az = 1, ak do
as(`goal_step{az}`, ay[az] or (if az == 1 then "Nothing, you have all of it" else ""))
end
for az = 1, al do
local aA = aw.Changes[az]
as(
`goal_change{az}`,
if aA
then `{aA.Type} {aA.Level} (column {aA.X}, row {aA.Y}) to {aA.With}`
elseif az == 1 then "No bee has to go"
else ""
)
end
local az = ah.Guides[ax.Color].Beequips
for aA = 1, am do
local aB = az[aA]
as(
`goal_beequip{aA}`,
if aB
then `{aB.Name} on {table.concat(aB.On, " or ")}: {aB.Want}`
elseif aA == 1 then "No list for this color"
else ""
)
end
end
ac.Add("meta_hive", function()
while true do
if ae"Hive"then
if not pcall(au) then
as("goal_have", "Could not read your hive")
end
task.wait(aq)
else
task.wait(1)
end
end
end)
ab.OnChange("hive_goal", function()
pcall(au)
end)
ab.OnChange("goal_read", function()
local av, aw, ax = pcall(af.ReadGoal, ab.State.hive_goal)
if not av then
at("Meta Hive", {}, "Could not read your hive")
return
end
at(`{aw}: {ax.Have} of {ax.Total}`, ag(ax, ap, true), "You have all of it")
end)
local function av(aw)
local ax = {}
for ay, az in ai.Gives(aw) do
if #ax < ar and not string.find(az, "^First time") then
table.insert(ax, az)
end
end
return table.concat(ax, ", ")
end
local function aw(ax)
local ay = aj.Current()
local az = if ay then ay.Layout else nil
if ay and az then
local aA = #az.Combos
as(
"layout_text1",
`{if ay.Goal then `{ay.Goal}, ` else ""}{aA} {if aA == 1 then "combo" else "combos"}, `
.. `{#az.Swaps} swaps. + is another bee than now`
)
as("layout_text2", if #az.Lost > 0 then `Stops: {table.concat(az.Lost, ", ")}` else "")
as("layout_map", ai.LayoutPicture(az, ay.New))
else
as("layout_text1", ax or "Press it to fit many combos into one hive.")
as("layout_text2", "")
as("layout_map", ai.Picture(nil))
end
for aA = 1, an do
local aB = if az then az.Combos[aA] else nil
as(
`layout_combo{aA}`,
if aB
then `{aB.Name}{if ai.IsGuide(aB.Name) then " (new)" else ""}: {av(aB.Name)}`
else ""
)
end
end
ab.OnChange("layout_find", function()
as("layout_text1", "Looking...")
local ax, ay =aj.Find()
pcall(aw, ay)
end)
ab.OnChange("layout_show", function()
local ax = aj.Current()
local ay = {}
for az, aA in if ax then ax.Layout.Swaps else {} do
ay[az] = `{az}. {aA.Bee} Bee: column {aA.FromX}, row {aA.FromY} to column {aA.ToX}, row {aA.ToY}`
end
at("Whole Hive", ay, if ax then "Nothing has to move" else "Press Find The Best Layout first")
end)
return true
end a.d4=function()local ab=a.cache.d4 if not ab then ab={c=aa()}a.cache.d4=ab end return ab.c end end do local function aa()
return nil
end a.d5=function()local ab=a.cache.d5 if not ab then ab={c=aa()}a.cache.d5=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().Values
local ad = a.i()
local ae = ad.Context
local af = a.b()
local ag = af.WaitWhile
local ah = game:GetService"ReplicatedStorage"
local ai = ah.Gui.MemoryMatchGui.MemoryMatchGuiTile
local aj = a.s()
local ak = a.r()
task.spawn(function()
local al = require(ah.MemoryMatchManager)
setthreadidentity(2)
al.InitListeners()
end)
local al = {
Basic = "Memory Match",
BadgeGuild = "Mega Memory Match",
Night = "Night Memory Match",
["35Zone"] = "Extreme Memory Match",
Winter = "Winter Memory Match",
}
local am = 3
local an = 10
local function ao(ap)
local aq = 0
for ar in ap do
aq += 1
end
return aq
end
local function ap(aq)
local ar = aq.Grid.SlotArray
local as = aq.MatchedTiles
local at = aq.RevealedTiles
local au = ac[`memorymatch_bl_{aq.GameType.Name}`]
local _=type(au) == "table"
local av = aq.LastSelectedIndex
if av and not as[av] then
local aw = at[av]
if aw and not au[aw] then
for ax, ay in ar do
if ax ~= av and not as[ax] and at[ax] == aw and ay.Tile.Flipped then
return { ay }
end
end
end
end
for aw, ax in ar do
if as[aw] then
continue
end
local ay = at[aw]
if not ay or au[ay] then
continue
end
for az, aA in ar do
if aw == az or as[az] then
continue
end
local aB = at[az]
if not aB then
continue
end
if ay == aB then
local aC = (table.create(2) )
if ax.Tile.Flipped then
table.insert(aC, ax)
end
if aA.Tile.Flipped then
table.insert(aC, aA)
end
if #aC > 0 then
return aC
end
end
end
end
return nil
end
local function aq(
ar,
as
)
local at = ar.Tile.Button
if not at:IsA"ImageButton"then
local au = ad.Console
au.Error"Invalid slot button"
return "error"
end
local au = as.Grid
local av = as.Chances
local aw = as.LastSelectedIndex
local ax = as.RevealedTiles[ar.Index]
local ay = getconnections(at.Activated)
for az, aA in ay do
local aB = aA.Function
if aB then
ak(aB, ai)
end
end
local az = ag(function()
return not ae.Cancelled
and (not au.InputActive or as.WaitingForResponse)
and not as.Finished
and au.Alive
end, 4)
if ae.Cancelled then
return "cancelled"
end
if
not az
or as.Chances == av
and as.LastSelectedIndex == aw
and as.RevealedTiles[ar.Index] == ax
and not as.Finished
and au.Alive
then
return "stalled"
end
task.wait(0.15)
return "ok"
end
return function()
local ar = ad.Console
local as = (debug.getupvalue(aj.MemoryMatchManager, 2) )
local at = if as then as.Grid else nil
if not as or not at then
ar.Error"No active memory match game found"
return false
end
ar.Status(true, `Doing {al[as.GameType.Name]}: {as.Chances} chances remaining`)
local au = ag(function()
return not ae.Cancelled
and (not at.InputActive or as.WaitingForResponse)
and not as.Finished
and at.Alive
end, 4)
if ae.Cancelled or not au or as.Finished or not at.Alive then
if not ae.Cancelled and not au then
ar.Error"Memory match timed out waiting for input"
end
return false
end
local av = as.NumTiles
local aw = at.SlotArray
local ax = 0
local ay = as.Chances
local az = ao(as.MatchedTiles)
local aA = ao(as.RevealedTiles)
local aB = os.clock()
local function aC()
local b = as.Chances
local c = ao(as.MatchedTiles)
local d = ao(as.RevealedTiles)
if b ~= ay or c ~= az or d ~= aA then
ay, az, aA = b, c, d
aB = os.clock()
return false
end
if os.clock() - aB >= an then
ar.Error"Memory match made no progress"
return true
end
return false
end
while not ae.Cancelled and as.Chances > 0 and at.Alive and not as.Finished do
if aC() then
return false
end
ar.Status(true, `Doing {al[as.GameType.Name]}: {as.Chances} chances remaining`)
local b = ap(as)
if b then
for c, d in b do
local e = aq(d, as)
if e == "cancelled" or e == "error" then
return false
end
if aC() then
return false
end
if e == "stalled" then
ax += 1
if ax >= am then
ar.Error"Memory match stalled"
return false
end
break
end
ax = 0
end
else
local c = as.MatchedTiles
local d = as.RevealedTiles
local e = (table.create(av) )
for f = 1, av do
if not c[f] and not d[f] then
table.insert(e, f)
end
end
if #e == 0 then
for f = 1, av do
if not c[f] and aw[f].Tile.Flipped then
table.insert(e, f)
end
end
end
if #e == 0 then
if ao(c) == av then
break
end
task.wait(0.15)
continue
end
local f = e[math.random(#e)]
local g = aq(aw[f], as)
if g == "cancelled" or g == "error" then
return false
end
if aC() then
return false
end
if g == "stalled" then
ax += 1
if ax >= am then
ar.Error"Memory match stalled"
return false
end
else
ax = 0
end
end
end
if ae.Cancelled then
return false
end
local b = {}
local c = table.create(#as.MatchedTiles / 2)
for d in as.MatchedTiles do
local e = as.RevealedTiles[d]
b[e] = true
end
for d in b do
table.insert(c, d)
end
ar.Status(true, `{al[as.GameType.Name]} Rewards: {table.concat(c, ", ")}`)
return true
end
end a.d6=function()local ab=a.cache.d6 if not ab then ab={c=aa()}a.cache.d6=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.X()
local ad = a.i()
local ae = ad.Context
local af = a.b()
local ag = af.LocalPlayer
local ah = a.d6()
local ai = ag.PlayerGui.ScreenGui.MinigameLayer
local aj = ag.PlayerGui.ScreenGui.NPC
local ak = a.c2()
.Run
local al = 15
local am, an = 0, 0
ab.Add("menus", function(ao)
if aj.Visible then
if os.clock() >= am then
ac.Reset()
local ap = ak()
if ae.Cancelled then
return false
end
task.wait(0.25)
if not ap then
am = os.clock() + al
end
end
else
am = 0
end
if ai.Visible then
local ap = false
for aq, ar in ai:GetChildren() do
if not ar:IsA"ImageLabel"then
continue
end
local as = ar:FindFirstChild"GuiGrid"
local at = ar:FindFirstChild"ChancesFrame"
local au = if at then at:FindFirstChild"CountLabel"else nil
if
as
and au
and ar.Position.Y.Scale ~= 1
and au:IsA"TextLabel"
and au.Text ~= "0"
then
for av, aw in as:GetChildren() do
if aw:FindFirstChild"MemoryMatchGuiSlot"then
ap = true
if os.clock() >= an then
local ax = ah()
if not ax then
if not ae.Cancelled then
an = os.clock() + al
end
break
end
return false
end
end
end
end
end
if not ap then
an = 0
end
else
an = 0
end
return true
end)
ab.EnabledTasks.menus = true
return nil
end a.d7=function()local ab=a.cache.d7 if not ab then ab={c=aa()}a.cache.d7=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.b()
.WaitWhile
local ae = a.c3().Move
local af = a.c0().GetPath
local ag = a.k().State
local ah = a.b()
.LocalPlayer
local ai = 4
return function(aj, ak)
local al = ah.SpawnPos.Value.Position
if
(al - aj).Magnitude > 9
and not af(al, aj, ag.cannon, ag.jump_shortcuts)
then
return false
end
for am = 1, ai do
if ab.Humanoid.Health > 0 and ae(aj, ak) then
return true
end
if ac.Cancelled or am == ai then
return false
end
ad(function()
return not ac.Cancelled
end, 0.5 * am)
if ac.Cancelled then
return false
end
end
return false
end
end a.d8=function()local ab=a.cache.d8 if not ab then ab={c=aa()}a.cache.d8=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.i()
local ae = ad.Context
local af = a.s()
local ag = a.b()
.WaitWhile
local ah = a.bw()
.FormatNum
local ai
local function aj(ak)	return (string.gsub(string.lower(ak), "%s", ""))
end
local function ak()
local al = aj(ac.windshrine_item)
for am, an in af.EggTypes do
if
an.DonatableToWindShrine
and (
aj(am) == al
or aj(an.DisplayName) == al
or aj(an.PluralDisplayName) == al
)
then
return am, an.DisplayName
end
end
return nil, nil
end
local function al()
local am = ai
local an = if am then (af.EggTypes )[am.Item] else nil
if am and an then
return am.Item , an.DisplayName, am.Amount
end
local ao, ap = ak()
return ao, ap, math.floor(ac.windshrine_amount)
end
local function am(an, ao)
ai = if an and ao and ao >= 1 then { Item = an, Amount = ao } else nil
end
local function an(ao)
local ap = ao.SystemTimes.WindShrine
return if ap then math.max(3600 - (workspace:GetServerTimeNow() - ap), 0) else 0
end
local function ao(ap)
local aq = an(ap)
if aq > 0 then
return aq
end
local
ar, as, at =al()
local au = ar and at >= 1 and (ap.Eggs[ar] or 0) >= at
return if au then 0 else 30
end
local function ap()
local aq, ar, as = al()
local at = ad.Console
at.Status(nil, `Donating {as}x {ar} to Wind Shrine`)
af.Event.WindShrineDonation(aq, as)
af.Event.WindShrineTrigger()
return ag(function()
return not ae.Cancelled and an(af.Cache()) <= 0
end, 4) and not ae.Cancelled
end
local function aq()
local ar = af.Cache().WindShrine
local as = ad.Notify
as("Wind Shrine", `Favour: {ah(if ar then ar.WindyFavor or 0 else 0)}`)
end
return {
FindItem = ak,
Request = am,
GetCooldown = ao,
Donate = ap,
CheckFavour = aq,
}
end a.d9=function()local ab=a.cache.d9 if not ab then ab={c=aa()}a.cache.d9=ab end return ab.c end end do local function aa()a.g()
local ac = a.L().Items.Sprout
local ad = a.i()
local ae = ad.Context
local af = a.k().State
local ag = a.s()
local ah = a.d8()
local ai = a.bq()
local aj = a.d9()
local ak = a.L().Items
local al = a.dr().Farm
local am = a.c3()
local an = a.u()
local ao = a.b()
local ap = ao.LocalPlayer
local aq = ao.Lighting
local ar = ao.RunService.Heartbeat
local as = ao.WaitWhile
local at= {}
local au= {}
local av= {
Samovar = 10,
["Snow Machine"] = 10,
["Treat Dispenser"] = 10,
["Memory Match"] = 10,
["Instant Converter B"] = 10,
["Sprout Summoner"] = 15,
["Mythic Meteor Shower"] = 15,
["Mega Memory Match"] = 15,
["Beesmas Feast"] = 15,
["Strawberry Dispenser"] = 15,
["Honeyday Candles"] = 15,
["Glue Dispenser"] = 20,
["Free Ant Pass Dispenser"] = 20,
["Sticker Printer"] = 25,
["Instant Converter C"] = 25,
["Onett's Lid Art"] = 30,
["Night Memory Match"] = 30,
["Free Robo Pass Dispenser"] = 30,
["Wind Shrine"] = 35,
["Extreme Memory Match"] = 35,
["Coconut Dispenser"] = 35,
}
local aw= {
["Honey Wreath"] = true,
["Beesmas Feast"] = true,
["Honeyday Candles"] = true,
Samovar = true,
Stockings = true,
["Onett's Lid Art"] = true,
}
local function ax(ay, az)
local aA = av[ay]
if aA and ad.Bees < aA then
return false
elseif ay == "Coconut Dispenser" and ag.IsMobReady"CoconutCrab"then
return false
elseif
ay == "Night Memory Match"
and (
aq.ClockTime < 19 and aq.ClockTime > 5
or ad.Humanoid.WalkSpeed < 29
or ad.Humanoid.WalkSpeed > 50
)
then
return false
elseif
(ay == "Mythic Meteor Shower" or ay == "Free Royal Jelly Dispenser" or ay == "Gummy Beacon")
and not af.cannon
then
return false
end
local aB
if ay == "Strawberry Dispenser" or ay == "Honeyday Candles" then
aB = "Red HQ"
elseif ay == "Blueberry Dispenser" then
aB = "Blue HQ"
end
if aB and not ag.IsGateOpen(aB, az) then
return false
end
return true
end
local function ay(az)
for aA in af.printer_eggs do
local aB = (aA:gsub(" Egg", ""):gsub(" ", "") )
local aC = az.Eggs[aB] or 0
if aC > 0 then
return aA
end
end
return nil
end
local function az(aA, aB, aC)
if not ax(aA, aC) or aA == "Glue Dispenser" and (aC.Eggs.Gumdrops or 0) <= 0 then
return 30
end
if aA == "Wind Shrine" then
return aj.GetCooldown(aC)
end
local b = workspace:GetServerTimeNow()
if aA == "Sticker Printer" then
local c = aC.SystemTimes.StickerPrinter
if c and b - c < 3600 then
return 3600 - (b - c)
end
if not ay(aC) then
return 30
end
else
local c = at[aA]
local d = if not c then au[aA] else nil
if not c and not d then
local e = aB:FindFirstChild"Cooldown"
local f = if not c then aB:FindFirstChild"PlaytimeCooldown"else nil
if e and e:IsA"NumberValue"then
local g = e.Value
c = g
at[aA] = g
elseif f and f:IsA"NumberValue"then
local g = f.Value
d = g
au[aA] = g
else
return 300
end
end
if not c and not d then
return 300
end
local e = aC.ToyTimes[aA]
if c and e and math.floor(b) - e < c then
return c - (math.floor(b) - e)
end
if d then
local f = ag.StatTools.GetTotalPlaytime(aC, true)
if not f then
return 30
end
local g = aC.ToyPlaytimes
local h = f - (g and g[aA] or 0)
if h < d then
return d - h
end
end
end
local c, d = ag.Button("Toys", true, ap, aB)
return if c and d ~= "Red" then 0 else 30
end
local function aA(aB, aC)
local b = if aB == "Snow Machine" then "Blue Flower Field"
elseif aB == "Honeystorm" then "Clover Field"
else nil
if b then
an.Set(b)
end
local c= {
NoFarm = true,
LootOnly = aB ~= "Wind Shrine",
LootTreats = aB ~= "Snow Machine" and aB ~= "Honeystorm",
SkipMask = true,
SkipMats = true,
SkipConvert = true,
SkipSprinklers = true,
SkipStatus = true,
}
if not b then
c.SkipFlower = true
c.Origin = aC
c.Range = if aB == "Wind Shrine" then 50 else 25
c.NoField = true
c.IgnorePrio = true
c.IgnoreTokenLink = true
if aB == "Onett's Lid Art" then
c.IgnoreHeight = true
end
end
local d = if aB == "Snow Machine" then "Snowflake" else nil
if d then
ak.TaskPrioTokens[d] = true
end
local e = table.clone(ae)
local f = os.clock() + (if b then 35 else 8)
local g = ak.Field[b or "None"]
local h
while not ae.Cancelled and os.clock() < f do
if next(g.Sticker) or next(g.ItemToken) then
h = os.clock()
elseif h and os.clock() - h > 2 then
break
end
al(c)
ar:Wait()
end
if d then
ak.TaskPrioTokens[d] = nil
end
if ae.Cancelled then
return false
end
table.clear(ae)
for i, j in e do
ae[i] = j
end
return true
end
local function aB(aC)
if aC == "Stockings" then
return
end
local b = tick()
local c
as(function()
local d = debug.getupvalue(ag.CameraCutScenes, 3)
local e = if type(d) == "table" then d[1] else nil
if e and not e.Completed and e.StartTick >= b - 1 then
if aC ~= "Beesmas Feast" or e.ShowDur == 0.41 then
c = e
return false
end
end
return not ae.Cancelled
end, if aC == "Beesmas Feast" then 10 else 5)
if c then
as(function()
return not ae.Cancelled and not c.Completed
end, 5)
end
end
local function aC(b, c, d)
local e = ad.Console
e.Status(true, "Doing", b)
if not am.Move(c.Position, b, d, true) then
if ae.Cancelled or not ah(c.Position, b) then
return false
end
end
local f = ag.Cache()
local g = c.Instance
if az(b, g, f) > 0 then
return true
end
if b == "Wind Shrine" then
return aj.Donate() and aA(b, c.Position)
elseif b == "Sticker Printer" then
local h = ay(f)
local i = ag.StickerPrinterAnimator
if h and not i.IsAnimating then
e.Status(nil, "Doing", b, `({h})`)
ag.Event.StickerPrinterActivate(h)
as(function()
return not ae.Cancelled and not i.IsAnimating
end, 5)
end
return not ae.Cancelled
end
local h = b == "Sprout Summoner" and af.sprouts_enabled
local i= {}
if h then
for j in ac do
i[j] = true
end
end
local j = b:find("Field Booster", 1, true) ~= nil
local k = if j then ai.Signature() else ""
e.Status(nil, "Doing", b)
ag.Button("Toys", false, ap, g)
local l = as(function()
if ae.Cancelled then
return false
end
local
l, m =ag.Button("Toys", true, ap, g)
return m ~= "Red"
end, 5)
if ae.Cancelled then
return false
end
if not l then
local m = ag.Button("Toys", true, ap, g)
e.Warn(`{b} does not work now: "{m or "no button"}"`)
return false
end
e.Log("Used", b)
if j then
as(function()
return not ae.Cancelled and ai.Signature() == k
end, 4)
return not ae.Cancelled
end
if aw[b] then
aB(b)
return not ae.Cancelled and aA(b, c.Position)
elseif b == "Snow Machine" or b == "Honeystorm" then
return aA(b, c.Position)
elseif b:find("Memory Match", 1, true) then
as(function()
return not ae.Cancelled
end, 4)
return false
elseif h then
local m = as(function()
if ae.Cancelled then
return false
end
for m in ac do
if not i[m] then
return false
end
end
return true
end, 4)
return m and not ae.Cancelled
end
return true
end
return {
DoToy = aC,
GetCooldown = az,
}
end a.ea=function()local ab=a.cache.ea if not ab then ab={c=aa()}a.cache.ea=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.T()
local af = a.u()
local ag = a.ea()
local ah = a.bv()
local ai = a.bx()
local function aj(ak)
local al = ah.BoosterOf(ak)
local am = ad.rbc_enabled and ad.rbc_boosters and ad.rbc_booster_srbc
if not al or not ad.boost_booster or am then
return true
end
local an = workspace.Toys:FindFirstChild(al)
local ao = if an then an:FindFirstChild"Platform"else nil
if not an or not ao or not ao:IsA"BasePart"then
return true
elseif ag.GetCooldown(al, an, ae.Cache()) > 0 then
return true
end
return ag.DoToy(al, { Instance = an, Position = ao.Position }) or not ac.Context.Cancelled
end
ab.Add("boost_mode", function(ak)
local al = ai.Current()
if not al then
return true
end
local am = ac.Console
if al.Phase == "Booster" and not al.BoosterDone then
if aj(al.Field) then
al.BoosterDone = true
end
return false
end
local an = ai.FieldOf(al)
af.Farm(an)
am.Status(true, `{al.Level} boost: {ai.Describe()}`)
return "farm"
end)
return nil
end a.eb=function()local ab=a.cache.eb if not ab then ab={c=aa()}a.cache.eb=ab end return ab.c end end do local function aa()a.g()
local _=a.k()
.State
local ad = a.i()
local ae = ad.Context
local af = a.s()
local ag = a.V()
local ah = a.c3().Move
local ai = {
["Gummy Mask"] = ag.GummyBearShop,
Gummyballer=ag.GummyBearShop,
["Bubble Mask"] = ag.BlueHQ,
["Tide Popper"] = ag.BlueHQ,
["Fire Mask"] = ag.RedHQ,
["Dark Scythe"] = ag.RedHQ,
["Diamond Mask"] = ag.DiamondMaskShop,
["Demon Mask"] = ag.LavaShop,
["Honey Mask"] = ag.MasterRoomShop,
["Petal Wand"] = ag["Petal Shop"],
}
local aj
= {}
local function ak(al, am)
local an = aj[al]
if an then
if os.clock() < an then
return true
end
aj[al] = nil
end
local ao = ai[al]
local ap
if not ao then
return true
end
local aq = af.Cache()
local ar = string.find(al, "Mask") ~= nil
local as = if ar then aq.Accessories else aq.Collectors
for at, au in as do
if au == al then
ap = true
break
end
end
if not ap then
return true
end
if not am then
local at = ad.Console
at.Status(nil, "Equiping", al)
end
for at = 1, 4 do
if ah(ai[al], al) then
task.wait(0.25)
break
end
if ae.Cancelled or ae.Cancelled2 then
return false
end
if at == 4 then
aj[al] = os.clock() + 60
return true
end
end
local at= {
Type = al,
Category = if ar then "Accessory" else "Collector",
}
if af.Event.ItemPackageEvent("Equip", at) then
task.wait(0.25)
return true
else
local au = ad.Console
au.Error("Failed to equip", al)
aj[al] = os.clock() + 60
return true
end
end
return {
Equip = ak,
}
end a.ec=function()local ab=a.cache.ec if not ab then ab={c=aa()}a.cache.ec=ab end return ab.c end end do local function aa()
local ab, ac = 1.35, 1.5
local ad = 4
local ae = 3
local function af(ag, ah, ai)
local aj, ak, al = ah.X - ag.X, (ah.Y - ag.Y) * ac, ah.Z - ag.Z
return math.sqrt(aj * aj + ak * ak + al * al) * ab / math.max(ai, 1)
end
local function ag(
ah,
ai,
aj,
ak,
al,
am
)
local an= {}
for ao, ap in ai do
an[ap.Name] = ap
end
local ao= {}
local ap= {}
local aq = 0
for ar, as in ah do
local at = if as.Field then an[as.Field] else nil
if as.Field then
if at then
ao[at.Name] = math.max(ao[at.Name] or 0, as.Seconds / at.Quality)
end
elseif as.Color then
ap[as.Color] = math.max(ap[as.Color] or 0, as.Seconds)
else
aq = math.max(aq, as.Seconds)
end
end
local ar
local as = math.huge
local function at(au)
local av = 0
local aw= {}
local ax = 0
for ay, az in au do
av += az
aw[ay] = true
ax += 1
end
if ax == 0 then
return
end
av = math.max(av, aq)
local ay
ay = function(az, aA, aB, aC)
if aA >= as then
return
elseif aB == 0 then
local b = aA + (if ak then af(az, ak, al) else 0)
if b < as then
as, ar = b, aC
end
return
end
for b in au do
if aw[b] then
aw[b] = false
local c = an[b]
local d = if b == am and aC == nil
then 0
else af(az, c, al) + ad
ay(c, aA + d, aB - 1, aC or b)
aw[b] = true
end
end
end
ay(aj, av, ax, nil)
end
local au = {}
for av in ap do
table.insert(au, av)
end
table.sort(au)
local av
av = function(aw, ax)
local ay = au[aw]
if not ay then
at(ax)
return
end
local az = ap[ay]
for aA, aB in ao do
local aC = an[aA]
az -= if aC.Color == ay then aB * aC.Quality else 0
end
if az <= 0 then
av(aw + 1, ax)
return
end
local aA= {}
for aB, aC in ai do
if aC.Color == ay then
local b = if ax[aC.Name]
then 0
else af(aj, aC, al) + af(aC, ak or aj, al)
table.insert(aA, { Place = aC, Cost = b + az / aC.Quality })
end
end
table.sort(aA, function(aB, aC)
return aB.Cost < aC.Cost
end)
for aB = 1, math.min(#aA, ae) do
local aC = aA[aB].Place
local b = table.clone(ax)
b[aC.Name] = (b[aC.Name] or 0) + az / aC.Quality
av(aw + 1, b)
end
end
av(1, table.clone(ao))
if as == math.huge then
return nil, aq
end
return ar, as
end
local ah = 70
local ai = 0.6
local aj = 0.5
local ak = 8
local function al()
local am, an= {}, {}
local ao = {}
ao.Add=function(ap, aq, ar)
if aq >= 0 and ar > 0 then
am[ap] = (am[ap] or 0) + aq
an[ap] = (an[ap] or 0) + ar
end
end
ao.Age=function()
for ap in am do
am[ap] *= aj
an[ap] *= aj
end
end
ao.Clear=function()
table.clear(am)
table.clear(an)
end
ao.Rate=function(ap)
local aq = an[ap]
return if aq and aq >= ak and am[ap] > 0 then am[ap] / aq else nil
end
ao.Seconds=function(ap, aq, ar)
local as = ao.Rate(ap)
if as then
return aq / as
end
local at = if ap == ar then 1 else ai
for au, av in { ar, "Red", "Blue", "White" } do
local aw = ao.Rate(av)
if aw and av ~= ap then
return aq / (aw * at / (if av == ar then 1 else ai))
end
end
return ah / at
end
return ao
end
return { Best = ag, NewRates = al }
end a.ed=function()local ab=a.cache.ed if not ab then ab={c=aa()}a.cache.ed=ab end return ab.c end end do local function aa()
local ab = a.T()
local ac = a.k()
local ad = ac.State
local ae = a.bA()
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
for al, am in ag.GetDonatableStickerFiles(aj) do
local an = am:GetTypeDef()
if an and ak[an.Name] and am:GetCosmeticType() == "Sticker" and not am:IsPlaced() then
return am, am:GetDisplayName()
end
end
end
if ad.stacker_tickets and (aj.Eggs.Ticket or 0) >= ah + ad.stacker_keep_tickets then
return "Tickets", `{ah} Tickets`
end
return nil, nil
end
return { Available = ag ~= nil, Next = ai }
end a.ee=function()local ab=a.cache.ee if not ab then ab={c=aa()}a.cache.ee=ab end return ab.c end end do local function aa()
local ab = a.b()
.LocalPlayer.UserId
local function ac()
return math.floor(workspace:GetServerTimeNow() / 86400)
end
return function(ad)
local ae = `atlas/_{ad}_{ab}.txt`
local af, ag = 0, 0
if isfile(ae) then
local ah, ai = pcall(readfile, ae)
if ah then
local aj, ak = string.match(ai, "^(%d+) (%d+)$")
af, ag = tonumber(aj) or 0, tonumber(ak) or 0
end
end
local function ah()
return if af == ac() then ag else 0
end
return {
Count = ah,
Record = function()
ag = ah() + 1
af = ac()
pcall(writefile, ae, `{af} {ag}`)
end,
}
end
end a.ef=function()local ab=a.cache.ef if not ab then ab={c=aa()}a.cache.ef=ab end return ab.c end end do local function aa()
local ab = a.i()
.Context
local ac = a.h()
local ad = a.br()
local ae = a.s().Events
local function af(ag, ah, ai)
ac.Add(ag, ah.OnClientEvent:Connect(ai))
end
af("rbc_quest", ae.RoboBearQuestSelect, function(ag, ah)
ad.SetPhase("quest", ag, ah, os.clock())
end)
af("rbc_bee", ae.RoboBearBeeSelect, function(ag)
ad.SetPhase("bee", ag, nil, os.clock())
end)
af("rbc_upgrade", ae.RoboBearUpgradeSelect, function(ag)
ad.SetPhase("upgrade", ag, nil, os.clock())
end)
local function ag()
ad.Reset()
ad.State.Answer = true
ab.Cancelled = true
end
af("rbc_start", ae.RoboBearRoundStart, function()
ag()
ad.State.RoundStartedAt = os.clock()
end)
af("rbc_end", ae.RoboBearRoundEnd, ag)
af("rbc_challenge_end", ae.RoboBearChallengeEnd, function()
ad.Reset()
ad.SetPhase("end", nil, nil, os.clock())
ab.Cancelled = true
end)
return nil
end a.eg=function()local ab=a.cache.eg if not ab then ab={c=aa()}a.cache.eg=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = ad.Values
local ag = a.i()
local ah = a.b()
.LocalPlayer
local ai = a.L().Items
local aj = a.T()
local ak = aj.Event
local al = a.c3().Move
local am = a.V()
local an = a.u()local ao = a.ec().Equip
local ap = a.br()
local aq = a.c2()
local ar = a.ed()
local as = a.ea()
local at = a.ee()
local au = a.bq()
local av = a.bM()
.ShareWith
local aw = a.cg()
.Id
local ax = a.ce()
.Id
local ay = ap.State
local az = a.ef()"rbc"local aA, aB = false, false
a.eg()
local aC = 0.5
local b = 1
local c = 15
local d = 4
local e = 120
local f = 5
local g = 45
local h = 210
local i = 150
local j = ah.PlayerGui.ScreenGui
local k = 0
local l = false
local m = 0
local n local o
local function p(q, r)
k = os.clock() + q
l = r == true
end
local function q(r)
if n ~= r then
n = r
local s = ag.Notify
s("Robo Bear Challenge", r, { Type = "warning", Persistent = true })
end
end
local function r(s)
local t = ag.Console
t.Status(true, s)
end
local function s()
local t = j:FindFirstChild"RoboBearPrompt"
return t ~= nil and t:IsA"GuiObject"and t.Visible
end
local function t()
local u = j:FindFirstChild"RewardsPopUp"
if not u or not u:IsA"GuiObject"or not u.Visible then
return false
end
local v = u:FindFirstChild"AmuletFrame"
local w = if v then v:FindFirstChild"InfoNew"else nil
return w ~= nil and w:IsA"TextLabel"and w.Text ~= ""
end
local function u(v)
return an.FieldNames[v] == true
end
local function v(w)
return if table.find(an.ListBlue(), w)
then "Blue"
elseif table.find(an.ListRed(), w) then "Red"
elseif table.find(an.ListWhite(), w) then "White"
else nil
end
local function w(y)
return y == "Stump Field" and aj.IsMobReady"StumpSnail"
or y == "Coconut Field" and aj.IsMobReady"CoconutCrab"
or y == "Mountain Top Field" and ai.Mondo ~= nil
end
local function y(z)
local A = if z == "Blue"
then ae.rbc_best_blue_field
elseif z == "Red" then ae.rbc_best_red_field
else ae.rbc_best_white_field
local B= if z == "Blue"
then an.ListBlue()
elseif z == "Red" then an.ListRed()
else an.ListWhite()
local C = if ae.rbc_boosters then au.Strongest(B) else nil
if C and u(C) and not w(C) then
return C
elseif u(A) then
return A
end
for D = #B, 1, -1 do
if u(B[D]) and not w(B[D]) then
return B[D]
end
end
return nil
end
local z = { 1, 0.9, 0.7, 0.5 }
local A, B = 3, 1.1
local C = { "Red", "Blue", "White" }
local function D(E)
local F = workspace.FlowerZones:FindFirstChild(E)
return if F and F:IsA"BasePart"then F.Position else nil
end
local function E(F)
return if F == "Blue" then an.ListBlue() elseif F == "Red" then an.ListRed() else an.ListWhite()
end
local function F()
local G = {}
for H, I in C do
local J = E(I)
local K = if I == "Blue"
then ae.rbc_best_blue_field
elseif I == "Red" then ae.rbc_best_red_field
else ae.rbc_best_white_field
local L = if ae.rbc_boosters then au.Strongest(J) else nil
local M = 0
for N = #J, 1, -1 do
local O = J[N]
local P = if u(O) then D(O) else nil
if not P then
continue
end
M += 1
local Q = z[math.min(M, #z)]
if O == K then
Q = B
end
if O == L then
Q *= A
end
if w(O) then
Q *= 0.5
end
table.insert(G, { Name = O, Color = I, X = P.X, Y = P.Y, Z = P.Z, Quality = Q })
end
end
return G
end
local G = ar.NewRates()
local H, I, J = 20, 45, 0.6
local function K(L)
local M = L.Zone
return if M then v(M) elseif L.Color then ap.NormalColor(L.Color) else nil
end
local function L(M, N)
local O= {}
for P, Q in M.Tasks do
local R = if N then N[P] else nil
local S = (Q.Amount or 0) * (1 - math.min(if R then R[1] else 0, 1))
if S <= 0 then
continue
end
local T = K(Q)
if Q.MonsterType then
table.insert(O, { Seconds = math.ceil(S) * H })
elseif Q.Type == "Collect Tokens" then
table.insert(O, { Seconds = S / (G.Rate"Tokens"or J) })
elseif Q.Type == "Convert Pollen" or Q.Type == "Make Honey" then
table.insert(O, { Seconds = I })
elseif T then
table.insert(O, {
Field = Q.Zone,
Color = if Q.Zone then nil else T,
Seconds = G.Seconds(T, S, ae.rbc_preset),
})
end
end
return O
end
local function M()
local N = workspace.NPCs:FindFirstChild"Robo Bear"
local O = if N then N:FindFirstChild"Platform"else nil
return if O and O:IsA"BasePart"then O.Position else nil
end
local function N(O)
local P = M() or ag.Root.Position
local Q, R =ar.Best(L(O), F(), P, P, ag.Humanoid.WalkSpeed)
return R
end
local O, P, Q = 0, 0, nil
local R = 3
local function S(
T,
U,
V
)
local W = os.clock()
if P ~= V or W - O >= R or Q and not u(Q) then
Q = ar.Best(
L(T, U),
F(),
ag.Root.Position,
M(),
ag.Humanoid.WalkSpeed,
ag.FieldName
)
O, P = W, V
end
return Q
end
local T, U = 0, 0
local V= {}
local function W(X, Y, Z)
local _ = os.clock()
if T ~= Z then
if Z < T then
G.Clear()
else
G.Age()
end
T, U = Z, _
table.clear(V)
return
elseif _ - U < 1 then
return
end
local aD = _ - U
U = _
local aE = an.Find(ag.Root.Position)
local aF = if aE
then (function()
for aF, aG in F() do
if aG.Name == aE then
return aG.Quality
end
end
return 1
end)()
else 1
for aG, aH in X.Tasks do
local aI = if Y[aG] then Y[aG][1] else 0
local aJ = V[aG]
V[aG] = aI
if not aJ or aJ >= 1 or aD > 5 or not aE or aE ~= ag.FieldName then
continue
end
local aK = math.max(aI - aJ, 0) * (aH.Amount or 0)
local aL = K(aH)
if aH.Type == "Collect Tokens" then
G.Add("Tokens", aK, aD)
elseif aL and not aH.MonsterType then
if aH.Zone == aE or not aH.Zone and v(aE) == aL then
G.Add(aL, aK / aF, aD)
end
end
end
end
local aD= {
["Golden Cogmower"] = "Gold Cogmower",
}
local function aE(aF)
local aG = workspace:FindFirstChild(aD[aF] or aF)
local aH = if aG and aG:IsA"Model"then aG.PrimaryPart else nil
return if aH then an.Find(aH.Position) else nil
end
local function aF()
return {
available = u,
best = y,
monster = aE,
color = v,
current = ag.FieldName,
}
end
local function aG(aH)
local aI = ay.Options
local aJ = ap.ShouldRerollQuest(aI, ae, aH, ay.MaxRerolls, v)
local aK = ap.ChooseQuest(aI, ae, aH.Round, u, v, N)
or 1
ap.Answered(os.clock())
if aJ then
ak.RoboBearReroll()
else
ak.RoboBearQuestSelect(aK)
end
end
local function aH(aI, aJ)
if not aj.StatTools.HasEventBee(aI, "Digital") then
return false
end
for aK, aL in aJ.ActiveBees or {} do
for X in aL do
local Y = aj.StatTools.GetBeeFile(aI, aK, X)
if Y and Y.Type == "Digital" then
return false
end
end
end
return true
end
local function aI(aJ)
local aK = af[aJ]
return if type(aK) == "number" then aK else ap.AUTOMATIC
end
local function aJ(aK)
return aI(ax(aK))
end
local function aK(aL)
return aI(aw(aL))
end
local function aL(X, Y)
local aM, Z = ap.ChooseBee(ay.Options, ae.rbc_preset, function(Z)
local _ = aj.StatTools.GetBeeFile(X, Z[1], Z[2])
local aM = if _ then aj.BeeTypes:Get(_.Type) else nil
return _, if aM then aM.ColorType else nil
end, av(Y.ActiveBees), aK)
local _ = Y.RoundBeeRerolls or 0
local aN = ae.rbc_reroll_bees
and not Z
and ay.Retries == 0
and _ < ae.rbc_reroll_bees_max
and (X.Eggs.Cog or 0) >= ap.RerollCost(_, Y.Round)
and aH(X, Y)
ap.Answered(os.clock())
if aN then
ak.RoboBearReroll()
else
ak.RoboBearBeeSelect(aM or 1)
end
end
local function aM(aN)
local X = ae.rbc_preset
return if not u(aN)
then 0
elseif y(X) == aN then 0.5
elseif v(aN) == X then 0.1
else 0.04
end
local function aN(X, Y, Z)
local _ = X.Eggs.Cog or 0
local aO = Y.RoundUpgradeRerolls or 0
local aP
local aQ = false
if not Z and ay.Retries == 0 then
aP = ap.ChooseUpgrade(
ay.Options,
Y,
_,
ae,
aj.RBCUpgrades.GetUpgrades(),
aJ,
aM
)
aQ = ae.rbc_reroll_upgrades
and ay.Bought == true
and aO < ae.rbc_reroll_upgrades_max
and _ >= ap.RerollCost(aO, Y.Round)
end
if not aP and not Z and ae.rbc_lock then
local aR = ap.ChooseLock(
ay.Options,
Y,
_,
ae,
aj.RBCUpgrades.GetUpgrades(),
aJ,
aM
)
if aR then
ay.Options[aR][3] = true
ak.RoboBearUpgradeLock(aR, true)
end
end
ap.Answered(os.clock())
if aP then
ay.Bought = true
ak.RoboBearUpgradeSelect(aP)
elseif aQ then
ak.RoboBearReroll()
else
ak.RoboBearRoundStart()
end
end
local function aO(aP)
local aQ = os.clock()
if not ae.rbc_buy_pass or aQ < m then
return false
end
local aR = workspace.Toys:FindFirstChild"Robo Pass Dispenser"
local X = if aR then aR:FindFirstChild"Platform"else nil
local Y = if aR then aR:FindFirstChild"CostAmount"else nil
if
not aR
or not X
or not X:IsA"BasePart"
or not Y
or not Y:IsA"IntValue"
or (aP.Eggs.Ticket or 0) < Y.Value
then
return false
end
r"Buying a Robo Pass"
if not al(X.Position, aR.Name) then
p(5)
return true
end
local Z, _ = aj.Button("Toys", true, ah, aR)
if Z and _ ~= "Red" then
aj.Button("Toys", nil, ah, aR)
m = aQ + math.max(ae.rbc_pass_cooldown * 60, 5)
else
m = aQ + 60
end
p(3)
return true
end
local aP= {}
local function aQ(aR)
local X = ah.CoreStats.Honey.Value
for Y, Z in { "Glitched", "Blue", "Red", "White" } do
local _ = aP[Z]
if
ae.rbc_buy_drives[Z]
and (not _ or os.clock() - _ > 60)
and ap.CanBuyDrive(Z, aR, X)
then
aP[Z] = os.clock()
r(`Buying a {Z} Drive`)
if al(am.DigitalBeeShop, "Digital Bee Shop") then
local aS= {
Type = `Robo Bear {Z} Drive`,
Category = "Bundle",
}
ak.ItemPackageEvent("Purchase", aS)
end
p(1)
return true
end
end
return false
end
local aR = 0
local function aS(X)
if ay.Attempts >= d then
ay.Attempts = 0
q"Couldn't start a round. Talk to Robo Bear yourself to see what they say, trying again in 2 minutes"
p(120, true)
return true
end
local Y = workspace.NPCs:FindFirstChild"Robo Bear"
local Z = if Y then Y:FindFirstChild"Platform"else nil
if not Y or not Z or not Z:IsA"BasePart"then
q"Robo Bear isn't in this server's map, looking again in 15 seconds"
p(15, true)
return true
end
r(X)
if not al(Z.Position, "Robo Bear") then
if not ag.Context.Cancelled then
aR += 1
end
if aR >= d then
aR = 0
q"Couldn't walk to Robo Bear, trying again in 1 minute. Standing next to them first can help"
p(60, true)
return true
end
p(1)
return false
end
aR = 0
ay.Starting = true
ay.StartedAt = os.clock()
ay.Attempts += 1
aq.Want("Robo Bear", ap.StartOption)
aj.Button("NPCs", nil, ah, Y)
return false
end
local function X(Y)
local Z = string.lower(ae.rbc_preset)
for _, aT in { "mask", "tool" } do
local aU = af[`rbc_{Z}_{aT}`]
local aV = af[`rbc_{aT}_min_round`]
if
af[`rbc_{aT}`] == true
and type(aU) == "string"
and type(aV) == "number"
and Y >= aV
and not ag.Character:FindFirstChild(aU)
and not ao(aU)
then
return false
end
end
return true
end
local function aT(aU)
for aV, Y in ac.Fallback do
if Y.Name == "convert" then
return Y.FN(aU, true) == true
end
end
return true
end
local function aU(
aV,
Y,
Z
)
local _ = ah.CoreStats
local aW = _.Pollen.Value
local aX, aY, aZ = ap.ConvertLeft(Y, Z)
if aX + aY > 0 and aW > 0 then
local a_ = ay.RoundStartedAt
local a0 = if a_ then os.clock() - a_ else math.huge
local a1
if aX > 0 then
a1 = aW >= aX or aW >= _.Capacity.Value * 0.98 or aZ and a0 > h
else
a1 = aZ and a0 > i
end
if a1 then
aT(aV)
return false
end
end
if ae.convert_honey or aW < _.Capacity.Value * 0.98 then
return true
end
return aT(aV)
end
local aV = 150
local aW= {
Blue = "Blue Field Booster",
Red = "Red Field Booster",
White = "Field Booster",
}
local aX = 0
local function aY(aZ, a_, a0)
local a1 = ay.RoundStartedAt
local Y = os.clock()
if
not ae.rbc_boosters
or a0 < ae.rbc_boosters_round
or Y < aX
or not a1
or Y - a1 > aV
then
return true
end
local Z = aW[ae.rbc_preset]
local _ = workspace.Toys:FindFirstChild(Z)
local a2 = if _ then _:FindFirstChild"Platform"else nil
if not _ or not a2 or not a2:IsA"BasePart"then
aX = math.huge
return true
end
local a3 = as.GetCooldown(Z, _, a_)
if a3 > 0 then
aX = Y + math.min(a3, 60)
return true
end
if not as.DoToy(Z, { Instance = _, Position = a2.Position }) and not aZ.Cancelled then
aX = os.clock() + 120
end
return false
end
local aZ = 0
local function a_(a0, a1)
local a2 = ay.RoundStartedAt
local a3 = os.clock()
if
not ae.rbc_stacker
or a1 < ae.rbc_stacker_round
or a3 < aZ
or not a2
or a3 - a2 > aV
then
return true
end
aZ = a3 + 30
local Y, Z = at.Next()
local _ = if Y then workspace.Toys:FindFirstChild"Sticker Stack"else nil
local a4 = if _ then _:FindFirstChild"Platform"else nil
if not Y or not a4 or not a4:IsA"BasePart"then
return true
end
r(`Activating the Sticker Stack with {Z}`)
if al(a4.Position, "Sticker Stack") then
aj.Event.StickerStackActivate(Y)
aZ = os.clock() + 60
elseif not a0.Cancelled then
aZ = os.clock() + 120
end
return false
end
local a0 = 3
local a1 = 0
local a2 = -math.huge
local function a3(a4, Y, Z)
if a1 ~= a4 or os.clock() - a2 >= a0 then
a1 = a4
a2 = os.clock()
r(Z)
ak.RoboBearRoundEnd(Y)
end
p(b)
return false
end
local function a4(
Y,
Z,
_
)
local a5 = _.ActiveQuest
if not a5 or #a5.Tasks == 0 then
return false
end
local a6 = _.Round
if ae.rbc_quit_at_round and ap.Completed(_, false) >= ae.rbc_disable_at_round_min then
return a3(a6, true, "Quitting RBC")
end
local a7 = ay.RoundStartedAt
local a8 = if ae.rbc_gold_cog
and a6 <= ae.rbc_gold_cog_max
and a7
and os.clock() - a7 < e
then aE"Golden Cogmower"
else nil
local a9 = aj.QuestProgress(a5.Tasks, Z)
W(a5, a9, a6)
if not a8 and ap.QuestDone(a5, a9) then
return a3(a6, false, `Finishing RBC round {a6}`)
end
if
not X(a6)
or not aY(Y, Z, a6)
or not a_(Y, a6)
or not aU(Y, a5, a9)
then
return false
end
local ba = a8
or S(a5, a9, a6)
or ap.ChooseField(a5, a9, ae.rbc_preset, aF())
if not ba then
q"No unlocked field works for this quest"
return false
end
an.Farm(ba)
if ae.rbc_mask and a6 >= ae.rbc_mask_min_round then
Y.SkipMask = true
end
for bb, bc in a5.Tasks do
local bd = a9[bb]
if (bc.Type == "Collect Tokens" or bc.Type == "Make Honey") and not (bd and bd[1] >= 1) then
Y.LootTreats = true
break
end
end
Y.RoundRBC = a6
if ae.rbc_materials and a6 >= ae.rbc_materials_min then
ac.EnabledTasks.materials = true
end
if ae.rbc_goo_method == "Gumdrops" then
for bb, bc in a5.Tasks do
local bd = a9[bb]
if bc.Type == "Collect Goo" and not (bd and bd[1] >= 1) then
Y.Gumdrops = true
ac.EnabledTasks.materials = true
break
end
end
end
r(if a8 then `RBC round {a6}: Golden Cogmower in {ba}` else `RBC round {a6}: {ba}`)
return "farm"
end
ac.Add("rbc", function(a5)
local a6 = aj.Cache()
local a7 = ap.Active(a6)
local a8 = if a7 and a7.RoundState ~= "Lost" then a7 else nil
if a8 and not aA and a8.Round <= 1 then
az.Record()
end
aA = a8 ~= nil
local a9 = os.clock()
if ay.Phase then
k = 0
elseif ay.Answer then
ay.Answer = nil
k = math.min(k, a9 + b)
end
if a9 < k then
return l
end
if ay.Phase == "end" then
if a9 - ay.PhaseAt < aC then
return false
end
ap.ClearMenu()
r"RBC is over, claiming the rewards"
ak.RoboBearClaimRewards()
aj.CloseRBCPrompt()
p(3)
return false
end
local ba = ay.Phase ~= nil or s()
local bb = ae.rbc_disable_at_round_min
local bc = a8 ~= nil and not ba and ap.Running(a8)
local bd = a8 ~= nil and ap.Completed(a8, ba) >= bb
if
bd
and not bc
and not ay.Starting
and ae.rbc_disable_at_round
and not ae.rbc_quit_at_round
then
q(`Finished round {bb}, turned Auto RBC off`)
ad.Set("rbc_enabled", false)
return true
end
if ba then
if not ay.Phase and not ap.Recover(a9) then
local Y = o or a9
o = Y
local Z = if ay.Sent then f * 6 else f
if a9 - Y > Z then
q"Pick this one yourself, Auto RBC continues from the next menu"
end
return a9 - Y > g
end
o = nil
if not a8 or a9 - ay.PhaseAt < aC then
return false
end
local Y = ay.Phase
if Y == "quest" then
aG(a8)
elseif Y == "bee" then
aL(a6, a8)
elseif Y == "upgrade" then
aN(a6, a8, bd)
end
return false
end
o = nil
if ay.Starting then
if a9 - ay.StartedAt < c then
return false
end
ay.Starting = nil
end
if aj.IsPlayerFrozen() then
return false
end
if a8 and bc then
return a4(a5, a6, a8)
end
if a8 then
return if aQ(a6)
then false
else aS(`RBC round {a8.Round} is over, starting the next one`)
end
local Y = ae.rbc_daily
if Y > 0 and az.Count() >= Y then
local Z = ag.Console
if not aB then
aB = true
Z.Log(`Auto RBC did {az.Count()} today, the next one is tomorrow`)
end
return true
elseif a5.Stay and Y > 0 then
return true
end
aB = false
if t() then
q"Keep or replace your amulet first, then Auto RBC starts the next challenge"
return true
end
if not table.find(a6.Quests.Completed, "Robo1") then
q(`{ah.Name} hasn't done the Repairing Robo Bear quest, it needs one of each drive`)
return true
end
if (a6.Eggs.RoboPass or 0) <= 0 then
if aO(a6) then
return false
end
q(`{ah.Name} has no Robo Passes, Auto RBC starts once there is one`)
return true
end
return aS"Starting RBC"
end)
local function a5()
k, m, aX = 0, 0, 0
n = nil
ay.Starting = nil
ay.Attempts = 0
aR = 0
ac.Cancel("rbc", ae.rbc_enabled, ag.Task1, "Cancelled", true)
end
a5()
ad.OnChange("rbc_enabled", a5)
ad.OnChange("rbc_preset", function()
aX = 0
end)
return nil
end a.eh=function()local ab=a.cache.eh if not ab then ab={c=aa()}a.cache.eh=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.c3().Move
local ae = a.cS().MultiJump
local af = a.d8()
local ag = a.T()
local ah = a.dY()
local ai = a.dF()
local aj = a.b()
.WaitWhile
local ak = 3
local al = 500
local function am(an)	local ao, ap = ab.Root.Position, an.Position
local aq, ar = ao.X - ap.X, ao.Z - ap.Z
return ao.Y >= ap.Y and ao.Y < ap.Y + 10 and aq * aq + ar * ar <= 81
end
local function an(ao)
local ap = ao.Position.Y + ao.Size.Y / 2
return { X = ao.Position.X, Y = ap, Z = ao.Position.Z, Half = math.min(ao.Size.X, ao.Size.Z) / 2 }
end
local function ao(ap)
local aq = {}
for ar, as in ai.Steps() do
aq[ar] = an(as)
end
if #aq == 0 then
return "the steps on the mushroom are gone. Hide Decorations removed them before this version, join a new server"
end
local ar = ab.Humanoid
local as, at = ah.Jump(ar.JumpPower, workspace.Gravity, ar.WalkSpeed)
local au = an(ap)
local av = ""
for aw = 1, ak do
local ax = ab.Root.Position
local ay = ax.Y - ar.HipHeight - ab.Root.Size.Y / 2
local az = { X = ax.X, Y = ay, Z = ax.Z, Half = 0 }
local aA = ah.Climb(aq, az, au, as, at)
if not aA then
return string.format(
"no way up from %d studs below him over %d steps, a jump is %.1f high and %.0f far",
au.Y - ay,
#aq,
as,
at
)
end
local aB = true
for aC, aD in aA do
local aE = aq[aD]
if not ae(Vector3.new(aE.X, aE.Y + 3, aE.Z)) then
aB = false
av = `missed jump {aC} of {#aA + 1}`
break
end
task.wait(0.15)
end
if aB and ae(ap.Position + Vector3.new(0, 3, 0)) then
aj(function()
return not ac.Cancelled and not am(ap)
end, 1.5)
end
if am(ap) then
return nil
elseif aB then
av = "missed the last jump"
end
if ac.Cancelled or not af(ap.Position, "Stick Bug") then
return av
end
end
return av
end
return function(ap, aq)
local ar = aq.Position
if ap == "Stick Bug" then
if not af(ar, ap) then
return false, "no way to the mushroom"
elseif am(aq) then
return true, nil
end
local as = ao(aq)
return as == nil, as
elseif ap == "Gummy Bear" and (ab.Root.Position - ar).Magnitude > al then
if (ag.Cache().Eggs.Gumdrops or 0) <= 0 then
return false, nil
end
return ad(ar, "Gummy Mask"), nil
end
return ad(ar, ap), nil
end
end a.ei=function()local ab=a.cache.ei if not ab then ab={c=aa()}a.cache.ei=ab end return ab.c end end do local function aa()a.g()
local ac = a.u()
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
end a.ej=function()local ab=a.cache.ej if not ab then ab={c=aa()}a.cache.ej=ab end return ab.c end end do local function aa()
local ab = 8
local ac = 4
local ad, ae = 1.5, 0.15
local af = 3
local ag = 4
local function ah(ai, aj, ak)
local al, am = aj.X - ai.X, aj.Z - ai.Z
local an, ao = ak.X - ai.X, ak.Z - ai.Z
local ap = al * al + am * am
local aq = if ap > 0 then math.clamp((an * al + ao * am) / ap, 0, 1) else 0
local ar, as = an - al * aq, ao - am * aq
return math.sqrt(ar * ar + as * as)
end
local function ai(aj, ak, al, am, an)
local ao, ap, aq, ar = aj.X, aj.Z, al.X, al.Z
local as, at = math.huge, 0
for au = 1, ad / ae do
local av, aw = ak.X - ao, ak.Z - ap
local ax = math.sqrt(av * av + aw * aw)
local ay = math.min(an.Speed * ae, ax)
if ax > 0.01 then
ao, ap = ao + av / ax * ay, ap + aw / ax * ay
end
local az, aA = ao - aq, ap - ar
local aB = math.sqrt(az * az + aA * aA)
local aC = math.min(an.Follow * ae, aB)
if aB > 0.01 then
aq, ar = aq + az / aB * aC, ar + aA / aB * aC
end
at = aB - aC
as = math.min(as, at)
end
return math.min(as, am) * af + math.min(at, am * 1.5)
end
local function aj(
ak,
al,
am,
an,
ao,
ap,
aq
)
local ar, as = math.max(an.X / 2 - ac, 0), math.max(an.Z / 2 - ac, 0)
local at= { X = ak.X, Z = ak.Z }
local au, av = -1, math.huge
for aw = am.X - ar, am.X + ar, ab do
for ax = am.Z - as, am.Z + as, ab do
local ay = { X = aw, Z = ax }
local az = ai(ak, ay, al, ao, ap)
local aA = ah(ak, ak, ay)
if az > au + 0.01 or az > au - 0.01 and aA < av then
at, au, av = ay, az, aA
end
end
end
if aq and ah(ak, ak, aq) >= 2 and ai(ak, aq, al, ao, ap) >= au - ag then
return aq
end
return at
end
local ak = 16
local al = 1
local function am(an, ao, ap, aq)
local function ar(as, at, au)
for av, aw in ao do
local ax, ay = as - aw.X, at - aw.Z
if ax * ax + ay * ay < (aw.Radius + au) ^ 2 then
return true
end
end
return false
end
if not ar(an.X, an.Z, 0) then
return nil
end
local as
local at = math.huge
for au = 1, ak do
local av = au / ak * 2 * math.pi
local aw, ax = math.cos(av), math.sin(av)
for ay = 2, 40, 2 do
local az, aA = an.X + aw * ay, an.Z + ax * ay
if math.abs(az - ap.X) > aq.X / 2 or math.abs(aA - ap.Z) > aq.Z / 2 or ay >= at then
break
elseif not ar(az, aA, al) then
as, at = { X = aw, Z = ax }, ay
break
end
end
end
return as
end
return { Closest = ah, Escape = aj, StepOut = am }
end a.ek=function()local ab=a.cache.ek if not ab then ab={c=aa()}a.cache.ek=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.b()
.RunService
local ae = a.ek()
local af = 3
local ag = 3
local ah, ai = 0.15, 12
local aj = 2
local ak= (setmetatable({}, { __mode = "k" }) )
local function al(am)
return os.clock() - (ak[am] or -math.huge) < aj
end
local function am(an, ao)
ak[an] = os.clock()
local ap, aq = ab.FieldPosition, ab.FieldSize
local ar = ab.Root
if not ap or not aq or ae.Closest(ar.Position, ar.Position, an.Position) >= ao then
return true
end
local as = os.clock()
local at = false
local au
local av = 0
while an.Parent and os.clock() - as < af and ab.Humanoid.Health > 0 and not ac.Cancelled do
local aw = ar.Position
if ae.Closest(aw, aw, an.Position) >= ao + ag then
break
end
local ax = os.clock()
if not au or ax >= av or ae.Closest(aw, aw, au) < 2 then
av = ax + ah
local ay = an.AssemblyLinearVelocity
au = ae.Escape(aw, an.Position, ap, aq, ao + ag, {
Speed = ab.Humanoid.WalkSpeed,
Follow = math.max(math.sqrt(ay.X * ay.X + ay.Z * ay.Z), ai),
}, au)
end
local ay = au
local az = Vector3.new(ay.X - aw.X, 0, ay.Z - aw.Z)
if az.Magnitude < 2 then
break
end
at = true
ab.Humanoid:Move(az.Unit, false)
ad.PreRender:Wait()
end
return not at
end
return { Away = am, Watched = al }
end a.el=function()local ab=a.cache.el if not ab then ab={c=aa()}a.cache.el=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.T()
local ai = a.u()
local aj = a.ei()
local ak = a.ds()
local al = a.ej()
local am = a.el().Away
local an = a.aS()
.Run
local ao = a.dZ()
local ap = a.dY()
local aq = a.c2()
local ar = a.dq()
local as = a.bw()
.FormatNum
local at = a.b()
local au = at.LocalPlayer
local av = at.WaitWhile
local aw = ao.Challenge
local ax, ay = 0.5, 2
local az = 20
local aA, aB = 600, 7200
local aC = 40
local aD = 22
local aE = 26
local aF, aG, aH = 0, 0, 0
local aI = 0
local aJ local aK= {}
local aL= {}
local aM= {}
local aN = false
local aO = 0
local aP local aQ
local function aR(aS)
local aT = af.Console
if aT then
aT.Event("Fight", aS)
end
end
local function aS()
return ah.StatTools.CheckIfRoboBearChallengeIsActive(ah.Cache()) == true
end
local function aT()
aN = false
table.clear(aM)
aR(`Stick Bug Challenge over: level {aw.Level}, score {as(aw.Score)}`)
local aU = aQ
aQ = nil
if aU and aO < ae.stick_deaths then
ak(aU, 25, 4)
return false
end
return true
end
local function aU()
aG = os.clock() + ax
aJ, aK = ao.Monsters()
if not ae.stick_totems or os.clock() < aH then
return
end
aH = os.clock() + ay
local aV = {}
for aW, aX in ao.Totems() do
local aY = aM[aX.Key]
if not aY or os.clock() - aY < aC then
table.insert(aV, aX)
end
end
aL = aV
end
local function aV()
local aW = os.clock()
if not ae.stick_start or aW < aF then
return true
end
aF = aW + az
if af.Boosting or aS() or not ar.Trip() then
return true
end
local aX = ao.FreeEntry()
if not aX or aX > 0 then
aF = aW + math.clamp(aX or aA, az, aA)
return true
end
local aY = workspace.NPCs:FindFirstChild(ao.NPC)
local aZ = if aY then aY:FindFirstChild"Platform"else nil
local a_ = if aY then aY:FindFirstChild"Available"else nil
if
not aY
or not aZ
or not aZ:IsA"BasePart"
or a_ and a_:IsA"BoolValue"and not a_.Value
then
return true
end
local a0 = af.Console
a0.Status(nil, "Going to Stick Bug for the free challenge")
local a1, a2 = aj(ao.NPC, aZ)
if not a1 then
if not ag.Cancelled then
aF = os.clock() + aB
aR(
`Could not get up to Stick Bug{if a2
then `: {a2}`
else ""}. Talk to him yourself, the script fights along then`
)
end
return false
end
aI += 1
aF = os.clock() + (if aI < 3 then aA else aB)
aq.Want(ao.NPC, ap.Choice)
ah.Button("NPCs", nil, au, aY)
av(function()
return not ag.Cancelled and not aq.Gui.Visible
end, 4)
return false
end
ac.Add("stick_bug", function(aW)
local aX = ao.Left()
if not aX then
if aN then
return aT()
end
return aV()
elseif not ae.stick_bug and not ae.stick_start or aS() then
return true
end
if not aN then
aN, aO, aP = true, 0, af.Character
aI = 0
aR(`Joining the Stick Bug Challenge, {math.floor(aX / 60 + 0.5)} minutes left`)
elseif aP ~= af.Character then
aP = af.Character
aO += 1
if aO == ae.stick_deaths then
aR(`Died {aO} times to Stick Bug, leaving this challenge alone`)
end
end
if aO >= ae.stick_deaths then
return true
end
if os.clock() >= aG then
aU()
end
local aY = ai.Find(af.Root.Position)
local aZ, a_= ap.Goal(
if aJ then ai.Find(aJ.Position) else nil,
aw.Target,
aL,
aX,
ae.stick_totems,
function(aZ)
return ai.FieldNames[aZ] == true
end
)
if not aZ then
return true
end
if af.FieldName ~= aZ then
ai.Set(aZ)
end
if not a_ then
aQ = aZ
end
local a0 = af.Console
a0.Status(
true,
if a_
then `Stick Bug: breaking a totem in {aZ}`
else `Stick Bug: level {aw.Level} in {aZ}, score {as(aw.Score)}`
)
if aY == aZ then
if a_ then
if not aM[a_.Key] then
aM[a_.Key] = os.clock()
aR(`Defense Totem in {aZ} ({a_.Name})`)
end
aW.Origin, aW.Range = a_.Position, aD
end
if aJ and not am(aJ, aE) then
return false
end
local a1 = if next(aK) then al(af.Root.Position, aZ, aK) else nil
if a1 then
af.Humanoid:Move(a1, false)
return false
end
an(aW, {
Skip = true,
Stingers = ae.stingers and ae.stingers_wl["Stick Bug"],
StarSaw = ae.starsaw and ae.starsaw_wl["Stick Bug"],
})
end
aW.Avoid = if next(aK) then aK else nil
aW.AvoidMobs = aW.Avoid ~= nil or nil
aW.SkipConvert = not ae.stick_convert or nil
aW.SkipSprinklers = true
return "farm"
end)
local function aW()
aF, aG = 0, 0
local aX = ae.stick_bug or ae.stick_start
ac.Cancel("stick_bug", aX, af.Task1, "Cancelled", true)
end
aW()
for aX, aY in { "stick_bug", "stick_start" } do
ad.OnChange(aY, aW)
end
return nil
end a.em=function()local ab=a.cache.em if not ab then ab={c=aa()}a.cache.em=ab end return ab.c end end do local function aa()
return nil
end a.en=function()local ab=a.cache.en if not ab then ab={c=aa()}a.cache.en=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.u()
local ae = a.bq()
ab.Add("field_boost", function()
local af = ae.HoldField()
if not af then
return true
end
ad.Farm(af)
local ag = ac.Console
ag.Status(true, `Farming boosted {af}`)
return "farm"
end)
ab.EnabledTasks.field_boost = true
return nil
end a.eo=function()local ab=a.cache.eo if not ab then ab={c=aa()}a.cache.eo=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.T()
local af = a.dq()
local ag = a.ea()
local ah = { "Red Field Booster", "Blue Field Booster", "Field Booster" }
local ai = 5
local aj = 0
local ak = false
local al= {}
local function am()
if
not ad.toys_enabled
or not ad.boosters_enabled
or not ad.boosters_farm
then
return false
elseif os.clock() < aj then
return ak
end
aj = os.clock() + ai
ak = false
local an = ae.Cache()
for ao, ap in ah do
local aq = if ad.boosters_allowed[ap] then workspace.Toys:FindFirstChild(ap) else nil
if aq and ag.GetCooldown(ap, aq, an) <= 0 then
ak = ak or not al[ap]
else
al[ap] = nil
end
end
return ak
end
ab.Add("errands", function(an)
local ao = am()
if not af.Allowed(ao) then
an.Stay = true
elseif ao then
for ap, aq in ah do
al[aq] = ad.boosters_allowed[aq] or nil
end
ak = false
end
return true
end)
ab.EnabledTasks.errands = true
ac.OnChange("errands_go", af.Go)
for an, ao in { "toys_enabled", "quest_enabled", "planters_enabled", "rbc_enabled", "ant" } do
ac.Subscribe(ao, function(ap, aq)
if ap == true and not aq then
af.Go()
end
end)
end
return nil
end a.ep=function()local ab=a.cache.ep if not ab then ab={c=aa()}a.cache.ep=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.u()
local ag = a.dM()
local ah = a.bw()
.FormatTime
local ai local aj
local function ak()
local al = ae.Console
if ai and al then
al.Log(`The anomaly in the {ai} is over{if aj then `, it reached level {aj}` else ""}`)
end
ai, aj = nil, nil
end
ab.Add("anomaly", function()
local al, am = ag.Current()
if ai and ai ~= al then
ak()
end
if not al or not af.FieldNames[al] or ag.InRoboBear() then
if not al and not ad.anomaly_farm then
ab.EnabledTasks.anomaly = nil
end
return true
end
local an = ae.Console
if not ai then
ai = al
an.Log(`Anomaly in the {al}, going there`)
end
aj = ag.Level(al) or aj
af.Farm(al)
an.Status(
true,
`Farming the anomaly in {al}{if aj then `, level {aj}` else ""}, {ah(am)} left`
)
return "farm"
end)
ag.Start()
local function al()
ab.Cancel("anomaly", ad.anomaly_farm, ae.Task1, "Cancelled", true)
end
ac.OnChange("anomaly_farm", al)
ac.OnChange("anomaly_fields_bl", al)
al()
return nil
end a.eq=function()local ab=a.cache.eq if not ab then ab={c=aa()}a.cache.eq=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.T()
local ai = a.L().Items
local aj = a.u()
local ak = a.bq()
local al = a.X()
local am = a.d8()
local an = a.ea()
local ao = a.dq()
local ap = a.c3().FarmParticle
local aq = a.aS()
.Run
local ar = a.R()
local as = a.b()
local at = as.LocalPlayer
local au = as.WaitWhile
local av = "Ant Field"
local aw = "Ant Challenge"
local ax = 20
local ay = 5
local az = 600
local aA = 300
local aB = 310
local aC = 15
local aD = 8
local aE = 5
local aF = 0
local aG = 0
local aH = -math.huge
local aI
local function aJ()
if ah.GetBuffInfo(aw) then
return true
end
return os.clock() - aH < aB and aj.Find(af.Root.Position) == av
end
local function aK()
if not ae.quest_enabled or not ae.quest_ants then
return false
end
al.Refresh()
for aL, aM in al.State.Priority do
if aM.Type == "Ant" then
return true
end
end
return false
end
local function aL(aM)
local aN = workspace.Toys:FindFirstChild(aM)
local aO = if aN then aN:FindFirstChild"Platform"else nil
return aN, if aO and aO:IsA"BasePart"then aO else nil
end
local function aM()
local aN, aO = aL"Ant Pass Dispenser"
aG = os.clock() + aA
if not aN or not aO or an.GetCooldown("Ant Pass Dispenser", aN, ah.Cache()) > 30 then
return false
end
return an.DoToy("Ant Pass Dispenser", { Instance = aN, Position = aO.Position })
end
local function aN()
local aO, aP = aL"Ant Challenge"
if not aO or not aP then
aF = os.clock() + az
return true
end
local aQ = af.Console
aQ.Status(nil, "Starting the Ant Challenge")
if not am(aP.Position, "Ant Challenge") then
if not ag.Cancelled then
aF = os.clock() + az
end
return false
end
aj.Include(av)
aH = os.clock()
ah.Button("Toys", false, at, aO)
au(function()
return not ag.Cancelled and not aJ()
end, 10)
if not aJ() and not ag.Cancelled then
aH = -math.huge
aF = os.clock() + az
aQ.Warn"The Ant Challenge did not start"
end
return false
end
local function aO()
local aP= {}
for aQ in ai.Mob do
if string.find(aQ.Name, "Ant", 1, true) then
local aR = aQ:FindFirstChild"HumanoidRootPart"
if aR and aR:IsA"BasePart"then
aP[aR] = if string.find(aQ.Name, "Giant", 1, true) then aC else aD
end
end
end
for aQ in ai.AntFire do
if aQ:IsA"BasePart"then
aP[aQ.Position] = aE
end
end
return if next(aP) then aP else nil
end
local function aP(aQ)
local aR = af.Console
aR.Status(true, "Ant Challenge")
aj.Include(av)
if af.FieldName ~= av then
aj.Set(av)
end
local aS = af.FieldPosition
if aj.Find(af.Root.Position) ~= av then
ap(aS, 8)
return false
end
aq(aQ, {
Skip = true,
Stingers = ae.stingers and ae.stingers_wl["Ant Challenge"],
StarSaw = ae.starsaw and ae.starsaw_wl["Ant Challenge"],
})
aQ.SkipConvert = true
aQ.SkipMask = true
aQ.SkipSprinklers = af.SprinklersField == av or nil
aQ.Avoid = aO()
return "farm"
end
ac.Add("ant_challenge", function(aQ)
if aJ() then
return aP(aQ)
end
if os.clock() < aF then
return true
end
aF = os.clock() + ay
local aR = ao.Trip()
if not aR or aR > 0 and aR == aI then
return true
end
local aS = ah.Cache()
if
af.Bees < ax
or ak.HoldField()
or ah.StatTools.CheckIfRoboBearChallengeIsActive(aS)
or not ae.ant and not aK()
then
return true
end
if (aS.Eggs.AntPass or 0) < 1 then
if ae.ant_buy_pass and os.clock() >= aG and (aS.Eggs.Ticket or 0) > 0 then
aM()
return false
end
return true
end
aI = aR
return aN()
end)
local function aQ()
aF, aG = 0, 0
ar()
local aR = ae.ant or ae.quest_enabled and ae.quest_ants
ac.Cancel("ant_challenge", aR, af.Task1, "Cancelled", true)
end
aQ()
ad.OnChange("ant", aQ)
ad.Subscribe("quest_ants", aQ)
ad.OnChange("ant_buy_pass", aQ)
ad.Subscribe("quest_enabled", aQ)
return nil
end a.er=function()local ab=a.cache.er if not ab then ab={c=aa()}a.cache.er=ab end return ab.c end end do local function aa()
return nil
end a.es=function()local ab=a.cache.es if not ab then ab={c=aa()}a.cache.es=ab end return ab.c end end do local function aa()
return nil
end a.et=function()local ab=a.cache.et if not ab then ab={c=aa()}a.cache.et=ab end return ab.c end end do local function aa()
return nil
end a.eu=function()local ab=a.cache.eu if not ab then ab={c=aa()}a.cache.eu=ab end return ab.c end end do local function aa()
return nil
end a.ev=function()local ab=a.cache.ev if not ab then ab={c=aa()}a.cache.ev=ab end return ab.c end end do local function aa()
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
local aE = math.huge
local aF = #az
local aG = 0
while aG < al.Horizon do
aG += ae
local aH = an * ae
while aF >= 1 and aH > 0 do
local aI = ai[az[aF] ]
local aJ, aK = aI.X - aA, aI.Z - aB
local aL = math.sqrt(aJ * aJ + aK * aK)
if aL <= aH then
aA, aB = aI.X, aI.Z
aH -= aL
aF -= 1
else
aA += aJ / aL * aH
aB += aK / aL * aH
aH = 0
end
end
local aI, aJ = aA - aC, aB - aD
local aK = math.sqrt(aI * aI + aJ * aJ)
aE = math.min(aE, aK)
if al.JumpX and al.JumpZ and aG <= ag then
aC += al.JumpX * ae
aD += al.JumpZ * ae
elseif aK > 1 then
local aL = math.min(al.BossSpeed * ae / aK, 1)
aC += aI * aL
aD += aJ * aL
end
end
local aH = math.sqrt((aA - aC) ^ 2 + (aB - aD) ^ 2)
local aI = math.min(aE, al.Keep) * 3
+ math.min(aH, al.Far)
- math.max(aH - al.Far, 0) * 0.5
+ ai[ax].Open * al.Open
if aI > at + 0.5 then
as = ax
at = aI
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
end a.ew=function()local ab=a.cache.ew if not ab then ab={c=aa()}a.cache.ew=ab end return ab.c end end do local function aa()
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
end a.ex=function()local ab=a.cache.ex if not ab then ab={c=aa()}a.cache.ex=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.L().Items.TokensIdMap
local ae = a.ex().Pick
local af = a.bs()
local ag = a.bt()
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
or at and not at(aw, av, au)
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
end a.ey=function()local ab=a.cache.ey if not ab then ab={c=aa()}a.cache.ey=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = ac.Context
local ae = a.k().State
local af = a.ew()
local ag = a.L().Items
local ah = a.aS()
.Run
local ai = a.ey()
local aj = a.c3().FarmParticle
local ak = a.b()
.RunService
local al= a.cW().Waypoints
local am = a.cW().Connections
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
local aE, aF = 1, math.huge
for aG, aH in al do
local aI = (aH - aB).Magnitude
if aI < aF then
aE = aG
aF = aI
end
end
if aF > az then
warn"Atlas BSS Plus: no known ground near the fight"
end
return { Start = aE, Radius = aC, WalkSpeed = aD }
end
local function aB(aC, aD, aE)
local aF = ay(aC)
local aG = al[aC.Start]
local aH = math.huge
for aI, aJ in aF do
local aK = math.abs(math.sqrt((aJ.X - aD.X) ^ 2 + (aJ.Z - aD.Z) ^ 2) - aE)
if aK < aH then
aG = Vector3.new(aJ.X, aJ.Y, aJ.Z)
aH = aK
end
end
return aG
end
local function aC(aD, aE, aF)
local aG = aF:FindFirstChild"HumanoidRootPart"or aF.PrimaryPart
if not aG or not aG:IsA"BasePart"then
return "gone"
end
local aH = ay(aD)
local aI = os.clock()
local aJ = 0
local aK
while aF.Parent and aG.Parent do
if ac.Humanoid.Health <= 0 then
return "died"
elseif ad.Cancelled or not ac.Active or not ae.autofarm then
return "stopped"
elseif os.clock() - aI > at then
return "gone"
end
local aL = os.clock()
local aM = ac.Root.Position
if aL >= aJ then
aJ = aL + an
local aN = aG.AssemblyLinearVelocity
local aO = math.sqrt(aN.X * aN.X + aN.Z * aN.Z)
local aP = aO > aD.WalkSpeed * 1.6
local aQ = aO < 2
aK = af.Step(aH, aM, aG.Position, {
Speed = ac.Humanoid.WalkSpeed,
BossSpeed = if aQ then 0 else aD.WalkSpeed,
JumpX = if aP then aN.X else nil,
JumpZ = if aP then aN.Z else nil,
Keep = if aQ then ao else ap,
Far = aq,
Horizon = ar,
Open = as,
})
local aR = ae.stingers and ae.stingers_wl[aE]
local aS = ae.starsaw and ae.starsaw_wl[aE]
if aR or aS then
ah(ad, { Skip = true, Stingers = aR, StarSaw = aS })
end
end
if aK then
local aN = Vector3.new(aK.X - aM.X, 0, aK.Z - aM.Z)
ac.Humanoid:Move(if aN.Magnitude > 1 then aN.Unit else Vector3.zero, false)
else
ac.Humanoid:Move(Vector3.zero, false)
end
ak.PreRender:Wait()
end
ac.Humanoid:Move(Vector3.zero, false)
return "won"
end
local function aD(aE)
local aF = os.clock()
local aG = aF
local aH= { Origin = aE, Range = aw, IgnoreHeight = true }
local aI= {}
while os.clock() - aF < au and os.clock() - aG < av do
if ac.Humanoid.Health <= 0 or ad.Cancelled then
return
end
local aJ= {}
for aK, aL in ag.Field do
for aM, aN in { "Token", "TreatToken", "BuffToken", "PriorityToken", "ItemToken", "Sticker", "TokenLink" } do
table.insert(aJ, { Bucket = (aL )[aN], Value = 1 })
end
end
local aK, aL, aM = ai(aH, aJ)
if aK and aL and aM then
aG = os.clock()
if not aj(aM, 4, aK, aL, true) then
if aI[aL] then
aK[aL] = nil
end
aI[aL] = true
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
end a.ez=function()local ab=a.cache.ez if not ab then ab={c=aa()}a.cache.ez=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.b()
local ai = ah.LocalPlayer
local aj = ah.WaitWhile
local ak = ah.RunService
local al = a.T()
local am = a.L().Items
local an = a.u()
local ao = a.dr().Farm
local ap = a.ds()
local aq = a.d8()
local ar = a.ez()
local as = a.ej()
local at = a.el().Away
local au = a.aS()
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
local aE = 600
local aF = 0
local aG= {}
local aH= {}
local function aI(aJ)
local aK = af.Console
local aL = (aG[aJ.Name] or 0) + 1
aG[aJ.Name] = aL
if aL >= ax then
aG[aJ.Name] = 0
aH[aJ.Name] = os.clock() + ay
aK.Warn(`Died to {aJ.Name} {ax} times, leaving it alone for an hour`)
else
aK.Warn("Died to", aJ.Name)
end
if af.Humanoid.Health <= 0 then
ai.CharacterAdded:Wait()
task.wait(1)
end
end
local function aJ(aK)
local aL = af.Console
local aM = al.MobTimeLeft(aK.Spawner)
if aM and aM > 0 then
aG[aK.Name] = 0
aL.Log("Killed", aK.Name)
else
aH[aK.Name] = os.clock() + az
aL.Warn(aK.Name, "got away")
end
end
local function aK(aL, aM, aN)
local aO = aL.Get()
for aP, aQ in aA do
if aO then
break
elseif not aq(ar.Entrance(aM, aN.Position, aQ), aL.Name) then
if not ag.Cancelled then
aH[aL.Name] = os.clock() + az
local aR = af.Console
local aS = af.Root.Position
local aT = math.floor((aS - aN.Position).Magnitude)
aR.Warn(
`Could not reach {aL.Name}, stopped {aT} studs away at {math.floor(aS.X)}, {math.floor(aS.Y)}, {math.floor(
aS.Z
)}`
)
end
return false
end
aj(function()
return not aL.Get() and not ag.Cancelled
end, aB)
aO = aL.Get()
end
if not aO then
if not ag.Cancelled then
aH[aL.Name] = os.clock() + az
end
return false
end
local aP = ar.Fight(aM, aL.Name, aO)
if aP == "died" then
aI(aL)
elseif aP ~= "stopped" then
aJ(aL)
ar.LootAround(af.Root.Position)
end
return false
end
local function aL(aM, aN)
an.Set(aN)
local aO = os.clock()
local aP = aM.Get() ~= nil
while os.clock() - aO < aE and ak.Heartbeat:Wait() do
if af.Humanoid.Health <= 0 then
aI(aM)
return false
elseif ag.Cancelled or not af.Active or not ae.autofarm then
return false
end
local aQ = aM.Get()
if aQ then
aP = true
elseif aP then
aJ(aM)
ap(aN, 30, 4)
return false
elseif an.Find(af.Root.Position) == aN and os.clock() - aO > 90 then
aH[aM.Name] = os.clock() + az
return false
end
local aR= {}
local aS = os.clock()
for aT, aU in am.CrabCoconut do
if aU.End > aS then
aR[aT] = aD
end
end
local aT = an.Find(af.Root.Position) == aN
local aU = if aT then as(af.Root.Position, aN, aR) else nil
if aU then
af.Humanoid:Move(aU, false)
continue
end
local aV = if aQ then aQ:FindFirstChild"HumanoidRootPart"else nil
if aV and aV:IsA"BasePart"then
if aT and not at(aV, aC) then
continue
end
aR[aV] = aC
au(ag, {
Skip = true,
Oil = ae.crab_oil,
Stingers = ae.stingers and ae.stingers_wl[aM.Name],
})
end
ao{
SkipConvert = true,
SkipSprinklers = true,
SkipMats = true,
Avoid = if next(aR) then aR else nil,
}
if ag.Cancelled and af.Humanoid.Health > 0 then
return false
end
end
return false
end
ac.Add("bosses", function()
local aM = os.clock()
if aM < aF then
return true
end
aF = aM + aw
for aN, aO in av do
if
not ad.Values[aO.Setting]
or af.Bees < aO.Bees
or aM < (aH[aO.Name] or 0)
or not aO.Get() and not al.IsMobReady(aO.Spawner)
then
continue
end
local aP = workspace:FindFirstChild"MonsterSpawners"
local aQ = if aP then aP:FindFirstChild(aO.Spawner) else nil
if not aQ or not aQ:IsA"BasePart"then
aH[aO.Name] = aM + az
continue
end
local aR = af.Console
aR.Status(nil, "Fighting", aO.Name)
aF = 0
if aO.Place then
return aK(aO, aO.Place, aQ)
elseif aO.Field and an.FieldNames[aO.Field] then
return aL(aO, aO.Field)
end
end
return true
end, { "Passive", "Stay" })
local function aM()
aF = 0
table.clear(aH)
local aN = ae.king_beetle or ae.tunnel_bear or ae.crab
ac.Cancel("bosses", aN, af.Task1, "Cancelled", true)
end
aM()
for aN, aO in av do
ad.OnChange(aO.Setting, aM)
end
return nil
end a.eA=function()local ab=a.cache.eA if not ab then ab={c=aa()}a.cache.eA=ab end return ab.c end end do local function aa()
return nil
end a.eB=function()local ab=a.cache.eB if not ab then ab={c=aa()}a.cache.eB=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.T()
local ah = a.L().Items
local ai = a.ea()
local aj = a.ez()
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
end, { "Passive", "Stay" })
local function au()
as = 0
ab.Cancel("snowbear", ad.snowbear, ae.Task1, "Cancelled", true)
end
au()
ac.OnChange("snowbear", au)
return nil
end a.eC=function()local ab=a.cache.eC if not ab then ab={c=aa()}a.cache.eC=ab end return ab.c end end do local function aa()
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
for al, am in ah do
local an = am / (ai[al] / ab + ac * am)
if al == ag then
an *= ad
end
if an > ak or an == ak and aj and al < aj then
aj = al
ak = an
end
end
return aj
end
return { Choose = ae }
end a.eD=function()local ab=a.cache.eD if not ab then ab={c=aa()}a.cache.eD=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.T()
local ai = a.u()
local aj = a.ea()
local ak = a.aS()
.Run
local al = a.eD()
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
ay.SkipConvert = true
ay.SkipSprinklers = true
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
end a.eE=function()local ab=a.cache.eE if not ab then ab={c=aa()}a.cache.eE=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.T()
local ai = a.L().Items
local aj = a.u()
local ak = a.ea()
local al = a.eD()
local am = "Gummy Beacon"
local an = 15
local ao = 300
local ap = 0.5
local aq = 9
local ar = { "Goo Ghost", "Slime" }
local as, at = 0, 0
local au= {}
local function av()
at = os.clock() + ap
table.clear(au)
local aw = af.Root.Position
for ax in ai.Mob do
local ay = false
for az, aA in ar do
ay = ay or string.find(ax.Name, aA, 1, true) ~= nil
end
local az = if ay and ax.Parent then ax:FindFirstChild"HumanoidRootPart"else nil
local aA = if az and az:IsA"BasePart"then aj.Find(az.Position) else nil
if az and az:IsA"BasePart"and aA and aj.FieldNames[aA] then
if not ae.gummy_beacon_fields_bl[aA] then
table.insert(
au,
{ Name = ax.Name, Field = aA, Distance = (az.Position - aw).Magnitude, Part = az }
)
end
end
end
end
local function aw()
local ax = workspace.Toys:FindFirstChild(am)
local ay = if ax then ax:FindFirstChild"Platform"else nil
if not ax or not ay or not ay:IsA"BasePart"then
as = os.clock() + ao
return true
end
local az = ak.GetCooldown(am, ax, ah.Cache())
if az > 0 then
as = os.clock() + math.min(az, ao)
return true
end
if not ak.DoToy(am, { Instance = ax, Position = ay.Position }) and not ag.Cancelled then
as = os.clock() + ao
end
return false
end
ac.Add("gummy", function(ax)
if ae.gummy_beacon then
if os.clock() >= at then
av()
end
local ay = al.Choose(au , af.FieldName)
if ay then
if af.FieldName ~= ay then
aj.Set(ay)
end
local az = af.Console
az.Status(true, `Gummy Invasion: {#au} left, fighting in {ay}`)
local aA= {}
for aB, aC in au do
if aC.Field == ay then
aA[aC.Part] = aq
end
end
ax.Avoid = aA
ax.SkipConvert = true
ax.SkipSprinklers = true
return "farm"
end
end
if not ae.gummy_beacon_activate or os.clock() < as then
return true
end
as = os.clock() + an
return aw()
end)
local function ax()
as, at = 0, 0
local ay = ae.gummy_beacon or ae.gummy_beacon_activate
ac.Cancel("gummy", ay, af.Task1, "Cancelled", true)
end
ax()
for ay, az in { "gummy_beacon", "gummy_beacon_activate", "gummy_beacon_fields_bl" } do
ad.OnChange(az, ax)
end
return nil
end a.eF=function()local ab=a.cache.eF if not ab then ab={c=aa()}a.cache.eF=ab end return ab.c end end do local function aa()
return nil
end a.eG=function()local ab=a.cache.eG if not ab then ab={c=aa()}a.cache.eG=ab end return ab.c end end do local function aa()
local ab = 5
local ac = 150
local function ad(ae, af, ag)
if af then
return af < ag
end
return not ae
end
local function ae(
af,
ag,
ah,
ai,
aj,
ak,
al,
am
)
if af["Micro Converter"] and ag > ah and ai >= ab then
return "micro", nil
end
local an
if af["Ticket Converters"] then
for ao, ap in aj do
if
ap.Ready
and ak - ap.Cost >= al
and ap.Distance <= am + ac
and (not an or ap.Distance < an.Distance)
then
an = ap
end
end
end
return if an then "ticket" else nil, an
end
local af = 3600
local ag = 40
local function ah(ai, aj)
local ak = (ai - (aj or 0)) % af
return af - ak
end
local function ai(aj, ak, al)
local am = ah(aj, ak)
return am <= al or am >= af - ag
end
return { EXTRA_WAY = ac, Choose = ae, MayUseMicro = ad, MondoIn = ah, WaitForMondo = ai }
end a.eH=function()local ab=a.cache.eH if not ab then ab={c=aa()}a.cache.eH=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.b()
local ah = ag.RunService
local ai = ag.LocalPlayer
local aj = a.L().Items
local ak = a.u()
local al = a.dr().Farm
local am = a.ds()
local an = a.eH().WaitForMondo
local ao = a.h()
local ap = "Mountain Top Field"
local aq = 900
local ar = 25
local as = 3
local at
local au = 0
local av = 0
local function aw(ax)
if at ~= ax then
at = ax
au = os.clock()
av = 0
end
return aq - (os.clock() - au) <= ad.mondo_time * 60
end
local ax
local function ay()
if
not ad.mondo_prep
or ad.mondo_time < 15
or (ae.Bees or 0) < ar
or ax and workspace:GetServerTimeNow() - ax < 600
or not an(workspace:GetServerTimeNow(), ax, ad.mondo_prep_time)
then
return true
end
if ae.FieldName ~= ap then
ak.Set(ap)
end
local az = ae.Console
az.Status(nil, "Waiting for Mondo Chick")
af.SkipConvert = true
af.SkipSprinklers = true
return "farm"
end
local az = workspace.Monsters
ao.Add(
"mondo_spawn",
az.ChildAdded:Connect(function(aA)
if string.find(aA.Name, "Mondo Chick", 1, true) then
ax = workspace:GetServerTimeNow()
end
end)
)
ab.Add("mondo", function(aA)
local aB = aj.Mondo
if not aB then
return ay()
end
if not aB.Parent or (ae.Bees or 0) < ar or not aw(aB) or av >= as then
return true
end
local aC = ae.Console
aC.Status(nil, "Killing Mondo Chick")
ak.Set(ap)
while aB.Parent and ah.Heartbeat:Wait() do
if ae.Humanoid.Health == 0 then
av += 1
aC.Warn(
if av < as then "Died to Mondo Chick" else "Died to Mondo Chick too often, leaving it alone"
)
ai.CharacterAdded:Wait()
task.wait(1)
return false
end
al{ SkipConvert = true }
if af.Cancelled then
return false
end
end
local aD = os.clock() - au < aq - 5
if aD then
aC.Log"Mondo Chick is dead"
if ad.mondo_loot then
am(ap, 40, 4)
end
end
return false
end)
local function aA()
ab.Cancel("mondo", ad.mondo, ae.Task1, "Cancelled", true)
end
aA()
ac.OnChange("mondo", aA)
return nil
end a.eI=function()local ab=a.cache.eI if not ab then ab={c=aa()}a.cache.eI=ab end return ab.c end end do local function aa()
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
end a.eJ=function()local ab=a.cache.eJ if not ab then ab={c=aa()}a.cache.eJ=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.u()
local ag = a.L().Items
local ah = a.c3()
local ai = a.eJ()
local aj = a.h()
local ak = a.T()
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
ab.Add("vicious", function(at)
local au = os.clock()
local av = am
if av and au < an and af.Find(ae.Root.Position) == av.field then
af.Set(av.field)
at.NoFarm = true
at.SkipFlower = true
at.SkipConvert = true
at.SkipSprinklers = true
at.SkipMats = true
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
at.SkipConvert = true
at.SkipSprinklers = true
at.SkipMats = true
at.SkipMask = true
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
ab.Cancel("vicious", ad.vicious, ae.Task1, "Cancelled", true)
end
ac.Subscribe("vicious", at)
at()
return nil
end a.eK=function()local ab=a.cache.eK if not ab then ab={c=aa()}a.cache.eK=ab end return ab.c end end do local function aa()
return a.ef()"windy"end a.eL=function()local ab=a.cache.eL if not ab then ab={c=aa()}a.cache.eL=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.u()
local ah = a.L().Items
local ai = a.h()
local aj = a.T()
.Events
local ak = a.el().Away
local al = a.eL()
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
ac.Add("windy", function(ay)
local az = os.clock()
ay.SkipConvert = true
ay.SkipSprinklers = true
ay.SkipMats = true
local aA = as
if aA and az < at then
if af.FieldName ~= aA then
ag.Set(aA)
end
ay.NoFarm = true
ay.SkipFlower = true
return "farm"
end
as = nil
local aB = if az >= aw
and not (ae.windy_degrade and al.Count() >= ae.windy_max_kills)
then ax()
else nil
if not aB then
au = nil
ay.SkipConvert = nil
ay.SkipSprinklers = nil
ay.SkipMats = nil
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
ac.Cancel("windy", ae.windy, af.Task1, "Cancelled", true)
end
ay()
ad.Subscribe("windy", ay)
return nil
end a.eM=function()local ab=a.cache.eM if not ab then ab={c=aa()}a.cache.eM=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k().State
local ae = a.i()
local af = ae.Context
local ag = a.L().Items
local ah = ag.Sprout
local ai = a.b()
local aj = ai.Lighting
local ak = ai.RunService
local al = ai.WaitWhile
local am = a.s()
local an = am.Cache
local ao = a.u()
local ap = ao.Find
local aq = ao.Set
local ar = a.c3()
local as = a.c0().Pathfind
local at = a.dr().Farm
local au = a.Y()
local av = a.k()
local aw = 0
local ax
local function ay()
local az = av.GetUpdateEvent"sprouts_left"
if az then
az(`Amount Left: {aw}`)
end
end
av.OnChange("sprouts_amount", function(az)
if type(az) == "number" and az >= 0 and az % 1 == 0 then
aw = az
ay()
if az > 0 and ad.sprouts_plant then
ac.EnabledTasks.sprouts = true
end
end
end)
local function az(aA)
for aB, aC in ah do
if aC.Field == aA then
return aB, aC
end
end
return nil, nil
end
local function aA()
if not ad.sprouts_plant or aw <= 0 or not au(ad.field) then
return false
end
if (an().Eggs.MagicBean or 0) <= 0 then
return false
end
local aB = ad.sprouts_plant_day
local aC = ad.sprouts_plant_night
local aD = aj.ClockTime < 19 and aj.ClockTime > 5
return not aB and not aC
or aC and not aD
or aB and aD
end
local function aB(aC, aD)
aq(aD.Field, true)
while aC.Parent and ak.Heartbeat:Wait() and not af.Cancelled do
at()
end
if af.Cancelled then
return false
end
ag.SproutLooting = true
af.Priority = 0
local aE = ag.Field[aD.Field]
local aF = aC ~= ax or ad.sprouts_collect
local aG = os.clock()
local aH, aI
local aJ= {
NoFarm = true,
}
while os.clock() - aG < 20 and ak.Heartbeat:Wait() do
if ae.Humanoid.Health == 0 then
task.wait(1)
af.Cancelled = nil
aG = os.clock()
continue
end
if af.Cancelled then
break
end
if aF then
local aK = next(aE.Sticker) ~= nil or next(aE.ItemToken) ~= nil
aJ.SkipFlower = aK
aJ.LootOnly = aK
aJ.IgnorePrioBuff = aK
aJ.IgnoreTokenLink = aK
if aK then
aH = os.clock()
elseif aH and os.clock() - aH > 2 then
break
end
at(aJ)
if af.Cancelled then
continue
end
end
if aI then
local aK, aL = az(aD.Field)
if aK and aL then
ag.SproutLooting = nil
ag.SproutCurrent = aK
ax = aK
local aM = ae.Console
aM.Status(nil, "Farming", aL.RarityName, "Sprout in", aL.Field)
return aB(aK, aL)
end
elseif ad.field ~= aD.Field or az(aD.Field) or not aA() then
if not aF then
break
end
else
local aK = an().PlayerActiveTimes["Magic Bean"]
if not aK or workspace:GetServerTimeNow() - aK > 5 then
aw -= 1
ay()
am.Event.PlayerActivesCommand{
Name = "Magic Bean",
}
local aL = ae.Console
aL.Log("Planting sprout in", aD.Field)
aG = os.clock()
aH = nil
aI = true
end
end
end
ag.SproutLooting = nil
return true
end
local function aC()
local aD = an()
local aE = aD.Eggs.MagicBean
if aE and aE > 0 then
local aF = ae.Console
aF.Status(nil, "Planting sprout in", ad.field)
aq(ad.field)
if ap(ae.Root.Position) ~= ad.field then
if not ar.GummyLeave() then
return false
end
if not as(ae.FieldPosition, ad.field) then
return false
end
end
local aG = aD.PlayerActiveTimes["Magic Bean"]
if aG and workspace:GetServerTimeNow() - aG < 5 then
al(function()
return not af.Cancelled and not az(ad.field)
end, 5)
ax = az(ad.field)
if ax or af.Cancelled then
return not af.Cancelled
end
end
aw -= 1
ay()
am.Event.PlayerActivesCommand{
Name = "Magic Bean",
}
al(function()
return not af.Cancelled and not az(ad.field)
end, 5)
ax = az(ad.field)
end
return not af.Cancelled
end
local function aD()
local aE
local aF, aG
local aH = ae.Root.Position
for aI, aJ in ah do
local aK = aJ.Field
local aL = aJ.Rarity
if
(
aK == ad.field
or ad.sprouts_enabled and not ad.sprouts_rarity_bl[aJ.RarityName]
)
and not (aK ~= ad.field and ad.sprouts_fields_bl[aK] or not au(aK))
then
local aM = aJ.Pos
local aN = aM.X - aH.X
local aO = aM.Z - aH.Z
local aP = aN * aN + aO * aO
if
not aF
or not aG
or aL > aF.Rarity
or aL == aF.Rarity and aP < aG
then
aE = aI
aF = aJ
aG = aP
end
end
end
return aE, aF
end
ac.Add("sprouts", function(aE)
if not next(ah) and not (ad.sprouts_plant and aw > 0) then
ac.EnabledTasks.sprouts = nil
return true
end
local aF = ag.SproutCurrent
local aG = if aF then ah[aF] else nil
local aH = aG == nil
if not aG then
aF, aG = aD()
ag.SproutCurrent = aF
end
if aF and aG then
if aH then
local aI = ae.Console
aI.Status(nil, "Farming", aG.RarityName, "Sprout in", aG.Field)
end
return aB(aF, aG)
end
return if aA() then aC() else true
end)
return nil
end a.eN=function()local ab=a.cache.eN if not ab then ab={c=aa()}a.cache.eN=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = ad.Context
local af = a.k().State
local ag = a.b()
.RunService
local ah = a.X()local ai = a.Z()
local aj = a.u().Set
local ak = a.dr().Farm
local al = a.L().Items
local am = al.Puffshroom
local an = al.PuffshroomSpore
local function ao(ap)
local aq = ad.Root.Position
local ar = ap.X - aq.X
local as = ap.Z - aq.Z
return ar * ar + as * as
end
local function ap(aq, ar)
if aq.Rarity ~= ar.Rarity then
return aq.Rarity > ar.Rarity
end
local as = ai.IsPriorityField(aq.Field)
local at = ai.IsPriorityField(ar.Field)
if as ~= at then
return as
end
if af.puffs_high_lvl_priority and aq.Level ~= ar.Level then
return aq.Level > ar.Level
end
return ao(aq.Pos) < ao(ar.Pos)
end
local function aq()
local ar
local as
for at, au in am do
if ai.IsAllowed(au) and (not as or ap(au, as)) then
ar = at
as = au
end
end
return ar, as
end
local function ar()
local as
local at
for au, av in an do
local aw = ao(au)
if (not at or aw < at) and ai.IsFieldAllowed(av.Field) then
as = av.Field
at = aw
end
end
return as
end
local function as(at)
local au= {
Origin = at.Pos,
SkipFlower = true,
NoFarm = true,
LootOnly = true,
IgnorePrioBuff = true,
IgnoreTokenLink = true,
}
local av = al.Field[at.Field]
local aw = os.clock() + 4
while not ae.Cancelled and os.clock() < aw and ag.Heartbeat:Wait() do
local ax = next(av.Sticker) ~= nil
au.Range = if ax then nil else 25
if ax or next(av.ItemToken) then
aw = os.clock() + 2
end
ak(au)
end
end
local function at(au, av)
local aw = ad.Console
aw.Status(nil, `Farming lvl {av.Level} {string.lower(av.RarityName)} puffshroom in {av.Field}`)
aj(av.Field, true)
local ax= {
OneSprinkler = av.Pos,
Origin = av.Pos,
Range = 25,
}
while au.Parent and not ae.Cancelled and ag.Heartbeat:Wait() do
ak(ax)
end
if ae.Cancelled then
return
end
al.PuffshroomLooting = true
as(av)
al.PuffshroomLooting = nil
end
ac.Add("puffshrooms", function()
if not next(am) and not next(an) then
ac.EnabledTasks.puffshrooms = nil
return true
end
if af.quest_enabled and af.quest_puffs then
ah.Refresh()
end
local au = al.PuffshroomCurrent
local av = if au then am[au] else nil
if not av then
au, av = aq()
al.PuffshroomCurrent = au
end
if au and av then
at(au, av)
return false
end
local aw = ar()
if aw then
aj(aw, true)
return "farm"
end
return true
end)
return nil
end a.eO=function()local ab=a.cache.eO if not ab then ab={c=aa()}a.cache.eO=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.L().Items
local af = a.s().GetBuffInfo
ab.Add("interrupt", function(ag)
local ah = ac.FarmingField
local ai = ac.Root
if not ah or (ai.Position - ah.Position).Magnitude > 200 then
return true
end
if
ad.scorching and (ae.Scorching and ae.Scorching >= 26 or af"Scorching Star Aura")
or ad.pop_star and af"Pop Star Aura"
or ad.gummy_star and af"Gummy Star Aura"
then
ag.Passive = true
return true
end
return true
end)
ab.EnabledTasks.interrupt = ad.scorching or ad.pop_star or ad.gummy_star or nil
return nil
end a.eP=function()local ab=a.cache.eP if not ab then ab={c=aa()}a.cache.eP=ab end return ab.c end end do local function aa()a.g()
local ac = a.L().Items.Mob
local ad = a.p()
local ae = a.k()
local af = ae.State
local ag = a.n()
local ah = a.o()
local ai = a.i()
local aj = ai.Context
local ak = a.b()
local al = ak.RunService.Heartbeat
local am = ak.LocalPlayer
local an = 0.6
local ao = 3
local ap = 0.8
local aq = 11
local ar = 14
local as = 3
local at= {}
local au= {}
local function av(aw)
local ax = aw:FindFirstChild"Target"
local ay = if ax and ax:IsA"ObjectValue"then ax.Value else nil
return ay ~= nil and ay.Name == am.Name
end
local function aw(ax)
local ay = ax:FindFirstChild"LookAt"
return ay ~= nil and ay:IsA"ObjectValue"and ay.Value ~= nil
end
local function ax(ay, az, aA)
local aB = ay:FindFirstChild"Config"
local aC = if aB then aB:FindFirstChild(az) else nil
return if aC and aC:IsA"NumberValue"then aC.Value else aA
end
local function ay(az)
local aA = az:FindFirstChild"MonsterType"
if aA and aA:IsA"StringValue"and aA.Value == "Mantis" then
return ap
end
return ax(az, "AttackDelay", ao)
end
local function az()
local aA = os.clock()
local aB = ai.Root.Position
local aC
for aD, aE in at do
local aF = aD:FindFirstChild"HumanoidRootPart"
local aG = aD:FindFirstChildOfClass"Humanoid"
if
aA - aE <= as
and aF
and aF:IsA"BasePart"
and (aF.Position - aB).Magnitude < 90
and not (aG and aG.Health <= 0)
then
local aH= aC or {}
aH[aF] = ax(aD, "AttackRadius", ar) + aq
aC = aH
end
end
return aC
end
local function aA()
for aB in at do
if not ac[aB] then
at[aB] = nil
au[aB] = nil
end
end
local aB = os.clock()
local aC = am:GetNetworkPing() + an
local aD = ad.InAir(ai.Character, ai.Humanoid)
local aE = false
local aF = false
for aG in ac do
if not av(aG) then
au[aG] = nil
continue
end
aF = aF or aB - (at[aG] or 0) > as
at[aG] = aB
local aH = au[aG]
if not aH and aw(aG) then
aH = aB + ay(aG)
end
if aH and not aD and aB >= aH - aC then
aE = true
aH = nil
end
au[aG] = aH
end
if aE then
ad.Jump()
end
local aG = aj.AvoidMobs and not az()
if aG or aF and not aj.SkipAvoidMobs then
ag.Cancel("avoid_mobs", true, ai.Task2, "Cancelled2")
end
end
ag.Add("avoid_mobs", function(aB)
local aC = az()
aB.Avoid = aC
aB.AvoidMobs = aC ~= nil
return true
end, { "NoField", "SkipAvoidMobs", "Avoid", "Origin" })
local function aB()
if af.avoid_mobs then
ag.EnabledTasks.avoid_mobs = true
ah.Add("avoid_mobs", function()
while al:Wait() do
if ai.Active and af.autofarm and ai.Humanoid.Health > 0 then
aA()
end
end
end)
else
ag.EnabledTasks.avoid_mobs = nil
ah.Cancel"avoid_mobs"
table.clear(at)
table.clear(au)
end
end
ae.OnChange("avoid_mobs", aB)
aB()
return {
GetAvoid = az,
IsChasing = av,
}
end a.eQ=function()local ab=a.cache.eQ if not ab then ab={c=aa()}a.cache.eQ=ab end return ab.c end end do local function aa()
local ab= {
Ladybug = "ladybug",
["Rhino Beetle"] = "beetle",
Spider = "spider",
Mantis = "mantis",
Scorpion = "scorpion",
Werewolf = "werewolf",
}
local ac= {
["Mushroom Field"] = { MushroomBush = "ladybug" },
["Clover Field"] = { ["Ladybug Bush"] = "ladybug", ["Rhino Bush"] = "beetle" },
["Strawberry Field"] = { ["Ladybug Bush 2"] = "ladybug", ["Ladybug Bush 3"] = "ladybug" },
["Blue Flower Field"] = { ["Rhino Cave 1"] = "beetle" },
["Bamboo Field"] = { ["Rhino Cave 2"] = "beetle", ["Rhino Cave 3"] = "beetle" },
["Pineapple Patch"] = { PineappleBeetle = "beetle", PineappleMantis1 = "mantis" },
["Pine Tree Forest"] = { ForestMantis1 = "mantis", ForestMantis2 = "mantis" },
["Spider Field"] = { ["Spider Cave"] = "spider" },
["Rose Field"] = { RoseBush = "scorpion", RoseBush2 = "scorpion" },
["Cactus Field"] = { WerewolfCave = "werewolf" },
}
return {
Settings = ab,
Spawners = ac,
}
end a.eR=function()local ab=a.cache.eR if not ab then ab={c=aa()}a.cache.eR=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.L().Items
local ad = a.b()
.RunService.Heartbeat
local ae = a.k()local af = ae.State
local ag = ae.Values
local ah = a.i()
local ai = ah.Context
local aj = a.s()
local ak = a.u()
local al = a.X()
local am = a.dr().Farm
local an = a.ds()
local ao = a.eQ()
local ap = a.eR()
local aq = ap.Settings
local ar = ap.Spawners
local as = workspace.FlowerZones
local at= {}
local au = 0
local function av()
local aw = {}
for ax, ay in aq do
aw[ay] = ag[ay] == true
end
if af.quest_enabled and af.quest_mobs then
al.Refresh()
for ax, ay in al.State.Priority do
local az = if ay.MonsterType then aq[ay.MonsterType] else nil
if az then
aw[az] = true
end
end
end
return aw
end
local function aw()
local ax = os.clock()
local ay = ah.Root.Position
local az = av()
local aA = aj.Cache().MonsterTimes
local aB
local aC = math.huge
local aD = {}
for aE, aF in ar do
if not ak.FieldNames[aE] then
continue
end
local aG = {}
for aH, aI in aF do
if az[aI] and ax >= (at[aH] or 0) and aj.IsMobReady(aH) then
aG[aH] = aA[aH] or 0
end
end
if next(aG) then
local aH = as[aE]
local aI = aH.Position
local aJ = aI.X - ay.X
local aK = aI.Z - ay.Z
local aL = aJ * aJ + aK * aK
if aL < aC then
aB = aE
aC = aL
aD = aG
end
end
end
return aB, aD
end
local function ax(ay, az)
local aA = os.clock() + az
for aB in ay do
at[aB] = aA
end
end
ab.Add("mobs", function()
if os.clock() < au then return true end
au = os.clock() + 3
local ay, az = aw()
if not ay then return true end
local aA = ah.Console
aA.Status(nil, "Killing mobs in", ay)
ak.Set(ay)
local aB = os.clock()
local aC = aB
local aD= {}
local aE = 0
while next(az) and os.clock() - aB < 90 do
for aF in ac.Mob do
local aG = if ao.IsChasing(aF) then aF:FindFirstChild"HumanoidRootPart"else nil
if aG and aG:IsA"BasePart"and (aG.Position - ah.Root.Position).Magnitude < 90 then
aD[aG] = true
aC = os.clock()
end
end
local aF = ao.GetAvoid()
if ak.Find(ah.Root.Position) ~= ay then
aC = os.clock()
elseif os.clock() - aC > 10 then
break
end
am{
SkipConvert = true,
SkipSprinklers = true,
SkipMats = true,
Avoid = aF,
AvoidMobs = aF ~= nil,
}
ad:Wait()
if ah.Humanoid.Health <= 0 then
aA.Warn("Died while killing mobs in", ay)
ax(az, 900)
return false
elseif ai.Cancelled then
return false
end
local aG = aj.Cache().MonsterTimes
for aH, aI in az do
if (aG[aH] or 0) ~= aI then
az[aH] = nil
aE += 1
end
end
end
ax(az, 180)
if aE > 0 then
aA.Log("Killed", aE, "mobs in", ay)
local aF= {}
for aG in aD do
table.insert(aF, aG.Position)
end
if #aF == 0 then
table.insert(aF, ah.Root.Position)
end
an(ay, 2, 12, aF)
else
au = os.clock() + 60
end
return false
end, { "Passive", "Stay" })
local function ay()
table.clear(at)
local az = af.quest_enabled and af.quest_mobs
for aA, aB in aq do
az = az or ag[aB] == true
end
au = 0
ab.Cancel("mobs", az, ah.Task1, "Cancelled", true)
end
for az, aA in aq do
ae.OnChange(aA, ay)
end
ae.OnChange("quest_mobs", ay)
ay()
return ay
end a.eS=function()local ab=a.cache.eS if not ab then ab={c=aa()}a.cache.eS=ab end return ab.c end end do local function aa()a.g()
local ac = a.u()
local ad = a.s().GetPlanters
local ae = a.k()
local af = ae.State
local ag = ae.Values
local ah = a.dm()
local ai = ah.State
local aj = a.dt()
local ak = a.du()
local al = a.dl()
local am = a.bg()
local function an()
if not next(af.planters_nectar_allowed_planters) then
return "You must select at least one planter"
end
if not af.planters_nectar_harvest_at_percentage and not af.planters_nectar_harvest_after_time then
return "You must select a harvest condition"
end
for ao, ap in am do
if ag[`planters_nectar_{string.lower(ap)}`] then
return nil
end
end
return "You must select at least one nectar type"
end
local function ao(ap)
local aq = {
AtPercentage = af.planters_nectar_harvest_at_percentage,
Percentage = af.planters_nectar_harvest_at,
AfterTime = af.planters_nectar_harvest_after_time,
Hours = af.planters_nectar_time_to_harvest,
IgnoreSmoking = af.planters_nectar_ignore_smoking,
}
for ar, as in ap do
if
aj.CanHarvest(as, aq)
and aj.IsGrown(as, aq)
and aj.Harvest(as)
then
return true
end
end
return false
end
local function ap()
local aq= {}
for ar, as in am do
local at = `planters_nectar_{string.lower(as)}`
if not ag[at] then continue end
local au = 0
for av, aw in ad() do
local ax = ac.Find(aw.Pos)
if ax and ah.GetNectar(ax) == as then
au += 1
end
end
local av = ah.GetNectarHours(as)
local aw = av < (ag[at .. "_min"] )
if au == 0 or au == 1 and aw then
table.insert(aq, {
Name = as,
Hours = av,
Low = aw,
Priority = ag[at .. "_p"] ,
})
end
end
table.sort(aq, function(ar, as)
if ar.Low ~= as.Low then
return ar.Low
elseif ar.Low and ar.Priority ~= as.Priority then
return ar.Priority < as.Priority
end
return ar.Hours < as.Hours
end)
local ar = ah.GetAvailable(af.planters_nectar_allowed_planters)
for as, at in aq do
local au = at.Name
local av = {}
for aw, ax in al[au] or {} do
if
not af.planters_nectar_fields_bl[ax]
and (af.planters_nectar_ignore_field_degradation or ai.LastFields[au] ~= ax)
then
table.insert(av, ax)
end
end
local aw, ax = ah.FindBest(ar, av, au)
if aw and ax then
return aw, ax, au
end
end
return nil, nil, nil
end
local function aq()
while ak.CanPlant() do
local ar, as, at = ap()
if not ar or not as then
break
end
if not ak.Plant(ar, as, at) then
return false
end
end
return true
end
return {
Check = an,
Harvest = ao,
Plant = aq,
}
end a.eT=function()local ab=a.cache.eT if not ab then ab={c=aa()}a.cache.eT=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().Values
local ad = a.dm()
local ae = ad.State
local af = a.dt()
local ag = a.du()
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
and (ar or af.IsGrown(aw, au))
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
end a.eU=function()local ab=a.cache.eU if not ab then ab={c=aa()}a.cache.eU=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().Values
local ad = a.dm()
local ae = ad.State
local af = a.dt()
local ag = a.du()
local function ah()
local ai, aj = false, false
for ak = 1, 3 do
local al = `planters_manual_planter{ak}_`
aj = aj or ac[al .. "plant"] == true
if ac[al .. "harvest"] then
local am = af.GetConfig(al)
if not am.AtPercentage and not am.AfterTime then
return `You must select a harvest condition for planter {ak}`
end
ai = true
end
end
if not ai then
return "You must enable at least one planter to harvest"
elseif not aj then
return "You must enable at least one planter to plant"
end
return nil
end
local function ai(aj)
for ak = 1, 3 do
local al = `planters_manual_planter{ak}_`
if not ac[al .. "harvest"] then
continue
end
local am = ac[al .. "planter"]
local an = af.GetConfig(al)
for ao, ap in aj do
if
af.GetName(ap) == am
and af.CanHarvest(ap, an)
and af.IsGrown(ap, an)
and af.Harvest(ap)
then
return true
end
end
end
return false
end
local function aj()
for ak = 1, 3 do
if not ag.CanPlant() then
break
end
local al = `planters_manual_planter{ak}_`
local am = ac[al .. "planter"]
if not ac[al .. "plant"] or type(am) ~= "string" then
continue
end
local an= {}
for ao = 1, 4 do
local ap = ac[`{al}field{ao}`]
if type(ap) == "string" and ap ~= "None" then
table.insert(an, ap)
end
end
local ao = ae.LastFields[am]
local ap = if ao then table.find(an, ao) else nil
local aq = an[(ap or 0) + 1] or an[1]
if not aq then continue end
local ar, as = ad.FindSpecific(am, aq)
if ar and as and not ag.Plant(ar, as) then
return false
end
end
return true
end
return {
Check = ah,
Harvest = ai,
Plant = aj,
}
end a.eV=function()local ab=a.cache.eV if not ab then ab={c=aa()}a.cache.eV=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = ad.Context
local af = a.k()
local ag = af.State
local ah = a.s().GetPlanters
local ai = a.dm().RetryAt
local aj = a.X()
local ak = a.dw()
local al = a.bg()
local am = a.bZ()
local an= {
Nectar = a.eT(),
Cycles = a.eU(),
Manual = a.eV(),
}
local ao = 1
local ap = 0
local function aq(ar, as, at)
af.Set(ar, false)
local au = ad.Notify
au(as, at)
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
if ar.Harvest(av) then
return false
end
end
if not ak.Plant(au) or ar and not ar.Plant() or ae.Cancelled then
return false
end
ap = os.clock() + ao
return true
end, { "Passive", "Stay" })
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
end a.eW=function()local ab=a.cache.eW if not ab then ab={c=aa()}a.cache.eW=ab end return ab.c end end do local function aa()
local function ab(ac, ad)
for ae, af in ac do
if string.sub(af, 1, #ad) == ad then
return ae
end
end
return nil
end
local function ac(ad)
return ab(ad, "Talk to ")
end
local function ad(ae)
return ab(ae, "Give Present to ")
end
return { TalkOption = ac, GiveOption = ad }
end a.eX=function()local ab=a.cache.eX if not ab then ab={c=aa()}a.cache.eX=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = ad.Context
local af = a.k()
local ag = af.State
local ah = a.b()
local ai = ah.LocalPlayer
local aj = ah.WaitWhile
local ak = a.c2()
local al, am = ak.Gui, ak.Want
local an = a.eX()
local ao = ai.PlayerGui.ScreenGui.QuestionBox
local ap = a.ei()
local aq = a.s()
local ar = a.r()
local as = ai.PlayerGui.Camera.Controllers.NPC
local at = 1
local au, av = 60, 3600
local aw = 0
local ax= {}
local ay= {}
local az= {
["Panda Bear"] = { Bees = 5 },
["Science Bear"] = { Bees = 10 },
["Dapper Bear"] = { Bees = 10, Gate = "Dapper Shop" },
["Polar Bear"] = { Bees = 15 },
["Honey Bee"] = { Bees = 15 },
["Riley Bee"] = { Bees = 15, Gate = "Red HQ" },
["Bucko Bee"] = { Gate = "Blue HQ" },
Onett = { Bees = 30 },
["Spirit Bear"] = { Bees = 35 },
["Gummy Bear"] = { Bees = 25 },
}
local function aA(aB, aC)
local aD = az[aB]
if not aD then
return true
end
if aD.Bees and ad.Bees < aD.Bees then
return false
end
return not aD.Gate or aq.IsGateOpen(aD.Gate, aC)
end
local function aB(aC)
local aD = aq.NPCData[aC ]
if aD and aD.Model and aC ~= "Bee Bear" then
return aD
end
for aE, aF in aq.NPCData do
if aF.DisplayName == aC and aF.Model then
return aF
end
end
return aD
end
local function aC(aD)
local aE = aq.QuestData[aD]
local aF = if aE then aE.DisplayName else nil
return if type(aF) == "string" then aF else aD
end
local function aD(aE, aF)
for aG, aH in aF.Quests.Active do
local aI = aq.QuestData[aH.Name]
if aI and aI.Pool == aE then
return aH.Name
end
end
return nil
end
local function aE(aF, aG)
local aH, aI = aq.GetNextEventPhase(aF.Name, aG)
local aJ = if aH then aF.Events[aH] else nil
if aJ and (aI == "Start" or aI == "Finish") then
if aJ.Type == "Single Quest" then
return aI, aJ.Quest
elseif aJ.Type == "Repeat Quest" then
return aI, aD(aJ.QuestPool, aG)
end
end
local aK, aL = aq.ResolveOverrideEvent(aF.Name)
if aK and aK.Type == "Options" then
aK, aL = aq.ResolveOverrideEvent(aF.Name, aK)
end
if aK and aK.Type == "Single Quest" and (aL == "Start" or aL == "Finish") then
return aL, aK.Quest
end
return nil, nil
end
local function aF()
return ao.Visible and ao.Box:FindFirstChild"StickerRow"~= nil
end
local aG = 1800
local function aH(aI)
return (ar(aq.StickersTaken, as, { CompleteQuest = aI }, aq.Cache()) )
end
local function aI(aJ, aK)
if ag.quest_give_stickers or aJ == "Start" or not aK then
return false
end
local aL = aH(aK)
return aL ~= nil and #aL > 0
end
local function aJ(aK)
local aL = aH(aK)
if not aL then
return "stickers"
end
local aM= {}
for aN, aO in aL do
table.insert(aM, `{aO.Amount}x {aO.Type}`)
end
return table.concat(aM, ", ")
end
local function aK(aL, aM, aN, aO)
local aP = aM.Model
local aQ = if aP then aP:FindFirstChild"Platform"else nil
if not aP or not aQ or not aQ:IsA"BasePart"then
return false
end
local aR = ad.Console
local aS = if aO then aC(aO) else "quest"
aR.Status(nil, if aN == "Start" then "Starting" else "Claiming", aS, "from", aL)
if not ap(aL, aQ) then
return false
end
am(aP.Name, an.TalkOption)
aq.Button("NPCs", nil, ai, aP)
aj(function()
return not ae.Cancelled and not al.Visible and not aF()
end, 4)
if aF() then
aR.Log("Giving", aL, aJ(aO), "for", aS)
local aT = ao.Box.YesButton
aj(function()
local aU = getconnections(aT.MouseButton1Click)
for aV, aW in aU do
local aX = aW.Function
if aX then
ar(aX, as)
end
end
return aF()
end)
aj(function()
return not ae.Cancelled and not al.Visible
end)
end
if ae.Cancelled then
return false
end
if not al.Visible then
aR.Error("Failed to open", aL, "dialog")
return false
end
task.wait(0.2)
return true
end
ac.Add("claim_quests", function(aL)
if os.clock() < aw then
return true
end
local aM = aq.Cache()
for aN in ag.quest_claim do
if os.clock() < (ax[aN] or 0) or not aA(aN, aM) then
continue
end
local aO = aB(aN)
if not aO then
continue
end
local aP, aQ = aE(aO, aM)
if aP and aI(aP, aQ) then
ax[aN] = os.clock() + aG
assert(ad.Console).Log(`{aN} wants {aJ(aQ)}. Quests > Give Stickers allows it`)
continue
end
if aP then
if aK(aN, aO, aP, aQ) then
ay[aN] = nil
elseif not ae.Cancelled then
local aR = (ay[aN] or 0) + 1
ay[aN] = aR
ax[aN] = os.clock() + math.min(au * 4 ^ (aR - 1), av)
end
return false
end
end
aw = os.clock() + at
return true
end, { "Passive", "Stay" })
local function aL()
table.clear(ax)
aw = 0
ac.Cancel("claim_quests", next(ag.quest_claim) ~= nil, ad.Task1, "Cancelled", true)
end
aL()
af.OnChange("quest_claim", aL)
return nil
end a.eY=function()local ab=a.cache.eY if not ab then ab={c=aa()}a.cache.eY=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.T()
local ah = a.ei()
local ai = a.c2()
local aj = a.eX()
local ak = a.b()
local al = ak.LocalPlayer
local am = ak.WaitWhile
local an = 10
local ao = 4
local ap= { ["Gummy Bear"] = true }
local aq, ar = 300, 7200
local as = 0
local at= {}
local au= {}
local function av(aw)
return aw == nil or ag.StatTools.CheckReqs(ag.Cache(), aw) == true
end
local function aw(ax)
for ay, az in ax.OverrideEvents or {} do
if az.Type ~= "Options" or not av(az.StartReqs) then
continue
end
for aA, aB in az.Options or {} do
if
type(aB.Text) == "string"
and aj.GiveOption{ aB.Text }
and aB.Requirements
and av(aB.Requirements)
then
return true
end
end
end
return false
end
local function ax()
local ay, az, aA
local aB = math.huge
for aC, aD in ag.NPCData do
local aE = aD.Model
local aF = if aE then aE:FindFirstChild"Platform"else nil
if
not aF
or not aF:IsA"BasePart"
or ap[aD.DisplayName or aC]
or os.clock() < (at[aC] or 0)
then
continue
end
local aG = (aF.Position - ae.Root.Position).Magnitude
if aG < aB and aw(aD) then
ay, az, aA, aB = aC, aE, aF, aG
end
end
return ay, az, aA
end
local function ay(az)
local aA = (au[az] or 0) + 1
au[az] = aA
at[az] = os.clock() + math.min(aq * 3 ^ (aA - 1), ar)
end
ab.Add("presents", function()
if os.clock() < as then
return true
end
as = os.clock() + an
if (ag.Cache().Eggs.Present or 0) <= ad.presents_keep then
return true
end
local az, aA, aB = ax()
if not az or not aA or not aB then
return true
end
local aC = ae.Console
aC.Status(nil, "Bringing a Present to", aA.Name)
if not ah(az, aB) then
if not af.Cancelled then
aC.Warn(`No way to {aA.Name} with the Present`)
ay(az)
end
return false
end
ai.Want(aA.Name, aj.GiveOption)
ag.Button("NPCs", nil, al, aA)
am(function()
return not af.Cancelled and not ai.Gui.Visible
end, ao)
if af.Cancelled then
return false
end
ay(az)
as = 0
if ai.Gui.Visible then
aC.Log(`Giving a Present to {aA.Name}`)
end
return false
end, { "Passive", "Stay" })
local function az()
as = 0
table.clear(at)
table.clear(au)
ab.Cancel("presents", ad.presents_give, ae.Task1, "Cancelled", true)
end
az()
ac.OnChange("presents_give", az)
return nil
end a.eZ=function()local ab=a.cache.eZ if not ab then ab={c=aa()}a.cache.eZ=ab end return ab.c end end do local function aa()
return nil
end a.e_=function()local ab=a.cache.e_ if not ab then ab={c=aa()}a.cache.e_=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.d8()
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
end, { "Passive", "Stay" })
local function ar()
am = 0
ab.Cancel("hidden_stickers", ad.hidden_stickers, ae.Task1, "Cancelled", true)
end
ar()
ac.OnChange("hidden_stickers", ar)
return nil
end a.e0=function()local ab=a.cache.e0 if not ab then ab={c=aa()}a.cache.e0=ab end return ab.c end end do local function aa()
return nil
end a.e1=function()local ab=a.cache.e1 if not ab then ab={c=aa()}a.cache.e1=ab end return ab.c end end do local function aa()
local ab = 1.5
local function ac(ad, ae)
local af, ag, ah = ad.X - ae.X, (ad.Y - ae.Y) * ab, ad.Z - ae.Z
return math.sqrt(af * af + ag * ag + ah * ah)
end
local function ad(ae, af, ag)
local ah= {}
local function ai(aj)
return if aj <= 0 then af elseif aj > #ah then ag else ah[aj]
end
local function aj(ak, al)
return if ak and al then ac(ak, al) else 0
end
local ak = table.clone(ae)
table.sort(ak, function(al, am)
local an, ao = ac(af, al), ac(af, am)
return if an ~= ao then an > ao else al.Name < am.Name
end)
for al, am in ak do
local an, ao = 1, math.huge
for ap = 1, #ah + 1 do
local aq, ar = ai(ap - 1), ai(ap)
local as = aj(aq, am) + aj(am, ar) - aj(aq, ar)
if as < ao then
an, ao = ap, as
end
end
table.insert(ah, an, am)
end
local al = true
local am = 0
while al and am < 20 do
al = false
am += 1
for an = 1, #ah - 1 do
for ao = an + 1, #ah do
local ap, aq = ai(an - 1), ai(ao + 1)
local ar = aj(ap, ah[an]) + aj(ah[ao], aq)
local as = aj(ap, ah[ao]) + aj(ah[an], aq)
if as < ar - 0.01 then
local at, au = an, ao
while at < au do
ah[at], ah[au] = ah[au], ah[at]
at += 1
au -= 1
end
al = true
end
end
end
end
return ah
end
local function ae(af, ag, ah)
local ai = 0
local aj= ag
for ak, al in af do
ai += ac(aj, al)
aj = al
end
return ai + (if ah then ac(aj, ah) else 0)
end
return { Order = ad, Length = ae }
end a.e2=function()local ab=a.cache.e2 if not ab then ab={c=aa()}a.cache.e2=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.s()
local ae = a.bw()
.FormatTime
local af = "Gingerbread House"
return function()
local ag = ad.Cache()
local ah = ad.StatTools.GetTotalPlaytime(ag, true)
local ai = ac.Notify
local aj = workspace.Toys:FindFirstChild(af)
local ak = if aj then aj:FindFirstChild"PlaytimeCooldown"else nil
local al = if aj then aj:FindFirstChild"Requirements"else nil
if not ak or not ak:IsA"NumberValue"or not al or not ah then
ai(af, "Could not be checked", { Type = "error" })
return
end
if not ad.StatTools.CheckReqs(ag, (require(al) )) then
ai(af, "It is not built yet")
return
end
local am = ah - (if ag.ToyPlaytimes then ag.ToyPlaytimes[af] or 0 else 0)
if am < ak.Value then
ai(af, `Ready in {ae(ak.Value - am)}`)
return
end
local an = ag.SystemTimes.GingerbreadPlaytime or ah
local ao = (ah - an + 10) / ak.Value + (ag.Totals.GBCRem or 0)
local ap = math.max(ao // 1, 1)
local aq = ae((ap + 1 - ao) * ak.Value)
ai(af, `Gingerbread Bears ready: {ap}\nNext one in {aq}`)
end
end a.e3=function()local ab=a.cache.e3 if not ab then ab={c=aa()}a.cache.e3=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = a.k()
local af = ae.State
local ag = a.c3()
local ah = a.c0().GetPath
local ai = a.V()
local aj = a.p()
local ak = a.cM()
local al = a.T()
local am = a.ea()
local an = a.e2()
local ao = a.d9()
local ap = a.bq()
local aq = a.X()
local ar = a.b()
.LocalPlayer
local as, at = 0, 0
local au
local av= {}
local aw= {}
local function ax(ay)
local az = (av[ay] or 0) + 1
av[ay] = az
local aA = if ay:find("Field Booster", 1, true) then 240 else 1800
local aB = math.min(60 * 2 ^ (az - 1), aA)
aw[ay] = os.clock() + aB
assert(ad.Console).Warn(`Could not use {ay}, next try in {math.ceil(aB / 60)} min`)
end
local ay= {}
local function az(aA)
if not af.convert_after_boost or not af.convert_honey then
return false
end
local aB = ay[aA] or os.clock()
ay[aA] = aB
local aC = ar.CoreStats
return ap.WaitForConvert(aC.Pollen.Value, aC.Capacity.Value, os.clock() - aB)
end
local function aA()
table.clear(av)
table.clear(aw)
end
local aB = a.b_()
local aC = {
["Wealth Clock"] = aB["Wealth Clock"],
}
local aD = { "Memory Match", "Mega Memory Match", "Extreme Memory Match", "Winter Memory Match" }
local function aE()
return af.quest_enabled
and (af.quest_toys or af.quest_memory_match or af.quest_windshrine)
end
local aF = { "Honey Wreath" }
local aG = { "Red Cannon", "Blue Cannon", "Yellow Cannon", "Slingshot" }
local aH, aI = 240, 12
local aJ= {}
local function aK(aL, aM, aN)
assert(ad.Console).Status(true, "Doing", aL, "for a quest")
aJ[aL] = os.clock() + aH
if not ag.Move(aM.Position, aL, aN, true) or not ak(aL) then
return false
end
local aO = os.clock() + aI
task.wait(1)
while os.clock() < aO and not ad.Context.Cancelled and ad.Humanoid.Health > 0 do
if not aj.InAir(ad.Character, ad.Humanoid) then
break
end
task.wait(0.1)
end
return not ad.Context.Cancelled
end
local function aL()
local aM= {}
ao.Request()
if not aE() then
return aM
end
aq.Refresh()
for aN, aO in aq.State.Priority do
if aO.Type == "Toy" and aO.Toy then
aM[aO.Toy] = true
elseif aO.Type == "Match" then
for aP, aQ in aD do
aM[aQ] = true
end
elseif aO.Type == "Donate" and aO.Item and not aM["Wind Shrine"] then
local aP = math.min(aO.Left or 0, al.Cache().Eggs[aO.Item] or 0)
if aP >= 1 then
ao.Request(aO.Item, aP)
aM["Wind Shrine"] = true
end
end
end
return aM
end
local function aM(aN, aO)
local aP = {}
local aQ = 300
local aR = if aO then aC else aB
local aS= if aO then {} else aL()
local aT = aN.Eggs.CloudVial or 0
if
not aO
and af.vials_donate
and not aS["Wind Shrine"]
and aT >= af.vials_min
then
ao.Request("CloudVial", aT)
aS["Wind Shrine"] = af.toys_enabled or nil
end
for aU, aV in aR do
local aW = ae.Values[aV] and (aO or af.toys_enabled)
if not aW and not aS[aU] then
continue
elseif aW and aV == "boosters_enabled" and not af.boosters_allowed[aU] then
continue
elseif
aV == "boosters_enabled"
and af.rbc_enabled
and af.rbc_boosters
and af.rbc_booster_srbc
then
continue
end
local aX = if aU == "Wind Shrine"
then workspace.NPCs:FindFirstChild(aU)
else workspace.Toys:FindFirstChild(aU)
local aY = if aX then aX:FindFirstChild"Platform"else nil
local aZ = if aY and aY:IsA"BasePart"then aY else nil
if aX and aZ then
local a_ = math.max(am.GetCooldown(aU, aX, aN), (aw[aU] or 0) - os.clock())
local a0 = aV == "boosters_enabled"
if a_ > 0 then
aQ = math.min(aQ, a_)
if a0 then
ay[aU] = nil
end
elseif a0 and az(aU) then
aQ = math.min(aQ, 3)
else
aP[aU] = {
Instance = aX,
Position = aZ.Position,
}
end
end
end
local function aU(aV)
local aW = workspace.Toys:FindFirstChild(aV)
local aX = if aW then aW:FindFirstChild"Platform"else nil
if aW and aX and aX:IsA"BasePart"then
aP[aV] = { Instance = aW, Position = aX.Position }
end
end
for aV, aW in aF do
local aX = if aS[aW] then workspace.Toys:FindFirstChild(aW) else nil
if aX and os.clock() >= (aw[aW] or 0) and am.GetCooldown(aW, aX, aN) <= 0 then
aU(aW)
end
end
for aV, aW in aG do
if aS[aW] and os.clock() >= (aJ[aW] or 0) then
aU(aW)
end
end
return aP, aQ
end
local function aN(aO)
local aP = ad.Root.Position
local aQ= {}
for aR, aS in aO do
local aT = aR == "Glue Dispenser"
local aU = aS.Position
if aT and (aP - aS.Position).Magnitude > 500 then
if not au then
local aV = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local aW = if aV then aV:FindFirstChild"Platform"else nil
au = if aW and aW:IsA"BasePart"then aW else nil
end
local aV = au
if not aV then
continue
end
aU = aV.Position
end
table.insert(aQ, { Name = aR, Target = aU, Distance = (aP - aU).Magnitude, Glue = aT })
end
local aR= {}
for aS, aT in aQ do
local aU = aT.Target
aR[aS] = { Name = aT.Name, X = aU.X, Y = aU.Y, Z = aU.Z }
end
local aS = workspace.FlowerZones:FindFirstChild(af.field)
local aT = if aS and aS:IsA"BasePart"then aS.Position else nil
local aU= {}
for aV, aW in an.Order(aR, aP, aT) do
table.insert(aU, if aW.Name == "Night Memory Match" then 1 else #aU + 1, aW.Name)
end
local aV= {}
for aW, aX in aQ do
aV[aX.Name] = aX
end
for aW, aX in aU do
local aY = aV[aX]
if aY.Distance <= 9 or aY.Glue and aY.Target == aO[aX].Position then
return { Name = aX }
end
local aZ = ah(aP, aY.Target, af.cannon, af.jump_shortcuts)
if aZ then
return { Name = aX, Waypoints = if aY.Glue then nil else aZ }
end
ax(aX)
aO[aX] = nil
end
return nil
end
ac.Add("toys", function(aO, aP)
local aQ = aP == true
local aR = if aQ then at else as
if os.clock() < aR then
return true
end
local aS = al.Cache()
local aT, aU = aM(aS, aQ)
while next(aT) and not aO.Cancelled do
local aV = (ad.Root.Position - ai.GummyBearShop).Magnitude < 500
if aV and not aT["Glue Dispenser"] and not ag.GummyLeave() then
return false
end
local aW= if aV and aT["Glue Dispenser"]
then { Name = "Glue Dispenser" }
else aN(aT)
if not aW then
break
end
local aX = aT[aW.Name]
local aY = aW.Name
aT[aY] = nil
if table.find(aG, aY) then
if not aK(aY, aX, aW.Waypoints) then
return false
end
elseif not am.DoToy(aY, aX, aW.Waypoints) then
if not aO.Cancelled and am.GetCooldown(aY, aX.Instance, al.Cache()) <= 0 then
ax(aY)
end
return false
end
av[aY] = nil
end
if aO.Cancelled then
return false
end
if aQ then
at = os.clock() + aU
else
as = os.clock() + aU
end
return true
end, { "Passive", "Stay" })
local function aO(aP, aQ, aR)
if aP == true and not aR then
ae.Set("toys_enabled", true, true)
end
aA()
as, at = 0, 0
ac.Cancel("toys", af.toys_enabled or aE(), ad.Task1, "Cancelled", true)
end
aO()
ae.OnChange("toys_enabled", aO)
for aP, aQ in aB do
ae.OnChange(aQ, aO)
end
local function aP()
as, at = 0, 0
ac.Cancel("toys", af.toys_enabled or aE(), ad.Task1, "Cancelled", true)
end
for aQ, aR in { "quest_enabled", "quest_toys", "quest_memory_match", "quest_windshrine", "quest_all_npcs" } do
ae.Subscribe(aR, aP)
end
ae.OnChange("printer_eggs", aP)
ae.OnChange("boosters_allowed", aP)
ae.OnChange("windshrine_amount", aP)
ae.OnChange("windshrine_item", function(aQ, aR, aS)
local aT = ad.Notify
if not aS and aT and not ao.FindItem() then
aT("Wind Shrine", `"{aQ}" can't be donated`, { Type = "error" })
end
aP()
end)
ae.OnChange("windshrine_check_favour", ao.CheckFavour)
ae.OnChange("check_gingerbread_house", a.e3())
return nil
end a.e4=function()local ab=a.cache.e4 if not ab then ab={c=aa()}a.cache.e4=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.T()
local ag = a.d8()
local ah = a.V()
local ai = a.bU()
local aj = a.bT()
local ak = a.b()
.LocalPlayer
local al = 30
local am = 900
local an = 0
local ao= {}
ab.Add("dapper_shop", function(ap)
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
end, { "Passive", "Stay" })
local function ap()
an = 0
table.clear(ao)
ab.Cancel("dapper_shop", ad.dapper, ae.Task1, "Cancelled", true)
end
ap()
for aq, ar in { "dapper", "dapper_beequips", "dapper_keep_tickets" } do
ac.OnChange(ar, ap)
end
return nil
end a.e5=function()local ab=a.cache.e5 if not ab then ab={c=aa()}a.cache.e5=ab end return ab.c end end do local function aa()
return nil
end a.e6=function()local ab=a.cache.e6 if not ab then ab={c=aa()}a.cache.e6=ab end return ab.c end end do local function aa()
return nil
end a.e7=function()local ab=a.cache.e7 if not ab then ab={c=aa()}a.cache.e7=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.T()
local ag = a.d8()
local ah = a.dm()
local ai = a.ee()
local aj = a.bg()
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
end, { "Passive", "Stay" })
local function as()
ap = 0
ab.Cancel("machines", ad.stacker or ad.condenser, ae.Task1, "Cancelled", true)
end
as()
for at, au in { "stacker", "stacker_tickets", "condenser", "condenser_nectars", "condenser_hours" } do
ac.OnChange(au, as)
end
return nil
end a.e8=function()local ab=a.cache.e8 if not ab then ab={c=aa()}a.cache.e8=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.dK()
local ah = a.dJ()
local ai = a.dM()
local aj = a.Q().Now
local ak = a.d8()
local al = a.b()
.WaitWhile
local am = a.c0().GetPath
local an = a.c3().FarmParticle
local ao = a.b()
.LocalPlayer
local ap = 5
local aq = 300
local ar = 20
local as = 0
local at= {}
local function au(av, aw)	local ax = av.Field
if not ax or ae.rune_fields_bl[ax] or os.clock() < (at[av.ID] or 0) then
return nil
end
return ah.Action(av.Status, av.ChangeLeft, ae.rune_change, aw)
end
local function av()	local aw = if ae.rune_change then ag.RunningCombos() else 0
local ax
for ay, az in ag.List() do
local aA = au(az, aw)
if aA == "Press" then
return az, aA
elseif aA then
ax = ax or az
end
end
return ax, if ax then "Change" else nil
end
local function aw(ax)
for ay, az in ag.List() do
if az.ID == ax then
return az
end
end
return nil
end
local function ax(ay)
if ag.InReach(ay, af.Root.Position) then
return true
end
local az = ao.SpawnPos.Value.Position
for aA, aB in ag.StandAt(ay) do
if am(az, aB, ae.cannon, ae.jump_shortcuts) then
return ak(aB, "Rune")
and (ag.InReach(ay, af.Root.Position) or an(aB, 3))
and ag.InReach(ay, af.Root.Position)
end
end
return false
end
ac.Add("runes", function(ay)
if os.clock() < as then
return true
end
as = os.clock() + ap
local az, aA = av()
if not az then
return true
end
local aB = af.Console
local aC = az.Field or "a field"
aB.Status(
true,
if aA == "Press" then `Activating the Rune in {aC}` else `Changing the shape of the Rune in {aC}`
)
if not ax(az) then
if not ay.Cancelled then
aB.Warn("Could not reach the Rune in", aC)
at[az.ID] = os.clock() + aq
end
return false
end
local aD = aw(az.ID)
if not aD or au(aD, ag.RunningCombos()) ~= aA then
return false
end
ag.Press(aD)
local aE = al(function()
local aE = aw(az.ID)
return not ay.Cancelled
and aE ~= nil
and (if aA == "Press" then aE.Status == "Ready" else aE.Shape == az.Shape)
end, 5)
if ay.Cancelled then
return false
elseif not aE then
aB.Warn("The Rune in", aC, "did not react")
at[az.ID] = os.clock() + aq
return false
end
if aA == "Change" then
local aF = aw(az.ID)
aB.Log(
`The Rune in {aC} has another shape{if aF and aF.Status == "Ready"
then ", and you have a combo for it"
else ""}`
)
as = 0
return false
end
aB.Log(`Activated the Rune in {aC}`)
if
ae.anomaly_farm
and az.Field
and (not ae.anomaly_fields_bl[az.Field] or aj.Anomalies[az.Field])
then
al(function()
return not ay.Cancelled and not ai.LeftIn(aC)
end, ar)
end
return false
end, { "Passive", "Stay" })
local function ay()
as = 0
table.clear(at)
ac.Cancel("runes", ag.Available and ae.rune_auto, af.Task1, "Cancelled", true)
end
ad.OnChange("rune_auto", ay)
ad.OnChange("rune_change", ay)
ad.OnChange("rune_fields_bl", ay)
ay()
return nil
end a.e9=function()local ab=a.cache.e9 if not ab then ab={c=aa()}a.cache.e9=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.T()
local ah = a.d8()
local ai = a.dK()
local aj = a.bM()
local ak = a.bB()
local al = ak.Choose
local am = a.bC()
.Grade
local an = a.bO()local ao = a.b()
local ap = ao.LocalPlayer
local aq = ao.WaitWhile
local ar = 30
local as = 600
local at = 1.2
local au = 40
local av= {
Rolling = "Auto-Jelly is running",
Challenge = "not possible in a challenge",
NoItem = "no Slot Swappers left",
NoHive = "you have no hive",
Far = "too far from the hive",
Changed = "the hive changed",
}
local aw = 0
local ax = aj.BEST
local ay
local az
local function aA()
local aB= {}
if ae.combo_runes and ai.Available then
for aC, aD in ai.List() do
if aD.Status == "NoCombo" then
for aE, aF in { aD.Combos, aD.Guides } do
for aG, aH in aF do
aB[aH] = true
end
end
end
end
end
return aB
end
local function aB(aC, aD, aE)
if table.find(aC.Active, aD) then
return nil, `{aD} is active already`
end
local aF
for aG, aH in aC.Plans do
if aH.Name == aD then
aF = aH
end
end
if not aF then
return nil, `{aD} does not fit next to your active combos`
elseif #aF.Missing > 0 or aF.LowLevel > 0 then
return nil, ak.Describe(aF)
elseif #aF.Swaps > aE then
return nil, `{aD} takes {#aF.Swaps} swaps, your limits on the Hive tab allow {aE}`
elseif not aj.CanFinish(aF) then
return nil, `The game does not allow the swaps for {aD}`
end
return aF, nil
end
local function aC(aD)
local aE = aj.Swappers()
if not aE then
return nil, "Slot Swappers are not in the game now"
elseif ag.StatTools.CheckIfRoboBearChallengeIsActive(ag.Cache()) then
return nil, "Bees can't be swapped during a Robo Bear Challenge"
end
local aF = math.min(aE - ae.combo_keep_swappers, ae.combo_max_swaps)
if aF <= 0 then
return nil, "No Slot Swappers to spend"
end
local aG = aj.Summarize()
if not aG then
return nil, "Hive Combos are not in the game now"
end
if aD and aD ~= ax then
return aB(aG, aD, aF)
end
local aH = aA()
local aI = al(aG.Suggested, aF, ae.combo_allowed, aH, function(aI)
local aJ = ae.combo_guides or aD == ax or ae.combo_allowed[aI.Name]
if aj.IsGuide(aI.Name) and not aJ then
return false
end
if ae.combo_good_only and not aH[aI.Name] and am(aj.Score(aI.Name)) == "bad" then
return false
end
return aj.CanFinish(aI)
end)
if not aI then
return nil, `No combo can be built with {aF} Slot Swappers`
end
return aI, nil
end
local function aD(aE)
return table.find(aj.Active(), aE) ~= nil
end
local function aE(aF, aG)
local aH = aF
aq(function()
local aI = aj.Active()
aH = {}
for aJ, aK in aF do
if not table.find(aI, aK) then
table.insert(aH, aK)
end
end
return #aH > 0 and task.wait(0.2) ~= nil
end, aG)
return aH
end
local function aF()
local aG = ap.SpawnPos.Value.Position
local aH = af.Root.Position
return Vector2.new(aG.X - aH.X, aG.Z - aH.Z).Magnitude < au
end
local function aG(aH, aI)
local aJ = af.Notify
if aJ then
aJ("Hive Combos", aH, { Type = aI , Persistent = true })
end
end
local function aH(aI, aJ)
local aK = af.Console
local aL = #aJ.Swaps
aK.Status(true, `Building {#aJ.Names} Hive Combos, {aJ.Done} of {aL} swaps`)
if not aF() and not ah(ap.SpawnPos.Value.Position, "your hive") then
if not aI.Cancelled then
az = nil
aK.Warn"Could not reach the hive to build the layout"
aG("Could not reach your hive, nothing was changed", "warning")
end
return false
end
while aJ.Done < aL do
if aI.Cancelled then
aw = 0
return false
end
local aM, aN = aj.Swap(aJ.Swaps[aJ.Done + 1])
if not aM then
az = nil
local aO = `Stopped after {aJ.Done} of {aL} swaps: {aN and (av[aN] or aN) or "refused"}`
aK.Warn(aO)
aG(aO, "warning")
return false
end
aJ.Done += 1
aK.Status(true, `Building {#aJ.Names} Hive Combos, {aJ.Done} of {aL} swaps`)
task.wait(at)
end
az = nil
an.Clear()
local aM = aE(aJ.Names, 10)
local aN = #aJ.Names - #aM
aK.Log(`{aN} of {#aJ.Names} Hive Combos of the layout run`)
if #aM == 0 then
aG(`All {aN} combos run now`, "success")
return false
end
for aO, aP in aM do
if aj.IsGuide(aP) then
aj.GuideFailed(aP)
end
end
local aO = `{aN} of {#aJ.Names} combos run. Not running: {table.concat(aM, ", ")}. `
.. "A bee needs a higher level or the guide is wrong"
aK.Warn(aO)
aG(aO, "warning")
return false
end
ac.Add("auto_combo", function(aI)
if os.clock() < aw then
return true
end
aw = os.clock() + ar
if az then
if ag.StatTools.CheckIfRoboBearChallengeIsActive(ag.Cache()) then
az = nil
aG("Bees can't be swapped during a Robo Bear Challenge", "warning")
return true
end
local aJ = aH(aI, az)
ac.EnabledTasks.auto_combo = ae.combo_auto or az ~= nil or nil
return aJ
end
local aJ = ay
local aK, aL = aC(ay)
if not aK then
ay = nil
local aM = af.Notify
if aJ and aM then
aM("Hive Combos", aL or "Nothing to build", { Type = "warning" })
end
ac.EnabledTasks.auto_combo = ae.combo_auto or nil
return true
end
local aM = af.Console
aM.Status(true, `Building Hive Combo {aK.Name}`)
if not aF() and not ah(ap.SpawnPos.Value.Position, "your hive") then
if aI.Cancelled then
aw = 0
else
ay = nil
aw = os.clock() + as
aM.Warn("Could not reach the hive to build", aK.Name)
end
return false
end
ay = nil
for aN, aO in aK.Swaps do
if aI.Cancelled then
aM.Warn(`Stopped after {aN - 1} of {#aK.Swaps} swaps for {aK.Name}`)
return false
end
local aP, aQ = aj.Swap(aO)
if not aP then
aw = os.clock() + as
aM.Warn(`Could not swap for {aK.Name}:`, aQ and (av[aQ] or aQ) or "refused")
return false
end
task.wait(at)
end
local aN = aj.IsGuide(aK.Name)
local aO = aq(function()
return not aD(aK.Name)
end, if aN then 10 else 5)
if aO then
aM.Log(if aN then "Discovered Hive Combo" else "Built Hive Combo", aK.Name)
elseif aN and not aI.Cancelled then
aj.GuideFailed(aK.Name)
aw = os.clock() + as
local aP = `{aK.Name} is in place but does not run. The guide is wrong or a bee needs a higher level`
aM.Warn(aP)
local aQ = af.Notify
if aQ then
aQ("Hive Combos", aP, { Type = "warning", Persistent = true })
end
else
aw = os.clock() + as
aM.Warn(aK.Name, "did not become active after the swaps")
end
ac.EnabledTasks.auto_combo = ae.combo_auto or nil
return false
end, { "Passive", "Stay" })
local function aI()
aw = 0
local aJ = ae.combo_auto or ay ~= nil or az ~= nil
ac.Cancel("auto_combo", aJ, af.Task1, "Cancelled", true)
end
for aJ, aK in
{
"combo_auto",
"combo_allowed",
"combo_keep_swappers",
"combo_max_swaps",
"combo_runes",
"combo_good_only",
"combo_guides",
}
do
ad.OnChange(aK, aI)
end
ad.OnChange("combo_build", function()
local aJ = ad.Values.combo_pick
ay = if type(aJ) == "string" then aJ else ax
aI()
end)
ad.OnChange("layout_build", function()
local aJ = an.Problem()
local aK = an.Current()
if aJ or not aK then
aG(aJ or "Press Find The Best Layout first", "warning")
return
end
local aL = {}
for aM, aN in aK.Layout.Combos do
aL[aM] = aN.Name
end
az = { Swaps = aK.Layout.Swaps, Names = aL, Done = 0 }
aI()
end)
aI()
return nil
end a.fa=function()local ab=a.cache.fa if not ab then ab={c=aa()}a.cache.fa=ab end return ab.c end end do local function aa()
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
ah,
ai,
aj
)
for ak, al in ad do
local am = al.Type
local an = if am == "Share" then "JellyBeans" else al.Item
local ao = al.Left or 0
if not an or ao < 1 or ab[an] and not aj or am ~= "Feed" and am ~= "Items" and am ~= "Share" then
continue
end
local ap = (ae[an] or 0) - (ai or 0)
local aq = af(an)
if ap < 1 or not aq then
continue
end
if am == "Feed" then
if ah then
return { Kind = "feed" , Item = an, Amount = math.min(ap, ao) }
end
elseif aq.Usable then
local ar = ag(an)
if not ar or ar > (aq.UseCooldown or 1) + 1 then
return { Kind = "use" , Item = an, Amount = 1 }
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
end a.fb=function()local ab=a.cache.fb if not ab then ab={c=aa()}a.cache.fb=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.T()
local ah = a.V()
local ai = a.d8()
local aj = a.X()
local ak = a.fb()
local al = a.bM()
local am = a.bB()
.Key
local an = a.b()
.LocalPlayer
local ao = a.u().Find
local ap = 3
local aq = 300
local ar = 40
local as, at = 0, 0
local au
local function av()	local aw = ao(af.Root.Position)
local ax = if aw and aw == af.FieldName then aw else nil
local ay = ax ~= nil and ax == au
au = ax
return ay
end
local function aw(ax)
local ay= {}
local az, aA = pcall(al.BusySlots)
for aB, aC in if type(ax) == "table" then ax else {} do
local aD = tonumber(string.sub(tostring(aB), 2))
if not aD or type(aC) ~= "table" then
continue
end
for aE, aF in aC do
local aG = tonumber(string.sub(tostring(aE), 2))
if aG and type(aF) == "table" and aF.Type and aF.Type ~= "Empty" then
table.insert(ay, {
X = aD,
Y = aG,
Type = aF.Type,
Level = aF.Lvl or 1,
Gifted = type(aF.Traits) == "table" and table.find(aF.Traits, "Gifted") ~= nil,
Mutated = type(aF.Mutas) == "table" and next(aF.Mutas) ~= nil,
Busy = not az or aA[am(aD, aG)] == true,
})
end
end
end
return ay
end
local function ax(ay)
local az = an.SpawnPos.Value.Position
if (az - af.Root.Position).Magnitude <= ar or ai(az, "your hive") then
return true
end
if not ay.Cancelled then
at = os.clock() + aq
end
return false
end
local function ay(az, aA, aB)
local aC, aD, aE, aF, aG = ag.Event.ConstructHiveCellFromEgg(az.X, az.Y, aA, aB)
if not aD then
at = os.clock() + aq
local aH = af.Console
aH.Warn("The game refused to use", ag.EggTypes[aA].DisplayName)
return false
end
ag.SetCache({ "Eggs", aA }, aC)
ag.SetCache("DiscoveredBees", aF)
ag.SetCache("Honeycomb", aE)
ag.SetCache({ "Totals", "EggUses" }, aG)
return true
end
local az = "RoyalJelly"
local aA = "Treat"
local aB = { "Basic", "Bomber", "Brave", "Bumble", "Cool", "Hasty", "Looker", "Rad", "Rascal", "Stubborn" }
local aC= {
RollToBeeTypeIgnoreHigher = true,
RollToBeeTypeStopRarity = true,
}
local aD = false
local function aE()
for aF, aG in ag.Cache().Settings do
local aH = not aG
or aG == ""
or aG == "Any"
or aG == "None"
or type(aG) == "table" and next(aG) == nil
if string.find(aF, "^RollTo") and not aH and not aC[aF] then
local aI = af.Notify
if not aD and aI then
aD = true
aI(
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
local aF = 10000
local aG = 0.05
local aH = 0
local function aI(aJ, aK)
local aL = an.CoreStats.Honey.Value
local aM = math.min(aK, ae.quest_treats_most, aL * aG // aF)
if aM < 1 or os.clock() < aH then
return false
end
aH = os.clock() + aq
local aN = af.Console
aN.Status(nil, "Buying", aM, "Treats")
if ai(ah.TreatShop, "Treat Shop") then
if ag.Event.ItemPackageEvent("Purchase", { Type = aA, Category = "Eggs", Amount = aM }) then
aN.Log("Bought", aM, "Treats")
aH = 0
else
aN.Warn"The game refused to sell Treats"
end
elseif aJ.Cancelled then
aH = 0
end
return true
end
local function aJ(aK)
local aL = ag.Cache()
for aM, aN in aj.State.Priority do
if aN.Type == "RJ" and (aL.Eggs[az] or 0) > ae.quest_rj_keep and not aE() then
local aO= {}
for aP, aQ in aB do
aO[aQ] = not ae.quest_rj_bee_bl[`{aQ}Bee`]
end
local aP = ak.PickJelly(aw((aL ).Honeycomb), aO)
if aP and (aN.Left or 0) >= 1 then
local aQ = af.Console
aQ.Status(true, "Using a Royal Jelly for a quest")
if ax(aK) and ay(aP, az, 1) then
aQ.Log(`Used a Royal Jelly on {aP.Type} Bee, level {aP.Level} (column {aP.X}, row {aP.Y})`)
end
return false
end
elseif aN.Type == "Level" and aN.Level and (aN.Left or 0) >= 1 then
local aO = ak.PickLevel((aw((aL ).Honeycomb) ), aN.Level)
local aP = aL.Eggs[aA] or 0
if not aO or aP <= ae.quest_treats_keep and not ae.quest_treats then
continue
end
local aQ = af.Console
aQ.Status(true, `Feeding a bee to level {aN.Level} for a quest`)
if not ax(aK) then
return false
end
local aR, aS = ag.Event.GetBondToLevel(aO.X, aO.Y, aA)
local aT = ag.EggTypes[aA].TreatValue or 0
local aU = ak.TreatsFor(aR, aS, aT, math.huge, 0)
local aV = ak.TreatsFor(aR, aS, aT, aP, ae.quest_treats_keep)
if aV < aU and ae.quest_treats and aI(aK, aU - aV) then
return false
end
if aV < 1 then
at = os.clock() + aq
elseif ay(aO, aA, aV) then
aQ.Log(`Fed {aV} Treats to the bee in column {aO.X}, row {aO.Y}`)
end
return false
end
end
return nil
end
local function aK(aL, aM)
local aN = ag.EggTypes[aL.Item]
local aO = ak.PickBee((aw(((ag.Cache() )).Honeycomb) ), (aN.MutationRate or 0) > 0)
if not aO then
at = os.clock() + aq
return true
end
local aP = af.Console
aP.Status(true, `Feeding {aL.Amount} {aN.DisplayName} for a quest`)
if not ax(aM) or not ay(aO, aL.Item, aL.Amount) then
return false
end
aP.Log(`Fed {aL.Amount} {aN.DisplayName} to the bee in column {aO.X}, row {aO.Y}`)
return false
end
ac.Add("quest_items", function(aL)
if os.clock() < as then
return true
end
as = os.clock() + ap
local aM = av()
if af.Boosting then
return true
end
aj.Refresh()
local aN = ag.Cache()
local aO = workspace:GetServerTimeNow()
local aP = not aL.Stay
and os.clock() >= at
and not ag.StatTools.CheckIfRoboBearChallengeIsActive(aN)
if aP then
local aQ = aJ(aL)
if aQ ~= nil then
return aQ
end
end
local aQ = ak.Next(aj.State.Priority , aN.Eggs, function(aQ)
return ag.EggTypes[aQ]
end, function(aQ)
local aR = aN.PlayerActiveTimes[ag.EggTypes[aQ].DisplayName]
return if aR then aO - aR else nil
end, aP, ae.quest_items_keep, ae.quest_items_rare)
if not aQ then
return true
elseif aQ.Kind == "feed" then
return aK(aQ, aL)
elseif not aM then
return true
end
local aR = ag.EggTypes[aQ.Item].DisplayName
local aS = af.Console
aS.Log(`Using {aR} for a quest`)
ag.Event.PlayerActivesCommand{ Name = aR }
aN.PlayerActiveTimes[aR] = aO
return true
end, { "Passive" })
local function aL()
as, at, au = 0, 0, nil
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
aL()
for aM, aN in { "quest_items", "quest_feed_bees", "quest_share_beans", "quest_rj", "quest_level_bees" } do
ad.OnChange(aN, aL)
end
ad.Subscribe("quest_enabled", aL)
return nil
end a.fc=function()local ab=a.cache.fc if not ab then ab={c=aa()}a.cache.fc=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.u()
local ag = a.d8()
local ah = a.dN()
local ai = a.dM()
local aj = a.dL()
.MayUseShards
local ak = 5
local al = 600
local am = 0
local an = false
local function ao(ap)
local aq = ae.Notify
if ap and an and aq then
aq("Rune Shards", ap, { Type = "warning" })
end
an = false
ab.EnabledTasks.rune_shards = ad.shards_use or nil
end
local function ap(aq)	local ar = ah.LastUse()
if ai.InRoboBear() then
return "Not possible during a Robo Bear Challenge"
elseif ah.Amount() <= 0 then
return "You have no Rune Shards"
elseif ai.LeftIn(aq) then
return `There is an anomaly in the {aq} already`
elseif ar and workspace:GetServerTimeNow() - ar < ah.Cooldown() then
return "The game wants a few minutes between two"
elseif not af.FieldNames[aq] then
return `The {aq} is not open for you yet`
end
return nil
end
ab.Add("rune_shards", function(aq)
if os.clock() < am or aq.Stay and not an then
return true
end
am = os.clock() + ak
local ar = ad.shards_field
local as = ap(ar)
if as then
ao(as)
return true
elseif
not an
and not aj(
ah.Amount(),
ad.shards_keep,
ah.LastUse(),
math.max(ad.shards_every * 60, ah.Cooldown()),
workspace:GetServerTimeNow(),
ai.Any()
)
then
return true
end
local at = ae.Console
at.Status(true, `Going to the {ar} to use Rune Shards`)
af.Set(ar)
if af.Find(ae.Root.Position) ~= ar and not ag(ae.FieldPosition, ar) then
if not aq.Cancelled then
at.Warn(`Could not reach the {ar} to use Rune Shards`)
am = os.clock() + al
ao(`Could not reach the {ar}`)
end
return false
end
at.Log(`Using Rune Shards in the {ar}, {ah.Amount()} left before it`)
if ah.Use(ar) then
ao(nil)
elseif not aq.Cancelled then
at.Warn(`Rune Shards started nothing in the {ar}, trying again in {al // 60} minutes`)
am = os.clock() + al
ao"They did not start an anomaly"
end
return false
end, { "Passive" })
local function aq()
am = 0
ab.Cancel("rune_shards", ad.shards_use or an, ae.Task1, "Cancelled", true)
end
for ar, as in { "shards_use", "shards_field", "shards_every", "shards_keep" } do
ac.OnChange(as, aq)
end
ac.OnChange("shards_now", function()
an = true
aq()
end)
aq()
return nil
end a.fd=function()local ab=a.cache.fd if not ab then ab={c=aa()}a.cache.fd=ab end return ab.c end end do local function aa()
return nil
end a.fe=function()local ab=a.cache.fe if not ab then ab={c=aa()}a.cache.fe=ab end return ab.c end end do local function aa()
return nil
end a.ff=function()local ab=a.cache.ff if not ab then ab={c=aa()}a.cache.ff=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.n()
local ad = a.u()
local ae = a.k()
local af = ae.State
local ag = a.b()
.Players
local ah = a.t()
local ai = a.ao()
ac.Add("follow", function(aj)
if not ah.Field or not ah.Following then
local ak = ag:FindFirstChild(af.follow)
local al = if ak and ak:IsA"Player"then ak.Character else nil
local am = if al then al:FindFirstChild"HumanoidRootPart"else nil
local an = if am and am:IsA"BasePart"then ad.Find(am.Position) else nil
if not ak then
ah.Field = nil
elseif an and an ~= ah.Field and not af.follow_fields_bl[an] then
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
aj.SkipSprinklers = true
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
ai.FollowPlayer()
end)
return nil
end a.fg=function()local ab=a.cache.fg if not ab then ab={c=aa()}a.cache.fg=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k()
local ae = ad.State
local af = a.u()
local ag = af.FieldNames
local ah = a.Y()
local ai = a.s().GetBuffTile
local aj = 60
ab.Add("field_winds", function(ak)
local al = workspace:GetServerTimeNow()
local am = ae.winds_fields_bl
local an = ae.field
local ao, ap = 0, 0
local aq
for ar in ag do
if am[ar] then
continue
end
local as = ai(`{ar} Winds`)
if not as then
continue
end
local at = as.Combo
local au = as.TimerDur - (al - as.TimerStart)
if au <= 0 then
continue
end
local av = if ar == an then math.huge else au
if
at < ao
or at == ao and av <= ap
or au < aj and ar ~= ac.FieldName
or not ah(ar)
then
continue
end
aq = ar
ao = at
ap = av
end
if not aq then
return true
end
if aq ~= ac.FieldName then
af.Set(aq, true, true)
end
local ar = ac.Console
ar.Status(true, `Farming {aq} (winds x{ao})`)
return "farm"
end)
local function ak()
ab.Cancel("field_winds", ae.winds_farm, ac.Task1, "Cancelled", true)
end
ak()
ad.OnChange("winds_farm", ak)
return nil
end a.fh=function()local ab=a.cache.fh if not ab then ab={c=aa()}a.cache.fh=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.u()
local ag = a.L().Items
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
af.Farm(aj)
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
end a.fi=function()local ab=a.cache.fi if not ab then ab={c=aa()}a.cache.fi=ab end return ab.c end end do local function aa()
return nil
end a.fj=function()local ab=a.cache.fj if not ab then ab={c=aa()}a.cache.fj=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.u()
local ag = a.T()
local ah = a.L().Items
local ai = "Stump Field"
ab.Add("stump_snail", function()
if not af.FieldNames[ai] or not ah.StumpSnail and not ag.IsMobReady"StumpSnail"then
return true
end
af.Farm(ai)
local aj = ae.Console
aj.Status(true, "Farming Stump Field and training the Stump Snail")
return "farm"
end)
local function aj()
ab.Cancel("stump_snail", ad.snail, ae.Task1, "Cancelled", true)
end
aj()
ac.OnChange("snail", aj)
return nil
end a.fk=function()local ab=a.cache.fk if not ab then ab={c=aa()}a.cache.fk=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.s()
local af = a.u()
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
end a.fl=function()local ab=a.cache.fl if not ab then ab={c=aa()}a.cache.fl=ab end return ab.c end end do local function aa()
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
end a.fm=function()local ab=a.cache.fm if not ab then ab={c=aa()}a.cache.fm=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = a.k()
local af = ae.State
local ag = a.X()
local ah = ag.State
local ai = a.U()
.Rank
local aj = ah.Tasks
local ak = a.u()local al = ak.FieldNames
local am = a.L().Items
local an = a.T()
local ao = a.dq()
local ap = an.IsMobReady
local aq = an.Cache
local ar = a.ec().Equip
local as = a.W().CanSwitchTo
local at = a.fm()
local au= {
["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
["Coconut Field"] = { "Spider Field" },
}
local function av(aw)
return al[aw] == true
and (aw ~= "Stump Field" or not ap"StumpSnail")
and (aw ~= "Coconut Field" or not ap"CoconutCrab")
and (aw ~= "Mountain Top Field" or not am.Mondo)
end
local function aw(ax)
if ax then
for ay, az in ax do
if av(az) then
return az
end
end
end
return nil
end
local function ax(ay)
local az
local aA
if ay == "Blue" then
az, aA = af.quest_best_blue_field, ak.ListBlue()
elseif ay == "Red" then
az, aA = af.quest_best_red_field, ak.ListRed()
elseif ay == "White" then
az, aA = af.quest_best_white_field, ak.ListWhite()
else
return nil
end
if not al[az] then
local aB = af.field
az = if ak.FieldColors[aB] == ay and av(aB) then aB else aA[#aA]
end
if not az then
return nil
end
return if av(az) then az else aw(au[az])
end
local function ay(az)
local aA = az.Field
if aA then
return if av(aA) then aA else nil
end
local aB = az.Color
if not aB then
return nil
end
if az.Type ~= "Petals" then
return ax(aB)
end
return if aB == "Any" then af.field else aw(at[aB])
end
local function az(aA)
if aA.Type == "Duped" then
return "duped tokens"
elseif aA.Type == "Goo" then
return "goo"
end
local aB = if aA.Type == "Petals" then "petals" else "pollen"
return if aA.Color then `{string.lower(aA.Color)} {aB}` else aB
end
local aA = 300
local aB
local aC = 0
local function aD(aE)
local aF = aq().EquippedCollector
if aF == aE then
return true
elseif os.clock() < aC or not aF or not as(aF) then
return false
end
ar(aE)
if aq().EquippedCollector == aE then
aB = aB or aF
return true
end
if not ad.Context.Cancelled then
aC = os.clock() + aA
end
return false
end
local function aE()
local aF = aB
if not aF or os.clock() < aC then
return
end
if aq().EquippedCollector ~= aF then
ar(aF)
end
if aq().EquippedCollector == aF then
aB = nil
else
aC = os.clock() + aA
end
end
local function aF()
local aG= {}
for aH, aI in ah.List do
local aJ = ay(aI)
if aJ then
table.insert(aG, {
Index = aH,
Field = aJ,
Color = if aI.Type ~= "Petals" and not aI.Field then aI.Color else nil,
Tool = aI.Tool,
Score = ag.Score(aI),
Amount = aI.Amount or math.huge,
Current = ag.IsCurrent(aI),
})
end
end
return aG
end
local function aG(aH)
return ak.FieldColors[aH]
end
local aH = a.R()
local aI = a.Q().Now
local aJ
ac.Add("quests", function(aK)
ag.Refresh()
if aI.Leaves ~= aJ then
aJ = aI.Leaves
aH()
end
table.clear(aj)
local aL = ao.QuestFields()
for aM, aN in ai(aF(), aG) do
local aO = aN.Field
local aP = ah.List[aN.Leader]
if not aL and aO ~= af.field and aP.Type ~= "Duped" then
continue
elseif aO == af.field then
ao.Home()
end
if aN.Tool then
if not aD(aN.Tool) then
if aK.Cancelled then
return false
end
continue
end
else
aE()
if aK.Cancelled then
return false
end
end
ak.Farm(aO)
for aQ, aR in aN.Matched do
local aS = ah.List[aR].Type
if aS == "Duped" then
aj.DupedTokens = true
elseif aS == "Petals" then
aj.Petals = true
aj.Blooms = af.quest_near_blooms or nil
elseif aS == "Goo" and af.quest_goo_method == "Gumdrops" then
aK.Gumdrops = true
ac.EnabledTasks.materials = true
end
end
ah.Current = aP
local aQ = #aN.Matched - 1
local aR = if aQ > 0 then ` and {aQ} more` else ""
local aS = ad.Console
aS.Status(true, `Auto Quest: Collecting {az(aP)} in {aO} ({aP.Title}{aR})`)
return "farm"
end
ao.Home()
ah.Current = nil
aE()
return not aK.Cancelled
end)
ae.OnChange("quest_ants", aH)
aH()
local aK = a.ab()
ae.OnChange("quest_near_blooms", aK)
aK()
local function aL()
ag.Reset()
ac.Cancel("quests", af.quest_enabled, ad.Task1, "Cancelled", true)
end
for aM, aN in
{
"quest_enabled",
"quest_all_npcs",
"quest_stickbug",
"quest_anywhere",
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
ae.OnChange(aN, aL)
end
aL()
return nil
end a.fn=function()local ab=a.cache.fn if not ab then ab={c=aa()}a.cache.fn=ab end return ab.c end end do local function aa()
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
end a.fo=function()local ab=a.cache.fo if not ab then ab={c=aa()}a.cache.fo=ab end return ab.c end end do local function aa()
local ab = a.T()
local ac = a.b()
.ReplicatedStorage
local ad = a.bA()
a.fo()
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
end a.fp=function()local ab=a.cache.fp if not ab then ab={c=aa()}a.cache.fp=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.o()
local ag = a.u()
local ah = a.fp()
local ai = a.fo()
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
ag.Farm(an.Field)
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
end a.fq=function()local ab=a.cache.fq if not ab then ab={c=aa()}a.cache.fq=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.u()
local ae = a.dq()
local af = a.bq()
local ag = a.s().IsMobReady
local ah = a.k()
local ai = ah.State
ab.Add("set_field", function()
local aj = ai.field
local ak = ac.Console
ae.Home()
local al = af.FarmField()
if al and al ~= aj then
ad.Farm(al)
ak.Status(true, `Farming boosted {al}`)
return "farm"
end
local am
if aj == "Coconut Field" and ag"CoconutCrab"then
aj = "Spider Field"
am = "Coconut Crab is alive"
elseif aj == "Stump Field" and not ai.snail and ag"StumpSnail"then
aj = "Pine Tree Forest"
am = "Stump Snail is alive"
end
if am then
local an = ai.field
ah.Set("field", aj, true)
local ao = ac.Notify
ao("Field switched", `Switched from {an} to {aj} because {am}.`, { Persistent = true })
ak.Log(`Switched from {an} to {aj} ({am})`)
end
ad.Farm(aj)
ak.Status(true, `Farming {aj}`)
return "farm"
end)
ab.EnabledTasks.set_field = true
return nil
end a.fr=function()local ab=a.cache.fr if not ab then ab={c=aa()}a.cache.fr=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.i()
local ae = ad.Context
local af = a.s()
local ag = a.ea()
local ah = a.ec().Equip
local ai = a.u().Find
local aj = a.c3().GummyLeave
local ak = a.b()
local al = ak.LocalPlayer
local am = ak.WaitWhile
local an = a.eH()
local ao, ap = an.MayUseMicro, an.EXTRA_WAY
local aq = 60
local ar = 5
local as = 600
local at= {}
local function au()
local av = al.CoreStats
return av.Pollen.Value / av.Capacity.Value * 100
end
local function av()
local aw = ad.FieldName
return aw ~= nil and ai(ad.Root.Position) == aw
end
local function aw(ax)
local ay = workspace.Toys:FindFirstChild(ax)
local az = if ay then ay:FindFirstChild"Platform"else nil
if ay and az and az:IsA"BasePart"then
return {
Instance = ay,
Position = az.Position,
}
end
return nil
end
local function ax(ay, az, aA)
if os.clock() < (at[ay] or 0) then
return false
end
if ac.convert_field and not av() and (ad.Root.Position - az.Position).Magnitude >= 20 then
return false
end
return ag.GetCooldown(ay, az.Instance, aA) <= 0
end
local function ay(az, aA)
if
az == "Honey Wreath"
and ac.convert_honey_mask_wreath
and not ad.Character:FindFirstChild"Honey Mask"
and not ah"Honey Mask"
then
return
end
local aB = ad.Task2
local aC = aj() and ag.DoToy(az, aA)
ad.Task2 = aB
local aD = aC and am(function()
return not ae.Cancelled and au() >= ac.convert_honey_at
end, 2)
if not aD and not ae.Cancelled then
at[az] = os.clock() + aq
end
end
local az
local aA = 0
local function aB()
local aC = az
if not aC then
return
elseif al.CoreStats.Pollen.Value <= aC.Pollen * 0.5 then
az = nil
elseif os.clock() - aC.At > ar + 1 then
az = nil
aA = os.clock() + as
assert(ad.Console).Warn"The Micro-Converter did not empty the bag, converting at the hive"
end
end
local function aC(aD, aE)
local aF = aD.PlayerActiveTimes["Micro-Converter"]
local aG = ad.BoostMicros
local aH = ao(ac.convert_micro_boost, aG, ac.boost_micros_most)
if
ac.convert_instant
and ac.convert_allowed_instants["Micro Converter"]
and not (aF and aE - aF < ar)
and aH
and os.clock() >= aA
and (aD.Eggs["Micro-Converter"] or 0) > ac.convert_micro_keep
and av()
then
ad.BoostMicros = if aG then aG + 1 else nil
az = { Pollen = al.CoreStats.Pollen.Value, At = os.clock() }
assert(ad.Console).Log"Using a Micro-Converter"
af.Event.PlayerActivesCommand{ Name = "Micro-Converter" }
aD.PlayerActiveTimes["Micro-Converter"] = aE
return true
end
return false
end
local function aD(aE, aF)
local aG = ac.convert_allowed_instants
local aH = not ae.Passive
local aI = aE.Eggs
local aJ = aw"Honey Wreath"
if aG["Honey Wreath"] and aH and aJ and ax("Honey Wreath", aJ, aE) then
ay("Honey Wreath", aJ)
return "restart"
end
if aC(aE, aF) then
return "used"
end
local aK = aG["Ticket Converters"]
and (ad.Boosting ~= nil or not ac.convert_ticket_boost)
and (aI.Ticket or 0) > ac.convert_ticket_keep
if aK and aH then
local aL = (ad.Root.Position - al.SpawnPos.Value.Position).Magnitude
local aM, aN
local aO = math.huge
for aP, aQ in { "Instant Converter", "Instant Converter B", "Instant Converter C" } do
local aR = aw(aQ)
local aS = if aR then (ad.Root.Position - aR.Position).Magnitude else math.huge
if
aR
and aS < aO
and aS <= aL + ap
and ax(aQ, aR, aE)
then
aM, aN, aO = aQ, aR, aS
end
end
if aM and aN then
ay(aM, aN)
return "restart"
end
end
return nil
end
return {
Run = aD,
Micro = aC,
Watch = aB,
GetBagPercentage = au,
}
end a.fs=function()local ab=a.cache.fs if not ab then ab={c=aa()}a.cache.fs=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.s()
local ag = af.Cache
local ah = a.V()
local ai = a.u().Find
local aj = a.c3().Move
local ak = a.fs()
local al = a.aS()
.Run
local am = a.ec().Equip
local an = a.bq()
local ao = a.bv()
.EMPTY
local ap = a.i()
local aq = ap.Context
local ar = a.b()
local as = ar.WaitWhile
local at = ar.RunService
local au = ar.LocalPlayer
local av = 8
local aw = false
local ax
local ay = an.BagWatch()
local function az()
ax = nil
end
ad.Subscribe("convert_wait", az)
ad.Subscribe("convert_honey_at", az)
local function aA()	local aB = ak.GetBagPercentage()
if ae.convert_wait then
local aC = math.min(ae.convert_honey_at, 95)
if not ax and aB >= aC then
ax = os.clock()
elseif aB < aC then
ax = nil
end
end
return aB
end
local function aB()
ap.Humanoid.Health = 0
au.CharacterAdded:Wait()
aq.Cancelled = nil
task.wait(1)
end
local function aC(aD)
local aE = au.SpawnPos.Value.Position
local aF = ap.Root
local aG = workspace:GetServerTimeNow()
local aH = aD.Whirligig
if (not aH or aG - aH > 180) and (aE - aF.Position).Magnitude > 9 then
af.Event.PlayerActivesCommand{
Name = "Whirligig",
}
local function aI()
if aq.Cancelled or aq.Cancelled2 then
return false
end
local aJ = aE.X - aF.Position.X
local aK = aE.Z - aF.Position.Z
local aL = aJ * aJ + aK * aK
return aL >= 81
end
if not as(aI, 4) or aq.Cancelled or aq.Cancelled2 then
return false
end
end
return true
end
local function aD()
if not ae.convert_balloon_bag then
return false
elseif not ae.convert_balloon_bloat then
return true
end
local aE = af.GetBuffTile"Bubble Bloat"
local aF = if aE then aE.Obj:FindFirstChild"BG"else nil
local aG = if aF then aF:FindFirstChild"Bar"else nil
return aG ~= nil and aG:IsA"Frame"and aG.Size.Y.Scale > 0.8
end
local function aE(
aF,
aG,
aH,
aI,
aJ
)
local aK = ap.FieldName
if not aK or af.GetBuffInfo"Festive Blessing"then
return false
end
local aL = aF.Eggs
local aM = ae.convert_snowflake
and aH >= ae.convert_snowflake_at
and (aL.Snowflake or 0) > 0
and (not aG.Snowflake or aI - aG.Snowflake> 3)
and not af.GetBuffInfo"Cool Breeze"
local aN = ae.convert_coconut_stand
and ae.convert_coconut_use
and aH >= ae.convert_coconut_use_at
and (aL.Coconut or 0) > 0
and (not aG.Coconut or aI - aG.Coconut> 10)
if not (aM or aN) or ai(aJ.Position) ~= aK then
return false
end
if aM then
af.Event.PlayerActivesCommand{ Name = "Snowflake" }
aG.Snowflake= aI
return true
end
if aN then
af.Event.PlayerActivesCommand{ Name = "Coconut" }
aG.Coconut= aI
return true
end
return false
end
local function aF(aG, aH, aI)
if
aG
and ae.convert_honey_mask
and not aH:FindFirstChild"Honey Mask"
and not am"Honey Mask"
then
return "restart"
end
if aG and ae.convert_reset then
aB()
elseif aG and ae.convert_instant and ae.convert_allowed_instants.Whirligig then
aC(aI or ag().PlayerActiveTimes)
end
return "balloon"
end
local function aG(
aH,
aI,
aJ
)
if aq.Cancelled or aq.Cancelled2 then
return nil
end
local aK = aA()
local aL = if aH then ag() else nil
local aM = if aL then aL.PlayerActiveTimes else nil
local aN = workspace:GetServerTimeNow()
ak.Watch()
if aM then
local aO = aM["Micro-Converter"]
local aP = aM.Coconut
if aO and aN - aO < 5 or aP and aN - aP < 10 then
return nil
end
end
local aO = ap.Character
local aP = ap.Root
if aL and aM and aE(aL, aM, aK, aN, aP) then
return nil
end
local aQ = au.CoreStats
local aR = ai(aP.Position) ~= nil
and ay(aQ.Pollen.Value, aQ.Capacity.Value, os.clock())
local aS = ae.convert_after_boost and aR
local aT = if aH and ae.scorching then af.GetBuffTile"Scorching Star Aura"else nil
if aT then
local aU = aT.TimerStart + aT.TimerDur - aN
if aR and aL and aU > av and not af.GetBuffInfo"Festive Blessing"then
ak.Micro(aL, aN)
end
return nil
end
if
aH
and not aS
and (
ae.pop_star and (af.GetBuffInfo"Pop Star Aura"or af.GetBuffInfo"Tidal Surge")
or ae.gummy_star and af.GetBuffInfo"Gummy Star Aura"
or af.GetBuffInfo"Festive Blessing"
)
then
return nil
end
if aH and not aI and ap.ConvertNow and aK > ao * 100 then
local aU = if aL and ae.convert_instant then ak.Run(aL, aN) else nil
if aU then
return if aU == "restart" then "restart" else nil
end
return "honey"
end
if aH and not aJ and not aS and an.DelayConvert() then
return nil
end
if
aL
and not aJ
and not aI
and ae.convert_honey
and ae.convert_instant
and aK >= ae.convert_honey_at
then
local aU = ak.Run(aL, aN)
if aU then
return if aU == "restart" then "restart" else nil
end
end
if aI and aK > 0 then
return "honey"
end
local aU = if ae.convert_balloon and (not ap.Boosting or aw)
then ag().HiveBalloon
else nil
aw = aw and aI == true and aU ~= nil
if aI and aU and aD() then
aw = true
return "balloon"
end
if aU then
local aV = af.GetBuffInfo"Balloon Blessing"
if not aV or 3600 - (aN - aV) <= ae.convert_balloon_at * 60 then
aw = true
return aF(aH, aO, aM)
end
end
if ae.convert_wait and (not ax or os.clock() - ax < ae.convert_wait_time) then
return nil
end
if
(aU or ae.convert_honey)
and aK >= ae.convert_honey_at
and (
not ae.convert_field
or ax == 0
or ap.FieldName and ai(aP.Position) == ap.FieldName
or (aP.Position - ah.MasterRoomShop).Magnitude < 20
)
then
if aU and aD() then
return aF(aH, aO, aM)
end
if ae.convert_honey and not af.GetBuffInfo"Festive Blessing"then
if ae.convert_reset then
aB()
end
return "honey"
end
end
return nil
end
local aH
ac.Add("convert", function(aI, aJ)
if not aH and au:FindFirstChild"Honeycomb"then
aH = au.Honeycomb.Value
end
if
not aH
or (not aJ and not ae.convert_honey and not ae.convert_balloon and not ap.ConvertNow)
then
return true
end
local aK = aH.Phase
local aL = aH.Platform.Value
local aM = aG(true, aK.Value ~= "Idle", aJ)
if not aM and not aJ then
return true
elseif aM == "restart" then
return false
end
local aN = ap.Console
aN.Status(true, "Converting", if aJ then "honey for rbc" else aM)
while aG(nil, true) and at.Heartbeat:Wait() do
if not aj(au.SpawnPos.Value.Position, "Hive") then
return false
end
if ae.convert_balloon and ae.convert_enzymes and ag().HiveBalloon then
al(aI, { Skip = true, Enzymes = true })
end
if ae.convert_cool_breeze and not af.GetBuffInfo"Cool Breeze"then
local aO = ag()
local aP = aO.PlayerActiveTimes
local aQ = workspace:GetServerTimeNow()
if (aO.Eggs.Snowflake or 0) > 0 and (not aP.Snowflake or aQ - aP.Snowflake> 3) then
af.Event.PlayerActivesCommand{ Name = "Snowflake" }
aP.Snowflake= aQ
end
end
if aL and aK.Value == "Idle" then
af.Button("Hives", nil, au, aL)
as(function()
return aK.Value == "Idle"
end, 2)
if aK.Value == "Idle" then
aN.Error"Failed to press convert button"
end
end
if ae.convert_festive_gift then
end
as(function()
return not aq.Cancelled
end, 1)
end
as(function()
return not aq.Cancelled
end, 5)
return not aq.Cancelled
end, { "ComboField", "NoField", "SkipConvert" })
ac.EnabledTasks.convert = true
return nil
end a.ft=function()local ab=a.cache.ft if not ab then ab={c=aa()}a.cache.ft=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.ec().Equip
local ad = a.i()
local ae = a.k()
local af = ae.State
ab.Add("mask", function(ag)
local ah = af.convert_default_mask
local ai = ad.Character
local aj = not ai:FindFirstChild(ah) and not ac(ah)
return not aj
end, { "ComboField", "SkipMask" })
local function ag()
local ah = af.convert_honey_mask or af.convert_honey_mask_wreath
ab.Cancel("mask", ah, ad.Task2, "Cancelled2", true)
end
ag()
ae.OnChange("convert_honey_mask", ag)
ae.OnChange("convert_honey_mask_wreath", ag)
return nil
end a.fu=function()local ab=a.cache.fu if not ab then ab={c=aa()}a.cache.fu=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.c3()
local ae = a.c0().Pathfind
local af = a.u()
ab.Add("move_to_field", function(ag)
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
local al = ag.Origin
if al and af.Find(al) == aj then
ak = al
elseif aj == "Coconut Field" then
ak += Vector3.new(0, 0, -10)
end
if not ae(ak, aj) then
return false
end
return af.Find(ah.Position) == aj
end, { "NoField" })
ab.EnabledTasks.move_to_field = true
return nil
end a.fv=function()local ab=a.cache.fv if not ab then ab={c=aa()}a.cache.fv=ab end return ab.c end end do local function aa()a.g()
return function(ac)
local ad = ac.Avoid or {}
ac.Avoid = ad
ac.SkipMask = true
ac.SkipMats = true
ac.SkipConvert = true
ac.SkipSprinklers = true
ac.SkipAvoidMobs = true
ac.SkipStatus = true
return ad
end
end a.fw=function()local ab=a.cache.fw if not ab then ab={c=aa()}a.cache.fw=ab end return ab.c end end do local function aa()a.g()
local ac = a.k().State
local ad = a.aS()
.Run
return function(ae, af)
local ag = if ac.stingers then ac.stingers_wl[af] else nil
local ah = if ac.starsaw then ac.starsaw_wl[af] else nil
if ag or ah then
ad(ae, {
Skip = true,
Stingers = ag,
StarSaw = ah,
})
end
end
end a.fx=function()local ab=a.cache.fx if not ab then ab={c=aa()}a.cache.fx=ab end return ab.c end end do local function aa()local ab = a.n()
local ac = a.i()
local ad = a.L().Items
local ae = a.fw()
local af = a.fx()
local ag
ab.Add("avoid_mondo", function(ah)
if ac.FieldName ~= "Mountain Top Field" then
ag = nil
return true
end
local ai = ad.Mondo
if not ai then
ab.EnabledTasks.avoid_mondo = nil
ag = nil
return true
end
if not ag or not ag.Parent then
local aj = ai:FindFirstChild"HumanoidRootPart"
ag = if aj and aj:IsA"BasePart"then aj else nil
end
if not ag then
return true
end
af(ah, "Mondo Chick")
local aj = ae(ah)
aj[ag] = 40
ah.Range = nil
return true
end, { "NoField" })
return nil
end a.fy=function()local ab=a.cache.fy if not ab then ab={c=aa()}a.cache.fy=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items
local ae = a.b()
.LocalPlayer
local af = a.fw()
local ag = a.fx()
local ah
ab.Add("avoid_snail", function(ai)
local aj = ad.StumpSnail
if not aj then
ab.EnabledTasks.avoid_snail = nil
ah = nil
return true
end
if ac.FieldName ~= "Stump Field" then
ah = nil
return true
end
if ah and not ah.Parent then
ah = nil
end
if not ah then
local ak = aj:FindFirstChild"Target"
local al = aj:FindFirstChild"HumanoidRootPart"
if al and al:IsA"BasePart"and ak and ak:IsA"ObjectValue"then
local am = ak.Value
if am and am.Name == ae.Name then
ah = al
end
end
end
if not ah then
return true
end
ag(ai, "Stump Snail")
local ak = af(ai)
ak[ah] = 25
ai.Range = nil
return true
end, { "NoField" })
return nil
end a.fz=function()local ab=a.cache.fz if not ab then ab={c=aa()}a.cache.fz=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items
local ae = a.fw()
ab.Add("avoid_vicious", function(af)
local ag = ad.Vicious
if not ag then
ab.EnabledTasks.avoid_vicious = nil
return true
end
if ag.Field ~= ac.FieldName then
return true
end
local ah = ae(af)
for ai, aj in ad.Avoid do
ah[ai] = aj
end
af.Origin = ag.Root.Position
af.Range = 30
local ai = workspace.Particles.WTs:FindFirstChild"WaitingThorn"
if ai and ai:IsA"BasePart"then
af.NoFarm = true
af.Origin = ai.Position + Vector3.new(0, 0, 5)
af.Range = 6
end
return true
end, { "NoField" })
return nil
end a.fA=function()local ab=a.cache.fA if not ab then ab={c=aa()}a.cache.fA=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = a.fw()
local af = a.L().Items.Aphid
local ag
local ah
ac.Add("avoid_aphid", function(ai)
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
end, { "NoField" })
return nil
end a.fB=function()local ab=a.cache.fB if not ab then ab={c=aa()}a.cache.fB=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = a.k().State
local af = a.L().Items
local ag = a.u().Find
local ah = a.el().Away
local ai = 14
ac.Add("avoid_windy", function(aj)
local ak = ad.FieldName
if not ae.avoid_mobs or not ak or next(af.WindyMob) == nil then
return true
end
local al = ag(ad.Root.Position) == ak
for am in af.WindyMob do
local an = am:FindFirstChild"HumanoidRootPart"
if not am.Parent or not an or not an:IsA"BasePart"or ag(an.Position) ~= ak then
continue
end
local ao= aj.Avoid or {}
if ao[an] then
continue
elseif al and not ah(an, ai) then
return false
end
ao[an] = ai
aj.Avoid = ao
end
return true
end, { "NoField" })
ac.EnabledTasks.avoid_windy = true
return nil
end a.fC=function()local ab=a.cache.fC if not ab then ab={c=aa()}a.cache.fC=ab end return ab.c end end do local function aa()
return nil
end a.fD=function()local ab=a.cache.fD if not ab then ab={c=aa()}a.cache.fD=ab end return ab.c end end do local function aa()
local ab = 14
local ac, ad = 6, 8
local ae = 5
local af = 1.12
local ag, ah = 2, 0.5
local function ai(aj, ak)
return math.sqrt(aj * aj + ak * ak)
end
local function aj(
ak,
al,
am,
an,
ao,
ap,
aq
)
local ar, as = ak - am, al - an
local at = ai(ar, as)
if at <= ao then
return ak, al
end
local au, av = ap - ak, aq - al
local aw = au * au + av * av
if aw > 0 then
local ax = math.clamp(-(ar * au + as * av) / aw, 0, 1)
local ay, az = ak + au * ax, al + av * ax
if ai(ay - am, az - an) <= ao then
return ay, az
end
end
local ax, ay = ap - am, aq - an
local az = ai(ax, ay)
local aA, aB = ar / at, as / at
if az > 0 then
aA, aB = aA + ax / az, aB + ay / az
end
local aC = ai(aA, aB)
if aC < 0.01 then
return am, an
end
return am + aA / aC * ao, an + aB / aC * ao
end
local function ak(al, am, an, ao, ap)
local aq, ar = al - an.X, am - an.Z
local as = aq * ao + ar * ap
local at = as * as - (aq * aq + ar * ar - an.Radius * an.Radius)
return if at <= 0 then 0 else math.max(-as + math.sqrt(at), 0)
end
local function al(am, an, ao, ap)
local aq= {}
local ar= {}
for as, at in am do
local au = math.max(ai(at.X - an, at.Z - ao) - at.Radius, 0) / ap
if au <= at.To then
table.insert(aq, at)
local av = if at.Group ~= nil then 1 else 0
ar[at] = (at.Value + av) * math.exp(-math.max(au, at.From) / ae)
end
end
if #aq > ab then
table.sort(aq, function(as, at)
return ar[as] > ar[at]
end)
for as = #aq, ab + 1, -1 do
aq[as] = nil
end
end
return aq
end
local function am(
an,
ao,
ap,
aq,
ar,
as,
at,
au
)
if ap <= 0 or #aq == 0 then
return nil
end
local av = al(aq, an, ao, ap)
local aw = #av
if aw == 0 then
return nil
end
local ax, ay= table.create(aw, 0), table.create(aw, 0)
for az, aA in av do
local aB, aC, aD = bit32.lshift(1, az), 0, 0
for aE, aF in av do
if aA.Either ~= nil and aF.Either == aA.Either then
aB = bit32.bor(aB, bit32.lshift(1, aE))
end
if aA.Group ~= nil and aF.Group == aA.Group then
aC = bit32.bor(aC, bit32.lshift(1, aE))
aD += 1
end
end
ax[az] = aB
ay[az] = if aD > 0 and aD >= (ar[aA.Group] or aD) then aC else 0
end
local function az(
aA,
aB,
aC,
aD,
aE,
aF,
aG,
aH,
aI,
aJ,
aK
)
local aL = av[aG]
local aM = ai(aL.X - aB, aL.Z - aC)
local aN = aD + math.max(aM - aL.Radius, 0) / ap
if aN > aL.To then
return
end
local aO = math.max(aN, aL.From) + aL.Hold
local aP = math.exp(-aO / ae)
local aQ = aL.Value
if not aH and au ~= nil and aL.ID == au then
aQ *= af
end
local aR = ay[aG]
local aS = aR ~= 0 and bit32.band(aF, aR) == aR
if aS then
aQ += as
end
local aT = aE + aQ * aP
local aU = aT + ag * aP
if aR ~= 0 and not aS then
aU += ah * as * aP
end
local aV = #aA
local aW = aA[ad]
if aW and aW.Hope >= aU or at and at(aB, aC, aL.X, aL.Z) then
return
end
for aX, aY in aA do
if aY.Used == aF and aY.Last == aG then
if aY.Hope >= aU then
return
end
table.remove(aA, aX)
aV -= 1
break
end
end
local aX = aV + 1
while aX > 1 and aA[aX - 1].Hope < aU do
aX -= 1
end
if aX > ad then
return
end
table.insert(aA, aX, {
X = aB,
Z = aC,
Time = aD,
Value = aE,
Used = aF,
Count = if aH then aH.Count + 1 else 1,
Last = aG,
First = if aH then aH.First else aG,
Second = if aH then if aH.Count == 1 then aG else aH.Second else 0,
FirstX = aI,
FirstZ = aJ,
FirstLeave = aK,
Total = aT,
Done = aO,
Hope = aU,
})
aA[ad + 1] = nil
end
local aA= {}
for aB in av do
az(aA, an, ao, 0, 0, ax[aB], aB, nil, 0, 0, 0)
end
local aB
for aC, aD in aA do
if not aB or aD.Total > aB.Total then
aB = aD
end
end
for aC = 2, ac do
local aD= {}
for aE, aF in aA do
local aG = av[aF.Last]
for aH, aI in av do
if bit32.btest(aF.Used, bit32.lshift(1, aH)) then
continue
end
local aJ, aK = aj(aF.X, aF.Z, aG.X, aG.Z, aG.Radius, aI.X, aI.Z)
local aL = aF.Time + ai(aJ - aF.X, aK - aF.Z) / ap
if aL > aG.To then
continue
end
local aM = math.max(aL, aG.From) + aG.Hold
if aM > aI.To then
continue
end
local aN = aF.Count == 1
local aO, aP = if aN then aJ else aF.FirstX, if aN then aK else aF.FirstZ
if aM > aL then
local aQ, aR = aI.X - aJ, aI.Z - aK
local aS = ai(aQ, aR)
if aS > 0.01 then
local aT = math.min(ap * (aM - aL), ak(aJ, aK, aG, aQ / aS, aR / aS), aS)
aJ, aK = aJ + aQ / aS * aT, aK + aR / aS * aT
end
end
az(
aD,
aJ,
aK,
aM,
aF.Value + (aF.Total - aF.Value) * math.exp((aF.Done - aM) / ae),
bit32.bor(aF.Used, ax[aH]),
aH,
aF,
aO,
aP,
if aN then aM else aF.FirstLeave
)
end
end
if #aD == 0 then
break
end
for aE, aF in aD do
if not aB or aF.Total > aB.Total then
aB = aF
end
end
aA = aD
end
if not aB then
return nil
end
local aC = av[aB.First]
local aD = ai(aC.X - an, aC.Z - ao)
local aE = math.max(aD - aC.Radius, 0) / ap
local aF, aG, aH = aB.FirstX, aB.FirstZ, aB.FirstLeave
if aB.Count == 1 then
local aI = if aD > aC.Radius then (aD - aC.Radius) / aD else 0
aF, aG = an + (aC.X - an) * aI, ao + (aC.Z - ao) * aI
aH = aB.Done
end
return {
ID = aC.ID,
X = aF,
Z = aG,
Leave = aH,
Item = aC,
Then = av[aB.Second],
Spare = if aC.From > aE then math.max(aC.To - aE, 0) else 0,
Count = aB.Count,
Value = aB.Total,
}
end
return { Corner = aj, Exit = ak, Best = am }
end a.fE=function()local ab=a.cache.fE if not ab then ab={c=aa()}a.cache.fE=ab end return ab.c end end do local function aa()
local ab= {
["Red Boost"] = { Seconds = 15, Most = 10, Gain = 0.2 },
Focus = { Seconds = 20, Most = 10, Gain = 0.03 },
Haste = { Seconds = 20, Most = 10, Gain = 0.03 },
Melody = { Seconds = 30, Most = 1, Gain = 0.3 },
["Baby Love"] = { Seconds = 30, Most = 1, Gain = 1 },
Inspire = { Seconds = 5, Most = 50, Gain = 1 },
["Beesmas Cheer"] = { Seconds = 10, Most = 1, Gain = 0.5 },
["Festive Blessing"] = { Seconds = 10, Most = 1, Gain = 0.4 },
}
local ac= {
Scratch = 1,
["Festive Mark"] = 4,
["Pollen Mark"] = 2,
["Honey Mark"] = 1,
["Mark Surge"] = 1.5,
["Flame Fuel"] = 1.5,
Inferno = 1.5,
Triangulate = 1.5,
["Festive Gift"] = 2,
["Fuzz Bombs"] = 1,
["Pollen Haze"] = 1,
Tornado = 1.5,
["Surprise Party"] = 1,
Rage = 0.4,
["Bear Morph"] = 8,
}
local ad = 0.7
local ae= { ["Red Boost"] = true, ["Blue Boost"] = true, ["White Boost"] = true }
local af = 2.5
local ag= { ["Flame Fuel"] = 2, Inferno = 3 }
local ah = 0.5
local function ai(aj, ak)
if not aj then
return ad
end
local al = ac[aj] or ad
local am = ab[aj]
if am then
local an = ak.Buff(aj)
local ao = if an then math.clamp(an.Left, 0, am.Seconds) else 0
local ap = if an and ao > 0 then math.min(an.Stacks, am.Most) else 0
local aq = math.min(ap + 1, am.Most)
local ar = 1 + ap * am.Gain
al = (aq - ap) * am.Gain / ar * ao
+ aq * am.Gain / (1 + aq * am.Gain) * (am.Seconds - ao) * ah
end
if ae[aj] then
al = (if aj == "Red Boost" then al else 0.3) + (if ak.StarWaits then af else 0)
elseif ak.Star then
al += ag[aj] or 0
end
return al
end
return { Ability = ai, Other = ad }
end a.fF=function()local ab=a.cache.fF if not ab then ab={c=aa()}a.cache.fF=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.n()
local ae = a.X().State.Tasks
local af = a.k()
local ag = af.State
a.fE()
local ai = a.fF()
local aj = a.aZ()
local ak = a.dc()
local al = a.bu()
local am = a.F()
local an = a.dd()
.Hint
local ao = a.de()local ap = a.Q()
local aq = ap.Now
local ar = a.aQ()
local as = a.s()
local at, au = as.GetBuffTile, as.GetBuffInfo
local av = a.E()
.BestSpot
local aw = a.u().Find
local ax = a.L().Items
local ay = a.b()
.LocalPlayer.CoreStats
local az = a.v()
local aA = a.bs()
local aB, aC, aD, aE = 2.6, 2.4, 3.4, 5
local aF = 4
local aG = 2
local aH, aI = 0.07, 0.1
local aJ, aK, aL = 1.5, 3, 8
local aM = 0.2
local aN, aO = 0.5, 4
local aP = 5
local aQ, aR = 6, 0.8
local aS, aT = 7, 3
local aU, aV = 3, 14
local aW = 2.5
local aX, aY = 0.15, 0.02
local aZ, a_, a0 = 0.5, 0.25, 6
local a1, a2, a3 = 4.5, 1, 4
local a4, a5, a6 = 8, 0.7, 2.5
local a7, a8, a9 = 7, 4, 0.3
local b, ba = 1.8, 1.5
local bb, bc, bd = 0.1, 0.5, 6
local c = 0.7
local d = 6
local e, f, g, h = 15, 0.25, 4, 1.5
local i, j = 4, 3
local k, l, m, n = 1.25, 5, 8, 0.3
local o = 4
local p = 1.3
local q= {}
local function r(s)
local t = ar.Parse(ar.Default)
local u = if type(s) == "string" then ar.Parse(s) else t
for v, w in t do
local y = table.find(u, w) or v
q[w] = math.clamp(p ^ (v - y), 0.2, 5)
end
end
r(ag.farm_priorities)
af.Subscribe("farm_priorities", r)
local function s(t)
return q[t] or 1
end
local function t(u)
local v = at(u)
if not v then
return nil
end
local w = v.TimerStart + v.TimerDur - workspace:GetServerTimeNow()
return if w > 0 then { Left = w, Stacks = v.Combo or 1 } else nil
end
local function u()
local v = workspace:GetServerTimeNow()
for w, y in { "Cloud Boost", "Cloud Boost+" } do
local z = au(y)
if z and v - z < 3 then
return true
end
end
return false
end
local function v(
w,
y,
z,
A,
B,
C
)
local D= {}
for E, F in ax.Flame do
if az(E, F, ax.Flame, E) == y and aA(E, w.Origin, w.Range) then
table.insert(D, { X = E.X, Z = E.Z })
end
end
if #D == 0 then
return
end
local function E(F, G)
local H = 0
for I, J in D do
local K, L = J.X - F, J.Z - G
if K * K + L * L <= e * e then
H += 1
if H >= g then
break
end
end
end
return H
end
if B then
for F, G in z do
G.Value *= 1 + f * E(G.X, G.Z)
end
end
local F = ac.Root.Position
local G = E(F.X, F.Z)
if G < g and (B or G == 0) then
local H, I = av(D, e)
if H and I > G and (H.X - F.X) ^ 2 + (H.Z - F.Z) ^ 2 > (e / 3 + 1) ^ 2 then
A("flames", H.X, H.Z, e / 3, 0, 60, if C then j else h)
end
end
end
local function w(
y,
z,
A,
B
)
local C = os.clock()
local D= af.Values
local E, F = y.Origin, y.Range
local G = ae.Petals
local H = if D.petals or G then ax.Field[z] else nil
local I= if H then H.Petal else {}
for J, K in I do
local L = if K.Color then string.lower(K.Color) else nil
if L and not G and not D[`petals_{L}`] or not aA(J, E, F) then
continue
end
local M = if L then D[`petals_{L}_prio`] else nil
local N = (if G then a3 else a2)
+ (if type(M) == "number" then M * a_ else 0)
B(J, J.X, J.Z, a1, 0, K.End - C, N * s"petals")
table.insert(A, { ID = J, X = J.X, Z = J.Z, Range = a1, Bucket = I, Key = J })
end
local J = D.pop_star and (au"Pop Star Aura"or au"Tidal Surge") ~= nil
if next(ax.Bubble) ~= nil and (D.bubbles or aq.Bubbles or J) then
local K = (if J or aq.Bubbles then a6 else a5) * s"bubbles"
for L, M in ax.Bubble do
local N = M.Position
if az(N, M, ax.Bubble, L) == z and aA(N, E, F) then
B(M, N.X, N.Z, a4, 0, M.End - C, K)
table.insert(
A,
{ ID = M, X = N.X, Z = N.Z, Range = a4, Bucket = ax.Bubble, Key = L }
)
end
end
end
if ad.EnabledTasks.clouds and next(ax.Cloud) ~= nil and not u() then
for K, L in ax.Cloud do
local M = L.Plane.Position
if az(M, L, ax.Cloud, K) == z and aA(M, E, F) then
B(L, M.X, M.Z, a7, a9, 60, a8 * s"clouds")
end
end
end
if ad.EnabledTasks.fuzz_bombs and next(ax.Fuzzbomb) ~= nil then
for K, L in ax.Fuzzbomb do
local M = L.Plane.Position
if az(M, L, ax.Fuzzbomb, K) == z and aA(M, E, F) then
B(L, M.X, M.Z, b, 0, 60, ba * s"fuzz_bombs")
table.insert(
A,
{ ID = L, X = M.X, Z = M.Z, Range = b + 0.2, Bucket = ax.Fuzzbomb, Key = K }
)
end
end
end
end
local function y(
z,
A,
B,
C,
D
)
local E = os.clock()
local F= {}
local G= {}
local H, I = z.Origin, z.Range
local J = ac.Root.Position
local K = aK
local function L(M, N, O, P, Q, R, S)
local T= { ID = M, X = N, Z = O, Radius = P, From = Q, To = R, Hold = 0, Value = S }
table.insert(F, T)
return T
end
local M = t"Scorching Star Aura"~= nil
local N= {
Buff = t,
StarWaits = ag.scorching and ax.Scorching ~= nil and not M,
Star = M,
}
local O = 0
local P = if B.Tokens then ax.Field[A] else nil
if P then
local function Q(R, S, T, U, V)
local W = ax.TokensIdMap[R]
local X = if W then W.End - E else 60
if U and X > 0.5 then
O += T * c
end
if not z.IgnoreHeight and math.abs(S.Y - J.Y) > d then
return
end
if (z.XFlame or not V) and not aA(S, H, I) then
return
end
table.insert(D, { ID = R, X = S.X, Z = S.Z, Range = aF })
L(R, S.X, S.Z, aD, 0, X - C, T)
end
local function R(S)
local T = ax.TokensIdMap[S]
return if T then T.Name else nil
end
local S, T = s"prio_token", s"token"
for U, V in P.PriorityToken do
local W = R(U)
if P.Sticker[U] then
Q(U, V , m * S, false, true)
elseif P.ItemToken[U] then
Q(U, V , l * S, false, true)
else
local X = if W and ax.TaskPrioTokens[W] then o else 0
Q(U, V , (ai.Ability(W, N) * k + X) * S, true, true)
end
end
for U, V in P.BuffToken do
local W= V
if W.Name == "Precision" then
local X = if B.Targets then aJ * 2 + aK else ai.Other
local Y = if B.Targets and al.NeedsPrecision() then aL else 0
Q(U, W.Pos, (X + Y) * S, true, true)
else
Q(U, W.Pos, ai.Ability(W.Name, N) * T, true)
end
end
for U, V in P.Token do
Q(U, V , ai.Ability(R(U), N) * T, P.ItemToken[U] == nil)
end
if ag.honey_tokens or aq.Honey then
for U, V in P.TreatToken do
Q(U, V , (if aq.Honey then 1 else n) * T, false)
end
end
local U = s"token_link"
for V, W in P.TokenLink do
Q(V, W , (ai.Other + O) * U, false, true)
end
end
if B.Targets then
local Q = s"precise"
K = (aK + O + (if al.NeedsPrecision() then aL else 0)) * Q
local R = ag.convert_precise_stand
and ay.Pollen.Value / ay.Capacity.Value * 100 >= ag.convert_precise_stand_at
for S, T in ax.Precise do
if T.Field ~= A then
continue
end
local U, V = T.Position, T.End - E - C
if T.Touched then
local W = V + aM
if W > 0 and (O > 1 or R) then
local X = L(
`shot {S}`,
U.X,
U.Z,
aB,
W + aI,
math.max(W - aH, 0.02),
(aN + O + (if R then aO else 0)) * Q
)
X.Either = ax.PreciseGroup[S]
end
continue
elseif am.Confirm.Waiting(S, E) then
continue
end
local W = ax.PreciseGroup[S] or 0
G[W] = (G[W] or 0) + 1
if z.XFlame and not aA(U, H, I) then
continue
end
L(S, U.X, U.Z, aB, 0, V, aJ * Q).Group = W
end
end
local Q = am.Confirm.Delay()
if ag.showers or aq.Showers then
local R = (ai.Ability("Inspire", N) + aP) * s"showers"
for S, T in ax.Shower do
local U = T.Start + aG - Q - E
if
U > 0
and az(S, T, ax.Shower, S) == A
and aA(S, H, I)
then
L(S, S.X, S.Z, aC, U + aI, math.max(U - aH, 0.02), R)
end
end
end
local function R(S, T, U, V, W)
local X = T.End - Q - E
if
X > 0
and az(S, T, U, S) == A
and (W >= aV or not z.XFlame or aA(S, H, I))
then
local Y = if T.First then aT else aS
L(S, S.X, S.Z, Y, X + aI, math.max(X - V, 0.02), W)
end
end
if ao.Wanted() then
for S, T in ax.Coconut do
R(S, T, ax.Coconut, math.max(T.End - T.Start - aW, aH), aU * s"coconuts")
end
end
if ao.ComboWanted() then
for S, T in ax.ComboCoconut do
R(S, T, ax.ComboCoconut, aH, aV)
end
end
local S, T = an()
if S and aw(S) == A and aA(S, H, I) then
local U, V = S.X - J.X, S.Z - J.Z
if U * U + V * V > aQ * aQ then
L(S, S.X, S.Z, aQ - 1, 0, T, aR * s"showers")
end
end
if B.Lobs and next(ax.Lob) ~= nil and not ak.Luck.Paused(E) then
local U= af.Values
for V, W in ax.Lob do
local X = aj.Key(W.Name)
local Y = ap.Lob(W.Name)
if not Y and not (U.lobs and U[X]) then
ax.Lob[V] = nil
continue
elseif az(W.Pos, W, ax.Lob, V) ~= A then
continue
end
local Z = U[`{X}_prio`]
local _ = aZ
+ (if type(Z) == "number" then Z else 1) * a_
+ (if Y then a0 else 0)
local be = W.Landings
for bf, bg in be do
local bh = bg.At - Q - E
if
bh > 0
and (not aq.LobBounces or bf == #be)
and aA(Vector3.new(bg.X, J.Y, bg.Z), H, I)
then
local bi = L(
V,
bg.X,
bg.Z,
aE,
bh + aY,
math.max(bh - aX, 0.02),
_ * s"lobs"
)
bi.Either = `lob {V}`
end
end
end
end
if B.Rest then
w(z, A, D, L)
end
if B.Rest and next(ax.Flame) ~= nil then
local be, bf =au"Scorching Star Aura"
local bg = ag.scorching_score ~= 0 and (bf or 0) >= ag.scorching_score
local bh = M and ag.scorching and not bg
local bi = au"Flame Heat"
local U = aq.Flames == true
or ag.flames and not (bi and workspace:GetServerTimeNow() - bi <= i)
if bh or U then
v(z, A, F, L, bh, U)
end
end
if H and I and not z.XFlame then
local be = I * I
for bf = #F, 1, -1 do
local bg = F[bf]
if (bg.X - H.X) ^ 2 + (bg.Z - H.Z) ^ 2 > be then
bg.Value *= bb
if bg.Value < bc then
table.remove(F, bf)
end
end
end
if (J.X - H.X) ^ 2 + (J.Z - H.Z) ^ 2 > be then
L("origin", H.X, H.Z, I * 0.7, 0, 60, bd)
end
end
return F, G, K
end
return { Collect = y, TargetRadius = aB }
end a.fG=function()local ab=a.cache.fG if not ab then ab={c=aa()}a.cache.fG=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.n()
local ae = a.fE()
local af = a.fG()
local ag = a.F()
local ah = a.c1()
local ai = a.de()
local aj = a.ek()
local ak = a.el().Watched
local al = a.L().Items
local am = a.b()
.RunService
local an = a.bt()
local ao = 0.15
local ap, aq = 1, 0.25
local ar = 6
local as = 7
local at = 0.15
local au, av = 0.5, 0.7
local aw local ax= {}
local function ay(az, aA, aB)
local aC = ac.Root.Position
local aD = ac.Humanoid.WalkSpeed
local aE = az.Avoid
local aF= {}
for aG, aH in aE or {} do
aF[aG] = (aH or 0) + (if typeof(aG) ~= "Vector3" and ak(aG) then ar else 0)
end
if aE then
for aG, aH in al.Avoid do
aF[aG] = aH
end
end
local aG = if aE
then function(aG, aH, aI, aJ)
return an(aF, Vector3.new(aG, aC.Y, aH), Vector3.new(aI, aC.Y, aJ))
end
else nil
ax = {}
local aH, aI, aJ = af.Collect(az, aA, aB, ag.Confirm.Delay(), ax)
local aK = if #aH > 0
then ae.Best(aC.X, aC.Z, aD, aH, aI, aJ, aG, aw)
else nil
if not aK and #aH > 0 then
ax = {}
aH, aI, aJ = af.Collect(az, aA, aB, at, ax)
aK = ae.Best(aC.X, aC.Z, aD, aH, aI, aJ, aG, aw)
end
aw = if aK then aK.ID else nil
return aK
end
local az
local aA = math.huge
local function aB(aC)
local aD = os.clock() + aC
if az then
if aA <= aD and aA > os.clock() then
return
end
task.cancel(az)
end
aA = aD
az = task.delay(aC, function()
az = nil
ad.CancelTask2"collect"
end)
end
local function aC(aD, aE)
local aF = ac.Root.Position
for aG, aH in al.Precise do
if aH.Touched or aH.Field ~= aD or ag.Confirm.Waiting(aG, aE) then
continue
end
local aI, aJ = aH.Position.X - aF.X, aH.Position.Z - aF.Z
if aI * aI + aJ * aJ <= (af.TargetRadius + 0.2) ^ 2 then
ag.Confirm.Reached(aG, aE)
end
end
end
local function aD(aE, aF)
local aG = false
for aH = #ax, 1, -1 do
local aI = ax[aH]
local aJ, aK = aI.X - aE, aI.Z - aF
if aJ * aJ + aK * aK > aI.Range * aI.Range then
continue
end
table.remove(ax, aH)
local aL = if aI.Bucket then nil else al.TokensIdMap[aI.ID]
if aI.Bucket then
aI.Bucket[aI.Key] = nil
elseif aL then
aL.Bucket1[aI.ID] = nil
local aM = aL.Bucket2
if aM then
aM[aI.ID] = nil
end
end
aG = aG or aI.ID == aw
end
return aG
end
local function aE(aF)
return not (
aF.NoFarm
or aF.NoWait
or aF.NoField
or aF.LootOnly
or aF.LootTreats
or aF.IgnorePrio
or aF.IgnoreTokenLink
)
end
local function aF(aG, aH)
for aI, aJ in aG do
if typeof(aI) ~= "Vector3" and aJ and ak(aI) then
local aK, aL = aI.Position.X - aH.X, aI.Position.Z - aH.Z
if aK * aK + aL * aL < aJ * aJ then
return true
end
end
end
return false
end
local function aG(aH, aI)
local aJ= {}
for aK, aL in { aH, al.Avoid } do
for aM, aN in aL do
if typeof(aM) == "Vector3" and aN then
table.insert(aJ, { X = aM.X, Z = aM.Z, Radius = aN })
elseif typeof(aM) ~= "Vector3" and aN and not ak(aM) then
table.insert(aJ, {
X = aM.Position.X,
Z = aM.Position.Z,
Radius = math.min(aN, as),
})
end
end
end
local aK, aL = ac.FieldPosition, ac.FieldSize
if #aJ == 0 or not aK or not aL then
return nil
end
local aM = aj.StepOut(aI, aJ, aK, aL)
return if aM then Vector3.new(aM.X, 0, aM.Z) else nil
end
local function aH()
return next(al.Shower) ~= nil
or next(al.Coconut) ~= nil and ai.Wanted()
or next(al.ComboCoconut) ~= nil and ai.ComboWanted()
end
local function aI(aJ, aK, aL)
local aM, aN = ac.Root, ac.Humanoid
local aO = os.clock()
local aP
local aQ, aR, aS = 0, 1.6666666666666665E-2, false
local aT, aU = aM.Position, 0
aJ.Following = true
local function aV(aW)
aJ.Following = nil
return aW, aS
end
while true do
if aJ.Cancelled or aJ.Cancelled2 then
return aV(false)
end
local aW = os.clock()
if aL.Targets then
aC(aK, aW)
end
if aW >= aQ or aJ.Changed then
aJ.Changed = nil
aP = ay(aJ, aK, aL)
aQ = aW + ao
end
if not aP then
return aV(true)
elseif aS and aW - aO > (if aJ.Avoid then aq else ap) then
return aV(true)
end
local aX = if al.ComboCoconut[aP.ID] then av else au
if aP.Spare > aX then
aB(aP.Spare - aX)
return aV(true)
end
aS = true
local aY = aM.Position
local aZ = aJ.Avoid
if aZ and aW > aO and aF(aZ, aY) then
return aV(true)
end
local a_ = if aZ then aG(aZ, aY) else nil
if a_ then
if aW - aO > ap then
return aV(true)
end
aN:Move(a_, false)
aR = am.PreRender:Wait()
aT = aM.Position
continue
end
if aD(aY.X, aY.Z) then
aQ = 0
continue
end
local a0, a1 = aP.X - aY.X, aP.Z - aY.Z
local a2 = a0 * a0 + a1 * a1
local a3, a4 = aP.Item, aP.Then
local a5, a6 = aY.X - a3.X, aY.Z - a3.Z
local a7 = a2 < 0.25 or a3.From > 0 and a5 * a5 + a6 * a6 < a3.Radius * a3.Radius
if a7 then
local a8 = aP.Leave - (aW - aQ + ao)
local a9 = 0
local b = Vector3.zero
if a4 and a8 > 0 then
local ba = Vector3.new(a4.X - aY.X, 0, a4.Z - aY.Z)
if ba.Magnitude > 1 then
b = ba.Unit
a9 = math.min(ae.Exit(aY.X, aY.Z, a3, b.X, b.Z) / (a8 * aN.WalkSpeed), 1)
end
end
if a8 <= 0 then
aQ = 0
end
aN:Move(b * a9, false)
else
aN:Move(Vector3.new(a0, 0, a1).Unit * ah(a2, aN.WalkSpeed, aR), false)
end
aR = am.PreRender:Wait()
if not a7 and aW - aO > 0.2 and (aM.Position - aT).Magnitude < 0.1 then
aU += aR
if aU > 0.15 then
return aV(false)
end
else
aT, aU = aM.Position, 0
end
end
end
return { Run = aI, Falling = aH, InCharge = aE }
end a.fH=function()local ab=a.cache.fH if not ab then ab={c=aa()}a.cache.fH=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.bu()
local ae = a.fH()
local af = a.de()
local ag = a.L().Items.ComboCoconut
ab.Add("combo", function(ah)
if not next(ag) then
ab.EnabledTasks.combo = nil
return true
end
local ai = ac.FieldName
if not ai then
return false
elseif ae.InCharge(ah) or not af.ComboWanted() then
return true
end
local aj, ak = ae.Run(ah, ai, { Targets = ad.WantsPrecise() })
return if aj and ak then "again" else aj
end, { "NoFarm", "NoWait" })
return nil
end a.fI=function()local ab=a.cache.fI if not ab then ab={c=aa()}a.cache.fI=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.dM()
local af = a.c3().FarmParticle
local ag = a.bt()
ab.Add("anomaly_spot", function(ah)
local ai = ac.FieldName
local aj = if ai then ae.Spot(ai) else nil
if not aj then
return true
end
local ak = ac.Root.Position
local al = Vector3.new(aj.X, ak.Y, aj.Z)
local am, an = aj.X - ak.X, aj.Z - ak.Z
local ao = aj.Range
ah.Origin, ah.Range = al, ao
if am * am + an * an <= ao * ao or ah.Avoid and ag(ah.Avoid, ak, al) then
return true
end
return af(al, math.max(ao * 0.6, 2))
end, { "NoFarm", "Range", "Origin" })
local function ah()
ab.EnabledTasks.anomaly_spot = ad.anomaly_spot or nil
end
ah()
a.k().OnChange("anomaly_spot", ah)
return nil
end a.fJ=function()local ab=a.cache.fJ if not ab then ab={c=aa()}a.cache.fJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.L().Items
local ah = a.T()
.GetBuffInfo
local ai = a.v()
local aj = a.c3().FarmParticle
local ak = a.bt()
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
end, { "NoFarm", "Range", "Origin" })
local function an()
ac.EnabledTasks.markstand = ae.precise_mark_stand or nil
end
an()
ad.Subscribe("precise_mark_stand", an)
return nil
end a.fK=function()local ab=a.cache.fK if not ab then ab={c=aa()}a.cache.fK=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.t()
local af = a.p()
local ag = a.c3().FarmParticle
local ah = a.bt()
local ai = a.s()
local aj = ai.Event
local ak = ai.Cache
local al= {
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
ab.Add("sprinklers", function(am)
local an = ac.FieldName
local ao = ac.FieldPosition
if not an or not ao then
return true
end
local ap = am.OneSprinkler
local aq = if ap then ac.SprinklersSpot == ap else ac.SprinklersField == an
local ar = ad.follow ~= "None" and ad.follow_sprinkler_only
if aq or ar and ae.Field ~= an then
return true
end
local as = ak().EquippedSprinkler
local at
if ap then
at = { ap }
elseif as == "The Supreme Saturator" or as == "Basic Sprinkler" then
at = { ao }
else
local au = if as then al[as] else nil
if not au then return true end
at = {}
for av, aw in au do
at[av] = ao + aw
end
end
if am.Avoid then
for au, av in at do
if ah(am.Avoid, ac.Root.Position, av) then
return true
end
end
end
local au = #at
for av, aw in at do
if am.Cancelled or am.Cancelled2 or not ag(aw, 4) then
return false
end
task.wait(0.1)
if av > 1 then
af.Jump()
task.wait(0.2)
end
local ax = af.WaitUntilLanded(ac.Character, ac.Humanoid)
if not ax or am.Cancelled or am.Cancelled2 then
return false
end
aj.PlayerActivesCommand{
Name = "Sprinkler Builder",
}
if av < au then
task.wait(0.8)
end
end
ac.SprinklersField = if ap then nil else an
ac.SprinklersSpot = ap
return true
end, { "ComboField", "NoFarm", "SkipSprinklers" })
return nil
end a.fL=function()local ab=a.cache.fL if not ab then ab={c=aa()}a.cache.fL=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.aS()
.Run
local ad = a.i()
local ae = a.k()local af = ae.State
ab.Add("materials", function(ag)
local ah = ag.RoundRBC
local ai = ah ~= nil and af.rbc_materials and ah >= af.rbc_materials_min
if not af.materials and not ag.Gumdrops and not ai then
ab.EnabledTasks.materials = nil
return true
end
return ac(ag, {
Gumdrops = ag.Gumdrops,
Round = ah,
RBC = ai,
})
end, { "SkipMats" })
local function ag()
ab.Cancel("materials", af.materials, ad.Task2, "Cancelled2", true)
end
ag()
ae.OnChange("materials", ag)
return nil
end a.fM=function()local ab=a.cache.fM if not ab then ab={c=aa()}a.cache.fM=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.bu()
local ae = a.E()
.BestSpot
local af = a.fH()
local ag = a.L().Items
local ah = ag.Flame
local ai = a.v()
local aj = a.bs()
local ak = a.bt()
local al = a.k().State
local am = a.s().GetBuffInfo
local an = a.c3().FarmParticle
local ao = 15
ab.Add("xflame", function(ap)
local aq = ac.FieldName
local ar = ac.FieldPosition
local as = ac.FieldSize
if not aq or not ar or not as then
return false
end
if af.InCharge(ap) then
return true
end
local at, au =am"Scorching Star Aura"
if not au or al.scorching_score ~= 0 and au > al.scorching_score then
return true
end
local av, aw = am"Precision"
local ax = av and al.precise and aw == 10 and workspace:GetServerTimeNow() - av > 40
if al.precise and ad.NeedsPrecision() or af.Falling() then
local ay, az = af.Run(ap, aq, { Targets = al.precise and ad.NeedsPrecision() })
if not ay then
return false
elseif az then
return "again"
end
end
if ax then
if ab.EnabledTasks.precise then
local ay = ag.Precise
local az = ag.PreciseCollected
if not next(ay) then
ab.EnabledTasks.precise_avoid = nil
ab.EnabledTasks.precise_maintain = nil
ab.EnabledTasks.precise = nil
else
local aA = ac.Humanoid.WalkSpeed
local aB = ac.Root.Position
local aC
local aD, aE
for aF, aG in ay do
if aG.Touched or aG.Field ~= aq or az[aF] then
continue
end
local aH = aG.Position
local aI = aH.X - aB.X
local aJ = aH.Z - aB.Z
local aK = aI * aI + aJ * aJ
if aG.End - os.clock() - 0.5 < math.sqrt(aK) / aA then
continue
end
if aE and aK >= aE or ap.Avoid and ak(ap.Avoid, aB, aH) then
continue
end
aC = aF
aD = aH
aE = aK
end
if aD then
an(aD, 6, ay, aC, nil, true)
return false
end
end
end
local ay = ag.Field[aq]
if not ay then
return false
end
local az = ay.BuffToken
local aA = ac.Root.Position
local aB
local aC, aD
for aE, aF in az do
local aG = aF.Pos
if aF.Name ~= "Precision" or not ap.IgnoreHeight and math.abs(aG.Y - aA.Y) > 6 then
continue
end
local aH = aG.X - aA.X
local aI = aG.Z - aA.Z
local aJ = aH * aH + aI * aI
if aD and aJ >= aD or ap.Avoid and ak(ap.Avoid, aA, aG) then
continue
end
aB = aE
aC = aG
aD = aJ
end
if aC and not an(aC, 4, az, aB, true) then
return true
end
end
local ay = {}
for az, aA in ah do
if ai(az, aA, ah, az) ~= aq
or not aj(az, ap.Origin, ap.Range)
then
continue
end
ay[az] = true
end
local az = ac.Root.Position
local aA = {}
for aB in ay do
table.insert(aA, { X = aB.X, Z = aB.Z })
end
local aB, aC = as.X * 0.5, as.Z * 0.5
local aD = ae(aA, ao, function(aD, aE)
return math.abs(aD - ar.X) <= aB
and math.abs(aE - ar.Z) <= aC
and not (ap.Avoid and ak(ap.Avoid, az, Vector3.new(aD, az.Y, aE)))
end)
local aE = if aD then Vector3.new(aD.X, 0, aD.Z) else nil
return if aE then an(aE, 5) else true
end, { "NoFarm" })
return nil
end a.fN=function()local ab=a.cache.fN if not ab then ab={c=aa()}a.cache.fN=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items
local ae = a.k().State
local af = a.s().GetBuffInfo
local ag, ah = 18, 22
local ai, aj = 40, 30
ab.Add("xflame_lineup", function(ak)
local al = ac.FieldPosition
if not ac.FieldName or not al then
return false
end
local am, an = ad.XFlame, ad.Scorching
if
not am
or am < ag
or not af"Scorching Star Aura"and (not an or an < ae.xflame_tokens)
then
return true
end
ak.Range = if am >= ah then aj else ai
ak.Origin = al
ak.XFlame = true
return true
end, { "Avoid", "NoFarm", "Range", "Origin" })
return nil
end a.fO=function()local ab=a.cache.fO if not ab then ab={c=aa()}a.cache.fO=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.s().GetBuffInfo
local af = a.L().Items
local ag = a.F().Confirm
local ah = af.PreciseGroup
local ai = af.Precise
local aj = a.bs()
local ak = a.bt()
local al = a.bu()
local am = a.b()
local an = am.LocalPlayer.CoreStats
local ao = an.Capacity
local ap = an.Pollen
ab.Add("precise_avoid", function(aq)
if not next(ai) then
ab.EnabledTasks.precise_avoid = nil
ab.EnabledTasks.precise_maintain = nil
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
local aE
local aF = 0
local aG = ah[aC]
for aH, aI in ah do
if aG == aI then
aF += 1
local aJ = ai[aH]
if aJ and not aJ.Mark and aJ.Touched then
aE = "Collect"
end
end
end
if not aE then
if aF == 3 and aD.Mark then
aE = "Purple"
else
local aH = aq.Avoid or {}
aq.Avoid = aH
aH[aD.Position] = 8
end
end
if aE then
local aH = aD.Position
local aI = aH.X - ax.X
local aJ = aH.Z - ax.Z
local aK = aI * aI + aJ * aJ
if aD.End - os.clock() - 0.5 < math.sqrt(aK) / aw then
continue
end
if
aB and aK >= aB
or aq.XFlame and not aj(aH, aq.Origin, aq.Range)
or aq.Avoid and ak(aq.Avoid, ax, aH)
then
continue
end
ay = aC
aA = aH
aB = aK
az = aE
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
end, { "NoFarm" })
return nil
end a.fP=function()local ab=a.cache.fP if not ab then ab={c=aa()}a.cache.fP=ab end return ab.c end end do local function aa()
local ab = a.n()
ab.Add("precise_maintain", function()
ab.EnabledTasks.precise_maintain = nil
return true
end, { "NoFarm" })
return nil
end a.fQ=function()local ab=a.cache.fQ if not ab then ab={c=aa()}a.cache.fQ=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k().State
local ad = a.fH()
.InCharge
ab.Add("plan", function(ae)
local af = ae.Precise
if ad(ae) and not (af and af.Action == "Purple") then
ae.Planned = true
ae.PlannedTokens = not ac.balloons and not ac.marks
end
return true
end)
ab.EnabledTasks.plan = true
return nil
end a.fR=function()local ab=a.cache.fR if not ab then ab={c=aa()}a.cache.fR=ab end return ab.c end end do local function aa()local ab = a.n()
local ac = a.i()
local ad = a.bu()
local ae = a.fH()
local af = a.dd()
.Hint
local ag = a.L().Items.Shower
ab.Add("showers", function(ah)
if not next(ag) and not af() then
ab.EnabledTasks.showers = nil
return true
end
local ai = ac.FieldName
if not ai then
return false
end
local aj, ak = ae.Run(ah, ai, { Targets = ad.WantsPrecise() })
return if aj and ak then "again" else aj
end, { "NoFarm", "NoWait", "Planned" })
return nil
end a.fS=function()local ab=a.cache.fS if not ab then ab={c=aa()}a.cache.fS=ab end return ab.c end end do local function aa()a.g()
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
local aE = az[aA + 1]
if aE then
af(ar, aB, aE)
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
local aC, aD, aE = aB.X, aB.Y, aB.Z
for aF = ay + 1, ax do
local aG = aw[aF]
if not aA[aG] then
local aH = aq[aG]
local aI = aH.X - aC
local aJ = aH.Y - aD
local aK = aH.Z - aE
if aI * aI + aJ * aJ + aK * aK < ad then
af(ar, az, aG)
end
end
end
end
return aq, ar
end
end a.fT=function()local ab=a.cache.fT if not ab then ab={c=aa()}a.cache.fT=ab end return ab.c end end do local function aa()a.g()
local ac = a.fT()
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
end a.fU=function()local ab=a.cache.fU if not ab then ab={c=aa()}a.cache.fU=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.c3().FarmParticle
local af = a.bt()
local ag = a.L().Items
local ah = ag.Precise
local ai = a.F().Confirm
local aj = a.fH()
local ak = a.fU()
local al = a.c0().GetPath
local am = a.b()
local an = am.RunService
local ao = am.WaitWhile
local ap = am.LocalPlayer.CoreStats
local aq = ap.Capacity
local ar = ap.Pollen
ab.Add("precise", function(as)
local at = as.Precise
if not at then
return true
end
local au = ad.convert_precise_stand
and ar.Value / aq.Value * 100 >= ad.convert_precise_stand_at
local av = at.ID
local aw = at.Pos
if at.Action == "Purple" then
local ax = ac.FieldPosition
local ay = ac.FieldSize
if not ax or not ay then
return true
end
local az = ak(ax, ay, as.Avoid)
local aA = al(ac.Root.Position, aw, nil, nil, az.Waypoints, az.Connections)
if as.Cancelled or as.Cancelled2 then
return false
elseif not aA then
local aB = ac.Console
aB.Warn"No path to precise found"
ai.Reached(av, os.clock())
return false
else
for aB, aC in aA do
if not ae(aC.Position, 4, ah, av) then
return false
end
end
au = ad.convert_precise_stand
and ar.Value / aq.Value * 100 >= ad.convert_precise_stand_at
ai.Reached(av, os.clock())
if au then
as.Priority = ab.Priorities.precise_avoid
local aB = os.clock() + 4
while not as.Cancelled and not as.Cancelled2 and ah[av] and os.clock() < aB do
an.Heartbeat:Wait()
end
end
return true
end
elseif au then
local ax = ac.FieldName
if not ax then return false end
local ay = ac.Root
local az = ac.Humanoid.WalkSpeed
local aA = os.clock() + 4
while aw and os.clock() < aA and an.Heartbeat:Wait() do
if not ae(aw, 6, ah, av, nil, true) then
return false
end
local aB, aC = 0, 0
local aD, aE, aF
for aG, aH in ah do
aC += 1
if
not aH.Touched
and aH.Field == ax
and not ai.Waiting(aG, os.clock())
and not (as.Avoid and af(as.Avoid, ay.Position, aH.Position))
then
local aI = aH.Position.X - ay.Position.X
local aJ = aH.Position.Z - ay.Position.Z
local aK = aI * aI + aJ * aJ
if aH.End - os.clock() - 0.5 < math.sqrt(aK) / az then
continue
end
aB += 1
if not aF or aK < aF then
aE = aH.Position
aF = aK
aD = aG
end
end
end
if aC > 2 and aB == 0 then
as.Priority = ab.Priorities.precise_avoid
ao(function()
return not as.Cancelled and not as.Cancelled2 and av ~= nil and ah[av] ~= nil
end, 4)
return true
else
aw = aE
av = aD
end
end
end
local ax = ac.FieldName
if not ax then
return false
end
local ay, az = aj.Run(as, ax, { Targets = true })
return if ay and az then "again" else ay
end, { "NoFarm", "Planned" })
return nil
end a.fV=function()local ab=a.cache.fV if not ab then ab={c=aa()}a.cache.fV=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.c3().FarmParticle
local ae = a.v()
local af = a.bs()
local ag = a.bt()
local ah = a.b()
local ai = ah.RunService
local aj = ah.WaitWhile
return function(
ak,
al,
am
)
local an = ac.FieldName
if not an then return false end
local ao = ac.Root.Position
local ap
local aq, ar
for as, at in al do
if am(as, at) then
continue
end
local au = at.Position
if ae(au, at, al, as) ~= an then
continue
end
local av = au.X - ao.X
local aw = au.Z - ao.Z
local ax = av * av + aw * aw
if
ar and ax >= ar
or ak.XFlame and not af(au, ak.Origin, ak.Range)
or ak.Avoid and ag(ak.Avoid, ao, au)
then
continue
end
ap = as
aq = at
ar = ax
end
if not aq or not ap then
return true
end
if not ad(aq.Position, 4, al, ap) then
return false
end
aj(function()
return not ak.Cancelled
and not ak.Cancelled2
and aq ~= nil
and not aq.ChargeStart
and ap ~= nil
and al[ap] ~= nil
end, 1.5)
while
not ak.Cancelled
and not ak.Cancelled2
and aq.ChargeStart
and os.clock() - aq.ChargeStart < 1
do
ai.Heartbeat:Wait()
end
return not ak.Cancelled and not ak.Cancelled2
end
end a.fW=function()local ab=a.cache.fW if not ab then ab={c=aa()}a.cache.fW=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k()
local ad = a.L().Items
local ae = ad.DupedSmiley
local af = a.a0()
local ag = a.ad()
local ah = a.s().GetBuffInfo
local ai = a.fW()
local aj = {
scorching = "Scorching Star Aura",
inspire = "Inspire",
focus = "Focus",
red = "Red Boost",
blue = "Blue Boost",
}
ab.Add("duped_smiley", function(ak)
if not next(ae) then
ab.EnabledTasks.duped_smiley = nil
return true
end
local al = true
if ac.State.smiley then
for am, an in af do
local ao = an.value
if not ac.Values[`smiley_{ao}`] then
continue
end
if ao == "morph" then
for ap in ag do
if ah(ap) then
al = false
break
end
end
if not al then
break
end
elseif ao == "love" and not ah"Baby Love"then
al = false
break
elseif aj[ao] then
local ap = ac.Values[`smiley_{ao}_min`]
if type(ap) ~= "number" then
continue
end
local
aq, ar =ah(aj[ao])
if not ar or ar < ap then
al = false
break
end
elseif ao == "duped" then
local ap = 0
for aq in ad.DupedIdMap do
ap += 1
end
if ap < ac.State.smiley_duped_min then
al = false
break
end
elseif ao == "marks" then
local ap = 0
for aq in ad.Mark do
ap += 1
end
if ap < ac.State.smiley_marks_min then
al = false
break
end
end
end
end
return ai(ak, ae, function(am, an)
return not al and an.End - os.clock() > 6
end)
end, { "NoFarm" })
return nil
end a.fX=function()local ab=a.cache.fX if not ab then ab={c=aa()}a.cache.fX=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k().State
local ad = a.X().State.Tasks
local ae = a.L().Items.DupedBear
local af = a.ad()
local ag = a.s().GetBuffInfo
local ah = a.fW()
local ai = {}
for aj, ak in af do
ai[ak] = aj
end
ab.Add("duped_bear", function(aj)
if not next(ae) then
ab.EnabledTasks.duped_bear = nil
return true
end
if not ac.duped_tokens and not ad.DupedTokens then
return true
end
return ah(aj, ae, function(ak, al)
return al.End - os.clock() > 6 and ag(ai[al.Icon]) ~= nil
end)
end, { "NoFarm" })
return nil
end a.fY=function()local ab=a.cache.fY if not ab then ab={c=aa()}a.cache.fY=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.k().Values
local ad = a.i()
local ae = a.X().State.Tasks
local af = a.L().Items.Field
local ag = a.c3().FarmParticle
local ah = a.bs()
local ai = a.bt()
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
return if ar and aq then ag(ar, 5, an, aq, true) else true
end, { "NoFarm", "Planned" })
return nil
end a.fZ=function()local ab=a.cache.fZ if not ab then ab={c=aa()}a.cache.fZ=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.X().State.Tasks
local ad = a.L().Items.DupedTokens
local ae = a.k().State
local af = a.fW()
ab.Add("duped_tokens", function(ag)
if not next(ad) then
ab.EnabledTasks.duped_tokens = nil
return true
end
if not ae.duped_tokens and not ac.DupedTokens then
return true
end
return af(ag, ad, function(ah, ai)
if not ac.DupedTokens then
local aj = ai.Name
if not aj or not ae.duped_tokens_wl[aj] then
ad[ah] = nil
return true
end
end
return false
end)
end, { "NoFarm" })
return nil
end a.f_=function()local ab=a.cache.f_ if not ab then ab={c=aa()}a.cache.f_=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.bu()
local ae = a.fH()
local af = a.de()
local ag = a.L().Items.Coconut
ab.Add("coconuts", function(ah)
if not next(ag) then
ab.EnabledTasks.coconuts = nil
return true
end
local ai = ac.FieldName
if not ai then
return false
elseif not af.Wanted() then
return true
end
local aj, ak = ae.Run(ah, ai, { Targets = ad.WantsPrecise() })
return if aj and ak then "again" else aj
end, { "NoFarm", "NoWait", "Planned" })
return nil
end a.f0=function()local ab=a.cache.f0 if not ab then ab={c=aa()}a.cache.f0=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items.Lob
local ae = a.dc()
local af = a.aZ()
local ag = a.b()
.WaitWhile
local ah = a.c3().FarmParticle
local ai = a.k().Values
local aj = a.Q()local ak = a.v()
local al = a.bs()
local am = a.bt()
local an = 0.6
local ao = 0.3
local ap = 6
ab.Add("lobs", function(aq)
if not next(ad) then
ab.EnabledTasks.lobs = nil
return true
end
local ar = ac.FieldName
if not ar then return false end
if ae.Luck.Paused(os.clock()) then
return true
end
local as = ac.Root.Position
local at = {}
for au, av in ad do
local aw = af.Key(av.Name)
local ax = aj.Lob(av.Name)
if not ax and not (ai.lobs and ai[aw]) then
ad[au] = nil
continue
end
if ak(av.Pos, av, ad, au) ~= ar then
continue
end
local ay = {}
local az = av.Landings
for aA, aB in if aj.Now.LobBounces then { az[#az] } else az do
local aC = Vector3.new(aB.X, as.Y, aB.Z)
if
al(aC, aq.Origin, aq.Range)
and not (aq.Avoid and am(aq.Avoid, as, aC))
then
table.insert(ay, aB)
end
end
local aA = ai[`{aw}_prio`]
table.insert(at, {
ID = au,
Landings = ay,
Priority = (if type(aA) == "number" then aA else 1) + (if ax then ap else 0),
})
end
local au = ae.Pick(at)
if not au then
return true
end
if au.Slack > an then
ae.WakeIn(af.Spare(au.Slack), au.ID)
return true
end
local av = au.ID
if not ah(Vector3.new(au.X, as.Y, au.Z), ae.REACH, ad, av) then
return false
end
ag(function()
return not aq.Cancelled and not aq.Cancelled2 and ad[av] ~= nil
end, math.max(au.At + ao - os.clock(), 0.05))
if ad[av] and os.clock() > au.At then
ae.Luck.Missed(os.clock())
end
return not aq.Cancelled and not aq.Cancelled2
end, { "NoFarm", "Planned" })
return nil
end a.f1=function()local ab=a.cache.f1 if not ab then ab={c=aa()}a.cache.f1=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.c3().FarmParticle
local ae = a.bs()
local af = a.bt()
local ag = a.L().Items
local ah = ag.Field
local ai = ag.TokensIdMap
ab.Add("token_link", function(aj)
local ak = ac.FieldName
local al = if ak then ah[ak] else nil
local am = if al then al.TokenLink else nil
if not am then
return false
end
local an = ac.Root
local ao = an.Position
local ap = ac.Humanoid.WalkSpeed
local aq = os.clock()
local ar, as
local at
for au, av in am do
if not aj.IgnoreHeight and math.abs(av.Y - ao.Y) > 6 then
continue
end
local aw = av.X - ao.X
local ax = av.Z - ao.Z
local ay = aw * aw + ax * ax
if
at and ay >= at
or aj.XFlame and not ae(av, aj.Origin, aj.Range)
or aj.Avoid and af(aj.Avoid, ao, av)
then
continue
end
local az = ai[au]
if az and az.End - aq - 0.5 < math.sqrt(ay) / ap then
continue
end
ar = au
as = av
at = ay
end
return if as and ar then ad(as, 4, am, ar, true) else true
end, { "IgnoreTokenLink", "PlannedTokens" })
ab.EnabledTasks.token_link = true
return nil
end a.f2=function()local ab=a.cache.f2 if not ab then ab={c=aa()}a.cache.f2=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = a.c3().FarmParticle
local af = a.bs()
local ag = a.bt()
local ah = a.ey()
local ai = a.s()
local aj = ai.GetBuffTile
local ak = ai.GetBuffInfo
local al = a.bu()
local am = a.L().Items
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
ac.Add("prio_token", function(au)
local av = ad.FieldName
local aw = if av then an[av] else nil
if not aw then
return false
end
local ax = ad.Root
local ay = ax.Position
local az = ad.Humanoid.WalkSpeed
local aA = os.clock()
local aB = au.LootOnly
local aC = aw.ItemToken
local aE= {
{ Bucket = aw.Sticker, Value = 1 },
{
Bucket = aw.PriorityToken,
Value = 1,
Filter = if aB
then function(aD, aE, aF)
return aC[aF] ~= nil
end
else nil,
},
}
if not aB then
if at() then
table.insert(aE, { Bucket = aw.BuffToken, Value = aq, Filter = as })
end
end
local aF, aG, aH, aI = ah(au, aE, not au.XFlame)
if not au.IgnorePrioBuff and not aB then
local aJ = aw.BuffToken
local aK, aL
local aM = workspace:GetServerTimeNow()
local aN = if aI then aI * aI else nil
for aO, aP in aJ do
local aQ = aP.Pos
if not au.IgnoreHeight and math.abs(aQ.Y - ay.Y) > 6 then
continue
end
local aR = aQ.X - ay.X
local aS = aQ.Z - ay.Z
local aT = aR * aR + aS * aS
if aN and aT >= aN then
continue
end
local aU = aj(aP.Name)
local aV = if aU then (aU.TimerDur - (aM - aU.TimerStart)) else 0
local aW = if aU then (aV / aU.TimerDur) else 0
if
aV > 4
or aK and aW > aK
or aK and aW == aK and aL and aT >= aL
or not af(aQ, au.Origin, au.Range)
or au.Avoid and ag(au.Avoid, ay, aQ)
then
continue
end
local aX = ao[aO]
if aX and aX.End - aA - 0.5 < math.sqrt(aT) / az then
continue
end
aK = aW
aL = aT
aF = aJ
aG = aO
aH = aQ
end
end
return if aH and aG then ae(aH, 4, aF, aG, true) else true
end, { "IgnorePrio", "PlannedTokens" })
ac.EnabledTasks.prio_token = true
return nil
end a.f3=function()local ab=a.cache.f3 if not ab then ab={c=aa()}a.cache.f3=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items.Cloud
local ae = a.v()
local af = a.bs()
local ag = a.bt()
local ah = a.c3().FarmParticle
local ai = a.s().GetBuffInfo
local function aj()
local ak = workspace:GetServerTimeNow()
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
end, { "NoFarm", "Planned" })
return nil
end a.f4=function()local ab=a.cache.f4 if not ab then ab={c=aa()}a.cache.f4=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.X().State.Tasks
local ae = a.L().Items.Bloom
local af = a.k().Values
local ag = a.v()
local ah = a.bt()
local function ai(aj)
if not aj or #aj == 0 then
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
end, { "Avoid", "NoFarm", "Range", "Origin", "Passive" })
return nil
end a.f5=function()local ab=a.cache.f5 if not ab then ab={c=aa()}a.cache.f5=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.bu()
local af = a.fH()
local ag = a.Q().AnyLob
ab.Add("collect", function(ah)
local ai = ac.FieldName
if not ai then
return false
elseif not ah.Planned then
return true
end
local aj, ak = af.Run(ah, ai, {
Targets = ae.WantsPrecise(),
Tokens = ah.PlannedTokens,
Lobs = ad.lobs or ag(),
Rest = true,
})
return if aj and ak then "again" else aj
end)
ab.EnabledTasks.collect = true
return nil
end a.f6=function()local ab=a.cache.f6 if not ab then ab={c=aa()}a.cache.f6=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.v()
local ae = a.bs()
local af = a.bt()
local ag = a.L().Items.Fuzzbomb
local ah = a.c3().FarmParticle
ab.Add("fuzz_bombs", function(ai)
if not next(ag) then
ab.EnabledTasks.fuzz_bombs = nil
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
return if an and am then ah(an, 2, ag, am, true, nil, true) else true
end, { "NoFarm", "Planned" })
return nil
end a.f7=function()local ab=a.cache.f7 if not ab then ab={c=aa()}a.cache.f7=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items.Bubble
local ae = a.k().State
local af = a.Q().Now
local ag = a.c3().FarmParticle
local ah = a.s().GetBuffInfo
local ai = a.v()
local aj = a.bs()
local ak = a.bt()
local al = 8.5
ab.Add("bubbles", function(am)
if not next(ad) then
ab.EnabledTasks.bubbles = nil
return true
end
local an = ac.FieldName
if not an then return false end
if
not ae.bubbles
and not af.Bubbles
and not (ae.pop_star and (ah"Pop Star Aura"or ah"Tidal Surge"))
then
return true
end
local ao = ac.Root
local ap = ao.Position
local aq = ac.Humanoid.WalkSpeed
local ar = os.clock()
local as
local at, au
for av, aw in ad do
local ax = aw.Position
if ai(ax, aw, ad, av) ~= an then
continue
end
local ay = ax.X - ap.X
local az = ax.Z - ap.Z
local aA = ay * ay + az * az
if
au and aA >= au
or aw.End - ar < (math.sqrt(aA) - al) / aq
or not aj(ax, am.Origin, am.Range)
or am.Avoid and ak(am.Avoid, ap, ax)
then
continue
end
as = av
at = ax
au = aA
end
return if at and as then ag(at, al, ad, as, true) else true
end, { "NoFarm", "Planned" })
return nil
end a.f8=function()local ab=a.cache.f8 if not ab then ab={c=aa()}a.cache.f8=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items.Flame
local ae = a.k().State
local af = a.v()
local ag = a.bs()
local ah = a.bt()
local ai = a.E()
.BestSpot
local aj = a.Q().Now
local ak = a.s().GetBuffInfo
local al = a.c3().FarmParticle
local am = 15
ab.Add("flames", function(an)
if not next(ad) then
ab.EnabledTasks.flames = nil
return true
end
local ao = ac.FieldName
local ap = ac.FieldPosition
local aq = ac.FieldSize
if not ao or not ap or not aq then
return false
end
local ar = ae.flames or aj.Flames
local as = if ar then ak"Flame Heat"else nil
local at, au
if ae.scorching then
at, au = ak"Scorching Star Aura"	end
if
(not ar or not aj.Flames and as and workspace:GetServerTimeNow() - as <= 4)
and (not au or ae.scorching_score ~= 0 and au >= ae.scorching_score)
then
return true
end
local av = {}
for aw, ax in ad do
if af(aw, ax, ad, aw) ~= ao
or not ag(aw, an.Origin, an.Range)
then
continue
end
av[aw] = true
end
local aw = ac.Root.Position
local ax = {}
for ay in av do
table.insert(ax, { X = ay.X, Z = ay.Z })
end
local ay, az = aq.X * 0.5, aq.Z * 0.5
local aA = ai(ax, am, function(aA, aB)
return math.abs(aA - ap.X) <= ay
and math.abs(aB - ap.Z) <= az
and not (an.Avoid and ah(an.Avoid, aw, Vector3.new(aA, aw.Y, aB)))
end)
local aB = if aA then Vector3.new(aA.X, 0, aA.Z) else nil
return if aB then al(aB, 5) else true
end, { "NoFarm", "Planned" })
return nil
end a.f9=function()local ab=a.cache.f9 if not ab then ab={c=aa()}a.cache.f9=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.k().State
local ae = a.v()
local af = a.L().Items
local ag = af.Balloon
local ah = af.Mark
local ai = 10
local aj = 0.25
local ak
local al
local am = 0
local function an(ao, ap)
local aq = math.huge
local ar = ao.X
local as = ao.Z
for at, au in ap do
local av = au.x - ar
local aw = au.z - as
local ax = av * av + aw * aw
if ax < aq then
aq = ax
end
end
return aq
end
local function ao(ap, aq, ar)
local as = ap.count + 1
ap.count = as
ap.x[as] = aq.X
ap.z[as] = aq.Z
ap.r[as] = ar
ap.counts[as] = 1
end
local function ap(aq)
local ar = {
x = {},
z = {},
r = {},
counts = {},
count = 0,
}
if ad.balloons then
for as, at in ag do
local au = at.Body.Position
if ae(au, at, ag, as) == aq then
ao(ar, au, ai)
end
end
end
if ad.marks then
for as, at in ah do
local au = at.Position
if ae(au, at, ah, as) == aq then
ao(ar, au, at.Radius)
end
end
end
return ar
end
local function aq(ar, as, at)
local au, av, aw = ar.x, ar.z, ar.r
local ax = au[as]
local ay = av[as]
local az = aw[as]
local aA = {
{ x = ax, z = ay, radius_sq = az * az },
}
if at <= 1 then
return aA
end
local aB = 1
for aC = 1, ar.count do
if aC == as then
continue
end
local aE = ax - au[aC]
local aF = ay - av[aC]
local aG = aE * aE + aF * aF
local aH = aw[aC]
local aI = az + aH
if aG < aI * aI then
aB += 1
aA[aB] = { x = au[aC], z = av[aC], radius_sq = aH * aH }
end
end
return aA
end
local function ar(as)
local at = as.count
if at == 0 then
return nil
end
local au = as.x
local av = as.z
local aw = as.r
local ax = as.counts
if at == 1 then
local ay = aw[1]
return { { x = au[1], z = av[1], radius_sq = ay * ay } }
end
local ay = 0
local az = 1
local aA = 0
for aB = 1, at do
local aC = au[aB]
local aE = av[aB]
local aF = aw[aB]
local aG = ax[aB]
for aH = aB + 1, at do
local aI = aC - au[aH]
local aJ = aE - av[aH]
local aK = aI * aI + aJ * aJ
local aL = aF + aw[aH]
if aK < aL * aL then
aG += 1
ax[aH] += 1
end
end
ax[aB] = aG
if aG > ay then
ay = aG
az = aB
aA = 1
elseif aG == ay then
aA += 1
end
end
if aA == 1 then
return aq(as, az, ay)
end
local aB = ac.Root.Position
local aC = math.huge
local aE
for aF = 1, at do
if ax[aF] ~= ay then
continue
end
local aG = aq(as, aF, ay)
local aH = an(aB, aG)
if not aE or aH < aC then
aC = aH
aE = aG
end
end
return aE
end
local function as(at)
if not ak then
return true
end
local au = at.X
local av = at.Z
for aw, ax in ak do
local ay = au - ax.x
local az = av - ax.z
if ay * ay + az * az < ax.radius_sq then
return true
end
end
return false
end
ab.Add("overlap", function()
local at = ac.FieldName
if not at then
al = nil
ak = nil
return false
end
local au = os.clock()
if al == at and au < am then
return true
end
ak = ar(ap(at))
al = at
am = au + aj
return true
end, { "NoFarm" })
return as
end a.ga=function()local ab=a.cache.ga if not ab then ab={c=aa()}a.cache.ga=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.i()
local ae = a.k().State
local af = a.ga()
local ag = a.c3().FarmParticle
local ah = a.ey()
local ai = a.Q().Now
local aj = a.L().Items.Field
local ak = 1.5
local al = 1
local am = 0.5
local an = 2
ac.Add("token", function(ao)
local ap= {}
local aq = if ao.NoFarm
or ao.Avoid
or not ae.balloons and not ae.marks
then nil
else af
local function ar(as)
if ao.LootTreats or (ae.honey_tokens or ai.Honey) and not ao.LootOnly then
table.insert(ap, { Bucket = as.TreatToken, Value = am, Filter = aq })
end
if ao.LootOnly then
table.insert(ap, { Bucket = as.ItemToken, Value = al })
if ao.IgnorePrio then
table.insert(ap, { Bucket = as.Sticker, Value = an })
end
return
end
table.insert(ap, { Bucket = as.BuffToken, Value = ak, Filter = aq })
table.insert(ap, { Bucket = as.Token, Value = al, Filter = aq })
if ao.IgnorePrio then
table.insert(ap, { Bucket = as.PriorityToken, Value = an })
table.insert(ap, { Bucket = as.Sticker, Value = an })
end
if ao.IgnorePrio or ao.IgnoreTokenLink then
table.insert(ap, { Bucket = as.TokenLink, Value = an })
end
end
if ao.NoField then
for as, at in aj do
ar(at)
end
else
local as = ad.FieldName
local at = if as then aj[as] else nil
if not at then
return false
end
ar(at)
end
local as, at, au = ah(ao, ap)
return if au and at then ag(au, 4, as, at, true) else true
end, { "PlannedTokens" })
ac.EnabledTasks.token = true
return nil
end a.gb=function()local ab=a.cache.gb if not ab then ab={c=aa()}a.cache.gb=ab end return ab.c end end do local function aa()
local ab = a.n()
local ac = a.i()
local ad = a.L().Items.Leaves
local ae = a.k().State
local af = a.c3().FarmParticle
local ag = a.b()
.RunService
local ah = a.ga()
local ai = a.bs()
local aj = a.v()
local ak = a.bt()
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
local as = al.NoFarm or al.Avoid
or not ae.balloons and not ae.marks
for at, au in ad do
local av = at.Position
if aj(av, au, ad, at) ~= am then
continue
end
local aw = av.X - ao.X
local ax = av.Z - ao.Z
local ay = aw * aw + ax * ax
if
ar and ay >= ar
or not ai(av, al.Origin, al.Range)
or al.Avoid and ak(al.Avoid, ao, av)
then
continue
end
if as or ah(av) then
ap = at
aq = av
ar = ay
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
end, { "NoFarm" })
return nil
end a.gc=function()local ab=a.cache.gc if not ab then ab={c=aa()}a.cache.gc=ab end return ab.c end end do local function aa()local ab = a.n()
local ac = a.i()
local ad = a.ga()
local ae = a.bs()
local af = a.bt()
local ag = a.b()
.WaitWhile
local ah = a.fU()
local ai = a.c0().GetPath
local aj = a.c3().FarmParticle
local ak = a.k().State
local al = 100
ab.Add("flower", function(am)
local an = ac.FieldName
local ao = ac.FieldPosition
local ap = ac.FieldSize
if not an or not ao or not ap then
return false
end
local aq = ac.Root.Position
local ar, as = ap.X, ap.Z
local at = am.Avoid
if at and not am.AvoidMobs then
local au = ah(ao, ap, at)
local av = au.PointIds
local aw = #av
if aw > 0 then
for ax = 1, al do
local ay = au.Waypoints[av[math.random(1, aw)] ]
local az = ay.X - aq.X
local aA = ay.Z - aq.Z
local aB = az * az + aA * aA
if aB < 36 or not ae(ay, am.Origin, am.Range) then
continue
end
local aC = ai(aq, ay, nil, nil, au.Waypoints, au.Connections)
if am.Cancelled or am.Cancelled2 then
return false
end
if not aC then
continue
end
for aE, aF in aC do
if not aj(aF.Position, 4) then
return false
end
end
return true
end
end
else
local au = if am.Origin then am.Range else nil
local av = if au then au * au else math.huge
local aw = if au then am.Origin or aq else aq
local ax = am.NoFarm or at or not ak.balloons and not ak.marks
local ay, az = ar / 2, as / 2
for aA = 1, al do
local aB = ao.X + math.random(-ay, ay)
local aC = ao.Z + math.random(-az, az)
local aE = aB - aw.X
local aF = aC - aw.Z
local aG = aE * aE + aF * aF
if aG > 36 and aG < av then
local aH = Vector3.new(aB, ao.Y, aC)
if at and af(at, aq, aH) then
continue
end
if ax or ad(aH) then
return aj(aH, 4)
end
end
end
end
am.Priority = ab.Priorities.precise_avoid
ag(function()
return not am.Cancelled and not am.Cancelled2
end, 0.25)
return true
end, { "SkipFlower" })
ab.EnabledTasks.flower = true
return nil
end a.gd=function()local ab=a.cache.gd if not ab then ab={c=aa()}a.cache.gd=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.n()
local ae = a.i()
local af = a.aQ()
.Parse
local ag= {
token = true,
leaves = true,
flower = true,
}
local function ah(ai)
if type(ai) ~= "string" then
return
end
local aj= {}
local ak = false
for al, am in af(ai) do
if not ak and ag[am] then
table.insert(aj, "overlap")
ak = true
end
table.insert(aj, am)
end
ad.SetOrder(aj)
local al = ae.Task2
if al and table.find(aj, al.Name) then
ae.Context.Cancelled2 = true
end
end
ac.OnChange("farm_priorities", ah)
ah(ac.State.farm_priorities)
return nil
end a.ge=function()local ab=a.cache.ge if not ab then ab={c=aa()}a.cache.ge=ab end return ab.c end end do local function aa()
local ab = a.f()
.Load
ab("startup/1.home", function()
return a.di()
end)
ab("startup/2.farming", function()
return a.dj()
end)
ab("startup/3.combat", function()
return a.dk()
end)
ab("startup/5.planters", function()
return a.dy()
end)
ab("startup/8.webhook", function()
return a.dE()
end)
ab("startup/9.settings", function()
return a.dG()
end)
ab("startup/10.config", function()
return a.dH()
end)
ab("plus/startup/32.beesmas", function()
return a.dO()
end)
ab("plus/startup/33.hive", function()
return a.dP()
end)
ab("plus/startup/34.errors", function()
return a.dQ()
end)
ab("plus/startup/38.amulets", function()
return a.dT()
end)
ab("plus/startup/39.boosts", function()
return a.dV()
end)
ab("plus/startup/41.rbc", function()
return a.dW()
end)
ab("plus/startup/42.quests", function()
return a.dX()
end)
ab("plus/startup/43.stick_bug", function()
return a.d_()
end)
ab("plus/startup/44.journal", function()
return a.d0()
end)
ab("plus/startup/46.home", function()
return a.d1()
end)
ab("plus/startup/47.boost_mode", function()
return a.d2()
end)
ab("plus/startup/48.combos", function()
return a.d3()
end)
ab("plus/startup/49.meta_hive", function()
return a.d4()
end)
ab("tasks/main/graph_status", function()
return a.d5()
end)
ab("tasks/main/menus", function()
return a.d7()
end)
ab("plus/tasks/main/boost_mode", function()
return a.eb()
end)
ab("plus/tasks/main/rbc", function()
return a.eh()
end)
ab("plus/tasks/main/stick_bug", function()
return a.em()
end)
ab("tasks/main/hive", function()
return a.en()
end)
ab("plus/tasks/main/field_boost", function()
return a.eo()
end)
ab("plus/tasks/main/errands", function()
return a.ep()
end)
ab("plus/tasks/main/anomaly", function()
return a.eq()
end)
ab("plus/tasks/main/ant_challenge", function()
return a.er()
end)
ab("tasks/main/amulet", function()
return a.es()
end)
ab("tasks/main/crab", function()
return a.et()
end)
ab("tasks/main/tunnel_bear", function()
return a.eu()
end)
ab("tasks/main/king_beetle", function()
return a.ev()
end)
ab("plus/tasks/main/bosses", function()
return a.eA()
end)
ab("tasks/main/rare", function()
return a.eB()
end)
ab("plus/tasks/main/snowbear", function()
return a.eC()
end)
ab("plus/tasks/main/roboparty", function()
return a.eE()
end)
ab("plus/tasks/main/gummy", function()
return a.eF()
end)
ab("tasks/main/boosters", function()
return a.eG()
end)
ab("plus/tasks/main/mondo", function()
return a.eI()
end)
ab("plus/tasks/main/vicious", function()
return a.eK()
end)
ab("plus/tasks/main/windy", function()
return a.eM()
end)
ab("tasks/main/sprouts", function()
return a.eN()
end)
ab("tasks/main/puffshrooms", function()
return a.eO()
end)
ab("tasks/main/interrupt", function()
return a.eP()
end)
ab("tasks/main/mobs", function()
return a.eS()
end)
ab("tasks/main/planters", function()
return a.eW()
end)
ab("tasks/main/claim_quests", function()
return a.eY()
end)
ab("plus/tasks/main/presents", function()
return a.eZ()
end)
ab("tasks/main/progression", function()
return a.e_()
end)
ab("plus/tasks/main/hidden_stickers", function()
return a.e0()
end)
ab("tasks/main/quests_priority", function()
return a.e1()
end)
ab("plus/tasks/main/toys", function()
return a.e4()
end)
ab("plus/tasks/main/dapper_shop", function()
return a.e5()
end)
ab("tasks/main/nectar_condenser", function()
return a.e6()
end)
ab("tasks/main/stacker", function()
return a.e7()
end)
ab("plus/tasks/main/machines", function()
return a.e8()
end)
ab("plus/tasks/main/runes", function()
return a.e9()
end)
ab("plus/tasks/main/auto_combo", function()
return a.fa()
end)
ab("plus/tasks/main/quest_items", function()
return a.fc()
end)
ab("plus/tasks/main/rune_shards", function()
return a.fd()
end)
ab("tasks/main/rbc_start", function()
return a.fe()
end)
ab("tasks/main/combo_field", function()
return a.ff()
end)
ab("tasks/main/follow", function()
return a.fg()
end)
ab("tasks/main/field_winds", function()
return a.fh()
end)
ab("plus/tasks/main/guiding", function()
return a.fi()
end)
ab("tasks/main/gummy_beacon", function()
return a.fj()
end)
ab("plus/tasks/main/stump_snail", function()
return a.fk()
end)
ab("tasks/main/planter_field", function()
return a.fl()
end)
ab("plus/tasks/main/quests", function()
return a.fn()
end)
ab("plus/tasks/main/badges", function()
return a.fq()
end)
ab("tasks/main/set_field", function()
return a.fr()
end)
ab("tasks/farm/convert", function()
return a.ft()
end)
ab("tasks/farm/mask", function()
return a.fu()
end)
ab("tasks/farm/move_to_field", function()
return a.fv()
end)
ab("tasks/farm/avoid/avoid_mondo", function()
return a.fy()
end)
ab("tasks/farm/avoid/avoid_snail", function()
return a.fz()
end)
ab("tasks/farm/avoid/avoid_vicious", function()
return a.fA()
end)
ab("tasks/farm/avoid/avoid_aphid", function()
return a.fB()
end)
ab("plus/tasks/farm/avoid_windy", function()
return a.fC()
end)
ab("tasks/farm/farm_graph_status", function()
return a.fD()
end)
ab("plus/tasks/farm/combo", function()
return a.fI()
end)
ab("plus/tasks/farm/anomaly_spot", function()
return a.fJ()
end)
ab("plus/tasks/farm/markstand", function()
return a.fK()
end)
ab("tasks/farm/avoid/avoid_mobs", function()
return a.eQ()
end)
ab("tasks/farm/sprinklers", function()
return a.fL()
end)
ab("plus/tasks/farm/materials", function()
return a.fM()
end)
ab("tasks/farm/red/xflame", function()
return a.fN()
end)
ab("plus/tasks/farm/xflame_lineup", function()
return a.fO()
end)
ab("plus/tasks/farm/precise_avoid", function()
return a.fP()
end)
ab("plus/tasks/farm/precise_maintain", function()
return a.fQ()
end)
ab("plus/tasks/farm/plan", function()
return a.fR()
end)
ab("plus/tasks/farm/showers", function()
return a.fS()
end)
ab("plus/tasks/farm/precise", function()
return a.fV()
end)
ab("tasks/farm/duped/duped_smiley", function()
return a.fX()
end)
ab("tasks/farm/duped/duped_bear", function()
return a.fY()
end)
ab("tasks/farm/particles/petals", function()
return a.fZ()
end)
ab("tasks/farm/duped/duped_tokens", function()
return a.f_()
end)
ab("plus/tasks/farm/coconuts", function()
return a.f0()
end)
ab("plus/tasks/farm/lobs", function()
return a.f1()
end)
ab("tasks/farm/tokens/token_link", function()
return a.f2()
end)
ab("plus/tasks/farm/prio_token", function()
return a.f3()
end)
ab("tasks/farm/plane/clouds", function()
return a.f4()
end)
ab("tasks/farm/particles/blooms", function()
return a.f5()
end)
ab("plus/tasks/farm/collect", function()
return a.f6()
end)
ab("tasks/farm/plane/fuzz_bombs", function()
return a.f7()
end)
ab("tasks/farm/particles/bubbles", function()
return a.f8()
end)
ab("tasks/farm/red/flames", function()
return a.f9()
end)
ab("tasks/farm/overlap", function()
return a.ga()
end)
ab("plus/tasks/farm/token", function()
return a.gb()
end)
ab("tasks/farm/particles/leaves", function()
return a.gc()
end)
ab("tasks/farm/flower", function()
return a.gd()
end)
ab("tasks/apply_priorities", function()
return a.ge()
end)
return nil
end a.gf=function()local ab=a.cache.gf if not ab then ab={c=aa()}a.cache.gf=ab end return ab.c end end do local function aa()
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
local ah = a.a9()
a.u().Load()
local ai = a.b4()
local aj = a.k()
aj.GenerateDefaults(ai)
aj.GenerateDefaults(a.a7()
.Schemas)
local ak = a.cl()
aj.GenerateDefaults(ak.Schemas)
local al = a.as().Backup()
local am = a.au()
.LoadConfig
local an = a.ar()
.LoadPlayerConfig(am)
ab.Step"building the window"local ao = a.cG()(a.e()
)
local ap = a.cH()
ao.Screen.Destroying:Connect(function()
ap(ao.Screen)
end)
ao:Load(ai)
ah(ao)
ak.Setup(ao)
_G.loading = nil
local aq = a.i()
local ar = aq.Notify if al then
ar(
"Atlas BSS Plus 2",
if al > 0
then "Your config is loaded, and a copy of it is kept. Config > Load Red Farm or Red 21 have the new settings for a red hive"
else "A red hive? Config > Load Red Farm for honey, or Red 21 for a bit of everything",
{ Type = "info", Duration = 20 }
)
end
if an then
ar("Autofarm not started", `{an}\nLoad a config and set it as your autoload.`, {
Type = "error",
Persistent = true,
})
end
ab.Step"looking for your hive"a.c4()()
if not aq.Active then
return true
end
ab.Step"starting the tasks"a.dh()
a.gf()
a.dr().Start()
local as = ag.Count()
if as > 0 then
ar(
"Some parts did not start",
`{as} errors, the rest works. Settings > Copy Errors`,
{ Type = "warning", Persistent = true }
)
end
return true
end a.gg=function()local ab=a.cache.gg if not ab then ab={c=aa()}a.cache.gg=ab end return ab.c end end end
local aa = 45
local ab = _G.loading
if ab == true or type(ab) == "number" and os.clock() - ab < aa then
return
end
_G.loading = os.clock()
local ac = a.a()
ac.Step"loading"
local ad, ae = xpcall(function()
return a.gg()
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
