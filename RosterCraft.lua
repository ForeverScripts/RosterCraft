local ADDON_NAME, ns = ...

-- Constants
local MILESTONES = { 150, 225, 300 }
local MAX_SKILL = 300
local CAP_WARNING_THRESHOLD = 5
local STALE_DAYS_SECONDS = 7 * 24 * 3600

-- Modern "Flat Dark Fantasy" color palette
local C = {
    bgMain     = { 0.07, 0.08, 0.11, 0.94 },
    bgHeader   = { 0.11, 0.13, 0.17, 0.98 },
    bgCard     = { 0.12, 0.14, 0.19, 0.88 },
    bgCardHov  = { 0.16, 0.19, 0.25, 0.95 },
    border     = { 0.23, 0.26, 0.32, 1.00 },
    borderGold = { 0.85, 0.68, 0.20, 0.85 },
    craft      = { 0.18, 0.80, 0.44, 0.95 },
    gather     = { 0.20, 0.60, 0.86, 0.95 },
    nearCap    = { 0.95, 0.61, 0.07, 0.95 },
    master     = { 1.00, 0.82, 0.00, 0.95 },
    tabActive  = { 0.20, 0.24, 0.32, 1.00 },
    tabIdle    = { 0.09, 0.10, 0.14, 0.90 },
    muted      = { 0.55, 0.60, 0.68, 1.00 },
}

local function DetectDefaultLang()
    local loc = GetLocale and GetLocale() or "enUS"
    if loc == "frFR" then return "fr"
    elseif loc == "ruRU" then return "ru"
    elseif loc == "zhCN" or loc == "zhTW" then return "cn"
    else return "en"
    end
end

