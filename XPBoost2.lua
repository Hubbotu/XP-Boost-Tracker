local addonName, addon = ...

-- Initialization SavedVariables
XPBoostDB = XPBoostDB or {
    lastPlayerMessage = "",
    currentStep = 1,
    isTransparent = false,
    minimapPos = 45
}

-- Safe Item Count function for modern WoW Lua API
local function SafeGetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, true) or 0
    elseif GetItemCount then
        return GetItemCount(itemID, true) or 0
    end
    return 0
end

-- Exclusive quests group (Fortify the Runestones)
local RUNESTONE_QUESTS = { 90574, 90573, 90576, 90575 }

---------------------------------------------------------
-- LOCALIZATION ENGINE
---------------------------------------------------------
local clientLocale = GetLocale()

local L = {
    -- Fallback / English
    ["TAG"] = "delver's call",
    ["KEY_ITEM"] = "Personal Key to the Arcantina",
    ["TRAVEL_ITEM"] = "Dundun's Abundant Travel Method",
    ["FORTIFY_QUEST"] = "Fortify the Runestones",
    ["STEP"] = "Step",
    ["NEXT_STEP"] = "Next step",
    ["PREV_STEP"] = "Prev step",
    ["PIN"] = "Pin",
    ["MAP"] = "Map",
    ["ACCEPT_QUEST"] = "Accept quest «|cffffd100%s|r»",
    ["QUEST_PREFIX"] = "Quest #",
    ["CHARACTER"] = "Character",
    ["LOCATION"] = "Location",
    ["UNKNOWN"] = "Unknown",
    ["CITY"] = "city",
    ["ACTIVE"] = "|cff4dd98fACTIVE|r",
    ["NO"] = "|cfff2616bNO|r",
    ["NO_CITY"] = "|cff8c96adNO\n(city)|r",
    ["HAS_ITEM"] = "|cffffcc4dHAS ITEM|r",
    ["CLOSED"] = "|cff8c96adClosed|r",
    ["QUESTS_SUMMARY"] = "Quests: %d (Available:%d | Ready:%d | Completed:%d)",
    ["READY_XP"] = "Ready XP: +%s",
    ["WAYPOINT_SET"] = "|cff00ff00[XP Boost]|r Waypoint set: /way #%d %.2f %.2f",
    ["WAYPOINT_SET_QUEST"] = "|cff00ff00[XP Boost]|r Waypoint set (%s): /way #%d %.2f %.2f",
    ["TOOLTIP_TITLE"] = "XP Boost Tracker",
    ["TOOLTIP_TOGGLE"] = "Left-Click to toggle window",
    ["TOOLTIP_DRAG"] = "Drag to move icon",
    ["UPGRADE"] = "Upgrade",
    ["EVENT_TITLE"] = "Seasonal bonus: +10% XP & reputation",
    ["EVENT_DATES"] = "Event: Nov 17 - Dec 8, 2026",
    ["EVENT_UPGRADE_HINT"] = "Complete «%s» (Yllana, Tanaris) for another +10% for 12 hours.",
    ["EVENT_CLICK"] = "Click to set waypoint to the quest giver",
    ["TW_BONUS"] = "Experience bonus: +%d%%",
    ["TW_UPGRADE_HINT"] = "This buff can be upgraded. Reaching the 4th stack replaces it with %s (+30%%).",
    ["TW_MAX"] = "Maximum level reached. It cannot be upgraded further.",
    ["TW_UNTIL"] = "Available until Jan 27, 2027",
    ["SW_BONUS"] = "Experience bonus: +10%",
    ["SW_UNLOCKED"] = "Unlocked: %d/4",
    ["SW_HINT"] = "Unlocked through achievements.",

    -- Steps texts
    ["STEP_1_TEXT"] = "Set Hearthstone to the inn.",
    ["STEP_4_TEXT"] = "Use Hearthstone to Silvermoon City.",
    ["STEP_5_TEXT"] = "Fly to Eversong Woods.",
    ["STEP_7_TEXT"] = "Flight to Zul'Aman:",
    ["STEP_8_TEXT"] = "Use toy %s\nand teleport to Harandar.",
    ["STEP_10_TEXT"] = "Harandar:",
    ["STEP_11_TEXT"] = "Use the portal to Voidstorm.",
    ["STEP_13_TEXT"] = "Use toy %s.",
    ["STEP_14_TEXT"] = "Enable War Mode and turn in all quests!"
}

if clientLocale == "ruRU" then
    L["TAG"] = "вызов в вылазку"
    L["KEY_ITEM"] = "Собственный ключ от Тайной таверны"
    L["TRAVEL_ITEM"] = "Изобильный способ перемещения Дандана"
    L["FORTIFY_QUEST"] = "Укрепление рунных камней"
    L["STEP"] = "Шаг"
    L["NEXT_STEP"] = "Шаг вперед"
    L["PREV_STEP"] = "Шаг назад"
    L["PIN"] = "Метка"
    L["MAP"] = "Карта"
    L["ACCEPT_QUEST"] = "Взять задание «|cffffd100%s|r»"
    L["QUEST_PREFIX"] = "Задание #"
    L["CHARACTER"] = "Персонаж"
    L["LOCATION"] = "Локация"
    L["UNKNOWN"] = "Неизвестно"
    L["CITY"] = "город"
    L["QUESTS_SUMMARY"] = "Задания: %d (Доступно:%d | Готово:%d | Завершено:%d)"
    L["READY_XP"] = "Готово XP: +%s"
    L["WAYPOINT_SET"] = "|cff00ff00[XP Boost]|r Точка маршрута установлена: /way #%d %.2f %.2f"
    L["WAYPOINT_SET_QUEST"] = "|cff00ff00[XP Boost]|r Точка маршрута установлена (%s): /way #%d %.2f %.2f"
    L["TOOLTIP_TITLE"] = "XP Boost Tracker"
    L["TOOLTIP_TOGGLE"] = "ЛКМ: открыть/закрыть окно"
    L["TOOLTIP_DRAG"] = "Зажмите для перемещения иконки"
    L["UPGRADE"] = "Улучшить"
    L["EVENT_TITLE"] = "Сезонный бонус: +10% опыта и репутации"
    L["EVENT_DATES"] = "Событие: 17 нояб. - 8 дек. 2026"
    L["EVENT_UPGRADE_HINT"] = "Выполните «%s» (Иллана, Танарис), чтобы получить ещё +10% на 12 часов."
    L["EVENT_CLICK"] = "Клик: поставить метку на выдающего задание"
    L["TW_BONUS"] = "Бонус к опыту: +%d%%"
    L["TW_UPGRADE_HINT"] = "Эту награду можно улучшить. На 4-м уровне она сменится на «%s» (+30%%)."
    L["TW_MAX"] = "Достигнут максимальный уровень. Дальнейшее улучшение невозможно."
    L["TW_UNTIL"] = "Доступно до 27 янв. 2027"
    L["SW_BONUS"] = "Бонус к опыту: +10%"
    L["SW_UNLOCKED"] = "Открыто: %d/4"
    L["SW_HINT"] = "Открывается за достижения."

    L["STEP_1_TEXT"] = "Зафиксируйте камень возвращения в таверне."
    L["STEP_4_TEXT"] = "Используйте камень возвращения в Луносвет."
    L["STEP_5_TEXT"] = "Летите в Леса Вечной Песни."
    L["STEP_7_TEXT"] = "Перелет в Зул'Аман:"
    L["STEP_8_TEXT"] = "Используйте игрушку %s\nи телепортируйтесь в Харандар."
    L["STEP_10_TEXT"] = "Харандар:"
    L["STEP_11_TEXT"] = "Используйте портал в Бурю Бездны."
    L["STEP_13_TEXT"] = "Используйте игрушку %s."
    L["STEP_14_TEXT"] = "Включите режим войны и сдайте все задания!"

elseif clientLocale == "deDE" then
    L["TAG"] = "ruf des tiefenforschers"
    L["KEY_ITEM"] = "Persönlicher Schlüssel zur Arkantine"
    L["TRAVEL_ITEM"] = "Dunduns Überflussreisemethode"
    L["FORTIFY_QUEST"] = "Stärkung der Runensteine"
    L["STEP"] = "Schritt"
    L["NEXT_STEP"] = "Nächster Schritt"
    L["PREV_STEP"] = "Vorheriger Schritt"
    L["PIN"] = "Pin"
    L["MAP"] = "Karte"
    L["ACCEPT_QUEST"] = "Quest annehmen «|cffffd100%s|r»"
    L["QUEST_PREFIX"] = "Quest #"
    L["CHARACTER"] = "Charakter"
    L["LOCATION"] = "Ort"
    L["UNKNOWN"] = "Unbekannt"
    L["CITY"] = "Stadt"
    L["QUESTS_SUMMARY"] = "Quests: %d (Verfügbar:%d | Bereit:%d | Abgeschlossen:%d)"
    L["READY_XP"] = "Bereit EP: +%s"

    L["STEP_1_TEXT"] = "Setzt Euren Ruhestein im Gasthaus."
    L["STEP_4_TEXT"] = "Nutzt den Ruhestein nach Silbermond."
    L["STEP_5_TEXT"] = "Fliegt zum Immersangwald."
    L["STEP_7_TEXT"] = "Flug nach Zul'Aman:"
    L["STEP_8_TEXT"] = "Benutzt das Spielzeug %s\nund teleportiert euch nach Harandar."
    L["STEP_10_TEXT"] = "Harandar:"
    L["STEP_11_TEXT"] = "Nutzt das Portal zum Leerensturm."
    L["STEP_13_TEXT"] = "Benutzt das Spielzeug %s."
    L["STEP_14_TEXT"] = "Aktiviert den Kriegsmodus und gebt alle Quests ab!"

