-- SimpleGearScore: tu GS en la ventana de personaje y el de otros jugadores al
-- pasar el ratón. Con la ventana cerrada y sin apuntar a nadie no hace nada.
local _, ns = ...
local L = ns.L

ns.DEFAULTS = { character = true, players = true }

local HOVER = 0.3        -- s apuntando a alguien antes de pedir su equipo
local GAP = 2            -- s entre peticiones: el servidor descarta las más seguidas
local FRESH = 300        -- s que vale lo guardado de un jugador
local MAX_CACHE = 200
local RESCAN = { 0.5, 1, 2 } -- s hasta volver a mirar si faltan datos de alguna pieza
local COLOR = { LOW = "9d9d9d", NORMAL = "1eff00", GOOD = "3399ff", GREAT = "a335ee" }

local cache, cached = {}, 0 -- GUID -> { texto, hora }
local lastInspect, inspects = -GAP, 0
local waiting = false    -- hay un intento programado
local written = false    -- el tooltip de ahora ya lleva la línea

local function Describe(unit)
    local score, avg = ns.Scan(unit)
    if not score then return end
    local _, class = UnitClass(unit)
    local rating = ns.Rate(score, UnitLevel(unit), class)
    local ilvl = ("%.1f"):format(avg)
    if not rating then return L.LINE_PLAIN:format(score, ilvl) end
    local color = "|cff" .. COLOR[rating]
    return L.LINE:format(color .. score .. "|r", color .. L[rating] .. "|r", ilvl)
end

------------------------------------------------------------------------
-- Otros jugadores
------------------------------------------------------------------------

-- El jugador del tooltip y su GUID. Nada en combate: ahí los datos son secretos.
local function Pointed()
    if InCombatLockdown() then return end
    local ok, _, unit = pcall(GameTooltip.GetUnit, GameTooltip) -- falla si no hay unidad
    if not ok or ns.Secret(unit) or not unit then return end
    local isPlayer, guid = UnitIsPlayer(unit), UnitGUID(unit)
    if ns.Secret(isPlayer) or ns.Secret(guid) or not isPlayer then return end
    return unit, guid
end

local function Write(text)
    written = true
    GameTooltip:AddLine(text, 1, 1, 1)
end

local function Known(guid)
    local c = cache[guid]
    return c and GetTime() - c.at < FRESH and c.text
end

local function Later(seconds, fn)
    if waiting then return end
    waiting = true
    C_Timer.After(seconds, fn)
end

local function Ask()
    waiting = false
    if not GameTooltip:IsShown() then return end
    local unit, guid = Pointed()
    if not unit or Known(guid) or InspectFrame and InspectFrame:IsShown() then return end
    if not CheckInteractDistance(unit, 1) or not CanInspect(unit, false) then return end
    local left = lastInspect + GAP - GetTime()
    if left > 0 then return Later(left, Ask) end
    NotifyInspect(unit)
end

local function OnTooltip(tip)
    if tip ~= GameTooltip or not ns.db.players then return end
    written = false
    local unit, guid = Pointed()
    if not unit then return end
    local text
    if UnitIsUnit(unit, "player") then text = Describe("player") else text = Known(guid) end
    if text then
        Write(text)
    elseif not UnitIsUnit(unit, "player") then
        Later(HOVER, Ask)
    end
end

-- Lee al jugador inspeccionado. Otra inspección cambia los datos: se deja.
local function Read(guid, try, turn)
    if turn ~= inspects or InCombatLockdown() then return end
    local shownUnit, shownGuid = Pointed()
    local unit = shownGuid == guid and shownUnit or UnitTokenFromGUID(guid)
    if ns.Secret(unit) or not unit then return end
    local text = Describe(unit)
    if text then
        if cached >= MAX_CACHE then
            wipe(cache)
            cached = 0
        end
        if not cache[guid] then cached = cached + 1 end
        cache[guid] = { text = text, at = GetTime() }
        if shownGuid == guid and not written and GameTooltip:IsShown() then
            Write(text)
            GameTooltip:Show() -- ajusta el tamaño a la línea nueva
        end
    elseif RESCAN[try] then
        C_Timer.After(RESCAN[try], function() Read(guid, try + 1, turn) end)
    end
end

------------------------------------------------------------------------
-- Mi línea, a los pies del personaje: no mueve ni tapa las estadísticas.
------------------------------------------------------------------------

local line

local function ShowHelp(self)
    local level, _, class = UnitLevel("player"), UnitClass("player")
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("GearScore")
    GameTooltip:AddLine(L.HELP, 1, 1, 1, true)
    GameTooltip:AddLine(L.MARKS:format(level, ns.Marks(level, class)), 1, 1, 1, true)
    GameTooltip:AddLine(L.NOT_SKILL, 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
end

local function CreateLine()
    line = CreateFrame("Frame", nil, PaperDollFrame)
    line:SetFrameLevel(CharacterModelScene:GetFrameLevel() + 20)
    line:SetPoint("BOTTOM", CharacterSecondaryHandSlot, "TOP", 0, 6)
    line:EnableMouse(true)
    local bg = line:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.55)
    line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    line.text:SetPoint("CENTER")
    line:SetScript("OnEnter", ShowHelp)
    line:SetScript("OnLeave", function() GameTooltip:Hide() end)
    ns.line = line
end

local function UpdateLine(try)
    if not PaperDollFrame:IsShown() or not ns.db.character then return end
    local text = Describe("player")
    line:SetShown(text ~= nil)
    if text then
        line.text:SetText(text)
        line:SetSize(line.text:GetStringWidth() + 12, 16)
    elseif RESCAN[try] then
        C_Timer.After(RESCAN[try], function() UpdateLine(try + 1) end)
    end
end

local events = CreateFrame("Frame")
ns.events = events
events:SetScript("OnEvent", function(_, event, guid)
    if event == "PLAYER_EQUIPMENT_CHANGED" then
        UpdateLine(1)
    elseif not ns.Secret(guid) and guid then
        Read(guid, 1, inspects)
    end
end)

function ns.Apply()
    if ns.db.players then events:RegisterEvent("INSPECT_READY") else events:UnregisterEvent("INSPECT_READY") end
    if ns.db.character and PaperDollFrame:IsShown() then
        if not line then CreateLine() end
        events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
        UpdateLine(1)
    else
        events:UnregisterEvent("PLAYER_EQUIPMENT_CHANGED")
        if line then line:Hide() end
    end
end

function ns.BuildOptions(f)
    ns.Check(f, 28, "SHOW_CHARACTER", "character", ns.Apply)
    ns.Check(f, 54, "SHOW_PLAYERS", "players", ns.Apply)
    return 82
end

function ns.Start()
    PaperDollFrame:HookScript("OnShow", ns.Apply)
    PaperDollFrame:HookScript("OnHide", ns.Apply)
    hooksecurefunc("NotifyInspect", function() -- cuenta también las de otros addons
        lastInspect, inspects = GetTime(), inspects + 1
    end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, OnTooltip)
    ns.Apply()
    ns.Slash("/sgs", 1, ns.Toggle)
    ns.Slash("/simplegearscore", 2, ns.Toggle)
end