-- UI Localization Dictionary (EN, FR, RU, CN)
local I18N = {
    en = {
        TITLE            = "|cffffd100RosterCraft|r |cff8892a4v2.1.0|r",
        TAB_ROSTER       = "Roster",
        TAB_LEGACY       = "Legacy",
        TAB_ITEMS        = "Bags & Bank",
        ALL              = "All",
        SCAN_BTN         = "Scan",
        RECALC_BTN       = "Recalc",
        GOLD_BTN         = "Show Gold",
        SORT_TIME        = "Recent",
        SORT_NAME        = "Name",
        SORT_LEVEL       = "Level",
        NO_PRIMARY       = "No primary profession scanned",
        SECONDARY_LABEL  = "Secondary:",
        SECONDARY_NONE   = "Secondary: none",
        STALE            = "(stale)",
        SUMMARY_ROSTER   = "Chars: |cffffffff%d|r   ·   Legacy: |cffffd100%d / 18|r   ·   |cff2ecc71■ Craft|r  |cff3498db■ Gather|r  |cfff39c12■ Near cap|r  |cffffd100■ 300|r",
        SUMMARY_GOLD     = "   ·   Total Gold: %s",
        LEGACY_HEADER    = "Account Legacy Progress: |cffffd100%d / 18|r milestones unlocked",
        LEGACY_BEST      = "Best: %s (%d/300)",
        LEGACY_NONE      = "No character yet",
        SEARCH_PLACEH    = "Search item name...",
        SEARCH_COUNT     = "%d item(s)",
        SEARCH_NO_ITEMS  = "No items scanned yet. Open your bags or bank.",
        SEARCH_NO_RES    = "No items found matching \"%s\".",
        SEARCH_BANK      = "%d (%d bank)",
        CAP_75           = "Cap 75 imminent (Journeyman)",
        CAP_150_PROF     = "Cap 150 imminent (Expert lvl %d)",
        CAP_150_BOOK     = "Cap 150 imminent (Book: %s)",
        CAP_225          = "Cap 225 imminent (Artisan lvl 35)",
        TT_CRAFTING      = "Crafting profession (Legacy milestones at 150, 225, 300)\nClick to view recipes",
        TT_GATHERING     = "Gathering profession\nClick to view recipes",
        TT_MM_LEFT       = "Left-click: open / close",
        TT_MM_DRAG       = "Drag: move button",
        TT_ITEMS_TOTAL   = "|cffffd100RosterCraft (Account total: %d)|r",
        TT_ITEMS_BANK    = "%d (%d in bank)",
        RECIPES_TITLE    = "Recipes — %s (%s)",
        RECIPES_MISSING  = "Show missing recipes",
        RECIPES_COUNT    = "%d / %d known",
        RECIPES_EMPTY    = "No recipes scanned yet.\nOpen this profession window in-game to record them.",
        RECIPES_UNKNOWN  = "Not learned",
        CONFIRM_DEL      = "Remove %s from RosterCraft?",
        BTN_DEL          = "Remove",
        BTN_CANCEL       = "Cancel",
        MSG_RESET        = "|cffffd100RosterCraft:|r Database reset.",
        MSG_RECALC       = "|cffffd100RosterCraft:|r Legacy records recalculated.",
        MSG_REMOVED      = "|cffffd100RosterCraft:|r %d character(s) removed.",
        MSG_LANG         = "|cffffd100RosterCraft:|r Language set to %s.",
        MSG_SCANNED      = "|cffffd100RosterCraft:|r Scanned %s (%d primary, %d secondary)",
        MSG_GOLD_ON      = "|cffffd100RosterCraft:|r Gold display enabled.",
        MSG_GOLD_OFF     = "|cffffd100RosterCraft:|r Gold display disabled.",
        HELP_TITLE       = "|cffffd100RosterCraft|r — Help",
        HELP_BODY        = "|cffffd100Getting Started|r\n• Open via the minimap button or |cffffffff/rc|r.\n• Drag the minimap icon to reposition it.\n\n|cffffd100Roster Tab|r\n• Filter characters by profession icon and sort by Recent, Name or Level.\n• |cff2ecc71■ Craft|r  |cff3498db■ Gather|r  |cfff39c12■ Near cap (5 pts)|r  |cffffd100■ 300/300|r\n• |cffffffffClick a profession bar|r to open known & missing recipes.\n• Hover a card to reveal the |cffffffff×|r delete button.\n\n|cffffd100Legacy Tab|r\n• Tracks the 18 account milestones (6 crafting × 150 / 225 / 300).\n\n|cffffd100Bags & Bank Tab|r\n• Search items across all characters.\n• Open each character's bank once to index bank contents.\n• Item tooltips automatically show alt counts.\n\n|cffffd100Slash Commands|r\n• |cffffffff/rc|r — Toggle window\n• |cffffffff/rc gold|r — Toggle gold display\n• |cffffffff/rc recalc|r — Recalculate legacy records\n• |cffffffff/rc lang en|fr|ru|cn|r — Change language\n• |cffffffff/rc del <name>|r — Remove a character\n• |cffffffff/rc reset|r — Reset database",
        HELP_BTN_TT      = "Help & usage guide",
    },
    fr = {
        TITLE            = "|cffffd100RosterCraft|r |cff8892a4v2.1.0|r",
        TAB_ROSTER       = "Roster",
        TAB_LEGACY       = "Héritage",
        TAB_ITEMS        = "Banques & Sacs",
        ALL              = "Tous",
        SCAN_BTN         = "Scanner",
        RECALC_BTN       = "Recalculer",
        GOLD_BTN         = "Montrer or",
        SORT_TIME        = "Récent",
        SORT_NAME        = "Nom",
        SORT_LEVEL       = "Niveau",
        NO_PRIMARY       = "Aucun métier principal scanné",
        SECONDARY_LABEL  = "Secondaires :",
        SECONDARY_NONE   = "Secondaires : aucun",
        STALE            = "(ancien)",
        SUMMARY_ROSTER   = "Persos : |cffffffff%d|r   ·   Héritage : |cffffd100%d / 18|r   ·   |cff2ecc71■ Prod.|r  |cff3498db■ Récolte|r  |cfff39c12■ Plafond|r  |cffffd100■ 300|r",
        SUMMARY_GOLD     = "   ·   Or total : %s",
        LEGACY_HEADER    = "Progression d'héritage du compte : |cffffd100%d / 18|r paliers débloqués",
        LEGACY_BEST      = "Record : %s (%d/300)",
        LEGACY_NONE      = "Aucun personnage",
        SEARCH_PLACEH    = "Rechercher un objet...",
        SEARCH_COUNT     = "%d objet(s)",
        SEARCH_NO_ITEMS  = "Aucun objet scanné. Ouvrez vos sacs ou votre banque.",
        SEARCH_NO_RES    = "Aucun objet trouvé pour « %s ».",
        SEARCH_BANK      = "%d (%d banque)",
        CAP_75           = "Plafond 75 imminent (Compagnon)",
        CAP_150_PROF     = "Plafond 150 imminent (Expert niv. %d)",
        CAP_150_BOOK     = "Plafond 150 imminent (Manuel : %s)",
        CAP_225          = "Plafond 225 imminent (Artisan niv. 35)",
        TT_CRAFTING      = "Métier de production (Héritage à 150, 225, 300)\nCliquer pour voir les recettes",
        TT_GATHERING     = "Métier de récolte\nCliquer pour voir les recettes",
        TT_MM_LEFT       = "Clic gauche : ouvrir / fermer",
        TT_MM_DRAG       = "Glisser : déplacer le bouton",
        TT_ITEMS_TOTAL   = "|cffffd100RosterCraft (Total compte : %d)|r",
        TT_ITEMS_BANK    = "%d (dont %d banque)",
        RECIPES_TITLE    = "Recettes — %s (%s)",
        RECIPES_MISSING  = "Afficher les recettes manquantes",
        RECIPES_COUNT    = "%d / %d connues",
        RECIPES_EMPTY    = "Aucune recette scannée.\nOuvrez la fenêtre de ce métier en jeu pour les enregistrer.",
        RECIPES_UNKNOWN  = "Non apprise",
        CONFIRM_DEL      = "Supprimer %s de RosterCraft ?",
        BTN_DEL          = "Supprimer",
        BTN_CANCEL       = "Annuler",
        MSG_RESET        = "|cffffd100RosterCraft:|r Base de données réinitialisée.",
        MSG_RECALC       = "|cffffd100RosterCraft:|r Records d'héritage recalculés.",
        MSG_REMOVED      = "|cffffd100RosterCraft:|r %d personnage(s) supprimé(s).",
        MSG_LANG         = "|cffffd100RosterCraft:|r Langue définie sur %s.",
        MSG_SCANNED      = "|cffffd100RosterCraft:|r Scanné %s (%d principaux, %d secondaires)",
        MSG_GOLD_ON      = "|cffffd100RosterCraft:|r Affichage de l'or activé.",
        MSG_GOLD_OFF     = "|cffffd100RosterCraft:|r Affichage de l'or désactivé.",
        HELP_TITLE       = "|cffffd100RosterCraft|r — Aide",
        HELP_BODY        = "|cffffd100Démarrage rapide|r\n• Ouvrez via l'icône de la minicarte ou |cffffffff/rc|r.\n• Glissez l'icône de la minicarte pour la déplacer.\n\n|cffffd100Onglet Roster|r\n• Filtrez par icône de métier et triez par Récent, Nom ou Niveau.\n• |cff2ecc71■ Prod.|r  |cff3498db■ Récolte|r  |cfff39c12■ Plafond (5 pts)|r  |cffffd100■ 300/300|r\n• |cffffffffCliquez sur une barre de métier|r pour voir les recettes connues et manquantes.\n• Survolez une fiche pour afficher le bouton |cffffffff×|r (supprimer).\n\n|cffffd100Onglet Héritage|r\n• Suit les 18 paliers du compte (6 métiers de production × 150 / 225 / 300).\n\n|cffffd100Onglet Banques & Sacs|r\n• Recherchez un objet sur tous vos personnages.\n• Ouvrez la banque une fois par personnage pour l'enregistrer.\n• L'infobulle d'un objet affiche le stock des rerolls.\n\n|cffffd100Commandes /rc|r\n• |cffffffff/rc|r — Ouvrir / fermer la fenêtre\n• |cffffffff/rc gold|r — Afficher / masquer l'or\n• |cffffffff/rc recalc|r — Recalculer les records d'héritage\n• |cffffffff/rc lang en|fr|ru|cn|r — Changer de langue\n• |cffffffff/rc del <nom>|r — Supprimer un personnage\n• |cffffffff/rc reset|r — Réinitialiser la base",
        HELP_BTN_TT      = "Aide et guide d'utilisation",
    },
    ru = {
        TITLE            = "|cffffd100RosterCraft|r |cff8892a4v2.1.0|r",
        TAB_ROSTER       = "Ростер",
        TAB_LEGACY       = "Наследие",
        TAB_ITEMS        = "Банк и сумки",
        ALL              = "Все",
        SCAN_BTN         = "Скан",
        RECALC_BTN       = "Пересчёт",
        GOLD_BTN         = "Золото",
        SORT_TIME        = "Новые",
        SORT_NAME        = "Имя",
        SORT_LEVEL       = "Уровень",
        NO_PRIMARY       = "Основные профессии не найдены",
        SECONDARY_LABEL  = "Вторичные:",
        SECONDARY_NONE   = "Вторичные: нет",
        STALE            = "(устарело)",
        SUMMARY_ROSTER   = "Перс.: |cffffffff%d|r   ·   Наследие: |cffffd100%d / 18|r   ·   |cff2ecc71■ Крафт|r  |cff3498db■ Сбор|r  |cfff39c12■ Кап|r  |cffffd100■ 300|r",
        SUMMARY_GOLD     = "   ·   Всего золота: %s",
        LEGACY_HEADER    = "Прогресс наследия аккаунта: |cffffd100%d / 18|r вех",
        LEGACY_BEST      = "Рекорд: %s (%d/300)",
        LEGACY_NONE      = "Нет персонажей",
        SEARCH_PLACEH    = "Поиск по названию предмета...",
        SEARCH_COUNT     = "Предметов: %d",
        SEARCH_NO_ITEMS  = "Предметы не найдены. Откройте сумки или банк.",
        SEARCH_NO_RES    = "Ничего не найдено для «%s».",
        SEARCH_BANK      = "%d (%d банк)",
        CAP_75           = "Скоро лимит 75 (Подмастерье)",
        CAP_150_PROF     = "Скоро лимит 150 (Умелец, ур. %d)",
        CAP_150_BOOK     = "Скоро лимит 150 (Книга: %s)",
        CAP_225          = "Скоро лимит 225 (Мастеровой, ур. 35)",
        TT_CRAFTING      = "Производственная профессия (вехи 150, 225, 300)\nНажмите, чтобы увидеть рецепты",
        TT_GATHERING     = "Собирательная профессия\nНажмите, чтобы увидеть рецепты",
        TT_MM_LEFT       = "ЛКМ: открыть / закрыть",
        TT_MM_DRAG       = "Перетащить: переместить кнопку",
        TT_ITEMS_TOTAL   = "|cffffd100RosterCraft (Всего на аккаунте: %d)|r",
        TT_ITEMS_BANK    = "%d (в банке: %d)",
        RECIPES_TITLE    = "Рецепты — %s (%s)",
        RECIPES_MISSING  = "Показать отсутствующие рецепты",
        RECIPES_COUNT    = "%d / %d изучено",
        RECIPES_EMPTY    = "Рецепты ещё не сохранены.\nОткройте окно этой профессии в игре.",
        RECIPES_UNKNOWN  = "Не изучено",
        CONFIRM_DEL      = "Удалить %s из RosterCraft?",
        BTN_DEL          = "Удалить",
        BTN_CANCEL       = "Отмена",
        MSG_RESET        = "|cffffd100RosterCraft:|r База данных сброшена.",
        MSG_RECALC       = "|cffffd100RosterCraft:|r Рекорды наследия пересчитаны.",
        MSG_REMOVED      = "|cffffd100RosterCraft:|r Удалено персонажей: %d.",
        MSG_LANG         = "|cffffd100RosterCraft:|r Язык изменён на %s.",
        MSG_SCANNED      = "|cffffd100RosterCraft:|r Просканировано %s (%d осн., %d втор.)",
        MSG_GOLD_ON      = "|cffffd100RosterCraft:|r Отображение золота включено.",
        MSG_GOLD_OFF     = "|cffffd100RosterCraft:|r Отображение золота отключено.",
        HELP_TITLE       = "|cffffd100RosterCraft|r — Справка",
        HELP_BODY        = "|cffffd100Быстрый старт|r\n• Открыть: кнопка у миникарты или |cffffffff/rc|r.\n• Перетащите кнопку у миникарты, чтобы переместить.\n\n|cffffd100Ростер|r\n• Фильтр по иконке профессии и сортировка (Новые, Имя, Уровень).\n• |cffffffffНажмите на полосу профессии|r, чтобы открыть рецепты.\n• Наведите на карточку для кнопки удаления |cffffffff×|r.\n\n|cffffd100Наследие|r\n• Отслеживает 18 вех аккаунта (6 крафт-профессий × 150 / 225 / 300).\n\n|cffffd100Банк и сумки|r\n• Поиск предметов по всем персонажам.\n• Откройте банк на каждом персонаже один раз для сканирования.\n\n|cffffd100Команды|r\n• |cffffffff/rc|r, |cffffffff/rc gold|r, |cffffffff/rc recalc|r, |cffffffff/rc lang en|fr|ru|cn|r, |cffffffff/rc del <имя>|r, |cffffffff/rc reset|r",
        HELP_BTN_TT      = "Справка и руководство",
    },
    cn = {
        TITLE            = "|cffffd100RosterCraft|r |cff8892a4v2.1.0|r",
        TAB_ROSTER       = "角色",
        TAB_LEGACY       = "传承",
        TAB_ITEMS        = "背包与银行",
        ALL              = "全部",
        SCAN_BTN         = "扫描",
        RECALC_BTN       = "重算",
        GOLD_BTN         = "显示金币",
        SORT_TIME        = "最近",
        SORT_NAME        = "名称",
        SORT_LEVEL       = "等级",
        NO_PRIMARY       = "未扫描到主要专业",
        SECONDARY_LABEL  = "辅助：",
        SECONDARY_NONE   = "辅助：无",
        STALE            = "(较旧)",
        SUMMARY_ROSTER   = "角色: |cffffffff%d|r   ·   传承: |cffffd100%d / 18|r   ·   |cff2ecc71■ 制造|r  |cff3498db■ 采集|r  |cfff39c12■ 上限|r  |cffffd100■ 300|r",
        SUMMARY_GOLD     = "   ·   总金币: %s",
        LEGACY_HEADER    = "账号传承进度: |cffffd100%d / 18|r 里程碑",
        LEGACY_BEST      = "最高: %s (%d/300)",
        LEGACY_NONE      = "暂无角色",
        SEARCH_PLACEH    = "搜索物品名称...",
        SEARCH_COUNT     = "%d 件物品",
        SEARCH_NO_ITEMS  = "尚未扫描到物品。请打开背包或银行。",
        SEARCH_NO_RES    = "未找到与“%s”匹配的物品。",
        SEARCH_BANK      = "%d (银行 %d)",
        CAP_75           = "接近75上限 (中级)",
        CAP_150_PROF     = "接近150上限 (高级 需%d级)",
        CAP_150_BOOK     = "接近150上限 (书籍: %s)",
        CAP_225          = "接近225上限 (大师 需35级)",
        TT_CRAFTING      = "制造专业 (150/225/300 解锁传承里程碑)\n点击查看配方",
        TT_GATHERING     = "采集专业\n点击查看配方",
        TT_MM_LEFT       = "左键点击: 打开 / 关闭",
        TT_MM_DRAG       = "拖动: 移动按钮",
        TT_ITEMS_TOTAL   = "|cffffd100RosterCraft (账号总计: %d)|r",
        TT_ITEMS_BANK    = "%d (银行 %d)",
        RECIPES_TITLE    = "配方 — %s (%s)",
        RECIPES_MISSING  = "显示未学配方",
        RECIPES_COUNT    = "已学 %d / %d",
        RECIPES_EMPTY    = "尚未记录配方。\n请在游戏内打开该专业窗口以保存。",
        RECIPES_UNKNOWN  = "未学习",
        CONFIRM_DEL      = "从 RosterCraft 中删除 %s ?",
        BTN_DEL          = "删除",
        BTN_CANCEL       = "取消",
        MSG_RESET        = "|cffffd100RosterCraft:|r 数据库已重置。",
        MSG_RECALC       = "|cffffd100RosterCraft:|r 传承记录已重新计算。",
        MSG_REMOVED      = "|cffffd100RosterCraft:|r 已删除 %d 个角色。",
        MSG_LANG         = "|cffffd100RosterCraft:|r 语言已切换为 %s。",
        MSG_SCANNED      = "|cffffd100RosterCraft:|r 已扫描 %s (%d 主要, %d 辅助)",
        MSG_GOLD_ON      = "|cffffd100RosterCraft:|r 已启用金币显示。",
        MSG_GOLD_OFF     = "|cffffd100RosterCraft:|r 已隐藏金币显示。",
        HELP_TITLE       = "|cffffd100RosterCraft|r — 帮助",
        HELP_BODY        = "|cffffd100快速开始|r\n• 通过小地图按钮或 |cffffffff/rc|r 打开。\n• 拖动小地图图标可移动位置。\n\n|cffffd100角色标签|r\n• 可按专业图标筛选，并按最近/名称/等级排序。\n• |cffffffff点击专业进度条|r查看已学与未学配方。\n• 悬停角色卡片可显示删除按钮 |cffffffff×|r。\n\n|cffffd100传承标签|r\n• 追踪账号的18个里程碑（6制造专业 × 150 / 225 / 300）。\n\n|cffffd100背包与银行|r\n• 跨角色搜索物品。\n• 请在每个角色打开一次银行以记录库存。\n\n|cffffd100斜杠命令|r\n• |cffffffff/rc|r, |cffffffff/rc gold|r, |cffffffff/rc recalc|r, |cffffffff/rc lang en|fr|ru|cn|r, |cffffffff/rc del <名称>|r, |cffffffff/rc reset|r",
        HELP_BTN_TT      = "帮助与使用指南",
    },
}

local LANG_ORDER = { "en", "fr", "ru", "cn" }

