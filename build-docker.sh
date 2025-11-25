docker  build --platform linux/amd64,linux/arm64 -t sal1103/soap-xml:1.0.1 . 
docker tag soap-xml:1.0.1 sal1103/soap-xml:latest
docker push sal1103/soap-xml:1.0.1
docker push sal1103/soap-xml:latest