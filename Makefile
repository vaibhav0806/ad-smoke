.PHONY: all build test fmt vet clean

BINARY := server

all: fmt vet build

build:
	go build -o $(BINARY) .

test:
	go test -v ./...

fmt:
	gofmt -w .

vet:
	go vet ./...

clean:
	rm -f $(BINARY)