-- 9 primary professions + 3 secondary professions (WoW: Forever) with icons & EN / FR / RU / CN names
local PROF_META = {
    Alchemy        = { primary = true,  crafting = true,  icon = "Interface\\Icons\\Trade_Alchemy",          en = "Alchemy",        fr = "Alchimie",        ru = "Алхимия",         cn = "炼金术" },
    Blacksmithing  = { primary = true,  crafting = true,  icon = "Interface\\Icons\\Trade_BlackSmithing",    en = "Blacksmithing",  fr = "Forge",           ru = "Кузнечное дело",  cn = "锻造" },
    Enchanting     = { primary = true,  crafting = true,  icon = "Interface\\Icons\\Trade_Engraving",        en = "Enchanting",     fr = "Enchantement",    ru = "Наложение чар",   cn = "附魔" },
    Engineering    = { primary = true,  crafting = true,  icon = "Interface\\Icons\\Trade_Engineering",      en = "Engineering",    fr = "Ingénierie",      ru = "Инженерное дело", cn = "工程学" },
    Leatherworking = { primary = true,  crafting = true,  icon = "Interface\\Icons\\Trade_LeatherWorking",   en = "Leatherworking", fr = "Travail du cuir", ru = "Кожевничество",   cn = "制皮" },
    Tailoring      = { primary = true,  crafting = true,  icon = "Interface\\Icons\\Trade_Tailoring",        en = "Tailoring",      fr = "Couture",         ru = "Портняжное дело", cn = "裁缝" },

    Herbalism      = { primary = true,  crafting = false, icon = "Interface\\Icons\\Trade_Herbalism",        en = "Herbalism",      fr = "Herboristerie",   ru = "Травничество",    cn = "草药学" },
    Mining         = { primary = true,  crafting = false, icon = "Interface\\Icons\\Trade_Mining",           en = "Mining",         fr = "Minage",          ru = "Горное дело",     cn = "采矿" },
    Skinning       = { primary = true,  crafting = false, icon = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01",  en = "Skinning",       fr = "Dépeçage",        ru = "Снятие шкур",     cn = "剥皮" },

    Cooking        = { primary = false, crafting = false, icon = "Interface\\Icons\\INV_Misc_Food_15",       en = "Cooking",        fr = "Cuisine",         ru = "Кулинария",       cn = "烹饪",   book = "Expert Cookbook" },
    Fishing        = { primary = false, crafting = false, icon = "Interface\\Icons\\Trade_Fishing",          en = "Fishing",        fr = "Pêche",           ru = "Рыбная ловля",    cn = "钓鱼",   book = "Expert Fishing – The Bass and You" },
    FirstAid       = { primary = false, crafting = false, icon = "Interface\\Icons\\Spell_Holy_SealOfSacrifice", en = "First Aid",  fr = "Secourisme",      ru = "Первая помощь",   cn = "急救",   book = "Expert First Aid – Under Wraps" },
}

local CRAFT_ORDER = { "Alchemy", "Blacksmithing", "Enchanting", "Engineering", "Leatherworking", "Tailoring" }
local FILTER_ORDER = {
    "ALL", "Alchemy", "Blacksmithing", "Enchanting", "Engineering", "Leatherworking", "Tailoring",
    "Herbalism", "Mining", "Skinning",
}

local PROF_NAME_TO_KEY = {}
for key, meta in pairs(PROF_META) do
    for _, lang in ipairs(LANG_ORDER) do
        if meta[lang] then
            PROF_NAME_TO_KEY[meta[lang]] = key
        end
    end
end

-- Modern flat UI helpers
local function ApplyFlatBackdrop(f, bg, border)
    bg = bg or C.bgMain
    border = border or C.border
    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
            insets   = { left = 0, right = 0, top = 0, bottom = 0 },
        })
        f:SetBackdropColor(bg[1], bg[2], bg[3], bg[4])
        f:SetBackdropBorderColor(border[1], border[2], border[3], border[4])
    end
end

local function CreateFlatButton(parent, width, height, text)
    local btn = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    btn:SetSize(width, height)
    ApplyFlatBackdrop(btn, C.tabIdle, C.border)
    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.label:SetPoint("CENTER", btn, "CENTER", 0, 0)
    if text then btn.label:SetText(text) end
    btn:SetScript("OnEnter", function(self)
        if not self._active then
            self:SetBackdropColor(C.bgCardHov[1], C.bgCardHov[2], C.bgCardHov[3], 1)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        if self._active then
            self:SetBackdropColor(C.tabActive[1], C.tabActive[2], C.tabActive[3], 1)
        else
            self:SetBackdropColor(C.tabIdle[1], C.tabIdle[2], C.tabIdle[3], C.tabIdle[4])
        end
    end)
    function btn:SetActive(flag)
        self._active = flag
        if flag then
            self:SetBackdropColor(C.tabActive[1], C.tabActive[2], C.tabActive[3], 1)
            self:SetBackdropBorderColor(C.borderGold[1], C.borderGold[2], C.borderGold[3], C.borderGold[4])
        else
            self:SetBackdropColor(C.tabIdle[1], C.tabIdle[2], C.tabIdle[3], C.tabIdle[4])
            self:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
        end
    end
    return btn
end

local function InitDB()
    if type(RosterCraftDB) ~= "table" then
        if type(LegacyRosterDB) == "table" and next(LegacyRosterDB) ~= nil then
            RosterCraftDB = LegacyRosterDB
        else
            RosterCraftDB = {}
        end
    end
    if type(RosterCraftDB.chars) ~= "table" then RosterCraftDB.chars = {} end
    if type(RosterCraftDB.accountBest) ~= "table" then RosterCraftDB.accountBest = {} end
    if type(RosterCraftDB.items) ~= "table" then RosterCraftDB.items = {} end
    if type(RosterCraftDB.itemNames) ~= "table" then RosterCraftDB.itemNames = {} end
    if type(RosterCraftDB.itemIcons) ~= "table" then RosterCraftDB.itemIcons = {} end
    if type(RosterCraftDB.recipes) ~= "table" then RosterCraftDB.recipes = {} end
    if type(RosterCraftDB.recipeCatalog) ~= "table" then RosterCraftDB.recipeCatalog = {} end
    if type(RosterCraftDB.minimap) ~= "table" then RosterCraftDB.minimap = { angle = 220 } end
    if RosterCraftDB.showGold == nil then RosterCraftDB.showGold = true end
    if RosterCraftDB.showMissingRecipes == nil then RosterCraftDB.showMissingRecipes = true end
    if not RosterCraftDB.lang or not I18N[RosterCraftDB.lang] then
        RosterCraftDB.lang = DetectDefaultLang()
    end
end

local function L(key)
    InitDB()
    local lang = RosterCraftDB.lang or "en"
    return (I18N[lang] and I18N[lang][key]) or I18N.en[key] or key
end

local function GetProfLabel(key)
    InitDB()
    local meta = PROF_META[key]
    if not meta then return tostring(key) end
    return meta[RosterCraftDB.lang] or meta.en
end

local function CountLegacyMilestones(rank)
    local count = 0
    for _, m in ipairs(MILESTONES) do
        if (rank or 0) >= m then count = count + 1 end
    end
    return count
end

local function GetCharKey()
    local name = UnitName("player") or "Unknown"
    local realm = GetRealmName() or "Realm"
    return name .. " - " .. realm
end

local function FormatGold(copper)
    copper = copper or 0
    if GetCoinTextureString then
        return GetCoinTextureString(copper)
    end
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    return string.format("%d|cffffd100g|r %d|cffc7c7cfs|r %d|cffeda55fc|r", g, s, c)
end

local function ScanGold()
    InitDB()
    local key = GetCharKey()
    if not RosterCraftDB.chars[key] then
        return
    end
    RosterCraftDB.chars[key].gold = GetMoney and GetMoney() or 0
end

local function GetNextCapHint(profKey, rank, maxRank)
    if maxRank >= MAX_SKILL or rank < (maxRank - CAP_WARNING_THRESHOLD) then
        return nil
    end
    local meta = PROF_META[profKey]
    if maxRank == 75 then
        return L("CAP_75")
    elseif maxRank == 150 then
        if meta and not meta.primary and meta.book then
            return string.format(L("CAP_150_BOOK"), meta.book)
        end
        local lvlReq = (meta and meta.crafting) and 20 or 10
        return string.format(L("CAP_150_PROF"), lvlReq)
    elseif maxRank == 225 then
        return L("CAP_225")
    end
    return nil
end

local function RecalculateAccountBest()
    InitDB()
    RosterCraftDB.accountBest = {}
    for _, data in pairs(RosterCraftDB.chars) do
        for _, p in ipairs(data.profs or {}) do
            local meta = PROF_META[p.key]
            if meta and meta.crafting then
                local prev = RosterCraftDB.accountBest[p.key] or 0
                if (p.rank or 0) > prev then
                    RosterCraftDB.accountBest[p.key] = p.rank
                end
            end
        end
    end
end

-- Bag API compatible with Classic and modern clients
local function GetNumSlots(bagID)
    if C_Container and C_Container.GetContainerNumSlots then
        return C_Container.GetContainerNumSlots(bagID) or 0
    elseif GetContainerNumSlots then
        return GetContainerNumSlots(bagID) or 0
    end
    return 0
end

local function GetSlotInfo(bagID, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bagID, slot)
        if info then
            return info.itemID, info.stackCount or 1, info.hyperlink, info.iconFileID
        end
        return nil, 0, nil, nil
    elseif GetContainerItemInfo then
        local texture, count, _, _, _, _, link, _, _, itemID = GetContainerItemInfo(bagID, slot)
        if not itemID and link then
            itemID = tonumber(link:match("item:(%d+)"))
        end
        return itemID, count or 1, link, texture
    end
    return nil, 0, nil, nil
end

local function CacheItemMeta(itemID, link, icon)
    if not itemID then return end
    if icon then
        RosterCraftDB.itemIcons[itemID] = icon
    end
    if link then
        local parsed = link:match("%[(.-)%]")
        if parsed and parsed ~= "" then
            RosterCraftDB.itemNames[itemID] = parsed
        end
    end
    if (not RosterCraftDB.itemNames[itemID] or not RosterCraftDB.itemIcons[itemID]) and GetItemInfo then
        local name, _, _, _, _, _, _, _, _, texture = GetItemInfo(itemID)
        if name and name ~= "" and not RosterCraftDB.itemNames[itemID] then
            RosterCraftDB.itemNames[itemID] = name
        end
        if texture and not RosterCraftDB.itemIcons[itemID] then
            RosterCraftDB.itemIcons[itemID] = texture
        end
    end
end