elseif clientLocale == "esES" or clientLocale == "esMX" then
    L["TAG"] = "llamada de explorador de profundidades"
    L["KEY_ITEM"] = "Llave personal de la Arcantina"
    L["TRAVEL_ITEM"] = "Método de viaje abundante de Dundun"
    L["FORTIFY_QUEST"] = "Fortalecer las piedras rúnicas"
    L["STEP"] = "Paso"
    L["NEXT_STEP"] = "Siguiente paso"
    L["PREV_STEP"] = "Paso anterior"
    L["PIN"] = "Pin"
    L["MAP"] = "Mapa"
    L["ACCEPT_QUEST"] = "Aceptar misión «|cffffd100%s|r»"
    L["QUEST_PREFIX"] = "Misión #"
    L["CHARACTER"] = "Personaje"
    L["LOCATION"] = "Ubicación"
    L["UNKNOWN"] = "Desconocido"
    L["CITY"] = "ciudad"
    L["QUESTS_SUMMARY"] = "Misiones: %d (Disponibles:%d | Listas:%d | Completadas:%d)"
    L["READY_XP"] = "PE listos: +%s"

    L["STEP_1_TEXT"] = "Establece la piedra de hogar en la posada."
    L["STEP_4_TEXT"] = "Usa la piedra de hogar a la Ciudad de Ciudad de Lucomansia."
    L["STEP_5_TEXT"] = "Vuela a Bosque Canto Eterno."
    L["STEP_7_TEXT"] = "Vuelo a Zul'Aman:"
    L["STEP_8_TEXT"] = "Usa el juguete %s\ny teletranspórtate a Harandar."
    L["STEP_10_TEXT"] = "Harandar:"
    L["STEP_11_TEXT"] = "Usa el portal a Tormenta del Vacío."
    L["STEP_13_TEXT"] = "Usa el juguete %s."
    L["STEP_14_TEXT"] = "¡Activa el modo de guerra y entrega todas las misiones!"

elseif clientLocale == "frFR" then
    L["TAG"] = "appel du gouffre"
    L["KEY_ITEM"] = "Clé personnelle de l’Arcantina"
    L["TRAVEL_ITEM"] = "Mode de déplacement abondant de Dundun"
    L["FORTIFY_QUEST"] = "Fortifier les pierres runiques"
    L["STEP"] = "Étape"
    L["NEXT_STEP"] = "Étape suivante"
    L["PREV_STEP"] = "Étape précédente"
    L["PIN"] = "Puce"
    L["MAP"] = "Carte"
    L["ACCEPT_QUEST"] = "Accepter la quête «|cffffd100%s|r»"
    L["QUEST_PREFIX"] = "Quête #"
    L["CHARACTER"] = "Personnage"
    L["LOCATION"] = "Emplacement"
    L["UNKNOWN"] = "Inconnu"
    L["CITY"] = "ville"
    L["QUESTS_SUMMARY"] = "Quêtes : %d (Disponibles : %d | Prêtes : %d | Terminées : %d)"
    L["READY_XP"] = "XP prêt : +%s"

    L["STEP_1_TEXT"] = "Fixez votre pierre d'foyer à l'auberge."
    L["STEP_4_TEXT"] = "Utilisez votre pierre d'foyer pour Lune-d'Argent."
    L["STEP_5_TEXT"] = "Volez vers Bois des Chants éternels."
    L["STEP_7_TEXT"] = "Vol vers Zul'Aman :"
    L["STEP_8_TEXT"] = "Utilisez le jouet %s\net téléportez-vous à Harandar."
    L["STEP_10_TEXT"] = "Harandar :"
    L["STEP_11_TEXT"] = "Utilisez le portail vers Tempête du Vide."
    L["STEP_13_TEXT"] = "Utilisez le jouet %s."
    L["STEP_14_TEXT"] = "Activez le mode Guerre et rendez toutes les quêtes !"

elseif clientLocale == "itIT" then
    L["TAG"] = "chiamata alla scorribanda"
    L["KEY_ITEM"] = "Chiave Personale dell'Arcantina"
    L["TRAVEL_ITEM"] = "Metodo di Viaggio Abbondante di Dundun"
    L["FORTIFY_QUEST"] = "Rafforza le Pietre Runiche"
    L["STEP"] = "Passo"
    L["NEXT_STEP"] = "Passo successivo"
    L["PREV_STEP"] = "Passo precedente"
    L["PIN"] = "Pin"
    L["MAP"] = "Mappa"
    L["ACCEPT_QUEST"] = "Accetta la missione «|cffffd100%s|r»"
    L["QUEST_PREFIX"] = "Missione #"
    L["CHARACTER"] = "Personaggio"
    L["LOCATION"] = "Posizione"
    L["UNKNOWN"] = "Sconosciuto"
    L["CITY"] = "città"
    L["QUESTS_SUMMARY"] = "Missioni: %d (Disponibili:%d | Pronte:%d | Completate:%d)"
    L["READY_XP"] = "XP pronti: +%s"

    L["STEP_1_TEXT"] = "Imposta la Pietra del Ritorno alla locanda."
    L["STEP_4_TEXT"] = "Usa la Pietra del Ritorno per Lunargenta."
    L["STEP_5_TEXT"] = "Vola a Bossocanto Eterno."
    L["STEP_7_TEXT"] = "Volo per Zul'Aman:"
    L["STEP_8_TEXT"] = "Usa il giocattolo %s\ne teletrasportati a Harandar."
    L["STEP_10_TEXT"] = "Harandar:"
    L["STEP_11_TEXT"] = "Usa il portale per Tempesta del Vuoto."
    L["STEP_13_TEXT"] = "Usa il giocattolo %s."
    L["STEP_14_TEXT"] = "Attiva la Modalità di Guerra e consegna tutte le missioni!"

elseif clientLocale == "ptBR" or clientLocale == "ptPT" then
    L["TAG"] = "chamado do imersor"
    L["KEY_ITEM"] = "Chave da Arcantina pessoal"
    L["TRAVEL_ITEM"] = "Método de Viagem para a Abundância de Dundun"
    L["FORTIFY_QUEST"] = "Fortalecer as Pedras Rúnicas"
    L["STEP"] = "Etapa"
    L["NEXT_STEP"] = "Próxima etapa"
    L["PREV_STEP"] = "Etapa anterior"
    L["PIN"] = "Pino"
    L["MAP"] = "Mapa"
    L["ACCEPT_QUEST"] = "Aceitar missão «|cffffd100%s|r»"
    L["QUEST_PREFIX"] = "Missão #"
    L["CHARACTER"] = "Personagem"
    L["LOCATION"] = "Localização"
    L["UNKNOWN"] = "Desconhecido"
    L["CITY"] = "cidade"
    L["QUESTS_SUMMARY"] = "Missões: %d (Disponíveis:%d | Prontas:%d | Concluídas:%d)"
    L["READY_XP"] = "XP pronto: +%s"

    L["STEP_1_TEXT"] = "Defina a Pedra de Regresso na estalagem."
    L["STEP_4_TEXT"] = "Use a Pedra de Regresso para a Cidade de Luaprata."
    L["STEP_5_TEXT"] = "Voe para Canto Eterno."
    L["STEP_7_TEXT"] = "Voo para Zul'Aman:"
    L["STEP_8_TEXT"] = "Use o brinquedo %s\ne teleporte-se para Harandar."
    L["STEP_10_TEXT"] = "Harandar:"
    L["STEP_11_TEXT"] = "Use o portal para Tempestade do Caos."
    L["STEP_13_TEXT"] = "Use o brinquedo %s."
    L["STEP_14_TEXT"] = "Ative o Modo de Guerra e entregue todas as missões!"
end

---------------------------------------------------------
-- DATA ENGINE & CONSTANTS
---------------------------------------------------------
local function RealmDate()
    local d = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and C_DateAndTime.GetCurrentCalendarTime()
    if d and d.year then return d.year, d.month, d.monthDay, d.weekday end
    local t = date("*t")
    return t.year, t.month, t.day, t.wday
end

local function RealmDateNumber()
    local y, m, d = RealmDate()
    return y * 10000 + m * 100 + d
end

