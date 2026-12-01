-- =============================================================================
-- EF-18M Link-16 Mission Editor Descriptor
-- Verified against <DCS>/MissionEditor/modules/me_datalinks.lua (lines 605-661)
-- and <DCS>/CoreMods/aircraft/FA-18C/Datalinks/Link16.lua (DCS 2.9.30.28738).
-- Note: me_datalinks.loadDescriptor() runs inside a restricted setfenv without
-- dofile/loadfile, while getCorrectPath() resolves dlgPath against lfs.currentdir()
-- (<DCS>/). Pointing dlgPath directly to CoreMods/aircraft/FA-18C/Datalinks/Link16.dlg
-- avoids duplicating the 2,240-line dialog file.
-- =============================================================================

dlgPath = "CoreMods/aircraft/FA-18C/Datalinks/Link16.dlg"

local currentDatalinks = {}
local currentUnitsTable

local coL_AddGroupMembers_SelectedName = nil
local coL_AddGroupDonors_SelectedName  = nil
local coL_AddUnitMembers_SelectedName  = nil
local coL_AddUnitDonors_SelectedName   = nil

local ownUnitId
local ownUnitIndexInGroup

local availableTransmitPower = {
	NORM  = 0,
	MED   = 1,
	LO    = 2,
	MIXED = 3,
	OFF   = 4,
}

function onShow_TGI_Settings(self)
	onAction("Panel_Settings", "setVisible", true)
	onAction("Panel_Network", "setVisible", false)
end

function onShow_TGI_Network(self)
	onAction("Panel_Settings", "setVisible", false)
	onAction("Panel_Network", "setVisible", true)
end

callBacks = {
	{ name = "TGI_Settings", type = "onShow", fun = onShow_TGI_Settings },
	{ name = "TGI_Network",  type = "onShow", fun = onShow_TGI_Network },
}

local function is_letter(c)
	return (c >= 0x41 and c <= 0x5A) or (c >= 0x61 and c <= 0x7A)
end

local function is_digit(c)
	return c >= 0x30 and c <= 0x39
end

local function is_space(c)
	return c == 0x20
end

local function custom_input_filter_callsign(text)
	local ret = ""
	for i = 1, #text do
		local c = string.byte(text, i)
		if is_letter(c) or is_digit(c) or is_space(c) then
			ret = ret .. string.char(c)
		else
			return ret
		end
	end
	return ret
end

function onChange_eB_VoiceCallsign(self, datalinks)
	local checkedValue = custom_input_filter_callsign(self:getText())
	datalinks.settings.voiceCallsign = checkedValue
	self:setText(checkedValue)
end

function onChange_coL_TransmitPower(self, datalinks)
	local selectItem = self:getSelectedItem()
	if selectItem then
		datalinks.settings.transmitPower = self:getItemIndex(selectItem)
	end
end

function onChange_b_AddGroup_Members(self, datalinks)
	for groupIndex, dv in pairs(currentUnitsTable) do
		if getNameByGroupId(groupIndex) == coL_AddGroupMembers_SelectedName then
			for j = 1, #currentUnitsTable[groupIndex] do
				if not isUnitAlreadyInList(currentUnitsTable[groupIndex][j]) then
					if #datalinks.network.teamMembers < 4 then
						table.insert(datalinks.network.teamMembers, { missionUnitId = currentUnitsTable[groupIndex][j] })
					end
				end
			end
			break
		end
	end
	currentDatalinks = datalinks
	update(currentDatalinks)
end

function onChange_b_AddUnit_Members(self, datalinks)
	for groupIndex, dv in pairs(currentUnitsTable) do
		for j = 1, #currentUnitsTable[groupIndex] do
			if getNameByUnitId(currentUnitsTable[groupIndex][j]) == coL_AddUnitMembers_SelectedName and #datalinks.network.teamMembers < 4 then
				table.insert(datalinks.network.teamMembers, { missionUnitId = currentUnitsTable[groupIndex][j] })
			end
		end
	end
	currentDatalinks = datalinks
	update(currentDatalinks)