local function ScanBags(includeBank)
    InitDB()
    local charKey = GetCharKey()
    if not RosterCraftDB.items[charKey] then
        RosterCraftDB.items[charKey] = { bags = {}, bank = {} }
    end

    local bags = {}
    for bagID = 0, 4 do
        local numSlots = GetNumSlots(bagID)
        for slot = 1, numSlots do
            local itemID, count, link, icon = GetSlotInfo(bagID, slot)
            if itemID and count > 0 then
                bags[itemID] = (bags[itemID] or 0) + count
                CacheItemMeta(itemID, link, icon)
            end
        end
    end
    RosterCraftDB.items[charKey].bags = bags

    if includeBank then
        local bank = {}
        local bankBags = { -1, 5, 6, 7, 8, 9, 10, 11 }
        for _, bagID in ipairs(bankBags) do
            local numSlots = GetNumSlots(bagID)
            for slot = 1, numSlots do
                local itemID, count, link, icon = GetSlotInfo(bagID, slot)
                if itemID and count > 0 then
                    bank[itemID] = (bank[itemID] or 0) + count
                    CacheItemMeta(itemID, link, icon)
                end
            end
        end
        RosterCraftDB.items[charKey].bank = bank
    end
end

local function ScanOpenTradeSkill()
    InitDB()
    local charKey = GetCharKey()
    local profKey, profName

    -- Modern C_TradeSkillUI API (used when TRADE_SKILL_LIST_UPDATE exists)
    if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
        local profInfo = C_TradeSkillUI.GetBaseProfessionInfo and C_TradeSkillUI.GetBaseProfessionInfo()
        if profInfo and profInfo.professionName then
            profName = profInfo.professionName
        elseif C_TradeSkillUI.GetTradeSkillLine then
            local _, name = C_TradeSkillUI.GetTradeSkillLine()
            profName = name
        end
        profKey = profName and PROF_NAME_TO_KEY[profName]
        if not profKey then return end

        RosterCraftDB.recipes[charKey] = RosterCraftDB.recipes[charKey] or {}
        RosterCraftDB.recipes[charKey][profKey] = {}
        RosterCraftDB.recipeCatalog[profKey] = RosterCraftDB.recipeCatalog[profKey] or {}

        local recipeIDs = C_TradeSkillUI.GetAllRecipeIDs()
        if type(recipeIDs) == "table" then
            for _, recipeID in ipairs(recipeIDs) do
                local info = C_TradeSkillUI.GetRecipeInfo(recipeID)
                if info and info.name then
                    local icon = info.icon or "Interface\\Icons\\INV_Misc_QuestionMark"
                    RosterCraftDB.recipeCatalog[profKey][info.name] = icon
                    if info.learned then
                        RosterCraftDB.recipes[charKey][profKey][info.name] = true
                    end
                end
            end
        end
        return
    end

    -- Legacy Classic fallback
    if not GetNumTradeSkills or not GetTradeSkillInfo then return end
    profName = GetTradeSkillLine and GetTradeSkillLine()
    profKey = profName and PROF_NAME_TO_KEY[profName]
    if not profKey then return end

    RosterCraftDB.recipes[charKey] = RosterCraftDB.recipes[charKey] or {}
    RosterCraftDB.recipes[charKey][profKey] = {}
    RosterCraftDB.recipeCatalog[profKey] = RosterCraftDB.recipeCatalog[profKey] or {}

    local num = GetNumTradeSkills()
    for i = 1, num do
        local name, skillType = GetTradeSkillInfo(i)
        if name and skillType ~= "header" then
            local icon = GetTradeSkillIcon and GetTradeSkillIcon(i)
            RosterCraftDB.recipes[charKey][profKey][name] = true
            if icon then
                RosterCraftDB.recipeCatalog[profKey][name] = icon
            elseif not RosterCraftDB.recipeCatalog[profKey][name] then
                RosterCraftDB.recipeCatalog[profKey][name] = "Interface\\Icons\\INV_Misc_QuestionMark"
            end
        end
    end
end

-- Recipe scanner for Enchanting (Craft API)
local function ScanOpenCraft()
    if not GetNumCrafts or not GetCraftInfo then return end
    local profName = GetCraftDisplaySkillLine and GetCraftDisplaySkillLine()
    local profKey = profName and PROF_NAME_TO_KEY[profName]
    if not profKey then return end

    InitDB()
    local charKey = GetCharKey()
    RosterCraftDB.recipes[charKey] = RosterCraftDB.recipes[charKey] or {}
    RosterCraftDB.recipes[charKey][profKey] = {}
    RosterCraftDB.recipeCatalog[profKey] = RosterCraftDB.recipeCatalog[profKey] or {}

    local num = GetNumCrafts()
    for i = 1, num do
        local name, _, craftType = GetCraftInfo(i)
        if name and craftType ~= "header" then
            local icon = GetCraftIcon and GetCraftIcon(i)
            RosterCraftDB.recipes[charKey][profKey][name] = true
            if icon then
                RosterCraftDB.recipeCatalog[profKey][name] = icon
            elseif not RosterCraftDB.recipeCatalog[profKey][name] then
                RosterCraftDB.recipeCatalog[profKey][name] = "Interface\\Icons\\INV_Misc_QuestionMark"
            end
        end
    end
end

-- Profession scanner compatible with interface 16001 (GetProfessions / GetProfessionInfo)
local function ScanCharacter(verbose)
    InitDB()
    local key = GetCharKey()
    local _, classFile = UnitClass("player")
    local level = UnitLevel("player") or 1
    local profs = {}
    local secondary = {}

    local function AddProfByName(skillName, skillRank, skillModifier, skillMaxRank)
        local profKey = skillName and PROF_NAME_TO_KEY[skillName] or nil
        if not profKey then return end
        local meta = PROF_META[profKey]
        local entry = {
            key      = profKey,
            crafting = meta.crafting,
            rank     = skillRank or 0,
            mod      = skillModifier or 0,
            maxRank  = skillMaxRank or 75,
        }
        if meta.primary then
            table.insert(profs, entry)
            if meta.crafting then
                local prevBest = RosterCraftDB.accountBest[profKey] or 0
                if entry.rank > prevBest then
                    RosterCraftDB.accountBest[profKey] = entry.rank
                end
            end
        else
            table.insert(secondary, entry)
        end
    end

    if GetProfessions and GetProfessionInfo then
        local p1, p2, arch, fish, cook, fa = GetProfessions()
        for _, idx in ipairs({ p1, p2, fish, cook, fa }) do
            if idx then
                local name, _, rank, maxRank, _, _, _, skillModifier = GetProfessionInfo(idx)
                AddProfByName(name, rank, skillModifier, maxRank)
            end
        end
    end

    table.sort(profs, function(a, b) return GetProfLabel(a.key) < GetProfLabel(b.key) end)
    table.sort(secondary, function(a, b) return GetProfLabel(a.key) < GetProfLabel(b.key) end)

    RosterCraftDB.chars[key] = {
        name      = UnitName("player") or "Unknown",
        realm     = GetRealmName() or "Realm",
        classFile = classFile or "WARRIOR",
        level     = level,
        gold      = GetMoney and GetMoney() or 0,
        profs     = profs,
        secondary = secondary,
        updated   = date and date("%d/%m %H:%M") or "",
        timestamp = time and time() or 0,
    }
    if verbose then
        print(string.format(L("MSG_SCANNED"), key, #profs, #secondary))
    end
end

-- UI state
local activeTab = "ROSTER" -- "ROSTER" | "LEGACY" | "ITEMS"
local activeFilter = "ALL"
local sortMode = "TIME" -- "TIME" | "NAME" | "LEVEL"
local searchQuery = ""
local RefreshUI
local OpenRecipePopup

-- =====================================================================
-- Main Window (Flat Dark Fantasy)
-- =====================================================================
local frame = CreateFrame("Frame", "RosterCraftFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
frame:SetSize(780, 520)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
ApplyFlatBackdrop(frame, C.bgMain, C.border)
frame:Hide()
tinsert(UISpecialFrames, "RosterCraftFrame")

-- Header
local header = CreateFrame("Frame", nil, frame, BackdropTemplateMixin and "BackdropTemplate" or nil)
header:SetHeight(40)
header:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
header:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
ApplyFlatBackdrop(header, C.bgHeader, C.border)

local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("LEFT", header, "LEFT", 14, 0)

-- Minimal close button
local closeBtn = CreateFlatButton(header, 24, 24, "×")
closeBtn:SetPoint("RIGHT", header, "RIGHT", -8, 0)
closeBtn:SetScript("OnClick", function() frame:Hide() end)

-- Language selector with flag textures in header
local LANG_FLAGS = {
    en = { icon = "Interface\\AddOns\\RosterCraft\\img\\Flags\\en.tga", name = "English" },
    fr = { icon = "Interface\\AddOns\\RosterCraft\\img\\Flags\\fr.tga", name = "Français" },
    ru = { icon = "Interface\\AddOns\\RosterCraft\\img\\Flags\\ru.tga", name = "Русский" },
    cn = { icon = "Interface\\AddOns\\RosterCraft\\img\\Flags\\cn.tga", name = "中文" },
}

local langButtons = {}
local lX = -68
for i = #LANG_ORDER, 1, -1 do
    local code = LANG_ORDER[i]
    local info = LANG_FLAGS[code]
    local btn = CreateFlatButton(header, 28, 22, nil)
    btn:SetPoint("RIGHT", header, "RIGHT", lX, 0)

    local flag = btn:CreateTexture(nil, "ARTWORK")
    flag:SetSize(20, 14)
    flag:SetPoint("CENTER", btn, "CENTER", 0, 0)
    flag:SetTexture(info.icon)

    btn:SetScript("OnClick", function()
        InitDB()
        RosterCraftDB.lang = code
        RefreshUI()
        print(string.format(L("MSG_LANG"), info.name))
    end)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(info.name, 1, 0.82, 0, 1, true)
        GameTooltip:Show()
        if not self._active then
            self:SetBackdropColor(C.bgCardHov[1], C.bgCardHov[2], C.bgCardHov[3], 1)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
        if self._active then
            self:SetBackdropColor(C.tabActive[1], C.tabActive[2], C.tabActive[3], 1)
        else
            self:SetBackdropColor(C.tabIdle[1], C.tabIdle[2], C.tabIdle[3], C.tabIdle[4])
        end
    end)

    langButtons[code] = btn
    lX = lX - 32
end

-- =====================================================================
-- Help Popup Window
-- =====================================================================
local helpFrame = CreateFrame("Frame", "RosterCraftHelpFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
helpFrame:SetSize(460, 410)
helpFrame:SetPoint("TOPLEFT", frame, "TOPRIGHT", 10, 0)
helpFrame:SetFrameStrata("DIALOG")
helpFrame:SetMovable(true)
helpFrame:EnableMouse(true)
helpFrame:RegisterForDrag("LeftButton")
helpFrame:SetScript("OnDragStart", helpFrame.StartMoving)
helpFrame:SetScript("OnDragStop", helpFrame.StopMovingOrSizing)
ApplyFlatBackdrop(helpFrame, C.bgMain, C.borderGold)
helpFrame:Hide()
tinsert(UISpecialFrames, "RosterCraftHelpFrame")

local helpHeader = CreateFrame("Frame", nil, helpFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
helpHeader:SetHeight(34)
helpHeader:SetPoint("TOPLEFT", helpFrame, "TOPLEFT", 1, -1)
helpHeader:SetPoint("TOPRIGHT", helpFrame, "TOPRIGHT", -1, -1)
ApplyFlatBackdrop(helpHeader, C.bgHeader, C.border)

local helpTitle = helpHeader:CreateFontString(nil, "OVERLAY", "GameFontNormal")
helpTitle:SetPoint("LEFT", helpHeader, "LEFT", 12, 0)

local helpCloseBtn = CreateFlatButton(helpHeader, 22, 22, "×")
helpCloseBtn:SetPoint("RIGHT", helpHeader, "RIGHT", -6, 0)
helpCloseBtn:SetScript("OnClick", function() helpFrame:Hide() end)

local helpBodyText = helpFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
helpBodyText:SetPoint("TOPLEFT", helpFrame, "TOPLEFT", 16, -48)
helpBodyText:SetPoint("BOTTOMRIGHT", helpFrame, "BOTTOMRIGHT", -16, 16)
helpBodyText:SetJustifyH("LEFT")
helpBodyText:SetJustifyV("TOP")
helpBodyText:SetSpacing(3)

local function RefreshHelpPopup()
    helpTitle:SetText(L("HELP_TITLE"))
    helpBodyText:SetText(L("HELP_BODY"))
end

-- Help "?" button in header (placed to the left of the flag buttons)
local helpBtn = CreateFlatButton(header, 24, 22, "?")
helpBtn:SetPoint("RIGHT", header, "RIGHT", -38, 0)
helpBtn:SetScript("OnClick", function()
    if helpFrame:IsShown() then
        helpFrame:Hide()
    else
        RefreshHelpPopup()
        helpFrame:Show()
    end
end)
helpBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L("HELP_BTN_TT"), 1, 0.82, 0, 1, true)
    GameTooltip:Show()
    self:SetBackdropColor(C.bgCardHov[1], C.bgCardHov[2], C.bgCardHov[3], 1)
end)
helpBtn:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
    self:SetBackdropColor(C.tabIdle[1], C.tabIdle[2], C.tabIdle[3], C.tabIdle[4])
end)

-- Navigation tabs
local tabButtons = {}
local tabDefs = {
    { key = "ROSTER", labelKey = "TAB_ROSTER", w = 96 },
    { key = "LEGACY", labelKey = "TAB_LEGACY", w = 96 },
    { key = "ITEMS",  labelKey = "TAB_ITEMS",  w = 124 },
}
local tX = 16
for _, td in ipairs(tabDefs) do
    local btn = CreateFlatButton(frame, td.w, 24, "")
    btn:SetPoint("TOPLEFT", frame, "TOPLEFT", tX, -48)
    btn:SetScript("OnClick", function()
        activeTab = td.key
        RefreshUI()
    end)
    tabButtons[td.key] = btn
    tX = tX + td.w + 6
end

-- Action buttons aligned to the right of tabs
local recalcBtn = CreateFlatButton(frame, 88, 24, "")
recalcBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -48)
recalcBtn:SetScript("OnClick", function()
    RecalculateAccountBest()
    RefreshUI()
    print(L("MSG_RECALC"))
end)