-- Darkmoon Faire: { month, firstDay, lastDay }
local DMF_SCHEDULE = {
    [2027] = {
        { 1, 3, 9 }, { 2, 7, 13 }, { 3, 7, 13 }, { 4, 4, 10 }, { 5, 2, 8 }, { 6, 6, 12 },
        { 7, 4, 10 }, { 8, 1, 7 }, { 9, 5, 11 }, { 10, 3, 9 }, { 11, 7, 13 }, { 12, 5, 11 },
    },
}

local StepEngine = {
    Tag = L["TAG"],
    XPTable = {
        [80] = 403725, [81] = 423390, [82] = 443395, [83] = 463740, [84] = 484430,
        [85] = 505455, [86] = 526825, [87] = 548535, [88] = 570590, [89] = 592980,
    },
    Spells = {
        Winds = 1214848, Surge = 1221184, DMF = 46668, WmA = 269083, WmB = 282559,
        Timeways = 1269517, Mastery = 1269518, Storied = 1327239,
    },
    StoriedAchievements = { 64422, 64419, 64420, 64421 },
    Mentors = { 42332, 42331, 42330, 42329, 42328 },
    MentorBonusMap = { [42332] = 25, [42331] = 20, [42330] = 15, [42329] = 10, [42328] = 5 },

    ZoneQuests = {
        [93372] = "Eversong Woods / Silvermoon City",
        [93384] = "Eversong Woods / Silvermoon City",
        [93385] = "Eversong Woods / Silvermoon City",
        [93386] = "Eversong Woods / Silvermoon City",
        [89507] = "Eversong Woods / Silvermoon City",
        [93416] = "Harandar", [93421] = "Harandar", [92720] = "Harandar",
        [93409] = "Zul'Aman", [93410] = "Zul'Aman",
        [93428] = "Voidstorm", [93427] = "Voidstorm",
    }
}

function StepEngine:HasAura(spellID)
    if C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
        local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
        return ok and aura ~= nil
    end
    return false
end

-- Returns found, stacks (stacks is 0 for non-stacking auras)
function StepEngine:GetAuraStacks(spellID)
    if C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
        local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
        if ok and aura then
            local okS, n = pcall(function() return math.max(0, aura.applications or 0) end)
            return true, okS and n or 0
        end
    end
    return false, 0
end

function StepEngine:GetStoriedCount()
    local n = 0
    for _, achID in ipairs(self.StoriedAchievements) do
        local _, _, _, completed = GetAchievementInfo(achID)
        if completed then n = n + 1 end
    end
    return n
end

function StepEngine:GetMentorPercent()
    for _, achID in ipairs(self.Mentors) do
        local _, _, _, completed = GetAchievementInfo(achID)
        if completed then return self.MentorBonusMap[achID] end
    end
    return 0
end

function StepEngine:IsDarkmoonActive()
    local y, m, d, wday = RealmDate()
    local sched = DMF_SCHEDULE[y]
    if sched then
        local e = sched[m]
        return e ~= nil and d >= e[2] and d <= e[3]
    end
    -- fallback for other years: first Sunday of the month through the following Saturday
    local wdayOf1st = ((wday - 1 - (d - 1)) % 7) + 1
    local firstSun = ((8 - wdayOf1st) % 7) + 1
    return d >= firstSun and d <= (firstSun + 6)
end

function StepEngine:IsQuestReady(qID)
    return C_QuestLog.IsComplete(qID) or (C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(qID)) or false
end

function StepEngine:ScanQuests()
    local total, avail, ready, done = 0, 0, 0, 0
    local handledRunestones = false

    local checkQuest = function(qID)
        total = total + 1
        if C_QuestLog.IsQuestFlaggedCompleted(qID) then
            done = done + 1
        elseif C_QuestLog.IsOnQuest(qID) and self:IsQuestReady(qID) then
            ready = ready + 1
        else
            avail = avail + 1
        end
    end

    for qID in pairs(self.ZoneQuests) do
        checkQuest(qID)
    end

    total = total + 1
    for _, rID in ipairs(RUNESTONE_QUESTS) do
        if C_QuestLog.IsQuestFlaggedCompleted(rID) then
            done = done + 1; handledRunestones = true; break
        elseif C_QuestLog.IsOnQuest(rID) and self:IsQuestReady(rID) then
            ready = ready + 1; handledRunestones = true; break
        end
    end
    if not handledRunestones then avail = avail + 1 end

    return avail, ready, done, total
end

function StepEngine:CalculatePendingXP()
    local pendingXP = 0
    local count = C_QuestLog.GetNumQuestLogEntries()

    for i = 1, count do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden then
            local isTagged = info.title and info.title:lower():find(self.Tag, 1, true) ~= nil
            local isTracked = self.ZoneQuests[info.questID] ~= nil
            
            if not isTracked then
                for _, rID in ipairs(RUNESTONE_QUESTS) do
                    if info.questID == rID then isTracked = true; break end
                end
            end

            if (isTagged or isTracked) and self:IsQuestReady(info.questID) then
                local ok, xp = pcall(GetQuestLogRewardXP, info.questID)
                if ok and xp then
                    pendingXP = pendingXP + xp
                end
            end
        end
    end
    return pendingXP
end

---------------------------------------------------------
-- ROUTE STEPS CONFIGURATION
---------------------------------------------------------
local ROUTE_STEPS = {
    {
        title = L["STEP"] .. " 1",
        text = L["STEP_1_TEXT"],
        icon = "Interface\\Icons\\inv_misc_rune_01",
        waypoint = { mapID = 2393, x = 0.564, y = 0.706 }
    },
    {
        title = L["STEP"] .. " 2",
        quests = {
            { id = 93384, mapID = 2393, x = 0.4037, y = 0.5326 },
            { id = 93385, mapID = 2393, x = 0.3936, y = 0.3179 }
        }
    },
    {
        title = L["STEP"] .. " 3",
        quests = {
            { id = 93386, mapID = 2424, x = 0.4786, y = 0.4168 }
        }
    },
    {
        title = L["STEP"] .. " 4",
        text = L["STEP_4_TEXT"],
        icon = "Interface\\Icons\\inv_misc_rune_01"
    },
    {
        title = L["STEP"] .. " 5",
        text = L["STEP_5_TEXT"],
        quests = {
            { customName = L["FORTIFY_QUEST"], mapID = 2395, x = 0.4240, y = 0.4660, ids = RUNESTONE_QUESTS }
        }
    },
    {
        title = L["STEP"] .. " 6",
        quests = {
            { id = 93372, mapID = 2395, x = 0.4550, y = 0.8619 }
        }
    },
    {
        title = L["STEP"] .. " 7",
        text = L["STEP_7_TEXT"],
        quests = {
            { id = 93409, mapID = 2395, x = 0.6379, y = 0.8012 },
            { id = 93410, mapID = 2437, x = 0.2540, y = 0.8445 }
        }
    },
    {
        title = L["STEP"] .. " 8",
        text = string.format(L["STEP_8_TEXT"], L["KEY_ITEM"]),
        icon = 7322718,
        waypoint = { mapID = 2393, x = 0.3693, y = 0.6802 }
    },
    {
        title = L["STEP"] .. " 9",
        quests = {
            { id = 92720, mapID = 2413, x = 0.5420, y = 0.5300 }
        }
    },
    {
        title = L["STEP"] .. " 10",
        text = L["STEP_10_TEXT"],
        quests = {
            { id = 93416, mapID = 2413, x = 0.3671, y = 0.4953 },
            { id = 93421, mapID = 2413, x = 0.7096, y = 0.6556 }
        }
    },
    {
        title = L["STEP"] .. " 11",
        text = L["STEP_11_TEXT"],
        waypoint = { mapID = 2576, x = 0.6176, y = 0.7340 }
    },
    {
        title = L["STEP"] .. " 12",
        quests = {
            { id = 93428, mapID = 2405, x = 0.3735, y = 0.4792 },
            { id = 93427, mapID = 2405, x = 0.5480, y = 0.4717 }
        }
    },
    {
        title = L["STEP"] .. " 13",
        text = string.format(L["STEP_13_TEXT"], L["TRAVEL_ITEM"]),
        icon = "Interface\\Icons\\achievement_dungeon_ulduar80_25man",
        quests = { { id = 89507 } }
    },
    {
        title = L["STEP"] .. " 14",
        text = L["STEP_14_TEXT"]
    }
}

---------------------------------------------------------
-- DESIGN SYSTEM
---------------------------------------------------------
local FONT   = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"   -- locale-aware (Cyrillic etc.)
local WHITE  = "Interface\\Buttons\\WHITE8x8"
local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local VERSION = "v1.10.0"

local COL = {
    bg      = { 0.055, 0.062, 0.085 },
    panel   = { 0.094, 0.106, 0.142 },
    raised  = { 0.135, 0.150, 0.200 },
    border  = { 0.185, 0.205, 0.265 },
    text    = { 0.92, 0.94, 0.98 },
    muted   = { 0.55, 0.59, 0.68 },
    accent  = { 0.38, 0.56, 1.00 },
    accent2 = { 0.66, 0.42, 1.00 },
    good    = { 0.30, 0.85, 0.56 },
    warn    = { 1.00, 0.80, 0.30 },
    bad     = { 0.95, 0.38, 0.42 },
}

