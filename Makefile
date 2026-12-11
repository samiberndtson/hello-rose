APP       := hello
IMAGE     := hello-rose
TAG       := latest
# Apple's container CLI by default; override with `make CONTAINER=docker ...`
CONTAINER ?= container

BIN_DIR   := bin
HOST_BIN  := $(BIN_DIR)/$(APP)
ROSE_BIN  := $(BIN_DIR)/$(APP)-linux-arm64
TARBALL   := $(IMAGE).tar

GOFLAGS   := -trimpath
LDFLAGS   := -s -w

.PHONY: all build rose image save run-host run clean

all: save

## build: compile for this Mac (run it with `make run-host`)
build: $(HOST_BIN)
$(HOST_BIN): main.go go.mod
	go build $(GOFLAGS) -ldflags="$(LDFLAGS)" -o $@ .

## rose: cross-compile a static linux/arm64 binary for the ROSE Data Server
rose: $(ROSE_BIN)
$(ROSE_BIN): main.go go.mod
	CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build $(GOFLAGS) -ldflags="$(LDFLAGS)" -o $@ .

## image: build the linux/arm64 container image
image: $(ROSE_BIN)
	$(CONTAINER) build --platform linux/arm64 -t $(IMAGE):$(TAG) .

## save: export the image as a tarball to upload to RouterOS
save: image
	$(CONTAINER) image save --platform linux/arm64 -o $(TARBALL) $(IMAGE):$(TAG)

## run-host: run the native binary on the Mac
run-host: $(HOST_BIN)
	./$(HOST_BIN)

## run: test the container image locally on http://localhost:8080
run: image
	$(CONTAINER) run --rm -p 8080:8080 $(IMAGE):$(TAG)

clean:
	rm -rf $(BIN_DIR) $(TARBALL)
