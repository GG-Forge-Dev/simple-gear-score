-- Textos en inglés, español y portugués. El idioma sale del cliente;
-- cualquier otro idioma usa el inglés.
local _, ns = ...

local locale = GetLocale()
-- 1 inglés, 2 español, 3 portugués.
ns.LANG = (locale == "esES" or locale == "esMX") and 2
    or (locale == "ptBR" or locale == "ptPT") and 3
    or 1

local TEXTS = {
    -- Inglés
    {
        DEVELOPED = "Developed by GG Forge",
        BUTTON_TIP = "The button next to the minimap that opens this window. Without it, use the chat command.",
        COPY = "Ctrl+C to copy, Escape to close",
        BUTTON = "Minimap button",
        CLICK = "Click: options",
        SHOW_CHARACTER = "My GearScore in the character window",
        SHOW_CHARACTER_TIP = "A line at your character's feet with your GearScore and the average item level of what you wear.",
        SHOW_PLAYERS = "Other players' GearScore",
        SHOW_PLAYERS_TIP = "Point at a player nearby for a moment to see it. Never in combat, and only close enough to inspect them.",
        WELCOME = "ready. Open your character window to see your GearScore; options with /sgs.",
        LINE = "GS %s (%s)  iLvl %s",
        LINE_PLAIN = "GS %s  iLvl %s",
        LOW = "low",
        NORMAL = "normal",
        GOOD = "good",
        GREAT = "excellent",
        HELP = "One number for how strong your gear is: it adds up the item level, quality and slot of each piece. iLvl is the average item level.",
        MARKS = "At level %d: normal from %d, good from %d and excellent from %d. That is like wearing only green, blue or purple gear of your level.",
        NOT_SKILL = "It does not measure how well you play, nor whether the stats suit your class.",
    },
    -- Español
    {
        DEVELOPED = "Desarrollado por GG Forge",
        BUTTON_TIP = "El botón junto al minimapa que abre esta ventana. Sin él, usa el comando del chat.",
        COPY = "Ctrl+C para copiar, Escape para cerrar",
        BUTTON = "Botón del minimapa",
        CLICK = "Clic: opciones",
        SHOW_CHARACTER = "Mi GearScore en la ventana de personaje",
        SHOW_CHARACTER_TIP = "Una línea a los pies de tu personaje con tu GearScore y el nivel de objeto medio de lo que llevas.",
        SHOW_PLAYERS = "El GearScore de otros jugadores",
        SHOW_PLAYERS_TIP = "Deja el ratón un momento sobre un jugador cercano para verlo. Nunca en combate, y solo si está a distancia de inspección.",
        WELCOME = "listo. Abre tu ventana de personaje para ver tu GearScore; opciones con /sgs.",
        LINE = "GS %s (%s)  iLvl %s",
        LINE_PLAIN = "GS %s  iLvl %s",
        LOW = "bajo",
        NORMAL = "normal",
        GOOD = "bueno",
        GREAT = "excelente",
        HELP = "Un número que dice lo fuerte que es tu equipo: suma el nivel de objeto, la calidad y el hueco de cada pieza. iLvl es el nivel de objeto medio.",
        MARKS = "A nivel %d: normal desde %d, bueno desde %d y excelente desde %d. Equivale a llevar todo el equipo verde, azul o morado de tu nivel.",
        NOT_SKILL = "No mide lo bien que juegas ni si las estadísticas le sirven a tu clase.",
    },
    -- Portugués
    {
        DEVELOPED = "Desenvolvido por GG Forge",
        BUTTON_TIP = "O botão ao lado do minimapa que abre esta janela. Sem ele, use o comando do chat.",
        COPY = "Ctrl+C para copiar, Escape para fechar",
        BUTTON = "Botão do minimapa",
        CLICK = "Clique: opções",
        SHOW_CHARACTER = "Meu GearScore na janela do personagem",
        SHOW_CHARACTER_TIP = "Uma linha aos pés do seu personagem com seu GearScore e o nível de item médio do que você usa.",
        SHOW_PLAYERS = "O GearScore de outros jogadores",
        SHOW_PLAYERS_TIP = "Deixe o mouse um momento sobre um jogador próximo para ver. Nunca em combate, e só se estiver à distância de inspeção.",
        WELCOME = "pronto. Abra a janela do personagem para ver seu GearScore; opções com /sgs.",
        LINE = "GS %s (%s)  iLvl %s",
        LINE_PLAIN = "GS %s  iLvl %s",
        LOW = "baixo",
        NORMAL = "normal",
        GOOD = "bom",
        GREAT = "excelente",
        HELP = "Um número que diz quão forte é seu equipamento: soma o nível de item, a qualidade e o espaço de cada peça. iLvl é o nível de item médio.",
        MARKS = "No nível %d: normal a partir de %d, bom a partir de %d e excelente a partir de %d. Equivale a usar só equipamento verde, azul ou roxo do seu nível.",
        NOT_SKILL = "Não mede quão bem você joga nem se os atributos servem para sua classe.",
    },
}

ns.L = TEXTS[ns.LANG]
