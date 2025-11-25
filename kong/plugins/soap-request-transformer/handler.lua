local access = require("kong.plugins.soap-request-transformer.access")
local cjson = require("cjson")
local xml2lua = require("xml2lua")
local handler = require("xmlhandler.tree")


local SoapTransformerHandler = {
    VERSION = "0.0.1",
    PRIORITY = 801,
}

local function remove_attr_tags(e)
    if type(e) == "table" then
        for k, v in pairs(e) do
            if k == '_attr' then
                e[k] = nil
            end
            remove_attr_tags(v)
        end
    end
end

function SoapTransformerHandler:access(conf)
    access.execute(conf)
end

function SoapTransformerHandler:header_filter(conf)
    kong.response.clear_header("Content-Length")
    kong.response.set_header("Content-Type", "application/json")
end

function SoapTransformerHandler:body_filter(conf)
    local body = kong.response.get_raw_body()
    if body then
        kong.log("xml=", body)
        local xml = handler:new()
        local parser = xml2lua.parser(xml)
        parser:parse(body)
        local t = xml.root["soapenv:Envelope"]["soapenv:Body"]
        if conf.remove_attr_tags then
            remove_attr_tags(t)
        end
        local b, err = cjson.encode(t)
        if err then
            kong.log("err:",err)
        end
        kong.response.set_raw_body(b)
    end
end


return SoapTransformerHandler