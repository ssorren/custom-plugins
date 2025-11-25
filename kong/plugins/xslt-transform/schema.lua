local typedefs = require "kong.db.schema.typedefs"

return {
  name = "xslt-transform",
  fields = {
    {
      consumer = typedefs.no_consumer
    },
    {
      config = {
          type = "record",
          fields = {{
            xslt_stylesheet = { type = "string", required = true } }},  -- XSLT XML string
          },
      },
  },
}