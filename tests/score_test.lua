-- La fórmula. Los valores esperados están calculados a mano con la fórmula
-- pública de GearScore: (nivel - A) / B * peso * 1.8618, redondeado hacia abajo.
local T = {}

local function Wear(WOW, unit, quality, level)
    WOW.worn[unit] = {}
    for slot, loc in pairs(WOW.FULL_SET) do WOW.worn[unit][slot] = { quality, level, loc } end
end

T["puntos de una pieza"] = function(ns)
    assert(ns.ItemPoints(3, 60, "INVTYPE_HEAD") == 61)     -- (60-0.75)/1.8  * 1.8618
    assert(ns.ItemPoints(4, 66, "INVTYPE_CHEST") == 75)    -- (66-0.25)/1.6275 * 1.8618
    assert(ns.ItemPoints(2, 55, "INVTYPE_NECK") == 24)     -- (55-8)/2 * 0.5625 * 1.8618
    assert(ns.ItemPoints(5, 80, "INVTYPE_2HWEAPON") == 237) -- legendaria: 1.3 veces una épica
end

T["lo gris, lo blanco y lo que no puntúa casi no suman"] = function(ns)
    assert(ns.ItemPoints(1, 60, "INVTYPE_HEAD") == 0)
    assert(ns.ItemPoints(3, 60, "INVTYPE_BODY") == 0)
    assert(ns.ItemPoints(2, 5, "INVTYPE_HEAD") == 0, "nunca negativo")
end

T["suma del equipo y media de los huecos ocupados"] = function(ns, WOW)
    WOW.worn.player = { [1] = { 3, 60, "INVTYPE_HEAD" }, [5] = { 4, 66, "INVTYPE_CHEST" }, [4] = { 1, 1, "INVTYPE_BODY" } }
    local score, avg = ns.Scan("player")
    assert(score == 136 and avg == 63, score .. " " .. avg)
end

T["el cazador puntúa por el arma a distancia"] = function(ns, WOW)
    WOW.worn.player = { [16] = { 3, 60, "INVTYPE_2HWEAPON" }, [18] = { 3, 60, "INVTYPE_RANGED" } }
    assert(ns.Scan("player") == 141)
    WOW.class.player = "HUNTER"
    assert(ns.Scan("player") == 139) -- 122*0.3164 + 19*5.3224
    WOW.class.player = nil
end

T["si falta un dato no da un número a medias"] = function(ns, WOW)
    WOW.worn.player = { [1] = { 3, 60, "INVTYPE_HEAD" }, [2] = { loading = true } }
    assert(ns.Scan("player") == nil)
    WOW.worn.player[2] = { 3, 60, "INVTYPE_NECK", unknown = true }
    assert(ns.Scan("player") == nil)
    WOW.worn.player = {}
    assert(ns.Scan("player") == nil)
end

T["la nota equivale a llevar todo verde, azul o morado de tu nivel"] = function(ns, WOW)
    for _, class in ipairs({ "MAGE", "HUNTER" }) do
        WOW.class.player = class
        for _, level in ipairs({ 20, 45, 60 }) do
            for quality, key in pairs({ [2] = "NORMAL", [3] = "GOOD", [4] = "GREAT" }) do
                Wear(WOW, "player", quality, level)
                local score = ns.Scan("player")
                assert(ns.Rate(score, level, class) == key, class .. level .. key)
                assert(ns.Rate(score - 1, level, class) ~= key, "un punto menos ya no llega")
            end
        end
    end
    WOW.class.player = nil
    assert(ns.Rate(10, 60) == "LOW")
    assert(ns.Rate(700, -1) == nil, "sin nivel conocido no hay nota")
end

return T
