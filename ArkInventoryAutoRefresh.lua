-- ArkInventory Auto Refresh
--
-- While an ArkInventory window is open, ArkInventory does not move new items to the bar their
-- category belongs to; they stay in the slot where they appeared until the window is redrawn,
-- e.g. by a left click on ArkInventory's "Refresh" button.
--
-- This addon does the same left click 0.1, 1 and 2 seconds (DELAYS) after the bags changed
-- (looting, buying, selling, mail, moving items ...), so new items land on the right bar even if
-- the window stays open. It never redraws a window while the mouse is over it, an item is on the
-- cursor, edit mode is on, you are in combat or the window is being drawn anyway; it waits until
-- it can, and refreshes that became due in the meantime are done as one. Closed windows are
-- refreshed when they are opened.

local DELAYS = { 0.1, 1, 2 } -- seconds after the last bag change

local pending = { } -- loc_id -> list of GetTime( ) values at which a refresh is due

local function GetWindow( loc_id )
	return _G[ArkInventory.Const.Frame.Main.Name .. loc_id]
end

local function Ready( )
	return ArkInventory and ArkInventory.db and ArkInventory.Global and ArkInventory.Global.Location
end

local function CanRefresh( loc_id )
	if InCombatLockdown( ) or GetCursorInfo( ) or ArkInventory.Global.Mode.Edit then return false end
	local frame = GetWindow( loc_id )
	if not frame or not frame:IsVisible( ) or frame:IsMouseOver( ) then return false end
	local thread_id = string.format( ArkInventory.Global.Thread.Format.Window, loc_id )
	return not ArkInventory.ThreadRunning( thread_id )
end

local function MarkAll( )
	if not Ready( ) then return end
	local now = GetTime( )
	for loc_id, loc_data in pairs( ArkInventory.Global.Location ) do
		if loc_data.isMapped and loc_data.canView then
			-- a new change restarts the schedule, older pending refreshes are covered by it
			local due = { }
			for n, delay in ipairs( DELAYS ) do
				due[n] = now + delay
			end
			pending[loc_id] = due
		end
	end
end

local f = CreateFrame( "Frame" )
f:RegisterEvent( "BAG_UPDATE_DELAYED" )        -- any change in bags (and bank bags)
f:RegisterEvent( "PLAYERBANKSLOTS_CHANGED" )   -- main bank slots
f:SetScript( "OnEvent", MarkAll )

f:SetScript( "OnUpdate", function( )
	if not next( pending ) or not Ready( ) then return end
	local now = GetTime( )
	for loc_id, due in pairs( pending ) do
		local loc_data = ArkInventory.Global.Location[loc_id]
		if not loc_data then
			pending[loc_id] = nil
		elseif now >= due[1] and CanRefresh( loc_id ) then
			-- drop every refresh that is due by now, they are all done by this one
			while due[1] and now >= due[1] do
				table.remove( due, 1 )
			end
			if not due[1] then
				pending[loc_id] = nil
			end
			-- same as a left click on the Refresh button
			loc_data.retryCount = 0
			ArkInventory.Frame_Main_Generate( loc_id, ArkInventory.Const.Window.Draw.Recalculate )
		end
	end
end )