local scanBtn = CreateFlatButton(frame, 88, 24, "")
scanBtn:SetPoint("RIGHT", recalcBtn, "LEFT", -6, 0)
scanBtn:SetScript("OnClick", function()
    ScanCharacter(true)
    ScanBags(false)
    RefreshUI()
end)

local goldBtn = CreateFlatButton(frame, 96, 24, "")
goldBtn:SetPoint("RIGHT", scanBtn, "LEFT", -6, 0)
goldBtn:SetScript("OnClick", function()
    InitDB()
    RosterCraftDB.showGold = not RosterCraftDB.showGold
    RefreshUI()
    print(RosterCraftDB.showGold and L("MSG_GOLD_ON") or L("MSG_GOLD_OFF"))
end)

-- Separator line
local sep = frame:CreateTexture(nil, "OVERLAY")
sep:SetColorTexture(C.border[1], C.border[2], C.border[3], 0.8)
sep:SetHeight(1)
sep:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -78)
sep:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -78)

-- =====================================================================
-- Recipe Popup Window
-- =====================================================================
local recipeFrame = CreateFrame("Frame", "RosterCraftRecipeFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
recipeFrame:SetSize(420, 440)
recipeFrame:SetPoint("CENTER", frame, "CENTER", 40, 0)
recipeFrame:SetFrameStrata("DIALOG")
recipeFrame:SetMovable(true)
recipeFrame:EnableMouse(true)
recipeFrame:RegisterForDrag("LeftButton")
recipeFrame:SetScript("OnDragStart", recipeFrame.StartMoving)
recipeFrame:SetScript("OnDragStop", recipeFrame.StopMovingOrSizing)
ApplyFlatBackdrop(recipeFrame, C.bgMain, C.borderGold)
recipeFrame:Hide()
tinsert(UISpecialFrames, "RosterCraftRecipeFrame")

local recipeHeader = CreateFrame("Frame", nil, recipeFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
recipeHeader:SetHeight(34)
recipeHeader:SetPoint("TOPLEFT", recipeFrame, "TOPLEFT", 1, -1)
recipeHeader:SetPoint("TOPRIGHT", recipeFrame, "TOPRIGHT", -1, -1)
ApplyFlatBackdrop(recipeHeader, C.bgHeader, C.border)

local recipeTitle = recipeHeader:CreateFontString(nil, "OVERLAY", "GameFontNormal")
recipeTitle:SetPoint("LEFT", recipeHeader, "LEFT", 12, 0)

local recipeCloseBtn = CreateFlatButton(recipeHeader, 22, 22, "×")
recipeCloseBtn:SetPoint("RIGHT", recipeHeader, "RIGHT", -6, 0)
recipeCloseBtn:SetScript("OnClick", function() recipeFrame:Hide() end)

local recipeCountText = recipeFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
recipeCountText:SetPoint("TOPLEFT", recipeFrame, "TOPLEFT", 14, -44)

local recipeMissingCheck = CreateFrame("CheckButton", "RosterCraftMissingCheck", recipeFrame, "UICheckButtonTemplate")
recipeMissingCheck:SetPoint("TOPRIGHT", recipeFrame, "TOPRIGHT", -160, -38)
recipeMissingCheck:SetSize(24, 24)
local recipeMissingLabel = recipeFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
recipeMissingLabel:SetPoint("LEFT", recipeMissingCheck, "RIGHT", 4, 0)

local recipeScroll = CreateFrame("ScrollFrame", "RosterCraftRecipeScroll", recipeFrame, "UIPanelScrollFrameTemplate")
recipeScroll:SetPoint("TOPLEFT", recipeFrame, "TOPLEFT", 12, -68)
recipeScroll:SetPoint("BOTTOMRIGHT", recipeFrame, "BOTTOMRIGHT", -30, 12)

local recipeContent = CreateFrame("Frame", nil, recipeScroll)
recipeContent:SetSize(372, 1)
recipeScroll:SetScrollChild(recipeContent)

local recipeEmptyText = recipeFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
recipeEmptyText:SetPoint("CENTER", recipeScroll, "CENTER", 0, 0)
recipeEmptyText:SetWidth(320)
recipeEmptyText:SetJustifyH("CENTER")

local recipeRows = {}
local currentRecipeCharKey = nil
local currentRecipeProfKey = nil

local function RefreshRecipePopup()
    if not currentRecipeCharKey or not currentRecipeProfKey then return end
    InitDB()

    local charData = RosterCraftDB.chars[currentRecipeCharKey]
    local charName = (charData and charData.name) or currentRecipeCharKey
    recipeTitle:SetText(string.format(L("RECIPES_TITLE"), GetProfLabel(currentRecipeProfKey), charName))
    recipeMissingLabel:SetText(L("RECIPES_MISSING"))
    recipeMissingCheck:SetChecked(RosterCraftDB.showMissingRecipes)

    for _, r in ipairs(recipeRows) do r:Hide() end

    local knownMap = (RosterCraftDB.recipes[currentRecipeCharKey] and RosterCraftDB.recipes[currentRecipeCharKey][currentRecipeProfKey]) or {}
    local catalog = RosterCraftDB.recipeCatalog[currentRecipeProfKey] or {}

    local allNames = {}
    local seen = {}
    local knownCount = 0
    local totalCount = 0

    for name in pairs(catalog) do
        if not seen[name] then
            seen[name] = true
            totalCount = totalCount + 1
            local isKnown = knownMap[name] == true
            if isKnown then knownCount = knownCount + 1 end
            if isKnown or RosterCraftDB.showMissingRecipes then
                table.insert(allNames, { name = name, known = isKnown, icon = catalog[name] })
            end
        end
    end
    for name in pairs(knownMap) do
        if not seen[name] then
            seen[name] = true
            totalCount = totalCount + 1
            knownCount = knownCount + 1
            table.insert(allNames, { name = name, known = true, icon = "Interface\\Icons\\INV_Misc_QuestionMark" })
        end
    end

    recipeCountText:SetText(string.format(L("RECIPES_COUNT"), knownCount, totalCount))

    if totalCount == 0 then
        recipeEmptyText:SetText(L("RECIPES_EMPTY"))
        recipeEmptyText:Show()
        recipeContent:SetHeight(1)
        return
    end
    recipeEmptyText:Hide()

    table.sort(allNames, function(a, b)
        if a.known ~= b.known then return a.known end
        return a.name < b.name
    end)

    local yOffset = -2
    for idx, entry in ipairs(allNames) do
        local row = recipeRows[idx]
        if not row then
            row = CreateFrame("Frame", nil, recipeContent, BackdropTemplateMixin and "BackdropTemplate" or nil)
            row:SetSize(368, 28)
            ApplyFlatBackdrop(row, C.bgCard, C.border)

            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(20, 20)
            row.icon:SetPoint("LEFT", row, "LEFT", 6, 0)
            row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

            row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
            row.name:SetPoint("RIGHT", row, "RIGHT", -84, 0)
            row.name:SetJustifyH("LEFT")

            row.status = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            row.status:SetPoint("RIGHT", row, "RIGHT", -8, 0)

            recipeRows[idx] = row
        end

        row:SetPoint("TOPLEFT", recipeContent, "TOPLEFT", 0, yOffset)
        row:Show()
        row.icon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_QuestionMark")

        if entry.known then
            row.icon:SetDesaturated(false)
            row.icon:SetVertexColor(1, 1, 1, 1)
            row.name:SetText("|cffffffff" .. entry.name .. "|r")
            row.status:SetText("")
            row:SetBackdropColor(C.bgCard[1], C.bgCard[2], C.bgCard[3], C.bgCard[4])
        else
            row.icon:SetDesaturated(true)
            row.icon:SetVertexColor(0.55, 0.55, 0.55, 0.85)
            row.name:SetText("|cff666e7a" .. entry.name .. "|r")
            row.status:SetText("|cff666e7a" .. L("RECIPES_UNKNOWN") .. "|r")
            row:SetBackdropColor(0.08, 0.09, 0.12, 0.7)
        end

        yOffset = yOffset - 31
    end
    recipeContent:SetHeight(math.max(1, -yOffset))
end

recipeMissingCheck:SetScript("OnClick", function(self)
    InitDB()
    RosterCraftDB.showMissingRecipes = self:GetChecked() and true or false
    RefreshRecipePopup()
end)

OpenRecipePopup = function(charKey, profKey)
    currentRecipeCharKey = charKey
    currentRecipeProfKey = profKey
    RefreshRecipePopup()
    recipeFrame:Show()
end

-- =====================================================================
-- Tab 1 Container: ROSTER
-- =====================================================================
local rosterPanel = CreateFrame("Frame", nil, frame)
rosterPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -86)
rosterPanel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 14)

