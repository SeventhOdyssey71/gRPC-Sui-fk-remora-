#!/bin/bash

# Generate Swift gRPC client from proto files

set -e

echo "Generating Swift gRPC client..."

# Create output directories
mkdir -p Sources/SuiGRPC/Generated

# Copy proto files
cp -r ../protos .

# Install Swift protoc plugins if not already installed
if ! command -v protoc-gen-swift &> /dev/null; then
    echo "Installing Swift protoc plugins..."
    brew install swift-protobuf grpc-swift
fi

# Generate Swift code
protoc \
    --swift_out=Sources/SuiGRPC/Generated \
    --swift_opt=Visibility=Public \
    --grpc-swift_out=Sources/SuiGRPC/Generated \
    --grpc-swift_opt=Visibility=Public,Client=true,Server=false \
    --proto_path=protos \
    protos/sui/rpc/v2beta2/*.proto \
    protos/google/rpc/*.proto \
    protos/google/protobuf/*.proto

# Clean up
rm -rf protos

echo "Swift client generation complete!"
echo "Generated files are in Sources/SuiGRPC/Generated/"