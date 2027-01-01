--one that breaks does not take the rest with it
const Load = require("@s/plus/errors").Load

Load("listeners/expire_items", function()
	return require("@s/listeners/expire_items")
end)
Load("listeners/events/disconnect", function()
	return require("@s/listeners/events/disconnect")
end)
Load("listeners/events/monsters", function()
	return require("@s/listeners/events/monsters")
end)
Load("listeners/events/particles", function()
	return require("@s/listeners/events/particles")
end)

Load("listeners/events/clouds", function()
	require("@s/listeners/events/clouds")()
	return nil
end)

Load("listeners/events/passives", function()
	require("@s/listeners/events/passives")()
	return nil
end)

Load("listeners/hooks/alerts", function()
	return require("@s/listeners/hooks/alerts")
end)
Load("listeners/hooks/monsters", function()
	return require("@s/listeners/hooks/monsters")
end)
Load("listeners/hooks/movement", function()
	return require("@s/listeners/hooks/movement")
end)
Load("listeners/hooks/particles", function()
	return require("@s/listeners/hooks/particles")
end)
Load("listeners/hooks/tokens", function()
	return require("@s/listeners/hooks/tokens")
end)

Load("listeners/hooks/marks", function()
	require("@s/listeners/hooks/marks")()
	return nil
end)

Load("listeners/hooks/duped", function()
	require("@s/listeners/hooks/duped")()
	return nil
end)

Load("integrations/websocket", function()
	require("@s/integrations/websocket").Connect()
	return nil
end)
return nil
