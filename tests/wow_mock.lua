-- Imitación mínima del API de WoW para probar el addon fuera del juego.
-- No dibuja nada: guarda lo que el addon pide (textos, tamaños, scripts,
-- eventos) para que los tests lo comprueben. Un método que no está aquí no
-- hace nada y devuelve nil, así que el addon carga aunque use más API.
WOW = { printed = {}, timers = {}, locale = WOW_LOCALE or "enUS", now = 1700000000 }

unpack = unpack or table.unpack
tinsert, tremove = table.insert, table.remove
strlower, strupper, strfind, strsub, format = string.lower, string.upper, string.find, string.sub, string.format
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
function strsplit(sep, s)
    local out = {}
    for piece in (s .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = piece end
    return unpack(out)
end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function GetLocale() return WOW.locale end
function GetServerTime() return WOW.now end
function InCombatLockdown() return false end
BackdropTemplateMixin = {}
UISpecialFrames = {}
SlashCmdList = {}
C_Timer = {
    After = function(seconds, fn) table.insert(WOW.timers, { at = WOW.now + seconds, fn = fn }) end,
}

-- Avanza el reloj y ejecuta los temporizadores que toquen (sobre una copia de
-- la lista, porque un temporizador puede programar otro).
function WOW.advance(seconds)
    WOW.now = WOW.now + (seconds or 0)
    local due, keep = {}, {}
    for _, t in ipairs(WOW.timers) do
        if t.at <= WOW.now then due[#due + 1] = t else keep[#keep + 1] = t end
    end
    WOW.timers = keep
    for _, t in ipairs(due) do t.fn() end
end

------------------------------------------------------------------------
-- Marcos, texturas y textos
------------------------------------------------------------------------

local Object = {}
local function noop() end
-- Los métodos (empiezan por mayúscula) que no están aquí no hacen nada; los
-- campos que no existen son nil, como en una tabla normal.
local mt = { __index = function(_, k)
    return Object[k] or (type(k) == "string" and k:match("^%u") and noop) or nil
end }
local registry = {} -- evento -> marcos que lo escuchan

local function New(kind, parent)
    local o = setmetatable({ kind = kind, parent = parent, children = {}, scripts = {}, hooks = {}, shown = true,
        width = 0, height = 0, points = {}, events = {}, level = parent and (parent.level or 0) + 1 or 0 }, mt)
    if parent and parent.children then table.insert(parent.children, o) end
    return o
end

function Object:SetScript(name, fn) self.scripts[name] = fn end
function Object:GetScript(name) return self.scripts[name] end
function Object:HookScript(name, fn)
    self.hooks[name] = self.hooks[name] or {}
    table.insert(self.hooks[name], fn)
end
function Object:Fire(name, ...)
    if self.scripts[name] then self.scripts[name](self, ...) end
    for _, fn in ipairs(self.hooks[name] or {}) do fn(self, ...) end
end
function Object:Show()
    if self.shown then return end
    self.shown = true
    self:Fire("OnShow")
end
function Object:Hide()
    if not self.shown then return end
    self.shown = false
    self:Fire("OnHide")
end
function Object:SetShown(v) if v then self:Show() else self:Hide() end end
function Object:IsShown() return self.shown end
function Object:IsVisible()
    local o = self
    while o do
        if not o.shown then return false end
        o = o.parent
    end
    return true
end
function Object:SetSize(w, h)
    self.width, self.height = w, h
    self:Fire("OnSizeChanged", w, h)
end
function Object:SetWidth(w) self:SetSize(w, self.height) end
function Object:SetHeight(h) self:SetSize(self.width, h) end
function Object:GetWidth() return self.width end
function Object:GetHeight() return self.height end
function Object:GetSize() return self.width, self.height end
function Object:SetPoint(...) table.insert(self.points, { ... }) end
function Object:ClearAllPoints() self.points = {} end
function Object:GetPoint()
    local p = self.points[1] or { "CENTER" }
    return p[1], UIParent, p[1], 0, 0
end
function Object:GetParent() return self.parent end
function Object:GetFrameLevel() return self.level end
function Object:SetFrameLevel(l) self.level = l end
function Object:SetText(t) self.text = t end
function Object:GetText() return self.text end
function Object:GetStringWidth() return #(self.text or "") * 6 end
function Object:SetTexture(t) self.texture = t end
function Object:GetTexture() return self.texture end
function Object:SetChecked(v) self.checked = v and true or false end
function Object:GetChecked() return self.checked end
function Object:SetFocus() self.focused = true end
function Object:ClearFocus()
    if not self.focused then return end
    self.focused = false
    self:Fire("OnEditFocusLost")
end
function Object:HasFocus() return self.focused end
function Object:Click(button) self:Fire("OnClick", button or "LeftButton") end
function Object:CreateTexture() return New("Texture", self) end
function Object:CreateFontString() return New("FontString", self) end
function Object:CreateAnimationGroup()
    local g = New("AnimationGroup", self)
    g.CreateAnimation = function() return New("Animation", g) end
    g.Play = function() g.playing = true end
    g.Stop = function() g.playing = false end
    g.IsPlaying = function() return g.playing end
    return g
end
for _, which in ipairs({ "Normal", "Highlight", "Pushed", "Disabled" }) do
    Object["Set" .. which .. "Texture"] = function(self, t)
        self["tex" .. which] = self["tex" .. which] or New("Texture", self)
        self["tex" .. which].texture = t
    end
    Object["Get" .. which .. "Texture"] = function(self) return self["tex" .. which] end
end
function Object:RegisterEvent(e)
    self.events[e] = true
    registry[e] = registry[e] or {}
    registry[e][self] = true
end
function Object:UnregisterEvent(e)
    self.events[e] = nil
    if registry[e] then registry[e][self] = nil end
end
function Object:UnregisterAllEvents()
    for e in pairs(self.events) do self:UnregisterEvent(e) end
end
function Object:IsEventRegistered(e) return self.events[e] == true end

UIParent = New("Frame")
Minimap = New("Frame", UIParent)
GameTooltip = New("GameTooltip", UIParent)

function CreateFrame(kind, name, parent)
    local f = New(kind, parent)
    if name then _G[name] = f end
    return f
end

DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) table.insert(WOW.printed, msg) end }

