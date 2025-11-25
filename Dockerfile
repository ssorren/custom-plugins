FROM kong/kong-gateway:3.12

# Ensure any patching steps are executed as root user
USER root

# Add custom plugin to the image
RUN apt-get update && apt-get install -y unzip build-essential libxml2-dev libxslt1-dev xsltproc
RUN luarocks install luasoap
RUN luarocks install xml2lua
# RUN luarocks install xmlua
# RUN luarocks install luaexpat
COPY ./kong/plugins/soap-request-transformer /usr/local/share/lua/5.1/kong/plugins/soap-request-transformer
COPY ./kong/plugins/xslt-transform /usr/local/share/lua/5.1/kong/plugins/xslt-transform
ENV KONG_PLUGINS=bundled,soap-request-transformer,xslt-transform

# Ensure kong user is selected for image execution
USER kong

# Run kong
ENTRYPOINT ["/entrypoint.sh"]
EXPOSE 8000 8443 8001 8444
STOPSIGNAL SIGQUIT
HEALTHCHECK --interval=10s --timeout=10s --retries=10 CMD kong health
CMD ["kong", "docker-start"]
