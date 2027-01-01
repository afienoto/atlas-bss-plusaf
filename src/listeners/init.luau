--one that breaks does not take the rest with it
--darklua breaks when a module is called without a name for it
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
	const start = require("@s/listeners/events/clouds")
	start()
	return nil
end)

Load("listeners/events/passives", function()
	const start = require("@s/listeners/events/passives")
	start()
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
	const start = require("@s/listeners/hooks/marks")
	start()
	return nil
end)

Load("listeners/hooks/duped", function()
	const start = require("@s/listeners/hooks/duped")
	start()
	return nil
end)

Load("integrations/websocket", function()
	const start = require("@s/integrations/websocket").Connect
	start()
	return nil
end)
return nil
