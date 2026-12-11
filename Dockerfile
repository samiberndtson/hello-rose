# The binary is cross-compiled by `make rose` before the image is built.
FROM scratch
COPY bin/hello-linux-arm64 /hello
EXPOSE 8080
ENTRYPOINT ["/hello"]
