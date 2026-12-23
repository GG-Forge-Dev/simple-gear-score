-- La fórmula de GearScore, la misma que usan los demás addons (GearScoreLite
-- de Mirrikat45; pesos para Forever como en iLevelPeek Forever, MIT de Efymer),
-- para que todos vean el mismo número. No guarda ninguna lista de objetos.
local _, ns = ...

local SCALE = 1.8618
local HUNTER_MELEE, HUNTER_RANGED = 0.3164, 5.3224
local LEGENDARY = 1.3
local MAIN, OFF, RANGED = 16, 17, 18
local SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, MAIN, OFF, RANGED } -- sin camisa ni tabardo

local WEIGHT = {
    INVTYPE_HEAD = 1, INVTYPE_CHEST = 1, INVTYPE_ROBE = 1, INVTYPE_LEGS = 1,
    INVTYPE_SHOULDER = 0.75, INVTYPE_WAIST = 0.75, INVTYPE_FEET = 0.75, INVTYPE_HAND = 0.75,
    INVTYPE_NECK = 0.5625, INVTYPE_WRIST = 0.5625, INVTYPE_FINGER = 0.5625, INVTYPE_TRINKET = 0.5625, INVTYPE_CLOAK = 0.5625,
    INVTYPE_2HWEAPON = 2, INVTYPE_WEAPON = 1, INVTYPE_WEAPONMAINHAND = 1, INVTYPE_WEAPONOFFHAND = 1,
    INVTYPE_SHIELD = 1, INVTYPE_HOLDABLE = 1,
    INVTYPE_RANGED = 0.3164, INVTYPE_RANGEDRIGHT = 0.3164, INVTYPE_THROWN = 0.3164, INVTYPE_RELIC = 0.3164,
}
-- Por calidad (verde, azul, épica): puntos = (nivel de objeto - A) / B.
local CURVE = { [2] = { 8, 2 }, [3] = { 0.75, 1.8 }, [4] = { 0.25, 1.6275 } }

-- Un equipo completo, para saber cuánto suma ir todo de una calidad.
local FULL = {
    [1] = "INVTYPE_HEAD", [2] = "INVTYPE_NECK", [3] = "INVTYPE_SHOULDER", [5] = "INVTYPE_CHEST", [6] = "INVTYPE_WAIST",
    [7] = "INVTYPE_LEGS", [8] = "INVTYPE_FEET", [9] = "INVTYPE_WRIST", [10] = "INVTYPE_HAND", [11] = "INVTYPE_FINGER",
    [12] = "INVTYPE_FINGER", [13] = "INVTYPE_TRINKET", [14] = "INVTYPE_TRINKET", [15] = "INVTYPE_CLOAK",
    [MAIN] = "INVTYPE_2HWEAPON", [RANGED] = "INVTYPE_RANGED",
}

function ns.ItemPoints(quality, level, loc)
    local boost = 1
    if quality == 5 then quality, boost = 4, LEGENDARY end
    local curve, weight = CURVE[quality], WEIGHT[loc]
    if not curve or not weight then return 0 end
    return math.max(0, math.floor((level - curve[1]) / curve[2] * weight * SCALE * boost))
end

-- El cazador vive de su arma a distancia: cuenta más que las de cerca.
local function SlotPoints(slot, class, quality, level, loc)
    local points = ns.ItemPoints(quality, level, loc)
    if class ~= "HUNTER" then return points end
    return points * (slot == RANGED and HUNTER_RANGED or (slot == MAIN or slot == OFF) and HUNTER_MELEE or 1)
end

-- GS y nivel de objeto medio (solo huecos ocupados) de una unidad. nil si no
-- lleva nada o si el juego aún no tiene los datos de alguna pieza.
function ns.Scan(unit)
    local _, class = UnitClass(unit)
    if ns.Secret(class) then return end
    local score, levels, count = 0, 0, 0
    for _, slot in ipairs(SLOTS) do
        local link, id = GetInventoryItemLink(unit, slot), GetInventoryItemID(unit, slot)
        if ns.Secret(link) or ns.Secret(id) then return end
        if link then
            local _, _, quality, level, _, _, _, _, loc = C_Item.GetItemInfo(link)
            local real = C_Item.GetDetailedItemLevelInfo(link)
            if not quality or not real then return end
            score = score + SlotPoints(slot, class, quality, level, loc)
            levels, count = levels + real, count + 1
        elseif id then
            C_Item.RequestLoadItemDataByID(id)
            return
        end
    end
    if count == 0 then return end
    return math.floor(score), levels / count
end

-- Lo que suma ir todo de verde, de azul y de morado con piezas de tu nivel.
function ns.Marks(level, class)
    local marks = {}
    for quality = 2, 4 do
        local sum = 0
        for slot, loc in pairs(FULL) do sum = sum + SlotPoints(slot, class, quality, level, loc) end
        marks[quality] = math.floor(sum)
    end
    return marks[2], marks[3], marks[4]
end

-- LOW, NORMAL, GOOD o GREAT para ese nivel de personaje. nil si no se sabe.
function ns.Rate(score, level, class)
    if ns.Secret(level) or not level or level < 1 then return end
    local green, blue, purple = ns.Marks(level, class)
    return score >= purple and "GREAT" or score >= blue and "GOOD" or score >= green and "NORMAL" or "LOW"
end
