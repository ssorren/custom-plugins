To deploy custom plugins, the steps are as follows
- 1: Upload the schema files for custom plugins to your Konnect control plane
- 2: Ensure your deployed dataplane nodes have the plugin code with custom plugins enabled
- 3: Deploy your custom config


## 1: Upload Schemas
In a terminal window, export a variable for the control plane name which you are using.

```
export CONTROL_PLANE_NAME=<YOUR CONTROL PLANE NAME>
```

Ensure you are in the `custom-plugins` directory, and run the following scripts to upload the schemas to your control plane.


```
export CONTROL_PLANE_NAME=<YOUR CONTROL PLANE NAME>

export CONTROL_PLANE_ID=$(curl -s -X GET "https://us.api.konghq.com/v2/control-planes?filter\[name\]=${CONTROL_PLANE_NAME}" -H "Authorization: Bearer ${PAT}" | jq -r '.data[0].id' )
echo $CONTROL_PLANE_ID

curl -i -X POST \
  "https://us.api.konghq.com/v2/control-planes/${CONTROL_PLANE_ID}/core-entities/plugin-schemas" \
  --header "Content-Type: application/json" \
  --header "Authorization: Bearer ${PAT}" \
  --data "{
    \"lua_schema\": $(jq -Rs '.' ./kong/plugins/soap-request-transformer/schema.lua)
  }"

curl -i -X POST \
  "https://us.api.konghq.com/v2/control-planes/${CONTROL_PLANE_ID}/core-entities/plugin-schemas" \
  --header "Content-Type: application/json" \
  --header "Authorization: Bearer ${PAT}" \
  --data "{
    \"lua_schema\": $(jq -Rs '.' ./kong/plugins/xslt-transform/schema.lua)
  }"
```

## 2: Deploy Custom Docker Image
We have a custom Docker image which contains the code for the example plugins. To utilize this image in your dataplanes, update the `image` section of your values.yaml file to look like this:

```
image:
  repository: sal1103/soap-xml
  tag: "1.0.1"
```


in the `env` section of your values.yaml file, add an environment variable to enable the custom plugins:

```
env:
  plugins: "bundled,soap-request-transformer,xslt-transform"
```

Update your dataplanes using the `helm upgrade` command and wait for them to deploy.

## 3: Apply decK Config
Finally we can apply routes and plugin configs 
First ensure we're not deleting anything we don't wan to by running the following command:

```
deck gateway diff --konnect-control-plane-name $CONTROL_PLANE_NAME --konnect-token $PAT config.yaml
```

Assuming everything is ok, arun the following sync command:
```
deck gateway sync --konnect-control-plane-name $CONTROL_PLANE_NAME --konnect-token $PAT config.yaml
```


## Testing:

To test the XSLT plugin via curl, run the following command, ensuring you set the url to match your dataplane url:

```
export HTTP_ENDPOINT="http://localhost"
```


```
curl -X POST ${HTTP_ENDPOINT}/xslt \
  -H "Content-Type: application/xml" \
  --data-binary @sample_input.xml
```

And for the SOAP plugin:

```
curl -X POST ${HTTP_ENDPOINT}/example/execute \
  -H "Content-Type: application/json" \
  --data-binary @sample_input.json
```