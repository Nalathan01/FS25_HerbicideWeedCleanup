HerbicideWeedCleanupSettingsEvent = {}
local HerbicideWeedCleanupSettingsEvent_mt = Class(HerbicideWeedCleanupSettingsEvent, Event)

InitEventClass(HerbicideWeedCleanupSettingsEvent, "HerbicideWeedCleanupSettingsEvent")

function HerbicideWeedCleanupSettingsEvent.emptyNew()
    return Event.new(HerbicideWeedCleanupSettingsEvent_mt)
end

function HerbicideWeedCleanupSettingsEvent.new(isRequest, mode)
    local self = HerbicideWeedCleanupSettingsEvent.emptyNew()
    self.isRequest = isRequest == true
    self.mode = mode or 1
    return self
end

function HerbicideWeedCleanupSettingsEvent:writeStream(streamId, connection)
    streamWriteBool(streamId, self.isRequest)
    streamWriteUInt8(streamId, self.mode)
end

function HerbicideWeedCleanupSettingsEvent:readStream(streamId, connection)
    self.isRequest = streamReadBool(streamId)
    self.mode = streamReadUInt8(streamId)
    self:run(connection)
end

function HerbicideWeedCleanupSettingsEvent:run(connection)
    local settings = HerbicideWeedCleanup ~= nil and HerbicideWeedCleanup.settings or nil
    if settings == nil then
        return
    end

    if connection:getIsServer() then
        settings:applyRemoteMode(self.mode)
        return
    end

    if self.isRequest then
        connection:sendEvent(HerbicideWeedCleanupSettingsEvent.new(false, settings.mode))
        return
    end

    local user = g_currentMission ~= nil and g_currentMission.userManager ~= nil and g_currentMission.userManager:getUserByConnection(connection) or nil
    if user == nil or user:getIsMasterUser() ~= true then
        connection:sendEvent(HerbicideWeedCleanupSettingsEvent.new(false, settings.mode))
        return
    end

    settings:applyRemoteMode(self.mode)
    settings:saveSettings()
    g_server:broadcastEvent(HerbicideWeedCleanupSettingsEvent.new(false, settings.mode), false)
end
