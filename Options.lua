local _, NS = ...

local Options = {
	initialized = false,
	mainCategory = nil,
}
NS.Options = Options

local registeredVars = {}

local function NotifyAllSettings()
	if not (Settings and Settings.NotifyUpdate) then
		return
	end
	for _, varName in ipairs(registeredVars) do
		pcall(Settings.NotifyUpdate, varName)
	end
end

local function AddSectionHeader(layout, title)
	if layout and CreateSettingsListSectionHeaderInitializer then
		layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(title))
	end
end

local function AddButtonRow(layout, label, buttonText, onClick, tooltip)
	if layout and CreateSettingsButtonInitializer then
		-- 5. Argument zwingend false: verhindert Taint in Blizzards Optionssuche.
		layout:AddInitializer(CreateSettingsButtonInitializer(label, buttonText, onClick, tooltip, false))
	end
end

local function RegisterBool(category, varName, optKey, label, tooltip)
	local defaultVal = NS.DEFAULTS[optKey] == true
	local setting = Settings.RegisterProxySetting(
		category,
		varName,
		Settings.VarType.Boolean,
		label,
		defaultVal,
		function()
			local db = NS.GetDB()
			return db[optKey] == true
		end,
		function(val)
			local db = NS.GetDB()
			db[optKey] = val == true
			NS.FireCallback("OPTIONS_CHANGED")
		end
	)
	Settings.CreateCheckbox(category, setting, tooltip)
	table.insert(registeredVars, varName)
end

local function RegisterMappedSlider(category, varName, label, defaultVal, minVal, maxVal, step, getter, setter, formatter, tooltip)
	local setting = Settings.RegisterProxySetting(
		category,
		varName,
		Settings.VarType.Number,
		label,
		defaultVal,
		getter,
		setter
	)
	local sliderOpts = Settings.CreateSliderOptions(minVal, maxVal, step)
	if formatter and MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then
		sliderOpts:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, formatter)
	end
	Settings.CreateSlider(category, setting, sliderOpts, tooltip)
	table.insert(registeredVars, varName)
end