end

function onChange_b_AddGroup_Donors(self, datalinks)
	for groupIndex, dv in pairs(currentUnitsTable) do
		if getNameByGroupId(groupIndex) == coL_AddGroupDonors_SelectedName then
			for j = 1, #currentUnitsTable[groupIndex] do
				if not isUnitAlreadyInList(currentUnitsTable[groupIndex][j]) then
					if #datalinks.network.donors < 8 then
						table.insert(datalinks.network.donors, { missionUnitId = currentUnitsTable[groupIndex][j] })
					end
				end
			end
			break
		end
	end
	currentDatalinks = datalinks
	update(currentDatalinks)
end

function onChange_b_AddUnit_Donors(self, datalinks)
	for groupIndex, dv in pairs(currentUnitsTable) do
		for j = 1, #currentUnitsTable[groupIndex] do
			if getNameByUnitId(currentUnitsTable[groupIndex][j]) == coL_AddUnitDonors_SelectedName and #datalinks.network.donors < 8 then
				table.insert(datalinks.network.donors, { missionUnitId = currentUnitsTable[groupIndex][j] })
			end
		end
	end
	currentDatalinks = datalinks
	update(currentDatalinks)
end

function onChange_coL_AddGroup_Members(self, datalinks)
	local selectItem = self:getSelectedItem()
	if selectItem then
		coL_AddGroupMembers_SelectedName = self:getText(selectItem)
	end
end

function onChange_coL_AddGroup_Donors(self, datalinks)
	local selectItem = self:getSelectedItem()
	if selectItem then
		coL_AddGroupDonors_SelectedName = self:getText(selectItem)
	end
end

function onChange_coL_AddUnit_Members(self, datalinks)
	local selectItem = self:getSelectedItem()
	if selectItem then
		coL_AddUnitMembers_SelectedName = self:getText(selectItem)
	end
end

function onChange_coL_AddUnit_Donors(self, datalinks)
	local selectItem = self:getSelectedItem()
	if selectItem then
		coL_AddUnitDonors_SelectedName = self:getText(selectItem)
	end
end

function onChange_delButtonMembers(self, datalinks)
	if self.wData.member ~= ownUnitIndexInGroup then
		table.remove(datalinks.network.teamMembers, self.wData.member)
		currentDatalinks = datalinks
		if self.wData.member < ownUnitIndexInGroup then
			ownUnitIndexInGroup = ownUnitIndexInGroup - 1
		end
		update(currentDatalinks)
	end
end

function onChange_delButtonDonors(self, datalinks)
	table.remove(datalinks.network.donors, self.wData.member)
	currentDatalinks = datalinks
	update(currentDatalinks)
end

function configurateSettingsTab()
	onAction("eB_AIC",  "setText", currentDatalinks.settings.AIC_Channel)
	onAction("eB_FF1",  "setText", currentDatalinks.settings.FF1_Channel)
	onAction("eB_FF2",  "setText", currentDatalinks.settings.FF2_Channel)
	onAction("eB_VOCA", "setText", currentDatalinks.settings.VOCA_Channel)
	onAction("eB_VOCB", "setText", currentDatalinks.settings.VOCB_Channel)

	local addProp = getAddPropByUnitId(currentDatalinks.network.teamMembers[ownUnitIndexInGroup].missionUnitId)
	if addProp ~= nil and addProp.VoiceCallsignNumber ~= nil and addProp.VoiceCallsignLabel ~= nil then
		onAction("eB_VoiceCallsign", "setText", addProp.VoiceCallsignLabel .. " " .. addProp.VoiceCallsignNumber)
	end
	onAction("coL_TransmitPower", "fill", {
		{ text = "NORM",  id = availableTransmitPower.NORM },
		{ text = "MED",   id = availableTransmitPower.MED },
		{ text = "LO",    id = availableTransmitPower.LO },
		{ text = "MIXED", id = availableTransmitPower.MIXED },
		{ text = "OFF",   id = availableTransmitPower.OFF },
	})
	onAction("coL_TransmitPower", "add_callback", { "onChange", onChange_coL_TransmitPower })
	onAction("coL_TransmitPower", "selectItem", currentDatalinks.settings.transmitPower)