------------------------------------------------------------------------
-- Ayudas para los tests
------------------------------------------------------------------------

-- Lanza un evento a todos los marcos que lo escuchan.
function WOW.fire(event, ...)
    local list = {}
    for f in pairs(registry[event] or {}) do list[#list + 1] = f end
    for _, f in ipairs(list) do
        if f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end

-- Ejecuta un comando de chat ("/comando", "argumentos").
function WOW.slash(command, msg)
    for key, fn in pairs(SlashCmdList) do
        local i = 1
        while _G["SLASH_" .. key .. i] do
            if _G["SLASH_" .. key .. i] == command then return fn(msg or "") end
            i = i + 1
        end
    end
    error("no hay ningún comando " .. command)
end

-- Último mensaje del chat, sin colores.
function WOW.lastPrint()
    local msg = WOW.printed[#WOW.printed]
    return msg and (msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

-- Busca entre los descendientes de un marco (texturas y textos incluidos) el
-- primero que cumple la condición.
function WOW.find(root, test)
    for _, child in ipairs(root.children or {}) do
        if test(child) then return child end
        local found = WOW.find(child, test)
        if found then return found end
    end
end

------------------------------------------------------------------------
-- Funciones del juego que usan los addons pequeños
------------------------------------------------------------------------

WOW.clock = 1000
function GetTime() return WOW.clock end
do -- el reloj del juego avanza con los temporizadores
    local advance = WOW.advance
    function WOW.advance(seconds)
        WOW.clock = WOW.clock + seconds
        advance(seconds)
    end
end
function InCombatLockdown() return WOW.combat == true end
function IsShiftKeyDown() return WOW.shift == true end
function IsAltKeyDown() return WOW.alt == true end
function IsControlKeyDown() return WOW.ctrl == true end
function issecretvalue(v) return v == WOW.SECRET end
WOW.SECRET = setmetatable({}, { __tostring = function() error("valor secreto leído") end })
SOUNDKIT = setmetatable({}, { __index = function(_, k) return k end })
WOW.sounds = 0
function PlaySound() WOW.sounds = WOW.sounds + 1 end
WOW.loaded = {}
C_AddOns = { IsAddOnLoaded = function(name) return WOW.loaded[name] == true end }
C_CurrencyInfo = { GetCoinTextureString = function(n) return tostring(n) .. "c" end }
WOW.compartment = {}
AddonCompartmentFrame = { RegisterAddon = function(_, info) table.insert(WOW.compartment, info) end }

WOW.cvars = {}
C_CVar = {
    GetCVar = function(name) return WOW.cvars[name] end,
    SetCVar = function(name, value) WOW.cvars[name] = value end,
}

WOW.money, WOW.fps, WOW.home, WOW.world = 1234567, 59.7, 40, 60
WOW.gear = { [1] = { 50, 100 }, [16] = { 15, 100 } }
WOW.bags = { [0] = { 4, 0 }, [1] = { 3, 0 }, [2] = { 10, 32 } } -- la 2 es de hierbas
function GetMoney() return WOW.money end
function GetFramerate() return WOW.fps end
function GetNetStats() return 0, 0, WOW.home, WOW.world end
function GetInventoryItemDurability(slot) local g = WOW.gear[slot] if g then return g[1], g[2] end end
C_Container = { GetContainerNumFreeSlots = function(bag) local b = WOW.bags[bag] or { 0, 0 } return b[1], b[2] end }

-- Librerías del minimapa: guardan lo registrado y si se ve.
WOW.icons = {}
do
    local libs = {
        ["LibDataBroker-1.1"] = { NewDataObject = function(_, _, object) return object end },
        ["LibDBIcon-1.0"] = {
            Register = function(_, name, object, db) WOW.icons[name] = { object = object, shown = not db.hide } end,
            Show = function(_, name) WOW.icons[name].shown = true end,
            Hide = function(_, name) WOW.icons[name].shown = false end,
        },
    }
    function LibStub(name) return libs[name] end
end

------------------------------------------------------------------------
-- Equipo, inspección y tooltip de jugadores (SimpleGearScore)
------------------------------------------------------------------------

-- WOW.worn[unidad][hueco] = { calidad, nivel, tipo }; loading: hay pieza pero
-- aún sin enlace; unknown: con enlace pero sin datos.
WOW.worn = { player = {} }
WOW.class, WOW.guid, WOW.level = {}, { player = "Player-0" }, {}
WOW.inspected = 0
WOW.FULL_SET = {
    [1] = "INVTYPE_HEAD", [2] = "INVTYPE_NECK", [3] = "INVTYPE_SHOULDER", [5] = "INVTYPE_ROBE", [6] = "INVTYPE_WAIST",
    [7] = "INVTYPE_LEGS", [8] = "INVTYPE_FEET", [9] = "INVTYPE_WRIST", [10] = "INVTYPE_HAND", [11] = "INVTYPE_FINGER",
    [12] = "INVTYPE_FINGER", [13] = "INVTYPE_TRINKET", [14] = "INVTYPE_TRINKET", [15] = "INVTYPE_CLOAK",
    [16] = "INVTYPE_2HWEAPON", [18] = "INVTYPE_RANGED",
}
function WOW.unit(unit, guid, gear) WOW.guid[unit], WOW.worn[unit] = guid, gear end
local function Worn(unit, slot) return WOW.worn[unit] and WOW.worn[unit][slot] end
function GetInventoryItemID(unit, slot) return Worn(unit, slot) and 1 end
function GetInventoryItemLink(unit, slot) local i = Worn(unit, slot) return i and not i.loading and i or nil end
C_Item = {
    GetItemInfo = function(i) if not i.unknown then return "x", i, i[1], i[2], 1, "", "", 1, i[3] end end,
    GetDetailedItemLevelInfo = function(i) return i[2] end,
    RequestLoadItemDataByID = noop,
}
function UnitClass(unit) local c = WOW.class[unit] or "MAGE" return c, c end
function UnitLevel(unit) return WOW.level[unit] or 60 end
function UnitGUID(unit) return WOW.guid[unit] end
function UnitIsPlayer(unit) return WOW.guid[unit] ~= nil end
function UnitIsUnit(a, b) return WOW.guid[a] == WOW.guid[b] end
function UnitTokenFromGUID(guid) for u, g in pairs(WOW.guid) do if g == guid then return u end end end
function CanInspect() return true end
function CheckInteractDistance() return not WOW.far end
function hooksecurefunc(name, fn)
    local original = _G[name]
    _G[name] = function(...) original(...) fn(...) end
end
function NotifyInspect() WOW.inspected = WOW.inspected + 1 end

PaperDollFrame = New("Frame", UIParent)
PaperDollFrame.shown = false
CharacterModelScene = New("Frame", PaperDollFrame)
CharacterSecondaryHandSlot = New("Frame", PaperDollFrame)

GameTooltip.lines = {}
function GameTooltip:AddLine(s) table.insert(self.lines, s) end
function GameTooltip:GetUnit() return "x", self.unit end
Enum = { TooltipDataType = { Unit = 2 } }
local postCalls = {}
TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) table.insert(postCalls, fn) end }
-- Como en el juego: el tooltip se vacía, se rellena y después se enseña.
function WOW.hover(unit)
    GameTooltip:Hide()
    GameTooltip.lines, GameTooltip.unit = {}, unit
    for _, fn in ipairs(postCalls) do fn(GameTooltip) end
    GameTooltip:Show()
end
