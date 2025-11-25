local xslt = require "kong.plugins.xslt-transform.xslt"
local kong = kong

local MyXsltHandler = {
  VERSION = "1.0",
  PRIORITY = 1000,
}

function MyXsltHandler:configure(configs)
  if not configs then
      return true
  end
  for i = 1, #configs do
      local config = configs[i]
      local xml = config.xslt_stylesheet
      config.xslt_stylesheet = xslt.new(xml)
  end
  return true
end

function MyXsltHandler:access(conf, ...)
  local body = kong.request.get_raw_body()
  if not body or #body == 0 then
    return kong.response.exit(400, { message = "Empty request body" })
  end
  local res = xslt.apply(conf.xslt_stylesheet, body, nil)
  return kong.response.exit(200, res)
end

return MyXsltHandler