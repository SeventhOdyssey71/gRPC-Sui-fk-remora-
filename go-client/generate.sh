#!/bin/bash

# Generate Go gRPC client from proto files

set -e

echo "Setting up Go gRPC client generation..."

# Create output directories
mkdir -p pb/sui/rpc/v2beta2
mkdir -p pb/google/rpc  
mkdir -p pb/google/protobuf

# Copy proto files
cp -r ../protos .

# Generate Go code
echo "Generating Go code from proto files..."

# Generate Sui proto files
for proto in protos/sui/rpc/v2beta2/*.proto; do
    protoc \
        --go_out=. --go_opt=paths=source_relative \
        --go-grpc_out=. --go-grpc_opt=paths=source_relative \
        --proto_path=protos \
        "$proto"
done

# Generate Google proto files
for proto in protos/google/rpc/*.proto protos/google/protobuf/*.proto; do
    protoc \
        --go_out=. --go_opt=paths=source_relative \
        --go-grpc_out=. --go-grpc_opt=paths=source_relative \
        --proto_path=protos \
        "$proto"
done

# Clean up
rm -rf protos

echo "Go client generation complete!"
echo "Generated files are in the pb/ directory"