function Options:Init()
	if self.initialized then
		return
	end
	if not (
		Settings
		and Settings.RegisterVerticalLayoutCategory
		and Settings.RegisterAddOnCategory
		and Settings.RegisterProxySetting
		and Settings.CreateCheckbox
		and Settings.CreateDropdown
		and Settings.CreateSlider
		and Settings.CreateSliderOptions
		and Settings.CreateControlTextContainer
	) then
		return
	end

	local L = NS.L
	local mainCat, mainLayout = Settings.RegisterVerticalLayoutCategory("Auctionator Sniper Buyout")
	self.mainCategory = mainCat

	AddSectionHeader(mainLayout, L.OPT_SEC_SCANNER)

	RegisterMappedSlider(
		mainCat,
		"ASB_OPT_MIN_PROFIT_SILVER",
		L.OPT_MIN_PROFIT_SILVER,
		0,
		0,
		500,
		1,
		function()
			local copper = NS.GetDB().minProfitCopper or 1
			if copper <= 1 then
				return 0
			end
			return NS.Clamp(math.floor(copper / 100), 0, 500)
		end,
		function(val)
			local db = NS.GetDB()
			local s = math.floor(tonumber(val) or 0)
			db.minProfitCopper = (s <= 0) and 1 or (s * 100)
			NS.FireCallback("OPTIONS_CHANGED")
		end,
		function(v)
			local s = math.floor(tonumber(v) or 0)
			if s <= 0 then
				return L.OPT_MIN_PROFIT_1C
			end
			return string.format(L.OPT_MIN_PROFIT_SILVER_FMT, s)
		end,
		L.OPT_MIN_PROFIT_TIP
	)

	RegisterMappedSlider(
		mainCat,
		"ASB_OPT_MIN_PROFIT_PCT",
		L.OPT_MIN_MARGIN,
		NS.DEFAULTS.minProfitPercent,
		0,
		100,
		1,
		function()
			return tonumber(NS.GetDB().minProfitPercent) or 0
		end,
		function(val)
			NS.GetDB().minProfitPercent = NS.Clamp(math.floor(tonumber(val) or 0), 0, 100)
			NS.FireCallback("OPTIONS_CHANGED")
		end,
		function(v)
			local pct = math.floor(tonumber(v) or 0)
			if pct <= 0 then
				return L.OPT_MIN_MARGIN_OFF
			end
			return string.format(L.OPT_MIN_MARGIN_FMT, pct)
		end,
		L.OPT_MIN_MARGIN_TIP
	)

	RegisterBool(
		mainCat,
		"ASB_OPT_HIDE_OWN",
		"hideOwnAuctions",
		L.OPT_HIDE_OWN,
		L.OPT_HIDE_OWN_TIP
	)

	RegisterBool(
		mainCat,
		"ASB_OPT_DB_TODAY_ONLY",
		"dbScanTodayOnly",
		L.OPT_DB_TODAY,
		L.OPT_DB_TODAY_TIP
	)

	AddSectionHeader(mainLayout, L.OPT_SEC_SORT_BUY)

	local sortSetting = Settings.RegisterProxySetting(
		mainCat,
		"ASB_OPT_DEFAULT_SORT",
		Settings.VarType.String,
		L.OPT_DEFAULT_SORT,
		NS.DEFAULTS.defaultSortField,
		function()
			return NS.GetDB().defaultSortField or NS.DEFAULTS.defaultSortField
		end,
		function(val)
			local db = NS.GetDB()
			if NS.SORT_DEFAULT_ASC[val] ~= nil then
				db.defaultSortField = val
				db.defaultSortAsc = NS.SORT_DEFAULT_ASC[val] == true
				if NS.Scanner then
					NS.Scanner:SetSort(db.defaultSortField, db.defaultSortAsc)
				end
				NS.FireCallback("OPTIONS_CHANGED")
			end
		end
	)
	local function GetSortOptions()
		local c = Settings.CreateControlTextContainer()
		c:Add("totalProfit", L.OPT_SORT_TOTAL, L.OPT_SORT_TOTAL_TIP)
		c:Add("unitProfit", L.OPT_SORT_UNIT, L.OPT_SORT_UNIT_TIP)
		c:Add("name", L.OPT_SORT_NAME, L.OPT_SORT_NAME_TIP)
		c:Add("buyout", L.OPT_SORT_BUYOUT, L.OPT_SORT_BUYOUT_TIP)
		return c:GetData()
	end
	Settings.CreateDropdown(mainCat, sortSetting, GetSortOptions, L.OPT_DEFAULT_SORT_TIP)
	table.insert(registeredVars, "ASB_OPT_DEFAULT_SORT")

	RegisterMappedSlider(
		mainCat,
		"ASB_OPT_MAX_BUYOUT_GOLD",
		L.OPT_MAX_BUYOUT_GOLD,
		0,
		0,
		5000,
		10,
		function()
			return NS.Clamp(math.floor((NS.GetDB().maxBuyoutCopper or 0) / 10000), 0, 5000)
		end,
		function(val)
			local g = NS.Clamp(math.floor(tonumber(val) or 0), 0, 5000)
			NS.GetDB().maxBuyoutCopper = g * 10000
			NS.FireCallback("OPTIONS_CHANGED")
		end,
		function(v)
			local g = math.floor(tonumber(v) or 0)
			if g <= 0 then
				return L.OPT_UNLIMITED
			end
			return string.format(L.OPT_GOLD_FMT, g)
		end,
		L.OPT_MAX_BUYOUT_TIP
	)

	RegisterMappedSlider(
		mainCat,
		"ASB_OPT_MAX_COMMODITY_QTY",
		L.OPT_MAX_COMM_QTY,
		NS.DEFAULTS.maxCommodityQty,
		1,
		1000,
		5,
		function()
			return NS.Clamp(math.floor(tonumber(NS.GetDB().maxCommodityQty) or 200), 1, 1000)
		end,
		function(val)
			NS.GetDB().maxCommodityQty = NS.Clamp(math.floor(tonumber(val) or 200), 1, 1000)
			NS.FireCallback("OPTIONS_CHANGED")
		end,
		function(v)
			return string.format(L.OPT_QTY_UNIT_FMT, math.floor(tonumber(v) or 1))
		end,
		L.OPT_MAX_COMM_QTY_TIP
	)

	RegisterBool(
		mainCat,
		"ASB_OPT_CONFIRM_ITEM_BUY",
		"confirmItemBuy",
		L.OPT_CONFIRM_ITEM,
		L.OPT_CONFIRM_ITEM_TIP
	)

	AddSectionHeader(mainLayout, L.OPT_SEC_NOTIFY)

	RegisterBool(
		mainCat,
		"ASB_OPT_AUTO_OPEN_TAB",
		"autoOpenTab",
		L.OPT_AUTO_TAB,
		L.OPT_AUTO_TAB_TIP
	)

	RegisterBool(
		mainCat,
		"ASB_OPT_PLAY_SOUND",
		"playSound",
		L.OPT_PLAY_SOUND,
		L.OPT_PLAY_SOUND_TIP
	)

	RegisterBool(
		mainCat,
		"ASB_OPT_CHAT_SUMMARY",
		"chatSummary",
		L.OPT_CHAT_SUMMARY,
		L.OPT_CHAT_SUMMARY_TIP
	)

	AddSectionHeader(mainLayout, L.OPT_SEC_ACTIONS)

	AddButtonRow(
		mainLayout,
		L.OPT_TAB_ROW,
		L.OPT_TAB_BTN,
		function()
			if NS.OpenSniperTab then
				NS.OpenSniperTab()
			end
		end,
		L.OPT_TAB_TIP
	)

	AddButtonRow(
		mainLayout,
		L.OPT_DB_ROW,
		L.OPT_DB_BTN,
		function()
			NS.Scanner:AnalyzeAuctionatorDB()
		end,
		L.OPT_DB_TIP
	)

	AddButtonRow(
		mainLayout,
		L.OPT_RESET_ROW,
		L.OPT_RESET_BTN,
		function()
			NS.ResetDB()
			NotifyAllSettings()
			NS.Print(L.OPT_RESET_DONE)
		end,
		L.OPT_RESET_TIP
	)

	Settings.RegisterAddOnCategory(mainCat)
	self.initialized = true
end

function NS.OpenSettings()
	if type(InCombatLockdown) == "function" and InCombatLockdown() then
		NS.Print(NS.L.OPT_COMBAT_ERR)
		return
	end
	if Options.mainCategory and Settings and Settings.OpenToCategory then
		Settings.OpenToCategory(Options.mainCategory:GetID())
	end
end
