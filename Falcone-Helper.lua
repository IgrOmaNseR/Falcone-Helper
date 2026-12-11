---@diagnostic disable: undefined-global, lowercase-global

script_author("IgrOmaNseR, Claude")
script_name("Falcone Helper")
script_version("3.7")
script_properties("work-in-pause")

local fa = require("fAwesome6")
local vkeys = require("vkeys")
local sampev = require("samp.events")
local json = require("dkjson")
local ffi = require("ffi")
local imgui = require("mimgui")
local hotkey = require("mimgui_hotkeys")
local encoding = require("encoding")
encoding.default = "CP1251"
local u8 = encoding.UTF8

-- =========================================================
--                      КОНФИГУРАЦИЯ
-- =========================================================
local config = {
    ui = {
        window = {
            main = imgui.new.bool(false),
            wanted = imgui.new.bool(false),
            federal = imgui.new.bool(false),
            administrative = imgui.new.bool(false),
            notepad = imgui.new.bool(false),
            rpcmds = imgui.new.bool(false),
            searched = imgui.new.bool(false),
            update = imgui.new.bool(false),
            chaseBinds = imgui.new.bool(false)
        },

        bools = {
            redactMode = imgui.new.bool(false),
            autoBodyCam = imgui.new.bool(false),
            autoTake = imgui.new.bool(false),
            autoPursuit = imgui.new.bool(false),
            offEffectPursuit = imgui.new.bool(false),
            notifications = imgui.new.bool(true),
            quitNotify = imgui.new.bool(true),
            chaseHud = imgui.new.bool(true),
            chaseKeysHud = imgui.new.bool(true),
            maskHud = imgui.new.bool(true),
            maskHudAlways = imgui.new.bool(true),
            gwarnRp = imgui.new.bool(true),
            cloudAuto = imgui.new.bool(false),
            autoUpdate = imgui.new.bool(false),
            cloudMerge = imgui.new.bool(false),
            boldText = imgui.new.bool(false),
            asuRp = imgui.new.bool(true),
            ticketRp = imgui.new.bool(true),
            female = imgui.new.bool(false),
            maskAutoWear = imgui.new.bool(false),
            maskUniformOnly = imgui.new.bool(false),
            autoAcceptSearch = imgui.new.bool(false)
        },

        nums = {
            quitDuration = imgui.new.int(15),
            quitRadius = imgui.new.int(50),
            maskMinutes = imgui.new.int(0),
            maskDelay = imgui.new.int(3),
            fontScale = imgui.new.float(1.0),
            menuAlpha = imgui.new.float(1.0),
            uniformColor = imgui.new.int(0x0049FF)
        },

        text = {
            maskCmd = imgui.new.char[32](),
            noteSearch = imgui.new.char[64](),
            cloud_agwarn = imgui.new.char[256](),
            cloud_asu = imgui.new.char[256](),
            cloud_aticket = imgui.new.char[256](),
            update_url = imgui.new.char[256]()
        },

        punishment = {
            section = imgui.new.char[64](),
            description = imgui.new.char[4096](),
            level = imgui.new.char[2](),
            ticket = imgui.new.char[8]()
        },

        search = {
            description = imgui.new.char[256]()
        },

        notepad = {
            field = imgui.new.char[8192](),
            title = imgui.new.char[256]()
        },

        timer = {
            time = imgui.new.char[8](),
            name = imgui.new.char[128](),
            active = imgui.new.bool(false)
        },

        departament = {
            text_departament = imgui.new.char[256](),
            text_for_player = imgui.new.char[256](),
            custom = imgui.new.char[256]()
        }
    },
}

ffi.copy(config.ui.text.maskCmd, "/mask")
ffi.copy(config.ui.text.cloud_agwarn, "https://github.com/IgrOmaNseR/Falcone-Helper/blob/main/Falcone-Helper-agwarn.json")
ffi.copy(config.ui.text.cloud_asu, "https://github.com/IgrOmaNseR/Falcone-Helper/blob/main/Falcone-Helper-asu.json")
ffi.copy(config.ui.text.cloud_aticket, "https://github.com/IgrOmaNseR/Falcone-Helper/blob/main/Falcone-Helper-aticket.json")
ffi.copy(config.ui.text.update_url, "https://github.com/IgrOmaNseR/Falcone-Helper/blob/main/Falcone-Helper.lua")

local ui = {
    main = 0.0,
    wanted = 0.0,
    federal = 0.0,
    admin = 0.0,
    notepad = 0.0,
    rpcmds = 0.0,
    searched = 0.0,
    update = 0.0,
    chaseBinds = 0.0
}

local buttonAnims = {}
local listAnims = {}

local int_item_departament_from = imgui.new.int(0)
local item_list_departament_from = {u8("ЛСПД"), u8("СФПД"), u8("ЛВПД"), u8("ФБР"), u8("РКШД"), u8("СВАТ")}
local ImItemsDepartamentFrom = imgui.new["const char*"][#item_list_departament_from](item_list_departament_from)

local int_item_departament_to = imgui.new.int(0)
local item_list_departament_to = {u8("Губернатор"), u8("Вице губернатор"), u8("Пра-во"), u8("ЛСПД"), u8("СФПД"), u8("ЛВПД"), u8("РКШД"), u8("СВАТ"), u8("ФБР"), u8("ЛСа"), u8("СФа"), u8("ТСР"), u8("ЛСМЦ"), u8("СФМЦ"), u8("ЛВМЦ"), u8("ЦЛ"), u8("СМИ ЛС"), u8("СМИ СФ"), u8("СМИ ЛВ"), u8("МО"), u8("МЮ"), u8("Всем")}
local ImItemsDepartamentTo = imgui.new["const char*"][#item_list_departament_to](item_list_departament_to)

local int_item_departament_location = imgui.new.int(0)
local item_list_departament_location = {u8("ЛСПД"), u8("СФПД"), u8("ЛВПД"), u8("ФБР"), u8("РКШД"), u8("СВАТ")}
local ImItemsDepartamentLocation = imgui.new["const char*"][#item_list_departament_location](item_list_departament_location)

local activeTab = imgui.new.int(9)
local activeNoteTab = imgui.new.int(1)

local searchWanted = false
local logMessage = false
local bodyCamActive = false
local offerActive = false

local targetID = -1
local pursuitID, takeID

local wanteds = {}
local federals = {}
local administratives = {}
local notepad = {}
local rpCmds = {}
local statsData = { auto = {}, manual = {}, raw = "", salary = {}, bank = 0 }
local rpOpts = { stopKey = 35 }   -- клавиша остановки РП-отыгровки (End)
local searched = {}
local timers = {}
local binds = {
    mainWindow = "[114]", -- F3
    siren = "[51]",
    offerAccept = "[49]",
    offerDecline = "[48]",
    searchedWindow = "[46]"
}
local text_for_departament = {
    {
        text_departament = "Адвоката в допросную {location}.",
        text_for_player = "Адвокат вызван. Время вызова: {time}. Время на приезд, после принятия вызова: 5 минут.",
    },
    {
        text_departament = "Прокурора в допросную {location}.",
        text_for_player = "Прокурор вызван. Время вызова: {time}. Время на приезд, после принятия вызова: 10 минут.",
    },
    {
        text_departament = "Руководство в допросную {location}.",
        text_for_player = "Руководство вызвано. Время вызова: {time}. Время на приезд, после принятия вызова: 10 минут.",
    }
}

local afind = false
local afindX = { inside = false, target = nil }
local afindErrors = {
    "^%[Ошибка%] Команда доступна с 5 ранга",
    "^%[Ошибка%] Нельзя применить действие на администрации.",
    "^%[Ошибка%] Вы не на дежурстве"
}

local moveSearchedWindow = false
local settingsSearchedWindow = {
    x = 960,
    y = 540
}

-- === состояние ChaseTracker ===
-- Клавиши по умолчанию: Numpad 1-4 (чтобы не конфликтовать с сиреной/offer на цифрах 1-3)
local chaseCfg = {
    x = 0,
    y = 0,
    isSetup = false,
    bindKey = 97,
    pullKey = 98,
    cuffKey = 99,
    gotomeKey = 100,
    binds = {}
}

local chase = {
    active = false,
    name = "",
    id = -1,
    status = "",
    z_expiry = 0,
    z_name = "",
    cuffed = false,
    gotome = false,
    dist = nil,
    endAt = -100,
    lostAt = nil,
    maskOn = false,
    maskSince = nil
}

local editMode = { enabled = false, dragging = false, offsetX = 0, offsetY = 0 }
local chaseUi = { currentKey = 0, isWaitingKey = false, alpha = 0.0, last = os.clock() }
local anim = { a = 0.0, ease = 0.0, last = os.clock(), W = 0 }
local keyWait = { mode = 0 } -- 1=/z 2=/pull 3=/cuff 4=/gotome
local chaseDebug = false

-- === состояние маски ===
local maskCfg = { x = 0, y = 0, isSetup = false }
local mask = { on = false, inited = false, since = os.time(), endAt = -100, tries = 0, lastCheck = 0, spawnAt = os.clock(), checkAt = nil }
local manim = { a = 0.0, ease = 0.0, last = os.clock(), W = 0 }
local maskEdit = { enabled = false, dragging = false, offsetX = 0, offsetY = 0 }

local font, bigFont, bigIcon
local renderFont = renderCreateFont("Verdana", 10, 1 + 8)
local config_path = getWorkingDirectory() .. "\\config\\Falcone-Helper.json"
local old_config_path = getWorkingDirectory() .. "\\config\\MJ-Helper.json"

-- данные /asu, /agwarn и /aticket лежат в отдельных файлах
local splitPaths = {
    asu = getWorkingDirectory() .. "\\config\\Falcone-Helper-asu.json",
    agwarn = getWorkingDirectory() .. "\\config\\Falcone-Helper-agwarn.json",
    aticket = getWorkingDirectory() .. "\\config\\Falcone-Helper-aticket.json"
}
local splitCache = {}

local saveSplit = function (name, tbl)
    local content = json.encode(tbl, { indent = true })

    if splitCache[name] == content then return end

    local f = io.open(splitPaths[name], "w")

    if f then
        f:write(content)
        f:close()

        splitCache[name] = content
    end
end

local loadSplit = function (name)
    local f = io.open(splitPaths[name], "r")

    if not f then return nil end

    local content = f:read("*a")
    f:close()

    local ok, parsed = pcall(json.decode, content)

    if ok and type(parsed) == "table" then return parsed end

    return nil
end

local commandList = {
    { "/fh", "Главное меню хелпера (по умолчанию F3)" },
    { "/fhupdate", "Проверить обновление хелпера" },
    { "/fhcrash", "Показать последние записи краш-журнала" },
    { "/asu [id]", "Умный розыск" },
    { "/agwarn [id]", "Умное ГПШ" },
    { "/aticket [id]", "Умная выдача штрафов" },
    { "/bl", "Блокнот (статьи и заметки)" },
    { "/afind [id]", "Поиск игрока по /find (повторный /afind с тем же ID - отключить)" },
    { "/mystats", "Обновить статистику (ранг, позывной, фракция) из /stats" },
    { "/awanted", "Список всех преступников в розыске" },
    { "/log", "Вывод сообщений хелпера: чат / консоль SampFuncs" },
    { "/siren", "Переключение сирены" },
    { "/chasebinds", "Окно биндов погони" },
    { "/chasemove", "Переместить окно погони" },
    { "/chasestop", "Скрыть окно погони вручную" },
    { "/chasesetkey", "Клавиша для /z" },
    { "/chasesetpull", "Клавиша для /pull" },
    { "/chasesetcuff", "Клавиша для /cuff" },
    { "/chasesetgotome", "Клавиша для /gotome" },
    { "/maskhud", "Показать / скрыть окно маски" },
    { "/maskmove", "Переместить окно маски" },
    { "/amask", "Включить / выключить автонадевание маски" },
    { "/maskwear", "Надеть маску прямо сейчас" },
    { "/maskdebug", "Показывать в чате сообщения сервера про маску (для отладки)" },
    { "/chasedebug", "Показывать в чате сообщения сервера про погоню (для отладки)" },
    { "/chasecolor [id]", "Показать цвет ника игрока и определение маски (для отладки)" },
    { "/rpstop", "Остановить текущую РП-отыгровку" },
    { "/cloudupdate", "Обновить статьи /asu, /agwarn, /aticket из облака" },
    { "/rpcmds", "Окно РП-отыгровок" },
    { "/quittest", "Создать тестовое уведомление о выходе игрока рядом с вами" },
    { "/quitdebug", "Показывать в чате причины, по которым уведомление о выходе не создано" },
    { "/offerdebug", "Показывать в чате текст диалога предложения (для отладки)" },
    { "/fhelp", "Список команд хелпера в чат" }
}

local sendHelperMessage = function (text)
    if logMessage then
        return print(text)
    end

    sampAddChatMessage(string.format("[Falcone Helper]: {FFFFFF}%s", text), 0xff4f00)
end

local pb = function (v, def)
    if v == nil then return def end
    return v
end

local saveConfig = function ()
    local data = {
        configVersion = 4,
        notepad = notepad,
        rpcmds = rpCmds,
        stats = { auto = statsData.auto, manual = statsData.manual, raw = statsData.raw, salary = statsData.salary, bank = statsData.bank },
        rpStopKey = rpOpts.stopKey,
        logMessage = logMessage,
        settingsSearchedWindow = settingsSearchedWindow,
        timers = timers,
        autoBodyCam = config.ui.bools.autoBodyCam[0],
        autoTake = config.ui.bools.autoTake[0],
        autoPursuit = config.ui.bools.autoPursuit[0],
        offEffectPursuit = config.ui.bools.offEffectPursuit[0],
        notifications = config.ui.bools.notifications[0],
        quitNotify = config.ui.bools.quitNotify[0],
        quitDuration = config.ui.nums.quitDuration[0],
        quitRadius = config.ui.nums.quitRadius[0],
        fontScale = config.ui.nums.fontScale[0],
        boldText = config.ui.bools.boldText[0],
        chaseHud = config.ui.bools.chaseHud[0],
        chaseKeysHud = config.ui.bools.chaseKeysHud[0],
        maskHud = config.ui.bools.maskHud[0],
        maskHudAlways = config.ui.bools.maskHudAlways[0],
        gwarnRp = config.ui.bools.gwarnRp[0],
        cloudAuto = config.ui.bools.cloudAuto[0],
        autoUpdate = config.ui.bools.autoUpdate[0],
        updateUrl = ffi.string(config.ui.text.update_url),
        cloudMerge = config.ui.bools.cloudMerge[0],
        cloudAgwarn = ffi.string(config.ui.text.cloud_agwarn),
        cloudAsu = ffi.string(config.ui.text.cloud_asu),
        cloudAticket = ffi.string(config.ui.text.cloud_aticket),
        asuRp = config.ui.bools.asuRp[0],
        ticketRp = config.ui.bools.ticketRp[0],
        female = config.ui.bools.female[0],
        maskAutoWear = config.ui.bools.maskAutoWear[0],
        maskUniformOnly = config.ui.bools.maskUniformOnly[0],
        autoAcceptSearch = config.ui.bools.autoAcceptSearch[0],
        menuAlpha = config.ui.nums.menuAlpha[0],
        uniformColor = config.ui.nums.uniformColor[0],
        maskMinutes = config.ui.nums.maskMinutes[0],
        maskDelay = config.ui.nums.maskDelay[0],
        maskCmd = ffi.string(config.ui.text.maskCmd),
        chase = chaseCfg,
        mask = maskCfg,
        binds = binds,
        text_for_departament = text_for_departament
    }

    local file = io.open(config_path, "w")

    if file then
        file:write(json.encode(data, { indent = true }))
        file:close()
    end

    saveSplit("asu", wanteds)
    saveSplit("agwarn", federals)
    saveSplit("aticket", administratives)
end

local loadConfig = function ()
    -- если нового конфига нет, подхватываем старый конфиг Falcone Helper
    local file = io.open(config_path, "r") or io.open(old_config_path, "r")

    if file then
        local content = file:read("*a")
        file:close()

        local ok, parsed = pcall(json.decode, content)

        if ok and parsed then
            wanteds = parsed.wanteds or {}
            federals = parsed.federals or {}
            administratives = parsed.administratives or {}
            notepad = parsed.notepad or {}
            rpCmds = parsed.rpcmds or {}

            if type(parsed.stats) == "table" then
                statsData.auto = type(parsed.stats.auto) == "table" and parsed.stats.auto or {}
                statsData.manual = type(parsed.stats.manual) == "table" and parsed.stats.manual or {}
                statsData.raw = type(parsed.stats.raw) == "string" and parsed.stats.raw or ""
                statsData.salary = type(parsed.stats.salary) == "table" and parsed.stats.salary or {}
                statsData.bank = tonumber(parsed.stats.bank) or 0
                statsData.synced = false
            end
            rpOpts.stopKey = parsed.rpStopKey or 35
            logMessage = parsed.logMessage or false
            settingsSearchedWindow = parsed.settingsSearchedWindow or settingsSearchedWindow
            timers = parsed.timers or {}
            binds = parsed.binds or binds
            text_for_departament = parsed.text_for_departament or text_for_departament

            -- "Начальство" переименовано в "Руководство" (в том числе в сохранённых текстах)
            for _, item in ipairs(text_for_departament) do
                item.text_departament = (item.text_departament or ""):gsub("Начальство", "Руководство")
                item.text_for_player = (item.text_for_player or ""):gsub("Начальство", "Руководство")
            end

            -- меню хелпера теперь на F3 (старое значение F2 переносим один раз)
            if (parsed.configVersion or 0) < 3 and binds.mainWindow == "[113]" then
                binds.mainWindow = "[114]"
            end

            config.ui.bools.autoBodyCam[0] = parsed.autoBodyCam or false
            config.ui.bools.autoTake[0] = parsed.autoTake or false
            config.ui.bools.autoPursuit[0] = parsed.autoPursuit or false
            config.ui.bools.offEffectPursuit[0] = parsed.offEffectPursuit or false

            config.ui.bools.notifications[0] = pb(parsed.notifications, true)
            config.ui.bools.quitNotify[0] = pb(parsed.quitNotify, true)
            config.ui.bools.chaseHud[0] = pb(parsed.chaseHud, true)
            config.ui.bools.chaseKeysHud[0] = pb(parsed.chaseKeysHud, true)
            config.ui.bools.maskHud[0] = pb(parsed.maskHud, true)
            config.ui.bools.maskHudAlways[0] = ((parsed.configVersion or 0) < 4) and true or pb(parsed.maskHudAlways, true)
            config.ui.bools.gwarnRp[0] = pb(parsed.gwarnRp, true)
            config.ui.bools.cloudAuto[0] = pb(parsed.cloudAuto, false)
            config.ui.bools.autoUpdate[0] = pb(parsed.autoUpdate, false)

            if type(parsed.updateUrl) == "string" and #parsed.updateUrl < 250 and #parsed.updateUrl > 0 then
                ffi.copy(config.ui.text.update_url, parsed.updateUrl)
            end
            config.ui.bools.cloudMerge[0] = pb(parsed.cloudMerge, false)

            for _, pair in ipairs({ { "cloudAgwarn", "cloud_agwarn" }, { "cloudAsu", "cloud_asu" }, { "cloudAticket", "cloud_aticket" } }) do
                if type(parsed[pair[1]]) == "string" and #parsed[pair[1]] < 250 then
                    ffi.copy(config.ui.text[pair[2]], parsed[pair[1]])
                end
            end
            config.ui.bools.asuRp[0] = pb(parsed.asuRp, true)
            config.ui.bools.ticketRp[0] = pb(parsed.ticketRp, true)
            config.ui.bools.female[0] = pb(parsed.female, false)
            config.ui.bools.maskAutoWear[0] = pb(parsed.maskAutoWear, false)
            config.ui.bools.maskUniformOnly[0] = pb(parsed.maskUniformOnly, false)
            config.ui.bools.autoAcceptSearch[0] = pb(parsed.autoAcceptSearch, false)
            config.ui.nums.menuAlpha[0] = math.max(0.3, math.min(1.0, tonumber(parsed.menuAlpha) or 1.0))
            config.ui.nums.uniformColor[0] = tonumber(parsed.uniformColor) or 0x0049FF
            config.ui.nums.quitDuration[0] = parsed.quitDuration or 15
            config.ui.nums.quitRadius[0] = parsed.quitRadius or 50
            config.ui.nums.fontScale[0] = math.max(0.7, math.min(1.6, tonumber(parsed.fontScale) or 1.0))
            config.ui.bools.boldText[0] = pb(parsed.boldText, false)
            config.ui.nums.maskMinutes[0] = parsed.maskMinutes or 0
            config.ui.nums.maskDelay[0] = parsed.maskDelay or 3
            if type(parsed.maskCmd) == "string" and #parsed.maskCmd > 0 then
                ffi.copy(config.ui.text.maskCmd, parsed.maskCmd)
            end

            if type(parsed.chase) == "table" then
                for k, v in pairs(parsed.chase) do chaseCfg[k] = v end
                if type(chaseCfg.binds) ~= "table" then chaseCfg.binds = {} end
            end
            if type(parsed.mask) == "table" then
                for k, v in pairs(parsed.mask) do maskCfg[k] = v end
            end
        end
    end

    -- отдельные файлы имеют приоритет; если их ещё нет - остаются данные из общего конфига (миграция)
    wanteds = loadSplit("asu") or wanteds
    federals = loadSplit("agwarn") or federals
    administratives = loadSplit("aticket") or administratives

    saveSplit("asu", wanteds)
    saveSplit("agwarn", federals)
    saveSplit("aticket", administratives)
end

local lower = function (str)
    return (str:gsub("А", "а"):gsub("Б", "б"):gsub("В", "в"):gsub("Г", "г"):gsub("Д", "д"):gsub("Е", "е"):gsub("Ё", "ё"):gsub("Ж", "ж"):gsub("З", "з"):gsub("И", "и"):gsub("Й", "й"):gsub("К", "к"):gsub("Л", "л"):gsub("М", "м"):gsub("Н", "н"):gsub("О", "о"):gsub("П", "п"):gsub("Р", "р"):gsub("С", "с"):gsub("Т", "т"):gsub("У", "у"):gsub("Ф", "ф"):gsub("Х", "х"):gsub("Ц", "ц"):gsub("Ч", "ч"):gsub("Ш", "ш"):gsub("Щ", "щ"):gsub("Ъ", "ъ"):gsub("Ы", "ы"):gsub("Ь", "ь"):gsub("Э", "э"):gsub("Ю", "ю"):gsub("Я", "я"))
end

local toHEX = function (r, g, b)
    local clamp = function (v)
        return math.max(0, math.min(255, math.floor(v + 0.5)))
    end

    return string.format("%02X%02X%02X", clamp(r), clamp(g), clamp(b))
end

local keyNames = function (keys)
    if #keys == 1 then
        return vkeys.id_to_name(keys[1])
    elseif #keys > 1 then
        local keysNames = {}

        for _, id in ipairs(keys) do
            table.insert(keysNames, vkeys.id_to_name(id))
        end

        return table.concat(keysNames, " + ")
    else
        return "Нет"
    end
end

local getKeyName = function (id)
    if not id then return "?" end
    return vkeys.id_to_name(id) or tostring(id)
end

local fmtTime = function (sec)
    sec = math.max(0, math.floor(sec))
    if sec >= 3600 then
        return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60)
    end
    return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
end

local DarkTheme = function ()
    imgui.SwitchContext()
    local style = imgui.GetStyle()
    local colors = style.Colors

    style.WindowPadding                      = imgui.ImVec2(12, 12)
    style.FramePadding                       = imgui.ImVec2(8, 6)
    style.ItemSpacing                        = imgui.ImVec2(8, 8)
    style.WindowRounding                     = 8.0
    style.ChildRounding                      = 4.0
    style.FrameRounding                      = 4.0
    style.PopupRounding                      = 6.0
    style.ScrollbarRounding                  = 6.0
    style.GrabRounding                       = 4.0
    style.TabRounding                        = 4.0
    style.WindowBorderSize                   = 1.0
    style.ChildBorderSize                    = 2.0
    style.PopupBorderSize                    = 1.0
    style.FrameBorderSize                    = 0.0

    colors[imgui.Col.Text]                   = imgui.ImVec4(0.95, 0.95, 0.95, 1.00)
    colors[imgui.Col.TextDisabled]           = imgui.ImVec4(0.60, 0.60, 0.60, 1.00)
    colors[imgui.Col.WindowBg]               = imgui.ImVec4(0.04, 0.04, 0.04, 1.00)
    colors[imgui.Col.ChildBg]                = imgui.ImVec4(0.03, 0.03, 0.03, 1.00)
    colors[imgui.Col.PopupBg]                = imgui.ImVec4(0.04, 0.04, 0.04, 0.98)
    colors[imgui.Col.Border]                 = imgui.ImVec4(0.12, 0.12, 0.12, 1.00)
    colors[imgui.Col.BorderShadow]           = imgui.ImVec4(0.00, 0.00, 0.00, 0.00)
    colors[imgui.Col.FrameBg]                = imgui.ImVec4(0.08, 0.08, 0.08, 1.00)
    colors[imgui.Col.FrameBgHovered]         = imgui.ImVec4(0.12, 0.12, 0.12, 1.00)
    colors[imgui.Col.FrameBgActive]          = imgui.ImVec4(0.25, 0.25, 0.25, 1.00)
    colors[imgui.Col.TitleBg]                = imgui.ImVec4(0.04, 0.04, 0.04, 1.00)
    colors[imgui.Col.TitleBgActive]          = imgui.ImVec4(0.04, 0.04, 0.04, 1.00)
    colors[imgui.Col.TitleBgCollapsed]       = imgui.ImVec4(0.04, 0.04, 0.04, 1.00)
    colors[imgui.Col.MenuBarBg]              = imgui.ImVec4(0.03, 0.03, 0.03, 1.00)
    colors[imgui.Col.ScrollbarBg]            = imgui.ImVec4(0.02, 0.02, 0.02, 1.00)
    colors[imgui.Col.ScrollbarGrab]          = imgui.ImVec4(0.15, 0.15, 0.15, 1.00)
    colors[imgui.Col.ScrollbarGrabHovered]   = imgui.ImVec4(0.25, 0.25, 0.25, 1.00)
    colors[imgui.Col.ScrollbarGrabActive]    = imgui.ImVec4(0.35, 0.35, 0.35, 1.00)
    colors[imgui.Col.CheckMark]              = imgui.ImVec4(0.95, 0.95, 0.95, 1.00)
    colors[imgui.Col.SliderGrab]             = imgui.ImVec4(0.20, 0.20, 0.20, 1.00)
    colors[imgui.Col.SliderGrabActive]       = imgui.ImVec4(0.35, 0.35, 0.35, 1.00)
    colors[imgui.Col.Button]                 = imgui.ImVec4(0.08, 0.08, 0.08, 1.00)
    colors[imgui.Col.ButtonHovered]          = imgui.ImVec4(0.15, 0.15, 0.15, 1.00)
    colors[imgui.Col.ButtonActive]           = imgui.ImVec4(0.25, 0.25, 0.25, 1.00)
    colors[imgui.Col.Header]                 = imgui.ImVec4(0.08, 0.08, 0.08, 1.00)
    colors[imgui.Col.HeaderHovered]          = imgui.ImVec4(0.15, 0.15, 0.15, 1.00)
    colors[imgui.Col.HeaderActive]           = imgui.ImVec4(0.25, 0.25, 0.25, 1.00)
    colors[imgui.Col.Separator]              = imgui.ImVec4(0.15, 0.15, 0.15, 1.00)
    colors[imgui.Col.SeparatorHovered]       = imgui.ImVec4(0.25, 0.25, 0.25, 1.00)
    colors[imgui.Col.SeparatorActive]        = imgui.ImVec4(0.35, 0.35, 0.35, 1.00)
    colors[imgui.Col.ResizeGrip]             = imgui.ImVec4(0.15, 0.15, 0.15, 0.50)
    colors[imgui.Col.ResizeGripHovered]      = imgui.ImVec4(0.25, 0.25, 0.25, 0.80)
    colors[imgui.Col.ResizeGripActive]       = imgui.ImVec4(0.35, 0.35, 0.35, 1.00)
    colors[imgui.Col.Tab]                    = imgui.ImVec4(0.05, 0.05, 0.05, 1.00)
    colors[imgui.Col.TabHovered]             = imgui.ImVec4(0.15, 0.15, 0.15, 1.00)
    colors[imgui.Col.TabActive]              = imgui.ImVec4(0.20, 0.20, 0.20, 1.00)
    colors[imgui.Col.TabUnfocused]           = imgui.ImVec4(0.02, 0.02, 0.02, 1.00)
    colors[imgui.Col.TabUnfocusedActive]     = imgui.ImVec4(0.05, 0.05, 0.05, 1.00)
    colors[imgui.Col.TextSelectedBg]         = imgui.ImVec4(0.30, 0.30, 0.30, 0.50)
    colors[imgui.Col.NavHighlight]           = imgui.ImVec4(0.40, 0.40, 0.40, 1.00)
    colors[imgui.Col.ModalWindowDimBg]       = imgui.ImVec4(0.00, 0.00, 0.00, 0.70)
end

imgui.OnInitialize(function ()
    DarkTheme()

    local atlas = imgui.GetIO().Fonts
    local font_path = getWorkingDirectory() .. "\\resource\\fonts\\Eagle-Sans-Bold.ttf"
    local cyr_ranges = atlas:GetGlyphRangesCyrillic()

    iconRanges = imgui.new.ImWchar[3](fa.min_range, fa.max_range, 0)

    local config16 = imgui.ImFontConfig()
    config16.MergeMode = true
    config16.PixelSnapH = true

    font = atlas:AddFontFromFileTTF(font_path, 18.0, nil, cyr_ranges)
    atlas:AddFontFromMemoryCompressedBase85TTF(fa.get_font_data_base85("solid"), 14.0, config16, iconRanges)

    local config20 = imgui.ImFontConfig()
    config20.MergeMode = true
    config20.PixelSnapH = true

    bigFont = atlas:AddFontFromFileTTF(font_path, 22.0, nil, cyr_ranges)
    atlas:AddFontFromMemoryCompressedBase85TTF(fa.get_font_data_base85("solid"), 17.0, config20, iconRanges)

    local iconConfig = imgui.ImFontConfig()
    iconConfig.PixelSnapH = true
    bigIcon = atlas:AddFontFromMemoryCompressedBase85TTF(fa.get_font_data_base85("solid"), 20.0, iconConfig, iconRanges)

    imgui.GetIO().IniFilename = nil
end)

imgui.CenterText = function (text)
    local width = imgui.GetWindowWidth()
    local calc = imgui.CalcTextSize(text)

    imgui.SetCursorPosX(width / 2 - calc.x / 2)
    imgui.Text(text)
end

imgui.CenterColumnText = function (text)
    imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
    imgui.SetCursorPosY(imgui.GetCursorPosY() + 10)

    imgui.Text(text)
end

local AnimButton = function (label, size)
    if not buttonAnims[label] then
        buttonAnims[label] = 0.0
    end

    local target = 0.0

    local cIdle = imgui.GetStyle().Colors[imgui.Col.Button]
    local cHover = imgui.GetStyle().Colors[imgui.Col.ButtonHovered]

    local t = buttonAnims[label]
    local r = cIdle.x + (cHover.x - cIdle.x) * t
    local g = cIdle.y + (cHover.y - cIdle.y) * t
    local b = cIdle.z + (cHover.z - cIdle.z) * t
    local a = cIdle.w + (cHover.w - cIdle.w) * t

    imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(r, g, b, a))
    imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(r, g, b, a))

    local clicked = imgui.Button(label, size or imgui.ImVec2(0, 0))

    imgui.PopStyleColor(2)

    if imgui.IsItemActive() then
        buttonAnims[label] = 1.0
    elseif imgui.IsItemHovered() then
        target = 1.0
    end

    local dt = imgui.GetIO().DeltaTime
    buttonAnims[label] = buttonAnims[label] + (target - buttonAnims[label]) * math.min(dt * 15.0, 1.0)

    return clicked