local function Hex(c)
    return string.format("|cff%02x%02x%02x",
        math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end

local BASE_W, BASE_H = 390, 380
local DEFAULT_H, MIN_W, MIN_H = 430, 340, 400
local NUM_BUFFS = 8

-- Seasonal event: +10% XP/rep, upgradeable via a quest in Tanaris (+10% for 12h)
local EVENT = {
    startDate = 20261117, endDate = 20261208,   -- inclusive, YYYYMMDD (realm time)
    baseSpell = 455020, icon = 136235,
    upgradeSpell = 455050,
    questID = 84616,
    waypoint = { mapID = 71, x = 0.6280, y = 0.5060 },
}

local function IsEventWindow()
    local n = RealmDateNumber()
    return n >= EVENT.startDate and n <= EVENT.endDate
end

-- Knowledge of Timeways (+5/10/15%) -> Mastery of Timeways (+30%), available until endDate
local TIMEWAYS = {
    endDate = 20270127,
    icon = 648749, masteryIcon = 1002574,
    levels = { [0] = 5, [1] = 5, [2] = 10, [3] = 15 },   -- by aura stacks
}
local STORIED_ICON = 134800

local function SpellName(id, fallback)
    local n = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
    return (n and n ~= "") and n or fallback
end

local UI = { Fonts = {}, Surfaces = {}, Rows = {}, Segments = {}, Buffs = {}, WayButtons = {}, MapButtons = {} }

---------------------------------------------------------
-- UI HELPERS
---------------------------------------------------------
function UI:Font(fs, size, flags, color)
    fs:SetFont(FONT, size, flags or "")
    if not flags or flags == "" then
        fs:SetShadowOffset(1, -1)
        fs:SetShadowColor(0, 0, 0, 0.65)
    end
    if color then fs:SetTextColor(color[1], color[2], color[3]) end
    self.Fonts[#self.Fonts + 1] = { fs = fs, size = size, flags = flags or "" }
    return fs
end

function UI:Text(parent, size, color, flags)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    return self:Font(fs, size, flags, color)
end

-- Flat rectangle with 1px border. Registered so the transparency toggle can restyle it.
function UI:Surface(parent, fill, edge, name)
    local f = CreateFrame("Frame", name, parent, "BackdropTemplate")
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f.fill, f.edge = fill, edge
    self.Surfaces[#self.Surfaces + 1] = f
    return f
end

local function PaintButton(b)
    local fill, edge, txt, fa, ea = COL.raised, COL.border, COL.text, 1, 1
    if b.style == "primary" then
        fill = b.hover and { 0.47, 0.64, 1.0 } or { 0.33, 0.50, 0.97 }
        edge, txt = fill, { 1, 1, 1 }
    elseif b.style == "ghost" then
        fa = b.hover and 1 or 0
        ea = b.hover and 1 or 0
        txt = b.hover and COL.text or COL.muted
    else
        fill = b.hover and { 0.19, 0.21, 0.28 } or COL.raised
        edge = b.hover and COL.accent or COL.border
    end
    if b.hover and b.hoverText then txt = b.hoverText end
    b:SetBackdropColor(fill[1], fill[2], fill[3], fa)
    b:SetBackdropBorderColor(edge[1], edge[2], edge[3], ea)
    b.label:SetTextColor(txt[1], txt[2], txt[3])
    b:SetAlpha(b:IsEnabled() and 1 or 0.4)
end

function UI:NewButton(parent, text, style, size)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    b.style = style or "default"
    b.label = self:Text(b, size or 10, COL.text)
    b.label:SetPoint("CENTER", 0, 0)
    b.label:SetText(text or "")
    b.Paint = PaintButton

    function b:Fit(minW)
        self:SetWidth(math.max(minW or 0, math.floor(self.label:GetStringWidth()) + 18))
    end

    b:SetScript("OnEnter", function(s) s.hover = true; s:Paint() end)
    b:SetScript("OnLeave", function(s) s.hover = false; s.label:SetPoint("CENTER", 0, 0); s:Paint() end)
    b:SetScript("OnMouseDown", function(s) s.label:SetPoint("CENTER", 0, -1) end)
    b:SetScript("OnMouseUp", function(s) s.label:SetPoint("CENTER", 0, 0) end)
    b:SetScript("OnEnable", function(s) s:Paint() end)
    b:SetScript("OnDisable", function(s) s:Paint() end)
    b:Paint()
    return b
end

local function QuestState(q)
    local ids = q.ids or { q.id }
    local state = "open"
    for _, id in ipairs(ids) do
        if id then
            if C_QuestLog.IsQuestFlaggedCompleted(id) then
                return "done"
            elseif C_QuestLog.IsOnQuest(id) then
                if StepEngine:IsQuestReady(id) then
                    state = "ready"
                elseif state ~= "ready" then
                    state = "active"
                end
            end
        end
    end
    return state
end

local STATE_COLOR = { done = COL.good, ready = COL.warn, active = COL.accent, open = COL.muted }

---------------------------------------------------------
-- MAIN WINDOW
---------------------------------------------------------
function UI:Construct()
    local frame = self:Surface(UIParent, COL.bg, COL.border, "XPBoostMainFrame")
    frame.isMain = true
    frame:SetSize(math.max(MIN_W, XPBoostDB.width or BASE_W), math.max(MIN_H, XPBoostDB.height or DEFAULT_H))
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:SetResizable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")

    local pos = XPBoostDB.pos
    if pos then
        frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        frame:SetPoint("CENTER")
    end

    if frame.SetResizeBounds then
        frame:SetResizeBounds(MIN_W, MIN_H, 680, 760)
    else
        frame:SetMinResize(MIN_W, MIN_H)
        frame:SetMaxResize(680, 760)
    end
    frame:Hide()

    local function SavePlacement()
        local p, _, rp, x, y = frame:GetPoint()
        if p then XPBoostDB.pos = { p, rp, x, y } end
        XPBoostDB.width, XPBoostDB.height = frame:GetSize()
    end
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function() frame:StopMovingOrSizing(); SavePlacement() end)

    -- fade-in
    local ag = frame:CreateAnimationGroup()
    local fade = ag:CreateAnimation("Alpha")
    fade:SetFromAlpha(0); fade:SetToAlpha(1); fade:SetDuration(0.18); fade:SetSmoothing("OUT")
    ag:SetToFinalAlpha(true)
    frame:SetScript("OnShow", function() ag:Play() end)

    -- accent strip
    local strip = frame:CreateTexture(nil, "ARTWORK")
    strip:SetHeight(2)
    strip:SetPoint("TOPLEFT", 1, -1)
    strip:SetPoint("TOPRIGHT", -1, -1)
    strip:SetColorTexture(1, 1, 1, 1)
    pcall(strip.SetGradient, strip, "HORIZONTAL",
        CreateColor(COL.accent[1], COL.accent[2], COL.accent[3], 1),
        CreateColor(COL.accent2[1], COL.accent2[2], COL.accent2[3], 1))

    ---------------- header ----------------
    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", 1, -3)
    header:SetPoint("TOPRIGHT", -1, -3)

    local dot = header:CreateTexture(nil, "ARTWORK")
    dot:SetSize(8, 8)
    dot:SetPoint("LEFT", header, "LEFT", 12, 0)
    dot:SetTexture(WHITE); dot:SetMask(CIRCLE)
    dot:SetVertexColor(COL.accent[1], COL.accent[2], COL.accent[3])

    local title = self:Text(header, 13, COL.text)
    title:SetPoint("LEFT", dot, "RIGHT", 7, 0)
    title:SetText("XP " .. Hex(COL.accent) .. "Boost|r")

    local ver = self:Text(header, 9, COL.muted)
    ver:SetPoint("LEFT", title, "RIGHT", 6, -1)
    ver:SetText(VERSION)

    local closeBtn = self:NewButton(header, "×", "ghost", 16)
    closeBtn:SetSize(22, 22)
    closeBtn:SetPoint("RIGHT", header, "RIGHT", -8, 0)
    closeBtn.hoverText = COL.bad
    closeBtn:SetScript("OnClick", function() frame:Hide() end)

    local opacBtn = self:NewButton(header, "", "ghost")
    opacBtn:SetSize(22, 22)
    opacBtn:SetPoint("RIGHT", closeBtn, "LEFT", -2, 0)
    local glyph = CreateFrame("Frame", nil, opacBtn, "BackdropTemplate")
    glyph:SetSize(10, 10)
    glyph:SetPoint("CENTER")
    glyph:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    glyph:SetBackdropBorderColor(COL.muted[1], COL.muted[2], COL.muted[3], 1)
    glyph:EnableMouse(false)
    opacBtn:SetScript("OnClick", function()
        XPBoostDB.isTransparent = not XPBoostDB.isTransparent
        UI:ApplyTheme()
    end)
    self.OpacGlyph = glyph

    -- player faction (coloured dot + localized name)
    local facText = self:Text(header, 10, COL.muted)
    facText:SetPoint("RIGHT", opacBtn, "LEFT", -10, 0)
    local facDot = header:CreateTexture(nil, "ARTWORK")
    facDot:SetSize(8, 8)
    facDot:SetPoint("RIGHT", facText, "LEFT", -5, 0)
    facDot:SetTexture(WHITE); facDot:SetMask(CIRCLE)
    self.FactionText, self.FactionDot = facText, facDot

    ---------------- hero (level + XP bar) ----------------
    local hero = CreateFrame("Frame", nil, frame)
    hero:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 12, -6)
    hero:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -12, -6)

    local curLvl = self:Text(hero, 30, COL.text, "OUTLINE")
    curLvl:SetPoint("TOPLEFT", hero, "TOPLEFT", 0, 0)

    local nextLvl = self:Text(hero, 13, COL.muted)
    nextLvl:SetPoint("BOTTOMLEFT", curLvl, "BOTTOMRIGHT", 8, 4)

    local xpText = self:Text(hero, 12, COL.accent)
    xpText:SetPoint("BOTTOMRIGHT", hero, "TOPRIGHT", 0, -30)
    xpText:SetJustifyH("RIGHT")

    local bar = CreateFrame("Frame", nil, hero)
    bar:SetPoint("TOPLEFT", hero, "TOPLEFT", 0, -38)
    bar:SetPoint("TOPRIGHT", hero, "TOPRIGHT", 0, -38)
    bar:SetHeight(8)
    bar:EnableMouse(true)
    local barBG = bar:CreateTexture(nil, "BACKGROUND")
    barBG:SetAllPoints()
    barBG:SetColorTexture(0.13, 0.145, 0.19, 1)

    local pendBar = CreateFrame("StatusBar", nil, bar)
    pendBar:SetAllPoints()
    pendBar:SetStatusBarTexture(WHITE)
    pendBar:SetStatusBarColor(COL.good[1], COL.good[2], COL.good[3], 0.65)
    pendBar:SetMinMaxValues(0, 1); pendBar:SetValue(0)

    local xpBar = CreateFrame("StatusBar", nil, bar)
    xpBar:SetAllPoints()
    xpBar:SetStatusBarTexture(WHITE)
    xpBar:SetStatusBarColor(COL.accent[1], COL.accent[2], COL.accent[3], 1)
    xpBar:SetMinMaxValues(0, 1); xpBar:SetValue(0)

    bar:SetScript("OnEnter", function(s)
        local cur, mx = UnitXP("player") or 0, UnitXPMax("player") or 0
        if mx <= 0 then return end
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:AddLine(BreakUpLargeNumbers(cur) .. " / " .. BreakUpLargeNumbers(mx), 1, 1, 1)
        GameTooltip:AddLine(string.format("%.1f%%", cur / mx * 100), COL.muted[1], COL.muted[2], COL.muted[3])
        GameTooltip:Show()
    end)
    bar:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local qCount = self:Text(hero, 10, COL.muted)
    qCount:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -6)

    ---------------- buffs ----------------
    local mid = CreateFrame("Frame", nil, frame)
    mid:SetHeight(70)
    mid:SetPoint("TOPLEFT", hero, "BOTTOMLEFT", 0, -8)
    mid:SetPoint("TOPRIGHT", hero, "BOTTOMRIGHT", 0, -8)

    for i = 1, NUM_BUFFS do
        local chip = self:Surface(mid, COL.panel, COL.border)
        local accentBar = chip:CreateTexture(nil, "ARTWORK")
        accentBar:SetHeight(2)
        accentBar:SetPoint("TOPLEFT", 1, -1)
        accentBar:SetPoint("TOPRIGHT", -1, -1)

        local ico = chip:CreateTexture(nil, "ARTWORK")
        ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        ico:SetPoint("TOP", chip, "TOP", 0, -9)

        local pct = self:Text(chip, 11, COL.text, "OUTLINE")
        pct:SetPoint("TOP", ico, "BOTTOM", 0, -4)

        local st = self:Text(chip, 9, COL.muted)
        st:SetPoint("TOP", pct, "BOTTOM", 0, -2)
        st:SetJustifyH("CENTER")

        chip.accentBar, chip.icon, chip.pct, chip.status = accentBar, ico, pct, st
        self.Buffs[i] = chip
    end

    -- tooltips for the event chips (6: seasonal, 7: Timeways, 8: Storied Wisdom)
    local good, warn, muted = COL.good, COL.warn, COL.muted
    for _, idx in ipairs({ 6, 7, 8 }) do
        local chip = self.Buffs[idx]
        chip:EnableMouse(true)
        chip:SetScript("OnEnter", function(s)
            if not s.tip then return end
            GameTooltip:SetOwner(s, "ANCHOR_TOP")
            s.tip(GameTooltip)
            GameTooltip:Show()
        end)
        chip:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end

    -- 6: seasonal event, click pins the quest giver
    self.Buffs[6].tip = function(tt)
        local qn = C_QuestLog.GetTitleForQuestID(EVENT.questID)
        if not qn or qn == "" then qn = L["QUEST_PREFIX"] .. EVENT.questID end
        tt:AddLine(L["EVENT_TITLE"], 1, 1, 1)
        tt:AddLine(L["EVENT_DATES"], muted[1], muted[2], muted[3])
        tt:AddLine(string.format(L["EVENT_UPGRADE_HINT"], qn), warn[1], warn[2], warn[3], true)
        tt:AddLine(L["EVENT_CLICK"], COL.accent[1], COL.accent[2], COL.accent[3], true)
    end
    self.Buffs[6]:SetScript("OnMouseUp", function()
        local wp = EVENT.waypoint
        if C_Map and C_Map.SetUserWaypoint then
            C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(wp.mapID, wp.x, wp.y))
            print(string.format(L["WAYPOINT_SET"], wp.mapID, wp.x * 100, wp.y * 100))
        end
    end)

    -- 7: Knowledge / Mastery of Timeways
    self.Buffs[7].tip = function(tt)
        local info = self.Buffs[7].info or {}
        local masteryName = SpellName(StepEngine.Spells.Mastery, "Mastery of Timeways")
        if info.mode == "mastery" then
            tt:AddLine(masteryName, 1, 1, 1)
            tt:AddLine(string.format(L["TW_BONUS"], 30), good[1], good[2], good[3])
            tt:AddLine(L["TW_MAX"], muted[1], muted[2], muted[3], true)
        else
            tt:AddLine(SpellName(StepEngine.Spells.Timeways, "Knowledge of Timeways"), 1, 1, 1)
            local c = (info.mode == "tw") and good or muted
            tt:AddLine(string.format(L["TW_BONUS"], info.pct or 5), c[1], c[2], c[3])
            tt:AddLine(string.format(L["TW_UPGRADE_HINT"], masteryName), warn[1], warn[2], warn[3], true)
        end
        tt:AddLine(L["TW_UNTIL"], muted[1], muted[2], muted[3])
    end

    -- 8: Surge of Storied Wisdom
    self.Buffs[8].tip = function(tt)
        local info = self.Buffs[8].info or {}
        tt:AddLine(SpellName(StepEngine.Spells.Storied, "Surge of Storied Wisdom"), 1, 1, 1)
        tt:AddLine(L["SW_BONUS"], good[1], good[2], good[3])
        tt:AddLine(string.format(L["SW_UNLOCKED"], info.count or 0), COL.accent[1], COL.accent[2], COL.accent[3])
        tt:AddLine(L["SW_HINT"], muted[1], muted[2], muted[3], true)
    end

    ---------------- step card ----------------
    local card = self:Surface(frame, COL.panel, COL.border)
    card:SetPoint("TOPLEFT", mid, "BOTTOMLEFT", 0, -8)

    local stepTitle = self:Text(card, 12, COL.accent)
    stepTitle:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -9)

    local stepCount = self:Text(card, 10, COL.muted)
    stepCount:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -10)
    stepCount:SetJustifyH("RIGHT")

    local segHolder = CreateFrame("Frame", nil, card)
    segHolder:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -29)
    segHolder:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -29)
    segHolder:SetHeight(10)

    for i = 1, #ROUTE_STEPS do
        local seg = CreateFrame("Button", nil, segHolder)
        seg:SetHeight(10)
        local t = seg:CreateTexture(nil, "ARTWORK")
        t:SetPoint("LEFT"); t:SetPoint("RIGHT"); t:SetHeight(4)
        seg.tex = t
        seg:SetScript("OnClick", function()
            XPBoostDB.currentStep = i
            UI:Update()
        end)
        seg:SetScript("OnEnter", function(s)
            s.tex:SetHeight(6)
            GameTooltip:SetOwner(s, "ANCHOR_TOP")
            GameTooltip:AddLine(ROUTE_STEPS[i].title, 1, 1, 1)
            GameTooltip:Show()
        end)
        seg:SetScript("OnLeave", function(s) s.tex:SetHeight(4); GameTooltip:Hide() end)
        self.Segments[i] = seg
    end

    local stepBox = CreateFrame("Frame", nil, card)
    stepBox:SetPoint("TOPLEFT", segHolder, "BOTTOMLEFT", 0, -6)
    stepBox:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -10, 8)

    ---------------- footer ----------------
    local nextBtn = self:NewButton(frame, L["NEXT_STEP"], "primary")
    nextBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 9)
    local prevBtn = self:NewButton(frame, L["PREV_STEP"], "default")
    prevBtn:SetPoint("RIGHT", nextBtn, "LEFT", -6, 0)

    local locText = self:Text(frame, 9, COL.muted)
    locText:SetPoint("RIGHT", prevBtn, "LEFT", -8, 0)
    locText:SetJustifyH("LEFT")
    locText:SetWordWrap(false)

    nextBtn:SetScript("OnClick", function()
        if (XPBoostDB.currentStep or 1) < #ROUTE_STEPS then
            XPBoostDB.currentStep = (XPBoostDB.currentStep or 1) + 1
            UI:Update()
        end
    end)
    prevBtn:SetScript("OnClick", function()
        if (XPBoostDB.currentStep or 1) > 1 then
            XPBoostDB.currentStep = (XPBoostDB.currentStep or 1) - 1
            UI:Update()
        end
    end)

    -- resize grip (three dots)
    local resizer = CreateFrame("Button", nil, frame)
    resizer:SetSize(14, 14)
    resizer:SetPoint("BOTTOMRIGHT", -2, 2)
    local gripDots = {}
    for _, p in ipairs({ { 0, 0 }, { -4, 0 }, { 0, 4 }, { -8, 0 }, { -4, 4 }, { 0, 8 } }) do
        local d = resizer:CreateTexture(nil, "OVERLAY")
        d:SetSize(2, 2)
        d:SetPoint("BOTTOMRIGHT", resizer, "BOTTOMRIGHT", p[1] - 1, p[2] + 1)
        d:SetColorTexture(COL.muted[1], COL.muted[2], COL.muted[3], 0.6)
        gripDots[#gripDots + 1] = d
    end
    resizer:SetScript("OnEnter", function() for _, d in ipairs(gripDots) do d:SetColorTexture(COL.accent[1], COL.accent[2], COL.accent[3], 1) end end)
    resizer:SetScript("OnLeave", function() for _, d in ipairs(gripDots) do d:SetColorTexture(COL.muted[1], COL.muted[2], COL.muted[3], 0.6) end end)
    resizer:SetScript("OnMouseDown", function(_, b) if b == "LeftButton" then frame:StartSizing("BOTTOMRIGHT") end end)
    resizer:SetScript("OnMouseUp", function(_, b)
        if b == "LeftButton" then frame:StopMovingOrSizing(); SavePlacement() end
    end)

    self.Main, self.Header, self.Hero, self.MidPanel, self.Card = frame, header, hero, mid, card
    self.SegHolder, self.StepBox = segHolder, stepBox
    self.CurLvl, self.NextLvl, self.XPText, self.QCount = curLvl, nextLvl, xpText, qCount
    self.XPBar, self.PendBar = xpBar, pendBar
    self.StepTitle, self.StepCount = stepTitle, stepCount
    self.NextBtn, self.PrevBtn, self.LocText = nextBtn, prevBtn, locText
    self.CloseBtn, self.OpacBtn, self.Bar = closeBtn, opacBtn, bar

    frame:SetScript("OnSizeChanged", function(_, w, h)
        if not frame:IsShown() then return end
        UI:ApplyScale(w, h)
        UI:LayoutBuffs()
        UI:LayoutSegments()
        UI:RenderStep()
    end)

    self:ApplyTheme()
    self:ApplyScale(frame:GetWidth(), frame:GetHeight())
end

function UI:Toggle()
    if self.Main:IsShown() then
        self.Main:Hide()
    else
        self.Main:Show()
        self:Update()
    end
end

function UI:ApplyTheme()
    local t = XPBoostDB.isTransparent
    for _, f in ipairs(self.Surfaces) do
        local fa, ea
        if f.isMain then
            fa, ea = t and 0.15 or 0.97, t and 0.35 or 1
        else
            fa, ea = t and 0.40 or 1, t and 0.45 or 1
        end
        f:SetBackdropColor(f.fill[1], f.fill[2], f.fill[3], fa)
        f:SetBackdropBorderColor(f.edge[1], f.edge[2], f.edge[3], ea)
    end
    if self.OpacGlyph then
        self.OpacGlyph:SetBackdropColor(COL.accent[1], COL.accent[2], COL.accent[3], t and 0 or 1)
    end
end

---------------------------------------------------------
-- SCALING & LAYOUT
---------------------------------------------------------
function UI:ApplyScale(w, h)
    local s = math.max(0.85, math.min(1.4, math.min(w / BASE_W, h / BASE_H)))
    self.S = s

    for _, f in ipairs(self.Fonts) do
        f.fs:SetFont(FONT, math.max(7, math.floor(f.size * s + 0.5)), f.flags)
    end

    self.Header:SetHeight(math.floor(30 * s))
    self.Hero:SetHeight(math.floor(64 * s))
    self.Bar:ClearAllPoints()
    self.Bar:SetPoint("TOPLEFT", self.Hero, "TOPLEFT", 0, -math.floor(38 * s))
    self.Bar:SetPoint("TOPRIGHT", self.Hero, "TOPRIGHT", 0, -math.floor(38 * s))
    self.XPText:ClearAllPoints()
    self.XPText:SetPoint("BOTTOMRIGHT", self.Hero, "TOPRIGHT", 0, -math.floor(33 * s))

    self.Card:ClearAllPoints()
    self.Card:SetPoint("TOPLEFT", self.MidPanel, "BOTTOMLEFT", 0, -8)
    self.Card:SetPoint("BOTTOMRIGHT", self.Main, "BOTTOMRIGHT", -12, math.floor(42 * s))

    local bh = math.floor(22 * s)
    self.NextBtn:SetHeight(bh); self.PrevBtn:SetHeight(bh)
    self.NextBtn:Fit(76); self.PrevBtn:Fit(76)
    self.CloseBtn:SetSize(bh, bh); self.OpacBtn:SetSize(bh, bh)
    self.LocText:SetWidth(math.max(40, w - 12 - 18 - self.NextBtn:GetWidth() - 6 - self.PrevBtn:GetWidth() - 8))
end

function UI:LayoutBuffs()
    local shown = {}
    for i = 1, NUM_BUFFS do
        local chip = self.Buffs[i]
        if chip.visible then shown[#shown + 1] = chip else chip:Hide() end
    end
    local n = #shown
    if n == 0 then return end

    local s = self.S or 1
    local gap = 6
    local rows = (n > 6) and 2 or 1
    local cols = math.ceil(n / rows)
    local chipH = math.floor((rows == 1 and 70 or 66) * s)
    local iconS = math.floor((rows == 1 and 26 or 22) * math.min(s, 1.3))
    local totalW = self.Main:GetWidth() - 24
    local w = math.floor((totalW - gap * (cols - 1)) / cols)

    for k, chip in ipairs(shown) do
        local r, c = math.floor((k - 1) / cols), (k - 1) % cols
        chip:ClearAllPoints()
        chip:SetPoint("TOPLEFT", self.MidPanel, "TOPLEFT", c * (w + gap), -r * (chipH + gap))
        chip:SetSize(w, chipH)
        chip.status:SetWidth(w - 4)
        chip.icon:SetSize(iconS, iconS)
        chip:Show()
    end
    self.MidPanel:SetHeight(rows * chipH + (rows - 1) * gap)
end

function UI:LayoutSegments()
    local n = #self.Segments
    local gap = 3
    local totalW = self.Main:GetWidth() - 24 - 20
    local w = math.max(4, math.floor((totalW - gap * (n - 1)) / n))
    for i, seg in ipairs(self.Segments) do
        seg:ClearAllPoints()
        seg:SetPoint("LEFT", self.SegHolder, "LEFT", (i - 1) * (w + gap), 0)
        seg:SetWidth(w)
    end
end

---------------------------------------------------------
-- STEP RENDERING
---------------------------------------------------------
function UI:GetRow(i)
    local row = self.Rows[i]
    if row then return row end

    row = CreateFrame("Frame", nil, self.StepBox)
    row.dot = row:CreateTexture(nil, "ARTWORK")
    row.dot:SetSize(8, 8)
    row.dot:SetTexture(WHITE); row.dot:SetMask(CIRCLE)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.text = self:Text(row, 11, COL.text)
    row.text:SetJustifyH("LEFT")
    row.text:SetJustifyV("TOP")
    row.text:SetWordWrap(true)

    row.sep = row:CreateTexture(nil, "BACKGROUND")
    row.sep:SetHeight(1)
    row.sep:SetPoint("BOTTOMLEFT", 0, 0)
    row.sep:SetPoint("BOTTOMRIGHT", 0, 0)
    row.sep:SetColorTexture(1, 1, 1, 0.05)

    row.pin = self:NewButton(row, L["PIN"], "default", 9)
    row.map = self:NewButton(row, L["MAP"], "default", 9)
    row.pin:SetHeight(18); row.map:SetHeight(18)

    self.Rows[i] = row
    return row
end

local function OpenMap(mapID)
    if WorldMapFrame then
        if not WorldMapFrame:IsShown() then ShowUIPanel(WorldMapFrame) end
        WorldMapFrame:SetMapID(mapID)
    end
end

function UI:RenderStep()
    for _, r in ipairs(self.Rows) do r:Hide() end

    local stepIdx = XPBoostDB.currentStep or 1
    local sData = ROUTE_STEPS[stepIdx]
    if not sData then return end

    local total = #ROUTE_STEPS
    self.StepTitle:SetText(sData.title)
    self.StepCount:SetText(stepIdx .. " / " .. total)

    for i, seg in ipairs(self.Segments) do
        if i < stepIdx then
            seg.tex:SetColorTexture(COL.accent[1], COL.accent[2], COL.accent[3], 0.5)
        elseif i == stepIdx then
            seg.tex:SetColorTexture(COL.accent[1], COL.accent[2], COL.accent[3], 1)
        else
            seg.tex:SetColorTexture(1, 1, 1, 0.12)
        end
    end

    self.PrevBtn:SetEnabled(stepIdx > 1)
    self.NextBtn:SetEnabled(stepIdx < total)
    self.PrevBtn:Paint(); self.NextBtn:Paint()

    local box = self.StepBox
    local boxW = self.Main:GetWidth() - 24 - 20
    local y, ri = 0, 1

    local function AddRow(o)
        local row = self:GetRow(ri)
        ri = ri + 1
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -y)
        row:SetWidth(boxW)

        local inset = 16
        row.dot:Hide(); row.icon:Hide()
        if o.icon then
            row.icon:SetTexture(o.icon)
            row.icon:ClearAllPoints()
            row.icon:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -4)
            row.icon:Show()
            inset = 28
        else
            local c = o.color or COL.accent
            row.dot:SetVertexColor(c[1], c[2], c[3])
            row.dot:ClearAllPoints()
            row.dot:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -9)
            row.dot:Show()
        end

        row.pin:Hide(); row.map:Hide()
        local btnArea = 0
        if o.waypoint then
            local wp = o.waypoint
            row.map:Fit(34); row.pin:Fit(34)
            row.map:ClearAllPoints(); row.map:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, -4)
            row.pin:ClearAllPoints(); row.pin:SetPoint("RIGHT", row.map, "LEFT", -4, 0)
            row.pin:SetScript("OnClick", function()
                if C_Map and C_Map.SetUserWaypoint then
                    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(wp.mapID, wp.x, wp.y))
                    if o.questName then
                        print(string.format(L["WAYPOINT_SET_QUEST"], o.questName, wp.mapID, wp.x * 100, wp.y * 100))
                    else
                        print(string.format(L["WAYPOINT_SET"], wp.mapID, wp.x * 100, wp.y * 100))
                    end
                end
            end)
            row.map:SetScript("OnClick", function() OpenMap(wp.mapID) end)
            row.pin:Show(); row.map:Show()
            btnArea = row.pin:GetWidth() + row.map:GetWidth() + 4 + 8
        end

        local tc = o.dim and COL.muted or COL.text
        row.text:SetTextColor(tc[1], tc[2], tc[3])
        row.text:ClearAllPoints()
        row.text:SetPoint("TOPLEFT", row, "TOPLEFT", inset, -5)
        row.text:SetWidth(math.max(40, boxW - inset - btnArea))
        row.text:SetText(o.text)

        local h = math.max(o.icon and 30 or 26, math.ceil(row.text:GetStringHeight()) + 12)
        row:SetHeight(h)
        row:Show()
        y = y + h
    end

    if sData.text then
        AddRow({ text = sData.text, icon = sData.icon, waypoint = sData.waypoint })
    end

    if sData.quests then
        for _, q in ipairs(sData.quests) do
            local qName = q.customName or C_QuestLog.GetTitleForQuestID(q.id)
            if not qName or qName == "" then qName = L["QUEST_PREFIX"] .. (q.id or 0) end

            local state = QuestState(q)
            AddRow({
                text = string.format(L["ACCEPT_QUEST"], qName),
                color = STATE_COLOR[state],
                dim = (state == "done"),
                questName = qName,
                waypoint = (q.mapID and q.x and q.y) and { mapID = q.mapID, x = q.x, y = q.y } or nil,
            })
        end
    end