local summaryText = rosterPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
summaryText:SetPoint("TOPLEFT", rosterPanel, "TOPLEFT", 2, -2)

-- Profession icon filter buttons
local filterButtons = {}
local fX = 0
for _, fKey in ipairs(FILTER_ORDER) do
    local isAll = (fKey == "ALL")
    local btn = CreateFlatButton(rosterPanel, isAll and 44 or 28, 28, isAll and "" or nil)
    btn:SetPoint("TOPLEFT", rosterPanel, "TOPLEFT", fX, -22)
    if not isAll and PROF_META[fKey] and PROF_META[fKey].icon then
        local tex = btn:CreateTexture(nil, "ARTWORK")
        tex:SetSize(22, 22)
        tex:SetPoint("CENTER", btn, "CENTER", 0, 0)
        tex:SetTexture(PROF_META[fKey].icon)
        tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    btn:SetScript("OnClick", function()
        activeFilter = fKey
        RefreshUI()
    end)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(isAll and L("ALL") or GetProfLabel(fKey), 1, 0.82, 0, 1, true)
        GameTooltip:Show()
        if not self._active then
            self:SetBackdropColor(C.bgCardHov[1], C.bgCardHov[2], C.bgCardHov[3], 1)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
        if self._active then
            self:SetBackdropColor(C.tabActive[1], C.tabActive[2], C.tabActive[3], 1)
        else
            self:SetBackdropColor(C.tabIdle[1], C.tabIdle[2], C.tabIdle[3], C.tabIdle[4])
        end
    end)
    filterButtons[fKey] = btn
    fX = fX + (isAll and 48 or 32)
end

-- Sort buttons aligned to the right of the filter bar
local sortButtons = {}
local sortDefs = {
    { key = "LEVEL", labelKey = "SORT_LEVEL", w = 54 },
    { key = "NAME",  labelKey = "SORT_NAME",  w = 50 },
    { key = "TIME",  labelKey = "SORT_TIME",  w = 58 },
}
local sX = 0
for _, sd in ipairs(sortDefs) do
    local btn = CreateFlatButton(rosterPanel, sd.w, 24, "")
    btn:SetPoint("TOPRIGHT", rosterPanel, "TOPRIGHT", sX, -24)
    btn:SetScript("OnClick", function()
        sortMode = sd.key
        RefreshUI()
    end)
    sortButtons[sd.key] = btn
    sX = sX - (sd.w + 4)
end

local scrollFrame = CreateFrame("ScrollFrame", "RosterCraftScrollFrame", rosterPanel, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", rosterPanel, "TOPLEFT", 0, -58)
scrollFrame:SetPoint("BOTTOMRIGHT", rosterPanel, "BOTTOMRIGHT", -24, 0)

local content = CreateFrame("Frame", nil, scrollFrame)
content:SetSize(710, 1)
scrollFrame:SetScrollChild(content)

local rows = {}

local function CreateProfBar(parent, width)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetSize(width, 18)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    bar:SetMinMaxValues(0, MAX_SKILL)

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bg:SetColorTexture(0.06, 0.07, 0.09, 0.95)

    local border = CreateFrame("Frame", nil, bar, BackdropTemplateMixin and "BackdropTemplate" or nil)
    border:SetPoint("TOPLEFT", bar, "TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 1, -1)
    ApplyFlatBackdrop(border, { 0, 0, 0, 0 }, C.border)

    for _, m in ipairs({ 150, 225 }) do
        local tick = bar:CreateTexture(nil, "OVERLAY")
        tick:SetColorTexture(1, 1, 1, 0.30)
        tick:SetSize(1, 18)
        tick:SetPoint("LEFT", bar, "LEFT", (m / MAX_SKILL) * width, 0)
    end

    bar.icon = bar:CreateTexture(nil, "OVERLAY")
    bar.icon:SetSize(14, 14)
    bar.icon:SetPoint("LEFT", bar, "LEFT", 4, 0)
    bar.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    bar.text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.text:SetPoint("LEFT", bar.icon, "RIGHT", 6, 0)

    bar.valText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.valText:SetPoint("RIGHT", bar, "RIGHT", -6, 0)

    bar:EnableMouse(true)
    bar:SetScript("OnEnter", function(self)
        if self.tooltipText then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tooltipText, 1, 0.82, 0, 1, true)
            GameTooltip:Show()
        end
    end)
    bar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    bar:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and self.charKey and self.profKey then
            OpenRecipePopup(self.charKey, self.profKey)
        end
    end)

    return bar
end

local function CreateRow(parent)
    local row = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    row:SetSize(710, 68)
    ApplyFlatBackdrop(row, C.bgCard, C.border)

    row:EnableMouse(true)
    row:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C.bgCardHov[1], C.bgCardHov[2], C.bgCardHov[3], C.bgCardHov[4])
        self.delBtn:Show()
    end)
    row:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C.bgCard[1], C.bgCard[2], C.bgCard[3], C.bgCard[4])
        self.delBtn:Hide()
    end)

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -8)

    row.goldText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.goldText:SetPoint("LEFT", row.name, "RIGHT", 14, 0)

    row.updated = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.updated:SetPoint("TOPRIGHT", row, "TOPRIGHT", -34, -9)

    row.delBtn = CreateFlatButton(row, 20, 20, "×")
    row.delBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -5)
    row.delBtn:Hide()
    row.delBtn:SetScript("OnClick", function(self)
        if self.charKey then
            StaticPopupDialogs["ROSTERCRAFT_CONFIRM_DELETE"] = {
                text = L("CONFIRM_DEL"),
                button1 = L("BTN_DEL"),
                button2 = L("BTN_CANCEL"),
                OnAccept = function(_, charKey)
                    if charKey and RosterCraftDB then
                        RosterCraftDB.chars[charKey] = nil
                        RosterCraftDB.items[charKey] = nil
                        RosterCraftDB.recipes[charKey] = nil
                        RefreshUI()
                    end
                end,
                timeout = 0,
                whileDead = true,
                hideOnEscape = true,
                preferredIndex = 3,
            }
            local dialog = StaticPopup_Show("ROSTERCRAFT_CONFIRM_DELETE", self.charKey)
            if dialog then dialog.data = self.charKey end
        end
    end)

    row.bars = { CreateProfBar(row, 336), CreateProfBar(row, 336) }
    row.bars[1]:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -28)
    row.bars[2]:SetPoint("LEFT", row.bars[1], "RIGHT", 14, 0)

    row.emptyText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.emptyText:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -31)

    row.secondaryText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.secondaryText:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 12, 7)

    return row
end

-- =====================================================================
-- Tab 2 Container: LEGACY (6 crafting professions x 150 / 225 / 300)
-- =====================================================================
local legacyPanel = CreateFrame("Frame", nil, frame)
legacyPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -86)
legacyPanel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 14)
legacyPanel:Hide()

local legacyHeader = legacyPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
legacyHeader:SetPoint("TOPLEFT", legacyPanel, "TOPLEFT", 4, -4)

local legacyBar = CreateFrame("StatusBar", nil, legacyPanel)
legacyBar:SetSize(740, 14)
legacyBar:SetPoint("TOPLEFT", legacyPanel, "TOPLEFT", 4, -26)
legacyBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
legacyBar:SetMinMaxValues(0, 18)
legacyBar:SetStatusBarColor(C.master[1], C.master[2], C.master[3], 0.9)
local legacyBarBg = legacyBar:CreateTexture(nil, "BACKGROUND")
legacyBarBg:SetAllPoints(legacyBar)
legacyBarBg:SetColorTexture(0.06, 0.07, 0.09, 0.95)

local legacyRows = {}
for i, profKey in ipairs(CRAFT_ORDER) do
    local meta = PROF_META[profKey]
    local card = CreateFrame("Frame", nil, legacyPanel, BackdropTemplateMixin and "BackdropTemplate" or nil)
    card:SetSize(740, 56)
    card:SetPoint("TOPLEFT", legacyPanel, "TOPLEFT", 4, -52 - (i - 1) * 62)
    ApplyFlatBackdrop(card, C.bgCard, C.border)

    card.icon = card:CreateTexture(nil, "ARTWORK")
    card.icon:SetSize(32, 32)
    card.icon:SetPoint("LEFT", card, "LEFT", 12, 0)
    card.icon:SetTexture(meta.icon)
    card.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    card.title:SetPoint("TOPLEFT", card.icon, "TOPRIGHT", 12, -1)

    card.bestText = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    card.bestText:SetPoint("BOTTOMLEFT", card.icon, "BOTTOMRIGHT", 12, 2)

    card.badges = {}
    for mIdx, mVal in ipairs(MILESTONES) do
        local b = CreateFrame("Frame", nil, card, BackdropTemplateMixin and "BackdropTemplate" or nil)
        b:SetSize(96, 30)
        b:SetPoint("RIGHT", card, "RIGHT", -16 - (3 - mIdx) * 108, 0)
        ApplyFlatBackdrop(b, C.tabIdle, C.border)
        b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
        b.milestone = mVal
        card.badges[mIdx] = b
    end

    legacyRows[profKey] = card
end

-- =====================================================================
-- Tab 3 Container: BAGS & BANK (Search by name + default list)
-- =====================================================================
local itemsPanel = CreateFrame("Frame", nil, frame)
itemsPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -86)
itemsPanel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 14)
itemsPanel:Hide()

local searchBg = CreateFrame("Frame", nil, itemsPanel, BackdropTemplateMixin and "BackdropTemplate" or nil)
searchBg:SetSize(360, 28)
searchBg:SetPoint("TOPLEFT", itemsPanel, "TOPLEFT", 4, -4)
ApplyFlatBackdrop(searchBg, C.bgCard, C.border)

local searchPlaceholder = searchBg:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
searchPlaceholder:SetPoint("LEFT", searchBg, "LEFT", 10, 0)

local searchBox = CreateFrame("EditBox", "RosterCraftSearchBox", searchBg)
searchBox:SetPoint("TOPLEFT", searchBg, "TOPLEFT", 10, -4)
searchBox:SetPoint("BOTTOMRIGHT", searchBg, "BOTTOMRIGHT", -10, 4)
searchBox:SetFontObject("GameFontHighlightSmall")
searchBox:SetAutoFocus(false)
searchBox:SetScript("OnTextChanged", function(self)
    searchQuery = (self:GetText() or ""):trim():lower()
    searchPlaceholder:SetShown(searchQuery == "" and not self:HasFocus())
    if activeTab == "ITEMS" then RefreshUI() end
end)
searchBox:SetScript("OnEditFocusGained", function() searchPlaceholder:Hide() end)
searchBox:SetScript("OnEditFocusLost", function(self)
    searchPlaceholder:SetShown((self:GetText() or ""):trim() == "")
end)
searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local searchHint = itemsPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
searchHint:SetPoint("LEFT", searchBg, "RIGHT", 12, 0)