end

local RenderAnimated = function (id, isActive, windowAlpha, renderFunc)
    if not listAnims[id] then
        listAnims[id] = isActive and 1.0 or 0.0
    end

    local target = isActive and 1.0 or 0.0
    local dt = imgui.GetIO().DeltaTime

    listAnims[id] = listAnims[id] + (target - listAnims[id]) * math.min(dt * 12.0, 1.0)

    if listAnims[id] > 0.01 then
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, listAnims[id] * windowAlpha)

        local origX = imgui.GetCursorPosX()
        imgui.SetCursorPosX(origX + (1.0 - listAnims[id]) * 15.0)

        renderFunc()

        imgui.PopStyleVar()
    end
end

-- обрезает строку (cp1251) по ширине в пикселях, добавляя "..."
local fitText = function (str, maxW)
    if imgui.CalcTextSize(u8(str)).x <= maxW then return str end

    local lo, hi = 0, #str

    while lo < hi do
        local mid = math.ceil((lo + hi) / 2)

        if imgui.CalcTextSize(u8(str:sub(1, mid) .. "...")).x <= maxW then
            lo = mid
        else
            hi = mid - 1
        end
    end

    return str:sub(1, lo) .. "..."
end

local drawList = function (widthOne, widthTwo, widthThree, indexOne, indexTwo, ...)
    local min, max = imgui.GetItemRectMin(), imgui.GetItemRectMax()
    local dl = imgui.GetWindowDrawList()

    local x = { 0, widthOne * widthTwo, widthOne * widthThree }
    local t = {...}

    for i = indexOne, indexTwo do
        dl:AddLine(imgui.ImVec2(min.x + x[i], min.y), imgui.ImVec2(min.x + x[i], max.y), 0x20FFFFFF, 1.0)
    end

    for i = 1, #t do
        dl:AddText(imgui.ImVec2(min.x + x[i] + 8, min.y + 10), 0xFFFFFFFF, t[i])

        if config.ui.bools.boldText[0] then
            dl:AddText(imgui.ImVec2(min.x + x[i] + 8.7, min.y + 10), 0xFFFFFFFF, t[i])
        end
    end
end

local NavButton = function (label, index, activeVar)
    local isSelected = activeVar[0] == index

    if isSelected then
        imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(0.15, 0.15, 0.15, 1.0))
        imgui.PushStyleColor(imgui.Col.Text, imgui.ImVec4(1.0, 1.0, 1.0, 1.0))
    else
        imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(0.02, 0.02, 0.02, 0.0))
        imgui.PushStyleColor(imgui.Col.Text, imgui.ImVec4(0.5, 0.5, 0.5, 1.0))
    end

    if AnimButton(label .. "##nav_"..index, imgui.ImVec2(-1, 40)) then
        activeVar[0] = index
    end

    imgui.PopStyleColor(2)
end

local HandleWindowAlpha = function (bool_val, key)
    local speed = 8.0 * imgui.GetIO().DeltaTime

    if bool_val then
        ui[key] = math.min(1.0, ui[key] + speed)
    else
        ui[key] = math.max(0.0, ui[key] - speed)
    end

    imgui.ApplyMenuAlpha()

    return ui[key]
end

-- прозрачность меню: меняет только фон окон (текст и элементы остаются непрозрачными)
imgui.ApplyMenuAlpha = function ()
    local k = config.ui.nums.menuAlpha[0]
    local colors = imgui.GetStyle().Colors

    if not imgui.menuBase then
        imgui.menuBase = {}

        for _, name in ipairs({ "WindowBg", "ChildBg", "PopupBg", "TitleBg", "TitleBgActive", "TitleBgCollapsed" }) do
            local c = colors[imgui.Col[name]]

            imgui.menuBase[name] = { c.x, c.y, c.z, c.w }
        end
    end

    for name, base in pairs(imgui.menuBase) do
        colors[imgui.Col[name]] = imgui.ImVec4(base[1], base[2], base[3], base[4] * k)
    end
end

imgui.CheckboxHint = function (text, checkbox, hint, func)
    if imgui.Checkbox(text, checkbox) then
        func()
    end

    imgui.SameLine()

    imgui.TextDisabled("(?)")

    if imgui.IsItemHovered() then
        imgui.BeginTooltip()
        imgui.PushTextWrapPos(450)
        imgui.TextUnformatted(hint)
        imgui.PopTextWrapPos()
        imgui.EndTooltip()
    end

    imgui.Separator()
end

-- =========================================================
--                       КРАШ-ИНФОРМЕР
-- =========================================================
-- 1) ошибки Lua в окнах пишутся в config\Falcone-Helper-crash.log и выводятся в чат;
-- 2) пока игра работает, в файл-флаг раз в секунду пишется состояние (окна, вкладка, поиск, последняя команда).
--    Если флаг остался с прошлого раза - игра закрылась аварийно, и хелпер покажет, что происходило перед этим.
local crash = {
    file = getWorkingDirectory() .. "\\config\\Falcone-Helper-crash.log",
    flag = getWorkingDirectory() .. "\\config\\Falcone-Helper-session.flag",
    action = "", cmd = "", last = "", lastAt = 0
}

crash.write = function (path, text, mode)
    local f = io.open(path, mode or "ab")

    if f then
        f:write(text)
        f:close()
    end
end

crash.log = function (text)
    crash.write(crash.file, os.date("[%Y-%m-%d %H:%M:%S] ") .. text .. "\r\n")
end

crash.snapshot = function ()
    local open = {}

    for name, window in pairs(config.ui.window) do
        if window[0] then open[#open + 1] = name end
    end

    table.sort(open)

    return string.format("версия %s; открыты окна: %s; вкладка меню: %d; последнее окно: %s; поиск: \"%s\"; последняя команда: %s",
        tostring(thisScript().version), #open > 0 and table.concat(open, ",") or "нет", activeTab[0], tostring(crash.action),
        u8:decode(ffi.string(config.ui.search.description)), tostring(crash.cmd))
end

-- запись состояния в файл-флаг (не чаще раза в секунду и только при изменении)
crash.tick = function ()
    local now = os.clock()

    if now - crash.lastAt < 1.0 then return end

    crash.lastAt = now

    local snap = crash.snapshot()

    if snap ~= crash.last then
        crash.last = snap
        crash.write(crash.flag, snap, "wb")
    end
end

-- при старте: остался ли флаг от аварийно завершённого сеанса
crash.check = function ()
    local f = io.open(crash.flag, "rb")

    if not f then return end

    local content = f:read("*a") or ""
    f:close()

    os.remove(crash.flag)

    if #content > 0 then
        crash.log("Предыдущий сеанс завершился аварийно. Состояние перед этим: " .. content)

        sendHelperMessage("Прошлый сеанс игры завершился аварийно. Последнее состояние: " .. content)
        sendHelperMessage("Подробности в файле moonloader\\config\\Falcone-Helper-crash.log (команда /fhcrash)")
    end
end

crash.clean = function ()
    os.remove(crash.flag)
end

crash.wrap = function (fn)
    return function (...)
        local a1, a2, a3 = ...

        local ok, err = xpcall(function ()
            return fn(a1, a2, a3)
        end, function (e)
            return debug.traceback(tostring(e), 2)
        end)

        if not ok then
            crash.log("Ошибка Lua в окне \"" .. tostring(crash.action) .. "\": " .. err .. " | " .. crash.snapshot())

            sampAddChatMessage("[Falcone Helper]: Ошибка в окне \"" .. tostring(crash.action) .. "\": " .. tostring(err):match("^[^\n]+") .. " (полный текст: /fhcrash)", 0xFFFF6B6B)

            error(err, 0)
        end
    end
end

-- запоминаем, какое окно рисуется (последнее перед сбоем)
do
    local origBegin = imgui.Begin

    imgui.Begin = function (name, ...)
        crash.action = name

        return origBegin(name, ...)
    end

    local origOnFrame = imgui.OnFrame

    imgui.OnFrame = function (...)
        local args = { ... }
        local n = select("#", ...)

        for i = 2, n do
            if type(args[i]) == "function" then args[i] = crash.wrap(args[i]) end
        end

        return origOnFrame(unpack(args, 1, n))
    end
end

-- переключатель: включён - зелёный, выключен - красный
imgui.ToggleSwitch = function (id, ptr)
    local p = imgui.GetCursorScreenPos()
    local h = imgui.GetFrameHeight()
    local w = h * 1.9
    local changed = false

    imgui.InvisibleButton(id, imgui.ImVec2(w, h))

    if imgui.IsItemClicked() then
        ptr[0] = not ptr[0]
        changed = true
    end

    local col = ptr[0] and imgui.ImVec4(0.18, 0.70, 0.30, 1.0) or imgui.ImVec4(0.82, 0.22, 0.22, 1.0)

    if imgui.IsItemHovered() then
        col = imgui.ImVec4(math.min(col.x + 0.08, 1), math.min(col.y + 0.08, 1), math.min(col.z + 0.08, 1), 1.0)
    end

    local dl = imgui.GetWindowDrawList()

    dl:AddRectFilled(p, imgui.ImVec2(p.x + w, p.y + h), imgui.GetColorU32Vec4(col), h * 0.5)
    dl:AddCircleFilled(imgui.ImVec2(ptr[0] and (p.x + w - h * 0.5) or (p.x + h * 0.5), p.y + h * 0.5), h * 0.5 - 2.5, 0xFFFFFFFF, 20)

    return changed
end

imgui.CheckboxRedact = function ()
    imgui.CheckboxHint(u8("Режим редактирования"), config.ui.bools.redactMode, u8("Включите этот режим, чтобы редактировать законодательство"), function ()
        loadConfig()
        saveConfig()
    end)
end

local showNotification = (function ()
    local notif = {
        show = false, text = "", timer = 0, duration = 3.0, alpha = 0.0, type = "success",
        types = {
            ["success"] = { icon = fa["CHECK"], color = 0xFF71C743 },
            ["info"]    = { icon = fa["INFO"],  color = 0xFFE69138 },
            ["error"]   = { icon = fa["XMARK"], color = 0xFF3838E6 }
        }
    }

    imgui.OnFrame(function() return notif.show or notif.alpha > 0.001 end, function(self)
        self.HideCursor = true

        local dt = imgui.GetIO().DeltaTime
        local target = (notif.show and os.clock() < notif.timer) and 1.0 or 0.0

        notif.alpha = notif.alpha + (target - notif.alpha) * math.min(dt * 5.0, 1.0)

        if notif.alpha < 0.005 and not notif.show then
            notif.alpha = 0.0
        end

        imgui.PushFont(bigFont)
        local minW, fixedH = 320.0, 55.0

        local singleLineSize = imgui.CalcTextSize(notif.text, nil, false, 0.0)
        local realTextW = singleLineSize.x
        local realTextH = singleLineSize.y

        local w = math.max(minW, realTextW + 75.0)
        local h = fixedH

        local ds = imgui.GetIO().DisplaySize
        local posX = (ds.x - w) / 2
        local posY = ds.y - ((h + 55.0) * notif.alpha) + (25.0 * (1.0 - notif.alpha))
        local cur = notif.types[notif.type]

        imgui.SetNextWindowPos(imgui.ImVec2(posX, posY), imgui.Cond.Always)
        imgui.SetNextWindowSize(imgui.ImVec2(w, h), imgui.Cond.Always)

        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, notif.alpha)
        imgui.PushStyleVarFloat(imgui.StyleVar.WindowRounding, 8.0)
        imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(0, 0))
        imgui.PushStyleColor(imgui.Col.WindowBg, imgui.ImVec4(0.06, 0.06, 0.06, 0.95 * config.ui.nums.menuAlpha[0]))

        if imgui.Begin("##NotificationWindow", _, imgui.WindowFlags.NoDecoration + imgui.WindowFlags.NoInputs + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoSavedSettings) then
            local dl = imgui.GetWindowDrawList()
            local p, s = imgui.GetWindowPos(), imgui.GetWindowSize()
            local centerY = p.y + (s.y / 2)
            local iconSize = imgui.CalcTextSize(cur.icon)

            dl:AddCircleFilled(imgui.ImVec2(p.x + 25, centerY), 12.0, cur.color)
            dl:AddText(imgui.ImVec2(p.x + (notif.type == "info" and 26 or 25) - iconSize.x / 2, centerY - iconSize.y / 2), 0xFFFFFFFF, cur.icon)
            dl:PushClipRect(imgui.ImVec2(p.x + s.x - 4.0, p.y), imgui.ImVec2(p.x + s.x, p.y + s.y), true)
            dl:AddRectFilled(p, imgui.ImVec2(p.x + s.x, p.y + s.y), cur.color, 8.0)
            dl:PopClipRect()

            local textY = ((s.y - realTextH) / 2)

            imgui.SetCursorPos(imgui.ImVec2(50, textY))
            imgui.TextUnformatted(notif.text)

            imgui.End()
        end
        imgui.PopFont()

        imgui.PopStyleColor(1)
        imgui.PopStyleVar(3)
    end)

    return function (nType, text)
        if not config.ui.bools.notifications[0] then return end

        notif.text = u8(text)
        notif.type = nType
        notif.duration = 3.0
        notif.timer = os.clock() + notif.duration
        notif.show = true
    end
end)()

-- уведомление на экране + сообщение в чат/консоль
local notify = function (nType, text)
    showNotification(nType, text)
    sendHelperMessage(text)
end

local OfferMenu = (function ()
    local offer = {
        show = false,
        alpha = 0,
        title = "",
        subtitle = "",
        onAccept = nil,
        onDecline = nil,
        onTime = nil,
        timer = 0,
        bindAccept = {},
        bindDecline = {}
    }

    imgui.OnFrame(function() return offer.show or offer.alpha > 0.001 end, function(self)
        self.HideCursor = true

        if offer.show and os.clock() > offer.timer then
            if offer.onTime then offer.onTime() end
            offerActive = false
            offer.show = false
        end

        local targetAlpha = offer.show and 1.0 or 0.0
        offer.alpha = offer.alpha + (targetAlpha - offer.alpha) * math.min(imgui.GetIO().DeltaTime * 12.0, 1.0)

        imgui.PushFont(font)

        local titleW = imgui.CalcTextSize(u8(offer.title)).x
        local subW = imgui.CalcTextSize(u8(offer.subtitle)).x
        local contentW = math.max(titleW, subW)

        local width = math.max(360.0, 64.0 + contentW + 20.0)
        local btnWidth = (width - 36.0) / 2
        local height = 110.0

        local posX = (imgui.GetIO().DisplaySize.x - width) / 2
        local posY = imgui.GetIO().DisplaySize.y * 0.825 - 45.0 * offer.alpha

        imgui.SetNextWindowPos(imgui.ImVec2(posX, posY), imgui.Cond.Always)
        imgui.SetNextWindowSize(imgui.ImVec2(width, height), imgui.Cond.Always)

        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, offer.alpha)
        imgui.PushStyleVarFloat(imgui.StyleVar.WindowRounding, 10.0)
        imgui.PushStyleColor(imgui.Col.WindowBg, imgui.ImVec4(0.06, 0.06, 0.06, 0.9 * config.ui.nums.menuAlpha[0]))

        if imgui.Begin(u8("Предложение"), _, imgui.WindowFlags.NoDecoration + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoSavedSettings) then
            local dl, p = imgui.GetWindowDrawList(), imgui.GetWindowPos()

            imgui.PushFont(bigIcon)
            local iconUser = fa.USER
            local iconSize = imgui.CalcTextSize(iconUser)

            dl:AddRectFilled(imgui.ImVec2(p.x + 12, p.y + 12), imgui.ImVec2(p.x + 52, p.y + 52), 0xFFFFFFFF, 8.0)
            dl:AddText(imgui.ImVec2(p.x + 32 - iconSize.x / 2, p.y + 32 - iconSize.y / 2), 0xFF000000, iconUser)
            imgui.PopFont()

            local progress = offer.show and math.max(0.0, math.min(1.0, (offer.timer - os.clock()) / 10.0)) or 0.0

            dl:AddRectFilled(
                imgui.ImVec2(p.x + 12, p.y + 62),
                imgui.ImVec2(p.x + 12 + (width - 24) * progress, p.y + 64),
                0xFF421CE1
            )

            imgui.SetCursorPos(imgui.ImVec2(64, 15))
            imgui.TextColored(imgui.ImVec4(1, 1, 1, 0.95), u8(offer.title))
            imgui.SetCursorPos(imgui.ImVec2(64, 31))
            imgui.TextColored(imgui.ImVec4(0.65, 0.65, 0.65, 1.0), u8(offer.subtitle))

            local drawButton = function (x, key, text, bgCol, keyCol)
                local btnHeight = 26.0
                local keySize, textSize = imgui.CalcTextSize(key), imgui.CalcTextSize(text)
                local keyBoxWidth = math.max(28.0, keySize.x + 16.0)

                dl:AddRectFilled(imgui.ImVec2(x, p.y + 72), imgui.ImVec2(x + btnWidth, p.y + 72 + btnHeight), bgCol, 6.0)
                dl:AddRectFilled(imgui.ImVec2(x, p.y + 72), imgui.ImVec2(x + keyBoxWidth, p.y + 72 + btnHeight), keyCol, 6.0)

                dl:AddText(imgui.ImVec2(x + (keyBoxWidth - keySize.x) / 2, p.y + 72 + (btnHeight - keySize.y) / 2), 0xFFFFFFFF, key)
                dl:AddText(imgui.ImVec2(x + keyBoxWidth + 10, p.y + 72 + (btnHeight - textSize.y) / 2), 0xDDFFFFFF, text)
            end

            drawButton(p.x + 12, keyNames(offer.bindAccept), u8("Принять"), 0x505AC832, 0xD05AC832)
            drawButton(p.x + 24 + btnWidth, keyNames(offer.bindDecline), u8("Отказаться"), 0x50421CE1, 0xD0421CE1)

            imgui.End()
        end

        imgui.PopStyleColor(1)
        imgui.PopStyleVar(2)
        imgui.PopFont()
    end)

    return {
        show = function (title, subtitle, bindA, bindD, onA, onD, onT)
            offer.title, offer.subtitle = title, subtitle
            offer.bindAccept, offer.bindDecline = bindA, bindD
            offer.onAccept, offer.onDecline, offer.onTime = onA, onD, onT
            offer.timer = os.clock() + 10
            offer.show = true
        end,

        triggerAccept = function ()
            if offer.show and offer.alpha > 0.5 then
                if offer.onAccept then offer.onAccept() end
                offerActive = false
                offer.show = false
            end
        end,

        triggerDecline = function ()
            if offer.show and offer.alpha > 0.5 then
                if offer.onDecline then offer.onDecline() end
                offerActive = false
                offer.show = false
            end
        end
    }
end)()

local showHotkey = function (key, text)
    if hotkey.ShowHotKey(key) then
        binds[key] = encodeJson(hotkey.GetHotKey(key))

        saveConfig()
    end

    imgui.SameLine()

    imgui.SetCursorPosX(imgui.GetCursorPosX() - 2.5)
    imgui.Text(u8("- " .. text))

    imgui.Separator()
end

-- =========================================================
--        ПОГОНЯ + МАСКА: окна на экране (imgui, стиль хелпера)
-- =========================================================
local HC = {
    WHT = { 0.95, 0.95, 0.95, 1.0 },
    GRN = { 0.24, 0.86, 0.52, 1.0 },
    RED = { 1.00, 0.30, 0.30, 1.0 },
    YEL = { 1.00, 0.76, 0.03, 1.0 },
    GRY = { 0.60, 0.63, 0.70, 1.0 }
}

local hcVec = function (c, a)
    return imgui.ImVec4(c[1], c[2], c[3], (a or 1.0) * c[4])
end

local icon = function (name, fallback)
    local ok, v = pcall(function () return fa[name] or fa[fallback or ""] end)

    return (ok and v) or ""
end

-- иконка + текст (если иконки нет - просто текст)
local withIcon = function (name, text)
    local glyph = icon(name)

    return (#glyph > 0) and (glyph .. "  " .. text) or text
end

local uiScale = function ()
    return config.ui.nums.fontScale[0]
end

local gamePaused = function ()
    if isGamePaused then
        local ok, paused = pcall(isGamePaused)

        return ok and paused or false
    end

    return false
end

local maskLimitSec = function ()
    if mask.eternal then return 0, true end
    if mask.limit then return mask.limit, false end

    return config.ui.nums.maskMinutes[0] * 60, false
end

local function maskOnById(id)
    if not id or id < 0 then return false end
    if not sampIsPlayerConnected(id) then
        local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
        if id ~= myId then return false end
    end
    local pColor = sampGetPlayerColor(id)
    local alpha = bit.band(bit.rshift(pColor, 24), 0xFF)
    -- у игрока в маске прозрачность цвета 0..1 (у обычных - от 0x15 и выше)
    return pColor == 0 or alpha <= 4
end

-- игрок в форме: цвет ника совпадает с запомненным цветом формы (RGB без прозрачности)
mask.inUniform = function ()
    local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)

    if not myId then return false end

    return bit.band(sampGetPlayerColor(myId), 0xFFFFFF) == config.ui.nums.uniformColor[0]
end

-- обновление расстояния и статуса "следует"
local function updateFollow()
    chase.dist = nil
    if chase.id >= 0 and sampIsPlayerConnected(chase.id) then
        local ok, ped = sampGetCharHandleBySampPlayerId(chase.id)
        if ok then
            local mx, my, mz = getCharCoordinates(PLAYER_PED)
            local tx, ty, tz = getCharCoordinates(ped)
            chase.dist = getDistanceBetweenCoords3d(mx, my, mz, tx, ty, tz)
        end
    end
    if chase.gotome and (not chase.cuffed or not chase.dist or chase.dist > 20) then
        chase.gotome = false
    end
end

-- универсальная панель: заголовок, строки со значками, прогресс, горячие клавиши
local HUD_PAD, HUD_HEAD, HUD_ROW = 8, 28, 20