end

---------------------------------------------------------
-- DATA UPDATE
---------------------------------------------------------
local FACTION_COLOR = { Alliance = { 0.30, 0.55, 1.00 }, Horde = { 0.90, 0.28, 0.28 } }

function UI:UpdateFaction()
    local en, loc = UnitFactionGroup("player")
    local name = loc or en
    if not name or name == "" then
        self.FactionText:SetText(""); self.FactionDot:Hide()
        return
    end
    local c = FACTION_COLOR[en] or COL.muted
    self.FactionDot:SetVertexColor(c[1], c[2], c[3])
    self.FactionDot:Show()
    self.FactionText:SetTextColor(c[1], c[2], c[3])
    self.FactionText:SetText(name)
end

local BUFF_STATE = { active = COL.good, item = COL.warn, off = COL.bad, closed = COL.muted }

-- `lit` = the buff is actually on the player (icon in full colour); otherwise the icon is desaturated.
-- Defaults to state == "active"; the "item" state (gold edge) is not lit unless the caller says so.
local function SetBuff(chip, icon, pct, status, state, lit)
    if lit == nil then lit = (state == "active") end
    chip.icon:SetTexture(icon)
    chip.icon:SetDesaturated(not lit)
    chip.pct:SetText(pct)
    chip.status:SetText(status)
    local c = BUFF_STATE[state]
    chip.accentBar:SetColorTexture(c[1], c[2], c[3], state == "closed" and 0.4 or 0.9)