end

function configurateNetworkTab()
	onAction("Grid_Members", "removeAllRows")
	for i, dv in ipairs(currentDatalinks.network.teamMembers) do
		if currentDatalinks.network.teamMembers[i].missionUnitId ~= nil then
			local name = getNameByUnitId(currentDatalinks.network.teamMembers[i].missionUnitId)
			local addProp = getAddPropByUnitId(currentDatalinks.network.teamMembers[i].missionUnitId)
			if addProp ~= nil and addProp.VoiceCallsignNumber ~= nil and addProp.VoiceCallsignLabel ~= nil then
				if i == ownUnitIndexInGroup then
					onAction("Grid_Members", "addRow", {
						{ widget = "Static", text = i },
						{ widget = "Static", text = name },
						{ widget = "Static", text = addProp.VoiceCallsignLabel .. " " .. addProp.VoiceCallsignNumber },
						{ widget = "Static", text = addProp.STN_L16 },
					})
				else
					onAction("Grid_Members", "addRow", {
						{ widget = "Static", text = i },
						{ widget = "Static", text = name },
						{ widget = "Static", text = addProp.VoiceCallsignLabel .. " " .. addProp.VoiceCallsignNumber },
						{ widget = "Static", text = addProp.STN_L16 },
						{ widget = "Button", SkinName = "datalinks_btn_del", wData = { name = "delButtonMembers" .. tostring(i), member = i }, onChange = onChange_delButtonMembers },
					})
				end
			end
		end
	end

	onAction("Grid_Donors", "removeAllRows")
	for i, dv in ipairs(currentDatalinks.network.donors) do
		if currentDatalinks.network.donors[i].missionUnitId ~= nil then
			local name = getNameByUnitId(currentDatalinks.network.donors[i].missionUnitId)
			local addProp = getAddPropByUnitId(currentDatalinks.network.donors[i].missionUnitId)
			if addProp ~= nil and addProp.VoiceCallsignNumber ~= nil and addProp.VoiceCallsignLabel ~= nil then
				onAction("Grid_Donors", "addRow", {
					{ widget = "Static", text = i },
					{ widget = "Static", text = name },
					{ widget = "Static", text = addProp.VoiceCallsignLabel .. " " .. addProp.VoiceCallsignNumber },
					{ widget = "Static", text = addProp.STN_L16 },
					{ widget = "Button", SkinName = "datalinks_btn_del", wData = { name = "delButtonDonors" .. tostring(i), member = i }, onChange = onChange_delButtonDonors },
				})
			end
		end
	end
end

function compareTables(currentTable, defaultTable)
	local returnTable = {}
	local founded = false
	for dk, dv in pairs(defaultTable) do
		founded = false
		for ck, cv in pairs(currentTable) do
			if ck == dv then
				founded = true
				break
			end
		end
		if not founded then
			table.insert(returnTable, dv)
		end
	end
	return returnTable
end

function checkingInputData(currentDatalinks)
	local returnTable = compareTables(currentDatalinks, { "settings", "network" })
	for dk, dv in pairs(returnTable) do
		if dv == "settings" then
			local mainSettings = { settings = {} }
			recursiveCopyTable(currentDatalinks, mainSettings)
		end
		if dv == "network" then
			local insertTable = { network = { teamMembers = {}, donors = {} } }
			recursiveCopyTable(currentDatalinks, insertTable)
			table.insert(currentDatalinks.network.teamMembers, { missionUnitId })
			table.insert(currentDatalinks.network.donors, { missionUnitId })
		end
	end

	returnTable = compareTables(currentDatalinks.network, { "teamMembers", "donors" })
	for dk, dv in pairs(returnTable) do
		if dv == "teamMembers" then
			local teamMembersMain = { teamMembers = {} }
			recursiveCopyTable(currentDatalinks.network, teamMembersMain)
			table.insert(currentDatalinks.network.teamMembers, { missionUnitId })
		end
		if dv == "donors" then
			local donorsMain = { donors = {} }
			recursiveCopyTable(currentDatalinks.network, donorsMain)
			table.insert(currentDatalinks.network.donors, { missionUnitId })
		end
	end