local renderHud = function (st, cfg, edit, visible, spec, player)
    local now = os.clock()
    local dt = math.min(now - st.last, 0.1)
    st.last = now

    if visible then st.a = math.min(1, st.a + dt * 4)
    else st.a = math.max(0, st.a - dt * 4) end

    if st.a <= 0.01 or not spec then return end

    local e = st.a * st.a * (3 - 2 * st.a)
    player.HideCursor = not edit.enabled

    local u32 = function (r, g, b, al)
        return imgui.GetColorU32Vec4(imgui.ImVec4(r, g, b, al * e))
    end

    imgui.PushFont(font)

    local need = 220
    for _, r in ipairs(spec.rows) do
        local w = HUD_PAD + 24 + imgui.CalcTextSize(u8(r[2])).x + 24 + imgui.CalcTextSize(u8(r[3])).x + HUD_PAD
        if w > need then need = w end
    end
    if spec.keys then
        for _, k in ipairs(spec.keys) do
            local w = HUD_PAD + imgui.CalcTextSize(u8(k[1])).x + 16 + 10 + imgui.CalcTextSize(u8(k[2])).x + HUD_PAD
            if w > need then need = w end
        end
    end
    if need > st.W then st.W = need end   -- только растет: панель не "дергается"

    local W = st.W
    local rowsH = #spec.rows * HUD_ROW
    local H = HUD_PAD + HUD_HEAD + 4 + rowsH + (spec.progress and 12 or 0) + (spec.keys and (22 + #spec.keys * 21) or 0) + HUD_PAD

    imgui.SetNextWindowSize(imgui.ImVec2(W, H), imgui.Cond.Always)

    if not edit.enabled then
        imgui.SetNextWindowPos(imgui.ImVec2(cfg.x + (1 - e) * 40, cfg.y), imgui.Cond.Always)
    end

    local flags = imgui.WindowFlags.NoDecoration + imgui.WindowFlags.NoSavedSettings + imgui.WindowFlags.NoFocusOnAppearing + imgui.WindowFlags.NoNav

    if not edit.enabled then
        flags = flags + imgui.WindowFlags.NoInputs + imgui.WindowFlags.NoMove
    end

    imgui.ApplyMenuAlpha()
    imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, e)

    if imgui.Begin("##hud_" .. spec.id, nil, flags) then
        local dl = imgui.GetWindowDrawList()
        local p = imgui.GetWindowPos()

        if edit.enabled then cfg.x, cfg.y = p.x, p.y end

        -- заголовок
        local dot = spec.dotCol or HC.GRY
        local pulse = spec.pulse and (0.65 + 0.35 * math.sin(os.clock() * 5)) or 1.0
        dl:AddCircleFilled(imgui.ImVec2(p.x + HUD_PAD + 5, p.y + HUD_PAD + 9), 4, u32(dot[1], dot[2], dot[3], pulse), 14)

        imgui.PushFont(bigFont)
        imgui.SetCursorPos(imgui.ImVec2(HUD_PAD + 18, HUD_PAD - 1))
        imgui.Text(u8(spec.title))
        imgui.PopFont()

        local bcol = spec.badgeCol or HC.GRY
        local bw = imgui.CalcTextSize(u8(spec.badge)).x
        imgui.SetCursorPos(imgui.ImVec2(W - HUD_PAD - bw, HUD_PAD + 2))
        imgui.TextColored(hcVec(bcol), u8(spec.badge))

        local ly = p.y + HUD_PAD + HUD_HEAD - 3
        dl:AddLine(imgui.ImVec2(p.x + HUD_PAD, ly), imgui.ImVec2(p.x + W - HUD_PAD, ly), u32(1, 1, 1, 0.12), 1.0)

        -- строки
        local ry = HUD_PAD + HUD_HEAD + 1
        for i, r in ipairs(spec.rows) do
            local y = ry + (i - 1) * HUD_ROW

            if i % 2 == 0 then
                dl:AddRectFilled(imgui.ImVec2(p.x + 4, p.y + y), imgui.ImVec2(p.x + W - 4, p.y + y + HUD_ROW), u32(1, 1, 1, 0.04), 4)
            end

            imgui.SetCursorPos(imgui.ImVec2(HUD_PAD, y + 2))
            imgui.TextColored(hcVec(HC.GRY), r[1])

            imgui.SetCursorPos(imgui.ImVec2(HUD_PAD + 24, y + 2))
            imgui.TextColored(hcVec(HC.GRY), u8(r[2]))

            local vw = imgui.CalcTextSize(u8(r[3])).x
            imgui.SetCursorPos(imgui.ImVec2(W - HUD_PAD - vw, y + 2))
            imgui.TextColored(hcVec(r[4]), u8(r[3]))
        end

        local ky = ry + rowsH + 3

        -- полоса прогресса (сколько осталось)
        if spec.progress then
            local c = spec.progress.col
            local bx1, bx2 = p.x + HUD_PAD, p.x + W - HUD_PAD
            local by = p.y + ky

            dl:AddRectFilled(imgui.ImVec2(bx1, by), imgui.ImVec2(bx2, by + 5), u32(1, 1, 1, 0.10), 2)
            dl:AddRectFilled(imgui.ImVec2(bx1, by), imgui.ImVec2(bx1 + (bx2 - bx1) * spec.progress.frac, by + 5), u32(c[1], c[2], c[3], 1), 2)

            ky = ky + 12
        end

        -- горячие клавиши
        if spec.keys then
            dl:AddLine(imgui.ImVec2(p.x + HUD_PAD, p.y + ky), imgui.ImVec2(p.x + W - HUD_PAD, p.y + ky), u32(1, 1, 1, 0.12), 1.0)

            imgui.SetCursorPos(imgui.ImVec2(HUD_PAD, ky + 3))
            imgui.TextColored(hcVec(HC.GRY), u8("ГОРЯЧИЕ КЛАВИШИ"))

            ky = ky + 22

            for i, k in ipairs(spec.keys) do
                local cy = ky + (i - 1) * 21
                local kt = u8(k[1])
                local kw = imgui.CalcTextSize(kt).x + 16
                local a1 = imgui.ImVec2(p.x + HUD_PAD, p.y + cy)
                local a2 = imgui.ImVec2(p.x + HUD_PAD + kw, p.y + cy + 19)

                dl:AddRectFilled(a1, a2, u32(0.15, 0.15, 0.15, 1), 4)
                dl:AddRect(a1, a2, u32(1, 1, 1, 0.25), 4)

                imgui.SetCursorPos(imgui.ImVec2(HUD_PAD + 8, cy + 1))
                imgui.TextColored(hcVec(HC.GRN), kt)

                imgui.SetCursorPos(imgui.ImVec2(HUD_PAD + kw + 10, cy + 1))
                imgui.Text(u8(k[2]))
            end
        end

        imgui.End()
    end

    imgui.PopStyleVar()
    imgui.PopFont()
end

-- ---------- окно погони ----------
local buildChaseSpec = function ()
    local rows = {}
    local interior = false

    if editMode.enabled and not chase.active then
        rows = {
            { icon("USER"),                    "Игрок",      "Name_Surname [123]", HC.WHT },
            { icon("CIRCLE_INFO", "INFO"),     "Статус",     "Активна",            HC.GRN },
            { icon("MASK"),                    "Маска",      "НЕТ",                HC.GRN },
            { icon("CLOCK"),                   "Таймер /z",  "05:00",              HC.GRN },
            { icon("LOCK"),                    "Наручники",  "Скован",             HC.GRN },
            { icon("PERSON_WALKING", "USER"),  "Следует",    "Следует (3 м)",      HC.GRN },
        }
    else
        if chase.active then
            updateFollow()
            local ok = sampIsPlayerConnected(chase.id) and sampGetCharHandleBySampPlayerId(chase.id)
            if ok and chase.status == "В ИНТЕРЬЕРЕ!" then chase.status = "Активна" end
        end
        interior = chase.active and chase.status == "В ИНТЕРЬЕРЕ!"

        local currentTime = os.time()
        local zText, zCol = "Нет", HC.GRY
        if chase.z_expiry > 0 and chase.name == chase.z_name then
            local timeLeft = chase.z_expiry - currentTime
            if timeLeft > 0 then
                zText = string.format("%02d:%02d", math.floor(timeLeft / 60), timeLeft % 60)
                zCol = HC.GRN
            else
                zText, zCol = "СПАЛА!", HC.RED
            end
        end

        local maskText, maskCol = "Игрок оффлайн", HC.GRY
        if sampIsPlayerConnected(chase.id) then
            if chase.maskUnknown then
                maskText, maskCol = "Вне зоны видимости", HC.GRY
            elseif chase.maskOn then
                maskText, maskCol = "НАДЕТА", HC.RED
                if chase.maskSince then
                    maskText = "НАДЕТА " .. fmtTime(os.time() - chase.maskSince)
                end
            else
                maskText, maskCol = "НЕТ", HC.GRN
            end
        end

        local stCol = HC.GRN
        if chase.status == "В ИНТЕРЬЕРЕ!" then stCol = HC.RED
        elseif not chase.active then stCol = HC.GRY end

        local cuffText, cuffCol = "Не скован", HC.YEL
        if chase.cuffed then cuffText, cuffCol = "Скован", HC.GRN end

        local folText, folCol = "Не следует", HC.YEL
        if chase.gotome and chase.dist then
            folText = string.format("Следует (%d м)", math.floor(chase.dist))
            folCol = HC.GRN
        elseif not chase.cuffed then
            folText, folCol = "Нет (не скован)", HC.GRY
        end

        local nm = (chase.name ~= "") and string.format("%s [%d]", chase.name, chase.id) or "-"
        rows = {
            { icon("USER"),                   "Игрок",     nm,                                         HC.WHT },
            { icon("CIRCLE_INFO", "INFO"),    "Статус",    chase.status ~= "" and chase.status or "-", stCol },
            { icon("MASK"),                   "Маска",     maskText,                                   maskCol },
            { icon("CLOCK"),                  "Таймер /z", zText,                                      zCol },
            { icon("LOCK"),                   "Наручники", cuffText,                                   cuffCol },
            { icon("PERSON_WALKING", "USER"), "Следует",   folText,                                    folCol },
        }
    end

    local keys = {
        { getKeyName(chaseCfg.bindKey),   "Кинуть /z" },
        { getKeyName(chaseCfg.pullKey),   "Выкинуть (/pull)" },
        { getKeyName(chaseCfg.cuffKey),   chase.cuffed and "Снять наручники" or "/cuff" },
        { getKeyName(chaseCfg.gotomeKey), chase.gotome and "Перестать вести" or "/gotome" },
    }

    if chaseCfg.binds then
        for i = 1, math.min(#chaseCfg.binds, 3) do
            local bind = chaseCfg.binds[i]
            if bind.key and bind.cmd then
                local shortCmd = bind.cmd
                if #shortCmd > 22 then shortCmd = shortCmd:sub(1, 22) .. "..." end
                table.insert(keys, { getKeyName(bind.key), shortCmd })
            end
        end
        if #chaseCfg.binds > 3 then table.insert(keys, { "...", "еще бинды: /chasebinds" }) end
    end

    return {
        id = "chase",
        title = "ПОГОНЯ",
        badge = editMode.enabled and "ПРАВКА" or (chase.active and "АКТИВНА" or "ЗАВЕРШЕНА"),
        badgeCol = editMode.enabled and HC.YEL or (chase.active and HC.GRN or HC.GRY),
        dotCol = interior and HC.RED or (chase.active and HC.GRN or HC.GRY),
        pulse = chase.active,
        rows = rows,
        keys = config.ui.bools.chaseKeysHud[0] and keys or nil
    }
end

local chaseHudVisible = function ()
    return editMode.enabled or (config.ui.bools.chaseHud[0] and (chase.active or (os.clock() - chase.endAt < 1.5)))
end

imgui.OnFrame(function () return chaseHudVisible() or anim.a > 0.01 end, function (player)
    renderHud(anim, chaseCfg, editMode, chaseHudVisible(), buildChaseSpec(), player)
end)

-- ---------- окно маски ----------
local buildMaskSpec = function ()
    local limit, eternal = maskLimitSec()
    local rows, progress = {}, nil

    if maskEdit.enabled and not mask.on then
        rows = {
            { icon("MASK"),                  "Маска",      "Надета", HC.GRN },
            { icon("HOURGLASS_HALF", "CLOCK"), "Осталось", "27:45",  HC.GRN },
        }
        progress = { frac = 0.93, col = HC.GRN }
    else
        local elapsed = os.time() - mask.since

        rows[#rows + 1] = { icon("MASK"), "Маска", mask.on and "Надета" or "Не надета", mask.on and HC.GRN or HC.GRY }

        if mask.on and eternal then
            rows[#rows + 1] = { icon("HOURGLASS_HALF", "CLOCK"), "Осталось", "До смерти", HC.GRN }
        elseif limit > 0 and mask.on then
            local remain = limit - elapsed
            local col = remain > 60 and HC.GRN or HC.RED

            rows[#rows + 1] = { icon("HOURGLASS_HALF", "CLOCK"), "Осталось", remain > 0 and fmtTime(remain) or "ИСТЕКЛА", col }
            progress = { frac = math.max(0, math.min(1, remain / limit)), col = col }
        end
    end

    return {
        id = "mask",
        title = "МАСКА",
        badge = maskEdit.enabled and "ПРАВКА" or (mask.on and "НАДЕТА" or "НЕТ"),
        badgeCol = maskEdit.enabled and HC.YEL or (mask.on and HC.GRN or HC.GRY),
        dotCol = mask.on and HC.GRN or HC.GRY,
        pulse = mask.on,
        rows = rows,
        progress = progress
    }
end

local maskHudVisible = function ()
    return maskEdit.enabled or (config.ui.bools.maskHud[0] and (mask.on or config.ui.bools.maskHudAlways[0] or (os.clock() - mask.endAt < 1.5)))
end

imgui.OnFrame(function () return maskHudVisible() or manim.a > 0.01 end, function (player)
    renderHud(manim, maskCfg, maskEdit, maskHudVisible(), buildMaskSpec(), player)
end)

local function stopChase()
    chase.active = false
    chase.gotome = false
    chase.lostAt = nil
    chase.status = "Завершена"
    chase.endAt = os.clock()
end

local function getPlayerIdByName(nick)
    for i = 0, 1000 do
        if sampIsPlayerConnected(i) then
            if sampGetPlayerNickname(i) == nick then return i end
        end
    end
    return -1
end

-- сообщения сервера для ChaseTracker (text уже без цветовых кодов)
-- строка обычного чата игроков ("Ник[12]: текст"): на неё погоня не реагирует
local function isPlayerChat(t)
    return t:find("[%w]+_[%w_]+%[%d+%]:") ~= nil or t:find("^%s*[%w]+_[%w_]+:") ~= nil
end

local function chaseOnMessage(cleanText)
    if isPlayerChat(cleanText) then return end

    if chaseDebug and chase.active and ((chase.name ~= "" and cleanText:find(chase.name, 1, true)) or cleanText:find("[Пп]огон") or cleanText:find("[Пп]реследов")) then
        sendHelperMessage("[погоня] " .. cleanText)
    end

    if cleanText:find("Вы успешно начали погоню за игроком") then
        local name, id = cleanText:match("игроком%s+(.+)%s+%[ID:%s*(%d+)%]")
        if name and id then
            chase.active = true
            chase.name = name
            chase.id = tonumber(id)
            chase.status = "Активна"
            chase.cuffed = false
            chase.gotome = false
            chase.dist = nil
            chase.lostAt = nil
            chase.maskOn = false
            chase.maskSince = nil
            anim.W = 0
        end
    end

    if cleanText:find("Вы успешно пометили игрока") and cleanText:find("течение") then
        local name = cleanText:match("пометили игрока%s+(.+)%.%s+Если")
        local minutes = cleanText:match("течение%s+(%d+)%s+минут")

        if name and minutes then
            local mins = tonumber(minutes)
            chase.z_expiry = os.time() + (mins * 60)
            chase.z_name = name
        end
    end

    if cleanText:find("сковал%(а%)") then
        local targetName = cleanText:match("сковал%(а%)%s+([%w_]+)")
        if targetName and chase.name ~= "" and targetName == chase.name then
            chase.cuffed = true
        end

        local myName = sampGetPlayerNickname(select(2, sampGetPlayerIdByCharHandle(PLAYER_PED)))
        if cleanText:find("^" .. myName) then
            if targetName then
                local targetId = getPlayerIdByName(targetName)
                if targetId ~= -1 then
                    lua_thread.create(function()
                        wait(500)
                        sampProcessChatInput("/gotome " .. targetId)
                        if targetName == chase.name then chase.gotome = true end
                    end)
                end
            end
        end
    end

    if (cleanText:find("снял%(а%) наручники") or cleanText:find("расковал%(а%)"))
        and chase.name ~= "" and cleanText:find(chase.name, 1, true) then
        chase.cuffed = false
        chase.gotome = false
    end

    if cleanText:find("Игрок возможно зашел в интерьер") then
        if chase.active then chase.status = "В ИНТЕРЬЕРЕ!" end
    end

    if cleanText:find("Игрок снова обнаружен") and cleanText:find("Погоня продолжается") then
        if chase.active then chase.status = "Активна" end
    end

    if cleanText:find("Преследование за .* было приостановлено") then
        local name = cleanText:match("Преследование за (.*) было приостановлено")
        if name and (name == chase.name or chase.name == "") then stopChase() end
    end

    if chase.active and chase.name ~= "" and cleanText:find(chase.name, 1, true)
        and (cleanText:find("в КПЗ") or cleanText:find("арестован")) then
        stopChase()
        sampAddChatMessage("[Falcone Helper] Преступник посажен. Погоня окончена.", 0x00FF00)
    end

    if chase.active and chase.name ~= "" and cleanText:find(chase.name, 1, true)
        and (cleanText:find("[Пп]огоня.*заверш") or cleanText:find("[Пп]огоня.*оконч")
          or cleanText:find("[Пп]реследование.*заверш") or cleanText:find("[Пп]реследование.*оконч")) then
        stopChase()
    end

    -- "Преследование за <ник> было прекращено / приостановлено / ..." (любая причина)
    if chase.active and cleanText:find("^Преследование за") and (cleanText:find("прекращен") or cleanText:find("приостановлен")
        or cleanText:find("завершен") or cleanText:find("окончен")) then
        local name = cleanText:match("^Преследование за (.-) был")

        if not name or chase.name == "" or name == chase.name then
            stopChase()
        end
    end

    -- любое сообщение с именем преследуемого и словом о конце погони
    if chase.active and chase.name ~= "" and cleanText:find(chase.name, 1, true) then
        for _, word in ipairs({ "прекращ", "приостанов", "потерян", "скрылся", "сбежал", "посажен", "убит", "погиб" }) do
            if cleanText:find(word, 1, true) then
                stopChase()
                break
            end
        end
    end
end

-- сколько времени на преследуемом надета маска
local function trackTargetMask()
    chase.maskUnknown = false

    if chase.active and chase.id >= 0 and sampIsPlayerConnected(chase.id) then
        local on = maskOnById(chase.id)
        if on and not chase.maskOn then chase.maskSince = os.time() end
        if not on then chase.maskSince = nil end
        chase.maskOn = on
    else
        chase.maskOn = false
        chase.maskSince = nil
    end
end

local chaseKeyNames = { "bindKey", "pullKey", "cuffKey", "gotomeKey" }
local chaseKeyLabels = { "/z", "/pull", "/cuff", "/gotome" }

local function chaseTick()
    if config.ui.window.chaseBinds[0] and chaseUi.isWaitingKey then
        for k = 1, 255 do
            if wasKeyPressed(k) and k ~= 1 then
                chaseUi.currentKey = k
                chaseUi.isWaitingKey = false
                break
            end
        end
    end

    if keyWait.mode > 0 then
        for k = 1, 255 do
            if wasKeyPressed(k) and k ~= 1 and k ~= 2 then
                if k == 27 then
                    sendHelperMessage("Выбор клавиши отменён.")
                else
                    chaseCfg[chaseKeyNames[keyWait.mode]] = k
                    sendHelperMessage(string.format("Клавиша %s: {00FF00}%s", chaseKeyLabels[keyWait.mode], getKeyName(k)))
                    saveConfig()
                end
                keyWait.mode = 0
                break
            end
        end
    end

    trackTargetMask()

    -- страховка: если преследуемый вышел с сервера / сменился ID, погоня закрывается сама
    if chase.active and chase.id >= 0 then
        local alive = sampIsPlayerConnected(chase.id) and sampGetPlayerNickname(chase.id) == chase.name
        if alive then
            chase.lostAt = nil
        else
            chase.lostAt = chase.lostAt or os.clock()
            if os.clock() - chase.lostAt > 3 then
                stopChase()
                sampAddChatMessage("[Falcone Helper] Игрок покинул сервер. Погоня окончена.", 0xAAAAAA)
            end
        end
    end

    if chase.active and not editMode.enabled and keyWait.mode == 0 and not config.ui.window.chaseBinds[0] then
        if not sampIsChatInputActive() and not sampIsDialogActive() and not isSampfuncsConsoleActive() and not sampIsCursorActive() then
            if wasKeyPressed(chaseCfg.bindKey) then
                sampProcessChatInput("/z " .. chase.id)
            end
            if wasKeyPressed(chaseCfg.cuffKey) then
                if chase.cuffed then
                    if chase.gotome then
                        sampProcessChatInput("/ungotome" .. " " .. chase.id)
                    end
                    sampProcessChatInput("/uncuff" .. " " .. chase.id)
                    chase.cuffed = false
                    chase.gotome = false
                else
                    sampProcessChatInput("/cuff " .. chase.id)
                end
            end
            if wasKeyPressed(chaseCfg.gotomeKey) then
                if chase.gotome then
                    sampProcessChatInput("/ungotome" .. " " .. chase.id)
                    chase.gotome = false
                else
                    sampProcessChatInput("/gotome " .. chase.id)
                    chase.gotome = true
                end
            end
            if wasKeyPressed(chaseCfg.pullKey) then
                if not isCharInAnyCar(PLAYER_PED) then
                    local res, targetPed = sampGetCharHandleBySampPlayerId(chase.id)
                    if res then
                        local myX, myY, myZ = getCharCoordinates(PLAYER_PED)
                        local tx, ty, tz = getCharCoordinates(targetPed)
                        local dist = getDistanceBetweenCoords3d(myX, myY, myZ, tx, ty, tz)
                        if dist <= 10 then
                            sampSendChat("/me резким ударом дубинки разбивает стекло транспорта задержанного")
                            wait(100)
                            sampSendChat("/pull " .. chase.id)
                            wait(1000)
                            sampSendChat("/me выбрасывает задержанного из его транспорта и ударом дубинки оглушает его")
                        else
                            sampAddChatMessage("[Falcone Helper] Слишком далеко!", 0xFF0000)
                        end
                    else
                        sampAddChatMessage("[Falcone Helper] Игрок не в зоне стрима!", 0xFF0000)
                    end
                else
                    sampAddChatMessage("[Falcone Helper] Вы должны быть пешком!", 0xAAAAAA)
                end
            end

            for _, bind in ipairs(chaseCfg.binds) do
                if wasKeyPressed(bind.key) then
                    local cmdToSend = (bind.cmd:gsub("{id}", tostring(chase.id)))
                    sampProcessChatInput(cmdToSend)
                end
            end
        end
    end
end

-- состояние своей маски: по сообщениям чата (основной способ) и по цвету ника (запасной)
local maskDebug = false

local maskCmdAt = 0

-- маска пропадает при смерти, спавне, /rec и переподключении
local function maskReset()
    if mask.on then mask.endAt = os.clock() end

    mask.on = false
    mask.autoSent = false
    mask.tries = 0
    mask.limit = nil
    mask.eternal = false
end

local function sendMaskCmd()
    local cmd = ffi.string(config.ui.text.maskCmd)

    if #cmd == 0 then return false end
    if cmd:sub(1, 1) ~= "/" then cmd = "/" .. cmd end

    sampProcessChatInput(cmd)

    return true
end

-- сообщение именно от сервера: строка начинается с тега "[Информация]".
-- Если игрок скопирует такой текст в чат, перед ним будет ник игрока - такая строка не подойдёт.
local function isServerInfo(t)
    return t:find("^%s*%[Информация%]") ~= nil
end

local function maskSetOn(limitSec, eternal)
    mask.autoSent = false

    if not mask.on then
        mask.on = true
        mask.src = "chat"
        mask.since = os.time()
        mask.tries = 0
    end

    mask.limit = limitSec
    mask.eternal = eternal or false
end

local function maskOnMessage(t)
    local low = lower(t):lower()

    if not low:find("маск", 1, true) then return end

    local server = isServerInfo(t)

    if maskDebug then
        sendHelperMessage("[маска] " .. t .. (server and "" or "   (не от сервера - игнор)"))
    end

    if not server then return end

    -- "[Информация] Маска действует до момента Вашей смерти." - вечная маска
    if low:find("маска действует до момента", 1, true) then
        maskSetOn(nil, true)

        return
    end

    -- "[Информация] Ваша внешность была изменена, Вам пришлось выкинуть маску."
    -- "[Информация] Время действия маски истекло, Вам пришлось ее выбросить."
    if low:find("выкинуть маску", 1, true) or low:find("внешность была изменена", 1, true)
        or (low:find("время действия маски истекло", 1, true)) or (low:find("истекло", 1, true) and low:find("выброс", 1, true)) then
        maskReset()
        mask.checkAt = nil
        mask.since = os.time()
        mask.canAuto = true
        mask.spawnAt = os.clock() - config.ui.nums.maskDelay[0] + 0.5   -- небольшая пауза перед повторным надеванием

        if config.ui.bools.maskAutoWear[0] then
            notify("info", "Маска пропала - надеваю снова")
        end

        return
    end

    -- "[Информация] Время действия маски 30 минут, после исхода времени ее придётся выбросить."
    local mins = tonumber(low:match("время действия маски (%d+) мин"))

    if mins then
        maskSetOn(mins > 0 and mins * 60 or nil, false)

        return
    end

    -- ошибки и отказы не считаем
    if low:find("ошибка", 1, true) or low:find("не можете", 1, true) or low:find("у вас нет", 1, true) or low:find("нет маски", 1, true) then
        return
    end

    local off = low:find("снял", 1, true) or low:find("сняли", 1, true) or low:find("снима", 1, true) or low:find("снят", 1, true)
    local on = low:find("надел", 1, true) or low:find("надев", 1, true) or low:find("надет", 1, true) or low:find("наден", 1, true)
    local recent = os.clock() - maskCmdAt < 3   -- только что вводили команду маски

    local state

    if off then state = false
    elseif on then state = true
    elseif recent then state = not mask.on end

    if state == nil or state == mask.on then return end

    if state then
        maskSetOn(mask.limit, mask.eternal)
        mask.tries = 0

        return
    end

    mask.on = false
    mask.endAt = os.clock()
    mask.limit = nil
    mask.eternal = false

    -- /mask переключает маску: если автонадевание её сняло - сразу надеваем обратно (один раз)
    if mask.autoSent and recent then
        mask.autoSent = false

        lua_thread.create(function ()
            wait(700)

            sendMaskCmd()
        end)
    else
        mask.tries = 0
    end
end

local function maskTick()
    local now = os.clock()
    if now - mask.lastCheck < 0.5 then return end
    mask.lastCheck = now

    if not sampIsLocalPlayerSpawned() then return end
    local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
    if not myId then return end

    local colorOn = maskOnById(myId)

    if colorOn and not mask.on then
        mask.on, mask.src, mask.since, mask.tries = true, "color", os.time(), 0
    elseif not colorOn and mask.on and mask.src == "color" then
        mask.on = false
        mask.endAt = now
        mask.tries = 0
    end

    -- если задана длительность маски - по её окончании считаем маску снятой
    local limit = maskLimitSec()
    if mask.on and mask.src == "chat" and limit > 0 and os.time() - mask.since >= limit then
        mask.on = false
        mask.endAt = now
        mask.tries = 0

        notify("info", "Время действия маски истекло!")
        mask.canAuto = true
        mask.spawnAt = now - config.ui.nums.maskDelay[0] + 0.5
    end

    -- автонадевание: только после спавна (/mask переключает маску, поэтому без уверенности не шлём)
    if config.ui.bools.maskAutoWear[0] and mask.canAuto and not mask.on
        and (not config.ui.bools.maskUniformOnly[0] or mask.inUniform())
        and now - mask.spawnAt >= config.ui.nums.maskDelay[0]
        and not isCharDead(PLAYER_PED)
        and not sampIsChatInputActive() and not sampIsDialogActive() and not sampIsCursorActive() then
        mask.canAuto = false

        if sendMaskCmd() then
            mask.tries = mask.tries + 1
            mask.autoSent = true
            mask.checkAt = now + 4
        end
    end

    if mask.checkAt and now > mask.checkAt then
        mask.checkAt = nil
        mask.autoSent = false
        if not mask.on then
            sendHelperMessage("Автонадевание: после команды маска не обнаружена. Если маска надета - включите /maskdebug и пришлите текст сообщения сервера.")
        end
    end
end

-- =========================================================
--                     ВСПОМОГАТЕЛЬНОЕ
-- =========================================================
local setBuf = function (buf, str, size)
    ffi.copy(buf, (str or ""):sub(1, size - 1))
end

local toggleChaseEdit = function ()
    editMode.enabled = not editMode.enabled
    maskEdit.enabled = false
    anim.W = 0

    if editMode.enabled then
        config.ui.window.main[0] = false
        sendHelperMessage("Режим редактирования окна погони. Перетащите окно мышью и снова введите /chasemove.")
    else
        saveConfig()
        sendHelperMessage("Позиция окна погони сохранена.")
    end
end

local toggleMaskEdit = function ()
    maskEdit.enabled = not maskEdit.enabled
    editMode.enabled = false
    manim.W = 0

    if maskEdit.enabled then
        config.ui.window.main[0] = false
        sendHelperMessage("Режим редактирования окна маски. Перетащите окно мышью и снова введите /maskmove.")
    else
        saveConfig()
        sendHelperMessage("Позиция окна маски сохранена.")
    end
end

local wearMask = function ()
    local cmd = ffi.string(config.ui.text.maskCmd)

    if #cmd == 0 then
        return notify("error", "Команда маски не задана!")
    end

    if cmd:sub(1, 1) ~= "/" then cmd = "/" .. cmd end

    sampProcessChatInput(cmd)
end

local printCommandsToChat = function ()
    sendHelperMessage("Команды хелпера:")

    for _, c in ipairs(commandList) do
        sampAddChatMessage(string.format("{FFFF00}%s{FFFFFF} - %s", c[1], c[2]), -1)
    end
end

-- =========================================================
--             УВЕДОМЛЕНИЯ О ВЫХОДЕ ИГРОКОВ (quit_notify)
-- =========================================================
local qn = {
    pool3d = {},
    notifies = {},
    reasons = {
        [0] = "Краш / Тайм-аут",
        [1] = "Вышел c сервера",
        [2] = "Кикнут сервером"
    }
}

local qnCreate3dText = function (text, color, x, y, z, dist, testLOS, playerID, vehicleID)
    local free_id = -1

    for id = 2047, 0, -1 do
        if qn.pool3d[id] == nil then
            free_id = id
            break
        end
    end

    if free_id == -1 then
        return nil
    end

    local bs = raknetNewBitStream()
    raknetBitStreamWriteInt16(bs, free_id)
    raknetBitStreamWriteInt32(bs, color)
    raknetBitStreamWriteFloat(bs, x)
    raknetBitStreamWriteFloat(bs, y)
    raknetBitStreamWriteFloat(bs, z)
    raknetBitStreamWriteFloat(bs, dist)
    raknetBitStreamWriteInt8(bs, testLOS and 1 or 0)
    raknetBitStreamWriteInt16(bs, playerID)
    raknetBitStreamWriteInt16(bs, vehicleID)
    raknetBitStreamEncodeString(bs, text)
    raknetEmulRpcReceiveBitStream(36, bs)
    raknetDeleteBitStream(bs)

    qn.pool3d[free_id] = true

    return free_id
end

local qnDestroy3dText = function (id)
    local bs = raknetNewBitStream()
    raknetBitStreamWriteInt16(bs, id)
    raknetEmulRpcReceiveBitStream(58, bs)
    raknetDeleteBitStream(bs)

    qn.pool3d[id] = nil
end

local qnRemove = function (id)
    if qn.notifies[id] == nil then
        return nil
    end

    if qn.pool3d[id] ~= nil then
        qnDestroy3dText(id)
    end

    qn.notifies[id] = nil
end

local qnCreate = function (x, y, z, text)
    local id = qnCreate3dText(text, 0xAAFFFFFF, x, y, z, 25, false, 0xFFFF, 0xFFFF)

    if not id then return end

    qn.notifies[id] = os.clock() + config.ui.nums.quitDuration[0]

    lua_thread.create(function ()
        while qn.notifies[id] and os.clock() < qn.notifies[id] do
            wait(0)
        end

        qnRemove(id)
    end)

    return id
end

-- =========================================================
--                ОКНО БИНДОВ ПОГОНИ (/chasebinds)
-- =========================================================
local chaseInputCmd = imgui.new.char[256]()

imgui.OnFrame(
    function() return config.ui.window.chaseBinds[0] or ui.chaseBinds > 0.0 end,
    function()
        local alpha = HandleWindowAlpha(config.ui.window.chaseBinds[0], "chaseBinds")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local resX, resY = getScreenResolution()

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(math.min(560 * uiScale(), resX - 20), math.min(430 * uiScale(), resY - 20)), imgui.Cond.Always)

        imgui.PushFont(font)
        if imgui.Begin(u8("Бинды погони"), config.ui.window.chaseBinds, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
            imgui.Text(u8("Новый бинд"))
            imgui.Separator()

            imgui.PushItemWidth(imgui.GetContentRegionAvail().x)
            imgui.InputTextWithHint("##chaseCmd", u8("/su {id} 3 Неподчинение"), chaseInputCmd, 256)
            imgui.PopItemWidth()

            local keyName = chaseUi.isWaitingKey and "Нажмите клавишу..." or (chaseUi.currentKey == 0 and "Выбрать клавишу" or getKeyName(chaseUi.currentKey))

            if AnimButton(u8(keyName) .. "##chaseNewKey", imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                chaseUi.isWaitingKey = true
            end

            if AnimButton(u8("Добавить бинд"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                local cmdStr = u8:decode(ffi.string(chaseInputCmd))

                if #cmdStr > 0 and chaseUi.currentKey ~= 0 then
                    table.insert(chaseCfg.binds, { key = chaseUi.currentKey, cmd = cmdStr })

                    saveConfig()

                    chaseUi.currentKey = 0
                    chaseInputCmd[0] = 0
                else
                    notify("error", "Введите команду и выберите клавишу!")
                end
            end

            imgui.Separator()
            imgui.Text(u8("Активные бинды ") .. "(" .. tostring(#chaseCfg.binds) .. ")")

            imgui.BeginChild("ChaseBindList", imgui.ImVec2(0, -26), true)

            if #chaseCfg.binds > 0 then
                local removeIndex = nil

                for i, bind in ipairs(chaseCfg.binds) do
                    imgui.AlignTextToFramePadding()
                    imgui.TextColored(imgui.ImVec4(0.24, 0.86, 0.52, 1.0), u8(getKeyName(bind.key or 0)))

                    imgui.SameLine(110)
                    imgui.Text(u8(bind.cmd or "Error"))

                    imgui.SameLine(imgui.GetWindowWidth() - 100)

                    if AnimButton(u8("Удалить") .. "##chaseDel" .. i, imgui.ImVec2(86, 24)) then
                        removeIndex = i
                    end

                    imgui.Separator()
                end

                if removeIndex then
                    table.remove(chaseCfg.binds, removeIndex)

                    saveConfig()
                end
            else
                imgui.TextDisabled(u8("Бинды еще не добавлены."))
            end

            imgui.EndChild()

            imgui.TextDisabled(u8("{id} в команде заменяется на ID преследуемого"))

            imgui.End()
        end
        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

-- =========================================================
--                     ГЛАВНОЕ МЕНЮ (F3)
-- =========================================================
-- =========================================================
--                       РП-КОМАНДЫ
-- =========================================================
-- =========================================================
--                       СТАТИСТИКА
-- =========================================================
statsData.keys = { "name", "rank", "fraction", "department", "callsign" }
statsData.titles = {
    name = "Имя", rank = "Ранг / должность", fraction = "Фракция",
    department = "Отдел", callsign = "Позывной"
}
statsData.bufs = {}
statsData.synced = false
statsData.capture = nil

-- значение: ручное, иначе из /stats, иначе (для имени) ник персонажа
-- убирает [] из значения: "Название [FBI]" -> "Название", "[FBI]" -> "FBI"
statsData.cleanBrackets = function (value)
    local text = value:gsub("%b[]", ""):gsub("%s+", " "):match("^%s*(.-)%s*$")

    if #text == 0 then
        text = value:gsub("[%[%]]", ""):match("^%s*(.-)%s*$")
    end

    return text
end

statsData.get = function (key)
    local manual = statsData.manual[key]

    if type(manual) == "string" and #manual > 0 then
        if key == "fraction" then return statsData.cleanBrackets(manual) end

        return manual
    end

    local auto = statsData.auto[key]

    if type(auto) == "string" and #auto > 0 then
        if key == "fraction" then return statsData.cleanBrackets(auto) end

        return auto
    end

    if key == "name" then
        local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
        local nick = myId and sampGetPlayerNickname(myId) or ""

        return statsData.translit(nick)
    end

    return ""
end

statsData.parse = function (text)
    local auto = {}

    for line in tostring(text):gmatch("[^\r\n]+") do
        local k, v = line:match("^%s*(.-)%s*:%s*(.-)%s*$")

        if not k then k, v = line:match("^%s*(.-)\t+(.-)%s*$") end

        if k and v and #k > 0 and #v > 0 then
            local lk = lower(k):lower()

            if lk:find("позывн", 1, true) then
                auto.callsign = v
            elseif lk:find("порядков", 1, true) then
                -- порядковый ранг больше не используется
            elseif lk:find("ранг", 1, true) or lk:find("должност", 1, true) then
                if not auto.rank then auto.rank = v end

            elseif lk:find("фракци", 1, true) or lk:find("организац", 1, true) then
                if not auto.fraction then auto.fraction = v end
            elseif lk:find("отдел", 1, true) or lk:find("подразделен", 1, true) then
                auto.department = v
            elseif lk:find("имя", 1, true) or lk:find("ник", 1, true) then
                if not auto.name then auto.name = v end
            end
        end
    end

    if auto.name then auto.name = statsData.cleanName(auto.name) end

    return auto
end

statsData.request = function ()
    statsData.capture = os.clock()

    sampSendChat("/stats")
end

-- перевод ника с латиницы на русский (приблизительно; результат можно исправить вручную)
statsData.translit = function (str)
    local s = str:gsub("_", " "):lower()
    local tri = { shch = "щ" }
    local duo = {
        sh = "ш", ch = "ч", zh = "ж", kh = "х", ts = "ц", yu = "ю", ya = "я", yo = "ё", ye = "е",
        ee = "и", oo = "у", th = "т", ph = "ф", ck = "к", qu = "кв", ie = "и", ey = "ей", ay = "ай"
    }
    local one = {
        a = "а", b = "б", c = "к", d = "д", e = "е", f = "ф", g = "г", h = "х", i = "и", j = "дж", k = "к",
        l = "л", m = "м", n = "н", o = "о", p = "п", q = "к", r = "р", s = "с", t = "т", u = "у", v = "в",
        w = "в", x = "кс", y = "и", z = "з"
    }
    local out, i = {}, 1

    while i <= #s do
        local c4, c2, c1 = s:sub(i, i + 3), s:sub(i, i + 1), s:sub(i, i)

        if tri[c4] then
            table.insert(out, tri[c4])
            i = i + 4
        elseif duo[c2] then
            table.insert(out, duo[c2])
            i = i + 2
        else
            table.insert(out, one[c1] or c1)
            i = i + 1
        end
    end

    local words = {}

    for w in table.concat(out):gmatch("%S+") do
        local b = w:byte(1)

        if b and b >= 0xE0 then
            w = string.char(b - 32) .. w:sub(2)
        elseif b == 0xB8 then
            w = string.char(0xA8) .. w:sub(2)
        end

        table.insert(words, w)
    end

    return table.concat(words, " ")
end

-- имя без номера аккаунта, на русском
statsData.cleanName = function (name)
    name = name:gsub("%b[]", ""):gsub("%b()", ""):gsub("№%s*%d+", ""):gsub("#%s*%d+", ""):gsub("%d+", ""):gsub("_", " ")
    name = name:gsub("%s+", " "):match("^%s*(.-)%s*$")

    if name:find("[A-Za-z]") then
        name = statsData.translit(name)
    end

    return name
end

statsData.money = function (n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()

    return (out:gsub("^%.", ""))
end

-- "| Текущая сумма в банке: 260.875.933 (+10.933.506)" - зарплата
statsData.onMessage = function (text)
    if not text:find("Текущая сумма в банке", 1, true) then return end

    local bank, sign, diff = text:match("Текущая сумма в банке:%D*([%d%.]+)%s*%(([%+%-])%D*([%d%.]+)%)")

    if not bank then
        local only = text:match("Текущая сумма в банке:%D*([%d%.]+)")

        if only then
            statsData.bank = tonumber((only:gsub("%.", ""))) or statsData.bank
        end

        return
    end

    local b = tonumber((bank:gsub("%.", "")))
    local d = tonumber((diff:gsub("%.", "")))

    statsData.bank = b or statsData.bank

    if sign == "+" and d and d > 0 then
        table.insert(statsData.salary, { t = os.time(), amt = d, bank = b })

        while #statsData.salary > 600 do table.remove(statsData.salary, 1) end
    end

    saveConfig()
end

statsData.sums = function ()
    local today, month = os.date("%Y-%m-%d"), os.date("%Y-%m")
    local weekFrom = os.time() - 7 * 86400
    local d, w, m, all = 0, 0, 0, 0

    for _, e in ipairs(statsData.salary) do
        if os.date("%Y-%m-%d", e.t) == today then d = d + e.amt end
        if e.t >= weekFrom then w = w + e.amt end
        if os.date("%Y-%m", e.t) == month then m = m + e.amt end

        all = all + e.amt
    end

    return d, w, m, all, #statsData.salary
end

statsData.depts = { "SID", "NA", "InsD" }

statsData.draw = function ()
    if not statsData.synced then
        for _, key in ipairs(statsData.keys) do
            statsData.bufs[key] = statsData.bufs[key] or imgui.new.char[96]()

            setBuf(statsData.bufs[key], u8(statsData.get(key)), 96)
        end

        statsData.synced = true
    end

    imgui.TextColored(imgui.ImVec4(0.6, 0.63, 0.7, 1.0), u8("Данные подставляются из /stats - любое поле можно исправить вручную."))
    imgui.Separator()

    local half = (imgui.GetContentRegionAvail().x - 8) / 2

    if AnimButton(withIcon("ROTATE", u8("Обновить из /stats")) .. "##statsRefresh", imgui.ImVec2(half, 32)) then
        statsData.request()
    end

    imgui.SameLine()

    if AnimButton(withIcon("ERASER", u8("Сбросить свои значения")) .. "##statsReset", imgui.ImVec2(half, 32)) then
        statsData.manual = {}
        statsData.synced = false

        saveConfig()
    end

    imgui.Separator()

    for _, key in ipairs(statsData.keys) do
        imgui.Text(u8(statsData.titles[key]))

        if key == "department" then
            local cur = statsData.get("department")

            imgui.PushItemWidth(-1)

            if imgui.BeginCombo("##stat_dept", u8(#cur > 0 and cur or "Не выбран")) then
                if imgui.Selectable(u8("Не выбран"), #cur == 0) then
                    statsData.manual.department = ""
                    statsData.auto.department = nil

                    saveConfig()
                end

                for _, dept in ipairs(statsData.depts) do
                    if imgui.Selectable(dept, cur == dept) then
                        statsData.manual.department = dept

                        saveConfig()
                    end
                end

                imgui.EndCombo()
            end

            imgui.PopItemWidth()
        else
            imgui.PushItemWidth(-1)

            if imgui.InputText("##stat_" .. key, statsData.bufs[key], 96) then
                statsData.manual[key] = u8:decode(ffi.string(statsData.bufs[key]))
            end

            if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end

            imgui.PopItemWidth()
        end
    end

    imgui.Separator()

    imgui.Text(u8("Заработок (по сообщениям о зарплате в банке)"))

    local day, week, month, all, count = statsData.sums()

    imgui.Text(u8("За сегодня:")) imgui.SameLine(200) imgui.TextColored(imgui.ImVec4(0.24, 0.86, 0.52, 1.0), "$" .. statsData.money(day))
    imgui.Text(u8("За неделю (7 дней):")) imgui.SameLine(200) imgui.TextColored(imgui.ImVec4(0.24, 0.86, 0.52, 1.0), "$" .. statsData.money(week))
    imgui.Text(u8("За месяц:")) imgui.SameLine(200) imgui.TextColored(imgui.ImVec4(0.24, 0.86, 0.52, 1.0), "$" .. statsData.money(month))
    imgui.Text(u8("За всё время:")) imgui.SameLine(200) imgui.Text("$" .. statsData.money(all) .. u8(string.format("  (выплат: %d)", count)))

    local last = statsData.salary[#statsData.salary]

    if last then
        imgui.Text(u8("Последняя выплата:")) imgui.SameLine(200) imgui.Text("$" .. statsData.money(last.amt) .. "  " .. os.date("%d.%m %H:%M", last.t))
    end

    imgui.Text(u8("Сумма в банке:")) imgui.SameLine(200) imgui.Text("$" .. statsData.money(statsData.bank or 0))

    if AnimButton(withIcon("TRASH", u8("Очистить историю зарплаты")) .. "##statsSalaryClear", imgui.ImVec2(-1, 28)) then
        statsData.salary = {}

        saveConfig()
    end

    imgui.Separator()

    imgui.TextDisabled(u8("В РП-командах: {callsign} {rank} {fraction} {dept} {myrpname}"))

    if imgui.CollapsingHeader(u8("Ответ сервера (для проверки)")) then
        imgui.BeginChild("StatsRaw", imgui.ImVec2(0, 150), true)
        imgui.TextWrapped(u8((statsData.raw and #statsData.raw > 0) and statsData.raw or "Пока пусто - нажмите «Обновить из /stats»."))
        imgui.EndChild()
    end
end

-- =========================================================
--             ОБНОВЛЕНИЕ КОНФИГОВ ИЗ ОБЛАКА (GitHub)
-- =========================================================
local cloud = { busy = {}, busyAt = {}, done = {}, manual = {}, startAt = os.clock(), autoDone = false }

cloud.names = { "agwarn", "asu", "aticket" }
cloud.titles = { agwarn = "/agwarn", asu = "/asu", aticket = "/aticket" }

-- github.com/user/repo/blob/main/file.json -> raw.githubusercontent.com/user/repo/main/file.json
cloud.rawUrl = function (url)
    url = (url or ""):match("^%s*(.-)%s*$")

    local user, repo, branch, path = url:match("^https?://github%.com/([^/]+)/([^/]+)/blob/([^/]+)/(.+)$")

    if user then
        url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", user, repo, branch, path)
    end

    return url
end

cloud.tableOf = function (name)
    if name == "asu" then return wanteds end
    if name == "agwarn" then return federals end

    return administratives
end

-- файлы в облаке обычно в UTF-8, а скрипт хранит текст в CP1251
cloud.toCp1251 = function (text)
    text = text:gsub("^\239\187\191", "")

    if not text:find("[\128-\255]") then return text end

    local rest = text:gsub("[%z\1-\127]", ""):gsub("[\194-\223][\128-\191]", ""):gsub("[\224-\239][\128-\191][\128-\191]", ""):gsub("[\240-\244][\128-\191][\128-\191][\128-\191]", "")

    if #rest == 0 then return u8:decode(text) end

    return text
end

cloud.apply = function (name, raw, manual)
    local ok, parsed = pcall(json.decode, cloud.toCp1251(raw))
    local valid = ok and type(parsed) == "table" and #parsed > 0

    if valid then
        for _, item in ipairs(parsed) do
            if type(item) ~= "table" or type(item.section) ~= "string" then
                valid = false

                break
            end
        end
    end

    if not valid then
        if manual then notify("error", cloud.titles[name] .. ": файл в облаке не удалось прочитать") end

        return false
    end

    local target = cloud.tableOf(name)
    local result = {}

    if config.ui.bools.cloudMerge[0] then
        local bySection = {}

        for i, item in ipairs(target) do
            result[i] = item
            bySection[item.section] = i
        end

        for _, item in ipairs(parsed) do
            local at = bySection[item.section]

            if at then
                result[at] = item
            else
                table.insert(result, item)
                bySection[item.section] = #result
            end
        end
    else
        result = parsed
    end

    if json.encode(result) == json.encode(target) then
        if manual then notify("info", cloud.titles[name] .. ": уже актуально") end

        return true
    end

    -- резервная копия прежнего файла
    local old = io.open(splitPaths[name], "r")

    if old then
        local content = old:read("*a")
        old:close()

        local bak = io.open(splitPaths[name] .. ".bak", "w")

        if bak then
            bak:write(content)
            bak:close()
        end
    end

    for k in pairs(target) do target[k] = nil end
    for i, item in ipairs(result) do target[i] = item end

    saveConfig()

    notify("success", string.format("%s: загружено статей - %d", cloud.titles[name], #result))

    return true
end

cloud.start = function (name, manual)
    local url = cloud.rawUrl(ffi.string(config.ui.text["cloud_" .. name]))

    if #url == 0 then
        if manual then notify("error", "Не указана ссылка для " .. cloud.titles[name]) end

        return
    end

    if cloud.busy[name] and os.clock() - (cloud.busyAt[name] or 0) < 30 then return end

    local tmp = splitPaths[name] .. ".tmp"

    os.remove(tmp)

    cloud.busy[name], cloud.busyAt[name], cloud.manual[name] = true, os.clock(), manual

    local ok = pcall(downloadUrlToFile, url .. (url:find("?", 1, true) and "&" or "?") .. "t=" .. os.time(), tmp, function (id, status)
        if status == require("moonloader").download_status.STATUSEX_ENDDOWNLOAD then
            cloud.done[name] = true
        end
    end)

    if not ok then
        cloud.busy[name] = false

        if manual then notify("error", "Не удалось начать загрузку " .. cloud.titles[name]) end
    end
end

cloud.tick = function ()
    if not cloud.autoDone and os.clock() - cloud.startAt > 6 then
        cloud.autoDone = true

        if config.ui.bools.cloudAuto[0] then
            for _, name in ipairs(cloud.names) do cloud.start(name, false) end
        end
    end

    for _, name in ipairs(cloud.names) do
        if cloud.done[name] then
            cloud.done[name], cloud.busy[name] = false, false

            local tmp = splitPaths[name] .. ".tmp"
            local f = io.open(tmp, "rb")

            if f then
                local raw = f:read("*a")
                f:close()

                os.remove(tmp)

                cloud.apply(name, raw, cloud.manual[name])
            elseif cloud.manual[name] then
                notify("error", cloud.titles[name] .. ": не удалось скачать файл")
            end
        end
    end
end

-- =========================================================
--                  АВТООБНОВЛЕНИЕ СКРИПТА (GitHub)
-- =========================================================
local updater = { busy = false, busyAt = 0, done = false, manual = false, startAt = os.clock(), autoDone = false }

updater.tmpPath = getWorkingDirectory() .. "\\config\\Falcone-Helper.update.tmp"

-- "3.10.1" -> { 3, 10, 1 }
updater.parse = function (version)
    local parts = {}

    for n in tostring(version or ""):gmatch("%d+") do parts[#parts + 1] = tonumber(n) end

    return parts
end

updater.isNewer = function (remote, current)
    local a, b = updater.parse(remote), updater.parse(current)

    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0

        if x ~= y then return x > y end
    end

    return false
end

updater.apply = function (raw, manual)
    local text = cloud.toCp1251(raw)
    local remote = text:match('script_version%("([^"]+)"%)')

    if #text < 50000 or not text:find('script_name("Falcone Helper")', 1, true) or not remote then
        if manual then notify("error", "Обновление: файл по ссылке не похож на хелпер") end

        return
    end

    local current = thisScript().version

    if not updater.isNewer(remote, current) then
        if manual then notify("info", "Обновление не требуется: версия " .. tostring(current)) end

        return
    end

    local path = thisScript().path

    -- резервная копия текущего файла
    local old = io.open(path, "rb")

    if old then
        local content = old:read("*a")
        old:close()

        local bak = io.open(path .. ".bak", "wb")

        if bak then
            bak:write(content)
            bak:close()
        end
    end

    local f = io.open(path, "wb")

    if not f then
        notify("error", "Обновление: не удалось записать файл скрипта")

        return
    end

    f:write(text)
    f:close()

    notify("success", string.format("Хелпер обновлён: %s -> %s. Перезагрузка...", tostring(current), remote))
    sendHelperMessage(string.format("Хелпер обновлён до версии %s. Перезагружаю скрипт...", remote))

    lua_thread.create(function ()
        wait(1500)

        thisScript():reload()
    end)
end

updater.start = function (manual)
    local url = cloud.rawUrl(ffi.string(config.ui.text.update_url))

    if #url == 0 then
        if manual then notify("error", "Не указана ссылка на скрипт") end

        return
    end

    if updater.busy and os.clock() - updater.busyAt < 40 then return end

    os.remove(updater.tmpPath)

    updater.busy, updater.busyAt, updater.manual = true, os.clock(), manual

    local ok = pcall(downloadUrlToFile, url .. (url:find("?", 1, true) and "&" or "?") .. "t=" .. os.time(), updater.tmpPath, function (id, status)
        if status == require("moonloader").download_status.STATUSEX_ENDDOWNLOAD then
            updater.done = true
        end
    end)

    if not ok then
        updater.busy = false

        if manual then notify("error", "Не удалось начать загрузку обновления") end
    elseif manual then
        notify("info", "Проверяю обновление...")
    end
end

updater.tick = function ()
    if not updater.autoDone and os.clock() - updater.startAt > 10 then
        updater.autoDone = true

        if config.ui.bools.autoUpdate[0] then updater.start(false) end
    end

    if updater.done then
        updater.done, updater.busy = false, false

        local f = io.open(updater.tmpPath, "rb")

        if f then
            local raw = f:read("*a")
            f:close()

            os.remove(updater.tmpPath)

            updater.apply(raw, updater.manual)
        elseif updater.manual then
            notify("error", "Не удалось скачать файл обновления")
        end
    end
end

local RP_TEXT_SIZE = 16384
local rpSel = imgui.new.int(1)
local rpLoaded = nil
local rpBufName = imgui.new.char[128]()
local rpBufTrig = imgui.new.char[64]()
local rpBufText = imgui.new.char[RP_TEXT_SIZE]()
imgui.rpCursor = { pos = nil, cb = nil }
local rpDelay = imgui.new.int(1500)
local rpWaitKey = false
local rpBusy = false
local rpDirty, rpDirtyAt = false, 0

local rpStopFlag = false

local rpNickParts = function (nick)
    nick = nick or ""

    local first, last = nick:match("^([^_]+)_(.+)$")

    return nick, (first and (first .. " " .. last:gsub("_", " ")) or nick), (last and last:gsub("_", " ") or nick), (first or nick)
end

local rpProgress = { i = 0, n = 0 }

local rpPlay = function (steps, delay)
    rpBusy = true
    rpStopFlag = false
    rpProgress.i, rpProgress.n = 0, #steps

    lua_thread.create(function ()
        local function sleep(ms)
            local untilAt = os.clock() + ms / 1000

            while os.clock() < untilAt and not rpStopFlag do wait(50) end
        end

        for i, step in ipairs(steps) do
            if rpStopFlag then break end

            rpProgress.i = i

            if step.pause then
                sleep(step.pause)
            else
                local ok = pcall(sampSendChat, step.text)

                if not ok then break end
                if i < #steps and not (steps[i + 1] and steps[i + 1].pause) then sleep(delay) end
            end
        end

        if rpStopFlag then notify("info", "РП-отыгровка остановлена") end

        rpBusy = false
        rpStopFlag = false
    end)
end

-- шаблоны отыгровок для /asu, /agwarn, /aticket (команды помечены как { cmd = "..." } и уходят всегда)
local smartTemplates = {}

smartTemplates.asu = {
    "/me достал{sex} свой КПК и открыл{sex} базу данных преступников",
    "/me вносит изменения в базу данных преступников",
    { cmd = "/su {id} {number} {arg}" },
    { cmd = "/z {id}" },
    "/todo Отлично, преступник в розыске*убирая КПК"
}

smartTemplates.gwarn = {
    "/me достал{sex} КПК, поднял{sex} его на уровень глаз подозреваемого и сделал{sex} снимок лица",
    "/me запустил{sex} \"FBI Face Recognition\" для поиска совпадений по фото",
    "/do Система провела сканирование биометрии и вывела паспортный профиль.",
    "/me открывает дело нужного сотрудника и вносит в него изменения",
    { cmd = "/gwarn {id} {arg}" },
    "/do Изменения успешно сохранены.",
    "/me выходит с базы данных ФБР и выключив КПК убирает его на поясной держатель"
}

smartTemplates.ticket = {
    "/do Планшет находится в кармане формы.",
    { cmd = "/writeticket {id} {arg}" },
    "/me вносит изменения в базу штрафов",
    "/todo Оплатите штраф*убирая планшет обратно в карман"
}

local rpRun = function (entry, arg)
    if entry.enabled == false then
        return notify("error", "Отыгровка отключена (включите её в редакторе)")
    end

    if rpBusy then
        return notify("error", "РП-отыгровка уже идёт! Остановить: " .. getKeyName(rpOpts.stopKey))
    end

    arg = arg or ""

    local args = {}

    for a in arg:gmatch("%S+") do table.insert(args, a) end

    local idNum = tonumber(args[1] or "") or (targetID >= 0 and targetID or nil)
    local id = idNum and tostring(idNum) or ""

    local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
    local myNick = myId and sampGetPlayerNickname(myId) or ""
    local tNick = (idNum and sampIsPlayerConnected(idNum)) and sampGetPlayerNickname(idNum) or ""

    local tNickFull, tName, tSurname, tFirst = rpNickParts(tNick)
    local mNickFull, mName, mSurname, mFirst = rpNickParts(myNick)

    local vars = {
        runame = statsData.translit(tName), rufirstname = statsData.translit(tFirst), rusurname = statsData.translit(tSurname),
        myruname = statsData.translit(mName),
        id = id, arg = arg, rest = table.concat(args, " ", 2), sex = config.ui.bools.female[0] and "а" or "", number = "",
        nick = tNickFull, name = tName, surname = tSurname, firstname = tFirst,
        myid = tostring(myId or ""), mynick = mNickFull, myname = mName, mysurname = mSurname, myfirstname = mFirst,
        callsign = statsData.get("callsign"), rank = statsData.get("rank"),
        fraction = statsData.get("fraction"), dept = statsData.get("department"), department = statsData.get("department"),
        myrpname = statsData.get("name"),
    }

    for i = 1, 6 do vars["arg" .. i] = args[i] or "" end

    local steps = {}

    for line in tostring(entry.text or ""):gmatch("[^\r\n]+") do
        line = line:match("^%s*(.-)%s*$")

        -- {wait 2000} - своя пауза (мс) между строками
        local pause = line:match("^{wait%s*=?%s*(%d+)}$")

        if pause then
            table.insert(steps, { pause = tonumber(pause) })
        elseif #line > 0 then
            line = line:gsub("{(%w+)}", function (key) return vars[key:lower()] end)

            table.insert(steps, { text = line })
        end
    end

    if #steps == 0 then
        return notify("error", "В РП-команде нет строк!")
    end

    rpPlay(steps, tonumber(entry.delay) or 1500)
end

-- отыгровка для /asu, /aticket, /agwarn: шаблон из строк, где команда помечена как { cmd = "..." }
local smartRun = function (enabled, templates, vars)
    if rpBusy then
        return notify("error", "Отыгровка уже идёт! Отмена: " .. getKeyName(rpOpts.stopKey) .. " или /rpstop")
    end

    vars.sex = config.ui.bools.female[0] and "а" or ""
    vars.callsign, vars.rank = statsData.get("callsign"), statsData.get("rank")
    vars.fraction, vars.dept, vars.department, vars.myrpname = statsData.get("fraction"), statsData.get("department"), statsData.get("department"), statsData.get("name")

    local delay = 1500

    if type(templates) == "string" then
        templates = smartTemplates[templates]
    end

    local steps = {}

    for _, t in ipairs(templates) do
        local isCmd = type(t) == "table"
        local text = isCmd and t.cmd or t

        if enabled or isCmd then
            local pause = text:match("^{wait%s*=?%s*(%d+)}$")

            if pause then
                table.insert(steps, { pause = tonumber(pause) })
            else
                text = text:gsub("{(%w+)}", function (key) return vars[key:lower()] end)

                table.insert(steps, { text = text })
            end
        end
    end

    rpPlay(steps, delay)
end

local drawRpCancel = function (checkbox, label, hint, cloudName)
    if cloudName then
        if AnimButton(u8(cloud.busy[cloudName] and "Загрузка..." or "Обновить из облака") .. "##cloud" .. cloudName, imgui.ImVec2(-1, 28)) then
            cloud.start(cloudName, true)
        end
    end

    if checkbox then
        imgui.CheckboxHint(u8(label), checkbox, u8(hint), function ()
            saveConfig()
        end)
    end

    if rpBusy then
        if AnimButton(withIcon("BAN", u8("Отменить отыгровку")) .. "##rpCancel", imgui.ImVec2(-1, 28)) then
            rpStopFlag = true
        end
    end
end

imgui.OnFrame(
    function() return rpBusy or searchWanted end,
    function(self)
        self.HideCursor = true

        local resX, resY = getScreenResolution()

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY - 110), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))

        imgui.ApplyMenuAlpha()
        imgui.PushFont(font)

        if imgui.Begin("##rpFloat", nil, imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoSavedSettings) then
            imgui.Text(u8(string.format("%s %d/%d", searchWanted and "Поиск преступников" or "Отыгровка", rpProgress.i, rpProgress.n)))
            imgui.SameLine()
            imgui.TextDisabled(u8("Отмена: " .. ((rpOpts.stopKey or 0) > 0 and getKeyName(rpOpts.stopKey) or "/rpstop")))
        end

        imgui.End()
        imgui.PopFont()
    end
)

imgui.OnFrame(
    function() return true end,
    function(self)
        self.HideCursor = true

        local scale = config.ui.nums.fontScale[0]

        if imgui.GetIO().FontGlobalScale ~= scale then
            imgui.GetIO().FontGlobalScale = scale
        end
    end
)

-- свои команды: /имя [аргумент]; возвращает true, если команда перехвачена
local rpHandleCommand = function (command)
    if rpBusy then return false end

    local name, arg = command:match("^/(%S+)%s*(.*)$")

    if not name then return false end

    name = name:lower()

    for _, e in ipairs(rpCmds) do
        local trig = ((e.cmd or ""):gsub("^/", "")):lower()

        if not e.builtin and e.enabled ~= false and #trig > 0 and trig == name then
            rpRun(e, arg)

            return true
        end
    end

    return false
end

local rpTick = function ()
    -- старые встроенные записи (asu/gwarn/ticket) больше не хранятся в списке
    if not rpOpts.cleaned then
        rpOpts.cleaned = true

        local removed = false

        for i = #rpCmds, 1, -1 do
            if rpCmds[i].builtin then
                table.remove(rpCmds, i)

                removed = true
            end
        end

        if removed then
            rpSel[0] = math.max(1, math.min(rpSel[0], #rpCmds))
            rpLoaded = nil

            saveConfig()
        end
    end

    if rpWaitKey then
        for k = 1, 255 do
            if wasKeyPressed(k) and k ~= 1 and k ~= 2 then
                local e = rpCmds[rpSel[0]]

                if k == 27 then
                    sendHelperMessage("Выбор клавиши отменён.")
                elseif rpWaitKey == "stop" then
                    rpOpts.stopKey = (k == 46) and 0 or k
                    rpDirty, rpDirtyAt = true, os.clock()
                elseif e then
                    e.key = (k == 46) and 0 or k
                    rpDirty, rpDirtyAt = true, os.clock()
                end

                rpWaitKey = false

                break
            end
        end
    end

    if rpDirty and os.clock() - rpDirtyAt > 1.0 then
        rpDirty = false

        saveConfig()
    end

    if (rpBusy or searchWanted) and not rpWaitKey and (rpOpts.stopKey or 0) > 0 and wasKeyPressed(rpOpts.stopKey)
        and not sampIsChatInputActive() and not sampIsDialogActive() and not sampIsCursorActive() then
        rpStopFlag = true
    end

    if rpBusy or rpWaitKey then return end
    if sampIsChatInputActive() or sampIsDialogActive() or isSampfuncsConsoleActive() or sampIsCursorActive() then return end

    for _, e in ipairs(rpCmds) do
        if (e.key or 0) > 0 and not e.builtin and e.enabled ~= false and wasKeyPressed(e.key) then
            rpRun(e)

            break
        end
    end
end

-- вкладка "Умный КПК": настройки и редактор статей для /asu, /agwarn, /aticket
local kpk = { bufs = setmetatable({}, { __mode = "k" }), search = imgui.new.char[128]() }

-- поле ввода, привязанное к полю записи (буфер создаётся один раз и обновляется, если запись изменилась снаружи)
kpk.input = function (entry, field, id, width, maxlen)
    local cache = kpk.bufs[entry]

    if not cache then
        cache = {}
        kpk.bufs[entry] = cache
    end

    local buf = cache[field]
    local value = tostring(entry[field] or "")

    if not buf then
        buf = imgui.new.char[maxlen]()
        cache[field] = buf
        cache[field .. "_src"] = nil
    end

    if cache[field .. "_src"] ~= value then
        setBuf(buf, u8(value), maxlen)
        cache[field .. "_src"] = value
    end

    imgui.PushItemWidth(width)

    if imgui.InputText("##" .. id .. field, buf, maxlen) then
        entry[field] = u8:decode(ffi.string(buf))
        cache[field .. "_src"] = tostring(entry[field])
    end

    imgui.PopItemWidth()

    if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end
end

-- строки "статья | описание | [доп. поле] | удалить"
kpk.rows = function (list, prefix, extra, extraW, search)
    local remove
    local trash = tostring(icon("TRASH") or "")

    if #trash == 0 then trash = "X" end

    for i, e in ipairs(list) do
        if #search == 0 or lower(tostring(e.description)):find(search, 1, true) or lower(tostring(e.section)):find(search, 1, true) then
            local avail = imgui.GetContentRegionAvail().x
            local sw = avail * 0.22
            local dw = 38
            local desc = avail - sw - dw - (extra and (extraW + 8) or 0) - 24
            local id = prefix .. i

            kpk.input(e, "section", id, sw, 64)
            imgui.SameLine()
            kpk.input(e, "description", id, desc, 1024)

            if extra then
                imgui.SameLine()
                kpk.input(e, extra, id, extraW, 16)
            end

            imgui.SameLine()

            if AnimButton(trash .. "##del" .. id, imgui.ImVec2(dw, imgui.GetFrameHeight())) then remove = i end
        end
    end

    if remove then
        table.remove(list, remove)
        saveConfig()
    end
end

kpk.searchBar = function ()
    imgui.PushItemWidth(-1)
    imgui.InputTextWithHint("##kpkSearch", u8("Поиск статьи..."), kpk.search, 128)
    imgui.PopItemWidth()
    imgui.Separator()

    return lower(u8:decode(ffi.string(kpk.search)))
end

kpk.drawAsu = function ()
    local search = kpk.searchBar()
    local removeGroup

    imgui.BeginChild("kpkAsu", imgui.ImVec2(0, 0), true)

    for gi, g in ipairs(wanteds) do
        g.children = g.children or {}

        local hit = #search == 0 or lower(tostring(g.description)):find(search, 1, true) or lower(tostring(g.section)):find(search, 1, true)

        if not hit then
            for _, c in ipairs(g.children) do
                if lower(tostring(c.description)):find(search, 1, true) or lower(tostring(c.section)):find(search, 1, true) then
                    hit = true

                    break
                end
            end
        end

        if hit then
            if imgui.CollapsingHeader(u8(string.format("Глава %s. %s", tostring(g.section), tostring(g.description))) .. "###kg" .. gi) then
                imgui.TextDisabled(u8("Глава (номер и описание):"))

                local avail = imgui.GetContentRegionAvail().x

                kpk.input(g, "section", "kg" .. gi, avail * 0.22, 64)
                imgui.SameLine()
                kpk.input(g, "description", "kg" .. gi, avail * 0.78 - 14, 1024)

                imgui.TextDisabled(u8("Статьи главы (статья | описание | уровень розыска):"))

                kpk.rows(g.children, "kc" .. gi .. "_", "level", 44, "")

                if AnimButton(u8("Добавить статью в главу") .. "##kca" .. gi, imgui.ImVec2(-1, 28)) then
                    table.insert(g.children, { section = "1.2", description = "Описание", level = 1 })
                    saveConfig()
                end

                if AnimButton(u8("Удалить главу целиком") .. "##kgd" .. gi, imgui.ImVec2(-1, 28)) then
                    removeGroup = gi
                end

                imgui.Separator()
            end
        end
    end

    if removeGroup then
        table.remove(wanteds, removeGroup)
        saveConfig()
    end

    if AnimButton(u8("Добавить главу"), imgui.ImVec2(-1, 32)) then
        table.insert(wanteds, { section = "1.1 УК", description = "Описание", children = { { section = "1.2 УК", description = "Описание", level = 1 } } })
        saveConfig()
    end

    imgui.EndChild()
end

kpk.drawFlat = function (list, id, extra, extraW, newEntry)
    local search = kpk.searchBar()

    imgui.BeginChild(id, imgui.ImVec2(0, 0), true)

    kpk.rows(list, id, extra, extraW, search)

    if AnimButton(u8("Добавить") .. "##" .. id, imgui.ImVec2(-1, 32)) then
        table.insert(list, newEntry())
        saveConfig()
    end

    imgui.EndChild()
end

kpk.settings = function ()
    imgui.Text(u8("РП-отыгровки при выдаче:"))

    imgui.CheckboxHint(u8("/asu - розыск"), config.ui.bools.asuRp, u8("Перед /su персонаж отыграет работу с КПК, после - /z"), function ()
        saveConfig()
    end)

    imgui.CheckboxHint(u8("/agwarn - ГПШ"), config.ui.bools.gwarnRp, u8("Отыгровка с КПК и базой ФБР вокруг /gwarn"), function ()
        saveConfig()
    end)

    imgui.CheckboxHint(u8("/aticket - штраф"), config.ui.bools.ticketRp, u8("Отыгровка с планшетом вокруг /writeticket"), function ()
        saveConfig()
    end)

    imgui.Separator()
    imgui.Text(u8("Облако конфигов (ссылка на JSON-файл, например GitHub):"))

    imgui.PushItemWidth(-1)

    for _, name in ipairs(cloud.names) do
        imgui.TextDisabled(cloud.titles[name])
        imgui.InputText("##cloud_" .. name, config.ui.text["cloud_" .. name], 256)

        if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end
    end

    imgui.PopItemWidth()

    imgui.CheckboxHint(u8("Обновлять из облака при запуске"), config.ui.bools.cloudAuto, u8("Через несколько секунд после старта игры хелпер скачает файлы по ссылкам выше"), function ()
        saveConfig()
    end)

    imgui.CheckboxHint(u8("Объединять с моими статьями"), config.ui.bools.cloudMerge, u8("Включено: статьи из облака добавляются/обновляются по названию, ваши остаются. Выключено: список полностью заменяется (старый файл сохраняется как .bak)"), function ()
        saveConfig()
    end)

    if AnimButton(withIcon("CLOUD_ARROW_DOWN", u8("Обновить всё из облака")), imgui.ImVec2(-1, 30)) then
        for _, name in ipairs(cloud.names) do cloud.start(name, true) end
    end
end

local drawSmartKpk = function ()
    if imgui.BeginTabBar("kpkTabs") then
        if imgui.BeginTabItem(u8("Настройки")) then
            kpk.settings()
            imgui.EndTabItem()
        end

        if imgui.BeginTabItem(u8("Розыск /asu")) then
            kpk.drawAsu()
            imgui.EndTabItem()
        end

        if imgui.BeginTabItem(u8("ГПШ /agwarn")) then
            kpk.drawFlat(federals, "kpkF", nil, 0, function () return { section = "1.1 ФП", description = "Описание" } end)
            imgui.EndTabItem()
        end

        if imgui.BeginTabItem(u8("Штрафы /aticket")) then
            kpk.drawFlat(administratives, "kpkA", "ticket", 90, function () return { section = "1.1 АК", description = "Описание", ticket = 1000 } end)
            imgui.EndTabItem()
        end

        imgui.EndTabBar()
    end
end

local rpAdd = function ()
    table.insert(rpCmds, { name = "Новая РП-команда", cmd = "", key = 0, delay = 1500, text = "/me " })

    rpSel[0] = #rpCmds
    rpLoaded = nil

    saveConfig()
end

-- список отыгровок во вкладке главного меню
local drawRpList = function ()
    imgui.TextColored(imgui.ImVec4(0.6, 0.63, 0.7, 1.0), u8("Ваши РП-отыгровки. Нажмите на отыгровку, чтобы открыть её редактирование."))
    imgui.Separator()

    local half = (imgui.GetContentRegionAvail().x - 8) / 2

    if AnimButton(withIcon("PLUS", u8("Новая отыгровка")) .. "##rpNewTab", imgui.ImVec2(half, 32)) then
        rpAdd()

        config.ui.window.rpcmds[0] = true
    end

    imgui.SameLine()

    local stopLabel = rpWaitKey == "stop" and "Нажмите клавишу..." or ("Стоп-клавиша: " .. ((rpOpts.stopKey or 0) > 0 and getKeyName(rpOpts.stopKey) or "не задана"))

    if AnimButton(withIcon("STOP", u8(stopLabel)) .. "##rpStopKeyTab", imgui.ImVec2(half, 32)) then
        rpWaitKey = "stop"
    end

    imgui.Separator()

    if #rpCmds == 0 then
        imgui.TextDisabled(u8("Отыгровок пока нет. Нажмите «Новая отыгровка»."))
    end

    imgui.BeginChild("RpTabList", imgui.ImVec2(0, 0), false)

    for i, e in ipairs(rpCmds) do
        local width = imgui.GetContentRegionAvail().x

        local on = imgui.new.bool(e.enabled ~= false)

        if imgui.ToggleSwitch("##rpOnList" .. i, on) then
            e.enabled = on[0]

            saveConfig()
        end

        imgui.SameLine()

        width = imgui.GetContentRegionAvail().x

        if AnimButton(withIcon("MASKS_THEATER", u8(e.name or "РП")) .. "##rpOpen" .. i, imgui.ImVec2(width, 32)) then
            rpSel[0] = i
            rpLoaded = nil

            config.ui.window.rpcmds[0] = true
        end

        local info = {}

        if #(e.cmd or "") > 0 then info[#info + 1] = "/" .. (e.cmd:gsub("^/", "")) end
        if (e.key or 0) > 0 then info[#info + 1] = "клавиша: " .. getKeyName(e.key) end

        info[#info + 1] = string.format("строк: %d", select(2, (e.text or ""):gsub("[^\r\n]+", "")))

        if e.enabled == false then info[#info + 1] = "ОТКЛЮЧЕНА" end

        imgui.TextDisabled(u8("   " .. table.concat(info, "  |  ")))
        imgui.Separator()
    end

    imgui.EndChild()
end

-- окно редактирования выбранной отыгровки
imgui.OnFrame(
    function() return config.ui.window.rpcmds[0] or ui.rpcmds > 0.0 end,
    function()
        local alpha = HandleWindowAlpha(config.ui.window.rpcmds[0], "rpcmds")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local resX, resY = getScreenResolution()

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(math.min(780 * uiScale(), resX - 20), math.min(660 * uiScale(), resY - 20)), imgui.Cond.Always)

        imgui.PushFont(font)

        if imgui.Begin(u8("Редактирование РП-отыгровки"), config.ui.window.rpcmds, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse) then
            local e = rpCmds[rpSel[0]]

            if not e then
                imgui.Text(u8("Отыгровка не выбрана."))
                imgui.TextDisabled(u8("Выберите её во вкладке «РП-команды» главного меню."))
            else
                if rpLoaded ~= e then
                    setBuf(rpBufName, u8(e.name or ""), 128)
                    setBuf(rpBufTrig, u8(e.cmd or ""), 64)
                    setBuf(rpBufText, u8(e.text or ""), RP_TEXT_SIZE)
                    imgui.rpCursor.pos = nil
                    rpDelay[0] = tonumber(e.delay) or 1500
                    rpLoaded = e
                    rpWaitKey = false
                end

                local uid = tostring(rpSel[0])

                imgui.PushItemWidth(-1)

                imgui.Text(u8("Название:"))

                if imgui.InputText("##rpName" .. uid, rpBufName, 128) then
                    e.name = u8:decode(ffi.string(rpBufName))
                    rpDirty, rpDirtyAt = true, os.clock()
                end

                imgui.PopItemWidth()

                local enabledBox = imgui.new.bool(e.enabled ~= false)

                if imgui.ToggleSwitch("##rpOn" .. uid, enabledBox) then
                    e.enabled = enabledBox[0]

                    saveConfig()
                end

                imgui.SameLine()
                imgui.Text(u8(enabledBox[0] and "Отыгровка включена" or "Отыгровка выключена"))

                local third = (imgui.GetContentRegionAvail().x - 8) / 2

                if AnimButton(withIcon("COPY", u8("Дублировать")) .. "##rpDup", imgui.ImVec2(third, 28)) then
                    table.insert(rpCmds, { name = (e.name or "") .. " (копия)", cmd = "", key = 0, delay = e.delay or 1500, text = e.text or "" })

                    rpSel[0] = #rpCmds
                    rpLoaded = nil

                    saveConfig()
                end

                imgui.SameLine()

                if AnimButton(withIcon("TRASH", u8("Удалить")) .. "##rpDel", imgui.ImVec2(third, 28)) then
                    table.remove(rpCmds, rpSel[0])

                    rpSel[0] = math.max(1, math.min(rpSel[0], #rpCmds))
                    rpLoaded = nil
                    config.ui.window.rpcmds[0] = false

                    saveConfig()
                end

                imgui.Separator()

                if rpCmds[rpSel[0]] == e then
                    imgui.PushItemWidth(-1)

                    imgui.Text(u8("Команда в чате (без /), необязательно:"))

                    if imgui.InputTextWithHint("##rpTrig" .. uid, u8("например: pda"), rpBufTrig, 64) then
                        e.cmd = u8:decode(ffi.string(rpBufTrig))
                        rpDirty, rpDirtyAt = true, os.clock()
                    end

                    imgui.TextWrapped(u8("Пример: команда privet и текст «Приветствую {runame}» - тогда /privet 10 напишет «Приветствую Максим Фалконе» (имя игрока с ID 10 на русском)."))

                    imgui.Text(u8("Задержка между строками (мс):"))

                    if imgui.SliderInt("##rpDelay" .. uid, rpDelay, 300, 5000) then
                        e.delay = rpDelay[0]
                        rpDirty, rpDirtyAt = true, os.clock()
                    end

                    imgui.PopItemWidth()

                    local keyLabel = (rpWaitKey == true) and "Нажмите клавишу... (Del - убрать, Esc - отмена)" or ((e.key or 0) > 0 and ("Клавиша: " .. getKeyName(e.key)) or "Назначить клавишу")

                    if AnimButton(u8(keyLabel) .. "##rpKey" .. uid, imgui.ImVec2(-1, 30)) then
                        rpWaitKey = true
                    end

                    imgui.Separator()

                    imgui.TextWrapped(u8("Строки отыгровки - по одной на строку (/me, /do, /s, обычный текст)."))

                    -- быстрая вставка аргументов (в позицию курсора)
                    imgui.TextDisabled(u8("Поставьте курсор в нужную строку и нажмите, чтобы вставить аргумент:"))

                    local tags = {
                        { "{id}", "ID игрока: первое слово после команды (/pda 25), если его нет - ID вашей цели" },
                        { "{arg}", "Весь текст, написанный после команды" },
                        { "{arg1}", "Первое слово после команды" },
                        { "{arg2}", "Второе слово после команды" },
                        { "{arg3}", "Третье слово после команды" },
                        { "{rest}", "Весь текст после команды, кроме первого слова (обычно после ID)" },
                        { "{nick}", "Ник игрока по его ID (например, Ivan_Petrov)" },
                        { "{name}", "Имя и фамилия игрока по ID без подчёркивания (Ivan Petrov)" },
                        { "{surname}", "Только фамилия игрока по ID (Petrov)" },
                        { "{runame}", "Имя и фамилия игрока по ID на русском (Максим Фалконе)" },
                        { "{rufirstname}", "Только имя игрока по ID на русском (Максим)" },
                        { "{rusurname}", "Только фамилия игрока по ID на русском (Фалконе)" },
                        { "{myruname}", "Ваши имя и фамилия на русском" },
                        { "{myid}", "Ваш ID на сервере" },
                        { "{myname}", "Ваши имя и фамилия из ника (Ivan Petrov)" },
                        { "{callsign}", "Ваш позывной из вкладки «Статистика»" },
                        { "{rank}", "Ваш ранг / должность из вкладки «Статистика»" },
                        { "{fraction}", "Ваша фракция из вкладки «Статистика»" },
                        { "{dept}", "Ваш отдел (SID, NA, InsD) из вкладки «Статистика»" },
                        { "{sex}", "Окончание «а» для женского персонажа (достал{sex} -> достала), иначе пусто" },
                        { "{wait 1000}", "Отдельная строка: пауза в миллисекундах перед следующей строкой" }
                    }
                    local rowW, rowMax = 0, imgui.GetContentRegionAvail().x

                    for ti, item in ipairs(tags) do
                        local tag = item[1]
                        local w = imgui.CalcTextSize(tag).x + 16

                        if ti > 1 and rowW + w + 6 < rowMax then
                            imgui.SameLine()
                        else
                            rowW = 0
                        end

                        if imgui.SmallButton(tag .. "##tag" .. ti .. "_" .. uid) then
                            local cur = ffi.string(rpBufText)
                            local pos = math.max(0, math.min(imgui.rpCursor.pos or #cur, #cur))
                            local before, after = cur:sub(1, pos), cur:sub(pos + 1)
                            local ins = tag

                            if tag:find("^{wait") then
                                -- пауза - отдельной строкой
                                if #before > 0 and not before:find("\n$") then ins = "\n" .. ins end
                                if #after > 0 and not after:find("^\r?\n") then ins = ins .. "\n" end
                            else
                                if #before > 0 and not before:find("%s$") then ins = " " .. ins end
                                if #after > 0 and not after:find("^%s") then ins = ins .. " " end
                            end

                            cur = before .. ins .. after
                            imgui.rpCursor.pos = #before + #ins

                            setBuf(rpBufText, cur, RP_TEXT_SIZE)

                            e.text = u8:decode(cur)
                            rpDirty, rpDirtyAt = true, os.clock()
                        end

                        if imgui.IsItemHovered() then
                            imgui.SetTooltip(u8(item[2]))
                        end

                        rowW = rowW + w + 6
                    end

                    local avail = imgui.GetContentRegionAvail()

                    if not imgui.rpCursor.cb then
                        pcall(function ()
                            imgui.rpCursor.cb = ffi.cast("int (*)(ImGuiInputTextCallbackData*)", function (data)
                                imgui.rpCursor.pos = data.CursorPos

                                return 0
                            end)
                        end)
                    end

                    local changed

                    if imgui.rpCursor.cb then
                        changed = imgui.InputTextMultiline("##rpText" .. uid, rpBufText, RP_TEXT_SIZE, imgui.ImVec2(avail.x, math.max(120, avail.y)), imgui.InputTextFlags.CallbackAlways, imgui.rpCursor.cb)
                    else
                        changed = imgui.InputTextMultiline("##rpText" .. uid, rpBufText, RP_TEXT_SIZE, imgui.ImVec2(avail.x, math.max(120, avail.y)))
                    end

                    if changed then
                        e.text = u8:decode(ffi.string(rpBufText))
                        rpDirty, rpDirtyAt = true, os.clock()
                    end
                end
            end

            imgui.End()
        end

        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

local int_custom_from = imgui.new.int(0)
local int_custom_to = imgui.new.int(0)

-- режет длинный текст на части по словам (в чат SA-MP влезает ограниченное число символов)
local splitMessage = function (text, max)
    local parts = {}

    while #text > max do
        local cut = max
        local space = text:sub(1, max):match(".*()%s")

        if space and space > max * 0.5 then cut = space end

        parts[#parts + 1] = text:sub(1, cut):gsub("%s+$", "")
        text = text:sub(cut + 1):gsub("^%s+", "")
    end

    if #text > 0 then parts[#parts + 1] = text end

    return parts
end

local customRadioPrefix = function ()
    return string.format("/d [%s] - [%s]: ", u8:decode(item_list_departament_from[int_custom_from[0] + 1]), u8:decode(item_list_departament_to[int_custom_to[0] + 1]))
end

local sendCustomRadio = function ()
    local text = u8:decode(ffi.string(config.ui.departament.custom)):gsub("^%s+", ""):gsub("%s+$", "")

    if #text == 0 then
        return notify("error", "Введите текст сообщения!")
    end

    local prefix = customRadioPrefix()
    local parts = splitMessage(text, 100 - #prefix)

    config.ui.departament.custom[0] = 0

    lua_thread.create(function ()
        for i, part in ipairs(parts) do
            sampSendChat(prefix .. part)

            if i < #parts then wait(1200) end
        end
    end)

    notify("success", "Сообщение отправлено!")
end

imgui.OnFrame(
    function() return config.ui.window.main[0] or ui.main > 0.0 end,
    function()
        local alpha = HandleWindowAlpha(config.ui.window.main[0], "main")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local resX, resY = getScreenResolution()
        local sizeX, sizeY = 650, 480

        sizeX, sizeY = math.min(920 * config.ui.nums.fontScale[0], resX - 20), math.min(660 * config.ui.nums.fontScale[0], resY - 20)

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(sizeX, sizeY), imgui.Cond.Always)

        imgui.PushFont(font)
        if imgui.Begin(u8("Falcone Helper"), config.ui.window.main, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
            imgui.BeginChild("SideMenu", imgui.ImVec2(160, 0), true, imgui.WindowFlags.NoScrollbar)

            NavButton(withIcon("ID_CARD", u8"Статистика"), 9, activeTab)
            imgui.Separator()
            NavButton(withIcon("WALKIE_TALKIE", u8"Рация"), 1, activeTab)
            imgui.Separator()
            NavButton(withIcon("MASKS_THEATER", u8"РП-команды"), 8, activeTab)
            imgui.Separator()
            NavButton(withIcon("TABLET_SCREEN_BUTTON", u8"Умный КПК"), 10, activeTab)
            imgui.Separator()
            NavButton(withIcon("PERSON_RUNNING", u8"Погоня"), 7, activeTab)
            imgui.Separator()
            NavButton(withIcon("MASK", u8"Маска"), 4, activeTab)
            imgui.Separator()
            NavButton(withIcon("CLOCK", u8"Таймеры"), 3, activeTab)
            imgui.Separator()
            NavButton(withIcon("BOOK", u8"Блокнот"), 6, activeTab)
            imgui.Separator()
            NavButton(withIcon("GEAR", u8"Настройки"), 5, activeTab)
            imgui.Separator()

            imgui.EndChild()

            imgui.SameLine()

            imgui.BeginChild("MainContent", imgui.ImVec2(0, 0), true, imgui.WindowFlags.NoScrollbar)

            if activeTab[0] == 1 then
                if imgui.BeginTabBar("RadioTabs") then
                if imgui.BeginTabItem(u8("Заготовки")) then
                local categories = {
                    departament = {
                        {
                            name = "Адвокат",
                            text_departament = text_for_departament[1].text_departament,
                            text_for_player = text_for_departament[1].text_for_player,
                            departament_selection = 2,
                            textIndex = 1,
                            timer = {
                                name = "Адвокат",
                                time = 180,
                                active = true
                            },
                        },
                        {
                            name = "Руководство",
                            text_departament = text_for_departament[3].text_departament,
                            text_for_player = text_for_departament[3].text_for_player,
                            departament_selection = 3,
                            textIndex = 3,
                            timer = {
                                name = "Руководство",
                                time = 300,
                                active = true
                            }
                        }
                    },

                    functions = {
                        time = function ()
                            return os.date("%H:%M", os.time())
                        end,

                        location = function ()
                            return u8:decode(item_list_departament_location[int_item_departament_location[0] + 1])
                        end
                    }
                }

                for index, category in pairs(categories.departament) do
                    local message_departament = string.format("/d [%s] - [%s]: %s", u8:decode(item_list_departament_from[int_item_departament_from[0] + 1]), u8:decode(item_list_departament_to[int_item_departament_to[0] + 1]), category["text_departament"])

                    if AnimButton(u8(category.name), imgui.ImVec2(imgui.GetContentRegionAvail().x, 35)) then
                        int_item_departament_to[0] = category["departament_selection"]

                        imgui.OpenPopup(u8(category.name))
                    end

                    if imgui.BeginPopupModal(u8(category.name), _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoScrollbar) then
                        imgui.SetWindowSizeVec2(imgui.ImVec2(500, 340))

                        imgui.PushItemWidth(475)
                        imgui.Text(u8("Нахождение:"))
                        imgui.Combo("##selectFounding", int_item_departament_location, ImItemsDepartamentLocation, #item_list_departament_location)

                        imgui.Text(u8("От:"))
                        imgui.Combo("##selectDepartamentFrom", int_item_departament_from, ImItemsDepartamentFrom, #item_list_departament_from)

                        imgui.Text(u8("Кому:"))
                        imgui.Combo("##selectDepartamentTo", int_item_departament_to, ImItemsDepartamentTo, #item_list_departament_to)
                        imgui.PopItemWidth()

                        imgui.Separator()

                        imgui.CenterText(u8(message_departament):gsub("{location}", u8(categories.functions.location())))

                        imgui.Separator()

                        if AnimButton(u8("Отправить"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                            sampSendChat(message_departament:gsub("{location}", categories.functions.location()))
                            sampSendChat(category["text_for_player"]:gsub("{time}", categories.functions.time()))

                            table.insert(timers, category["timer"])

                            saveConfig()

                            showNotification("success", "Сообщение в департамент отправлено!")
                            sendHelperMessage("Сообщение в департамент отправлено!")

                            imgui.CloseCurrentPopup()
                        end

                        if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                            imgui.CloseCurrentPopup()
                        end

                        imgui.End()
                    end
                end

                imgui.Separator()

                if AnimButton(u8("Редактирование"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 35)) then
                    imgui.OpenPopup(u8("Редактирование"))
                end

                if imgui.BeginPopupModal(u8("Редактирование"), _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoScrollbar) then
                    imgui.SetWindowSizeVec2(imgui.ImVec2(500, 220))

                    for index, category in pairs(categories.departament) do
                        if AnimButton(u8(category.name) .. "##" .. index, imgui.ImVec2(imgui.GetContentRegionAvail().x, 35)) then
                            ffi.copy(config.ui.departament.text_departament, u8(category.text_departament))
                            ffi.copy(config.ui.departament.text_for_player, u8(category.text_for_player))

                            imgui.OpenPopup(u8(string.format("Редактирование [%s]", category.name)))
                        end

                        if imgui.BeginPopupModal(u8(string.format("Редактирование [%s]", category.name)), _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoScrollbar) then
                            imgui.SetWindowSizeVec2(imgui.ImVec2(750, 210))

                            imgui.PushItemWidth(imgui.GetContentRegionAvail().x)
                            imgui.Text(u8("Сообщение в департамент:"))
                            if imgui.InputText("##textDepartament", config.ui.departament.text_departament, 256) then
                                text_for_departament[category.textIndex].text_departament = u8:decode(ffi.string(config.ui.departament.text_departament))
                                saveConfig()
                            end

                            imgui.Text(u8("Сообщение для игрока:"))
                            if imgui.InputText("##textForPlayer", config.ui.departament.text_for_player, 256) then
                                text_for_departament[category.textIndex].text_for_player = u8:decode(ffi.string(config.ui.departament.text_for_player))
                                saveConfig()
                            end
                            imgui.PopItemWidth()

                            imgui.Separator()

                            if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                                imgui.CloseCurrentPopup()
                            end

                            imgui.End()
                        end
                    end

                    imgui.Separator()

                    if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                        imgui.CloseCurrentPopup()
                    end

                    imgui.End()
                end

                imgui.EndTabItem()
                end

                if imgui.BeginTabItem(u8("Своё сообщение")) then
                    imgui.PushItemWidth(imgui.GetContentRegionAvail().x)

                    imgui.Text(u8("От:"))
                    imgui.Combo("##customFrom", int_custom_from, ImItemsDepartamentFrom, #item_list_departament_from)

                    imgui.Text(u8("Кому:"))
                    imgui.Combo("##customTo", int_custom_to, ImItemsDepartamentTo, #item_list_departament_to)

                    imgui.Text(u8("Сообщение:"))
                    imgui.InputTextWithHint("##customText", u8("Введите текст..."), config.ui.departament.custom, 256)
                    imgui.PopItemWidth()

                    imgui.Separator()

                    local preview = customRadioPrefix() .. u8:decode(ffi.string(config.ui.departament.custom))

                    imgui.TextWrapped(u8(preview))

                    imgui.Separator()

                    if AnimButton(u8("Отправить"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                        sendCustomRadio()
                    end

                    imgui.EndTabItem()
                end

                imgui.EndTabBar()
                end
            elseif activeTab[0] == 3 then
                if #timers ~= 0 then
                    for index, timer in pairs(timers) do
                        local width = imgui.GetContentRegionAvail().x

                        if AnimButton("##" .. index, imgui.ImVec2(width, 35)) then
                            timer.active = not timer.active

                            saveConfig()

                            showNotification("info", string.format("Таймер \"%s\" %s!", timer.name, timer.active and "включен" or "отключён"))
                            sendHelperMessage(string.format("Таймер \"%s\" %s!", timer.name, timer.active and "включен" or "отключён"))
                        end

                        drawList(width, 0.835, 0, 2, 2, u8(timer.name), os.date("!%H:%M:%S", timer.time))

                        if imgui.IsItemClicked(1) then
                            ffi.copy(config.ui.timer.name, u8(timer.name))
                            ffi.copy(config.ui.timer.time, tostring(timer.time))
                            config.ui.timer.active[0] = timer.active

                            imgui.OpenPopup(u8("Редактирование ##" .. index))
                        end

                        if imgui.BeginPopupModal(u8("Редактирование ##" .. index), _, imgui.WindowFlags.NoResize) then
                            imgui.SetWindowSizeVec2(imgui.ImVec2(500, 295))

                            imgui.PushItemWidth(475)
                            imgui.Text(u8("Время (секунды):"))
                            imgui.InputText(u8("##time"), config.ui.timer.time, 8)

                            imgui.Separator()

                            imgui.Text(u8("Название:"))
                            imgui.InputText(u8("##name"), config.ui.timer.name, 128)
                            imgui.PopItemWidth()

                            imgui.Separator()

                            if AnimButton(u8("Сохранить"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                                timer.name = u8:decode(ffi.string(config.ui.timer.name))
                                timer.time = tonumber(u8:decode(ffi.string(config.ui.timer.time)))
                                timer.active = config.ui.timer.active[0]

                                saveConfig()

                                imgui.CloseCurrentPopup()
                            end

                            if AnimButton(u8("Удалить"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                                table.remove(timers, index)

                                saveConfig()

                                imgui.CloseCurrentPopup()
                            end

                            if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                                imgui.CloseCurrentPopup()
                            end

                            imgui.End()
                        end

                        imgui.Separator()
                    end
                else
                    imgui.Text(u8("Таймеров нет!"))

                    imgui.Separator()
                end

                if AnimButton(u8("Добавить таймер"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                    table.insert(timers, {
                        name = "Новый таймер",
                        time = 60,
                        active = false
                    })

                    saveConfig()
                end
            elseif activeTab[0] == 9 then
                statsData.draw()
            elseif activeTab[0] == 10 then
                drawSmartKpk()
            elseif activeTab[0] == 8 then
                drawRpList()
            elseif activeTab[0] == 7 then
                imgui.CheckboxHint(u8("Окно погони"), config.ui.bools.chaseHud, u8("Показывает на экране окно с информацией о текущей погоне"), function ()
                    saveConfig()
                end)

                imgui.CheckboxHint(u8("Авто /pursuit"), config.ui.bools.autoPursuit, u8("Когда время погони истекло, /pursuit сам пропишется заново на того же игрока"), function ()
                    saveConfig()
                end)

                imgui.CheckboxHint(u8("Отключение эффектов от /pursuit"), config.ui.bools.offEffectPursuit, u8("При включении/выключении /pursuit эффекты от него выключатся"), function ()
                    saveConfig()
                end)

                imgui.CheckboxHint(u8("Показывать бинды в окне погони"), config.ui.bools.chaseKeysHud, u8("Список клавиш внизу окна погони. Сами клавиши продолжают работать"), function ()
                    saveConfig()
                end)

                imgui.Text(u8("Клавиши погони (нажмите кнопку, затем нужную клавишу):"))
                imgui.Separator()

                local chaseKeyDesc = { "Кинуть /z", "Выкинуть из транспорта (/pull)", "Надеть / снять наручники", "Вести / перестать вести" }

                for i = 1, 4 do
                    local label = (keyWait.mode == i) and u8("Нажмите клавишу...") or u8(getKeyName(chaseCfg[chaseKeyNames[i]]))

                    if AnimButton(label .. "##chasekey" .. i, imgui.ImVec2(160, 28)) then
                        keyWait.mode = i
                    end

                    imgui.SameLine()
                    imgui.AlignTextToFramePadding()
                    imgui.Text(u8("- " .. chaseKeyDesc[i]))

                    imgui.Separator()
                end

                if AnimButton(u8("Менеджер биндов погони"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                    config.ui.window.chaseBinds[0] = true
                end

                if AnimButton(u8("Переместить окно погони"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                    toggleChaseEdit()
                end

            elseif activeTab[0] == 4 then
                local green = imgui.ImVec4(0.24, 0.86, 0.52, 1.0)
                local red = imgui.ImVec4(1.0, 0.30, 0.30, 1.0)
                local gray = imgui.ImVec4(0.6, 0.63, 0.7, 1.0)
                local elapsed = os.time() - mask.since
                local limit, eternal = maskLimitSec()

                imgui.Text(u8("Состояние:"))
                imgui.SameLine()

                if mask.on then
                    imgui.TextColored(green, u8("маска надета"))
                else
                    imgui.TextColored(gray, u8("маска не надета"))
                end

                if mask.on then
                    imgui.Text(u8("Действует: ") .. fmtTime(elapsed))

                    if eternal then
                        imgui.Text(u8("Осталось: до смерти"))
                    elseif limit > 0 then
                        local remain = limit - elapsed

                        if remain > 0 then
                            imgui.Text(u8("Осталось: ") .. fmtTime(remain))
                        else
                            imgui.TextColored(red, u8("Время действия маски истекло!"))
                        end

                        imgui.ProgressBar(math.max(0, math.min(1, elapsed / limit)), imgui.ImVec2(-1, 16))
                    end
                end

                imgui.Separator()

                imgui.CheckboxHint(u8("Окно маски"), config.ui.bools.maskHud, u8("Показывает на экране, сколько времени действует надетая маска"), function ()
                    saveConfig()
                end)

                imgui.CheckboxHint(u8("Показывать окно всегда"), config.ui.bools.maskHudAlways, u8("Окно маски видно всегда, даже когда маска не надета. Если выключить - окно появляется только при надетой маске"), function ()
                    saveConfig()
                end)

                imgui.CheckboxHint(u8("Автонадевание маски"), config.ui.bools.maskAutoWear, u8("Если маска не надета - хелпер сам введёт команду надевания (после спавна).\nБыстро включить / выключить: /amask"), function ()
                    saveConfig()
                end)

                if config.ui.bools.maskAutoWear[0] then
                    imgui.CheckboxHint(u8("Автонадевание только в форме"), config.ui.bools.maskUniformOnly, u8("Маска надевается автоматически, только когда цвет вашего ника совпадает с цветом формы (ниже). Вне формы хелпер ничего не вводит"), function ()
                        saveConfig()
                    end)

                    local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
                    local myColor = myId and sampGetPlayerColor(myId) or 0

                    imgui.TextDisabled(u8(string.format("Цвет формы: 0x%06X  |  ваш цвет сейчас: 0x%08X  |  в форме: %s", config.ui.nums.uniformColor[0], myColor, mask.inUniform() and "да" or "нет")))

                    if AnimButton(withIcon("EYE_DROPPER", u8("Запомнить мой текущий цвет как цвет формы")), imgui.ImVec2(-1, 28)) then
                        config.ui.nums.uniformColor[0] = bit.band(myColor, 0xFFFFFF)

                        saveConfig()
                        notify("success", string.format("Цвет формы сохранён: 0x%06X", config.ui.nums.uniformColor[0]))
                    end

                    imgui.Separator()
                end

                imgui.Text(u8("Команда надевания маски:"))
                imgui.PushItemWidth(200)
                imgui.InputText("##maskCmd", config.ui.text.maskCmd, 32)
                if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end

                imgui.Text(u8("Задержка автонадевания после спавна (сек):"))
                imgui.SliderInt("##maskDelay", config.ui.nums.maskDelay, 0, 30)
                if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end

                imgui.Text(u8("Запасная длительность маски (мин), если сервер её не сообщил:"))
                imgui.SliderInt("##maskMinutes", config.ui.nums.maskMinutes, 0, 180)
                if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end
                imgui.PopItemWidth()

                imgui.Separator()

                if AnimButton(u8("Надеть маску сейчас"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                    wearMask()
                end

                if AnimButton(u8(mask.on and "Отметить: маска снята" or "Отметить: маска надета") .. "##maskManual", imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                    mask.on = not mask.on
                    mask.src = "chat"
                    mask.tries = 0

                    if mask.on then mask.since = os.time() else mask.endAt = os.clock() end
                end

                if AnimButton(u8("Переместить окно маски"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                    toggleMaskEdit()
                end
            elseif activeTab[0] == 5 then
                if imgui.BeginTabBar("SettingsTabs") then
                    if imgui.BeginTabItem(u8("Основные")) then
                        imgui.CheckboxHint(u8("Авто боди-камера"), config.ui.bools.autoBodyCam, u8("При спавне боди-камера будет включаться автоматически"), function ()
                            saveConfig()
                        end)

                        imgui.CheckboxHint(u8("Авто /take при изъятии"), config.ui.bools.autoTake, u8("При изъятии чего-либо незаконного у игрока - /take будет отправлен автоматически"), function ()
                            saveConfig()
                        end)

                        imgui.PushItemWidth(250)
                        imgui.Text(u8("Масштаб интерфейса (шрифт и окна):"))
                        imgui.SliderFloat("##fontScale", config.ui.nums.fontScale, 0.8, 1.6, "%.2f")
                        if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end
                        imgui.PopItemWidth()

                        imgui.PushItemWidth(250)
                        imgui.Text(u8("Прозрачность фона меню (текст не меняется):"))
                        imgui.SliderFloat("##menuAlpha", config.ui.nums.menuAlpha, 0.3, 1.0, "%.2f")
                        if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end
                        imgui.PopItemWidth()

                        imgui.CheckboxHint(u8("Автопринятие обыска"), config.ui.bools.autoAcceptSearch, u8("Если игрок предлагает вам обыск - хелпер сам примет предложение, окно предложения не появится"), function ()
                            saveConfig()
                        end)

                        imgui.CheckboxHint(u8("Жирный текст в списках"), config.ui.bools.boldText, u8("Утолщает текст в списках статей /asu, /agwarn, /aticket"), function ()
                            saveConfig()
                        end)

                        imgui.Separator()
                        imgui.Text(u8("Обновление скрипта (версия " .. tostring(thisScript().version) .. "):"))

                        imgui.PushItemWidth(-1)
                        imgui.InputText("##update_url", config.ui.text.update_url, 256)

                        if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end

                        imgui.PopItemWidth()

                        imgui.CheckboxHint(u8("Автообновление при запуске"), config.ui.bools.autoUpdate, u8("При запуске хелпер сверит версию с файлом по ссылке выше и, если там новее, заменит себя и перезагрузится. Старый файл сохраняется рядом как .bak"), function ()
                            saveConfig()
                        end)

                        if AnimButton(withIcon("ROTATE", u8("Проверить обновление")), imgui.ImVec2(-1, 30)) then
                            updater.start(true)
                        end

                        imgui.Separator()

                        imgui.CheckboxHint(u8("Женский персонаж"), config.ui.bools.female, u8("Для отыгровок: {sex} в тексте превращается в «а» (достал - достала)"), function ()
                            saveConfig()
                        end)

                        imgui.CheckboxHint(u8("Уведомления на экране"), config.ui.bools.notifications, u8("Всплывающие уведомления внизу экрана (сообщения в чат / консоль остаются)"), function ()
                            saveConfig()
                        end)

                        imgui.CheckboxHint(u8("Уведомления о выходе игроков"), config.ui.bools.quitNotify, u8("Над местом, где игрок покинул игру, появляется 3D-текст с причиной выхода и временем"), function ()
                            saveConfig()
                        end)

                        imgui.PushItemWidth(250)
                        imgui.Text(u8("Время показа уведомления о выходе (сек):"))
                        imgui.SliderInt("##quitDuration", config.ui.nums.quitDuration, 3, 60)
                        if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end

                        imgui.Text(u8("Радиус показа уведомления о выходе (м):"))
                        imgui.SliderInt("##quitRadius", config.ui.nums.quitRadius, 10, 200)
                        if imgui.IsItemDeactivatedAfterEdit() then saveConfig() end
                        imgui.PopItemWidth()

                        imgui.Separator()

                        if AnimButton(u8(logMessage and "Сообщения хелпера: консоль SampFuncs" or "Сообщения хелпера: чат") .. "##logSwitch", imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                            logMessage = not logMessage
                            saveConfig()
                        end

                        imgui.EndTabItem()
                    end

                    if imgui.BeginTabItem(u8("Бинды")) then
                        showHotkey("mainWindow", "Главное меню")
                        showHotkey("siren", "Сирена")
                        showHotkey("offerAccept", "Принять /offer")
                        showHotkey("offerDecline", "Отказаться от /offer")
                        showHotkey("searchedWindow", "Перемещение окна /awanted")

                        imgui.TextDisabled(u8("Клавиши погони настраиваются во вкладке \"Погоня\""))

                        imgui.EndTabItem()
                    end

                    if imgui.BeginTabItem(u8("Команды")) then
                        imgui.BeginChild("CommandList", imgui.ImVec2(0, -38), false)

                        for _, c in ipairs(commandList) do
                            imgui.TextColored(imgui.ImVec4(0.24, 0.86, 0.52, 1.0), u8(c[1]))
                            imgui.SameLine(170)
                            imgui.TextWrapped(u8(c[2]))
                            imgui.Separator()
                        end

                        imgui.EndChild()

                        if AnimButton(u8("Вывести список команд в чат"), imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                            printCommandsToChat()
                        end

                        imgui.EndTabItem()
                    end

                    imgui.EndTabBar()
                end
            elseif activeTab[0] == 6 then
                imgui.TextColored(imgui.ImVec4(0.6, 0.63, 0.7, 1.0), u8("Заметки, статьи, шаблоны. Окно блокнота также открывается командой /bl"))
                imgui.Separator()

                if AnimButton(withIcon("BOOK_OPEN", u8("Открыть блокнот")), imgui.ImVec2(imgui.GetContentRegionAvail().x, 35)) then
                    config.ui.window.notepad[0] = true
                end

                if AnimButton(withIcon("PLUS", u8("Новая запись")), imgui.ImVec2(imgui.GetContentRegionAvail().x, 35)) then
                    table.insert(notepad, { title = "Новая запись", field = "" })
                    activeNoteTab[0] = #notepad
                    saveConfig()

                    config.ui.window.notepad[0] = true
                end

                imgui.Separator()

                if #notepad > 0 then
                    imgui.Text(u8(string.format("Записей: %d", #notepad)))

                    for index, value in ipairs(notepad) do
                        if AnimButton(u8(value.title) .. "##quicknote" .. index, imgui.ImVec2(imgui.GetContentRegionAvail().x, 30)) then
                            activeNoteTab[0] = index
                            config.ui.window.notepad[0] = true
                        end
                    end
                else
                    imgui.Text(u8("Записей пока нет!"))
                end
            end

            imgui.EndChild()
            imgui.End()
        end
        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

imgui.OnFrame(
    function() return config.ui.window.wanted[0] or ui.wanted > 0.0 end,
    function()
        local alpha = HandleWindowAlpha(config.ui.window.wanted[0], "wanted")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local resX, resY = getScreenResolution()
        local sizeX, sizeY = 750, 750

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(math.min(sizeX * uiScale(), resX - 20), math.min(sizeY * uiScale(), resY - 20)), imgui.Cond.Always)

        imgui.PushFont(font)
        if imgui.Begin(u8("Умный розыск"), config.ui.window.wanted, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
            drawRpCancel()

            if #wanteds ~= 0 then
                local searchText = u8:decode(ffi.string(config.ui.search.description))

                imgui.PushItemWidth(725)
                imgui.InputTextWithHint("##search", u8("Поиск статьи..."), config.ui.search.description, 256)
                imgui.PopItemWidth()

                imgui.Separator()

                imgui.BeginChild("WantedList", imgui.ImVec2(0, 0), true, imgui.WindowFlags.NoScrollbar)

                for indexWanted, wanted in pairs(wanteds) do
                    -- поиск по главе и по её статьям (обычный текст, без шаблонов)
                    local needle = lower(searchText)
                    local groupHit = #needle == 0 or lower(tostring(wanted.description)):find(needle, 1, true) or lower(tostring(wanted.section)):find(needle, 1, true)
                    local visible = {}

                    for ci, child in ipairs(wanted.children or {}) do
                        if groupHit or lower(tostring(child.description)):find(needle, 1, true) or lower(tostring(child.section)):find(needle, 1, true) then
                            visible[#visible + 1] = { ci, child }
                        end
                    end

                    local is_match = #visible > 0 or (groupHit and #(wanted.children or {}) == 0)

                    RenderAnimated("wanted_group_" .. indexWanted, is_match, alpha, function ()
                        if #needle > 0 and imgui.SetNextItemOpen then imgui.SetNextItemOpen(true, imgui.Cond.Always) end

                        local is_open = imgui.CollapsingHeader(u8(string.format("Глава %s. %s", wanted.section, wanted.description)) .. "###wg" .. indexWanted)

                        RenderAnimated("wanted_child_" .. indexWanted, is_open, alpha, function ()
                            for _, item in ipairs(visible) do
                                local indexChildren, children = item[1], item[2]

                                local width = imgui.GetContentRegionAvail().x
                                local sectionW = math.min(width * 0.4, math.max(width * 0.0925, imgui.CalcTextSize(u8(children.section)).x + 24))
                                local descriptionMenu = fitText(children.description, width * 0.9425 - sectionW - 24)

                                if AnimButton("##" .. indexChildren, imgui.ImVec2(width, 35)) then
                                    config.ui.window.wanted[0] = false

                                    smartRun(config.ui.bools.asuRp[0], "asu", { id = tostring(targetID), number = tostring(children.level), arg = children.section })
                                end

                                drawList(width, sectionW / width, 0.9425, 2, 3, u8(children.section), u8(descriptionMenu), children.level .. " " .. fa.STAR)

                                if imgui.IsItemClicked(1) then
                                    setBuf(config.ui.punishment.section, u8(children.section), 64)
                                    setBuf(config.ui.punishment.description, u8(children.description), 4096)
                                    setBuf(config.ui.punishment.level, u8(children.level), 2)

                                    imgui.OpenPopup(u8("Редактирование ##" .. u8(children.section)))
                                end

                                if imgui.BeginPopupModal(u8("Редактирование ##" .. u8(children.section)), _, imgui.WindowFlags.NoResize) then
                                    imgui.SetWindowSizeVec2(imgui.ImVec2(750, config.ui.bools.redactMode[0] and 490 or 405))

                                    imgui.PushItemWidth(725)
                                    imgui.Text(u8("Статья:"))
                                    imgui.InputText("##section_children", config.ui.punishment.section, 64)

                                    imgui.Separator()

                                    imgui.Text(u8("Описание:"))
                                    imgui.InputTextMultiline("##description_children", config.ui.punishment.description, 4096)

                                    imgui.Separator()

                                    imgui.Text(u8("Уровень розыска:"))
                                    imgui.InputText("##level_children", config.ui.punishment.level, 2)
                                    imgui.PopItemWidth()

                                    imgui.Separator()

                                    if config.ui.bools.redactMode[0] then
                                        if AnimButton(u8("Сохранить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                            children.section = u8:decode(ffi.string(config.ui.punishment.section))
                                            children.description = u8:decode(ffi.string(config.ui.punishment.description))
                                            children.level = u8:decode(ffi.string(config.ui.punishment.level))

                                            saveConfig()

                                            imgui.CloseCurrentPopup()
                                        end

                                        if AnimButton(u8("Удалить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                            table.remove(wanted.children, indexChildren)

                                            if #wanted.children == 0 then
                                                table.remove(wanteds, indexWanted)
                                            end

                                            saveConfig()

                                            imgui.CloseCurrentPopup()
                                        end
                                    end

                                    if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                        imgui.CloseCurrentPopup()
                                    end

                                    imgui.End()
                                end
                            end

                            if config.ui.bools.redactMode[0] then
                                imgui.Separator()

                                if AnimButton(u8("Добавить статью в главу"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 30)) then
                                    table.insert(wanted.children, {
                                        section = "1.2",
                                        description = "Описание",
                                        level = 1
                                    })

                                    saveConfig()
                                end

                                if AnimButton(u8("Изменить главу"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 30)) then
                                    setBuf(config.ui.punishment.section, u8(wanted.section), 64)
                                    setBuf(config.ui.punishment.description, u8(wanted.description), 4096)

                                    imgui.OpenPopup(u8("Редактирование ##" .. indexWanted))
                                end

                                if imgui.BeginPopupModal(u8("Редактирование ##" .. indexWanted), _, imgui.WindowFlags.NoResize) then
                                    imgui.SetWindowSizeVec2(imgui.ImVec2(500, 425))

                                    imgui.PushItemWidth(475)
                                    imgui.Text(u8("Глава:"))
                                    imgui.InputText("##section", config.ui.punishment.section, 64)

                                    imgui.Separator()

                                    imgui.Text(u8("Описание:"))
                                    imgui.InputTextMultiline("##description", config.ui.punishment.description, 4096)
                                    imgui.PopItemWidth()

                                    imgui.Separator()

                                    if AnimButton(u8("Сохранить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                        wanted.section = u8:decode(ffi.string(config.ui.punishment.section))
                                        wanted.description = u8:decode(ffi.string(config.ui.punishment.description))

                                        saveConfig()

                                        imgui.CloseCurrentPopup()
                                    end

                                    if AnimButton(u8("Удалить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                        table.remove(wanteds, indexWanted)

                                        saveConfig()

                                        imgui.CloseCurrentPopup()
                                    end

                                    if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                        imgui.CloseCurrentPopup()
                                    end

                                    imgui.End()
                                end

                                if AnimButton(u8("Удалить главу"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 30)) then
                                    table.remove(wanteds, indexWanted)

                                    saveConfig()
                                end
                            end
                        end)
                    end)
                end

                if config.ui.bools.redactMode[0] then
                    if AnimButton(u8("Добавить главу"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                        table.insert(wanteds, {
                            section = "1.1 УК",
                            description = "Описание",
                            children = {
                                {
                                    section = "1.2 УК",
                                    description = "Описание",
                                    level = 1
                                }
                            }
                        })
                        saveConfig()
                    end
                end

                imgui.EndChild()
            else
                imgui.Text(u8("УК не настроено!"))

                if config.ui.bools.redactMode[0] then
                    if AnimButton(u8("Добавить главу"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                        table.insert(wanteds, {
                            section = "1.1 УК",
                            description = "Описание",
                            children = {
                                {
                                    section = "1.2 УК",
                                    description = "Описание",
                                    level = 1
                                }
                            }
                        })
                        saveConfig()
                    end
                end
            end

            imgui.End()
        end
        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

-- выдача ГПШ с РП-отыгровкой
local function sendGwarn(id, section)
    smartRun(config.ui.bools.gwarnRp[0], "gwarn", { id = tostring(id), arg = section })
end

imgui.OnFrame(
    function() return config.ui.window.federal[0] or ui.federal > 0.0 end,
    function()
        local alpha = HandleWindowAlpha(config.ui.window.federal[0], "federal")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local resX, resY = getScreenResolution()
        local sizeX, sizeY = 750, 750

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(math.min(sizeX * uiScale(), resX - 20), math.min(sizeY * uiScale(), resY - 20)), imgui.Cond.Always)

        imgui.PushFont(font)
        if imgui.Begin(u8("Умное ГПШ"), config.ui.window.federal, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
            drawRpCancel()

            if #federals ~= 0 then
                local searchText = u8:decode(ffi.string(config.ui.search.description))

                imgui.PushItemWidth(725)
                imgui.InputTextWithHint("##search", u8("Поиск статьи..."), config.ui.search.description, 256)
                imgui.PopItemWidth()

                imgui.Separator()

                imgui.BeginChild("FederalList", imgui.ImVec2(0, 0), true, imgui.WindowFlags.NoScrollbar)

                for indexFederal, federal in pairs(federals) do
                    local is_match = #searchText == 0 or (lower(tostring(federal.description)):find(lower(searchText), 1, true) or lower(tostring(federal.section)):find(lower(searchText), 1, true))

                    RenderAnimated("fed_item_" .. indexFederal, is_match, alpha, function ()
                        local width = imgui.GetContentRegionAvail().x

                        -- ширина колонки статьи подстраивается под длину текста (чтобы не наезжала на описание)
                        local sectionW = math.min(width * 0.4, math.max(width * 0.08, imgui.CalcTextSize(u8(federal.section)).x + 24))
                        local descriptionMenu = fitText(federal.description, width - sectionW - 24)

                        if AnimButton("##" .. indexFederal, imgui.ImVec2(width, 35)) then
                            config.ui.window.federal[0] = false

                            sendGwarn(targetID, federal.section)
                        end

                        drawList(width, sectionW / width, 0, 2, 2, u8(federal.section), u8(descriptionMenu))

                        if imgui.IsItemClicked(1) then
                            setBuf(config.ui.punishment.section, u8(federal.section), 64)
                            setBuf(config.ui.punishment.description, u8(federal.description), 4096)

                            imgui.OpenPopup(u8("Редактирование ##" .. indexFederal))
                        end

                        if imgui.BeginPopupModal(u8("Редактирование ##" .. indexFederal), _, imgui.WindowFlags.NoResize) then
                            imgui.SetWindowSizeVec2(imgui.ImVec2(750, config.ui.bools.redactMode[0] and 425 or 335))

                            imgui.PushItemWidth(725)
                            imgui.Text(u8("Статья:"))
                            imgui.InputText("##section_children", config.ui.punishment.section, 64)

                            imgui.Separator()

                            imgui.Text(u8("Описание:"))
                            imgui.InputTextMultiline("##description_children", config.ui.punishment.description, 4096)
                            imgui.PopItemWidth()

                            imgui.Separator()

                            if config.ui.bools.redactMode[0] then
                                if AnimButton(u8("Сохранить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                    federal.section = u8:decode(ffi.string(config.ui.punishment.section))
                                    federal.description = u8:decode(ffi.string(config.ui.punishment.description))

                                    saveConfig()

                                    imgui.CloseCurrentPopup()
                                end

                                if AnimButton(u8("Удалить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                    table.remove(federals, indexFederal)

                                    saveConfig()

                                    imgui.CloseCurrentPopup()
                                end
                            end

                            if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                imgui.CloseCurrentPopup()
                            end

                            imgui.End()
                        end
                    end)
                end

                if config.ui.bools.redactMode[0] then
                    if AnimButton(u8("Добавить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                        table.insert(federals, {
                            section = "1.1 ФП",
                            description = "Описание",
                        })

                        saveConfig()
                    end
                end

                imgui.EndChild()
            else
                imgui.Text(u8("ГПШ не настроено!"))

                if config.ui.bools.redactMode[0] then
                    if AnimButton(u8("Добавить"), imgui.ImVec2(imgui.GetWindowSize().x - 10, 35)) then
                        table.insert(federals, {
                            section = "1.1 ФП",
                            description = "Описание",
                        })

                        saveConfig()
                    end
                end
            end

            imgui.End()
        end
        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

imgui.OnFrame(
    function() return config.ui.window.administrative[0] or ui.admin > 0.0 end,
    function()
        local alpha = HandleWindowAlpha(config.ui.window.administrative[0], "admin")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local resX, resY = getScreenResolution()
        local sizeX, sizeY = 750, 750

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(math.min(sizeX * uiScale(), resX - 20), math.min(sizeY * uiScale(), resY - 20)), imgui.Cond.Always)

        imgui.PushFont(font)
        if imgui.Begin(u8("Умная выдача штрафов"), config.ui.window.administrative, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
            drawRpCancel()

            if #administratives ~= 0 then
                local searchText = u8:decode(ffi.string(config.ui.search.description))

                imgui.PushItemWidth(725)
                imgui.InputTextWithHint("##search", u8("Поиск статьи..."), config.ui.search.description, 256)
                imgui.PopItemWidth()

                imgui.Separator()

                imgui.BeginChild("AdminList", imgui.ImVec2(0, 0), true, imgui.WindowFlags.NoScrollbar)

                for indexAdministrative, administrative in pairs(administratives) do
                    local is_match = #searchText == 0 or (lower(tostring(administrative.description)):find(lower(searchText), 1, true) or lower(tostring(administrative.section)):find(lower(searchText), 1, true))

                    RenderAnimated("admin_item_" .. indexAdministrative, is_match, alpha, function ()
                        local width = imgui.GetContentRegionAvail().x
                        local sectionW = math.min(width * 0.4, math.max(width * 0.0775, imgui.CalcTextSize(u8(administrative.section)).x + 24))
                        local descriptionMenu = fitText(administrative.description, width * 0.87 - sectionW - 24)

                        if AnimButton("##" .. indexAdministrative, imgui.ImVec2(width, 35)) then
                            config.ui.window.administrative[0] = false

                            smartRun(config.ui.bools.ticketRp[0], "ticket", { id = tostring(targetID), arg = tostring(administrative.ticket) .. " " .. administrative.section })
                        end

                        drawList(width, sectionW / width, 0.87, 2, 3, u8(administrative.section), u8(descriptionMenu), "$" .. tostring(administrative.ticket):gsub("%D", ""):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", ""))

                        if imgui.IsItemClicked(1) then
                            setBuf(config.ui.punishment.section, u8(administrative.section), 64)
                            setBuf(config.ui.punishment.description, u8(administrative.description), 4096)
                            setBuf(config.ui.punishment.ticket, u8(administrative.ticket), 8)

                            imgui.OpenPopup(u8("Редактирование ##" .. indexAdministrative))
                        end

                        if imgui.BeginPopupModal(u8("Редактирование ##" .. indexAdministrative), _, imgui.WindowFlags.NoResize) then
                            imgui.SetWindowSizeVec2(imgui.ImVec2(800, config.ui.bools.redactMode[0] and 490 or 405))

                            imgui.PushItemWidth(775)
                            imgui.Text(u8("Статья:"))
                            imgui.InputText("##section", config.ui.punishment.section, 64)

                            imgui.Separator()

                            imgui.Text(u8("Описание:"))
                            imgui.InputTextMultiline("##description", config.ui.punishment.description, 4096)

                            imgui.Separator()

                            imgui.Text(u8("Штраф:"))
                            imgui.InputText("##ticket", config.ui.punishment.ticket, 8)
                            imgui.PopItemWidth()

                            imgui.Separator()

                            if config.ui.bools.redactMode[0] then
                                if AnimButton(u8("Сохранить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                    administrative.section = u8:decode(ffi.string(config.ui.punishment.section))
                                    administrative.description = u8:decode(ffi.string(config.ui.punishment.description))
                                    administrative.ticket = u8:decode(ffi.string(config.ui.punishment.ticket))

                                    saveConfig()

                                    imgui.CloseCurrentPopup()
                                end

                                if AnimButton(u8("Удалить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                    table.remove(administratives, indexAdministrative)

                                    saveConfig()

                                    imgui.CloseCurrentPopup()
                                end
                            end

                            if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                                imgui.CloseCurrentPopup()
                            end

                            imgui.End()
                        end
                    end)
                end

                if config.ui.bools.redactMode[0] then
                    if AnimButton(u8("Добавить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                        table.insert(administratives, {
                            section = "1.1 АК",
                            description = "Описание",
                            ticket = 100000
                        })

                        saveConfig()
                    end
                end

                imgui.EndChild()
            else
                imgui.Text(u8("АК не настроено!"))

                if config.ui.bools.redactMode[0] then
                    if AnimButton(u8("Добавить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 35)) then
                        table.insert(administratives, {
                            section = "1.1 АК",
                            description = "Описание",
                            ticket = 100000
                        })

                        saveConfig()
                    end
                end
            end

            imgui.End()
        end
        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

-- =========================================================
--                         БЛОКНОТ
-- =========================================================
local NOTE_SIZE = 131072
local noteBuf = imgui.new.char[NOTE_SIZE]()
local noteLoaded = nil
local noteDirty = false
local noteDirtyAt = 0

local articleTemplate = "Статья: \nСуть: \nНаказание: \nПримечание: \n"

imgui.OnFrame(
    function() return config.ui.window.notepad[0] or ui.notepad > 0.0 end,
    function()
        local alpha = HandleWindowAlpha(config.ui.window.notepad[0], "notepad")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local resX, resY = getScreenResolution()
        local sizeX, sizeY = math.min(1200, resX - 80), math.min(800, resY - 80)

        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(math.min(sizeX * uiScale(), resX - 20), math.min(sizeY * uiScale(), resY - 20)), imgui.Cond.Always)

        imgui.PushFont(font)
        if imgui.Begin(u8("Блокнот"), config.ui.window.notepad, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse) then
            imgui.BeginChild("SidePanelNotepad", imgui.ImVec2(200, 0), true, imgui.WindowFlags.NoScrollbar)

            imgui.PushItemWidth(-1)
            imgui.InputTextWithHint("##noteSearch", u8("Поиск..."), config.ui.text.noteSearch, 64)
            imgui.PopItemWidth()

            local query = lower(u8:decode(ffi.string(config.ui.text.noteSearch))):lower()

            imgui.BeginChild("NoteList", imgui.ImVec2(0, -84), false)

            for index, value in pairs(notepad) do
                local match = #query == 0
                    or lower(value.title or ""):lower():find(query, 1, true)
                    or lower(value.field or ""):lower():find(query, 1, true)

                if match then
                    NavButton(u8(value.title) .. "##" .. index, index, activeNoteTab)

                    if imgui.IsItemClicked(1) then
                        setBuf(config.ui.notepad.title, u8(value.title), 256)

                        imgui.OpenPopup(u8("Редактирование ##" .. index))
                    end

                    imgui.Separator()
                end

                if imgui.BeginPopupModal(u8("Редактирование ##" .. index), _, imgui.WindowFlags.NoResize) then
                    imgui.SetWindowSizeVec2(imgui.ImVec2(500, 202))

                    imgui.PushItemWidth(475)
                    imgui.InputText("##title", config.ui.notepad.title, 256)
                    imgui.PopItemWidth()

                    imgui.Separator()

                    if AnimButton(u8("Сохранить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 30)) then
                        value.title = u8:decode(ffi.string(config.ui.notepad.title))

                        saveConfig()

                        imgui.CloseCurrentPopup()
                    end

                    if AnimButton(u8("Удалить"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 30)) then
                        table.remove(notepad, index)

                        activeNoteTab[0] = math.max(1, math.min(activeNoteTab[0], #notepad))

                        saveConfig()

                        imgui.CloseCurrentPopup()
                    end

                    if AnimButton(u8("Закрыть"), imgui.ImVec2(imgui.GetWindowSize().x - 25, 30)) then
                        imgui.CloseCurrentPopup()
                    end

                    imgui.End()
                end
            end

            imgui.EndChild()

            if AnimButton(withIcon("PLUS", u8("Добавить запись")), imgui.ImVec2(-1, 35)) then
                table.insert(notepad, {
                    title = "Новая запись",
                    field = ""
                })

                saveConfig()

                activeNoteTab[0] = #notepad
            end

            if AnimButton(withIcon("FILE_LINES", u8("Новая статья (шаблон)")), imgui.ImVec2(-1, 35)) then
                table.insert(notepad, {
                    title = "Новая статья",
                    field = articleTemplate
                })

                saveConfig()

                activeNoteTab[0] = #notepad
            end

            imgui.EndChild()

            imgui.SameLine()

            imgui.BeginChild("NotepadContent", imgui.ImVec2(0, 0), true)

            local value = notepad[activeNoteTab[0]]

            if value then
                if noteLoaded ~= value then
                    setBuf(noteBuf, u8(value.field or ""), NOTE_SIZE)
                    noteLoaded = value
                end

                imgui.Text(u8(value.title))
                imgui.SameLine()
                imgui.TextDisabled(u8(string.format("(%d символов)", #(value.field or ""))))

                if AnimButton(withIcon("COPY", u8("Копировать")) .. "##noteCopy", imgui.ImVec2(120, 26)) then
                    imgui.SetClipboardText(ffi.string(noteBuf))

                    notify("success", "Текст записи скопирован!")
                end

                imgui.SameLine()

                if AnimButton(withIcon("CLONE", u8("Дублировать")) .. "##noteDup", imgui.ImVec2(120, 26)) then
                    table.insert(notepad, {
                        title = (value.title or "") .. " (копия)",
                        field = value.field or ""
                    })

                    activeNoteTab[0] = #notepad

                    saveConfig()
                end

                imgui.SameLine()

                if AnimButton(u8("Удалить") .. "##noteDel", imgui.ImVec2(120, 26)) then
                    imgui.OpenPopup(u8("Удаление записи"))
                end

                if imgui.BeginPopupModal(u8("Удаление записи"), nil, imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize) then
                    imgui.Text(u8("Удалить запись \"" .. (value.title or "") .. "\"?"))

                    imgui.Separator()

                    if AnimButton(u8("Да, удалить") .. "##noteDelYes", imgui.ImVec2(180, 30)) then
                        table.remove(notepad, activeNoteTab[0])

                        activeNoteTab[0] = math.max(1, math.min(activeNoteTab[0], #notepad))
                        noteLoaded = nil

                        saveConfig()

                        imgui.CloseCurrentPopup()
                    end

                    imgui.SameLine()

                    if AnimButton(u8("Отмена") .. "##noteDelNo", imgui.ImVec2(180, 30)) then
                        imgui.CloseCurrentPopup()
                    end

                    imgui.EndPopup()
                end

                imgui.Separator()

                local avail = imgui.GetContentRegionAvail()

                if imgui.InputTextMultiline("##notepad_field_" .. tostring(activeNoteTab[0]), noteBuf, NOTE_SIZE, imgui.ImVec2(avail.x, avail.y)) then
                    value.field = u8:decode(ffi.string(noteBuf))

                    noteDirty, noteDirtyAt = true, os.clock()
                end
            else
                imgui.Text(u8("Нет записей!"))
            end

            imgui.EndChild()

            imgui.End()
        end
        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

imgui.OnFrame(
    function() return config.ui.window.searched[0] or ui.searched > 0.0 end,
    function(player)
        -- курсор показывается только при открытом чате (или при перемещении окна), иначе окно не мешает игре
        player.HideCursor = not sampIsChatInputActive()

        local alpha = HandleWindowAlpha(config.ui.window.searched[0], "searched")
        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)
        imgui.SetNextWindowPos(imgui.ImVec2(settingsSearchedWindow.x, settingsSearchedWindow.y), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))

        imgui.PushFont(font)
        if imgui.Begin(u8("Список преступников"), config.ui.window.searched, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoScrollbar) then
            if moveSearchedWindow then
                player.HideCursor = false

                local cX, cY = getCursorPos()
                settingsSearchedWindow.x, settingsSearchedWindow.y = cX, cY

                if imgui.IsMouseClicked(0) then
                    saveConfig()

                    moveSearchedWindow, player.HideCursor = false, true
                end
            end

            if AnimButton("/awanted", imgui.ImVec2(425, 30)) then
                sampProcessChatInput("/awanted")
            end

            imgui.Separator()

            if #searched ~= 0 then
                for indexSearch, search in pairs(searched) do
                    imgui.Columns(4)

                    imgui.CenterColumnText(search.level .. " " .. fa.STAR)
                    imgui.SetColumnWidth(-1, 80)

                    imgui.NextColumn()

                    local nickCol = imgui.ImVec4(1, 1, 1, 1)
                    local sid = tonumber(search.id)

                    if sid and sampIsPlayerConnected(sid) then
                        local pc = sampGetPlayerColor(sid)

                        if pc ~= 0 then
                            nickCol = imgui.ImVec4(bit.band(bit.rshift(pc, 16), 0xFF) / 255, bit.band(bit.rshift(pc, 8), 0xFF) / 255, bit.band(pc, 0xFF) / 255, 1)
                        end
                    end

                    imgui.PushStyleColor(imgui.Col.Text, nickCol)
                    imgui.CenterColumnText(string.format("%s[%s]", search.nickname, search.id))
                    imgui.PopStyleColor()
                    imgui.SetColumnWidth(-1, 180)

                    imgui.NextColumn()

                    imgui.CenterColumnText(u8(search.distance))
                    imgui.SetColumnWidth(-1, 100)

                    imgui.NextColumn()

                    imgui.SetCursorPosY(imgui.GetCursorPosY() + 4)
                    imgui.PushStyleVarVec2(imgui.StyleVar.ButtonTextAlign, imgui.ImVec2(0.5, 0.85))

                    if AnimButton(fa.MAGNIFYING_GLASS .. "##" .. indexSearch, imgui.ImVec2(65, 30)) then
                        sampSendChat("/pursuit " .. search.id)
                    end

                    imgui.PopStyleVar()

                    imgui.Columns(1)
                    imgui.Separator()
                end
            else
                imgui.Text(u8("Не найдено преступников!"))
            end

            imgui.End()
        end
        imgui.PopFont()
        imgui.PopStyleVar()
    end
)

-- =========================================================
--                  КОМАНДЫ И СОБЫТИЯ
-- =========================================================
local registerCommandWithArgument = function (command, window)
    sampRegisterChatCommand(command, function (id)
        if #id == 0 then
            showNotification("error", "ID не указан!")
            return sendHelperMessage("ID не указан!")
        end

        targetID = tonumber(id)
        window[0] = not window[0]
    end)
end

local switchingWindow = function (command, window)
    sampRegisterChatCommand(command, function ()
        window[0] = not window[0]
    end)
end

local offerDebug = false

local offerFrom = nil
local offerX = { pending = nil, text = nil }   -- pending = { act = "accept"|"decline", at = время }

-- Ответ на диалог предложения. Возвращает true, если ответ отправлен.
-- Ищем нужное действие: по тексту кнопок диалога, затем по пунктам списка.
offerX.answer = function (act, dialogId, style, b1, b2, text)
    local want = act == "accept" and "прин" or "отк"   -- "Принять" / "Отказаться", "Отклонить"
    local lb1 = lower(tostring(b1 or "")):lower()
    local lb2 = lower(tostring(b2 or "")):lower()

    if lb1:find(want, 1, true) then
        sampSendDialogResponse(dialogId, 1, 0, "")

        return true
    end

    if lb2:find(want, 1, true) then
        sampSendDialogResponse(dialogId, 0, 0, "")

        return true
    end

    local idx, n, first = nil, -1, true

    for line in tostring(text or ""):gmatch("[^\n]+") do
        line = line:gsub("\r", "")

        if line:find("%S") then
            if not (style == 5 and first) then
                n = n + 1

                local low = lower(line):lower()

                if not line:find("^%s*%[%d+%]") and #low < 40 and low:find(want, 1, true) then
                    idx = idx or n
                end
            end

            first = false
        end
    end

    if idx then
        sampSendDialogResponse(dialogId, 1, idx, "")

        return true
    end

    return false
end

offerX.act = function (act, dialogId, style, b1, b2, text, structured)
    if offerX.answer(act, dialogId, style, b1, b2, text) then return end

    if structured then
        -- таблица предложений: выбираем первую строку, дальше ждём диалог с действиями
        offerX.pending = { act = act, at = os.clock() }

        sampSendDialogResponse(dialogId, 1, 0, "")
    else
        sampSendDialogResponse(dialogId, 1, act == "accept" and 2 or 3, "")
    end
end

-- Разбор диалога предложения.
-- Формат-таблица: "[1] Предлагает поздороваться.<TAB>Ник<TAB>0 сек. назад" (над ней строка-заголовок)
-- Возвращает: отправитель, суть предложения, найдено ли по структуре
local parseOffer = function (text)
    local lines = {}

    for line in text:gmatch("[^\n]+") do
        line = line:gsub("\r", "")

        if line:find("%S") then lines[#lines + 1] = line end
    end

    -- 1) строка таблицы: начинается с "[номер]"
    for _, line in ipairs(lines) do
        if line:find("^%s*%[%d+%]") then
            local cols = {}

            for col in line:gmatch("[^\t]+") do
                col = col:gsub("^%s+", ""):gsub("%s+$", "")

                if #col > 0 then cols[#cols + 1] = col end
            end

            local nick, action

            if #cols >= 2 then
                action = cols[1]:gsub("^%[%d+%]%s*", "")
                nick = cols[2]:match("([%w]+_[%w_]+)") or cols[2]
            else
                nick = line:match("([%w]+_[%w_]+)")

                if nick then
                    local from = line:find(nick, 1, true)

                    action = line:sub(1, from - 1):gsub("^%s*%[%d+%]%s*", ""):gsub("%s+$", "")
                end
            end

            if nick and #nick > 0 then
                return nick, action or "", true
            end
        end
    end

    -- 2) строки вида "Подпись: значение"
    local nick, action

    for _, line in ipairs(lines) do
        local label, value = line:match("^(.-):%s*(.+)$")

        if label and value then
            local low = lower(label):lower()

            if low:find("отправ", 1, true) or low:find("от кого", 1, true) or low:find("игрок", 1, true) then
                nick = nick or value
            elseif low:find("суть", 1, true) or low:find("предложен", 1, true) then
                action = action or value
            end
        end
    end

    if nick or action then
        return nick, action, true
    end

    -- 3) запасной вариант: первые строки, кроме заголовка таблицы
    local rest = {}

    for _, line in ipairs(lines) do
        if not (line:find("Когда", 1, true) and line:find("Отправил", 1, true)) then
            rest[#rest + 1] = line
        end
    end

    return rest[1], rest[2], false
end

sampev.onServerMessage = function (color, text)
    local textWithoutHex = text:gsub("{......}", "")

    -- ChaseTracker: слежение за ходом погони
    chaseOnMessage(textWithoutHex)
    statsData.onMessage(textWithoutHex)
    maskOnMessage(textWithoutHex)

    -- /afind: игрок в интерьере - не останавливаемся, ищем дальше; сообщения /find скрываем
    if afind then
        if textWithoutHex:find("Игрок находится в каком%-то здании") then
            if not afindX.inside then
                afindX.inside = true

                sendHelperMessage("Игрок в здании - /afind продолжает поиск.")
            end

            return false
        end

        if textWithoutHex:find("Местоположение .- отмечено на карте красным маркером") then
            afindX.inside = false

            return false
        end
    end

    if afind then
        for _, error in pairs(afindErrors) do
            if textWithoutHex:find(error) then
                afind = false

                showNotification("error", "/afind прекратил свою работу из-за ошибки!")
                sendHelperMessage("/afind прекратил свою работу из-за ошибки!")
            end
        end
    end

    if config.ui.bools.autoPursuit[0] and pursuitID and textWithoutHex:find("Преследование за", 1, true) and textWithoutHex:find("время погони истекло", 1, true) then
        local again = pursuitID

        lua_thread.create(function ()
            wait(400)

            sampSendChat("/pursuit " .. again)
        end)
    end

    if searchWanted and (textWithoutHex:find("^%[Ошибка%] Используй%: %/wanted %[уровень розыска 1%-6%]") or textWithoutHex:find("^%[Ошибка%] Игроков с таким уровнем розыска нету!")) then
        return false
    end

    if bodyCamActive and textWithoutHex:find("^%[Ошибка%] Бодикамера уже активирована") then
        return false
    end

    local isOfferMsg = textWithoutHex:find("^%s*%[Новое предложение%]") ~= nil
    local offerSender

    if isOfferMsg then
        -- "от игрока Nick", "Игрок Nick [ID: 5] предлагает вам ..."
        offerSender = textWithoutHex:match("от игрока ([%w_]+)") or textWithoutHex:match("^%s*%[Новое предложение%]%s*Игрок ([%w_]+)")

        local what = textWithoutHex:match("предлагает вам (.-)%s*$")

        if what and #what > 0 then offerX.text = what end
    end

    if offerSender then offerFrom = offerSender end

    if not offerActive and isOfferMsg then
        offerActive = true

        sampSendChat("/offer")
    end
end

sampev.onShowDialog = function (dialogId, style, title, button1, button2, text)
    local textWithoutHex = text:gsub("{......}", "")

    -- ответ на /stats, который запросили из вкладки "Статистика"
    if statsData.capture and os.clock() - statsData.capture < 4 then
        statsData.capture = nil
        statsData.raw = textWithoutHex
        statsData.auto = statsData.parse(textWithoutHex)
        statsData.synced = false

        saveConfig()

        sampSendDialogResponse(dialogId, 0, 0, "")

        notify("success", "Статистика обновлена")

        return false
    end

    if searchWanted and dialogId == 1780 then
        for line in textWithoutHex:gmatch("[^\n]+") do
            local nickname, id, level, distance = line:match("(.+)%((%d+)%)%s+(%d) уровень%s+%[(.+)%]")

            if nickname and id and level and distance then
                if distance:find("в интерьере") then
                    distance = "В интерьере"
                end

                table.insert(searched, {
                    nickname = nickname,
                    id = id,
                    level = level,
                    distance = distance
                })
            end
        end

        return false
    end

    if offerX.pending then
        local pend = offerX.pending

        offerX.pending = nil

        if os.clock() - pend.at < 4 then
            if offerDebug then
                sendHelperMessage(string.format("[предложение] второй диалог %d, стиль %s, кнопки: %s | %s", dialogId, tostring(style), tostring(button1), tostring(button2)))

                for line in textWithoutHex:gmatch("[^\n]+") do
                    sendHelperMessage("[предложение] " .. line)
                end
            end

            if offerX.answer(pend.act, dialogId, style, button1, button2, textWithoutHex) then
                return false
            end
        end
    end

    if offerActive then
        if dialogId == 25685 then
            sampSendDialogResponse(dialogId, 1, 0, "")
            return false
        end

        if dialogId == 25686 then
            if offerDebug then
                sendHelperMessage(string.format("[предложение] диалог %d, стиль %s, заголовок: %s, кнопки: %s | %s", dialogId, tostring(style), tostring(title), tostring(button1), tostring(button2)))

                for line in textWithoutHex:gmatch("[^\n]+") do
                    sendHelperMessage("[предложение] " .. line)
                end
            end

            local nickname, action, structured = parseOffer(textWithoutHex)

            if not structured and offerFrom then
                nickname = offerFrom
            end

            if (not action or action == "?" or #action == 0) and offerX.text then action = offerX.text end

            local shownAction = tostring(action or "?"):gsub(":CASH:", "$")

            if config.ui.bools.autoAcceptSearch[0] and lower(shownAction):find("обыск", 1, true) then
                notify("info", "Автопринятие обыска от " .. tostring(nickname or "?"))

                offerX.act("accept", dialogId, style, button1, button2, textWithoutHex, structured)

                return false
            end

            OfferMenu.show(
                nickname or "?",
                shownAction,
                decodeJson(binds.offerAccept),
                decodeJson(binds.offerDecline),
                function ()
                    offerX.act("accept", dialogId, style, button1, button2, textWithoutHex, structured)
                end,
                function ()
                    offerX.act("decline", dialogId, style, button1, button2, textWithoutHex, structured)
                end,
                function ()
                    offerX.act("decline", dialogId, style, button1, button2, textWithoutHex, structured)
                end
            )

            return false
        end
    end
end

sampev.onSendCommand = function (command)
    crash.cmd = command:match("^(/%S+)") or ""

    if rpHandleCommand(command) then return false end

    takeID = command:match("^/take (.+)") or takeID

    local newPursuit = command:match("^/pursuit%s+(%d+)")

    if newPursuit then pursuitID = newPursuit end

    -- ручное отключение погони командой /pursuit без аргументов или /stop - автоповтор не нужен
    if command:lower():match("^/pursuit%s*$") then pursuitID = nil end

    local maskCmd = ffi.string(config.ui.text.maskCmd):lower()
    local first = command:lower():match("^(/%S+)")

    if first == "/rec" or first == "/reconnect" then maskReset() end

    if #maskCmd > 0 and first then
        if maskCmd:sub(1, 1) ~= "/" then maskCmd = "/" .. maskCmd end

        if first == maskCmd then maskCmdAt = os.clock() end
    end
end

sampev.onSendDialogResponse = function (dialogId, button, listboxId, input)
    if config.ui.bools.autoTake[0] and dialogId == 88 and button == 1 and takeID then
        sampSendChat("/take " .. takeID)
    end
end

-- сброс состояния при спавне / смерти / разрыве соединения
sampev.onSendClientJoin = function () bodyCamActive = false; maskReset() end
sampev.onConnectionClosed = function () bodyCamActive = false; maskReset() end
sampev.onConnectionRejected = function () bodyCamActive = false; maskReset() end

sampev.onSendSpawn = function ()
    bodyCamActive = false
    mask.spawnAt = os.clock()
    maskReset()
    mask.canAuto = true
end

-- погибает преследуемый -> погоня окончена
sampev.onPlayerDeathNotification = function (killerId, killedId, reason)
    if chase.active and killedId == chase.id then
        stopChase()
    end
end

sampev.onSendDeathNotification = function (reason, killerId)
    bodyCamActive = false
    mask.tries = 0

    -- мы погибли -> погоня окончена
    if chase.active then
        stopChase()
    end

    maskReset()
end

-- quit_notify: уведомления о выходе игроков рядом
local quitDebug = false
local quitLastErr = 0

local quitReport = function (text)
    if quitDebug then
        sendHelperMessage("[выход] " .. text)
    end
end

local quitHandle = function (player_id, reason)
    if not config.ui.bools.quitNotify[0] then
        return quitReport("уведомления выключены в настройках")
    end

    local result, player_char = sampGetCharHandleBySampPlayerId(player_id)

    if not result then
        return quitReport(string.format("игрок %d не в зоне стрима - позиции нет", player_id))
    end

    local px, py, pz = getCharCoordinates(player_char)
    local mx, my, mz = getCharCoordinates(PLAYER_PED)
    local dist = getDistanceBetweenCoords3d(px, py, pz, mx, my, mz)

    if dist > config.ui.nums.quitRadius[0] then
        return quitReport(string.format("игрок %d слишком далеко (%d м)", player_id, dist))
    end

    local nickname = sampGetPlayerNickname(player_id)
    local message = table.concat({
        ("Игрок %s(%d) покинул игру"):format(nickname, player_id),
        "",
        qn.reasons[reason] or "Неизвестная причина",
        ("Время: %s"):format(os.date("%H:%M:%S"))
    }, "\n")

    if qnCreate(px, py, pz, message) then
        quitReport(string.format("создано уведомление: %s (%d)", nickname, player_id))
    else
        sendHelperMessage("Не удалось создать уведомление о выходе игрока (нет свободных ID 3D-текста).")
    end
end

sampev.onPlayerQuit = function (player_id, reason)
    local ok, err = pcall(quitHandle, player_id, reason)

    if not ok and os.clock() - quitLastErr > 5 then
        quitLastErr = os.clock()

        sendHelperMessage("Ошибка уведомления о выходе игрока: " .. tostring(err))
    end
end

sampev.onCreate3DText = function (id, color, pos, dist, testLOS, playerID, vehicleID, text)
    qn.pool3d[id] = true

    if qn.notifies[id] ~= nil then
        qn.notifies[id] = nil
    end
end

sampev.onRemove3DTextLabel = function (id)
    qn.pool3d[id] = nil

    if qn.notifies[id] ~= nil then
        return false
    end
end

local hi = function ()
    showNotification("success", "Falcone Helper инициализирован!")

    sendHelperMessage("Falcone Helper инициализирован!")
    sendHelperMessage("Меню хелпера: F3 (меняется в Настройки - Бинды). Меню: /fh. Список команд: /fhelp")
    sendHelperMessage("В консоль SampFuncs написаны все команды для хелпера и их описание!")

    for _, c in ipairs(commandList) do
        print(c[1] .. " - " .. c[2])
    end

end

addEventHandler("onReceivePacket", function (id, bs)
    if id == 220 then
        raknetBitStreamIgnoreBits(bs, 8)
        if raknetBitStreamReadInt8(bs) == 16 then
            raknetBitStreamIgnoreBits(bs, 32)
            local length = raknetBitStreamReadInt16(bs)
            local encoded = raknetBitStreamReadInt8(bs)
            if length > 0 then
                local text = (encoded ~= 0) and raknetBitStreamDecodeString(bs, length + encoded) or raknetBitStreamReadString(bs, length)

                if config.ui.bools.offEffectPursuit[0] and (text:find("frontend/effects/effect_damage2/index.html") or text:find("frontend/effects/effect_blood_pulse/index.html")) then
                    return false
                end
            end
        end
    end
end)

local mainToggleAt = 0

local toggleMainWindow = function ()
    local now = os.clock()

    if now - mainToggleAt < 0.25 then return end   -- одно нажатие = одно срабатывание

    if config.ui.window.main[0] then
        mainToggleAt = now
        config.ui.window.main[0] = false
    elseif not sampIsChatInputActive() and not sampIsDialogActive() and not isSampfuncsConsoleActive() then
        mainToggleAt = now
        config.ui.window.main[0] = true
    end
end

-- запасное срабатывание клавиши меню: работает и тогда, когда библиотека хоткеев "потеряла" клавишу после сворачивания игры
local mainKeysRaw, mainKeys = nil, {}

local mainHotkeyTick = function ()
    if config.ui.window.main[0] and activeTab[0] == 5 then return end   -- в настройках клавишу могут переназначать

    if binds.mainWindow ~= mainKeysRaw then
        mainKeysRaw = binds.mainWindow
        mainKeys = decodeJson(binds.mainWindow) or {}
    end

    local n = #mainKeys

    if n == 0 then return end

    if wasKeyPressed(mainKeys[n]) then
        for i = 1, n - 1 do
            if not isKeyDown(mainKeys[i]) then return end
        end

        toggleMainWindow()
    end
end

local hotkeys = function ()
    hotkey.RegisterHotKey("mainWindow", false, decodeJson(binds.mainWindow), function ()
        toggleMainWindow()
    end)

    hotkey.RegisterHotKey("siren", false, decodeJson(binds.siren), function ()
        if not sampIsCursorActive() and not sampIsDialogActive() then
            if isCharInAnyCar(PLAYER_PED) and getDriverOfCar(storeCarCharIsInNoSave(PLAYER_PED)) == PLAYER_PED then
                sampProcessChatInput("/siren")
            end
        end
    end)

    hotkey.RegisterHotKey("offerAccept", false, decodeJson(binds.offerAccept), function ()
        OfferMenu.triggerAccept()
    end)

    hotkey.RegisterHotKey("offerDecline", false, decodeJson(binds.offerDecline), function ()
        OfferMenu.triggerDecline()
    end)

    hotkey.RegisterHotKey("searchedWindow", false, decodeJson(binds.searchedWindow), function ()
        if config.ui.window.searched[0] then
            moveSearchedWindow = not moveSearchedWindow
        end
    end)
end

local registerCommands = function ()
    registerCommandWithArgument("asu", config.ui.window.wanted)
    registerCommandWithArgument("agwarn", config.ui.window.federal)
    registerCommandWithArgument("aticket", config.ui.window.administrative)

    switchingWindow("bl", config.ui.window.notepad)
    switchingWindow("rpcmds", config.ui.window.rpcmds)
    switchingWindow("fh", config.ui.window.main)

    sampRegisterChatCommand("afind", function (id)
        if #id == 0 then
            if afind then
                afind = false
                afindX.inside = false

                showNotification("success", "/afind отключён!")
                return sendHelperMessage("/afind отключён!")
            end

            showNotification("error", "ID не указан!")
            return sendHelperMessage("ID не указан!")
        end

        targetID = tonumber(id)

        if targetID < 0 or targetID > 999 then
            showNotification("error", "ID должен быть от 0 до 999!")
            return sendHelperMessage("ID должен быть от 0 до 999!")
        end

        -- повторный /afind с тем же ID выключает поиск
        if afind and afindX.target == targetID then
            afind = false
            afindX.inside = false

            showNotification("success", "/afind отключён!")
            return sendHelperMessage("/afind отключён!")
        end

        afind = true
        afindX.inside = false
        afindX.target = targetID

        showNotification("success", string.format("Ищу по /find игрока с ID %d! Повторите /afind %d, чтобы остановить.", targetID, targetID))
        sendHelperMessage(string.format("Ищу по /find игрока с ID %d!", targetID))
    end)

    sampRegisterChatCommand("log", function ()
        logMessage = not logMessage

        saveConfig()

        showNotification("info", string.format("Теперь сообщения от хелпера выводятся в %s!", logMessage and "лог SampFuncs" or "чат"))
        sendHelperMessage(string.format("Теперь сообщения от хелпера выводятся в %s!", logMessage and "лог SampFuncs" or "чат"))
    end)

    sampRegisterChatCommand("awanted", function ()
        if rpBusy or searchWanted then
            return sendHelperMessage("Подождите, сейчас уже идёт отыгровка или поиск.")
        end

        lua_thread.create(function ()
            searchWanted, searched, config.ui.window.searched[0] = true, {}, true

            rpStopFlag = false
            rpProgress.i, rpProgress.n = 0, 7

            showNotification("info", "Составляю список преступников...")
            sendHelperMessage("Составляю список преступников...")

            for i = 1, 7 do
                if rpStopFlag then break end

                rpProgress.i = i

                sampSendChat("/wanted " .. i)
                wait(1000)
            end

            searchWanted = false

            if rpStopFlag then
                rpStopFlag = false

                showNotification("error", "Поиск преступников остановлен")

                return sendHelperMessage("Поиск преступников остановлен.")
            end

            if #searched ~= 0 then
                showNotification("success", string.format("Найдено преступников: %s", #searched))
                sendHelperMessage("Список преступников составлен!")
                sendHelperMessage(string.format("Найдено преступников: %s", #searched))
            else
                showNotification("error", "Список преступников пуст!")
                sendHelperMessage("Список преступников пуст!")
            end
        end)
    end)

    sampRegisterChatCommand("siren", function ()
        if isCharInAnyCar(PLAYER_PED) then
            local car = storeCarCharIsInNoSave(PLAYER_PED)

            if getDriverOfCar(car) ~= PLAYER_PED then
                showNotification("error", "Вы должны быть водителем этого транспорта!")
                return sendHelperMessage("Вы должны быть водителем этого транспорта!")
            end

            switchCarSiren(car, not isCarSirenOn(car))
            sendHelperMessage(string.format("Мигалки %s!", isCarSirenOn(car) and "включены" or "выключены"))
        else
            showNotification("error", "Вы должны находиться в транспорте!")
            sendHelperMessage("Вы должны находиться в транспорте!")
        end
    end)

    -- === ChaseTracker ===
    sampRegisterChatCommand("chasemove", toggleChaseEdit)

    sampRegisterChatCommand("chasebinds", function ()
        config.ui.window.chaseBinds[0] = not config.ui.window.chaseBinds[0]
    end)

    local registerKeyCommand = function (command, mode, label)
        sampRegisterChatCommand(command, function ()
            keyWait.mode = mode

            sendHelperMessage("{FFFF00}Нажмите клавишу для " .. label .. "... (ESC - отмена)")
        end)
    end

    registerKeyCommand("chasesetkey", 1, "/z")
    registerKeyCommand("chasesetpull", 2, "/pull")
    registerKeyCommand("chasesetcuff", 3, "/cuff")
    registerKeyCommand("chasesetgotome", 4, "/gotome")

    sampRegisterChatCommand("chasestop", function ()
        if chase.active then
            stopChase()

            sendHelperMessage("Погоня скрыта вручную.")
        end
    end)

    -- === Маска ===
    sampRegisterChatCommand("maskhud", function ()
        config.ui.bools.maskHud[0] = not config.ui.bools.maskHud[0]

        saveConfig()

        notify("info", string.format("Окно маски %s!", config.ui.bools.maskHud[0] and "включено" or "отключено"))
    end)

    sampRegisterChatCommand("maskmove", toggleMaskEdit)

    sampRegisterChatCommand("amask", function ()
        config.ui.bools.maskAutoWear[0] = not config.ui.bools.maskAutoWear[0]
        mask.tries = 0

        saveConfig()

        notify("info", string.format("Автонадевание маски %s!", config.ui.bools.maskAutoWear[0] and "включено" or "отключено"))
    end)

    sampRegisterChatCommand("maskwear", wearMask)

    sampRegisterChatCommand("maskdebug", function ()
        maskDebug = not maskDebug

        sendHelperMessage(string.format("Отладка сообщений о маске %s!", maskDebug and "включена" or "отключена"))
    end)

    sampRegisterChatCommand("offerdebug", function ()
        offerDebug = not offerDebug

        sendHelperMessage(string.format("Отладка окна предложений %s!", offerDebug and "включена" or "отключена"))
    end)

    sampRegisterChatCommand("quittest", function ()
        local x, y, z = getCharCoordinates(PLAYER_PED)
        local id = qnCreate(x, y, z + 0.5, "Тест уведомления о выходе\nВремя: " .. os.date("%H:%M:%S"))

        if id then
            notify("success", "Тестовое уведомление создано рядом с вами!")
        else
            notify("error", "Не удалось создать тестовое уведомление!")
        end
    end)

    sampRegisterChatCommand("quitdebug", function ()
        quitDebug = not quitDebug

        sendHelperMessage(string.format("Отладка уведомлений о выходе %s!", quitDebug and "включена" or "отключена"))
    end)

    sampRegisterChatCommand("chasecolor", function (arg)
        local id = tonumber(arg) or chase.id

        if not id or id < 0 or not sampIsPlayerConnected(id) then
            return sendHelperMessage("Укажите ID игрока: /chasecolor [id]")
        end

        local pc = sampGetPlayerColor(id)
        local streamed = sampGetCharHandleBySampPlayerId(id) and "да" or "нет"

        sendHelperMessage(string.format("%s[%d]: цвет 0x%08X, прозрачность %d, в зоне видимости: %s, маска по цвету: %s",
            sampGetPlayerNickname(id), id, pc, bit.band(bit.rshift(pc, 24), 0xFF), streamed, maskOnById(id) and "да" or "нет"))
    end)

    sampRegisterChatCommand("cloudupdate", function ()
        for _, name in ipairs(cloud.names) do cloud.start(name, true) end
    end)

    sampRegisterChatCommand("mystats", function ()
        statsData.request()
    end)

    sampRegisterChatCommand("rpstop", function ()
        if rpBusy or searchWanted then
            rpStopFlag = true
        else
            sendHelperMessage("Сейчас нет активной отыгровки.")
        end
    end)

    sampRegisterChatCommand("chasedebug", function ()
        chaseDebug = not chaseDebug

        sendHelperMessage(string.format("Отладка сообщений о погоне %s!", chaseDebug and "включена" or "отключена"))
    end)

    -- === Справка ===
    sampRegisterChatCommand("fhelp", printCommandsToChat)
    sampRegisterChatCommand("fhcrash", function ()
        local f = io.open(crash.file, "rb")

        if not f then return sendHelperMessage("Краш-журнал пуст: ошибок не было.") end

        local content = f:read("*a") or ""
        f:close()

        local lines = {}

        for line in content:gmatch("[^\r\n]+") do
            if line:find("^%[%d%d%d%d%-") then lines[#lines + 1] = line end
        end

        if #lines == 0 then return sendHelperMessage("Краш-журнал пуст: ошибок не было.") end

        for i = math.max(1, #lines - 3), #lines do
            sendHelperMessage(lines[i]:sub(1, 400))
        end

        sendHelperMessage("Полный журнал: moonloader\\config\\Falcone-Helper-crash.log")
    end)

    sampRegisterChatCommand("fhupdate", function ()
        updater.start(true)
    end)
end

local startThreads = function ()
    lua_thread.create(function ()
        while true do wait(0)
            if afind then
                sampSendChat("/find " .. targetID)
                wait(2000)
            end
        end
    end)

    lua_thread.create(function ()
        while true do wait(1000)
            local changed = false

            for index = #timers, 1, -1 do
                local timer = timers[index]

                if timer.active then
                    if type(timer.time) ~= "number" then timer.time = 0 end

                    timer.time = timer.time - 1
                    changed = true

                    if timer.time <= 0 then
                        table.remove(timers, index)

                        showNotification("info", string.format("Таймер \"%s\" закончился!", timer.name))
                        sendHelperMessage(string.format("Таймер \"%s\" закончился!", timer.name))
                    end
                end
            end

            if changed then saveConfig() end
        end
    end)
end

local configLoaded = false

function main()
    while not isSampAvailable() do wait(0) end
    repeat wait(0) until sampIsLocalPlayerSpawned()

    loadConfig()

    crash.check()

    local sx, sy = getScreenResolution()

    if not chaseCfg.isSetup then
        chaseCfg.x = sx - 290
        chaseCfg.y = 320
        chaseCfg.isSetup = true
    end

    if not maskCfg.isSetup then
        maskCfg.x = sx - 260
        maskCfg.y = 20
        maskCfg.isSetup = true
    end

    saveConfig()
    configLoaded = true

    hi()

    hotkeys()

    registerCommands()

    startThreads()

    while true do wait(0)
        if gamePaused() then
            -- игра свёрнута / на паузе: ничего не считаем и не рисуем
            wait(100)
        else
            for i, timer in pairs(timers) do
                if timer.active then
                    renderFontDrawText(renderFont, string.format("%s: %s", timer.name, os.date("!%H:%M:%S", timer.time)), 55, (bodyCamActive and 705 or 775) - (i + 1) * 20, 0xFFFFFFFF, false)
                end
            end

            if sampIsLocalPlayerSpawned() then
                if not bodyCamActive and config.ui.bools.autoBodyCam[0] then
                    bodyCamActive = true

                    sampSendChat("/bodycamera")
                end
            end

            mainHotkeyTick()
            chaseTick()
            maskTick()
            rpTick()
            cloud.tick()
            updater.tick()
            crash.tick()

            -- отложенное сохранение блокнота (не пишем файл на каждую букву)
            if noteDirty and (os.clock() - noteDirtyAt > 1.0 or not config.ui.window.notepad[0]) then
                noteDirty = false

                saveConfig()
            end
        end
    end
end

function onScriptTerminate(script, isQuit)
    if script == thisScript() then
        crash.clean()

        for id in pairs(qn.notifies) do
            qnRemove(id)
        end

        if editMode.enabled or maskEdit.enabled then
            showCursor(false)
        end

        if configLoaded then
            saveConfig()
        end
    end
end

addEventHandler("onWindowMessage", function (msg, wp, lp)
    for name, window in pairs(config.ui.window) do
        if name ~= "searched" then
            if wp == 0x1B and window[0] then
                if msg == 0x100 then
                    consumeWindowMessage(true, false)
                end

                if msg == 0x101 then
                    window[0] = false
                end
            end
        end
    end
end)