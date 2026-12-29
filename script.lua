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
local e = 260
local function f(g)
local h= {}
for i in string.gmatch(g, "[^\n]+") do
local j = string.match(i, "^%s*(.-)%s*$") or i
if j ~= "" and not string.find(j, "^stack traceback", 1) and #h < 3 then
table.insert(h, j)
end
end
return string.sub(table.concat(h, " < "), 1, e)
end
local g = 5
local h = 60
local i = 180
local j = 1800
local function k(l)
local m= {}
local n = {}
n.Clean=function(o)
for p, q in l or {} do
if #q > 2 then
local r = string.gsub(q, "%W", "%%%0")
o = string.gsub(o, r, "<player>")
end
end
return o
end
local function o(p)
return string.sub(n.Clean(p), 1, d)
end
n.Record=function(p, q, r)
local s = o(q)
local t = o(p)
for u, v in m do
if v.Source == t and v.Message == s then
v.Count += 1
v.At = r
table.remove(m, u)
table.insert(m, v)
return false
end
end
table.insert(m, { Source = t, Message = s, Count = 1, At = r })
if #m > c then
table.remove(m, 1)
end
return true
end
n.Count=function()
return #m
end
n.Text=function(p)
local q = { p, `{#m} different errors` }
for r = #m, 1, -1 do
local s = m[r]
table.insert(q, "")
table.insert(q, `[{s.Source}] x{s.Count}, last at {s.At}`)
table.insert(q, s.Message)
end
return table.concat(q, "\n")
end
return n
end
local function l()
local m= {}
local n= {}
local o= {}
local p = {}
p.Fail=function(q, r)
local s = m[q] or {}
m[q] = s
table.insert(s, r)
while s[1] and r - s[1] > h do
table.remove(s, 1)
end
if #s < g then
return nil
end
table.clear(s)
o[q] = (o[q] or 0) + 1
local t = math.min(i * 2 ^ (o[q] - 1), j)
n[q] = r + t
return t
end
p.Paused=function(q, r)
local s = n[q]
return s ~= nil and r < s
end
return p
end
return {
NewLog = k,
NewBreaker = l,
Short = f,
}
end a.d=function()local c=a.cache.d if not c then c={c=b()}a.cache.d=c end return c.c end end do local function b()
return "Atlas BSS Plus v1.3.0-plus.30"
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
local e = a.j().Own
local f = a.f()
local g = a.b()
.HttpService
local h= {}
local i= {}
local j= {}
local k= {}
local l= {}
local function m(n, o)
if n == o then
return true
end
if type(n) ~= "table" or type(o) ~= "table" then
return false
end
for p, q in n do
if o[p] ~= q then
return false
end
end
for p in o do
if n[p] == nil then
return false
end
end
return true
end
local function n(o, p, q, r)
local s = math.clamp(o, p, q)
local t = if r then math.floor(s / r + 0.5) * r else math.floor(s)
return math.clamp(t, p, q)
end
local function o(p)
for q, r in p do
local s= {}
for t, u in r.Children do
if u.Kind == "navbar" then
for v, w in u.Children do
table.insert(s, w)
end
else
table.insert(s, u)
end
end
for t, u in s do
if not u.Children then
continue
end
for v, w in u.Children do
local x
local y
if w.Kind == "slider" then
x = w.ID
j[x] = w
local z = w.Default or w.Min
local A = if w.Options then w.Options.Step else nil
y = n(z, w.Min, w.Max, A)
elseif w.Kind == "dropdown" then
x = w.ID
y = w.Default
if y == nil and w.Options and (w.Options.Multiple or w.Options.Blacklist) then
y = {}
end
elseif w.Kind == "switch" or w.Kind == "textbox" or w.Kind == "colorpicker" then
x = w.ID
y = w.Default
else
continue
end
if y ~= nil then
local _=i[x] == nil
h[x] = y
i[x] = y
end
end
end
end
end
local p= {
webhook = true,
webhook_url = true,
webhook_interval = true,
webhook_graph = true,
webhook_graph_url = true,
webhook_graph_interval = true,
webhook_disconnect_id = true,
dashboard = true,
dashboard_key = true,
}
local function q(r)
return p[r] == true
end
local function r(s)
local t = {}
for u, v in i do
local w = h[u]
if (s or not q(u)) and not m(w, v) then
t[u] = w
end
end
return g:JSONEncode(t)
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
f.Record(`option {x}`, tostring(D))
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
if m(D, B) then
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
G.Update = e(F)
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
GenerateDefaults = o,
GetSliderValue = n,
SaveConfig = v,
WriteConfig = s,
Export = r,
IsLocal = q,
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
if c.FieldName ~= u or c.FarmingFieldName ~= u then
s(u, true, true)
end
end
local function u(v)
local w, x, y = v.X, v.Y, v.Z
for z, A in h do
local B, C = A.min, A.max
if w >= B.X and w <= C.X and x >= B.Y and x <= C.Y and y >= B.Z and y <= C.Z then
return A.name
end
end
return nil
end
local function v(w)
local x = e[w]
local y = x.Size * 0.5 + (p[w] or o)
local z = x.Position
table.insert(h, {
name = w,
min = z - y,
max = z + y,
})
end
local function w(x)
for y, z in h do
if z.name == x then
return
end
end
if e:FindFirstChild(x) then
v(x)
end
end
local function x()
table.clear(h)
table.clear(i)
table.clear(j)
table.clear(k)
table.clear(l)
local y = d.StatTools.CountBees() or 0
c.Bees = y
for z, A in r do
table.move(A.fields, 1, #A.fields, #i + 1, i)
local B = A.req
if y < B then
break
end
for C, D in A.fields do
f[D] = true
if not q[D] then
local E= e[D]:FindFirstChild"ColorGroup"
local F = if E then E.Value else "White"
g[D] = F
if F == "Blue" then
table.insert(j, D)
elseif F == "Red" then
table.insert(k, D)
else
table.insert(l, D)
end
end
end
end
for z in f do
v(z)
end
end
return {
FieldSearch = h,
FieldNames = f,
FieldColors = g,
AllFields = i,
Set = s,
Farm = t,
Find = u,
Load = x,
Include = w,
List = function() return f end,
ListBlue = function() return j end,
ListRed = function() return k end,
ListWhite = function() return l end,
}
end a.n=function()local c=a.cache.n if not c then c={c=b()}a.cache.n=c end return c.c end end do local function b()
local c = 60
local function d(e, f)
local g = {}
for h, i in e do
local j = string.match(h, "^Zone:(.-),?$")
if not j then
continue
end
for k, l in i.Mods do
if l.Src == `{j} Boost` and not l.Removed then
local m = (l.Start or 0) + (l.Dur or 0) - f
if m > 0 then
g[j] = { Stacks = l.Combo or l.Value or 1, Left = m }
end
end
end
end
return g
end
local function e(
f,
g,
h,
i,
j,
k
)
local l = d(f, g)
local m = if l[i] then l[i].Stacks else 0
local n
local o = math.max(m, h - 1)
local p = 0
for q, r in l do
local s = r.Left >= c or q == j
if q == i or not s or not k(q) then
continue
end
if r.Stacks > o or n and r.Stacks == o and r.Left > p then
n = q
o = r.Stacks
p = r.Left
end
end
return n
end
local function f(
g,
h,
i,
j
)
local k = g[h]
local l
local m = if k and k.Left > 0 then k.Stacks else 0
for n, o in g do
local p = o.Left >= c or n == i and o.Left > 0
if n == h or not p or not j(n) then
continue
end
if o.Stacks > m or l and o.Stacks == m and n < l then
l, m = n, o.Stacks
end
end
return l
end
local function g(h, i, j)
local k = d(h, i)
local l
local m = 0
for n, o in j do
local p = k[o]
if p and p.Left >= c and p.Stacks > m then
l = o
m = p.Stacks
end
end
return l
end
local function h(i, j)
local k= {}
for l in i do
local m = j(`{l} Boost`)
if m and m.TimerStart and m.TimerDur then
k[`Zone:{l},`] = {
Mods = { { Src = `{l} Boost`, Combo = m.Combo, Start = m.TimerStart, Dur = m.TimerDur } },
}
end
end
return k
end
local i = 2
local function j(k, l, m)
local n = d(k, l)[m]
return n ~= nil and n.Stacks >= i and n.Left >= 20
end
local k = 300
local function l(m, n, o, p)
local q = if o then d(m, n)[o] else nil
if not q or q.Left < 20 then
return false
end
return not p or p > q.Left + k
end
local m = 6
local n = 1.002
local function o()
local p, q, r = 0, 0, -math.huge
return function(s, t, u)
local v = u - r >= m
r = u
if v or s > p * n or s < t then
q = u
p = s
end
p = math.min(p, s)
return u - q >= m
end
end
local p = 600
local q = 0.1
local function r(s, t, u)
return s > t * q and u < p
end
local function s(t)
local u = {}
for v, w in t do
for x, y in w.Mods do
table.insert(u, `{v}{y.Combo}@{y.Start}`)
end
end
table.sort(u)
return table.concat(u, ";")
end
return {
Strongest = g,
Windiest = f,
Signature = s,
WaitForConvert = r,
BagWatch = o,
DelayConvert = l,
FromTiles = h,
Hold = j,
Running = d,
Pick = e,
}
end a.o=function()local c=a.cache.o if not c then c={c=b()}a.cache.o=c end return c.c end end do local function b()
local c = a.k()
.State
local d = a.m()
local e = a.i()
local f = a.n()
local g = a.o()
local function h()
return g.FromTiles(f.FieldNames, d.GetBuffTile )
end
local function i()	if not c.boosters_enabled or not c.boosters_farm then
return nil
end
local j= c.boosters_fields_bl
return g.Pick(
h(),
workspace:GetServerTimeNow(),
c.boosters_min,
c.field,
e.FieldName,
function(k)
return not j[k]
end
)
end
local j = 1800
local function k()
if not c.winds_farm then
return nil
end
local l = workspace:GetServerTimeNow()
local m = {}
for n in f.FieldNames do
local o, p = d.GetBuffInfo(`{n} Winds`)
if o then
m[n] = { Stacks = p or 1, Left = j - (l - o) }
end
end
local n= c.winds_fields_bl
return g.Windiest(m, c.field, e.FieldName, function(o)
return not n[o]
end)
end
local function l()
return g.Running(h(), workspace:GetServerTimeNow())
end
local function m(n)
return g.Strongest(h(), workspace:GetServerTimeNow(), n)
end
local function n()
if not c.convert_after_boost then
return false
end
local o = workspace:GetServerTimeNow()
local p = d.GetBuffInfo"Balloon Blessing"
return g.DelayConvert(h(), o, e.FieldName, if p then 3600 - (o - p) else nil)
end
local function o()
if not c.boosters_enabled or not c.boosters_first then
return nil
end
local p = i() or c.field
return if g.Hold(h(), workspace:GetServerTimeNow(), p) then p else nil
end
local function p()
return g.Signature(h())
end
return {
BagWatch = g.BagWatch,
WaitForConvert = g.WaitForConvert,
Signature = p,
HoldField = o,
DelayConvert = n,
FarmField = i,
WindsField = k,
Strongest = m,
Running = l,
}
end a.p=function()local c=a.cache.p if not c then c={c=b()}a.cache.p=c end return c.c end end do local function b()
return nil
end a.q=function()local c=a.cache.q if not c then c={c=b()}a.cache.q=c end return c.c end end do local function b()a.g()
return function(d)
d.Balloon = {}
end
end a.r=function()local c=a.cache.r if not c then c={c=b()}a.cache.r=c end return c.c end end do local function b()a.g()
return function(d)
d.Bloom = {}
end
end a.s=function()local c=a.cache.s if not c then c={c=b()}a.cache.s=c end return c.c end end do local function b()a.g()
return function(d)
d.Cloud = {}
end
end a.t=function()local c=a.cache.t if not c then c={c=b()}a.cache.t=c end return c.c end end do local function b()a.g()
return function(d)
d.DupedIdMap = {}
d.DupedTokens = {}
d.DupedBear = {}
d.DupedSmiley = {}
end
end a.u=function()local c=a.cache.u if not c then c={c=b()}a.cache.u=c end return c.c end end do local function b()a.g()
return function(d)
d.Leaves = {}
d.Sparkles = {}
d.AntFire = {}
end
end a.v=function()local c=a.cache.v if not c then c={c=b()}a.cache.v=c end return c.c end end do local function b()a.g()
return function(d)
d.Mark = {}
d.PreciseMark = {}
end
end a.w=function()local c=a.cache.w if not c then c={c=b()}a.cache.w=c end return c.c end end do local function b()a.g()
return function(d)
d.KillTime = {}
d.Mob = {}
d.Aphid = {}
d.StickBug = {}
d.Snowbear = {}
d.WindyMob = {}
d.Commando = {}
end
end a.x=function()local c=a.cache.x if not c then c={c=b()}a.cache.x=c end return c.c end end do local function b()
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
end a.y=function()local c=a.cache.y if not c then c={c=b()}a.cache.y=c end return c.c end end do local function b()a.g()
local d = a.y().NewConfirm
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
end a.z=function()local c=a.cache.z if not c then c={c=b()}a.cache.z=c end return c.c end end do local function b()a.g()
return function(d)
d.Puffshroom = {}
end
end a.A=function()local c=a.cache.A if not c then c={c=b()}a.cache.A=c end return c.c end end do local function b()a.g()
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
end a.B=function()local c=a.cache.B if not c then c={c=b()}a.cache.B=c end return c.c end end do local function b()a.g()
return function(d)
d.Sprout = {}
end
end a.C=function()local c=a.cache.C if not c then c={c=b()}a.cache.C=c end return c.c end end do local function b()a.g()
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
end a.D=function()local c=a.cache.D if not c then c={c=b()}a.cache.D=c end return c.c end end do local function b()a.g()
local d= (setmetatable({}, { __mode = "k" }) )
local e= {}
local f = {
a.q(),
a.r(),
a.s(),
a.t(),
a.u(),
a.v(),
a.w(),
a.x(),
a.z(),
a.A(),
a.B(),
a.C(),
a.D(),
}
for g, h in f do
h(e)
end
return {
Items = e,
List = d,
}
end a.E=function()local c=a.cache.E if not c then c={c=b()}a.cache.E=c end return c.c end end do local function b()a.g()
local d = 6
local e = 3
local f= {
Options = {},
PhaseAt = 0,
Retries = 0,
StartedAt = 0,
Attempts = 0,
}
local function g()
f.Phase = nil
f.Options = {}
f.MaxRerolls = nil
f.Sent = nil
f.Retries = 0
f.Starting = nil
end
local function h()
g()
f.Attempts = 0
f.StartedAt = 0
f.Bought = nil
f.RoundStartedAt = nil
end
local function i(j, k, l, m)
g()
f.Phase = j
f.Options = if type(k) == "table" then k else {}
f.MaxRerolls = l
f.PhaseAt = m
f.Attempts = 0
if j == "quest" then
f.Bought = nil
f.RoundStartedAt = nil
end
end
local function j(k)
local l = f.Phase
if l then
f.Sent = {
Phase = l,
Options = f.Options,
MaxRerolls = f.MaxRerolls,
At = k,
}
f.Phase = nil
end
end
local function k(l)
local m = f.Sent
if not m or f.Phase or l - m.At < d or f.Retries >= e then
return false
end
f.Phase = m.Phase
f.Options = m.Options
f.MaxRerolls = m.MaxRerolls
f.PhaseAt = l
f.Sent = nil
f.Retries += 1
return true
end
local function l(m)
local n = m.RoboChallenges
return if n then n.ActiveChallenge else nil
end
local function m(n)
local o = n.RoundState
return o ~= nil and o ~= false and o ~= "Complete" and o ~= "Lost"
end
local function n(o)
local p = l(o)
return if p and m(p) then p.Round else nil
end
local function o(p, q)
return if p.RoundState == "Complete" and not q then p.Round else p.Round - 1
end
local function p(q)
return if q == "Blue" or q == "Red" then q else "White"
end
local function q(r, s)
for t, u in r.Tasks do
if u.Color then
return p(u.Color)
end
local v = u.Zone
local w = if v then s(v) else nil
if w then
return w
end
end
return nil
end
local function r(s)
for t, u in s.Tasks do
if u.Type == "Convert Pollen" then
return true
end
end
return false
end
local s = 5
local t = 4
local u = 3
local function v(
w,
x,
y,
z,
A
)
local B = x.rbc_highest_cog and y <= x.rbc_cog_max_round
local C = x.rbc_preset
local D
local E = -math.huge
for F, G in w do
if type(G) ~= "table" or type(G.Tasks) ~= "table" then
continue
end
local H = G
local I = H.Reward or 0
if not B and q(H, A) == C then
I += 1000
end
local J= {}
local K = 0
for L, M in H.Tasks do
local N = M.Zone
if N then
if not z(N) then
I -= 100000
end
if not J[N] then
J[N] = true
K += 1
end
elseif M.MonsterType then
I -= u
end
end
I -= math.max(K - 1, 0) * t
if not (B and x.rbc_cog_convert) and r(H) then
I -= 10000
end
if I > E then
D = F
E = I
end
end
return D
end
local function w(
x,
y,
z,
A,
B
)
if
not y.rbc_reroll_quests
or z.Round < y.rbc_reroll_quests_min
or not A
or (z.QuestRerolls or 0) >= A
then
return false
end
for C, D in x do
if
type(D) == "table"
and type(D.Tasks) == "table"
and q(D, B) == y.rbc_preset
and not r(D)
then
return false
end
end
return #x > 0
end
local function x(y, z)
local A = 4 + 8 * (z - 1) / 24
return math.floor(A + A * 0.5 * y + 0.5)
end
local y = 300
local z = 10000
local function A(
B,
C,
D,
E,
F
)
local G
local H = -math.huge
for I, J in B do
if type(J) ~= "table" then
continue
end
local K, L = D(J)
if not K then
continue
elseif K.Type == "Digital" then
return I, true
end
local M = p(L)
local N = (K.Lvl or 0)
+ (if M == C then 1000 elseif M == "White" then 500 else 0)
+ (if E then E(J) * y else 0)
+ (if F then (F(K.Type) - s) * z else 0)
if N > H then
G = I
H = N
end
end
return G, false
end
local function B(C, D)
for E, F in C.ActiveUpgrades or {} do
if F[1] == D then
return F[2]
end
end
return 0
end
local C = 25
local D= { Red = true, Blue = true, White = true }
local E= {
["Bee Gather"] = 0.2,
["Bee Ability"] = 0.25,
Tool = 0.15,
Bomb = 0.1,
}
local F= { Red = "Flame", Blue = "Bubble" }
local G = 0.35
local H = 0.05
local I = 0.25
local J = 0.15
local K= { Red = 0.6, Blue = 0.35, White = 0.35 }
local L = 0.002
local function M(N, O, P)
local Q, R = N.MinValue or N.Value, N.MaxValue
if Q and R and P > 1 then
return Q + (R - Q) / (P - 1) * (O - 1)
end
return Q
end
local function N(O, P, Q)
local R = M(O, P + 1, Q)
if not R then
return 0
end
local S = if P > 0 then M(O, P, Q) else nil
if O.Op == "Mul" then
return R / math.max(S or 1, 0.01) - 1
end
return R - (S or 0)
end
local function O(P, Q, R)
local S = P.Params
if not S then
return 1
end
local T = S.Tag
local U = S.Color or if T and D[T] then T else nil
if U then
return if U == Q then 1 else 0
elseif S.Zone then
return R(S.Zone)
elseif T then
return if T == F[Q] then G else E[T] or H
end
return 1
end
local function P(
Q,
R,
S,
T,
U
)
local V, W = Q.MaxStacks or 1, K[S] or 0
local X = 1
for Y, Z in Q.BuffMods or {} do
local _ = N(Z, R, V)
if Z.Type == "PollenBonus" then
X *= 1 + _ * O(Z, S, U)
elseif Z.Type == "ContainerSpaceMultiplier" then
X *= 1 + math.min(_ * O(Z, S, U) * I, J)
elseif Z.Type == "CriticalPower" or Z.Type == "CriticalChance" and Z.Op ~= "Mul" then
X *= 1 + _ * W * 0.5
elseif Z.Type == "CriticalChance" then
X *= 1 + _ * W
elseif Z.Type == "CogsPerRound" then
X *= 1 + _ * L * math.max(C - T, 0)
end
end
return X - 1
end
local function Q(
R,
S,
T,
U,
V,
W,
X
)
local Y
local Z = 0
for _, aa in R do
if type(aa) ~= "table" then
continue
end
local ab, ac = aa[1], aa[2]
local ad = V[ab]
if not ad or type(ac) ~= "number" or ac > T then
continue
end
local ae = B(S, ab)
if ae >= (ad.MaxStacks or math.huge) then
continue
end
local af = if U.rbc_upgrades then W(ab) else s
if af <= 0 then
continue
end
local ag = 0
if U.rbc_homepage and ab == "Homepage" and ae < U.rbc_homepage_min then
ag = 1000
end
if U.rbc_cog_upgrades then
for ah, ai in ad.BuffMods or {} do
local aj = ai.Value or ai.MinValue or 0
if (ai.Type == "CogsPerRound" or ai.Type == "RBCMonetize") and aj > 0 then
ag = math.max(ag, 100 + aj)
end
end
end
if U.rbc_upgrades then
local ah = P(ad, ae, U.rbc_preset, S.Round, X)
ag = math.max(ag, ah * 10 / math.max(ac, 1))
if af > s then
ag = math.max(ag, 0) + (af - s) * 10000
elseif af < s then
ag *= 0.001 * af
end
end
if ag > Z then
Y = _
Z = ag
end
end
return Y
end
local aa = 4
local ab = 2
local ac = 1
local function ad(
ae,
af,
ag,
ah
)
local ai= {}
local aj= {}
local function R(S)
if S and ah.available(S) and not table.find(aj, S) then
table.insert(aj, S)
end
end
for S, T in ae.Tasks do
local U = af[S]
if U and U[1] >= 1 then
continue
end
table.insert(ai, T)
R(T.Zone)
if T.Color and not T.Zone then
R(ah.best(p(T.Color)))
end
if T.MonsterType then
R(ah.monster(T.MonsterType))
end
end
local S
local T = 0
for U, V in aj do
local W = 0
for X, Y in ai do
if Y.Zone then
W += if Y.Zone == V then aa else 0
elseif Y.Color then
W += if ah.color(V) == p(Y.Color) then ab else 0
elseif Y.MonsterType and ah.monster(Y.MonsterType) == V then
W += ac
end
end
if W > T or W == T and W > 0 and V == ah.current then
S = V
T = W
end
end
return S or aj[1] or ah.best(ag)
end
local function ae(af, ag)
for ah in af.Tasks do
local ai = ag[ah]
if not ai or ai[1] < 1 then
return false
end
end
return #af.Tasks > 0
end
local function af(ag, ah)
local ai = 0
local aj = 0
local R = true
for S, T in ag.Tasks do
local U = ah[S]
local V = if U then U[1] else 0
if V < 1 then
local W = (T.Amount or 0) * (1 - V)
if T.Type == "Convert Pollen" then
ai += W
elseif T.Type == "Make Honey" then
aj += W
else
R = false
end
end
end
return ai, aj, R
end
local ag= {
Blue = { Tag = "RBBDrive", Item = "BlueDrive", Honey = 250000, Cogs = 50 },
Red = { Tag = "RBRDrive", Item = "RedDrive", Honey = 250000, Cogs = 50 },
White = { Tag = "RBWDrive", Item = "WhiteDrive", Honey = 250000, Cogs = 50 },
Glitched = { Tag = "RBGDrive", Item = "GlitchedDrive", Honey = 1000000, Cogs = 100 },
}
local function ah(ai, aj, R)
local S = ag[ai]
local T = aj.Eggs
if not S or (T[S.Item] or 0) > 0 or (T.Cog or 0) < S.Cogs then
return false
end
local U = if aj.Totals then aj.Totals.Bundles else nil
local V = (if U then U[S.Tag] or 0 else 0) + 1
if R < S.Honey * V * V then
return false
end
if ai == "Glitched" then
return (T.RedDrive or 0) >= 5 and (T.WhiteDrive or 0) >= 5 and (T.BlueDrive or 0) >= 5
end
return true
end
return {
State = f,
Reset = h,
ClearMenu = g,
SetPhase = i,
Answered = j,
Recover = k,
Active = l,
Running = m,
RoundOf = n,
Completed = o,
NormalColor = p,
ChooseQuest = v,
ShouldRerollQuest = w,
RerollCost = x,
ChooseBee = A,
ChooseUpgrade = Q,
UpgradeWorth = P,
AUTOMATIC = s,
ChooseField = ad,
QuestDone = ae,
ConvertLeft = af,
CanBuyDrive = ah,
}
end a.F=function()local aa=a.cache.F if not aa then aa={c=b()}a.cache.F=aa end return aa.c end end do local function aa()
local ab = a.n()
.Find
return function(ac, ad, ae, af)	if ad.Field then
return ad.Field
end
local ag = ab(ac)
if not ag then
ae[af] = nil
end
ad.Field = ag
return ag
end
end a.G=function()local ab=a.cache.G if not ab then ab={c=aa()}a.cache.G=ab end return ab.c end end do local function aa()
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
end a.H=function()local ab=a.cache.H if not ab then ab={c=aa()}a.cache.H=ab end return ab.c end end do local function aa()a.g()
return function(ac, ad, ae)
local af, ag, ah = ad.X, ad.Y, ad.Z
local ai = ae.X - af
local aj = ae.Y - ag
local b = ae.Z - ah
local c = ai * ai + aj * aj + b * b
for d, e in ac do
local f = if typeof(d) == "Vector3" then d else d.Position
local g = e * e
local h, i, j = f.X - af, f.Y - ag, f.Z - ah
local k, l, m = h - ai, i - aj, j - b
if k * k + l * l + m * m < g then return true end
local n = h * h + i * i + j * j
if n <= g then continue end
local o = h * ai + i * aj + j * b
if o > 0 and o < c then
local p = o / c
local q = h - ai * p
local r = i - aj * p
local s = j - b * p
if q * q + r * r + s * s < g then
return true
end
end
end
return false
end
end a.I=function()local ab=a.cache.I if not ab then ab={c=aa()}a.cache.I=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k()
.State
local ae = a.E().Items
local af = a.m()
local ag = a.F()
local ah = a.y()
local ai = a.G()
local aj = a.H()
local b = a.I()
local c = 15
local d = 24
local function e()
if ad.precise then
return true
elseif not ad.rbc_precise then
return false
end
local f = ag.Active(af.Cache())
return f ~= nil and f.Round >= ad.rbc_precise_min
end
local function f()
local g, h = af.GetBuffInfo"Precision"
return ah.NeedsPrecision(g, h, workspace:GetServerTimeNow(), ae.PreciseGap)
end
local function g()
local h, i = af.GetBuffInfo"Precision"
return ah.CanSpareForMark(h, i, workspace:GetServerTimeNow(), ae.PreciseGap)
end
local function h(i, j)
local k = ac.Root.Position
local l = os.clock()
local m= {}
local n= {}
for o, p in ae.Precise do
if p.Touched or p.Field ~= j or ae.PreciseConfirm.Waiting(o, l) then
continue
end
local q = p.Position
local r = ae.PreciseGroup[o] or 0
n[r] = (n[r] or 0) + 1
if i.XFlame and not aj(q, i.Origin, i.Range) then
continue
end
table.insert(m, { ID = o, Group = r, X = q.X, Z = q.Z, Left = p.End - l })
end
if #m == 0 then
return nil, nil
end
local o = i.Avoid
local p = if o
then function(p, q, r, s)
return b(o, Vector3.new(p, k.Y, q), Vector3.new(r, k.Y, s))
end
else nil
local q = ah.Route(k.X, k.Z, ac.Humanoid.WalkSpeed, m, n, p)
local r = q[1]
local s = if r then ae.Precise[r] else nil
return r, if s then s.Position else nil
end
local function i(j)
local k, l, m = ac.FieldName, ac.FieldPosition, ac.FieldSize
if not k or not l or not m then
return nil
end
local n= {}
local o = ae.Flame
for p, q in o do
if ai(p, q, o, p) == k and aj(p, j.Origin, j.Range) then
table.insert(n, { X = p.X, Z = p.Z })
if #n == d then
break
end
end
end
local p = ac.Root.Position
local q, r = m.X / 2, m.Z / 2
local s = ah.BestSpot(n, c, function(s, t)
return math.abs(s - l.X) <= q
and math.abs(t - l.Z) <= r
and not (j.Avoid and b(j.Avoid, p, Vector3.new(s, p.Y, t)))
end)
return if s then Vector3.new(s.X, 0, s.Z) else nil
end
return {
WantsPrecise = e,
NeedsPrecision = f,
CanSpareForMark = g,
NextTarget = h,
FlameSpot = i,
}
end a.J=function()local ab=a.cache.J if not ab then ab={c=aa()}a.cache.J=ab end return ab.c end end do local function aa()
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
local b = 90
local c = 3.5
local d = 8
local e = 3
local f = 0.4
local g = 10
local h = 45
local function i(j, k)
local l = ab[j].Drink
return if l == "Red Extract" and k then "Blue Extract" else l
end
local function j(k, l)
local m = ae[k]
if m then
for n, o in m do
if l(o) then
return true
end
end
end
return false
end
local function k(l)
local m = 0
for n in af do
m += l[n] or 0
end
return m
end
local function l(m, n)
return m.Glitter
and (n.Have.Glitter or 0) > 0
and (n.Since.Glitter or math.huge) >= ai
and (n.Failed.Glitter or 0) < e
and (n.Stacks < m.Stacks or n.StacksLeft < aj)
and n.Left >= b
end
local function m(n, o, p)
if o.Stacks >= n.Stacks or o.Left < b or k(o.Used) >= p.MostDice then
return nil
end
for q, r in n.Dice do
if p.DiceAllowed[r] and (o.Have[r] or 0) > 0 then
return r
end
end
return nil
end
local function n(o)
for p in af do
if (o.Since[p] or math.huge) < c then
return true
end
end
return false
end
local function o(p, q, r)
local s = ab[p]
return l(s, q) or m(s, q, r) ~= nil or n(q)
end
local function p(q, r, s)
local t = ab[q]
local function u(v)
local w = r.Since[v] or math.huge
return (r.Have[v] or 0) > 0 and w >= d and (r.Failed[v] or 0) < e
end
local function v(w)
return (r.Buffs[w] or 0) > 2
end
local function w(x)
return not v(x)
and not j(x, v)
and u(x)
and ((r.Used[x] or 0) == 0 or r.Left >= ad[x] * f)
end
if r.Left <= 0 then
return nil
end
if l(t, r) then
return if r.InField and u"Glitter"then "Glitter" else nil
elseif n(r) then
return nil
end
local x = m(t, r, s)
if x then
return x
end
local y = i(q, s.Blue)
if r.Stacks >= s.DrinkFrom then
if w(y) then
return y
end
end
for z, A in t.Extras do
if w(A) and not j(A, function(B)
return B == y and u(y)
end) then
return A
end
end
if s.Marshmallow and w"Marshmallow Bee"then
return "Marshmallow Bee"
end
if r.Star and r.InField then
if
t.Saw
and r.Saw
and (r.Have.Stinger or 0) > 0
and (r.Used.Stinger or 0) < s.MostStingers
and (r.Since.Stinger or math.huge) >= g
then
return "Stinger"
elseif
s.Beans
and (r.Have["Jelly Beans"] or 0) > 0
and (r.Since["Jelly Beans"] or math.huge) >= h
then
return "Jelly Beans"
end
end
return nil
end
local function q(r, s)
local t, u = 1, s - r
while u >= r * f do
t += 1
u -= r
end
return t
end
local function r(s, t, u, v)
local w = ab[s]
local x= {}
local function y(z, A)
local B = t[z] or 0
if B > 0 and A > 0 then
table.insert(x, { Item = z, Most = math.min(A, B), Have = B })
end
end
local z = i(s, u.Blue)
y(z, q(ad[z], u.Length))
for A, B in w.Extras do
y(B, q(ad[B], u.Length))
end
if w.Glitter then
y("Glitter", 1 + math.max(u.Length - 1, 0) // ai)
end
local A = u.MostDice
for B, C in w.Dice do
if u.DiceAllowed[C] then
local D = math.min(A, t[C] or 0)
y(C, D)
A -= D
end
end
if u.Marshmallow then
y("Marshmallow Bee", q(ad["Marshmallow Bee"], u.Length))
end
if w.Saw and v then
y("Stinger", u.MostStingers)
end
if u.Beans then
y("Jelly Beans", math.ceil(u.Length / h))
end
return x
end
local function s(t, u, v)
local w = i(t, v)
if (u[w] or 0) > 0 then
return nil, nil
end
local x = ab[t].Lower
while x and (u[i(x, v)] or 0) <= 0 do
x = ab[x].Lower
end
return w, x
end
local function t(u)
local v = 1
for w, x in u do
local y = af[w]
if y then
v *= (1 - y.Fields / ag) ^ x
end
end
return 1 - v
end
local function u(v)
for w, x in ah do
local y = x.Fields[v]
if y then
local z = 0
local A = {}
for B, C in x.Fields do
z += C
table.insert(A, B)
end
return x.Toy, y / z, A
end
end
return nil, 0, {}
end
local v = 0.05
local w, x, y, z, A = 240, 150, 90, 240, 300
local function B(C, D, E, F)
if C == "Convert" then
return if D.Bag <= v or D.Since >= w then "Booster" else C
elseif C == "Booster" then
return if D.BoosterDone or D.Since >= x then "Prepare" else C
elseif C == "Prepare" then
if D.InField and D.Sprinklers and D.Ready then
return "Dice"
end
return if D.Since >= F + y and D.InField then "Dice" else C
elseif C == "Dice" then
return if not D.Rolling or D.Since >= z then "Boost" else C
elseif C == "Boost" then
return if D.Since >= E then "Finish" else C
end
return if not D.Star and D.Bag <= v or D.Since >= A then nil else C
end
return {
Levels = ab,
Names = ac,
Dice = af,
Seconds = ad,
GlitterCooldown = ai,
DrinkOf = i,
Next = p,
Rolling = o,
Preview = r,
Missing = s,
DiceChance = t,
BoosterOf = u,
NextPhase = B,
}
end a.K=function()local ab=a.cache.K if not ab then ab={c=aa()}a.cache.K=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = ac.Context
local ae= {}
local af= {}
local ag= {}
local ah= {}
local ai = 0
local function aj(b, c, d, e)
local f = 1
while f <= d do
local g = bit32.rshift(f + d, 1)
local h = b[g].Priority
if h < c or (e and h == c) then
f = g + 1
else
d = g - 1
end
end
return f
end
local function b(
c,
d,
e,
f,
g
)
local h = if e then af else ae
local i = g or (ai + 2)
ah[c] = i
ai = i
local j = {
Name = c,
SkipConditions = f,
Priority = i,
FN = d,
}
local k = #h
if k == 0 or h[k].Priority <= i then
h[k + 1] = j
return
end
local l = aj(h, i, k - 1, true)
table.insert(h, l, j)
end
local function c(d, e)
local f = ah[d]
if not f then return end
ah[d] = nil
local g= if e then af else ae
local h = aj(g, f, #g, false)
for i = h, #g do
local j = g[i]
if j.Priority ~= f then
break
end
if j.Name == d then
table.remove(g, i)
break
end
end
end
local function d(e, f, g, h, i)
if i then
ag[e] = f or nil
end
if not g or ad[h] then
return
end
local j
if f then
local k = ah[e]
j = if k then k <= g.Priority else nil
else
j = g.Name == e and ah[e] == g.Priority
end
if j then
ad[h] = true
end
end
local function e(f)
local g = ac.Task1
local h = ah[f]
if g and h and h < g.Priority then
ad.Cancelled = true
end
end
local function f(g)
local h = ac.Task2
local i = ah[g]
if h and i and not ad.Avoid and not ad.Arriving and i < (ad.Priority or h.Priority) then
ad.Cancelled2 = true
end
end
return {
Queue = ae,
Fallback = af,
EnabledTasks = ag,
Priorities = ah,
Add = b,
Remove = c,
Cancel = d,
CancelTask1 = e,
CancelTask2 = f,
}
end a.L=function()local ab=a.cache.L if not ab then ab={c=aa()}a.cache.L=ab end return ab.c end end do local function aa()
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
return string.format(
"%02i:%02i:%02i",
ae // 3600,
(ae // 60) % 60,
math.floor(ae) % 60
)
end
return {
FormatNum = ac,
FormatTime = ad,
}
end a.M=function()local ab=a.cache.M if not ab then ab={c=aa()}a.cache.M=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = ac.State
local ae = a.m()
local af = a.p()
local ag = a.J()
local ah = a.K()
local ai = a.n()
local aj = a.L()
local b = a.M()
local c = a.b()
.LocalPlayer
local d = b.FormatNum
local e = c.CoreStats
local f = { "Scorching Star Aura", "Pop Star Aura", "Gummy Star Aura" }
local g = 10
local h = 7
local i, j = 60, 20
local k= {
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
local l
local m = "Micro-Converter"
local function n(o)
local p = (ac.Values )["boost_keep_" .. string.lower(k[o])]
return if type(p) == "number" then p else 0
end
local function o()
local p = ae.Cache().Eggs
local q = l
local r = {}
for s, t in k do
local u = p[t] or 0
if q then
u = math.min(u, q.Count[s] - (q.Sent[s] or 0))
end
r[s] = math.max(u - n(s), 0)
end
return r
end
local function p()
return {
Length = if l then l.Length else ad.boost_length * 60,
DiceAllowed = ad.boost_dice ,
MostDice = ad.boost_dice_most,
DrinkFrom = ad.boost_drink_from,
MostStingers = if ad.boost_stingers then ad.boost_stingers_most else 0,
Beans = ad.boost_beans,
Marshmallow = ad.boost_marshmallow,
Blue = ai.FieldColors[if l then l.Field else ad.field] == "Blue",
}
end
local function q()
local r = ae.Cache().Abilities
return r ~= nil and r["Star Saw"] ~= nil
end
local function r()
for s, t in f do
if ae.GetBuffInfo(t) then
return true
end
end
return false
end
local function s(t)
local u = ae.GetBuffTile(t)
if not u or not u.TimerStart then
return nil
end
local v = u.TimerDur or ah.Seconds[t] or 0
return math.max(u.TimerStart + v - workspace:GetServerTimeNow(), 0)
end
local function t(u)
local v = af.Running()[u]
if not v then
return 0, 0
end
return v.Stacks, v.Left
end
local u = 2
local function v(w)
local x = w.Level == "Easy"
local y = if x then w.Phase == "Convert" else w.Phase ~= "Boost" and w.Phase ~= "Finish"
if not ad.boost_follow or y then
return w.Field
end
local z, A, B =ah.BoosterOf(w.Field)
local C = {}
for D, E in B do
if ai.FieldNames[E] then
table.insert(C, E)
end
end
local D = af.Strongest(C)
if not D or D == w.Field then
return w.Field
elseif x then
return D
end
return if t(D) >= t(w.Field) + u then D else w.Field
end
local function w(x, y)
local A = v(x)
local B, C = t(A)
local D = {}
for E in ah.Seconds do
D[E] = s(E)
end
local E= {}
for F, G in x.Last do
E[F] = y - G
end
local F = ae.Cache().PlayerActiveTimes.Glitter
if F then
local G = math.max(workspace:GetServerTimeNow() - F, 0)
E.Glitter = math.min(E.Glitter or math.huge, G)
end
return {
Left = if x.Phase == "Boost" then x.Length - (y - x.PhaseAt) else x.Length,
Buffs = D,
Have = o(),
Stacks = B,
StacksLeft = C,
InField = ai.Find(ab.Root.Position) == A,
Since = E,
Used = x.Used,
Failed = x.Failed,
Star = r(),
Saw = q(),
}
end
local function x(y)
local A = ab.Console
if A then
A.Event("Boost", y)
end
end
local function y(A)
local B = {}
for C, D in A do
if D > 0 then
table.insert(B, `{D} {C}`)
end
end
table.sort(B)
return table.concat(B, ", ")
end
local function A(B)
return string.format("%d:%02d", B // 60, B % 60)
end
local B= {}
local function C(D)
local E = B[#B]
if E and D - E.At < i then
return
end
table.insert(B, { At = D, Honey = e.Honey.Value })
if #B > j then
table.remove(B, 1)
end
end
local function D(E)
local F = B[1]
if not F or E - F.At < 300 then
return 0
end
return math.max(e.Honey.Value - F.Honey, 0) / (E - F.At) * 3600
end
local function E(F)
local G = l
if not G then
return
end
l = nil
local H = ab.BoostMicros or 0
if H > 0 then
G.Used[m] = H
end
ab.Boosting, ab.ConvertNow, ab.BoostMicros = nil, nil, nil
table.clear(B)
aj.Cancel("boost_mode", false, ab.Task1, "Cancelled", true)
local I = math.max(os.clock() - G.StartedAt, 1)
local J = math.max(e.Honey.Value - G.Honey, 0)
local K = `{d(J)} honey in {A(I)}, {d(J / I * 3600)} per hour`
if G.Before > 0 then
K ..= ` (before: {d(G.Before)})`
end
if G.BoostSeconds > 0 then
K ..= string.format(". Field boost x%.1f on average", G.StackSeconds / G.BoostSeconds)
end
local L = y(G.Used)
K ..= if L ~= "" then `. Used {L}` else ". Used nothing"
local M = if F then `Boost stopped, {F}` else `{G.Level} boost is over`
x(`{M}: {K}`)
local N = ab.Notify
if N then
N(M, K, { Type = if F then "info" else "success", Duration = 20 })
end
end
local function F(G)
local H = ad.field
if l then
return "A boost is running already"
elseif type(H) ~= "string" or not ai.FieldNames[H] then
return "Choose a field you can enter first, on the Farming tab"
elseif ae.StatTools.CheckIfRoboBearChallengeIsActive(ae.Cache()) then
return "Finish the Robo Bear Challenge first"
elseif ae.GetBuffInfo"Ant Challenge"then
return "Finish the Ant Challenge first"
end
local I, J = ah.Missing(G, o(), p().Blue)
if I then
local K = n(I)
return `You have no {I} to use{if K > 0 then ` (you keep {K})` else ""}. `
.. (if J then `{J} works, choose it and start again` else "No level can start")
end
return nil
end
local function G(H)
local I = F(H)
if I then
return false, I
end
local J = os.clock()
local K = ae.Cache().Eggs
local L = {}
for M, N in k do
L[M] = K[N] or 0
end
l = {
Level = H,
Field = ad.field,
Length = ad.boost_length * 60,
Phase = "Convert",
PhaseAt = J,
StartedAt = J,
Honey = e.Honey.Value,
Before = D(J),
Count = L,
Sent = {},
Used = {},
Failed = {},
Last = {},
Pending = {},
BoosterDone = false,
StackSeconds = 0,
BoostSeconds = 0,
LookedAt = J,
}
ab.Boosting, ab.ConvertNow, ab.BoostMicros = H, true, 0
ac.Set("autofarm", true)
aj.Cancel("boost_mode", true, ab.Task1, "Cancelled", true)
x(`{H} boost started in {ad.field}, {ad.boost_length} minutes`)
return true, `{H} boost in {ad.field}. First the bag gets emptied`
end
local function H(I, J, K, L)
I.Sent[J] = (I.Sent[J] or 0) + 1
I.Used[J] = (I.Used[J] or 0) + 1
I.Last[J] = L
if ah.Seconds[J] or J == "Glitter" then
I.Pending[J] = { At = L, Stacks = K.Stacks, Left = K.StacksLeft }
end
ae.Event.PlayerActivesCommand{ Name = J }
x(`Using {J}, {math.max((K.Have[J] or 0) - 1, 0)} left to use`)
end
local function I(J, K, L)
for M, N in J.Pending do
if not N then
continue
end
local O = if M == "Glitter"
then K.Stacks > N.Stacks or K.StacksLeft > N.Left + 1
else K.Buffs[M] ~= nil
if O then
J.Pending[M] = nil
J.Failed[M] = 0
elseif L - N.At >= h then
J.Pending[M] = nil
J.Failed[M] = (J.Failed[M] or 0) + 1
J.Used[M] -= 1
J.Last[M] = nil
x(`{M} did not work, try {J.Failed[M]} of 3`)
end
end
end
local function J()
if not ad.boost_precision or not ag.WantsPrecise() then
return true
end
local K, L =ae.GetBuffInfo"Precision"
return (L or 0) >= g
end
local function K()
local L = os.clock()
local M = l
if not M then
C(L)
return
elseif not ad.autofarm then
E"farming was turned off"
return
end
local N = w(M, L)
I(M, N, L)
local O = math.min(L - M.LookedAt, 5)
M.LookedAt = L
if M.Phase == "Boost" then
M.BoostSeconds += O
M.StackSeconds += O * N.Stacks
end
local P = p()
local Q = math.max(e.Capacity.Value, 1)
local R = ah.NextPhase(M.Phase, {
Since = L - M.PhaseAt,
Bag = e.Pollen.Value / Q,
BoosterDone = M.BoosterDone,
InField = N.InField,
Sprinklers = ab.SprinklersField == ab.FieldName,
Ready = J(),
Rolling = ah.Rolling(M.Level, N, P),
Star = N.Star,
}, M.Length, ad.boost_prepare)
if not R then
E()
return
elseif R ~= M.Phase then
M.Phase, M.PhaseAt = R, L
ab.ConvertNow = if R == "Finish" then true else nil
local S = ab.Task1
if S and S.Name == "boost_mode" and R ~= "Boost" and R ~= "Dice" then
ab.Context.Cancelled = true
end
if R == "Boost" then
x(`The field is ready with x{N.Stacks}, the boost starts now`)
end
return
end
if M.Phase == "Dice" or M.Phase == "Boost" then
local S = ah.Next(M.Level, N, P)
if S and (M.Phase == "Boost" or S == "Glitter" or ah.Dice[S]) then
H(M, S, N, L)
end
end
end
local function L()
E"you pressed Stop"
end
local M= {
Convert = "emptying the bag",
Booster = "going to the field booster",
Prepare = "getting the field ready",
Dice = "boosting the field",
Finish = "converting the last bag",
}
local function N()
local O = l
if not O then
return ""
elseif O.Phase == "Boost" then
local P = math.max(O.Length - (os.clock() - O.PhaseAt), 0)
return `{A(P)} left`
end
return M[O.Phase]
end
local function O(P)
local Q = F(P)
if Q then
return Q
end
local R = p()
local S = {}
for T, U in ah.Preview(P, o(), R, q()) do
table.insert(S, `{U.Most} of {U.Have} {U.Item}`)
end
if ad.convert_instant and ad.convert_allowed_instants["Micro Converter"] then
local T = ae.Cache().Eggs[m] or 0
local U = math.min(ad.boost_micros_most, T - ad.convert_micro_keep)
if U > 0 then
table.insert(S, `{U} of {T} {m}`)
end
end
return `{ad.boost_length} minutes in {ad.field}. Uses at most {table.concat(S, ", ")}. Press again to start`
end
local function P(Q)
local R = l
if R then
local S, T = t(v(R))
local U = y(R.Used)
return {
`{R.Level}: {N()}`,
if S > 0 then `Field boost x{S}, {A(T)} left` else "No field boost now",
if U ~= "" then `Used {U}` else "Nothing used yet",
"",
}
end
local S = F(Q)
local T = p()
local U = ah.DrinkOf(Q, T.Blue)
local V = o()
local W, X = {}, {}
for Y, Z in ah.Preview(Q, V, T, q()) do
if ah.Dice[Z.Item] then
X[Z.Item] = Z.Most
elseif Z.Item ~= U then
table.insert(W, `{Z.Most} {Z.Item}`)
end
end
local Y = ah.Levels[Q]
local Z, _ = ah.BoosterOf(ad.field)
local ak = "Field: no dice for this level"
if next(X) then
ak = `Field: {y(X)}, about {math.floor(ah.DiceChance(X) * 100 + 0.5)}% to hit`
elseif #Y.Dice > 0 then
ak = "Field: no dice to use"
end
return {
if (V[U] or 0) > 0 then `Drink: {U}, {V[U]} to use` else S or "",
if #W > 0 then `Also: {table.concat(W, ", ")}` else "Also: nothing",
ak,
if Z and ad.boost_booster then `{Z}: {math.floor(_ * 100 + 0.5)}% for your field` else "",
}
end
return {
Items = k,
Start = G,
Stop = L,
Step = K,
Question = O,
Describe = N,
Lines = P,
Current = function()
return l
end,
FieldOf = v,
}
end a.N=function()local ab=a.cache.N if not ab then ab={c=aa()}a.cache.N=ab end return ab.c end end do local function aa()
local ab = 1.5
local ac = 0.25
local ad = 0.12
local ae = 0.6
local af = 2
local ag = 45
local ah, ai = 9, 12
local aj = 4
local ak= { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Event = 5, Mythic = 6 }
local b= {
Red = { "Precise", "Spicy" },
Blue = { "Buoyant", "Tadpole" },
White = { "Fuzzy", "Vector" },
}
local function c(d, e)
local f = { Red = 0, Blue = 0, White = 0 }
local g, h, i, j, k = 0, math.huge, 0, 0, 0
for l, m in d do
f[m.Color] = (f[m.Color] or 0) + 1
g += m.Level
h = math.min(h, m.Level)
i = math.max(i, m.Level)
j += if m.Gifted then 1 else 0
k += if m.Mutated then 1 else 0
end
local l = #d
local m = if f.Red >= f.Blue then "Red" else "Blue"
local n = if m == "Red" then f.Blue else f.Red
local o = 0
for p, q in d do
o += if table.find(b[m], q.Type) then 1 else 0
end
local p = if l > 0 then f[m] / l else 0
local q = if o >= 2 then ad else ac
local r = "Mixed"
if p >= q and f[m] >= n * ab then
r = m
elseif l > 0 and f.White / l > ae then
r = "White"
end
return {
Bees = l,
Empty = math.max(e - l, 0),
Color = r,
Colors = f,
Average = if l > 0 then g / l else 0,
Lowest = if l > 0 then h else 0,
Highest = i,
Gifted = j,
Mutated = k,
}
end
local function d(e)
if #e <= aj then
return table.concat(e, ", ")
end
return `{table.concat(e, ", ", 1, aj)} and {#e - aj} more`
end
local function e(f, g)
local h= {}
if g.Bees == 0 then
return { "No bees found in your hive" }
end
if g.Empty > 0 then
table.insert(h, `Hatch eggs: {g.Empty} slots are empty`)
end
local i= {}
local j= {}
local k= {}
for l, m in f do
i[m.Type] = true
k[m.Type] = m.Rarity
if m.Gifted then
j[m.Type] = true
end
end
local l = {}
for m, n in b[g.Color] or {} do
if not i[n] then
table.insert(l, `{n} Bee`)
end
end
if #l > 0 then
table.insert(h, `Missing for a {g.Color} hive: {d(l)}`)
end
if g.Color == "Red" and g.Bees >= ag then
for m, n in b.Red do
local o = 0
for p, q in f do
o += if q.Type == n then 1 else 0
end
if o > 0 and o < ah then
table.insert(h, `Red hive guides use {ah} to {ai} {n} Bees, you have {o}`)
end
end
end
local m = {}
for n, o in f do
if o.Level <= g.Average - af then
table.insert(m, o)
end
end
table.sort(m, function(n, o)
if n.Level ~= o.Level then
return n.Level < o.Level
end
return n.Y < o.Y or n.Y == o.Y and n.X < o.X
end)
if #m > 0 then
local n = {}
for o, p in m do
n[o] = `{p.Type} {p.Level} (column {p.X}, row {p.Y})`
end
table.insert(h, `Feed treats to your weakest: {d(n)}`)
end
if g.Color == "Red" or g.Color == "Blue" then
local n = if g.Color == "Red" then "Blue" else "Red"
local o = {}
for p, q in f do
if q.Color == n and q.Rarity ~= "Event" then
table.insert(o, `{q.Type} (column {q.X}, row {q.Y})`)
end
end
if #o > 0 then
table.insert(h, `{n} bees that don't fit a {g.Color} hive: {d(o)}`)
end
end
local n = {}
for o in i do
if not j[o] then
table.insert(n, o)
end
end
table.sort(n, function(o, p)
local q, r = ak[k[o] ] or 0, ak[k[p] ] or 0
if q ~= r then
return q > r
end
return o < p
end)
if #n > 0 then
table.insert(h, `No gifted one yet: {d(n)}`)
end
if g.Mutated == 0 then
table.insert(h, "No mutations yet: Neonberries and Bitterberries can give them")
end
return h
end
local function f(g, h)
if type(g) ~= "table" or type(h) ~= "table" then
return g == h
end
for i, j in g do
if h[i] ~= j then
return false
end
end
for i, j in h do
if g[i] ~= j then
return false
end
end
return true
end
local function g(h, i)
local j = {}
for k, l in h do
if i[k] ~= nil and not f(i[k], l) then
table.insert(j, k)
end
end
table.sort(j)
return j
end
return {
Summarize = c,
Advice = e,
Changes = g,
}
end a.O=function()local ab=a.cache.O if not ab then ab={c=aa()}a.cache.O=ab end return ab.c end end do local function aa()
local ab= {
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
end a.P=function()local ab=a.cache.P if not ab then ab={c=aa()}a.cache.P=ab end return ab.c end end do local function aa()
return {
"Comforting",
"Motivating",
"Satisfying",
"Refreshing",
"Invigorating",
}
end a.Q=function()local ab=a.cache.Q if not ab then ab={c=aa()}a.cache.Q=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.k()
local ae = a.n()
.FieldNames
local af = a.b()
.HttpService
local ag = a.O()
local ah = a.P()
local ai = a.Q()
local aj = "atlas/_hive_setup.json"
local ak = 25
local function b()	local c= {}
local d = ((ac.Cache() )).Honeycomb
for e, f in if type(d) == "table" then d else {} do
local g = tonumber(string.sub(tostring(e), 2))
if not g or type(f) ~= "table" then
continue
end
for h, i in f do
local j = tonumber(string.sub(tostring(h), 2))
if not j or type(i) ~= "table" or not i.Type or i.Type == "Empty" then
continue
end
local k= ac.BeeTypes:Get(i.Type)
local l = if k then k.ColorType else nil
table.insert(c, {
X = g,
Y = j,
Type = i.Type,
Level = i.Lvl or 1,
Gifted = type(i.Traits) == "table" and table.find(i.Traits, "Gifted") ~= nil,
Color = if l == "Red" or l == "Blue" then l else "White",
Rarity = k and k.Rarity or "Common",
Mutated = type(i.Mutas) == "table" and next(i.Mutas) ~= nil,
})
end
end
return c
end
local function c()	local d = b()
local e = ((ac.Cache() )).UnlockedCells
local f = ag.Summarize(d, if type(e) == "number" then e else ak)
return f, ag.Advice(d, f)
end
local function d(e)
local f = ah[e]
local g= table.clone(f.Options)
for h, i in f.Fields do
if ae[i] then
g.field = i
break
end
end
for h, i in f.Masks do
if table.find(ac.Cache().Accessories, i) then
g.convert_default_mask = i
break
end
end
return g
end
local function e()
local f = {}
for g, h in ai do
local i = `planters_nectar_{string.lower(h)}`
table.insert(f, i)
table.insert(f, i .. "_p")
table.insert(f, i .. "_min")
end
return f
end
local function f()
local g, h = pcall(function()
return if isfile(aj) then af:JSONDecode(readfile(aj)) else nil
end)
return if g and type(h) == "table" and next(h) then h else nil
end
local function g(h)
local i = d(h)
local j = ag.Changes(i, ad.Values )
if #j == 0 then
return 0, `Everything is already set for a {h} hive`
end
local k = f() or {}
local l = table.clone(j)
if table.find(j, "planters_nectar_preset") then
table.move(e(), 1, #ai * 3, #l + 1, l)
end
for m, n in l do
if k[n] == nil then
k[n] = ad.Values[n]
end
end
local m, n = pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(aj, af:JSONEncode(k))
end)
if not m then
return 0, `Nothing changed, your settings could not be saved first: {n}`
end
for o, p in j do
ad.Set(p, i[p])
end
return #j, nil
end
local function h()
local i = f()
if not i then
return nil
end
local j = 0
local k = i.planters_nectar_preset
for l, m in i do
if ad.Defaults[l] ~= nil and l ~= "planters_nectar_preset" and ad.Set(l, m) then
j += 1
end
end
if type(k) == "string" and ad.Set("planters_nectar_preset", k, true) then
j += 1
ad.SaveConfig()
end
pcall(writefile, aj, "{}")
return j
end
local function i()
local j, k = pcall(isfile, aj)
return j and k == true
end
return {
List = b,
Resolve = d,
WasApplied = i,
Read = c,
Apply = g,
Undo = h,
}
end a.R=function()local ab=a.cache.R if not ab then ab={c=aa()}a.cache.R=ab end return ab.c end end do local function aa()
local ab = 300
local ac = 20
local ad, ae, af = 0.2, 0.08, 0.25
local ag = 15
local ah, ai = 8, 0.6
local aj, ak = 9, 12
local b = 0.4
local c = 2
local d = 120
local e= {
toys = "toys and boosters",
planters = "planters",
mobs = "mobs",
bosses = "bosses",
vicious = "Vicious Bee",
windy = "Windy Bee",
mondo = "Mondo Chick",
claim_quests = "claiming quests",
quest_items = "quest items",
crafting = "crafting",
sprouts = "sprouts",
puffshrooms = "puffshrooms",
ants = "the Ant Challenge",
stick_bug = "Stick Bug",
rbc = "the Robo Bear Challenge",
}
local f = 0.4
local function g()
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
Stars = 0,
StarSum = 0,
Heat = 0,
Deaths = 0,
Honey = 0,
}
end
local function h(i)
local j = 0
for k, l in i.Errands do
j += l
end
return j
end
local function i(j)
return j.Farm + j.Convert + j.Way + h(j)
end
local function j(k)
return `{math.floor(k * 100 + 0.5)}%`
end
local function k(l, m)
local n = i(l)
if n < ab then
return nil
end
local o= {}
local function p(q, r)
table.insert(o, { Share = q, Text = r })
end
local q = math.max(l.Farm, 1)
local r = l.Frames / n
if l.Frames > 0 and r < ac then
p(
0.3 * (1 - r / ac) + 0.1,
`Your device runs at {math.floor(r + 0.5)} FPS, targets are missed because of that. Lower the graphics of Roblox, or choose something under Settings > Anti Lag yourself`
)
end
local s = math.max(l.Trips, 1)
local t = (l.Convert + l.Way) / n
if t >= ad and l.Trips > 0 then
local u = math.floor((l.Convert + l.Way) / s + 0.5)
local v = `{j(t)} of the time goes to converting, {u} seconds for every bag`
if not m.Micro and m.Micros > 0 then
v ..= `. You have {m.Micros} Micro-Converters: turn on Instant Convert with Micro Converter`
elseif not m.Cannon and m.CannonField then
v ..= `. Use Red Cannon makes the way to {m.Field} shorter`
else
v ..= ". A bigger bag or Micro-Converters help"
end
p(t, v)
end
local u = l.Full / q
if u >= ae then
p(
u,
`The bag was full for {j(u)} of the farming`
.. (
if not m.Micro
then ". It waits for the end of a star or boost. Instant Convert with Micro Converter empties it at once"
elseif
m.AfterBoost
then ". Convert After Field Boost makes it wait, turn it off if you rarely boost"
else ". Convert Honey At can be lower"
)
)
end
if m.Precise and l.Targets >= ag then
local v, w = l.PrecisionSum / q, l.Hit / l.Targets
if v < ah then
local x = string.format("Precision was x%.1f on average", v)
if w < ai then
x ..= `, only {j(w)} of the targets were hit. More speed (Haste, Oil) or a faster connection helps`
elseif m.PreciseBees < aj then
x ..= `. You have {m.PreciseBees} Precise Bees, red hives use {aj} to {ak}`
else
x ..= ", although the targets were hit. It grows while you stay in the field"
end
p(0.2 * (1 - v / 10), x)
end
elseif not m.Precise and m.PreciseBees >= 2 then
p(0.2, `Farm Precise is off, but you have {m.PreciseBees} Precise Bees`)
end
if m.Color == "Red" then
local v = l.Heat / q
if v < b and not m.Flames then
p(0.2 * (1 - v), `Flame Heat was on for {j(v)} of the farming. Farm Fires is off`)
end
if m.Scorching then
local w = l.Stars / n * 600
if w < c then
p(
0.15 * (1 - w / 5),
`{l.Stars} Scorching Stars in {math.floor(n / 60)} minutes. 30 Boost tokens start one`
.. (
if m.RedBoostFirst
then ", so more bees with Red Boost help"
else ": put Red Boost in Priority Tokens"
)
)
elseif l.Stars > 0 and l.StarSum / l.Stars < d and not (m.Flames and m.XFlame) then
p(
0.12,
`Scorching Stars ended at {math.floor(l.StarSum / l.Stars)} of 250. They grow near flames: turn on Farm Fires and Auto Line Up X-Flame`
)
end
end
end
local v, w = h(l), l.Own / n
if w < f then
p(
1 - w,
`Only {j(w)} of the time was spent in {m.Field}, where a hive earns most. Quests and errands take the rest: `
.. (
if m.Stay
then "Farming > Stay In The Field can be longer, or turn off quests for other fields"
else "Farming > Stay In The Field is off, 15 minutes there keep you in the field"
)
)
elseif v / n >= af then
local x= {}
for y, A in l.Errands do
table.insert(x, { Name = e[y] or y, Seconds = A })
end
table.sort(x, function(y, A)
return if y.Seconds ~= A.Seconds then y.Seconds > A.Seconds else y.Name < A.Name
end)
local y = {}
for A = 1, math.min(#x, 2) do
y[A] = `{x[A].Name} {j(x[A].Seconds / n)}`
end
p(v / n, `{j(v / n)} of the time went to other things: {table.concat(y, ", ")}`)
end
if l.Deaths >= 2 then
p(
math.min(l.Deaths * 20 / n, 0.5),
`Died {l.Deaths} times` .. (if m.AvoidMobs then "" else ". Auto Avoid Mobs is off")
)
end
table.sort(o, function(x, y)
return if x.Share ~= y.Share then x.Share > y.Share else x.Text < y.Text
end)
return o
end
local function l(m, n)
local o = math.max(i(m), 1)
local p = math.max(m.Farm, 1)
local q = {
`{math.floor(o / 60)} minutes, {n(m.Honey / o * 3600)} honey per hour`,
`{j(m.Farm / o)} field, {j(m.Convert / o)} converting, {j(m.Way / o)} way, {j(
h(m) / o
)} other, {j(m.Own / o)} in the own field`,
`{math.floor(m.Frames / o + 0.5)} FPS, {m.Trips} bags at the hive, bag full {j(m.Full / p)}`,
string.format("Precision x%.1f, %d of %d targets hit", m.PrecisionSum / p, m.Hit, m.Targets),
`{m.Stars} stars, {if m.Stars > 0 then math.floor(m.StarSum / m.Stars) else 0} of 250 on average, Flame Heat {j(
m.Heat / p
)}`,
}
if m.Deaths > 0 then
table.insert(q, `{m.Deaths} deaths`)
end
return q
end
return { New = g, Total = i, Advice = k, Numbers = l, LeastSeconds = ab }
end a.S=function()local ab=a.cache.S if not ab then ab={c=aa()}a.cache.S=ab end return ab.c end end do local function aa()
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
end a.T=function()local ab=a.cache.T if not ab then ab={c=aa()}a.cache.T=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = ac.State
local ae = a.m()
local af = a.R()
local ag = a.S()
local ah = a.M()
.FormatNum
local ai = a.h()
local aj = a.T()
local ak = a.b()
local b = "Micro-Converter"
local c= {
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
local d= {}
for e, f in aj do
for g, h in f do
d[h] = true
end
end
local e = ag.New()
local f = ak.LocalPlayer.CoreStats.Honey.Value
local g = 0
local h = 0.25
local i, j, k = 0, 0, os.clock()
ai.Add(
"fps",
ak.RunService.Heartbeat:Connect(function(l)
g += 1
i += 1
if l > h then
j += 1
end
end)
)
local function l()	local m = os.clock() - k
local n, o = if m > 0 then i / m else 0, j
i, j, k = 0, 0, os.clock()
return n, o
end
local function m()
e = ag.New()
f = ak.LocalPlayer.CoreStats.Honey.Value
g = 0
end
local function n(o, p)
local q = ab.Task1
if p == "Way" and q and not c[q.Name] then
e.Errands[q.Name] = (e.Errands[q.Name] or 0) + o
elseif p == "Farm" then
e.Farm += o
elseif p == "Convert" then
e.Convert += o
else
e.Way += o
end
if ab.FieldName == ad.field and p ~= "Way" then
e.Own += o
end
e.Frames += g
g = 0
e.Honey = math.max(ak.LocalPlayer.CoreStats.Honey.Value - f, 0)
if p == "Farm" then
local r = ak.LocalPlayer.CoreStats
if r.Pollen.Value >= r.Capacity.Value * 0.995 then
e.Full += o
end
if ae.GetBuffInfo"Flame Heat"then
e.Heat += o
end
local s, t =ae.GetBuffInfo"Precision"
e.PrecisionSum += (t or 0) * o
end
end
local function o()
g = 0
end
local function p(q)
e.Stars += 1
e.StarSum += q
end
local function q(r)
e.Targets += 1
e.Hit += if r then 1 else 0
end
local function r()
e.Trips += 1
end
local function s()
e.Deaths += 1
end
local function t()local
u, v =pcall(af.Read)
local w = if type(v) == "table" then v.Color else "Mixed"
local x = 0
for y, A in af.List() do
x += if A.Type == "Precise" then 1 else 0
end
local y = if type(ad.field) == "string" then ad.field else "your field"
local A= ad.priority_tokens
return {
Color = w,
Field = y,
Precise = ad.precise,
PreciseBees = x,
Flames = ad.flames,
XFlame = ad.xflame,
Scorching = ad.scorching,
RedBoostFirst = type(A) == "table" and A["Red Boost"] == true,
Cannon = ad.cannon,
CannonField = d[y] == true,
Micro = ad.convert_instant and ad.convert_allowed_instants["Micro Converter"] == true,
Micros = math.max((ae.Cache().Eggs[b] or 0) - ad.convert_micro_keep, 0),
AvoidMobs = ad.avoid_mobs,
AfterBoost = ad.convert_after_boost,
Stay = ad.errands_stay > 0,
}
end
local function u()
local v = ag.Numbers(e, ah)
local w = ag.Advice(e, t())
if not w then
return v, nil
end
local x = {}
for y, A in w do
x[y] = A.Text
end
return v, x
end
local function v()
local w, x = u()
local y = table.clone(w)
for A, B in x or {} do
table.insert(y, `{A}. {B}`)
end
return table.concat(y, "\n")
end
local function w()
return math.max(ag.LeastSeconds - ag.Total(e), 0)
end
return {
Smoothness = l,
Add = n,
Skip = o,
Star = p,
Target = q,
Trip = r,
Died = s,
Reset = m,
Read = u,
Text = v,
Wait = w,
}
end a.U=function()local ab=a.cache.U if not ab then ab={c=aa()}a.cache.U=ab end return ab.c end end do local function aa()
local ab = a.k()
local ac = ab.OnChange
local ad = a.i()
local ae = a.N()
local af = a.U()
ac("discord_copy", function()
local ag = ad.Notify
ag("Discord", "Copied the invite! (discord.gg/KevBAZ3SE9)")
setclipboard"discord.gg/KevBAZ3SE9"
end)
ac("boost_start", function()
local ag = ad.Notify
local ah, ai = ae.Start(ab.State.boost_level)
ag(if ah then "Boost" else "Boost not started", ai, {
Type = if ah then "success" else "warning",
Duration = 8,
})
end)
ac("boost_stop", ae.Stop)
ac("check_read", function()
local ag = ad.Notify
local ah, ai = af.Read()
local aj = table.clone(ah)
if not ai then
table.insert(aj, `Farm {math.ceil(af.Wait() / 60)} minutes more for advice`)
elseif #ai == 0 then
table.insert(aj, "Nothing stands out, it goes well")
end
for ak, b in ai or {} do
table.insert(aj, `{ak}. {b}`)
end
ag("Farming Check", table.concat(aj, "\n"), { Type = "info", Persistent = true })
end)
ac("check_copy", function()
local ag = ad.Notify
local ah = pcall(setclipboard, af.Text())
ag("Farming Check", if ah then "Copied" else "Your executor can't copy", {
Type = if ah then "success" else "warning",
})
end)
ac("check_reset", function()
af.Reset()
local ag = ad.Notify
ag("Farming Check", "Measuring from now on", { Type = "info" })
end)
return nil
end a.V=function()local ab=a.cache.V if not ab then ab={c=aa()}a.cache.V=ab end return ab.c end end do local function aa()
local ab = a.k()
local ac = a.i()
local ad = a.f()
local ae = a.R()
local af = "Sunflower Field"
local function ag()
if ae.WasApplied() then
return "", true
end
local ah, ai = pcall(ae.Read)
if not ah then
ad.Record("read hive", tostring(ai))
return ". Your hive could not be read, see Settings > Copy Report For Help", false
elseif ai.Color == "Mixed" then
local aj = ai.Colors
return `. Your hive has {aj.Red} red, {aj.Blue} blue and {aj.White} other bees, `
.. "so pick a setup yourself on the Hive tab",
true
end
local aj = ae.Apply(ai.Color)
if aj == 0 then
return "", true
end
return `. Set {aj} options for your {ai.Color} hive, Hive > Undo Setup puts yours back`, true
end
ab.OnChange("quick_start", function()
local ah = ac.Notify
local ai, aj = ag()
if type(ab.Values.field) ~= "string" then
ab.Set("field", af)
end
ab.Set("convert_honey", true)
ab.Set("autofarm", true)
ah("Started", `Farming {ab.Values.field}{ai}`, {
Type = if aj then "success" else "warning",
Duration = if ai == "" then 4 else 10,
})
end)
ab.OnChange("quick_stop", function()
ab.Set("autofarm", false)
ac.Context.Cancelled = true
ac.Humanoid:Move(Vector3.zero, false)
local ah = ac.Notify
ah("Stopped", "Nothing is done until you press Start Farming", { Type = "info" })
end)
return true
end a.W=function()local ab=a.cache.W if not ab then ab={c=aa()}a.cache.W=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.f()
local ad= {}
local function ae(af)
local ag = ad[af]
if ag then
pcall(task.cancel, ag)
ad[af] = nil
end
end
local function af(ag, ah)
ae(ag)
local ai = coroutine.create(function()
local ai = getthreadidentity()
local aj, ak = xpcall(function()
ah()
return nil
end, function(aj)
return debug.traceback(tostring(aj), 2)
end)
setthreadidentity(ai)
if ad[ag] == coroutine.running() then
ad[ag] = nil
end
if not aj then
ac.Record(`background {ag}`, tostring(ak))
local b = ab.Notify
b(`Task Failed`, `{ag}: {ak}`, { Type = "error", Persistent = true })
end
end)
ad[ag] = ai
task.spawn(ai)
end
local function ag(ah)
return ad[ah]
end
local function ah()
for ai in ad do
ae(ai)
end
end
return {
Add = af,
Get = ag,
Cancel = ae,
CancelAll = ah,
}
end a.X=function()local ab=a.cache.X if not ab then ab={c=aa()}a.cache.X=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.b()
local ae = ad.UserInputService
local af = ad.RunService.Heartbeat
local ag = ad.RunService.PreRender
local function ah(ai, aj)
if aj.Jump then
return true
end
local ak = aj:GetState()
return ak == Enum.HumanoidStateType.Freefall
or ak == Enum.HumanoidStateType.Landed
or ai:FindFirstChild"Glider"~= nil
end
local function ai(aj, ak)
local b, c = ak.X - aj.X, ak.Z - aj.Z
return b * b + c * c
end
local function aj(ak)
return ak.Health == 0 or ac.Cancelled == true
end
local function ak()
local b= {}
for c, d in getconnections(ae.JumpRequest) do
table.insert(b, d)
d:Disable()
end
ab.Humanoid.Jump = true
for c, d in b do d:Enable() end
end
local function b(c, d)
local e = os.clock() + 4
while not aj(d) and os.clock() < e do
if not ah(c, d) then
return true
end
af:Wait()
end
return false
end
local function c(d, e, f, g)
local h, i = f.X, f.Z
while not aj(d) do
local j = e.Position
local k, l = h - j.X, i - j.Z
if k * k + l * l < 16 or g <= 0 then
return true
end
d:Move(Vector3.new(k, 0, l).Unit, false)
g -= ag:Wait()
end
return false
end
local d = 6
local function e(
f,
g,
h,
i,
j,
k,
l,
m
)
local n = i * i
local o = not l and not m
local p, q, r = h.X, h.Y, h.Z
local s, t, u = 0, 0, 0
local v = g.Position
local w = v
while not aj(f) and not (m and ac.Cancelled2) do
local x, y = p - w.X, r - w.Z
local A = if j then q - w.Y else 0
local B = x * x + y * y
if B + A * A < n then
return true
end
if k and l and l > w.Y + 2 then
if B > ai(w, k) then
return true
end
end
if (o and s >= 6) or (t > 0.1 and u >= d) or B == 0 then
break
end
f:Move(Vector3.new(x, 0, y).Unit, false)
local C = ag:Wait()
s += C
w = g.Position
if s > 0.2 and (w - v).Magnitude < 0.1 then
t += C
u += 1
if not o and t > 0.1 and u >= d then
break
end
else
v = w
t, u = 0, 0
end
end
return false
end
local function f(
g,
h,
i,
j,
k,
l
)
local m = e(g, h, i, l or 4, false, j, k)
local n = 0
for o = 1, 12 do
local p = h.Position.Y
if m or n >= 3 or aj(g) or i.Y < p + 3 then
break
end
ak()
m = e(g, h, i, 4, false, j, k)
n = if h.Position.Y > p + 1 then 0 else n + 1
end
return m
end
return {
InAir = ah,
HorizontalDistanceSquared = ai,
Stopped = aj,
Jump = ak,
WaitUntilLanded = b,
MoveTowardFor = c,
WalkTo = e,
WalkRoute = f,
}
end a.Y=function()local ab=a.cache.Y if not ab then ab={c=aa()}a.cache.Y=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.Y().Stopped
local ad = a.b()
local ae = ad.UserInputService
local af = ad.RunService.Heartbeat
local ag = ad.LocalPlayer
local function ah()
return ae.MouseBehavior == Enum.MouseBehavior.LockCenter
end
local function ai()
local aj = ag.PlayerGui.ShiftLockButton.MouseLockLabel
if aj.Visible then
return aj
else
local ak = ag.PlayerGui:FindFirstChild"ControlGui"
local b = ak and ak:FindFirstChild"BottomLeftControl"
local c = b and b:FindFirstChild"MouseLockLabel"
if c and c:IsA"ImageButton"then
return c
end
end
return nil
end
local function aj(ak)
if ak == ah() then
return true
end
local b = ab.Humanoid
local c = ai()
if not c then
UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
local d = os.clock() + 1
while not c and os.clock() < d and af:Wait() do
if ac(b) then
return false
end
c = ai()
end
end
if c then
firesignal(c.MouseButton1Click)
return true
end
return false
end
return {
ShiftLock = aj,
}
end a.Z=function()local ab=a.cache.Z if not ab then ab={c=aa()}a.cache.Z=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k()
.State
local ae = a.X()
local af = a.b()
local ag = af.RunService
local ah = af.UserInputService
local ai = a.Z().ShiftLock
local aj = a.m()
.GetBuffInfo
local ak = a.G()
local b = a.E().Items
local c = b.Bubble
local d = b.Balloon
local e = b.Bloom
local f = b.Flame
local g= {
North = Vector3.new(0, 0, -1),
West = Vector3.new(-1, 0, 0),
South = Vector3.new(0, 0, 1),
East = Vector3.new(1, 0, 0),
}
local function h()
local i = false
local j = 0
while ag.Heartbeat:Wait() do
if ac.Status == "farm" then
local k = ah.MouseBehavior == Enum.MouseBehavior.LockCenter
if i and not k then
j = os.clock() + 2
end
i = k
local l = ac.FieldName
local m = ac.FieldPosition
if not l or not m then
continue
end
local n = ac.Root
local o = n.Position
local p, q
local r = ad.face_bubbles
local s = ad.face_gbubbles
if r or s then
for t, u in c do
if not r and not u.Gold then
continue
end
local v = u.Position
if ak(v, u, c, t) ~= l then
continue
end
local w = v.X - o.X
local x = v.Z - o.Z
local y = w * w + x * x
if y > 36 and (not q or y > q) then
p = v
q = y
end
end
end
local t = ad.face_balloons
local u = ad.face_gballoons
if (t or u) and aj"Tidal Surge"then
for v, w in d do
if not t and w.Body.BrickColor.Name ~= "Gold" then
continue
end
local x = w.Body.Position
if ak(x, w, d, v) ~= l then
continue
end
local y = x.X - o.X
local A = x.Z - o.Z
local B = y * y + A * A
if B > 25 and (not q or B > q) then
p = x
q = B
end
end
end
if ad.face_blooms then
for v, w in e do
local x = w.Position
if ak(x, w, e, v) ~= l then
continue
end
local y = x.X - o.X
local A = x.Z - o.Z
local B = y * y + A * A
if B > 36 and (not q or B > q) then
p = x
q = B
end
end
end
if ad.face_fires then
if ad.face_refresh then
local v = false
local w
for x, y in f do
if not y.Active or y.Dark or ak(x, y, f, x) ~= l then
continue
end
local A = y.End - os.clock()
local B = x.X - o.X
local C = x.Z - o.Z
local D = B * B + C * C
if A > 3 and D < 900 then
v = true
end
if D > 25 then
if
A < 3
and D < 900								and (not q or not w or D < q)
then
w = true
p = x
q = D
elseif not q or not w and D < q then
w = nil
p = x
q = D
end
end
end
if p and w then
ac.StopDig = nil
else
ac.StopDig = v
end
else
for v, w in f do
if not w.Active or w.Dark or ak(v, w, f, v) ~= l then
continue
end
local x = v.X - o.X
local y = v.Z - o.Z
local A = x * x + y * y
if A > 25 and (not q or A > q) then
p = v
q = A
end
end
end
end
if not p and ad.face_center then
local v = m.X - o.X
local w = m.Z - o.Z
local x = v * v + w * w
if x > 36 then
p = m
end
end
if ad.face_method == "BodyGyro" then
local v = ac.Gyro
if not v or not v.Parent then
v = Instance.new"BodyGyro"					ac.Gyro = v
v.D = 0
v.P = 5000
v.Parent = n
end
if p or ad.face_direction then
local w = if p
then p
else o + (g[ad.face_direction_dir] or g.North)
ac.Humanoid.AutoRotate = false
v.MaxTorque = Vector3.new(0, math.huge, 0)
v.CFrame = CFrame.new(o, w)
else
ac.Humanoid.AutoRotate = true
v.MaxTorque = Vector3.new(0, 0, 0)
end
elseif (p or ad.face_direction) and os.clock() >= j then
local v = if p
then Vector3.new(p.X - o.X, 0, p.Z - o.Z).Unit
else g[ad.face_direction_dir] or g.North
local w = n.Position
local x = w - v * 12 + Vector3.new(0, 8, 0)
ai(true)
local y = workspace.CurrentCamera
y.CFrame = CFrame.lookAt(x, w)
end
else
i = false
ac.StopDig = nil
local k = ac.Gyro
if k then
ac.Humanoid.AutoRotate = true
k:Destroy()
ac.Gyro = nil
else
ai(false)
end
end
end
end
return function(i)
if i and not ae.Get"face"then
ae.Add("face", h)
elseif
not i
and not ad.face_balloons
and not ad.face_gballoons
and not ad.face_bubbles
and not ad.face_gbubbles
and not ad.face_blooms
and not ad.face_center
and not ad.face_direction
and not ad.face_fires
then
ae.Cancel"face"
ai(false)
ac.StopDig = false
local j = ac.Gyro
if j then
ac.Humanoid.AutoRotate = true
j:Destroy()
ac.Gyro = nil
end
end
end
end a._=function()local ab=a.cache._ if not ab then ab={c=aa()}a.cache._=ab end return ab.c end end do local function aa()
local ab = a.E().Items
local ac = a.h()
local ad = a.b()
.LocalPlayer.PlayerGui.ScreenGui.Alerts
local ae = a.n()
.FieldNames
local af = 0
local function ag(ah)	if not string.find(ah, "Science Bear", 1, true) then
return false
end
return string.find(ah, "I've managed to corrupt", 1, true) ~= nil
or string.find(ah, "It seems I was able to corrupt", 1, true) ~= nil
or string.find(ah, "Ah ha! My device is glitching out", 1, true) ~= nil
end
local function ah(ai)
if not ai:IsA"TextLabel"then
return
end
task.defer(function()
if not ai.Parent or not ac.Get"alerts"then
return
end
local aj = ai.Text
if not ag(aj) then return end
local ak		for b in ae do
if string.find(aj, b, 1, true) then
ak = b
break
end
end
if ak then
ab.CorruptedField = ak
local b = os.clock() + 240
af = b
task.delay(240, function()
if af == b and ab.CorruptedField == ak then
ab.CorruptedField = nil
end
end)
end
end)
end
return function(ai)
if ai and not ac.Get"alerts"then
ac.Add("alerts", ad.ChildAdded:Connect(ah))
elseif not ai then
ac.Disconnect"alerts"
af = 0
ab.CorruptedField = nil
end
end
end a.aa=function()local ab=a.cache.aa if not ab then ab={c=aa()}a.cache.aa=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.h()
local ae = a.b()
.LocalPlayer.Name
local af = a.E().Items
local ag = af.Balloon
local function ah(ai)
local aj = ai:WaitForChild("PlayerName", 2)
if not aj or not aj:IsA"StringValue"or aj.Value ~= ae or not ab.Active then return end
local ak = ai:WaitForChild("BalloonBody", 2)
if not ak or not ak:IsA"Part"or not ab.Active then return end
ag[ai] = {
Body = ak,
}
end
local function ai(aj)
ag[aj] = nil
end
return function()
local aj = ac.balloons
or ac.face_balloons
or ac.face_gballoons
or ac.hide_balloons
if aj and not ad.Get"balloons1"then
local ak = workspace.Balloons:FindFirstChild"FieldBalloons"
if ak then
ad.Add("balloons1", ak.ChildAdded:Connect(ah))
ad.Add("balloons2", ak.ChildRemoved:Connect(ai))
for b, c in ak:GetChildren() do
task.spawn(ah, c)
end
end
elseif not aj then
ad.Disconnect"balloons1"		ad.Disconnect"balloons2"
table.clear(ag)
end
end
end a.ab=function()local ab=a.cache.ab if not ab then ab={c=aa()}a.cache.ab=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.h()
local ad = a.i()
local ae = a.k()
.State
local af = a.E().Items
local ag = af.Cloud
local function ah(ai)
local aj = ai:WaitForChild("Plane", 2)
if not aj or not aj:IsA"Part"or not ad.Active then return end
ag[ai] = {
Plane = aj,
}
ab.EnabledTasks.clouds = true
ab.CancelTask2"clouds"end
local function ai(aj)
ag[aj] = nil
end
return function()
local aj = ae.clouds
if aj and not ac.Get"clouds1"then
local ak = workspace:FindFirstChild"Clouds"
if ak then
ac.Add("clouds1", ak.ChildAdded:Connect(ah))
ac.Add("clouds2", ak.ChildRemoved:Connect(ai))
for b, c in ak:GetChildren() do
task.spawn(ah, c)
end
end
elseif not aj then
ac.Disconnect"clouds1"
ac.Disconnect"clouds2"
table.clear(ag)
ab.EnabledTasks.clouds = nil
end
end
end a.ac=function()local ab=a.cache.ac if not ab then ab={c=aa()}a.cache.ac=ab end return ab.c end end do local function aa()
local ab = a.k()
.State
local ac = a.E().Items
local ad = a.h()
local ae = a.L()
local af = ac.Leaves
local ag = ac.Sparkles
local ah = ac.AntFire
local function ai(aj)
local ak = aj.Name
local b = aj.Parent
if not b then
return
end
if ak == "FireParticles" then
ah[b] = true
elseif b:IsA"BasePart"then
if ak == "LeafBurst" then
af[b] = {}
if ab.leaves then
ae.EnabledTasks.leaves = true
ae.CancelTask2"leaves"			end
elseif ak == "Sparkles" then
ag[b] = {}
end
end
end
local function aj(ak)
local b = ak.Name
local c = ak.Parent
if not c then
return
end
if b == "FireParticles" then
ah[c] = nil
elseif c:IsA"BasePart"then
if b == "LeafBurst" then
af[c] = nil
elseif b == "Sparkles" then
ag[c] = nil
end
end
end
return function()
if not ab.leaves then
table.clear(af)
table.clear(ag)
ae.EnabledTasks.leaves = nil
end
if not ab.ant and not ab.quest_ants then
table.clear(ah)
end
local ak = ab.leaves or ab.ant or ab.quest_ants
if ak and not ad.Get"flowers1"then
local b = workspace:FindFirstChild"Flowers"
if b then
ad.Add("flowers1", b.DescendantAdded:Connect(ai))
ad.Add("flowers2", b.DescendantRemoving:Connect(aj))
for c, d in b:GetDescendants() do
ai(d)
end
end
elseif not ak then
ad.Disconnect"flowers1"
ad.Disconnect"flowers2"
end
end
end a.ad=function()local ab=a.cache.ad if not ab then ab={c=aa()}a.cache.ad=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
.Events
local ad = a.h()
local ae = a.k()
.State
local af = a.E().Items
local ag = a.L()
local ah = ag.CancelTask2
local function ai()
if ae.xflame then
ah"xflamelineup"	end
end
local function aj(ak)
for b, c in ak do
if b == "X-Flame" then
local d = c.Action
if d == "Use" then
af.XFlame = nil
af.XFlameActive = os.clock() + 12
ah"xflame"			elseif d == "Update" then
af.XFlame = c.Values[1]
ai()
elseif d == "Remove" then
af.XFlame = nil
end
elseif b == "Scorching Star" then
local d = c.Action
if d == "Update" then
af.Scorching = c.Values[1]
ai()
elseif d == "Remove" or d == "Use" then
af.Scorching = nil
end
end
end
end
return function()
local ak = ae.scorching or ae.xflame
ag.EnabledTasks.xflame = ae.scorching or nil
ag.EnabledTasks.xflamelineup = ae.xflame or nil
if ak and not ad.Get"passives"then
local b = ac.PlayerAbilityEvent.OnClientEvent
ad.Add("passives", b:Connect(aj))
elseif not ak then
af.XFlame = nil
af.XFlameActive = nil
af.Scorching = nil
ad.Disconnect"passives"
end
end
end a.ae=function()local ab=a.cache.ae if not ab then ab={c=aa()}a.cache.ae=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.k()
.State
local ae = a.h()
local af = a.n()
.Find
local ag = a.L()
local ah = ag.EnabledTasks
local ai = a.E().Items
local aj = ai.Sprout
local ak = {
["Sage green"] = 1,
["Light grey metallic"] = 2,
["Medium blue"] = 3,
Alder = 4,
}
local b= {
"Basic",
"Rare",
"Moon",
"Gummy",
"Epic+",
}
local function c(d)
if d.Name ~= "Sprout" or not d:IsA"MeshPart"then
return
end
local e = d.Position
local f = af(e)
if not f then
return
end
ah.sprouts = true
local g = ak[d.BrickColor.Name] or 5
aj[d] = {
Rarity = g,
RarityName = b[g],
Pos = e,
Field = f,
}
local h = ab.Task1
if ai.SproutLooting or not h then
return
end
local i = ai.SproutCurrentRarity
local j = ag.Priorities.sprouts
if
(h.Name ~= "sprouts" or not i) and j and j < h.Priority
or h.Name == "sprouts" and i and g > i
then
ai.SproutCurrentRarity = nil
ac.Cancelled = true
end
end
local function d(e)
if e.Name == "Sprout" then
aj[e] = nil
end
end
return function()
local e = ad.sprouts_enabled or ad.sprouts_plant
if e and not ae.Get"sprouts1"then
local f = workspace:FindFirstChild"Sprouts"
if f then
ae.Add("sprouts1", f.ChildAdded:Connect(c))
ae.Add("sprouts2", f.ChildRemoved:Connect(d))
for g, h in f:GetChildren() do
c(h)
end
end
elseif not e then
table.clear(aj)
ah.sprouts = nil
ae.Disconnect"sprouts1"
ae.Disconnect"sprouts2"
end
ai.SproutCurrentRarity = nil
ai.SproutLooting = nil
if ad.sprouts_plant then
ah.sprouts = true
end
local f = ab.Task1
ag.Cancel("sprouts", ah.sprouts, f, "Cancelled")
if not e and f and f.Name == "sprouts" then
ac.Cancelled = true
end
end
end a.af=function()local ab=a.cache.af if not ab then ab={c=aa()}a.cache.af=ab end return ab.c end end do local function aa()
return function(ab)
local ac = (_G ).atlas_replaced
if not ac then
for ad, ae in getconnections(ab) do
local af, ag = pcall(function()
return ae.Function
end)
if af and type(ag) == "function" then
return ag
end
end
end
local ad
ad = function(...)
local ae = if ac then ac[ad] else nil
if ae then
return ae(...)
end
return nil
end
ab:Connect(function(...)
ad(...)
end)
return ad
end
end a.ag=function()local ab=a.cache.ag if not ab then ab={c=aa()}a.cache.ag=ab end return ab.c end end do local function aa()
local ab = a.ag()
a.g()
local ad = a.L()
local ae = a.k()
.State
local af = a.E()local ag = af.List
local ah = af.Items.Bloom
local ai = a.m()
.Events
local aj = ab(ai.PoppablePlant_Spawn.OnClientEvent)
local ak = ab(ai.PoppablePlant_Update.OnClientEvent)
local b = ab(ai.PoppablePlant_Remove.OnClientEvent)
local c local d
local e
local function f(g, ...)
local h = ae.blooms or ae.quest_near_blooms
if h or ae.face_blooms then
ah[g.ID] = {
Position = g.Pos,
Petals = g.Petals,
}
if h then
ad.EnabledTasks.blooms = true
ad.CancelTask2"blooms"
end
end
if not ae.hide_blooms then
return c(g, ...)
end
end
local function g(...)
if not ae.hide_blooms then
return d(...)
end
end
local function h(i, ...)
ah[i] = nil
return e(i, ...)
end
return function()
if aj and ak and b then
local i = isfunctionhooked(aj)
if
not ae.blooms
and not ae.quest_near_blooms
and not ae.face_blooms
and not ae.hide_blooms
then
if i then
for j, k in { aj, ak, b } do
restorefunction(k)
ag[k] = nil
end
end
table.clear(ah)
elseif not i then
c = hookfunction(aj, newcclosure(f))
ag[aj] = true
d = hookfunction(ak, newcclosure(g))
ag[ak] = true
e = hookfunction(b, newcclosure(h))
ag[b] = true
end
end
end
end a.ah=function()local ab=a.cache.ah if not ab then ab={c=aa()}a.cache.ah=ab end return ab.c end end do local function aa()
local ab= {
["Brown Bear Morph"] = "rbxassetid://1472425802",
["Panda Bear Morph"] = "rbxassetid://1472580249",
["Polar Bear Morph"] = "rbxassetid://1472532912",
["Mother Bear Morph"] = "rbxassetid://2032949183",
["Black Bear Morph"] = "rbxassetid://1472491940",
["Science Bear Morph"] = "rbxassetid://1489734171",
["Gummy Bear Morph"] = "rbxassetid://1837410537",
}
return ab
end a.ai=function()local ab=a.cache.ai if not ab then ab={c=aa()}a.cache.ai=ab end return ab.c end end do local function aa()
local ab = a.ag()
a.g()
local ad = a.L()
local ae = a.k()
.State
local af = a.ai()
local ag = a.E()local ah = ag.List
local ai = ag.Items
local aj = a.m()
.Events
local ak = ab(aj.DupedTokenCreate.OnClientEvent)
local b = ab(aj.DupedTokenDestroy.OnClientEvent)
local c = ab(aj.DupedTokenCharge.OnClientEvent)
local d = ab(aj.DupedTokenUncharge.OnClientEvent)
local e local f
local g
local h
local i = ai.DupedIdMap
local j = ai.DupedTokens
local k = ai.DupedBear
local l = ai.DupedSmiley
local m = {
Bucket = k,
Task = "dupedbear",
}
local n = {
Bucket = l,
Task = "dupedsmiley",
}
local o = {
Bucket = j,
Task = "dupedtokens",
}
local p= {
["rbxassetid://5877939956"] = n,
}
for q, r in af do
p[r] = m
end
local function q(r)
if ae.duped_tokens or ae.quest_duped_tokens or ae.smiley then
local s = p[r.Icon] or o
local t = s.Bucket
local u = s.Task
local v = r.ID
local w = os.clock()
local x = w + (r.EndTime - workspace.ServerTime.Value)
local y = if s == o then string.match(r.Icon, "%d+") else nil
local A= {
Position = r.Pos,
Icon = r.Icon,
IconId = y,
Start = w,
End = x,
Bucket = t,
}
t[v] = A
i[v] = A
local B = if s == n
then ae.smiley
else ae.duped_tokens or ae.quest_duped_tokens
if B then
ad.EnabledTasks[u] = true
if s ~= o then
task.delay(x - w - 4, function()
ad.CancelTask2(u)
end)
else
ad.CancelTask2(u)
end
end
end
if not ae.hide_duped_tokens then
return e(r)
end
end
local function r(s, t)
local u = i[s]
if u then
i[s] = nil
local v = u.Bucket
v[s] = nil
end
return f(s, t)
end
local function s(t)
local u = i[t]
if u and not u.ChargeStart then
u.ChargeStart = os.clock()
end
if not ae.hide_duped_tokens then
return g(t)
end
end
local function t(u)
local v = i[u]
if v then
v.ChargeStart = nil
end
if not ae.hide_duped_tokens then
return h(u)
end
end
return function()
if ak and b and c and d then
local u = isfunctionhooked(ak)
local v = ae.duped_tokens or ae.quest_duped_tokens
if not v then
ad.EnabledTasks.dupedbear = nil
ad.EnabledTasks.dupedtokens = nil
end
if not ae.smiley then
ad.EnabledTasks.dupedsmiley = nil
end
if not v and not ae.smiley and not ae.hide_duped_tokens then
if u then
for w, x in { ak, b, c, d } do
restorefunction(x)
ah[x] = nil
end
end
table.clear(i)
table.clear(j)
table.clear(k)
table.clear(l)
elseif not u then
e = hookfunction(ak, newcclosure(q))
ah[ak] = true
f = hookfunction(b, newcclosure(r))
ah[b] = true
g = hookfunction(c, newcclosure(s))
ah[c] = true
h = hookfunction(d, newcclosure(t))
ah[d] = true
end
end
end
end a.aj=function()local ab=a.cache.aj if not ab then ab={c=aa()}a.cache.aj=ab end return ab.c end end do local function aa()
local ab = a.ag()
a.g()
local ad = a.i()
local ae = a.k()
.State
local af = a.b()
.LocalPlayer
local ag = a.E()local ah = ag.List
local ai = ag.Items.Mark
local aj = ag.Items.PreciseMark
local ak = "http://www.roblox.com/asset/?id=8173559749"
local b = a.m()
.Events
local c = ab(b.StationEvent.OnClientEvent)
local d
local function e(f, g, ...)	if g == "Spawn" then
if not ae.hide_marks then
d(f, g, ...)
end
local h = f
local i = h.Model
local j = h.Id
if ae.hide_marks then
i:Destroy()
end
if h.Targets then
local k = false
for l, m in h.Targets do
if m == af then
k = true
break
end
end
if not k then
return
end
end
local k = i:WaitForChild("Base", 1)
if not k or not k:IsA"Part"or not ad.Active then
return
end
ai[j] = {
Position = k.Position,
Radius = h.Radius,
Model = i,
}
local l = i:WaitForChild("Sign", 1)
local m = if l then l:WaitForChild("FrontDecal", 1) else nil
if not m or not m:IsA"Decal"or not ad.Active then
return
end
if m.Texture == ak then
aj[j] = true
end
else
if g == "AnimDestroy" then
local h = f
local i = h.Id
ai[i] = nil
aj[i] = nil
end
if g == "AnimDestroy" or not ae.hide_marks then
return d(f, g, ...)
end
end
end
return function()
if c then
if ae.hide_marks then
for f, g in ai do
if g then
local h = g.Model
if h then
h:Destroy()
end
end
end
end
local f = isfunctionhooked(c)
if
not ae.marks
and not ae.hide_marks
and not ae.smiley_marks
and not ae.scorching
and not ae.precise_mark_stand
then
if f then
restorefunction(c)
ah[c] = nil
end
table.clear(ai)
table.clear(aj)
elseif not f then
d = hookfunction(c, newcclosure(e))
ah[c] = true
end
end
end
end a.ak=function()local ab=a.cache.ak if not ab then ab={c=aa()}a.cache.ak=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = ac.OnChange
local ae = ac.State
local af = a.i()
local ag = af.Context
local ah = a.L()
local ai = ah.EnabledTasks
local aj = a._()
local ak = a.aa()
local b = a.ab()
local c = a.ac()
local d = a.ad()
local e = a.ae()
local f = a.af()
local g = a.ah()
local h = a.aj()
local i = a.ak()
do
ad("field", function(j)
local k = af.Task1
if j and k and k.Name == "set_field" then
ag.Cancelled = true
end
end)
do
local function j(k)
b()
aj(k)
end
for k, l in { "face_balloons", "face_gballoons" } do
ad(l, j)
end
for k, l in { "face_bubbles", "face_gbubbles", "face_center", "face_direction", "face_fires" } do
ad(l, aj)
end
ad("face_blooms", function(k)
g()
aj(k)
end)
end
end
do
local j = {
"fuzzbombs",
"combo",
"coconuts",
"showers",
}
for k, l in j do
ad(l, function(m)
if not m then
ai[l] = nil
end
end)
end
local function k()
ai.interrupt = ae.scorching or ae.pop_star or ae.gummy_star or nil
end
local function l()
if not ae.bubbles and not ae.pop_star then
ai.bubbles = nil
end
end
ad("gummy_star", k)
ad("bubbles", l)
ad("pop_star", function()
l()
k()
end)
ad("clouds", c)
ad("leaves", d)
local function m()
ai.overlap = ae.balloons or ae.marks or nil
end
ad("balloons", function()
b()
m()
end)
ad("marks", function()
i()
m()
end)
for n, o in { "hide_marks", "smiley_marks", "precise_mark_stand" } do
ad(o, i)
end
ad("scorching", function()
e()
i()
k()
end)
ad("xflame", e)
for n, o in { "smiley", "duped_tokens", "hide_duped_tokens" } do
ad(o, h)
end
ad("quest_duped_tokens", function()
h()
ak(ae.quest_duped_tokens)
end)
ad("blooms", function(n)
g()
if not n and not ae.quest_near_blooms then
ai.blooms = nil
end
end)
ad("hide_blooms", g)
end
ad("sprouts_enabled", f)
ad("sprouts_plant", f)
return true
end a.al=function()local ab=a.cache.al if not ab then ab={c=aa()}a.cache.al=ab end return ab.c end end do local function aa()
return true
end a.am=function()local ab=a.cache.am if not ab then ab={c=aa()}a.cache.am=ab end return ab.c end end do local function aa()
return true
end a.an=function()local ab=a.cache.an if not ab then ab={c=aa()}a.cache.an=ab end return ab.c end end do local function aa()
local ab = a.k()
.State
local ac = a.E().List
local ad = a.m()
.SetBeequipFile
local ae
local function af(ag, ah)	ae(ag, ah)
local ai = ah:GetQuality()
if ai then
ag.GeneralInfoGuiBox.BoxQuality.TextLabel.Text = string.format("%.2f★", ai * 5)
end
end
return function()
local ag = isfunctionhooked(ad)
if not ab.bq_real_pot then
if ag then
restorefunction(ad)
ac[ad] = nil
end
elseif not ag then
ae = hookfunction(ad, newcclosure(af))
ac[ad] = true
end
end
end a.ao=function()local ab=a.cache.ao if not ab then ab={c=aa()}a.cache.ao=ab end return ab.c end end do local function aa()
local ab = a.b()
.ReplicatedStorage
local ac = a.k()
.State
local ad = a.E().List
local ae = (require(ab.WaxTypes) )local af = (require(ab.BeeStats.BeeStatMods) )local ag = (require(ab.StatModifiers) )
local ah = ((require(ab.Gui.BeequipMenus.BeequipInspector) )).UpdateWaxWindow
local ai = 32
local aj
for ak, b in debug.getupvalues(ah) do
if type(b) == "function" and debug.info(b, "n") == "buildWaxButton" then
aj = b
end
end
local ak
local b
local c
local d
local function e(f)
local g = {}
local h, i, j = f:GenerateModifiers()
for k, l in h or {} do
if l.FromUpgrade then
local m = af.GetType(l.Stat)
g[l.Stat] = {
Amount = l.FromUpgrade,
Describe = function(n)
return (m.Desc{ Stat = l.Stat, Value = if m.Op == "Mul" then n + 1 else n })
end,
}
end
end
for k, l in i or {} do
if l.FromUpgrade then
local function m(n)
local o = { Type = l.Type, Op = l.Op, Params = l.Params, Value = n }
return `[Hive Bonus] {(ag.Description(o))}`
end
g[m(1)] = { Amount = l.FromUpgrade, Describe = m }
end
end
for k, l in j or {} do
if l[2] then
g[`ability {l[1]}`] = {
Amount = 1,
Describe = function()
return `+Ability: {l[1]}`
end,
}
end
end
return g
end
local function f(g, h)
local i = e(g)
local j = {}
local k = {}
for l = 1, ai do
local m = g:Clone()
m:AppendWaxHistory{ h.ID, true, l }
for n, o in e(m) do
local p = i[n]
local q = o.Amount - (if p then p.Amount else 0)
if q < 1e-6 then
continue
end
local r = j[n]
if not r then
r = { Key = n, Count = 0, Min = q, Max = q, Describe = o.Describe }
j[n] = r
table.insert(k, r)
end
r.Count += 1
r.Min = math.min(r.Min, q)
r.Max = math.max(r.Max, q)
end
end
table.sort(k, function(l, m)
if l.Count == m.Count then
return l.Key < m.Key
end
return l.Count > m.Count
end)
local l = { "If it works:" }
for m, n in k do
local o, p = n.Describe(n.Min), n.Describe(n.Max)
local q = if o == p then o else `{o} up to {p}`
table.insert(l, `{math.round(n.Count / ai * 100)}%: {q}`)
end
if #k == 0 then
table.insert(l, "No upgrades")
end
return table.concat(l, "\n")
end
local function g(h)
local i = h:GetWaxTarget()
c = if i then i.Beequip else nil
local j = if c then `{c:GetSeed()} {c:GetWaxUseCount()}` else nil
if j ~= d then
d = j
h.WaxWindowShown = nil
end
return ak(h)
end
local function h(i, j, k, l)
local m = ae.Get((string.gsub(i, "Wax$", "")))
if c and not l and m and m.Upgrades then
local n, o = pcall(f, c, m)
if n then
j = { DisplayName = j.DisplayName, Description = `{j.Description}\n{o}` }
end
end
return b(i, j, k, l)
end
return function()
if not aj then
return
end
local i = isfunctionhooked(ah)
if not ac.bq_wax_predictor then
if i then
for j, k in { ah, aj } do
restorefunction(k)
ad[k] = nil
end
c = nil
d = nil
end
elseif not i then
ak = hookfunction(ah, newcclosure(g))
b = hookfunction(aj, newcclosure(h))
ad[ah] = true
ad[aj] = true
end
end
end a.ap=function()local ab=a.cache.ap if not ab then ab={c=aa()}a.cache.ap=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.k()
.State
a.g()
local af = a.m()
local ag = a.M()
.FormatTime
local ah = a.b()
local ai = ah.ReplicatedStorage:FindFirstChild"WindShrineCooldown"local aj = ah.WaitWhile
local ak
local b
local function c(d)
return (string.gsub(string.lower(d), "%s", ""))
end
local function d()
local e = c(ad.windshrine_item)
for f, g in af.EggTypes do
if
g.DonatableToWindShrine
and (
c(f) == e
or c(g.DisplayName) == e
or c(g.PluralDisplayName) == e
)
then
return f, g.DisplayName
end
end
return nil, nil
end
local function e()
local f = b
local g = if f then af.EggTypes[f.Item] else nil
if f and g then
return f.Item, g.DisplayName, f.Amount
end
local h, i = d()
return h, i, math.floor(ad.windshrine_amount)
end
local function f(g, h)
b = if g and h and h >= 1 then { Item = g, Amount = h } else nil
end
local function g(h)
local i = h.SystemTimes.WindShrine
local j = if ai and ai:IsA"ValueBase"then (ai ).Value else 3600
return if i then math.max(j - (workspace:GetServerTimeNow() - i), 0) else 0
end
local function h(i)
local j = g(i)
if j > 0 then
return j
end
local
k, l, m =e()
local n = k and m >= 1 and (i.Eggs[k] or 0) >= m
return if n then 0 else 30
end
local function i()
local j = ab.Console
local k, l, m = e()
j.Status(nil, "Donating", m, l, "to Wind Shrine")
local n = af.Event.WindShrineDonation(k, m)
af.Event.WindShrineTrigger()
local o = {}
for p, q in if type(n) == "table" then n else { n } do
if type(q) == "string" then
table.insert(o, q)
end
end
if #o > 0 then
local p = table.concat(o, " ")
ak = p
j.Log("Wind Shrine:", p)
end
return aj(function()
return not ac.Cancelled and g(af.Cache()) <= 0
end, 5) and not ac.Cancelled
end
local function j()
local k = af.Cache()
local l, m = d()
local n = ab.Notify
if not l then
n("Wind Shrine", `"{ad.windshrine_item}" can't be donated`, { Type = "error" })
return
end
local o = if k.WindShrine then k.WindShrine.Donations[l] or 0 else 0
local p = g(k)
local q = if p > 0 then `in {ag(p)}` else "ready"
local r = ak or "Nothing yet, donate first"
n("Wind Shrine", `{m} donated: {o}\nNext donation: {q}\nLast reply: {r}`)
end
return {
FindItem = d,
Request = f,
GetCooldown = h,
Donate = i,
CheckFavour = j,
}
end a.aq=function()local ab=a.cache.aq if not ab then ab={c=aa()}a.cache.aq=ab end return ab.c end end do local function aa()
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
for b, c in ag.Cost do
table.insert(ak, `{c.Type or c.Category} {c.Amount or 1}`)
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
for ak, b in ae do
if af[b.Beequip] and not ag[b.Key] and ac(b.Cost, ah, ai, aj) then
return b
end
end
return nil
end
return { Offers = ab, CanPay = ac, Pick = ad }
end a.ar=function()local ab=a.cache.ar if not ab then ab={c=aa()}a.cache.ar=ab end return ab.c end end do local function aa()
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
af[aj] = function(b, ...)
if rawequal(b, ag) then
return ak(ae, ...)
end
return ak(b, ...)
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
end a.as=function()local ab=a.cache.as if not ab then ab={c=aa()}a.cache.as=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.m()
local ad = a.M()
local ae = a.ar()
local af = a.as()
local ag = a.b()
.ReplicatedStorage
local function ah(ai, aj)	return if ai then ai:FindFirstChild(aj) else nil
end
local ai = af(ah(ag:FindFirstChild"ShopTools", "CyclingShopTools"))
local aj = af(ah(ag:FindFirstChild"Beequips", "BeequipTypes"))
local function ak()
local b, c = pcall(function()
return ai.GetCache()
end)
return if b and type(c) == "table" then ae.Offers(c ) else {}
end
local function b()
local c= {}
pcall(function()
for d in aj.GetTypes() do
c[d] = true
end
end)
return c
end
local function c(d)
local e = {}
for f, g in d do
local h = if g.Type then ac.EggTypes[g.Type] else nil
local i = if g.Category == "Honey" then "Honey" else if h then h.DisplayName else g.Type
table.insert(e, `{ad.FormatNum(g.Amount or 1)} {i or "?"}`)
end
return table.concat(e, ", ")
end
local function d()
local e = {}
for f, g in ak() do
e[f] = `{g.Beequip}: {c(g.Cost)}`
end
local f = ab.Notify
f(
"Dapper Bear's Shop",
if #e > 0 then table.concat(e, "\n") else "No beequips for sale, or the game did not send them yet",
{ Type = "info", Duration = 12 }
)
end
return { Offers = ak, Names = b, Show = d }
end a.at=function()local ab=a.cache.at if not ab then ab={c=aa()}a.cache.at=ab end return ab.c end end do local function aa()
local ab = a.k()
.OnChange
local ac = a.ao()
local ad = a.ap()
ab("bq_real_pot", ac)
ab("bq_wax_predictor", ad)
local ae = a.aq()
ab("windshrine_check_favour", ae.CheckFavour)
ab("dapper_show", a.at().Show)
return true
end a.au=function()local ab=a.cache.au if not ab then ab={c=aa()}a.cache.au=ab end return ab.c end end do local function aa()return true
end a.av=function()local ab=a.cache.av if not ab then ab={c=aa()}a.cache.av=ab end return ab.c end end do local function aa()
local ab = {
["discord.com"] = true,
["discordapp.com"] = true,
["canary.discord.com"] = true,
["ptb.discord.com"] = true,
}
local function ac(ad)
if type(ad) ~= "string" then
return false
end
local ae, af = ad:match"^https://([^/]+)(/.*)$"
if not ae or not ab[ae] then
return false
end
return af:match"^/api/webhooks/%d+/[%w_-]+$"~= nil
or af:match"^/api/v%d+/webhooks/%d+/[%w_-]+$"~= nil
end
local function ad(ae, af, ag)
if not ac(af) then
return false, "Enter a valid Discord webhook URL."
end
if type(ae) ~= "function" then
return false, "HTTP requests are unavailable."
end
local ah, ai = pcall(ae, {
Url = af,
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = ag,
})
if not ah or type(ai) ~= "table" then
return false, "Webhook request failed."
end
local aj = ai.StatusCode
local ak
if type(aj) == "number" or type(aj) == "string" then
ak = tonumber(aj)
end
if not ak or ak ~= math.floor(ak) or ak < 100 or ak > 599 then
return false, "Webhook returned an invalid response."
end
if ak >= 200 and ak < 300 then
return true, nil
end
return false, string.format("Discord returned HTTP %d.", ak)
end
return {
ValidateUrl = ac,
Send = ad,
}
end a.aw=function()local ab=a.cache.aw if not ab then ab={c=aa()}a.cache.aw=ab end return ab.c end end do local function aa()
local function ab(ac)
local ad = {
{ name = "Player", value = ac.Player, inline = false },
{ name = "Uptime", value = ac.Uptime, inline = true },
{ name = "Honey", value = ac.Honey or "Unavailable", inline = true },
{ name = "Pollen", value = ac.Pollen or "Unavailable", inline = true },
}
if ac.Capacity then
table.insert(ad, { name = "Capacity", value = ac.Capacity, inline = true })
end
if ac.Field and ac.Field ~= "" then
table.insert(ad, { name = "Field", value = ac.Field, inline = true })
end
for ae, af in ipairs(ac.Extra or {}) do
table.insert(ad, af)
end
return {
username = "Atlas BSS",
avatar_url = ac.Icon,
embeds = {
{
author = { name = "Atlas BSS", icon_url = ac.Icon },
title = if ac.Test then "Webhook Test" else "Status Update",
description = if ac.Test then "This is a test notification." else "Atlas BSS is running.",
color = 0xE5A93B,
fields = ad,
timestamp = ac.Timestamp,
},
},
}
end
local function ac(ad, ae)
if not ad or not ae or #ae <= #ad then
return nil
end
for af, ag in ipairs(ad) do
if ae[af] ~= ag then
return nil
end
end
local af = {}
for ag = #ad + 1, #ae do
local ah = ae[ag]
if type(ah) ~= "string" or #ah > 180 or ah == "" or #af >= 5 then
break
end
table.insert(af, ah)
end
local ag = #ae - #ad - #af
if ag > 0 then
table.insert(af, "+" .. ag .. " more")
end
return table.concat(af, "\n")
end
local function ad(ae, af, ag, ah)
local ai = if ag then string.match(ag, "^%d+$") else nil
return {
username = "Atlas BSS",
content = if ai then `<@{ai}>` else nil,
allowed_mentions = { parse = {}, users = if ai then { ai } else nil },
embeds = {
{
title = "Disconnected",
description = string.sub(af, 1, 1000),
color = 0xD63A3A,
fields = { { name = "Player", value = ae, inline = false } },
timestamp = ah,
},
},
}
end
local function ae(af)
local ag = ""
for ah, ai in af do
if #ag + #ai > 950 then
return `{ag}\n+{#af - ah + 1} more`
end
ag = if ag == "" then ai else `{ag}\n{ai}`
end
return ag
end
local function af(ag)
return {
username = "Atlas BSS",
avatar_url = ag.Icon,
embeds = {
{
author = { name = "Atlas BSS", icon_url = ag.Icon },
title = if ag.Test then "Honey Graph Test" else "Honey Graph",
description = if ag.Minutes > 0
then `Last {ag.Minutes} minutes\n\`\`\`\n{ag.Graph}\n\`\`\``
else "Nothing measured yet, the first bar comes after a minute.",
color = 0xE5A93B,
fields = {
{ name = "Average per hour", value = ag.Hour, inline = true },
{ name = "Best minute", value = ag.Best, inline = true },
},
timestamp = ag.Timestamp,
},
},
}
end
return { Graph = af, Build = ab, Completed = ac, Disconnected = ad, Lines = ae }
end a.ax=function()local ab=a.cache.ax if not ab then ab={c=aa()}a.cache.ax=ab end return ab.c end end do local function aa()
local function ab(ac, ad)
if ac == "rewrite.lua" or ac == "hivehub.lua" then
return `https://raw.githubusercontent.com/Chris12089/atlasbss/main/{ac}`
elseif ad == "dashboard" then
return `https://gumtune.net/{ac}`
elseif ad == "dashboard_api" then
return `https://api.gumtune.net/{ac}`
elseif ad == "dashboard_websocket" then
return `wss://api.gumtune.net/websocket/{ac}`
elseif ad == "websocket" then
return `ws://88.99.190.15:8080/{ac}`
else
return `https://chris12089.github.io/atlas/{ac}`
end
end
local ac = request or http_request
local ad = a.i()
local function ae(af, ag)
if not ad.Active then
return nil, nil
end
local ah, ai = pcall(ac, af)
if not ah or not ai then
local aj = ad.Console
aj.Error(ag, ai)
return nil, nil
end
if not ai.Success or (ai.StatusCode ~= 200 and ai.StatusCode ~= 204) then
local aj = ad.Console
aj.Error(ag, ai.StatusCode)
local ak= if ai.Headers then ai.Headers["Content-Type"] else nil
if not ak or not ak:find("text/html", 1, true) then
warn(ai.Body or ai.StatusMessage)
end
return nil, nil
end
return ai.Body, ai.StatusCode
end
return {
GetUrl = ab,
Req = ae,
}
end a.ay=function()local ab=a.cache.ay if not ab then ab={c=aa()}a.cache.ay=ab end return ab.c end end do local function aa()
local ab= {}
return ab
end a.az=function()local ab=a.cache.az if not ab then ab={c=aa()}a.cache.az=ab end return ab.c end end do local function aa()
local ab= {
Comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
Motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
Satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
Refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
Invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
}
return ab
end a.aA=function()local ab=a.cache.aA if not ab then ab={c=aa()}a.cache.aA=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.aA()
local ae = a.b()
local af = ae.LocalPlayer
local ag = ae.HttpService
local ah = a.m()
local ai = ah.PlanterTypes
local aj = a.n()
local ak = aj.FieldNames
local b = aj.FieldColors
local c= {
LastFields = {},
UsedAt = {},
}
local d= {}
local e = `atlas/_planters_{af.UserId}.json`
if isfile(e) then
local f, g = pcall(function()
return ag:JSONDecode(readfile(e))
end)
if f and type(g) == "table" then
local h = g.Cycle
local i = g.CycleStarted
local j = g.LastFields
if type(h) == "number" and type(i) == "number" then
c.Cycle = h
c.CycleStarted = i
end
local k = g.UsedAt
if type(k) == "table" then
for l, m in k do
if type(l) == "string" and type(m) == "number" then
c.UsedAt[l] = m
end
end
end
if type(j) == "table" then
for l, m in j do
if type(l) == "string" and type(m) == "string" then
c.LastFields[l] = m
end
end
end
end
end
local function f()
local g, h = pcall(function()
writefile(e, ag:JSONEncode(c))
end)
if not g then
local i = ac.Notify
i("Failed to save planters", tostring(h), { Type = "error" })
end
end
local function g(h)
for i, j in ad do
if table.find(j, h) then
return i
end
end
return nil
end
local function h(i)
local j = ah.GetBuffTile(`{i} Nectar`)
if not j then
return 0
end
local k = j.TimerDur - (workspace:GetServerTimeNow() - j.TimerStart)
return math.max(k, 0) / 3600
end
local function i(j, k)
local l = j.GrowthMultipliers
local m = l.Zones[k]
if m then
return m
end
local n = b[k]
local o = if n then l.Colors[n] else nil
return o or 1
end
local function j(k)
local l = ah.Cache().Eggs
local m= {}
for n, o in ai do
if k[o.DisplayName] and (l[`{n}Planter`] or 0) > 0 then
m[n] = o
end
end
for n, o in ah.GetPlanters() do
m[o.Type] = nil
end
return m
end
local function k(l)
if os.clock() < (d[l] or 0) then
return false
end
for m, n in ah.GetPlanters() do
if aj.Find(n.Pos) == l then
return false
end
end
return true
end
local function l(
m,
n,
o
)
local p, q
local r, s = 0, false
for t, u in n do
if not ak[u] or not k(u) then
continue
end
for v, w in m do
local x = i(w, u)
if o then
x *= w.NectarMultipliers[o] or 1
end
if x > r or x == r and w.Reusable and not s then
p = v
q = u
r = x
s = w.Reusable
end
end
end
return p, q
end
local function m(n, o)
return l(j{ [n] = true }, { o })
end
local function n(o, p)
for q, r in ah.GetPlanters() do
if r.Type == o then
return false
end
end
return k(p)
end
return {
IsFree = n,
State = c,
SaveState = f,
GetNectar = g,
GetNectarHours = h,
GrowthMultiplier = i,
RetryAt = d,
GetAvailable = j,
FindBest = l,
FindSpecific = m,
}
end a.aB=function()local ab=a.cache.aB if not ab then ab={c=aa()}a.cache.aB=ab end return ab.c end end do local function aa()
return function(ab, ac, ad)
local ae = ac * ad
return if ab < ae * ae then math.sqrt(ab) / ae else 1
end
end a.aC=function()local ab=a.cache.aC if not ab then ab={c=aa()}a.cache.aC=ab end return ab.c end end do local function aa()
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
end a.aD=function()local ab=a.cache.aD if not ab then ab={c=aa()}a.cache.aD=ab end return ab.c end end do local function aa()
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
end a.aE=function()local ab=a.cache.aE if not ab then ab={c=aa()}a.cache.aE=ab end return ab.c end end do local function aa()a.g()
local ac = a.aE()
return function(
ad,
ae,
af,
ag
)
local ah= {}
local ai= {}
for aj, ak in ae do
local b = ad[aj]
if not b then
continue
end
local c= { Position = b, Left = math.huge }
table.insert(ah, c)
for d, e in ak do
local f = ad[d]
if f and e then
local g = ac(e, (f - b).Magnitude, ag)
table.insert(ai, { Entrance = c, Landing = f, Cost = g })
c.Left = math.min(c.Left, g + (f - af).Magnitude)
end
end
end
for aj = 2, #ah do
local ak = false
for b, c in ai do
for d, e in ah do
local f = c.Cost + (c.Landing - e.Position).Magnitude + e.Left
if f < c.Entrance.Left then
c.Entrance.Left = f
ak = true
end
end
end
if not ak then
break
end
end
local aj= {}
for ak, b in ah do
if b.Left < (b.Position - af).Magnitude then
table.insert(aj, b)
end
end
return function(ak)
local b = (ak - af).Magnitude
for c, d in aj do
local e = (ak - d.Position).Magnitude + d.Left
if e < b then
b = e
end
end
return b
end
end
end a.aF=function()local ab=a.cache.aF if not ab then ab={c=aa()}a.cache.aF=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.aE()
local ae = a.aF()
local function af(ag, ah)
return ag.Priority < ah.Priority or (ag.Priority == ah.Priority and ag.Serial < ah.Serial)
end
local function ag(ah, ai)
local aj = ai.Index
while aj > 1 do
local ak = aj // 2
local b = ah[ak]
if not af(ai, b) then
break
end
ah[aj] = b
b.Index = aj
aj = ak
end
ah[aj] = ai
ai.Index = aj
end
local function ah(ai)
local aj = ai[1]
local ak = table.remove(ai)
local b = #ai
if b > 0 and ak then
local c = 1
while c * 2 <= b do
local d = c * 2
if d < b and af(ai[d + 1], ai[d]) then
d += 1
end
local e = ai[d]
if not af(e, ak) then break end
ai[c] = e
e.Index = c
c = d
end
ai[c] = ak
ak.Index = c
end
return aj
end
local function ai(
aj,
ak,
b,
c,
d,
e
)
local f= {}
local g = c
local h = aj[g]
while h do
local i = h.Parent
if not i then break end
local j = {
Position = ak[g],
Label = h.Label,
Id = g,
}
g = i
h = aj[g]
f[#f + 1] = j
end
local i = #f
for j = 1, i // 2 do
local k = i - j + 1
f[j], f[k] = f[k], f[j]
end
local j = {
Position = d,
Label = "",
Id = c,
}
f[i + 1] = j
local k = f[1]
if k and (k.Label ~= "" or (e and e(k.Position))) then
local l = {
Position = ak[b],
Label = "",
Id = b,
}
table.insert(f, 1, l)
end
return f
end
return function(
aj,
ak,
b,
c,
d,
e,
f,
g,
h
)
local i = if g then g.Edges else nil
local j = if g then g.Nodes else nil
if j and (j[b] or j[c]) then
return nil
end
local k = aj[c]
local l = if f and ac.Humanoid then math.max(ac.Humanoid.WalkSpeed, 16) else 16
local m = if f then ae(aj, f, k, l) else nil
local n= {
Serial = b,
Cost = 0,
Heuristic = 0,
Priority = 0,
Index = 1,
Label = "",
}
local o = { n }
local p= { [b] = n }
while #o > 0 do
local q = ah(o)
local r = q.Serial
if r == c then
return ai(p, aj, b, r, e, h)
end
q.Index = 0
local s = ak[r]
local t = if i then i[r] else nil
if not s then
continue
end
local u = aj[r]
local v = if f then f[r] else nil
for w, x in s do
if (t and t[w]) or (j and j[w]) then
continue
end
local y = p[w]
local A = aj[w]
if (y and y.Index == 0) or not A then
continue
end
local B = (A - u).Magnitude
if v and v[w] == x then
B = ad(x, B, l)
end
local C = q.Cost + B
if y then
if C >= y.Cost then
continue
end
y.Cost = C
y.Priority = C + y.Heuristic
y.Parent = r
y.Label = x
ag(o, y)
else
local D = if m then m(A) else (A - k).Magnitude
local E= {
Serial = w,
Cost = C,
Heuristic = D,
Priority = C + D,
Index = #o + 1,
Parent = r,
Label = x,
}
p[w] = E
ag(o, E)
end
end
end
return nil
end
end a.aG=function()local ab=a.cache.aG if not ab then ab={c=aa()}a.cache.aG=ab end return ab.c end end do local function aa()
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
DecorationsDestroyed = function()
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
local function b(c)
local d = ak[c]
if d ~= nil then
return d
end
local e = ae[c]
local f = true
if e then
f = e()
end
ak[c] = f
return f
end
for c, d in ag do
if #d == 0 or not b(c) then
continue
end
for e, f in d do
af(ai, f.From, f.To)
if f.BothWays then
af(ai, f.To, f.From)
end
end
end
for c, d in ah do
if #d > 0 and b(c) then
for e, f in d do
aj[f] = true
end
end
end
local c = if next(ai) then ai else nil
local d = if next(aj) then aj else nil
return if c or d then { Edges = c, Nodes = d } else nil
end
end a.aH=function()local ab=a.cache.aH if not ab then ab={c=aa()}a.cache.aH=ab end return ab.c end end do local function aa()
local ab = 1
local ac= {
BluePortal = "Blue Portal",
RedPortal = "Red Portal",
BlueCannon = "Blue Cannon",
YellowCannon = "Yellow Cannon",
Slingshot = "Slingshot",
}
local function ad(ae)
return ac[ae] or "Red Cannon"
end
local function ae(af, ag, ah, ai, aj)
local ak = ag - af
if math.abs(ak) < 1e-6 then
if math.abs(af) > ah then
return 1, 0
end
return ai, aj
end
local b, c = (-ah - af) / ak, (ah - af) / ak
return math.max(ai, math.min(b, c)), math.min(aj, math.max(b, c))
end
local function af(ag, ah, ai)
local aj, ak = ae(ag.X, ah.X, ai.X / 2 + ab, 0, 1)
aj, ak = ae(ag.Y, ah.Y, ai.Y / 2 + ab, aj, ak)
aj, ak = ae(ag.Z, ah.Z, ai.Z / 2 + ab, aj, ak)
return aj <= ak
end
local function ag(ah, ai, aj, ak, b)
local c = {}
local d= {}
for e, f in ah do
d[e] = ak:PointToObjectSpace(f)
end
for e, f in d do
local g = aj[e]
for h in ai[e] or {} do
local i = d[h]
if i and not (g and g[h]) and af(f, i, b) then
table.insert(c, { From = e, To = h })
end
end
end
return c
end
local ah = 14
local function ai(aj, ak)
return aj * aj / (2 * ak) >= ah
end
return {
CanUseJumpLinks = ai,
ToyFor = ad,
CrossesBox = af,
DoorEdges = ag,
}
end a.aI=function()local ab=a.cache.aI if not ab then ab={c=aa()}a.cache.aI=ab end return ab.c end end do local function aa()
return {
Points = "47,30,479;47,30,492;47,30,505;47,30,518;47,30,531;47,30,544;47,30,557;60,30,479;60,30,492;60,30,505;60,30,518;60,30,531;60,30,544;60,30,557;73,30,479;73,30,492;73,30,505;73,30,518;73,30,531;73,30,544;73,30,557;86,30,479;86,30,492;86,30,505;86,30,518;86,30,531;86,30,544;86,30,557;31=99,30,505;99,30,518;99,30,531;99,30,544;99,30,557;38=112,30,505;112,30,518;112,30,531;112,30,544;112,30,557;89,18,-61;89,18,-48;89,18,-35;89,18,-22;89,18,-9;89,18,4;102,18,-61;102,18,-48;102,18,-35;102,18,-22;102,18,-9;102,18,4;115,18,-61;115,18,-48;115,18,-35;115,18,-22;115,18,-9;115,18,4;128,18,-61;128,18,-48;128,18,-35;128,18,-22;128,18,-9;128,18,4;141,18,-61;141,18,-48;141,18,-35;141,18,-22;141,18,-9;141,18,4;154,18,-61;154,18,-48;154,18,-35;154,18,-22;154,18,-9;154,18,4;167,18,-61;167,18,-48;167,18,-35;167,18,-22;167,18,-9;167,18,4;180,18,-61;180,18,-48;180,18,-35;180,18,-22;180,18,-9;180,18,4;193,18,-61;193,18,-48;193,18,-35;193,18,-22;193,18,-9;193,18,4;206,18,-61;206,18,-48;206,18,-35;206,18,-22;206,18,-9;206,18,4;29,18,-48;29,18,-35;29,18,-22;29,18,-9;29,18,4;29,18,17;29,18,30;29,18,43;112=42,18,-48;42,18,-35;42,18,-22;42,18,-9;42,18,4;42,18,17;42,18,30;42,18,43;121=55,18,-48;55,18,-35;55,18,-22;55,18,-9;55,18,4;55,18,17;55,18,30;55,18,43;130=68,18,-48;68,18,-35;68,18,-22;68,18,-9;68,18,4;68,18,17;68,18,30;68,18,43;139=81,18,-48;81,18,-35;81,18,-22;81,18,-9;81,18,4;82,18,8;146=81,18,43;81,18,56;-132,18,4;-132,18,17;151=-132,18,43;-132,18,56;-119,18,4;-119,18,17;-119,18,30;-119,18,43;-119,18,56;-106,18,4;-106,18,17;-106,18,30;-106,18,43;-106,18,56;169,18,20;169,18,33;169,18,46;169,18,59;182,18,20;182,18,33;182,18,46;171=195,18,20;195,18,33;195,18,46;195,18,59;176=92,34,36;92,34,49;92,34,62;105,34,23;105,34,36;105,34,49;105,34,62;118,34,23;118,34,36;118,34,49;118,34,62;188=131,34,36;131,34,49;131,34,62;192=144,34,36;144,34,49;144,34,62;157,34,23;157,34,36;157,34,49;157,34,62;121,2,149;121,2,162;121,2,175;121,2,188;121,2,201;121,2,214;121,2,227;121,2,240;134,2,149;134,2,162;134,2,175;134,2,188;134,2,201;134,2,214;134,2,227;134,2,240;147,2,149;147,2,162;147,2,175;147,2,188;147,2,201;147,2,214;147,2,227;147,2,240;160,2,149;160,2,162;160,2,175;160,2,188;160,2,201;160,2,214;160,2,227;160,2,240;173,2,149;173,2,162;173,2,175;173,2,188;173,2,201;173,2,214;173,2,227;173,2,240;186,2,149;186,2,162;186,2,175;186,2,188;186,2,201;186,2,214;186,2,227;186,2,240;199,2,149;199,2,162;199,2,175;199,2,188;199,2,201;199,2,214;199,2,227;199,2,240;212,2,149;212,2,162;212,2,175;212,2,188;212,2,201;212,2,214;212,2,227;212,2,240;225,2,149;225,2,162;225,2,175;225,2,188;225,2,201;225,2,214;225,2,227;225,2,240;238,2,149;238,2,162;238,2,175;238,2,188;238,2,201;238,2,214;238,2,227;238,2,240;29,2,68;29,2,81;29,2,94;29,2,107;29,2,120;42,2,68;42,2,81;42,2,94;42,2,107;42,2,120;55,2,68;55,2,81;55,2,94;55,2,107;55,2,120;68,2,68;68,2,81;68,2,94;68,2,107;68,2,120;81,2,68;81,2,81;81,2,94;81,2,107;81,2,120;94,2,68;94,2,81;94,2,94;94,2,107;94,2,120;107,2,68;107,2,81;107,2,94;107,2,107;107,2,120;120,2,68;120,2,81;120,2,94;120,2,107;120,2,120;133,2,68;133,2,81;133,2,94;133,2,107;133,2,120;146,2,68;146,2,81;146,2,94;146,2,107;146,2,120;159,2,68;159,2,81;159,2,94;159,2,107;159,2,120;172,2,68;172,2,81;172,2,94;172,2,107;172,2,120;185,2,68;185,2,81;185,2,94;185,2,107;185,2,120;198,2,68;198,2,81;198,2,94;198,2,107;198,2,120;211,2,68;211,2,81;211,2,94;211,2,107;211,2,120;224,2,68;224,2,81;224,2,94;224,2,107;224,2,120;237,2,68;237,2,81;237,2,94;237,2,107;237,2,120;272,2,82;272,2,95;272,2,108;272,2,121;285,2,82;285,2,95;285,2,108;285,2,121;298,2,82;298,2,95;298,2,108;298,2,121;311,2,82;311,2,95;311,2,108;311,2,121;324,2,82;324,2,95;324,2,108;324,2,121;337,2,82;337,2,95;337,2,108;337,2,121;287,56,63;287,56,76;287,56,89;300,56,63;300,56,76;300,56,89;313,56,63;313,56,76;313,56,89;326,56,63;326,56,76;326,56,89;-372,66,-214;-372,66,-201;-372,66,-188;-372,66,-175;-372,66,-162;-372,66,-149;-372,66,-136;-372,66,-123;-372,66,-110;-372,66,-97;-372,66,-84;-372,66,-71;-359,66,-214;-359,66,-201;-359,66,-188;-359,66,-175;-359,66,-162;-359,66,-149;-359,66,-136;-359,66,-123;-359,66,-110;-359,66,-97;-359,66,-84;-359,66,-71;-346,66,-214;-346,66,-201;-346,66,-188;-346,66,-175;-346,66,-162;-346,66,-149;-346,66,-136;-346,66,-123;-346,66,-110;-346,66,-97;-346,66,-84;-346,66,-71;-333,66,-214;-333,66,-201;-333,66,-188;-333,66,-175;-333,66,-162;-333,66,-149;-333,66,-136;-333,66,-123;-333,66,-110;-333,66,-97;-333,66,-84;-333,66,-71;-320,66,-214;-320,66,-201;-320,66,-188;-320,66,-175;-320,66,-162;-320,66,-149;-320,66,-136;-320,66,-123;-320,66,-110;-320,66,-97;-320,66,-84;-320,66,-71;-307,66,-214;-307,66,-201;-307,66,-188;-307,66,-175;-307,66,-162;-307,66,-149;-307,66,-136;-307,66,-123;-307,66,-110;-307,66,-97;-307,66,-84;-307,66,-71;-294,66,-214;-294,66,-201;-294,66,-188;-294,66,-175;-294,66,-162;-294,66,-149;-294,66,-136;-294,66,-123;-294,66,-110;-294,66,-97;-294,66,-84;-294,66,-71;-281,66,-214;-281,66,-201;-281,66,-188;-281,66,-175;-281,66,-162;-281,66,-149;-281,66,-136;-281,66,-123;-281,66,-110;-281,66,-97;-281,66,-84;-281,66,-71;-268,66,-214;-268,66,-201;-268,66,-188;-268,66,-175;-268,66,-162;-268,66,-149;-268,66,-136;-268,66,-123;-268,66,-110;-268,66,-97;-268,66,-84;-268,66,-71;509=-255,66,-201;-255,66,-188;-255,66,-175;-255,66,-162;514=-255,66,-136;-255,66,-123;-255,66,-110;-255,66,-97;-255,66,-84;-255,66,-71;-242,66,-214;-242,66,-201;-242,66,-188;-242,66,-175;-242,66,-162;-242,66,-149;-242,66,-136;-242,66,-123;-242,66,-110;-242,66,-97;-242,66,-84;-242,66,-71;-229,66,-214;-229,66,-201;-229,66,-188;-229,66,-175;-229,66,-162;-229,66,-149;-229,66,-136;-229,66,-123;-229,66,-110;-229,66,-97;-229,66,-84;-227,66,-68;-216,66,-214;-216,66,-201;-216,66,-188;-216,66,-175;-216,66,-162;-216,66,-149;-216,66,-136;-216,66,-123;-216,66,-110;-216,66,-97;-223,66,-82;-218,66,-75;-203,66,-214;-203,66,-201;-203,66,-188;-203,66,-175;-203,66,-162;-203,66,-149;-203,66,-136;-203,66,-123;-203,66,-110;-203,66,-97;-203,66,-84;568=-190,66,-214;-190,66,-201;-190,66,-188;-190,66,-175;-190,66,-162;-190,66,-149;-190,66,-136;-190,66,-123;-190,66,-110;-190,66,-97;-190,66,-84;-190,66,-71;-177,66,-214;-177,66,-201;-177,66,-188;-177,66,-175;-177,66,-162;-177,66,-149;-177,66,-136;-177,66,-123;-177,66,-110;-177,66,-97;-177,66,-84;-177,66,-71;-164,66,-214;-164,66,-201;-164,66,-188;-164,66,-175;-164,66,-162;-164,66,-149;-164,66,-136;-164,66,-123;-164,66,-110;-164,66,-97;-164,66,-84;-164,66,-71;-151,66,-214;-151,66,-201;-151,66,-188;-151,66,-175;-151,66,-162;-151,66,-149;-151,66,-136;-151,66,-123;-151,66,-110;-151,66,-97;-151,66,-84;-151,66,-71;-138,66,-214;-138,66,-201;-138,66,-188;-138,66,-175;-138,66,-162;-138,66,-149;-138,66,-136;-138,66,-123;-138,66,-110;-138,66,-97;-138,66,-84;-138,66,-71;-125,66,-214;-125,66,-201;-125,66,-188;-125,66,-175;-125,66,-162;-125,66,-149;-125,66,-136;-125,66,-123;637=-125,66,-97;-125,66,-84;640=108,31,137;108,31,150;108,31,163;108,31,176;108,31,189;108,31,202;108,31,215;108,31,228;108,31,241;108,31,254;121,31,137;121,31,150;121,31,163;121,31,176;121,31,189;121,31,202;121,31,215;121,31,228;121,31,241;121,31,254;134,31,137;134,31,150;134,31,163;134,31,176;134,31,189;134,31,202;134,31,215;134,31,228;134,31,241;134,31,254;147,31,137;147,31,150;147,31,163;147,31,176;147,31,189;147,31,202;147,31,215;147,31,228;147,31,241;147,31,254;160,31,137;160,31,150;160,31,163;160,31,176;160,31,189;160,31,202;160,31,215;160,31,228;160,31,241;160,31,254;173,31,137;173,31,150;173,31,163;173,31,176;173,31,189;173,31,202;173,31,215;173,31,228;173,31,241;173,31,254;186,31,137;186,31,150;186,31,163;186,31,176;186,31,189;186,31,202;186,31,215;186,31,228;186,31,241;186,31,254;199,31,137;199,31,150;199,31,163;199,31,176;199,31,189;199,31,202;199,31,215;199,31,228;199,31,241;199,31,254;212,31,137;212,31,150;212,31,163;212,31,176;212,31,189;212,31,202;212,31,215;212,31,228;212,31,241;212,31,254;225,31,137;225,31,150;225,31,163;225,31,176;225,31,189;225,31,202;225,31,215;225,31,228;225,31,241;740=238,31,137;238,31,150;238,31,163;238,31,176;238,31,189;238,31,202;238,31,215;238,31,228;238,31,241;750=251,31,137;251,31,150;251,31,163;251,31,176;251,31,189;251,31,202;251,31,215;251,31,228;251,31,241;760=272,31,159;272,31,172;285,31,159;285,31,172;298,31,159;298,31,172;311,31,159;311,31,172;324,31,159;324,31,172;337,31,159;337,31,172;350,31,159;350,31,172;363,31,159;363,31,172;291,49,185;291,49,198;304,49,185;304,49,198;317,49,185;317,49,198;330,49,185;330,49,198;786=300,59,209;300,59,222;313,59,209;313,59,222;326,59,209;326,59,222;339,59,209;339,59,222;308,71,228;308,71,241;308,71,254;321,71,228;321,71,241;321,71,254;334,71,228;802=334,71,254;347,71,228;347,71,241;347,71,254;-310,69,430;-310,69,443;-310,69,456;-310,69,469;-310,69,482;-310,69,495;-310,69,508;-297,69,430;-297,69,443;-297,69,456;-297,69,469;-297,69,482;-297,69,495;-297,69,508;-284,69,430;-284,69,443;-284,69,456;-284,69,469;-284,69,482;-284,69,495;-284,69,508;-271,69,430;-271,69,443;-271,69,456;-271,69,469;-271,69,482;-271,69,495;-271,69,508;-258,69,430;-258,69,443;-258,69,456;-258,69,469;-258,69,482;-258,69,495;-258,69,508;-245,69,430;-245,69,443;-245,69,456;-245,69,469;-245,69,482;-245,69,495;-245,69,508;-232,69,430;-232,69,443;-232,69,456;-232,69,469;-232,69,482;-232,69,495;-232,69,508;-219,69,430;-219,69,443;-219,69,456;-219,69,469;-219,69,482;-219,69,495;-219,69,508;-206,69,430;-206,69,443;-206,69,456;-206,69,469;-206,69,482;-206,69,495;-206,69,508;-118,2,214;-118,2,227;-118,2,240;-118,2,253;-105,2,214;-105,2,227;-105,2,240;-105,2,253;-92,2,214;-92,2,227;-92,2,240;-92,2,253;-79,2,214;-79,2,227;-79,2,240;-79,2,253;-66,2,214;-66,2,227;-66,2,240;-66,2,253;-53,2,214;-53,2,227;-53,2,240;-53,2,253;-40,2,214;-40,2,227;-40,2,240;-40,2,253;-27,2,214;-27,2,227;-27,2,240;-27,2,253;-14,2,214;-14,2,227;-14,2,240;-14,2,253;-1,2,214;-1,2,227;-1,2,240;-1,2,253;12,2,214;12,2,227;12,2,240;12,2,253;25,2,214;25,2,227;25,2,240;25,2,253;38,2,214;38,2,227;38,2,240;38,2,253;51,2,214;51,2,227;51,2,240;51,2,253;20,174,-241;929=20,174,-189;20,174,-176;20,174,-163;20,174,-150;20,174,-137;20,174,-124;20,174,-111;33,174,-241;33,174,-228;33,174,-215;33,174,-202;33,174,-189;33,174,-176;33,174,-163;33,174,-150;33,174,-137;33,174,-124;33,174,-111;46,174,-241;46,174,-228;46,174,-215;46,174,-202;46,174,-189;46,174,-176;46,174,-163;46,174,-150;46,174,-137;46,174,-124;46,174,-111;59,174,-241;59,174,-228;59,174,-215;59,174,-202;59,174,-189;59,174,-176;59,174,-163;59,174,-150;59,174,-137;59,174,-124;59,174,-111;72,174,-241;72,174,-228;72,174,-215;72,174,-202;72,174,-189;72,174,-176;72,174,-163;72,174,-150;72,174,-137;72,174,-124;72,174,-111;85,174,-241;85,174,-228;85,174,-215;85,174,-202;85,174,-189;85,174,-176;85,174,-163;85,174,-150;85,174,-137;85,174,-124;85,174,-111;98,174,-241;98,174,-228;98,174,-215;98,174,-202;98,174,-189;98,174,-176;98,174,-163;98,174,-150;98,174,-137;98,174,-124;98,174,-111;1003=111,174,-228;111,174,-215;111,174,-202;111,174,-189;111,174,-176;111,174,-163;111,174,-150;111,174,-137;111,174,-124;111,174,-111;1015=124,174,-215;124,174,-202;124,174,-189;124,174,-176;124,174,-163;124,174,-150;124,174,-137;124,174,-124;124,174,-111;1027=-44,174,-129;-44,174,-116;-44,174,-103;-31,174,-168;-31,174,-155;-31,174,-142;-31,174,-129;-31,174,-116;-31,174,-103;-18,174,-168;-18,174,-155;-18,174,-142;-18,174,-129;-18,174,-116;-18,174,-103;1048=-50,230,-591;-50,230,-578;-50,230,-565;-50,230,-552;-50,230,-539;-50,230,-526;-50,230,-513;-50,230,-500;-50,230,-487;-50,230,-474;-50,230,-461;-37,230,-591;-37,230,-578;-37,230,-565;-37,230,-552;-37,230,-539;-37,230,-526;-37,230,-513;-37,230,-500;-37,230,-487;-37,230,-474;-37,230,-461;-24,230,-591;-24,230,-578;-24,230,-565;-24,230,-552;-24,230,-539;-24,230,-526;-24,230,-513;-24,230,-500;-24,230,-487;-24,230,-474;-24,230,-461;-11,230,-591;-11,230,-578;-11,230,-565;-11,230,-552;-11,230,-539;-11,230,-526;-11,230,-513;-11,230,-500;-11,230,-487;-11,230,-474;-11,230,-461;2,230,-591;2,230,-578;2,230,-565;2,230,-552;2,230,-539;2,230,-526;2,230,-513;2,230,-500;2,230,-487;2,230,-474;2,230,-461;1110=15,230,-500;15,230,-487;15,230,-474;15,230,-461;1121=28,230,-500;28,230,-487;28,230,-474;28,230,-461;1132=41,230,-500;41,230,-487;41,230,-474;41,230,-461;1143=54,230,-500;54,230,-487;54,230,-474;54,230,-461;67,230,-591;67,230,-578;67,230,-565;67,230,-552;67,230,-539;67,230,-526;67,230,-513;67,230,-500;67,230,-487;67,230,-474;67,230,-461;80,230,-591;80,230,-578;80,230,-565;80,230,-552;80,230,-539;80,230,-526;80,230,-513;80,230,-500;80,230,-487;80,230,-474;80,230,-461;93,230,-591;93,230,-578;93,230,-565;93,230,-552;93,230,-539;93,230,-526;93,230,-513;93,230,-500;93,230,-487;93,230,-474;93,230,-461;106,230,-591;106,230,-578;106,230,-565;106,230,-552;106,230,-539;106,230,-526;106,230,-513;106,230,-500;106,230,-487;106,230,-474;106,230,-461;119,230,-591;119,230,-578;119,230,-565;119,230,-552;119,230,-539;119,230,-526;119,230,-513;119,230,-500;119,230,-487;119,230,-474;119,230,-461;-157,1,71;-157,1,84;-157,1,97;-157,1,110;-157,1,123;-157,1,136;-157,1,149;-157,1,162;-157,1,175;-157,1,188;1213=-144,1,71;-144,1,84;-144,1,97;-144,1,110;-144,1,123;-144,1,136;-144,1,149;-144,1,162;-144,1,175;-144,1,188;-144,1,201;-131,1,71;-131,1,84;-131,1,97;-131,1,110;-131,1,123;1231=-131,1,162;-131,1,175;-131,1,188;-131,1,201;-118,1,71;-118,1,84;-118,1,97;-118,1,110;-118,1,123;-118,1,136;-118,1,149;-118,1,162;-118,1,175;-118,1,188;-118,1,201;-105,1,71;-105,1,84;-105,1,97;-105,1,110;-105,1,123;-105,1,136;-105,1,149;-105,1,162;-105,1,175;-105,1,188;-105,1,201;-92,1,71;-92,1,84;-92,1,97;-92,1,110;-92,1,123;-92,1,136;-92,1,149;-92,1,162;-92,1,175;-92,1,188;-92,1,201;-79,1,71;-79,1,84;-79,1,97;-79,1,110;-79,1,123;-79,1,136;-79,1,149;-79,1,162;-79,1,175;-79,1,188;-79,1,201;-66,1,71;-66,1,84;-66,1,97;-66,1,110;-66,1,123;-66,1,136;-66,1,149;-66,1,162;-66,1,175;-66,1,188;-66,1,201;-53,1,71;-53,1,84;-53,1,97;1294=-53,1,123;-53,1,136;-53,1,149;-53,1,162;-53,1,175;-53,1,188;-53,1,201;-40,1,71;-40,1,84;-40,1,97;-40,1,110;-40,1,123;-40,1,136;-40,1,149;-40,1,162;-40,1,175;-40,1,188;-40,1,201;-27,1,71;-27,1,84;-27,1,97;-27,1,110;-27,1,123;-27,1,136;-27,1,149;-27,1,162;-27,1,175;-27,1,188;-27,1,201;-535,121,470;-535,121,483;-535,121,496;-535,121,509;-535,121,522;-535,121,535;-535,121,548;-535,121,561;-535,121,574;-535,121,587;-535,121,600;-522,121,470;-522,121,483;-522,121,496;-522,121,509;-522,121,522;-522,121,535;-522,121,548;-522,121,561;-522,121,574;-522,121,587;-522,121,600;-509,121,470;-509,121,483;-509,121,496;-509,121,509;-509,121,522;-509,121,535;-509,121,548;-509,121,561;-509,121,574;-509,121,587;-509,121,600;-496,121,470;-496,121,483;-496,121,496;-496,121,509;-496,121,522;-496,121,535;-496,121,548;-496,121,561;-496,121,574;-496,121,587;-496,121,600;-483,121,470;-483,121,483;-483,121,496;-483,121,509;-483,121,522;-483,121,535;-483,121,548;-483,121,561;-483,121,574;-483,121,587;-483,121,600;-470,121,470;-470,121,483;-470,121,496;-470,121,509;-470,121,522;-470,121,535;-470,121,548;-470,121,561;-470,121,574;-470,121,587;-470,121,600;-457,121,470;-457,121,483;-457,121,496;-457,121,509;-457,121,522;-457,121,535;-457,121,548;-457,121,561;-457,121,574;-457,121,587;-457,121,600;-444,121,470;-444,121,483;-444,121,496;-444,121,509;-444,121,522;-444,121,535;-444,121,548;-444,121,561;-444,121,574;-444,121,587;-444,121,600;-544,136,369;-544,136,382;-544,136,395;-544,136,408;-544,136,421;-544,136,434;-544,136,447;-544,136,460;-531,136,369;-531,136,382;-531,136,395;-531,136,408;-531,136,421;-531,136,434;-531,136,447;-531,136,460;-518,136,369;-518,136,382;-518,136,395;-518,136,408;-518,136,421;-518,136,434;-518,136,447;-518,136,460;-505,136,369;1437=-505,136,395;-505,136,408;-505,136,421;1442=-505,136,460;-492,136,369;-492,136,382;-492,136,395;1448=-492,136,434;-492,136,447;-492,136,460;-479,136,369;-479,136,382;-479,136,395;1456=-479,136,434;-479,136,447;-479,136,460;-466,136,369;-466,136,382;-466,136,395;-466,136,408;-466,136,421;-466,136,434;-466,136,447;-466,136,460;-453,136,369;-453,136,382;-453,136,395;-453,136,408;-453,136,421;-453,136,434;-453,136,447;-453,136,460;-440,136,369;-440,136,382;-440,136,395;-440,136,408;-440,136,421;-440,136,434;-440,136,447;-440,136,460;-372,66,-252;-372,66,-239;-372,66,-226;-359,66,-252;-359,66,-239;-359,66,-226;-346,66,-252;-346,66,-239;-346,66,-226;-333,66,-252;-333,66,-239;-333,66,-226;-320,66,-252;-320,66,-239;-320,66,-226;-307,66,-252;-307,66,-239;-307,66,-226;-294,66,-252;-294,66,-239;-294,66,-226;-281,66,-252;-281,66,-239;-281,66,-226;-268,66,-252;-268,66,-239;-268,66,-226;-255,66,-252;-255,66,-239;-255,66,-226;-242,66,-252;-242,66,-239;-242,66,-226;1517=-435,66,-48;-435,66,-35;-435,66,-22;-435,66,-9;-435,66,4;-435,66,17;-435,66,30;1526=-422,66,-61;-422,66,-48;-422,66,-35;-422,66,-22;-422,66,-9;-422,66,4;-422,66,17;-422,66,30;-422,66,43;1536=-409,66,-61;-409,66,-48;-409,66,-35;-409,66,-22;-409,66,-9;-409,66,4;-409,66,17;-409,66,30;-409,66,43;-409,66,56;-396,66,-61;-396,66,-48;-396,66,-35;-396,66,-22;-396,66,-9;-396,66,4;-396,66,17;-396,66,30;-396,66,43;-396,66,56;-383,66,-61;-383,66,-48;-383,66,-35;-383,66,-22;-383,66,-9;-383,66,4;-383,66,17;-383,66,30;-383,66,43;-383,66,56;-474,66,-110;-474,66,-97;-474,66,-84;-461,66,-110;-461,66,-97;-461,66,-84;1573=-448,66,-97;-448,66,-84;1576=-435,66,-97;-435,66,-84;1580=-422,66,-84;1583=-409,66,-84;1585=-396,66,-97;-396,66,-84;-383,66,-110;-383,66,-97;-383,66,-84;-474,88,-129;-474,88,-116;-461,88,-129;-461,88,-116;-448,88,-129;-448,88,-116;-435,88,-129;-435,88,-116;-422,88,-129;-422,88,-116;-409,88,-129;-409,88,-116;-396,88,-129;-396,88,-116;-383,88,-129;-383,88,-116;-396,88,-245;-396,88,-232;-396,88,-219;-396,88,-206;-396,88,-193;-396,88,-180;-396,88,-167;-396,88,-154;-396,88,-141;-383,88,-245;-383,88,-232;-383,88,-219;-383,88,-206;-383,88,-193;-383,88,-180;-383,88,-167;-383,88,-154;-383,88,-141;-472,102,-247;-472,102,-234;-472,102,-221;-472,102,-208;-459,102,-247;-459,102,-234;-459,102,-221;-459,102,-208;-446,102,-247;-446,102,-234;-446,102,-221;-446,102,-208;-470,109,-188;-470,109,-175;-470,109,-162;-470,109,-149;-470,109,-136;-457,109,-188;1644=-457,109,-149;-457,109,-136;-444,109,-188;1649=-444,109,-149;-444,109,-136;-431,109,-188;-431,109,-175;1655=-431,109,-136;-418,109,-188;-418,109,-175;-418,109,-162;-418,109,-149;-418,109,-136;-405,109,-188;-405,109,-175;-405,109,-162;-405,109,-149;-405,109,-136;1667=-531,66,-10;-531,66,3;-531,66,16;1671=-518,66,-23;1675=-518,66,29;-505,66,-23;1680=-505,66,29;-492,66,-23;-492,66,-10;-492,66,3;-492,66,16;-492,66,29;-479,66,-23;-479,66,-10;-479,66,3;-479,66,16;-479,66,29;-466,66,-23;-466,66,-10;-466,66,3;-466,66,16;-466,66,29;197,66,-247;197,66,-234;197,66,-221;197,66,-208;197,66,-195;197,66,-182;197,66,-169;210,66,-247;210,66,-234;210,66,-221;210,66,-208;210,66,-195;210,66,-182;210,66,-169;223,66,-247;223,66,-234;223,66,-221;223,66,-208;223,66,-195;223,66,-182;223,66,-169;236,66,-247;236,66,-234;236,66,-221;236,66,-208;236,66,-195;236,66,-182;236,66,-169;249,66,-247;249,66,-234;249,66,-221;249,66,-208;249,66,-195;249,66,-182;249,66,-169;262,66,-247;262,66,-234;262,66,-221;262,66,-208;262,66,-195;262,66,-182;262,66,-169;275,66,-247;275,66,-234;275,66,-221;275,66,-208;275,66,-195;275,66,-182;275,66,-169;288,66,-247;288,66,-234;288,66,-221;288,66,-208;288,66,-195;288,66,-182;288,66,-169;301,66,-247;301,66,-234;301,66,-221;301,66,-208;301,66,-195;301,66,-182;301,66,-169;314,66,-247;314,66,-234;314,66,-221;314,66,-208;314,66,-195;314,66,-182;314,66,-169;130,66,-139;130,66,-126;130,66,-113;130,66,-100;130,66,-87;143,66,-139;143,66,-126;143,66,-113;143,66,-100;143,66,-87;156,66,-139;156,66,-126;156,66,-113;156,66,-100;156,66,-87;169,66,-139;169,66,-126;169,66,-113;169,66,-100;169,66,-87;182,66,-139;182,66,-126;182,66,-113;182,66,-100;182,66,-87;1792=195,66,-126;195,66,-113;195,66,-100;195,66,-87;1797=208,66,-126;208,66,-113;208,66,-100;208,66,-87;221,66,-139;221,66,-126;221,66,-113;221,66,-100;221,66,-87;234,66,-139;234,66,-126;234,66,-113;234,66,-100;234,66,-87;247,66,-139;247,66,-126;247,66,-113;247,66,-100;247,66,-87;260,66,-139;260,66,-126;260,66,-113;260,66,-100;260,66,-87;273,66,-139;273,66,-126;273,66,-113;273,66,-100;273,66,-87;286,66,-139;286,66,-126;286,66,-113;286,66,-100;286,66,-87;-389,18,90;-389,18,103;-389,18,116;1838=-376,18,90;-376,18,103;-376,18,116;-376,18,129;-376,18,142;-376,18,155;-376,18,168;-363,18,90;-363,18,103;-363,18,116;-363,18,129;-363,18,142;-363,18,155;-363,18,168;-350,18,90;-350,18,103;-350,18,116;-350,18,129;-350,18,142;-350,18,155;-350,18,168;-337,18,90;-337,18,103;-337,18,116;-337,18,129;-337,18,142;-337,18,155;-337,18,168;-324,18,90;-324,18,103;-324,18,116;-324,18,129;-324,18,142;-324,18,155;-324,18,168;-311,18,90;-311,18,103;-311,18,116;-311,18,129;-311,18,142;-311,18,155;-311,18,168;-298,18,90;-298,18,103;-298,18,116;-298,18,129;-298,18,142;-298,18,155;-298,18,168;-285,18,90;-285,18,103;-285,18,116;-285,18,129;-285,18,142;-285,18,155;-285,18,168;-272,18,90;-272,18,103;-272,18,116;-272,18,129;-272,18,142;-272,18,155;-272,18,168;1906=-379,18,188;-379,18,201;-379,18,214;-379,18,227;-379,18,240;-366,18,188;-366,18,201;-366,18,214;-366,18,227;-366,18,240;-353,18,188;-353,18,201;-353,18,214;-353,18,227;-353,18,240;-340,18,188;-340,18,201;-340,18,214;-340,18,227;-340,18,240;-327,18,188;-327,18,201;-327,18,214;-327,18,227;-327,18,240;-314,18,188;-314,18,201;-314,18,214;-314,18,227;-314,18,240;-423,44,264;-423,44,277;-423,44,290;-423,44,303;-410,44,264;1943=-410,44,303;-397,44,264;-397,44,277;-397,44,290;-397,44,303;-384,44,264;-384,44,277;-384,44,290;-384,44,303;-371,44,264;-371,44,277;-371,44,290;-371,44,303;-358,44,264;-358,44,277;-358,44,290;-358,44,303;1961=-345,44,277;-345,44,290;-345,44,303;1965=-332,44,277;-332,44,290;-332,44,303;1969=-319,44,277;-319,44,290;-319,44,303;1973=-306,44,277;-306,44,290;-306,44,303;1977=-293,44,277;-293,44,290;-293,44,303;-385,18,317;-385,18,330;-372,18,317;1984=-359,18,317;-359,18,330;-346,18,317;-346,18,330;-333,18,317;-333,18,330;-320,18,317;-320,18,330;-307,18,317;-307,18,330;-294,18,317;-294,18,330;-281,18,317;-281,18,330;-382,66,175;-382,66,188;2005=-369,66,175;-369,66,188;2010=-369,66,240;-369,66,253;-356,66,175;-356,66,188;2017=-356,66,240;-356,66,253;-343,66,175;-343,66,188;-343,66,201;-343,66,214;-343,66,227;-343,66,240;2026=-330,66,175;-330,66,188;-330,66,201;-330,66,214;-330,66,227;-330,66,240;2033=-317,66,175;-317,66,188;-317,66,201;-317,66,214;-317,66,227;-316,66,237;-317,66,253;-304,66,175;-304,66,188;-304,66,201;-304,66,214;-304,66,227;-304,66,240;-304,66,253;-379,48,359;-379,48,372;-379,48,385;-379,48,398;-366,48,359;-366,48,372;-366,48,385;-366,48,398;-353,48,359;-353,48,372;-353,48,385;2059=-340,48,359;-340,48,372;-340,48,385;-340,48,398;-327,48,359;-327,48,372;-327,48,385;-327,48,398;-314,48,359;-314,48,372;-314,48,385;-314,48,398;-301,48,359;-301,48,372;-301,48,385;-301,48,398;-523,48,384;-523,48,397;-523,48,410;-510,48,384;-510,48,397;-510,48,410;-497,48,384;-497,48,397;2084=-484,48,384;-484,48,397;2087=-471,48,384;-471,48,397;2090=-458,48,384;-458,48,397;2093=-445,48,384;-445,48,397;2096=-432,48,384;-432,48,397;2099=-419,48,384;-419,48,397;2103=-406,48,397;2105=-393,48,384;-393,48,397;-393,48,410;2120=-496,48,427;-496,48,440;-496,48,453;-496,48,466;-496,48,479;-496,48,492;-496,48,505;-496,48,518;-496,48,531;-496,48,544;-496,48,557;-496,48,570;2144=-432,70,426;-432,70,439;-432,70,452;-432,70,465;-419,70,426;-419,70,439;-419,70,452;-419,70,465;-406,70,426;-406,70,439;-406,70,452;-406,70,465;-393,70,426;-393,70,439;-393,70,452;-393,70,465;2168=-358,80,449;-358,80,462;-345,80,436;-345,80,449;-345,80,462;-332,80,436;-332,80,449;-332,80,462;-319,80,436;-319,80,449;-319,80,462;-14,2,162;-14,2,175;-14,2,188;-14,2,201;-1,2,162;-1,2,175;-1,2,188;-1,2,201;12,2,162;12,2,175;12,2,188;12,2,201;25,2,162;25,2,175;25,2,188;25,2,201;38,2,162;38,2,175;38,2,188;38,2,201;51,2,162;51,2,175;51,2,188;51,2,201;-196,2,267;-196,2,280;-196,2,293;-196,2,306;-196,2,319;-196,2,332;2210=-183,2,267;-183,2,280;-183,2,293;-183,2,306;-183,2,319;-183,2,332;2217=-170,2,267;-170,2,280;-170,2,293;-170,2,306;-170,2,319;-170,2,332;2224=-157,2,267;-157,2,280;-157,2,293;-157,2,306;-157,2,319;-157,2,332;2231=-144,2,267;-144,2,280;-144,2,293;-144,2,306;-144,2,319;-144,2,332;2238=-131,2,267;-131,2,280;-131,2,293;-131,2,306;-131,2,319;-131,2,332;2245=-118,2,267;-118,2,280;-118,2,293;-118,2,306;-118,2,319;-118,2,332;2252=-105,2,267;-105,2,280;-105,2,293;-105,2,306;-105,2,319;-105,2,332;2259=-92,2,267;-92,2,280;-92,2,293;-92,2,306;-92,2,319;-92,2,332;2267=-79,2,280;-79,2,293;-79,2,306;-79,2,319;-79,2,332;2273=-66,2,267;-66,2,280;-66,2,293;-66,2,306;-66,2,319;-66,2,332;2280=-53,2,267;2282=-53,2,293;-53,2,306;-53,2,319;-53,2,332;2287=-40,2,267;2289=-40,2,293;-40,2,306;-40,2,319;-40,2,332;2294=-27,2,267;-27,2,280;-27,2,293;-27,2,306;-27,2,319;-27,2,332;2302=-14,2,280;-14,2,293;-14,2,306;-14,2,319;-14,2,332;2309=-1,2,280;-1,2,293;-1,2,306;-1,2,319;-1,2,332;2315=12,2,267;12,2,280;12,2,293;12,2,306;12,2,319;12,2,332;12,2,345;25,2,267;25,2,280;25,2,293;25,2,306;25,2,319;2329=38,2,267;38,2,280;38,2,293;38,2,306;38,2,319;2336=51,2,267;51,2,280;51,2,293;51,2,306;51,2,319;2343=-273,2,288;-273,2,301;2346=-260,2,288;-260,2,301;-260,2,314;-247,2,288;-247,2,301;-247,2,314;-234,2,288;-234,2,301;-234,2,314;-221,2,288;-221,2,301;-221,2,314;-208,2,288;-208,2,301;-208,2,314;25,2,133;25,2,146;38,2,133;38,2,146;2366=51,2,146;67,17,167;67,17,180;67,17,193;67,17,206;67,17,219;67,17,232;67,17,245;80,17,167;80,17,180;80,17,193;80,17,206;80,17,219;80,17,232;80,17,245;93,17,167;93,17,180;93,17,193;93,17,206;93,17,219;93,17,232;2388=-94,18,-61;-94,18,-48;-94,18,-35;-94,18,-22;-94,18,-9;-94,18,4;-94,18,17;-94,18,30;-94,18,43;-81,18,-61;-81,18,-48;-81,18,-35;-81,18,-22;-81,18,-9;-81,18,4;-81,18,17;-81,18,30;-81,18,43;-68,18,-61;-68,18,-48;-68,18,-35;-68,18,-22;-68,18,-9;-68,18,4;-68,18,17;-68,18,30;-68,18,43;-55,18,-61;-55,18,-48;-55,18,-35;-55,18,-22;-55,18,-9;-55,18,4;-55,18,17;-55,18,30;-55,18,43;-42,18,-61;-42,18,-48;-42,18,-35;-42,18,-22;-42,18,-9;-42,18,4;-42,18,17;-42,18,30;-42,18,43;-29,18,-61;-29,18,-48;-29,18,-35;-29,18,-22;-29,18,-9;-29,18,4;-29,18,17;-29,18,30;-29,18,43;-16,18,-61;-16,18,-48;-16,18,-35;-16,18,-22;-16,18,-9;-16,18,4;-16,18,17;-16,18,30;-16,18,43;-3,18,-61;-3,18,-48;-3,18,-35;-3,18,-22;-3,18,-9;-3,18,4;-3,18,17;-3,18,30;-3,18,43;10,18,-61;10,18,-48;10,18,-35;10,18,-22;10,18,-9;10,18,4;10,18,17;10,18,30;10,18,43;2470=64,63,272;64,63,285;2473=64,63,311;64,63,324;77,63,259;77,63,272;77,63,285;77,63,298;77,63,311;77,63,324;90,63,259;90,63,272;90,63,285;90,63,298;90,63,311;90,63,324;103,63,259;103,63,272;103,63,285;103,63,298;103,63,311;2493=-218,18,-61;-218,18,-48;-218,18,-35;-218,18,-22;-218,18,-9;-218,18,4;-218,18,17;-218,18,30;-218,18,43;-205,18,-61;-205,18,-48;-205,18,-35;-205,18,-22;-205,18,-9;-205,18,4;-205,18,17;-205,18,30;-205,18,43;-192,18,-61;-192,18,-48;-192,18,-35;-192,18,-22;-192,18,-9;-192,18,4;-192,18,17;-192,18,30;-192,18,43;-179,18,-61;-179,18,-48;-179,18,-35;-179,18,-22;-179,18,-9;-179,18,4;-179,18,17;-179,18,30;-179,18,43;-166,18,-61;-166,18,-48;-166,18,-35;-166,18,-22;-166,18,-9;-166,18,4;-166,18,17;-166,18,30;-166,18,43;-153,18,-61;-153,18,-48;-153,18,-35;-153,18,-22;-153,18,-9;-153,18,4;-153,18,17;-153,18,30;-153,18,43;-140,18,-61;-140,18,-48;-140,18,-35;-140,18,-22;-140,18,-9;-140,18,4;-140,18,17;-140,18,30;-140,18,43;378,94,-221;378,94,-208;378,94,-195;378,94,-182;378,94,-169;378,94,-156;378,94,-143;378,94,-130;391,94,-221;391,94,-208;391,94,-195;391,94,-182;391,94,-169;391,94,-156;391,94,-143;391,94,-130;404,94,-221;404,94,-208;404,94,-195;404,94,-182;404,94,-169;404,94,-156;404,94,-143;404,94,-130;417,94,-221;417,94,-208;417,94,-195;417,94,-182;417,94,-169;417,94,-156;417,94,-143;417,94,-130;430,94,-221;430,94,-208;430,94,-195;430,94,-182;430,94,-169;430,94,-156;430,94,-143;430,94,-130;443,94,-221;443,94,-208;443,94,-195;443,94,-182;443,94,-169;443,94,-156;443,94,-143;443,94,-130;456,94,-221;456,94,-208;456,94,-195;456,94,-182;456,94,-169;456,94,-156;456,94,-143;456,94,-130;469,94,-221;469,94,-208;469,94,-195;469,94,-182;469,94,-169;469,94,-156;469,94,-143;469,94,-130;-246,2,71;-246,2,84;-246,2,97;-246,2,110;-246,2,123;-246,2,136;-246,2,149;-246,2,162;-246,2,175;-246,2,188;-246,2,201;-246,2,214;-246,2,227;-246,2,240;2635=-233,2,71;-233,2,84;-233,2,97;-233,2,110;-233,2,123;-233,2,136;-233,2,149;-233,2,162;-233,2,175;-233,2,188;-233,2,201;-233,2,214;-233,2,227;-233,2,240;-232,2,247;-220,2,71;-220,2,84;-220,2,97;-220,2,110;-220,2,123;-220,2,136;-220,2,149;-220,2,162;-220,2,175;-220,2,188;-220,2,201;-220,2,214;-220,2,227;-220,2,240;-220,2,253;-207,2,71;-207,2,84;-207,2,97;-207,2,110;-207,2,123;-207,2,136;-207,2,149;-207,2,162;-207,2,175;-207,2,188;-207,2,201;-207,2,214;-207,2,227;-207,2,240;-207,2,253;-194,2,71;-194,2,84;-194,2,97;-194,2,110;-194,2,123;-194,2,136;-194,2,149;-194,2,162;-194,2,175;-194,2,188;-194,2,201;-194,2,214;-194,2,227;-194,2,240;-194,2,253;-181,2,71;-181,2,84;-181,2,97;-181,2,110;-181,2,123;-181,2,136;-181,2,149;-181,2,162;-181,2,175;-181,2,188;-181,2,201;-181,2,214;-181,2,227;-181,2,240;-181,2,253;-168,2,71;-168,2,84;-168,2,97;-168,2,110;-168,2,123;-168,2,136;-168,2,149;-168,2,162;-168,2,175;-168,2,188;-168,2,201;-168,2,214;-168,2,227;-168,2,240;-168,2,253;-283,17,380;314,134,20;219,2,150;123,2,140;34,6,336;31,14,350;18,14,360;87,12,332;69,12,335;59,14,343;61,14,357;50,14,373;27,14,397;5,14,406;29,14,374;82,25,348;74,26,367;63,25,384;40,33,426;3,32,418;52,32,458;68,32,452;226,45,481;206,45,464;186,45,445;152,45,443;169,45,461;190,45,484;169,45,503;148,45,480;131,45,462;140,32,405;151,32,417;129,33,437;114,33,426;96,32,440;107,32,457;95,32,468;96,32,488;121,33,495;137,33,512;119,43,468;81,32,447;76,32,466;165,32,521;176,32,545;170,32,573;166,32,706;107,32,701;19,32,692;16,50,627;14,66,554;14,66,535;14,72,515;14,73,484;8,72,461;-7,63,460;32,72,492;146,32,527;150,32,557;166,32,558;135,32,557;123,32,556;122,32,544;133,32,544;122,33,530;132,32,530;33,22,414;27,11,348;16,11,353;75,5,293;-213,13,341;-222,17,351;-233,18,349;-237,18,339;-247,18,341;-245,18,351;-233,17,365;-233,18,387;-261,17,326;-232,4,278;2807=-222,4,270;-207,2,261;-131,5,254;-131,5,239;-131,5,227;-144,5,253;-144,5,238;-157,4,253;-155,5,238;-152,4,219;-141,5,223;11,8,146;-1,8,146;-14,8,146;11,11,132;-1,11,132;-14,11,132;11,14,117;-1,14,117;-14,14,117;11,17,102;-1,17,102;-14,17,102;11,20,87;-1,20,87;-14,20,87;11,20,72;-1,20,72;-11,20,75;10,20,58;-2,20,57;-21,20,70;-15,20,57;-281,17,362;-290,19,351;-281,19,343;-261,17,364;-259,17,342;-238,17,356;-200,6,337;-47,5,287;-52,5,278;-42,5,278;-221,14,343;-225,4,319;-256,17,337;-265,17,343;55,2,128;-206,5,323;-202,3,328;-221,15,348;-216,4,319;56,5,218;104,34,180;78,23,149;256,34,156;259,33,184;282,33,183;261,45,252;261,45,240;261,45,227;261,45,215;261,40,202;278,45,252;278,46,240;278,46,227;282,40,204;292,48,219;102,19,173;102,19,186;60,4,218;288,47,202;247,4,107;247,4,94;262,4,94;262,4,107;279,4,133;291,4,133;304,4,133;345,4,77;331,4,66;345,13,101;344,24,131;289,48,132;266,58,131;268,58,118;319,58,133;286,58,112;304,62,105;273,58,85;256,58,77;256,58,91;256,58,115;256,58,131;247,49,103;-76,20,56;-95,20,56;167,20,51;205,28,6;206,36,32;209,41,51;217,41,49;216,41,55;234,41,55;217,48,27;217,54,9;217,61,-14;217,68,-37;217,68,-60;236,49,27;237,54,8;238,62,-16;239,68,-38;241,68,-63;217,68,-81;250,68,-36;251,68,-15;251,68,14;251,75,24;251,71,35;256,67,52;250,64,62;262,70,66;275,70,66;289,70,66;303,70,66;317,70,66;317,84,80;303,83,80;289,83,80;275,83,80;262,83,80;275,92,93;289,92,93;303,92,93;317,92,93;317,92,116;303,92,116;289,92,116;275,92,116;262,83,128;275,83,128;289,83,128;303,83,128;317,83,128;317,70,142;303,70,142;289,70,142;275,70,142;251,20,61;252,20,49;254,20,37;258,29,36;266,29,37;266,29,49;279,29,49;279,29,37;294,37,49;294,37,37;314,37,49;314,37,37;-124,20,20;-106,33,-23;-115,33,-23;-122,33,-23;-130,33,-23;-129,33,-34;-122,33,-34;-115,33,-34;-106,33,-34;-129,28,-13;-118,26,-14;-112,25,-13;-113,20,-4;163,20,50;107,22,-64;69,19,48;62,19,52;66,19,62;52,19,56;72,19,61;37,19,59;31,19,53;284,66,-72;284,88,-51;284,88,-46;284,6,-46;403,6,-37;166,67,-158;166,66,-68;148,66,-68;223,66,-154;234,66,-154;247,66,-154;260,66,-154;273,66,-154;286,66,-154;299,66,-154;312,66,-154;325,66,-154;338,66,-154;310,66,-142;326,66,-142;342,66,-142;296,66,-133;296,66,-120;296,66,-107;296,66,-94;296,66,-81;296,66,-72;272,66,-72;272,66,-62;279,66,-62;302,66,-35;283,66,-35;261,66,-36;261,66,-53;302,66,-62;293,82,-45;270,82,-45;342,66,-126;342,66,-112;359,66,-126;359,66,-112;374,66,-106;374,66,-84;395,66,-71;418,66,-74;431,70,-81;310,74,-120;326,74,-120;326,79,-104;310,79,-104;310,84,-90;326,84,-90;326,89,-75;310,89,-75;310,94,-60;326,94,-60;326,99,-45;310,99,-45;310,103,-28;326,103,-28;336,91,-76;336,91,-90;349,92,-84;364,91,-76;363,92,-90;349,91,-98;326,103,-18;310,103,-18;310,103,-5;326,103,-5;287,103,-25;287,103,-14;287,103,-2;275,103,0;263,103,0;285,103,12;275,103,12;263,103,12;284,103,26;275,103,26;263,103,26;275,109,-10;275,110,-30;264,110,-30;265,109,-11;264,110,-21;314,133,4;314,135,31;296,122,12;296,122,39;329,69,-184;329,72,-199;365,93,-215;370,85,-240;372,88,-250;374,88,-269;392,88,-271;411,88,-273;430,88,-275;447,88,-276;394,88,-259;413,88,-259;436,88,-259;478,88,-253;487,88,-240;443,101,-288;421,101,-286;400,101,-284;387,101,-283;402,101,-302;384,101,-323;404,117,-316;389,116,-331;384,115,-340;401,116,-358;417,117,-374;432,117,-389;448,117,-405;455,123,-413;461,130,-408;462,130,-381;402,130,-334;417,130,-353;432,130,-372;447,130,-391;417,130,-323;423,131,-333;431,130,-314;485,130,-406;457,130,-356;445,133,-303;444,130,-338;447,130,-332;460,137,-320;461,137,-313;494,138,-345;504,138,-324;496,138,-365;523,138,-316;554,142,-363;535,138,-384;464,130,-295;475,130,-289;514,130,-276;562,130,-300;609,130,-324;613,123,-332;609,112,-340;600,104,-352;599,104,-362;617,104,-372;603,104,-382;-304,66,-65;-396,66,-107;-402,66,-96;-447,68,-103;-422,68,-91;-405,79,-110;-411,79,-110;-424,79,-110;-437,79,-110;-416,79,-102;-407,88,-206;-418,88,-206;-407,88,-219;-418,88,-219;-428,89,-225;-417,89,-233;-415,89,-246;-423,96,-247;-424,96,-235;-431,96,-236;-433,96,-245;-441,103,-233;-436,103,-206;-432,110,-196;-406,110,-196;-194,87,-224;-141,110,-224;-116,118,-224;-117,118,-186;-117,118,-169;-95,118,-166;-87,118,-147;-87,118,-95;-79,118,-86;-103,119,-81;17,148,-83;84,176,-81;99,177,-71;45,161,-71;17,148,-71;-34,125,-71;17,148,-60;17,88,-60;-88,118,-125;-97,127,-103;-97,127,-122;-105,128,-114;-118,127,-114;-113,119,-81;-113,119,-71;-103,119,-71;-454,66,-8;-454,66,6;-365,68,-66;-360,68,-55;-358,68,55;-358,68,73;-378,68,70;-414,63,81;-327,68,-70;-351,68,-69;-317,68,-65;-328,54,-26;-328,36,21;-328,20,77;-350,54,-26;-350,36,21;-350,20,77;-445,42,111;-392,20,111;-392,20,97;-419,25,103;-420,23,154;-420,25,140;-435,41,131;-436,37,157;-460,41,132;-472,47,130;-474,60,112;-449,41,143;-477,48,143;-446,37,160;-462,37,158;-483,37,162;-446,30,172;-464,30,168;-491,30,172;-456,30,165;-429,30,95;-439,37,91;-450,37,86;-464,37,86;-483,37,83;-426,30,85;-414,26,90;-407,26,126;-438,30,79;-458,30,81;-468,30,81;-263,18,159;-263,18,174;-278,18,174;-263,18,189;-278,18,189;-263,18,204;-278,18,204;-263,18,219;-278,18,219;-263,18,234;-278,18,234;-285,18,189;-285,18,204;-285,18,221;-268,18,247;-262,18,245;-268,27,262;-249,27,270;-251,27,253;-282,20,245;-263,30,134;-263,50,88;-238,34,77;-206,34,77;-194,29,63;-269,51,70;-275,51,58;-293,51,52;-312,51,52;-312,69,36;-315,68,5;-308,68,5;-280,74,0;-268,74,0;-251,55,-1;-228,55,-1;-260,45,-52;-260,45,-23;-260,45,3;-259,45,23;-267,51,81;-276,51,74;-287,51,73;-298,51,80;-311,51,80;-306,68,-13;-298,74,4;-285,74,22;-317,68,-26;-339,44,271;-321,44,271;-339,66,253;-397,28,128;-353,73,222;-353,73,213;-353,73,204;-184,28,53;-229,35,50;-227,68,-54;-318,51,45;-307,51,44;-304,52,52;-340,46,256;-331,46,259;-350,46,259;-467,47,125;-471,47,125;-483,47,125;-483,47,130;-477,47,133;-468,47,134;-471,116,-71;-456,116,-71;-441,116,-71;-426,116,-71;-411,116,-71;-396,116,-71;3320=-471,116,-56;-456,116,-56;-441,116,-56;-426,116,-56;-411,116,-56;-396,116,-56;-381,116,-56;3328=-471,116,-41;-456,116,-41;-441,116,-41;-426,116,-41;-411,116,-41;-396,116,-41;-381,116,-41;-366,116,-41;-471,116,-26;-456,116,-26;-441,116,-26;-426,116,-26;-411,116,-26;-396,116,-26;-381,116,-26;-366,116,-26;-471,116,-11;-456,116,-11;-441,116,-11;-426,116,-11;-411,116,-11;-396,116,-11;-381,116,-11;-366,116,-11;-471,116,4;-456,116,4;-441,116,4;-426,116,4;-411,116,4;-396,116,4;-381,116,4;-366,116,4;-471,116,19;-456,116,19;-441,116,19;-426,116,19;-411,116,19;-396,116,19;-381,116,19;-366,116,19;-471,116,34;3370=-441,116,34;-426,116,34;-411,116,34;-396,116,34;-381,116,34;-366,116,34;-471,116,49;-456,116,49;-441,116,49;-426,116,49;-411,116,49;-396,116,49;-381,116,49;-366,116,49;-471,116,64;-456,116,64;-441,116,64;-426,116,64;-411,116,64;-396,116,64;-381,116,64;3392=-463,116,40;-451,116,28;-457,116,33;16,176,-88;-17,176,-179;-39,177,-189;-4,176,-189;-51,184,-210;-29,184,-210;-2,184,-210;-2,184,-224;-34,184,-227;-11,184,-238;-39,194,-241;-38,206,-250;-130,232,-250;-340,134,-250;-340,132,-265;-340,132,-292;-340,132,-301;-340,132,-338;-340,132,-349;-340,132,-380;-20,176,-188;-25,176,-198;10,179,-232;10,179,-208;142,182,-219;125,182,-232;201,162,-199;132,170,-179;132,170,-187;144,169,-182;153,160,-185;163,160,-154;200,160,-162;225,160,-196;147,160,-162;49,229,-408;44,232,-418;23,229,-409;21,232,-418;94,229,-424;140,229,-455;152,231,-450;163,231,-444;173,241,-429;182,241,-422;187,248,-398;187,248,-387;186,256,-368;185,256,-354;184,263,-340;179,263,-329;172,273,-318;163,273,-309;154,279,-295;144,279,-289;131,285,-277;119,285,-278;90,310,-284;34,304,-298;-18,310,-283;-17,313,-270;34,304,-325;35,199,-330;21,192,-300;11,195,-301;-46,195,-303;-86,183,-323;-92,183,-296;-60,183,-305;33,236,-512;-494,52,410;-300,17,343;-324,33,349;-413,50,412;-434,50,407;-380,72,458;-381,72,446;-406,50,387;-320,95,471;-320,95,481;-320,95,491;-320,95,501;-320,95,511;-328,95,471;-328,95,481;-328,95,491;-328,95,501;-328,95,511;-328,95,521;-336,95,471;-336,95,481;-336,95,491;-336,95,501;-336,95,511;-336,95,521;-344,95,471;-344,95,481;-344,95,491;-344,95,501;-344,95,511;-344,95,521;-352,95,471;-352,95,481;-352,95,491;-352,95,501;-352,95,511;-352,95,521;-360,95,471;-360,95,481;-360,95,491;-360,95,501;-360,95,511;-360,95,521;-368,95,471;-368,95,481;-368,95,491;-368,95,501;-368,95,511;-376,95,471;-376,95,481;-376,95,491;-376,95,501;-376,95,511;-384,95,471;-384,95,481;-384,95,491;-384,95,501;-392,95,471;-392,95,481;-392,95,491;-392,95,501;-400,95,471;-400,95,481;-400,95,491;-400,95,501;-408,95,471;-408,95,481;-408,95,491;-416,95,471;-416,95,481;-416,95,491;-424,95,471;-424,95,481;-432,95,471;-432,95,481;-344,95,528;-433,109,604;-433,109,594;-433,109,584;-433,109,574;-433,109,564;-433,109,554;-433,109,544;-433,109,534;-433,109,524;-433,109,514;-433,109,504;-433,109,494;-423,109,604;-423,109,594;-423,109,584;-423,109,574;-423,109,564;-423,109,554;-423,109,544;-423,109,534;-423,109,524;-423,109,514;-423,109,504;-413,109,594;-413,109,584;-413,109,574;3568=-413,109,554;-413,109,544;-413,109,534;-413,109,524;-413,109,514;-403,109,584;-403,109,574;3576=-403,109,554;-403,109,544;-403,109,534;-403,109,524;-403,109,514;-393,109,574;3583=-393,109,554;-393,109,544;-393,109,534;-393,109,524;-393,109,514;-383,109,564;-383,109,554;-383,109,544;-383,109,534;-383,109,524;-373,109,554;-373,109,544;-373,109,534;-373,109,524;-363,109,544;-363,109,534;-353,109,534;-413,109,504;-184,72,509;-138,72,499;-178,73,533;-368,81,459;-368,81,449;-483,142,411;-543,123,462;-534,123,462;-525,123,462;-516,123,462;-507,123,462;-498,123,462;-489,123,462;-480,123,462;-471,123,462;-462,123,462;-453,123,462;-444,123,462;-204,17,370;-315,82,415;-285,79,416;-370,88,436;-352,89,431;-334,89,423;-335,88,406;-350,88,411;-371,87,420;-378,81,410;-387,81,395;-393,81,374;-398,92,361;-410,101,349;-394,91,348;-394,90,308;-353,46,350;-458,122,347;131,65,281;142,65,270;114,65,296;152,65,259;121,65,259;127,65,311;146,65,297;129,65,335;173,66,309;175,65,329;157,65,345;165,71,353;182,71,338;192,71,351;177,71,364;197,77,357;183,77,370;204,77,391;216,77,381;221,84,387;209,84,397;236,84,407;228,84,414;242,89,414;234,89,420;252,91,435;158,65,327;276,25251,-715;284,25253,-723;277,25255,-730;271,25257,-725;263,25255,-730;256,25253,-723;264,25251,-714;271,25283,-837;271,25292,-844;258,25285,-846;263,25292,-848;285,25285,-846;280,25292,-848;286,25290,-866;258,25290,-866;271,25292,-866;3681=172,66,-83;74,19,38;3686=-326,66,253;3689=-228,2,266",
Links = "1:1,7,8,2744;2:1,6,7,8;3:1,6,7,8;4:1,6,7,8;5:1,6,7,8;6:1,6,7,8;7:6,7;8:1,7,8,2737,2760;9:1,6,7,8;10:1,6,7,8;11:1,6,7,8;12:1,6,7,8;13:1,6,7,8;14:6,7;15:1,7,8,2730,2753;16:1,6,7,8;17:1,6,7,8;18:1,6,7,8;19:1,6,7,8;20:1,6,7,8;21:6,7;22:1,2740,2741,2746;23:1,8,2740;24:1,7,8;25:1,6,7,8;26:1,6,7,8;27:1,6,7,8;28:6,7;31:1,7,8,2732;32:1,6,7,8;33:1,6,7,8;34:1,6,7,8;35:6,7;38:1,2725,2726,2727,2752,2753;39:1,2726,2751,2752;40:1,2725,2748,2750;41:1,2746,2747,2749;42:2745,2746;43:1,6,7;44:1,6,7,86,95,96;45:1,5,6,7,85,94,95,96;46:1,5,6,7,94,95,96;47:1,5,6,7,94,95,96;48:5,6,94,95,96;49:1,7,2933;50:1,6,7;51:1,5,6,7;52:1,5,6,7;53:1,5,6,7;54:5,6,88,89,90;55:1,6,7;56:1,5,6,7;57:1,5,6,7;58:1,5,6,7;59:1,5,6,7;60:5,6;61:1,6,7;62:1,5,6,7;63:1,5,6,7;64:1,5,6,7;65:1,5,6,7;66:5,6;67:1,6,7;68:1,5,6,7;69:1,5,6,7;70:1,5,6,7;71:1,5,6,7;72:5,6;73:1,6,7;74:1,5,6,7;75:1,5,6,7;76:1,5,6,7;77:1,5,6,7;78:5,6,85;79:1,6,7;80:1,5,6,7;81:1,5,6,7;82:1,5,6,7;83:1,5,6,7;84:5,6,79,83;85:1,6;86:1,6,7;87:1,5,6,7;88:1,5,6,7;89:1,5,6,7;90:5,6,73,77,81;91:1,6;92:1,6,7;93:1,5,6,7;94:1,5,6,7;95:1,5,6,7;96:5,6,71,75;97:1;98:1;99:1;100:1,2805;101:1;102:69;103:1,9,10,2357,2358,2359;104:1,8,9,10,2357,2358,2359;105:1,8,9,10,2357,2358,2359;106:1,8,9,10,2357,2358,2359;107:1,8,9,10,2357,2358,2359;108:1,8,9,10,2357,2358,2359;109:1,8,9,10,2357,2358,2359;110:8,9,2357,2358,2879;112:1,9,10;113:1,8,9,10;114:1,8,9,10;115:1,8,9,10;116:1,8,9,10;117:1,8,9,10;118:1,8,9,10;119:8,9;121:1,9,10;122:1,8,9,10;123:1,8,9,10;124:1,8,9,10;125:1,8,9,10;126:1,8,9,10;127:1,8,9,10,3555;128:8,9;130:1,9,10;131:1,8,9,10;132:1,8,9,10;133:1,8,9,10;134:1,8,9,10;135:1,8,9;136:1,8,3546;137:3545;139:1;140:1;141:1;142:1;143:1;146:1,2837,2841;147:2836,2840;148:1,5,6,2403,2404,2405,2832;149:4,5,2403,2404,2405,2819;151:1,5,6,2395,2404;152:4,5,2394,2403,3145;153:1,5,6,2240,2398,2399,2400,2827;154:1,4,5,6,2814;155:1,4,5,6,2813;156:1,4,5,6;157:4,5,2398;158:1,2234,2235,2236,2822;159:1,2234,2235,2236;160:1,2234,2235,2236;161:1,2234,2235,2244,2742;162:2234,2741;163:1,4,5;164:1,3,4,5;165:1,3,4,2739;166:3,2738;167:1,4,5;168:1,3,4,5;169:3,4,5,2735;171:1;172:1;173:1;176:1,4,5;177:1,3,4,5;178:3,4;179:1,4,5;180:1,3,4,5;181:1,3,4,5;182:3,4;183:1,5;184:1,4,5;185:1,3,4,5;186:3,4;188:1,4,5;189:1,3,4,5;190:3,4;192:1,4,5;193:1,3,4,5;194:3,4;195:1;196:1;197:1,2707;199:1,8,9,2529;200:1,7,8,9;201:1,7,8,9;202:1,7,8,9;203:1,7,8,9;204:1,7,8,9;205:1,7,8,9;206:7,8;207:1,8,9,2521;208:1,7,8,9;209:1,7,8,9;210:1,7,8,9;211:1,7,8,9;212:1,7,8,9;213:1,7,8,9;214:7,8;215:1,8,9;216:1,7,8,9;217:1,7,8,9;218:1,7,8,9;219:1,7,8,9;220:1,7,8,9;221:1,7,8,9;222:7,8;223:1,8,9;224:1,7,8,9;225:1,7,8,9;226:1,7,8,9;227:1,7,8,9;228:1,7,8,9;229:1,7,8,9;230:7,8;231:1,8,9;232:1,7,8,9;233:1,7,8,9;234:1,7,8,9;235:1,7,8,9;236:1,7,8,9;237:1,7,8,9;238:7,8;239:1,8,9;240:1,7,8,9;241:1,7,8,9;242:1,7,8,9;243:1,7,8,9;244:1,7,8,9;245:1,7,8,9;246:7,8;247:1,8,9;248:1,7,8,9;249:1,7,8,9;250:1,7,8,9;251:1,7,8,9;252:1,7,8,9;253:1,7,8,9;254:7,8;255:1,8,9,2472;256:1,7,8,9,2471;257:1,7,8,9;258:1,7,8,9;259:1,7,8,9;260:1,7,8,9;261:1,7,8,9;262:7,8;263:1,8,9,2464;264:1,7,8,9,2463;265:1,7,8,9;266:1,7,8,9;267:1,7,8,9;268:1,7,8,9;269:1,7,8,9;270:7,8;271:1;272:1;273:1;274:1;275:1;276:1;277:1;279:1,5,6;280:1,4,5,6;281:1,4,5,6;282:1,4,5,6;283:4,5,2078,2080;284:1,5,6;285:1,4,5,6;286:1,4,5,6;287:1,4,5,6;288:4,5,2073,2075,2566;289:1,5,6;290:1,4,5,6;291:1,4,5,6;292:1,4,5,6;293:4,5,2070,2561;294:1,5,6;295:1,4,5,6;296:1,4,5,6;297:1,4,5,6;298:4,5,2556;299:1,5,6;300:1,4,5,6;301:1,4,5,6;302:1,4,5,6;303:4,5;304:1,5,6;305:1,4,5,6;306:1,4,5,6;307:1,4,5,6;308:4,5;309:1,5,6;310:1,4,5,6;311:1,4,5,6;312:1,4,5,6;313:4,5;314:1,5,6;315:1,4,5,6;316:1,4,5,6;317:1,4,5,6;318:4,5;319:1,5,6;320:1,4,5,6;321:1,4,5,6;322:1,4,5,6;323:4,5;324:1,5,6;325:1,4,5,6;326:1,4,5,6;327:1,4,5,6;328:4,5;329:1,5,6;330:1,4,5,6;331:1,4,5,6;332:1,4,5,6;333:4,5;334:1,5,6;335:1,4,5,6;336:1,4,5,6;337:1,4,5,6;338:4,5;339:1,5,6;340:1,4,5,6;341:1,4,5,6;342:1,4,5,6;343:4,5;344:1,5,6;345:1,4,5,6;346:1,4,5,6;347:1,4,5,6;348:4,5;349:1,5,6;350:1,4,5,6;351:1,4,5,6;352:1,4,5,6;353:4,5;354:1,5,6;355:1,4,5,6;356:1,4,5,6;357:1,4,5,6;358:4,5;359:1;360:1,2520;361:1,2518,2519;362:1,2517,2518;363:2516;364:1,4,5,2517;365:1,3,4,5,2516,2517;366:1,3,4,5,2515,2516;367:3,4,2516;368:1,4,5;369:1,3,4,5;370:1,3,4,5;371:3,4,2512,2513;372:1,4,5;373:1,3,4,5,2512;374:1,3,4,5;375:3,4,2509,2510;376:1,4,5;377:1,3,4,5;378:1,3,4,5;379:3,4,2506;380:1,4,5,2507;381:1,3,4,5;382:1,3,4;384:1,2502,2503;385:1;386:1;388:1,3,4;389:1,2,3,4;390:2,3,2502,2504,2506;391:1,3,4;392:1,2,3,4;393:2,3;394:1,3,4;395:1,2,3,4;396:2,3;397:1;398:1;400:1,12,13,1084,1085,1088;401:1,11,12,13,1084;402:1,11,12,13;403:1,11,12,13;404:1,11,12,13;405:1,11,12,13;406:1,11,12,13;407:1,11,12,13,1180;408:1,11,12,13,1179,1180;409:1,11,12,13,1178,1179,1180;410:1,11,12,13,1146,1176,1178,1179;411:11,12,1145,1146,1178,2784;412:1,12,13,1073,1076,1079;413:1,11,12,13;414:1,11,12,13;415:1,11,12,13;416:1,11,12,13;417:1,11,12,13;418:1,11,12,13;419:1,11,12,13;420:1,11,12,13;421:1,11,12,13;422:1,11,12,13;423:11,12,1133,2772,2773,2779;424:1,12,13,1064,1067,1070;425:1,11,12,13;426:1,11,12,13;427:1,11,12,13;428:1,11,12,13;429:1,11,12,13;430:1,11,12,13;431:1,11,12,13;432:1,11,12,13;433:1,11,12,13;434:1,11,12,13;435:11,12,2767;436:1,12,13,1055,1058,1061;437:1,11,12,13;438:1,11,12,13;439:1,11,12,13;440:1,11,12,13;441:1,11,12,13;442:1,11,12,13;443:1,11,12,13;444:1,11,12,13;445:1,11,12,13;446:1,11,12,13;447:11,12,2754;448:1,12,13,1046,1049,1052;449:1,11,12,13;450:1,11,12,13;451:1,11,12,13;452:1,11,12,13;453:1,11,12,13;454:1,11,12,13;455:1,11,12,13;456:1,11,12,13;457:1,11,12,13;458:1,11,12,13;459:11,12,2742,2744;460:1,12,13,1037,1040,1043;461:1,11,12,13;462:1,11,12,13;463:1,11,12,13;464:1,11,12,13;465:1,11,12,13;466:1,11,12,13;467:1,11,12,13;468:1,11,12,13;469:1,11,12,13;470:1,11,12,13;471:11,12,2671,2732;472:1,12,13,1028,1031,1034;473:1,11,12,13;474:1,11,12,13;475:1,11,12,13;476:1,11,12,13;477:1,11,12,13;478:1,11,12,13;479:1,11,12,13;480:1,11,12,13;481:1,11,12,13;482:1,11,12,13;483:11,12,2659;484:1,12,13,1019,1022,1025;485:1,11,12,13;486:1,11,12,13;487:1,11,12,13;488:1,11,12,13;489:1,11,12,13;490:1,11,12,13;491:1,11,12,13;492:1,11,12,13;493:1,11,12,13;494:1,11,12,13;495:11,12,2647;496:1,13,1010,1013,1016;497:1,12,13;498:1,11,12,13;499:1,11,12,13;500:1,11,12;501:1,11,13;502:1,12,13;503:1,11,12,13;504:1,12,13;505:1,11,12,13;506:1,11,12,13;507:11,12;509:1,11,12,13;510:1,11,12,13;511:1,11,12,13;512:11,12;514:1,11,12,13;515:11,12;516:1,11,12,13;517:1,11,12,13;518:1,11,12,13;519:11,12,2756;520:1,12,13,992,994,995;521:1,11,12,13;522:1,11,12,13;523:1,11,12,13;524:1,11,12,13;525:1,11,12,13;526:1,11,12,13;527:1,11,12,13;528:1,11,12,13;529:1,11,12,13;530:1,11,12,13;531:11,12,2744,2768;532:1,12,13,983;533:1,11,12,13;534:1,11,12,13;535:1,11,12,13;536:1,11,12,13;537:1,11,12,13;538:1,11,12,13;539:1,11,12,13;540:1,11,12,13;541:1,11,12,13;542:1,11,12;543:11,12,2732,2756;544:1,12,13;545:1,11,12,13;546:1,11,12,13;547:1,11,12,13;548:1,11,12,13;549:1,11,12,13;550:1,11,12,13;551:1,11,12,13;552:1,11,12,13;553:1,11,12,13;554:1,11,12;555:11;556:1,12,13;557:1,11,12,13;558:1,11,12,13;559:1,11,12,13;560:1,11,12,13;561:1,11,12,13;562:1,11,12,13;563:1,11,12,13;564:1,11,12,13;565:1,11,12,13;566:11,12,13;568:1,12,13;569:1,11,12,13;570:1,11,12,13;571:1,11,12,13;572:1,11,12,13;573:1,11,12,13;574:1,11,12,13;575:1,11,12,13;576:1,11,12,13;577:1,11,12,13;578:1,11,12,13;579:11,12;580:1,12,13;581:1,11,12,13;582:1,11,12,13;583:1,11,12,13;584:1,11,12,13;585:1,11,12,13;586:1,11,12,13;587:1,11,12,13;588:1,11,12,13;589:1,11,12,13;590:1,11,12,13;591:11,12;592:1,12,13;593:1,11,12,13;594:1,11,12,13;595:1,11,12,13;596:1,11,12,13;597:1,11,12,13;598:1,11,12,13;599:1,11,12,13;600:1,11,12,13;601:1,11,12,13;602:1,11,12,13;603:11,12;604:1,12,13;605:1,11,12,13;606:1,11,12,13;607:1,11,12,13;608:1,11,12,13;609:1,11,12,13;610:1,11,12,13;611:1,11,12,13;612:1,11,12,13;613:1,11,12,13;614:1,11,12,13;615:11,12;616:1,12,13;617:1,11,12,13;618:1,11,12,13;619:1,11,12,13;620:1,11,12,13;621:1,11,12,13;622:1,11,12,13;623:1,11,12;624:1,11,13;625:1,12,13;626:1,11,12;627:11;628:1;629:1;630:1;631:1;632:1;633:1;634:1;637:1;640:1,10,11;641:1,9,10,11;642:1,9,10,11;643:1,9,10,11,2217;644:1,9,10,11,2216;645:1,9,10,11;646:1,9,10,11;647:1,9,10,11;648:1,9,10,11;649:9,10;650:1,10,11;651:1,9,10,11;652:1,9,10,11;653:1,9,10,11,2207;654:1,9,10,11,2206;655:1,9,10,11;656:1,9,10,11;657:1,9,10,11;658:1,9,10,11;659:9,10;660:1,10,11;661:1,9,10,11;662:1,9,10,11;663:1,9,10,11;664:1,9,10,11;665:1,9,10,11;666:1,9,10,11;667:1,9,10,11;668:1,9,10,11;669:9,10;670:1,10,11;671:1,9,10,11;672:1,9,10,11;673:1,9,10,11;674:1,9,10,11;675:1,9,10,11;676:1,9,10,11;677:1,9,10,11;678:1,9,10,11;679:9,10;680:1,10,11;681:1,9,10,11;682:1,9,10,11;683:1,9,10,11;684:1,9,10,11;685:1,9,10,11;686:1,9,10,11;687:1,9,10,11;688:1,9,10,11;689:9,10;690:1,10,11;691:1,9,10,11;692:1,9,10,11;693:1,9,10,11;694:1,9,10,11;695:1,9,10,11;696:1,9,10,11;697:1,9,10,11;698:1,9,10,11;699:9,10;700:1,10,11;701:1,9,10,11;702:1,9,10,11;703:1,9,10,11;704:1,9,10,11;705:1,9,10,11;706:1,9,10,11;707:1,9,10,11;708:1,9,10,11;709:9,10;710:1,10,11;711:1,9,10,11;712:1,9,10,11;713:1,9,10,11;714:1,9,10,11;715:1,9,10,11;716:1,9,10,11;717:1,9,10,11;718:1,9,10,11;719:9,10;720:1,10,11;721:1,9,10,11;722:1,9,10,11;723:1,9,10,11;724:1,9,10,11;725:1,9,10,11;726:1,9,10,11;727:1,9,10,11;728:1,9,10;729:9;730:1,10,11;731:1,9,10,11;732:1,9,10,11;733:1,9,10,11;734:1,9,10,11;735:1,9,10,11;736:1,9,10,11;737:1,9,10,11;738:9,10;740:1,10,11;741:1,9,10;742:1,10,11;743:1,9,10,11;744:1,9,10,11;745:1,9,10,11;746:1,9,10,11;747:1,9,10,11;748:9,10;750:1;751:1,9,2111;752:1,8,9,2110;753:1,8,2110;754:1,2109;755:1;756:1;757:1;760:1,2,3,2102;761:1,2,2101,2102,2103;762:1,2,3;763:1,2,2101;764:1,2,3;765:1,2;766:1,2,3;767:1,2;768:1,2,3;769:1,2;770:1,2,3;771:1,2;772:1,2,3;773:1,2;774:1;776:1,2,3;777:1,2,2097,2101;778:1,2,3;779:1,2,2099;780:1,2,3;781:1,2;782:1;786:1,2,3;787:1,2;788:1,2,3;789:1,2;790:1,2,3;791:1,2;792:1;794:1,3,4;795:1,2,3,4;796:2,3;797:1,3;798:1,2,4;799:3;800:3,4;802:3;803:1;804:1;806:1,7,8;807:1,6,7,8;808:1,6,7,8;809:1,6,7,8;810:1,6,7,8;811:1,6,7,8;812:6,7;813:1,7,8;814:1,6,7,8;815:1,6,7,8;816:1,6,7,8;817:1,6,7,8;818:1,6,7,8;819:6,7;820:1,7,8;821:1,6,7,8;822:1,6,7,8;823:1,6,7,8;824:1,6,7,8;825:1,6,7,8;826:6,7;827:1,7,8;828:1,6,7,8;829:1,6,7,8;830:1,6,7,8;831:1,6,7,8;832:1,6,7,8;833:6,7;834:1,7,8;835:1,6,7,8;836:1,6,7,8;837:1,6,7,8;838:1,6,7,8;839:1,6,7,8;840:6,7;841:1,7,8;842:1,6,7,8;843:1,6,7,8;844:1,6,7,8;845:1,6,7,8;846:1,6,7,8;847:6,7;848:1,7,8;849:1,6,7,8;850:1,6,7,8;851:1,6,7,8;852:1,6,7,8;853:1,6,7,8;854:6,7;855:1,7,8;856:1,6,7,8;857:1,6,7,8;858:1,6,7,8;859:1,6,7,8;860:1,6,7,8;861:6,7;862:1;863:1;864:1;865:1,2736;866:1,2735,2736;867:1,2734,2735;868:2733,2734;869:1,4,5,365,376,387,1942;870:1,3,4,5,1940,1941;871:1,3,4,5,1939,1940;872:3,4,1366,1373,1380,1937,1938;873:1,4,5,372,383,394;874:1,3,4,5;875:1,3,4,5;876:3,4,1369,1376;877:1,4,5,379,390,401;878:1,3,4,5;879:1,3,4,5;880:3,4;881:1,4,5,386,397,408;882:1,3,4,5;883:1,3,4,5;884:3,4;885:1,4,5,393,404,415;886:1,3,4,5;887:1,3,4,5;888:3,4;889:1,4,5,400,411,422;890:1,3,4,5;891:1,3,4,5;892:3,4,1381,1388,1395;893:1,4,5,407,418,429;894:1,3,4,5;895:1,3,4,5;896:3,4,1384,1391,1398;897:1,4,5,414,425,1285;898:1,3,4,5;899:1,3,4,5;900:3,4,1387,1394;901:1,4,5,421,1281,1285;902:1,3,4,5;903:1,3,4,5;904:3,4;905:1,4,5,1277,1281,1285;906:1,3,4,5;907:1,3,4,5;908:3,4;909:1,4,5,1277,1281,1285;910:1,3,4,5;911:1,3,4,5;912:3,4;913:1,4,5,1277,1281,1285;914:1,3,4,5;915:1,3,4,5;916:3,4;917:1,4,5,1277,1281,1285;918:1,3,4,5;919:1,3,4,5;920:3,4;921:1,1277,1281,1938;922:1,1937;923:1;925:11,12,2532,2533;929:1,10,11,12,2467,2469;930:1,10,11,12,2466;931:1,10,11,12;932:1,10,11,12;933:1,10,11,12;934:1,10,11,12;935:10,11;936:1,11,12,2521,2522;937:1,10,11,12;938:1,10,11,12;939:1,10,11,12;940:1,10,11,12;941:1,10,11,12;942:1,10,11,12;943:1,10,11,12;944:1,10,11,12;945:1,10,11,12;946:10,11;947:1,11,12,2483,2510,2511;948:1,10,11,12;949:1,10,11,12;950:1,10,11,12;951:1,10,11,12;952:1,10,11,12;953:1,10,11,12;954:1,10,11,12;955:1,10,11,12;956:1,10,11,12;957:10,11;958:1,11,12;959:1,10,11,12;960:1,10,11,12;961:1,10,11,12;962:1,10,11,12;963:1,10,11,12;964:1,10,11,12;965:1,10,11,12;966:1,10,11,12;967:1,10,11,12;968:10,11;969:1,11,12;970:1,10,11,12;971:1,10,11,12;972:1,10,11,12;973:1,10,11,12;974:1,10,11,12;975:1,10,11,12;976:1,10,11,12;977:1,10,11,12;978:1,10,11,12;979:10,11;980:1,11,12;981:1,10,11,12;982:1,10,11,12;983:1,10,11,12;984:1,10,11,12;985:1,10,11,12;986:1,10,11,12;987:1,10,11,12;988:1,10,11,12;989:1,10,11,12;990:10,11,2188,2189;991:1,12;992:1,11,12;993:1,10,11,12;994:1,10,11,12;995:1,10,11,12;996:1,10,11,12;997:1,10,11,12;998:1,10,11,12;999:1,10,11,12;1000:1,10,11,12;1001:10,11,2177,2178;1003:1,12;1004:1,11,12;1005:1,10,11,12;1006:1,10,11,12;1007:1,10,11,12;1008:1,10,11,12;1009:1,10,11,12;1010:1,10,11,12;1011:1,10,11,12;1012:10,11,2166,2167;1015:1;1016:1;1017:1;1018:1;1019:1;1020:1;1021:1;1022:1;1027:1,5,6,7;1028:1,5,6,7;1029:5,6;1030:1,6,7;1031:1,5,6,7;1032:1,5,6,7;1033:1,5,6,7;1034:1,5,6,7;1035:5,6;1036:1,2360;1037:1;1038:1;1039:1;1040:1;1048:1,11,12;1049:1,10,11,12;1050:1,10,11,12;1051:1,10,11,12;1052:1,10,11,12;1053:1,10,11,12;1054:1,10,11,12;1055:1,10,11,12;1056:1,10,11,12;1057:1,10,11,12;1058:10,11;1059:1,11,12;1060:1,10,11,12;1061:1,10,11,12;1062:1,10,11,12;1063:1,10,11,12;1064:1,10,11,12;1065:1,10,11,12;1066:1,10,11,12;1067:1,10,11,12;1068:1,10,11,12;1069:10,11;1070:1,11,12;1071:1,10,11,12;1072:1,10,11,12;1073:1,10,11,12;1074:1,10,11,12;1075:1,10,11,12;1076:1,10,11,12;1077:1,10,11,12;1078:1,10,11,12;1079:1,10,11,12;1080:10,11;1081:1,11,12;1082:1,10,11,12;1083:1,10,11,12;1084:1,10,11,12;1085:1,10,11,12;1086:1,10,11,12;1087:1,10,11,12;1088:1,10,11,12;1089:1,10,11,12;1090:1,10,11,12;1091:10,11;1092:1;1093:1;1094:1;1095:1;1096:1;1097:1;1098:1,12;1099:1,11,12;1100:1,10,11,12;1101:1,10,11,12;1102:10,11,2331;1110:1,11,12;1111:1,10,11,12;1112:1,10,11,12;1113:10,11,2318,2320;1121:1,11,12;1122:1,10,11,12;1123:1,10,11,12;1124:10,11,2307,2309;1132:1,11,12;1133:1,10,11,12;1134:1,10,11,12;1135:10,11,2296,2298;1143:1,10,11,12;1144:1,10,11,12;1145:1,10,11,12;1146:10,11,2285;1147:1,11,12;1148:1,10,11,12;1149:1,10,11,12;1150:1,10,11,12;1151:1,10,11,12;1152:1,10,11,12;1153:1,10,11,12;1154:1,10,11,12;1155:1,10,11,12;1156:1,10,11,12;1157:10,11,2274;1158:1,11,12;1159:1,10,11,12;1160:1,10,11,12;1161:1,10,11,12;1162:1,10,11,12;1163:1,10,11,12;1164:1,10,11,12;1165:1,10,11,12;1166:1,10,11,12;1167:1,10,11,12;1168:10,11;1169:1,11,12;1170:1,10,11,12;1171:1,10,11,12;1172:1,10,11,12;1173:1,10,11,12;1174:1,10,11,12;1175:1,10,11,12;1176:1,10,11,12;1177:1,10,11,12;1178:1,10,11,12;1179:10,11;1180:1,11,12;1181:1,10,11,12;1182:1,10,11,12;1183:1,10,11,12;1184:1,10,11,12;1185:1,10,11,12;1186:1,10,11,12;1187:1,10,11,12;1188:1,10,11,12;1189:1,10,11,12;1190:10,11;1191:1;1192:1;1193:1;1194:1;1195:1;1196:1;1197:1;1198:1;1199:1;1200:1;1202:1,11,12;1203:1,10,11,12;1204:1,10,11,12;1205:1,10,11,12;1206:1,10,11,12;1207:1,10,11,12;1208:1,10,11,12,1508,1509;1209:1,10,11,12,1507,1508,1509;1210:1,10,11,12,1507,1508;1211:10,11,12;1213:1,11,12;1214:1,10,11,12;1215:1,10,11,12;1216:1,10,11,12;1217:1,10,11;1218:1,10;1219:1,12;1220:1,11,12;1221:1,10,11,12;1222:1,10,11,12;1223:10,11;1224:1,11,12;1225:1,10,11,12;1226:1,10,11,12;1227:1,10,11,12;1228:10,11,12;1231:1,10,11,12;1232:1,10,11,12;1233:1,10,11,12;1234:10,11;1235:1,11,12;1236:1,10,11,12;1237:1,10,11,12;1238:1,10,11,12;1239:1,10,11,12;1240:1,10,11,12;1241:1,10,11,12;1242:1,10,11,12;1243:1,10,11,12;1244:1,10,11,12;1245:10,11;1246:1,11,12;1247:1,10,11,12;1248:1,10,11,12;1249:1,10,11,12;1250:1,10,11,12;1251:1,10,11,12;1252:1,10,11,12;1253:1,10,11,12;1254:1,10,11,12;1255:1,10,11,12;1256:10,11;1257:1,11,12;1258:1,10,11,12;1259:1,10,11,12;1260:1,10,11,12;1261:1,10,11,12;1262:1,10,11,12;1263:1,10,11,12;1264:1,10,11,12;1265:1,10,11,12;1266:1,10,11,12;1267:10,11;1268:1,11,12;1269:1,10,11,12;1270:1,10,11,12;1271:1,10,11,12;1272:1,10,11,12;1273:1,10,11,12;1274:1,10,11,12;1275:1,10,11,12;1276:1,10,11,12;1277:1,10,11,12;1278:10,11;1279:1,11,12;1280:1,10,11,12;1281:1,10,11;1282:1,12;1283:1,11,12;1284:1,10,11,12;1285:1,10,11,12;1286:1,10,11,12;1287:1,10,11,12;1288:1,10,11,12;1289:10,11;1290:1,11,12;1291:1,10,11,12;1292:10,11,12;1294:1,10,11,12;1295:1,10,11,12;1296:1,10,11,12;1297:1,10,11,12;1298:1,10,11,12;1299:1,10,11,12;1300:10,11;1301:1,11,12;1302:1,10,11,12;1303:1,10,11,12;1304:1,10,11,12;1305:1,10,11,12;1306:1,10,11,12;1307:1,10,11,12;1308:1,10,11,12;1309:1,10,11,12;1310:1,10,11,12;1311:10,11;1312:1;1313:1;1314:1;1315:1;1316:1;1317:1;1318:1;1319:1,860,861,1501;1320:1,859,860,861;1321:1,859,860,861;1322:859,860;1323:1,11,12,2284,2285,2286;1324:1,10,11,12;1325:1,10,11,12;1326:1,10,11,12;1327:1,10,11,12;1328:1,10,11,12;1329:1,10,11,12;1330:1,10,11,12;1331:1,10,11,12;1332:1,10,11,12;1333:10,11;1334:1,11,12,2274,2275,2276,2277;1335:1,10,11,12;1336:1,10,11,12;1337:1,10,11,12;1338:1,10,11,12;1339:1,10,11,12;1340:1,10,11,12;1341:1,10,11,12;1342:1,10,11,12;1343:1,10,11,12;1344:10,11;1345:1,11,12,2265,2266,2267;1346:1,10,11,12;1347:1,10,11,12;1348:1,10,11,12;1349:1,10,11,12;1350:1,10,11,12;1351:1,10,11,12;1352:1,10,11,12;1353:1,10,11,12;1354:1,10,11,12;1355:10,11;1356:1,11,12,2255,2256,2257,2258;1357:1,10,11,12;1358:1,10,11,12;1359:1,10,11,12;1360:1,10,11,12;1361:1,10,11,12;1362:1,10,11,12;1363:1,10,11,12;1364:1,10,11,12;1365:1,10,11,12;1366:10,11;1367:1,11,12,2245,2246,2247,2248;1368:1,10,11,12;1369:1,10,11,12;1370:1,10,11,12;1371:1,10,11,12;1372:1,10,11,12;1373:1,10,11,12;1374:1,10,11,12;1375:1,10,11,12;1376:1,10,11,12;1377:10,11;1378:1,11,12,2236,2237,2238,2239;1379:1,10,11,12;1380:1,10,11,12;1381:1,10,11,12;1382:1,10,11,12;1383:1,10,11,12;1384:1,10,11,12;1385:1,10,11,12;1386:1,10,11,12;1387:1,10,11,12;1388:10,11;1389:1,11,12,2226,2227,2228,2229;1390:1,10,11,12;1391:1,10,11,12;1392:1,10,11,12;1393:1,10,11,12;1394:1,10,11,12;1395:1,10,11,12;1396:1,10,11,12;1397:1,10,11,12;1398:1,10,11,12;1399:10,11;1400:1,2217,2218;1401:1;1402:1;1403:1;1404:1;1405:1;1406:1;1407:1;1408:1;1409:1;1411:1,8,9;1412:1,7,8,9;1413:1,7,8,9;1414:1,7,8,9;1415:1,7,8,9;1416:1,7,8,9;1417:1,7,8,9;1418:7,8;1419:1,8,9;1420:1,7,8,9;1421:1,7,8,9;1422:1,7,8,9;1423:1,7,8,9;1424:1,7,8,9;1425:1,7,8,9;1426:7,8;1427:1,8;1428:1,7,9;1429:1,8,9;1430:1,7,8,9;1431:1,7,8;1432:1,7;1433:1,9;1434:8;1435:8,9;1437:1,7,8,2169;1438:1,7,2168;1439:9,2167;1442:7,8;1443:1,8,9;1444:1,7,8,9;1445:7,8,2161;1448:1,8,9,2158;1449:1,7,8,9;1450:7,8;1451:1,8,9;1452:1,7,8,9;1453:7,8,9,2153;1456:1,7,8,9,2150;1457:1,7,8,9;1458:7,8;1459:1,8,9;1460:1,7,8,9;1461:1,7,8,9,2145;1462:1,7,8,9,2144;1463:1,7,8,9,2143;1464:1,7,8,9,2142;1465:1,7,8,9;1466:7,8;1467:1,8,9;1468:1,7,8,9;1469:1,7,8,9;1470:1,7,8,9;1471:1,7,8,9;1472:1,7,8,9;1473:1,7,8,9;1474:7,8;1475:1;1476:1;1477:1;1478:1;1479:1;1480:1;1481:1;1483:1,3,4;1484:1,2,3,4;1485:2,3;1486:1,3,4;1487:1,2,3,4;1488:2,3;1489:1,3,4;1490:1,2,3,4;1491:2,3;1492:1,3,4;1493:1,2,3,4;1494:2,3;1495:1,3,4;1496:1,2,3,4;1497:2,3;1498:1,3,4;1499:1,2,3,4;1500:2,3;1501:1,3,4;1502:1,2,3,4;1503:2,3;1504:1,3,4;1505:1,2,3,4;1506:2,3;1507:1,3,4;1508:1,2,3,4;1509:2,3;1510:1,3,4;1511:1,2,3,4;1512:2,3;1513:1;1514:1,1653;1515:1652;1517:1,9,10,11;1518:1,9,10,11;1519:1,9,10,11;1520:1,9,10,11,1673,1674;1521:1,9,10,11,1672,1673;1522:1,9,10,11;1523:9,10,11;1526:1,10,11;1527:1,9,10,11;1528:1,9,10,11;1529:1,9,10,11;1530:1,9,10,11;1531:1,9,10,11;1532:1,9,10,11;1533:1,9,10,11;1534:9,10,11;1536:1,10,11;1537:1,9,10,11;1538:1,9,10,11;1539:1,9,10,11;1540:1,9,10,11;1541:1,9,10,11;1542:1,9,10,11;1543:1,9,10,11;1544:1,9,10,11;1545:9,10;1546:1,10,11;1547:1,9,10,11;1548:1,9,10,11;1549:1,9,10,11;1550:1,9,10,11;1551:1,9,10,11;1552:1,9,10,11;1553:1,9,10,11;1554:1,9,10,11;1555:9,10;1556:1,1639;1557:1,1638;1558:1;1559:1;1560:1;1561:1;1562:1;1563:1;1564:1;1566:1,3,4;1567:1,2,3,4;1568:2,3;1569:1,4,1576;1570:1,3,4;1571:2,3;1573:1,3,4,1572;1574:2,3;1576:1,4,1569,1570;1577:3;1580:3,1566;1583:2,3,1561,1563;1585:1,2,3,4,1558,1559;1586:2,3;1587:1,1556;1588:1;1590:1,2,3;1591:1,2;1592:1,2,3;1593:1,2;1594:1,2,3;1595:1,2;1596:1,2,3;1597:1,2;1598:1,2,3;1599:1,2;1600:1,2,3,14;1601:1,2;1602:1,2,3,11,12,21;1603:1,2,11;1604:1,10,18,19;1605:18;1606:1,9,10,1551,1552;1607:1,8,9,10,1550,1551;1608:1,8,9,10,1544,1546,1549,1550;1609:1,8,9,10,1543,1545,1546,1549;1610:1,8,9,10;1611:1,8,9,10;1612:1,8,9,10;1613:1,8,9,10;1614:8,9;1615:1;1616:1;1617:1;1618:1;1619:1;1620:1;1621:1;1622:1;1624:1,4,5;1625:1,3,4,5;1626:1,3,4,5;1627:3,4,14;1628:1,4,5;1629:1,3,4,5;1630:1,3,4,5;1631:3,4,5,15;1632:1,1531;1633:1,1530;1634:1,1529,1530;1635:6,16,1529;1636:1,5;1637:1,4;1638:1,6;1639:1,5,6;1640:4,5;1641:5;1644:1,5,6;1645:4,5;1646:5,6,1519;1649:1,6;1650:5;1651:1,5,6,1514,1515;1652:4,5,6;1655:4,5;1656:1,5,6,1509,1510;1657:1,4,5,6;1658:1,4,5,6;1659:1,4,5,6;1660:4,5;1661:1,1505;1662:1;1663:1;1664:1;1667:1,4;1668:1;1669:6;1671:5;1675:5;1676:5,6;1680:4,5;1681:1,5,6;1682:1,4,5,6;1683:1,4,5,6;1684:1,4,5,6;1685:4,5;1686:1,5,6;1687:1,4,5,6;1688:1,4,5,6;1689:1,4,5,6;1690:4,5;1691:1,1502;1692:1,1501,1502;1693:1,1500,1501;1694:1,1500;1695:1499;1696:1,7,8;1697:1,6,7,8;1698:1,6,7,8;1699:1,6,7,8;1700:1,6,7,8;1701:1,6,7,8;1702:6,7;1703:1,7,8;1704:1,6,7,8;1705:1,6,7,8;1706:1,6,7,8;1707:1,6,7,8;1708:1,6,7,8;1709:6,7,1289;1710:1,7,8;1711:1,6,7,8;1712:1,6,7,8;1713:1,6,7,8;1714:1,6,7,8;1715:1,6,7,8;1716:6,7,1282,1283;1717:1,7,8;1718:1,6,7,8;1719:1,6,7,8;1720:1,6,7,8;1721:1,6,7,8;1722:1,6,7,8;1723:6,7,1275,1276,1277;1724:1,7,8;1725:1,6,7,8;1726:1,6,7,8;1727:1,6,7,8;1728:1,6,7,8;1729:1,6,7,8;1730:6,7,1269,1270,1271;1731:1,7,8;1732:1,6,7,8;1733:1,6,7,8;1734:1,6,7,8;1735:1,6,7,8;1736:1,6,7,8;1737:6,7,1263,1264,1265;1738:1,7,8;1739:1,6,7,8;1740:1,6,7,8;1741:1,6,7,8;1742:1,6,7,8;1743:1,6,7,8;1744:6,7,1257,1258,1259;1745:1,7,8;1746:1,6,7,8;1747:1,6,7,8;1748:1,6,7,8;1749:1,6,7,8;1750:1,6,7,8;1751:6,7,1251,1252,1253;1752:1,7,8;1753:1,6,7,8;1754:1,6,7,8;1755:1,6,7,8;1756:1,6,7,8;1757:1,6,7,8;1758:6,7,1245,1246,1247;1759:1;1760:1;1761:1;1762:1,1319;1763:1,1317,1318;1764:1,1316;1765:1239,1240;1766:1,5,6;1767:1,4,5,6;1768:1,4,5,6;1769:1,4,5,6;1770:4,5,1227;1771:1,5,6;1772:1,4,5,6;1773:1,4,5,6;1774:1,4,5,6;1775:4,5,1221,1222;1776:1,5,6;1777:1,4,5,6;1778:1,4,5,6;1779:1,4,5,6;1780:4,5,1216,1217;1781:1,5,6,1214;1782:1,4,5,6;1783:1,4,5,6;1784:1,4,5,6;1785:4,5,1211,1212,1896;1786:1;1787:1,5,6;1788:1,4,5,6;1789:1,4,5,6;1790:4,5,1891;1792:1,5,6;1793:1,4,5,6;1794:1,4,5,6;1795:4,5;1797:1,4,5,6;1798:1,4,5,6;1799:1,4,5,6;1800:4,5,1121;1801:1,5,6,1197,1198;1802:1,4,5,6;1803:1,4,5,6;1804:1,4,5,6;1805:4,5,1115,1116;1806:1,5,6,1192,1193,1194;1807:1,4,5,6;1808:1,4,5,6;1809:1,4,5,6;1810:4,5,1105,1110,1111;1811:1,5,6,1188,1189,1190;1812:1,4,5,6;1813:1,4,5,6;1814:1,4,5,6;1815:4,5,1100,1105;1816:1,5,6,1184,1185,1186;1817:1,4,5,6;1818:1,4,5,6;1819:1,4,5,6;1820:4,5,1197,1203;1821:1,5,6,1180,1181,1182;1822:1,4,5,6;1823:1,4,5,6;1824:1,4,5,6;1825:4,5,1192,1198;1826:1,1176,1177,1178,1182,1185;1827:1,1184,1185;1828:1,1184,1185;1829:1,1184,1185;1830:1160,1184,1185,1187;1831:1,7,8,1381;1832:1,6,7,8,1379,1380;1833:6,7,8,1378;1838:1,7,8,1374;1839:1,6,7,8,1372,1373;1840:1,6,7,8,1371;1841:1,6,7,8;1842:1,6,7,8;1843:1,6,7,8;1844:6,7;1845:1,7,8,1364;1846:1,6,7,8;1847:1,6,7,8;1848:1,6,7,8;1849:1,6,7,8;1850:1,6,7,8;1851:6,7;1852:1,7,8,1354,1357;1853:1,6,7,8;1854:1,6,7,8;1855:1,6,7,8;1856:1,6,7,8;1857:1,6,7,8;1858:6,7;1859:1,7,8,1347,1350;1860:1,6,7,8;1861:1,6,7,8;1862:1,6,7,8;1863:1,6,7,8;1864:1,6,7,8;1865:6,7;1866:1,7,8,1340;1867:1,6,7,8;1868:1,6,7,8;1869:1,6,7,8;1870:1,6,7,8;1871:1,6,7,8;1872:6,7;1873:1,7,8;1874:1,6,7,8;1875:1,6,7,8;1876:1,6,7,8;1877:1,6,7,8;1878:1,6,7,8;1879:6,7;1880:1,7,8;1881:1,6,7,8;1882:1,6,7,8;1883:1,6,7,8;1884:1,6,7,8;1885:1,6,7,8;1886:6,7;1887:1,7,8;1888:1,6,7,8;1889:1,6,7,8;1890:1,6,7,8;1891:1,6,7,8;1892:1,6,7,8;1893:6,7,1350,1359;1894:1;1895:1;1896:1;1897:1;1898:1;1899:1,1342;1900:1341,1342,1343;1906:1,5,6;1907:1,4,5,6;1908:1,4,5,6;1909:1,4,5,6;1910:4,5;1911:1,5,6;1912:1,4,5,6;1913:1,4,5,6;1914:1,4,5,6;1915:4,5,37;1916:1,5,6;1917:1,4,5,6;1918:1,4,5,6;1919:1,4,5,6;1920:4,5;1921:1,5,6;1922:1,4,5,6;1923:1,4,5,6;1924:1,4,5,6;1925:4,5;1926:1,5,6;1927:1,4,5,6;1928:1,4,5,6;1929:1,4,5,6;1930:4,5;1931:1;1932:1,1321,1322;1933:1,1320,1321;1934:1,1319,1320;1936:1,4;1937:1;1938:1,5;1939:4;1940:4,5;1943:3,4;1944:1,4,5;1945:1,3,4,5;1946:1,3,4,5;1947:3,4;1948:1,4,5;1949:1,3,4,5;1950:1,3,4,5;1951:3,4;1952:1,4,5;1953:1,3,4,5;1954:1,3,4,5;1955:3,4;1956:1,5,1334,1349;1957:1,4,5;1958:1,3,4,5;1959:3,4;1961:1,4,5,1329,1344;1962:1,3,4,5;1963:3,4;1965:1,4,5,1325,1326,1339;1966:1,3,4,5;1967:3,4;1969:1,4,5,1322;1970:1,3,4,5;1971:3,4;1973:1,4,5,1318;1974:1,3,4,5;1975:3,4;1977:1;1978:1;1980:1,2;1981:1;1982:2,3;1984:1,2,3;1985:1,2;1986:1,2,3;1987:1,2;1988:1,2,3;1989:1,2;1990:1,2,3;1991:1,2;1992:1,2,3;1993:1,2,1473;1994:1,2,3;1995:1,2,847,1471;1996:1,808;1997:807,845;1998:1,7,8;1999:6,7;2005:1,7,8;2006:6,7;2010:1,7,8;2011:6,7;2012:1,7,8;2013:6,7;2017:1,6,7,1275;2018:6,1274;2019:1,7,8;2020:1,6,7,8;2021:1,6,7,8;2022:1,6,7,8;2023:1,6,7,8;2024:6,7,1268;2026:1,7,8;2027:1,6,7,8;2028:1,6,7,8;2029:1,6,7,8;2030:1,6,7,8;2031:6,7,1261,1655;2033:1,7,8;2034:1,6,7,8;2035:1,6,7,8;2036:1,6,7,8;2037:1,6,7,8;2038:6,7;2039:7,1647;2040:1;2041:1;2042:1;2043:1;2044:1;2045:1;2047:1,4,5;2048:1,3,4,5,57;2049:1,3,4,5,56,57;2050:3,4,55,56,57;2051:1,4,5;2052:1,3,4,5;2053:1,3,4;2054:3;2055:1,4,5;2056:1,3,4,5;2057:3,4,5;2059:1,4,5,1409;2060:1,3,4,5;2061:1,3,4,5;2062:3,4;2063:1,4,5;2064:1,3,4,5;2065:1,3,4,5;2066:3,4;2067:1,4,5;2068:1,3,4,5;2069:1,3,4,5;2070:3,4;2071:1;2072:1;2073:1;2075:1,3,4;2076:1,2,3,4;2077:2,3;2078:1,3,4;2079:1,2,3,1386;2080:2,40,1385;2081:1,3,4;2082:2,3,1383;2084:1,3,4;2085:2,3,1380;2087:1,3,4;2088:2,3,1377;2090:1,3,4;2091:2,3;2093:1,3,4;2094:2,3,1375;2096:1,3,4;2097:2,3,1372;2099:1,4,1373;2100:3,1368,1369,1372;2103:2,3,4,1365,1369;2105:1,1367;2106:1,1362,1366;2107:1361;2120:1,1345;2121:1;2122:1;2123:1;2124:1;2125:1;2126:1;2127:1;2128:1;2129:1;2130:1;2144:1,4,5;2145:1,3,4,5;2146:1,3,4,5;2147:3,4;2148:1,4,5,1322,1323;2149:1,3,4,5;2150:1,3,4,5;2151:3,4;2152:1,4,5;2153:1,3,4,5;2154:1,3,4,5;2155:3,4;2156:1;2157:1,1313,1314;2158:1,1312,1313;2159:1311,1312;2168:1,2,3,4,1436,1437;2169:2,3,1435,1436;2170:1,3,4;2171:1,2,3,4;2172:2,3;2173:1,3,4,1447;2174:1,2,3,4;2175:2,3;2176:1,1444;2177:1;2179:1,4,5,640,641;2180:1,3,4,5;2181:1,3,4,5;2182:3,4;2183:1,4,5,635,636;2184:1,3,4,5;2185:1,3,4,5;2186:3,4;2187:1,4,5,631,632;2188:1,3,4,5;2189:1,3,4,5;2190:3,4;2191:1,4,5,171,173;2192:1,3,4,5;2193:1,3,4,5;2194:3,4;2195:1,4,5,167,169,171;2196:1,3,4,5;2197:1,3,4,5;2198:3,4;2199:1,165,167;2200:1;2201:1;2203:1,7,8,155,605;2204:1,6,7,8,154,155,604;2205:1,6,7,8,150,153,154,155;2206:1,6,7,8,152,153,154;2207:1,6,7,8,150,152,153,648,649;2208:6,7,152,638,648;2210:1,7,8;2211:1,6,7,8;2212:1,6,7,8;2213:1,6,7,8;2214:1,6,7,8;2215:6,7,631;2218:1,6,7,8;2219:1,6,7,8;2220:1,6,7,8;2221:1,6,7,8;2222:6,7;2224:1,7,8,588;2225:1,6,7,8;2226:1,6,7,8;2227:1,6,7,8;2228:1,6,7,8;2229:6,7;2231:1,7,8,581,583;2232:1,6,7,8;2233:1,6,7,8;2234:1,6,7,8;2235:1,6,7,8;2236:6,7;2238:1,7,8,571,574;2239:1,6,7,8;2240:1,6,7,8;2241:1,6,7,8;2242:1,6,7,8;2243:6,7;2245:1,7,8,564;2246:1,6,7,8;2247:1,6,7,8;2248:1,6,7,8;2249:1,6,7,8;2250:6,7;2252:1,7,8;2253:1,6,7,8;2254:1,6,7,8;2255:1,6,7,8;2256:1,6,7,8;2257:6,7;2259:1,8;2260:1,7,8;2261:1,6,7,8;2262:1,6,7,8;2263:1,6,7,8;2264:6,7;2267:1,7,8;2268:1,6,7,8;2269:1,6,7,8;2270:1,6,7,8;2271:6,7;2273:1,7,575;2274:1,6,8,574;2275:1,7,8;2276:1,6,7,8;2277:1,6,7,8;2278:6,7;2280:7,568,569;2282:1,7,8,565;2283:1,6,7,8;2284:1,6,7,8;2285:6,7;2287:7,8,561,562;2289:1,6,7,8,558;2290:1,6,7,8;2291:1,6,7,8;2292:6,7;2294:1,8,555;2295:1,7,8,554;2296:1,6,7,8;2297:1,6,7,8;2298:1,6,7,8;2299:6,7;2302:1,7,8;2303:1,6,7,8;2304:1,6,7,8;2305:1,6,7,8;2306:6,7;2309:1,6,7,8;2310:1,6,7,8;2311:1,6,7,8;2312:1,6,7,8;2313:6,7,8;2315:1,7,8;2316:1,6,7,8;2317:1,6,7,8;2318:1,6,7,8;2319:1,6,7;2320:1,6;2322:1,7,8;2323:1,6,7,8;2324:1,6,7,8;2325:1,6,7,8;2326:6,7;2329:1,7,8;2330:1,6,7,8;2331:1,6,7,8;2332:1,6,7,8;2333:6,7;2336:1;2337:1;2338:1,457;2339:1;2343:1,3,4;2344:2,3,4;2346:1,3,4;2347:1,2,3,4;2348:2,3;2349:1,3,4,456;2350:1,2,3,4;2351:2,3;2352:1,3,4,453;2353:1,2,3,4;2354:2,3,497,504;2355:1,3,4,450,452,453;2356:1,2,3,4;2357:2,3,494,501;2358:1,449,450;2359:1;2360:436,490,495,498;2361:1,2,3;2362:1,2;2363:1,3,491;2364:2,490;2366:488;2367:1,7,8;2368:1,6,7,8;2369:1,6,7,8;2370:1,6,7,8;2371:1,4,6,7,8,11,488;2372:1,6,7,8;2373:6,7;2374:1,7,8;2375:1,6,7,8;2376:1,6,7,8;2377:1,6,7,8;2378:1,6,7,8;2379:1,6,7;2380:6;2381:1,494;2382:1,478;2383:1,493;2384:1;2385:1;2388:1,9,10;2389:1,8,9,10;2390:1,8,9,10;2391:1,8,9,10;2392:1,8,9,10,588;2393:1,8,9,10,587;2394:1,8,9,10;2395:1,8,9,10;2396:8,9,506,507;2397:1,9,10;2398:1,8,9,10;2399:1,8,9,10;2400:1,8,9,10;2401:1,8,9,10;2402:1,8,9,10;2403:1,8,9,10;2404:1,8,9,10;2405:8,9,497,498;2406:1,9,10;2407:1,8,9,10;2408:1,8,9,10;2409:1,8,9,10;2410:1,8,9,10;2411:1,8,9,10;2412:1,8,9,10;2413:1,8,9,10;2414:8,9,488;2415:1,9,10;2416:1,8,9,10;2417:1,8,9,10;2418:1,8,9,10;2419:1,8,9,10;2420:1,8,9,10;2421:1,8,9,10;2422:1,8,9,10;2423:8,9,479;2424:1,9,10;2425:1,8,9,10;2426:1,8,9,10;2427:1,8,9,10;2428:1,8,9,10;2429:1,8,9,10;2430:1,8,9,10;2431:1,8,9,10;2432:8,9,470;2433:1,9,10;2434:1,8,9,10;2435:1,8,9,10;2436:1,8,9,10;2437:1,8,9,10;2438:1,8,9,10;2439:1,8,9,10;2440:1,8,9,10;2441:8,9;2442:1,9,10;2443:1,8,9,10;2444:1,8,9,10;2445:1,8,9,10;2446:1,8,9,10;2447:1,8,9,10;2448:1,8,9,10;2449:1,8,9,10;2450:8,9,387,389;2451:1,9,10;2452:1,8,9,10;2453:1,8,9,10;2454:1,8,9,10;2455:1,8,9,10;2456:1,8,9,10;2457:1,8,9,10;2458:1,8,9,10;2459:8,9,377,378,380;2460:1;2461:1;2462:1;2463:1;2464:1;2465:1;2466:1;2467:1;2468:368,369;2470:1,5,6,7;2471:5,6,7;2473:1,6,7;2474:5,6;2475:1,6,7;2476:1,5,6,7;2477:1,5,6,7;2478:1,5,6,7;2479:1,5,6,7;2480:5,6;2481:1,6,7;2482:1,5,6,7;2483:1,5,6,7;2484:1,5,6,7;2485:1,5,6;2486:5;2487:1,1150,1154;2488:1,1149,1151,1152,1153,1175;2489:1,1148,1150,1151,1152;2490:1,1149;2491:1148;2493:1,9,10;2494:1,8,9,10;2495:1,8,9,10;2496:1,8,9,10;2497:1,8,9,10;2498:1,8,9,10;2499:1,8,9,10;2500:1,8,9,10;2501:8,9;2502:1,9,10;2503:1,8,9,10;2504:1,8,9,10;2505:1,8,9,10;2506:1,8,9,10;2507:1,8,9,10;2508:1,8,9,10;2509:1,8,9,10;2510:8,9;2511:1,9,10;2512:1,8,9,10;2513:1,8,9,10;2514:1,8,9,10;2515:1,8,9,10;2516:1,8,9,10;2517:1,8,9,10;2518:1,8,9,10;2519:8,9;2520:1,9,10;2521:1,8,9,10;2522:1,8,9,10;2523:1,8,9,10;2524:1,8,9,10;2525:1,8,9,10;2526:1,8,9,10;2527:1,8,9,10;2528:8,9;2529:1,9,10;2530:1,8,9,10;2531:1,8,9,10;2532:1,8,9,10;2533:1,8,9,10;2534:1,8,9,10;2535:1,8,9,10;2536:1,8,9,10;2537:8,9;2538:1,9,10;2539:1,8,9,10;2540:1,8,9,10;2541:1,8,9,10;2542:1,8,9,10;2543:1,8,9,10;2544:1,8,9,10;2545:1,8,9,10;2546:8,9;2547:1;2548:1;2549:1;2550:1;2551:1;2552:1;2553:1;2554:1;2556:1,8,9,526;2557:1,7,8,9,525;2558:1,7,8,9,524;2559:1,7,8,9;2560:1,7,8,9;2561:1,7,8,9;2562:1,7,8,9;2563:7,8;2564:1,8,9;2565:1,7,8,9;2566:1,7,8,9;2567:1,7,8,9;2568:1,7,8,9;2569:1,7,8,9;2570:1,7,8,9;2571:7,8;2572:1,8,9;2573:1,7,8,9;2574:1,7,8,9;2575:1,7,8,9;2576:1,7,8,9;2577:1,7,8,9;2578:1,7,8,9;2579:7,8;2580:1,8,9;2581:1,7,8,9;2582:1,7,8,9;2583:1,7,8,9;2584:1,7,8,9;2585:1,7,8,9;2586:1,7,8,9;2587:7,8;2588:1,8,9;2589:1,7,8,9;2590:1,7,8,9;2591:1,7,8,9;2592:1,7,8,9;2593:1,7,8,9;2594:1,7,8,9;2595:7,8;2596:1,8,9;2597:1,7,8,9;2598:1,7,8,9;2599:1,7,8,9;2600:1,7,8,9;2601:1,7,8,9;2602:1,7,8,9;2603:7,8;2604:1,8,9;2605:1,7,8,9;2606:1,7,8,9;2607:1,7,8,9;2608:1,7,8,9;2609:1,7,8,9;2610:1,7,8,9;2611:7,8;2612:1;2613:1;2614:1;2615:1;2616:1;2617:1;2618:1;2620:1,15,16;2621:1,14,15,16;2622:1,14,15,16;2623:1,14,15,16;2624:1,14,15,16;2625:1,14,15,16;2626:1,14,15,16;2627:1,14,15,16;2628:1,14,15,16;2629:1,14,15,16;2630:1,14,15,16;2631:1,14,15,16;2632:1,14,15,16;2633:14,15,16;2635:1,15,16;2636:1,14,15,16;2637:1,14,15,16;2638:1,14,15,16;2639:1,14,15,16;2640:1,14,15,16;2641:1,14,15,16;2642:1,14,15,16;2643:1,14,15,16;2644:1,14,15,16;2645:1,14,15,16;2646:1,14,15,16;2647:1,14,15,16;2648:1,14,15,16;2649:14,15,158,1040;2650:1,15,16;2651:1,14,15,16;2652:1,14,15,16;2653:1,14,15,16;2654:1,14,15,16;2655:1,14,15,16;2656:1,14,15,16;2657:1,14,15,16;2658:1,14,15,16;2659:1,14,15,16;2660:1,14,15,16;2661:1,14,15,16;2662:1,14,15,16;2663:1,14,15,16;2664:14,15,143,144,1025;2665:1,15,16;2666:1,14,15,16;2667:1,14,15,16;2668:1,14,15,16;2669:1,14,15,16;2670:1,14,15,16;2671:1,14,15,16;2672:1,14,15,16;2673:1,14,15,16;2674:1,14,15,16;2675:1,14,15,16;2676:1,14,15,16;2677:1,14,15,16;2678:1,14,15,16;2679:14,15,128,129;2680:1,15,16;2681:1,14,15,16;2682:1,14,15,16;2683:1,14,15,16;2684:1,14,15,16;2685:1,14,15,16;2686:1,14,15,16;2687:1,14,15,16;2688:1,14,15,16;2689:1,14,15,16;2690:1,14,15,16;2691:1,14,15,16;2692:1,14,15,16;2693:1,14,15,16;2694:14,15;2695:1,15,16;2696:1,14,15,16;2697:1,14,15,16;2698:1,14,15,16;2699:1,14,15,16;2700:1,14,15,16;2701:1,14,15,16;2702:1,14,15,16;2703:1,14,15,16;2704:1,14,15,16;2705:1,14,15,16;2706:1,14,15,16;2707:1,14,15,16;2708:1,14,15,16;2709:14,15;2710:1;2711:1;2712:1;2713:1;2714:1;2715:1;2716:1;2717:1;2718:1;2719:1;2720:1;2721:1;2722:1;2723:1;2725:79,115,118;2726:350,351;2730:1,4,6,8,9;2731:7,8;2732:1;2733:1,2;2734:1,5;2735:1;2736:1,3;2737:1,2;2738:1,6;2741:1;2743:1,2,3;2744:1,2;2745:1,23;2746:0,21,22;2747:1,5;2748:1,3,4;2749:2;2750:1,4,5;2751:1,2,3,4;2752:1,2;2753:1;2754:1;2755:11;2756:1,3;2757:1;2758:1,2,3;2759:1,2;2760:1,7;2761:1,6;2762:1,5,6;2763:1,3;2764:1,26,27;2765:18,25,26;2767:1;2769:1,14;2770:1,15;2771:1,14;2772:1;2773:1;2774:1;2775:1;2776:1;2778:1,4;2779:1,3;2780:2;2783:1,6,8;2784:1,5,7;2785:1;2786:1,3;2787:1;2788:1,2;2789:1;2790:1;2796:1,54,59,823;2797:1,5,48,53,822;2798:1,2,3,46,47,59,821;2799:1,2;2800:1,44;2801:1,42,43,44;2802:1,41,43,817;2804:38,40,48,49;2805:2,884;2807:1,882;2809:1,3,4;2810:1,2,3,7;2811:2,6;2812:1,2,3;2813:1,2;2814:1;2815:1;2816:1;2818:1,3,4;2819:1,2,3,4;2820:2,3;2821:1,3,4;2822:1,2,3,4;2823:2,3;2824:1,3,4;2825:1,2,3,4;2826:2,3;2827:1,3,4;2828:1,2,3,4;2829:2,3;2830:1,3,4;2831:1,2,3,4;2832:2,3;2833:1,3,4;2834:1,2,3,5;2835:2,3;2836:1;2837:2;2838:1;2840:1,2,3,4;2841:1,625;2842:1,2,3,624;2843:1,2;2844:9;2845:774;2847:1,2;2848:1;2850:8;2851:7;2852:1;2863:1,6,9,10;2864:5,8,9;2865:1,5,6;2866:1,4,5,6;2867:1,4,5,6;2868:1,4,5;2869:4;2870:1;2871:1;2872:1;2879:1,2;2880:1;2881:1;2883:1;2884:1;2886:1,2;2888:1;2889:1;2890:1;2891:1,3;2892:2,4;2894:2;2902:1;2905:1;2906:1;2907:1,2;2908:1,3,8;2909:1;2910:6;2911:1,5,6;2912:1,5,6;2913:1,4,5,6;2914:1,4,5,6;2915:4,5,6,7;2916:1;2917:1;2918:1,4;2919:1,3;2920:1,2;2921:1;2922:1;2923:1;2925:1;2926:1,2;2927:1,2;2929:1,8,9;2930:1,6,7,8;2931:1,4,5,6;2932:1,2,3,4;2933:1,2;2934:1,7,8;2935:1,5,6,7;2936:1,3,4,5;2937:1,2,3;2938:1;2939:1,6,7;2940:1,4,5,6;2941:1,2,3,4;2942:1,2;2943:1,2,7,8;2944:1,5,6,7;2945:1,3,4,5;2946:1,2,3;2947:1,2,8;2948:1,6,7;2949:1,3,4,5,6;2950:1,2,3,4;2951:1,2;2952:1;2953:1;2954:1;2956:1;2957:1;2959:1,2;2960:1,2,3;2961:1,2;2962:1;2964:1,2,3;2965:1,2;2966:1;2969:1,6,7;2970:1,4,5,6;2971:1,2,3,4;2972:1,2;2973:1;2974:2;2975:1;2977:1;2978:1;2983:4;2984:1,2;2985:1;2988:1;2990:1,26,27;2993:1;2996:1,685;2997:684;2998:1;2999:1;3000:1;3001:1;3002:1;3003:1;3004:1,4;3005:1,3,4;3006:1,2,3,4;3007:2,3;3008:1,3,28;3009:1,28;3010:17,19;3011:1;3012:1;3013:1;3014:1;3015:1;3016:8;3017:1,6;3018:1,5;3020:1,4;3021:1;3022:1;3027:1,2,3;3028:1,2;3029:1,2;3030:1;3031:1,2,3,4;3032:1;3033:1;3034:1;3036:1,2,3;3037:1,2;3038:1,2,3;3039:1,2;3040:1,2,3;3041:1,2;3042:1,2,3;3043:1,2;3044:1,2,3;3045:1,2;3046:1,2,3;3047:1,2;3048:1,8,9,12,13,14;3049:7,8;3050:1,2;3051:1,4;3052:1,2,3;3053:1;3054:1;3056:1,2,3;3057:1,2,3,4,5;3058:1,3,4;3060:1;3061:1;3062:1,3,4;3063:1,2,3,4;3064:2,3;3065:1,3;3066:1,2,3,4;3067:2,3;3068:1;3069:1;3071:1,2,3,4;3072:1,2,3;3073:2;3074:1;3078:1;3080:1;3082:1;3084:1,6;3085:1,5;3086:1,4,5;3087:1,3,4,5;3088:1,3,4;3089:3,4;3090:1;3091:1;3092:1;3093:1;3095:1,4;3096:1,3;3097:1,2,3;3098:1,2;3099:1;3101:1;3102:1;3103:1;3104:1;3105:1;3106:1;3109:1,5,9;3110:4,8,9;3111:1,4,5;3112:1,4;3113:1;3115:1,2,6,7;3116:1,5;3117:3,4,6,7;3119:2;3120:3,4,9;3121:1;3123:1,2,3,6;3124:1,2;3125:1,2,4,5;3126:2,3;3127:1,2,3;3128:1;3131:1;3132:1;3133:1;3134:1;3138:1;3139:1,2;3140:1;3142:61,144,147;3143:1;3147:1,4;3148:1,3;3149:1,2;3150:1;3152:1,2,3;3153:1,2,3;3154:1,2,3,4;3155:1,2;3157:1;3159:1,2,3;3160:1,2;3161:1;3163:1;3165:1;3167:1;3168:1;3169:1,3;3170:1,2;3171:1;3172:1;3173:2,12;3174:1,2,11,18;3175:1,2,7,10,17;3176:6,14,15,16;3177:1,3,4,5;3178:1,2;3179:1;3180:1;3181:1,2;3182:10;3186:1,2;3187:1;3188:1;3190:1,2;3191:1;3193:1;3195:1;3196:1;3197:1,2;3198:1;3201:1,2,3,6;3202:2,5;3203:83,86;3204:1;3205:1,4;3206:2,3;3207:1;3208:1;3210:6,8;3211:1;3213:23,24;3215:22,78;3216:2,5;3217:6;3218:3;3219:1,3,91,92;3220:90;3222:87,88;3223:1;3224:1;3226:1,3;3227:2;3230:5;3231:1;3232:1;3233:1;3235:3;3236:1;3237:56;3239:1;3241:1,20;3242:1,2,3;3243:1,2,9;3244:1,2,3;3245:1,2,7,8;3246:1,2,3;3247:1,2,5,6,7;3248:1,2,3;3249:1,2,4,5;3250:1,5,6;3251:3,4,9;3252:1;3253:1;3255:1,5;3257:1,2;3258:1;3261:1;3262:4,19;3263:1,12,17,34,35;3264:16,34;3265:32;3266:1,15,16;3267:1,15;3268:1,15,16,17,34;3269:1,14,15,16,33;3270:1,2;3271:1,15,18;3272:14,17;3273:1,14,15;3275:1,23;3276:22,23;3277:1;3278:1;3279:1;3281:1,2,3;3282:1,2;3283:1;3284:1;3287:1;3290:1,2;3291:13;3292:394;3294:1;3295:1;3297:1;3300:1;3301:1;3303:1,2;3306:5;3308:1;3309:1;3312:1,8,9;3313:1,7,8,9;3314:1,7,8,9;3315:1,7,8,9;3316:1,7,8,9;3317:7,8,9;3320:1,8,9;3321:1,7,8,9;3322:1,7,8,9;3323:1,7,8,9;3324:1,7,8,9;3325:1,7,8,9;3326:7,8,9;3328:1,8,9;3329:1,7,8,9;3330:1,7,8,9;3331:1,7,8,9;3332:1,7,8,9;3333:1,7,8,9;3334:1,7,8,9;3335:7,8;3336:1,8,9;3337:1,7,8,9;3338:1,7,8,9;3339:1,7,8,9;3340:1,7,8,9;3341:1,7,8,9;3342:1,7,8,9;3343:7,8;3344:1,8,9;3345:1,7,8,9;3346:1,7,8,9;3347:1,7,8,9;3348:1,7,8,9;3349:1,7,8,9;3350:1,7,8,9;3351:7,8;3352:1,8,9;3353:1,7,8,9;3354:1,7,8,9;3355:1,7,8,9;3356:1,7,8,9;3357:1,7,8,9;3358:1,7,8,9;3359:7,8;3360:1,8,32;3361:1,7,9,31,32;3362:1,8,9,31;3363:1,7,8,9;3364:1,7,8,9;3365:1,7,8,9;3366:1,7,8,9;3367:7,8;3368:8,9,24,25;3370:1,7,8,9,23;3371:1,7,8,9;3372:1,7,8,9;3373:1,7,8,9;3374:1,7,8,9;3375:7,8;3376:1,8,9,16;3377:1,7,8,9,15;3378:1,7,8,9;3379:1,7,8,9;3380:1,7,8,9;3381:1,7,8,9;3382:1,7,8;3383:7;3384:1;3385:1;3386:1;3387:1;3388:1;3389:1;3392:2;3393:1;3396:1,2,19;3397:18,19;3398:17;3399:1,4;3400:1,2,3,4;3401:1,2;3402:1,2;3403:1;3406:1;3408:1;3410:1;3412:1;3415:1;3417:1;3419:1;3421:4,5,6,7,8;3422:1,2;3425:1,2,3;3426:1,3;3427:1,2;3428:1;3430:2,4,27,28;3431:2;3432:25,26;3434:1;3436:1;3438:1;3440:1;3442:1;3444:1;3446:1;3448:1;3450:1;3452:1;3453:1;3454:1;3457:1;3459:1;3461:1,2;3462:1;3470:1;3473:1,5,6;3474:1,4,5,6;3475:1,4,5,6;3476:1,4,5,6;3477:4,5,6;3478:1,6,7;3479:1,5,6,7;3480:1,5,6,7;3481:1,5,6,7;3482:1,5,6,7;3483:5,6,57;3484:1,6,7;3485:1,5,6,7;3486:1,5,6,7;3487:1,5,6,7;3488:1,5,6,7;3489:5,6,51;3490:1,6,7;3491:1,5,6,7;3492:1,5,6,7;3493:1,5,6,7;3494:1,5,6,7;3495:5,6,45;3496:1,6,7;3497:1,5,6,7;3498:1,5,6,7;3499:1,5,6,7;3500:1,5,6,7;3501:5,6,39;3502:1,6,7;3503:1,5,6,7;3504:1,5,6,7;3505:1,5,6,7;3506:1,5,6;3507:5,10,33;3508:1,5,6;3509:1,4,5,6;3510:1,4,5,6;3511:1,4,5,6;3512:4,5;3513:1,5,6;3514:1,4,5,6;3515:1,4,5,6;3516:1,4,5;3517:4,8,12;3518:1,4,5;3519:1,3,4,5;3520:1,3,4,5;3521:3,4;3522:1,4,5;3523:1,3,4,5;3524:1,3,4,5;3525:3,4;3526:1,4,5;3527:1,3,4,5;3528:1,3,4;3529:3,6;3530:1,3,4;3531:1,2,3,4;3532:2,3;3533:1,3,4;3534:1,2,3;3535:2,4;3536:1,2,3;3537:1,2;3538:1;3541:1,12,13;3542:1,11,12,13;3543:1,11,12,13;3544:1,11,12,13;3545:1,11,12,13;3546:1,11,12,13;3547:1,11,12,13;3548:1,11,12,13;3549:1,11,12,13;3550:1,11,12,13;3551:1,11,12;3552:11;3553:1,11;3554:1,10,11;3555:1,9,10,11;3556:1,9,10;3557:1,9,11;3558:1,10,11;3559:1,9,10,11;3560:1,9,10,11;3561:1,9,10,11;3562:1,9,10,38;3563:37;3564:1,9;3565:1,8,9;3566:7,8;3568:1,8,9;3569:1,7,8,9;3570:1,7,8,9;3571:1,7,8,9;3572:7,8,28;3573:1,8;3574:7;3576:1,7,8;3577:1,6,7,8;3578:1,6,7,8;3579:1,6,7,8;3580:6,7,20;3581:7;3583:1,5,6,7;3584:1,5,6,7;3585:1,5,6,7;3586:1,5,6;3588:1,5;3589:1,4,5;3590:1,3,4,5;3591:1,3,4,5;3592:3,4;3593:1,4;3594:1,3,4;3595:1,3;3597:1,2;3598:1;3601:1,2;3602:1;3604:1;3607:1;3608:1;3609:1;3610:1;3611:1;3612:1;3613:1;3614:1;3615:1;3616:1;3617:1;3620:1;3622:1,3,4,5;3623:1,2,3,4;3624:1,3;3625:1;3626:1;3628:1;3629:1;3631:2;3633:1;3637:1,2,4,5,6,26;3638:2,3;3639:3,4,24;3640:1;3642:1,2,3,4,5,21;3643:1,2,3,4,20;3644:1,2,3;3645:1,2;3646:1;3648:1,2,3;3649:1,2;3650:1;3652:1,2,3;3653:1,2;3654:1;3656:1,2,3;3657:1,2;3658:1;3660:1,2;3661:1;3664:1;3665:1,6;3666:1,2,5;3667:1,4;3668:1,3;3669:1,2;3671:2,4;3672:2,4,7;3673:5;3674:5;3675:2;3676:3;3677:2;3678:1",
Special = "147>290=;147>295=;147>300=;152>1213=;152>1224=;157>1224=;157>1235=;157>1246=;162>1235=;162>1246=;162>1257=;166>329=;166>330=;166>334=;166>335=;166>339=;166>340=;166>345=;174>335=;174>339=;174>340=;174>344=;174>345=;174>349=;174>350=;176>135=;176>146=;177>146=;177>147=;177>290=;177>3682=;178>147=;178>295=;178>300=;178>305=;178>310=;179>48=;179>54=;182>305=;182>310=;182>315=;183>54=;183>60=;183>66=;186>310=;186>315=;186>320=;190>315=;190>320=;190>325=;194>320=;194>325=;194>330=;195>72=;195>78=;195>90=;195>163=;195>164=;195>165=;195>167=;195>168=;196>90=;196>163=;196>164=;196>165=;196>167=;196>168=;196>169=;197>164=;197>165=;197>166=;197>168=;198>165=;198>166=;198>169=;198>325=;198>330=;198>335=;358>2727=KingBeetle;390>2895=Jump1;393>2895=Jump1;396>2895=Jump1;603>2522=;603>2531=;603>2540=;603>2541=;603>2551=;615>2531=;615>2540=;615>2549=;627>2531=;627>2540=;627>2548=;627>2549=;640>308=;640>313=;640>318=;642>2381=;642>2861=;643>2381=;643>2382=;644>2382=;644>2383=;645>2383=;645>2384=;646>2384=;646>2385=;647>2385=;647>2386=;648>2386=;650>313=;650>318=;650>323=;660>318=;660>323=;660>328=;670>323=;670>328=;670>333=;680>328=;680>333=;680>338=;690>333=;690>338=;690>343=;700>338=;700>343=;700>348=;730>2879=;740>352=;740>357=;740>363=;740>2879=;750>363=;750>2879=;776>761=;776>763=;776>765=;776>2863=;777>2863=;778>765=;778>767=;780>767=;780>769=;782>769=;782>771=;786>777=;786>779=;786>781=;788>779=;788>781=;788>783=;790>781=;790>783=;792>783=;794>786=;794>787=;794>788=;794>789=;794>791=;795>787=;795>789=;797>787=;797>788=;797>789=;797>790=;797>791=;797>793=;800>789=;800>790=;800>791=;800>792=;800>793=;803>791=;803>792=;803>793=;804>793=;806>2176=Jump1;806>3620=Jump;806>3621=Jump;807>2176=Jump1;807>2177=Jump1;808>2177=Jump1;808>2178=Jump1;809>2178=Jump1;813>3620=Jump;813>3621=Jump;820>3621=Jump;827>2840=;827>2843=;834>2840=;834>2843=;841>2840=;841>2843=;841>3619=;848>2840=;848>2843=;848>3619=;855>3619=;862>3619=;925>3417=Jump;935>3395=;938>3418=Jump;939>3418=Jump;1015>3419=Jump;1016>3424=;1017>3423=;1017>3424=;1018>3422=;1018>3424=;1019>3429=;1020>3426=;1020>3429=;1110>3464=Jump;1121>3464=Jump;1132>3464=Jump;1143>3464=Jump;1201>3435=;1345>1442=Jump1;1356>1450=Jump1;1367>1450=Jump1;1367>1458=Jump1;1378>1458=Jump1;1378>1466=Jump1;1389>1466=Jump1;1389>1474=Jump1;1390>3551=;1391>3550=;1391>3551=;1392>3549=;1392>3550=;1392>3551=;1393>3547=;1393>3548=;1393>3549=;1393>3550=;1393>3551=;1394>3546=;1394>3547=;1394>3548=;1394>3549=;1395>3545=;1395>3546=;1395>3547=;1395>3548=;1396>3544=;1396>3545=;1396>3546=;1396>3547=;1397>3542=;1397>3543=;1397>3544=;1398>3541=;1398>3542=;1400>2152=;1400>2153=;1400>2158=;1400>3533=;1400>3534=;1400>3535=;1401>2152=;1401>2153=;1401>3533=;1401>3534=;1401>3535=;1401>3536=;1402>2153=;1402>3531=;1402>3536=;1402>3537=;1402>3563=;1403>3524=;1403>3561=;1403>3562=;1403>3563=;1404>3560=;1404>3561=;1404>3562=;1405>3559=;1405>3560=;1405>3561=;1406>3558=;1406>3559=;1406>3560=;1407>3558=;1407>3559=;1408>3556=;1408>3558=;1409>3557=;1409>3566=;1410>3554=;1410>3555=;1410>3565=;1418>1323=;1426>1323=;1426>1334=;1434>1323=;1434>1334=;1434>1345=;1442>1334=;1442>1345=;1442>1356=;1450>1345=;1450>1356=;1450>1367=;1458>1356=;1458>1367=;1458>1378=;1466>1367=;1466>1378=;1466>1389=;1474>1378=;1474>1389=;1474>1400=;1475>3472=;1475>3631=;1475>3632=;1476>2103=;1476>3472=;1477>2103=;1477>2105=;1477>2106=;1477>3468=;1477>3472=;1478>2103=;1478>2105=;1478>2106=;1478>2107=;1478>3468=;1478>3472=;1479>2103=;1479>2105=;1479>2106=;1479>2107=;1479>2148=;1479>2149=;1479>3468=;1479>3472=;1480>2106=;1480>2148=;1480>2149=;1480>2153=;1480>2158=;1480>3468=;1481>2107=;1481>2152=;1481>2153=;1481>2154=;1481>2156=;1481>2158=;1482>1389=;1482>1400=;1482>2107=;1482>2153=;1482>2154=;1482>2155=;1482>2156=;1482>2158=;1482>2159=;1576>3149=Jump;1583>3151=Jump;1591>1566=;1593>1569=;1597>3150=;1599>3149=;1601>3148=;1602>3147=;1604>406=;1604>407=;1605>407=;1605>408=;1605>1587=;1615>1483=;1615>1484=;1616>1484=;1616>1485=;1617>400=;1617>1485=;1618>400=;1618>401=;1619>401=;1619>402=;1620>402=;1620>403=;1621>403=;1621>404=;1622>404=;1622>405=;1623>405=;1623>406=;1627>1636=Jump;1631>1641=Jump;1632>3159=;1632>3160=;1634>3155=;1635>1646=Jump;1636>1627=;1640>1590=;1640>1592=;1641>1631=;1645>1592=;1645>1594=;1646>1635=;1650>1594=;1650>1596=;1655>1596=;1655>1598=;1660>1598=;1660>1600=;1661>1610=;1661>1611=;1662>1611=;1662>1612=;1663>1612=;1663>1613=;1664>1613=;1664>1614=;1665>1600=;1665>1602=;1665>1614=;1833>3237=Jump1;1833>3293=Jump;1955>1982=;1955>1984=;1959>1982=;1959>1984=;1959>1986=;1963>1984=;1963>1986=;1963>1988=;1967>1986=;1967>1988=;1967>1990=;1971>1988=;1971>1990=;1971>1992=;1975>1990=;1975>1992=;1975>1994=;1977>3257=;1977>3260=;1978>2343=;1978>2344=;1979>1994=;1979>1996=;1979>2343=;1979>2344=;1996>2347=;1996>2348=;1998>1843=;1998>1850=;2005>1843=;2005>1850=;2005>1857=;2011>1952=;2011>1956=;2012>1850=;2012>1857=;2012>1864=;2018>1956=;2018>1961=;2019>1857=;2019>1864=;2019>1871=;2021>3296=Jump1;2022>3295=Jump1;2023>3294=Jump1;2026>1864=;2026>1871=;2026>1878=;2033>1871=;2033>1878=;2033>1885=;2039>1969=;2039>1973=;2040>1878=;2040>1885=;2046>1973=;2046>1977=;2052>3635=;2059>3467=;2067>3466=;2071>2842=;2148>3468=;2148>3469=;2152>2107=;2152>3468=;2156>2050=;2156>2100=;2168>3622=Jump1;2168>3623=Jump1;2170>3623=Jump1;2170>3624=Jump1;2171>3623=Jump1;2173>3623=Jump1;2173>3624=Jump1;2176>806=;2176>807=;2176>3624=Jump1;2177>807=;2177>808=;2178>808=;2178>809=;2321>2730=MultiJump;2321>2731=MultiJump;2326>2729=Jump;2333>2729=Jump;2367>2199=;2367>2200=;2367>2861=Jump;2368>2200=;2368>2201=;2369>2201=;2369>2202=;2370>921=;2370>2202=;2371>921=;2371>922=;2372>922=;2372>923=;2373>923=;2373>924=;2374>2861=Jump;2381>2861=Jump;2470>2329=;2470>2330=;2470>2331=;2471>2329=;2471>2330=;2471>2331=;2471>2332=;2473>2331=;2473>2332=;2473>2333=;2474>2332=;2474>2333=;2474>2734=;2475>923=;2475>2372=;2475>2373=;2475>2379=;2480>2734=;2480>2740=;2481>2372=;2481>2373=;2481>2379=;2486>2733=;2486>2740=;2487>648=;2487>658=;2487>2379=;2487>2385=;2528>3265=Jump1;2528>3297=Jump1;2537>3297=Jump;2551>2977=Jump;2556>3090=;2557>3080=;2558>3080=;2558>3081=;2559>3007=;2559>3080=;2559>3081=;2560>3007=;2560>3080=;2561>3010=;2562>3010=;2562>3029=;2563>3010=;2563>3029=;2564>3090=;2572>3090=;2572>3091=;2580>3091=;2580>3092=;2588>3091=;2588>3092=;2596>3092=;2604>3093=;2612>3093=;2612>3094=;2726>3078=;2726>3079=;2728>318=Jump;2729>2319=;2729>2326=;2729>2333=;2729>2730=Jump;2730>2321=;2730>2729=;2731>2321=;2731>2793=;2731>2794=;2734>2729=;2735>2729=;2740>2732=;2740>2734=;2740>2735=;2741>2735=;2741>2736=;2741>2740=;2742>2735=;2742>2736=;2743>2737=;2745>2737=;2753>2769=;2753>2770=;2766>38=;2766>2762=;2766>2764=;2776>4=;2776>5=;2776>6=;2777>4=;2777>5=;2777>6=;2777>2778=Jump1;2778>2=;2778>3=;2778>4=;2778>5=;2778>2777=;2779>2781=;2780>2737=;2780>2744=;2780>2781=;2781>2744=;2781>2779=Jump;2782>8=;2782>9=;2782>10=;2782>11=;2793>2320=;2793>2321=;2793>2333=;2793>2731=Jump;2794>2321=;2794>2731=Jump;2796>2846=;2796>2856=;2804>2347=;2804>2350=;2804>2351=;2804>2353=;2804>2354=;2818>2191=;2818>2361=;2820>1318=;2821>283=;2821>2362=;2823>1305=;2823>1307=;2824>282=;2824>283=;2824>2362=;2826>1305=;2826>1306=;2827>282=;2827>283=;2827>2361=;2829>1304=;2829>1305=;2830>281=;2830>283=;2832>1303=;2832>1304=;2833>280=;2833>281=;2838>1302=;2846>2796=Jump;2846>2857=Jump;2856>2796=Jump;2857>2846=;2861>2367=;2861>2374=;2861>2381=;2865>758=;2866>757=;2866>758=;2867>756=;2867>757=;2867>758=;2868>755=;2868>756=;2868>757=;2869>754=;2869>755=;2869>756=;2872>2874=Jump1;2873>2878=Jump1;2874>2871=;2874>2872=;2874>2873=;2877>2859=Reset;2878>2873=;2888>381=;2888>382=;2893>2890=;2894>2890=;2894>2895=Jump1;2895>390=;2895>393=;2895>396=;2895>2890=;2895>2894=;2897>355=;2897>356=;2897>360=;2898>355=;2898>356=;2898>357=;2899>356=;2899>357=;2899>358=;2900>362=;2900>363=;2900>741=;2900>750=;2900>751=;2901>355=;2901>356=;2901>357=;2902>1257=;2902>1268=;2902>1279=;2903>1246=;2903>1257=;2903>1268=;2905>95=;2905>96=;2905>171=;2906>90=;2906>169=;2907>167=;2907>340=;2907>345=;2907>350=;2907>355=;2907>360=;2907>2904=;2909>345=;2909>350=;2909>355=;2909>360=;2910>350=;2910>355=;2910>360=;2923>2917=;2923>2918=;2923>2919=;2924>2917=;2924>2918=;2924>2925=Jump;2925>2908=;2925>2910=;2925>2911=;2925>2912=;2925>2917=;2925>2918=;2925>2924=;2926>2908=;2926>2910=;2926>2911=;2926>2912=;2928>354=;2928>360=;2928>2910=;2928>2916=;2956>359=;2956>360=;2958>2959=Jump;2959>2957=;2959>2958=;2964>2962=;2964>2963=;2965>2962=;2965>2963=;2969>2390=;2969>2391=;2969>2392=;2970>2978=;2970>2979=;2971>2977=;2971>2978=;2972>2549=;2972>2550=;2972>2551=;2972>2977=;2973>2549=;2973>2550=;2976>2390=;2976>2391=;2977>148=;2977>153=;2977>2551=;2977>2552=;2977>2971=Jump;2977>2972=Jump;2978>2970=Jump;2978>2971=Jump;2978>2980=;2979>2980=;2980>2978=Jump;2980>2979=Jump;2981>2904=Reset;2985>295=;2985>300=;2987>290=;2987>295=;2987>300=;2987>305=;2991>2992=TunnelBearDrop;2992>2993=DropWait;2996>69=;2996>74=;2996>75=;2996>80=;2996>81=;2996>86=;2996>87=;2996>93=;2997>63=;2997>68=;2997>69=;2997>74=;2997>75=;2997>80=;2997>81=;2997>87=;3007>2559=MultiJump;3007>2560=MultiJump;3025>3024=;3026>1820=;3026>3018=;3036>3011=;3036>3012=;3036>3013=;3037>3007=;3037>3010=;3038>3007=;3038>3010=;3039>3012=;3039>3013=;3039>3014=;3040>3013=;3040>3014=;3041>3051=Jump;3042>3050=Jump;3043>3014=;3043>3015=;3044>3015=;3044>3016=;3050>3042=;3051>3041=;3054>3028=;3054>3030=;3055>3027=;3055>3028=;3055>3030=;3060>3072=Jump1;3061>3071=Jump;3061>3072=Jump;3062>3071=Jump;3063>3071=Jump;3063>3074=Jump;3064>2917=Jump;3064>3074=Jump;3067>2916=Jump;3067>2917=Jump;3070>2910=Jump;3070>2916=Jump;3070>2917=Jump;3070>2927=Jump;3071>3061=;3071>3062=;3071>3063=;3072>3026=;3072>3060=;3072>3061=;3073>3026=;3074>3063=;3074>3064=;3076>3057=;3076>3061=;3076>3062=;3077>2931=Jump;3077>2932=Jump;3077>2933=Jump;3077>3079=;3078>3048=;3078>3061=;3078>3062=;3078>3066=;3078>3076=;3079>2930=Jump;3079>2931=Jump;3079>2932=Jump;3080>2557=MultiJump;3080>2558=MultiJump;3080>2559=MultiJump;3080>2560=MultiJump;3081>2558=MultiJump;3081>2559=MultiJump;3081>3082=;3082>3081=MultiJump;3083>3084=Jump;3084>3083=;3089>3095=MultiJump;3090>2556=Jump;3090>2564=Jump;3090>2572=Jump;3090>3082=;3090>3083=;3091>2572=Jump;3091>2580=Jump;3091>2588=Jump;3092>2580=Jump;3092>2588=Jump;3092>2596=Jump;3093>2604=Jump;3093>2612=Jump;3094>2612=Jump;3095>3089=;3096>3087=;3096>3088=;3097>3086=;3097>3087=;3098>3085=;3098>3086=;3100>3103=MultiJump;3101>3099=;3103>3100=;3107>3108=Jump;3108>3107=;3108>3109=Jump;3109>3108=;3111>3097=;3111>3098=;3111>3101=;3112>3103=;3112>3104=;3112>3105=;3113>3104=;3113>3105=;3113>3106=;3114>3105=;3114>3106=;3114>3107=;3115>3096=;3115>3097=;3115>3098=;3117>3096=;3117>3097=;3120>3091=;3120>3092=;3120>3096=;3120>3131=;3122>3123=Jump;3123>3116=;3123>3122=;3124>3116=;3124>3131=;3131>3091=;3131>3092=;3131>3120=Jump;3131>3124=Jump;3132>3091=;3132>3092=;3135>3136=;3136>3135=Jump;3136>3137=;3137>3136=Jump;3137>3138=;3138>3137=Jump;3143>3147=Jump;3144>3147=Jump;3144>3151=Jump;3145>3150=Jump;3146>3151=Jump;3147>1602=Jump;3147>3143=;3147>3144=;3148>1601=Jump;3149>1576=;3149>1599=Jump;3150>1597=Jump;3150>3145=;3151>1583=;3151>3144=;3151>3146=;3156>3160=Jump;3156>3161=Jump;3157>3160=Jump;3158>3159=Jump;3159>3158=;3160>3156=;3160>3157=;3161>3156=;3161>3163=Jump;3162>3163=Jump;3163>3161=;3163>3162=;3164>3153=;3164>3155=;3164>3165=Jump;3165>3164=;3166>1609=;3166>1610=;3174>3186=Jump1;3179>46=;3179>52=;3179>58=;3179>141=;3180>105=;3180>114=;3180>123=;3180>132=;3182>2417=;3182>2426=;3182>2435=;3182>2444=;3183>3184=DropWait;3185>3187=Jump1;3186>3174=;3187>3185=;3189>611=;3189>612=;3189>623=;3189>624=;3190>612=Jump;3190>613=Jump;3190>614=Jump;3190>615=Jump;3191>148=Jump;3191>2392=Jump;3191>2400=Jump;3191>2401=Jump;3191>2540=Jump;3191>2551=Jump;3191>2552=Jump;3192>2392=Jump;3192>2400=Jump;3192>2401=Jump;3197>1859=;3197>1866=;3198>1838=;3198>1839=;3198>1853=;3198>1861=;3198>1866=;3198>1867=;3198>3200=;3199>3200=;3200>3210=Jump;3210>3213=;3210>3230=;3210>3231=;3210>3232=;3210>3233=;3210>3237=;3211>3213=Jump1;3211>3237=Jump1;3212>3213=Jump1;3212>3236=Jump1;3213>3210=MultiJump;3213>3211=;3213>3212=;3213>3230=Jump;3214>3215=Jump1;3214>3217=MultiJump;3215>3214=;3215>3216=MultiJump;3216>3211=;3216>3212=;3216>3215=;3216>3217=;3216>3237=;3217>3214=;3217>3215=;3217>3216=Jump1;3217>3221=Jump1;3218>3219=Jump1;3218>3224=;3219>3218=;3220>3210=;3220>3213=;3220>3216=;3221>3217=;3221>3223=;3221>3224=;3222>3221=;3222>3225=;3223>3221=Jump1;3223>3226=;3223>3229=;3224>3218=Jump1;3224>3221=Jump1;3224>3227=;3224>3229=;3225>3222=Jump1;3225>3227=;3225>3228=;3226>3223=Jump1;3227>3224=Jump1;3228>3225=Jump1;3229>3223=Jump1;3229>3224=Jump1;3230>3210=MultiJump;3230>3213=;3230>3231=Jump1;3230>3236=;3231>3210=Jump1;3231>3230=;3231>3235=;3231>3238=;3232>3210=Jump1;3232>3238=;3232>3239=;3233>3210=Jump1;3233>3240=;3235>3231=Jump1;3235>3236=;3236>1831=;3236>3212=;3236>3230=Jump1;3236>3235=Jump1;3237>1833=;3237>3211=;3238>3231=Jump1;3238>3232=Jump1;3239>3232=Jump1;3240>3233=Jump1;3241>2628=;3241>2641=;3241>2642=;3241>3243=;3242>2628=;3242>2629=;3242>2643=;3242>2644=;3244>2628=;3244>2629=;3244>2630=;3244>2643=;3244>2644=;3244>2645=;3246>2629=;3246>2630=;3246>2631=;3246>2644=;3246>2645=;3246>2646=;3248>2630=;3248>2631=;3248>2632=;3248>2645=;3248>2646=;3248>2647=;3250>2632=;3250>2633=;3250>2647=;3250>2648=;3250>2649=;3255>3257=Jump1;3256>3257=Jump1;3256>3259=Jump1;3257>3255=;3257>3256=;3257>3260=;3258>2349=;3258>2352=;3258>2649=;3258>2805=;3259>2648=;3259>2649=;3259>3256=;3260>3257=Jump1;3262>1888=;3262>2638=;3262>3263=;3263>2623=;3263>2638=;3263>2653=;3264>2653=;3264>2668=;3264>2683=;3264>3265=;3265>2528=;3265>3264=Jump;3270>3288=Jump;3271>3204=;3271>3206=;3271>3209=;3272>3287=Jump;3272>3288=Jump;3274>3275=Jump;3275>3279=;3275>3280=;3276>2505=;3276>2506=;3276>2507=;3276>2508=;3279>3275=Jump;3280>3275=Jump;3281>3263=;3284>1874=;3284>1881=;3284>1888=;3285>1867=;3285>1874=;3285>1881=;3286>3287=Jump;3287>3272=;3287>3286=;3288>3270=;3288>3272=;3289>3205=;3289>3208=;3292>1961=;3292>1965=;3293>1833=;3294>2017=;3294>2023=;3294>2024=;3295>2022=;3296>2006=;3296>2013=;3296>2020=;3296>2021=;3297>2528=;3297>2537=;3299>2504=;3306>3218=;3307>3306=Reset;3308>3307=Reset;3312>3145=;3313>1576=;3313>3145=;3313>3146=;3314>1576=;3314>1583=;3314>3145=;3314>3146=;3315>1576=;3315>1583=;3315>1585=;3315>1586=;3315>3146=;3316>1585=;3316>1586=;3316>3144=;3316>3146=;3317>408=;3317>421=;3317>422=;3317>423=;3317>3144=;3326>409=;3326>421=;3326>422=;3326>423=;3326>434=;3335>422=;3335>434=;3335>447=;3335>459=;3343>435=;3343>447=;3343>459=;3343>3205=;3343>3207=;3343>3208=;3351>435=;3351>447=;3351>459=;3351>3205=;3351>3206=;3351>3208=;3359>447=;3359>459=;3359>3206=;3367>3206=;3375>1866=;3375>3198=;3375>3206=;3383>1866=;3383>3198=;3383>3211=;3388>1846=;3388>1853=;3389>1846=;3389>1852=;3389>1853=;3389>3200=;3390>1853=;3390>1866=;3390>3198=;3390>3200=;3395>3177=DropWait;3399>3169=;3399>3170=;3399>3171=;3399>3173=;3400>3416=;3401>3418=;3402>937=;3402>938=;3402>939=;3402>3417=;3403>3405=Jump;3404>3417=;3405>3399=;3405>3400=;3405>3401=;3405>3403=;3405>3406=Jump;3406>3405=;3407>3408=DiamondGlider;3408>424=;3408>436=;3408>448=;3408>460=;3408>472=;3408>1503=;3408>1506=;3409>3410=Diamond1;3410>3409=Diamond3;3411>3412=Diamond1;3412>3411=Diamond3;3413>3414=Diamond1;3414>3413=Diamond2;3416>3400=Jump;3417>925=;3417>3402=Jump;3418>938=;3418>939=;3418>3401=Jump;3419>1015=;3419>3421=;3419>3423=;3419>3426=;3419>3427=;3420>1003=;3420>1004=;3422>1018=Jump;3423>1017=Jump;3424>3425=;3425>3424=Jump;3426>1777=;3426>1782=;3426>1787=;3427>1806=;3427>2999=;3428>1734=;3428>1736=;3428>1737=;3428>3000=;3430>3431=Jump;3431>3430=;3431>3432=;3432>3433=Jump;3433>3430=;3433>3432=;3435>1201=Jump;3435>3436=Night;3436>3435=Night;3437>3438=Night;3438>3437=Night;3439>3440=Night;3440>3439=Night;3441>3442=Night;3442>3441=Night;3443>3444=Night;3444>3443=Night;3445>3446=Night;3446>3445=Night;3447>3448=Night;3448>3447=Night;3449>3450=Night;3450>3449=Night;3451>3452=Night;3452>3451=Night;3453>3456=;3455>3453=;3456>3457=;3458>3459=Jump1;3459>3458=;3460>3461=;3460>3462=;3460>3463=;3463>3460=Jump;3464>1097=;3464>1098=;3464>1110=;3464>1121=;3464>1132=;3464>1143=;3464>1152=;3464>1153=;3466>3467=Jump1;3467>2059=Jump1;3467>3466=;3468>2148=CoconutJump;3469>2148=CoconutJump;3470>3604=Jump1;3470>3605=Jump1;3471>3604=Jump1;3471>3605=Jump1;3473>814=;3473>815=;3473>816=;3473>817=;3473>2173=;3473>2176=;3474>816=;3474>817=;3474>818=;3475>817=;3475>818=;3476>817=;3476>818=;3476>819=;3477>818=;3477>819=;3478>2171=;3478>2173=;3478>2174=;3478>2176=;3478>2177=;3484>2171=;3484>2174=;3484>2177=;3490>2168=;3490>2171=;3490>2173=;3490>2174=;3496>2171=;3496>2173=;3496>3604=;3502>2168=;3502>2171=;3507>3595=Jump1;3508>2168=;3508>3604=;3513>2157=;3513>3604=;3517>3586=Jump1;3517>3592=Jump1;3518>2158=;3519>3604=;3522>2154=;3522>2158=;3526>2154=;3526>2158=;3529>3572=Jump1;3530>2150=;3530>2154=;3530>2158=;3533>2146=;3533>2150=;3533>2154=;3535>3563=Jump1;3536>2146=;3536>2150=;3536>2154=;3538>2146=;3538>2150=;3541>1398=Jump1;3542>1397=Jump1;3542>1398=Jump1;3543>1397=Jump1;3544>1396=Jump1;3544>1397=Jump1;3545>1395=Jump1;3545>1396=Jump1;3546>1394=Jump1;3546>1395=Jump1;3546>1396=Jump1;3547>1393=Jump1;3547>1394=Jump1;3547>1395=Jump1;3547>1396=Jump1;3548>1393=Jump1;3548>1394=Jump1;3548>1395=Jump1;3549>1392=Jump1;3549>1393=Jump1;3549>1394=Jump1;3550>1391=Jump1;3550>1392=Jump1;3550>1393=Jump1;3551>1390=Jump1;3551>1391=Jump1;3551>1392=Jump1;3551>1393=Jump1;3552>3534=;3552>3537=;3552>3539=;3563>3535=;3572>3529=;3586>3517=;3587>3516=;3587>3520=;3587>3521=;3587>3524=;3592>3517=;3595>3507=;3596>3500=;3596>3501=;3596>3506=;3596>3511=;3596>3516=;3599>3483=;3599>3488=;3599>3489=;3599>3494=;3599>3500=;3599>3506=;3600>3523=;3600>3524=;3600>3527=;3600>3528=;3600>3531=;3600>3532=;3600>3534=;3600>3535=;3600>3537=;3604>3470=;3604>3471=;3604>3508=Jump1;3604>3513=Jump1;3604>3519=Jump1;3605>3470=;3605>3471=;3605>3622=Jump1;3620>806=;3620>813=;3620>2061=;3620>2065=;3620>2069=;3620>2073=;3620>2843=;3621>806=;3621>813=;3621>820=;3621>2066=;3621>2070=;3621>2840=;3621>2843=;3622>2168=;3622>3605=;3623>2168=;3623>2170=;3623>2171=;3623>2173=;3624>2170=;3624>2173=;3624>2176=;3624>3620=;3625>2057=;3625>2061=;3625>2065=;3625>2069=;3626>2061=;3626>2062=;3626>2065=;3627>3628=;3628>2056=;3628>2100=;3628>3627=Jump1;3630>2051=;3630>2052=;3630>2055=;3630>3631=Jump1;3631>2051=;3631>2052=;3631>2096=;3631>2097=;3631>3468=;3631>3630=;3631>3632=Jump1;3632>1987=;3632>2047=;3632>2096=;3632>2097=;3632>2100=;3632>2103=;3632>3631=;3632>3634=;3633>1987=;3634>1946=;3634>1950=;3634>1954=;3634>1955=;3635>2052=Jump1;3636>3631=;3636>3632=;3640>668=;3640>678=;3640>688=;3640>698=;3640>708=;3641>648=;3641>658=;3641>668=;3641>678=;3641>688=;3641>2386=;3646>3649=Jump1;3647>3648=Jump1;3648>3647=;3649>3646=;3650>3652=Jump1;3651>3653=Jump1;3652>3650=;3653>3651=;3654>3657=Jump1;3655>3656=Jump1;3656>3655=;3657>3654=;3658>3660=Jump1;3659>3661=Jump1;3660>3658=;3661>3659=;3662>3663=;3671>3672=Jump1;3672>3671=;3673>3674=Jump1;3674>3673=;3675>3676=Jump1;3676>3675=;3686>1965=;3686>1969=",
}
end a.aJ=function()local ab=a.cache.aJ if not ab then ab={c=aa()}a.cache.aJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.aJ()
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
end a.aK=function()local ab=a.cache.aK if not ab then ab={c=aa()}a.cache.aK=ab end return ab.c end end do local function aa()a.g()
local ac = a.aI()
local ad = a.m()
local ae= a.aK().Waypoints
local af = a.aK().Connections
local ag = (a.T()
)
local ah = 10
local ai= {}
local aj= {}
local ak = 0
local function b(c, d)
local e = aj[c]
if not e then
e = {}
aj[c] = e
end
e[d] = true
end
return function()
if os.clock() < ak then
return aj
end
ak = os.clock() + ah
aj = {}
local c = ad.Cache()
for d, e in workspace.Gates:GetChildren() do
local f = e:FindFirstChild"Door"
if not f or not f:IsA"BasePart"or e.Name == "Coconut Gate" or ad.MeetsRequirements(e, c) then
continue
end
local g = ai[e]
or ac.DoorEdges(ae, af, ag, f.CFrame, f.Size)
ai[e] = g
for h, i in g do
b(i.From, i.To)
end
end
local d= {}
for e, f in ag do
for g, h in f do
local i = ac.ToyFor(h)
local j = d[i]
if j == nil then
local k = workspace.Toys:FindFirstChild(i)
j = k ~= nil and ad.MeetsRequirements(k, c)
d[i] = j
end
if not j then
b(e, g)
end
end
end
return aj
end
end a.aL=function()local ab=a.cache.aL if not ab then ab={c=aa()}a.cache.aL=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.LocalPlayer
local ad = a.m()
.Button
local ae = a.Y().WalkTo
return function(af)	local ag = ab.Humanoid
local ah = ab.Root
local ai = workspace.Toys:FindFirstChild(af)
local aj = if ai then ai:FindFirstChild"Platform"else nil
if not ai or not aj or not aj:IsA"BasePart"then
return false
end
local ak = aj.Position
local b = ah.Position - ak
if b:Dot(b) > 144 and not ae(ag, ah, ak, 8, true) then
return false
end
local c, d =ad("Toys", true, ac, ai)
if d == "Red" then
return false
end
ad("Toys", nil, ac, ai)
task.wait(if af == "Red Cannon" then 0.1 else 1)
return true
end
end a.aM=function()local ab=a.cache.aM if not ab then ab={c=aa()}a.cache.aM=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.WaitWhile
local ad = a.aM()
local ae = a.Y()local af = ae.HorizontalDistanceSquared
local ag = ae.Stopped
local ah = ae.MoveTowardFor
local ai = ae.WaitUntilLanded
return function(aj, ak, b)
if not ad"Red Cannon"then
return false
end
local c = ab.Character
local d = ab.Humanoid
local e = ab.Root
if b == 0 then
ac(function()
return af(e.Position, aj) > 16
and not ag(d)
end, ak)
else
task.wait(ak)
if ag(d) then
return false
end
d.Jump = true
d.Jump = false
d.Jump = true
d.Jump = false
if not ah(d, e, aj, b) then
return false
end
d.Jump = true
end
return ai(c, d)
end
end a.aN=function()local ab=a.cache.aN if not ab then ab={c=aa()}a.cache.aN=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.Y()
local ad = ac.Stopped
local ae = ac.WalkTo
local af = ac.Jump
local ag = Vector3.new(219, 4, 125)
local ah = Vector3.new(227, 4, 120)
local ai = Vector3.new(219, 18, 132)
return function(aj)
local ak, b = ab.Humanoid, ab.Root
local c = workspace.Decorations.Misc:FindFirstChild"Blue Flower 5"
if not ae(ak, b, if c then ah else ag, 2) then
return false
end
task.wait(0.35)
if ad(ak) then return false end
af()
if c and not ae(ak, b, ai, 2) then
return false
end
return ae(ak, b, aj, 2)
end
end a.aO=function()local ab=a.cache.aO if not ab then ab={c=aa()}a.cache.aO=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.m()
local ae = a.b()
.RunService.PreRender
local af = a.Z().ShiftLock
local ag = a.Y()local ah = ag.HorizontalDistanceSquared
local ai = ag.Stopped
local aj = 70
local ak = 24
local b = 0.24
local c = 0.11
local d = 145
local e = 3
local f = RaycastParams.new()
f.FilterType = Enum.RaycastFilterType.Exclude
f.RespectCanCollide = true
local g = 0
local function h(i, j)
return math.sqrt(ah(i, j))
end
local function i()
if ad.Cache().EquippedParachute ~= "Glider" then
return nil
end
local j = ac.Humanoid
local k = workspace.Gravity
return {
WalkSpeed = j.WalkSpeed,
JumpSpeed = if j.UseJumpPower then j.JumpPower else math.sqrt(2 * k * j.JumpHeight),
Gravity = k,
RootHeight = j.HipHeight + ac.Root.Size.Y / 2,
}
end
local function j()
f.FilterDescendantsInstances = { ac.Character }
f.CollisionGroup = ac.Root.CollisionGroup
end
local function k(l, m)
local n = math.min(m, math.max(aj - l.WalkSpeed, 0) / d)
return aj * n - d / 2 * n * n + l.WalkSpeed * (m - n)
end
local function l(m, n)
local o, p = ak, m.Gravity
return (math.sqrt(o * o + 2 * p * math.max(n, 0)) - o) / p
end
local function m(n, o, p)
local q, r, s = n.WalkSpeed, n.JumpSpeed, n.Gravity
local t = r / s
local u = ak / aj
local v = (aj - q) / d
local w = b
while true do
local x = o - q * w
if x <= 0 then
return nil
end
local y = r * w - s / 2 * w * w - p
local A = y - x * u - 3
if A >= 0 then
local B = math.sqrt(A / (s / 2 + u * d / 2))
if B > v then
local C = ak - u * q
local D = k(n, v) - q * v
local E = A + u * D
B = (math.sqrt(C * C + 2 * s * E) - C) / s
end
local C = k(n, B)
if C < x then
local D = x - C
return {
Time = w + c + D / aj + B,
OpenTime = w,
CoastDistance = C,
CloseHeight = y - D * u,
}
end
return nil
end
if w >= t then
return nil
end
w = math.min(w + 0.04, t)
end
end
local function n(o, p, q)
local r = workspace:Raycast(o + Vector3.new(0, 3, 0), Vector3.new(0, -p - q - 3, 0), f)
return if r then Vector3.new(o.X, r.Position.Y + q, o.Z) else nil
end
local function o(p, q, r, s)
local t = Vector3.new(q.X - p.X, 0, q.Z - p.Z).Unit
if not n(q + t * 6, e, s.RootHeight) then
return false
end
local function u(v)
local w = s.JumpSpeed * v - s.Gravity / 2 * v * v
return p + t * s.WalkSpeed * v + Vector3.new(0, w, 0)
end
local v = {
u(r.OpenTime / 2),
u(r.OpenTime),
q - t * r.CoastDistance + Vector3.new(0, r.CloseHeight, 0),
q + Vector3.yAxis,
}
local w = CFrame.lookAlong(Vector3.zero, t)
local x = p
for y, A in v do
if workspace:Blockcast(w + x, Vector3.new(3, 4, 3), A - x, f) then
return false
end
x = A
end
return true
end
local function p(q, r, s)
local t = q.Y - r.Y + e
local u = Vector3.new(r.X, q.Y, r.Z)
local v, w = 0, 1
for x = 1, 4 do
local y = (v + w) / 2
local A = n(q:Lerp(u, y), t, s.RootHeight)
if A and q.Y - A.Y < e then
v = y
else
w = y
end
end
return q:Lerp(u, v)
end
local function q(
r,
s,
t,
u,
v
)
local w = r[#r]
if w then
local x = w.Position
local y = x.Y - s.Y > e
local A = if y then h(x, s) else (s - x).Magnitude
w.WalkTime = A / v.WalkSpeed
end
table.insert(r, {
Position = s,
Usable = t,
PathIndex = u,
WalkTime = 0,
})
end
local function r(s, t, u, v)
local w = math.max(t.Y, u.Y)
local x = math.abs(t.Y - u.Y) + e
local y = math.ceil(h(t, u) / 5)
local A = t
for B = 1, y do
local C = t:Lerp(u, B / y)
local D = Vector3.new(C.X, w, C.Z)
local E = if B == y then u else n(D, x, v.RootHeight)
if E and A.Y - E.Y > e then
local F = p(A, E, v)
if h(A, F) > 1 then
q(s, F, true, nil, v)
end
end
if B < y then
q(s, E or C, E ~= nil, nil, v)
A = E or A
end
end
end
local function s(t, u)
local v = #t
local w= {}
local x= {
[v] = 0,
}
for y = v - 1, 1, -1 do
local A = t[y]
local B = A.Position
local C = A.WalkTime + x[y + 1]
if A.Usable then
local D= {}
local E = 0
for F = y + 1, v do
E += t[F - 1].WalkTime * u.WalkSpeed
if E > 400 then
break
end
if not t[F].Usable then
continue
end
local G = t[F].Position
local H = h(B, G)
local I = x[F] + 0.15
if H / aj + b + c + I >= C then
continue
end
local J = m(u, H, G.Y - B.Y)
if J and J.Time + I < C then
table.insert(D, { Landing = F, TotalTime = J.Time + I, Flight = J })
end
end
table.sort(D, function(F, G)
return F.TotalTime < G.TotalTime
end)
for F = 1, math.min(#D, 12) do
local G = D[F]
if o(B, t[G.Landing].Position, G.Flight, u) then
C = G.TotalTime
w[y] = G.Landing
break
end
end
end
x[y] = C
end
return w
end
local function t(
u,
v,
w,
x
)
local y = s(w, x)
local A = 1
while A <= #w do
local B = y[A]
if B then
table.insert(u, { Position = w[A].Position, Label = "" })
table.insert(u, { Position = w[B].Position, Label = "Glide" })
A = B
else
A += 1
local C = w[A]
if C and C.PathIndex then
table.insert(u, v[C.PathIndex])
end
end
end
end
local function u(v, w)
local x = i()
if not x or x.WalkSpeed <= 0 or aj <= x.WalkSpeed or os.clock() < g then
return w
end
j()
local y= {}
local A= {}
local function B(C, D)
local E = n(C, e, x.RootHeight)
local F = E or C
q(A, F, E ~= nil, D, x)
return F
end
local C = B(v)
for D, E in w do
local F = E.Label
if F == "" then
local G = n(E.Position, e, x.RootHeight)
r(A, C, G or E.Position, x)
C = B(E.Position, D)
elseif F == "Jump" or F == "Jump1" then
C = B(E.Position, D)
else
t(y, w, A, x)
table.insert(y, E)
A = {}
C = B(E.Position)
end
end
t(y, w, A, x)
return y
end
local function v(w, x)
local y = os.clock() + x
while not ai(w) and os.clock() < y do
if w:GetState() == Enum.HumanoidStateType.Running then
return true
end
ae:Wait()
end
return false
end
local function w(x, y, A)
if (y:FindFirstChild"SteeringVelocity"~= nil) == A then
x.Jump = false
return true
end
x.Jump = not x.Jump
return false
end
local function x(y, A, B, C)
local D = A.Position
local E = os.clock() + 1
while not ai(y) and os.clock() < E and ah(D, A.Position) < 36 do
local F = A.Position
local G = m(C, h(F, B), B.Y - F.Y)
if G and o(F, B, G, C) then
return G
end
local H = Vector3.new(B.X - F.X, 0, B.Z - F.Z)
if H.Magnitude < 4 then
break
end
y:Move(H.Unit, false)
ae:Wait()
end
return nil
end
local function y(
A,
B,
C,
D,
E
)
local F = os.clock()
local G = F + E.Time + 2
local H = B.Position
local I = Vector3.new(C.X - H.X, 0, C.Z - H.Z).Unit
local J = E.OpenTime
local K, L, M, N = false, false, false, false
ag.Jump()
while os.clock() < G do
if ai(A) then
A.Jump = false
return false
end
local O = B.Position
local P = Vector3.new(C.X - O.X, 0, C.Z - O.Z)
local Q = P:Dot(I)
local R = os.clock() - F
if R > b and A.FloorMaterial ~= Enum.Material.Air then
break
end
if P.Magnitude > 1 then
A:Move(P.Unit, false)
else
A:Move(Vector3.zero, false)
end
if not L then
local S = B.CFrame.LookVector:Dot(P.Unit) > 0.97
K = K or (R >= J and S)
if K then
L = w(A, B, true)
end
elseif not N then
local S = l(D, O.Y - C.Y)
M = M or Q <= k(D, S)
if M then
N = w(A, B, false)
end
end
ae:Wait()
end
A.Jump = false
if not L and os.clock() - F > J + 0.5 then
g = os.clock() + 30
end
return v(A, 2) and ag.WalkTo(A, B, C, 4, false)
end
local function A(B)
local C, D = ac.Humanoid, ac.Root
local E = i()
if not v(C, 2) then
return false
end
j()
local F = if E then x(C, D, B, E) else nil
if not E or not F then
return ag.WalkTo(C, D, B, 4, false)
end
return y(C, D, B, E, F)
end
local function B(C)
local D, E = ac.Humanoid, ac.Root
local F = i()
if not F or not af(false) or not v(D, 2) then
return false
end
j()
local G = n(C, e, F.RootHeight)
local H = if G then x(D, E, G, F) else nil
if not G or not H then
return false
end
return y(D, E, G, F, H) and math.abs(E.Position.Y - G.Y) < e
end
return {
GetRoute = u,
Glide = A,
GlideOnly = B,
}
end a.aP=function()local ab=a.cache.aP if not ab then ab={c=aa()}a.cache.aP=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.Y().WalkTo
local ad = a.aP().GlideOnly
local ae = Vector3.new(-340, 132, -378)
return {
DiamondGlider = ad,
Diamond1 = ad,
Diamond2 = function(af)
return ac(ab.Humanoid, ab.Root, ae, 5) and ad(af)
end,
Diamond3 = ad,
}
end a.aQ=function()local ab=a.cache.aQ if not ab then ab={c=aa()}a.cache.aQ=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = Vector3.new(0, 0, 2)
local ad = a.Y()
local ae = ad.Stopped
local af = ad.MoveTowardFor
local ag = ad.Jump
local ah = ad.WaitUntilLanded
local function ai(aj)
task.wait(0.5)
return ah(ab.Character, ab.Humanoid)
end
local function aj(ak)
task.wait(0.2)
local b, c = ab.Humanoid, ab.Root
return af(b, c, ak, 0.2) and af(b, c, ak + ac, 0.2)
end
local function ak(b)
local c, d, e = ab.Character, ab.Humanoid, ab.Root
task.wait(0.25)
if ae(d) then
return false
end
ag()
return af(d, e, b, 1) and ah(c, d)
end
return {
DropWait = ai,
TunnelBearDrop = aj,
Night = ak,
}
end a.aR=function()local ab=a.cache.aR if not ab then ab={c=aa()}a.cache.aR=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
local ad = ac.RunService
local ae = ac.LocalPlayer
local af = a.Y()
local ag = af.Stopped
local ah = af.Jump
local function ai(aj)
ab.Humanoid.Health = 0
ae.CharacterAdded:Wait()
task.wait(1)
return not ag(ab.Humanoid)
end
local function aj(ak, b)
local c, d = ab.Humanoid, ab.Root
local e, f, g = ak.X, ak.Y, ak.Z + (if b then 10 else 0)
local h = os.clock() + 2
while not ag(c) and os.clock() < h do
local i = d.Position
local j = math.abs(i.Y - f)
local k = e - i.X
local l = g - i.Z
local m = k * k + l * l
if
b and j < 2 and c:GetState() == Enum.HumanoidStateType.Landed
or not b and m < 16
then
return true
end
if b or j > 2 then
ah()
end
c:Move(Vector3.new(k, 0, l).Unit, false)
ad.PreRender:Wait()
end
return false
end
local function ak(b)
return aj(b, false)
end
local function b(c)
return aj(c, true)
end
return {
Reset = ai,
MultiJump = ak,
CoconutJump = b,
}
end a.aS=function()local ab=a.cache.aS if not ab then ab={c=aa()}a.cache.aS=ab end return ab.c end end do local function aa()
local ab = a.aN()
local ac = a.aM()
local ad= {
KingBeetle = a.aO(),
Glide = a.aP().Glide,
}
local ae = {
a.aQ(),
a.aR(),
a.aS(),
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
local b = af[ah]
if b then
return ac(b)
end
return nil
end
end a.aT=function()local ab=a.cache.aT if not ab then ab={c=aa()}a.cache.aT=ab end return ab.c end end do local function aa()
local ab = 120
local function ac()
local ad= {}
local ae = 0
local af = math.huge
local ag = {}
ag.Version=function(ah)
if ah >= af then
af = math.huge
for ai, aj in ad do
for ak, b in aj do
if b <= ah then
aj[ak] = nil
else
af = math.min(af, b)
end
end
if not next(aj) then
ad[ai] = nil
end
end
ae += 1
end
return ae
end
ag.Block=function(ah, ai, aj)
local ak = ad[ah] or {}
ad[ah] = ak
ak[ai] = aj + ab
af = math.min(af, aj + ab)
ae += 1
end
ag.Clear=function()
if not next(ad) then
return false
end
table.clear(ad)
af = math.huge
ae += 1
return true
end
ag.AddTo=function(ah)
for ai, aj in ad do
local ak = if ah[ai] then table.clone(ah[ai]) else {}
for b in aj do
ak[b] = true
end
ah[ai] = ak
end
end
return ag
end
local function ad(
ae,
af,
ag,
ah,
ai,
aj
)
local ak = 4
local b = math.sqrt((af * af + ag * ag) * (ah * ah + ai * ai))
if b < 1 or math.abs(aj) > 1 or (af * ah + ag * ai) / b < 0.7 then
return ak
end
local c = math.sqrt(ah * ah + ai * ai) / 2
return math.max(math.min(ae / 8, 8, c), ak)
end
return {
New = ac,
TurnRadius = ad,
}
end a.aU=function()local ab=a.cache.aU if not ab then ab={c=aa()}a.cache.aU=ab end return ab.c end end do local function aa()a.g()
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
local aj, ak, b = ai.X, ai.Y, ai.Z
local c, d, e = aj, ak, b
for f = ag + 1, ah do
local g = ae[f].Position
local h, i, j = g.X, g.Y, g.Z
aj, ak, b = math.min(aj, h), math.min(ak, i), math.min(b, j)
c, d, e = math.max(c, h), math.max(d, i), math.max(e, j)
end
local f, g, h = c - aj, d - ak, e - b
local i= if f >= g and f >= h then "X" elseif g >= h then "Y" else "Z"
for j = ag, ah do
local k = ae[j].Position
af[j] = if i == "X" then k.X elseif i == "Y" then k.Y else k.Z
end
local j = (ag + ah) // 2
ac(ae, af, ag, ah, j)
return {
Entry = ae[j],
Axis = i,
Left = ad(ae, af, ag, j - 1),
Right = ad(ae, af, j + 1, ah),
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
local b, c = af.Entry, af.Axis
local d, e = af.Left, af.Right
local f= (ag )[c] - (b ).Position[c]
local g = f * f
if f > 0 then
d, e = e, d
end
if d then
ah, ai = ae(d, ag, ah, ai, aj, ak)
end
if not (g <= ai) then
return ah, ai
end
local h = b.Position - ag
local i = h:Dot(h)
if
i < ai
and not (ak and ak[b.Id])
and not (aj and workspace:Raycast(ag, h, aj))
then
ah, ai = b.Id, i
end
if e and g <= ai then
return ae(e, ag, ah, ai, aj, ak)
end
return ah, ai
end
return function(af)
local ag= {}
for ah, ai in af do
ag[#ag + 1] = { Id = ah, Position = ai }
end
local ah = ad(ag, table.create(#ag, 0), 1, #ag)
return function(ai, aj, ak, b)
if not ah then
return nil
end
local c = aj or math.huge
return (ae(ah, ai, nil, c * c, ak, b))
end
end
end a.aV=function()local ab=a.cache.aV if not ab then ab={c=aa()}a.cache.aV=ab end return ab.c end end do local function aa()a.g()
local ac = a.aV()
local ad= a.aK().Waypoints
local ae = ac(ad)
local af= {
workspace.Map,
workspace.Gates,
workspace:FindFirstChild"Leaderboards",
}
for ag, ah in workspace.Decorations:GetDescendants() do
if ah:IsA"Model"then
table.insert(af, ah)
end
end
local ag = RaycastParams.new()
ag.FilterDescendantsInstances = af
ag.FilterType = Enum.RaycastFilterType.Include
ag.RespectCanCollide = true
local ah = 100
local ai = ah * ah
local function aj(
ak,
b,
c,
d
)
if c == ad then
local e = ae(ak, ah, ag, d)
return e, if e and b then ae(b, nil, nil, d) else nil
end
local e
local f = ai
local g
local h = math.huge
for i, j in c do
if d and d[i] then
continue
end
local k = j - ak
local l = k:Dot(k)
if l < f and not workspace:Raycast(ak, k, ag) then
e = i
f = l
end
if b then
local m = b - j
local n = m:Dot(m)
if n < h then
g = i
h = n
end
end
end
return e, g
end
local function ak(b, c)
return workspace:Raycast(b, c - b, ag) ~= nil
end
return {
Find = aj,
HasObstacle = ak,
}
end a.aW=function()local ab=a.cache.aW if not ab then ab={c=aa()}a.cache.aW=ab end return ab.c end end do local function aa()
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
end a.aX=function()local ab=a.cache.aX if not ab then ab={c=aa()}a.cache.aX=ab end return ab.c end end do local function aa()
return {
DecorationsDestroyed = {
3263,
3264,
3265,
},
}
end a.aY=function()local ab=a.cache.aY if not ab then ab={c=aa()}a.cache.aY=ab end return ab.c end end do local function aa()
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
end a.aZ=function()local ab=a.cache.aZ if not ab then ab={c=aa()}a.cache.aZ=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k()
.State
local ae = a.aG()
local af = a.aH()
local ag = a.aL()
local ah = a.aI()
.CanUseJumpLinks
local ai = a.aT()
local aj = a.aP().GetRoute
local ak = a.aU()
local b = ak.New()
local c = ak.TurnRadius
local d = a.aW()
local e = d.Find
local f = d.HasObstacle
local g = a.Y()local h = g.HorizontalDistanceSquared
local i = g.Stopped
local j = g.InAir
local k = g.Jump
local l = g.WalkRoute
local m = a.b()
local n = m.WaitWhile
local o = m.LocalPlayer
local p= a.aK().Waypoints
local q = a.aK().Connections
local r = (a.aX() )
local s = (a.aY() )
local t = (a.T()
)local u = (a.aZ() )
local v = false
local w = false
local function x(y, A)
for B, C in y do
local D = q[B]
for E, F in C do
D[E] = if A then F else nil
end
end
end
local y
local A
local B = ""
local function C()
local D = ag()
local E = `{b.Version(os.clock())}|{ac.Bees}|{ad.hide_decorations}`
local F = y
if F and D == A and E == B then
return F
end
local G = af(r, s)
local H= table.clone(D)
for I, J in (if G then G.Edges else nil) or {} do
local K = table.clone(J)
for L in H[I] or {} do
K[L] = true
end
H[I] = K
end
b.AddTo(H)
local I= { Edges = H, Nodes = if G then G.Nodes else nil }
y, A, B = I, D, E
return I
end
local function D(
E,
F,
G,
H,
I,
J
)
if not J then
local K = G == true
if v ~= K then
v = K
x(t, K)
end
local L = H == true
and ac.Humanoid ~= nil
and ah(ac.Humanoid.JumpPower, workspace.Gravity)
if w ~= L then
w = L
x(u, L)
end
end
local K = I or p
local L = J or q
local M = if not J then C() else nil
local N, O = e(E, F, K, M and M.Nodes)
if not N or not O then return nil end
local P = if G and not J then t else nil
local Q = if not J
then function(Q)
return f(E, Q)
end
else nil
return ae(K, L, N, O, E, F, P, M, Q)
end
local E = 4
local function F(G)
local H = ac.Character
local I = ac.Humanoid
local J = ac.Root
for K, L in G do
if i(I) then
return false, nil
end
local M = L.Label
local N = M == "Jump" or M == "Jump1"
if M ~= "" and not N then
if ai(M, L.Position) == false then
return false, if i(I) then nil else K
end
continue
end
local O = L.Position
local P = J.Position
local Q = P.Y
if N then
if M == "Jump1" and I.WalkSpeed > 55 then
task.wait(0.1)
end
local R
n(function()
R = h(J.Position, O)
return R > 16 and not i(I) and j(H, I)
end, 4)
if i(I) then
return false, nil
end
if R > 16 or math.abs(Q - O.Y) > 2 then
k()
end
end
local R = G[K + 1]
local S = 4
if R and R.Label == "" and not N and math.abs(O.Y - Q) < 5 then
local T = R.Position
S = c(
I.WalkSpeed,
O.X - P.X,
O.Z - P.Z,
T.X - O.X,
T.Z - O.Z,
T.Y - O.Y
)
end
if not l(I, J, O, R and R.Position, Q, S) then
return false, if i(I) then nil else K
end
end
return true, nil
end
local function G(H, I, J)
local K = ac.Character
local L = ac.Humanoid
local M = ac.Root
for N = 1, E do
g.WaitUntilLanded(K, L)
if i(L) then return false end
local O = M.Position
local function P()
return D(O, H, ad.cannon, ad.jump_shortcuts)
end
local Q = if N == 1 and J then J else P()
if not Q and b.Clear() then
Q = P()
end
if not Q then
local R = ac.Notify
R("No path found", I or "<no name>", { Type = "error" })
if h(M.Position, o.SpawnPos.Value.Position) > 81 then
L.Health = 0
o.CharacterAdded:Wait()
ac.Context.Cancelled = nil
end
task.wait(1)
return false
end
local R = nil
local S = if ad.glider then aj(M.Position, Q) else Q
local T = if R then R.Draw(M.Position, S) else nil
local U, V = F(S)
L:Move(Vector3.zero, false)
if R then
R.Clear(T)
end
if U then
return true
elseif not V or i(L) then
return false
end
local W = S[V].Id
local X = if V > 1 then S[V - 1].Id else nil
if not X and W then
X = (e(O, nil, p))
end
if X and W and X ~= W then
b.Block(X, W, os.clock())
end
if N < E then
k()
task.wait(0.3)
end
end
return false
end
return {
GetPath = D,
Pathfind = G,
}
end a.a_=function()local ab=a.cache.a_ if not ab then ab={c=aa()}a.cache.a_=ab end return ab.c end end do local function aa()
local ab = 8
local ac = 4
local ad = 20
local function ae(af, ag, ah)
local ai, aj = ag.X - af.X, ag.Z - af.Z
local ak, b = ah.X - af.X, ah.Z - af.Z
local c = ai * ai + aj * aj
local d = if c > 0 then math.clamp((ak * ai + b * aj) / c, 0, 1) else 0
local e, f = ak - ai * d, b - aj * d
return math.sqrt(e * e + f * f)
end
local function af(ag, ah, ai, aj, ak)
local b, c = math.max(aj.X / 2 - ac, 0), math.max(aj.Z / 2 - ac, 0)
local d= { X = ag.X, Z = ag.Z }
local e, f, g = -1, -1, math.huge
for h = ai.X - b, ai.X + b, ab do
for i = ai.Z - c, ai.Z + c, ab do
local j = { X = h, Z = i }
local k = math.min(ae(j, j, ah), ak)
local l = math.floor(ae(ag, j, ah))
local m = ae(ag, ag, j)
local n = k > e
if k == e then
n = l > f or l == f and m < g
end
if n then
d, e, f, g = j, k, l, m
end
end
end
return d
end
local function ag(ah, ai, aj, ak)
return ae(ai, ai, aj) >= ak and ae(ah, ah, ai) >= 2 and ae(ah, ai, aj) >= ad
end
return { Closest = ae, Escape = af, Good = ag }
end a.a0=function()local ab=a.cache.a0 if not ab then ab={c=aa()}a.cache.a0=ab end return ab.c end end do local function aa()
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
local ah= {}
local ai= {}
for aj, ak in af do
local b = `{ak.Field}|{ak.Tool or ""}`
if ai[b] then
continue
end
ai[b] = true
local c
local d = 0
local e = {}
for f, g in af do
if not ac(g, ak.Field, ak.Tool, ag) then
continue
end
table.insert(e, g.Index)
d += 1
if ad(g, c) then
c = g
end
end
if c then
d += c.Score + (if c.Current then ab else 0)
table.insert(ah, {
Spot = { Field = ak.Field, Tool = ak.Tool, Leader = c.Index, Matched = e },
Value = d,
Amount = c.Amount,
})
end
end
table.sort(ah, function(aj, ak)
if aj.Value ~= ak.Value then
return aj.Value > ak.Value
elseif aj.Amount ~= ak.Amount then
return aj.Amount < ak.Amount
end
return aj.Spot.Leader < ak.Spot.Leader
end)
local aj = {}
for ak, b in ah do
aj[ak] = b.Spot
end
return aj
end
local function af(ag)
if not ag then
return 0
end
local ah, ai = ag[2], ag[3]
return if ah and ai then math.max(math.ceil(ai - ah), 0) else 0
end
return {
Rank = ae,
Left = af,
}
end a.a1=function()local ab=a.cache.a1 if not ab then ab={c=aa()}a.cache.a1=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.aD()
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
end a.a2=function()local ab=a.cache.a2 if not ab then ab={c=aa()}a.cache.a2=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.State
local ad = a.n()
.FieldNames
local ae = a.E().Items
local af = a.l()
local ag = a.b()
.ReplicatedStorage
local ah = a.m()
local ai = ah.Cache
local aj = a.a1()
local ak = a.a2().CanSwitchTo
local b = 1
local c = 0
local d= {
List = {},
Priority = {},
Planters = {},
Puffshrooms = {},
Tasks = {},
}
local function e(f, g)
return ac.quest_all_npcs
or f == "Black Bear" and not g and ac.quest_blackbear
or f == "Mother Bear" and ac.quest_motherbear
or f == "Panda Bear" and ac.quest_pandabear
or f == "Science Bear" and ac.quest_sciencebear
or f == "Dapper Bear" and ac.quest_dapperbear
or f == "Onett" and ac.quest_onett
or f == "Spirit Bear" and ac.quest_spiritbear
or f == "Black Bear" and g and ac.quest_blackbear2
or f == "Brown Bear" and ac.quest_brownbear
or f == "Bucko Bee" and ac.quest_buckobee
or f == "Riley Bee" and ac.quest_rileybee
or f == "Honey Bee" and ac.quest_honeybee
or f == "Polar Bear" and ac.quest_polarbear
or string.find(f, "Gummy Bear", 1, true) and ac.quest_gummybear
or string.find(f, "Bee Bear", 1, true) and ac.quest_beebear
end
local function f(g)
if g.Type == "Collect Pollen" then
if g.Zone == "Ant Field" then
return ac.quest_ants and "Ant" or nil
else
return if ac.quest_pollen then "Farm" else nil
end
elseif g.Type == "Collect Goo" then
if g.Zone == "Ant Field" then
return ac.quest_ants and "Ant" or nil
else
return if ac.quest_goo then "Goo" else nil
end
elseif g.Type == "Defeat Monsters" then
if string.find(g.MonsterType, "Ant", 1, true) then
return ac.quest_ants and "Ant" or nil
else
return if ac.quest_mobs then "Mob" else nil
end
elseif g.Type == "Collect Tokens" then
if ac.quest_duped_tokens and g.Tag == "Duped Ability" then
return "Duped"
elseif ac.quest_rage_tokens and g.Tag == "Rage" then
return "Rage"
elseif ac.quest_planters and g.Tag and string.find(g.Tag, "Planter", 1, true) then
return "Planter Tokens"
end
elseif g.Type == "Use Toy" then
return if ac.quest_toys then "Toy" else nil
elseif g.Type == "Match Pairs" then
return if ac.quest_memory_match then "Match" else nil
elseif g.Type == "Donate To Wind Shrine" then
return if ac.quest_windshrine then "Donate" else nil
elseif g.Type == "Craft Ingredients" then
return if ac.quest_craft then "Craft" else nil
elseif g.Type == "Share Jelly Beans" then
return if ac.quest_share_beans then "Share" else nil
elseif g.Type == "Defeat Puffshrooms" then
return if ac.quest_puffs then "Puffshrooms" else nil
elseif g.Type == "Have Total" then
local h = g.Tag
if ac.quest_petals and type(h) == "table" and h[1] == "Petals" then
return "Petals"
end
elseif g.Type == "Use Items" then
if g.Item == "RoyalJelly" then
return if ac.quest_rj then "RJ" else nil
else
return if ac.quest_items or ac.quest_feed_bees then "Items" else nil
end
elseif g.Type == "Feed Treats" then
return if ac.quest_feed_bees then "Feed" else nil
elseif g.Type == "Have Bees" then
return if ac.quest_level_bees and g.Level then "Level" else nil
elseif g.Type == "Collect Items" then
return if ac.quest_planters and g.Source == "Planter" then "Planter Items" else nil
elseif g.Type == "Collect Nectar" then
return if ac.quest_planters and g.NectarType then "Planter Nectar" else nil
end
return nil
end
local function g(h)
local i = d.Current
return i ~= nil and h.Title == i.Title and h.Description == i.Description
end
local function h(i)
local j = 0
if i.Type == "Duped" then
j += 20
elseif i.Type2 == "Field" then
j += 2
elseif i.Type2 == "Color" then
j += 1
end
if i.Type == "Goo" then
j += 5
end
if ac.quest_bear_priority and i.NPC and i.NPC == ac.quest_first_bear then
j += 50
end
if ac.quest_xmas_prio and i.Theme == "Xmas" then
j += 10
end
return j
end
local function i(j, k)
local l, m = g(j), g(k)
if l ~= m then
return l
end
local n, o = h(j), h(k)
if n ~= o then
return n > o
end
return (j.Amount or math.huge) < (k.Amount or math.huge)
end
local function j()
if os.clock() - c < b then
return
end
local k = ai()
local l, m = d.List, d.Priority
local n, o = d.Planters, d.Puffshrooms
table.clear(l)
table.clear(m)
table.clear(n)
table.clear(o)
local p
for q, r in k.Quests.Active do
local s = ah.QuestData[r.Name]
if
s
and s.NPC
and not s.Hidden
and (ac.quest_xmas and s.Theme == "Xmas" or s.Theme ~= "Xmas")
and e(s.NPC, s.Repeatable)
then
local t = s.Tasks
local u = ah.QuestProgress(t, k, r.StartValues, s.Name)
if type(t) == "function" then
t = af(t, ag.Quests, k)
end
if type(t) == "table" then
for v, w in u do
if w[1] >= 1 then
continue
end
local x = t[v]
local y = f(x)
if not y then
continue
end
local A = x.Description
if type(A) == "function" then
A = af(A, ag.Gui.QuestMenu.QuestMenuData, k)
end
if type(A) ~= "string" then
continue
end
local B = s.DisplayName
if B then
if type(B) == "function" then
B = af(B, ag.Gui.QuestMenu.QuestMenuData, k)
end
if type(B) ~= "string" then
continue
end
end
local C= {
Type = y,
Title = B or s.Name,
Description = A,
Theme = s.Theme,
NPC = s.NPC,
}
if y == "Farm" or y == "Goo" then
local D = if x.Tag then ah.Collectors[x.Tag] else nil
if D and not D.Restricted then
local E = x.Tag
if
E ~= k.EquippedCollector and not (ac.quest_tools and ak(E))
then
continue
end
C.Tool = E
end
local E = x.Zone and ad[x.Zone] ~= nil
local F = x.Color
if not E and not F then
continue
end
local G = x.Amount
if type(G) == "function" then
G = af(G, ag.Quests, k)
end
if type(G) ~= "number" then
continue
end
C.Amount = G
C.NPC = s.NPC
if E then
C.Type2 = "Field"
C.Field = x.Zone
elseif F then
C.Type2 = "Color"
C.Color = F
end
table.insert(l, C)
elseif y == "Duped" then
local D = ae.CorruptedField
if not D then
continue
end
C.NPC = s.NPC
C.Field = D
table.insert(l, C)
elseif y == "Petals" then
local D = if (x.Tag[3] == "InByColor" or x.Tag[3] == "In")
then x.Tag[4]
else nil
local E = if D then x.Tag[5] else x.Tag[3]
if D and ad[D] then
C.Field = D
C.NPC = s.NPC
table.insert(l, C)
elseif not D and E then
C.Color = E
C.NPC = s.NPC
table.insert(l, C)
end
elseif y == "Items" or y == "Feed" then
local D = x.Item or "Treat"
local E = ah.EggTypes[D]
local F = E ~= nil and E.TreatValue ~= nil
if E and (if F then ac.quest_feed_bees else ac.quest_items) then
C.Type = if F then "Feed" else "Items"
C.Item = D
C.Left = aj.Left(w)
C.Progress = w
table.insert(m, C)
end
elseif
y == "Craft"
or y == "Share"
or y == "RJ"
or y == "Donate"
or y == "Level"
then
C.Level = x.Level
C.Progress = w
C.Item = x.Item
C.Left = aj.Left(w)
table.insert(m, C)
elseif y == "Puffshrooms" then
C.Field = x.Zone
table.insert(o, C)
elseif y == "Ant" or y == "Rage" or y == "Match" then
p = p or y == "Rage"
table.insert(m, C)
elseif y == "Mob" then
C.MonsterType = x.MonsterType
table.insert(m, C)
elseif y == "Toy" then
C.Toy = x.Toy
table.insert(m, C)
elseif y == "Planter Tokens" then
local D, E = string.gsub(x.Tag, "Planter In ", "")
if ad[D] then
C.Field = D
elseif E == 0 then
C.Planter = x.Tag
end
if C.Field or C.Planter then
table.insert(n, C)
end
elseif y == "Planter Items" then
C.Item = x.Item
table.insert(n, C)
elseif y == "Planter Nectar" then
C.NectarType = x.NectarType
C.Progress = w
table.insert(n, C)
end
end
end
end
end
c = os.clock()
d.RageTokens = p
table.sort(l, i)
table.sort(n, function(q, r)
return q.Type ~= "Planter Nectar" and r.Type == "Planter Nectar"
end)
end
local function k()
c = 0
d.Current = nil
table.clear(d.Tasks)
end
return {
State = d,
Refresh = j,
Reset = k,
Score = h,
IsCurrent = g,
}
end a.a3=function()local ab=a.cache.a3 if not ab then ab={c=aa()}a.cache.a3=ab end return ab.c end end do local function aa()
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
local function ak(b, c)
return c >= 4 * (2 * b / ae + af)
end
local function b(
c,
d,
e,
f,
g,
h
)
if g then
local i
for j, k in e do
if
ak(k.Distance, f)
and h(k.Field)
and (not i or k.Distance < i.Distance)
then
i = k
end
end
if i then
return i.Field, i
end
end
if c and h(c) then
return c, nil
end
return if d and h(d) then d else nil, nil
end
local function c(d)
for e, f in d do
if
string.find(f, "Use free entry to start the challenge", 1, true)
and not string.find(f, "(", 1, true)
then
return e
end
end
for e, f in d do
if string.find(f, "Talk to Stick Bug", 1, true) then
return e
end
end
return nil
end
local function d(
e,
f,
g,
h,
i
)
local function j(k, l)
local m = math.sqrt((l.X - k.X) ^ 2 + (l.Z - k.Z) ^ 2) - k.Half - l.Half
return l.Y - k.Y <= h and m <= i
end
local k= {}
local l= {}
local m= {}
if j(f, g) then
return {}
end
for n, o in e do
if j(f, o) then
m[n] = true
table.insert(l, n)
end
end
local n = 1
while l[n] do
local o = l[n]
n += 1
if j(e[o], g) then
local p = { o }
local q= k[o]
while q do
table.insert(p, 1, q)
q = k[q]
end
return p
end
for p, q in e do
if not m[p] and j(e[o], q) then
m[p] = true
k[p] = o
table.insert(l, p)
end
end
end
return nil
end
local function e(f, g, h)
local i = f * f / (2 * g)
return i * 0.9, h * (2 * f / g) * 0.7
end
return {
FreeEntry = ab,
ParseTarget = ag,
ParseClock = ah,
ParseScore = ai,
Radius = aj,
TotemPays = ak,
Goal = b,
Choice = c,
Climb = d,
Jump = e,
}
end a.a4=function()local ab=a.cache.a4 if not ab then ab={c=aa()}a.cache.a4=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.m()
local ae = a.h()
local af = a.n()
local ag = a.a4()
local ah = a.E().Items
local ai = a.b()
.LocalPlayer
local aj = "Stick Bug"
local ak= { { Type = "Have Flags", Flags = { "StickBugTranslated" } } }
local b = {
EndsAt = nil ,
Score = 0,
Level = 1,
Target = nil ,
Starting = false,
}
local function c(d)
if d.Action == "Start" then
b.EndsAt = os.clock() + (d.TimeLeft or 600)
b.Score, b.Level = d.Score or 0, 1
b.Target = d.Target
b.Starting = false
elseif d.Action == "Close" then
b.EndsAt = nil
elseif d.Action == "UpdateScore" then
b.Score = d.Score or b.Score
elseif d.Action == "UpdateTarget" then
b.Target = d.Target or b.Target
b.Level = d.Level or b.Level
local e = ac.Task1
if e and e.Name == "stick_bug" and d.Target ~= ac.FieldName then
ac.Context.Cancelled = true
end
end
end
local d = ad.Events:FindFirstChild"StickBugEvent"
if d and d:IsA"RemoteEvent"then
ae.Add("stick_bug", d.OnClientEvent:Connect(c))
end
local function e(f, g)
local h = f:FindFirstChild(g)
return if h and h:IsA"TextLabel"then h.Text else ""
end
local function f()
local g = ai.PlayerGui:FindFirstChild"ScreenGui"
local h = if g then g:FindFirstChild"ChallengeInfo"else nil
local i = if h then h:FindFirstChild"SBChallengeInfo"else nil
if not i or not i:IsA"GuiObject"or not i.Visible then
return
end
local j = ag.ParseClock(e(i, "TimeValue"))
local k, l = ag.ParseTarget(e(i, "TargetValue"))
if j and j > 0 and j <= 900 and l then
b.EndsAt = os.clock() + j
b.Level, b.Target = k or 1, l
b.Score = ag.ParseScore(e(i, "ScoreValue")) or 0
end
end
pcall(f)
local function g()
local h = b.EndsAt
if not h then
return nil
end
local i = h - os.clock()
if i <= 0 then
b.EndsAt = nil
return nil
end
return i
end
local function h()
local i = ad.Cache()
if not ad.StatTools.CheckReqs(i, ak) then
return nil
end
local j = i.SystemTimes.StickBugFreeEntry
if type(j) ~= "number" then
return 0
end
return math.max(ag.FreeEntry - (workspace:GetServerTimeNow() - j), 0)
end
local function i(j)
local k = j:FindFirstChild"HumanoidRootPart"
return if k and k:IsA"BasePart"then k else nil
end
local function j()
local k= {}
local l
local function m(n)
for o in n do
local p = if o.Parent then ag.Radius(o.Name) else nil
local q = if p then i(o) else nil
if p and q then
k[q] = p
if string.find(o.Name, aj, 1, true) then
l = q
end
end
end
end
m(ah.StickBug)
m(ah.Mob)
return l, k
end
local function k(l)
if l:IsA"BasePart"then
return l.Position
elseif l:IsA"Model"then
local m = l.PrimaryPart or l:FindFirstChildWhichIsA("BasePart", true)
return if m and m:IsA"BasePart"then m.Position else nil
end
return nil
end
local function l()
local m = {}
local n = ac.Root.Position
for o, p in { workspace, workspace:FindFirstChild"Monsters", workspace:FindFirstChild"Happenings"} do
if not p then
continue
end
for q, r in (p ):GetChildren() do
if not string.find(r.Name, "Totem", 1, true) then
continue
end
local s = k(r)
local t = if s then af.Find(s) else nil
if s and t then
table.insert(m, {
Name = r:GetFullName(),
Field = t,
Distance = (s - n).Magnitude,
Position = s,
Key = r ,
})
end
end
end
return m
end
return {
Challenge = b,
OnEvent = c,
Left = g,
FreeEntry = h,
Monsters = j,
Totems = l,
NPC = aj,
}
end a.a5=function()local ab=a.cache.a5 if not ab then ab={c=aa()}a.cache.a5=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.Values
local ad = a.i()
local ae = ad.Context
local af = a.b()
local ag = af.WaitWhile
local ah = game:GetService"ReplicatedStorage"local ai = ah.Gui.MemoryMatchGui.MemoryMatchGuiTile
local aj = a.m()
local ak = a.l()
task.spawn(function()
local b = require(ah.MemoryMatchManager)
setthreadidentity(2)
b.InitListeners()
end)
local b = {
Basic = "Memory Match",
BadgeGuild = "Mega Memory Match",
Night = "Night Memory Match",
["35Zone"] = "Extreme Memory Match",
Winter = "Winter Memory Match",
}
local c = 3
local d = 10
local function e(f)
local g = 0
for h in f do
g += 1
end
return g
end
local function f(g)
local h = g.Grid.SlotArray
local i = g.MatchedTiles
local j = g.RevealedTiles
local k = ac[`memorymatch_bl_{g.GameType.Name}`]
local _=type(k) == "table"
local l = g.LastSelectedIndex
if l and not i[l] then
local m = j[l]
if m and not k[m] then
for n, o in h do
if n ~= l and not i[n] and j[n] == m and o.Tile.Flipped then
return { o }
end
end
end
end
for m, n in h do
if i[m] then
continue
end
local o = j[m]
if not o or k[o] then
continue
end
for p, q in h do
if m == p or i[p] then
continue
end
local r = j[p]
if not r then
continue
end
if o == r then
local s = (table.create(2) )
if n.Tile.Flipped then
table.insert(s, n)
end
if q.Tile.Flipped then
table.insert(s, q)
end
if #s > 0 then
return s
end
end
end
end
return nil
end
local function g(
h,
i
)
local j = h.Tile.Button
if not j:IsA"ImageButton"then
local k = ad.Console
k.Error"Invalid slot button"
return "error"
end
local k = i.Grid
local l = i.Chances
local m = i.LastSelectedIndex
local n = i.RevealedTiles[h.Index]
local o = getconnections(j.Activated)
for p, q in o do
local r = q.Function
if r then
ak(r, ai)
end
end
local p = ag(function()
return not ae.Cancelled
and not k.InputActive
and not i.WaitingForResponse
and not i.Finished
and k.Alive
end, 4)
if ae.Cancelled then
return "cancelled"
end
if
not p
or i.Chances == l
and i.LastSelectedIndex == m
and i.RevealedTiles[h.Index] == n
and not i.Finished
and k.Alive
then
return "stalled"
end
task.wait(0.15)
return "ok"
end
return function()
local h = ad.Console
local i = (debug.getupvalue(aj.MemoryMatchManager, 2) )
local j = if i then i.Grid else nil
if not i or not j then
h.Error"No active memory match game found"
return false
end
h.Status(true, `Doing {b[i.GameType.Name]}: {i.Chances} chances remaining`)
local k = ag(function()
return not ae.Cancelled
and not j.InputActive
and not i.WaitingForResponse
and not i.Finished
and j.Alive
end, 4)
if ae.Cancelled or not k or i.Finished or not j.Alive then
if not ae.Cancelled and not k then
h.Error"Memory match timed out waiting for input"
end
return false
end
local l = i.NumTiles
local m = j.SlotArray
local n = 0
local o = i.Chances
local p = e(i.MatchedTiles)
local q = e(i.RevealedTiles)
local r = os.clock()
local function s()
local t = i.Chances
local u = e(i.MatchedTiles)
local v = e(i.RevealedTiles)
if t ~= o or u ~= p or v ~= q then
o, p, q = t, u, v
r = os.clock()
return false
end
if os.clock() - r >= d then
h.Error"Memory match made no progress"
return true
end
return false
end
while not ae.Cancelled and i.Chances > 0 and j.Alive and not i.Finished do
if s() then
return false
end
h.Status(true, `Doing {b[i.GameType.Name]}: {i.Chances} chances remaining`)
local t = f(i)
if t then
for u, v in t do
local w = g(v, i)
if w == "cancelled" or w == "error" then
return false
end
if s() then
return false
end
if w == "stalled" then
n += 1
if n >= c then
h.Error"Memory match stalled"
return false
end
break
end
n = 0
end
else
local u = i.MatchedTiles
local v = i.RevealedTiles
local w = (table.create(l) )
for x = 1, l do
if not u[x] and not v[x] then
table.insert(w, x)
end
end
if #w == 0 then
for x = 1, l do
if not u[x] and m[x].Tile.Flipped then
table.insert(w, x)
end
end
end
if #w == 0 then
break
end
local x = w[math.random(#w)]
local y = g(m[x], i)
if y == "cancelled" or y == "error" then
return false
end
if s() then
return false
end
if y == "stalled" then
n += 1
if n >= c then
h.Error"Memory match stalled"
return false
end
else
n = 0
end
end
end
if ae.Cancelled then
return false
end
local t = {}
local u = table.create(#i.MatchedTiles / 2)
for v in i.MatchedTiles do
local w = i.RevealedTiles[v]
t[w] = true
end
for v in t do
table.insert(u, v)
end
h.Status(true, `{b[i.GameType.Name]} Rewards: {table.concat(u, ", ")}`)
return true
end
end a.a6=function()local ab=a.cache.a6 if not ab then ab={c=aa()}a.cache.a6=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local _=a.k()
.State
a.n()
local af = a.a3()
local ag = a.F()
.State
local ah = a.a5()
local ai = a.a4()
.Choice
local aj = a.i()
local ak = aj.Context
local b = a.b()
local c = b.RunService
local d = b.LocalPlayer
local e = a.a6()
local f = d.PlayerGui.ScreenGui.MinigameLayer
local g = d.PlayerGui.ScreenGui.NPC
local h = g.OptionFrame
local i = a.l()
local j = d.PlayerGui.Camera.Controllers.NPC
local k = 10
local l = 90
local m = 15
local n = 120
local o, p = 0, 0
local q, r = 0, 0
local function s()
for t, u in h:GetChildren() do
if u:IsA"TextButton"and u.Visible and string.find(u.Text, "Cancel", 1, true) then
local v = getconnections(u.MouseButton1Click)
for w, x in v do
local y = x.Function
if y then
i(y, j)
end
end
return true
end
end
local t = getconnections(g.ButtonOverlay.MouseButton1Click)
for u, v in t do
local w = v.Function
if w then
i(w, j)
end
end
return false
end
local function t()	local u= {}
local v = {}
for w, x in h:GetChildren() do
if x:IsA"TextButton"and x.Visible then
table.insert(u, x)
table.insert(v, x.Text)
end
end
local w = ai(v)
return if w then u[w] else nil
end
local function u()	local v = j.ActiveNPC.Value
local w = ag.Starting and v and v.Name == "Robo Bear"
local x = ah.Challenge.Starting and v and v.Name == ah.NPC
ah.Challenge.Starting = false
local y = g.TextBox.Text
local A = h.Visible
local B = os.clock()
local C = os.clock() + l
while g.Visible and c.Heartbeat:Wait() do
if ak.Cancelled then
return false
end
if os.clock() >= C then
local D = aj.Console			D.Warn"NPC dialog timed out, attempting to cancel"
s()
return false
end
local D = g.TextBox.Text
local E = h.Visible
if D ~= y or E ~= A then
y = D
A = E
B = os.clock()
elseif os.clock() - B >= k then
local F = aj.Console
F.Warn"NPC dialog stalled, attempting to cancel"
s()
return false
end
if h.Visible then
local F = h.Option1
local G = false
local H = false
if w then
for I, J in h:GetChildren() do
if
J:IsA"TextButton"
and J.Visible
and (
string.find(J.Text, "Spend 1 Robo Pass", 1, true)
or string.find(J.Text, "Start Round", 1, true)
)
then
H = true
F = J
break
end
end
end
if x then
local I = t()
if I then
H = true
F = I
end
end
if not H then
for I, J in h:GetChildren() do
if J:IsA"TextButton"and J.Visible and string.find(J.Text, "Cancel", 1, true) then
G = true
F = J
break
end
end
end
if not H and not G then
local I = if h.Option3.Visible
then h.Option3
elseif h.Option2.Visible then h.Option2
else nil
if I then
F = I
end
end
local I = getconnections(F.MouseButton1Click)
for J, K in I do
local L = K.Function
if L then
i(L, j)
end
end
else
local F = getconnections(g.ButtonOverlay.MouseButton1Click)
for G, H in F do
local I = H.Function
if I then
i(I, j)
end
end
end
end
return true
end
ac.Add("menus", function(v)
if g.Visible then
if os.clock() >= o then
af.Reset()
local w = u()
if ak.Cancelled then
return false
end
task.wait(0.25)
if not w then
q += 1
o = os.clock() + math.min(m * q, n)
else
q = 0
end
end
else
o = 0
q = 0
end
if f.Visible then
local w = false
for x, y in f:GetChildren() do
if not y:IsA"ImageLabel"then
continue
end
local A = y:FindFirstChild"GuiGrid"
local B = y:FindFirstChild"ChancesFrame"
local C = if B then B:FindFirstChild"CountLabel"else nil
if
A
and C
and y.Position.Y.Scale ~= 1
and C:IsA"TextLabel"
and C.Text ~= "0"
then
for D, E in A:GetChildren() do
if E:FindFirstChild"MemoryMatchGuiSlot"then
w = true
if os.clock() >= p then
local F = e()
if not F and not ak.Cancelled then
r += 1
p = os.clock() + math.min(m * r, n)
break
end
r = 0
return false
end
end
end
end
end
if not w then
p = 0
r = 0
end
else
p = 0
r = 0
end
return true
end)
ac.EnabledTasks.menus = true
return {
Dialog = g,
DoDialog = u,
}
end a.a7=function()local ab=a.cache.a7 if not ab then ab={c=aa()}a.cache.a7=ab end return ab.c end end do local function aa()a.g()
local ac = a.E().Items
local ad = a.i()
local ae = ad.Context
local af = a.b()
local ag = af.RunService
local ah = af.LocalPlayer
local ai = af.WaitWhile
local aj = a.aC()
local ak = a.m()
local b = a.aD()
local c = a.a_().Pathfind
local d = a.Y()
local e = a.a0().Closest
local f = d.Stopped
local g = a.a7()
local h = g.DoDialog
local i = g.Dialog
local j = 500
local k = 100
local l = 6
local m = Vector3.new(-2, 0, 8)
local n = RaycastParams.new()
n.FilterDescendantsInstances = { workspace.Cave }
n.FilterType = Enum.RaycastFilterType.Include
local o
local p
local function q(r, s, t, u)
if s == "Glue Dispenser" or s == "Gummy Mask" or s == "Gummyballer" then
return p(r)
end
if not u and (ad.Root.Position - r).Magnitude > 9 and not o() then
return false
end
local v = ad.Root
if (v.Position - r).Magnitude > 9 then
if not c(r, s, t) then
return false
end
ai(function()
return v.AssemblyLinearVelocity.Magnitude > 0.1
end, 2)
if (v.Position - r).Magnitude > 9 then
return false
end
end
return true
end
p = function(r)
local s = ad.Character
local t = ad.Humanoid
local u = ad.Root
if (u.Position - r).Magnitude > j then
local v = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local w = if v then v:FindFirstChild"Platform"else nil
if
not w
or not w:IsA"BasePart"
or not q(w.Position + m, "Gummy Bee Claimer", nil, true)
then
return false
end
local x = workspace:GetServerTimeNow()
local y = ak.Cache().PlayerActiveTimes.Gumdrops
local A = if type(y) == "number" then math.clamp(2 - (x - y), 0, 2) else 0
while A > 0 and not f(t) do
A -= ag.Heartbeat:Wait()
end
if not d.WaitUntilLanded(s, t) then
return false
end
d.Jump()
local B = os.clock() + 4
while not ac.GummyBee and os.clock() < B and ag.Heartbeat:Wait() do
if f(t) then
return false
end
end
ak.Event.PlayerActivesCommand{
Name = "Gumdrops",
}
if
not ai(function()
return not f(t) and (u.Position - r).Magnitude > j
end, 4) or f(t)
then
return false
end
if not d.WaitUntilLanded(s, t) then
return false
end
end
return d.WalkTo(t, u, r, 8, true)
end
o = function()
if (ad.Root.Position - b.GummyBearShop).Magnitude >= j then
return true
end
if table.find(ak.Cache().Accessories, "Gummy Mask") then
local r = workspace.NPCs["Gummy Bear"]
if not q(r.Platform.Position, "Gummy Bear", nil, true) then
return false
end
ak.Button("NPCs", nil, ah, r)
local s = ai(function() return not i.Visible end, 4)
if not s then
return false
end
local t = ad.Root
local u = h()
if not u then
return false
end
if
not ai(function()
return (t.Position - r.Platform.Position).Magnitude < j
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
local r = 28
local s = {
"Cloud Boost",
"Cloud Boost+",
}
local function t(
u,
v,
w,
x,
y,
A,
B,
C
)
local D = ad.Root
local E = ad.Humanoid
local F = v * v
local G = os.clock()
local H, I = D.Position
local J, K = 0, 0
local L
local M = 1.6666666666666665E-2
while true do
if ae.Cancelled or ae.Cancelled2 or w and x and not w[x] then
return false
end
local N = D.Position
local O = if B then u.Position else u
local P = O.X - N.X
local Q = O.Z - N.Z
local R = P * P + Q * Q
local S= if A and w and x then w[x] else nil
if R < F or S and S.Touched then
if C then
local T = workspace:GetServerTimeNow()
for U, V in s do
local W = ak.GetBuffInfo(V)
if W and T - W < 1 then
C = nil
break
end
end
if not (I and R > 9) then
I = nil
ag.Heartbeat:Wait()
continue
end
else
if A and x then
if S and not S.Touched then
local T = os.clock()
L = L or T
if T - L < ac.PreciseConfirm.Stay() then
E:Move(if R > 0.25 then Vector3.new(P, 0, Q).Unit else Vector3.zero, false)
ag.PreRender:Wait()
continue
end
ac.PreciseConfirm.Reached(x, T)
end
elseif y and w and x then
w[x] = nil
end
return true
end
end
local T = ae.AvoidMob
if T and T.Parent and e(N, O, T.Position) < (ae.AvoidMobRange or r) then
return false
end
ae.Arriving = y and R < k or nil
I = true
E:Move(Vector3.new(P, 0, Q).Unit * aj(R, E.WalkSpeed, M), false)
local U = ag.PreRender:Wait()
M = U
if os.clock() - G > 0.2 and (D.Position - H).Magnitude < 0.1 then
J += U
K += 1
if J > 0.1 and K >= l then
return false
end
else
H = D.Position
J, K = 0, 0
end
end
end
return {
Move = q,
GummyLeave = o,
FarmParticle = t,
}
end a.a8=function()local ab=a.cache.a8 if not ab then ab={c=aa()}a.cache.a8=ab end return ab.c end end do local function aa()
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
local ah= { menus = true, set_field = true, passives = true }
local function ai(aj)
return math.min(600 * 2 ^ (aj - 1), 7200)
end
local function aj()
local ak= {}
local b
local c = 0
local d, e
local f, g = 0, 0
local h = 0
local i= {}
local j= {}
local k = {}
k.Clear=function()
ak = {}
b = nil
d, e = nil, nil
end
k.Skip=function(l, m, n)
j[l] = n + m
end
k.Blocked=function(l, m)
local n = j[l]
return n ~= nil and m < n and not ah[l]
end
local function l(m, n)
table.insert(ak, m)
if #ak > ad then
table.remove(ak, 1)
end
if #ak < ac then
return nil
end
local function o(p)
local q, r, s = 0, 0, false
local t= {}
local u
for v = #ak - p + 1, #ak do
local w = ak[v]
q += w.Pollen
r += w.Honey
s = s or w.Spent
for x, y in w.Tasks do
t[x] = (t[x] or 0) + y
if not u or t[x] > t[u] then
u = x
end
end
end
return q, r, s, u
end
local p, q, r, s = o(ac)
f = math.max(f * af, p)
g = math.max(g * af, q)
if r or p > f * ae or q > g * ae then
h = 0
return nil
end
if s and ag[s] and not k.Blocked(s, n) then
if #ak < ad then
return nil
end
p, q, r = o(ad)
if r or p > f * ae or q > g * ae then
return nil
end
end
ak = {}
h += 1
if s and not ah[s] and not k.Blocked(s, n) then
local t = (i[s] or 0) + 1
i[s] = t
local u = ai(t)
k.Skip(s, u, n)
return { Kind = "skip" , Task = s, Seconds = u }
end
return { Kind = if h < 2 then "reset" else "restart", Task = s, Seconds = 0 }
end
k.Update=function(m, n)
local o = b
if not o or not d or not e then
o = { Pollen = 0, Honey = 0, Spent = false, Tasks = {} }
b = o
c = m
d, e = n.Pollen, n.Honey
end
o.Pollen += math.max(0, n.Pollen - d)
o.Honey += math.max(0, n.Honey - e)
o.Spent = o.Spent or n.Honey < e
d, e = n.Pollen, n.Honey
local p = n.Task
if p then
o.Tasks[p] = (o.Tasks[p] or 0) + 1
end
if m - c < ab then
return nil
end
c = m
b = { Pollen = 0, Honey = 0, Spent = false, Tasks = {} }
return l(o, m)
end
return k
end
return { New = aj, SkipSeconds = ai }
end a.a9=function()local ab=a.cache.a9 if not ab then ab={c=aa()}a.cache.a9=ab end return ab.c end end do local function aa()
local ab = a.a9()
local ac = a.i()
local ad = ac.Context
local ae = a.k()
.State
local af = a.X()
local ag = a.b()
.LocalPlayer
local ah = 2
local ai = ab.New()
local function aj(ak)
local b = ac.Task1
if b and b.Name == ak then
ad.Cancelled = true
end
end
local function ak(b)	return ai.Blocked(b, os.clock())
end
local function b(c)
if not ae.autofarm or not ae.stuck_recovery then
ai.Clear()
return
end
local d = ag:FindFirstChild"CoreStats"	if not d then
return
end
local e = ac.Task1
local f = ai.Update(os.clock(), {
Task = if e then e.Name else nil,
Pollen = d.Pollen.Value,
Honey = d.Honey.Value,
})
if not f then
return
end
local g = ac.Console
if f.Kind == "skip" and f.Task then
g.Warn(`Nothing earned during "{f.Task}", skipping it for {f.Seconds // 60} minutes`)
aj(f.Task)
return
end
g.Warn(`Nothing earned lately, {if f.Kind == "reset" then "resetting" else "restarting the farm loop"}`)
ad.Cancelled = true
ac.Humanoid.Health = 0
if f.Kind == "restart" then
ac.Task1, ac.Task2 = nil, nil
c()
end
end
local function c(d)
af.Add("stall", function()
while ac.Active do
b(d)
task.wait(ah)
end
end)
end
return { Start = c, Blocked = ak }
end a.ba=function()local ab=a.cache.ba if not ab then ab={c=aa()}a.cache.ba=ab end return ab.c end end do local function aa()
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
b,
c,
d
)
if ai.Since == 0 then
ai.Since = aj
end
if ak <= 0 then
ai.Phase = "Trip"
return true, nil
end
local e = aj - ai.Since
if ai.Phase == "Trip" then
if e >= ab then
af(ai, "Quests", aj)
return false, nil
end
return true, nil
elseif ai.Phase == "Quests" then
if e >= b then
af(ai, "Home", aj)
return false, "Home"
end
return false, nil
end
local f = if c then math.min(ac, ak) else ak
if e >= f + (if d then ad else 0) then
af(ai, "Trip", aj)
return true, "Trip"
end
return false, nil
end
local function ai(aj, ak, b)
if b <= 0 or aj.Phase ~= "Trip" then
return false
end
af(aj, "Quests", ak)
return true
end
local function aj(ak, b, c)
if c <= 0 or ak.Phase ~= "Quests" then
return false
end
af(ak, "Home", b)
return true
end
local function ak(b, c, d)
return if b.Phase == "Home" and d > 0 then math.max(d - (c - b.Since), 0) else nil
end
return { New = ae, Go = ag, Look = ah, Passed = ai, Home = aj, Left = ak }
end a.bb=function()local ab=a.cache.bb if not ab then ab={c=aa()}a.cache.bb=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.E().Items
local ae = a.m()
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
end a.bc=function()local ab=a.cache.bc if not ab then ab={c=aa()}a.cache.bc=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.bb()
local ae = a.bc()
local af = a.M()
.FormatTime
local ag = ad.New()
local ah
local function ai()	return ac.errands_stay * 60
end
local function aj(ak)
local b = ab.Console
if b then
b.Event("Farm", ak)
end
end
local function ak(b)
local c = ah
ah = nil
local d = if c then `The trip took {af(b - c)}. ` else ""
aj(`{d}Staying in {ac.field} for {ac.errands_stay} minutes`)
end
local function b(c)
local d = os.clock()
local e, f = ad.Look(ag, d, ai(), ac.errands_quests * 60, c, ae())
if f == "Trip" then
ah = d
aj(if c then "A field booster is ready, time for a trip" else "Time for a trip: toys, mobs, quests")
elseif f == "Home" then
ak(d)
end
return e
end
local function c()
ad.Passed(ag, os.clock(), ai())
end
local function d()
return if ai() <= 0 then 0 elseif ag.Phase == "Trip" then ag.Trips else nil
end
local function e()
return ag.Phase ~= "Home" or ai() <= 0
end
local function f()
local g = os.clock()
if ad.Home(ag, g, ai()) then
ak(g)
end
end
local function g()
ad.Go(ag, os.clock())
ah = os.clock()
end
local function h()
if ai() <= 0 then
return "Errands are done as soon as they are ready"
end
local i = ad.Left(ag, os.clock(), ai())
return if i
then `Next trip in {af(i)}`
elseif ag.Phase == "Quests" then "Doing quests in other fields"
else "On a trip"
end
return {
Allowed = b,
Passed = c,
Trip = d,
QuestFields = e,
Home = f,
Go = g,
Describe = h,
}
end a.bd=function()local ab=a.cache.bd if not ab then ab={c=aa()}a.cache.bd=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.State
local ad = a.i()
local ae = ad.Context
local af = a.L()
local ag = af.EnabledTasks
local ah = af.Queue
local ai = af.Fallback
local aj = a.m()
.IsPlayerFrozen
local ak = a.X()
local b = a.ba()
local c = a.bd()
local d = a.f()
local e = a.d()
.NewBreaker()
local f = a.b()
local g = f.LocalPlayer
local h = f.RunService
local i= { menus = true, set_field = true, movetofield = true }
local j = "guiding"
local function k(l)	for m, n in l do
if ae[n] then
return true
end
end
return false
end
local function l()	return ad.Active and ac.autofarm and ad.Humanoid.Health > 0
end
local function m(n, o)	ae.Cancelled = nil
ae.Cancelled2 = nil
ae.Arriving = nil
if o then
ad.Task2 = n
local p = af.Priorities.movetofield
if p and n.Priority > p then
ad.Status = "farm"
end
else
ad.Task1 = n
ad.Task2 = nil
end
local p = getthreadidentity()
local q, r = xpcall(n.FN, function(q)
return debug.traceback(tostring(q), 2)
end, ae)
setthreadidentity(p)
ad.Status = nil
if o then
ad.Task2 = nil
ae.Priority = nil
end
if q then
return r
end
local s = tostring(r)
local t = ad.Notify
if d.Record(`task {n.Name}`, s) and t then
t(`Task Error: {n.Name}`, s, { Type = "error", Persistent = true })
end
local u = if i[n.Name] then nil else e.Fail(n.Name, os.clock())
local v = ad.Console
if u and v then
v.Warn(`"{n.Name}" keeps failing, pausing it for {u // 60} minutes. Settings > Copy Errors`)
v.Error(`{n.Name}: {d.Short(s)}`)
end
return nil
end
local function n()
for o, p in ai do
if not l() or ae.Cancelled then
return false
end
if
ag[p.Name]
and not e.Paused(p.Name, os.clock())
and not (p.SkipConditions and k(p.SkipConditions))
then
local q = m(p, true)
if not q then
return false
elseif q == "again" then
return true
end
end
end
return true
end
local function o(p)
table.clear(ae)
if p then
for q, r in p do
ae[q] = r
end
end
return n()
end
local function p()
ak.Add("farm", function()
while h.Heartbeat:Wait() do
if ad.Humanoid.Health == 0 then
g.CharacterAdded:Wait()
task.wait(1)
continue
end
if l() then
table.clear(ae)
for q, r in ah do
if not l() then
break
end
if r.Name == j and not ae.Passive then
c.Passed()
end
if
ag[r.Name]
and not b.Blocked(r.Name)
and not e.Paused(r.Name, os.clock())
and (r.Name == "menus" or r.Name == "rbc" or not aj())
and not (r.SkipConditions and k(r.SkipConditions))
then
local s = m(r, false)
if s == "farm" then n() end
ad.Task1 = nil
if not s or s == "farm" or ae.Cancelled then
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
Farm = o,
Start = p,
}
end a.be=function()local ab=a.cache.be if not ab then ab={c=aa()}a.cache.be=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.Values
local ad = a.E().Items
local ae = a.i()
local af = ae.Context
local ag = a.aB()
local ah = ag.State
local ai = ag.RetryAt
local aj = a.b()
local ak = aj.RunService.Heartbeat
local b = aj.WaitWhile
local c = a.m()
local d = c.PlanterTypes
local e = a.n()
local f = a.a8().Move
local g = a.be().Farm
local h= {
Ticket = true,
Sticker = true,
Festive = true,
}
local function i(j)
local k = d[j.Type]
return if k then k.DisplayName else j.Type
end
local function j(k)
return {
AtPercentage = ac[k .. "harvest_at_percentage"] == true,
Percentage = ac[k .. "harvest_at"] ,
AfterTime = ac[k .. "harvest_after_time"] == true,
Hours = ac[k .. "time_to_harvest"] ,
IgnoreSmoking = ac[k .. "ignore_smoking"] == true,
}
end
local function k(l)
return l.Puffshroom or l.BulbPart.PuffshroomSpores.Enabled
end
local function l(m, n)
local o = m.GrowthPercent
if o >= 1 then
return true
end
if n.AtPercentage and o * 100 >= n.Percentage then
return true
end
if n.AfterTime then
local p = d[m.Type]
if p then
local q = o * p.MaxGrowth / 3600
return q >= n.Hours
end
end
return false
end
local function m(n, o)
if o.IgnoreSmoking and k(n) then
return false
end
if h[n.Type] then
return n.GrowthPercent >= 1
end
return true
end
local function n(o)
local p = ad.Field[o]
return p ~= nil
and (
next(p.Token) ~= nil
or next(p.TreatToken) ~= nil
or next(p.BuffToken) ~= nil
or next(p.PriorityToken) ~= nil
or next(p.PriorityTokenLoot) ~= nil
)
end
local function o(p)
if af.Cancelled or os.clock() < (ai[p.ActorID] or 0) then
return false
end
local q = i(p)
local r = e.Find(p.Pos)
if not r then
local s = ae.Console
s.Warn("Failed to find field for", q)
ai[p.ActorID] = os.clock() + 60
return false
end
local s = ae.Console
s.Status(nil, "Harvesting", q, "in", r)
if not f(p.Pos, q) then
if not af.Cancelled then
ai[p.ActorID] = os.clock() + 60
s.Warn("Failed to reach", q, "in", r)
end
return false
end
if p.Active then
p.Collected = true
c.Event.PlanterModelCollect(p.ActorID)
b(function()
return not af.Cancelled and p.Active == true
end, 10)
end
if p.Active then
if not af.Cancelled then
ai[p.ActorID] = os.clock() + 60
s.Warn("Failed to harvest", q, "in", r)
end
p.Collected = nil
return false
end
ah.LastFields[q] = r
ah.UsedAt[r] = os.time()
local t = ag.GetNectar(r)
if t then
ah.LastFields[t] = r
end
ag.SaveState()
e.Set(r)
local u= {
Loot = true,
Loot2 = true,
IgnoreFlower = true,
IgnoreMask = true,
IgnoreMats = true,
IgnoreConvert = true,
IgnoreStatus = true,
}
local v = os.clock() + 8
local w
while not af.Cancelled and os.clock() < v do
if n(r) then
w = os.clock()
elseif w and os.clock() - w > 0.5 then
break
end
g(u)
ak:Wait()
end
return true
end
return {
GetName = i,
GetConfig = j,
IsSmoking = k,
IsGrown = l,
FullyGrownOnly = h,
CanHarvest = m,
Harvest = o,
}
end a.bf=function()local ab=a.cache.bf if not ab then ab={c=aa()}a.cache.bf=ab end return ab.c end end do local function aa()
local ab = 45
local ac = 1200
local ad = 24
local function ae(af)
if not af then
return nil
end
local ag = af.LastAt - af.From
local ah = af.LastGrowth - af.Growth
return if ag >= ab and ah > 0 then ah / ag else nil
end
local function af(ag, ah, ai)
if not ag or ah < ag.LastGrowth then
return { From = ai, Growth = ah, LastAt = ai, LastGrowth = ah, Started = false }
end
if ah > ag.LastGrowth then
if not ag.Started then
return { From = ai, Growth = ah, LastAt = ai, LastGrowth = ah, Started = true }
end
ag.LastAt = ai
ag.LastGrowth = ah
if ai - ag.From > ac then
local aj = (ag.LastGrowth - ag.Growth) / (ai - ag.From)
ag.From = ai - ac / 2
ag.Growth = ah - aj * ac / 2
end
end
return ag
end
local function ag(ah, ai, aj)
return if ah >= ai then 0 elseif aj <= 0 then math.huge else (ai - ah) / aj
end
local function ah(ai)
local function aj(ak)
return math.min(ak.Hours + ak.Coming, ad)
end
local ak = {}
for b, c in ai do
if c.Growing == 0 or aj(c) < c.Minimum then
table.insert(ak, c)
end
end
table.sort(ak, function(b, c)
local d, e = aj(b) < b.Minimum, aj(c) < c.Minimum
if d ~= e then
return d
elseif d and b.Priority ~= c.Priority then
return b.Priority < c.Priority
elseif aj(b) ~= aj(c) then
return aj(b) < aj(c)
end
return b.Name < c.Name
end)
local b = {}
for c, d in ak do
b[c] = d.Name
end
return b
end
local function ai(aj, ak)
local b = table.clone(aj)
local c= {}
for d, e in aj do
c[e] = d
end
table.sort(b, function(d, e)
local f, g = ak[d] or 0, ak[e] or 0
if f ~= g then
return f < g
end
return c[d] < c[e]
end)
return b
end
return {
Rate = ae,
Track = af,
Left = ag,
Wanted = ah,
Rested = ai,
}
end a.bg=function()local ab=a.cache.bg if not ab then ab={c=aa()}a.cache.bg=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
.WaitWhile
local ad = a.a8().Move
local ae = a.i()
local af = ae.Context
local ag = a.m()
local ah = ag.PlanterTypes
local ai = a.aB()
.RetryAt
local aj = a.n()
local function ak()	return not af.Cancelled and #ag.GetPlanters() < 3 and os.clock() >= (ai.Plant or 0)
end
local function b(c)	for d, e in ag.GetPlanters() do
if e.Type == c then
return true
end
end
return false
end
local function c(d, e, f)
local g = (workspace.FlowerZones:FindFirstChild(e) )
local h = g.Position
if e == "Coconut Field" then
h += Vector3.new(0, 0, -10)
end
local i = ae.Console
local j = ah[d].DisplayName
i.Status(nil, "Planting", j, "in", e, if f then `({f})` else "")
ad(h, e)
if not af.Cancelled and aj.Find(ae.Root.Position) == e then
ag.Event.PlayerActivesCommand{
Name = j,
}
ac(function()
return not af.Cancelled and not b(d)
end, 10)
end
if b(d) then
return true
elseif not af.Cancelled then
ai.Plant = os.clock() + 60
ai[e] = os.clock() + 300
i.Warn("Failed to plant", j, "in", e)
end
return false
end
return {
CanPlant = ak,
Plant = c,
}
end a.bh=function()local ab=a.cache.bh if not ab then ab={c=aa()}a.cache.bh=ab end return ab.c end end do local function aa()a.g()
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
end a.bi=function()local ab=a.cache.bi if not ab then ab={c=aa()}a.cache.bi=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.State
local ad = a.n()
local ae = a.m()
local af = ae.PlanterTypes
local ag = ae.GetPlanters
local ah = a.aB()
local ai = a.bf()
local aj = a.bh()
local ak = a.bi()
local b = a.aA()
local function c(d, e)	local f = ad.Find(d.Pos)
if e.Type == "Planter Items" then
local g = if e.Item then ak[e.Item] else nil
if g then
for h, i in g do
if
(not i.Planter or i.Planter == d.Type)
and (not i.Fields or f and table.find(i.Fields, f))
then
return true
end
end
end
elseif e.Type == "Planter Tokens" then
local g = e.Planter
local h = af[d.Type]
local i = not e.Field or e.Field == f
local j = not g or g == "Planter" or h ~= nil and h.DisplayName == g
return i and j
elseif e.Type == "Planter Nectar" then
return f ~= nil and ah.GetNectar(f) == e.NectarType
end
return false
end
local function d(e)
return e.GrowthPercent >= 1
and not (ac.quest_planters_ignore_smoking and ai.IsSmoking(e))
end
local function e(f, g)
return c(f, g)
or g.Type == "Planter Tokens" and d(f)
end
local function f(g, h)
for i, j in h do
if e(g, j) then
return true
end
end
return false
end
local function g(h)
for i, j in h do
for k, l in ag() do
if d(l) and e(l, j) and ai.Harvest(l) then
return true
end
end
end
return false
end
local function h(i, j)
local k = ak[i]
if not k then
return nil, nil
end
for l, m in k do
local n = m.Planter
local o = m.Fields or ad.AllFields
local p = if n then { [n] = j[n] } else j
local q, r = ah.FindBest(p, o)
if q then
return q, r
end
end
return nil, nil
end
local function i(
j,
k
)
local l, m = j.NectarType, j.Progress
local n = if l then b[l] else nil
if not l or not m or not n then
return nil, nil
end
local o = m[3] - m[2]
for p, q in ag() do
local r = af[q.Type]
if r and c(q, j) then
local s = r.NectarMultipliers[l] or 1
o -= r.MaxGrowth * s
end
end
if o <= 0 then
return nil, nil
end
return ah.FindBest(k, n, l)
end
local function j(
k,
l
)
local m, n
local o
if k.Type == "Planter Items" and k.Item then
o = k.Item
m, n = h(k.Item, ah.GetAvailable(l))
elseif k.Type == "Planter Tokens" then
local p = l
local q = k.Planter
if q and q ~= "Planter" then
p = { [q ] = l[q] }
end
local r = ah.GetAvailable(p)
local s = if k.Field then { k.Field } else ad.AllFields
o = "Tokens"
m, n = ah.FindBest(r, s)
elseif k.Type == "Planter Nectar" and k.NectarType then
o = k.NectarType
m, n = i(k, ah.GetAvailable(l))
end
return m, n, o
end
local function k(l)
for m, n in l do
for o = 1, if n.Type == "Planter Nectar" then 3 else 1 do
if not aj.CanPlant() then
return true
end
local p, q, r = j(n, ac.quest_allowed_planters)
if not p or not q then
break
end
if not aj.Plant(p, q, `{n.Title}: {r}`) then
return false
end
end
end
return true
end
return {
IsForQuests = f,
Harvest = g,
Plant = k,
}
end a.bj=function()local ab=a.cache.bj if not ab then ab={c=aa()}a.cache.bj=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.n()
local ae = a.k()
local af = ae.State
local ag = ae.Values
local ah = a.aB()
local ai = a.bf()
local aj = a.bg()
local ak = a.a3()
local b = a.bj()
local c= {}
local function d()
local e = os.clock()
local f= {}
for g, h in ac.GetPlanters() do
f[h.ActorID] = true
c[h.ActorID] = aj.Track(c[h.ActorID], h.GrowthPercent, e)
end
for g in c do
if not f[g] then
c[g] = nil
end
end
end
local function e(f)
local g = af.planters_method
if not af.planters_enabled then
return nil
elseif g == "Nectar" then
return ai.GetConfig"planters_nectar_"
elseif g == "Cycles" then
local h = ah.State.Cycle
return if h then ai.GetConfig(`planters_cycles_cycle{h}_`) else nil
end
local h = ai.GetName(f)
for i = 1, 3 do
local j = `planters_manual_planter{i}_`
if ag[j .. "harvest"] and ag[j .. "planter"] == h then
return ai.GetConfig(j)
end
end
return nil
end
local function f(g, h)
if
ai.FullyGrownOnly[g.Type]
or af.quest_enabled
and af.quest_planters
and b.IsForQuests(g, ak.State.Planters)
then
return 1
end
local i = e(g)
local j = 1
if i then
if i.AtPercentage then
j = math.min(j, i.Percentage / 100)
end
if i.AfterTime and af.planters_method ~= "Cycles" then
j = math.min(j, i.Hours * 3600 / h.MaxGrowth)
end
end
return j
end
local function g(h)
local i = ad.Find(h.Pos)
local j = ac.PlanterTypes[h.Type]
local k = h.GrowthPercent
local l = aj.Rate(c[h.ActorID])
local m = math.huge
if j then
local n = l or ah.GrowthMultiplier(j, i or "") / j.MaxGrowth
m = aj.Left(k, f(h, j), n)
end
local n = e(h)
local o = ah.State.CycleStarted
if af.planters_method == "Cycles" and n and n.AfterTime and o then
m = math.min(m, math.max(n.Hours * 3600 - (os.time() - o), 0))
end
return {
ID = h.ActorID,
Name = ai.GetName(h),
Field = i or "Unknown Field",
Nectar = if i then ah.GetNectar(i) else nil,
Growth = k,
Smoking = ai.IsSmoking(h),
Left = m,
Measured = l ~= nil,
}
end
local function h()
local i = {}
for j, k in ac.GetPlanters() do
i[j] = g(k)
end
return i
end
return {
Sample = d,
List = h,
}
end a.bk=function()local ab=a.cache.bk if not ab then ab={c=aa()}a.cache.bk=ab end return ab.c end end do local function aa()a.g()
local ac = a.M()
.FormatTime
return function(ad)	local ae = string.format("%.1f", math.floor(ad.Growth * 1000) / 10)
local af = if ad.Left <= 0
then "ready"
elseif ad.Left == math.huge then "not growing"
else `{if ad.Measured then "" else "about "}{ac(ad.Left)} left`
return `{ad.Name}: {ae}%, {af} ({ad.Field})`
end
end a.bl=function()local ab=a.cache.bl if not ab then ab={c=aa()}a.cache.bl=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.X()
local ae = a.b()
local af = ae.HttpService
local ag = ae.LocalPlayer
local ah = a.aw()
local ai = a.ax()
local aj = a.ay().GetUrl
local ak = a.M()
local b = request or http_request
local c = a.az()
local d = a.at()local e = a.m()
local f = a.bk()
local g = a.bl()
local h = os.clock()
local i = {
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
local j = -math.huge
local function k(l, m, n)
local o = ab.Notify
if o then
o(l, m, { Type = if n then "success" else "error" })
end
end
local function l(m, n)
local o = if m then m:FindFirstChild(n) else nil
if o and (o:IsA"NumberValue"or o:IsA"IntValue") then
local p = o.Value
if p == p and math.abs(p) < math.huge then
return ak.FormatNum(p)
end
end
return nil
end
local function m()
if not ac.webhook_quest_done then
return nil
end
local n, o = pcall(function()
return table.clone(e.Cache().Quests.Completed)
end)
return if n then o else nil
end
local function n(o)
local p= {}
local function q(r, s, t)
if s and s ~= "" then
table.insert(p, { name = r, value = s, inline = not t })
end
end
q("Server Uptime", c.Server)
q("Session Honey", c.Gain)
q("Honey per Hour", c.Rate)
q("Honey Last Hour", c.Hour)
if ac.webhook_balloon then
local r, s = pcall(function()
local r = e.Cache().HiveBalloon
return if r then r.Pollen else 0
end)
if r and type(s) == "number" and s >= 0 and s < math.huge then
q("Hive Balloon Pollen", ak.FormatNum(s))
end
end
if ac.webhook_nectars then
local r = {}
local s = workspace:GetServerTimeNow()
for t, u in { "Comforting", "Invigorating", "Motivating", "Refreshing", "Satisfying" } do
local v, w = pcall(e.GetBuffTile, u .. " Nectar")
if v and w and type(w.TimerStart) == "number" and type(w.TimerDur) == "number" then
local x = w.TimerStart + w.TimerDur - s
if x > 0 and x < math.huge then
table.insert(r, u .. ": " .. ak.FormatTime(x))
end
end
end
q("Active Nectars", table.concat(r, "\n"), true)
end
if ac.webhook_planters then
local r, s = pcall(f.List)
local t= {}
for u, v in if r then s else {} do
t[u] = g(v)
end
q("Planters", ai.Lines(t), true)
end
if ac.webhook_items then
local r, s = pcall(function()
local r = e.Cache().Eggs
local s= {}
for t, u in i do
local v = r[u] or 0
local w = e.EggTypes[u]
if v > 0 and w then
table.insert(s, `{w.DisplayName}: {ak.FormatNum(v)}`)
end
end
return s
end)
q("Items", if r then ai.Lines(s) else nil, true)
end
if ac.webhook_drives then
local r, s = pcall(function()
local r = e.Cache().Eggs
local s= {}
for t, u in { "Red", "Blue", "White", "Glitched" } do
local v = r[`{u}Drive`] or 0
if v > 0 then
table.insert(s, `{u}: {v}`)
end
end
return s
end)
q("Drives", if r then ai.Lines(s) else nil)
end
if ac.webhook_stickers then
local r, s = pcall(function()
local r = ((e.Cache() )).Stickers
return `{#r.Book} in the book, {#r.Inbox} in the inbox`
end)
q("Stickers", if r then s else nil)
end
if ac.webhook_beequips then
local r, s = pcall(function()
local r = ((e.Cache() )).Beequips
return `{#r.Case} in the case, {#r.Storage} in storage`
end)
q("Beequips", if r then s else nil)
end
if ac.webhook_dappershop then
local r= {}
for s, t in d.Offers() do
r[s] = t.Beequip
end
q("Dapper Bear Sells", ai.Lines(r), true)
end
if ac.webhook_console then
local r = ab.Log
q("Console", ai.Lines(table.move(r, math.max(#r - 9, 1), #r, 1, {})), true)
end
q("Quests Completed", o, true)
return p
end
local function o(p, q)
local r = ag:FindFirstChild"CoreStats"
local s = ai.Build{
Player = ag.Name,
Extra = n(q),
Uptime = c.Uptime or ak.FormatTime(os.clock() - h),
Honey = l(r, "Honey"),
Pollen = l(r, "Pollen"),
Capacity = l(r, "Capacity"),
Field = ab.FieldName,
Timestamp = DateTime.now():ToIsoDate(),
Icon = aj"icon.png",
Test = p,
}
return ah.Send(b, ac.webhook_url, af:JSONEncode(s))
end
local function p()
ad.Cancel"webhook"
if not ab.Active or not ab.Notify or not ac.webhook then
return
end
if not ah.ValidateUrl(ac.webhook_url) then
k("Webhook", "Enter a valid Discord webhook URL.", false)
return
end
ad.Add("webhook", function()
local q = 0
local r = m()
while ab.Active and ac.webhook do
local s = math.clamp(ac.webhook_interval, 1, 60)
task.wait(s * 60)
if not ab.Active or not ac.webhook then
break
end
local t = m()
local u, v = o(false, ai.Completed(r, t))
if u then
r = t or r
q = 0
else
q += 1
local w = ab.Console
if w then
w.Warn("Webhook:", v)
end
if q >= 3 then
k("Webhook paused", "Three requests failed. Check the URL and re-enable the webhook.", false)
return
end
end
end
end)
end
local function q()
if not ab.Active or not ab.Notify or ad.Get"webhook_test"then
return
end
local r = os.clock()
if r - j < 5 then
k("Webhook", "Please wait before sending another test.", false)
return
end
j = r
ad.Add("webhook_test", function()
local s, t = o(true, nil)
if ab.Active then
k("Webhook test", if s then "Test message sent." else t or "Webhook request failed.", s)
end
end)
end
local function r(s)
if not ac.webhook_disconnect or not ah.ValidateUrl(ac.webhook_url) then
return
end
local t =
ai.Disconnected(ag.Name, s, ac.webhook_disconnect_id, DateTime.now():ToIsoDate())
task.spawn(ah.Send, b, ac.webhook_url, af:JSONEncode(t))
end
return {
Disconnected = r,
Refresh = p,
Test = q,
}
end a.bm=function()local ab=a.cache.bm if not ab then ab={c=aa()}a.cache.bm=ab end return ab.c end end do local function aa()
local ab = a.k()
.OnChange
local ac = a.bm()
ab("webhook", ac.Refresh)
ab("webhook_url", ac.Refresh)
ab("webhook_interval", ac.Refresh)
ab("webhook_quest_done", ac.Refresh)
ab("webhook_test", ac.Test)
return ac.Refresh
end a.bn=function()local ab=a.cache.bn if not ab then ab={c=aa()}a.cache.bn=ab end return ab.c end end do local function aa()local ab = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
local ac = "rbxassetid://10734950309"
local ad = "rbxassetid://10709812485"
local ae = Color3.fromRGB(125, 5, 0)
local af = ae
local ag = Color3.fromRGB(21, 22, 23)
local ah = Color3.fromRGB(27, 27, 29)
local ai = Color3.fromRGB(30, 30, 30)
local aj = Color3.fromRGB(33, 33, 33)
local ak = Color3.fromRGB(42, 42, 42)
local b = Color3.fromRGB(52, 53, 56)
local c = Color3.fromRGB(65, 67, 71)
local function d(e, f)
local g = Instance.new"UICorner"
g.CornerRadius = UDim.new(0, f)
g.Parent = e
return g
end
local function e(f, g)
local h = Instance.new"UIListLayout"
h.SortOrder = Enum.SortOrder.LayoutOrder
h.Padding = UDim.new(0, g)
h.Parent = f
return h
end
local function f(g, h)
local i = Instance.new"UIPadding"
if h.Top then    i.PaddingTop = UDim.new(0, h.Top) end
if h.Bottom then i.PaddingBottom = UDim.new(0, h.Bottom) end
if h.Left then   i.PaddingLeft = UDim.new(0, h.Left) end
if h.Right then  i.PaddingRight = UDim.new(0, h.Right) end
i.Parent = g
return i
end
local function g(h, i)
return UDim2.fromOffset(
math.max(8, (h.X - i.X) / 2),
math.max(8, (h.Y - i.Y) / 2)
)
end
local h
= setmetatable({}, { __mode = "k" })
local function i(j)
j.BackgroundColor3 = ae
h[j] = true
j.Destroying:Once(function()
h[j] = nil
end)
end
local function j(k)
if k ~= ae then
ae = k
for l in h do
l.BackgroundColor3 = k
end
end
end
return {
Indicator = ab,
SettingsIcon = ac,
IndentIcon = ad,
OriginalColor = af,
BackgroundColor = ag,
ModalBackgroundColor = ah,
TabsBackColor = ai,
ModalTabsBackColor = aj,
FolderColor = ak,
ObjectColor = b,
ObjectLightColor = c,
MainColor = function()
return ae
end,
SetMainColor = j,
BindMainColor = i,
AddCorner = d,
AddListLayout = e,
AddPadding = f,
CenteredPosition = g,
Tween08 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween10 = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween12 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
Tween16 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
LayoutTween = TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
}
end a.bo=function()local ab=a.cache.bo if not ab then ab={c=aa()}a.cache.bo=ab end return ab.c end end do local function aa()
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
local b, c = pcall(ak.Run)
local d = b and c ~= nil and c ~= false
if not d then
ai += 1
end
ah[aj] = {
Name = ak.Name,
Feature = ak.Feature,
OK = d,
Error = if b then nil else tostring(c),
}
end
return ah, ai
end
end a.bp=function()local ab=a.cache.bp if not ab then ab={c=aa()}a.cache.bp=ab end return ab.c end end do local function aa()
local ab
= {}
return ab
end a.bq=function()local ab=a.cache.bq if not ab then ab={c=aa()}a.cache.bq=ab end return ab.c end end do local function aa()
local ab = a.k()
.State
local ac = a.bq()
local ad = a.X()
local ae = a.n()
.FieldNames
local af = a.ay()local ag = af.Req
local ah = af.GetUrl
local ai = a.i()
local aj = ai.Context
local ak = a.b()
local b = ak.Players
local c = ak.LocalPlayer
local d = ak.HttpService
local e local f
local g
local function h()
if not g then return end
local i = ab.follow
local j = if i ~= "None" then b:FindFirstChild(i) else nil
local k = d:JSONEncode{
type = "follow",
data = if i ~= "None" and j and j:IsA"Player"then j.UserId else nil,
}
g:Send(k)
end
local i = { 15, 30, 60, 120, 300 }
local function j()
local k = os.clock()
local l, m = pcall(WebSocket.connect, ah(tostring(c.UserId), "websocket"))
if not ai.Active then
return true
end
local n = ai.Console
if l then
n.Log("Connected to websocket in", math.floor((os.clock() - k) * 100) / 100, "seconds")
g = m
else
n.Error("Failed to connect to websocket:", m)
return false
end
g.OnMessage:Connect(function(o)
if not ai.Active then return end
local p = string.sub(o, 1, 1)
if p == "{" then
local q, r = pcall(d.JSONDecode, d, o)
if not q or not r.type then
return
end
if r.type == "farm_field" then
ac.Following = true
local s = ai.Task1
if s and s.Name == "set_field" then
aj.Cancelled = true
end
if ae[r.field] and not ab.follow_fields_bl[r.field] then
ac.Field = r.field
end
elseif r.type == "follow_stop" then
ac.Following = nil
elseif r.type == "followed" then
ac.Followed = r.value
elseif r.type == "planter_times" then
end
if g then
g:Send(d:JSONEncode{
_id = r._id,
type = "ack",
})
end
elseif p == "g" then
local q = d:JSONEncode{
username = "Atlas BSS",
avatar_url = ah"icon.png",
embeds = {
{
author = {
name = `{if string.sub(o, 2, 2) == "t" then "Webhook Test" else "Atlas BSS"} - {identifyexecutor()}`,
icon_url = ah"icon.png",
},
image = {
url = "attachment://image.png",
},
},
},
}
local r = '--boundary\nContent-Disposition: form-data; name="payload_json"\n\n'
.. q
.. "\n"
.. '--boundary\nContent-Disposition: form-data; name="file[0]"; filename="image.png"\n'
.. "Content-Type: image/png\n\n"
.. string.sub(o, 3)
.. "\n--boundary--"
ag({
Method = "POST",
Url = ab.webhook_graph_url,
Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
Body = r,
}, "Failed to send graph:")
end
end)
g.OnClose:Connect(function()
g = nil
if not ai.Active then return end
n.Warn"Connection to websocket closed"
ac.Field = nil
ac.Following = nil
ac.Followed = nil
local o = ai.Task1
if o and o.Name == "set_field" then
aj.Cancelled = true
end
if e then
e = nil
return
end
ad.Add("websocket", function()
task.wait(15)
f()
end)
end)
h()
return true
end
f = function()
local k = 0
while ai.Active and not j() do
k += 1
task.wait(i[math.min(k, #i)])
end
end
local function k()
if g then
e = true
g:Close()
g = nil
end
end
local function l()
ad.Cancel"websocket"
k()
if ab.enable_websocket then
ad.Add("websocket", f)
end
end
return {
Close = k,
Connect = l,
Follow = h,
}
end a.br=function()local ab=a.cache.br if not ab then ab={c=aa()}a.cache.br=ab end return ab.c end end do local function aa()
local ab = a.ag()
a.g()
local ad = a.k()
.State
local ae = a.i()
local af = ae.Context
local ag = a.m()
local ah = ag.LocalAnimation
local ai = ag.Events
local aj = a.E()local ak = aj.List
local b = aj.Items
local c = ab(ai.FlyingEntityMove.OnClientEvent)
local d = ab(ai.FlyingEntityMoveToPart.OnClientEvent)
local e = ab(ai.FlyingEntityCreate.OnClientEvent)
local f = ab(ai.FlyingEntityDestroy.OnClientEvent)
local g = b.RbcMobsIdToBucket
local h = b.GoldCog
local i = b.Cog
local j = b.CogTurret
local k = b.Mech
local l = b.MegaMech
local m = b.PartyCog
local n = b.PartyCogTurret
local o = b.PartyMech
local p = b.PartyMegaMech
local function q(r, ...)
local s = ag.FlyingEntitiesByID[r]
if s then
local t = s.TypeName
if t ~= "Bee" or not ad.hide_bees then
(s ):MoveTo(...)
end
if (t == "Cogmower" or t == "Cogturret") and ae.Status == "farm" then
local u = ae.Task1
if u and u.Name == "rbc" then
af.Cancelled2 = true
end
end
end
end
local function r(
s,
t,
u,
v,
w,
...
)
local x = ag.FlyingEntitiesByID[s]
if x then
local y = x.TypeName
if y ~= "Bee" or not ad.hide_bees then
(x ):MoveToPart(t, u, w, v, ...)
end
if (y == "Cogmower" or y == "Cogturret") and ae.Status == "farm" then
local A = ae.Task1
if A and A.Name == "rbc" then
af.Cancelled2 = true
end
end
end
end
local function s(t, u, v, w)
local x = ag.CreateLocalFlyingEntity(t, u, v, w)
local y = w.TypeName
if y ~= "Bee" then
local A = w.ClientParams
local B = (
y == "Cogmower" and (A and (A.Gold and h or (A.Party and m)) or i)
or y == "Cogturret" and (A and (A.Party and n) or j)
or y == "Mechsquito" and (A and (A.Party and o or k) or k)
or y == "Mega Mechsquito" and (A and (A.Party and p or l) or l)
)
if B then
B[t] = x
g[t] = B
end
end
end
local function t(u)
local v = ag.FlyingEntitiesByID[u]
if v then
if v.TypeName ~= "Bee" then
local w = g[u]
if w then
w[u] = nil
g[u] = nil
end
end
(v ):Destroy()
end
end
local u, v = {}, {
"LocalCogmowers",
"LocalCogturrets",
"LocalMechsquitos",
"LocalMegaMechsquitos",
}
for w, x in v do
local y = (require )((ah )[x])
u[x] = debug.getupvalue(y.Init, 1)
end
local function w()
for x, y in u do
for A, B in y do
local C = B.Model.Name
local D = string.find(C, "Party")
local E = string.find(C, "Gold")
local F = (
string.find(C, "Cogmower") and (E and h or (D and m) or i)
or string.find(C, "Cogturret") and (D and n or j)
or string.find(C, "Mechsquito") and (D and o or k)
or string.find(C, "Mega Mechsquito") and (D and p or l)
)
if F then
local G = B.Entity.ID
F[G] = B
g[G] = F
end
end
end
end
return function(x)
if c and d and e and f then
local y = isfunctionhooked(c)
if not x then
if y then
for A, B in { c, d, e, f } do
restorefunction(B)
ak[B] = nil
end
end
table.clear(g)
table.clear(h)
table.clear(i)
table.clear(j)
table.clear(k)
table.clear(l)
table.clear(m)
table.clear(n)
table.clear(o)
table.clear(p)
elseif not y then
w()
hookfunction(c, newcclosure(q))
ak[c] = true
hookfunction(d, newcclosure(r))
ak[d] = true
hookfunction(e, newcclosure(s))
ak[e] = true
hookfunction(f, newcclosure(t))
ak[f] = true
end
end
end
end a.bs=function()local ab=a.cache.bs if not ab then ab={c=aa()}a.cache.bs=ab end return ab.c end end do local function aa()
return "https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/script.lua"
end a.bt=function()local ab=a.cache.bt if not ab then ab={c=aa()}a.cache.bt=ab end return ab.c end end do local function aa()
local function ab(ac)
local ad, ae, af, ag = string.match(ac, "v(%d+)%.(%d+)%.(%d+)%-plus%.(%d+)")
if not ad then
return nil
end
local ah = {}
for ai, aj in { ad, ae, af, ag } do
ah[ai] = tonumber(aj) or 0
end
return ah
end
local function ac(ad, ae)
local af, ag = ab(ad), ab(ae)
if not af or not ag then
return false
end
for ah = 1, 4 do
if af[ah] ~= ag[ah] then
return af[ah] > ag[ah]
end
end
return false
end
local function ad(ae)
return string.match(ae, "v[%d%.]+%-plus%.%d+") or "unknown version"
end
return { Newer = ac, Name = ad }
end a.bu=function()local ab=a.cache.bu if not ab then ab={c=aa()}a.cache.bu=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.e()
local ad = a.bt()
local ae = a.bu()
local af = a.f()
local ag = string.gsub(ad, "script%.lua$", "version.txt")
local ah
local ai = false
local function aj(ak)
local b, c = pcall(function()
return (game ):HttpGet(ak)
end)
return if b and type(c) == "string" then c else nil
end
local function ak(b)
local c = ab.Notify
local d = aj(ag)
if not c then
return
elseif not d then
if b then
c("Updates", "GitHub did not answer", { Type = "warning" })
end
elseif ae.Newer(d, ac) then
if b or ah ~= d then
ah = d
c(
"Update",
`{ae.Name(d)} is out, you have {ae.Name(ac)}. Settings > Update Now`,
{ Type = "info", Duration = 20 }
)
end
elseif b then
c("Updates", `{ae.Name(ac)} is the newest`, { Type = "success" })
end
end
local function b()
local c = ab.Notify
if ai then
return
end
ai = true
c("Update", "Downloading", { Type = "info" })
local d = aj(ad)
local e, f
if d and string.find(d, "Atlas BSS Plus", 1, true) then
e, f = loadstring(d)
else
e, f = nil, "the download failed"
end
ai = false
if not e then
af.Record("update", tostring(f))
c("Update", `Not updated: {f}`, { Type = "error", Duration = 10 })
return
end
task.spawn(e)
end
return { Check = ak, UpdateNow = b }
end a.bv=function()local ab=a.cache.bv if not ab then ab={c=aa()}a.cache.bv=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = a.f()
local ae = a.bp()
local af = a.az()
local ag = a.R()
local ah = a.U()
local ai = a.E().Items
local aj = "atlas/_report.txt"
local function ak()
local b = {}
for c, d in ac.Defaults do
local e = ac.Values[c]
if type(d) == "boolean" and type(e) == "boolean" and e ~= d then
table.insert(b, if e then c else `not {c}`)
end
end
table.sort(b)
return if #b > 0 then table.concat(b, ", ") else "all as they came"
end
local function b()
local c = {}
for d, e in (ae()) do
if not e.OK then
table.insert(c, `{e.Name} ({e.Feature}): {e.Error or "missing"}`)
end
end
return if #c > 0 then table.concat(c, "\n") else "nothing"
end
local function c()
local d, e = pcall(ag.Read)
local f, g = pcall(ah.Text)
local h = `{ab.StatusText or "nothing"}, field {tostring(ab.FieldName)}, {ab.Bees or 0} bees`
return ad.Clean(table.concat({
ad.Text(),
"\n== Now",
`{h}, {if d then e.Color else "unknown"} hive`,
`uptime {af.Uptime or "?"}, {af.Rate or "?"} honey per hour`,
`Precise targets stay {ai.PreciseSeconds or "?"} s, {math.floor(ai.PreciseConfirm.Sure() * 100)}% confirmed at the first try`,
"\n== Farming Check",
if f then g else "could not be read",
"\n== Missing",
b(),
"\n== Changed options",
ak(),
"\n== Console",
table.concat(ab.Log, "\n"),
}, "\n"))
end
local function d()
local e = c()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(aj, e)
end)
local f = pcall(setclipboard, e)
local g = ab.Notify
g(
"Report",
if f then "Copied, paste it where you ask for help" else `Your executor can't copy. It is in {aj}`,
{ Type = if f then "success" else "warning", Duration = 8 }
)
end
return { Text = c, Copy = d }
end a.bw=function()local ab=a.cache.bw if not ab then ab={c=aa()}a.cache.bw=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.m()
local ae = 1.5
local af = 100
local ag= {}
local ah = false
local function ai()
local aj = ab.Notify	if ah then
return
end
local ak = {}
for b in string.gmatch(tostring(ac.promo_codes), "[^%s,;]+") do
if #b <= af and not ag[b] then
ag[b] = true
table.insert(ak, b)
end
end
if #ak == 0 then
aj("Codes", "Every code in the box was tried already", { Type = "info" })
return
end
ah = true
aj("Codes", `Trying {#ak} codes, the game says which ones worked`, { Type = "info" })
task.spawn(function()
for b, c in ak do
pcall(function()
ad.Event.PromoCodeEvent(c)
end)
task.wait(ae)
end
ah = false
end)
end
return { Redeem = ai }
end a.bx=function()local ab=a.cache.bx if not ab then ab={c=aa()}a.cache.bx=ab end return ab.c end end do local function aa()
local ab = a.bo()
local ac = a.k()
local ad = ac.OnChange
local ae = a.i()
local af = a.f()
local ag = a.bp()
local ah = a.h()
local ai = a.E().List
local aj = a.b()
local ak = aj.Players
local b = aj.LocalPlayer
local c = aj.RunService
local d = aj.Lighting
local e = a.m()
local f = a.br()
local g = a.bs()
ad("enable_websocket", f.Connect)
ad("errors_copy", function()
local h = ae.Notify
if af.Count() == 0 then
h("Errors", "Nothing went wrong so far", { Type = "success" })
return
end
af.Save()
local i = pcall(setclipboard, af.Text())
h(
"Errors",
if i
then "Copied, paste them where you ask for help"
else `Your executor can't copy. They are in {af.Path}`,
{ Type = if i then "success" else "warning", Duration = 8 }
)
end)
local h = a.bv()
ad("update_ask", function()
h.Check(true)
end)
ad("update_now", h.UpdateNow)
ad("report_copy", a.bw().Copy)
ad("codes_redeem", a.bx().Redeem)
ad("self_check", function()
local i, j = ag()
local k = ae.Console
for l, m in i do
if m.OK then
k.Log("OK", m.Name)
else
k.Warn("MISSING", `{m.Name}: {m.Feature}`)
af.Record(`check {m.Name}`, `{m.Error or "missing"}. Needed for: {m.Feature}`)
end
end
local l = ae.Notify
l(
"Self Check",
if j == 0
then `All {#i} checks passed`
else `{j} of {#i} checks failed, see the console or Copy Errors`,
{ Type = if j == 0 then "success" else "warning", Duration = 10 }
)
end)
local i = {
"hide_particles",
"hide_duped_tokens",
"hide_blooms",
"hide_marks",
}
ad("phone_mode", function()
for j, k in i do
ac.Set(k, true)
end
local j = ae.Notify
j("Phone Mode", "On until you leave the game. Nothing was destroyed", { Type = "success" })
end)
ad("color", function(j)
if type(j) == "string" then
ab.SetMainColor(Color3.fromHex(j))
end
end)
do
ad("hide_bees", function(j)
g(j)
local k = e.LocalBees
if j and not ah.Get"hide_bees"then
local l = workspace.Bees.ChildAdded:Connect(function(l)
c.Heartbeat:Wait()
l:Destroy()
end)
workspace.Bees:ClearAllChildren()
ah.Add("hide_bees", l)
if not isfunctionhooked(k) then
hookfunction(k, function() end)
ai[k] = true
end
elseif not j then
ah.Disconnect"hide_bees"
if isfunctionhooked(k) then
restorefunction(k)
ai[k] = nil
local l = (require )((e.LocalAnimation ).LocalBees)
for m, n in l.GetOwnerBeeArrays() do
for o, p in n do
if p.Body and not p.Body.Parent then
l.CreateBody(p)
end
end
end
end
end
end)
ad("hide_flowers", function(j)
if j then
local k = workspace:FindFirstChild"Flowers"
if k then
k:Destroy()
end
local l = e.UpdateFieldBoostParticles
if not isfunctionhooked(l) then
hookfunction(l, function() end)
end
end
end)
ad("hide_balloons", function(j)
if j then
local k = workspace.Balloons:FindFirstChild"FieldBalloons"
if k then
k:Destroy()
end
end
end)
ad("hide_other_players", function(j)
if j and not ah.Get"hide_other_players"then
local function k(l)
if l ~= b then
local m = l.Character
if m then
m:Destroy()
end
ah.Add(l.Name, l.CharacterAdded:Connect(function(n)
n:Destroy()
end))
end
end
for l, m in ak:GetPlayers() do
k(m)
end
ah.Add("hide_other_players", ak.PlayerAdded:Connect(k))
elseif not j then
ah.Disconnect"hide_other_players"
for k, l in ak:GetPlayers() do
ah.Disconnect(l.Name)
end
end
end)
ad("hide_bss_ui", function(j)
b.PlayerGui.ScreenGui.Enabled = not j
end)
ad("hide_main", function(j)
if j and not ah.Get"hide_main"then
local k = e.Cache()
k.Settings.PollenPopUps = false
e.Event.PlayerSettingsEvent("PollenPopUps", false)
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
workspace.Terrain.WaterWaveSize = 0
workspace.Terrain.WaterWaveSpeed = 0
workspace.Terrain.WaterReflectance = 0
workspace.Terrain.WaterTransparency = 0
d.GlobalShadows = false
d.FogEnd = math.huge
d.FogStart = math.huge
d.Brightness = 0
ah.Add("hide_main", d.Changed:Connect(function()
d.GlobalShadows = false
d.FogEnd = math.huge
d.FogStart = math.huge
d.Brightness = 0
end))
end
end)
end
return true
end a.by=function()local ab=a.cache.by if not ab then ab={c=aa()}a.cache.by=ab end return ab.c end end do local function aa()
local function ab(ac, ad, ae, af)
local ag, ah = pcall(ac, af)
if not ag then
return nil, "Failed to check autoload file"
end
if not ah then
return {}, nil
end
local ai, aj = pcall(ad, af)
if not ai or type(aj) ~= "string" then
return nil, "Failed to read autoload file"
end
if not aj:match"^%s*{"and not aj:match"^%s*%[%s*%]%s*$"then
return nil, "Invalid autoload JSON"
end
local ak, b = pcall(ae, aj)
if not ak or type(b) ~= "table" then
return nil, "Invalid autoload JSON"
end
local c = {}
for d, e in pairs(b) do
if type(d) == "string" and d ~= "" and type(e) == "table" then
local f, g = e[1], e[2]
if type(f) == "string" and f ~= "" and type(g) == "string" and g ~= "" then
c[d] = { f, g }
end
end
end
return c, nil
end
local function ac(ad, ae, af)
local ag, ah = ad()
if not ag then
return false, ah, nil
end
af(ag)
local ai, aj = ae(ag)
if not ai then
return false, aj, nil
end
return true, nil, ag
end
return {
Read = ab,
Update = ac,
}
end a.bz=function()local ab=a.cache.bz if not ab then ab={c=aa()}a.cache.bz=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = a.bz()
local ae = a.b()
local af = ae.LocalPlayer
local ag = ae.HttpService
local ah = "default"
local ai = "atlas/_autoload.json"
local aj = tostring(af.UserId)
if not isfile(`atlas/{ah}.json`) then
local ak, b = ac.WriteConfig(ah, "{}")
if not ak then warn(`Failed to create default config: {b}`) end
end
local function ak()
return ad.Read(isfile, readfile, function(b)
return ag:JSONDecode(b)
end, ai)
end
local b, c = ak()
local d= b or {}
local function e()
local f, g = ak()
if not f then
return false, g
end
d = f
return true, nil
end
local function f(g)
local h, i = pcall(function()
writefile(ai, ag:JSONEncode(g))
end)
return h, if h then nil else tostring(i)
end
local function g(h)
local i, j, k = ad.Update(ak, f, h)
if k then
d = k
end
return i, j
end
local function h()
if not b then
warn(c or "Failed to load autoload file")
return
end
local i = d[aj]
local j = if af.Name ~= aj then d[af.Name] else nil
if i and i[2] == af.Name and not j then
return
end
local k = i or j
local l = `profile-{aj}`
if not k and not isfile(`atlas/{l}.json`) then
local m, n = ac.WriteConfig(l, "{}")
if not m then
warn(`Failed to create profile config: {n}`)
return
end
end
local m, n = g(function(m)
local n = m[aj] or m[af.Name]
m[aj] = { if n then n[1] else l, af.Name }
if af.Name ~= aj then
m[af.Name] = nil
end
end)
if not m then
warn(`Failed to save autoload map: {n}`)
end
end
h()
local function i()
e()
local j = {}
for k, l in d do
table.insert(j, l[2])
end
table.sort(j)
return j
end
local function j(k, l)
return g(function(m)
m[k] = l
end)
end
local function k(l)
local m, n = e()
if not m then
return false, n
end
if l == "" then
return false, "Username cannot be empty"
elseif l == af.Name then
return false, "Cannot add your own username"
elseif d[l] then
return false, "Username already added"
else
for o, p in d do
if p[2] == l then
return false, "Username already added"
end
end
end
local o = ab.SelectedConfig
local p, q = j(l, { o, l })
if not p then return false, q end
ab.SelectedProfile = {
UserId = nil,
Username = l,
Autoload = o,
}
return true, nil
end
local function l()
local m = ab.SelectedProfile
local n = m.UserId or m.Username
if n == aj then
return false, "Cannot delete your own autoload profile"
end
local o, p = j(n, nil)
if not o then return false, p end
local q = d[aj]
ab.SelectedProfile = {
UserId = aj,
Username = af.Name,
Autoload = if q then q[1] else ab.ActiveConfig,
}
return true, nil
end
local function m(n)
local o, p = e()
if not o then
return false, p
end
for q, r in d do
if r[2] == n then
ab.SelectedProfile = {
UserId = q,
Username = n,
Autoload = r[1],
}
return true, nil
end
end
return false, `Autoload not found for {n}`
end
local function n()
local o = ab.SelectedConfig
local p = ab.SelectedProfile
local q = p.UserId or p.Username
local r, s = j(q, { o, p.Username })
if not r then return false, s end
p.Autoload = o
return true, nil
end
local function o(p)
local q, r = j(aj, { p, af.Name })
if q then
ab.SelectedProfile = { UserId = aj, Username = af.Name, Autoload = p }
end
return q, r
end
local function p(q)
e()
local r = d[aj]
if not r then return end
local s = r[1]
local t, u = q(s)
if t then
ab.SelectedProfile.Autoload = s
ab.SelectedConfig = s
return
else
warn(`Failed to load autoload config: {u}`)
end
local v, w = q(ah)
if not v then warn(`Failed to load default config: {w}`) end
end
local function q(r, s)
if not isfile(`atlas/{s}.json`) then
return false, "Cannot redirect to a missing config"
end
local t= {}
local u, v = g(function(u)
for v, w in u do
if w and w[1] == r then
t[v] = w
u[v] = { s, w[2] }
end
end
end)
if not u then
return false, v
end
local w = ab.SelectedProfile
local x, y = pcall(delfile, `atlas/{r}.json`)
if not x and next(t) then
local A, B = g(function(A)
for B, C in t do
local D = A[B]
if C and D and D[1] == s and D[2] == C[2] then
A[B] = C
end
end
end)
if not A then
if w.Autoload == r then
w.Autoload = s
end
return false, `{y}\n{B}`
end
elseif x and w.Autoload == r then
w.Autoload = s
end
return x, if x then nil else `Failed to delete config file: {y}`
end
return {
SetOwn = o,
GetMap = i,
Add = k,
Delete = l,
Select = m,
Set = n,
LoadPlayerConfig = p,
Redirect = q,
}
end a.bA=function()local ab=a.cache.bA if not ab then ab={c=aa()}a.cache.bA=ab end return ab.c end end do local function aa()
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
} end a.bB=function()local ab=a.cache.bB if not ab then ab={c=aa()}a.cache.bB=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = a.bA()
local ae = a.n()
.FieldNames
local af = a.b()
.HttpService
local ag = ac.Values
local ah = ac.Defaults
local ai = ac.Sliders
local aj = ac.WriteConfig
local ak = "default"
local b = a.bB()
local function c()	if not isfolder"atlas"then
return { ak }
end
local d, e = pcall(listfiles, "atlas")
if not d or type(e) ~= "table" then return { ak } end
local f = {}
for g, h in e do
local i = h:match"([^/\\]+)%.json$"		if i and i:sub(1, 1) ~= "_" then
table.insert(f, i)
end
end
if #f == 0 then
table.insert(f, ak)
end
return f
end
local function d(e)
if e:sub(1, 1) == "_" then
return false, "Config name cannot start with an underscore"
elseif e:match"[/\\]"then
return false, "Config name cannot contain slashes"
elseif e:match"%.json$"then
return false, "Config name cannot end with .json"
elseif e == "" then
return false, "Config name cannot be empty"
end
return true, nil
end
local function e(f)
if isfile(`atlas/{f}.json`) then
return false, "Config already exists"
end
local g, h = d(f)
if not g then return false, h end
local i, j = aj(f, "{}")
if not i then return false, j end
ab.SelectedConfig = f
return true, nil
end
local function f(g)
if g == ab.ActiveConfig then
return false, "Cannot delete the active config"
end
local h = `atlas/{g}.json`
if not isfile(h) then return false, "Config file not found" end
local i, j = ad.Redirect(g, ab.ActiveConfig)
if not i then return false, j end
ab.SelectedConfig = ab.ActiveConfig
return true, nil
end
local function g(h, i)
local j = `atlas/{h}.json`
if not isfile(j) then return nil, "Config file not found" end
if i then
local k, l = ac.SaveConfig(true)
if not k then return nil, l end
end
local k, l = pcall(readfile, j)
if not k then return nil, `Failed to read config file: {l}` end
return l, nil
end
local function h(i, j)
local k, l = g(i, i == ab.ActiveConfig)
if k == nil then
return false, l
end
return aj(j, k)
end
local function i(j)
local k = `{j}_copy`
while isfile(`atlas/{k}.json`) do
k = `{k}_copy`
end
local l, m = h(j, k)
if not l then return false, m end
ab.SelectedConfig = k
return true, nil
end
local function j(k, l)
if isfile(`atlas/{l}.json`) then
return false, "Config already exists"
end
local m, n = d(l)
if not m then return false, n end
local o, p = h(k, l)
if not o then return false, p end
local q, r = ad.Redirect(k, l)
if not q then return false, r end
if ab.ActiveConfig == k then
ab.ActiveConfig = l
end
ab.SelectedConfig = l
return true, nil
end
local function k(l)
if not isfile(`atlas/{l}.json`) then
return false, "Config file not found"
end
return aj(l)
end
local function l(m, n)
local o, p = pcall(af.JSONDecode, af, m)
if not o or type(p) ~= "table" then return false, `Failed to decode JSON: {p}` end
if n then
ab.ActiveConfig = n
end
local q
= {}
for r, s in ah do
if not n and ac.IsLocal(r) then
continue
end
local t = ag[r]
if b[r] and p.antilag_keep ~= true then
continue
end
local u= p[r]
local v = s
if type(u) == "table" and type(s) == "table" then
local w= {}
for x, y in u do
if type(x) == "string" and y == true then
w[x] = true
end
end
v = w
elseif type(u) == "number" and type(s) == "number" and u == u then
local w = ai[r]
if w then
local x = if w.Options then w.Options.Step else nil
v = ac.GetSliderValue(u, w.Min, w.Max, x)
else
v = u
end
elseif type(u) == "string" and type(s) == "string" then
if r == "field" then
if ae[u] then
v = u
end
elseif r ~= "color" or pcall(Color3.fromHex, u) then
v = u
end
elseif type(u) == "boolean" and type(s) == "boolean" then
v = u
end
if ac.Set(r, v, true) then
table.insert(q, {
Id = r,
Value = v,
Old = t,
})
end
end
for r, s in q do
task.spawn(ac.RunLoadedAction, s.Id, s.Value, s.Old)
end
if not n then
return ac.SaveConfig(true, true)
end
return true, nil
end
local function m(n)
local o, p = g(n, true)
if o == nil then
return false, p
end
return l(o, n)
end
return {
ListConfigs = c,
CreateConfig = e,
DeleteConfig = f,
DuplicateConfig = i,
RenameConfig = j,
SaveToConfig = k,
ImportJSON = l,
LoadConfig = m,
}
end a.bC=function()local ab=a.cache.bC if not ab then ab={c=aa()}a.cache.bC=ab end return ab.c end end do local function aa()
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
end a.bD=function()local ab=a.cache.bD if not ab then ab={c=aa()}a.cache.bD=ab end return ab.c end end do local function aa()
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
end a.bE=function()local ab=a.cache.bE if not ab then ab={c=aa()}a.cache.bE=ab end return ab.c end end do local function aa()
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
end a.bF=function()local ab=a.cache.bF if not ab then ab={c=aa()}a.cache.bF=ab end return ab.c end end do local function aa()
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
quest_goo_method = "Passive",
quest_feed_bees = false,
quest_level_bees = false,
quest_treats = false,
quest_rj = false,
quest_share_beans = false,
quest_craft = false,
quest_windshrine = false,
materials = false,
windshrine = false,
printer = false,
stacker = false,
stacker_discard = false,
condenser = false,
dapper = false,
rbc_materials = false,
rbc_goo_method = "Passive",
rbc_stacker = false,
rbc_buy_pass = false,
rbc_buy_drives = {},
catalog_buy = false,
combo_auto = false,
shards_use = false,
}
return ab
end a.bG=function()local ab=a.cache.bG if not ab then ab={c=aa()}a.cache.bG=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = a.m()
local ae = a.n()
.FieldNames
local af = a.R()
local ag = a.bD()
local ah = a.bE()
local ai = a.bB()
local aj = a.bF()
local ak = a.bG()
local b = a.bC()
local c = a.bA()
local d = a.b()
local e = d.HttpService
local f = d.UserInputService.TouchEnabled
local g = "Red 21"
local h = "Dark Scythe"
local function i()	local j= {}
for k, l in ad.PlanterTypes do
if l.Reusable and k ~= "Plastic" then
j[l.DisplayName] = true
end
end
return j
end
local j = {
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
local k = { "Winter Memory Match", "Beesmas Feast", "Samovar", "Stockings", "Onett's Lid Art" }
local function l(m)
local n = workspace.Toys:FindFirstChild(m)
local o = if n then n:FindFirstChild"CostAmount"else nil
return n ~= nil and not (o and (o:IsA"IntValue"or o:IsA"NumberValue") and o.Value > 0)
end
local m= {
["Gummy Beacon"] = "gummy_beacon_activate",
["Robo Party Cake"] = "roboparty_spawn",
}
local function n(o)
for p, q in ak do
o[p] = q
end
for p, q in aj do
if q ~= "boosters_enabled" and not l(p) then
o[q] = false
end
end
for p, q in m do
if not l(p) then
o[q] = false
end
end
local p, q = i(), {}
local r= ac.Values.quest_allowed_planters
for s in r do
q[s] = p[s]
end
o.quest_allowed_planters = q
o.convert_instant = true
o.convert_allowed_instants = { ["Micro Converter"] = true }
o.convert_micro_boost = true
end
local function o(p)
p.toys_enabled = true
for q, r in j do
p[aj[r] ] = l(r)
end
if ad.IsBeesmas then
for q, r in k do
p[aj[r] ] = l(r)
end
p.gift_boxes = true
p.rune_auto = true
p.rune_change = true
p.anomaly_farm = true
p.anomaly_spot = true
p.anomaly_fields_bl = { ["Sunflower Field"] = true, ["Bamboo Field"] = true }
end
p.dispenser_royaljelly = ac.Values.cannon == true and l"Free Royal Jelly Dispenser"
p.boosters_enabled = true
p.boosters_allowed = { ["Red Field Booster"] = true }
p.ant = true
p.amulet_ant = true
p.rbc_enabled = true
p.rbc_daily = 1
p.rbc_upgrades = true
p.rbc_cog_upgrades = true
p.amulet_cog = true
p.errands_stay = 20
p.errands_quests = 5
end
local function p()
local q= (af.Resolve"Red")
for r, s in ag.Nectars(ah.Red) do
q[r] = s
end
q.planters_enabled = true
q.planters_method = "Nectar"
q.planters_nectar_preset = "Red"
q.planters_nectar_allowed_planters = i()
q.convert_balloon = true
q.convert_balloon_when = "Smart"
q.convert_balloon_hold = true
if ad.Cache().EquippedCollector == h then
q.face_fires = true
q.face_refresh = true
end
if f then
q.face_method = "BodyGyro"
end
local r = q.field
if type(r) == "string" then
q.quest_best_red_field = r
q.rbc_best_red_field = r
end
o(q)
n(q)
return q
end
local q = 4
local r = `atlas/_preset_{string.gsub(string.lower(g), " ", "_")}.txt`
local function s()
if not isfile(`atlas/{g}.json`) then
return false
end
local t, u = pcall(function()
return if isfile(r) then readfile(r) else nil
end)
return (if t and u then tonumber(u) or 1 else 1) < q
end
local function t()
local u = ag.Merge(ac.Values , ac.Defaults , p(), ai)
local v, w = ac.WriteConfig(g, e:JSONEncode(u))
if v then
pcall(writefile, r, tostring(q))
end
return if v then u else nil, w
end
local function u(v)
ac.SaveConfig(true)
if v or not isfile(`atlas/{g}.json`) then
local w, x = t()
if not w then
return false, x
end
end
local w, x = b.LoadConfig(g)
if w then
ab.SelectedConfig = g
end
return w, x
end
local function v()
if not isfile(`atlas/{g}.json`) then
local w, x = t()
if not w then
return false, x
end
end
return c.SetOwn(g)
end
local function w()
local x = ac.Values.field
if not ae["Pepper Patch"] and x ~= "Pepper Patch" then
return `{x}, because you can't enter Pepper Patch yet`
end
return tostring(x)
end
return {
Name = g,
Options = p,
Create = t,
IsOld = s,
Load = u,
StartWith = v,
FieldText = w,
}
end a.bH=function()local ab=a.cache.bH if not ab then ab={c=aa()}a.cache.bH=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = ac.GetUpdateEvent
local ae = ac.OnChange
local af = a.bA()
local ag = a.bC()
local function ah()
ac.Set("config_select", ab.SelectedConfig, true)
ac.Set("profile_select", ab.SelectedProfile.Username, true)
local ai = ad"config_loaded"
local aj = ad"profile_current"
if ai and aj then
ai(`Loaded config: {ab.ActiveConfig}`)
aj(`Config to autoload: {ab.SelectedProfile.Autoload}`)
end
end
local function ai(aj, ak, b, c)
local d = ab.Notify
if not ak then
d("Error", b or "Config action failed", { Type = "error" })
return
end
if c then
local e = c.CloseDropdown
if e then
local f = ac.Events[e]
local g = if f then f.DropdownClose else nil
if g then
g()
end
end
local f = c.Message
if f then
d(aj, if type(f) == "string" then f else f(), {
Type = "success",
})
end
end
if not (c and c.SkipRefresh) then
ah()
end
end
local function aj(ak, b, c, d)
ae(ak, function()
local e, f = c()
ai(b, e, f, d)
end)
end
local function ak(
b,
c,
d,
e
)
ae(b, function(f)
if type(f) == "string" then
local g, h = d(f)
ai(c, g, h, e)
end
end)
end
ae("config_select", function(b)
if type(b) == "string" then
ab.SelectedConfig = b
ah()
end
end)
aj("config_load", "Config Loaded", function()
return ag.LoadConfig(ab.SelectedConfig)
end, {
Message = function()
return `Loaded config: {ab.ActiveConfig}`
end,
})
aj("config_duplicate", "Config Duplicated", function()
return ag.DuplicateConfig(ab.SelectedConfig)
end, { CloseDropdown = "config_select" })
aj("config_save", "Config Saved", function()
return ag.SaveToConfig(ab.SelectedConfig)
end, {
Message = function()
return `Saved to config: {ab.SelectedConfig}`
end,
})
aj("config_delete", "Config Deleted", function()
return ag.DeleteConfig(ab.SelectedConfig)
end, { Message = "Deleted config", CloseDropdown = "config_select" })
ak("config_create", "Config Created", ag.CreateConfig, { CloseDropdown = "config_select" })
ak("config_rename", "Config Renamed", function(b)
return ag.RenameConfig(ab.SelectedConfig, b)
end, { CloseDropdown = "config_select" })
aj("config_export", "Config Exported", function()
setclipboard(ac.Export())
return true, nil
end, { Message = "Copied config to clipboard", SkipRefresh = true })
ak("config_import", "Config Imported", function(b)
return ag.ImportJSON(b)
end, {
Message = "Imported config from JSON",
SkipRefresh = true,
})
local b = a.bH()
local function c()
local d = if b.IsOld() then ". There are new settings: Make Red 21 New Again" else ""
return `{b.Name} is on. Farming {b.FieldText()}{d}`
end
aj("preset_red_load", "Red 21", function()
return b.Load()
end, { Message = c })
aj("preset_red_new", "Red 21", function()
return b.Load(true)
end, { Message = c })
aj("preset_red_start", "Red 21", b.StartWith, {
Message = "Used from the next start on. Load it to use it now",
})
ak("profile_select", "Profile Selected", af.Select)
ak("profile_add", "Profile Added", af.Add, { CloseDropdown = "profile_select" })
aj("profile_set", "Profile Set", af.Set, { Message = "Set config for profile" })
aj(
"profile_delete",
"Profile Deleted",
af.Delete,
{ Message = "Deleted autoload profile", CloseDropdown = "profile_select" }
)
return ah
end a.bI=function()local ab=a.cache.bI if not ab then ab={c=aa()}a.cache.bI=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.b()
.RunService
local ae = 20
local af = 240
local ag = false
local ah = false
local function ai(aj)	return (pcall(function()
(ad ):Set3dRenderingEnabled(aj)
end))
end
local function aj()
local ak = ac.battery_saver
if ak ~= ag then
if ai(not ak) then
ag = ak
elseif ak and ab.Notify then
ab.Notify("Battery Saver", "Your executor can't turn the 3D world off", { Type = "warning" })
end
end
local b = ac.fps_limit
local c = setfpscap
if type(c) == "function" and (b > 0 or ah) then
ah = b > 0
pcall(c, if ah then math.max(b, ae) else af)
end
end
local function ak()
if ag then
ai(true)
ag = false
end
if ah then
ah = false
pcall(setfpscap, af)
end
end
return { Refresh = aj, Restore = ak }
end a.bJ=function()local ab=a.cache.bJ if not ab then ab={c=aa()}a.cache.bJ=ab end return ab.c end end do local function aa()local ab = a.bo()
local ac = ab.AddCorner
local ad = a.b()
local ae = ad.TweenService
local af = ad.RunService.PreRender
local ag
local function ah()
if ag then
return ag:Clone()
end
local ai = (Instance.new"Frame")
ai.Name = "Bar"
ai.Active = true
ai.BorderSizePixel = 0
ai.ClipsDescendants = true
local aj = ac(ai, 4)
aj.BottomLeftRadius = UDim.new(0, 0)
aj.BottomRightRadius = UDim.new(0, 0)
ai.Size = UDim2.new(1, 0, 0, 25)
local ak = Instance.new"TextLabel"
ak.BackgroundTransparency = 1
ak.Font = Enum.Font.GothamBold
ak.TextColor3 = Color3.new(1, 1, 1)
ak.TextSize = 14
ak.TextXAlignment = Enum.TextXAlignment.Left
ak.Position = UDim2.fromOffset(10, -1.5)
ak.Size = UDim2.new(1, -45, 1, 0)
ak.Parent = ai
local b = Instance.new"ImageButton"
b.BackgroundTransparency = 1
b.Image = ab.Indicator
b.Rotation = 90
b.Position = UDim2.new(1, -25, 0, 2.5)
b.Size = UDim2.fromOffset(20, 20)
b.Parent = ai
ag = ai
return ai:Clone()
end
return function(ai, aj, ak)
local b = ah()
ab.BindMainColor(b)
local c = b.TextLabel
c.Text = aj
do
local d = Instance.new"UIDragDetector"
d.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
d.Parent = b
local e
local f
local g
local function h(i)
if e and f then
local j = i - e
return f + UDim2.fromOffset(j.X, j.Y)
end
return nil
end
local function i()
if g then
ai.Position = g
g = nil
end
end
d.DragStart:Connect(function(j)
e = j
f = ai.Position
g = nil
end)
d.DragContinue:Connect(function(j)
local k = g ~= nil
g = h(j)
if g and not k then
af:Once(i)
end
end)
d.DragEnd:Connect(function(j)
g = h(j)
i()
e = nil
f = nil
end)
end
local d = false
local e = b.UICorner
local f = b.ImageButton
local function g(h)
if d == h then return end
d = h
ae:Create(f, ab.Tween12, {
Rotation = if d then 180 else 90,
}):Play()
e.BottomLeftRadius = UDim.new(0, if d then 4 else 0)
e.BottomRightRadius = UDim.new(0, if d then 4 else 0)
ak(d)
end
f.Activated:Connect(function()
g(not d)
end)
b.Parent = ai
return b, g
end
end a.bK=function()local ab=a.cache.bK if not ab then ab={c=aa()}a.cache.bK=ab end return ab.c end end do local function aa()
local ab = a.b()
.TweenService
local ac = a.bK()
local ad = a.bo()
local function ae(af, ag, ah)	local ai = math.max(120, af.X - 16)
local aj = math.max(120, af.Y - 16)
local ak = math.min(ag.X, ai)
local b = math.min(ag.Y, aj)
return Vector2.new(
math.clamp(ah.X, ak, ai),
math.clamp(ah.Y, b, aj)
)
end
return function(
af,
ag,
ah,
ai,
aj,
ak
)
local b = ae(ah.AbsoluteSize, aj, ai)
local c = false
local function d()
return UDim2.fromOffset(b.X, if c then 25 else b.Y)
end
local e = if ak then ak.OnSizeChanged else nil
af.Size = d()
local f = Instance.new"UIScale"
f.Parent = af
local g = Instance.new"Frame"
g.AnchorPoint = Vector2.new(1, 1)
g.BackgroundTransparency = 1
g.Position = UDim2.fromScale(1, 1)
g.Size = UDim2.fromOffset(20, 20)
g.Parent = af
local h, i = ac(af, ag, function(h)
c = h
g.Visible = not c
local i = ab:Create(af, ad.Tween10, {
Size = d(),
})
i:Play()
return i
end)
local function j(k, l)
b = ae(ah.AbsoluteSize, aj, Vector2.new(k, l))
af.Size = d()
if e then e(b) end
return b
end
local k = Instance.new"UIDragDetector"
k.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
k.Parent = g
local l
local m
k.DragStart:Connect(function(n)
l = n
m = af.AbsoluteSize / f.Scale
end)
k.DragContinue:Connect(function(n)
local o = m + (n - l) / f.Scale
j(o.X, o.Y)
end)
local function n()
return b
end
local function o(p)
f.Scale = p
end
return {
Bar = h,
SetScale = o,
SetCollapsed = i,
SetSize = j,
GetExpandedSize = n,
}
end
end a.bL=function()local ab=a.cache.bL if not ab then ab={c=aa()}a.cache.bL=ab end return ab.c end end do local function aa()
local ab = a.bo()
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
end a.bM=function()local ab=a.cache.bM if not ab then ab={c=aa()}a.cache.bM=ab end return ab.c end end do local function aa()
local ab = a.b()
local ac = ab.GuiService
local ad = a.bo()
local ae = ad.AddCorner
local af = ad.AddPadding
local ag = ad.AddListLayout
local ah = a.bL()
local ai = a.bM()
local aj = 8
local ak
local function b()
if not ak then
local c = Instance.new"Frame"
c.Name = "Modal"
c.Active = true
c.BackgroundColor3 = ad.ModalBackgroundColor
c.BorderSizePixel = 0
c.ClipsDescendants = true
ae(c, 4)
local d = Instance.new"ScrollingFrame"
d.AutomaticCanvasSize = Enum.AutomaticSize.Y
d.BackgroundTransparency = 1
d.BorderSizePixel = 0
d.CanvasSize = UDim2.new()
d.ScrollBarThickness = 6
d.ScrollingDirection = Enum.ScrollingDirection.Y
d.Size = UDim2.fromScale(1, 1)
local e = ag(d, 4)
e.HorizontalAlignment = Enum.HorizontalAlignment.Center
af(d, { Left = 10, Right = 10, Top = 35, Bottom = 10 })
d.Parent = c
local f = Instance.new"TextBox"
f.BackgroundColor3 = ad.ObjectColor
f.BorderSizePixel = 0
f.ClearTextOnFocus = true
f.Font = Enum.Font.GothamBold
f.TextColor3 = Color3.new(1, 1, 1)
f.TextSize = 13
f.PlaceholderText = "Search"
f.Text = ""
f.Size = UDim2.fromOffset(150, 20)
ae(f, 4)
af(f, { Bottom = 4 })
f.Parent = d
ak = c
end
return (ak
):Clone()
end
return function(c, d, e, f)
local g = b()
local h = g.ScrollingFrame
local i = Vector2.new(300, if d then d.AbsoluteSize.Y else 520)
local j = ah(g, e, c, i, f or Vector2.new(300, 200))
local k = j.GetExpandedSize().X
local l = c.AbsoluteSize
local m = if d then d.AbsolutePosition.X + d.AbsoluteSize.X + aj else aj
if m + k > l.X then
m = math.max(8, l.X - k - aj)
end
local n = if d then d.AbsolutePosition.Y + ac:GetGuiInset().Y else aj
g.Position = UDim2.fromOffset(m, n)
g.Parent = c
local o = ai(j.Bar, "Close", UDim2.new(1, -90, 0, 3.5))
o.Activated:Once(function()
g:Destroy()
end)
return {
Instance = g,
Box = h,
Bar = j.Bar,
}
end
end a.bN=function()local ab=a.cache.bN if not ab then ab={c=aa()}a.cache.bN=ab end return ab.c end end do local function aa()
return {
{
Version = "v1.3.0-plus.30",
Changes = {
"Fixed on Delta: activating Runes stopped with an error, because functions of the game took away the right to write into the window. Rune timers and Hive Combos that stayed empty have the same cause",
"The 10 minute summary does not count the time when farming was stopped",
"The console tells why it goes to another field: a Puffshroom, a Sprout, an anomaly, a boost",
"The console tells how often all 3 Precise targets were hit, how far away they were and how fast you walk",
"When a boss can't be reached, the console tells where the walk ended",
},
},
{
Version = "v1.3.0-plus.29",
Changes = {
"Combo Maker: 7 red combos from guides can be built before you discovered them: Getting Revenge, Red Faction, Walk On The Wild Side, Mythic Trio, Flames of Fury, The Kindlers and Pentamarks. They are marked (new). Their form is compared with the game first, and Auto Combo leaves them out until you allow it",
"Lobs: all of them are caught, also Red, Blue and + Bombs and kinds that are new in the game. 38 kinds with their own switch and priority. It knows where a lob lands after it bounced, and collects tokens until it is time to go",
"Anomalies: goes there at once, stays near a Bramble, in the good light or near a Bamboo Shoot, and tells the level it reached. Works for one that already runs when the script starts",
"Runes: an awake Rune that fits none of your combos gets another shape for free when the game allows it. More than one spot to press it from, and another way to read the Runes when the first one fails",
"New: Beesmas > Rune Shards starts anomalies in the field you choose, with a time between two and an amount to keep. Off by default, Red 21 never uses them",
"Red 21 has new settings: Runes, the anomaly of the Rose Field and priorities for lobs. Press Config > Make Red 21 New Again",
},
},
{
Version = "v1.3.0-plus.28",
Changes = {
"Red 21 uses no items while farming: Gumdrops for quests and goo, materials, stingers, dice, beans, donations and everything else that spends is turned off, whatever was on before. Press Config > Make Red 21 New Again",
"Items are only for Boost Mode, that you start yourself, inside its limits",
"Convert Settings > Micro-Converters Only In Boost Mode, and Boost Mode > Most Micro-Converters Per Boost (5)",
"The question before a boost and the report after it tell about Micro-Converters too",
},
},
{
Version = "v1.3.0-plus.27",
Changes = {
"Red 21 has new settings: every free toy, Memory Match for tickets, the Ant Challenge with free passes, one Robo Bear Challenge a day, 20 minutes in the field between two trips. Press Config > Make Red 21 New Again",
"It looks at the price of every toy in the game, and only turns on those that cost nothing",
"RBC > Most A Day: with ten passes it would play for ten hours without farming",
"One Ant Challenge for every trip, not one after the other",
"A window of the Robo Bear Challenge that nobody answers does not stop the farming any more",
"Choosing the next toy no longer freezes the phone for a moment",
"Quests get their time even after a very long trip",
},
},
{
Version = "v1.3.0-plus.26",
Changes = { "Loading a config while farming does not start a trip" },
},
{
Version = "v1.3.0-plus.25",
Changes = {
"Farming > Stay In The Field: farms your field for 15 minutes, then does toys, mobs, planters and claims in one trip, then quests in other fields for 5 minutes. 0 minutes is like before",
"Quests of the color of your field are done in your field, not in another one of that color",
"A trip does not start while a Scorching Star shines, but goes early for a field booster",
"Toys: the console tells what was used. One the game does not accept is left alone for a while, with the reason",
"The console tells for which quest it goes to a field, FPS and freezes every 10 minutes, and why a task keeps failing",
"Farming Check: how much of the time was spent in your own field",
},
},
{
Version = "v1.3.0-plus.24",
Changes = {
"Home > Honey Graph: the honey of the last 60 minutes as bars, orange during a boost",
"Webhook > Graph Settings works: posts the graph to Discord, drawn with text, so no other website is needed",
"Settings > Window Background works: the ID of a Roblox image behind the window",
"Settings > Anonymous Mode works: hides the names at the hives and in the alerts, only on your screen",
},
},
{
Version = "v1.3.0-plus.23",
Changes = {
"Robo Bear Challenge: Auto Use Materials works, with its own list, Drives (one in every round, 5 are kept) and a minimum round",
"RBC: Configure Upgrades and Configure Bee Priority work: 0 never, 5 automatic, 10 first",
"RBC: much better automatic upgrades. Bonuses for fields you are not in counted four times before, and red ones like Bruteforce almost not at all",
"No Snowflakes are used in a round of RBC any more, the game turns Cool Breeze off there",
"Long option windows open without freezing the phone",
},
},
{
Version = "v1.3.0-plus.22",
Changes = {
"Shorter freeze at the first walk after Start: the points of the map are prepared while the script loads, more than twice as fast as before",
"The made up game now also plays on a slow phone, in a hive without Scorching Star, and with a player who keeps changing options",
},
},
{
Version = "v1.3.0-plus.21",
Changes = {
"Stick Bug: enters his field at the edge away from him, not in the middle where he stands, and goes away from him earlier",
"Keeps away from Stick Bug as well when somebody else started the challenge and he comes to your field",
"Follow The Boost works for Medium and Max too: goes to another field of that color when the dice gave it 2 more stacks than yours (off as before)",
"Whole challenges and Max boosts are played in the made up game before every release now",
},
},
{
Version = "v1.3.0-plus.20",
Changes = {
"Stays in the field with a full bag while a Scorching Star shines: its end converts the whole bag. Before, it walked to the hive and often arrived with an empty bag",
"With Instant Convert, a Micro-Converter makes room in a full bag during a Scorching Star",
"Boost Mode goes from the hive straight to the field booster, not to the field first",
"Farming Check explains better what helps against a full bag",
},
},
{
Version = "v1.3.0-plus.19",
Changes = {
"New on Home: Farming Check. It measures your farming and tells what costs the most and which option helps, the worst first",
"It shows honey per hour, time in the field, FPS, bags, Precision, targets, stars, Flame Heat and deaths. Copy Farming Check copies all of it",
"It only gives advice, it never changes an option",
"Reaches targets faster when the game runs at a few frames a second",
},
},
{
Version = "v1.3.0-plus.18",
Changes = {
"Options from Atlas that did nothing work now:",
"Instant Convert with Micro Converter: empties a full bag in the field, no way to the hive. Keep Micro-Converters is the limit",
"Instant Convert with Ticket Converters: uses the nearest machine when it is not much further than the hive. Keep Tickets is the limit",
"Prepare To Kill Mondo Chick: is on his field a bit before the full hour",
"Farm Winds: farms the field with the most winds of the Wind Shrine",
"Star Saw for the Snowbear. Commando Chick left the Stingers and Star Saw lists, there is no fight with him",
},
},
{
Version = "v1.3.0-plus.17",
Changes = {
"Hive Combos moved from Beesmas to the Hive tab, with their own page",
"Combo Suggestions: the best for the color of your hive first, from the real bonuses of each combo and your own stats",
"Combo Maker: pick a combo, see on a picture of your hive which bees move where, and build it",
"Worth Discovering: red combos that guides recommend, with their bees and what you still miss",
"Auto Build Combos skips combos that do nothing for your hive (can be turned off)",
"Home shows the best combo to build instead of the closest one",
},
},
{
Version = "v1.3.0-plus.16",
Changes = {
"New: Stick Bug Challenge (Combat tab). Joins it whoever started it, follows Stick Bug through the fields and stays out of his reach",
"Starts the free entry every 36 hours if it can get up his mushroom. It never pays tickets",
"Breaks Defense Totems when enough time is left for the way, collects what he drops and tells level and score at the end",
"Auto Stick Bug Amulet, and the time of the free entry on Combat and in Next Up",
"Stingers and Star Saw work for Stick Bug now, the choice in their lists did nothing before",
},
},
{
Version = "v1.3.0-plus.15",
Changes = {
"New: Boost Mode with Easy (Red Extract), Medium (Purple Potion) and Max (Super Smoothie). Start it on Home",
"It empties the bag, uses the field booster, waits for Precision x10, then Glitter, dice and the drink in the best order",
"Mobs, planters, toys and quests wait while it runs. Stop Boost ends it at once, and it reports honey and items at the end",
"Before the start it shows what it can use at most. Toys > Boost Mode has a limit to keep for every item",
"Glitter in Allowed Boosters works now, it did nothing before",
"Long questions stay on the screen long enough to read them",
},
},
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
end a.bO=function()local ab=a.cache.bO if not ab then ab={c=aa()}a.cache.bO=ab end return ab.c end end do local function aa()a.g()
local ac = a.bN()
local ad = a.bO()
local function ae(af, ag, ah)
local ai = Instance.new"TextLabel"
ai.AutomaticSize = Enum.AutomaticSize.Y
ai.BackgroundTransparency = 1
ai.Font = if ah then Enum.Font.GothamBold else Enum.Font.GothamMedium
ai.TextColor3 = Color3.new(1, 1, 1)
ai.TextSize = if ah then 14 else 13
ai.TextXAlignment = Enum.TextXAlignment.Left
ai.TextWrapped = true
ai.Text = ag
ai.Size = UDim2.new(1, 0, 0, if ah then 22 else 17)
ai.Parent = af
end
local af
return function(ag)
if af then
af:Destroy()
af = nil
return
end
local ah = ac(ag.Screen, ag.Main, "Changelogs")
af = ah.Instance
local ai = ah.Box
ai.TextBox:Destroy()
for aj, ak in ad do
ae(ai, ak.Version, true)
for b, c in ak.Changes do
ae(ai, `• {c}`, false)
end
end
end
end a.bP=function()local ab=a.cache.bP if not ab then ab={c=aa()}a.cache.bP=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
return function(ad, ae, af)
local ag = 0
return function(ah)
if (af == "Enable" and ah == false) or (af == "Disable" and ah == true) then
ag = 0
return true
end
local ai = if type(ae) == "function" then ae() else ae
local aj = os.clock()
if aj < ag then
ag = 0
return true
end
local ak = math.max(4, #ai / 14)
ag = aj + ak
local b = ac.Notify
b(ad, ai, { Type = "warning", Duration = ak })
return false
end
end
end a.bQ=function()local ab=a.cache.bQ if not ab then ab={c=aa()}a.cache.bQ=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.b()
.TweenService
local ae = a.bo()
local af= setmetatable({}, { __mode = "k" })
local function ag(ah, ai, aj)
local ak = ah.Parent
local b = if ak then af[ak] else nil
if b then
b(ah, ai, aj)
else
ah.Visible = ai
end
end
local function ah(ai, aj, ak)
if not aj then
return
end
local b = aj.Id
local c = if aj.Value ~= nil then aj.Value else true
local function d(e, f)
if ak then
ak(e)
else
ag(ai, e, f)
end
end
local e = aj.Also
local f= if type(e) == "string" then { e } else e or {}
local function g()
local h = if type(b) == "boolean" then b else ac.Values[b]
if h ~= c then
return false
end
for i, j in f do
if ac.Values[j] ~= true then
return false
end
end
return true
end
d(g(), false)
local h= table.clone(f)
table.insert(h, b)
for i, j in h do
if type(j) == "string" then
ai.Destroying:Once(ac.Subscribe(j, function()
d(g(), true)
end))
end
end
end
local function ai(aj, ak)
local b= {}
local function c(d)
local e = d.Animation
d.Animation = nil
if e then
e.Tween:Cancel()
e.Tween:Destroy()
end
end
local function d(e)
local f = b[e]
if not f then
return
end
b[e] = nil
c(f)
e.ClipsDescendants = f.Clipped
e.Size = f.Size
e.Visible = f.Visible
end
af[aj] = function(e, f, g)
local h = b[e]
if not g then
if h then
h.Visible = f
d(e)
elseif e.Visible ~= f then
e.Visible = f
else
return
end
elseif h then
if h.Visible == f then
return
end
h.Visible = f
elseif e.Visible ~= f then
b[e] = {
Visible = f,
Size = e.Size,
Clipped = e.ClipsDescendants,
}
else
return
end
ak()
end
local function e(f)
local g = b[f]
return if g
then if g.Visible then g.Size.Y.Offset else nil
else if f.Visible then f.Size.Y.Offset else nil
end
local function f(g)
for h, i in b do
if not g or h.Parent ~= aj then
d(h)
continue
end
local j = i.Visible
local k = i.Animation
local l = if k then k.Visible else h.Visible
if l == j then
if not k then
d(h)
end
continue
end
c(i)
local m = UDim2.new(i.Size.X.Scale, i.Size.X.Offset, 0, 0)
h.ClipsDescendants = true
if not h.Visible then
h.Size = m
h.Visible = true
end
local n = ad:Create(h, ae.LayoutTween, {
Size = if j then i.Size else m,
})
n.Completed:Once(function()
local o = i.Animation
if o and o.Tween == n and i.Visible == j then
i.Animation = nil
n:Destroy()
d(h)
end
end)
i.Animation = { Tween = n, Visible = j }
n:Play()
end
end
aj.ChildAdded:Connect(ak)
aj.ChildRemoved:Connect(function(g)
if g:IsA"GuiObject"then
d(g)
end
ak()
end)
aj.Destroying:Once(function()
af[aj] = nil
f(false)
end)
return {
GetTargetHeight = e,
ApplyPending = f,
FinishTransition = d,
}
end
return {
Bind = ah,
Track = ai,
SetVisible = ag,
}
end a.bR=function()local ab=a.cache.bR if not ab then ab={c=aa()}a.cache.bR=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.m()
.Cache
local ae = a.b()
.TweenService
local af = a.k()
local ag = af.State
local ah = a.bQ()
local ai = a.bR()
local aj = a.bo()
local ak = aj.AddCorner
local b = 3982592
local c
local function d()
if not c then
local e = Instance.new"Frame"		c = e
e.BackgroundTransparency = 1
e.Size = UDim2.new(1, -20, 0, 20)
local f = Instance.new"TextButton"
f.Text = ""
f.AutoButtonColor = false
f.BackgroundTransparency = 0.4
f.BorderSizePixel = 0
f.Font = Enum.Font.SourceSans
f.TextColor3 = Color3.new(1, 1, 1)
f.TextSize = 18
f.Size = UDim2.fromOffset(20, 20)
ak(f, 4)
f.Parent = e
local g = Instance.new"TextLabel"
g.BackgroundTransparency = 1
g.Font = Enum.Font.GothamMedium
g.TextColor3 = Color3.fromRGB(200, 200, 200)
g.TextSize = 13
g.TextXAlignment = Enum.TextXAlignment.Left
g.Position = UDim2.fromOffset(25, 0)
g.Size = UDim2.fromOffset(0, 20)
g.Parent = f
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
j
)
local k = d()
local l = h == true
local m = if j then j.Confirm else nil
local n = if j then j.ConfirmOn else nil
local o = if m then ah(f, m, n) else nil
local p = k.TextButton
aj.BindMainColor(p)
local q = p.TextLabel
q.Text = f
local r = if j then j.Indent else nil
local s = if j then j.Tooltip else nil
local t = if j then j.Settings else nil
if r then
local u = Instance.new"ImageLabel"
u.BackgroundTransparency = 1
u.Image = aj.IndentIcon
u.Position = UDim2.fromOffset(5, 4)
u.Size = UDim2.fromOffset(12, 12)
u.Parent = k
p.Position = UDim2.fromOffset(22, 0)
end
if s then
local u = Instance.new"ImageButton"
u.AutoButtonColor = false
u.BackgroundTransparency = 1
u.Image = "rbxassetid://10723415903"
u.ImageTransparency = 0.5
u.Position = UDim2.new(1, if t then -39 else -15, 0, 2.5)
u.Size = UDim2.fromOffset(15, 15)
u.Parent = k
u.Activated:Connect(function()
local v = ac.Notify
v(f, s)
end)
end
if t then
local u = if r then 47 else 25
local v = if s then 43 else 24
q.Position = UDim2.fromOffset(u, 0)
q.Size = UDim2.new(1, -u - v, 0, 20)
q.Parent = k
local w = Instance.new"TextButton"
w.AutoButtonColor = false
w.BackgroundColor3 = aj.ObjectColor
w.BackgroundTransparency = 0.35
w.BorderSizePixel = 0
w.Text = ""
w.Position = UDim2.new(1, -13, 0, 0)
w.Size = UDim2.fromOffset(20, 20)
ak(w, 4)
w.Parent = k
local x = Instance.new"ImageLabel"
x.BackgroundTransparency = 1
x.Image = aj.SettingsIcon
x.ImageColor3 = Color3.fromRGB(200, 200, 200)
x.Position = UDim2.fromOffset(3, 3)
x.Size = UDim2.fromOffset(14, 14)
x.Parent = w
w.Activated:Connect(function()
af.RunAction(t)
end)
w.MouseEnter:Connect(function()
ae:Create(w, aj.Tween16, {
BackgroundColor3 = aj.ObjectLightColor,
BackgroundTransparency = 0,
}):Play()
end)
w.MouseLeave:Connect(function()
ae:Create(w, aj.Tween16, {
BackgroundColor3 = aj.ObjectColor,
BackgroundTransparency = 0.35,
}):Play()
end)
end
local function u() p.Text = if l then utf8.char(10003) else "" end
u()
local function v()
if not j then
return true
end
local w
if j.Cannon and not ag.cannon then
w = "You must enable the red cannon"
elseif j.Bee then
elseif j.Group then
local x
for y, A in ad().Groups do
if A == b then
x = true
break
end
end
if not x then
w = "You must join the bss group"
end
end
if w then
local x = ac.Notify
x(f, w, { Type = "warning" })
return false
end
return true
end
local function w(x, y)
if l == x or x and y and not v() then
return
end
l = x
u()
if y and i then
i(g, l)
end
end
p.Activated:Connect(function()
local x = not l
if not o or o(x) then
w(x, true)
end
end)
af.BindUpdate(k, g, function(x)
if type(x) == "boolean" then
w(x)
end
end)
ai.Bind(k, j and j.ShowIf)
k.Parent = e
return k
end
end a.bS=function()local ab=a.cache.bS if not ab then ab={c=aa()}a.cache.bS=ab end return ab.c end end do local function aa()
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
end a.bT=function()local ab=a.cache.bT if not ab then ab={c=aa()}a.cache.bT=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.bN()
local ae = a.bS()
local af = a.bT()
local ag
return function(ah)
if ag then
ag:Destroy()
ag = nil
return
end
local ai = ac.State.duped_tokens_wl
local aj = ad(ah.Screen, ah.Main, "Allowed Duped Tokens")
ag = aj.Instance
local ak = aj.Box
local b = ak.TextBox
local c= {}
local d= {}
for e, f in af do
local g = f.Name
local h = `duped_tokens_wl_{g}`
local i = type(ai) == "table" and ai[g] == true
local j = ae(ak, g, h, i, function(j, k)
local l = table.clone(ac.State.duped_tokens_wl)
l[g] = if k then true else nil
ac.Set("duped_tokens_wl", l)
end)
d[g] = ac.GetUpdateEvent(h)
c[j] = string.lower(g)
end
b:GetPropertyChangedSignal"Text":Connect(function()
local e = string.lower(b.Text)
for f, g in c do
f.Visible = string.find(g, e, 1, true) ~= nil
end
end)
local e = ac.Subscribe("duped_tokens_wl", function(e)
if type(e) == "table" then
for f, g in d do
g(e[f] == true)
end
end
end)
aj.Instance.Destroying:Once(function()
ag = nil
e()
end)
end
end a.bU=function()local ab=a.cache.bU if not ab then ab={c=aa()}a.cache.bU=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
local ae = ad.TweenService
local af = a.bR()
local ag = a.bo()
local ah = ag.AddCorner
local ai = ag.AddPadding
local aj = ag.AddListLayout
local ak
local function b()
if not ak then
local c = Instance.new"Frame"
ak = c
c.BackgroundColor3 = ag.TabsBackColor
c.BackgroundTransparency = 1
c.BorderSizePixel = 0
c.ClipsDescendants = true
c.Size = UDim2.new(1, 0, 0, 23)
ah(c, 4)
local d = Instance.new"TextButton"
d.Text = ""
d.AutoButtonColor = false
d.BackgroundColor3 = ag.FolderColor
d.BorderSizePixel = 0
d.ClipsDescendants = true
d.Size = UDim2.new(1, 0, 0, 23)
ah(d, 4)
d.Parent = c
local e = Instance.new"TextLabel"
e.BackgroundTransparency = 1
e.Font = Enum.Font.GothamBold
e.TextColor3 = Color3.fromRGB(200, 200, 200)
e.TextSize = 13
e.TextXAlignment = Enum.TextXAlignment.Left
e.Position = UDim2.fromOffset(9, 0)
e.Size = UDim2.new(1, -38, 1, 0)
e.Parent = d
local f = Instance.new"ImageLabel"
f.BackgroundTransparency = 1
f.Image = ag.Indicator
f.Rotation = 180
f.Position = UDim2.new(1, -25, 0, 1)
f.Size = UDim2.fromOffset(20, 20)
f.Parent = d
local g = Instance.new"Frame"
g.Name = "Box"
g.BackgroundTransparency = 1
g.ClipsDescendants = true
g.Position = UDim2.fromOffset(0, 21)
g.Size = UDim2.new(1, 0, 1, -21)
g.Visible = false
ah(g, 4)
aj(g, 4)
ai(g, { Top = 12, Left = 12 })
g.Parent = c
end
return (ak
):Clone()
end
return function(
c,
d,
e,
f,
g
)
local h = b()
local i = h.Box
local j = i.UIPadding
local k = i.UIListLayout
local l = h.TextButton
local m = l.UICorner
local n = l.ImageLabel
local o = if g then g.Right else nil
local p = if g then g.Enabled else nil
local q = if g then g.Enabled_D else nil
l.TextLabel.Text = d
h.Parent = if ac.Desktop and o then f else e
local r = false
local s= {}
setmetatable(s, { __mode = "k" })
local function t(u, v)
local w = ae:Create(h, ag.LayoutTween, {
Size = UDim2.new(1, 0, 0, u),
BackgroundTransparency = if v then 1 else 0,
})
if v then
w.Completed:Once(function(x)
if x == Enum.PlaybackState.Completed and not r then
i.Visible = false
m.BottomLeftRadius = UDim.new(0, 4)
m.BottomRightRadius = UDim.new(0, 4)
end
end)
end
w:Play()
end
local u
local v = af.Track(i, function()
u()
end)
local function w()
local x = 31+ j.PaddingTop.Offset + j.PaddingBottom.Offset
local y = 0
for A, B in i:GetChildren() do
if B:IsA"GuiObject"then
local C = v.GetTargetHeight(B)
if C ~= nil then
x += s[B] or C
y += 1
end
end
end
if y > 1 then
x += (y - 1) * k.Padding.Offset
end
return x
end
local x = false
u = function()
if x then return end
x = true
task.defer(function()
x = false
if r and h.Parent then
local y = w()
v.ApplyPending(true)
t(y)
else
v.ApplyPending(false)
end
end)
end
local function y(A, B)
v.FinishTransition(A)
s[A] = B
u()
end
local function A(B)
h.Parent = if ac.Desktop and o then f else e
end
local function B(C)
if r == C then return end
r = C
if C then
i.Visible = true
m.BottomLeftRadius = UDim.new(0, 0)
m.BottomRightRadius = UDim.new(0, 0)
end
t(if C then w() else 23, not C)
ae:Create(n, ag.Tween08, {
Rotation = if C then 90 else 180,
}):Play()
end
l.Activated:Connect(function()
B(not r)
end)
if p or q and ac.Desktop then
B(true)
end
local C = false
local D = false
local E
local function F(G)
E = G
end
local function G()
return C
end
local function H(I)
D = I
h.Visible = not C and not D
end
af.Bind(h, g and g.ShowIf, function(I)
local J = C == I
C = not I
h.Visible = not C and not D
if J and E then
E()
end
end)
local I= {
Instance = h,
Box = i,
IsHidden = G,
OnAvailabilityChanged = F,
SetFiltered = H,
SetLayout = A,
SetOpen = B,
SetChildHeight = y,
}
if c then
table.insert(c.Folders, I)
end
return I
end
end a.bV=function()local ab=a.cache.bV if not ab then ab={c=aa()}a.cache.bV=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.b()
.ReplicatedStorage.EggTypes
local ae = a.m()
local af = ae.MemoryMatchGameTypes
local ag = ae.StickerTypes
local ah = a.bR()
local ai = a.bo()
local aj = a.bN()
local ak = a.bV()
local b = a.bS()
local c = {
Basic = "Memory Match",
BadgeGuild = "Mega Memory Match",
Night = "Night Memory Match",
["35Zone"] = "Extreme Memory Match",
Winter = "Winter Memory Match",
}
local d = {
"Basic",
"BadgeGuild",
"Night",
"35Zone",
"Winter",
}
local e
return function(f)
if e then
e:Destroy()
e = nil
return
end
local g = aj(f.Screen, f.Main, "Memory Match Items Blacklist")
e = g.Instance
local h = g.Box
local i = h.TextBox
local j= {}
local k= {}
local l= {}
for m, n in af do
local o = c[m]
if not o then
continue
end
local p = ak(
nil,
o,
h,
nil,
if m == "Basic"
then {
Enabled = true,
}
else nil
)
local q = p.Box
p.Instance.BackgroundColor3 = ai.ModalTabsBackColor
p.Instance.LayoutOrder = table.find(d, m) or 10
local r = `memorymatch_bl_{m}`
local s = ac.Values[r]
for t, u in n.Pool do
local v = u.Name
local w = `memorymatch_bl_{m}_{v}`
local x = type(s) == "table" and s[v] == true
local y = b(q, v, w, x, function(y, A)
local B = ac.Values[r]
local _=type(B) == "table"
local C = table.clone(B)
C[v] = if A then true else nil
ac.Set(r, C)
end)
local A = u.Prize.Category
local B = if A == "Sticker" then ag[u.Prize.Type ] else nil
local C = if A == "Eggs" then ad:FindFirstChild(u.Prize.Type .. "Icon") else nil
local D = if B
then B.Image
elseif C and C:IsA"Decal"then C.Texture
else nil
if D then
local E = Instance.new"ImageLabel"
E.BackgroundTransparency = 1
E.Image = D
E.Position = UDim2.fromOffset(25, 0)
E.Size = UDim2.fromOffset(20, 20)
E.Parent = y
local F = y.TextButton.TextLabel
F.Position = UDim2.fromOffset(50, 0)
end
j[y] = string.lower(u.Prize.Type) .. string.lower(m)
k[v] = ac.GetUpdateEvent(w)
end
local t = ac.Subscribe(r, function(t)
if type(t) == "table" then
for u, v in k do
v(t[u] == true)
end
end
end)
table.insert(l, t)
end
i:GetPropertyChangedSignal"Text":Connect(function()
local m = string.lower(i.Text)
for n, o in j do
ah.SetVisible(n, string.find(o, m, 1, true) ~= nil, false)
end
end)
g.Instance.Destroying:Once(function()
e = nil
for m, n in l do
n()
end
end)
end
end a.bW=function()local ab=a.cache.bW if not ab then ab={c=aa()}a.cache.bW=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k()
.Values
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
local ah= {
{ Name = "Red Drive", DefaultInterval = 5, Drive = true },
{ Name = "Blue Drive", DefaultInterval = 5, Drive = true },
{ Name = "White Drive", DefaultInterval = 5, Drive = true },
{ Name = "Glitched Drive", DefaultInterval = 5, Drive = true },
}
for ai, aj in ag do
if aj.Name ~= "Snowflake" then
table.insert(ah, aj)
end
end
local function ai(aj)
return (string.gsub(aj, " ", ""))
end
local function aj(ak)
return "materials_" .. string.lower(ai(ak))
end
local function ak(b)
return "rbc_materials_" .. string.lower(ai(b))
end
local function b(c, d)
local e = {}
for f, g in c do
local h = d(g.Name)
e[f] = {
Name = g.Name,
EggType = ai(g.Name),
Seconds = if g.Seconds then 1 else 60,
DefaultInterval = g.DefaultInterval,
Drive = g.Drive == true,
Enabled = h,
Interval = h .. "_interval",
UseAfterInterval = h .. "_after_interval",
Keep = h .. "_keep",
StarSaw = h .. "_star_saw",
Pop = h .. "_pop",
Scorch = h .. "_scorch",
Gummy = h .. "_gummy",
}
end
return e
end
local c = b(ag, aj)
local d = b(ah, ak)
local e = 330
local f= {}
local function g(h, i, j, k, l)
local m = f[h]
return j > (if type(k) == "number" then k else 0)
and not (m and m.Round == i and l - m.At < e)
and af(h) == nil
end
local function h(i)
if i == "Cloud Vial" then
return af"Cloud Boost"~= nil or af"Cloud Boost+"~= nil
elseif i == "Snowflake" then
return af"Cool Breeze"~= nil
end
return af(i) ~= nil
end
local function i(
j,
k,
l,
m
)
local n = l or ae.Cache()
local o = n.PlayerActiveTimes
local p = if k then k.Round else nil
local q = p ~= nil and k ~= nil and k.RBC == true
local r = (ad.materials or q) and not (k and k.Skip)
local s = n.Abilities and n.Abilities["Star Saw"] ~= nil
local t = workspace:GetServerTimeNow()
local u, v, w
for x, y in if q then d else c do
local A = n.Eggs[y.EggType] or 0
local B = y.Name
if A <= 0 or p and B == "Snowflake" then
continue
end
local C = o[B]
local D = if C then t - C else math.huge
local E = false
if B == "Gumdrops" and D > 2.5 then
E = (k and k.Gumdrops) or af"Unlimited Gumdrops"~= nil
elseif B == "Stinger" and k then
E = (k.Stingers and D > 29) or (k.StarSaw and s and D > 10)
elseif B == "Enzymes" and k then
E = k.Enzymes and D > 600
elseif B == "Oil" and k then
E = k.Oil and D > 600
end
if y.Drive then
E = p ~= nil
and r
and ad[y.Enabled] == true
and g(B, p, A, ad[y.Keep], t)
if E and p then
f[B] = { Round = p, At = t }
end
elseif not E and r and ad[y.Enabled] then
local F = ad[y.Interval]
local G = if type(F) == "number" then F else y.DefaultInterval
local H = G * y.Seconds
E = if ad[y.UseAfterInterval] then D >= H else nil
local I = B == "Stinger" and s
and ad[y.StarSaw] == true
local J = ad[y.Pop] == true
local K = ad[y.Scorch] == true
local L = ad[y.Gummy] == true
if
not E
and D >= (if I then 10 else H)
and (I or J or K or L)
then
if u == nil then
u = af"Pop Star Aura"~= nil
v = af"Scorching Star Aura"~= nil
w = af"Gummy Star Aura"~= nil
end
if I then
E = u or v or w
elseif (J and u) or (K and v) or (L and w) then
E = not h(B)
end
end
end
if E then
local F = ac.Console
F.Log("Using material:", B)
ae.Event.PlayerActivesCommand{ Name = B }
o[B] = t
end
end
return true
end
return {
List = ag,
ListRBC = ah,
EggType = ai,
ConfigPrefix = aj,
ConfigPrefixRBC = ak,
Run = i,
}
end a.bX=function()local ab=a.cache.bX if not ab then ab={c=aa()}a.cache.bX=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = ac.GetSliderValue
local ae = a.bR()
local af = a.bo()
local ag = af.AddCorner
local ah = 56
local ai
local function aj()
if not ai then
local ak = Instance.new"Frame"
ai = ak
ak.BackgroundColor3 = af.ObjectColor
ak.BorderSizePixel = 0
ak.Size = UDim2.new(1, -15, 0, 20)
ag(ak, 4)
local b = Instance.new"Frame"
b.BackgroundColor3 = af.ObjectLightColor
b.BorderSizePixel = 0
b.Size = UDim2.fromOffset(0, 20)
ag(b, 4)
b.Parent = ak
local c = Instance.new"TextLabel"
c.Name = "Title"
c.BackgroundTransparency = 1
c.Font = Enum.Font.GothamBold
c.TextColor3 = Color3.fromRGB(200, 200, 200)
c.TextSize = 13
c.TextXAlignment = Enum.TextXAlignment.Left
c.Position = UDim2.new(0, 0, 0.5, -10)
c.Size = UDim2.fromOffset(0, 20)
c.Parent = ak
local d = c:Clone()
d.Name = "Value"
d.TextXAlignment = Enum.TextXAlignment.Right
d.Text = "0"
d.Position = UDim2.new(1, -50, 0.5, -10)
d.Size = UDim2.fromOffset(45, 20)
d.Parent = ak
local e = Instance.new"Frame"
e.Name = "Drag"
e.BackgroundTransparency = 1
e.Size = UDim2.fromScale(1, 1)
e.Parent = ak
local f = Instance.new"UIDragDetector"
f.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
f.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
f.Parent = e
local g = Instance.new"TextBox"
g.BackgroundColor3 = af.ObjectLightColor
g.BorderSizePixel = 0
g.ClearTextOnFocus = false
g.Font = c.Font
g.TextColor3 = c.TextColor3
g.TextSize = c.TextSize
g.Size = UDim2.fromOffset(ah - 4, 16)
g.Position = UDim2.new(1, -ah + 2, 0, 2)
ag(g, 4)
g.Parent = ak
end
return (ai
):Clone()
end
return function(
ak,
b,
c,
d,
e,
f,
g,
h
)
local i = aj()
local j = i.Frame
local k = i.Value
local l = i.Drag
local m = i.TextBox
local n = i.Title
n.Text = `   {b}`
local o = if h then h.Indent else nil
local p = if h then h.Scale else nil
local q = if h then h.Step else nil
local r
local s = 0
local function t()
if p then
j.Size = UDim2.new(s, l.Size.X.Offset * s, 0, 20)
else
j.Size = UDim2.fromOffset(s * l.AbsoluteSize.X, 20)
end
end
local function u(v, w)
local x = ad(v, d, e, q)
if x == r then return end
r = x
k.Text = tostring(x)
m.Text = k.Text
local y = if x == e then 1 else math.clamp((x - d) / (e - d), 0, 1)
s = y
t()
if w and g then
g(c, x)
end
end
local v = l.UIDragDetector
local w, x
v.DragStart:Connect(function()
w = l.AbsolutePosition.X
x = l.AbsoluteSize.X
end)
v.DragContinue:Connect(function(y)
if w and x and x > 0 then
local A = math.clamp((y.X - w) / x, 0, 1)
u(d + A * (e - d), true)
end
end)
m.FocusLost:Connect(function()
local y = tonumber(m.Text)
if y and math.abs(y) < math.huge then
u(y, true)
end
m.Text = k.Text
end)
if not p then
l:GetPropertyChangedSignal"AbsoluteSize":Connect(t)
end
u(f)
if not (h and h.NoTextBox) then
local function y(A)
local B = A == true
l.Size = UDim2.new(1, if B then -ah - 2 else 0, 1, 0)
k.Visible = not B
m.Visible = B
t()
end
y(ac.State.slider_text_boxes)
i.Destroying:Once(ac.Subscribe("slider_text_boxes", y))
end
ac.BindUpdate(i, c, function(y)
if type(y) == "number" then
u(y)
end
end)
local y= i
if o then
y = Instance.new"Frame"
y.BackgroundTransparency = 1
y.Size = i.Size
local A = Instance.new"ImageLabel"
A.BackgroundTransparency = 1
A.Image = af.IndentIcon
A.Position = UDim2.fromOffset(5, 4)
A.Size = UDim2.fromOffset(12, 12)
A.Parent = y
i.Position = UDim2.fromOffset(22, 0)
i.Size = UDim2.new(1, -22, 1, 0)
i.Parent = y
end
ae.Bind(y, h and h.ShowIf)
y.Parent = ak
return y
end
end a.bY=function()local ab=a.cache.bY if not ab then ab={c=aa()}a.cache.bY=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.bR()
local ae = a.bo()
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
end a.bZ=function()local ab=a.cache.bZ if not ab then ab={c=aa()}a.cache.bZ=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.bN()
local ae = a.bY()
local af = a.bS()
local ag = a.bZ()
local ah = a.bo()
local ai = ah.AddListLayout
local aj = 4
local ak = 20
local b = 12
local function c(d, e, f)
ac.Set(d, e, f)
end
local function d(e, f)
local g = Instance.new"ImageLabel"
g.BackgroundTransparency = 1
g.Image = f
g.Position = UDim2.fromOffset(25, 0)
g.Size = UDim2.fromOffset(ak, ak)
g.Parent = e
local h = e:FindFirstChild"TextButton"
local i = if h then h:FindFirstChild"TextLabel"else nil
if i and i:IsA"TextLabel"then
i.Position = UDim2.fromOffset(50, 0)
end
end
return function(
e,
f,
g
)
local h = if g then g.Notes else nil
local i = g ~= nil and g.Headers == true
local j = (if g then g.Icon else nil) or function(j)
return nil
end
local k
return function(l)
if k then
k:Destroy()
k = nil
return
end
local m = ad(l.Screen, l.Main, e)
local n = m.Instance
k = n
n.Destroying:Once(function()
if k == n then
k = nil
end
end)
local o = m.Box
local p = o.TextBox
local q= {}
local function r()
local s = string.lower(p.Text)
local t = true
for u, v in q do
local w = string.find(v.Name, s, 1, true) ~= nil
local x = w
if i then
for y, A in v.Rows do
local B = w or string.find(A.Name, s, 1, true) ~= nil
A.Instance.Visible = B
x = x or B
end
end
v.Frame.Visible = x
v.Divider.Visible = x and not t
t = t and not x
end
end
p:GetPropertyChangedSignal"Text":Connect(r)
for s, t in h or {} do
local u = ag(o, t)
u.Size = UDim2.new(1, -20, 0, 17)
end
local s = 0
for t, u in f do
if not u or u.Kind ~= "folder" then
continue
end
local v = u.Children
if not v or #v == 0 then
continue
end
local w = Instance.new"Frame"
w.BackgroundColor3 = ah.ObjectColor
w.BorderSizePixel = 0
w.Size = UDim2.new(1, -20, 0, 2)
w.Parent = o
local x = Instance.new"Frame"
x.AutomaticSize = Enum.AutomaticSize.Y
x.BackgroundTransparency = 1
x.Size = UDim2.new(1, -20, 0, 0)
ai(x, aj)
x.Parent = o
local y= {}
table.insert(q, { Name = string.lower(u.Title), Divider = w, Frame = x, Rows = y })
if i then
ag(x, u.Title)
end
for A, B in v do
local C
if B.Kind == "switch" then
local D = B.ID
C = af(x, B.Title, D, ac.Values[D] == true, c, B.Options)
elseif B.Kind == "slider" then
local D = B.ID
local E = ac.Values[D]
local F = if type(E) == "number" then E else B.Default or B.Min
C = ae(x, B.Title, D, B.Min, B.Max, F, c, B.Options)
end
if not C then
continue
end
C.Size = UDim2.new(1, 0, 0, ak)
table.insert(y, { Name = string.lower((B ).Title), Instance = C })
if A == 1 and B.Kind == "switch" then
local D = j(u.Title)
if D then
d(C, D)
end
end
s += 1
if s % b == 0 then
r()
task.wait()
if k ~= n then
return
end
end
end
end
r()
end
end
end a.b_=function()local ab=a.cache.b_ if not ab then ab={c=aa()}a.cache.b_=ab end return ab.c end end do local function aa()
return {
windy_degrade = true,
planters_rewards_caustic = true,
planters_rewards_caustic_p = true,
planters_rewards_enabled = true,
planters_rewards_open = true,
planters_rewards_print_timers = true,
planters_rewards_swirled = true,
planters_rewards_swirled_p = true,
bq_del = true,
bqs_del_open = true,
dashboard = true,
dashboard_copy = true,
dashboard_key = true,
} end a.b0=function()local ab=a.cache.b0 if not ab then ab={c=aa()}a.cache.b0=ab end return ab.c end end do local function aa()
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
end a.b1=function()local ab=a.cache.b1 if not ab then ab={c=aa()}a.cache.b1=ab end return ab.c end end do local function aa()a.g()
local ac = a.b0()
local ad = a.b1()
local ae = "show_unfinished"
local af = "show_all"
local function ag(ah, ai)
local aj = if ah then table.clone(ah) else {}
local ak= aj.ShowIf
if not ak then
aj.ShowIf = { Id = ai }
return aj
end
local b = ak.Also
local c= {}
if type(b) == "string" then
c = { b }
elseif b then
c = table.clone(b)
end
table.insert(c, ai)
aj.ShowIf = {
Id = ak.Id,
Value = ak.Value,
Also = if #c == 1 then c[1] else c,
}
return aj
end
local function ah(ai, aj)
if not aj then
return ai
elseif ac[aj] then
return ag(ai, ae)
end
return if ad.Is(aj) then ag(ai, af) else ai
end
local function ai(aj, ak)
return if ak and ac[ak] then `{aj} (soon)` else aj
end
local function aj(ak)
local b, c = false, false
for d, e in ak do
if e.Kind ~= "space" and e.Kind ~= "label" and e.Kind ~= "hivemap" and e.Kind ~= "graph" then
local f = e.ID
if f and ac[f] then
b = true
elseif f and ad.Is(f) then
c = true
else
return nil
end
end
end
return if c then af elseif b then ae else nil
end
local function ak(
b,
c,
d
)
return {
Kind = "tab",
Title = b,
Icon = c,
Children = d,
}
end
local function b(c, d)
return {
Kind = "navbar",
Title = c,
Children = d,
}
end
local function c(
d,
e,
f
)
local g = if e then aj(e) else nil
return {
Kind = "folder",
Title = d,
Children = e,
Options = if g then ag(f, g) else f,
}
end
local function d(e)
return {
Kind = "space",
Height = e,
}
end
local function e(f, g, h)
return {
Kind = "label",
Text = f,
ID = g,
Options = h,
}
end
local function f(g)
return { Kind = "hivemap", ID = g }
end
local function g(h)
return { Kind = "graph", ID = h }
end
local function h(i, j, k)
return {
Kind = "button",
Title = ai(i, j),
ID = j,
Options = ah(k, j),
}
end
local function i(j, k, l, m)
return {
Kind = "switch",
Title = ai(j, k),
ID = k,
Default = l,
Options = ah(m, k),
}
end
local function j(
k,
l,
m,
n,
o
)
return {
Kind = "dropdown",
Title = ai(k, l),
ID = l,
Values = m,
Default = n,
Options = ah(o, l),
}
end
local function k(
l,
m,
n,
o,
p,
q
)
return {
Kind = "slider",
Title = ai(l, m),
ID = m,
Min = n,
Max = o,
Default = p,
Options = ah(q, m),
}
end
local function l(
m,
n,
o,
p
)
return {
Kind = "textbox",
Title = ai(m, n),
ID = n,
Default = o,
Options = ah(p, n),
}
end
local function m(
n,
o,
p,
q
)
return {
Kind = "colorpicker",
Title = ai(n, o),
ID = o,
Default = p,
Options = ah(q, o),
}
end
return {
Tab = ak,
NavBar = b,
Folder = c,
Space = d,
Label = e,
HiveMap = f,
Graph = g,
Button = h,
Switch = i,
Dropdown = j,
Slider = k,
TextBox = l,
ColorPicker = m,
}
end a.b2=function()local ab=a.cache.b2 if not ab then ab={c=aa()}a.cache.b2=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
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
local b = if ai.Seconds then "secs" else "mins"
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
local c= {
ac.Switch(aj, ak, false),
ac.Slider(
`Interval ({b})`,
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
table.insert(c, ac.Switch("Auto Star Saw", ak .. "_star_saw", false, {
Tooltip = "Uses stingers when you have Star Saw and another SSA passive active.",
}))
else
for d, e in ad do
table.insert(c, ac.Switch("Use When " .. e.Name, `{ak}_{e.Suffix}`, false))
end
end
table.insert(ag, ac.Folder(aj, c))
end
return ag
end
end a.b3=function()local ab=a.cache.b3 if not ab then ab={c=aa()}a.cache.b3=ab end return ab.c end end do local function aa()
local ab = a.bX()
local ac = a.b3()
local ad = a.b2()
return ad.Tab("Materials", "", ac(ab.List, ab.ConfigPrefix))
end a.b4=function()local ab=a.cache.b4 if not ab then ab={c=aa()}a.cache.b4=ab end return ab.c end end do local function aa()
local ab = a.bX()
local ac = a.b3()
local ad = a.b2()
return ad.Tab("Materials (RBC)", "", ac(ab.ListRBC, ab.ConfigPrefixRBC))
end a.b5=function()local ab=a.cache.b5 if not ab then ab={c=aa()}a.cache.b5=ab end return ab.c end end do local function aa()
local ab = a.b()
.ReplicatedStorage.EggTypes
local ac = a.bX()
local ad = a.b_()
local function ae(af)	local ag = ab:FindFirstChild(ac.EggType(af) .. "Icon")
return if ag and ag:IsA"Decal"then ag.Texture else nil
end
return {
Farm = ad("Materials", a.b4().Children, { Icon = ae }),
RBC = ad("Materials (RBC)", a.b5().Children, {
Notes = { "Used in a round instead of the others.", "Snowflakes do nothing in a round." },
Icon = ae,
}),
}
end a.b6=function()local ab=a.cache.b6 if not ab then ab={c=aa()}a.cache.b6=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.b()
local ae = ad.TweenService
local af = a.bR()
local ag = a.bo()
local ah = ag.AddCorner
local ai = ag.AddPadding
local aj = ag.AddListLayout
local ak
local b
local c = `  {utf8.char(10003)}  `
local d = {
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
local e = {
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
local f = {
Blue = "rbxassetid://11782096305",
Red = "rbxassetid://11782094454",
White = "rbxassetid://11782092199",
Glitched = "rbxassetid://11782097887",
}
local function g()
if not ak then
local h = Instance.new"Frame"
ak = h
h.BackgroundTransparency = 1
h.ClipsDescendants = false
h.Size = UDim2.fromOffset(200, 20)
local i = Instance.new"TextButton"
i.Text = ""
i.AutoButtonColor = false
i.BackgroundColor3 = ag.ObjectColor
i.BorderSizePixel = 0
i.Font = Enum.Font.GothamBold
i.TextColor3 = Color3.fromRGB(200, 200, 200)
i.TextSize = 13
i.TextXAlignment = Enum.TextXAlignment.Left
i.Size = UDim2.new(1, 0, 0, 20)
ah(i, 4)
i.Parent = h
local j = Instance.new"ImageLabel"
j.BackgroundTransparency = 1
j.Image = ag.Indicator
j.Rotation = 180
j.Position = UDim2.new(1, -20, 0, 3)
j.Size = UDim2.fromOffset(15, 15)
j.Parent = i
local k = Instance.new"Frame"
k.AnchorPoint = Vector2.new(1, 0.5)
k.AutomaticSize = Enum.AutomaticSize.X
k.BackgroundColor3 = ag.ObjectLightColor
k.BorderSizePixel = 0
k.Position = UDim2.new(1, -25, 0.5, 0)
k.Size = UDim2.fromOffset(0, 14)
k.Visible = false
ah(k, 4)
ai(k, { Left = 5, Right = 5 })
k.Parent = i
local l = Instance.new"TextLabel"
l.AutomaticSize = Enum.AutomaticSize.X
l.BackgroundTransparency = 1
l.Font = Enum.Font.GothamBold
l.TextColor3 = Color3.fromRGB(200, 200, 200)
l.TextSize = 11
l.Text = "0/0"
l.Size = UDim2.new(1, 0, 1, 0)
l.Parent = k
local m = Instance.new"Frame"
m.BackgroundColor3 = ag.ObjectColor
m.BorderSizePixel = 0
m.Position = UDim2.fromOffset(0, 24)
m.Size = UDim2.new(1, 0, 1, -20)
ah(m, 4)
m.Parent = h
local n = Instance.new"TextBox"
n.BackgroundColor3 = ag.ObjectLightColor
n.BorderSizePixel = 0
n.Font = Enum.Font.GothamMedium
n.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
n.PlaceholderText = "Search..."
n.TextColor3 = Color3.fromRGB(200, 200, 200)
n.TextSize = 13
n.TextXAlignment = Enum.TextXAlignment.Left
n.Text = ""
n.Position = UDim2.fromOffset(4, 4)
n.Size = UDim2.new(1, -8, 0, 20)
n.Visible = false
ah(n, 4)
ai(n, { Left = 7 })
n.Parent = m
local o = Instance.new"ScrollingFrame"
o.BackgroundTransparency = 1
o.BorderSizePixel = 0
o.CanvasSize = UDim2.new()
o.ScrollBarThickness = 6
o.ScrollingDirection = Enum.ScrollingDirection.Y
o.ScrollingEnabled = false
o.Size = UDim2.fromScale(1, 1)
o.Visible = false
ah(o, 4)
aj(o, 0)
o.Parent = m
end
return (ak
):Clone()
end
local function h()
if b then
return b:Clone()
end
local i = Instance.new"TextButton"
i.Text = ""
i.AutoButtonColor = false
i.BackgroundTransparency = 1
i.BorderSizePixel = 0
i.Font = Enum.Font.GothamBold
i.TextColor3 = Color3.fromRGB(200, 200, 200)
i.TextSize = 14
i.TextXAlignment = Enum.TextXAlignment.Left
i.Size = UDim2.new(1, 0, 0, 20)
ah(i, 4)
b = i
return i:Clone()
end
local function i(j, k)
local l= {}
local m = {}
if type(j) == "table" then
local n = #j > 0
for o, p in j do
local q = if n then p else o
if type(q) == "string" and not l[q] then
l[q] = true
table.insert(m, q)
end
end
if not n then
table.sort(m)
end
end
if k and not l[k] then
table.insert(m, 1, k)
end
return m
end
return function(
j,
k,
l,
m,
n,
o,
p,
q
)
local r= p or {}
local s = i(m, r.Start)
if #s == (r.Start and 1 or 0) and r.Values then
s = i(r.Values(), r.Start)
end
local t = r.Indent == true
local u = r.Multiple == true or r.Blacklist == true
local v = r.Blacklist == true
local w = r.Clear == true
local x = g()
af.Bind(x, r.ShowIf)
local y = x.TextButton
local A = y.ImageLabel
local B = y.Frame
local C = B.TextLabel
local D = x.Frame
local E = D.ScrollingFrame
local F = D.TextBox
if r.Full then
x.Size = UDim2.new(1, -20, 0, 20)
elseif r.Width then
x.Size = UDim2.fromOffset(r.Width, 20)
end
if t then
local G = Instance.new"ImageLabel"
G.BackgroundTransparency = 1
G.Image = ag.IndentIcon
G.Position = UDim2.fromOffset(5, 4)
G.Size = UDim2.fromOffset(12, 12)
G.Parent = x
D.Position = UDim2.fromOffset(22, 24)
y.Position = UDim2.fromOffset(22, 0)
end
local G = false
local H = ""
local I = if w then nil else n
local J= {}
local K= {}
local function L(M)
if u then
local N = type(I) == "table" and I[M] == true
return if v then not N else N
end
return I == M
end
local function M()
if u then
local N = 0
for O, P in s do
if L(P) then
N += 1
end
end
B.Visible = true
C.Text = `{N}/{#s}`
y.Text = `   {k}`
else
local N = if type(I) == "string" then I else nil
y.Text = if N then `   {k}: {N}` else `   {k}`
end
for N, O in J do
local P = O.Name
local Q = L(P)
local R = O:FindFirstChildOfClass"ImageLabel"
local S = if Q then c else "      "
local T = if R and Q then "     " else ""
O.Text = S .. T .. P
if R then
R.Position = UDim2.new(0, if Q then 20 else 5, 0.5, -7.5)
end
end
end
local N = 0
local function O()
N = 0
for P, Q in J do
local R = H == "" or string.find(K[P], H, 1, true) ~= nil
Q.Visible = R
if R then
N += 1
end
end
end
local function P(Q, R)
local S = math.max(0, Q - R)
E.CanvasSize = UDim2.fromOffset(0, Q)
E.ScrollingEnabled = S > 0
E.CanvasPosition = Vector2.new(0, math.clamp(E.CanvasPosition.Y, 0, S))
end
local function Q(R)
if G == R then return end
G = R
if not R then
H = ""
F.Text = ""
if F:IsFocused() then
F:ReleaseFocus()
end
end
ae:Create(A, ag.Tween08, {
Rotation = if R then 90 else 180,
}):Play()
local S = #s > 8
local T = if R then N * 20 else 0
local U = math.min(T, 160)
E.Size = UDim2.new(1, 0, 0, U)
P(T, U)
E.Position = UDim2.fromOffset(0, if S then 28 else 0)
F.Visible = R and S
E.Visible = R
local V = (if S then 28 else 0) + U
D.Size = UDim2.new(1, 0, 0, if R then V else 0)
local W = if R then 24 + V else 20
if q then q(W) end
local X = ae:Create(x, ag.LayoutTween, {
Size = UDim2.new(x.Size.X.Scale, x.Size.X.Offset, 0, W),
})
X:Play()
end
local function R(S, T)
if I ~= S then
I = S
M()
end
if T and o then
o(l, S)
end
end
local function S(T)
local U = L(T)
if u then
local V = if type(I) == "table" then table.clone(I) else {}
V[T] = if v == U then true else nil
R(V, true)
else
Q(false)
if w then
if o then
o(l, T)
end
elseif not U then
R(T, true)
end
end
end
if r.Values or #s > 8 then
F:GetPropertyChangedSignal"Text":Connect(function()
if G then
H = string.lower(F.Text)
O()
P(N * 20, E.Size.Y.Offset)
end
end)
F.FocusLost:Connect(function(T)
if T and G and not u then
for U, V in J do
if V.Visible then
S(s[U])
break
end
end
end
end)
end
M()
local T = true
y.Activated:Connect(function()
if G then
Q(false)
return
end
if r.Values then
local U = r.Values()
local V = i(U, r.Start)
local W = #V ~= #s
if not W then
for X, Y in V do
if s[X] ~= Y then
W = true
break
end
end
end
if W then
s = V
T = true
end
end
if T then
local U = #s > 8
local V= {}
for W, X in J do
V[X.Name] = X
end
table.clear(J)
table.clear(K)
for W, X in s do
if U then
K[W] = string.lower(X)
end
local Y = V[X]
if Y then
Y.LayoutOrder = W
J[W] = Y
V[X] = nil
else
local Z = h()
J[W] = Z
Z.Name = X
ag.BindMainColor(Z)
Z.LayoutOrder = W
Z.Parent = E
if r.Field or r.Planter or r.Drives then
local _ = if r.Field then d[X]
elseif r.Planter then e[X]
else f[X]
if _ then
local al = Instance.new"ImageLabel"
al.BackgroundTransparency = 1
al.Image = _
al.Position = UDim2.new(0, if L(X) then 20 else 5, 0.5, -7.5)
al.Size = UDim2.fromOffset(15, 15)
al.ZIndex = 2
al.Parent = Z
end
end
Z.MouseEnter:Connect(function() Z.BackgroundTransparency = 0 end)
Z.MouseLeave:Connect(function() Z.BackgroundTransparency = 1 end)
Z.Activated:Connect(function()
S(X)
end)
end
end
for al, W in V do W:Destroy() end
T = false
M()
end
if #s > 0 then
O()
Q(true)
end
end)
local al = ac.GetEvents(l)
al.Update = function(U)
if not w then
R(U)
end
end
al.DropdownClose = function()
Q(false)
end
x.Parent = j
return x
end
end a.b7=function()local ab=a.cache.b7 if not ab then ab={c=aa()}a.cache.b7=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.m()
.StickerTypes
local ae = a.bo()
local af = a.bN()
local ag = a.b7()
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
local A = x.AbsolutePosition + y
r.Position = UDim2.fromOffset(
A.X + x.AbsoluteSize.X / 2 - r.Size.X.Offset / 2,
A.Y - r.Size.Y.Offset - al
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
for A, B in u do
local C = x[B.Name] == true
local D = string.find(B.SearchName, y, 1, true) ~= nil
local E = D
and (v == "All" or v == "Enabled" and C or v == "Disabled" and not C)
B.Check.Visible = C
B.Button.Visible = E
end
end
d += 1
local x = `sticker_modal_filter_{d}`
ag(m, "Filter", x, { "All", "Enabled", "Disabled" }, v, function(y, A)
if type(A) == "string" then
v = A
m.CanvasPosition = Vector2.zero
w()
end
end, { Width = 150 })
for y, A in ad do
if
A.CosmeticType ~= "Sticker"
or A.Test
or A.System
or A.HiddenFromIndex
or string.find(y, "Star Sign", 1, true)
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
C.Size = b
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
Name = y,
SearchName = string.lower(y),
Buff = A.StackBuffDesc,
}
u[y] = E
B.Parent = p
B.MouseEnter:Connect(function()
t(E)
end)
B.MouseLeave:Connect(function()
s(E)
end)
B.Activated:Connect(function()
local F = ac.Values[j]
local _=type(F) == "table"
local G = table.clone(F)
G[y] = not G[y] or nil
ac.Set(j, G)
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
end a.b8=function()local ab=a.cache.b8 if not ab then ab={c=aa()}a.cache.b8=ab end return ab.c end end do local function aa()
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
end a.b9=function()local ab=a.cache.b9 if not ab then ab={c=aa()}a.cache.b9=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
local ad = a.b9()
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
end a.ca=function()local ab=a.cache.ca if not ab then ab={c=aa()}a.cache.ca=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.ca().Children
local ae = a.bN()
local af = a.bY()
local ag = a.bS()
local ah = a.bZ()
local ai = a.bR()
local aj = a.bo()
local ak = aj.AddListLayout
local al = 4
local b
local function c(d, e, f)
ac.Set(d, e, f)
end
return function(d)
if b then
b:Destroy()
b = nil
return
end
local e = ae(d.Screen, d.Main, "Smiley Conditions")
b = e.Instance
local f = e.Box
f.TextBox:Destroy()
for g, h in ad do
local i = h.Children
if not i or #i == 0 then
continue
end
local j = Instance.new"Frame"
j.AutomaticSize = Enum.AutomaticSize.Y
j.BackgroundTransparency = 1
j.Size = UDim2.new(1, -20, 0, 0)
ak(j, al)
j.Parent = f
if g == 1 then
local k = ah(j, "Will always collect if smiley expires in less than 6 seconds")
k.AutomaticSize = Enum.AutomaticSize.Y
k.TextWrapped = true
end
for k, l in i do
local m = l.Kind
if m == "switch" or m == "slider" then
local n = l.ID
local o = ac.Values[n]
local p
if m == "switch" then
p = ag(j, l.Title, n, o == true, c, l.Options)
elseif m == "slider" then
local q = if type(o) == "number" then o else l.Default or l.Min
p = af(j, l.Title, n, l.Min, l.Max, q, c, l.Options)
end
p.Size = UDim2.new(1, 0, 0, 20)
end
end
local k
local l = false
local function m()
if l then
return
end
l = true
task.defer(function()
l = false
if j.Parent then
k(true)
end
end)
end
k = ai.Track(j, m).ApplyPending
end
e.Instance.Destroying:Once(function()
b = nil
end)
end
end a.cb=function()local ab=a.cache.cb if not ab then ab={c=aa()}a.cache.cb=ab end return ab.c end end do local function aa()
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
end a.cc=function()local ab=a.cache.cc if not ab then ab={c=aa()}a.cache.cc=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
local ad = a.cc()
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
end a.cd=function()local ab=a.cache.cd if not ab then ab={c=aa()}a.cache.cd=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.cd().Children
local ae = a.bN()
local af = a.bY()
local ag = a.bS()
local ah = a.bZ()
local ai = a.bR()
local aj = a.bo()
local ak = aj.AddListLayout
local al = 4
local b
local function c(d, e, f)
ac.Set(d, e, f)
end
return function(d)
if b then
b:Destroy()
b = nil
return
end
local e = ae(d.Screen, d.Main, "Bloom Priorities")
b = e.Instance
local f = e.Box
f.TextBox:Destroy()
for g, h in ad do
local i = h.Children
if not i or #i == 0 then
continue
end
local j = Instance.new"Frame"
j.AutomaticSize = Enum.AutomaticSize.Y
j.BackgroundTransparency = 1
j.Size = UDim2.new(1, -20, 0, 0)
ak(j, al)
j.Parent = f
if g == 1 then
ah(j, "Higher priority is farmed first.")
end
for k, l in i do
local m = l.Kind
if m == "switch" or m == "slider" then
local n = l.ID
local o = ac.Values[n]
local p
if m == "switch" then
p = ag(j, l.Title, n, o == true, c, l.Options)
elseif m == "slider" then
local q = if type(o) == "number" then o else l.Default or l.Min
p = af(j, l.Title, n, l.Min, l.Max, q, c, l.Options)
end
p.Size = UDim2.new(1, 0, 0, 20)
end
end
local k
local l = false
local function m()
if l then
return
end
l = true
task.defer(function()
l = false
if j.Parent then
k(true)
end
end)
end
k = ai.Track(j, m).ApplyPending
end
e.Instance.Destroying:Once(function()
b = nil
end)
end
end a.ce=function()local ab=a.cache.ce if not ab then ab={c=aa()}a.cache.ce=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
local ad = a.cc()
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
end a.cf=function()local ab=a.cache.cf if not ab then ab={c=aa()}a.cache.cf=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.cf().Children
local ae = a.bN()
local af = a.bY()
local ag = a.bS()
local ah = a.bZ()
local ai = a.bR()
local aj = a.bo()
local ak = aj.AddListLayout
local al = 4
local b
local function c(d, e, f)
ac.Set(d, e, f)
end
return function(d)
if b then
b:Destroy()
b = nil
return
end
local e = ae(d.Screen, d.Main, "Petal Priorities")
b = e.Instance
local f = e.Box
f.TextBox:Destroy()
for g, h in ad do
local i = h.Children
if not i or #i == 0 then
continue
end
local j = Instance.new"Frame"
j.AutomaticSize = Enum.AutomaticSize.Y
j.BackgroundTransparency = 1
j.Size = UDim2.new(1, -20, 0, 0)
ak(j, al)
j.Parent = f
if g == 1 then
ah(j, "Higher priority is farmed first.")
end
for k, l in i do
local m = l.Kind
if m == "switch" or m == "slider" then
local n = l.ID
local o = ac.Values[n]
local p
if m == "switch" then
p = ag(j, l.Title, n, o == true, c, l.Options)
elseif m == "slider" then
local q = if type(o) == "number" then o else l.Default or l.Min
p = af(j, l.Title, n, l.Min, l.Max, q, c, l.Options)
end
p.Size = UDim2.new(1, 0, 0, 20)
end
end
local k
local l = false
local function m()
if l then
return
end
l = true
task.defer(function()
l = false
if j.Parent then
k(true)
end
end)
end
k = ai.Track(j, m).ApplyPending
end
e.Instance.Destroying:Once(function()
b = nil
end)
end
end a.cg=function()local ab=a.cache.cg if not ab then ab={c=aa()}a.cache.cg=ab end return ab.c end end do local function aa()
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
end a.ch=function()local ab=a.cache.ch if not ab then ab={c=aa()}a.cache.ch=ab end return ab.c end end do local function aa()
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
end a.ci=function()local ab=a.cache.ci if not ab then ab={c=aa()}a.cache.ci=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
local ad = a.ch()
local ae = a.ci().Key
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
end a.cj=function()local ab=a.cache.cj if not ab then ab={c=aa()}a.cache.cj=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.cj().Children
local ae = a.bN()
local af = a.bY()
local ag = a.bS()
local ah = a.bZ()
local ai = a.bR()
local aj = a.bo()
local ak = aj.AddListLayout
local al = 4
local b
local function c(d, e, f)
ac.Set(d, e, f)
end
return function(d)
if b then
b:Destroy()
b = nil
return
end
local e = ae(d.Screen, d.Main, "Lob Priorities")
local f = e.Instance
b = f
f.Destroying:Once(function()
if b == f then
b = nil
end
end)
local g = e.Box
g.TextBox:Destroy()
for h, i in ad do
if h % 8 == 0 then
task.wait()
if b ~= f then
return
end
end
local j = i.Children
if not j or #j == 0 then
continue
end
local k = Instance.new"Frame"
k.AutomaticSize = Enum.AutomaticSize.Y
k.BackgroundTransparency = 1
k.Size = UDim2.new(1, -20, 0, 0)
ak(k, al)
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
q = ag(k, m.Title, o, p == true, c, m.Options)
elseif n == "slider" then
local r = if type(p) == "number" then p else m.Default or m.Min
q = af(k, m.Title, o, m.Min, m.Max, r, c, m.Options)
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
end
end a.ck=function()local ab=a.cache.ck if not ab then ab={c=aa()}a.cache.ck=ab end return ab.c end end do local function aa()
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
end a.cl=function()local ab=a.cache.cl if not ab then ab={c=aa()}a.cache.cl=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
local ad = a.cl()
local ae= {}
for af, ag in ad.Groups do
local ah= {}
for ai, aj in ag.Names do
table.insert(ah, ac.Slider(aj, ad.Id(aj), 0, 10, 5, { Scale = true }))
end
table.insert(ae, ac.Folder(ag.Rarity, ah))
end
return ac.Tab("Upgrade Priorities", "", ae)
end a.cm=function()local ab=a.cache.cm if not ab then ab={c=aa()}a.cache.cm=ab end return ab.c end end do local function aa()
local ab = a.b_()
local ac = a.cm().Children
return ab("Upgrade Priorities", ac, {
Notes = { "0 never, 5 automatic, 10 first.", "Needs Buy Custom Upgrades." },
Headers = true,
})
end a.cn=function()local ab=a.cache.cn if not ab then ab={c=aa()}a.cache.cn=ab end return ab.c end end do local function aa()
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
end a.co=function()local ab=a.cache.co if not ab then ab={c=aa()}a.cache.co=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
local ad = a.co()
local ae= {}
for af, ag in ad.Groups do
local ah= {}
for ai, aj in ag.Names do
table.insert(ah, ac.Slider(aj, ad.Id(aj), 0, 10, 5, { Scale = true }))
end
table.insert(ae, ac.Folder(ag.Rarity, ah))
end
return ac.Tab("Bee Priorities", "", ae)
end a.cp=function()local ab=a.cache.cp if not ab then ab={c=aa()}a.cache.cp=ab end return ab.c end end do local function aa()
local ab = a.b_()
local ac = a.cp().Children
return ab("Bee Priorities", ac, {
Notes = { "0 last, 5 automatic, 10 first.", "Automatic: your color, combos, level." },
Headers = true,
})
end a.cq=function()local ab=a.cache.cq if not ab then ab={c=aa()}a.cache.cq=ab end return ab.c end end do local function aa()
local ab = a.b2()
local ac = a.bT()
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
end a.cr=function()local ab=a.cache.cr if not ab then ab={c=aa()}a.cache.cr=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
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
end a.cs=function()local ab=a.cache.cs if not ab then ab={c=aa()}a.cache.cs=ab end return ab.c end end do local function aa()local ab = a.b2()
return ab.Tab("Stickers", "", {
ab.Folder("Stickers", {
ab.Dropdown("Stacker Stickers", "stacker_stickers", {}, nil, { Multiple = true }),
ab.Dropdown("Discard Stickers", "discard_stickers", {}, nil, { Multiple = true }),
}),
})end a.ct=function()local ab=a.cache.ct if not ab then ab={c=aa()}a.cache.ct=ab end return ab.c end end do local function aa()
return {
Changelogs = a.bP(),
DupedTokens = a.bU(),
MemoryMatch = a.bW(),
Materials = a.b6(),
Stickers = a.b8(),
Smiley = a.cb(),
Blooms = a.ce(),
Petals = a.cg(),
Lobs = a.ck(),
RBCUpgrades = a.cn(),
RBCBees = a.cq(),
Schemas = {
a.cr(),
a.cs(),
a.b4(),
a.ct(),
a.ca(),
a.cd(),
a.cf(),
a.cj(),
a.b5(),
a.cm(),
a.cp(),
},
}
end a.cu=function()local ab=a.cache.cu if not ab then ab={c=aa()}a.cache.cu=ab end return ab.c end end do local function aa()a.g()
local ac = a.bJ()
local ad = a.cu()
local ae = a.k()
local af = ae.State
local ag = ae.OnChange
return function(ah)
local function ai(aj)
ah.SetTitle(if type(aj) == "string" then aj else nil)
end
ag("window_title", ai)
ai(af.window_title)
local function aj(ak)
ah.SetBackground(if type(ak) == "string" then ak else nil)
end
ag("window_background", aj)
aj(af.window_background)
local function ak(al)
ah.SetMobileToggle(al == true)
end
ag("mobile_toggle", ak)
ak(af.mobile_toggle)
if af.mobile_toggle and af.start_minimized then
ah.Main.Visible = false
end
local function al(b)
ah.SetStatusOverlay(b == true)
end
ag("status_overlay", al)
al(af.status_overlay)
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
ad.Materials.Farm(ah)
end)
ag("rbc_materials_open", function()
ad.Materials.RBC(ah)
end)
ag("rbc_beepriority_open", function()
ad.RBCBees(ah)
end)
ag("rbc_upgrades_open", function()
ad.RBCUpgrades(ah)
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
end a.cv=function()local ab=a.cache.cv if not ab then ab={c=aa()}a.cache.cv=ab end return ab.c end end do local function aa()a.V()
a.W()
a.al()
a.am()
a.an()
a.au()
a.av()
a.bn()
a.by()
a.bI()
return a.cv()
end a.cw=function()local ab=a.cache.cw if not ab then ab={c=aa()}a.cache.cw=ab end return ab.c end end do local function aa()local ab = a.b2()
local ac = a.k()
local ad = Color3.fromRGB(46, 140, 80)
local ae = Color3.fromRGB(196, 98, 16)
return ab.Tab("Home", "rbxassetid://10723415903", {
ab.Folder("Farm", {
ab.Button("Start Farming", "quick_start", {
Big = true,
Color = ad,
ShowIf = { Id = "autofarm", Value = false },
}),
ab.Button("Stop Farming", "quick_stop", { Big = true, ShowIf = { Id = "autofarm" } }),
ab.Label("Now: nothing", "home_status"),
ab.Label("", "home_errands"),
ab.Slider("Stop After (hours, 0 = never)", "stop_after", 0, 24, 0),
}, { Enabled = true }),
ab.Folder("Boost", {
ab.Dropdown("Level", "boost_level", { "Easy", "Medium", "Max" }, "Easy", { Width = 200 }),
ab.Button("Start Boost", "boost_start", {
Big = true,
Color = ae,
Confirm = function()
return a.N()
.Question(ac.State.boost_level)
end,
}),
ab.Button("Stop Boost", "boost_stop"),
ab.Label("Reading your items...", "boost_line1"),
ab.Label("", "boost_line2"),
ab.Label("", "boost_line3"),
ab.Label("", "boost_line4"),
ab.Label"Settings and limits: Toys > Boost Mode",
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
ab.Folder("Honey Graph", {
ab.Graph"honey_graph",
ab.Label("The first bar comes after a minute", "honey_graph_line"),
ab.Label"The last 60 minutes. Orange: during a boost",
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
ab.Folder("Farming Check", {
ab.Label("Measures while you farm...", "check_line1"),
ab.Label("", "check_line2"),
ab.Label("", "check_line3"),
ab.Button("What Can Be Better", "check_read"),
ab.Button("Copy Farming Check", "check_copy"),
ab.Button("Measure Again", "check_reset"),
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
end a.cx=function()local ab=a.cache.cx if not ab then ab={c=aa()}a.cache.cx=ab end return ab.c end end do local function aa()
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
end a.cy=function()local ab=a.cache.cy if not ab then ab={c=aa()}a.cache.cy=ab end return ab.c end end do local function aa()local ab = a.b2()
local ac = a.n()
local ad = a.cy()
local ae = a.m()
.IsBeesmas
local af = a.b()
local ag = af.Players
local ah = af.LocalPlayer
local function ai()	local aj = {}
for ak, al in ag:GetPlayers() do
if al ~= ah then
table.insert(aj, al.Name)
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
ab.Folder("Stay In The Field", {
ab.Label"Toys, mobs, planters and quests in one trip",
ab.Slider("Stay For (minutes)", "errands_stay", 0, 60, 15),
ab.Slider("Then Quest Fields For (min)", "errands_quests", 1, 60, 5),
ab.Label"0 minutes: go as soon as something is ready",
ab.Label("", "errands_line"),
ab.Button("Start A Trip Now", "errands_go"),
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
ab.Slider("Keep Micro-Converters", "convert_micro_keep", 0, 15, 2, {
Indent = true,
ShowIf = { Id = "convert_instant" },
}),
ab.Switch("Micro-Converters Only In Boost Mode", "convert_micro_boost", false, {
Indent = true,
ShowIf = { Id = "convert_instant" },
Tooltip = "The rest of the time the hive converts. Toys > Boost Mode has the most per boost",
}),
ab.Slider("Keep Tickets For Other Things", "convert_ticket_keep", 0, 5000, 500, {
Indent = true,
ShowIf = { Id = "convert_instant" },
}),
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
end a.cz=function()local ab=a.cache.cz if not ab then ab={c=aa()}a.cache.cz=ab end return ab.c end end do local function aa()
local ab = 5
local ac = 10
local function ad(ae, af)
return ae * 100 + af
end
local function ae(af, ag)
return if af % 2 == 0 then ag * 2 + 1 else ag * 2
end
local function af(ag)
local ah= {}
for ai, aj in ag do
table.insert(ah, { X = aj.X, Height = ae(aj.X, aj.Y) })
end
table.sort(ah, function(ai, aj)
return if ai.X == aj.X then ai.Height < aj.Height else ai.X < aj.X
end)
local ai = {}
for aj, ak in ah do
ai[aj] = `{ak.X - ah[1].X}:{ak.Height - ah[1].Height}`
end
return table.concat(ai, " ")
end
local function ag(ah
)
local ai = ah.Slots
if not ai or #ai ~= #ah.Bees then
return nil
end
local aj= {}
for ak, al in ah.Bees do
local b, c = 1 + ai[ak][1], 10 + ai[ak][2]
local d = (if b % 2 == 0 then c - 1 else c) / 2
if d % 1 ~= 0 then
return nil
end
aj[ak] = { X = b, Y = d, Type = al, Gifted = ah.Gifted }
end
return { Name = ah.Name, Level = 1, Mutation = ah.Mutation, Slots = aj }
end
local function ah(ai, aj)
local ak = {}
if aj.Gifted then
table.insert(ak, "Gifted")
end
if ai.Mutation then
table.insert(ak, ai.Mutation)
end
table.insert(ak, `{aj.Type} Bee`)
return table.concat(ak, " ")
end
local function ai(aj, ak, al)
if not al or al.Type ~= ak.Type or ak.Gifted and not al.Gifted then
return false
end
local b = aj.Mutation
return not b or al.Mutations ~= nil and al.Mutations[b] == true
end
local function aj(
ak,
al,
b
)
local c = ak[1]
if not c then
return nil
end
local d = ae(al, b) - ae(c.X, c.Y)
local e = {}
for f, g in ak do
local h = al + g.X - c.X
local i = ae(g.X, g.Y) + d
if h % 2 == 0 then
i -= 1
end
local j = i / 2
if j % 1 ~= 0 or h < 1 or h > ab or j < 1 or j > ac then
return nil
end
e[f] = { X = h, Y = j }
end
return e
end
local function ak(
al,
b,
c,
d
)
local e= {}
local f = {}
local g= { Name = b.Name, Swaps = {}, Slots = c, Missing = {}, LowLevel = 0 }
for h, i in c do
local j = ad(i.X, i.Y)
if d[j] then
return nil
end
local k = al[j]
if ai(b, b.Slots[h], k) then
e[j] = true
else
table.insert(f, h)
end
end
local h = table.clone(al)
for i, j in f do
local k = c[j]
local l = ad(k.X, k.Y)
if ai(b, b.Slots[j], h[l]) then
e[l] = true
continue
end
local n ,m=(-1)
for o = 1, ab do
for p = 1, ac do
local q = ad(o, p)
local r = h[q]
if e[q] or d[q] or not ai(b, b.Slots[j], r) then
continue
end
local s = math.min((r ).Level, b.Level)
if s > n then
m = q
n = s
end
end
end
if not m then
table.insert(g.Missing, ah(b, b.Slots[j]))
continue
end
local o = h[m]
h[m] = h[l]
h[l] = o
e[l] = true
table.insert(g.Swaps, {
FromX = m // 100,
FromY = m % 100,
ToX = k.X,
ToY = k.Y,
Bee = o.Type,
})
end
for i, j in c do
local k = h[ad(j.X, j.Y)]
if k and k.Level < b.Level and ai(b, b.Slots[i], k) then
g.LowLevel += 1
end
end
return g
end
local function al(b, c)
if not c then
return true
elseif #b.Missing ~= #c.Missing then
return #b.Missing < #c.Missing
elseif b.LowLevel ~= c.LowLevel then
return b.LowLevel < c.LowLevel
end
return #b.Swaps < #c.Swaps
end
local function b(c, d, e)
local f
for g = 1, ab do
for h = 1, ac do
local i = aj(d.Slots, g, h)
local j = if i then ak(c, d, i, e) else nil
if j and al(j, f) then
f = j
end
end
end
return f
end
local function c(
d,
e,
f,
g
)
local h = {}
for i, j in e do
local k = if g[j.Name] then nil else b(d, j, f)
if k then
table.insert(h, k)
end
end
table.sort(h, function(i, j)
if al(i, j) then
return true
end
return not al(j, i) and i.Name < j.Name
end)
return h
end
local function d(
e,
f,
g,
h,
i
)
local j = next(g) == nil
local k
for l, m in e do
local n = #m.Swaps
if
#m.Missing > 0
or m.LowLevel > 0
or n == 0
or n > f
or not (j or g[m.Name])
or k and not h[m.Name]
or i and not i(m)
then
continue
end
if h[m.Name] then
return m
end
k = m
end
return k
end
local function e(f, g, h, i)
local j = ad(h, i)
local k = 0
for l, m in f do
if not m[j] then
continue
end
local n, o = 0, 0
for p in m do
o += 1
if p == j or g[p] then
n += 1
end
end
k = math.max(k, n / o)
end
return k
end
local f = 6
local function g(
h,
i,
j,
k
)
local l = table.clone(h)
local m= {}
local n= {}
for o, p in if i then i.Swaps else {} do
local q, r = ad(p.FromX, p.FromY), ad(p.ToX, p.ToY)
l[q], l[r] = l[r], l[q]
m[q], m[r] = o, o
n[q] = "From"
end
for o, p in if i then i.Slots else {} do
n[ad(p.X, p.Y)] = "Combo"
end
local o= {}
for p = 1, ab do
for q = 1, ac do
local r = ad(p, q)
local s = l[r]
local t = if s then string.sub(s.Type, 1, f) else ""
o[r] = {
Text = if m[r] then `{m[r]} {t}` else t,
Color = if s then j(s.Type) elseif k(p, q) then "Locked" else "Empty",
Mark = n[r],
}
end
end
return o
end
local function h(i)
if #i.Missing > 0 then
return `{i.Name}: needs {table.concat(i.Missing, ", ")}`
elseif i.LowLevel > 0 then
return `{i.Name}: {i.LowLevel} {if i.LowLevel == 1 then "bee needs" else "bees need"} a higher level`
end
return `{i.Name}: {#i.Swaps} {if #i.Swaps == 1 then "swap" else "swaps"}`
end
return {
Key = ad,
ShapeKey = af,
FromGuide = ag,
Place = aj,
PlanCombo = b,
PlanAll = c,
Choose = d,
Share = e,
Picture = g,
Describe = h,
}
end a.cA=function()local ab=a.cache.cA if not ab then ab={c=aa()}a.cache.cA=ab end return ab.c end end do local function aa()
local ab= {
PollenValue = 1,
HoneyAtHive = 0.7,
HoneymakingSpeed = 0.3,
ContainerSpaceMultiplier = 0.3,
PollenCapacity = 0.3,
PollenConversion = 0.5,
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
{ "Gather", 0.25 },
{ "Tool", 0.1 },
{ "Bomb", 0.15 },
{ "Flame", 0.15 },
{ "Precise", 0.15 },
{ "Ability", 0.3 },
}
local ae = 0.05
local af = 0.01
local ag, ah, ai = 0.85, 0.12, 0.03
local aj= {
Red = { ["Red Boost"] = 0.05, Focus = 0.02, Haste = 0.01, Precision = 0.02 },
Blue = { ["Blue Boost"] = 0.05, Focus = 0.02, Haste = 0.01 },
White = { ["White Boost"] = 0.05, Focus = 0.02, Haste = 0.01 },
}
local ak= {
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
local al= {
PollenBonus = true,
ContainerSpaceMultiplier = true,
BeeAbilityRate = true,
BaseProductionRate = true,
CriticalPower = true,
SuperCritPower = true,
HoneyFromTokens = true,
BombPower = true,
}
local b= { CriticalChance = true, SuperCritChance = true, PollenConversion = true }
local function c(d, e)
if d == e then
return ag
elseif d == "White" then
return ah
end
return if e == "Mixed" then 0.4 else ai
end
local function d(e, f)
if not e then
return 1
elseif e.Zone then
return if e.Zone == f.Field then 1 else 0
elseif e.Color then
return c(tostring(e.Color), f.Color)
elseif e.Tag then
local g = tostring(e.Tag)
for h, i in ad do
if string.find(g, i[1] , 1, true) then
return i[2]
end
end
return ae
end
return 1
end
local function e(f, g, h)
local i = g.Value
if type(i) ~= "number" then
return 0
elseif g.Op == "Mul" then
return i - 1
end
local j, k
if h.Now then
j, k = h.Now(f, g.Params)
end
if b[f] then
return if i > 0 then math.min(i, math.max(1 - (j or 0), 0)) else i
elseif al[f] then
return i / math.max(k or 1, 1)
end
return math.clamp(i, -1, 1) * 0.1
end
local function f(g, h, i)
local j = h.Params
if g == "PollenBonus" then
return d(j, i)
elseif g == "PollenConversion" then
return ab.PollenConversion * d(j, i)
elseif g == "ContainerSpaceMultiplier" and j and j.Zone and j.Zone ~= i.Field then
return 0
end
local k = ac[i.Color]
return k and k[g] or ab[g] or af
end
local function g(h, i)
local j = 0
for k, l in h.HiveBonus or {} do
local m = l.Type or ""
if m == "MaxComboStacks" then
local n = if l.Params then tostring(l.Params.Buff) else ""
local o = aj[i.Color]
j += (o and o[n] or 0.005) * (l.Value or 1)
else
j += e(m, l, i) * f(m, l, i)
end
end
local k = math.max(i.Bees, 1)
local function l(m, n)
for o, p in m or {} do
local q = p.Value
if type(q) == "number" then
local r = if p.Op == "Mul" then q - 1 else math.clamp(q, -1, 1)
j += r * (ak[p.Stat or ""] or 0.1) * math.min(n / k, 1)
end
end
end
l(h.BeeBonus, i.Slots)
l(h.NeighborBonus, i.Slots * 2)
return j
end
local function h(i)
if i >= 0.04 then
return "great"
elseif i >= 0.015 then
return "good"
end
return if i > 0.0005 then "small" else "bad"
end
local i= {
great = "great for your hive",
good = "good for your hive",
small = "small effect",
bad = "not for your hive",
}
local j, k, l = 0.004, 0.03, 0.01
local function m(n, o)
local p= {}
for q, r in n do
local s = o(r.Name)
local t = #r.Missing == 0 and r.LowLevel == 0
p[r.Name] = {
Tier = if h(s) == "bad" then 3 elseif t then 1 else 2,
Value = s - #r.Swaps * j - #r.Missing * k - r.LowLevel * l,
}
end
local q = table.clone(n)
table.sort(q, function(r, s)
local t, u = p[r.Name], p[s.Name]
if t.Tier ~= u.Tier then
return t.Tier < u.Tier
elseif t.Value ~= u.Value then
return t.Value > u.Value
end
return r.Name < s.Name
end)
return q
end
local function n(o, p)
local q= {}
local r = {}
for s, t in o.Bees do
if not q[t] then
table.insert(r, t)
end
q[t] = (q[t] or 0) + 1
end
local s = {}
for t, u in r do
local v = q[u] - p(u, o.Gifted == true)
if v > 0 then
local w = if o.Gifted then `Gifted {u}` else u
table.insert(s, if v > 1 then `{v} {w}` else w)
end
end
return s
end
return {
Score = g,
Grade = h,
GradeText = i,
Order = m,
TipMissing = n,
}
end a.cB=function()local ab=a.cache.cB if not ab then ab={c=aa()}a.cache.cB=ab end return ab.c end end do local function aa()
local ab = {
Red = {
{
Name = "Red Team Go!",
Bees = { "Rad", "Rascal", "Riley" },
Gives = "+15% Red Pollen",
Shape = "V shape with Rascal in the middle, lowest",
Worth = 0.1,
},
{
Name = "Getting Revenge",
Bees = { "Precise", "Vector", "Bucko" },
Slots = { { 0, 0 }, { 0, 2 }, { 1, 1 } },
Gives = "+15% Red and White Pollen, +5% Unique Instant Conversion, -30% Blue Pollen",
Worth = 0.1,
},
{
Name = "Red Faction",
Bees = { "Precise", "Riley", "Rad" },
Slots = { { 0, 0 }, { 0, 2 }, { 1, 3 } },
Gifted = true,
Gives = "Red Boost up to x11",
Worth = 0.05,
},
{
Name = "Walk On The Wild Side",
Bees = { "Vicious", "Lion", "Spicy", "Music", "Ninja" },
Slots = { { 0, 0 }, { 0, 2 }, { 0, 4 }, { 1, -1}, { 1, 1 } },
Gifted = true,
Gives = "x1.2 Capacity, x1.05 Pollen for every Haste, but Haste is half as long",
Worth = 0.045,
},
{
Name = "Mythic Trio",
Bees = { "Tadpole", "Vector", "Spicy" },
Slots = { { 0, 0 }, { 1, -1}, { 2, 0 } },
Gives = "+5% Mythic Bee Pollen",
Worth = 0.035,
},
{
Name = "Flames of Fury",
Bees = { "Spicy", "Rage", "Spicy" },
Slots = { { 0, 0 }, { 1, 1 }, { 2, 0 } },
Gifted = true,
Mutation = "Critical Chance",
Gives = "10% Flame Pollen, 10% more per Rage, and Inferno throws Rage",
Worth = 0.03,
},
{
Name = "The Kindlers",
Bees = { "Shy", "Carpenter", "Fire" },
Slots = { { 0, 0 }, { 1, -3}, { 1, -1} },
Gifted = true,
Mutation = "Gather Amount",
Gives = "Every second Bloom Petal makes a Flame",
Worth = 0.02,
},
{
Name = "Pentamarks",
Bees = { "Vector", "Stubborn", "Basic", "Hasty", "Vector" },
Slots = { { 0, 0 }, { 0, 2 }, { 1, 1 }, { 2, 0 }, { 2, 2 } },
Gifted = true,
Mutation = "Gather Amount",
Gives = "+5% Mark Ability Pollen, 5 Marks in one Triangulate make a Shooting Star",
Worth = 0.02,
},
{
Name = "Fervent Wish",
Bees = { "Spicy", "Fire", "Diamond", "Spicy" },
Gifted = true,
Mutation = "Ability Rate",
Gives = "Dark Flame Pollen and Shooting Stars",
Worth = 0.02,
},
{
Name = "Hot Shot",
Bees = { "Demon", "Crimson", "Precise" },
Gives = "+15% Instant Red Conversion, +5% Critical Power",
Worth = 0.02,
},
},
}
return ab
end a.cC=function()local ab=a.cache.cC if not ab then ab={c=aa()}a.cache.cC=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.b()
local ae = a.as()
local af = a.cA()
local ag = a.cB()
local ah= (a.cC() )
local ai = a.k()
.State
local aj = a.R()
.Read
local ak = ad.ReplicatedStorage
local al = ad.LocalPlayer
local b = ae(ak:FindFirstChild"HiveCombos")
local c = ae(ak:FindFirstChild"HiveComboText")
local d = ae(ak:FindFirstChild"StatModifiers")
local e = ae(ak:FindFirstChild"SlotSwapper")
local f = ak:FindFirstChild"BeeStats"
local g = ae(if f then f:FindFirstChild"BeeMutations"else nil)
local function h(i)
if type(i) ~= "table" or type(g) ~= "table" then
return nil
end
local j= {}
for k in i do
local l = g.GetMutationDef(k)
if l and l.Group then
j[l.Group] = true
end
end
return j
end
local function i(j)
local k= {}
if type(j) ~= "table" then
return k
end
for l, m in j do
local n = tonumber(string.sub(tostring(l), 2))
if not n or type(m) ~= "table" then
continue
end
for o, p in m do
local q = tonumber(string.sub(tostring(o), 2))
if q and type(p) == "table" and p.Type then
k[af.Key(n, q)] = {
Type = p.Type,
Level = p.Lvl or 1,
Gifted = type(p.Traits) == "table" and table.find(p.Traits, "Gifted") ~= nil,
Mutations = h(p.Mutas),
}
end
end
end
return k
end
local function j(k)
local l = {}
for m, n in k.Slots do
l[m] = { X = n[1], Y = n[2], Type = n[3], Gifted = (n ).Gifted }
end
return {
Name = k.PlainName or k.Name,
Level = k.Level or 1,
Mutation = k.Mutation,
Slots = l,
}
end
local function k(l)
local m = al.Honeycomb.Value
local n = if m then (m ):GetAttribute"HiveCombos"else nil
if n then
local o, p = b.DecodeShown(n)
if o == al.UserId and type(p) == "table" then
return p
end
end
return b.Resolve(l).Active
end
local l = 5
local m = 10
local function n(o)
local p = ((ac.Cache() )).UnlockedCells
if type(p) ~= "number" then
return
end
for q = 1, l do
for r = 1, m do
if (r - 1) * l + q > p then
o[af.Key(q, r)] = true
end
end
end
end
local function o()
return if b then b.GetVersion() else nil
end
local function p(q, r)
if not d then
return nil, nil
end
local s, t, u = pcall(function()
return d.Resolve(ac.Cache(), nil, q, d.ParamsTag(r))
end)
if not s or type(t) ~= "number" then
return nil, nil
end
return t, if type(u) == "number" then u else nil
end
local function q(r)
for s, t in if b then b.GetAll() else {} do
if not t.Hidden and (t.PlainName or t.Name) == r then
return t
end
end
return nil
end
local r = 5
local s= {}
local t= {}
local u = -math.huge
local function v()
if not b or os.clock() < u then
return t
end
u = os.clock() + r
local w= {}
local x, y= {}, {}
for A, B in b.GetAll() do
if B.Hidden then
y[af.ShapeKey(((j(B) )).Slots)] = true
else
x[B.PlainName or B.Name] = true
end
end
for A, B in ah do
for C, D in B do
local E = if x[D.Name] or s[D.Name] then nil else af.FromGuide(D )
if E and y[af.ShapeKey(E.Slots )] then
w[D.Name] = { Tip = D, Combo = E, Color = A }
end
end
end
t = w
return w
end
local function w(x)
return v()[x] ~= nil
end
local function x(y)
s[y] = true
u = -math.huge
end
local function y(A)
local B = {}
local C = ae(ak:FindFirstChild"Runes")
if C then
for D, E in v() do
local F = {}
for G, H in E.Combo.Slots do
F[G] = { H.X, H.Y }
end
local G = C.ShapeFromSlots(F)
if G and G.Key == A then
table.insert(B, D)
end
end
table.sort(B)
end
return B
end
local A, B, C = "Mixed", 25, -math.huge
local function D()
if os.clock() - C < 20 then
return
end
C = os.clock()
local E, F = pcall(aj)
if E then
A, B = F.Color, F.Bees
end
end
local function E(F)
local G = q(F)
D()
if not G then
local H = v()[F]
return if H and H.Color == A then H.Tip.Worth else 0
end
return ag.Score(G, {
Color = A,
Field = ai.field,
Bees = B,
Slots = #G.Slots,
Now = p,
})
end
local function F(G)
local H = q(G)
local I = if H then nil else v()[G]
if I then
return { I.Tip.Gives, "Not discovered yet, this is from player guides" }
elseif not H or not c then
return {}
end
local J, K = pcall(c.GetLines, H, false)
local L = {}
for M, N in if J and type(K) == "table" then K else {} do
if type(N.Text) == "string" then
table.insert(L, (string.gsub(N.Text, "^%[Hive Bonus%] ", "")))
end
end
return L
end
local function G()
if not b then
return nil
end
local H = ((ac.Cache() )).Honeycomb
local I= {}
local J= {}
local K = {}
for L, M in k(H) do
local N= b.Get(M.Name)
local O = N and N.PlainName or M.Name
J[O] = true
table.insert(K, O)
for P, Q in M.Slots do
I[af.Key(Q[1], Q[2])] = true
end
end
table.sort(K)
n(I)
local L= b.GetAll()
local M = {}
for N, O in L do
if not O.Hidden then
table.insert(M, j(O))
end
end
local N = #M
for O, P in v() do
table.insert(M, P.Combo)
end
local O = af.PlanAll(i(H), M, I, J)
return {
Total = #L,
Known = N,
Active = K,
Plans = O,
Suggested = ag.Order(O, E),
}
end
local function H()
return if e and e.Enabled ~= false then ac.Cache().Eggs[e.ItemName] or 0 else nil
end
local function I()
local J = {}
for K, L in if b then b.GetAll() else {} do
if not L.Hidden then
table.insert(J, L.PlainName or L.Name)
end
end
for K in v() do
table.insert(J, K)
end
table.sort(J)
return J
end
local function J(K)
local L = {}
for M, N in K do
L[M] = if type(N) == "table" then table.clone(N) else N
end
return L
end
local function K(L)
local M= ac.Cache()
local N = if type(M.UnlockedCells) == "number" then M.UnlockedCells else l * m
return af.Picture(i(M.Honeycomb), L, function(O)
local P= ac.BeeTypes:Get(O)
local Q = if P then P.ColorType else nil
return if Q == "Red" or Q == "Blue" then Q else "White"
end, function(O, P)
return (P - 1) * l + O > N
end)
end
local function L()
D()
local M, N = {}, {}
for O, P in i(((ac.Cache() )).Honeycomb) do
M[P.Type] = (M[P.Type] or 0) + 1
if P.Gifted then
N[P.Type] = (N[P.Type] or 0) + 1
end
end
local O = {}
for P, Q in ah[A] or {} do
if not q(Q.Name) then
table.insert(O, {
Name = Q.Name,
Missing = ag.TipMissing(Q, function(R, S)
return (if S then N else M)[R] or 0
end),
Tip = Q,
})
end
end
return O
end
local function M(N)
if not e then
return false
end
local O= ac.Cache()
local P = J(O.Honeycomb)
for Q, R in N.Swaps do
if e.Check(P, O.UnlockedCells, R.FromX, R.FromY, R.ToX, R.ToY) ~= true then
return false
end
local S, T = P[`x{R.FromX}`], P[`x{R.ToX}`]
local U, V = `y{R.FromY}`, `y{R.ToY}`
S[U], T[V] = T[V], S[U]
end
return true
end
local function N(O)
local P = i(((ac.Cache() )).Honeycomb)[af.Key(O.FromX, O.FromY)]
if not e or not P or P.Type ~= O.Bee then
return false, "Changed"
end
local Q, R, S, T = ac.Event.SwapHiveSlots(O.FromX, O.FromY, O.ToX, O.ToY)
if Q ~= true then
return false, if type(R) == "string" then R else "Refused"
end
if type(R) == "number" then
ac.SetCache({ "Eggs", e.ItemName }, R)
end
if type(S) == "table" then
ac.SetCache("Honeycomb", S)
end
if type(T) == "table" then
ac.SetCache({ "Totals", "EggUses" }, T)
end
return true, nil
end
local function O(P)
local Q= {}
if b then
for R, S in k(((ac.Cache() )).Honeycomb) do
local T= {}
for U, V in S.Slots do
T[af.Key(V[1], V[2])] = true
end
table.insert(Q, T)
end
end
local R= {}
for S, T in if type(P) == "table" then P else {} do
local U = tonumber((string.gsub(tostring(S), "%D", "")))
for V in if U and type(T) == "table" then T else {} do
local W = tonumber((string.gsub(tostring(V), "%D", "")))
if U and W then
R[af.Key(U, W)] = true
end
end
end
return function(S)
return af.Share(Q, R, S[1], S[2])
end
end
local function P()
local Q= {}
if b then
for R, S in k(((ac.Cache() )).Honeycomb) do
for T, U in S.Slots do
Q[af.Key(U[1], U[2])] = true
end
end
end
return Q
end
return {
BusySlots = P,
Version = o,
Summarize = G,
Swappers = H,
Names = I,
IsGuide = w,
GuideFailed = x,
GuidesOfShape = y,
Score = E,
Gives = F,
Picture = K,
Undiscovered = L,
CanFinish = M,
Swap = N,
ShareWith = O,
}
end a.cD=function()local ab=a.cache.cD if not ab then ab={c=aa()}a.cache.cD=ab end return ab.c end end do local function aa()
local ab = a.k()
local ac = a.cD()
local ad = a.b2()
local ae = "Best Suggestion"
local function af(ag)
return ad.Button(`Set Up For A {ag} Hive`, `hive_setup_{string.lower(ag)}`, {
Confirm = `Change your farming options to the ones for a {ag} hive? Undo puts yours back`,
})
end
local function ag()
local ah = ab.Values.combo_pick
local ai = if type(ah) == "string" and ah ~= ae then ah else "the best suggestion"
local aj = if type(ah) == "string" and ac.IsGuide(ah)
then ". Its bees are from player guides, the game shows them only after the discovery"
else ""
return `Spend Slot Swappers for {ai}? The picture shows every swap{aj}`
end
return ad.Tab("Hive", "rbxassetid://1472135114", {
ad.NavBar("Bees", {
ad.Folder("Your Hive", {
ad.Label("Reading your hive...", "hive_color"),
ad.Label("", "hive_levels"),
ad.Label("", "hive_gifted"),
ad.Label("", "hive_combos"),
}, { Enabled = true }),
ad.Folder("What To Improve", {
ad.Label("", "hive_advice1"),
ad.Label("", "hive_advice2"),
ad.Label("", "hive_advice3"),
ad.Label("", "hive_advice4"),
ad.Label("", "hive_advice5"),
ad.Label("", "hive_advice6"),
ad.Button("Read In Full", "hive_read"),
}, { Right = true, Enabled = true }),
ad.Folder("Farming Setup", {
ad.Label"Sets field, tokens, stars, RBC and nectars.",
ad.Label"Never turns on anything that spends items.",
af"Red",
af"Blue",
af"White",
ad.Button("Undo Setup", "hive_undo"),
}, { Enabled = true }),
}),
ad.NavBar("Hive Combos", {
ad.Folder("Your Combos", {
ad.Label("Discovered: loading", "combo_known"),
ad.Label("", "combo_active"),
ad.Label("", "combo_swappers"),
ad.Button("Check Again", "combo_refresh"),
}, { Enabled = true }),
ad.Folder("Combo Suggestions", {
ad.Label("Nothing to suggest yet", "combo_plan1"),
ad.Label("", "combo_plan2"),
ad.Label("", "combo_plan3"),
ad.Label("", "combo_plan4"),
ad.Label("", "combo_plan5"),
ad.Button("What They Give", "combo_explain"),
}, { Enabled = true }),
ad.Folder("Worth Discovering", {
ad.Label("", "combo_tip1"),
ad.Label("", "combo_tip2"),
ad.Label("", "combo_tip3"),
ad.Label("", "combo_tip4"),
ad.Label("", "combo_tip5"),
ad.Label("", "combo_tip6"),
ad.Label("", "combo_tip7"),
ad.Label("", "combo_tip8"),
ad.Label("", "combo_tip9"),
ad.Label("", "combo_tip10"),
ad.Button("Read The Recipes", "combo_tips_read"),
}, { Enabled = true }),
ad.Folder("Combo Maker", {
ad.Dropdown("Combo", "combo_pick", nil, ae, { Width = 200, Start = ae, Values = ac.Names }),
ad.Label("", "combo_pick_name"),
ad.Label("", "combo_pick_grade"),
ad.Label("", "combo_gives1"),
ad.Label("", "combo_gives2"),
ad.Label("", "combo_gives3"),
ad.HiveMap"combo_map",
ad.Label"Yellow: the combo. White: where a bee left.",
ad.Label"(new): from player guides, not discovered yet.",
ad.Button("List The Swaps", "combo_show"),
ad.Button("Build This Combo", "combo_build", { Confirm = ag }),
}, { Right = true, Enabled = true }),
ad.Folder("Auto Combo", {
ad.Switch("Auto Build Combos", "combo_auto", false, {
Confirm = "Spend Slot Swappers and move bees automatically?",
ConfirmOn = "Enable",
Tooltip = "Goes to your hive and swaps bees until a new combo is active. Never breaks a running one",
}),
ad.Switch("Only Combos That Help My Hive", "combo_good_only", true, {
Tooltip = "Skips combos for other colors. Combos for an awake Rune are built anyway",
}),
ad.Switch("Also New Combos From Guides", "combo_guides", false, {
Tooltip = [[Combos you have not discovered, built like player guides show them. Their form is compared with the game first]]
,
}),
ad.Dropdown("Only These Combos", "combo_allowed", nil, nil, {
Multiple = true,
Width = 250,
Values = ac.Names,
}),
ad.Switch("Combos For Awake Runes First", "combo_runes", true),
ad.Slider("Most Swaps For One Combo", "combo_max_swaps", 1, 15, 5),
ad.Slider("Keep Slot Swappers", "combo_keep_swappers", 0, 50, 0),
}, { Right = true, Enabled = true }),
}),
})
end a.cE=function()local ab=a.cache.cE if not ab then ab={c=aa()}a.cache.cE=ab end return ab.c end end do local function aa()
local ab = a.b2()
local ac = a.m()
.IsBeesmas
return ab.Tab("Combat", "rbxassetid://10734975692", {
ab.Folder("Combat", {
ab.Switch("Auto Stingers", "stingers", false),
ab.Dropdown("Stingers Whitelist", "stingers_wl", {
"Ant Challenge",
"Coconut Crab",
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
ab.Label("Stick Bug (free): ...", "timer_stick"),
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
ab.Switch("Prepare To Kill Mondo Chick", "mondo_prep", false, {
Tooltip = "Is in his field when he comes at the full hour. Only with the time above on 15 minutes",
}),
ab.Slider("Time Before Spawning (seconds)", "mondo_prep_time", 1, 60, 30),
}),
ab.Folder("Stump Snail", {
ab.Switch("Train Stump Snail", "snail", false),
ab.Switch("Auto Shell Amulet", "amulet_snail", false),
ab.Switch("Auto Keep Old", "amulet_snail_old", false),
}, { Right = true }),
ab.Folder("Stick Bug Challenge", {
ab.Switch("Join Stick Bug Challenge", "stick_bug", false, {
Tooltip = "Follows him through the fields for 10 minutes, whoever started it. Farming, planters and quests wait",
}),
ab.Switch("Start With Free Entry", "stick_start", false, {
Tooltip = "Every 36 hours. Needs his Translator, and a way up his mushroom. Never pays tickets",
}),
ab.Switch("Break Defense Totems", "stick_totems", true, {
Indent = true,
ShowIf = { Id = "stick_bug" },
Tooltip = "From level 6 a totem in a field nearby takes 25% of the damage away",
}),
ab.Switch("Convert During The Challenge", "stick_convert", false, {
Indent = true,
ShowIf = { Id = "stick_bug" },
}),
ab.Slider("Leave After Deaths", "stick_deaths", 1, 20, 5, { ShowIf = { Id = "stick_bug" } }),
ab.Switch("Auto Stick Bug Amulet", "amulet_stick", false),
ab.Switch("Auto Keep Old", "amulet_stick_old", false),
ab.Label("No challenge now", "stick_status"),
}, { Right = true, Enabled = true }),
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
end a.cF=function()local ab=a.cache.cF if not ab then ab={c=aa()}a.cache.cF=ab end return ab.c end end do local function aa()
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
end a.cG=function()local ab=a.cache.cG if not ab then ab={c=aa()}a.cache.cG=ab end return ab.c end end do local function aa()
local ab = a.b2()
local ac = a.n()
local ad = a.cG()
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
end a.cH=function()local ab=a.cache.cH if not ab then ab={c=aa()}a.cache.cH=ab end return ab.c end end do local function aa()return {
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
end a.cI=function()local ab=a.cache.cI if not ab then ab={c=aa()}a.cache.cI=ab end return ab.c end end do local function aa()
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
end a.cJ=function()local ab=a.cache.cJ if not ab then ab={c=aa()}a.cache.cJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.b2()
local ad = a.n()
local ae = a.Q()
local af = a.cI()
local ag = a.cJ()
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
local al= {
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
end a.cK=function()local ab=a.cache.cK if not ab then ab={c=aa()}a.cache.cK=ab end return ab.c end end do local function aa()
local ab = a.b2()
local ac = a.at()
local ad = a.n()
local ae = a.Q()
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
ab.Slider("Keep Of Each Kind", "boosters_dice_keep", 0, 100, 0),
ab.Label"Rolls the allowed dice, 12 in 15 minutes at most.",
}, { Enabled = true }),
ab.Folder("Wind Shrine", {
ab.Switch("Auto Wind Shrine", "windshrine", false),
ab.Switch("Farm Winds", "winds_farm", false, {
Tooltip = "Farms the allowed field with the most winds: 20 to 50% instant conversion and more pollen there",
}),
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
end a.cL=function()local ab=a.cache.cL if not ab then ab={c=aa()}a.cache.cL=ab end return ab.c end end do local function aa()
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
for ak, al in aj.Cost do
ah[ak] = (ah[ak] or 0) + al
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
end a.cM=function()local ab=a.cache.cM if not ab then ab={c=aa()}a.cache.cM=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.b()
local ae = a.as()
local af = a.k()
.State
local ag = a.cM()
local ah= ae(ad.ReplicatedStorage:FindFirstChild"BundleTypes")
local function ai()
return if ah then ah.XMAS_SORTED_LIST_26 or {} else {}
end
local function aj()
local ak = ac.Cache().Totals.Bundles or {}
local al = workspace:GetServerTimeNow()
local b= {}
for c, d in ai() do
local e= ah.Get(d)
if not e or type(e.Cost) ~= "table" or e.Expiration and e.Expiration <= al then
continue
end
local f= {}
for g, h in e.Cost do
local i = h.Type or h.Category
f[i] = (f[i] or 0) + h.Amount
end
table.insert(b, {
ID = d,
Name = e.DisplayName,
Cost = f,
Limit = e.Limit,
Bought = ak[e.Tag] or 0,
})
end
return b
end
local function ak()
local al = {}
for b, c in aj() do
if not ag.SoldOut(c) then
al[c.Name] = true
end
end
return al
end
local function al()
return {
Snowflake = af.catalog_keep_snowflakes,
GingerbreadBear = af.catalog_keep_gingerbread,
}
end
local function b()
return ag.Next(aj(), af.catalog_items, ac.Cache().Eggs, al())
end
local function c()
return ag.Total(aj(), af.catalog_items)
end
local function d(e)
return ac.Event.ItemPackageEvent("Purchase", {
Category = "Bundle",
Type = e.ID,
Amount = 1,
}) == true
end
return {
Offers = aj,
Names = ak,
Next = b,
Total = c,
Buy = d,
}
end a.cN=function()local ab=a.cache.cN if not ab then ab={c=aa()}a.cache.cN=ab end return ab.c end end do local function aa()
local ab = a.b2()
local ac = a.m()
.IsBeesmas
local ad = a.cN()
local ae = { "Sunflower Field", "Rose Field", "Bamboo Field" }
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
ab.Folder("Hive Combos", {
ab.Label"Hive Combos are on the Hive tab now.",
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
ae,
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
ae,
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
ab.Dropdown("Field", "shards_field", ae, "Rose Field"),
ab.Slider("Minutes Between Two", "shards_every", 4, 120, 30),
ab.Slider("Keep Rune Shards", "shards_keep", 0, 100, 0),
ab.Button("Use One Now", "shards_now", {
Confirm = "Go to the field above and use one Rune Shard?",
}),
}, { Enabled = true }),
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
end a.cO=function()local ab=a.cache.cO if not ab then ab={c=aa()}a.cache.cO=ab end return ab.c end end do local function aa()local ab = a.b2()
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
ab.Slider("Most A Day (0 = all passes)", "rbc_daily", 0, 10, 0),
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
ab.Switch("Auto Use Materials", "rbc_materials", false, {
Tooltip = "Uses the materials and Drives you choose below in every round, instead of those of the Farming tab",
}),
ab.Slider("Minimum Round (Materials)", "rbc_materials_min", 1, 25, 10),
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
end a.cP=function()local ab=a.cache.cP if not ab then ab={c=aa()}a.cache.cP=ab end return ab.c end end do local function aa()
local ab = a.b2()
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
ab.Label"The honey of the last hour, drawn with text.",
ab.Switch("Enabled", "webhook_graph", false),
ab.TextBox("Webhook URL (empty: same)", "webhook_graph_url", ""),
ab.Slider("Graph Interval (minutes)", "webhook_graph_interval", 10, 120, 60),
ab.Button("Send Test (Graph)", "webhook_graph_test"),
}),
ab.Folder("Dashboard", {
ab.Switch("Enable Dashboard", "dashboard", false),
ab.TextBox("API Key", "dashboard_key", ""),
ab.Button("Copy Link", "dashboard_copy"),
}),
})
end a.cQ=function()local ab=a.cache.cQ if not ab then ab={c=aa()}a.cache.cQ=ab end return ab.c end end do local function aa()
local ab = a.b2()
local ac = a.bo()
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
ab.TextBox("Window Background (image ID)", "window_background", ""),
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
end a.cR=function()local ab=a.cache.cR if not ab then ab={c=aa()}a.cache.cR=ab end return ab.c end end do local function aa()local ab = a.b2()
local ac = a.i()
local ad = a.bA()
local ae = a.bC()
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
ab.Label"Every 20 minutes a trip: free toys, Memory Match,",
ab.Label"an Ant Challenge, and one RBC a day.",
ab.Label"Uses items only in Boost Mode, and buys nothing.",
ab.Label"Your own config stays as it is.",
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
end a.cS=function()local ab=a.cache.cS if not ab then ab={c=aa()}a.cache.cS=ab end return ab.c end end do local function aa()
return {
a.cx(),
a.cz(),
a.cE(),
a.cF(),
a.cH(),
a.cK(),
a.cL(),
a.cO(),
a.cP(),
a.cQ(),
a.cR(),
a.cS(),
nil,
}
end a.cT=function()local ab=a.cache.cT if not ab then ab={c=aa()}a.cache.cT=ab end return ab.c end end do local function aa()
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
local function al(b, c)
return math.clamp(b - 4 * ab, ah, af),
math.clamp(c - ac - 2 * ab, ai, ag)
end
local function b(c, d)
return c >= aj and d >= ak
end
local c = 230
local d = 150
local function e(f, g)
if not g then
return math.min(c, f - 2 * ab)
end
local h = f - g - 2 * ab
return if h < d then nil else math.min(h, c)
end
return {
WindowSize = al,
TwoColumns = b,
Clamp = ad,
WindowPosition = ae,
StatusWidth = e,
TopBar = ac,
}
end a.cU=function()local ab=a.cache.cU if not ab then ab={c=aa()}a.cache.cU=ab end return ab.c end end do local function aa()
local ab = a.bo()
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
local b = ae(ak, "Countdown", Enum.Font.GothamMedium, 11)
b.AnchorPoint = Vector2.new(1, 0)
b.TextXAlignment = Enum.TextXAlignment.Right
b.TextYAlignment = Enum.TextYAlignment.Center
b.Position = UDim2.new(1, -20, 0, -3)
b.Size = UDim2.fromOffset(56, 18)
local c = Instance.new"ImageButton"
c.AnchorPoint = Vector2.new(1, 0)
c.BackgroundTransparency = 1
c.Image = ab.Indicator
c.Rotation = 90
c.Position = UDim2.fromScale(1, 0)
c.Size = UDim2.fromOffset(16, 16)
c.Parent = ak
local d = ae(aj, "Description", Enum.Font.Gotham, 12)
d.AutomaticSize = Enum.AutomaticSize.Y
d.Size = UDim2.fromScale(1, 0)
d.TextWrapped = true
local e = af(ai, "Actions", 30)
ab.AddListLayout(e, ad).FillDirection = Enum.FillDirection.Horizontal
local f = af(ai, "Progress", 3)
f.BackgroundColor3 = ac
f.BackgroundTransparency = 0
ab.AddCorner(f, 2)
local g = af(f, "Fill", 3)
g.BackgroundTransparency = 0
ab.AddCorner(g, 2)
end
return (ag
):Clone()
end
local function ai(aj, ak, al)
local b = Instance.new"TextButton"
b.AutoButtonColor = true
b.BackgroundColor3 = if ak == 1 then ab.OriginalColor else ac
b.BorderSizePixel = 0
b.Font = Enum.Font.GothamMedium
b.TextColor3 = Color3.new(1, 1, 1)
b.TextSize = 12
b.Text = aj
b.TextTruncate = Enum.TextTruncate.AtEnd
local c = ad * (al - 1)
b.Size = UDim2.new(1 / al, -c / al, 1, 0)
ab.AddCorner(b, 6)
return b
end
return {
CloneNotification = ah,
CreateAction = ai,
}
end a.cV=function()local ab=a.cache.cV if not ab then ab={c=aa()}a.cache.cV=ab end return ab.c end end do local function aa()
local ab = a.cV()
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
local b = ab.CloneNotification()
local c = b.Progress
local d = c.Fill
local e = (al and al.Type) or "info"
d.BackgroundColor3 = ad[e] or ad.info
local f = if al then al.Actions else nil
local g = if f then #f else 0
b.Actions.Visible = g > 0
local h = (al and al.Duration) or 4
local i = not (al and al.Persistent) and h > 0 and h < math.huge
c.Visible = i
local j = b.Message
j.Description.Text = ak
j.Description.Visible = ak ~= ""
local k = j.Header
k.Title.Text = aj
k.Title.Size = UDim2.new(1, if i then -84 else -23, 0, 18)
k.Countdown.Visible = i
local function l()
if b.Parent then
b:Destroy()
end
end
if f then
for m, n in f do
local o = ab.CreateAction(n.Text, m, g)
o.Parent = b.Actions
o.Activated:Once(function()
l()
local p, q = pcall(n.Callback)
if not p then
ai("Action Failed", `Notification action failed: {q}`, { Type = "error" })
end
end)
end
end
if i then
local m = os.clock() + h
local n = math.ceil(h)
k.Countdown.Text = `{n}s`
local o = ac.Heartbeat:Connect(function()
local o = m - os.clock()
if o <= 0 then
l()
return
end
d.Size = UDim2.fromScale(o / h, 1)
local p = math.ceil(o)
if p ~= n then
n = p
k.Countdown.Text = `{n}s`
end
end)
b.Destroying:Once(function()
o:Disconnect()
end)
end
k.ImageButton.Activated:Once(l)
b.Parent = af
return l
end
return ai
end
end a.cW=function()local ab=a.cache.cW if not ab then ab={c=aa()}a.cache.cW=ab end return ab.c end end do local function aa()
local ab = a.bo()
local ac = a.bM()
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
local b= {}
for c, d in ad do
b[d] = af(ai, d, UDim2.fromOffset((c - 1) * 52, 2), 48)
end
return {
Main = ah,
Box = ak,
Layout = al,
Status = aj,
FilterButtons = b,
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
end a.cX=function()local ab=a.cache.cX if not ab then ab={c=aa()}a.cache.cX=ab end return ab.c end end do local function aa()
local ab = 200
local ac =
{ "mob", "boss", "mondo", "vicious", "windy", "ants", "snail", "snowbear", "roboparty", "gummy", "stick_bug" }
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
local al = ah[#ah]
if al and al.Kind == ai and al.Text == ak then
al.Count += 1
al.Time = aj
return al, false
end
local b= { Kind = ai, Time = aj, Text = ak, Count = 1 }
table.insert(ah, b)
while #ah > ab do
table.remove(ah, 1)
end
return b, true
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
return function(al, b)
local c = al ~= nil and al >= b
if c == ak then
return nil
end
ak = c
return if c then "up" else "down"
end
end
local function ak(al)
local b = al.Farm + al.Convert + al.Way
if b <= 0 then
return "no time measured"
end
local function c(d)
return `{math.floor(d / b * 100 + 0.5)}%`
end
return `{c(al.Farm)} in the field, {c(al.Convert)} converting, {c(al.Way)} on the way`
end
local function al(b, c)
local d, e = 0, 0
for f, g in b do
d += 1
e += if g then 1 else 0
end
if d == 0 then
return nil
end
return string.format("Precision x%.1f on average, %d of %d targets hit", c, e, d)
end
local function b(c)
local d= {}
local e, f, g = 0, 0, 0
for h, i in c do
local j = d[i.Group] or { Count = 0, Hit = 0 }
d[i.Group] = j
j.Count += 1
j.Hit += if i.Hit then 1 else 0
e += 1
f += i.Away
g += i.Speed
end
if e == 0 then
return nil
end
local h, i = 0, 0
for j, k in d do
h += 1
i += if k.Hit >= 3 then 1 else 0
end
return string.format(
"Precise: all 3 targets %d of %d times, %.0f studs away on average, walking speed %.0f",
i,
h,
f / e,
g / e
)
end
return {
GroupText = b,
PrecisionText = al,
Add = ag,
KindOf = af,
Shown = ah,
Line = ai,
Watch = aj,
ShareText = ak,
}
end a.cY=function()local ab=a.cache.cY if not ab then ab={c=aa()}a.cache.cY=ab end return ab.c end end do local function aa()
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
local b = math.huge
local c = ac(typeof)
local d = ac(pairs)
local e = ac(assert)
local f = ac(tostring)
local g = ac(table.concat)
local h = ac(getmetatable)
local i = ac(rawget)
local j = ac(rawset)
local k = ah(" ", ab.spaces or 4)
local l
local m = {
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
local function n(o)
local p, q, r = h(o)
if not p or c(p) ~= "table" then
return f(o)
end
r = i(p, "__tostring")
j(p, "__tostring", nil)
q = f(o)
j(p, "__tostring", r)
return q
end
local function o(...)
local p = {}
for q, r in d{ ... }do
local s = c(r)
local t = #p + 1
if s == "string" then
p[t] = ag('<font color="#00ff00">"%s"</font>', r)
elseif s == "table" then
p[t] = l(r, 0)
else
p[t] = n(r)
end
end
return g(p, ", ")
end
local function p(q)
if al then
local r = al(q)
local s = {}
if r.nparams then
for t = 1, r.nparams do
s[t] = ag("p%d", t)
end
if r.isvararg then
s[#s + 1] = "..."
end
end
return ag(
'function (%s) --[[ Function Name: "%s" ]] end',
g(s, ", "),
r.namewhat or r.name or ""
)
end
return "function () end"
end
local function q(r)
local s = 1
local t = {}
while s <= #r do
local u = af(r, s, s)
if u == "\n" then
t[s] = "\\n"
elseif u == "\t" then
t[s] = "\\t"
elseif u == '"' then
t[s] = '\\"'
else
local v = ai(u)
if v < 32 or v > 126 then
t[s] = ag("\\%d", v)
else
t[s] = u
end
end
s = s + 1
end
return g(t)
end
local function r(s)
if s == b then
return "math.huge"
elseif s == -b then
return "-math.huge"
end
return n(s)
end
local function s(t, u)
local v = c(t)
local w = t
if v == "string" then
if aj(t, "[^_%a%d]+") then
w =
ag(ab.highlighting and '<font color="#00ff00">"%s"</font>' or '"%s"', q(t))
else
return t
end
elseif v == "table" then
u = u + 1
w = l(t, u)
elseif v == "number" or v == "boolean" then
if ab.highlighting then
w = ag('<font color="#ffff00">%s</font>', r(t))
else
w = r(t)
end
elseif v == "function" then
w = p(t)
elseif v == "Instance" then
w = ak(t)
else
w = n(t)
end
return ag("[%s]", w)
end
l = function(t, u, v)
v = v or {}
if v[t] then
return ag('"%s -- recursive table"', n(t))
end
v[t] = true
u = u or 0
local w = {}
local x = ah(k, u)
local y = ah(k, u + 1)
local A = 0
for B, C in d(t) do
local D = A + 1 ~= B
local E = ag(D and "%s = " or "", s(B, u))
local F = c(C)
local G = #w + 1
if F == "string" then
w[G] = ag(
ab.highlighting and '%s%s<font color="#00ff00">"%s"</font>,\n' or '%s%s"%s",\n',
y,
E,
q(C)
)
elseif F == "number" or F == "boolean" then
w[G] = ag(
ab.highlighting and '%s%s<font color="#ffff00">%s</font>,\n' or "%s%s%s,\n",
y,
E,
r(C)
)
elseif F == "table" then
w[G] =
ag("%s%s%s,\n", y, E, l(C, u + 1, v))
elseif F == "userdata" then
w[G] = ag("%s%s newproxy(),\n", y, E)
elseif F == "function" then
w[G] = ag("%s%s%s,\n", y, E, p(C))
elseif F == "Instance" then
w[G] = ag("%s%s%s,\n", y, E, ak(C))
elseif m[F] then
w[G] = ag("%s%s%s.new(%s),\n", y, E, F, n(C))
else
w[G] = ag('%s%s"%s",\n', y, E, n(C))
end
A = A + 1
end
local B = w[#w]
if B then
w[#w] = `{af(B, 0, -3)}\n`
end
if A > 0 then
if u < 1 then
return ag("{\n%s}", g(w))
else
return ag("{\n%s%s}", g(w), x)
end
else
return "{}"
end
end
local t = {}
t.Serialize=function(u)
if c(u) ~= "table" then
error"invalid argument #1 to 'Serialize' (table expected)"
end
e(c(u) == "table", "")
return l(u)
end
t.FormatArguments=function(...)
return o(...)
end
t.FormatString=function(u)
if c(u) ~= "string" then
error"invalid argument #1 to 'FormatString' (string expected)"
end
return q(u)
end
t.UpdateConfig=function(u)
e(c(u) == "table", "invalid argument #1 to 'UpdateConfig' (table expected)")
ab.spaces = u.spaces or 4
ab.highlighting = u.highlighting
k = ah(" ", ab.spaces or 4)
end
return t
end a.cZ=function()local ab=a.cache.cZ if not ab then ab={c=aa()}a.cache.cZ=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
.RunService
local ad = a.j().Own
local ae = a.cY()
local af = a.cZ()
local ag = a.cX()
local ah = 80
local ai = 60
local aj = 30
local ak= {
Info = Color3.fromRGB(225, 225, 225),
Farm = Color3.fromRGB(140, 215, 140),
Boost = Color3.fromRGB(255, 200, 90),
Fight = Color3.fromRGB(255, 150, 130),
Warn = Color3.fromRGB(255, 230, 30),
Error = Color3.fromRGB(255, 80, 80),
}
local function al(...)	local b = select("#", ...)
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
local r = table.remove(h) or ag.CloneLogLabel()
k += 1
r.LayoutOrder = k
r.TextColor3 = ak[q.Kind]
r.Text = ae.Line(q)
r.Parent = c
table.insert(g, { Entry = q, Label = r })
if #g > ah then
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
if ae.Shown(f[s], i) then
table.insert(r, f[s])
if #r == ah then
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
local u, v = ae.Add(f, s, (os.date"%X"), t)
local w = ab.Log
if v then
table.insert(w, ae.Line(u))
while #w > ai do
table.remove(w, 1)
end
else
w[math.max(#w, 1)] = ae.Line(u)
end
if not b.Visible or not ae.Shown(u, i) then
return
end
local x = g[#g]
if not v and x and x.Entry == u then
x.Label.Text = ae.Line(u)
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
return ae.KindOf(if t then t.Name else nil)
end
local function t()
table.clear(f)
q()
end
local function u()
local v = ab.Notify
local w = {}
for x, y in f do
if ae.Shown(y, i) then
table.insert(w, ae.Line(y))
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
local A = tostring(if type(y) == "table" then af.Serialize(y) else y)
local B = string.gsub(A, "</?font[^>]*>", ""):split"\n"
r("Info", table.concat(B, "\n", math.max(#B - aj + 1, 1)))
end
end
local function x(y, ...)
local A = al(...)
if j == A then
return
end
j = A
ab.StatusText = A
if b.Visible then
e.Text = `Now: {A}`
end
if not y then
r(s(), A)
end
end
local y, A = ad(r), ad(x)
return {
Clear = t,
Copy = u,
Refresh = ad(q),
SetFilter = v,
Log = function(...)
y(s(), al(...))
end,
Warn = function(...)
y("Warn", al(...))
end,
Error = function(...)
y("Error", al(...))
end,
Event = y,
Table = ad(w),
Status = A,
}
end
end a.c_=function()local ab=a.cache.c_ if not ab then ab={c=aa()}a.cache.c_=ab end return ab.c end end do local function aa()
local ab = a.bL()
local ac = a.cX()
local ad = a.c_()
local ae = a.b()
local af = ae.GuiService
a.cY()
local ah = 8
return function(ai, aj)
local ak = ac.CreateConsole()
local al = ak.Main
local b = Vector2.new(450, aj.AbsoluteSize.Y)
local c = ab(al, "Atlas Console", ai, b, Vector2.new(380, 180))
local d = ad(al, ak.Box, ak.Layout, ak.Status)
ak.CopyButton.Activated:Connect(d.Copy)
ak.ClearButton.Activated:Connect(d.Clear)
local function e(f)
for g, h in ak.FilterButtons do
h.BackgroundTransparency = if g == f then 0 else 0.7
end
d.SetFilter(f )
end
for f, g in ak.FilterButtons do
g.Activated:Connect(function()
e(f)
end)
end
e"All"
local function f()
if al.Visible then
al.Visible = false
else
local g = c.SetSize(c.GetExpandedSize().X, aj.AbsoluteSize.Y)
local h = g.X
local i = ai.AbsoluteSize
local j = aj.AbsolutePosition.X + aj.AbsoluteSize.X + ah
local k = math.clamp(j, ah, math.max(ah, i.X - h - ah))
al.Position = UDim2.fromOffset(k, aj.AbsolutePosition.Y + af:GetGuiInset().Y)
al.Visible = true
d.Refresh()
end
end
local g= {
Toggle = f,
Log = d.Log,
Warn = d.Warn,
Error = d.Error,
Table = d.Table,
Event = d.Event,
Status = d.Status,
}
al.Parent = ai
return g
end
end a.c0=function()local ab=a.cache.c0 if not ab then ab={c=aa()}a.cache.c0=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
.TweenService
local ae = a.bo()
local af = ae.AddCorner
local ag = ae.AddPadding
local ah = ae.AddListLayout
local ai = 95
local aj = 30
local ak = 23
local al
local b
local c
local d
local function e()
if al then
return al:Clone()
end
local f = (Instance.new"TextButton")
f.AutoButtonColor = false
f.BackgroundColor3 = Color3.new(1, 1, 1)
f.BackgroundTransparency = 0.96
f.BorderSizePixel = 0
f.Text = ""
f.Size = UDim2.new(1, 0, 0, 23)
af(f, 4)
local g = Instance.new"ImageLabel"
g.BackgroundTransparency = 1
g.Position = UDim2.fromOffset(6, 6)
g.Size = UDim2.fromOffset(12, 12)
g.Parent = f
local h = Instance.new"TextLabel"
h.BackgroundTransparency = 1
h.Font = Enum.Font.GothamBold
h.TextColor3 = Color3.fromRGB(237, 237, 237)
h.TextSize = 11.5
h.TextXAlignment = Enum.TextXAlignment.Left
h.Position = UDim2.fromOffset(22, 0)
h.Size = UDim2.new(1, -24, 1, 0)
h.Parent = f
al = f
return f:Clone()
end
local function f()
if b then
return b:Clone()
end
local g = (Instance.new"ScrollingFrame")
g.AutomaticCanvasSize = Enum.AutomaticSize.Y
g.BackgroundTransparency = 1
g.BorderSizePixel = 0
g.CanvasSize = UDim2.new()
g.ScrollBarThickness = 5
g.ScrollBarImageTransparency = 1
g.ScrollingDirection = Enum.ScrollingDirection.Y
g.VerticalScrollBarInset = Enum.ScrollBarInset.None
g.Position = UDim2.fromOffset(ai, aj)
g.Size = UDim2.new(1, -ai, 1, -aj)
ag(g, { Bottom = 5 })
local h = Instance.new"Frame"
h.BackgroundTransparency = 1
h.BorderSizePixel = 0
h.Size = UDim2.new(1, -5, 1, 0)
ah(h, 5)
h.Parent = g
b = g
return g:Clone()
end
local function g()
if c then
return c:Clone()
end
local h = Instance.new"Frame"
h.BackgroundTransparency = 1
h.BorderSizePixel = 0
h.ClipsDescendants = true
h.Position = UDim2.fromOffset(ai, aj)
h.Size = UDim2.new(1, -ai - 5, 0, ak)
h.Visible = false
ah(h, 4).FillDirection = Enum.FillDirection.Horizontal
c = h
return h:Clone()
end
local function h()
if d then
return d:Clone()
end
local i = Instance.new"TextButton"
i.Text = ""
i.AutoButtonColor = false
i.AutomaticSize = Enum.AutomaticSize.X
i.BackgroundColor3 = ae.FolderColor
i.BorderSizePixel = 0
i.Font = Enum.Font.GothamBold
i.TextColor3 = Color3.fromRGB(237, 237, 237)
i.TextSize = 12
i.Size = UDim2.fromOffset(0, ak)
af(i, 4)
ag(i, { Left = 9, Right = 9 })
d = i
return i:Clone()
end
local function i(j, k)
if not j.Parent then
return
end
ad:Create(j, ae.Tween16, {
BackgroundTransparency = k,
}):Play()
end
local function j(k, l, m)
k.Visible = m
k.Parent = if m then l else nil
end
return function(k, l, m, n, o)
local p = e()
p.TextLabel.Text = l
p.ImageLabel.Image = m or ""
p.Parent = k.TabButtons
local q = k.Tabs
local r = #q + 1
local s = if o then g() else nil
local t = if s then aj + ak + 4 else aj
if s then
s.Parent = k.Main
end
local u= {}
local v= {}
local w= {}
local x
local y = f()
y.Position = UDim2.fromOffset(ai, t)
y.Size = UDim2.new(1, -ai, 1, -t)
y.Visible = false
local A
if n then
local B = f()
B.Visible = false
A = B
end
k.Main.Destroying:Once(function()
y:Destroy()
if A then
A:Destroy()
end
end)
p.MouseEnter:Connect(function()
local B = ac.SelectedTab
if not B or B.Index ~= r then
i(p, 0.9)
end
end)
p.MouseLeave:Connect(function()
local B = ac.SelectedTab
if not B or B.Index ~= r then
i(p, 0.96)
end
end)
local function B(C)
if not A then
return
end
local D = C == true
local E = ai / 2
y.Size = if D
then UDim2.new(0.5, -E, 1, -t)
else UDim2.new(1, -ai, 1, -t)
A.Position = UDim2.new(0.5, E, 0, t)
A.Size = UDim2.new(0.5, -E, 1, -t)
j(A, k.Main, y.Visible and D)
for F, G in u do
G.SetLayout(D)
end
end
local function C(D)
if x == D then return end
x = D
for E, F in w do
local G = D == F
F.Button.BackgroundColor3 = if G then ae.ObjectLightColor else ae.FolderColor
F.Button.BackgroundTransparency = 0
for H, I in F.Folders do
I.SetFiltered(not G)
end
end
y.CanvasPosition = Vector2.new()
if A then
A.CanvasPosition = Vector2.new()
end
end
local function D()
for E, F in w do
if F.Button.Visible then
C(F)
return
end
end
C(nil)
end
local function E(F, G)
local H = h()
H.Text = F
H.Parent = s
local I= { Button = H, Folders = G }
table.insert(w, I)
H.MouseEnter:Connect(function()
if x ~= I then
ad:Create(H, ae.Tween16, {
BackgroundColor3 = ae.ObjectLightColor,
BackgroundTransparency = 0.3,
}):Play()
end
end)
H.MouseLeave:Connect(function()
if x ~= I then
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
if (not K and x == I) or (K and not x) then
D()
end
end
for K, L in G do
v[L] = I
L.SetFiltered(true)
L.OnAvailabilityChanged(J)
end
J()
H.Activated:Connect(function()
C(I)
end)
end
local function F(G)
local H = v[G]
if H and not G.IsHidden() then
C(H)
end
end
local function G(H)
if s then
s.Visible = H
end
if A then
j(A, k.Main, H and ac.Desktop == true)
end
j(y, k.Main, H)
i(p, if H then 0.85 else 0.96)
end
local function H()
local I = ac.SelectedTab
B(ac.Desktop)
if I then
if I.Index ~= r then
local J = q[I.Index]
if J then
J.SetVisible(false)
end
end
I.Name = l
I.Index = r
else
ac.SelectedTab = {
Name = l,
Index = r,
}
end
G(true)
end
if #q == 1 then H() end
p.Activated:Connect(H)
local I= {
Folders = u,
Button = p,
Left = y,
Right = A,
AddNavGroup = E,
SelectGroup = F,
SetVisible = G,
SetLayout = B,
Select = H,
}
B(ac.Desktop)
table.insert(q, I)
return I
end
end a.c1=function()local ab=a.cache.c1 if not ab then ab={c=aa()}a.cache.c1=ab end return ab.c end end do local function aa()
local ab = a.bo()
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
local b = Instance.new"TextButton"
b.Name = "Back"
b.AutoButtonColor = false
b.BackgroundTransparency = 1
b.Text = ""
b.Position = UDim2.new(1, -26, 0.5, -8)
b.Size = UDim2.fromOffset(16, 16)
b.Parent = ah
for c = 1, 2 do
local d = Instance.new"Frame"
d.Name = "Stroke"
d.AnchorPoint = Vector2.new(0.5, 0.5)
d.BackgroundColor3 = Color3.fromRGB(165, 170, 178)
d.BorderSizePixel = 0
d.Rotation = if c == 1 then 231 else 129
d.Position = UDim2.fromOffset(8, if c == 1 then 6 else 10)
d.Size = UDim2.fromOffset(6, 1)
d.Parent = b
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
end a.c2=function()local ab=a.cache.c2 if not ab then ab={c=aa()}a.cache.c2=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.k()
.Values
local ae = a.b()
.UserInputService
local af = a.h()
local ag = a.c1()
local ah = a.bV()
local ai = a.bo()
local aj = a.c2()
local ak = 50
local function al()
local b = ac.SelectedTab
return b ~= nil and b.Name == "Search"
end
return function(b)
local c = ag(b, "Search")
c.Button:Destroy()
local d = c.Left
local e = ah(c, "Search Results", d.Frame, nil, { Enabled = true })
local f = e.Box
local g = aj.CreateContents(f)
local h = g.TextLabel
local i = g.TextBox
local j= {}
local k= {}
local l= {}
local m
local n, o = "", 0
local p = 0
local function q(r)
local s = o
o = r
if s ~= 0 then
j[s].SelectionOutline.Enabled = false
end
if r ~= 0 then
local t = j[r]
t.SelectionOutline.Color = ai.MainColor()
t.SelectionOutline.Enabled = true
local u = d.AbsoluteWindowSize.Y
local v = t.AbsolutePosition.Y - d.AbsolutePosition.Y
local w = v + t.AbsoluteSize.Y
if v < 0 or w > u then
local x = if v < 0 or t.AbsoluteSize.Y >= u then v else w - u
local y = math.max(0, d.AbsoluteCanvasSize.Y - u)
local A = d.CanvasPosition
d.CanvasPosition = Vector2.new(A.X, math.clamp(A.Y + x, 0, y))
end
end
end
local function r(s)
local t = k[s]
if t and t.IsAvailable() then
i:ReleaseFocus()
t.NavigateTo()
end
end
local function s()
q(0)
d.CanvasPosition = Vector2.new()
local t = p
p = 0
if n == "" then
h.Text = "Search settings by name or section"
else
local u = 0
for v, w in l do
if not w.IsAvailable() or not w.SearchText:find(n, 1, true) then
continue
end
u += 1
if u > ak then
continue
end
p = u
local x = p
local y = j[x]
if not y then
local A = aj.CloneResult()
y = A
A.LayoutOrder = x + 2
A.Parent = f
j[x] = A
local function B()
r(x)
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
if k[x] ~= w then
k[x] = w
y.Visible = true
y.Path.Text = w.Path
y.Title.Text = w.Title
end
local A = w.ID
local B = if A then ad[A] else nil
if B == nil then
y.Value.Text = w.Kind
elseif type(B) == "boolean" then
y.Value.Text = if B then "On" else "Off"
elseif type(B) == "table" then
local C = {}
for D, E in B do
if E then
table.insert(C, D)
end
end
table.sort(C)
y.Value.Text = if #C > 0 then table.concat(C, ", ") else "None"
else
y.Value.Text = tostring(B)
end
end
h.Text = if p == 0
then "No matching pages or settings"
elseif u > p then `{p} of {u} result(s)`
else `{u} result(s) across the menu`
end
for u = p + 1, t do
j[u].Visible = false
k[u] = nil
end
end
local function t()
i:ReleaseFocus()
if al() and m then
local u = m
m = nil
u.Select()
end
end
i.FocusLost:Connect(function(u)
local v = if o == 0 then 1 else o
q(0)
if u and al() then
r(v)
end
end)
af.Add("search_navigation", ae.InputBegan:Connect(function(u)
if u.KeyCode == Enum.KeyCode.Tab and al() and i:IsFocused() then
local v = p
if v > 0 then
local w = ae:IsKeyDown(Enum.KeyCode.LeftShift)
or ae:IsKeyDown(Enum.KeyCode.RightShift)
if w then
q(if o <= 1 then v else o - 1)
else
q(o % v + 1)
end
end
end
end))
i:GetPropertyChangedSignal"Text":Connect(function()
local u = i.Text
local v, w = u:gsub("\t", "")
if w > 0 then
local x = i.CursorPosition
i.Text = v
if x > 0 then
local y, A =u:sub(1, x - 1):gsub("\t", "")
i.CursorPosition = x - A
end
end
local x = string.lower(v:match"^%s*(.-)%s*$"or "")
if x ~= n then
n = x
s()
end
end)
local function u()
if al() then
t()
else
local v = ac.SelectedTab
m = if v then b.Tabs[v.Index] else nil
c.Select()
i.Text = ""
i:CaptureFocus()
end
end
local function v(w)
l = w
s()
end
return {
TextBox = i,
IsOpen = al,
Close = t,
Toggle = u,
SetItems = v,
}
end
end a.c3=function()local ab=a.cache.c3 if not ab then ab={c=aa()}a.cache.c3=ab end return ab.c end end do local function aa()
local ab = a.cU()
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
al,
b
)
ai.AnchorPoint = Vector2.zero
local function c(d)
local e = ah.AbsoluteSize
local f = ai.Size
local g = af[aj]
local h = if d then 1 elseif type(g) == "table" and type(g[1]) == "number" then g[1] else ak
local i = if type(g) == "table" and type(g[2]) == "number" then g[2] else al
local j, k = ab.Clamp({
X = h * e.X - f.X.Offset / 2,
Y = i * e.Y,
Width = f.X.Offset,
Height = f.Y.Offset,
}, e.X, e.Y)
ai.Position = UDim2.fromOffset(j, k)
end
local d = Instance.new"UIDragDetector"
d.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
d.Parent = ai
local e
local f
local g = false
local function h(i)
local j, k = e, f
if not j or not k then
return
end
local l = i - j
g = g or l.Magnitude >= ae
if not g then
return
end
local m, n = ah.AbsoluteSize, ai.Size
local o, p = ab.Clamp({
X = k.X.Offset + l.X,
Y = k.Y.Offset + l.Y,
Width = n.X.Offset,
Height = n.Y.Offset,
}, m.X, m.Y)
ai.Position = UDim2.fromOffset(o, p)
end
d.DragStart:Connect(function(i)
e, f, g = i, ai.Position, false
end)
d.DragContinue:Connect(h)
d.DragEnd:Connect(function(i)
h(i)
if g then
local j = ah.AbsoluteSize
local k = ai.Position.X.Offset + ai.Size.X.Offset / 2
af[aj] = { k / j.X, ai.Position.Y.Offset / j.Y }
ag()
elseif e and b then
b()
end
e, f = nil, nil
end)
c()
ah:GetPropertyChangedSignal"AbsoluteSize":Connect(function()
c()
end)
return c
end
end a.c4=function()local ab=a.cache.c4 if not ab then ab={c=aa()}a.cache.c4=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
local ad = a.X()
local ae = a.az()
local af = a.c4()
local ag = a.cU()
local ah = a.bo()
local ai = Color3.fromRGB(200, 60, 60)
local aj = Color3.fromRGB(50, 160, 80)
return function(ak, al)
local b = Instance.new"Frame"
b.BackgroundColor3 = ah.BackgroundColor
b.BackgroundTransparency = 0.15
b.BorderSizePixel = 0
b.Size = UDim2.fromOffset(230, 44)
b.Visible = false
ah.AddCorner(b, 6)
local function c(d, e)
local f = Instance.new"TextLabel"
f.BackgroundTransparency = 1
f.Font = Enum.Font.GothamMedium
f.TextColor3 = Color3.new(1, 1, 1)
f.TextSize = e
f.TextTruncate = Enum.TextTruncate.AtEnd
f.TextXAlignment = Enum.TextXAlignment.Left
f.Position = UDim2.fromOffset(8, d)
f.Size = UDim2.new(1, -66, 0, 16)
f.Text = ""
f.Parent = b
return f
end
local d = c(5, 12)
local e = c(23, 11)
local f = Instance.new"TextButton"
f.Text = ""
f.AnchorPoint = Vector2.new(1, 0.5)
f.BorderSizePixel = 0
f.Font = Enum.Font.GothamBold
f.Position = UDim2.new(1, -6, 0.5, 0)
f.Size = UDim2.fromOffset(46, 32)
f.TextColor3 = Color3.new(1, 1, 1)
f.TextSize = 12
ah.AddCorner(f, 5)
f.Parent = b
f.Activated:Connect(function()
local g = ac.State.autofarm
ac.Set("autofarm", not g)
if g then
ab.Context.Cancelled = true
ab.Humanoid:Move(Vector3.zero, false)
end
end)
b.Parent = ak
local g = af(ak, b, "status", 1, 0.24)
local h, i = false, false
local function j()
local k = if al.Visible then al.Position.X.Offset + al.AbsoluteSize.X else nil
local l = ag.StatusWidth(ak.AbsoluteSize.X, k)
b.Visible = h and l ~= nil
if l and (math.abs(b.Size.X.Offset - l) > 1 or i ~= (k ~= nil)) then
i = k ~= nil
b.Size = UDim2.fromOffset(l, b.Size.Y.Offset)
g(i)
end
end
local function k()
j()
local l = ac.State.autofarm
d.Text = if l then ab.StatusText or "Starting" else "Stopped"
e.Text = `{ae.Rate or "0"}/h, session {ae.Gain or "0"}`
f.Text = if l then "Stop" else "Start"
f.BackgroundColor3 = if l then ai else aj
end
return function(l)
h = l
j()
if not l then
ad.Cancel"status_overlay"
elseif not ad.Get"status_overlay"then
ad.Add("status_overlay", function()
while true do
k()
task.wait(0.5)
end
end)
end
end
end
end a.c5=function()local ab=a.cache.c5 if not ab then ab={c=aa()}a.cache.c5=ab end return ab.c end end do local function aa()
local ab = a.c4()
local ac = a.bo()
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
end a.c6=function()local ab=a.cache.c6 if not ab then ab={c=aa()}a.cache.c6=ab end return ab.c end end do local function aa()
local ab = a.b()
.TweenService
local ac = a.bo()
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
end a.c7=function()local ab=a.cache.c7 if not ab then ab={c=aa()}a.cache.c7=ab end return ab.c end end do local function aa()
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
end a.c8=function()local ab=a.cache.c8 if not ab then ab={c=aa()}a.cache.c8=ab end return ab.c end end do local function aa()
local ab = a.k()
local ac = a.bo()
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
return function(ak, al)
local b = Instance.new"Frame"
b.BackgroundTransparency = 1
b.Size = UDim2.new(1, -6, 0, ae * (af + ag) + ah)
local c= {}
for d = 1, ad do
for e = 1, ae do
local f = Instance.new"TextLabel"
f.BackgroundColor3 = ai.Locked
f.BorderSizePixel = 0
f.Font = Enum.Font.GothamMedium
f.Text = ""
f.TextColor3 = Color3.new(1, 1, 1)
f.TextSize = 10
f.TextTruncate = Enum.TextTruncate.AtEnd
local g = (ae - e) * (af + ag) + (if d % 2 == 0 then 0 else ah)
f.Position = UDim2.new((d - 1) / ad, 1, 0, g + 1)
f.Size = UDim2.new(1 / ad, -ag - 1, 0, af - 1)
ac.AddCorner(f, 4)
local h = Instance.new"UIStroke"
h.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
h.Thickness = 1.5
h.Enabled = false
h.Parent = f
f.Parent = b
c[d * 100 + e] = { Label = f, Stroke = h }
end
end
ab.GetEvents(al).Update = function(d)
if type(d) ~= "table" then
return
end
for e, f in c do
local g= d[e]
f.Label.Text = if g then g.Text else ""
f.Label.BackgroundColor3 = ai[if g then g.Color else "Locked"] or ai.White
local h = if g and g.Mark then aj[g.Mark] else nil
f.Stroke.Enabled = h ~= nil
if h then
f.Stroke.Color = h
end
end
end
b.Parent = ak
return b
end
end a.c9=function()local ab=a.cache.c9 if not ab then ab={c=aa()}a.cache.c9=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.bo()
local ae = 60
local af = 70
local ag = Color3.fromRGB(170, 48, 40)
local ah = Color3.fromRGB(255, 176, 46)
return function(ai, aj)
local ak = Instance.new"Frame"
ak.BackgroundColor3 = ad.ObjectColor
ak.BorderSizePixel = 0
ak.Size = UDim2.new(1, -15, 0, af)
ad.AddCorner(ak, 4)
local al= {}
for b = 1, ae do
local c = Instance.new"Frame"
c.AnchorPoint = Vector2.new(0, 1)
c.BackgroundColor3 = ag
c.BorderSizePixel = 0
c.Position = UDim2.new((b - 1) / ae, 1, 1, -3)
c.Size = UDim2.new()
c.Parent = ak
al[b] = c
end
ac.GetEvents(aj).Update = function(b)
if type(b) ~= "table" then
return
end
local c= b
local d = ae - #c
for e, f in al do
local g= c[e - d]
f.Visible = g ~= nil
if g then
f.BackgroundColor3 = if g.Boost then ah else ag
f.Size = UDim2.new(1 / ae, -1, 0, math.max(math.round(g.Height * (af - 8)), 1))
end
end
end
ak.Parent = ai
return ak
end
end a.da=function()local ab=a.cache.da if not ab then ab={c=aa()}a.cache.da=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.bR()
local ae = a.bo()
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
b,
c
)
local d = ah()
local e = d.TextBox
local f = if c then c.Width else nil
local g = if c then c.Number else nil
local h = if c then c.Clear else nil
if f then
d.Size = UDim2.fromOffset(f, 20)
end
local i = if al == nil then "" else tostring(al)
local function j(k)
e.Text = if k then i elseif i == "" then aj else `{aj}: {i}`
end
j(false)
e.Focused:Connect(function() j(true) end)
e.FocusLost:Connect(function()
local k = if g then tonumber(e.Text) else e.Text
if k then
i = tostring(k)
if b then
b(ak, k)
end
end
if h then i = "" end
j(false)
end)
ac.BindUpdate(d, ak, function(k)
if h then
return
end
if k == nil then
i = ""
elseif g then
local l = tonumber(k)
i = if l then tostring(l) else ""
else
i = tostring(k)
end
j(e:IsFocused())
end)
local k = d
if c and c.Indent then
k = Instance.new"Frame"
k.BackgroundTransparency = 1
k.Size = if f then UDim2.fromOffset(f + 22, 20) else d.Size
local l = Instance.new"ImageLabel"
l.BackgroundTransparency = 1
l.Image = ae.IndentIcon
l.Position = UDim2.fromOffset(5, 4)
l.Size = UDim2.fromOffset(12, 12)
l.Parent = k
d.Position = UDim2.fromOffset(22, 0)
d.Size = UDim2.new(1, -22, 1, 0)
d.Parent = k
end
ad.Bind(k, c and c.ShowIf)
k.Parent = ai
return k
end
end a.db=function()local ab=a.cache.db if not ab then ab={c=aa()}a.cache.db=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.b()
local ae = ad.TextService
local af = ad.TweenService
local ag = a.bQ()
local ah = a.bR()
local ai = a.bo()
local aj = ai.AddCorner
local ak = "rbxassetid://266543268"
local al
return function(b, c, d, e)
if not al then
local f = Instance.new"TextButton"
f.Text = ""
al = f
f.AutoButtonColor = false
f.BorderSizePixel = 0
f.ClipsDescendants = true
f.Font = Enum.Font.GothamBold
f.TextColor3 = Color3.new(1, 1, 1)
f.TextSize = 13
f.Size = UDim2.fromOffset(91, 20)
aj(f, 4)
end
local f = al:Clone()
local g = if e then e.Color else nil
if g then
f.BackgroundColor3 = g
else
ai.BindMainColor(f)
end
f.Text = c
local h = if e then e.Confirm else nil
local i = if h then ag(c, h) else nil
local j = ae:GetTextSize(c, 13, Enum.Font.GothamBold, Vector2.new(300, 0)).X + 20
f.Size = UDim2.fromOffset(j, 20)
if e and e.Big then
f.Size = UDim2.new(1, -12, 0, 34)
f.TextSize = 15
end
f.Activated:Connect(function()
local k = Instance.new"ImageLabel"
k.BackgroundTransparency = 1
k.ImageTransparency = 0.5
k.Image = ak
k.Parent = f
local l = ad.UserInputService:GetMouseLocation()
k.Position = UDim2.fromOffset(l.X - k.AbsolutePosition.X, l.Y - k.AbsolutePosition.Y)
local m = f.AbsoluteSize.X * 1.5
local n = af:Create(k, ai.Tween16, {
Size = UDim2.fromOffset(m, m),
Position = UDim2.new(0.5, -m / 2, 0.5, -m / 2),
ImageTransparency = 1,
})
n.Completed:Once(function() k:Destroy() end)
n:Play()
if d and (not i or i()) then
ac.RunAction(d)
end
end)
ah.Bind(f, e and e.ShowIf)
f.Parent = b
return f
end
end a.dc=function()local ab=a.cache.dc if not ab then ab={c=aa()}a.cache.dc=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.b()
local ae = ad.GuiService
local af = a.bM()
local ag = a.dc()
local ah = a.bN()
local ai = a.bY()
local aj = a.c8()
local ak = a.db()
local al = a.bR()
local b = a.bo()
local c = b.OriginalColor
local d
local function e(f)
return string.format("%d, %d, %d", math.round(f.R * 255), math.round(f.G * 255), math.round(f.B * 255))
end
local function f()
if not d then
local g = Instance.new"Frame"
d = g
g.BackgroundTransparency = 1
g.BorderSizePixel = 0
g.Size = UDim2.fromOffset(180, 180)
local h = Instance.new"UIDragDetector"
h.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
h.Parent = g
local i = Instance.new"ImageLabel"
i.BackgroundTransparency = 1
i.Image = "rbxassetid://102199950536953"
i.Size = UDim2.fromScale(1, 1)
i.Parent = g
local j = Instance.new"ImageLabel"
j.AnchorPoint = Vector2.new(0.5, 0.5)
j.BackgroundTransparency = 1
j.Image = "rbxassetid://93079291196574"
j.Size = UDim2.fromOffset(20, 20)
j.Parent = i
end
return (d
):Clone()
end
return function(
g,
h,
i,
j,
k,
l,
m
)
local n, o = pcall(Color3.fromHex, k)
local p = if n then o else b.MainColor()
local q = ag(h, i)
al.Bind(q, m and m.ShowIf)
local r
local s
local t = p
local u, v, w = p:ToHSV()
local x = `colorpicker:{j}:brightness`
local y = `colorpicker:{j}:hex`
local A = `colorpicker:{j}:rgb`
q.Activated:Connect(function()
if s then
s:Destroy()
s = nil
r = nil
return
end
local B = ah(g.Screen, g.Main, "Color Picker")
s = B.Instance
B.Box.TextBox:Destroy()
aj(B.Box, 10)
B.Instance.Destroying:Once(function()
s = nil
r = nil
end)
local C = ae:GetGuiInset()
local D
local E
local F = f()
local G = F.ImageLabel.ImageLabel
F.Parent = B.Box
local H = ai(B.Box, "", x, 0, 1, w, function(H, I)
if r then
r(u, v, I, true)
end
end, { Step = 0.01, NoTextBox = true })
local I = ac.GetUpdateEvent(x)
H.BackgroundColor3 = Color3.new(1, 1, 1)
for J, K in H:GetChildren() do
if K:IsA"GuiObject"and K.Name ~= "Drag" then
K.Visible = false
end
end
ak(B.Box, "Hex", y, "", function(J, K)
if r and type(K) == "string" then
local L, M = pcall(Color3.fromHex, K)
if L then
local N, O, P = M:ToHSV()
r(N, O, P, true)
else
D(`#{t:ToHex()}`)
end
end
end)
ak(B.Box, "RGB", A, "", function(J, K)
if r and type(K) == "string" then
local L, M, N = K:match"^(%d+),%s*(%d+),%s*(%d+)$"
L, M, N = tonumber(L), tonumber(M), tonumber(N)
if L and M and N and L <= 255 and M <= 255 and N <= 255 then
local O = Color3.fromRGB(L, M, N)
local P, Q, R = O:ToHSV()
r(P, Q, R, true)
else
E(e(t))
end
end
end)
D = ac.GetUpdateEvent(y)
E = ac.GetUpdateEvent(A)
ac.Events[x] = nil
ac.Events[y] = nil
ac.Events[A] = nil
local J = Instance.new"ImageLabel"
J.AnchorPoint = Vector2.new(0.5, 0.5)
J.BackgroundTransparency = 1
J.Image = "rbxassetid://15702060640"
J.Size = UDim2.fromOffset(20, 20)
J.Parent = H
local K = Instance.new"UIGradient"
K.Parent = H
r = function(L, M, N, O)
u, v, w = L, M, N
local P = Color3.fromHSV(L, M, N)
t = P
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
E(e(P))
if O and l then
l(j, S)
end
end
F.UIDragDetector.DragContinue:Connect(function(L)
if r then
local M = (L - C - F.AbsolutePosition) / F.AbsoluteSize - Vector2.new(0.5, 0.5)
local N = M * Vector2.new(1, -1)
local O = (math.atan2(N.Y, N.X) + math.pi) / (2 * math.pi)
local P = math.min(N.Magnitude * 2, 1)
r(O, P, w, true)
end
end)
r(u, v, w)
local L = af(B.Bar, "Reset", UDim2.new(1, -155, 0, 3.5))
L.Activated:Connect(function()
if r then
local M, N, O = c:ToHSV()
r(M, N, O, true)
end
end)
end)
ac.GetEvents(j).Update = function(B)
if type(B) == "string" then
local C, D = pcall(Color3.fromHex, B)
if C and D:ToHex() ~= t:ToHex() then
t = D
u, v, w = D:ToHSV()
if r then
r(u, v, w)
end
end
end
end
return q
end
end a.dd=function()local ab=a.cache.dd if not ab then ab={c=aa()}a.cache.dd=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
local ad = a.bo()
local ae = a.c7()
local af = a.c1()
local ag = a.bV()
local ah = a.c8()
local ai = a.c9()
local aj = a.da()
local ak = a.bZ()
local al = a.bS()
local b = a.b7()
local c = a.bY()
local d = a.db()
local e = a.dc()
local f = a.dd()
local function g(h, i, j)
ac.Set(h, i, j)
end
local function h(
i,
j,
k,
l,
m,
n,
o
)
local function p()
return m.Visible and not o.IsHidden()
end
local function q()
n.Select()
n.SelectGroup(o)
o.SetOpen(true)
task.delay(0.12, function()
local r = m.Parent
while r and not r:IsA"ScrollingFrame"do
r = r.Parent
end
if not r or not r:IsA"ScrollingFrame"then
return
end
local s = m.AbsolutePosition.Y - r.AbsolutePosition.Y + r.CanvasPosition.Y - 12
local t = math.max(0, r.AbsoluteCanvasSize.Y - r.AbsoluteWindowSize.Y)
r.CanvasPosition = Vector2.new(0, math.clamp(s, 0, t))
ae(m)
end)
end
return {
Title = i,
Path = j,
Kind = k,
ID = l,
SearchText = string.lower(`{i}{l or ""}`),
IsAvailable = p,
NavigateTo = q,
}
end
return function(i, j)
local k = {}
for l, m in j do
local n = false
local o = false
local p= {}
local q= {}
for r, s in m.Children do
if s.Kind == "navbar" then
n = true
q[s] = {}
for t, u in s.Children do
table.insert(p, {
Data = u,
Group = s,
})
end
else
table.insert(p, {
Data = s,
})
end
end
for r, s in p do
local t = s.Data.Options
if t and t.Right then
o = true
break
end
end
local r = af(i, m.Title, m.Icon, o, n)
for s, t in p do
local u = t.Data
local v = t.Group
local w = ag(
r,
u.Title,
r.Left.Frame,
if r.Right then r.Right.Frame else nil,
u.Options
)
if v then
table.insert(q[v], w)
end
if not u.Children then
continue
end
local x = if v and v.Title ~= u.Title
then `{m.Title} / {v.Title} / {u.Title}`
else `{m.Title} / {u.Title}`
for y, A in u.Children do
local B
local C
if A.Kind == "label" then
ak(w.Box, A.Text, A.ID, A.Options)
continue
elseif A.Kind == "space" then
ah(w.Box, A.Height)
continue
elseif A.Kind == "hivemap" then
ai(w.Box, A.ID)
continue
elseif A.Kind == "graph" then
aj(w.Box, A.ID)
continue
elseif A.Kind == "button" then
B = e(w.Box, A.Title, A.ID, A.Options)
C = "Button"
elseif A.Kind == "switch" then
local D = ac.Values[A.ID]
local E = if type(D) == "boolean" then D else A.Default
B = al(w.Box, A.Title, A.ID, E, g, A.Options)
C = "Switch"
elseif A.Kind == "dropdown" then
local D = ac.Values[A.ID]
local E = if D ~= nil then D else A.Default
local F = A.Options
local G = if F and F.Clear then ac.RunAction else g
local H
H = b(
w.Box,
A.Title,
A.ID,
A.Values,
E,
G,
F,
function(I)
w.SetChildHeight(H, I)
end
)
B = H
C = "Dropdown"
elseif A.Kind == "slider" then
C = "Slider"
local D = ac.Values[A.ID]
local E = if type(D) == "number"
and D <= A.Max
and D >= A.Min
then D
else (A.Default or A.Min)
B = c(
w.Box,
A.Title,
A.ID,
A.Min,
A.Max,
E,
g,
A.Options
)
elseif A.Kind == "textbox" then
local D = ac.Values[A.ID]
local E = if D ~= nil then D else A.Default
local F = A.Options
local G= if F and F.Clear
then ac.RunAction
else g
B = d(w.Box, A.Title, A.ID, E, G, F)
C = "TextBox"
elseif A.Kind == "colorpicker" then
local D = ac.Values[A.ID]
local E = if type(D) ~= "string"
then (A.Default or `#{ad.OriginalColor:ToHex()}`)
else D
B = f(i, w.Box, A.Title, A.ID, E, g, A.Options)
C = "ColorPicker"
else
warn(`Unknown item kind: {A.Kind}`)
continue
end
table.insert(k, h(A.Title, x, C, A.ID, B, r, w))
end
end
for s, t in m.Children do
if t.Kind == "navbar" then
r.AddNavGroup(t.Title, q[t])
end
end
end
return k
end
end a.de=function()local ab=a.cache.de if not ab then ab={c=aa()}a.cache.de=ab end return ab.c end end do local function aa()a.g()
local ac = a.j().Own
local ad = a.i()
local ae = a.b()
local af = ae.CoreGui
local ag = ae.UserInputService
local ah = ae.WaitWhile
local ai = a.h()
local aj = a.X()
local ak = a.E().List
local al = a.br()
.Close
local b = a.cU()
local c = a.bo()
local d = c.AddCorner
local e = c.AddPadding
local f = c.AddListLayout
local g = a.bM()
local h = a.cW()
local i = a.c0()
local j = a.c3()
local k = a.c5()
local l = a.bJ()
local m = a.c6()
local n = a.bL()
local o = a.de()
return function(p)	if _G.atlas then
_G.atlas:Destroy()
ah(function()
return _G.atlas ~= nil
end, 3)
end
local q = Instance.new"ScreenGui"
q.DisplayOrder = -1
q.ScreenInsets = Enum.ScreenInsets.None
local r = pcall(function()
q.Parent = if gethui then gethui() else af
end)
if not r or not q.Parent then
q.ResetOnSpawn = false
q.Parent = ae.LocalPlayer.PlayerGui
end
_G.atlas = q
local s = Vector2.new(b.WindowSize(q.AbsoluteSize.X, q.AbsoluteSize.Y))
ad.Desktop = b.TwoColumns(s.X, s.Y)
local t= {}
local u = (Instance.new"Frame")
u.Active = true
u.BackgroundColor3 = c.BackgroundColor
u.BorderSizePixel = 0
u.ClipsDescendants = true
d(u, 5)
u.Parent = q
ad.Window = u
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
local A = b.TwoColumns(y.X, y.Y)
if A ~= ad.Desktop then
ad.Desktop = A
local B = ad.SelectedTab
local C = if B then t[B.Index] else nil
if C then
C.SetLayout(A)
end
end
end
local y = n(u, p, q, s, Vector2.new(450, 280), {
OnSizeChanged = x,
})
local A = y.Bar
local B = A.TextLabel
local function C(D)
local E = if D and D:match"%S"then D else nil
B.Text = E or p
end
local D
local function E(F)
if D then
D:Destroy()
D = nil
end
local G = if F then string.match(F, "%d%d%d%d+") else nil
if not G then
return
end
local H = Instance.new"ImageLabel"
H.BackgroundTransparency = 1
H.Image = `rbxassetid://{G}`
H.ImageColor3 = Color3.fromRGB(150, 150, 150)
H.ImageTransparency = 0.55
H.ScaleType = Enum.ScaleType.Crop
H.Size = UDim2.fromScale(1, 1)
H.ZIndex = 0
d(H, 5)
H.Parent = u
D = H
end
local F, G = q.AbsoluteSize, y.GetExpandedSize()
u.Position = UDim2.fromOffset(b.WindowPosition(F.X, F.Y, G.X, G.Y))
local H = m(q, u)
local I = k(q, u)
ad.Notify = ac(h(q))
local J
local K = i(q, u)
local L = g(A, "Console", UDim2.new(1, -90, 0.1, 0))
L.Activated:Connect(K.Toggle)
ad.Console = K
ai.Add("keybinds", ag.InputBegan:Connect(function(M)
if M.KeyCode == Enum.KeyCode.Semicolon then
if ag:GetFocusedTextBox() then
return
end
u.Visible = not u.Visible
return
end
if J then
if M.KeyCode == Enum.KeyCode.Escape and J.IsOpen() then
J.Close()
return
end
if M.KeyCode == Enum.KeyCode.F and (
ag:IsKeyDown(Enum.KeyCode.LeftControl)
or ag:IsKeyDown(Enum.KeyCode.RightControl)
) then
local N = ag:GetFocusedTextBox()
if not N or N == J.TextBox then
u.Visible = true
y.SetCollapsed(false)
J.Toggle()
end
end
end
end))
q.Destroying:Connect(function()
ad.Active = false
l.Restore()
al()
ai.DisconnectAll()
aj.CancelAll()
local M = ad.Gyro
local N = ad.Root
if M then
M:Destroy()
ad.Gyro = nil
end
ah(function()
return N.AssemblyLinearVelocity.Magnitude > 0.1
end, 2)
for O in ak do
restorefunction(O)
end
if _G.atlas == q then
_G.atlas = nil
end
end)
local M= function(M, N)
J = j(M)
local O = g(A, "Search", UDim2.new(1, -155, 0.1, 0))
O.Activated:Connect(J.Toggle)
local P = o(M, N)
J.SetItems(P)
end
return {
Screen = q,
Main = u,
TabButtons = w,
Tabs = t,
SetTitle = C,
SetBackground = E,
SetMobileToggle = H,
SetScale = y.SetScale,
SetStatusOverlay = I,
Load = M,
}
end
end a.df=function()local ab=a.cache.df if not ab then ab={c=aa()}a.cache.df=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.b()
local ad = ac.RunService
local ae = ac.LocalPlayer
local af = ac.WaitWhile
local ag = a.m()
.Button
local ah = a.a8().Move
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
if ab.Humanoid.Health == 0 then
ae.CharacterAdded:Wait()
task.wait(1)
end
table.clear(ab.Context)
local b = ak.Platform.Value
if b and ah(ak.patharrow.Base.Position, `Hive{aj}`) then
local c, d = ag("Hives", true, ae, b)
if c == "Claim Hive" and d ~= "Red" then
ag("Hives", nil, ae, b)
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
local ak, al, b = 6, 1, -1
if aj then
ak, al, b = 1, 6, 1
end
while not ae:FindFirstChild"Honeycomb"and ad.Heartbeat:Wait() do
if aj and ai(aj) then
break
end
for c = ak, al, b do
if ae:FindFirstChild"Honeycomb"or ai(c) then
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
end a.dg=function()local ab=a.cache.dg if not ab then ab={c=aa()}a.cache.dg=ab end return ab.c end end do local function aa()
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
end a.dh=function()local ab=a.cache.dh if not ab then ab={c=aa()}a.cache.dh=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.State
local ad = a.E().Items
local ae = a.i()
local af = ae.Context
local ag = a.L()
local ah = ag.EnabledTasks
local ai = a.b()
.LocalPlayer
local aj = a.h()
local ak = a.dh()
local al = a.n()
.Find
local b = ad.Mob
local c= {}
local d= {
["Coconut Crab (Lvl 12)"] = "CocoCrab",
["King Beetle (Lvl 7)"] = "KingBeetle",
["Stump Snail (Lvl 6)"] = "StumpSnail",
["Tunnel Bear (Lvl 9)"] = "TunnelBear",
}
local e= {
Stick = ad.StickBug,
Snowbear = ad.Snowbear,
["Windy Bee"] = ad.WindyMob,
["Commando Chick"] = ad.Commando,
}
local function f(g)	for h, i in e do
if string.find(g, h, 1, true) then
return i
end
end
return nil
end
local function g(h, i)
ad[h] = i
if h == "StumpSnail" then
ah.avoidsnail = if i then true else nil
end
end
local function h(i)
if not i:IsA"Model"then
return
end
local j = i.Name
if j == "Mondo Chick (Lvl 8)" then
ad.Mondo = i
ah.avoidmondo = true
if ae.Task1 and ah.mondo then
af.Cancelled = true
elseif ae.Task2 then
af.Cancelled2 = true
end
return
end
local k = d[j]
if k then
local l = i:WaitForChild("Target", 2)
if not l or not l:IsA"ObjectValue"or not i.Parent or not ae.Active then
return
end
if l.Value == ai then
c[i] = k
g(k, i)
end
return
end
local l = f(j)
if l then
l[i] = true
return
end
local m = string.find(j, "Vicious", 1, true) ~= nil
local n = not m and string.find(j, "Aphid", 1, true) ~= nil
if m or n then
if n and not ac.aphid then
return
end
local o = i:WaitForChild("HumanoidRootPart", 2)
if not o or not o:IsA"BasePart"or not i.Parent or not ae.Active then
return
end
local p = al(o.Position)
if not p then
return
end
if m then
ad.Vicious = {
Instance = i,
Gifted = string.find(j, "Gifted Vicious", 1, true) ~= nil,
Lvl = tonumber(string.match(j, "%d+")) or 1,
Field = p,
Root = o,
}
ah.avoidvicious = true
else
ad.Aphid[i] = { Field = p, Root = o }
ah.avoidaphid = true
end
else
b[i] = true
local o = ae.Task1
if o and o.Name == "ants" then
af.Cancelled2 = true
end
if
ac.avoid_mobs and ak(j)
then
local p = i:WaitForChild("Target", 2)
if p and p:IsA"ObjectValue"and i.Parent and ae.Active then
local q = p.Value
if q and q.Name == ai.Name then
ag.Cancel("avoidmobs", true, ae.Task2, "Cancelled2")
end
end
end
end
end
local function i(j)
local k = c[j]
local l = ad.Vicious
if k then
c[j] = nil
g(k, nil)
elseif ad.Mondo == j then
ad.Mondo = nil
ah.avoidmondo = nil
elseif l and l.Instance == j then
ad.Vicious = nil
ah.avoidvicious = nil
elseif ad.Aphid[j] then
ad.Aphid[j] = nil
if not next(ad.Aphid) then
ah.avoidaphid = nil
end
elseif b[j] then
b[j] = nil
elseif j:IsA"Model"then
local m = f(j.Name)
if m then
m[j] = nil
end
end
end
local j = workspace.Monsters
aj.Add("monsters1", j.ChildAdded:Connect(h))
aj.Add("monsters2", j.ChildRemoved:Connect(i))
for k, l in j:GetChildren() do
task.spawn(h, l)
end
return true
end a.di=function()local ab=a.cache.di if not ab then ab={c=aa()}a.cache.di=ab end return ab.c end end do local function aa()local ab = a.k()
.State
local ac = a.E().Items
local ad = a.h()
local ae = a.i()
local af = ae.Context
local ag = a.L()
local ah = ag.EnabledTasks
local ai = ag.Cancel
local aj = ag.CancelTask2
local ak = ac.Avoid
local al = ac.Guiding
local b = ac.Fuzzbomb
local c = os.clock
local d = task.delay
local e= {}
local f= {}
local g = c() - 10
local function h(i)
if not i:IsA"BasePart"and not i:IsA"Folder"then
return
end
local j = i.Name
if j == "WarningDisk" then
if i:IsA"BasePart"and not e[i] then
local k = i.Position
e[i] = k
f[k] = (f[k] or 0) + 1
local l = math.max(i.Size.X, i.Size.Z) * 0.5 + 4
ak[k] = math.max(ak[k] or 0, l)
local m = ac.Vicious
if m and ae.Task2 and ae.Root and (ae.Root.Position - i.Position).Magnitude < l + 12 then
af.Cancelled2 = true
elseif i.Size.X == 10 and ae.Status == "farm" then
local n = c()
if n - g > 1 then
g = n
af.Cancelled2 = true
end
end
end
elseif j == "Guiding Star" then
al[i] = {}
ai("guiding", ab.guiding, ae.Task1, "Cancelled", true)
elseif j == "DustBunnyInstance" and ab.fuzzbombs and i:IsA"BasePart"then
local k = i:WaitForChild("Plane", 2)
if k and k:IsA"BasePart"and i.Parent and ae.Active then
b[i] = {
Plane = k,
}
ah.fuzzbombs = true
aj"fuzzbombs"		end
end
end
local function i(j)
if not j:IsA"BasePart"and not j:IsA"Folder"then
return
end
local k = j.Name
if k == "WarningDisk" then
if j:IsA"BasePart"then
local l = e[j]
if not l then return end
e[j] = nil
d(2, function()
local m = (f[l] or 1) - 1
if m == 0 then
f[l], ak[l] = nil, nil
else
f[l] = m
end
end)
end
elseif k == "Guiding Star" then
al[j] = nil
elseif k == "DustBunnyInstance" then
b[j] = nil
end
end
local j = workspace.Particles
ad.Add("particles1", j.ChildAdded:Connect(h))
ad.Add("particles2", j.ChildRemoved:Connect(i))
for k, l in j:GetChildren() do
if l.Name == "WarningDisk" then h(l) end
end
return true
end a.dj=function()local ab=a.cache.dj if not ab then ab={c=aa()}a.cache.dj=ab end return ab.c end end do local function aa()
local ab = a.ag()
local ac = a.i()
local ad = a.m()
.Events
local ae = a.E()local af = ae.List
local ag = ae.Items
local ah = ab(ad.ReceiveAlert.OnClientEvent)
local ai
local function aj(ak, ...)
if ak == "The Gummy Bee wants Gumdrops" then
ag.GummyBee = os.clock()
task.spawn(function()
local al = ac.Root
local b = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local c = if b then b:FindFirstChild"Platform"else nil
if c and c:IsA"BasePart"then
while (al.Position - c.Position).Magnitude < 50 do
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
end a.dk=function()local ab=a.cache.dk if not ab then ab={c=aa()}a.cache.dk=ab end return ab.c end end do local function aa()
local ab = a.ag()
a.g()
local ad = a.k()
.State
local ae = a.E()local af = ae.List
local ag = ae.Items.KillTime
local ah = a.m()
.Events
local ai = ab(ah.ServerMonsterEvent.OnClientEvent)
local aj
local function ak(al, ...)
local b = al.Action
if b == "Kill" then
local c = al.Spawner
local d = al.KillTime
if c and d then
ag[c] = d
end
elseif b == "Damage" and ad.hide_main then
return
end
return aj(al, ...)
end
if ai then
aj = hookfunction(ai, newcclosure(ak))
af[ai] = true
end
return true
end a.dl=function()local ab=a.cache.dl if not ab then ab={c=aa()}a.cache.dl=ab end return ab.c end end do local function aa()
local ab = a.i()
.Context
local ac = a.E().List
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
end a.dm=function()local ab=a.cache.dm if not ab then ab={c=aa()}a.cache.dm=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
local ad = a.i()
local ae = a.L()
local af = a.E().Items.Lob
local ag = a.as()
local ah = a.ci()
local ai = a.ch()
local aj = ac.ReplicatedStorage
local ak = ag(aj:FindFirstChild"LobPath")
local al = 5
local b = 2
local c, d = 24, 12
local e= {}
for f, g in ai do
for h, i in g.Ids or {} do
e[i] = g.Name
end
end
local function f(g, h, i)
local j = g:FindFirstChild(h)
local k = if j then (j ).Texture else nil
local l = if type(k) == "string" then ah.AssetId(k) else nil
if l and not e[l] then
e[l] = i
end
end
e[1442725244] = "Bomb"
pcall(function()
local g = aj.Collectibles
local h = g:FindFirstChild"PollenBomb"
if h then
f(h, "Icon", "Bomb")
f(h, "IconPlus", "Bomb+")
end
for i, j in ai do
local k = g:FindFirstChild(j.Name)
if k then
f(k, "Icon", j.Name)
end
end
end)
local function g(
h,
i,
j,
k,
l,
m
)
local n= {}
local o = os.clock() - workspace:GetServerTimeNow()
local p = i
local function q(r, s, t)
table.insert(n, { At = r + o, X = s, Z = t })
end
for r = 1, c do
if p - i > d then
break
end
local s, t = ak.NextTurn(h, j, k, m > 0)
if not s then
q(p + h.TimeFloor, h.GoalX, h.GoalZ)
break
end
local u, v
if s == "Land" then
local w, x, y =ak.Rebound(h, j)
u, v = x, y
m -= 1
q(p + t, u.X, u.Z)
else
u, v = ak.Reflect(h, t, k, j)
if l then
l -= 1
if l <= 0 then
k = nil
end
end
end
p += t
h = ak.MakeFrom(u, v, h.Gravity, h.FloorY, h.TopY)
end
return n
end
local function h(i)
if type(i) ~= "table" then
return false
end
for j, k in { "MinX", "MaxX", "MinZ", "MaxZ" } do
if type(i[k]) ~= "number" then
return false
end
end
return true
end
local function i(j)
return if type(j) == "number" and j >= 1 then math.floor(j) else nil
end
local function j(k)
local l = if k and k > 0 then k elseif ak then ak.BALL_DIAMETER else 3.85
return l / 2
end
local function k(l, m)
local n = m[#m]
if not n then
return false
end
l.Landings = m
l.End = n.At + 0.5
return true
end
local function l(m)
local n, o = m.Start, m.Goal
local p = m.Icon
if typeof(n) ~= "Vector3" or typeof(o) ~= "Vector3" or type(p) ~= "string" then
return nil
end
local q = workspace:GetServerTimeNow()
local r = m.StartTime or q
local s = m.IconColor
local t= {
End = 0,
Pos = o,
Name = ah.Name(
e,
p,
if m.Item then true else nil,
if s then s.R else 1,
if s then s.B else 1
),
Radius = j(m.Size),
Walls = if h(m.Walls) then m.Walls else nil,
WallBounces = i(m.WallBounces),
Bounces = i(m.GroundBounces) or 0,
Floor = m.FloorY or n.Y - 3,
Top = m.TopY,
Landings = {},
}
if ak then
local u, v = pcall(function()
local u = ak.Make(n, o, t.Floor, m.TopY, m.PeakHeight, m.FlightTime)
t.Floor, t.Top = u.FloorY, u.TopY
return g(u, r, t.Radius, t.Walls, t.WallBounces, t.Bounces)
end)
if u then
return if k(t, v) then t else nil
end
end
local u = os.clock() + r + (m.FlightTime or b) - q
k(t, { { At = u, X = o.X, Z = o.Z } })
return t
end
local function m(n, o)
local p, q, r = o.Pos, o.Velocity, o.Gravity
if not ak or not p or not q or not r then
return true
end
local s = o.WallBounces
if type(s) == "number" then
n.WallBounces = i(s)
if not n.WallBounces then
n.Walls = nil
end
end
if type(o.GroundBounces) == "number" then
n.Bounces = i(o.GroundBounces) or 0
end
local t, u = pcall(function()
local t = ak.MakeFrom(p, q, r, o.FloorY or n.Floor, o.TopY or n.Top)
return g(
t,
o.StartTime or workspace:GetServerTimeNow(),
n.Radius,
n.Walls,
n.WallBounces,
n.Bounces
)
end)
return not t or k(n, u)
end
local n
local o = math.huge
local function p(q, r)
local s = os.clock() + q
if n then
if o <= s then
return
end
task.cancel(n)
end
o = s
n = task.delay(q, function()
n = nil
if af[r] then
ae.CancelTask2"lobs"
end
end)
end
local function q(r)
local s = ad.Root.Position
return ah.Pick(r, s.X, s.Z, os.clock(), al, ad.Humanoid.WalkSpeed)
end
local function r(s, t)
local u = q{ { ID = s, Landings = t.Landings, Priority = 1 } }
if u then
p(ah.Spare(u.Slack), s)
end
end
return {
REACH = al,
WakeIn = p,
Pick = q,
Notice = r,
Read = l,
Bounce = m,
Luck = ah.NewLuck(),
}
end a.dn=function()local ab=a.cache.dn if not ab then ab={c=aa()}a.cache.dn=ab end return ab.c end end do local function aa()
local ab = a.ag()
a.g()
local ad = a.L()
local ae = a.k()
.State
local af = a.b()
local ag = af.LocalPlayer
local ah = af.ReplicatedStorage
local ai = a.i()
local aj = ai.Context
local ak = a.n()
local al = ak.FieldNames
local b = ak.Find
local c = a.E()local d = c.List
local e = c.Items
local f = ad.EnabledTasks
local g = ad.CancelTask2
local h = e.Shower
local i = e.Lob
local j = e.Bubble
local k = e.CogSaw
local l = e.Flame
local m = e.CrabCoconut
local n = e.ComboCoconut
local o = e.Coconut
local p = e.Precise
local q = e.PreciseGroup
local r = a.y().Gap
local s = a.dn()
local t = a.ci().Key
local u = 2.5
local v = 0.2
local w = (function()
local w = ah:FindFirstChild"Config"
local x = if w then w:FindFirstChild"TargetPracticeBeamDur"else nil
local y = if x and x:IsA"ValueBase"then (x ).Value else nil
return if type(y) == "number" and y >= 1 and y <= 15 then y else u
end)()
e.PreciseSeconds = w
local x
local y = 0
local A = e.Field
local B = workspace.ServerTime
local C = os.clock
local D = a.m()
.Events
local E = ab(D.LocalFX.OnClientEvent)
local F
local G = {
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
local function H(I)
return ae.hide_particles and not ae.hide_particles_bl[I]
end
local function I(J, K)
if J == "FallingStar" or J == "BeesmasLightsFallingStar" or J == "MythicMeteor" then
local L = K
if (L.Target == nil or L.Target == ag) and ae.showers then
local M = C()
local N = L.Delay or (if J == "MythicMeteor" then 2.5 else 1.6)
local O = L.Dur or (if J == "MythicMeteor" then 0.8 else 0.4)
h[L.Pos] = {
Start = M,
End = M + N + O,
}
f.showers = true
g"showers"
end
if H"Showers"then
return
end
elseif J == "PluckedPetal" then
local L = K
if (ae.petals or ae.quest_petals) and al[L.ZoneName] then
local M = A[L.ZoneName]
M.Petal[L.GoalPos] = {
End = C() + L.Duration,
Color = L.Color,
}
f.petals = true
g"petals"
end
if H"Petals"then
return
end
elseif J == "Lob" then
local L = K
if L.Caught then
if i[L.Caught] and (K ).By == ag.UserId then
s.Luck.Caught()
end
i[L.Caught] = nil
elseif L.Bounce then
local M = i[L.Bounce]
if M and not s.Bounce(M, L) then
i[L.Bounce] = nil
end
elseif ae.lobs and L.ID then
local M = s.Read(L)
if M and (ae )[t(M.Name)] ~= false then
i[L.ID] = M
f.lobs = true
s.Notice(L.ID, M)
end
end
if H"Lobs"then
return
end
elseif J == "Bubble" then
local L = K
local M = L.Action or "Spawn"
if M == "Pop" then
j[L.ID] = nil
elseif M == "TurnGold" then
local N = j[L.ID]
if N then
N.Gold = true
end
elseif
M == "Spawn"
and (ae.bubbles or ae.pop_star or ae.face_bubbles or ae.face_gbubbles)
then
j[L.ID] = {
Position = L.Pos,
Gold = L.Gold,
End = C() + (L.Dur or 4),
}
f.bubbles = true
g"bubbles"
end
if H"Bubbles"then
return
end
elseif J == "CogSawProjectile" then
local L = K
local M = {
Start = L.Pos1,
EndPos = L.Pos2,
End = C() + (L.EndTime - B.Value),
}
k[M] = true
local N = ai.Task1
if ai.Status == "farm" and N and N.Name == "rbc" then
aj.Cancelled2 = true
end
elseif J == "FallingCoconut" then
local L = K
local M = L.Radius
if L.Target == ag or L.Combo then
if M == 20 then
m[L.Pos] = {
Start = C(),
End = C() + L.FallDuration,
}
if ai.Status == "farm" then
aj.Cancelled2 = true
end
elseif M == 13 and L.Friendly then
if L.Points and ae.combo then
n[L.Pos] = {
End = C() + L.Dur,
Points = L.Points,
}
f.combo = true
g"combo"
elseif ae.coconuts or ae.convert_coconut_stand then
o[L.Pos] = {
Start = C(),
End = C() + L.Dur,
}
f.coconuts = true
g"coconuts"
end
end
end
if M ~= 20 and H(L.Combo and "Combo Coconuts" or "Coconuts") then
return
end
elseif J == "PrecisionPopUp" then
local L = K
if L.Player ~= ag or H"Precise Targets"then
return
end
elseif J == "LocalTargetPracticeBeam" then
local L = K
local M = L.Action
if M == "Make" then
if
L.Player == ag
and (
ae.precise
or ae.precise_mark
or ae.convert_precise_stand
or ae.xflame
or ae.rbc_precise
)
then
local N = L.Pos
local O = b(N)
if O then
local P = L.ID
if L.FEID ~= x then
x = L.FEID
e.PreciseGap = r(e.PreciseGap, C() - y)
y = C()
end
q[P] = L.FEID
p[P] = {
Field = O,
Position = N,
End = C() + w - v,
Mark = L.Mark,
}
f.precise = true
f.preciseavoid = true
f.precisemaintain = true
local Q = ai.Task2
local R = aj.Precise
if not (Q and Q.Name == "precise" and R and R.Action == "Collect") then
g"preciseavoid"
end
end
end
if L.Player ~= ag or H"Precise Targets"then
return
end
elseif M == "Touch" then
local N = p[L.ID]
if N and not N.Touched then
N.Touched = true
e.PreciseConfirm.Touched(L.ID, C())
end
if H"Precise Targets"then
return
end
elseif M == "TurnPurple" and H"Precise Targets"then
return
end
elseif J == "LocalFlames" then
local L = K
if L.PID == ag.UserId and (ae.flames or ae.scorching or ae.face_fires) then
local M = L.P
local N = l[M]
local O = C() + math.min(L.T, 12)
if not N then
l[M] = {
Active = true,
Position = M,
Dark = L.D,
End = O,
}
f.flames = true
if ae.scorching then
g"xflame"
end
g"flames"
else
N.Active = true
N.Dark = L.D
N.End = O
end
end
if H"Flames"then
return
end
elseif J == "PuffshroomSporeThrow" and ae.puffs_enabled then
elseif J == "Triangulate" then
elseif J == "StarSaw" then
if H"Star Saw"then
return
end
elseif G[J] and ae.hide_particles then
return
end
return F(J, K)
end
if E then
F = hookfunction(E, newcclosure(I))
d[E] = true
end
return true
end a.dp=function()local ab=a.cache.dp if not ab then ab={c=aa()}a.cache.dp=ab end return ab.c end end do local function aa()
local ab = a.ag()
a.g()
local ad = a.k()
.State
local ae = a.a3()
.State
local af = a.cy()
local ag = a.i()
local ah = ag.Context
local ai = a.L()
local aj = a.n()
.Find
local ak = a.H()
local al = a.E()local b = al.List
local c = al.Items
local d = c.Field
local e = c.TokensIdMap
local f = os.clock
local g= {}
local h= {
["rbxassetid://1629649299"] = "Focus",
["rbxassetid://1472256444"] = "Baby Love",
["rbxassetid://4097473201"] = "Dark Heat",
["http://www.roblox.com/asset/?id=253828517"] = "Melody",
["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
["rbxassetid://8173559749"] = "Precision",
["rbxassetid://1442859163"] = "Red Boost",
["rbxassetid://1442863423"] = "Blue Boost",
}
local i = a.m()
.Events
local j = ab(i.CollectibleEvent.OnClientEvent)
local k
local function l(m, n)
if m == "Spawn" then
local o = n
local p, q, r, s = o.Dur, o.Pos, o.ID, o.Icon
local t = o.Rainbow
if not p or not q or not r or not s then
return k(m, o)
end
local u = aj(q) or "None"
local v = d[u]
if v then
local w = g[s]
if w == nil then
w = af.AssetId(s) or false
g[s] = w
end
if w == af.ICONS["Festive Gift"] then
c.FestiveGift[r] = q
end
local x
local y
if s == "rbxassetid://1472135114" or s == "rbxassetid://2028574353" then
local A = v.TreatToken
A[r] = q
x = A
elseif s == "rbxassetid://1629547638" then
local A = v.TokenLink
A[r] = q
x = A
else
local A = h[s]
if
w
and (
af.IsPriority(ad.priority_tokens, w)
or ae.RageTokens and w == af.ICONS.Rage
)
then
local B = v.PriorityToken
B[r] = q
x = B
elseif A then
local B = v.BuffToken
B[r] = { Pos = q, Name = A }
x = B
else
if t then
local B = v.PriorityToken
local C = v.PriorityTokenLoot
B[r] = q
C[r] = q
x = B
y = C
else
local B = v.Token
B[r] = q
x = B
end
end
end
e[r] = {
End = f() + p,
Bucket1 = x,
Bucket2 = y,
}
local A = ag.Task2
if
A
and A.Name == "flower"
and u == ag.FieldName
and (x ~= v.TreatToken or ad.honey_tokens)
and not ad.balloons
and not ad.marks
and ak(q, ah.Origin, ah.Range)
then
ai.CancelTask2"token"
end
end
if not ad.hide_tokens or ad.hide_honey_tokens and s ~= "rbxassetid://1472135114" then
return k(m, o)
end
elseif m == "Collect" then
local o = n
local p = o.ID
local q = e[p]
c.FestiveGift[p] = nil
if q then
e[p] = nil
q.Bucket1[p] = nil
local r = q.Bucket2
if r then
r[p] = nil
end
end
end
if m ~= "Spawn" then
return k(m, n)
end
end
if j then
k = hookfunction(j, newcclosure(l))
b[j] = true
end
return true
end a.dq=function()local ab=a.cache.dq if not ab then ab={c=aa()}a.cache.dq=ab end return ab.c end end do local function aa()
local ab = a.E().Items
local ac = a.h()
local ad = a.X()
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
local al = ab.DupedIdMap
local b = ab.TokensIdMap
local c = ab.Field
local d = ab.Precise
local e = ab.PreciseGroup
local f = ab.PreciseConfirm
local g = ab.Flame
local h = ab.CogSaw
while true do
local i = ah()
local j = 1
for k, l in g do
local m = l.End - i
if m <= 0 then
g[k] = nil
elseif m <= 1 then
l.Active = false
j = aj(j, m)
else
j = aj(j, m - 1)
end
end
for k, l in b do
local m = l.End - i
if m <= 0 then
b[k] = nil
l.Bucket1[k] = nil
local n = l.Bucket2
if n then
n[k] = nil
end
else
j = aj(j, m)
end
end
for k, l in d do
local m = l.End - i
if m <= 0 then
d[k] = nil
e[k] = nil
f.Forget(k)
else
j = aj(j, m)
end
end
for k, l in al do
local m = l.End - i
if m <= 0 then
al[k] = nil
l.Bucket[k] = nil
else
j = aj(j, m)
end
end
for k, l in ag do
for m, n in l do
local o = n.End - i
if o <= 0 then
l[m] = nil
else
j = aj(j, o)
end
end
end
for k in h do
local l = k.End - i
if l <= 0 then
h[k] = nil
else
j = aj(j, l)
end
end
for k, l in c do
local m = l.Petal
for n, o in m do
local p = o.End - i
if p <= 0 then
m[n] = nil
else
j = aj(j, p)
end
end
end
ai(ak(j, 0.05, 1))
end
end)
a.di()
a.dj()
a.dk()
a.dl()
a.dm()
a.dp()
a.dq()
local ah = a.ac()
ah()
local ai = a.ak()
ai()
local aj = a.ae()
aj()
local ak = a.aj()
ak()
local al = a.br()
al.Connect()
return true
end a.dr=function()local ab=a.cache.dr if not ab then ab={c=aa()}a.cache.dr=ab end return ab.c end end do local function aa()
local ab = a.az()
local ac = a.b()
.LocalPlayer
local ad = a.X()
local ae = a.k()
local af = ae.GetUpdateEvent
local ag = ae.OnChange
local ah = a.M()
local ai = ah.FormatNum
local aj = ah.FormatTime
local ak = af"uptime"local al = af"server_uptime"
local b = af"session_honey"
local c = af"honey_per_hour"
local d = af"honey_last_hour"
if not ak or not al or not b or not c or not d then
return false
end
local e = ac.CoreStats.Honey
local f = workspace.ServerTime
local g = 3600
local h= {}
local i= {}
local j = 1
local k = 0
local l = 0
local m = e.Value
local n = 0
local o = os.clock()
ad.Add("home", function()
while true do
local p = os.clock()
local q = p - o
local r = e.Value
local s = r - m
m = r
if s > 0 then
k += 1
h[k] = p
i[k] = s
l += s
n += s
end
local t = p - g
while j <= k and h[j] <= t do
l -= i[j]
h[j] = nil
i[j] = nil
j += 1
end
if j > k then
j = 1
k = 0
l = 0
end
ab.Uptime = aj(q)
ab.Server = aj(f.Value)
ab.Gain = ai(n)
ab.Rate = ai(n / math.max(q, 1) * 3600)
ab.Hour = ai(math.max(0, l))
ak("Uptime: " .. ab.Uptime)
al("Server Uptime: " .. ab.Server)
b("Session Honey: " .. ab.Gain)
c("Honey Per Hour: " .. ab.Rate)
d("Honey Last Hour: " .. ab.Hour)
task.wait(1)
end
end)
ag("reset_stats", function()
l = 0
n = 0
o = os.clock()
m = e.Value
table.clear(ab)
ab.Uptime = aj(0)
table.clear(h)
table.clear(i)
j = 1
k = 0
end)
return true
end a.ds=function()local ab=a.cache.ds if not ab then ab={c=aa()}a.cache.ds=ab end return ab.c end end do local function aa()a.g()
local ac = a.X()
local ad = a.L()
local ae = a.k()
local af = ae.State
local ag = a.i()
local ah = ag.Context
local ai = a.m()
local aj = ai.SecureCall
local ak = ai.LocalCollect
local al = ai.ClickManager
local function b(c)
ah.Cancelled = true
if type(c) == "boolean" then
ad.Cancel("sprinklers", c, ag.Task2, "Cancelled2", true)
end
if c and not ac.Get"autodig"then
ac.Add("autodig", function()
while true do
if ag.StopDig then
task.wait(0.1)
continue
end
aj(ak.Run, al)
local d = aj(ak.GetCollectorCooldown, al)
task.wait(d)
end
end)
elseif not c then
ac.Cancel"autodig"
end
end
ae.OnChange("autofarm", b)
b(af.autofarm)
return true
end a.dt=function()local ab=a.cache.dt if not ab then ab={c=aa()}a.cache.dt=ab end return ab.c end end do local function aa()
local ab = a.i()
return function(ac)
local ad = ab.Window
local ae = ab.SelectedTab
return ad ~= nil and ad.Visible and ae ~= nil and ae.Name == ac
end
end a.du=function()local ab=a.cache.du if not ab then ab={c=aa()}a.cache.du=ab end return ab.c end end do local function aa()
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
for al, b in ab do
local c = if b.Setting == aj.Id then ag(al) else nil
if not c then
continue
end
ak.Total += 1
if c <= 0 then
ak.Ready += 1
elseif not ak.Next or c < ak.Next then
ak.Next = c
ak.Field = b.Field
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
al,
b,
c,
d
)
local e= {}
for f, g in ab do
if (aj[g.Setting] == true or ak[g.Setting]) and not b[f] and al(f) then
local h = e[g.Field] or {}
e[g.Field] = h
table.insert(h, f)
end
end
local f
local g = -math.huge
for h, i in e do
local j = d(h)
if j then
local k, l = j.X - c.X, j.Z - c.Z
local m = math.sqrt(k * k + l * l) / ag
local n = #i / (m + ah * #i)
if n > g or n == g and f and h < f.Field then
table.sort(i)
g = n
f = { Field = h, Spawners = i }
end
end
end
return f
end
return {
SPAWNERS = ab,
Next = ai,
Timers = af,
WantedMobs = ad,
}
end a.dv=function()local ab=a.cache.dv if not ab then ab={c=aa()}a.cache.dv=ab end return ab.c end end do local function aa()
local ab = a.k()
local ac = a.X()
local ad = a.du()
local ae = a.i()
local af = a.dv().Timers
local ag = a.m()
.MobTimeLeft
local ah = a.M()
.FormatTime
local ai = a.a5()
local aj = {
{ "Commando Chick", "Commando Chick", "timer_commando" },
{ "Coconut Crab", "CoconutCrab", "timer_crab" },
{ "Tunnel Bear", "TunnelBear", "timer_tunnel" },
{ "King Beetle", "King Beetle Cave", "timer_beetle" },
{ "Stump Snail", "StumpSnail", "timer_snail" },
}
local function ak(al, b)	local c = al and al:FindFirstChild(b)
local d = c and (c:FindFirstChild"TimerAttachment"or c:FindFirstChild"Attachment")
local e = d and d:FindFirstChild"TimerGui"	local f = e and e:FindFirstChild"TimerLabel"
if not f or not f:IsA"TextLabel"then
return "Unavailable"
end
if not f.Visible then
return "Ready"
end
local g = string.gsub(f.Text, "^[^:0-9]+:%s*", "")
return if g ~= "" then g else "Unavailable"
end
local function al(b, c)
local d = ab.GetUpdateEvent(b)
if d then
d(c)
end
end
local b
local function c()
local d = ai.FreeEntry()
local e = d == 0
al(
"timer_stick",
`Stick Bug (free): {if not d then "needs his Translator" elseif e then "Ready" else ah(d)}`
)
local f, g = ai.Left(), ai.Challenge
al(
"stick_status",
if f
then `Level {g.Level} in {g.Target or "?"}, {ah(f)} left`
else "No challenge now"
)
local h = ae.Notify
if e and b == false and ab.State.boss_notify and h then
h("Boss Ready", "The free Stick Bug Challenge can be started", { Type = "info", Duration = 10 })
end
b = e
end
local d= {}
local function e()
local f = workspace:FindFirstChild"MonsterSpawners"
for g, h in aj do
local i = h[1]
local j = ak(f, h[2])
local k = ab.GetUpdateEvent(h[3])
if k then
k(`{i}: {j}`)
end
local l = d[i]
d[i] = j
local m = ae.Notify
if
j == "Ready"
and l
and l ~= "Ready"
and l ~= "Unavailable"
and ab.State.boss_notify
and m
then
m("Boss Ready", `{i} can be fought now`, { Type = "info", Duration = 10 })
end
end
end
local function f()
local g, h
for i, j in af(ag) do
local k = j.Next
local l = if k then `, next {ah(k)}` else ""
local m = ab.GetUpdateEvent(`mob_{j.Id}`)
if m then
m(
if j.Total == 0
then `{j.Name}: not in this map`
else `{j.Name}: {j.Ready} of {j.Total} ready{l}`
)
end
if k and (not g or k < g) then
g = k
h = `{j.Name} in {j.Field}`
end
end
local i = ab.GetUpdateEvent"mob_next"
if i then
i(if g then `Next: {h}, {ah(g)}` else "Next: all ready")
end
end
ac.Add("boss_timers", function()
while true do
local g = ad"Combat"
if g or ab.State.boss_notify then
e()
pcall(c)
end
if g then
pcall(f)
end
task.wait(1)
end
end)
return true
end a.dw=function()local ab=a.cache.dw if not ab then ab={c=aa()}a.cache.dw=ab end return ab.c end end do local function aa()a.g()
local ac = a.n()
local ad = a.m()
.GetPlanters
local ae = a.k()
local af = ae.State
local ag = ae.Values
local ah = a.aB()
local ai = ah.State
local aj = a.bf()
local ak = a.bh()
local al = a.bg()
local b = a.m()
.PlanterTypes
local c = a.aA()
local d = a.Q()
local function e()	if not next(af.planters_nectar_allowed_planters) then
return "You must select at least one planter"
end
if not af.planters_nectar_harvest_at_percentage and not af.planters_nectar_harvest_after_time then
return "You must select a harvest condition"
end
for f, g in d do
if ag[`planters_nectar_{string.lower(g)}`] then
return nil
end
end
return "You must select at least one nectar type"
end
local function f(g)	local h = {
AtPercentage = af.planters_nectar_harvest_at_percentage,
Percentage = af.planters_nectar_harvest_at,
AfterTime = af.planters_nectar_harvest_after_time,
Hours = af.planters_nectar_time_to_harvest,
IgnoreSmoking = af.planters_nectar_ignore_smoking,
}
for i, j in g do
if
aj.CanHarvest(j, h)
and aj.IsGrown(j, h)
and aj.Harvest(j)
then
return true
end
end
return false
end
local function g(h)
local i = 1
if af.planters_nectar_harvest_at_percentage then
i = math.min(i, af.planters_nectar_harvest_at / 100)
end
if af.planters_nectar_harvest_after_time then
i = math.min(i, af.planters_nectar_time_to_harvest * 3600 / h.MaxGrowth)
end
return i
end
local function h()
local i, j = {}, {}
for k, l in ad() do
local m = ac.Find(l.Pos)
local n = if m then ah.GetNectar(m) else nil
local o = b[l.Type]
if n and o then
local p = math.max(l.GrowthPercent, g(o))
local q = o.NectarMultipliers[n] or 1
i[n] = (i[n] or 0) + o.MaxGrowth * p * q / 3600
j[n] = (j[n] or 0) + 1
end
end
return i, j
end
local function i()
local j= {}
local k, l = h()
for m, n in d do
local o = `planters_nectar_{string.lower(n)}`
if not ag[o] then continue end
table.insert(j, {
Name = n,
Hours = ah.GetNectarHours(n),
Coming = k[n] or 0,
Growing = l[n] or 0,
Minimum = ag[o .. "_min"] ,
Priority = ag[o .. "_p"] ,
})
end
local m = ah.GetAvailable(af.planters_nectar_allowed_planters)
for n, o in al.Wanted(j) do
local p = {}
for q, r in al.Rested(c[o] or {}, ai.UsedAt) do
if
not af.planters_nectar_fields_bl[r]
and (af.planters_nectar_ignore_field_degradation or ai.LastFields[o] ~= r)
then
table.insert(p, r)
end
end
local q, r = ah.FindBest(m, p, o)
if q and r then
return q, r, o
end
end
return nil, nil, nil
end
local function j()
local k, l, m = i()
local n = if k then b[k] else nil
return if n then n.DisplayName else nil, l, m
end
local function k()
while ak.CanPlant() do
local l, m, n = i()
if not l or not m then
break
end
if not ak.Plant(l, m, n) then
return false
end
end
return true
end
return {
Coming = h,
Next = j,
Check = e,
Harvest = f,
Plant = k,
}
end a.dx=function()local ab=a.cache.dx if not ab then ab={c=aa()}a.cache.dx=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.du()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.aB()
local ah = a.bk()
local ai = a.bl()
local aj = a.dx()
local ak = a.Q()
local al = 5
local b = 3
local function c(d, e)
local f = ad.GetUpdateEvent(d)
if f then
f(e)
end
end
local function d()
local e = ah.List()
for f = 1, b do
local g = e[f]
c(`planter_timer{f}`, if g then ai(g) else `Planter {f}: empty`)
c(
`planter_info{f}`,
if g then `{g.Nectar or "No"} nectar{if g.Smoking then ", smoking" else ""}` else ""
)
end
local f = aj.Coming()
for g, h in ak do
local i = ag.GetNectarHours(h)
local j = f[h] or 0
local k = if j > 0 then string.format(", %.1f h growing", j) else ""
c(`nectar_{string.lower(h)}`, `{h}: {string.format("%.1f", i)} h{k}`)
end
local g = ""
if ae.planters_enabled and ae.planters_method == "Nectar" then
local h, i, j = aj.Next()
g = if h then `Next: {h} in {i} ({j})` else "Next: nothing to plant now"
end
c("planter_next", g)
end
local e= {}
local function f()
for g, h in ah.List() do
if h.Left > 0 then
e[h.ID] = nil
elseif not e[h.ID] then
e[h.ID] = true
local i = af.Notify
if i then
i("Planter Ready", `{h.Name} in {h.Field}`, { Type = "success", Duration = 10 })
end
end
end
end
ab.Add("planter_tracker", function()
while true do
ah.Sample()
if ae.planters_notify then
f()
end
task.wait(al)
end
end)
ab.Add("planter_timers", function()
while true do
if ac"Planters"then
pcall(d)
task.wait(1)
else
task.wait(0.5)
end
end
end)
return true
end a.dy=function()local ab=a.cache.dy if not ab then ab={c=aa()}a.cache.dy=ab end return ab.c end end do local function aa()a.g()
local ac = a.X()
local ad = a.k()
local ae = a.m()
local af = a.du()
local ag = a.F()
local ah = a.M()
.FormatTime
local ai = 3
local aj = 300
local ak, al = 0, 0
local b
local function c(d, e)
local f = ad.GetUpdateEvent(d)
if f then
f(e)
end
end
local function d(e, f)
local g = if f then math.floor(f[1] * 100) else 0
local h = e.Zone or e.Color or e.MonsterType
return `{g}%  {e.Type}{if h then ` ({h})` else ""}`
end
local function e()
local f = ae.Cache()
local g = ag.Active(f)
if not g then
b = nil
c("rbc_status", `No challenge running, {f.Eggs.RoboPass or 0} Robo Passes`)
for h = 1, ai do
c(`rbc_task{h}`, "")
end
return
end
local h = g.Round
if g.RoundState == "Complete" and b ~= h then
b = h
al += 1
ak = math.max(ak, h)
c("rbc_session", `This session: {al} rounds done, best round {ak}`)
end
if not af"RBC"then
return
end
local i = ag.Running(g)
local j = ag.State.RoundStartedAt
local k = if i and j then math.max(aj - (os.clock() - j), 0) else nil
local l = if k then `, {ah(k)} left` else ""
c("rbc_status", `Round {h}{l}, {f.Eggs.Cog or 0} Cogs`)
local m = if i then g.ActiveQuest else nil
local n = if m then ae.QuestProgress(m.Tasks, f) else {}
for o = 1, ai do
local p = if m then m.Tasks[o] else nil
c(`rbc_task{o}`, if p then d(p, n[o]) else "")
end
end
ac.Add("rbc_labels", function()
while true do
pcall(e)
task.wait(1)
end
end)
return true
end a.dz=function()local ab=a.cache.dz if not ab then ab={c=aa()}a.cache.dz=ab end return ab.c end end do local function aa()
local ab = a.bn()
ab()
return true
end a.dA=function()local ab=a.cache.dA if not ab then ab={c=aa()}a.cache.dA=ab end return ab.c end end do local function aa()
local ab = "Player"
local ac = 3
local function ad(ae, af)
local ag = table.clone(af)
table.sort(ag, function(ah, ai)
return #ah > #ai
end)
local ah = ae
for ai, aj in ag do
if #aj < ac or aj == ab then
continue
end
local ak = 1
while true do
local al, b = string.find(ah, aj, ak, true)
if not al or not b then
break
end
local c, d = string.sub(ah, al - 1, al - 1), string.sub(ah, b + 1, b + 1)
if (al == 1 or not string.find(c, "[%w_]")) and not string.find(d, "[%w_]") then
ah = string.sub(ah, 1, al - 1) .. ab .. string.sub(ah, b + 1)
ak = al + #ab
else
ak = b + 1
end
end
end
return ah
end
return { HideNames = ad }
end a.dB=function()local ab=a.cache.dB if not ab then ab={c=aa()}a.cache.dB=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.b()
local ae = ad.Players
local af = a.h()
local ag = a.dB().HideNames
local ah = "anonymous"
local ai= {}
local aj= {}
local function ak()
local al= {}
for b, c in ae:GetPlayers() do
table.insert(al, c.Name)
table.insert(al, c.DisplayName)
end
return al
end
local function al(b)
if not ac.Active then
return
end
local c = b.Text
local d = ai[b]
if d and d.Shown == c then
return
end
local e = ag(c, ak())
if e ~= c then
ai[b] = { Real = c, Shown = e }
b.Text = e
elseif d then
ai[b] = nil
end
end
local function b(c)
if not c:IsA"TextLabel"then
return
end
local d = c
al(d)
table.insert(
aj,
d:GetPropertyChangedSignal"Text":Connect(function()
al(d)
end)
)
d.Destroying:Once(function()
ai[d] = nil
end)
end
local function c(d)
for e, f in aj do
f:Disconnect()
end
table.clear(aj)
for e, f in ai do
if e.Parent and e.Text == f.Shown then
e.Text = f.Real
end
end
table.clear(ai)
if d ~= true then
return
end
local e = ad.LocalPlayer.PlayerGui:FindFirstChild"ScreenGui"
local f = { workspace:FindFirstChild"Honeycombs", if e then e:FindFirstChild"Alerts"else nil }
for g, h in f do
for i, j in h:GetDescendants() do
b(j)
end
local i = h.DescendantAdded:Connect(b)
table.insert(aj, i)
af.Add(`{ah}{#aj}`, i)
end
end
return { Set = c }
end a.dC=function()local ab=a.cache.dC if not ab then ab={c=aa()}a.cache.dC=ab end return ab.c end end do local function aa()a.g()
local ac = a.b()
.LocalPlayer
local ad = a.m()
.Events
local ae = a.k()
local af = ae.State
local ag = a.dC()
local function ah(ai)
if not ai then
return
end
local aj = ac.Honeycomb.Value
local ak = workspace:FindFirstChild"Collectibles"	local al = workspace.Particles
local b = workspace.Planters
local c = workspace.Sprouts
local d = workspace.Toys
for e, f in workspace:GetDescendants() do
if
f:IsA"BasePart"			or f:IsA"Part"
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
and (not aj or not f:IsDescendantOf(aj))
and (not ak or not f:IsDescendantOf(ak))
and not f:IsDescendantOf(al)
then
f:Destroy()
elseif
f.ClassName == "ParticleEmitter"
and f.Name ~= "PuffshroomSpores"
and not f:IsDescendantOf(al)
and not f:IsDescendantOf(b)
and not f:IsDescendantOf(c)
then
f:Destroy()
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
local b = workspace:FindFirstChild(al)
if b then
b:Destroy()
end
end
local ak = workspace:FindFirstChild"Map"
local al = if ak then ak:FindFirstChild"Fences"else nil
if al then
al:Destroy()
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
ae.OnChange("anonymous", ag.Set)
ag.Set(af.anonymous)
ae.OnChange("hide_textures", ah)
ah(af.hide_textures)
ae.OnChange("hide_decorations", ai)
ai(af.hide_decorations)
return nil
end a.dD=function()local ab=a.cache.dD if not ab then ab={c=aa()}a.cache.dD=ab end return ab.c end end do local function aa()
local ab = a.bI()
ab()
local ac = a.i()
local ad = a.bH()
local ae = ac.Notify
if ae and ac.ActiveConfig == ad.Name and ad.IsOld() then
ae(
`{ad.Name} has new settings`,
"It only uses items in Boost Mode now, also in quests and RBC. Config > Make Red 21 New Again",
{ Duration = 20 }
)
end
return true
end a.dE=function()local ab=a.cache.dE if not ab then ab={c=aa()}a.cache.dE=ab end return ab.c end end do local function aa()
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
for al, b in { { 5, 0 }, { 8, 0 }, { 5, 5 }, { 5, -5}, { 10, 0 } } do
local c, d = b[1], b[2]
table.insert(ak, { X = ag + ai * c - aj * d, Z = ah + aj * c + ai * d })
end
return ak
end
local function ag(
ah,
ai,
aj,
ak
)
local b ,al=(ak * ak
)	for c, d in aj do
local e, f = d.X - ah, d.Z - ai
local g = e * e + f * f
if g <= b then
al = c
b = g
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
end a.dF=function()local ab=a.cache.dF if not ab then ab={c=aa()}a.cache.dF=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.i()
local ae = a.b()
local af = a.h()
local ag = a.as()
local ah = a.dF()
local ai = a.cD()
.GuidesOfShape
local aj = ae.ReplicatedStorage
local ak = ae.LocalPlayer
local al= {
["Sunflower Field"] = "SunflowerBeamsAnomaly",
["Rose Field"] = "BrambleAnomaly",
["Bamboo Field"] = "BambooMinigame",
}
local b = 160
local c, d = ag(aj:FindFirstChild"LocalRunes")
local e = ag(aj:FindFirstChild"Runes")
local f = ag(aj:FindFirstChild"HiveCombos")
local g= {}
for h in al do
local i = workspace.FlowerZones:FindFirstChild(h)
if i and i:IsA"BasePart"then
g[h] = i.Position
end
end
local h
local i= {}
local j = 0
local function k(l)
local m = workspace:FindFirstChild"PlayerRunes"
for n, o in if m then m:GetChildren() else {} do
if o:IsA"Model"and o:GetAttribute"ID"== l then
return o
end
end
return nil
end
local function l(m, n)
if m ~= "List" or type(n) ~= "table" then
return
end
table.clear(i)
for o, p in n do
if type(p) == "table" and type(p.ID) == "number" and type(p.Shape) == "string" then
i[p.ID] = { Entry = p, Model = nil, Hold = nil, Sunk = nil }
end
end
end
local function m()
for n, o in debug.getupvalues(d.FindRune) do
if type(o) ~= "table" then
continue
end
local p, q=next(o)
local r= if type(q) == "table" then rawget(q, "Entry") else nil
if type(r) == "table" and type(rawget(r, "Shape")) == "string" then
return o
end
end
return nil
end
local function n()
if h or not c then
return h
end
local o, p = pcall(m)
if o and p then
h = p
return p
end
if next(i) == nil then
if os.clock() >= j then
j = os.clock() + 30
local q = ac.Events:FindFirstChild"RuneEvent"
if q and q:IsA"RemoteEvent"then
q:FireServer"List"
end
end
return nil
end
for q, r in i do
r.Model = k(q)
end
return i
end
local function o(p)
local q = {}
local r = 0
if e then
for s, t in e.GetCombosOfShape(p) do
if t.Hidden then
r += 1
else
table.insert(q, t.PlainName or t.Name)
end
end
end
return q, r
end
local function p(q, r, s)
local t, u = r.Entry, r.Model
if type(t) ~= "table" or typeof(t.CFrame) ~= "CFrame" then
return nil
end
local v = u ~= nil and c.FindCombo(ak, u) ~= nil
local w, x = ah.GetStatus(t, v, s)
local y = r.Hold or r.Sunk
local A = t.CFrame.Position
local B, C = o(t.Shape)
local D = e.GetChangeLeft
return {
ID = q,
Field = ah.NearestField(A.X, A.Z, g, b),
Position = A,
Out = t.CFrame.ZVector,
Model = u,
Status = if y and w ~= "Cooldown" then "Busy" else w,
Left = x,
Shape = t.Shape,
ChangeLeft = if D then D(t.SilentSince) else nil,
Combos = B,
Unknown = C,
Guides = if w == "NoCombo" then ai(t.Shape) else {},
}
end
local function q()
local r = n()
local s= {}
if not r then
return s
end
local t = workspace:GetServerTimeNow()
local u
for v, w in r do
local x, y = pcall(p, v, w, t)
if not x then
u = y
elseif y then
table.insert(s, y )
end
end
if u and #s == 0 then
error(u, 0)
end
table.sort(s, function(v, w)
return if v.Left == w.Left then v.ID < w.ID else v.Left < w.Left
end)
return s
end
local function r()
local s = if e then e.GetHive(ak) else nil
local t = if s then s:GetAttribute"HiveCombos"else nil
if not t or not f then
return 0
end
local u, v = f.DecodeShown(t)
return if u == ak.UserId and type(v) == "table" then #v else 0
end
local function s(t, u)
return e ~= nil and e.IsInReach(t.Position, u)
end
local function t(u)
local v = Vector3.new(u.Out.X, 0, u.Out.Z)
local w = if v.Magnitude > 0.01 then v.Unit else Vector3.zero
local x = RaycastParams.new()
x.FilterType = Enum.RaycastFilterType.Exclude
x.FilterDescendantsInstances = { ad.Character }
x.RespectCanCollide = true
local y = {}
for A, B in ah.Stands(u.Position.X, u.Position.Z, w.X, w.Z) do
local C = Vector3.new(B.X, u.Position.Y, B.Z)
local D = workspace:Raycast(C, Vector3.new(0, -40, 0), x)
local E = if D then D.Position + Vector3.new(0, 3, 0) else C
if s(u, E) then
table.insert(y, E)
end
end
return y
end
local function u(v)
if v.Model then
ac.Button("Runes", false, ak, v.Model)
end
end
local v = ac.Events:FindFirstChild"RuneOwnEvent"
if v and v:IsA"RemoteEvent"then
af.Add("rune_list", v.OnClientEvent:Connect(l))
end
return {
ANOMALIES = al,
Available = c ~= nil and e ~= nil,
List = q,
RunningCombos = r,
InReach = s,
StandAt = t,
Press = u,
}
end a.dG=function()local ab=a.cache.dG if not ab then ab={c=aa()}a.cache.dG=ab end return ab.c end end do local function aa()
local ab = 1.6666666666666665E-2
local ac = 0.35
local function ad(ae, af, ag, ah)
local aj ,ai= math.huge
for ak, al in ae do
if al.Done >= 1 then
continue
end
local b, c = al.X - af, al.Z - ag
local d = (1 - math.max(al.Done, 0))
+ math.sqrt(b * b + c * c) * ab
- (if al.ID == ah then ac else 0)
if d < aj then
ai, aj = al, d
end
end
return ai
end
local ae = 0.5
local af, ag = 2, 2
local ah = 16
local function ai(aj, ak, al)
local b = math.huge
for c, d in aj do
if d.Good or not d.Lit then
continue
end
for e, f in { 0, ae } do
local g = d.X + d.VelX * f - ak
local h = d.Z + d.VelZ * f - al
b = math.min(b, math.sqrt(g * g + h * h) - d.Radius - ag)
end
end
return b
end
local function aj(ak)
local al
for b, c in ak do
if c.Good then
al = c
end
end
if not al then
return nil
end
local b, c = al.X + al.VelX * ae, al.Z + al.VelZ * ae
local d = math.max(al.Radius - af, 2)
local e = ai(ak, b, c)
if e >= d then
return { X = b, Z = c, Range = d }
end
local f, g = { X = b, Z = c, Range = math.max(e, 2) }, e
for h, i in { 0.4, 0.8 } do
for j = 1, ah do
local k = j / ah * 2 * math.pi
local l = b + math.cos(k) * d * i
local m = c + math.sin(k) * d * i
local n = math.min(ai(ak, l, m), d * (1 - i) + af)
if n > g then
g = n
f = { X = l, Z = m, Range = math.max(n, 2) }
end
end
end
return f
end
local function ak(
al,
b,
c,
d,
e,
f
)
return al > b and not f and (not c or e - c >= d)
end
return {
PickGoal = ad,
PickLight = aj,
MayUseShards = ak,
}
end a.dH=function()local ab=a.cache.dH if not ab then ab={c=aa()}a.cache.dH=ab end return ab.c end end do local function aa()a.g()
local ac = a.m()
local ad = a.h()
local ae = a.L()
local af = a.i()
local ag = a.k()
.State
local ah = a.dG()
local ai = a.dH()
local aj = 300
local ak = 15
local al= {}
local b
local function c(d)
return d == b or ag.anomaly_farm and not ag.anomaly_fields_bl[d]
end
local function d(e)
b = e
ae.EnabledTasks.anomaly = true
end
local function e(f)
local g = workspace:FindFirstChild"Happenings"
return if g then g:FindFirstChild(ah.ANOMALIES[f]) else nil
end
local function f(g, h)
local i = g:GetAttribute(h)
return if type(i) == "number" then i else nil
end
local function g(h)
local i = workspace:GetServerTimeNow()
if type(h.EndTime) == "number" then
return h.EndTime
elseif type(h.TimeLeft) == "number" then
return i + h.TimeLeft
end
return i + aj
end
local function h(i)
local j = e(i)
return if j then f(j, "RosebudLevel") or f(j, "Level") else nil
end
local function i()
return ac.StatTools.CheckIfRoboBearChallengeIsActive(ac.Cache()) == true
end
local function j(k, l)
if type(l) ~= "table" then
return
end
local m = l
if m.Action == "Start" then
al[k] = { End = g(m), Seen = os.clock() }
if c(k) and not i() then
ae.CancelTask1"anomaly"
end
local n = af.Notify
if n and ag.rune_notify then
n("Anomaly", `Started in the {k}`, { Type = "info", Duration = 8 })
end
elseif m.Action == "End" then
al[k] = nil
b = if b == k then nil else b
local n = af.Task1
if n and n.Name == "anomaly" then
af.Context.Cancelled = true
end
end
end
local function k()
local l = os.clock()
for m in ah.ANOMALIES do
local n = e(m)
local o = al[m]
if n and not o then
al[m] = { End = workspace:GetServerTimeNow() + aj, Seen = l }
elseif o and n then
o.Seen = l
elseif o and l - o.Seen > ak then
al[m] = nil
end
end
end
local function l(m)
k()
local n = al[m]
local o = if n then n.End - workspace:GetServerTimeNow() else 0
return if o > 0 then o else nil
end
local function m()
k()
local n = workspace:GetServerTimeNow()
local p ,o= 0
for q, r in al do
local s = (r ).End - n
if s <= 0 or not c(q) then
continue
elseif q == af.FieldName then
return q, s
elseif s > p then
o = q
p = s
end
end
return o, p
end
local function n()
k()
return next(al) ~= nil
end
local o = 14
local p, q = 10, 20
local function r(s)
local t = s:FindFirstChild"Top"
return if t and t:IsA"BasePart"then t else s:FindFirstChildWhichIsA"BasePart"
end
local function s(t)
local u= {}
for v, w in t:GetChildren() do
local x = f(w, "Need")
local y = w:GetAttribute"State"
if not x or x <= 0 or w:GetAttribute"Locked"== true or y ~= nil and y ~= "Up" then
continue
end
local A = r(w)
if not A then
continue
end
local B = o
if y == "Up" and w:IsA"Model"then
local C = w:GetExtentsSize()
B = math.clamp(math.max(C.X, C.Z) / 2, p, q)
end
table.insert(u, {
ID = w.Name,
X = A.Position.X,
Z = A.Position.Z,
Done = (f(w, "Meter") or 0) / x,
Reach = B,
})
end
return u
end
local function t(u)
local v= {}
local w = f(u, "Good")
for x, y in u:GetChildren() do
local A = tonumber((string.match(y.Name, "^Beam(%d+)$")))
local B, C = y:GetAttribute"Pos", y:GetAttribute"Vel"
if A and typeof(B) == "Vector3" then
local D = if typeof(C) == "Vector3" then C else Vector3.zero
table.insert(v, {
Good = A == w,
X = B.X,
Z = B.Z,
VelX = D.X,
VelZ = D.Z,
Radius = f(y, "Radius") or 12,
Lit = y:GetAttribute"On"== true and y:GetAttribute"Dark"~= true,
})
end
end
return v
end
local u
local function v(w)
local x = if ah.ANOMALIES[w] then e(w) else nil
if not x then
return nil
end
local y = ai.PickLight(t(x))
if y then
return y
end
local A = af.Root.Position
local B = ai.PickGoal(s(x), A.X, A.Z, u)
u = if B then B.ID else nil
return if B then { X = B.X, Z = B.Z, Range = B.Reach } else nil
end
local function w()
for x, y in ah.ANOMALIES do
local A = ac.Events:FindFirstChild(`{y}Event`)
if A and A:IsA"RemoteEvent"then
ad.Add(
`anomaly_{y}`,
A.OnClientEvent:Connect(function(B)
j(x, B)
end)
)
end
end
end
return {
Start = w,
Current = m,
LeftIn = l,
Level = h,
Any = n,
Claim = d,
Spot = v,
InRoboBear = i,
}
end a.dI=function()local ab=a.cache.dI if not ab then ab={c=aa()}a.cache.dI=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.i()
local ad = a.b()
local ae = a.as()
local af = a.dI()
local ag, ah = "Rune Shards", "RuneShards"
local ai = 20
local aj = ad.ReplicatedStorage:FindFirstChild"Gui"local
ak, al =ae(if aj then aj:FindFirstChild"QuestionBox"else nil)
local function b()
return ab.Cache().Eggs[ah] or 0
end
local function c()
return ab.Cache().PlayerActiveTimes[ag]
end
local function d()
local e= ab.EggTypes[ah]
return if type(e) == "table" and type(e.UseCooldown) == "number" then e.UseCooldown else 240
end
local function e()
local f = if al then al.Ask else nil
if type(f) ~= "function" then
return function() end
end
local g = false
pcall(function()
al.Ask = function(h, ...)
local i = string.lower(tostring(h))
if not g and (string.find(i, "rune", 1, true) or string.find(i, "anomal", 1, true)) then
g = true
return true
end
return f(h, ...)
end
end)
return function()
pcall(function()
al.Ask = f
end)
end
end
local function f(g)
local h = ac.Context
local i = e()
ab.Event.PlayerActivesCommand{ Name = ag }
local j = ad.WaitWhile(function()
return not h.Cancelled and not af.LeftIn(g)
end, ai)
i()
if not j or h.Cancelled and not af.LeftIn(g) then
return false
end
af.Claim(g)
return true
end
return {
Amount = b,
LastUse = c,
Cooldown = d,
Use = f,
}
end a.dJ=function()local ab=a.cache.dJ if not ab then ab={c=aa()}a.cache.dJ=ab end return ab.c end end do local function aa()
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
end a.dK=function()local ab=a.cache.dK if not ab then ab={c=aa()}a.cache.dK=ab end return ab.c end end do local function aa()a.g()
local ac = a.X()
local ad = a.k()
local ae = a.du()
local af = ad.State
local ag = ad.GetUpdateEvent
local ah = a.i()
local ai = a.m()
local aj = a.M()
local ak = a.dG()
local al = a.dF()
.WakeWatch
local b = a.dI()
local c = a.dJ()
local d = a.dK()
local e = a.cN()
local f = 3
local g = 5
local h = 120
local function i(j, k)
local l = ag(j)
if l then
l(k)
end
end
local function j(k)	return if k then (string.gsub(k, " Field$", "")) else "Unknown"
end
local function k(l)
local m = j(l.Field)
local n = if l.Field then b.LeftIn(l.Field) else nil
if n then
local o = b.Level(l.Field )
return `{m}: anomaly{if o then ` level {o}` else ""}, {aj.FormatTime(n)} left`
elseif l.Status == "Ready" then
return `{m}: ready to activate`
elseif l.Status == "Cooldown" then
return `{m}: {aj.FormatTime(l.Left)}`
elseif l.Status == "Busy" then
return `{m}: busy`
end
local o = l.ChangeLeft
local p = if not o
then ""
elseif o <= 0 then ". Its shape can be changed"
else `. New shape in {aj.FormatTime(o)}`
local q = table.clone(l.Combos)
table.move(l.Guides, 1, #l.Guides, #q + 1, q)
if #q > 0 then
return `{m}: awake, needs {table.concat(q, " or ")}{p}`
end
return `{m}: awake, needs a new combo ({l.Unknown} fit){p}`
end
local l = al()
local function m()
if not ak.Available then
i("rune_line1", "Runes are not in the game now")
return
end
local n = ak.List()
for o, p in n do
local q = ah.Notify
if l(p.ID, p.Left) and af.rune_notify and q then
q("Rune", k(p), { Type = "success", Duration = 10 })
end
end
for o = 1, f do
local p = n[o]
i(`rune_line{o}`, if p then k(p) else "")
end
if #n == 0 then
i("rune_line1", "No Runes on this server")
end
end
local function n()
local o = c.Amount()
i("shards_label", `Rune Shards: {o}`)
end
local function o()
local p = d.List()
if #p == 0 then
i("gift_progress", "No gift boxes on this server")
i("gift_next", "")
return
end
local q = d.Decorated()
local r = 0
local s
for t, u in p do
if u.Opened then
r += 1
elseif not s then
s = u
end
end
i("gift_progress", `Decorations: {q}, opened {r} of {#p}`)
if not s then
i("gift_next", "All opened")
elseif q >= s.Needed then
i("gift_next", `Ready: {s.Name}`)
else
i("gift_next", `Next: {s.Name} at {s.Needed}`)
end
end
local function p()
local q = ai.Cache().Eggs
local r, s = q.Snowflake or 0, q.GingerbreadBear or 0
i(
"catalog_balance",
`You have {aj.FormatNum(r)} Snowflakes, {aj.FormatNum(s)} Gingerbread`
)
local t = e.Total()
if next(t) == nil then
i("catalog_total", "Choose what to buy below")
return
end
local u = {}
if t.Snowflake then
table.insert(u, `{aj.FormatNum(t.Snowflake)} Snowflakes`)
end
if t.GingerbreadBear then
table.insert(u, `{aj.FormatNum(t.GingerbreadBear)} Gingerbread`)
end
i("catalog_total", `Chosen: {table.concat(u, ", ")}`)
end
ac.Add("beesmas_labels", function()
while true do
local q = ae"Beesmas"
for r, s in { m, n, o, p } do
if not q and s ~= m then
continue
end
local t, u = pcall(s )
if not t and false then
warn("Beesmas labels:", u)
end
end
task.wait(1)
end
end)
local q = -h
ac.Add("beesmas_catalog", function()
while true do
task.wait(g)
if not af.catalog_buy or os.clock() - q < h then
continue
end
local r = e.Next()
if not r then
continue
end
local s = ah.Console
if e.Buy(r) then
s.Log("Bought", r.Name)
else
q = os.clock()
s.Warn("The game refused to sell", r.Name)
end
end
end)
return true
end a.dL=function()local ab=a.cache.dL if not ab then ab={c=aa()}a.cache.dL=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
local ad = a.i()
local ae = a.du()
local af = a.R()
local ag = a.cD()
local ah = a.cA()
.Describe
local ai = 6
local aj = 5
local function ak(al, b)
local c = ac.GetUpdateEvent(al)
if c then
c(b)
end
end
local function al()	local b, c = af.Read()
local d = b.Colors
ak("hive_color", `{b.Color} hive: {d.Red} red, {d.Blue} blue, {d.White} white bees`)
ak(
"hive_levels",
`Levels: average {string.format("%.1f", b.Average)}, from {b.Lowest} to {b.Highest}`
)
ak("hive_gifted", `Gifted: {b.Gifted} of {b.Bees}, mutated: {b.Mutated}`)
local e = "Hive Combos are not in the game now"
local f, g = pcall(ag.Summarize)
if f and g then
e = if #g.Active > 0 then `Combos: {table.concat(g.Active, ", ")}` else "No Hive Combo active"
local h = g.Suggested[1]
if h then
table.insert(c, `Best Hive Combo to build: {ah(h)}`)
end
end
ak("hive_combos", e)
return c, b.Color
end
local function b()
local c = al()
for d = 1, ai do
local e = c[d]
ak(
`hive_advice{d}`,
if e then `{d}. {e}` elseif d == 1 then "Nothing, your hive looks good" else ""
)
end
end
ab.Add("hive_labels", function()
while true do
if ae"Hive"then
local c = pcall(b)
if not c then
ak("hive_color", "Could not read your hive")
end
task.wait(aj)
else
task.wait(0.5)
end
end
end)
ac.OnChange("hive_read", function()
local c, d = al()
local e = {}
for f, g in c do
e[f] = `{f}. {g}`
end
local f = ad.Notify
f(
`{d} hive`,
if #e > 0 then table.concat(e, "\n") else "Nothing to improve found",
{ Type = "info", Persistent = true }
)
end)
for c, d in { "Red", "Blue", "White" } do
ac.OnChange(`hive_setup_{string.lower(d)}`, function()
local e, f = af.Apply(d)
local g = ad.Notify
g(
"Farming Setup",
f or `Changed {e} options for a {d} hive. Undo Setup puts yours back`,
{ Type = if f then "info" else "success", Duration = 8 }
)
end)
end
ac.OnChange("hive_undo", function()
local c = af.Undo()
local d = ad.Notify
d(
"Farming Setup",
if c then `Put back {c} options` else "There is no setup to undo",
{ Type = if c then "success" else "info" }
)
end)
return true
end a.dM=function()local ab=a.cache.dM if not ab then ab={c=aa()}a.cache.dM=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.f()
local ad = a.du()
local ae = a.k()
.GetUpdateEvent
ab.Add("errors_label", function()
while true do
local af = ae"errors_count"		if af and ad"Settings"then
local ag = ac.Count()
af(if ag == 0 then "No errors" else `{ag} different errors since the start`)
end
task.wait(1)
end
end)
return true
end a.dN=function()local ab=a.cache.dN if not ab then ab={c=aa()}a.cache.dN=ab end return ab.c end end do local function aa()
local ab = 18E2
local ac = 300
local ad = 2592E2
local ae = 1.1
local function af(ag, ah, ai, aj, ak)
if aj <= 0 then
return
end
local al = ai / aj * 60
local b = ag[ah]
if not b or ak - b.At > ad then
ag[ah] = { Rate = al, Seconds = aj, At = ak }
return
end
b.Rate = (b.Rate * b.Seconds + al * aj) / (b.Seconds + aj)
b.Seconds = math.min(b.Seconds + aj, ab)
b.At = ak
end
local function ag(ah, ai)
return ah ~= nil and ah.Seconds >= ac and ai - ah.At <= ad
end
local function ah(
ai,
aj,
ak,
al,
b
)
local c = {}
local d
for e, f in aj do
if ag(ai[f], al) then
table.insert(c, f)
elseif b and b[f] then
continue
elseif f == ak then
return f
else
d = d or f
end
end
if d then
return d
end
table.sort(c, function(e, f)
return ai[e].Rate > ai[f].Rate
end)
local e = c[1]
if e and ak and table.find(c, ak) and ai[e].Rate < ai[ak].Rate * ae then
return ak
end
return e
end
local function ai(aj)
local ak = {}
for al in aj do
table.insert(ak, al)
end
table.sort(ak, function(al, b)
return aj[al].Rate > aj[b].Rate
end)
return ak
end
return {
Add = af,
Known = ag,
Choose = ah,
Ranking = ai,
}
end a.dO=function()local ab=a.cache.dO if not ab then ab={c=aa()}a.cache.dO=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.X()
local ae = a.n()
local af = a.p()
local ag = a.dO()
local ah = a.b()
local ai = ah.HttpService
local aj = ah.LocalPlayer
local ak = `atlas/_fields_{aj.UserId}.json`
local al = 30
local b = 120
local c = 300
local d= {}
do
local e, f = pcall(function()
return if isfile(ak) then ai:JSONDecode(readfile(ak)) else nil
end)
for g, h in if e and type(f) == "table" then f else {} do
if type(h) == "table" and tonumber(h.Rate) and tonumber(h.Seconds) and tonumber(h.At) then
d[g] = h
end
end
end
local function e()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"		end
writefile(ak, ai:JSONEncode(d))
end)
end
local function f()
local g = ab.FieldName
if not g or ae.Find(ab.Root.Position) ~= g then
return nil
end
return if af.Strongest{ g }then nil else g
end
ad.Add("field_report", function()
local g = aj.CoreStats
local h, i = g.Pollen.Value, g.Honey.Value
local j
local k, l = 0, 0
local m = os.clock()
local n = os.clock()
local o = false
while true do
task.wait(1)
local p = os.clock()
local q = p - m
m = p
local r, s = g.Pollen.Value, g.Honey.Value
local t = math.max(r - h, 0) + math.max(s - i, 0)
local u = r >= g.Capacity.Value and r <= h
h, i = r, s
local v = f()
if not v or v ~= j then
j = v
k, l = 0, 0
continue
elseif u or ab.Status ~= "farm" then
continue
end
k += t
l += q
if l >= al then
ag.Add(d, v, k, l, os.time())
k, l = 0, 0
o = true
end
if o and p - n > b then
n = p
o = false
e()
end
end
end)
local g
local h = 0
local i = 900
local j= {}
local function k()
if not ac.best_field then
g = nil
return nil
end
local l = os.clock()
if g and l - h < c and ac.best_fields[g] and ae.FieldNames[g] then
return g
end
if g then
j[g] = (j[g] or 0) + math.min(l - h, c * 2)
end
local m= {}
for n, o in j do
m[n] = o >= i
end
local n = {}
for o, p in ac.best_fields do
if p and ae.FieldNames[o] then
table.insert(n, o)
end
end
table.sort(n)
g = ag.Choose(d, n, g or ac.field, os.time(), m)
h = l
return g
end
local function l()
d = {}
g = nil
table.clear(j)
e()
end
local function m()
local n = {}
for o, p in ag.Ranking(d) do
local q = d[p]
n[o] = {
Name = p,
Rate = q.Rate,
Seconds = q.Seconds,
At = q.At,
Known = ag.Known(q, os.time()),
}
end
return n
end
return {
Choose = k,
Clear = l,
Lines = m,
}
end a.dP=function()local ab=a.cache.dP if not ab then ab={c=aa()}a.cache.dP=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
local ad = a.du()
local ae = a.M()
.FormatNum
local af = a.dP()
local ag = 5
local function ah()
local ai = af.Lines()
for aj = 1, ag do
local ak = ac.GetUpdateEvent(`field_report{aj}`)
local al = ai[aj]
if ak then
ak(
if al
then `{aj}. {al.Name}: {ae(al.Rate)}/min{if al.Known then "" else " (still measuring)"}`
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
end a.dQ=function()local ab=a.cache.dQ if not ab then ab={c=aa()}a.cache.dQ=ab end return ab.c end end do local function aa()local ab = a.i()
local ac = ab.Context
local ad = a.b()
.WaitWhile
local ae = a.a8().Move
local af = a.a_().GetPath
local ag = a.k()
.State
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
for b = 1, ai do
if ab.Humanoid.Health > 0 and ae(aj, ak) then
return true
end
if ac.Cancelled or b == ai then
return false
end
ad(function()
return not ac.Cancelled
end, 0.5 * b)
if ac.Cancelled then
return false
end
end
return false
end
end a.dR=function()local ab=a.cache.dR if not ab then ab={c=aa()}a.cache.dR=ab end return ab.c end end do local function aa()a.g()
local ac = a.E().Items.Sprout
local ad = a.i()
local ae = ad.Context
local af = a.k()
.State
local ag = a.m()
local ah = a.aq()
local ai = a.a8()local aj = a.dR()
local ak = a.p()
local al = a.n()
local b = a.be().Farm
local c = a.b()
local d = c.LocalPlayer
local e = c.Lighting
local f = c.RunService.Heartbeat
local g = c.WaitWhile
local h= {}
local i= {}
local j= {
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
local k= {
["Honey Wreath"] = true,
["Beesmas Feast"] = true,
["Honeyday Candles"] = true,
Samovar = true,
Stockings = true,
["Onett's Lid Art"] = true,
}
local function l(m, n)
local o = j[m]
if o and ad.Bees < o then
return false
elseif m == "Coconut Dispenser" and ag.IsMobReady"CoconutCrab"then
return false
elseif
m == "Night Memory Match"
and (e.ClockTime < 19 and e.ClockTime > 5 or ad.Humanoid.WalkSpeed > 50)
then
return false
elseif
(m == "Mythic Meteor Shower" or m == "Free Royal Jelly Dispenser" or m == "Gummy Beacon")
and not af.cannon
then
return false
end
local p
if m == "Strawberry Dispenser" or m == "Honeyday Candles" then
p = "Red HQ"
elseif m == "Blueberry Dispenser" then
p = "Blue HQ"
end
if p and not ag.IsGateOpen(p, n) then
return false
end
return true
end
local function m(n)
for o in af.printer_eggs do
local p = o:gsub(" Egg", ""):gsub(" ", "")
local q = n.Eggs[p] or 0
if q > 0 then
return o
end
end
return nil
end
local function n(o, p, q)
if not l(o, q) or o == "Glue Dispenser" and (q.Eggs.Gumdrops or 0) <= 0 then
return 30
end
if o == "Wind Shrine" then
return ah.GetCooldown(q)
end
local r = workspace:GetServerTimeNow()
if o == "Sticker Printer" then
local s = q.SystemTimes.StickerPrinter
if s and r - s < 3600 then
return 3600 - (r - s)
end
if not m(q) then
return 30
end
else
local s = h[o]
local t = if not s then i[o] else nil
if not s and not t then
local u = p:FindFirstChild"Cooldown"
local v = if not s then p:FindFirstChild"PlaytimeCooldown"else nil
if u and u:IsA"NumberValue"then
local w = u.Value
s = w
h[o] = w
elseif v and v:IsA"NumberValue"then
local w = v.Value
t = w
i[o] = w
else
return 300
end
end
if not s and not t then
return 300
end
local u = q.ToyTimes[o]
if s and u and math.floor(r) - u < s then
return s - (math.floor(r) - u)
end
if t then
local v = ag.StatTools.GetTotalPlaytime(q, true)
if not v then
return 30
end
local w = q.ToyPlaytimes
local x = v - (w and w[o] or 0)
if x < t then
return t - x
end
end
end
local s, t = ag.Button("Toys", true, d, p)
return if s and t ~= "Red" then 0 else 30
end
local function o(p)
local q = if p == "Snow Machine" then "Blue Flower Field"
elseif p == "Honeystorm" then "Clover Field"
else nil
if q then
al.Set(q)
end
local r= {
Loot = true,
Loot2 = p ~= "Snow Machine",
IgnoreMask = true,
IgnoreMats = true,
IgnoreConvert = true,
IgnoreSprinklers = true,
IgnoreStatus = true,
}
if not q then
r.Origin = ad.Root.Position
r.Range = 25
r.IgnoreField = true
r.IgnoreFlower = true
r.IgnorePrio = true
r.IgnoreHeight = p ~= "Onett's Lid Art"
end
local s = table.clone(ae)
local t = os.clock() + (if q then 35 else 5)
while not ae.Cancelled and ad.Active and af.autofarm and os.clock() < t do
b(r)
f:Wait()
end
if ae.Cancelled then
return false
end
table.clear(ae)
for u, v in s do
ae[u] = v
end
return true
end
local function p(q)
if q == "Stockings" then
return
end
local r = tick()
local s
g(function()
local t = debug.getupvalue(ag.CameraCutScenes, 3)
local u = if type(t) == "table" then t[1] else nil
if u and not u.Completed and u.StartTick >= r - 1 then
if q ~= "Beesmas Feast" or u.ShowDur == 0.41 then
s = u
return false
end
end
return not ae.Cancelled
end, if q == "Beesmas Feast" then 10 else 5)
if s then
g(function()
return not ae.Cancelled and not s.Completed
end, 5)
end
end
local function q(r, s, t)
local u = ad.Console
u.Status(true, "Doing", r)
if not ai.Move(s.Position, r, t, true) then
if ae.Cancelled or not aj(s.Position, r) then
return false
end
end
local v = ag.Cache()
local w = s.Instance
if n(r, w, v) > 0 then
return true
end
if r == "Wind Shrine" then
return ah.Donate()
elseif r == "Sticker Printer" then
local x = m(v)
local y = ag.StickerPrinterAnimator
if x and not y.IsAnimating then
u.Status(nil, "Doing", r, `({x})`)
ag.Event.StickerPrinterActivate(x)
g(function()
return not ae.Cancelled and not y.IsAnimating
end, 5)
end
return not ae.Cancelled
end
local x = r == "Sprout Summoner" and af.sprouts_enabled
local y= {}
if x then
for A in ac do
y[A] = true
end
end
local A = r:find("Field Booster", 1, true) ~= nil
local B = if A then ak.Signature() else ""
u.Status(nil, "Doing", r)
ag.Button("Toys", false, d, w)
local C = g(function()
if ae.Cancelled then
return false
end
local
C, D =ag.Button("Toys", true, d, w)
return D ~= "Red"
end, 5)
if ae.Cancelled then
return false
end
if not C then
local D = ag.Button("Toys", true, d, w)
u.Warn(`{r} does not work now: "{D or "no button"}"`)
return false
end
u.Log("Used", r)
if A then
g(function()
return not ae.Cancelled and ak.Signature() == B
end, 4)
elseif k[r] then
p(r)
return not ae.Cancelled and o(r)
elseif r == "Snow Machine" or r == "Honeystorm" then
return o(r)
elseif r:find("Memory Match", 1, true) then
g(function()
return not ae.Cancelled
end, 2)
return false
elseif x then
local D = g(function()
if ae.Cancelled then
return false
end
for D in ac do
if not y[D] then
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
DoToy = q,
GetCooldown = n,
}
end a.dS=function()local ab=a.cache.dS if not ab then ab={c=aa()}a.cache.dS=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.dv().Timers
local ad = a.bk()
local ae = a.dS()
local af = a.a5()
local ag = {
{ Name = "Coconut Crab", Spawner = "CoconutCrab" },
{ Name = "Tunnel Bear", Spawner = "TunnelBear" },
{ Name = "King Beetle", Spawner = "King Beetle Cave" },
{ Name = "Stump Snail", Spawner = "StumpSnail" },
}
local ah = { "Field Booster", "Blue Field Booster", "Red Field Booster", "Wealth Clock" }
return function()
local ai= {}
local aj= {}
local function ak(al, b)
if not b or b == math.huge then
return
elseif b <= 0 then
table.insert(ai, al)
else
table.insert(aj, { Name = al, Left = b })
end
end
for al, b in ad.List() do
ak(b.Name, b.Left)
end
for al, b in ag do
ak(b.Name, ab.MobTimeLeft(b.Spawner))
end
for al, b in ac(ab.MobTimeLeft) do
if b.Ready > 0 then
ak(if b.Ready > 1 then `{b.Ready} {b.Name}s` else b.Name, 0)
else
ak(b.Name, b.Next)
end
end
ak("Stick Bug (free)", af.FreeEntry())
local al = ab.Cache()
for b, c in ah do
local d = workspace.Toys:FindFirstChild(c)
if d then
ak(c, ae.GetCooldown(c, d, al))
end
end
table.sort(aj, function(b, c)
return b.Left < c.Left
end)
return ai, aj
end
end a.dT=function()local ab=a.cache.dT if not ab then ab={c=aa()}a.cache.dT=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
.GetUpdateEvent
local ad = a.du()
local ae = a.M()
.FormatTime
local af = a.dT()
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
for al = 1, ag do
local b = ak[al]
ah(`next_up{al}`, if b then `{ae(b.Left)}  {b.Name}` else "")
end
end
task.wait(2)
end
task.wait(1)
end
end)
return true
end a.dU=function()local ab=a.cache.dU if not ab then ab={c=aa()}a.cache.dU=ab end return ab.c end end do local function aa()
local ab = 10
local ac = 300
local ad = { "ban", "kicked", "moderat", "another device", "same account", "different device", "273", "267" }
local function ae(af)	return math.min(ab * 2 ^ (af - 1), ac)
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
end a.dV=function()local ab=a.cache.dV if not ab then ab={c=aa()}a.cache.dV=ab end return ab.c end end do local function aa()
local ab = a.k()
.State
local ac = a.i()
local ad = a.X()
local ae = a.f()
local af = a.h()
local ag = a.dV()
local ah = a.bm()
local ai = a.bt()
local aj = a.b()
local ak = aj.GuiService
local al = aj.TeleportService
local b = aj.LocalPlayer
local c= queue_on_teleport
local d
local function e()
local f = false
local g = 0
while ab.auto_rejoin do
g += 1
task.wait(ag.Wait(g))
if not ab.auto_rejoin then
return
end
if not f and type(c) == "function" then
f = pcall(c, ag.StartCode(ai))
end
pcall(function()
(al ):Teleport(game.PlaceId, b)
end)
end
end
local function f(g)
if g == "" or d then
return
end
d = g
ah.Disconnected(g)
if not ab.auto_rejoin then
return
elseif not ag.May(g) then
warn("Atlas BSS Plus: not joining again after:", g)
return
end
ad.Add("rejoin", e)
end
return function()
local g, h = pcall(function()
local g= (ak ).ErrorMessageChanged
af.Add("disconnected", g:Connect(f))
end)
if not g then
ae.Record("auto rejoin", tostring(h))
end
if ab.auto_rejoin and type(c) ~= "function" then
local i = ac.Notify
if i then
i(
"Auto Rejoin",
"Your executor can't start the script again by itself. Put the loadstring in its autoexec folder",
{ Type = "warning", Duration = 10 }
)
end
end
end
end a.dW=function()local ab=a.cache.dW if not ab then ab={c=aa()}a.cache.dW=ab end return ab.c end end do local function aa()
local ab = a.dW()
ab()
a.k()
.OnChange("auto_rejoin", function(ac)
if ac then
ab()
end
end)
return true
end a.dX=function()local ab=a.cache.dX if not ab then ab={c=aa()}a.cache.dX=ab end return ab.c end end do local function aa()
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
for b, c in ah do
if c and string.find(al, b, 1, true) then
local d, e = af[al] or 0, ag[al] or 0
ai = ai or d > e
aj = aj or d < e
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
local b = ad(ah)
local c, d = false, false
for e, f in b do
local g = al[e] or 0
c = c or f > g
d = d or f < g
end
for e, f in al do
d = d or not b[e] and f > 0
end
if not d then
return if c then "new" else "old"
elseif not c then
return "old"
end
local e, f = ac(ag), ac(ai)
if e ~= f and e > 0 and f > 0 then
return if e > f then "new" else "old"
end
return ae(b, al, ak or {})
end
return { Compare = af }
end a.dY=function()local ab=a.cache.dY if not ab then ab={c=aa()}a.cache.dY=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.i()
local ad = a.k()
.Values
local ae = a.dY()
local af = a.as()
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
local function al(b, c)
local d = b:FindFirstChild(c)
return if d and d:IsA"TextLabel"then d.Text else ""
end
local function b()
local c = ah.PlayerGui:FindFirstChild"ScreenGui"
local d = if c then c:FindFirstChild"RewardsPopUp"else nil
if not aj or not d or not d:IsA"GuiObject"or not d.Visible then
return nil
end
local e = d:FindFirstChild"AmuletFrame"
local f = if e then al(e, "InfoNew") else ""
local g = if e then al(e, "Title") else ""
local h = if f ~= "" then aj.GetGroup(g) else nil
if not e or not h then
return nil
end
local i = ((ab.Cache() )).Amulets
local j = if i then i[h] else nil
return { Type = g, Group = h, New = f, Old = al(e, "InfoOld"), OldType = j and j.Type }
end
local function c()
local d= ai.Gui.RewardsPopUp
ab.SecureCall((require )(d).Close, d)
end
local d
local function e()
local f = b()
if not f then
d = nil
return
end
local g = ak[f.Group]
if not g then
return
end
local h, i = ad[g] == true, ad[`{g}_old`] == true
if not h and not i then
return
end
local j= ad.amulet_prefer
local k = if h
then ae.Compare(
f.Type,
f.New,
f.OldType,
f.Old,
if type(j) == "table" then j else nil
)
else "old"
local l = ac.Console
if k == "new" then
ab.Event.ClientAcceptAmulet(f.Group, f.Type, f.New)
c()
l.Log("Equipped the new", f.Type)
elseif k == "old" or i then
ab.Event.ClientRejectAmulet(f.Group, f.Type)
c()
l.Log("Kept the old amulet instead of the new", f.Type)
elseif d ~= f.New then
d = f.New
local m = ac.Notify
if m then
m(
f.Type,
"Better in some lines and worse in others. Choose yourself",
{ Type = "info", Duration = 15 }
)
end
end
end
return { Offer = b, Answer = e }
end a.dZ=function()local ab=a.cache.dZ if not ab then ab={c=aa()}a.cache.dZ=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.dZ()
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
end a.d_=function()local ab=a.cache.d_ if not ab then ab={c=aa()}a.cache.d_=ab end return ab.c end end do local function aa()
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
end a.d0=function()local ab=a.cache.d0 if not ab then ab={c=aa()}a.cache.d0=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.p()
local ah = a.d0()
local ai = a.n()
local aj = 4
local ak = 12
local al = 60
local b = ah.Limit(ak)
local c = -math.huge
local function d()
if not ad.boosters_enabled or not ad.autofarm or ae.Boosting then
return
end
local e = af.Cache()
if af.StatTools.CheckIfRoboBearChallengeIsActive(e) then
return
end
local f = ag.Running()
local g = {
Wanted = ad.boosters_wanted,
Time = ad.boosters_dice_time,
Keep = ad.boosters_dice_keep,
Required = ad.boosters_required,
}
local h = ae.FarmingFieldName
local i = e.PlayerActiveTimes.Glitter
if
ad.boosters_allowed.Glitter
and h
and not ad.boosters_fields_bl[h]
and ai.Find(ae.Root.Position) == h
and ah.WantsGlitter(
f[h],
e.Eggs.Glitter or 0,
if i then workspace:GetServerTimeNow() - i else nil,
g
)
and os.clock() - c > al
then
c = os.clock()
assert(ae.Console).Log"Using Glitter"
af.Event.PlayerActivesCommand{ Name = "Glitter" }
return
end
local j = ah.Choose(f, function(j)
return ai.FieldNames[j] == true and not ad.boosters_fields_bl[j]
end, ad.boosters_allowed, e.Eggs, g)
if not j or not b(os.clock()) then
return
end
local k = af.EggTypes[j].DisplayName
local l = ae.Console
l.Log("Rolling", k)
af.Event.PlayerActivesCommand{ Name = k }
end
ab.Add("dice", function()
while true do
task.wait(aj)
pcall(d)
end
end)
return true
end a.d1=function()local ab=a.cache.d1 if not ab then ab={c=aa()}a.cache.d1=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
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
local al = ae.Notify
if al then
al("Stop Timer", `Stopped after {aj} hours`, { Type = "info", Persistent = true })
end
end
end
end)
return true
end a.d2=function()local ab=a.cache.d2 if not ab then ab={c=aa()}a.cache.d2=ab end return ab.c end end do local function aa()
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
end a.d3=function()local ab=a.cache.d3 if not ab then ab={c=aa()}a.cache.d3=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.m()
local ad = a.k()
local ae = ad.State
local af = a.d3()
local ag= {}
local function ah()
local ai= ad.Values.discard_stickers
if type(ai) ~= "table" or not next(ai) then
return false
end
local aj= ad.Values.stacker_stickers
local ak= {}
for al, b in ai do
ak[al] = b and not (type(aj) == "table" and aj[al])
end
local al= {}
local b= {}
for c, d in ((ac.Cache() )).Stickers.Book do
local e = d:GetTypeDef()
local f = `{d.CreatorID}/{d.CreationID}/{d.RandomID}`
if e and not ag[f] and not al[f] then
al[f] = d
table.insert(b, {
Key = f,
Name = e.Name,
Kind = d:GetCosmeticType(),
Placed = d:IsPlaced(),
})
end
end
local c = af.Extra(b, ak, ae.discard_keep)[1]
if not c then
return false
end
ag[c] = true
local d = ab.Console
d.Log("Discarded", al[c]:GetDisplayName())
ac.Event.StickerDiscard(al[c], false)
return true
end
return { Once = ah }
end a.d4=function()local ab=a.cache.d4 if not ab then ab={c=aa()}a.cache.d4=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
.State
local ad = a.d4()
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
end a.d5=function()local ab=a.cache.d5 if not ab then ab={c=aa()}a.cache.d5=ab end return ab.c end end do local function aa()local ab = a.X()
local ac = a.k()
.State
local ad = a.bv()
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
end a.d6=function()local ab=a.cache.d6 if not ab then ab={c=aa()}a.cache.d6=ab end return ab.c end end do local function aa()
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
end a.d7=function()local ab=a.cache.d7 if not ab then ab={c=aa()}a.cache.d7=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.i()
local ad = a.k()
local ae = a.M()
local af = a.d7()
local ag = a.b()
local ah = ag.HttpService
local ai = ag.LocalPlayer
local aj = `atlas/_honey_{ai.UserId}.json`
local ak = 60
local al = 7
local b= {}
do
local c, d = pcall(function()
return if isfile(aj) then ah:JSONDecode(readfile(aj)) else nil
end)
for e, f in if c and type(d) == "table" then d else {} do
if type(e) == "string" and string.find(e, "^%d+%-%d+%-%d+$") and tonumber(f) then
af.Add(b, e, (tonumber(f) ))
end
end
end
local function c()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(aj, ah:JSONEncode(b))
end)
end
local function d()
local e = af.Latest(b, al)
local f = ad.GetUpdateEvent"home_today"
if f then
f(`Today: {ae.FormatNum(b[(os.date"%Y-%m-%d")] or 0)}`)
end
for g = 1, al do
local h = ad.GetUpdateEvent(`honey_day{g}`)
local i = e[g]
if h then
h(if i then `{i.Day}: {ae.FormatNum(i.Honey)}` elseif g == 1 then "Nothing yet" else "")
end
end
end
ab.Add("honey_days", function()
local e = ai.CoreStats.Honey
local f = e.Value
local g = os.clock()
local h = false
while true do
local i = e.Value
if i > f then
af.Add(b, (os.date"%Y-%m-%d"), i - f)
h = true
end
f = i
local j = ac.SelectedTab
if j and j.Name == "Home" then
d()
end
if h and os.clock() - g >= ak then
g = os.clock()
h = false
c()
end
task.wait(2)
end
end)
return true
end a.d8=function()local ab=a.cache.d8 if not ab then ab={c=aa()}a.cache.d8=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.i()
local ad = a.k()
.State
local ae = a.m()
local af = a.p()
local ag = a.n()
local ah = a.a3()
local ai = a.cY()
local aj = a.M()
local ak = a.f()
local al = a.E().Items
local b = a.U()
local c = a.b()
.LocalPlayer
local d = 0.5
local e = 600
local f = 10
local g = 250
local h = 1
local i= {
puffshrooms = " for a Puffshroom",
sprouts = " for a Sprout",
guiding = " for a Guiding Star",
anomaly = " for an anomaly",
boostfirst = " because it is boosted",
planter_field = " for a planter",
follow = " to follow a player",
}
local j, k = aj.FormatNum, aj.FormatTime
local function l(m, n)
local o = ac.Console
if o then
o.Event(m, n)
end
end
local m = c.CoreStats
local n, o = ai.Watch(), ai.Watch()
local p = 0
local q, r = false, false
local s local t local u = 0
local v= {}
local w = os.clock() + e
local x = m.Honey.Value
local y= x
local A= { Farm = 0, Convert = 0, Way = 0 }
local B= {}
local C= {}
local D, E = 0, 0
local F= {}
local function G()
local H, I =ae.GetBuffInfo"Precision"
local J = n(I, f)
if J then
l("Farm", if J == "up" then "Precision x10" else "Precision is below x10")
end
local K, L = ae.GetBuffInfo"Scorching Star Aura"
local M = o(if K then 1 else nil, 1)
p = math.max(p, L or 0)
if M == "up" then
p = L or 0
l("Farm", "Scorching Star started")
elseif M == "down" then
b.Star(p)
l(
"Farm",
`Scorching Star ended at {p} of {g}, x{string.format(
"%.1f",
2 + 3 * p / g
)} red pollen`
)
end
local N = af.Running()
for O, P in N do
local Q = v[O] or 0
if P.Stacks > Q and P.Stacks >= h then
l("Boost", `{O} is boosted x{P.Stacks} for {k(P.Left)}`)
end
v[O] = P.Stacks
end
for O in v do
if not N[O] then
v[O] = nil
l("Boost", `The boost of {O} is over`)
end
end
end
local function H()
local I= c.Honeycomb.Value
local J = if I then I:FindFirstChild"Phase"else nil
return J ~= nil and J.Value ~= "Idle"
end
local function I(J)
if ad.autofarm ~= q then
q = ad.autofarm
if q and y then
x += m.Honey.Value - y
end
y = if q then nil else m.Honey.Value
l("Info", if q then "Started farming" else "Stopped farming")
end
local K = ac.Humanoid.Health <= 0
if K and not r then
b.Died()
l("Fight", if ac.FieldName then `Died in {ac.FieldName}` else "Died")
end
r = K
local L = os.clock()
local M = H()
if M and not t then
t = L
u = m.Honey.Value
elseif t and not M then
local N = m.Honey.Value - u
local O = L - t
t = nil
if N > 0 and O >= 1 then
b.Trip()
l("Farm", `Converted {j(N)} honey in {math.floor(O + 0.5)}s`)
end
end
G()
if not q then
w += J
b.Skip()
return
end
local N = ac.FarmingFieldName
if N ~= s then
s = N
if N then
local O, P = ac.Task1, ah.State.Current
local Q = if O then O.Name else ""
local R = if P and Q == "quests" then ` for "{P.Title}"` else i[Q] or ""
l("Farm", `Going to {N}{R}`)
end
end
local O = if M
then "Convert"
elseif ac.FieldName and ag.Find(ac.Root.Position) == ac.FieldName then "Farm"
else "Way"
if O == "Farm" then
A.Farm += J
elseif O == "Convert" then
A.Convert += J
else
A.Way += J
end
b.Add(J, O)
local
P, Q =ae.GetBuffInfo"Precision"
D += (Q or 0) * J
E += J
for R, S in al.Precise do
if S.Field == ac.FieldName then
B[R] = B[R] or S.Touched == true
F[R] = B[R]
local T = C[R]
if T then
T.Hit = B[R]
else
local U = ac.Root.Position
local V, W = S.Position.X - U.X, S.Position.Z - U.Z
C[R] = {
Group = al.PreciseGroup[R] or 0,
Away = math.sqrt(V * V + W * W),
Speed = ac.Humanoid.WalkSpeed,
Hit = B[R],
}
end
end
end
for R, S in F do
if not al.Precise[R] then
F[R] = nil
b.Target(S)
end
end
if L >= w then
local R = m.Honey.Value
local S = math.max(R - x, 0)
l("Farm", `10 minutes: {j(S)} honey, {ai.ShareText(A)}`)
local T = ai.PrecisionText(B, D / math.max(E, 1))
if T then
l("Farm", `{T}, {math.floor(al.PreciseConfirm.Sure() * 100 + 0.5)}% at the first try`)
end
local U = ai.GroupText(C)
if U then
l("Farm", U)
end
local V, W = b.Smoothness()
l("Farm", `{math.floor(V + 0.5)} FPS, froze {W} times`)
table.clear(B)
table.clear(C)
D, E = 0, 0
w = L + e
x = R
A = { Farm = 0, Convert = 0, Way = 0 }
end
end
ab.Add("journal", function()
local J = os.clock()
while true do
task.wait(d)
local K = os.clock()
local L, M = pcall(I, K - J)
if not L then
ak.Record("journal", tostring(M))
end
J = K
end
end)
return true
end a.d9=function()local ab=a.cache.d9 if not ab then ab={c=aa()}a.cache.d9=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
local ad = a.bd()
local ae = a.i()
local af = a.du()
local ag = a.R()
local ah = a.U()
local ai = a.cD()
local aj = a.cA()
.Describe
local ak, al = 30, 5
local function b(c, d)
local e = ac.GetUpdateEvent(c)
if e then
e(d)
end
end
local function c()
local d, e, f = pcall(ag.Read)
if not d then
b("home_tip", "Your hive could not be read")
return
end
b("home_tip", if f[1] then `{e.Color} hive. {f[1]}` else `{e.Color} hive, looks good`)
local g, h = pcall(ai.Summarize)
local i = if g and h then h.Suggested[1] else nil
b("home_combo", if i then `Best combo: {aj(i)}` else "")
end
local function d()
local e, f, g = pcall(ah.Read)
if not e then
return
end
b("check_line1", f[1] or "")
b("check_line2", f[2] or "")
local h = ah.Wait()
b(
"check_line3",
if not g
then `Advice in {math.ceil(h / 60)} minutes of farming`
elseif #g == 0 then "Nothing stands out, it goes well"
else `{#g} things can be better`
)
end
ab.Add("home_lines", function()
local e = 0
local f = 0
while true do
if af"Farming"then
b("errands_line", ad.Describe())
end
if af"Home"then
b("home_errands", if ac.State.autofarm then ad.Describe() else "")
local g = ac.State.autofarm
b("home_status", if g then `Now: {ae.StatusText or "starting"}` else "Stopped")
if os.clock() >= f then
f = os.clock() + al
d()
end
if os.clock() >= e then
e = os.clock() + ak
c()
end
end
task.wait(0.5)
end
end)
return true
end a.ea=function()local ab=a.cache.ea if not ab then ab={c=aa()}a.cache.ea=ab end return ab.c end end do local function aa()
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
local function al(b)
local c, d = string.match(string.lower(b), "^%s*([%d%.]+)%s*(%a*)%s*$")
local e = if c then tonumber(c) else nil
if not e then
return nil
elseif d == "" then
return e
end
local f = ak[d or ""]
return if f then e * f else nil
end
local function b(c, d)
local e = table.clone(d)
for f, g in ad do
local h = true
for i, j in d do
if (j.Pollen >= g.Pollen) ~= (j.Stacks >= g.Stacks) then
h = false
break
end
end
if h then
table.insert(e, g)
end
end
table.sort(e, function(f, g)
return f.Pollen < g.Pollen
end)
local f
for g, h in e do
if h.Pollen > c then
if not f then
return nil
end
local i = math.log(c / f.Pollen) / math.log(h.Pollen / f.Pollen)
return math.floor(f.Stacks + (h.Stacks - f.Stacks) * i)
end
f = h
end
return if f then f.Stacks else nil
end
local function c(d, e, f)
if e <= 0 or f <= 0 then
return
end
for g = #d, 1, -1 do
local h = d[g].Pollen / e
if h > 0.8 and h < 1.25 then
table.remove(d, g)
end
end
table.insert(d, { Pollen = e, Stacks = f })
if #d > 20 then
table.remove(d, 1)
end
end
local function d(e)
return if e.Rate and e.Rate > 0 then math.clamp(e.Pollen / e.Rate, 10, 1200) else ae
end
local function e(f)
return `{math.max(math.ceil(f / 60), 0)} min`
end
local function f(g, h)
if g.Pollen <= 0 then
return false, "no balloon at the hive"
end
local i = d(g) + af + ag
local j = g.Stacks > 0 and g.Left > 0
if j and g.Left <= i and (h.When == "Smart" or h.When == "Blessing Timer") then
return true, "the blessing is about to end"
elseif g.Pollen < h.Least then
return false, "the balloon is too small"
elseif h.Hold and g.Busy then
return false, "after the star or boost"
end
if h.When == "Blessing Timer" then
if not j then
return true, "there is no blessing"
elseif g.Left <= h.Timer then
return true, `the blessing has {e(g.Left)} left`
end
return false, `in {e(g.Left - h.Timer)}`
elseif h.When == "Every N Minutes" then
if not g.Since or g.Since >= h.Every then
return true, "it is time"
end
return false, `in {e(h.Every - g.Since)}`
elseif h.When == "Balloon Size" then
if g.Pollen >= h.Size then
return true, "the balloon is big enough"
end
return false, `at {math.floor(g.Pollen / h.Size * 100)}% of the size you chose`
end
if not j then
return true, "there is no blessing"
end
local k = b(g.Pollen, g.Pairs)
local l = if k then k - g.Stacks else 0
if l >= ah then
return true, `about {l} more stacks`
elseif g.AtHive and (l >= ai or g.Left <= aj) then
return true, "you are at the hive anyway"
end
return false, `in {e(g.Left - i)}, or with {ah} more stacks`
end
return {
ParseAmount = al,
Estimate = b,
Learn = c,
ConvertSeconds = d,
Decide = f,
}
end a.eb=function()local ab=a.cache.eb if not ab then ab={c=aa()}a.cache.eb=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.m()
local ae = a.p()
local af = a.eb()
local ag = a.b()
local ah = ag.HttpService
local ai = ag.LocalPlayer
local aj = `atlas/_balloon_{ai.UserId}.json`
local ak = "Balloon Blessing"
local al = 3600
local b = 30
local c = 2
local d = { "Scorching Star Aura", "Pop Star Aura", "Gummy Star Aura" }
local e= { Pairs = {} }
do
local f, g = pcall(function()
return if isfile(aj) then ah:JSONDecode(readfile(aj)) else nil
end)
if f and type(g) == "table" then
for h, i in if type(g.Pairs) == "table" then g.Pairs else {} do
if type(i) == "table" and tonumber(i.Pollen) and tonumber(i.Stacks) then
af.Learn(e.Pairs, i.Pollen, i.Stacks)
end
end
e.Rate, e.At = tonumber(g.Rate), tonumber(g.At)
e.Pollen, e.Seconds = tonumber(g.Pollen), tonumber(g.Seconds)
e.Stacks = tonumber(g.Stacks)
end
end
local function f()
pcall(function()
if not isfolder"atlas"then
makefolder"atlas"
end
writefile(aj, ah:JSONEncode(e))
end)
end
local function g()
local h = ad.Cache().HiveBalloon
return if h and type(h.Pollen) == "number" then h.Pollen else 0
end
local function h()
local i, j = ad.GetBuffInfo(ak)
if not i then
return 0, 0
end
return j or 1, math.max(al - (workspace:GetServerTimeNow() - i), 0)
end
local function i()
if ab.Boosting then
return true
end
for j, k in d do
if ad.GetBuffInfo(k) then
return true
end
end
local j = ab.FieldName
local k = if j then ae.Running()[j] else nil
return k ~= nil and k.Stacks >= c
end
local function j()
local k, l = h()
return {
Pollen = g(),
Stacks = k,
Left = l,
Since = if e.At then math.max(workspace:GetServerTimeNow() - e.At, 0) else nil,
Rate = e.Rate,
Busy = i(),
AtHive = (ai.SpawnPos.Value.Position - ab.Root.Position).Magnitude <= b,
Pairs = e.Pairs,
}
end
local function k(l)
return af.Decide(l or j(), {
When = ac.convert_balloon_when,
Timer = ac.convert_balloon_at * 60,
Every = ac.convert_balloon_every * 60,
Size = af.ParseAmount(tostring(ac.convert_balloon_size)) or 1e12,
Least = af.ParseAmount(tostring(ac.convert_balloon_least)) or 0,
Hold = ac.convert_balloon_hold,
})
end
local l, m = false, -math.huge
local function n()
local o = os.clock()
if o - m >= 1 then
m = o
l = (k())
end
return l
end
local function o(p, q, r)
local s = h()
e.At = workspace:GetServerTimeNow()
e.Pollen, e.Seconds, e.Stacks = p, q, s
if q >= 3 then
local t = p / q
e.Rate = if e.Rate then e.Rate * 0.5 + t * 0.5 else t
end
if s > r then
af.Learn(e.Pairs, p, s)
end
f()
return s
end
return {
Record = e,
Pollen = g,
Blessing = h,
Look = j,
Decide = k,
Wanted = n,
Finished = o,
}
end a.ec=function()local ab=a.cache.ec if not ab then ab={c=aa()}a.cache.ec=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.du()
local ag = a.f()
local ah = a.M()
local ai = a.ec()
local aj = a.eb()
local ak = a.b()
.LocalPlayer
local al = ah.FormatNum
local b = 2
local function c(d, e)
local f = ac.GetUpdateEvent(d)
if f then
f(e)
end
end
local function d(e)	return string.format("%d:%02d", e // 60, e % 60)
end
local function e()
local f = ai.Look()
local g, h = ai.Decide(f)
local i = "Balloon: none at your hive"
if f.Pollen > 0 then
i = `Balloon: {al(f.Pollen)} pollen`
if f.Rate then
i ..= `, about {d(aj.ConvertSeconds(f))} to convert`
end
local j = aj.Estimate(f.Pollen, f.Pairs)
if j then
i ..= `, about x{j}`
end
end
local j = if f.Stacks > 0
then `Blessing: x{f.Stacks}, {d(f.Left)} left`
else "Blessing: none"
local k = if g then `Converts now: {h}` else `Converts: {h}`
if not ad.convert_balloon then
k = "Convert Hive Balloon is off"
end
c("balloon_now", i)
c("balloon_blessing", j)
c("balloon_next", k)
local l = ai.Record
c(
"balloon_last",
if l.Pollen and l.Seconds
then `Last: {al(l.Pollen)} in {d(l.Seconds)} gave x{l.Stacks or 0}`
else "Last: none converted yet"
)
c("home_balloon", `{j}. {i}`)
end
local f, g = 0, 0
local h = 0
local i = 0
local function j()
local k= ak.Honeycomb.Value
local l = if k then k:FindFirstChild"Phase"else nil
local m = l ~= nil and l.Value ~= "Idle"
local n = ai.Pollen()
local o = os.clock()
if m and n > 0 and n < i and f == 0 then
f, g = i, o
h = ai.Blessing()
elseif f > 0 and n == 0 then
local p, q = f, o - g
f = 0
task.wait(b)
local r = ai.Finished(p, q, h)
local s = ae.Console
if s then
s.Event(
"Farm",
`Converted a balloon of {al(p)} in {d(q)}, blessing x{r}`
)
end
elseif f > 0 and not m then
f = 0
end
i = n
end
ab.Add("balloon", function()
while true do
local k, l = pcall(j)
if not k then
ag.Record("balloon", tostring(l))
task.wait(10)
end
if af"Farming"or af"Home"then
pcall(e)
end
task.wait(1)
end
end)
return true
end a.ed=function()local ab=a.cache.ed if not ab then ab={c=aa()}a.cache.ed=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.k()
local ad = a.f()
local ae = a.du()
local af = a.N()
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
local al, b = pcall(ai)
if not al then
ad.Record("boost lines", tostring(b))
end
end
task.wait(ag)
end
end)
return true
end a.ee=function()local ab=a.cache.ee if not ab then ab={c=aa()}a.cache.ee=ab end return ab.c end end do local function aa()a.g()
local ac = a.X()
local ad = a.k()
local ae = a.i()
local af = a.du()
local ag = a.cD()
local ah = a.cA()
local ai = a.cB()
local aj, ak, al = 5, 10, 3
local b = 30
local c = "Best Suggestion"
local function d(e, f)
local g = ad.GetUpdateEvent(e)
if g then
(g )(f)
end
end
local e
local function f()
local g = e
if not g then
return nil, "Hive Combos are not in the game now"
end
local h = ad.Values.combo_pick
if type(h) ~= "string" or h == c then
local i = g.Suggested[1]
return i, if i then nil else "Discover a combo first, then it can be built here"
elseif table.find(g.Active, h) then
return nil, `{h} is active already`
end
for i, j in g.Plans do
if j.Name == h then
return j, nil
end
end
return nil, `{h} does not fit next to your active combos`
end
local function g(h)
return ai.GradeText[ai.Grade(ag.Score(h))]
end
local function h(i)
return ah.Describe(i) .. (if ag.IsGuide(i.Name) then " (new)" else "")
end
local function i()
local j, k = f()
local l = if j then ag.Gives(j.Name) else {}
d("combo_pick_name", if j then h(j) else k or "")
d("combo_pick_grade", if j then `{j.Name}: {g(j.Name)}` else "")
for m = 1, al do
d(`combo_gives{m}`, l[m] or "")
end
d("combo_map", ag.Picture(j))
end
local function j()
local k, l = pcall(ag.Summarize)
e = if k then l else nil
local m = e
if not m then
d("combo_known", if k then "Hive Combos are not in the game now" else "Could not read your hive")
return
end
local n = ag.Swappers()
d("combo_swappers", if n then `Slot Swappers: {n}` else "")
d("combo_known", `Discovered: {m.Known} of {m.Total}`)
d(
"combo_active",
if #m.Active > 0 then `Active: {table.concat(m.Active, ", ")}` else "None active"
)
for o = 1, aj do
local p = m.Suggested[o]
d(
`combo_plan{o}`,
if p
then `{o}. {h(p)}, {g(p.Name)}`
elseif o == 1 then "Nothing to suggest, discover a combo first"
else ""
)
end
local o = ag.Undiscovered()
for p = 1, ak do
local q = o[p]
d(
`combo_tip{p}`,
if q
then `{q.Name}: {if #q.Missing > 0
then `needs {table.concat(q.Missing, ", ")}`
else "you have the bees"}`
elseif p == 1 then "Nothing for the color of your hive"
else ""
)
end
i()
end
ac.Add("combos", function()
local k = 0
while true do
if af"Hive"or not e then
if os.clock() >= k then
k = os.clock() + b
pcall(j)
end
else
k = 0
end
task.wait(1)
end
end)
local function k(l, m, n)
local o = ae.Notify
if o then
o(
l,
if #m > 0 then table.concat(m, "\n") else n,
{ Type = "info", Persistent = #m > 0 }
)
end
end
ad.OnChange("combo_refresh", function()
pcall(j)
end)
ad.OnChange("combo_pick", function()
pcall(i)
end)
ad.OnChange("combo_explain", function()
local l = {}
local m = e
for n = 1, aj do
local o = if m then m.Suggested[n] else nil
if o then
table.insert(l, `{n}. {h(o)}, {g(o.Name)}`)
for p, q in ag.Gives(o.Name) do
table.insert(l, `    {q}`)
end
end
end
k("Combo Suggestions", l, "No combo to suggest")
end)
ad.OnChange("combo_show", function()
local l, m = f()
if not l then
k("Combo Maker", {}, m or "No combo to show")
return
end
local n = {}
for o, p in l.Swaps do
table.insert(
n,
`{o}. {p.Bee} Bee: column {p.FromX}, row {p.FromY} to column {p.ToX}, row {p.ToY}`
)
end
if #l.Missing > 0 then
table.insert(n, `Missing: {table.concat(l.Missing, ", ")}`)
end
if l.LowLevel > 0 then
table.insert(n, `Bees below the needed level: {l.LowLevel}`)
end
k(l.Name, n, "Nothing has to move")
end)
ad.OnChange("combo_tips_read", function()
local l = {}
for m, n in ag.Undiscovered() do
local o = n.Tip
table.insert(
l,
`{o.Name}: {o.Gives}. Bees: {table.concat(o.Bees, ", ")}`
.. (if o.Gifted then ", all gifted" else "")
.. (if o.Mutation then `, with {o.Mutation} mutations` else "")
.. (if o.Shape then `. {o.Shape}` else "")
.. (if ag.IsGuide(o.Name) then ". The Combo Maker can build it" else "")
.. (
if #n.Missing > 0
then `. You need {table.concat(n.Missing, ", ")}`
else ". You have the bees"
)
)
end
if #l > 0 then
table.insert(l, "From player guides, the game shows the bees only after the discovery.")
end
k("Worth Discovering", l, "Nothing to tell for the color of your hive")
end)
return true
end a.ef=function()local ab=a.cache.ef if not ab then ab={c=aa()}a.cache.ef=ab end return ab.c end end do local function aa()
local ab = 60
local ac = 2
local ad= { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" }
local function ae()
return { Minutes = {}, Honey = 0, Boost = false, Since = nil }
end
local function af(ag, ah, ai, aj)
local ak = ag.Since or ah
ag.Since = ak
ag.Honey += math.max(ai, 0)
ag.Boost = ag.Boost or aj
if ah - ak < 60 then
return false
end
local al = math.min(math.floor((ah - ak) / 60), ab)
for b = 1, al do
table.insert(ag.Minutes, { Honey = ag.Honey / al, Boost = ag.Boost })
if #ag.Minutes > ab then
table.remove(ag.Minutes, 1)
end
end
ag.Honey, ag.Boost = 0, false
ag.Since = ah - (ah - ak) % 60
return true
end
local function ag(ah, ai)
local aj, ak = 0, 0
for al = math.max(ai - ac, 1), math.min(ai + ac, #ah) do
aj += ah[al].Honey
ak += 1
end
return aj / ak
end
local function ah(ai, aj)
local ak = ai.Minutes
local al = ab / aj
local b= {}
local c = 0
for d = 1, aj do
local e = #ak - math.floor((aj - d) * al)
local f = #ak - math.floor((aj - d + 1) * al) + 1
if e < 1 then
continue
end
local g, h, i = 0, 0, false
for j = math.max(f, 1), e do
g += ag(ak, j)
h += 1
i = i or ak[j].Boost
end
local j = g / math.max(h, 1)
c = math.max(c, j)
table.insert(b, { Height = j, Boost = i })
end
for d, e in b do
e.Height = if c > 0 then e.Height / c else 0
end
return b
end
local function ai(aj, ak)
local al= {}
for b = ak, 1, -1 do
local c = ""
for d, e in aj do
local f = if e.Height > 0 then math.max(math.round(e.Height * ak * #ad), 1) else 0
local g = f - (b - 1) * #ad
c ..= if g <= 0 then " " else ad[math.min(g, #ad)]
end
table.insert(al, c)
end
return table.concat(al, "\n")
end
local function aj(ak)
local al = ak.Minutes
local b, c = 0, 0
for d, e in al do
b = math.max(b, ag(al, d))
c += e.Honey
end
return b, if #al > 0 then c / #al * 60 else 0
end
return { New = ae, Add = af, Bars = ah, Text = ai, Summary = aj }
end a.eg=function()local ab=a.cache.eg if not ab then ab={c=aa()}a.cache.eg=ab end return ab.c end end do local function aa()
local ab = a.eg()
return ab.New()
end a.eh=function()local ab=a.cache.eh if not ab then ab={c=aa()}a.cache.eh=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = a.X()
local ae = a.b()
local af = ae.HttpService
local ag = a.aw()
local ah = a.ax()
local ai = a.ay().GetUrl
local aj = a.M()
.FormatNum
local ak = a.eg()
local al = a.eh()
local b = request or http_request
local c, d = 30, 5
local e = 3
local f = -math.huge
local function g()	local h = ac.webhook_graph_url
return if h ~= "" then h else ac.webhook_url
end
local function h(i, j, k)
local l = ab.Notify
if l then
l(i, j, { Type = if k then "success" else "error" })
end
end
local function i(j)	local k, l = ak.Summary(al)
local m = ah.Graph{
Graph = ak.Text(ak.Bars(al, c), d),
Minutes = #al.Minutes,
Best = aj(k),
Hour = aj(l),
Timestamp = DateTime.now():ToIsoDate(),
Icon = ai"icon.png",
Test = j,
}
return ag.Send(b , g(), af:JSONEncode(m))
end
local function j()
ad.Cancel"webhook_graph"
if not ab.Active or not ab.Notify or not ac.webhook_graph then
return
elseif not ag.ValidateUrl(g()) then
h("Graph", "Enter a valid Discord webhook URL, here or above.", false)
return
end
ad.Add("webhook_graph", function()
local k = 0
while ab.Active and ac.webhook_graph do
task.wait(math.clamp(ac.webhook_graph_interval, 10, 120) * 60)
if not ab.Active or not ac.webhook_graph then
break
end
local l, m = i(false)
k = if l then 0 else k + 1
local n = ab.Console
if not l and n then
n.Warn("Graph:", m)
end
if k >= e then
h("Graph paused", "Three requests failed. Check the URL and turn it on again.", false)
return
end
end
end)
end
local function k()
if not ab.Active or ad.Get"webhook_graph_test"then
return
elseif os.clock() - f < 5 then
h("Graph", "Please wait before sending another test.", false)
return
end
f = os.clock()
ad.Add("webhook_graph_test", function()
local l, m = i(true)
if ab.Active then
h("Graph test", if l then "Test graph sent." else m or "Webhook request failed.", l)
end
end)
end
return { Refresh = j, Test = k }
end a.ei=function()local ab=a.cache.ei if not ab then ab={c=aa()}a.cache.ei=ab end return ab.c end end do local function aa()
local ab = a.X()
local ac = a.i()
local ad = a.k()
local ae = a.eg()
local af = a.eh()
local ag = a.M()
.FormatNum
local ah = a.b()
.LocalPlayer
local ai = a.ei()
local aj = 60
local ak = 2
local function al()
local b = ad.GetUpdateEvent"honey_graph"	local c = ad.GetUpdateEvent"honey_graph_line"	if b then
b((ae.Bars(af, aj) ))
end
if c then
local d, e = ae.Summary(af)
c(
if #af.Minutes == 0
then "The first bar comes after a minute"
else `Best {ag(d)} a minute, {ag(e)} an hour on average`
)
end
end
ab.Add("honey_graph", function()
local b = ah.CoreStats.Honey
local c = b.Value
local d
while true do
local e = b.Value
local f = ae.Add(af, os.clock(), math.max(e - c, 0), ac.Boosting ~= nil)
c = e
local g = ac.SelectedTab
if g and g.Name == "Home" then
if f or d ~= g then
al()
end
d = g
else
d = nil
end
task.wait(ak)
end
end)
ai.Refresh()
ad.OnChange("webhook_graph", ai.Refresh)
ad.OnChange("webhook_graph_url", ai.Refresh)
ad.OnChange("webhook_graph_interval", ai.Refresh)
ad.OnChange("webhook_graph_test", ai.Test)
return true
end a.ej=function()local ab=a.cache.ej if not ab then ab={c=aa()}a.cache.ej=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.m()
local af = a.n()
local ag = a.dS()
local ah = a.K()
local ai = a.N()
local function aj(ak)	local al = ah.BoosterOf(ak)
local b = ad.rbc_enabled and ad.rbc_boosters and ad.rbc_booster_srbc
if not al or not ad.boost_booster or b then
return true
end
local c = workspace.Toys:FindFirstChild(al)
local d = if c then c:FindFirstChild"Platform"else nil
if not c or not d or not d:IsA"BasePart"then
return true
elseif ag.GetCooldown(al, c, ae.Cache()) > 0 then
return true
end
return ag.DoToy(al, { Instance = c, Position = d.Position }) or not ac.Context.Cancelled
end
ab.Add("boost_mode", function(ak)
local al = ai.Current()
if not al then
return true
end
local b = ac.Console
if al.Phase == "Booster" and not al.BoosterDone then
if aj(al.Field) then
al.BoosterDone = true
end
return false
end
local c = ai.FieldOf(al)
af.Farm(c)
b.Status(true, `{al.Level} boost: {ai.Describe()}`)
return "farm"
end)
return nil
end a.ek=function()local ab=a.cache.ek if not ab then ab={c=aa()}a.cache.ek=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.m()
local ai = a.E().Items
local aj = a.n()
local ak = a.p()
local al = a.a3()
local b = a.dR()
local c = a.dS()
local d = a.bd()
local e = a.a8().FarmParticle
local f = a.bX()
.Run
local g = a.ad()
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
local x
local function y()
if ah.GetBuffInfo(l) then
return true
end
return os.clock() - w < q and aj.Find(af.Root.Position) == k
end
local function A()
if not ae.quest_enabled or not ae.quest_ants then
return false
end
al.Refresh()
for B, C in al.State.Priority do
if C.Type == "Ant" then
return true
end
end
return false
end
local function B(C)
local D = workspace.Toys:FindFirstChild(C)
local E = if D then D:FindFirstChild"Platform"else nil
return D, if E and E:IsA"BasePart"then E else nil
end
local function C()
local D, E = B"Ant Pass Dispenser"
v = os.clock() + p
if not D or not E or c.GetCooldown("Ant Pass Dispenser", D, ah.Cache()) > 30 then
return false
end
return c.DoToy("Ant Pass Dispenser", { Instance = D, Position = E.Position })
end
local function D()
local E, F = B"Ant Challenge"
if not E or not F then
u = os.clock() + o
return true
end
local G = af.Console
G.Status(nil, "Starting the Ant Challenge")
if not b(F.Position, "Ant Challenge") then
if not ag.Cancelled then
u = os.clock() + o
end
return false
end
aj.Include(k)
w = os.clock()
ah.Button("Toys", false, i, E)
j(function()
return not ag.Cancelled and not y()
end, 10)
if not y() and not ag.Cancelled then
w = -math.huge
u = os.clock() + o
G.Warn"The Ant Challenge did not start"
end
return false
end
local function E()
local F= {}
for G in ai.Mob do
if string.find(G.Name, "Ant", 1, true) then
local H = G:FindFirstChild"HumanoidRootPart"
if H and H:IsA"BasePart"then
F[H] = if string.find(G.Name, "Giant", 1, true) then r else s
end
end
end
for G in ai.AntFire do
if G:IsA"BasePart"then
F[G.Position] = t
end
end
return if next(F) then F else nil
end
local function F(G)
local H = af.Console
H.Status(true, "Ant Challenge")
aj.Include(k)
if af.FieldName ~= k then
aj.Set(k)
end
local I = af.FieldPosition
if aj.Find(af.Root.Position) ~= k then
e(I, 8)
return false
end
f(G, {
Skip = true,
Stingers = ae.stingers and ae.stingers_wl["Ant Challenge"],
StarSaw = ae.starsaw and ae.starsaw_wl["Ant Challenge"],
})
G.IgnoreConvert = true
G.IgnoreMask = true
G.IgnoreSprinklers = af.SprinklersField == k or nil
G.Avoid = E()
return "farm"
end
ac.Add("ants", function(G)
if y() then
return F(G)
end
if os.clock() < u then
return true
end
u = os.clock() + n
local H = d.Trip()
if not H or H > 0 and H == x then
return true
end
local I = ah.Cache()
if
af.Bees < m
or ak.HoldField()
or ah.StatTools.CheckIfRoboBearChallengeIsActive(I)
or not ae.ant and not A()
then
return true
end
if (I.Eggs.AntPass or 0) < 1 then
if ae.ant_buy_pass and os.clock() >= v and (I.Eggs.Ticket or 0) > 0 then
C()
return false
end
return true
end
x = H
return D()
end)
local function G()
u, v = 0, 0
g()
local H = ae.ant or ae.quest_enabled and ae.quest_ants
ac.Cancel("ants", H, af.Task1, "Cancelled", true)
end
G()
ad.OnChange("ant", G)
ad.Subscribe("quest_ants", G)
ad.OnChange("ant_buy_pass", G)
ad.Subscribe("quest_enabled", G)
return nil
end a.el=function()local ab=a.cache.el if not ab then ab={c=aa()}a.cache.el=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.n()
local ae = a.p()
ab.Add("boostfirst", function()
local af = ae.HoldField()
if not af then
return true
end
ad.Farm(af)
local ag = ac.Console
ag.Status(true, `Farming boosted {af}`)
return "farm"
end)
ab.EnabledTasks.boostfirst = true
return nil
end a.em=function()local ab=a.cache.em if not ab then ab={c=aa()}a.cache.em=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.m()
local af = a.bd()
local ag = a.dS()
local ah = { "Red Field Booster", "Blue Field Booster", "Field Booster" }
local ai = 5
local aj = 0
local ak = false
local al= {}
local function b()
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
local c = ae.Cache()
for d, e in ah do
local f = if ad.boosters_allowed[e] then workspace.Toys:FindFirstChild(e) else nil
if f and ag.GetCooldown(e, f, c) <= 0 then
ak = ak or not al[e]
else
al[e] = nil
end
end
return ak
end
ab.Add("errands", function(c)
local d = b()
if not af.Allowed(d) then
c.Stay = true
elseif d then
for e, f in ah do
al[f] = ad.boosters_allowed[f] or nil
end
ak = false
end
return true
end)
ab.EnabledTasks.errands = true
ac.OnChange("errands_go", af.Go)
for c, d in { "toys_enabled", "quest_enabled", "planters_enabled", "rbc_enabled", "ant" } do
ac.Subscribe(d, function(e, f)
if e == true and not f then
af.Go()
end
end)
end
return nil
end a.en=function()local ab=a.cache.en if not ab then ab={c=aa()}a.cache.en=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.dI()
local ah = a.M()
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
local al, b = ag.Current()
if ai and ai ~= al then
ak()
end
if not al or not af.FieldNames[al] or ag.InRoboBear() then
if not al and not ad.anomaly_farm then
ab.EnabledTasks.anomaly = nil
end
return true
end
local c = ae.Console
if not ai then
ai = al
c.Log(`Anomaly in the {al}, going there`)
end
aj = ag.Level(al) or aj
af.Farm(al)
c.Status(
true,
`Farming the anomaly in {al}{if aj then `, level {aj}` else ""}, {ah(b)} left`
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
end a.eo=function()local ab=a.cache.eo if not ab then ab={c=aa()}a.cache.eo=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.k()
.State
local ad = ab.Context
local ae = a.b()
local af = ae.RunService
local ag = ae.LocalPlayer
local ah = a.E().Items
local ai = a.n()
local aj = a.be().Farm
local ak = { "Token", "BuffToken", "TreatToken", "PriorityToken", "PriorityTokenLoot", "TokenLink" }
local function al(b)	local c = (ah.Field )[b]
if c then
for d, e in ak do
if c[e] and next(c[e]) ~= nil then
return true
end
end
end
return false
end
return function(b, c, d)
ai.Set(b)
local e = os.clock()
local f = e
while os.clock() - e < c and af.Heartbeat:Wait() do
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
if al(b) then
f = os.clock()
elseif os.clock() - f > d then
break
end
end
return true
end
end a.ep=function()local ab=a.cache.ep if not ab then ab={c=aa()}a.cache.ep=ab end return ab.c end end do local function aa()a.g()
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
local b = Vector3.new(math.cos(al), 0, math.sin(al))
local c = af + b * 12
if ac.Find(c) ~= ag then continue end
local d = math.min(ad(c, ah), ad(af + b * 5, ah) + 3)
if d > ai then
ai, aj = d, b
end
end
return aj
end
return ae
end a.eq=function()local ab=a.cache.eq if not ab then ab={c=aa()}a.cache.eq=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.b()
.RunService
local ae = a.a0()
local af = 3
local ag = 3
local ah = 0.7
return function(ai, aj)
local ak, al = ab.FieldPosition, ab.FieldSize
local b = ab.Root
if not ak or not al or ae.Closest(b.Position, b.Position, ai.Position) >= aj then
return true
end
local c = os.clock()
local d = false
local e
while ai.Parent and os.clock() - c < af and ab.Humanoid.Health > 0 and not ac.Cancelled do
local f = b.Position
if ae.Closest(f, f, ai.Position) >= aj + ag then
break
end
local g = ai.Position + ai.AssemblyLinearVelocity * ah
local h = e
if not h or not ae.Good(f, h, g, aj) then
h = ae.Escape(f, g, ak, al, aj + ag)
e = h
end
local i = Vector3.new(h.X - f.X, 0, h.Z - f.Z)
if i.Magnitude < 2 then
break
end
d = true
ab.Humanoid:Move(i.Unit, false)
ad.PreRender:Wait()
end
return not d
end
end a.er=function()local ab=a.cache.er if not ab then ab={c=aa()}a.cache.er=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.m()
local ai = a.n()
local aj = a.dR()
local ak = a.ep()
local al = a.eq()
local b = a.er()
local c = a.bX()
.Run
local d = a.a5()
local e = a.a4()
local f = a.a7()
.Dialog
local g = a.aS().MultiJump
local h = a.M()
.FormatNum
local i = a.b()
local j = i.LocalPlayer
local k = i.WaitWhile
local l = d.Challenge
local m, n = 0.5, 2
local o = 20
local p, q = 600, 7200
local r = 40
local s = 22
local t = 3
local u = 26
local v, w, x = 0, 0, 0
local y = 0
local A local B= {}
local C= {}
local D= {}
local E = false
local F = 0
local G local H
local function I(J)
local K = af.Console
if K then
K.Event("Fight", J)
end
end
local function J()
return ah.StatTools.CheckIfRoboBearChallengeIsActive(ah.Cache()) == true
end
local function K()
E = false
table.clear(D)
I(`Stick Bug Challenge over: level {l.Level}, score {h(l.Score)}`)
local L = H
H = nil
if L and F < ae.stick_deaths then
return ak(L, 25, 4)
end
return true
end
local function L()
w = os.clock() + m
A, B = d.Monsters()
if not ae.stick_totems or os.clock() < x then
return
end
x = os.clock() + n
local M = {}
for N, O in d.Totems() do
local P = D[O.Key]
if not P or os.clock() - P < r then
table.insert(M, O)
end
end
C = M
end
local function M(N)
local O, P = af.Root.Position, N.Position
local Q, R = O.X - P.X, O.Z - P.Z
return O.Y >= P.Y and O.Y < P.Y + 10 and Q * Q + R * R <= 81
end
local function N(O)
local P = O.Position.Y + O.Size.Y / 2
return { X = O.Position.X, Y = P, Z = O.Position.Z, Half = math.min(O.Size.X, O.Size.Z) / 2 }
end
local function O(P)
local Q = workspace:FindFirstChild"Decorations"
local R = if Q then Q:FindFirstChild"JumpGames"else nil
local S = if R then R:FindFirstChild"Mushroom"else nil
local T= {}
for U, V in if S then S:GetChildren() else {} do
if V:IsA"BasePart"then
table.insert(T, V)
end
end
local U = {}
for V, W in T do
U[V] = N(W)
end
local V = af.Humanoid
local W, X = e.Jump(V.JumpPower, workspace.Gravity, V.WalkSpeed)
for Y = 1, t do
local Z = af.Root.Position
local _ = Z.Y - V.HipHeight - af.Root.Size.Y / 2
local am = e.Climb(U, { X = Z.X, Y = _, Z = Z.Z, Half = 0 }, N(P), W, X)
if not am then
return false
end
local an = true
for ao, ap in am do
local aq = U[ap]
if not g(Vector3.new(aq.X, aq.Y + 3, aq.Z)) then
an = false
break
end
task.wait(0.15)
end
if an and g(P.Position + Vector3.new(0, 3, 0)) then
k(function()
return not ag.Cancelled and not M(P)
end, 1.5)
end
if M(P) then
return true
elseif ag.Cancelled or not aj(P.Position, d.NPC) then
return false
end
end
return false
end
local function am()
local an = os.clock()
if not ae.stick_start or an < v then
return true
end
v = an + o
if af.Boosting or J() then
return true
end
local ao = d.FreeEntry()
if not ao or ao > 0 then
v = an + math.clamp(ao or p, o, p)
return true
end
local ap = workspace.NPCs:FindFirstChild(d.NPC)
local aq = if ap then ap:FindFirstChild"Platform"else nil
local P = if ap then ap:FindFirstChild"Available"else nil
if
not ap
or not aq
or not aq:IsA"BasePart"
or P and P:IsA"BoolValue"and not P.Value
then
return true
end
local Q = af.Console
Q.Status(nil, "Going to Stick Bug for the free challenge")
local R = aj(aq.Position, d.NPC)
if ag.Cancelled then
return false
elseif not R or not M(aq) and not O(aq) then
if not ag.Cancelled then
v = os.clock() + q
I"Could not get up to Stick Bug. Talk to him yourself, the script fights along then"
end
return false
end
y += 1
v = os.clock() + (if y < 3 then p else q)
l.Starting = true
ah.Button("NPCs", nil, j, ap)
k(function()
return not ag.Cancelled and not f.Visible
end, 4)
if not f.Visible then
l.Starting = false
end
return false
end
ac.Add("stick_bug", function(an)
local ao = d.Left()
if not ao then
if E then
return K()
end
return am()
elseif not ae.stick_bug and not ae.stick_start or J() then
return true
end
if not E then
E, F, G = true, 0, af.Character
y = 0
I(`Joining the Stick Bug Challenge, {math.floor(ao / 60 + 0.5)} minutes left`)
elseif G ~= af.Character then
G = af.Character
F += 1
if F == ae.stick_deaths then
I(`Died {F} times to Stick Bug, leaving this challenge alone`)
end
end
if F >= ae.stick_deaths then
return true
end
if os.clock() >= w then
L()
end
local ap = ai.Find(af.Root.Position)
local aq, P= e.Goal(
if A then ai.Find(A.Position) else nil,
l.Target,
C,
ao,
ae.stick_totems,
function(aq)
return ai.FieldNames[aq] == true
end
)
if not aq then
return true
end
if af.FieldName ~= aq then
ai.Set(aq)
end
if not P then
H = aq
end
local Q = af.Console
Q.Status(
true,
if P
then `Stick Bug: breaking a totem in {aq}`
else `Stick Bug: level {l.Level} in {aq}, score {h(l.Score)}`
)
if ap == aq then
if P then
if not D[P.Key] then
D[P.Key] = os.clock()
I(`Defense Totem in {aq} ({P.Name})`)
end
an.Origin, an.Range = P.Position, s
end
if A and not b(A, u) then
return false
end
local R = if next(B) then al(af.Root.Position, aq, B) else nil
if R then
af.Humanoid:Move(R, false)
return false
end
c(an, {
Skip = true,
Stingers = ae.stingers and ae.stingers_wl["Stick Bug"],
StarSaw = ae.starsaw and ae.starsaw_wl["Stick Bug"],
})
end
an.Avoid = if next(B) then B else nil
an.AvoidMob = A
an.AvoidMobRange = if A then B[A] else nil
an.IgnoreConvert = not ae.stick_convert or nil
an.IgnoreSprinklers = true
return "farm"
end)
local function an()
v, w = 0, 0
local ao = ae.stick_bug or ae.stick_start
ac.Cancel("stick_bug", ao, af.Task1, "Cancelled", true)
end
an()
for ao, ap in { "stick_bug", "stick_start" } do
ad.OnChange(ap, an)
end
return nil
end a.es=function()local ab=a.cache.es if not ab then ab={c=aa()}a.cache.es=ab end return ab.c end end do local function aa()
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
end a.et=function()local ab=a.cache.et if not ab then ab={c=aa()}a.cache.et=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.m()
local ai = a.E().Items
local aj = a.n()
local ak = a.dS()
local al = a.et()
local am = "Gummy Beacon"
local an = 15
local ao = 300
local ap = 0.5
local aq = 9
local b = { "Goo Ghost", "Slime" }
local c, d = 0, 0
local e= {}
local function f()
d = os.clock() + ap
table.clear(e)
local g = af.Root.Position
for h in ai.Mob do
local i = false
for j, k in b do
i = i or string.find(h.Name, k, 1, true) ~= nil
end
local j = if i and h.Parent then h:FindFirstChild"HumanoidRootPart"else nil
local k = if j and j:IsA"BasePart"then aj.Find(j.Position) else nil
if j and j:IsA"BasePart"and k and aj.FieldNames[k] then
if not ae.gummy_beacon_fields_bl[k] then
table.insert(
e,
{ Name = h.Name, Field = k, Distance = (j.Position - g).Magnitude, Part = j }
)
end
end
end
end
local function g()
local h = workspace.Toys:FindFirstChild(am)
local i = if h then h:FindFirstChild"Platform"else nil
if not h or not i or not i:IsA"BasePart"then
c = os.clock() + ao
return true
end
local j = ak.GetCooldown(am, h, ah.Cache())
if j > 0 then
c = os.clock() + math.min(j, ao)
return true
end
if not ak.DoToy(am, { Instance = h, Position = i.Position }) and not ag.Cancelled then
c = os.clock() + ao
end
return false
end
ac.Add("gummy", function(h)
if ae.gummy_beacon then
if os.clock() >= d then
f()
end
local i = al.Choose(e , af.FieldName)
if i then
if af.FieldName ~= i then
aj.Set(i)
end
local j = af.Console
j.Status(true, `Gummy Invasion: {#e} left, fighting in {i}`)
local k= {}
for l, m in e do
if m.Field == i then
k[m.Part] = aq
end
end
h.Avoid = k
h.IgnoreConvert = true
h.IgnoreSprinklers = true
return "farm"
end
end
if not ae.gummy_beacon_activate or os.clock() < c then
return true
end
c = os.clock() + an
return g()
end)
local function h()
c, d = 0, 0
local i = ae.gummy_beacon or ae.gummy_beacon_activate
ac.Cancel("gummy", i, af.Task1, "Cancelled", true)
end
h()
for i, j in { "gummy_beacon", "gummy_beacon_activate", "gummy_beacon_fields_bl" } do
ad.OnChange(j, h)
end
return nil
end a.eu=function()local ab=a.cache.eu if not ab then ab={c=aa()}a.cache.eu=ab end return ab.c end end do local function aa()a.g()
local _=a.k()
.State
local ad = a.i()
local ae = ad.Context
local af = a.m()
local ag = a.a2().ShopMap
local ah = a.a8().Move
local ai
local function aj(ak, al)
if ai then
if os.clock() < ai then
return true
end
ai = nil
end
local am = ag[ak]
local an
if not am then
return true
end
local ao = af.Cache()
local ap = string.find(ak, "Mask") ~= nil
local aq = if ap then ao.Accessories else ao.Collectors
for b, c in aq do
if c == ak then
an = true
break
end
end
if not an then
return true
end
if not al then
local b = ad.Console
b.Status(nil, "Equiping", ak)
end
for b = 1, 4 do
if ah(am, ak) then
task.wait(0.25)
break
end
if ae.Cancelled or ae.Cancelled2 then
return false
end
if b == 4 then
ai = os.clock() + 60
return true
end
end
local b= {
Type = ak,
Category = if ap then "Accessory" else "Collector",
}
if af.Event.ItemPackageEvent("Equip", b) then
task.wait(0.25)
return true
else
local c = ad.Console
c.Error("Failed to equip", ak)
ai = os.clock() + 60
return true
end
end
return {
Equip = aj,
}
end a.ev=function()local ab=a.cache.ev if not ab then ab={c=aa()}a.cache.ev=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.k()
local ad = ac.State
local ae = a.as()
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
end a.ew=function()local ab=a.cache.ew if not ab then ab={c=aa()}a.cache.ew=ab end return ab.c end end do local function aa()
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
end a.ex=function()local ab=a.cache.ex if not ab then ab={c=aa()}a.cache.ex=ab end return ab.c end end do local function aa()
local ab = a.i()
.Context
local ac = a.h()
local ad = a.F()
local ae = a.m()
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
end a.ey=function()local ab=a.cache.ey if not ab then ab={c=aa()}a.cache.ey=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = ad.Values
local ag = a.i()
local ah = a.b()
.LocalPlayer
local ai = a.E().Items
local aj = a.m()
local ak = aj.Event
local al = a.a8().Move
local am = a.aD()
local an = a.n()
local ao = a.ev().Equip
local ap = a.F()
local aq = a.dS()
local b = a.ew()
local c = a.p()
local d = a.cD()
.ShareWith
local e = a.co()
.Id
local f = a.cl()
.Id
local g = ap.State
local h = a.ex()"rbc"local i, j = false, false
a.ey()
local k = 0.5
local l = 1
local m = 15
local n = 4
local o = 120
local p = 5
local q = 45
local r = 210
local s = 150
local t = ah.PlayerGui.ScreenGui
local u = 0
local v = false
local w = 0
local x local y
local function A(B, C)
u = os.clock() + B
v = C == true
end
local function B(C)
if x ~= C then
x = C
local D = ag.Notify		D("Robo Bear Challenge", C, { Type = "warning", Persistent = true })
end
end
local function C(D)
local E = ag.Console
E.Status(true, D)
end
local function D()
local E = t:FindFirstChild"RoboBearPrompt"
return E ~= nil and E:IsA"GuiObject"and E.Visible
end
local function E()
local F = t:FindFirstChild"RewardsPopUp"
if not F or not F:IsA"GuiObject"or not F.Visible then
return false
end
local G = F:FindFirstChild"AmuletFrame"
local H = if G then G:FindFirstChild"InfoNew"else nil
return H ~= nil and H:IsA"TextLabel"and H.Text ~= ""
end
local function F(G)
return an.FieldNames[G] == true
end
local function G(H)
return if table.find(an.ListBlue(), H)
then "Blue"
elseif table.find(an.ListRed(), H) then "Red"
elseif table.find(an.ListWhite(), H) then "White"
else nil
end
local function H(I)
return I == "Stump Field" and aj.IsMobReady"StumpSnail"
or I == "Coconut Field" and aj.IsMobReady"CoconutCrab"
or I == "Mountain Top Field" and ai.Mondo ~= nil
end
local function I(J)
local K = if J == "Blue"
then ae.rbc_best_blue_field
elseif J == "Red" then ae.rbc_best_red_field
else ae.rbc_best_white_field
local L= if J == "Blue"
then an.ListBlue()
elseif J == "Red" then an.ListRed()
else an.ListWhite()
local M = if ae.rbc_boosters then c.Strongest(L) else nil
if M and F(M) and not H(M) then
return M
elseif F(K) then
return K
end
for N = #L, 1, -1 do
if F(L[N]) and not H(L[N]) then
return L[N]
end
end
return nil
end
local J= {
["Golden Cogmower"] = "Gold Cogmower",
}
local function K(L)
local M = workspace:FindFirstChild(J[L] or L)
local N = if M and M:IsA"Model"then M.PrimaryPart else nil
return if N then an.Find(N.Position) else nil
end
local function L()
return {
available = F,
best = I,
monster = K,
color = G,
current = ag.FieldName,
}
end
local function M(N)
local O = g.Options
local P = ap.ShouldRerollQuest(O, ae, N, g.MaxRerolls, G)
local Q = ap.ChooseQuest(O, ae, N.Round, F, G) or 1
ap.Answered(os.clock())
if P then
ak.RoboBearReroll()
else
ak.RoboBearQuestSelect(Q)
end
end
local function N(O, P)
if not aj.StatTools.HasEventBee(O, "Digital") then
return false
end
for Q, R in P.ActiveBees or {} do
for S in R do
local T = aj.StatTools.GetBeeFile(O, Q, S)
if T and T.Type == "Digital" then
return false
end
end
end
return true
end
local function O(P)
local Q = af[P]
return if type(Q) == "number" then Q else ap.AUTOMATIC
end
local function P(Q)
return O(f(Q))
end
local function Q(R)
return O(e(R))
end
local function R(S, T)
local U, V = ap.ChooseBee(g.Options, ae.rbc_preset, function(U)
local V = aj.StatTools.GetBeeFile(S, U[1], U[2])
local W = if V then aj.BeeTypes:Get(V.Type) else nil
return V, if W then W.ColorType else nil
end, d(T.ActiveBees), Q)
local W = T.RoundBeeRerolls or 0
local X = ae.rbc_reroll_bees
and not V
and g.Retries == 0
and W < ae.rbc_reroll_bees_max
and (S.Eggs.Cog or 0) >= ap.RerollCost(W, T.Round)
and N(S, T)
ap.Answered(os.clock())
if X then
ak.RoboBearReroll()
else
ak.RoboBearBeeSelect(U or 1)
end
end
local function S(T)
local U = ae.rbc_preset
return if not F(T)
then 0
elseif I(U) == T then 0.5
elseif G(T) == U then 0.1
else 0.04
end
local function T(U, V, W)
local X = U.Eggs.Cog or 0
local Y = V.RoundUpgradeRerolls or 0
local Z
local _ = false
if not W and g.Retries == 0 then
Z = ap.ChooseUpgrade(
g.Options,
V,
X,
ae,
aj.RBCUpgrades.GetUpgrades(),
P,
S
)
_ = ae.rbc_reroll_upgrades
and g.Bought == true
and Y < ae.rbc_reroll_upgrades_max
and X >= ap.RerollCost(Y, V.Round)
end
ap.Answered(os.clock())
if Z then
g.Bought = true
ak.RoboBearUpgradeSelect(Z)
elseif _ then
ak.RoboBearReroll()
else
ak.RoboBearRoundStart()
end
end
local function U(V)
local W = os.clock()
if not ae.rbc_buy_pass or W < w then
return false
end
local X = workspace.Toys:FindFirstChild"Robo Pass Dispenser"
local Y = if X then X:FindFirstChild"Platform"else nil
local Z = if X then X:FindFirstChild"CostAmount"else nil
if
not X
or not Y
or not Y:IsA"BasePart"
or not Z
or not Z:IsA"IntValue"
or (V.Eggs.Ticket or 0) < Z.Value
then
return false
end
C"Buying a Robo Pass"
if not al(Y.Position, X.Name) then
A(5)
return true
end
local _, ar = aj.Button("Toys", true, ah, X)
if _ and ar ~= "Red" then
aj.Button("Toys", nil, ah, X)
w = W + math.max(ae.rbc_pass_cooldown * 60, 5)
else
w = W + 60
end
A(3)
return true
end
local ar= {}
local function V(W)
local X = ah.CoreStats.Honey.Value
for Y, Z in { "Glitched", "Blue", "Red", "White" } do
local _ = ar[Z]
if
ae.rbc_buy_drives[Z]
and (not _ or os.clock() - _ > 60)
and ap.CanBuyDrive(Z, W, X)
then
ar[Z] = os.clock()
C(`Buying a {Z} Drive`)
if al(am.DigitalBeeShop, "Digital Bee Shop") then
local as= {
Type = `Robo Bear {Z} Drive`,
Category = "Bundle",
}
ak.ItemPackageEvent("Purchase", as)
end
A(1)
return true
end
end
return false
end
local as = 0
local function W(X)
if g.Attempts >= n then
g.Attempts = 0
B"Couldn't start a round. Talk to Robo Bear yourself to see what they say, trying again in 2 minutes"
A(120, true)
return true
end
local Y = workspace.NPCs:FindFirstChild"Robo Bear"
local Z = if Y then Y:FindFirstChild"Platform"else nil
if not Y or not Z or not Z:IsA"BasePart"then
B"Robo Bear isn't in this server's map, looking again in 15 seconds"
A(15, true)
return true
end
C(X)
if not al(Z.Position, "Robo Bear") then
if not ag.Context.Cancelled then
as += 1
end
if as >= n then
as = 0
B"Couldn't walk to Robo Bear, trying again in 1 minute. Standing next to them first can help"
A(60, true)
return true
end
A(1)
return false
end
as = 0
g.Starting = true
g.StartedAt = os.clock()
g.Attempts += 1
aj.Button("NPCs", nil, ah, Y)
return false
end
local function X(Y)
local Z = string.lower(ae.rbc_preset)
for _, at in { "mask", "tool" } do
local au = af[`rbc_{Z}_{at}`]
local av = af[`rbc_{at}_min_round`]
if
af[`rbc_{at}`] == true
and type(au) == "string"
and type(av) == "number"
and Y >= av
and not ag.Character:FindFirstChild(au)
and not ao(au)
then
return false
end
end
return true
end
local function at(au)
for av, Y in ac.Fallback do
if Y.Name == "convert" then
return Y.FN(au, true) == true
end
end
return true
end
local function au(
av,
Y,
Z
)
local _ = ah.CoreStats
local aw = _.Pollen.Value
local ax, ay, az = ap.ConvertLeft(Y, Z)
if ax + ay > 0 and aw > 0 then
local aA = g.RoundStartedAt
local aB = if aA then os.clock() - aA else math.huge
local aC
if ax > 0 then
aC = aw >= ax or aw >= _.Capacity.Value * 0.98 or az and aB > r
else
aC = az and aB > s
end
if aC then
at(av)
return false
end
end
if ae.convert_honey or aw < _.Capacity.Value * 0.98 then
return true
end
return at(av)
end
local av = 150
local aw= {
Blue = "Blue Field Booster",
Red = "Red Field Booster",
White = "Field Booster",
}
local ax = 0
local function ay(az, aA, aB)
local aC = g.RoundStartedAt
local Y = os.clock()
if
not ae.rbc_boosters
or aB < ae.rbc_boosters_round
or Y < ax
or not aC
or Y - aC > av
then
return true
end
local Z = aw[ae.rbc_preset]
local _ = workspace.Toys:FindFirstChild(Z)
local aD = if _ then _:FindFirstChild"Platform"else nil
if not _ or not aD or not aD:IsA"BasePart"then
ax = math.huge
return true
end
local aE = aq.GetCooldown(Z, _, aA)
if aE > 0 then
ax = Y + math.min(aE, 60)
return true
end
if not aq.DoToy(Z, { Instance = _, Position = aD.Position }) and not az.Cancelled then
ax = os.clock() + 120
end
return false
end
local az = 0
local function aA(aB, aC)
local aD = g.RoundStartedAt
local aE = os.clock()
if
not ae.rbc_stacker
or aC < ae.rbc_stacker_round
or aE < az
or not aD
or aE - aD > av
then
return true
end
az = aE + 30
local Y, Z = b.Next()
local _ = if Y then workspace.Toys:FindFirstChild"Sticker Stack"else nil
local aF = if _ then _:FindFirstChild"Platform"else nil
if not Y or not aF or not aF:IsA"BasePart"then
return true
end
C(`Activating the Sticker Stack with {Z}`)
if al(aF.Position, "Sticker Stack") then
aj.Event.StickerStackActivate(Y)
az = os.clock() + 60
elseif not aB.Cancelled then
az = os.clock() + 120
end
return false
end
local aB = 3
local aC = 0
local aD = -math.huge
local function aE(aF, Y, Z)
if aC ~= aF or os.clock() - aD >= aB then
aC = aF
aD = os.clock()
C(Z)
ak.RoboBearRoundEnd(Y)
end
A(l)
return false
end
local function aF(
Y,
Z,
_
)
local aG = _.ActiveQuest
if not aG or #aG.Tasks == 0 then
return false
end
local aH = _.Round
if ae.rbc_quit_at_round and ap.Completed(_, false) >= ae.rbc_disable_at_round_min then
return aE(aH, true, "Quitting RBC")
end
local aI = g.RoundStartedAt
local aJ = if ae.rbc_gold_cog
and aH <= ae.rbc_gold_cog_max
and aI
and os.clock() - aI < o
then K"Golden Cogmower"
else nil
local aK = aj.QuestProgress(aG.Tasks, Z)
if not aJ and ap.QuestDone(aG, aK) then
return aE(aH, false, `Finishing RBC round {aH}`)
end
if
not X(aH)
or not ay(Y, Z, aH)
or not aA(Y, aH)
or not au(Y, aG, aK)
then
return false
end
local aL = aJ or ap.ChooseField(aG, aK, ae.rbc_preset, L())
if not aL then
B"No unlocked field works for this quest"
return false
end
an.Farm(aL)
if ae.rbc_mask and aH >= ae.rbc_mask_min_round then
Y.IgnoreMask = true
end
for aM, aN in aG.Tasks do
local aO = aK[aM]
if (aN.Type == "Collect Tokens" or aN.Type == "Make Honey") and not (aO and aO[1] >= 1) then
Y.Loot2 = true
break
end
end
Y.RoundRBC = aH
if ae.rbc_materials and aH >= ae.rbc_materials_min then
ac.EnabledTasks.materials = true
end
if ae.rbc_goo_method == "Gumdrops" then
for aM, aN in aG.Tasks do
local aO = aK[aM]
if aN.Type == "Collect Goo" and not (aO and aO[1] >= 1) then
Y.Gumdrops = true
ac.EnabledTasks.materials = true
break
end
end
end
C(if aJ then `RBC round {aH}: Golden Cogmower in {aL}` else `RBC round {aH}: {aL}`)
return "farm"
end
ac.Add("rbc", function(aG)
local aH = aj.Cache()
local aI = ap.Active(aH)
local aJ = if aI and aI.RoundState ~= "Lost" then aI else nil
if aJ and not i and aJ.Round <= 1 then
h.Record()
end
i = aJ ~= nil
local aK = os.clock()
if g.Phase then
u = 0
elseif g.Answer then
g.Answer = nil
u = math.min(u, aK + l)
end
if aK < u then
return v
end
if g.Phase == "end" then
if aK - g.PhaseAt < k then
return false
end
ap.ClearMenu()
C"RBC is over, claiming the rewards"
ak.RoboBearClaimRewards()
aj.CloseRBCPrompt()
A(3)
return false
end
local aL = g.Phase ~= nil or D()
local aM = ae.rbc_disable_at_round_min
local aN = aJ ~= nil and not aL and ap.Running(aJ)
local aO = aJ ~= nil and ap.Completed(aJ, aL) >= aM
if
aO
and not aN
and not g.Starting
and ae.rbc_disable_at_round
and not ae.rbc_quit_at_round
then
B(`Finished round {aM}, turned Auto RBC off`)
ad.Set("rbc_enabled", false)
return true
end
if aL then
if not g.Phase and not ap.Recover(aK) then
local Y = y or aK
y = Y
local Z = if g.Sent then p * 6 else p
if aK - Y > Z then
B"Pick this one yourself, Auto RBC continues from the next menu"
end
return aK - Y > q
end
y = nil
if not aJ or aK - g.PhaseAt < k then
return false
end
local Y = g.Phase
if Y == "quest" then
M(aJ)
elseif Y == "bee" then
R(aH, aJ)
elseif Y == "upgrade" then
T(aH, aJ, aO)
end
return false
end
y = nil
if g.Starting then
if aK - g.StartedAt < m then
return false
end
g.Starting = nil
end
if aj.IsPlayerFrozen() then
return false
end
if aJ and aN then
return aF(aG, aH, aJ)
end
if aJ then
return if V(aH)
then false
else W(`RBC round {aJ.Round} is over, starting the next one`)
end
local Y = ae.rbc_daily
if Y > 0 and h.Count() >= Y then
local Z = ag.Console
if not j then
j = true
Z.Log(`Auto RBC did {h.Count()} today, the next one is tomorrow`)
end
return true
elseif aG.Stay then
return true
end
j = false
if E() then
B"Keep or replace your amulet first, then Auto RBC starts the next challenge"
return true
end
if not table.find(aH.Quests.Completed, "Robo1") then
B(`{ah.Name} hasn't done the Repairing Robo Bear quest, it needs one of each drive`)
return true
end
if (aH.Eggs.RoboPass or 0) <= 0 then
if U(aH) then
return false
end
B(`{ah.Name} has no Robo Passes, Auto RBC starts once there is one`)
return true
end
return W"Starting RBC"
end)
local function aG()
u, w, ax = 0, 0, 0
x = nil
g.Starting = nil
g.Attempts = 0
as = 0
ac.Cancel("rbc", ae.rbc_enabled, ag.Task1, "Cancelled", true)
end
aG()
ad.OnChange("rbc_enabled", aG)
ad.OnChange("rbc_preset", function()
ax = 0
end)
return nil
end a.ez=function()local ab=a.cache.ez if not ab then ab={c=aa()}a.cache.ez=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.m()
local ai = a.n()
local aj = a.dS()
local ak = a.bX()
.Run
local al = a.et()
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
end a.eA=function()local ab=a.cache.eA if not ab then ab={c=aa()}a.cache.eA=ab end return ab.c end end do local function aa()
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
end a.eB=function()local ab=a.cache.eB if not ab then ab={c=aa()}a.cache.eB=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.E().Items
local ah = a.a8()
local ai = a.eB()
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
end a.eC=function()local ab=a.cache.eC if not ab then ab={c=aa()}a.cache.eC=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
.State
local ae = a.i()
local af = ae.Context
local ag = a.E().Items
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
local at = a.a8()local au = a.a_().Pathfind
local av = a.be().Farm
local aw = a.k()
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
for aE, aF in ah do
if aF.Field == aD then
return true
end
end
return false
end
local function aD(aE, aF, aG)
as(aF.Field, true)
while aE.Parent and ak.Heartbeat:Wait() and not af.Cancelled do
av()
end
if af.Cancelled then
return false
end
ag.SproutLooting = true
af.Priority = 0
local aH = os.clock()
local aI, aJ
local aK= {
Loot = true,
}
while not af.Cancelled and os.clock() - aH < 20 and ak.Heartbeat:Wait() do
if ae.Humanoid.Health == 0 then
af.Cancelled = nil
al.CharacterAdded:Wait()
task.wait(1)
continue
end
if not aG or ad.sprouts_collect then
if av(aK) then
aI = os.clock()
end
if aI and os.clock() - aI > 1.5 then
break
end
end
if aJ then
for aL, aM in ah do
if aM.Field == aF.Field then
ag.SproutLooting = nil
ay = aL
az = aM
local aN = ae.Console
aN.Status(nil, "Farming", aM.RarityName, "Sprout in", aM.Field)
return aD(aL, aM, true)
end
end
end
if
ad.sprouts_plant
and ad.field == aF.Field
and ax > 0
and (aF.Field ~= "Stump Field" or not ao"StumpSnail")
and (aF.Field ~= "Coconut Field" or not ao"CoconutCrab")
and (aF.Field ~= "Mountain Top Field" or not ag.Mondo)
and (not ad.sprouts_plant_day and not ad.sprouts_plant_night or ad.sprouts_plant_night and (aj.ClockTime >= 19 or aj.ClockTime <= 5) or ad.sprouts_plant_day and aj.ClockTime < 19 and aj.ClockTime > 5)
and not aC(aF.Field)
then
local aL = ap()
local aM = aL.PlayerActiveTimes["Magic Bean"]
local aN = aL.Eggs.MagicBean
if aN and aN > 0 and (not aM or workspace:GetServerTimeNow() - aM > 5) then
ax -= 1
aA()
an.Event.PlayerActivesCommand{
Name = "Magic Bean",
}
local aO = ae.Console
aO.Log("Planting sprout in", aF.Field)
aH = os.clock()
aI = nil
aJ = true
end
end
end
ag.SproutLooting = nil
return true
end
local function aE()
local aF = ap()
local aG = aF.Eggs.MagicBean
local aH = aB()
if aG and aG > 0 then
local aI = ae.Console
aI.Status(nil, "Planting sprout in", ad.field)
as(ad.field)
if ar(ae.Root.Position) ~= ad.field then
if not at.GummyLeave() then
return false
end
if not au(ae.FieldPosition, ad.field) then
return false
end
end
local aJ = aF.PlayerActiveTimes["Magic Bean"]
if aJ and workspace:GetServerTimeNow() - aJ < 5 then
am(function()
return not af.Cancelled and aB() <= aH
end, 5)
if af.Cancelled then
return false
end
if aB() > aH then
return true
end
end
ax -= 1
aA()
an.Event.PlayerActivesCommand{
Name = "Magic Bean",
}
am(function()
return not af.Cancelled and aB() <= aH
end, 5)
if af.Cancelled then
return false
end
if aB() > aH then
return true
end
end
return true
end
ac.Add("sprouts", function(aF)
if not next(ah) and not (ad.sprouts_plant and ax > 0) then
ac.EnabledTasks.sprouts = nil
return true
end
if ay and (not ay.Parent or not ag.SproutCurrentRarity) then
ay = nil
az = nil
ag.SproutCurrentRarity = nil
end
local aG = ay ~= nil
if not aG then
local aH
local aI, aJ
local aK = ae.Root.Position
for aL, aM in ah do
local aN = aM.Field
local aO = aM.Rarity
if
(
aN == ad.field
or ad.sprouts_enabled and not ad.sprouts_rarity_bl[aM.RarityName]
)
and not (
aN ~= ad.field and ad.sprouts_fields_bl[aN]
or aN == "Stump Field" and ao"StumpSnail"
or aN == "Coconut Field" and ao"CoconutCrab"
or aN == "Mountain Top Field" and ag.Mondo
)
then
local b = aM.Pos
local c = b.X - aK.X
local d = b.Z - aK.Z
local e = c * c + d * d
if
not aI
or not aJ
or aO > aI.Rarity
or aO == aI.Rarity and e < aJ
then
aH = aL
aI = aM
aJ = e
end
end
end
if aH and aI then
ay = aH
az = aI
ag.SproutCurrentRarity = aI.Rarity
end
end
local aH = ay
local aI = az
if not aH or not aI then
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
return aE()
end
return true
end
if not aG then
local aJ = ae.Console
aJ.Status(nil, "Farming", aI.RarityName, "Sprout in", aI.Field)
end
return aD(aH, aI)
end)
return nil
end a.eD=function()local ab=a.cache.eD if not ab then ab={c=aa()}a.cache.eD=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = ab.Context
local ad = a.k()
.State
local ae = a.h()
local af = a.n()
.Find
local ag = a.L()
local ah = ag.EnabledTasks
local ai = a.E().Items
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
local function an(ao)	local ap = ao:FindFirstChild"Puffball Top"	local aq = if ap then ap:FindFirstChild"Attachment"else nil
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
end a.eE=function()local ab=a.cache.eE if not ab then ab={c=aa()}a.cache.eE=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.E().Items
local ai = ah.Puffshroom
local aj = a.eE()
local ak = a.a3()
.State
local al = a.b()
.RunService
local am = a.m()
local an = am.GetBuffTile
local ao = am.IsMobReady
local ap = a.n()
local aq = ap.Find
local ar = ap.Set
local as = a.be().Farm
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
local aE = 0
local function aF()
table.clear(aB)
local aG = ae.puffs_field_prio
local aH = av[aG]
if aH then
for aI, aJ in aH() do
aB[aJ] = true
end
elseif aG == "Custom" then
for aI in ae.puffs_priority_fields do
aB[aI] = true
end
end
end
local function aG()
table.clear(aC)
if not ae.quest_enabled or not ae.quest_puffs then
return
end
for aH, aI in ak.Puffshrooms do
if aI.Field then
aC[aI.Field] = true
end
end
end
local function aH(aI)	if not aI or not aI.Parent then
return nil
end
local aJ = aI.Text
local aK, aL = string.match(aJ, "(%d+):(%d+)")
if aK and aL then
return (tonumber(aK) or 0) * 60 + (tonumber(aL) or 0)
end
local aM = string.match(aJ, "(%d+)s")
if aM then
return tonumber(aM)
end
return nil
end
local function aI(aJ)	return aJ == "Stump Field" and ao"StumpSnail"
or aJ == "Coconut Field" and ao"CoconutCrab"
or aJ == "Mountain Top Field" and ah.Mondo ~= nil
end
local function aJ()
if not ae.puffs_maintain then
return false
end
local aK = an"Puffshroom Blessing"
if not aK then
return true
end
local aL = workspace:GetServerTimeNow() - aK.TimerStart
return aK.TimerDur - aL < aw
end
local function aK(aL, aM, aN)
local aO = aL.Field
local b = aC[aO] == true
if aI(aO) then
return false
end
if aN then
if not b then
return false
end
elseif not b and ae.puffs_fields_bl[aO] then
return false
end
if aL.Level < ae.puffs_min_lvl or aL.Level > ae.puffs_max_lvl then
return false
end
if not b and aL.Rarity < aM then
return false
end
local c = aH(aL.TimeLabel)
if c and c < ae.puffs_min_time then
return false
end
return true
end
local function aL(
aM,
aN,
aO,
b,
c,
d,
e,
f,
g,
h
)
if aM ~= d then
return aM > d
end
if aN ~= e then
return aN > e
end
if aO ~= f then
return aO > f
end
if ae.puffs_high_lvl_priority and b ~= g then
return b > g
end
return c < h
end
local function aM()
if aD > 0 and os.clock() - aE > ax then
aD = 0
end
aG()
table.clear(aA)
local aN = at[ae.puffs_min_rarity] or 1
local aO = not ae.puffs_enabled
for b, c in ai do
if aK(c, aN, aO) then
local d = c.Field
aA[d] = (aA[d] or 0) + 1
end
end
local b = af.Root.Position
local c = aq(b)
local d = aJ()
local e = au[ae.puffs_hunt_rarity] or 3
local f = ae.puffs_hunt_after
local g
local h
local i = -1
local j = 0
local k = 0
local l = 0
local m = 0
for n, o in ai do
if not aK(o, aN, aO) then
continue
end
local p = o.Field
local q = o.Rarity
local r = o.Level
local s = o.Pos
local t = s.X - b.X
local u = s.Z - b.Z
local v = t * t + u * u
if d then
local w = if p == c then 1 else 0
local x = not h
or w > i
or w == i and (r < l or r == l and v < m)
if x then
g = n
h = o
i = w
l = r
m = v
end
continue
end
local w = q >= e or f > 0 and aD >= f and q >= 2
local x = aB[p] == true or aC[p] == true
local y = if w
then 4 + q
elseif x and p == c then 3
elseif x then 2
elseif p == c then 1
else 0
local A = aA[p] or 1
if
not h
or aL(
y,
A,
q,
r,
v,
i,
j,
k,
l,
m
)
then
g = n
h = o
i = y
j = A
k = q
l = r
m = v
end
end
return g, h, i
end
local function aN(aO, b)
ar(b.Field, true)
local c = af.Console
c.Status(true, `Farming Lvl {b.Level} {b.RarityName} Puffshroom in {b.Field}`)
local d= {
Origin = b.Pos,
Range = az,
}
while aO.Parent and al.Heartbeat:Wait() and not ag.Cancelled do
as(d)
end
if ag.Cancelled then
return false
end
aD += 1
aE = os.clock()
local e= {
Loot = true,
Origin = b.Pos,
Range = az,
}
local f = os.clock()
local g
while not ag.Cancelled and os.clock() - f < ay and al.Heartbeat:Wait() do
if as(e) then
g = os.clock()
end
if g and os.clock() - g > 1.5 then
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
local aO, b, c = aM()
if not aO or not b then
ah.PuffshroomCurrentPrio = nil
return true
end
ah.PuffshroomCurrentPrio = c
local d = aN(aO, b)
ah.PuffshroomCurrentPrio = nil
return d
end)
ad.OnChange("puffs_enabled", aj)
ad.OnChange("quest_puffs", aj)
ad.Subscribe("quest_enabled", aj)
ad.OnChange("puffs_field_prio", aF)
ad.OnChange("puffs_priority_fields", aF)
aF()
aj()
return nil
end a.eF=function()local ab=a.cache.eF if not ab then ab={c=aa()}a.cache.eF=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
.State
local ad = a.bc()
ab.Add("interrupt", function(ae)
if ad() then
ae.Passive = true
end
return true
end)
ab.EnabledTasks.interrupt = ac.scorching or ac.pop_star or ac.gummy_star or nil
return nil
end a.eG=function()local ab=a.cache.eG if not ab then ab={c=aa()}a.cache.eG=ab end return ab.c end end do local function aa()
return a.ex()"windy"end a.eH=function()local ab=a.cache.eH if not ab then ab={c=aa()}a.cache.eH=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.n()
local ah = a.E().Items
local ai = a.h()
local aj = a.m()
.Events
local ak = a.er()
local al = a.eH()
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
end a.eI=function()local ab=a.cache.eI if not ab then ab={c=aa()}a.cache.eI=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.Values
local ad = a.aB()
local ae = ad.State
local af = a.bf()
local ag = a.bh()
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
end a.eJ=function()local ab=a.cache.eJ if not ab then ab={c=aa()}a.cache.eJ=ab end return ab.c end end do local function aa()a.g()
local ac = a.k()
.Values
local ad = a.i()
local ae = a.n()
local af = a.aB()
local ag = af.State
local ah = a.bf()
local ai = a.bh()
local function aj()	local ak, al = false, false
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
end a.eK=function()local ab=a.cache.eK if not ab then ab={c=aa()}a.cache.eK=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.i()
local ae = ad.Context
local af = a.k()
local ag = af.State
local ah = a.m()
.GetPlanters
local ai = a.aB()
.RetryAt
local aj = a.a3()
local ak = a.bj()
local al = a.Q()
local am = a.bE()
local an= {
Nectar = a.dx()
,
Cycles = a.eJ(),
Manual = a.eK(),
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
end, nil, { "Passive", "Stay" })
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
end a.eL=function()local ab=a.cache.eL if not ab then ab={c=aa()}a.cache.eL=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.i()
local ae = ad.Context
local af = a.k()
local ag = af.State
local ah = a.b()
local ai = ah.LocalPlayer
local aj = ah.WaitWhile
local ak = a.m()
local al = a.a8().Move
local am = a.a7()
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
local aE = ad.Console
aE.Status(nil, if aA == "Start" then "Starting" else "Claiming", aB or "quest", "from", ay)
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
aE.Error("Failed to open", ay, "dialog")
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
local aE = au(aD)
local aF = if aE and aE.Model then aE.Model:FindFirstChild"Platform"else nil
if not aE or not aF or not aF:IsA"BasePart"then
continue
end
local aG = (aF.Position - aA).Magnitude
if aG >= aC then
continue
end
local aH, aI = aw(aE, az)
if aH then
aB = { Name = aD, NPC = aE, Phase = aH, Title = aI }
aC = aG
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
end, nil, { "Passive", "Stay" })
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
end a.eM=function()local ab=a.cache.eM if not ab then ab={c=aa()}a.cache.eM=ab end return ab.c end end do local function aa()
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
return { Choose = ae, MayUseMicro = ad, MondoIn = ah, WaitForMondo = ai }
end a.eN=function()local ab=a.cache.eN if not ab then ab={c=aa()}a.cache.eN=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.b()
local ah = ag.RunService
local ai = ag.LocalPlayer
local aj = a.E().Items
local ak = a.n()
local al = a.be().Farm
local am = a.ep()
local an = a.eN().WaitForMondo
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
af.IgnoreConvert = true
af.IgnoreSprinklers = true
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
al{ IgnoreConvert = true }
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
end a.eO=function()local ab=a.cache.eO if not ab then ab={c=aa()}a.cache.eO=ab end return ab.c end end do local function aa()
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
end a.eP=function()local ab=a.cache.eP if not ab then ab={c=aa()}a.cache.eP=ab end return ab.c end end do local function aa()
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
end a.eQ=function()local ab=a.cache.eQ if not ab then ab={c=aa()}a.cache.eQ=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.E().Items.TokensIdMap
local ae = a.eQ().Pick
local af = a.H()
local ag = a.I()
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
end a.eR=function()local ab=a.cache.eR if not ab then ab={c=aa()}a.cache.eR=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = ac.Context
local ae = a.k()
.State
local af = a.eP()
local ag = a.E().Items
local ah = a.bX()
.Run
local ai = a.eR()
local aj = a.a8().FarmParticle
local ak = a.b()
.RunService
local al= a.aK().Waypoints
local am = a.aK().Connections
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
local b = aO > aD.WalkSpeed * 1.6
local c = aO < 2
aK = af.Step(aH, aM, aG.Position, {
Speed = ac.Humanoid.WalkSpeed,
BossSpeed = if c then 0 else aD.WalkSpeed,
JumpX = if b then aN.X else nil,
JumpZ = if b then aN.Z else nil,
Keep = if c then ao else ap,
Far = aq,
Horizon = ar,
Open = as,
})
local d = ae.stingers and ae.stingers_wl[aE]
local e = ae.starsaw and ae.starsaw_wl[aE]
if d or e then
ah(ad, { Skip = true, Stingers = d, StarSaw = e })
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
for aM, aN in { "Token", "TreatToken", "BuffToken", "PriorityToken", "PriorityTokenLoot", "TokenLink" } do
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
end a.eS=function()local ab=a.cache.eS if not ab then ab={c=aa()}a.cache.eS=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = af.Context
local ah = a.b()
local ai = ah.LocalPlayer
local aj = ah.WaitWhile
local ak = ah.RunService
local al = a.m()
local am = a.E().Items
local an = a.n()
local ao = a.be().Farm
local ap = a.ep()
local aq = a.dR()
local ar = a.eS()
local as = a.eq()
local at = a.er()
local au = a.bX()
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
for b, c in aA do
if aO then
break
elseif not aq(ar.Entrance(aM, aN.Position, c), aL.Name) then
if not ag.Cancelled then
aH[aL.Name] = os.clock() + az
local d = af.Console
local e = af.Root.Position
local f = math.floor((e - aN.Position).Magnitude)
d.Warn(
`Could not reach {aL.Name}, stopped {f} studs away at {math.floor(e.X)}, {math.floor(e.Y)}, {math.floor(
e.Z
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
local b = ar.Fight(aM, aL.Name, aO)
if b == "died" then
aI(aL)
elseif b ~= "stopped" then
aJ(aL)
ar.LootAround(af.Root.Position)
end
return false
end
local function aL(aM, aN)
an.Set(aN)
local aO = os.clock()
local b = aM.Get() ~= nil
while os.clock() - aO < aE and ak.Heartbeat:Wait() do
if af.Humanoid.Health <= 0 then
aI(aM)
return false
elseif ag.Cancelled or not af.Active or not ae.autofarm then
return false
end
local c = aM.Get()
if c then
b = true
elseif b then
aJ(aM)
ap(aN, 30, 4)
return false
elseif an.Find(af.Root.Position) == aN and os.clock() - aO > 90 then
aH[aM.Name] = os.clock() + az
return false
end
local d= {}
local e = os.clock()
for f, g in am.CrabCoconut do
if g.End > e then
d[f] = aD
end
end
local f = an.Find(af.Root.Position) == aN
local g = if f then as(af.Root.Position, aN, d) else nil
if g then
af.Humanoid:Move(g, false)
continue
end
local h = if c then c:FindFirstChild"HumanoidRootPart"else nil
if h and h:IsA"BasePart"then
if f and not at(h, aC) then
continue
end
d[h] = aC
au(ag, {
Skip = true,
Oil = ae.crab_oil,
Stingers = ae.stingers and ae.stingers_wl[aM.Name],
})
end
ao{
IgnoreConvert = true,
IgnoreSprinklers = true,
IgnoreMats = true,
Avoid = if next(d) then d else nil,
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
local b = workspace:FindFirstChild"MonsterSpawners"
local c = if b then b:FindFirstChild(aO.Spawner) else nil
if not c or not c:IsA"BasePart"then
aH[aO.Name] = aM + az
continue
end
local d = af.Console
d.Status(nil, "Fighting", aO.Name)
aF = 0
if aO.Place then
return aK(aO, aO.Place, c)
elseif aO.Field and an.FieldNames[aO.Field] then
return aL(aO, aO.Field)
end
end
return true
end, nil, { "Passive", "Stay" })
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
end a.eT=function()local ab=a.cache.eT if not ab then ab={c=aa()}a.cache.eT=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.E().Items
local ad = a.b()
.LocalPlayer
local ae = a.dh()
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
end a.eU=function()local ab=a.cache.eU if not ab then ab={c=aa()}a.cache.eU=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.b()
local ah = ag.RunService
local ai = ag.LocalPlayer
local aj = a.m()
local ak = a.n()
local al = a.be().Farm
local am = a.ep()
local an = a.dv()
local ao = a.eU()
local ap = a.a3()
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
for aD, aE in ay do
aC[aD] = if aE and aE > aB then true else nil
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
local aE = if ak.FieldNames[aD] then workspace.FlowerZones:FindFirstChild(aD) else nil
return if aE and aE:IsA"BasePart"then aE.Position else nil
end
)
if not aD then
return true
end
local aE = ae.Console
local aF = aD.Field
aE.Status(nil, "Killing mobs in", aF)
ak.Set(aF)
local aG = os.clock()
local aH = aG
local aI = 0
local aJ = table.clone(aD.Spawners)
local function aK()
if ae.Humanoid.Health > 0 then
return false
end
aE.Warn("Died while killing mobs in", aF)
for aL, aM in aJ do
ay[aM] = os.clock() + av
end
ai.CharacterAdded:Wait()
task.wait(1)
return true
end
while #aJ > 0 and os.clock() - aG < as and ah.Heartbeat:Wait() do
if aK() or af.Cancelled or not ae.Active or not ad.autofarm then
return false
end
local aL = ao()
if aL or ak.Find(ae.Root.Position) ~= aF then
aH = os.clock()
elseif os.clock() - aH > at then
break
end
al{ IgnoreConvert = true, IgnoreSprinklers = true, IgnoreMats = true, Avoid = aL }
if aK() or af.Cancelled then
return false
end
for aM = #aJ, 1, -1 do
if not aj.IsMobReady(aJ[aM]) then
table.remove(aJ, aM)
aI += 1
end
end
end
for aL, aM in aJ do
ay[aM] = os.clock() + au
end
if aI > 0 then
aE.Log("Killed", aI, "mobs in", aF)
am(aF, 12, 2)
az = 0
else
az = if ad.errands_stay > 0 then 0 else os.clock() + aw
end
return false
end, nil, { "Passive", "Stay" })
local function aB()
az = 0
local aC = ad.quest_enabled and ad.quest_mobs
for aD, aE in ax do
aC = aC or (ad )[aE] == true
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
end a.eV=function()local ab=a.cache.eV if not ab then ab={c=aa()}a.cache.eV=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.dR()
local ah = a.aD()
local ai = a.at()
local aj = a.ar()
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
end, nil, { "Passive", "Stay" })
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
end a.eW=function()local ab=a.cache.eW if not ab then ab={c=aa()}a.cache.eW=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.m()
local ae = a.M()
.FormatTime
local af = "Gingerbread House"
return function()
local ag = ac.Notify	local ah = ad.Cache()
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
end a.eX=function()local ab=a.cache.eX if not ab then ab={c=aa()}a.cache.eX=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.i()
local ae = a.k()
local af = ae.State
local ag = a.a8()
local ah = a.a_().GetPath
local ai = a.aD()
local aj = a.m()
local ak = a.dS()
local al = a.aq()
local am = a.p()
local an = a.a3()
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
assert(ad.Console).Warn(`Could not use {av}, next try in {math.ceil(ay / 60)} min`)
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
local ay = a.bF()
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
for aE, aF in an.State.Priority do
if aF.Type == "Toy" and aF.Toy then
aD[aF.Toy] = true
elseif aF.Type == "Match" then
for aG, aH in aA do
aD[aH] = true
end
elseif aF.Type == "Donate" and aF.Item and not aD["Wind Shrine"] then
local aG = math.min(aF.Left or 0, aj.Cache().Eggs[aF.Item] or 0)
if aG >= 1 then
al.Request(aF.Item, aG)
aD["Wind Shrine"] = true
end
end
end
return aD
end
local function aD(aE, aF)
local aG = {}
local aH = 300
local aI = if aF then az else ay
local aJ= if aF then {} else aC()
local aK = aE.Eggs.CloudVial or 0
if
not aF
and af.vials_donate
and not aJ["Wind Shrine"]
and aK >= af.vials_min
then
al.Request("CloudVial", aK)
aJ["Wind Shrine"] = af.toys_enabled or nil
end
for aL, aM in aI do
local aN = ae.Values[aM] and (aF or af.toys_enabled)
if not aN and not aJ[aL] then
continue
elseif aN and aM == "boosters_enabled" and not af.boosters_allowed[aL] then
continue
elseif
aM == "boosters_enabled"
and af.rbc_enabled
and af.rbc_boosters
and af.rbc_booster_srbc
then
continue
end
local aO = if aL == "Wind Shrine" then workspace.NPCs else workspace.Toys
local b = aO:FindFirstChild(aL)
local c = if b then b:FindFirstChild"Platform"else nil
local d = if c and c:IsA"BasePart"then c else nil
if b and d then
local e = math.max(ak.GetCooldown(aL, b, aE), (at[aL] or 0) - os.clock())
local f = aM == "boosters_enabled"
if e > 0 then
aH = math.min(aH, e)
if f then
av[aL] = nil
end
elseif f and aw(aL) then
aH = math.min(aH, 3)
else
aG[aL] = {
Instance = b,
Position = d.Position,
}
end
end
end
return aG, aH
end
local aE = 4
local function aF(aG)
local aH = ad.Root.Position
local aI= {}
for aJ, aK in aG do
local aL = aJ == "Glue Dispenser"
local aM = aK.Position
if aL and (aH - aK.Position).Magnitude > 500 then
if not ar then
local aN = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
local aO = if aN then aN:FindFirstChild"Platform"else nil
ar = if aO and aO:IsA"BasePart"then aO else nil
end
local aN = ar
if not aN then
continue
end
aM = aN.Position
end
table.insert(aI, { Name = aJ, Target = aM, Distance = (aH - aM).Magnitude, Glue = aL })
end
table.sort(aI, function(aJ, aK)
local aL, aM = aJ.Name == "Night Memory Match", aK.Name == "Night Memory Match"
if aL ~= aM then
return aL
end
return if aJ.Distance ~= aK.Distance then aJ.Distance < aK.Distance else aJ.Name < aK.Name
end)
local aJ
local aK = math.huge
local aL = 0
for aM, aN in aI do
if aL >= aE and aJ then
break
end
aL += 1
local aO = aN.Name
local b
local c = aN.Distance
if aN.Distance > 9 and not (aN.Glue and aN.Target == aG[aO].Position) then
b = ah(aH, aN.Target, af.cannon, af.jump_shortcuts)
if not b then
au(aO)
aG[aO] = nil
continue
end
c = 0
local d = aH
for e, f in b do
c += (f.Position - d).Magnitude
d = f.Position
end
end
if aO == "Night Memory Match" then
return {
Name = aO,
Waypoints = b,
}
end
if c < aK then
local d= {
Name = aO,
Waypoints = if aN.Glue then nil else b,
}
aK = c
aJ = d
end
end
return aJ
end
ac.Add("toys", function(aG, aH)
local aI = aH == true
local aJ = if aI then aq else ap
if os.clock() < aJ then
return true
end
local aK = aj.Cache()
local aL, aM = aD(aK, aI)
while next(aL) and not aG.Cancelled do
local aN = (ad.Root.Position - ai.GummyBearShop).Magnitude < 500
if aN and not aL["Glue Dispenser"] and not ag.GummyLeave() then
return false
end
local aO= if aN and aL["Glue Dispenser"]
then { Name = "Glue Dispenser" }
else aF(aL)
if not aO then
break
end
local b = aL[aO.Name]
local c = aO.Name
aL[c] = nil
if not ak.DoToy(c, b, aO.Waypoints) then
if not aG.Cancelled and ak.GetCooldown(c, b.Instance, aj.Cache()) <= 0 then
au(c)
end
return false
end
as[c] = nil
end
if aG.Cancelled then
return false
end
if aI then
aq = os.clock() + aM
else
ap = os.clock() + aM
end
return true
end, nil, { "Passive", "Stay" })
local function aG(aH, aI, aJ)
if aH == true and not aJ then
ae.Set("toys_enabled", true, true)
end
ax()
ap, aq = 0, 0
ac.Cancel("toys", af.toys_enabled or aB(), ad.Task1, "Cancelled", true)
end
aG()
ae.OnChange("toys_enabled", aG)
for aH, aI in ay do
ae.OnChange(aI, aG)
end
local function aH()
ap, aq = 0, 0
ac.Cancel("toys", af.toys_enabled or aB(), ad.Task1, "Cancelled", true)
end
for aI, aJ in { "quest_enabled", "quest_toys", "quest_memory_match", "quest_windshrine", "quest_all_npcs" } do
ae.Subscribe(aJ, aH)
end
ae.OnChange("printer_eggs", aH)
ae.OnChange("boosters_allowed", aH)
ae.OnChange("windshrine_amount", aH)
ae.OnChange("windshrine_item", function(aI, aJ, aK)
local aL = ad.Notify
if not aK and aL and not al.FindItem() then
aL("Wind Shrine", `"{aI}" can't be donated`, { Type = "error" })
end
aH()
end)
ae.OnChange("check_gingerbread_house", a.eX())
return nil
end a.eY=function()local ab=a.cache.eY if not ab then ab={c=aa()}a.cache.eY=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.dG()
local ah = a.dF()
local ai = a.dI()
local aj = a.dR()
local ak = a.b()
.WaitWhile
local al = a.a_().GetPath
local am = a.a8().FarmParticle
local an = a.b()
.LocalPlayer
local ao = 5
local ap = 300
local aq = 20
local ar = 0
local as= {}
local function at(au, av)	local aw = au.Field
if not aw or ae.rune_fields_bl[aw] or os.clock() < (as[au.ID] or 0) then
return nil
end
return ah.Action(au.Status, au.ChangeLeft, ae.rune_change, av)
end
local function au()	local av = if ae.rune_change then ag.RunningCombos() else 0
local aw
for ax, ay in ag.List() do
local az = at(ay, av)
if az == "Press" then
return ay, az
elseif az then
aw = aw or ay
end
end
return aw, if aw then "Change" else nil
end
local function av(aw)
for ax, ay in ag.List() do
if ay.ID == aw then
return ay
end
end
return nil
end
local function aw(ax)
if ag.InReach(ax, af.Root.Position) then
return true
end
local ay = an.SpawnPos.Value.Position
for az, aA in ag.StandAt(ax) do
if al(ay, aA, ae.cannon, ae.jump_shortcuts) then
return aj(aA, "Rune")
and (ag.InReach(ax, af.Root.Position) or am(aA, 3))
and ag.InReach(ax, af.Root.Position)
end
end
return false
end
ac.Add("runes", function(ax)
if os.clock() < ar then
return true
end
ar = os.clock() + ao
local ay, az = au()
if not ay then
return true
end
local aA = af.Console
local aB = ay.Field or "a field"
aA.Status(
true,
if az == "Press" then `Activating the Rune in {aB}` else `Changing the shape of the Rune in {aB}`
)
if not aw(ay) then
if not ax.Cancelled then
aA.Warn("Could not reach the Rune in", aB)
as[ay.ID] = os.clock() + ap
end
return false
end
local aC = av(ay.ID)
if not aC or at(aC, ag.RunningCombos()) ~= az then
return false
end
ag.Press(aC)
local aD = ak(function()
local aD = av(ay.ID)
return not ax.Cancelled
and aD ~= nil
and (if az == "Press" then aD.Status == "Ready" else aD.Shape == ay.Shape)
end, 5)
if ax.Cancelled then
return false
elseif not aD then
aA.Warn("The Rune in", aB, "did not react")
as[ay.ID] = os.clock() + ap
return false
end
if az == "Change" then
local aE = av(ay.ID)
aA.Log(
`The Rune in {aB} has another shape{if aE and aE.Status == "Ready"
then ", and you have a combo for it"
else ""}`
)
ar = 0
return false
end
aA.Log(`Activated the Rune in {aB}`)
if ae.anomaly_farm and ay.Field and not ae.anomaly_fields_bl[ay.Field] then
ak(function()
return not ax.Cancelled and not ai.LeftIn(aB)
end, aq)
end
return false
end, nil, { "Passive", "Stay" })
local function ax()
ar = 0
table.clear(as)
ac.Cancel("runes", ag.Available and ae.rune_auto, af.Task1, "Cancelled", true)
end
ad.OnChange("rune_auto", ax)
ad.OnChange("rune_change", ax)
ad.OnChange("rune_fields_bl", ax)
ax()
return nil
end a.eZ=function()local ab=a.cache.eZ if not ab then ab={c=aa()}a.cache.eZ=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
.State
local ad = a.i()
local ae = a.m()
.Cache
local af = a.dS()
local ag = a.ev().Equip
local ah = a.a8().GummyLeave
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
local function am()	if not ac.convert_instant or not ac.convert_allowed_instants[ai] or os.clock() < ak then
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
end, nil, { "Passive", "Stay" })
return {
Ready = am,
}
end a.e_=function()local ab=a.cache.e_ if not ab then ab={c=aa()}a.cache.e_=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.m()
local ah = a.dK()
local ai = a.dR()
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
end, nil, { "Passive", "Stay" })
local function as()
ao = 0
table.clear(ap)
ac.Cancel("gift_boxes", ae.gift_boxes, af.Task1, "Cancelled", true)
end
ad.OnChange("gift_boxes", as)
as()
return nil
end a.e0=function()local ab=a.cache.e0 if not ab then ab={c=aa()}a.cache.e0=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.m()
local ah = a.dR()
local ai = a.dG()
local aj = a.cD()
local ak = a.cA()
local al = ak.Choose
local am = a.cB()
.Grade
local an = a.b()
local ao = an.LocalPlayer
local ap = an.WaitWhile
local aq = 30
local ar = 600
local as = 1.2
local at = 40
local au= {
Rolling = "Auto-Jelly is running",
Challenge = "not possible in a challenge",
NoItem = "no Slot Swappers left",
NoHive = "you have no hive",
Far = "too far from the hive",
Changed = "the hive changed",
}
local av = 0
local aw = "Best Suggestion"
local ax
local function ay()
local az= {}
if ae.combo_runes and ai.Available then
for aA, aB in ai.List() do
if aB.Status == "NoCombo" then
for aC, aD in { aB.Combos, aB.Guides } do
for aE, aF in aD do
az[aF] = true
end
end
end
end
end
return az
end
local function az(aA, aB, aC)
if table.find(aA.Active, aB) then
return nil, `{aB} is active already`
end
local aD
for aE, aF in aA.Plans do
if aF.Name == aB then
aD = aF
end
end
if not aD then
return nil, `{aB} does not fit next to your active combos`
elseif #aD.Missing > 0 or aD.LowLevel > 0 then
return nil, ak.Describe(aD)
elseif #aD.Swaps > aC then
return nil, `{aB} takes {#aD.Swaps} swaps, your limits on the Hive tab allow {aC}`
elseif not aj.CanFinish(aD) then
return nil, `The game does not allow the swaps for {aB}`
end
return aD, nil
end
local function aA(aB)
local aC = aj.Swappers()
if not aC then
return nil, "Slot Swappers are not in the game now"
elseif ag.StatTools.CheckIfRoboBearChallengeIsActive(ag.Cache()) then
return nil, "Bees can't be swapped during a Robo Bear Challenge"
end
local aD = math.min(aC - ae.combo_keep_swappers, ae.combo_max_swaps)
if aD <= 0 then
return nil, "No Slot Swappers to spend"
end
local aE = aj.Summarize()
if not aE then
return nil, "Hive Combos are not in the game now"
end
if aB and aB ~= aw then
return az(aE, aB, aD)
end
local aF = ay()
local aG = al(aE.Suggested, aD, ae.combo_allowed, aF, function(aG)
if aj.IsGuide(aG.Name) and not (ae.combo_guides or ae.combo_allowed[aG.Name]) then
return false
end
if ae.combo_good_only and not aF[aG.Name] and am(aj.Score(aG.Name)) == "bad" then
return false
end
return aj.CanFinish(aG)
end)
if not aG then
return nil, `No combo can be built with {aD} Slot Swappers`
end
return aG, nil
end
local function aB(aC)
local aD = aj.Summarize()
return aD ~= nil and table.find(aD.Active, aC) ~= nil
end
local function aC()
local aD = ao.SpawnPos.Value.Position
local aE = af.Root.Position
return Vector2.new(aD.X - aE.X, aD.Z - aE.Z).Magnitude < at
end
ac.Add("auto_combo", function(aD)
if os.clock() < av then
return true
end
av = os.clock() + aq
local aE = ax
local aF, aG = aA(ax)
if not aF then
ax = nil
local aH = af.Notify
if aE and aH then
aH("Hive Combos", aG or "Nothing to build", { Type = "warning" })
end
ac.EnabledTasks.auto_combo = ae.combo_auto or nil
return true
end
local aH = af.Console
aH.Status(true, `Building Hive Combo {aF.Name}`)
if not aC() and not ah(ao.SpawnPos.Value.Position, "your hive") then
if aD.Cancelled then
av = 0
else
ax = nil
av = os.clock() + ar
aH.Warn("Could not reach the hive to build", aF.Name)
end
return false
end
ax = nil
for aI, aJ in aF.Swaps do
if aD.Cancelled then
aH.Warn(`Stopped after {aI - 1} of {#aF.Swaps} swaps for {aF.Name}`)
return false
end
local aK, aL = aj.Swap(aJ)
if not aK then
av = os.clock() + ar
aH.Warn(`Could not swap for {aF.Name}:`, aL and (au[aL] or aL) or "refused")
return false
end
task.wait(as)
end
local aI = aj.IsGuide(aF.Name)
local aJ = ap(function()
return not aB(aF.Name)
end, if aI then 10 else 5)
if aJ then
aH.Log(if aI then "Discovered Hive Combo" else "Built Hive Combo", aF.Name)
elseif aI and not aD.Cancelled then
aj.GuideFailed(aF.Name)
av = os.clock() + ar
local aK = `{aF.Name} is in place but does not run. The guide is wrong or a bee needs a higher level`
aH.Warn(aK)
local aL = af.Notify
if aL then
aL("Hive Combos", aK, { Type = "warning", Persistent = true })
end
else
av = os.clock() + ar
aH.Warn(aF.Name, "did not become active after the swaps")
end
ac.EnabledTasks.auto_combo = ae.combo_auto or nil
return false
end, nil, { "Passive", "Stay" })
local function aD()
av = 0
ac.Cancel("auto_combo", ae.combo_auto or ax ~= nil, af.Task1, "Cancelled", true)
end
for aE, aF in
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
ad.OnChange(aF, aD)
end
ad.OnChange("combo_build", function()
local aE = ad.Values.combo_pick
ax = if type(aE) == "string" then aE else aw
aD()
end)
aD()
return nil
end a.e1=function()local ab=a.cache.e1 if not ab then ab={c=aa()}a.cache.e1=ab end return ab.c end end do local function aa()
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
end a.e2=function()local ab=a.cache.e2 if not ab then ab={c=aa()}a.cache.e2=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.m()
local ah = a.aD()
local ai = a.dR()
local aj = a.a3()
local ak = a.e2()
local al = a.cD()
local am = a.cA()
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
local aE = af.Console
aE.Warn("The game refused to use", ag.EggTypes[ax].DisplayName)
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
local aE = not aD
or aD == ""
or aD == "Any"
or aD == "None"
or type(aD) == "table" and next(aD) == nil
if string.find(aC, "^RollTo") and not aE and not az[aC] then
local aF = af.Notify
if not aA and aF then
aA = true
aF(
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
local aE = 0
local function aF(aG, aH)
local aI = an.CoreStats.Honey.Value
local aJ = math.min(aH, ae.quest_treats_most, aI * aD // aC)
if aJ < 1 or os.clock() < aE then
return false
end
aE = os.clock() + ap
local aK = af.Console
aK.Status(nil, "Buying", aJ, "Treats")
if ai(ah.TreatShop, "Treat Shop") then
if ag.Event.ItemPackageEvent("Purchase", { Type = ax, Category = "Eggs", Amount = aJ }) then
aK.Log("Bought", aJ, "Treats")
aE = 0
else
aK.Warn"The game refused to sell Treats"
end
elseif aG.Cancelled then
aE = 0
end
return true
end
local function aG(aH)
local aI = ag.Cache()
for aJ, aK in aj.State.Priority do
if aK.Type == "RJ" and (aI.Eggs[aw] or 0) > ae.quest_rj_keep and not aB() then
local aL= {}
for aM, aN in ay do
aL[aN] = not ae.quest_rj_bee_bl[`{aN}Bee`]
end
local aM = ak.PickJelly(at((aI ).Honeycomb), aL)
if aM and (aK.Left or 0) >= 1 then
local aN = af.Console
aN.Status(true, "Using a Royal Jelly for a quest")
if au(aH) and av(aM, aw, 1) then
aN.Log(`Used a Royal Jelly on {aM.Type} Bee, level {aM.Level} (column {aM.X}, row {aM.Y})`)
end
return false
end
elseif aK.Type == "Level" and aK.Level and (aK.Left or 0) >= 1 then
local aL = ak.PickLevel((at((aI ).Honeycomb) ), aK.Level)
local aM = aI.Eggs[ax] or 0
if not aL or aM <= ae.quest_treats_keep and not ae.quest_treats then
continue
end
local aN = af.Console
aN.Status(true, `Feeding a bee to level {aK.Level} for a quest`)
if not au(aH) then
return false
end
local aO, b = ag.Event.GetBondToLevel(aL.X, aL.Y, ax)
local c = ag.EggTypes[ax].TreatValue or 0
local d = ak.TreatsFor(aO, b, c, math.huge, 0)
local e = ak.TreatsFor(aO, b, c, aM, ae.quest_treats_keep)
if e < d and ae.quest_treats and aF(aH, d - e) then
return false
end
if e < 1 then
as = os.clock() + ap
elseif av(aL, ax, e) then
aN.Log(`Fed {e} Treats to the bee in column {aL.X}, row {aL.Y}`)
end
return false
end
end
return nil
end
local function aH(aI, aJ)
local aK = ag.EggTypes[aI.Item]
local aL = ak.PickBee((at(((ag.Cache() )).Honeycomb) ), (aK.MutationRate or 0) > 0)
if not aL then
as = os.clock() + ap
return true
end
local aM = af.Console
aM.Status(true, `Feeding {aI.Amount} {aK.DisplayName} for a quest`)
if not au(aJ) or not av(aL, aI.Item, aI.Amount) then
return false
end
aM.Log(`Fed {aI.Amount} {aK.DisplayName} to the bee in column {aL.X}, row {aL.Y}`)
return false
end
ac.Add("quest_items", function(aI)
if os.clock() < ar then
return true
end
ar = os.clock() + ao
aj.Refresh()
local aJ = ag.Cache()
local aK = workspace:GetServerTimeNow()
local aL = os.clock() >= as and not ag.StatTools.CheckIfRoboBearChallengeIsActive(aJ)
if aL then
local aM = aG(aI)
if aM ~= nil then
return aM
end
end
local aM = ak.Next(aj.State.Priority , aJ.Eggs, function(aM)
return ag.EggTypes[aM]
end, function(aM)
local aN = aJ.PlayerActiveTimes[ag.EggTypes[aM].DisplayName]
return if aN then aK - aN else nil
end, aL)
if not aM then
return true
elseif aM.Kind == "feed" then
return aH(aM, aI)
end
local aN = ag.EggTypes[aM.Item].DisplayName
local aO = af.Console
aO.Log(`Using {aN} for a quest`)
ag.Event.PlayerActivesCommand{ Name = aN }
aJ.PlayerActiveTimes[aN] = aK
return true
end, nil, { "Passive" })
local function aI()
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
aI()
for aJ, aK in { "quest_items", "quest_feed_bees", "quest_share_beans", "quest_rj", "quest_level_bees" } do
ad.OnChange(aK, aI)
end
ad.Subscribe("quest_enabled", aI)
return nil
end a.e3=function()local ab=a.cache.e3 if not ab then ab={c=aa()}a.cache.e3=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.dR()
local ah = a.dJ()
local ai = a.dI()
local aj = a.dH()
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
end, nil, { "Passive" })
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
end a.e4=function()local ab=a.cache.e4 if not ab then ab={c=aa()}a.cache.e4=ab end return ab.c end end do local function aa()
local ab = a.i()
local ac = a.L()
local ad = a.n()
local ae = a.k()
local af = ae.State
local ag = a.b()
.Players
local ah = a.bq()
local ai = a.br()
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
end a.e5=function()local ab=a.cache.e5 if not ab then ab={c=aa()}a.cache.e5=ab end return ab.c end end do local function aa()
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
end a.e6=function()local ab=a.cache.e6 if not ab then ab={c=aa()}a.cache.e6=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.a3()
local ah = a.dR()
local ai = a.e6()
local aj = a.as()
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
end, nil, { "Passive", "Stay" })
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
end a.e7=function()local ab=a.cache.e7 if not ab then ab={c=aa()}a.cache.e7=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = ae.Context
local ag = a.m()
local ah = a.E().Items
local ai = a.dS()
local aj = a.eS()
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
end a.e8=function()local ab=a.cache.e8 if not ab then ab={c=aa()}a.cache.e8=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.m()
local ag = a.dR()
local ah = a.aB()
local ai = a.ew()
local aj = a.Q()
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
end, nil, { "Passive", "Stay" })
local function as()
ap = 0
ab.Cancel("machines", ad.stacker or ad.condenser, ae.Task1, "Cancelled", true)
end
as()
for at, au in { "stacker", "stacker_tickets", "condenser", "condenser_nectars", "condenser_hours" } do
ac.OnChange(au, as)
end
return nil
end a.e9=function()local ab=a.cache.e9 if not ab then ab={c=aa()}a.cache.e9=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.dR()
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
end, nil, { "Passive", "Stay" })
local function ar()
am = 0
ab.Cancel("hidden_stickers", ad.hidden_stickers, ae.Task1, "Cancelled", true)
end
ar()
ac.OnChange("hidden_stickers", ar)
return nil
end a.fa=function()local ab=a.cache.fa if not ab then ab={c=aa()}a.cache.fa=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.E().Items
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
end a.fb=function()local ab=a.cache.fb if not ab then ab={c=aa()}a.cache.fb=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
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
af.Farm(al)
local am = ac.Console				am.Status(true, `Farming {al} ({ak.DisplayName})`)
return "farm"
end
end
end
return true
end)
return nil
end a.fc=function()local ab=a.cache.fc if not ab then ab={c=aa()}a.cache.fc=ab end return ab.c end end do local function aa()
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
end a.fd=function()local ab=a.cache.fd if not ab then ab={c=aa()}a.cache.fd=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.i()
local ae = a.k()
local af = ae.State
local ag = a.a3()
local ah = ag.State
local ai = a.a1()
.Rank
local aj = ah.Tasks
local ak = a.n()
local al = ak.FieldNames
local am = a.E().Items
local an = a.m()
local ao = a.bd()
local ap = an.IsMobReady
local aq = an.Cache
local ar = a.ev().Equip
local as = a.a2().CanSwitchTo
local at = a.fd()
local au= {
["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
["Coconut Field"] = { "Spider Field" },
}
local function av(aw)	return al[aw] == true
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
ac.Add("quests", function(aH)
ag.Refresh()
table.clear(aj)
local aI = ao.QuestFields()
for aJ, aK in ai(aF(), aG) do
local aL = aK.Field
local aM = ah.List[aK.Leader]
if not aI and aL ~= af.field and aM.Type ~= "Duped" then
continue
elseif aL == af.field then
ao.Home()
end
if aK.Tool then
if not aD(aK.Tool) then
if aH.Cancelled then
return false
end
continue
end
else
aE()
if aH.Cancelled then
return false
end
end
ak.Farm(aL)
for aN, aO in aK.Matched do
local b = ah.List[aO].Type
if b == "Duped" then
aj.DupedTokens = true
elseif b == "Petals" then
aj.Petals = true
aj.Blooms = af.quest_near_blooms or nil
elseif b == "Goo" and af.quest_goo_method == "Gumdrops" then
aH.Gumdrops = true
ac.EnabledTasks.materials = true
end
end
ah.Current = aM
local aN = #aK.Matched - 1
local aO = if aN > 0 then ` and {aN} more` else ""
local b = ad.Console
b.Status(true, `Auto Quest: Collecting {az(aM)} in {aL} ({aM.Title}{aO})`)
return "farm"
end
ao.Home()
ah.Current = nil
aE()
return not aH.Cancelled
end)
local aH = a.ad()
ae.OnChange("quest_ants", aH)
aH()
local aI = a.ah()
ae.OnChange("quest_near_blooms", aI)
aI()
local function aJ()
ag.Reset()
ac.Cancel("quests", af.quest_enabled, ad.Task1, "Cancelled", true)
end
for aK, aL in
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
ae.OnChange(aL, aJ)
end
aJ()
return nil
end a.fe=function()local ab=a.cache.fe if not ab then ab={c=aa()}a.cache.fe=ab end return ab.c end end do local function aa()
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
end a.ff=function()local ab=a.cache.ff if not ab then ab={c=aa()}a.cache.ff=ab end return ab.c end end do local function aa()
local ab = a.m()
local ac = a.b()
.ReplicatedStorage
local ad = a.as()
a.ff()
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
end a.fg=function()local ab=a.cache.fg if not ab then ab={c=aa()}a.cache.fg=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.X()
local ag = a.n()
local ah = a.fg()
local ai = a.ff()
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
end a.fh=function()local ab=a.cache.fh if not ab then ab={c=aa()}a.cache.fh=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
local ad = ac.State
local ae = a.i()
local af = a.n()
local ag = a.m()
local ah = a.E().Items
local ai = "Stump Field"
ab.Add("snail", function()
if not af.FieldNames[ai] or not ah.StumpSnail and not ag.IsMobReady"StumpSnail"then
return true
end
af.Farm(ai)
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
end a.fi=function()local ab=a.cache.fi if not ab then ab={c=aa()}a.cache.fi=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.k()
.State
local ad = a.n()
local ae = a.i()
local af = a.bd()
local ag = a.p()
local ah = a.dP()
ab.Add("set_field", function()
local ai = ag.FarmField() or ag.WindsField() or ah.Choose() or ac.field
ad.Farm(ai)
af.Home()
local aj = ae.Console	aj.Status(true, `Farming {ai}`)
return "farm"
end)
ab.EnabledTasks.set_field = true
return true
end a.fj=function()local ab=a.cache.fj if not ab then ab={c=aa()}a.cache.fj=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
.State
local ae = a.m()
local af = ae.Cache
local ag = a.aD()
local ah = a.bX()
.Run
local ai = a.n()
.Find
local aj = a.ev().Equip
local ak = a.p()
local al = a.ec()
local am = a.a8()local an = am.Move
local ao = am.FarmParticle
local ap = a.aW()
.HasObstacle
local aq = a.E().Items
local ar = a.e_()
.Ready
local as = a.dS()
local at = a.eN()local au = at.Choose
local av = a.F()
.RoundOf
local aw = a.i()
local ax = aw.Context
local ay = a.b()
local az = ay.WaitWhile
local aA = ay.RunService
local aB = ay.LocalPlayer
local aC = ak.BagWatch()
local aD local function aE()	local aF = aB.CoreStats.Pollen.Value
local aG = aB.CoreStats.Capacity.Value
local aH = aF / aG * 100
if ad.convert_wait then
local aI = math.min(ad.convert_honey_at, 95)
if not aD and aH >= aI then
aD = os.clock()
elseif aH < aI then
aD = nil
end
end
return aH
end
local function aF()
aw.Humanoid.Health = 0
aB.CharacterAdded:Wait()
ax.Cancelled = nil
task.wait(1)
end
local function aG(aH)	local aI = aB.SpawnPos.Value.Position
local aJ = aw.Root
local aK = workspace:GetServerTimeNow()
local aL = aH.Whirligig
if (not aL or aK - aL > 180) and (aI - aJ.Position).Magnitude > 9 then
ae.Event.PlayerActivesCommand{
Name = "Whirligig",
}
local function aM()
if ax.Cancelled or ax.Cancelled2 then
return false
end
local aN = aI.X - aJ.Position.X
local aO = aI.Z - aJ.Position.Z
local b = aN * aN + aO * aO
return b >= 81
end
if not az(aM, 4) or ax.Cancelled or ax.Cancelled2 then
return false
end
end
return true
end
local function aH()
if not ad.convert_balloon_bag then
return false
elseif not ad.convert_balloon_bloat then
return true
end
local aI = ae.GetBuffTile"Bubble Bloat"
local aJ = if aI then aI.Obj:FindFirstChild"BG"else nil
local aK = if aJ then aJ:FindFirstChild"Bar"else nil
return aK ~= nil and aK:IsA"Frame"and aK.Size.Y.Scale > 0.8
end
local function aI(
aJ,
aK,
aL,
aM,
aN
)
local aO = aw.FieldName
if not aO or ae.GetBuffInfo"Festive Blessing"then
return false
end
local b = aJ.Eggs
local c = ad.convert_snowflake
and not av(aJ)
and aL >= ad.convert_snowflake_at
and (b.Snowflake or 0) > 0
and (not aK.Snowflake or aM - aK.Snowflake> 3)
and not ae.GetBuffInfo"Cool Breeze"
local d = ad.convert_coconut_stand
and ad.convert_coconut_use
and aL >= ad.convert_coconut_use_at
and (b.Coconut or 0) > 0
and (not aK.Coconut or aM - aK.Coconut> 10)
if not (c or d) or ai(aN.Position) ~= aO then
return false
end
if c then
ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
aK.Snowflake= aM
return true
end
if d then
ae.Event.PlayerActivesCommand{ Name = "Coconut" }
aK.Coconut= aM
return true
end
return false
end
local aJ = "Micro-Converter"
local aK = { "Instant Converter", "Instant Converter B", "Instant Converter C" }
local aL = 600
local aM= {}
local aN
local aO = 45
local b = 8
local c = 6
local d
local function e()
local f = aN
if not f then
return
elseif aB.CoreStats.Pollen.Value <= f.Pollen * 0.5 then
aN = nil
elseif os.clock() - f.At > c then
aN = nil
aM[aJ] = os.clock() + aL
assert(aw.Console).Warn"The Micro-Converter did not empty the bag, converting at the hive"
end
end
local function f(g)
local h, i = {}, {}
local j = aw.Root.Position
for k, l in aK do
local m = workspace.Toys:FindFirstChild(l)
local n = if m then m:FindFirstChild"Platform"else nil
local o = if m then m:FindFirstChild"CostAmount"else nil
if not m or not n or not n:IsA"BasePart"or not o or not o:IsA"ValueBase"then
continue
end
i[l] = { Instance = m, Position = n.Position }
table.insert(h, {
Name = l,
Distance = (n.Position - j).Magnitude,
Cost = tonumber((o ).Value) or 1,
Ready = os.clock() >= (aM[l] or 0) and as.GetCooldown(l, m, g) <= 0,
})
end
return h, i
end
local function g(
h,
i,
j,
k
)
if not ad.convert_instant then
return nil
end
local l = ad.convert_allowed_instants
local m = aB.CoreStats.Pollen.Value
local n, o= {}, {}
if l["Ticket Converters"] and not k then
n, o = f(h)
end
local p = i[aJ]
local q = os.clock() >= (aM[aJ] or 0)
and at.MayUseMicro(ad.convert_micro_boost, aw.BoostMicros, ad.boost_micros_most)
local r, s = au(
l,
if q then h.Eggs[aJ] or 0 else 0,
ad.convert_micro_keep,
if p then j - p else math.huge,
n,
h.Eggs.Ticket or 0,
ad.convert_ticket_keep,
(aB.SpawnPos.Value.Position - aw.Root.Position).Magnitude
)
if r == "micro" then
aN = { Pollen = m, At = os.clock() }
i[aJ] = j
local t = aw.BoostMicros
aw.BoostMicros = if t then t + 1 else nil
assert(aw.Console).Log"Using a Micro-Converter"
ae.Event.PlayerActivesCommand{ Name = aJ }
return "used"
elseif r == "ticket" and s then
d = { Name = s.Name, Toy = o[s.Name] }
return "converter"
end
return nil
end
local function h(i, j, k)
if
i
and ad.convert_honey_mask
and not j:FindFirstChild"Honey Mask"
and not aj"Honey Mask"
then
return "restart"
end
if i and ad.convert_reset then
aF()
elseif i and ad.convert_instant and ad.convert_allowed_instants.Whirligig then
aG(k or af().PlayerActiveTimes)
end
return "balloon"
end
local i
local j = 1500
local function k(
l,
m
)
if ax.Cancelled or ax.Cancelled2 then
return nil
end
local n = aE()
e()
local o = if l then af() else nil
local p = if o then o.PlayerActiveTimes else nil
local q = workspace:GetServerTimeNow()
if p then
local r = p["Micro-Converter"]
local s = p.Coconut
if r and q - r < 5 or s and q - s < 10 then
return nil
end
end
local r = aw.Character
local s = aw.Root
if o and p and aI(o, p, n, q, s) then
return nil
end
local t = aB.CoreStats
local u = ai(s.Position) ~= nil and aC(t.Pollen.Value, t.Capacity.Value, os.clock())
local v = ad.convert_after_boost and u
local w = if l then ae.GetBuffTile"Scorching Star Aura"else nil
if w then
local x = (w.TimerStart or q) + (w.TimerDur or aO) - q
if u and x > b and o and p and not ae.GetBuffInfo"Festive Blessing"then
g(o, p, q, true)
end
return nil
end
if
l
and (
ae.GetBuffInfo"Festive Blessing"
or not v
and (ad.pop_star and (ae.GetBuffInfo"Pop Star Aura"or ae.GetBuffInfo
"Tidal Surge"
) or ad.gummy_star and ae.GetBuffInfo"Gummy Star Aura")
)
then
return nil
end
if l and not m and aw.ConvertNow and n > 5 then
local x = if o and p then g(o, p, q) else nil
if x == "used" then
return nil
end
return x or "honey"
end
if l and not m and not v and ak.DelayConvert() then
return nil
end
if m and n > 0 then
return "honey"
end
local x = if ad.convert_balloon then af().HiveBalloon else nil
if not x or i and os.clock() - i > j then
i = nil
end
if m and i then
return "balloon"
end
if m and ak.DelayConvert() then
return nil
end
if m and x and aH() then
return "balloon"
end
if x and (i or al.Wanted()) then
i = i or os.clock()
return h(l, r, p)
end
if ad.convert_wait and (not aD or os.clock() - aD < ad.convert_wait_time) then
return nil
end
if
(x or ad.convert_honey)
and n >= ad.convert_honey_at
and (
not ad.convert_field
or aD == 0
or aw.FieldName and ai(s.Position) == aw.FieldName
or (s.Position - ag.MasterRoomShop).Magnitude < 20
)
then
if x and aH() then
return h(l, r, p)
end
if ad.convert_honey and not ae.GetBuffInfo"Festive Blessing"then
if l and ar() then
return "wreath"
end
local y = if o and p then g(o, p, q) else nil
if y == "used" then
return nil
elseif y then
return y
end
if ad.convert_reset then
aF()
end
return "honey"
end
end
return nil
end
local l = 70
local function m()
local n = aw.Root.Position
for o, p in aq.FestiveGift do
local q = aq.TokensIdMap[o]
local r = (p - n).Magnitude
if not q or q.End < os.clock() then
aq.FestiveGift[o] = nil
continue
elseif r > l or q.End - os.clock() < r / aw.Humanoid.WalkSpeed + 0.5 then
continue
elseif math.abs(p.Y - n.Y) > 8 or ap(n, p) then
continue
end
local s = aw.Console
s.Status(true, "Collecting a Festive Gift")
ao(p, 3, q.Bucket1, o, true)
aq.FestiveGift[o] = nil
return not ax.Cancelled and not ax.Cancelled2
end
return true
end
local n
ac.Add("convert", function(o, p)
if not n then
n = aB.Honeycomb.Value
end
if
not n
or not p and not ad.convert_honey and not ad.convert_balloon and not aw.ConvertNow
then
return true
end
local q = n.Phase
local r = n.Platform.Value
local s = k(true, q.Value ~= "Idle")
if not s and not p then
return true
elseif s == "restart" then
return false
elseif s == "wreath" and not p then
ac.EnabledTasks.wreath = true
return false
end
local t = d
if s == "converter" and t then
d = nil
local u = aB.CoreStats.Pollen.Value
as.DoToy(t.Name, t.Toy)
if not o.Cancelled then
az(function()
return aB.CoreStats.Pollen.Value > u * 0.5 and not ax.Cancelled
end, 3)
if aB.CoreStats.Pollen.Value > u * 0.5 then
aM[t.Name] = os.clock() + aL
end
end
return false
end
local u = aw.Console
u.Status(true, "Converting", if p then "honey for rbc" else s)
while k(nil, true) and aA.Heartbeat:Wait() do
if not an(aB.SpawnPos.Value.Position, "Hive") then
return false
end
if ad.convert_balloon and ad.convert_enzymes and af().HiveBalloon then
ah(o, { Skip = true, Enzymes = true })
end
if ad.convert_cool_breeze and not ae.GetBuffInfo"Cool Breeze"then
local v = af()
local w = v.PlayerActiveTimes
local x = workspace:GetServerTimeNow()
if
(v.Eggs.Snowflake or 0) > 0
and not av(v)
and (not w.Snowflake or x - w.Snowflake> 3)
then
ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
w.Snowflake= x
end
end
if r and q.Value == "Idle" then
ae.Button("Hives", nil, aB, r)
az(function()
return q.Value == "Idle"
end, 2)
if q.Value == "Idle" then
u.Error"Failed to press convert button"
end
end
if ad.convert_festive_gift and not m() then
return false
end
az(function()
return not ax.Cancelled
end, 1)
end
if not ak.DelayConvert() then
az(function()
return not ax.Cancelled
end, 5)
end
return not ax.Cancelled
end, true, { "ComboField", "IgnoreField", "IgnoreConvert" })
ac.EnabledTasks.convert = true
return nil
end a.fk=function()local ab=a.cache.fk if not ab then ab={c=aa()}a.cache.fk=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.ev().Equip
local ad = a.i()
local ae = a.k()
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
end a.fl=function()local ab=a.cache.fl if not ab then ab={c=aa()}a.cache.fl=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.a8()
local ae = a.a_().Pathfind
local af = a.n()
local ag = a.a0().Escape
local ah, ai = 28, 8
ab.Add("movetofield", function(aj)
local ak = ac.Root
local al = ak.Position
local am = ac.FieldName
local an = ac.FieldPosition
if not am or not an then
return false
end
if af.Find(al) == am then
return true
end
if not ad.GummyLeave() then
return false
end
if am == "Coconut Field" then
an += Vector3.new(0, 0, -10)
end
local ao, ap = aj.AvoidMob, ac.FieldSize
if ao and ao.Parent and ap and af.Find(ao.Position) == am then
local aq = (aj.AvoidMobRange or ah) + ai
local ar = ag(al, ao.Position, an, ap, aq)
local as = Vector3.new(ar.X, an.Y, ar.Z)
if af.Find(as) == am then
an = as
end
end
if not ae(an, am) then
return false
end
return af.Find(ak.Position) == am
end, true, { "IgnoreField" })
ab.EnabledTasks.movetofield = true
return nil
end a.fm=function()local ab=a.cache.fm if not ab then ab={c=aa()}a.cache.fm=ab end return ab.c end end do local function aa()a.g()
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
end a.fn=function()local ab=a.cache.fn if not ab then ab={c=aa()}a.cache.fn=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.E().Items
local af = a.bX()
.Run
local ag = a.fn()
local ah = a.er()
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
local am = al:FindFirstChild"HumanoidRootPart"		aj = if am and am:IsA"BasePart"then am else nil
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
end a.fo=function()local ab=a.cache.fo if not ab then ab={c=aa()}a.cache.fo=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.E().Items
local af = a.b()
.LocalPlayer
local ag = a.bX()
.Run
local ah = a.fn()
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
end a.fp=function()local ab=a.cache.fp if not ab then ab={c=aa()}a.cache.fp=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.n()
local ae = a.E().Items
local af = a.eq()
local ag = a.h()
local ah = a.k()
.State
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
end a.fq=function()local ab=a.cache.fq if not ab then ab={c=aa()}a.cache.fq=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.i()
local ae = a.fn()
local af = a.E().Items.Aphid
local ag local ah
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
end a.fr=function()local ab=a.cache.fr if not ab then ab={c=aa()}a.cache.fr=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.E().Items
local ah = a.n()
local ai = a.eU()
local aj = a.eq()
local ak = a.a5()
ac.Add("avoidmobs", function(al)
local am = af.FieldName
local an = ak.Left() ~= nil
if not am or not next(ag.Mob) and not an or ah.Find(af.Root.Position) ~= am then
return true
end
local ao= (ai() )
if an then
local
ap, aq =ak.Monsters()
for ar, as in aq do
ao = ao or {}
(ao )[ar] = as
end
end
if not ao then
return true
end
local ap = al.Avoid or {}
al.Avoid = ap
for aq, ar in ao do
ap[aq] = math.max(ap[aq] or 0, ar)
end
local aq = aj(af.Root.Position, am, ap)
if aq then
af.Humanoid:Move(aq, false)
return false
end
return true
end, true, { "IgnoreField", "IgnoreAvoidMobs" })
local function al()
ac.EnabledTasks.avoidmobs = ae.avoid_mobs or nil
end
al()
ad.OnChange("avoid_mobs", al)
return nil
end a.fs=function()local ab=a.cache.fs if not ab then ab={c=aa()}a.cache.fs=ab end return ab.c end end do local function aa()a.g()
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
end a.ft=function()local ab=a.cache.ft if not ab then ab={c=aa()}a.cache.ft=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.E().Items.ComboCoconut
local af = a.G()
local ag = a.I()
local ah = a.m()
.GetBuffInfo
local ai = a.ft()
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
end a.fu=function()local ab=a.cache.fu if not ab then ab={c=aa()}a.cache.fu=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.k()
local ae = ad.State
local af = a.i()
local ag = a.E().Items
local ah = a.m()
.GetBuffInfo
local ai = a.G()
local aj = a.a8().FarmParticle
local ak = a.I()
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
end a.fv=function()local ab=a.cache.fv if not ab then ab={c=aa()}a.cache.fv=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.bq()
local af = a.Y()local ag = a.a8().FarmParticle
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
end a.fw=function()local ab=a.cache.fw if not ab then ab={c=aa()}a.cache.fw=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.bX()
.Run
local ad = a.i()
local ae = a.k()
local af = ae.State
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
end, true, { "IgnoreMats" })
local function ag()
ab.Cancel("materials", af.materials, ad.Task2, "Cancelled2", true)
end
ag()
ae.OnChange("materials", ag)
return nil
end a.fx=function()local ab=a.cache.fx if not ab then ab={c=aa()}a.cache.fx=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.E().Items
local ae = a.J()
local af = a.I()
local ag = a.k()
.State
local ah = a.m()
.GetBuffInfo
local ai = a.a8().FarmParticle
ab.Add("xflame", function(aj)
local ak = ac.FieldName
if not ak then
return false
end
local al, am =ah"Scorching Star Aura"	if not am or ag.scorching_score ~= 0 and am > ag.scorching_score then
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
end a.fy=function()local ab=a.cache.fy if not ab then ab={c=aa()}a.cache.fy=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.E().Items
local ae = ad.Precise
local af = a.k()
.State
local ag = a.I()
local ah = a.a8().FarmParticle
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
end a.fz=function()local ab=a.cache.fz if not ab then ab={c=aa()}a.cache.fz=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.m()
.GetBuffInfo
local af = a.E().Items
local ag = af.PreciseConfirm
local ah = af.PreciseGroup
local ai = af.Precise
local aj = a.H()
local ak = a.I()
local al = a.J()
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
end, true, { "Loot" })
return nil
end a.fA=function()local ab=a.cache.fA if not ab then ab={c=aa()}a.cache.fA=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.J()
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
end a.fB=function()local ab=a.cache.fB if not ab then ab={c=aa()}a.cache.fB=ab end return ab.c end end do local function aa()a.g()
local ac = a.i()
local ad = a.ft()
local ae = a.G()
local af = a.H()
local ag = a.I()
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
local aE
for aF = ay, 1, -1 do
local aG = ax[aF]
local aH = aG.Pos
local aI = aG.EndTime
local aJ = 1
if au > 0 then
for aK = aF + 1, ay do
local aL = ax[aK]
if aL.ArriveTime <= aG.EndTime then
continue
end
local aM = 1 + aC[aK]
local aN = aD[aK]
if not aj(aM, aN, aJ, aI) then
continue
end
local aO = ah(aH, aL.Pos)
local b = aG.EndTime + aO / au
if
not ai(aL, b, aq)
or aw and ag(aw, aH, aL.Pos)
then
continue
end
aJ = aM
aI = aN
end
end
aC[aF] = aJ
aD[aF] = aI
if aj(az, aA, aJ, aI) then
continue
end
local aK = az == aJ and aA == aI
local aL = ah(at, aH)
local aM = if aL < as
then av
elseif au > 0 then av + (aL - as + 0.1) / au
else math.huge
if
not ai(aG, aM, aq)
or (aK and aM >= aB)
or aw and ag(aw, at, aH)
then
continue
end
aE = aH
az = aJ
aA = aI
aB = aM
end
if not aE then
return true
end
if ar then
ak.Priority = ar
end
if not ad(ak, al, aE, ao, aq) then
return false
end
end
return true
end
end a.fC=function()local ab=a.cache.fC if not ab then ab={c=aa()}a.cache.fC=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.E().Items.Shower
local ae = a.fC()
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
end a.fD=function()local ab=a.cache.fD if not ab then ab={c=aa()}a.cache.fD=ab end return ab.c end end do local function aa()a.g()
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
end a.fE=function()local ab=a.cache.fE if not ab then ab={c=aa()}a.cache.fE=ab end return ab.c end end do local function aa()a.g()
local ac = a.fE()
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
end a.fF=function()local ab=a.cache.fF if not ab then ab={c=aa()}a.cache.fF=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.a8().FarmParticle
local af = a.I()
local ag = a.E().Items
local ah = ag.Precise
local ai = ag.PreciseConfirm
local aj = a.fF()
local ak = a.a_().GetPath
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
local aE, aF, aG
for aH, aI in ah do
aD += 1
if
not aI.Touched
and aI.Field == ay
and not ai.Waiting(aH, os.clock())
and not (at.Avoid and af(at.Avoid, az.Position, aI.Position))
then
local aJ = aI.Position.X - az.Position.X
local aK = aI.Position.Z - az.Position.Z
local aL = aJ * aJ + aK * aK
if aI.End - os.clock() - 0.5 < math.sqrt(aL) / aA then
continue
end
aC += 1
if not aG or aL < aG then
aF = aI.Position
aG = aL
aE = aH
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
ax = aF
aw = aE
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
end a.fG=function()local ab=a.cache.fG if not ab then ab={c=aa()}a.cache.fG=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.E().Items
local ae = ad.DupedSmiley
local af = a.k()
local ag = a.b9()
local ah = a.ai()
local ai = a.a8().FarmParticle
local aj = a.m()
.GetBuffInfo
local ak = a.G()
local al = a.H()
local am = a.I()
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
end a.fH=function()local ab=a.cache.fH if not ab then ab={c=aa()}a.cache.fH=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.a3()
.State.Tasks
local af = a.E().Items.DupedBear
local ag = a.ai()
local ah = a.a8().FarmParticle
local ai = a.m()
.GetBuffInfo
local aj = a.G()
local ak = a.H()
local al = a.I()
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
end a.fI=function()local ab=a.cache.fI if not ab then ab={c=aa()}a.cache.fI=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.k()
.Values
local ad = a.i()
local ae = a.a3()
.State.Tasks
local af = a.E().Items.Field
local ag = a.a8().FarmParticle
local ah = a.H()
local ai = a.I()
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
end a.fJ=function()local ab=a.cache.fJ if not ab then ab={c=aa()}a.cache.fJ=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.a3()
.State.Tasks
local ae = a.E().Items.DupedTokens
local af = a.bT()
local ag = a.a8().FarmParticle
local ah = a.k()
.State
local ai = a.G()
local aj = a.H()
local ak = a.I()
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
end a.fK=function()local ab=a.cache.fK if not ab then ab={c=aa()}a.cache.fK=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.E().Items.Coconut
local af = a.fC()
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
end a.fL=function()local ab=a.cache.fL if not ab then ab={c=aa()}a.cache.fL=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.E().Items.Lob
local ae = a.dn()
local af = a.ci()
local ag = a.b()
.WaitWhile
local ah = a.a8().FarmParticle
local ai = a.k()
.Values
local aj = a.G()
local ak = a.H()
local al = a.I()
local am = 1.2
local an = 0.3
ab.Add("lobs", function(ao)
if not next(ad) then
ab.EnabledTasks.lobs = nil
return true
end
local ap = ac.FieldName
if not ap then return false end
if ae.Luck.Paused(os.clock()) then
return true
end
local aq = ac.Root.Position
local ar = {}
for as, at in ad do
local au = af.Key(at.Name)
if not ai[au] then
ad[as] = nil
continue
end
if aj(at.Pos, at, ad, as) ~= ap then
continue
end
local av = {}
for aw, ax in at.Landings do
local ay = Vector3.new(ax.X, aq.Y, ax.Z)
if
ak(ay, ao.Origin, ao.Range)
and not (ao.Avoid and al(ao.Avoid, aq, ay))
then
table.insert(av, ax)
end
end
local aw = ai[`{au}_prio`]
table.insert(ar, {
ID = as,
Landings = av,
Priority = if type(aw) == "number" then aw else 1,
})
end
local as = ae.Pick(ar)
if not as then
return true
end
if as.Slack > am then
ae.WakeIn(af.Spare(as.Slack), as.ID)
return true
end
local at = as.ID
if not ah(Vector3.new(as.X, aq.Y, as.Z), ae.REACH, ad, at) then
return false
end
ag(function()
return not ao.Cancelled and not ao.Cancelled2 and ad[at] ~= nil
end, math.max(as.At + an - os.clock(), 0.05))
if ad[at] and os.clock() > as.At then
ae.Luck.Missed(os.clock())
end
return not ao.Cancelled and not ao.Cancelled2
end, true, { "Loot" })
return nil
end a.fM=function()local ab=a.cache.fM if not ab then ab={c=aa()}a.cache.fM=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.a8().FarmParticle
local ae = a.eR()
local af = a.E().Items.Field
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
end a.fN=function()local ab=a.cache.fN if not ab then ab={c=aa()}a.cache.fN=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.i()
local ae = a.a8().FarmParticle
local af = a.H()
local ag = a.I()
local ah = a.eR()
local ai = a.m()
local aj = ai.GetBuffTile
local ak = ai.GetBuffInfo
local al = a.J()
local am = a.E().Items
local an = am.Field
local ao = am.TokensIdMap
local ap = "Precision"
local aq = 4
local ar = 10
local function as(at, au)	return au.Name == ap
end
local function at()	if not al.WantsPrecise() then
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
local aD, aE, aF, aG = ah(au, aC, not au.XFlame)
if not av then
local aH = ax.BuffToken
local aI, aJ
local aK = workspace:GetServerTimeNow()
local aL = if aG then aG * aG else nil
for aM, aN in aH do
local aO = aN.Pos
if not au.IgnoreHeight and math.abs(aO.Y - az.Y) > 6 then
continue
end
local b = aO.X - az.X
local c = aO.Z - az.Z
local d = b * b + c * c
if aL and d >= aL then
continue
end
local e = aj(aN.Name)
local f = if e then (e.TimerDur - (aK - e.TimerStart)) else 0
local g = if e then (f / e.TimerDur) else 0
if
f > 4
or aI and g > aI
or aI and g == aI and aJ and d >= aJ
or not af(aO, au.Origin, au.Range)
or au.Avoid and ag(au.Avoid, az, aO)
then
continue
end
local h = ao[aM]
if h and h.End - aB - 0.5 < math.sqrt(d) / aA then
continue
end
aI = g
aJ = d
aD = aH
aE = aM
aF = aO
end
end
return if aF and aE then ae(aF, 4, aD, aE, true) and "again" else true
end, true, { "IgnorePrio" })
ac.EnabledTasks.prioritytoken = true
return nil
end a.fO=function()local ab=a.cache.fO if not ab then ab={c=aa()}a.cache.fO=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.E().Items.Cloud
local ae = a.G()
local af = a.H()
local ag = a.I()
local ah = a.a8().FarmParticle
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
end a.fP=function()local ab=a.cache.fP if not ab then ab={c=aa()}a.cache.fP=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.a3()
.State.Tasks
local ae = a.E().Items.Bloom
local af = a.k()
.Values
local ag = a.G()
local ah = a.I()
local function ai(aj)	if not aj or #aj == 0 then
return 0
end
local ak	for al, am in aj do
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
end a.fQ=function()local ab=a.cache.fQ if not ab then ab={c=aa()}a.cache.fQ=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.G()
local ae = a.H()
local af = a.I()
local ag = a.E().Items.Fuzzbomb
local ah = a.a8().FarmParticle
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
end a.fR=function()local ab=a.cache.fR if not ab then ab={c=aa()}a.cache.fR=ab end return ab.c end end do local function aa()
local ab = a.L()
local ac = a.i()
local ad = a.E().Items.Bubble
local ae = a.k()
.State
local af = a.a8().FarmParticle
local ag = a.m()
.GetBuffInfo
local ah = a.G()
local ai = a.H()
local aj = a.I()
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
end a.fS=function()local ab=a.cache.fS if not ab then ab={c=aa()}a.cache.fS=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.E().Items.Flame
local ae = a.k()
.State
local af = a.J()
local ag = a.m()
.GetBuffInfo
local ah = a.a8().FarmParticle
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
end a.fT=function()local ab=a.cache.fT if not ab then ab={c=aa()}a.cache.fT=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.G()
local af = a.E().Items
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
local aE = aC * aC + aD * aD
local aF = av[aB]
local aG = ay + aF
if aE < aG * aG then
aA += 1
az[aA] = { x = at[aB], z = au[aB], radius_sq = aF * aF }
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
local aE = aw[aA]
for aF = aA + 1, as do
local aG = aB - at[aF]
local aH = aC - au[aF]
local aI = aG * aG + aH * aH
local aJ = aD + av[aF]
if aI < aJ * aJ then
aE += 1
aw[aF] += 1
end
end
aw[aA] = aE
if aE > ax then
ax = aE
ay = aA
az = 1
elseif aE == ax then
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
local aE = ap(ar, aD, ax)
local aF = am(aA, aE)
if not aC or aF < aB then
aB = aF
aC = aE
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
end a.fU=function()local ab=a.cache.fU if not ab then ab={c=aa()}a.cache.fU=ab end return ab.c end end do local function aa()a.g()
local ac = a.L()
local ad = a.i()
local ae = a.k()
.State
local af = a.fU()
local ag = a.a8().FarmParticle
local ah = a.eR()
local ai = a.E().Items.Field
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
end a.fV=function()local ab=a.cache.fV if not ab then ab={c=aa()}a.cache.fV=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.E().Items.Leaves
local ae = a.k()
.State
local af = a.a8().FarmParticle
local ag = a.b()
.RunService
local ah = a.fU()
local ai = a.H()
local aj = a.G()
local ak = a.I()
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
end a.fW=function()local ab=a.cache.fW if not ab then ab={c=aa()}a.cache.fW=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.fU()
local ae = a.H()
local af = a.b()
.WaitWhile
local ag = a.fF()
local ah = a.a_().GetPath
local ai = a.a8().FarmParticle
local aj = a.k()
.State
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
local aE = Vector3.new(az, 0, aA)
if not av or ad(aE) then
return ai(aE, 4)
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
end a.fX=function()local ab=a.cache.fX if not ab then ab={c=aa()}a.cache.fX=ab end return ab.c end end do local function aa()local ab = a.L()
local ac = a.i()
local ad = a.k()
.State
local ae = a.dI()
local af = a.a8().FarmParticle
local ag = a.I()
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
end, true, { "Loot", "Range", "Origin" }, ab.Priorities.markstand- 1)
local function ah()
ab.EnabledTasks.anomaly_spot = ad.anomaly_spot or nil
end
ah()
a.k()
.OnChange("anomaly_spot", ah)
return nil
end a.fY=function()local ab=a.cache.fY if not ab then ab={c=aa()}a.cache.fY=ab end return ab.c end end do local function aa()
local ab = a.f()
.Load
ab("tabs/1.home", function()
return a.ds()
end)
ab("tabs/2.farming", function()
return a.dt()
end)
ab("tabs/3.combat", function()
return a.dw()
end)
ab("tabs/5.planters", function()
return a.dy()
end)
ab("tabs/7.rbc", function()
return a.dz()
end)
ab("tabs/8.webhook", function()
return a.dA()
end)
ab("tabs/9.settings", function()
return a.dD()
end)
ab("tabs/10.config", function()
return a.dE()
end)
ab("tabs/12.beesmas", function()
return a.dL()
end)
ab("tabs/13.hive", function()
return a.dM()
end)
ab("tabs/14.errors", function()
return a.dN()
end)
ab("tabs/15.field_report", function()
return a.dQ()
end)
ab("tabs/16.next_up", function()
return a.dU()
end)
ab("tabs/17.rejoin", function()
return a.dX()
end)
ab("tabs/18.amulets", function()
return a.d_()
end)
ab("tabs/19.boosts", function()
return a.d1()
end)
ab("tabs/20.stop_timer", function()
return a.d2()
end)
ab("tabs/21.stickers", function()
return a.d5()
end)
ab("tabs/22.updates", function()
return a.d6()
end)
ab("tabs/23.honey_days", function()
return a.d8()
end)
ab("tabs/24.journal", function()
return a.d9()
end)
ab("tabs/25.home", function()
return a.ea()
end)
ab("tabs/26.balloon", function()
return a.ed()
end)
ab("tabs/27.boost_mode", function()
return a.ee()
end)
ab("tabs/28.combos", function()
return a.ef()
end)
ab("tabs/29.honey_graph", function()
return a.ej()
end)
ab("main/2.menus", function()
return a.a7()
end)
ab("main/3.boost_mode", function()
return a.ek()
end)
ab("main/4.ants", function()
return a.el()
end)
ab("main/5.boostfirst", function()
return a.em()
end)
ab("main/6.errands", function()
return a.en()
end)
ab("main/7.anomaly", function()
return a.eo()
end)
ab("main/8.stick_bug", function()
return a.es()
end)
ab("main/9.gummy", function()
return a.eu()
end)
ab("main/10.rbc", function()
return a.ez()
end)
ab("main/11.roboparty", function()
return a.eA()
end)
ab("main/12.vicious", function()
return a.eC()
end)
ab("main/13.sprouts", function()
return a.eD()
end)
ab("main/14.puffshrooms", function()
return a.eF()
end)
ab("main/15.passives", function()
return a.eG()
end)
ab("main/16.windy", function()
return a.eI()
end)
ab("main/17.planters", function()
return a.eL()
end)
ab("main/18.claim_quests", function()
return a.eM()
end)
ab("main/19.mondo", function()
return a.eO()
end)
ab("main/20.bosses", function()
return a.eT()
end)
ab("main/21.mobs", function()
return a.eV()
end)
ab("main/22.dapper", function()
return a.eW()
end)
ab("main/23.toys", function()
return a.eY()
end)
ab("main/24.runes", function()
return a.eZ()
end)
ab("main/25.wreath", function()
return a.e_()
end)
ab("main/26.gift_boxes", function()
return a.e0()
end)
ab("main/27.auto_combo", function()
return a.e1()
end)
ab("main/28.quest_items", function()
return a.e3()
end)
ab("main/29.rune_shards", function()
return a.e4()
end)
ab("main/30.follow", function()
return a.e5()
end)
ab("main/31.crafting", function()
return a.e7()
end)
ab("main/32.snowbear", function()
return a.e8()
end)
ab("main/33.machines", function()
return a.e9()
end)
ab("main/34.hidden_stickers", function()
return a.fa()
end)
ab("main/35.guiding", function()
return a.fb()
end)
ab("main/36.planter_field", function()
return a.fc()
end)
ab("main/37.quests", function()
return a.fe()
end)
ab("main/38.badges", function()
return a.fh()
end)
ab("main/39.snail", function()
return a.fi()
end)
ab("main/40.set_field", function()
return a.fj()
end)
ab("farm/1.convert", function()
return a.fk()
end)
ab("farm/2.mask", function()
return a.fl()
end)
ab("farm/3.movetofield", function()
return a.fm()
end)
ab("farm/avoid/4.mondo", function()
return a.fo()
end)
ab("farm/avoid/5.snail", function()
return a.fp()
end)
ab("farm/avoid/6.vicious", function()
return a.fq()
end)
ab("farm/avoid/7.aphid", function()
return a.fr()
end)
ab("farm/avoid/8.mobs", function()
return a.fs()
end)
ab("farm/falling/9.combo", function()
return a.fu()
end)
ab("farm/red/10.markstand", function()
return a.fv()
end)
ab("farm/11.sprinklers", function()
return a.fw()
end)
ab("farm/12.materials", function()
return a.fx()
end)
ab("farm/red/13.xflame", function()
return a.fy()
end)
ab("farm/red/14.xflamelineup", function()
return a.fz()
end)
ab("farm/red/15.preciseavoid", function()
return a.fA()
end)
ab("farm/red/16.precisemaintain", function()
return a.fB()
end)
ab("farm/falling/17.showers", function()
return a.fD()
end)
ab("farm/red/18.precise", function()
return a.fG()
end)
ab("farm/duped/19.dupedsmiley", function()
return a.fH()
end)
ab("farm/duped/20.dupedbear", function()
return a.fI()
end)
ab("farm/particles/21.petals", function()
return a.fJ()
end)
ab("farm/duped/22.dupedtokens", function()
return a.fK()
end)
ab("farm/falling/23.coconuts", function()
return a.fL()
end)
ab("farm/particles/24.lobs", function()
return a.fM()
end)
ab("farm/tokens/25.tokenlink", function()
return a.fN()
end)
ab("farm/tokens/26.prioritytoken", function()
return a.fO()
end)
ab("farm/plane/27.clouds", function()
return a.fP()
end)
ab("farm/particles/28.blooms", function()
return a.fQ()
end)
ab("farm/plane/29.fuzzbombs", function()
return a.fR()
end)
ab("farm/particles/30.bubbles", function()
return a.fS()
end)
ab("farm/red/31.flames", function()
return a.fT()
end)
ab("farm/avoid/32.overlap", function()
return a.fU()
end)
ab("farm/tokens/33.token", function()
return a.fV()
end)
ab("farm/particles/34.leaves", function()
return a.fW()
end)
ab("farm/avoid/35.flower", function()
return a.fX()
end)
ab("farm/36.anomaly_spot", function()
return a.fY()
end)
return true
end a.fZ=function()local ab=a.cache.fZ if not ab then ab={c=aa()}a.cache.fZ=ab end return ab.c end end do local function aa()
local ab = a.a()
ab.Step"waiting for the game"while not game:IsLoaded() do
task.wait()
end
local ac = a.b()
local ad = ac.LocalPlayer
local ae= ad:WaitForChild("PlayerGui", 60)
ac.WaitWhile(function()
local af = ae:FindFirstChild"LoadingScreenGui"	local ag = if af then af:FindFirstChild("LoadingMessage", true) else nil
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
ab.Step"reading the game"local ag = a.f()
local ah = a.cw()
a.n()
.Load()
local ai = a.cT()
local aj = a.k()
aj.GenerateDefaults(ai)
aj.GenerateDefaults(a.cu()
.Schemas)
a.bA()
.LoadPlayerConfig(a.bC()
.LoadConfig)
ab.Step"building the window"local ak = a.e()
local al = a.df()(ak)
al:Load(ai)
ah(al)
_G.loading = nil
ab.Step"looking for your hive"
local am = a.dg()
am()
ab.Step"starting the tasks"a.dr()
a.fZ()
local an = a.be()an.Start()
a.ba()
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
end a.f_=function()local ab=a.cache.f_ if not ab then ab={c=aa()}a.cache.f_=ab end return ab.c end end end
local aa = 45
local ab = _G.loading
if type(ab) == "number" and os.clock() - ab < aa then
return
end
_G.loading = os.clock()
local ac = a.a()
ac.Step"loading"
local ad, ae = xpcall(function()
return a.f_()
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