end

function getOwnIndex(a_datalink, unitId)
	for dk, dv in pairs(a_datalink.network.teamMembers) do
		if dv.missionUnitId == unitId then
			return dk
		end
	end
end

function init(a_datalink, unitIndex, unitId)
	currentDatalinks = a_datalink

	if a_datalink ~= nil then
		ownUnitIndexInGroup = getOwnIndex(a_datalink, unitId)
		if ownUnitIndexInGroup == nil then
			ownUnitIndexInGroup = unitIndex
		end
		ownUnitId = a_datalink.network.teamMembers[ownUnitIndexInGroup].missionUnitId
	else
		ownUnitId = -1
		ownUnitIndexInGroup = -1
	end

	checkingInputData(currentDatalinks)

	onAction("TGI_Network",    "setState",   true)
	onAction("Panel_Settings", "setVisible", false)
	onAction("Panel_Network",  "setVisible", true)

	onAction("b_AddGroup_Members", "add_callback", { "onChange", onChange_b_AddGroup_Members })
	onAction("b_AddUnit_Members",  "add_callback", { "onChange", onChange_b_AddUnit_Members })
	onAction("b_AddGroup_Donors",  "add_callback", { "onChange", onChange_b_AddGroup_Donors })
	onAction("b_AddUnit_Donors",   "add_callback", { "onChange", onChange_b_AddUnit_Donors })

	configurateSettingsTab()
	configurateNetworkTab()
	fillListsForManualAdd()
end

function fillSettingsTableByDefaultValues(datalinksData, data)
	datalinksData.settings.AIC_Channel   = 1
	datalinksData.settings.FF1_Channel   = 2
	datalinksData.settings.FF2_Channel   = 3
	datalinksData.settings.VOCA_Channel  = 4
	datalinksData.settings.VOCB_Channel  = 5
	datalinksData.settings.transmitPower = 0
end

function fillNetworkTableByDefaultValues(datalinksData, data)
	for i = 1, data.unit.index - 1 do
		table.insert(datalinksData.network.teamMembers, i, { missionUnitId = data.group[i].unitId })

		local teamMemberDatalinks = getDatalinksByUnitId(data.group[i].unitId)
		table.insert(teamMemberDatalinks.Link16.network.teamMembers, ownUnitIndexInGroup, { missionUnitId = data.unit.unitId })
	end
	table.insert(datalinksData.network.teamMembers, ownUnitIndexInGroup, { missionUnitId = data.unit.unitId })
end

function onCopyPaste(data)
	ownUnitId           = data.unit.unitId
	ownUnitIndexInGroup = data.unit.index

	local datalinksData = {}
	recursiveCopyTable(datalinksData, data.unit.datalinks.Link16)

	datalinksData.network = {}
	recursiveCopyTable(datalinksData.network, { teamMembers = {} })
	recursiveCopyTable(datalinksData.network, { donors = {} })

	fillNetworkTableByDefaultValues(datalinksData, data)
	init(datalinksData, ownUnitIndexInGroup, ownUnitId)
	return datalinksData
end

function getDefault(data)
	ownUnitId           = data.unit.unitId
	ownUnitIndexInGroup = data.unit.index

	local datalinksData = { settings = {}, network = {} }
	recursiveCopyTable(datalinksData.network, { teamMembers = {} })
	recursiveCopyTable(datalinksData.network, { donors = {} })

	fillSettingsTableByDefaultValues(datalinksData, data)
	fillNetworkTableByDefaultValues(datalinksData, data)
	return datalinksData
end