local itemScroll = CreateFrame("ScrollFrame", "RosterCraftItemScroll", itemsPanel, "UIPanelScrollFrameTemplate")
itemScroll:SetPoint("TOPLEFT", itemsPanel, "TOPLEFT", 4, -40)
itemScroll:SetPoint("BOTTOMRIGHT", itemsPanel, "BOTTOMRIGHT", -24, 0)

local itemContent = CreateFrame("Frame", nil, itemScroll)
itemContent:SetSize(710, 1)
itemScroll:SetScrollChild(itemContent)

local itemRows = {}

-- =====================================================================
-- UI Refresh Functions
-- =====================================================================
local function RefreshRoster()
    for _, r in ipairs(rows) do r:Hide() end

    for fKey, btn in pairs(filterButtons) do
        if fKey == "ALL" then
            btn.label:SetText(L("ALL"))
        end
        btn:SetActive(fKey == activeFilter)
    end

    for _, sd in ipairs(sortDefs) do
        sortButtons[sd.key].label:SetText(L(sd.labelKey))
        sortButtons[sd.key]:SetActive(sortMode == sd.key)
    end

    local keys = {}
    local totalGold = 0
    for k, data in pairs(RosterCraftDB.chars) do
        totalGold = totalGold + (data.gold or 0)
        if activeFilter == "ALL" then
            table.insert(keys, k)
        else
            for _, p in ipairs(data.profs or {}) do
                if p.key == activeFilter then
                    table.insert(keys, k)
                    break
                end
            end
        end
    end

    table.sort(keys, function(a, b)
        local da = RosterCraftDB.chars[a]
        local db = RosterCraftDB.chars[b]
        if sortMode == "NAME" then
            return (da.name or a) < (db.name or b)
        elseif sortMode == "LEVEL" then
            if (da.level or 1) ~= (db.level or 1) then
                return (da.level or 1) > (db.level or 1)
            end
            return (da.name or a) < (db.name or b)
        else
            local ta = da.timestamp or 0
            local tb = db.timestamp or 0
            if ta ~= tb then return ta > tb end
            return a < b
        end
    end)

    local now = time and time() or 0
    local yOffset = -2

    for idx, key in ipairs(keys) do
        local data = RosterCraftDB.chars[key]
        local row = rows[idx]
        if not row then
            row = CreateRow(content)
            rows[idx] = row
        end

        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, yOffset)
        row:Show()
        row.delBtn.charKey = key

        local color = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[data.classFile]) or { r = 1, g = 1, b = 1 }
        row.name:SetText(string.format("|cff%02x%02x%02x%s|r  |cff8892a4Lvl %d|r",
            color.r * 255, color.g * 255, color.b * 255, data.name or key, data.level or 1))

        if RosterCraftDB.showGold then
            row.goldText:SetText(FormatGold(data.gold or 0))
            row.goldText:Show()
        else
            row.goldText:Hide()
        end

        local isStale = (data.timestamp and data.timestamp > 0 and (now - data.timestamp) > STALE_DAYS_SECONDS)
        row.updated:SetText(isStale and ("|cffff8800" .. (data.updated or "") .. " " .. L("STALE") .. "|r") or (data.updated or ""))

        local profs = data.profs or {}
        if #profs == 0 then
            row.emptyText:SetText(L("NO_PRIMARY"))
            row.emptyText:Show()
            row.bars[1]:Hide()
            row.bars[2]:Hide()
        else
            row.emptyText:Hide()
            for bIdx = 1, 2 do
                local bar = row.bars[bIdx]
                local p = profs[bIdx]
                if p then
                    local meta = PROF_META[p.key]
                    bar.charKey = key
                    bar.profKey = p.key
                    bar:Show()
                    bar:SetValue(p.rank or 0)
                    local nearCap = (p.maxRank < MAX_SKILL and p.rank >= (p.maxRank - CAP_WARNING_THRESHOLD))
                    if (p.rank or 0) >= MAX_SKILL then
                        bar:SetStatusBarColor(C.master[1], C.master[2], C.master[3], C.master[4])
                    elseif nearCap then
                        bar:SetStatusBarColor(C.nearCap[1], C.nearCap[2], C.nearCap[3], C.nearCap[4])
                    elseif p.crafting then
                        bar:SetStatusBarColor(C.craft[1], C.craft[2], C.craft[3], C.craft[4])
                    else
                        bar:SetStatusBarColor(C.gather[1], C.gather[2], C.gather[3], C.gather[4])
                    end
                    bar.icon:SetTexture(meta and meta.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
                    local label = GetProfLabel(p.key)
                    local modStr = (p.mod and p.mod > 0) and string.format(" (+%d)", p.mod) or ""
                    local milestoneStr = p.crafting and string.format(" [%d/3]", CountLegacyMilestones(p.rank)) or ""
                    bar.text:SetText(label)
                    bar.valText:SetText(string.format("%d%s/%d%s", p.rank, modStr, p.maxRank, milestoneStr))

                    local hint = GetNextCapHint(p.key, p.rank, p.maxRank)
                    bar.tooltipText = hint and (label .. "\n" .. hint .. "\n" .. (p.crafting and L("TT_CRAFTING") or L("TT_GATHERING")))
                        or (p.crafting and (label .. "\n" .. L("TT_CRAFTING")) or (label .. "\n" .. L("TT_GATHERING")))
                else
                    bar.charKey = nil
                    bar.profKey = nil
                    bar:Hide()
                end
            end
        end

        local secParts = {}
        for _, s in ipairs(data.secondary or {}) do
            local capColor = (s.maxRank < MAX_SKILL and s.rank >= (s.maxRank - CAP_WARNING_THRESHOLD)) and "|cfff39c12" or "|cffbcc5d1"
            table.insert(secParts, string.format("%s %s%d/%d|r", GetProfLabel(s.key), capColor, s.rank, s.maxRank))
        end
        if #secParts > 0 then
            row.secondaryText:SetText("|cff707887" .. L("SECONDARY_LABEL") .. "|r  " .. table.concat(secParts, "   ·   "))
        else
            row.secondaryText:SetText("|cff58606d" .. L("SECONDARY_NONE") .. "|r")
        end

        yOffset = yOffset - 74
    end

    local totalMilestones = 0
    for _, profKey in ipairs(CRAFT_ORDER) do
        totalMilestones = totalMilestones + CountLegacyMilestones(RosterCraftDB.accountBest[profKey] or 0)
    end
    local summary = string.format(L("SUMMARY_ROSTER"), #keys, totalMilestones)
    if RosterCraftDB.showGold then
        summary = summary .. string.format(L("SUMMARY_GOLD"), FormatGold(totalGold))
    end
    summaryText:SetText(summary)
    content:SetHeight(math.max(1, -yOffset))
end

local function RefreshLegacy()
    local totalMilestones = 0
    for _, profKey in ipairs(CRAFT_ORDER) do
        local bestRank = 0
        local bestChar = nil
        for _, data in pairs(RosterCraftDB.chars) do
            for _, p in ipairs(data.profs or {}) do
                if p.key == profKey and (p.rank or 0) > bestRank then
                    bestRank = p.rank or 0
                    bestChar = data.name
                end
            end
        end
        if (RosterCraftDB.accountBest[profKey] or 0) > bestRank then
            bestRank = RosterCraftDB.accountBest[profKey]
        end

        local card = legacyRows[profKey]
        card.title:SetText(GetProfLabel(profKey))
        if bestChar then
            card.bestText:SetText(string.format(L("LEGACY_BEST"), bestChar, bestRank))
        else
            card.bestText:SetText(L("LEGACY_NONE"))
        end

        for _, b in ipairs(card.badges) do
            local unlocked = bestRank >= b.milestone
            if unlocked then
                totalMilestones = totalMilestones + 1
                b:SetBackdropColor(0.22, 0.30, 0.14, 0.95)
                b:SetBackdropBorderColor(C.master[1], C.master[2], C.master[3], 0.95)
                b.text:SetText("|cffffd100✓ " .. b.milestone .. "|r")
            else
                b:SetBackdropColor(C.tabIdle[1], C.tabIdle[2], C.tabIdle[3], 0.9)
                b:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], 0.8)
                b.text:SetText("|cff666e7a" .. b.milestone .. "|r")
            end
        end
    end

    legacyHeader:SetText(string.format(L("LEGACY_HEADER"), totalMilestones))
    legacyBar:SetValue(totalMilestones)
end

local function GetItemDisplayName(itemID)
    if RosterCraftDB and RosterCraftDB.itemNames and RosterCraftDB.itemNames[itemID] then
        return RosterCraftDB.itemNames[itemID]
    end
    if GetItemInfo then
        local name = GetItemInfo(itemID)
        if name and name ~= "" then
            if RosterCraftDB and RosterCraftDB.itemNames then
                RosterCraftDB.itemNames[itemID] = name
            end
            return name
        end
    end
    return "Item #" .. tostring(itemID)
end