end

function UI:Update()
    if not self.Main or not self.Main:IsShown() then return end
    self:ApplyTheme()
    self:ApplyScale(self.Main:GetWidth(), self.Main:GetHeight())
    self:UpdateFaction()

    -- level & XP
    local lvl = UnitLevel("player")
    self.CurLvl:SetText(lvl)

    local pendingXP = StepEngine:CalculatePendingXP()
    local cap = StepEngine.XPTable[lvl] or 592980
    local estLvl = lvl + math.floor((UnitXP("player") + pendingXP) / cap)
    local nc = (estLvl > lvl) and COL.good or COL.muted
    self.NextLvl:SetTextColor(nc[1], nc[2], nc[3])
    self.NextLvl:SetText("» " .. estLvl .. " lvl")

    local curXP, maxXP = UnitXP("player") or 0, UnitXPMax("player") or 0
    if maxXP > 0 then
        self.XPBar:SetMinMaxValues(0, maxXP); self.XPBar:SetValue(curXP)
        self.PendBar:SetMinMaxValues(0, maxXP); self.PendBar:SetValue(math.min(maxXP, curXP + pendingXP))
    else
        self.XPBar:SetValue(0); self.PendBar:SetValue(0)
    end

    local avail, ready, done, total = StepEngine:ScanQuests()
    self.QCount:SetText(string.format(L["QUESTS_SUMMARY"], total, avail, ready, done))
    self.XPText:SetText(string.format(L["READY_XP"], BreakUpLargeNumbers(pendingXP)))

    -- buffs
    local currentZone = C_Map.GetBestMapForUnit("player")
    local inSilvermoon = (currentZone == 2393)

    local b1 = StepEngine:HasAura(StepEngine.Spells.Winds)
    self.Buffs[1].visible = b1
    if b1 then SetBuff(self.Buffs[1], 6439633, "+20%", L["ACTIVE"], "active") end

    local b2 = StepEngine:HasAura(StepEngine.Spells.Surge)
    self.Buffs[2].visible = true
    if b2 then
        SetBuff(self.Buffs[2], "Interface\\Icons\\inv_potion_20", "+10%", L["ACTIVE"], "active")
    elseif SafeGetItemCount(239142) > 0 then
        SetBuff(self.Buffs[2], "Interface\\Icons\\inv_potion_20", "+10%", L["HAS_ITEM"], "item")
    else
        SetBuff(self.Buffs[2], "Interface\\Icons\\inv_potion_20", "+10%", L["NO"], "off")
    end

    local wmA = StepEngine:HasAura(StepEngine.Spells.WmA)
    local wmB = StepEngine:HasAura(StepEngine.Spells.WmB)
    self.Buffs[3].visible = true
    if inSilvermoon then
        SetBuff(self.Buffs[3], "Interface\\Icons\\achievement_legionpvptier4", "+10%", L["NO_CITY"], "closed")
    else
        local wmIcon = wmB and "Interface\\Icons\\achievement_legionpvptier3" or "Interface\\Icons\\achievement_legionpvptier4"
        local on = wmA or wmB
        SetBuff(self.Buffs[3], wmIcon, "+10%", on and L["ACTIVE"] or L["NO"], on and "active" or "off")
    end

    local mPct = StepEngine:GetMentorPercent()
    self.Buffs[4].visible = true
    SetBuff(self.Buffs[4], "Interface\\Icons\\achievement_explore_argus",
        mPct > 0 and ("+" .. mPct .. "%") or "-",
        mPct > 0 and L["ACTIVE"] or L["NO"], mPct > 0 and "active" or "off")

    -- Darkmoon Faire: shown only while the faire is running; dimmed until the buff is on the player
    local dmfActive = StepEngine:IsDarkmoonActive()
    local b5 = StepEngine:HasAura(StepEngine.Spells.DMF)
    self.Buffs[5].visible = dmfActive
    if dmfActive then
        SetBuff(self.Buffs[5], 237554, "+10%", b5 and L["ACTIVE"] or L["NO"], b5 and "active" or "off")
    end

    -- seasonal event (+10%, upgradeable to +20% via quest buff)
    local evBase = StepEngine:HasAura(EVENT.baseSpell)
    local evUp = StepEngine:HasAura(EVENT.upgradeSpell)
    self.Buffs[6].visible = evBase or evUp or IsEventWindow()
    if evBase and evUp then
        SetBuff(self.Buffs[6], EVENT.icon, "+20%", L["ACTIVE"], "active")
    elseif evBase or evUp then
        SetBuff(self.Buffs[6], EVENT.icon, "+10%", evBase and (Hex(COL.warn) .. L["UPGRADE"] .. "|r") or L["ACTIVE"], "item", true)
    else
        SetBuff(self.Buffs[6], EVENT.icon, "+10%", L["NO"], "off")
    end

    -- Knowledge of Timeways (+5/10/15%, upgradeable) -> Mastery of Timeways (+30%)
    local tw = self.Buffs[7]
    local twMastery = StepEngine:HasAura(StepEngine.Spells.Mastery)
    local twFound, twStacks = StepEngine:GetAuraStacks(StepEngine.Spells.Timeways)
    tw.visible = twMastery or twFound or (RealmDateNumber() <= TIMEWAYS.endDate)
    if twMastery then
        tw.info = { mode = "mastery", pct = 30 }
        SetBuff(tw, TIMEWAYS.masteryIcon, "+30%", L["ACTIVE"], "active")
    elseif twFound then
        local pct = TIMEWAYS.levels[math.min(twStacks, 3)]
        tw.info = { mode = "tw", pct = pct, stacks = twStacks }
        SetBuff(tw, TIMEWAYS.icon, "+" .. pct .. "%", Hex(COL.warn) .. L["UPGRADE"] .. "|r", "item", true)
    else
        tw.info = { mode = "none", pct = TIMEWAYS.levels[0] }
        SetBuff(tw, TIMEWAYS.icon, "+" .. TIMEWAYS.levels[0] .. "%", L["NO"], "off")
    end

    -- Surge of Storied Wisdom (+10%, 4 achievement-linked items)
    local sw = self.Buffs[8]
    local swActive = StepEngine:HasAura(StepEngine.Spells.Storied)
    local swCount = StepEngine:GetStoriedCount()
    sw.visible = true
    sw.info = { count = swCount }
    if swActive then
        SetBuff(sw, STORIED_ICON, "+10%", L["ACTIVE"], "active")
    elseif swCount > 0 then
        SetBuff(sw, STORIED_ICON, "+10%", L["HAS_ITEM"], "item")
    else
        SetBuff(sw, STORIED_ICON, "+10%", L["NO"], "off")
    end
    self:LayoutBuffs()

    -- location
    local sub, zone = GetSubZoneText(), GetZoneText()
    local loc = (zone ~= "" and zone or L["UNKNOWN"]) .. (sub ~= "" and (" · " .. sub) or "")
    self.LocText:SetText(string.format("%s: %s%s|r", L["LOCATION"], Hex(COL.text), loc))

    -- route
    self:LayoutSegments()
    self:RenderStep()