function onCallbackRemoveUnit(data)
	if data.datalinks ~= nil and data.datalinks.Link16 ~= nil then
		for memberNum, dv in pairs(data.datalinks.Link16.network.teamMembers) do
			if data.deletedUnitId == data.datalinks.Link16.network.teamMembers[memberNum].missionUnitId then
				table.remove(data.datalinks.Link16.network.teamMembers, memberNum)
			end
		end
		for memberNum, dv in pairs(data.datalinks.Link16.network.donors) do
			if data.deletedUnitId == data.datalinks.Link16.network.donors[memberNum].missionUnitId then
				table.remove(data.datalinks.Link16.network.donors, memberNum)
			end
		end
	end
end

function update(a_datalinks)
	if a_datalinks ~= nil and a_datalinks.Link16 ~= nil then
		currentDatalinks = a_datalinks.Link16
	end

	configurateSettingsTab()
	configurateNetworkTab()
	fillListsForManualAdd()
end

function fillListsForManualAdd()
	currentUnitsTable = getUnitsGroupsWithAddPropName("STN_L16")

	fillGroupMembersList(currentUnitsTable)
	fillUnitMembersList(currentUnitsTable)
	fillGroupDonorsList(currentUnitsTable)
	fillUnitDonorsList(currentUnitsTable)
end

function fillGroupMembersList(unitsTable)
	onAction("coL_AddGroup_Members", "clear")
	coL_AddGroupMembers_SelectedName = nil

	local index = 1
	for groupIndex, dv in pairs(unitsTable) do
		if not isGroupAlreadyInList(unitsTable[groupIndex]) and getCoalitionByUnitId(unitsTable[groupIndex][ownUnitIndexInGroup]) == getCoalitionByUnitId(ownUnitId) then
			onAction("coL_AddGroup_Members", "add", {
				{ text = getNameByGroupId(groupIndex), id = index },
			})
			if coL_AddGroupMembers_SelectedName == nil then
				coL_AddGroupMembers_SelectedName = getNameByGroupId(groupIndex)
			end
			index = index + 1
		end
	end
	onAction("coL_AddGroup_Members", "add_callback", { "onChange", onChange_coL_AddGroup_Members })
	onAction("coL_AddGroup_Members", "selectItem", 1)
end

function fillUnitMembersList(unitsTable)
	onAction("coL_AddUnit_Members", "clear")
	coL_AddUnitMembers_SelectedName = nil

	local index = 1
	for groupIndex, dv in pairs(unitsTable) do
		for j = 1, #unitsTable[groupIndex] do
			if not isUnitAlreadyInList(unitsTable[groupIndex][j]) and getCoalitionByUnitId(unitsTable[groupIndex][j]) == getCoalitionByUnitId(ownUnitId) then
				onAction("coL_AddUnit_Members", "add", {
					{ text = getNameByUnitId(unitsTable[groupIndex][j]), id = index },
				})
				if coL_AddUnitMembers_SelectedName == nil then
					coL_AddUnitMembers_SelectedName = getNameByUnitId(unitsTable[groupIndex][j])
				end
				index = index + 1
			end
		end
	end
	onAction("coL_AddUnit_Members", "add_callback", { "onChange", onChange_coL_AddUnit_Members })
	onAction("coL_AddUnit_Members", "selectItem", 1)
end

function fillGroupDonorsList(unitsTable)
	onAction("coL_AddGroup_Donors", "clear")
	coL_AddGroupDonors_SelectedName = nil

	local index = 1
	for groupIndex, dv in pairs(unitsTable) do
		if not isGroupAlreadyInList(unitsTable[groupIndex]) and getCoalitionByUnitId(unitsTable[groupIndex][ownUnitIndexInGroup]) == getCoalitionByUnitId(ownUnitId) then
			onAction("coL_AddGroup_Donors", "add", {
				{ text = getNameByGroupId(groupIndex), id = index },
			})
			if coL_AddGroupDonors_SelectedName == nil then
				coL_AddGroupDonors_SelectedName = getNameByGroupId(groupIndex)
			end
			index = index + 1
		end
	end
	onAction("coL_AddGroup_Donors", "add_callback", { "onChange", onChange_coL_AddGroup_Donors })
	onAction("coL_AddGroup_Donors", "selectItem", 1)
end