local function GetItemDisplayIcon(itemID)
    if RosterCraftDB and RosterCraftDB.itemIcons and RosterCraftDB.itemIcons[itemID] then
        return RosterCraftDB.itemIcons[itemID]
    end
    if GetItemInfoInstant then
        local _, _, _, _, icon = GetItemInfoInstant(itemID)
        if icon then
            if RosterCraftDB and RosterCraftDB.itemIcons then
                RosterCraftDB.itemIcons[itemID] = icon
            end
            return icon
        end
    end
    if GetItemInfo then
        local _, _, _, _, _, _, _, _, _, icon = GetItemInfo(itemID)
        if icon then
            if RosterCraftDB and RosterCraftDB.itemIcons then
                RosterCraftDB.itemIcons[itemID] = icon
            end
            return icon
        end
    end
    if GetItemIcon then
        local icon = GetItemIcon(itemID)
        if icon then
            if RosterCraftDB and RosterCraftDB.itemIcons then
                RosterCraftDB.itemIcons[itemID] = icon
            end
            return icon
        end
    end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function RefreshItems()
    for _, r in ipairs(itemRows) do r:Hide() end
    searchPlaceholder:SetText(L("SEARCH_PLACEH"))
    searchPlaceholder:SetShown(searchQuery == "" and not searchBox:HasFocus())

    local results = {}
    local aggregated = {}
    local hasAnyItem = false

    for charKey, inv in pairs(RosterCraftDB.items or {}) do
        local charData = RosterCraftDB.chars and RosterCraftDB.chars[charKey]
        local charName = (charData and charData.name) or charKey

        local function AddEntry(itemID, count, isBank)
            if not itemID or count <= 0 then return end
            hasAnyItem = true
            local itemName = GetItemDisplayName(itemID)
            local match = (searchQuery == "")
                or (itemName:lower():find(searchQuery, 1, true) ~= nil)
                or (tostring(itemID) == searchQuery)
            if not match then return end

            if not aggregated[itemID] then
                aggregated[itemID] = { id = itemID, name = itemName, total = 0, chars = {} }
            end
            aggregated[itemID].total = aggregated[itemID].total + count
            if not aggregated[itemID].chars[charName] then
                aggregated[itemID].chars[charName] = { bag = 0, bank = 0 }
            end
            if isBank then
                aggregated[itemID].chars[charName].bank = aggregated[itemID].chars[charName].bank + count
            else
                aggregated[itemID].chars[charName].bag = aggregated[itemID].chars[charName].bag + count
            end
        end

        for itemID, count in pairs(inv.bags or {}) do AddEntry(itemID, count, false) end
        for itemID, count in pairs(inv.bank or {}) do AddEntry(itemID, count, true) end
    end

    for _, entry in pairs(aggregated) do
        table.insert(results, entry)
    end
    table.sort(results, function(a, b)
        if searchQuery == "" and a.total ~= b.total then
            return a.total > b.total
        end
        return a.name < b.name
    end)

    if not hasAnyItem then
        searchHint:SetText(L("SEARCH_NO_ITEMS"))
        itemContent:SetHeight(1)
        return
    end

    if #results == 0 then
        searchHint:SetText(string.format(L("SEARCH_NO_RES"), searchQuery))
        itemContent:SetHeight(1)
        return
    end

    searchHint:SetText("|cff2ecc71" .. string.format(L("SEARCH_COUNT"), #results) .. "|r")

    local yOffset = -2
    for idx, entry in ipairs(results) do
        local row = itemRows[idx]
        if not row then
            row = CreateFrame("Frame", nil, itemContent, BackdropTemplateMixin and "BackdropTemplate" or nil)
            row:SetSize(710, 42)
            ApplyFlatBackdrop(row, C.bgCard, C.border)

            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(28, 28)
            row.icon:SetPoint("LEFT", row, "LEFT", 8, 0)
            row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

            row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 10, -1)

            row.details = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            row.details:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 10, 1)

            row.total = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.total:SetPoint("RIGHT", row, "RIGHT", -12, 0)

            itemRows[idx] = row
        end

        row:SetPoint("TOPLEFT", itemContent, "TOPLEFT", 0, yOffset)
        row:Show()
        row.icon:SetTexture(GetItemDisplayIcon(entry.id))
        row.name:SetText(entry.name)
        row.total:SetText("|cffffd100×" .. entry.total .. "|r")

        local parts = {}
        for charName, counts in pairs(entry.chars) do
            local sum = counts.bag + counts.bank
            if counts.bank > 0 then
                table.insert(parts, string.format("%s: " .. L("SEARCH_BANK"), charName, sum, counts.bank))
            else
                table.insert(parts, string.format("%s: %d", charName, sum))
            end
        end
        table.sort(parts)
        row.details:SetText(table.concat(parts, "   ·   "))

        yOffset = yOffset - 46
    end
    itemContent:SetHeight(math.max(1, -yOffset))
end

RefreshUI = function()
    InitDB()
    title:SetText(L("TITLE"))
    scanBtn.label:SetText(L("SCAN_BTN"))
    recalcBtn.label:SetText(L("RECALC_BTN"))
    goldBtn.label:SetText(L("GOLD_BTN"))
    goldBtn:SetActive(RosterCraftDB.showGold)

    for code, btn in pairs(langButtons) do
        btn:SetActive(code == RosterCraftDB.lang)
    end
    for _, td in ipairs(tabDefs) do
        tabButtons[td.key].label:SetText(L(td.labelKey))
        tabButtons[td.key]:SetActive(activeTab == td.key)
    end

    rosterPanel:SetShown(activeTab == "ROSTER")
    legacyPanel:SetShown(activeTab == "LEGACY")
    itemsPanel:SetShown(activeTab == "ITEMS")

    if activeTab == "ROSTER" then
        RefreshRoster()
    elseif activeTab == "LEGACY" then
        RefreshLegacy()
    elseif activeTab == "ITEMS" then
        RefreshItems()
    end

    if recipeFrame:IsShown() then
        RefreshRecipePopup()
    end

    if helpFrame:IsShown() then
        RefreshHelpPopup()
    end
end

-- =====================================================================
-- Minimap Button (atan2 / atan compatible + dynamic orbit)
-- =====================================================================
local minimapBtn = CreateFrame("Button", "RosterCraftMinimapButton", Minimap)
minimapBtn:SetSize(31, 31)
minimapBtn:SetFrameStrata("MEDIUM")
minimapBtn:SetPoint("CENTER")
minimapBtn:RegisterForDrag("LeftButton")
minimapBtn:RegisterForClicks("LeftButtonUp")

local mmIcon = minimapBtn:CreateTexture(nil, "BACKGROUND")
mmIcon:SetSize(20, 20)
mmIcon:SetPoint("CENTER", 0, 1)
mmIcon:SetTexture("Interface\\AddOns\\RosterCraft\\img\\RosterCraftIcon\\RosterCraft.tga")

local mmBorder = minimapBtn:CreateTexture(nil, "OVERLAY")
mmBorder:SetSize(53, 53)
mmBorder:SetPoint("TOPLEFT")
mmBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

local function UpdateMinimapPosition()
    local angle = math.rad((RosterCraftDB and RosterCraftDB.minimap and RosterCraftDB.minimap.angle) or 220)
    local radius = (Minimap:GetWidth() / 2) + 8
    local x = math.cos(angle) * radius
    local y = math.sin(angle) * radius
    minimapBtn:ClearAllPoints()
    minimapBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local atan2 = math.atan2 or math.atan
minimapBtn:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        cx, cy = cx / scale, cy / scale
        local angle = math.deg(atan2(cy - my, cx - mx))
        InitDB()
        RosterCraftDB.minimap.angle = angle
        UpdateMinimapPosition()
    end)
end)
minimapBtn:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
end)
minimapBtn:SetScript("OnClick", function()
    if frame:IsShown() then
        frame:Hide()
    else
        ScanCharacter(false)
        RefreshUI()
        frame:Show()
    end
end)
minimapBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("|cffffd100RosterCraft|r v2.1.0", 1, 0.82, 0, 1, true)
    GameTooltip:AddLine(L("TT_MM_LEFT"), 1, 1, 1)
    GameTooltip:AddLine(L("TT_MM_DRAG"), 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)
minimapBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Cross-character item tooltips (modern + Classic compatibility)
local function AddAltCountsToTooltip(tooltip)
    if not tooltip or not tooltip.GetItem then return end
    local _, link = tooltip:GetItem()
    if not link then return end
    local itemID = tonumber(link:match("item:(%d+)"))
    if not itemID or not RosterCraftDB or not RosterCraftDB.items then return end

    local lines = {}
    local total = 0
    for charKey, inv in pairs(RosterCraftDB.items) do
        local bagCount = (inv.bags and inv.bags[itemID]) or 0
        local bankCount = (inv.bank and inv.bank[itemID]) or 0
        local sum = bagCount + bankCount
        if sum > 0 then
            total = total + sum
            local charData = RosterCraftDB.chars and RosterCraftDB.chars[charKey]
            local shortName = (charData and charData.name) or charKey
            local detail = (bankCount > 0) and string.format(L("TT_ITEMS_BANK"), sum, bankCount) or tostring(sum)
            table.insert(lines, string.format("  %s : |cffffffff%s|r", shortName, detail))
        end
    end

    if total > 0 then
        table.sort(lines)
        tooltip:AddLine(string.format(L("TT_ITEMS_TOTAL"), total))
        for _, l in ipairs(lines) do
            tooltip:AddLine(l, 0.85, 0.85, 0.85)
        end
        tooltip:Show()
    end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
        if tooltip == GameTooltip then
            AddAltCountsToTooltip(tooltip)
        end
    end)
elseif GameTooltip and GameTooltip.HookScript and GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetItem") then
    GameTooltip:HookScript("OnTooltipSetItem", AddAltCountsToTooltip)
end

-- Events & Debounce
local scanPending = false
local pendingProfs = false
local pendingBags = false
local function ScheduleScan(scanProfs, scanBags)
    if scanProfs then pendingProfs = true end
    if scanBags then pendingBags = true end
    if scanPending then return end
    scanPending = true
    local doScan = function()
        scanPending = false
        local doProfs, doBags = pendingProfs, pendingBags
        pendingProfs, pendingBags = false, false
        if doProfs then ScanCharacter(false) end
        if doBags then ScanBags(false) end
        if frame:IsShown() then RefreshUI() end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0.5, doScan)
    else
        doScan()
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_MONEY")
eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("BANKFRAME_OPENED")
eventFrame:RegisterEvent("TRADE_SKILL_SHOW")
eventFrame:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
eventFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        InitDB()
        UpdateMinimapPosition()
        ScanCharacter(false)
        ScanBags(false)
    elseif event == "PLAYER_MONEY" then
        ScanGold()
        if frame:IsShown() then RefreshUI() end
    elseif event == "BANKFRAME_OPENED" then
        ScanBags(true)
    elseif event == "BAG_UPDATE_DELAYED" then
        ScheduleScan(false, true)
    elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_LIST_UPDATE" then
        ScanOpenTradeSkill()
        if recipeFrame:IsShown() then RefreshRecipePopup() end
    else
        ScheduleScan(true, false)
    end
end)

-- Slash commands
SLASH_ROSTERCRAFT1 = "/rc"
SLASH_ROSTERCRAFT2 = "/rostercraft"
SlashCmdList["ROSTERCRAFT"] = function(msg)
    msg = (msg or ""):trim()
    local lower = msg:lower()

    if lower == "reset" then
        InitDB()
        local keepLang = RosterCraftDB.lang
        RosterCraftDB = {
            chars = {}, accountBest = {}, items = {}, itemNames = {}, itemIcons = {},
            recipes = {}, recipeCatalog = {}, minimap = { angle = 220 },
            showGold = true, showMissingRecipes = true, lang = keepLang,
        }
        UpdateMinimapPosition()
        ScanCharacter(false)
        ScanBags(false)
        RefreshUI()
        print(L("MSG_RESET"))
        return
    elseif lower == "recalc" then
        RecalculateAccountBest()
        RefreshUI()
        print(L("MSG_RECALC"))
        return
    elseif lower == "gold" then
        InitDB()
        RosterCraftDB.showGold = not RosterCraftDB.showGold
        RefreshUI()
        print(RosterCraftDB.showGold and L("MSG_GOLD_ON") or L("MSG_GOLD_OFF"))
        return
    elseif lower:sub(1, 5) == "lang " then
        local code = lower:sub(6):trim()
        if I18N[code] then
            InitDB()
            RosterCraftDB.lang = code
            RefreshUI()
            print(string.format(L("MSG_LANG"), code:upper()))
        end
        return
    elseif lower:sub(1, 4) == "del " then
        local target = msg:sub(5):trim():lower()
        local removed = 0
        InitDB()
        for k, data in pairs(RosterCraftDB.chars) do
            if k:lower():find(target, 1, true) or (data.name and data.name:lower() == target) then
                RosterCraftDB.chars[k] = nil
                RosterCraftDB.items[k] = nil
                RosterCraftDB.recipes[k] = nil
                removed = removed + 1
            end
        end
        RefreshUI()
        print(string.format(L("MSG_REMOVED"), removed))
        return
    elseif lower == "help" then
        RefreshHelpPopup()
        helpFrame:Show()
        return
    end

    if frame:IsShown() then
        frame:Hide()
    else
        ScanCharacter(false)
        RefreshUI()
        frame:Show()
    end
end
