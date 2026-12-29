const Start = require("@s/features/rejoin")
Start()
require("@s/core/config").OnChange("auto_rejoin", function(value)
	if value then
		Start()
	end
end)
return true