function fillUnitDonorsList(unitsTable)
	onAction("coL_AddUnit_Donors", "clear")
	coL_AddUnitDonors_SelectedName = nil

	local index = 1
	for groupIndex, dv in pairs(unitsTable) do
		for j = 1, #unitsTable[groupIndex] do
			if not isUnitAlreadyInList(unitsTable[groupIndex][j]) and getCoalitionByUnitId(unitsTable[groupIndex][j]) == getCoalitionByUnitId(ownUnitId) then
				onAction("coL_AddUnit_Donors", "add", {
					{ text = getNameByUnitId(unitsTable[groupIndex][j]), id = index },
				})
				if coL_AddUnitDonors_SelectedName == nil then
					coL_AddUnitDonors_SelectedName = getNameByUnitId(unitsTable[groupIndex][j])
				end
				index = index + 1
			end
		end
	end
	onAction("coL_AddUnit_Donors", "add_callback", { "onChange", onChange_coL_AddUnit_Donors })
	onAction("coL_AddUnit_Donors", "selectItem", 1)
end

function isGroupAlreadyInList(group)
	local result = true
	for i = 1, #group do
		if not isUnitAlreadyInList(group[i]) then
			result = false
		end
	end
	return result
end

function isUnitAlreadyInList(unitId)
	for i, dv in pairs(currentDatalinks.network.teamMembers) do
		if unitId == currentDatalinks.network.teamMembers[i].missionUnitId then
			return true
		end
	end
	for i = 1, #currentDatalinks.network.donors do
		if unitId == currentDatalinks.network.donors[i].missionUnitId or unitId == ownUnitId then
			return true
		end
	end
	return false
end

function onCallbackChangeCountry()
end

function onCallbackChangeType(data)
	if data.datalinks ~= nil and data.datalinks.Link16 ~= nil then
		for memberNum, dv in pairs(data.datalinks.Link16.network.teamMembers) do
			if data.unitId == data.datalinks.Link16.network.teamMembers[memberNum].missionUnitId then
				table.remove(data.datalinks.Link16.network.teamMembers, memberNum)
			end
		end
		for memberNum, dv in pairs(data.datalinks.Link16.network.donors) do
			if data.unitId == data.datalinks.Link16.network.donors[memberNum].missionUnitId then
				table.remove(data.datalinks.Link16.network.donors, memberNum)
			end
		end
	end
end

function fixIds(a_datalinks, unitIdNewByOld)
	local toRemoveList = {}
	if a_datalinks ~= nil and a_datalinks.Link16 ~= nil then
		for memberNum, dv in pairs(a_datalinks.Link16.network.teamMembers) do
			if a_datalinks.Link16.network.teamMembers[memberNum].missionUnitId ~= nil and unitIdNewByOld[a_datalinks.Link16.network.teamMembers[memberNum].missionUnitId] == nil then
				table.insert(toRemoveList, memberNum)
			else
				a_datalinks.Link16.network.teamMembers[memberNum].missionUnitId = unitIdNewByOld[a_datalinks.Link16.network.teamMembers[memberNum].missionUnitId]
			end
		end
	end
	for i = #toRemoveList, 1, -1 do
		table.remove(a_datalinks.Link16.network.teamMembers, toRemoveList[i])
	end

	toRemoveList = {}
	if a_datalinks ~= nil and a_datalinks.Link16 ~= nil then
		for memberNum, dv in pairs(a_datalinks.Link16.network.donors) do
			if a_datalinks.Link16.network.donors[memberNum].missionUnitId ~= nil and unitIdNewByOld[a_datalinks.Link16.network.donors[memberNum].missionUnitId] == nil then
				table.insert(toRemoveList, memberNum)
			else
				a_datalinks.Link16.network.donors[memberNum].missionUnitId = unitIdNewByOld[a_datalinks.Link16.network.donors[memberNum].missionUnitId]
			end
		end
	end
	for i = #toRemoveList, 1, -1 do
		table.remove(a_datalinks.Link16.network.donors, toRemoveList[i])
	end
end