end

---------------------------------------------------------
-- NATIVE MINIMAP BUTTON (NO LIBRARIES)
---------------------------------------------------------
local function CreateNativeMinimapButton()
    local btn = CreateFrame("Button", "XPBoostMinimapButton", Minimap)
    btn:SetSize(28, 28)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(Minimap:GetFrameLevel() + 10)

    local ring = btn:CreateTexture(nil, "BACKGROUND")
    ring:SetAllPoints()
    ring:SetTexture(WHITE); ring:SetMask(CIRCLE)
    ring:SetVertexColor(COL.accent[1], COL.accent[2], COL.accent[3], 0.9)

    local fill = btn:CreateTexture(nil, "BORDER")
    fill:SetPoint("TOPLEFT", 2, -2)
    fill:SetPoint("BOTTOMRIGHT", -2, 2)
    fill:SetTexture(WHITE); fill:SetMask(CIRCLE)
    fill:SetVertexColor(0.06, 0.07, 0.10, 1)

    local label = btn:CreateFontString(nil, "OVERLAY")
    label:SetFont(FONT, 10, "OUTLINE")
    label:SetPoint("CENTER", 0, 0)
    label:SetText("XP")
    label:SetTextColor(COL.text[1], COL.text[2], COL.text[3])

    local function UpdatePosition()
        local angle = math.rad(XPBoostDB.minimapPos or 45)
        local radius = 103
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
    end

    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            XPBoostDB.minimapPos = math.deg(math.atan2(cy - my, cx - mx))
            UpdatePosition()
        end)
    end)
    btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

    btn:SetScript("OnClick", function(_, button)
        if button == "LeftButton" then UI:Toggle() end
    end)

    btn:SetScript("OnEnter", function(self)
        ring:SetVertexColor(COL.accent2[1], COL.accent2[2], COL.accent2[3], 1)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(L["TOOLTIP_TITLE"], 1, 1, 1)
        GameTooltip:AddLine(L["TOOLTIP_TOGGLE"], COL.accent[1], COL.accent[2], COL.accent[3])
        GameTooltip:AddLine(L["TOOLTIP_DRAG"], 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        ring:SetVertexColor(COL.accent[1], COL.accent[2], COL.accent[3], 0.9)
        GameTooltip:Hide()
    end)

    UpdatePosition()
end

---------------------------------------------------------
-- ADVANCEMENT & EVENTS HANDLER
---------------------------------------------------------
local function CheckAutoAdvance()
    local sIdx = XPBoostDB.currentStep or 1
    local currentMap = C_Map.GetBestMapForUnit("player")

    if sIdx == 4 and currentMap == 2393 then
        XPBoostDB.currentStep = 5
        UI:Update()
        return
    elseif sIdx == 8 and currentMap == 2576 then
        XPBoostDB.currentStep = 9
        UI:Update()
        return
    elseif sIdx == 11 and currentMap == 2405 then
        XPBoostDB.currentStep = 12
        UI:Update()
        return
    end

    local sData = ROUTE_STEPS[sIdx]
    if sData and sData.quests then
        local allDone = true
        for _, q in ipairs(sData.quests) do
            if q.ids then
                local groupReady = false
                for _, subID in ipairs(q.ids) do
                    if StepEngine:IsQuestReady(subID) then groupReady = true; break end
                end
                if not groupReady then allDone = false; break end
            elseif q.id and not StepEngine:IsQuestReady(q.id) then
                allDone = false; break
            end
        end
        if allDone and sIdx < #ROUTE_STEPS then
            XPBoostDB.currentStep = sIdx + 1
            UI:Update()
        end
    end
end

local listener = CreateFrame("Frame")
listener:RegisterEvent("ADDON_LOADED")
listener:RegisterEvent("PLAYER_LEVEL_UP")
listener:RegisterEvent("QUEST_LOG_UPDATE")
listener:RegisterEvent("QUEST_DATA_LOAD_RESULT")
listener:RegisterUnitEvent("UNIT_AURA", "player")
listener:RegisterEvent("BAG_UPDATE")
listener:RegisterEvent("ZONE_CHANGED_NEW_AREA")

listener:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= addonName then return end
        XPBoostDB = XPBoostDB or {}
        local defaults = { lastPlayerMessage = "", currentStep = 1, isTransparent = false, minimapPos = 45 }
        for k, v in pairs(defaults) do
            if XPBoostDB[k] == nil then XPBoostDB[k] = v end
        end
        UI:Construct()
        CreateNativeMinimapButton()
    else
        C_Timer.After(0, function()
            CheckAutoAdvance()
            UI:Update()
        end)
    end
end)

SLASH_XPBOOST1 = "/xpboost"
SlashCmdList["XPBOOST"] = function()
    UI:Toggle()
end