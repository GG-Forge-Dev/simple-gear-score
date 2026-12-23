local T = {}

local BLUE = { 3, 60, "INVTYPE_HEAD" }

local function Clean(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function Reset(ns, WOW)
    WOW.advance(400) WOW.advance(10) -- caduca lo guardado y vacía los temporizadores
    WOW.combat, WOW.far, WOW.inspected = false, false, 0
    WOW.unit("mouseover", nil)
    _G.InspectFrame = nil
    ns.db.players, ns.db.character = true, true
    ns.Apply()
end
local function Lines()
    local n, last = 0, nil
    for _, l in ipairs(GameTooltip.lines) do if Clean(l):find("^GS ") then n, last = n + 1, Clean(l) end end
    return n, last
end
local function Hover(WOW, guid, gear)
    WOW.unit("mouseover", guid, gear)
    WOW.hover("mouseover")
end

T["al apuntar a otro jugador sale su GS una vez, sin pedirlo dos veces"] = function(ns, WOW)
    Reset(ns, WOW)
    Hover(WOW, "Player-1", { [1] = BLUE })
    assert(Lines() == 0 and WOW.inspected == 0, "espera un momento antes de pedirlo")
    WOW.advance(0.3)
    assert(WOW.inspected == 1)
    WOW.fire("INSPECT_READY", "Player-1")
    local n, text = Lines()
    assert(n == 1 and text:find("GS 61", 1, true) and text:find("60.0", 1, true), tostring(text))
    WOW.hover("mouseover")
    WOW.advance(5)
    assert(Lines() == 1 and WOW.inspected == 1, "la segunda vez sale de lo guardado")
end

T["dos inspecciones seguidas del mismo jugador no repiten la línea"] = function(ns, WOW)
    Reset(ns, WOW)
    Hover(WOW, "Player-8", { [1] = BLUE })
    WOW.fire("INSPECT_READY", "Player-8")
    WOW.fire("INSPECT_READY", "Player-8")
    assert(Lines() == 1, (Lines()))
end

T["cruzar el ratón por encima no pide nada al servidor"] = function(ns, WOW)
    Reset(ns, WOW)
    Hover(WOW, "Player-2", { [1] = BLUE })
    GameTooltip:Hide()
    WOW.advance(1)
    assert(WOW.inspected == 0)
end

T["nada en combate, lejos ni con la ventana de inspección abierta"] = function(ns, WOW)
    for i, block in ipairs({
        function() WOW.combat = true end,
        function() WOW.far = true end,
        function() _G.InspectFrame = CreateFrame("Frame") end,
    }) do
        Reset(ns, WOW)
        block()
        Hover(WOW, "Player-3" .. i, { [1] = BLUE })
        WOW.advance(1)
        assert(WOW.inspected == 0 and Lines() == 0, i)
    end
end

T["respeta 2 segundos entre peticiones, también las de otros addons"] = function(ns, WOW)
    Reset(ns, WOW)
    NotifyInspect("target")
    Hover(WOW, "Player-4", { [1] = BLUE })
    WOW.advance(0.3)
    assert(WOW.inspected == 1, "solo la del otro addon")
    WOW.advance(1.8)
    assert(WOW.inspected == 2)
end

T["aprovecha lo que inspeccionan otros"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.unit("mouseover", "Player-5", { [1] = BLUE })
    WOW.fire("INSPECT_READY", "Player-5")
    WOW.hover("mouseover")
    assert(Lines() == 1 and WOW.inspected == 0)
end

T["si las piezas aún cargan, vuelve a mirar y no enseña un número a medias"] = function(ns, WOW)
    Reset(ns, WOW)
    local gear = { [1] = BLUE, [2] = { loading = true } }
    Hover(WOW, "Player-6", gear)
    WOW.advance(0.3)
    WOW.fire("INSPECT_READY", "Player-6")
    assert(Lines() == 0)
    gear[2] = nil
    WOW.advance(0.5)
    assert(Lines() == 1)
end

T["los valores secretos se ignoran"] = function(ns, WOW)
    Reset(ns, WOW)
    Hover(WOW, WOW.SECRET, { [1] = BLUE })
    WOW.fire("INSPECT_READY", WOW.SECRET)
    WOW.advance(1)
    assert(Lines() == 0 and WOW.inspected == 0)
end

T["apagado, ni escucha ni pide"] = function(ns, WOW)
    Reset(ns, WOW)
    ns.db.players = false
    ns.Apply()
    Hover(WOW, "Player-7", { [1] = BLUE })
    WOW.advance(1)
    assert(Lines() == 0 and WOW.inspected == 0)
    ns.db.players = true
    ns.Apply()
end

T["mi línea sale en la ventana de personaje y cambia con el equipo"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.worn.player = { [1] = BLUE }
    PaperDollFrame:Hide() PaperDollFrame:Show()
    local text = WOW.find(ns.line, function(o) return o.kind == "FontString" end)
    assert(ns.line:IsShown() and Clean(text.text):find("GS 61", 1, true), text.text)
    WOW.worn.player = { [1] = BLUE, [5] = { 4, 66, "INVTYPE_CHEST" } }
    WOW.fire("PLAYER_EQUIPMENT_CHANGED", 5)
    assert(Clean(text.text):find("GS 136", 1, true), text.text)
    PaperDollFrame:Hide()
    assert(not ns.events:IsEventRegistered("PLAYER_EQUIPMENT_CHANGED"), "cerrada no escucha nada")
end

T["la ayuda de mi línea dice desde qué número es bueno"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.worn.player = { [1] = BLUE }
    PaperDollFrame:Hide() PaperDollFrame:Show()
    GameTooltip.lines = {}
    ns.line:Fire("OnEnter")
    local _, good = ns.Marks(60)
    assert(table.concat(GameTooltip.lines, "\n"):find(tostring(good), 1, true))
    PaperDollFrame:Hide()
end

T["mi línea se puede quitar"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.worn.player = { [1] = BLUE }
    PaperDollFrame:Show()
    ns.db.character = false
    ns.Apply()
    assert(not ns.line:IsShown())
    ns.db.character = true
    ns.Apply()
    assert(ns.line:IsShown())
    PaperDollFrame:Hide()
end

return T
