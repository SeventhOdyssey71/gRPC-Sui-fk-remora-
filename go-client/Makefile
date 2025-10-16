.PHONY: install-tools generate clean build run

# Install required tools
install-tools:
	go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
	go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
	brew install protobuf || apt-get install -y protobuf-compiler || echo "Please install protoc manually"

# Generate Go code from proto files
generate: clean
	@echo "Creating output directories..."
	mkdir -p pb/sui/rpc/v2beta2
	mkdir -p pb/google/rpc
	mkdir -p pb/google/protobuf
	
	@echo "Copying proto files..."
	cp -r ../protos .
	
	@echo "Generating Go code from proto files..."
	protoc \
		--go_out=pb --go_opt=paths=source_relative \
		--go-grpc_out=pb --go-grpc_opt=paths=source_relative \
		--proto_path=protos \
		protos/sui/rpc/v2beta2/*.proto \
		protos/google/rpc/*.proto \
		protos/google/protobuf/*.proto
	
	@echo "Cleaning up proto files..."
	rm -rf protos
	
	@echo "Go code generation complete!"

# Clean generated files
clean:
	rm -rf pb/

# Build the example client
build:
	go build -o bin/sui-client cmd/client/main.go

# Run the example client
run:
	go run cmd/client/main.go

# Download dependencies
deps:
	go mod download
	go mod tidy