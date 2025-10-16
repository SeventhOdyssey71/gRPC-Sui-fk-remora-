#!/bin/bash

# Generate Python gRPC client from proto files

set -e

echo "Generating Python gRPC client..."

# Create output directories
mkdir -p sui_grpc/pb/sui/rpc/v2beta2
mkdir -p sui_grpc/pb/google/rpc
mkdir -p sui_grpc/pb/google/protobuf

# Create __init__ files for Python packages
touch sui_grpc/__init__.py
touch sui_grpc/pb/__init__.py
touch sui_grpc/pb/sui/__init__.py
touch sui_grpc/pb/sui/rpc/__init__.py
touch sui_grpc/pb/sui/rpc/v2beta2/__init__.py
touch sui_grpc/pb/google/__init__.py
touch sui_grpc/pb/google/rpc/__init__.py
touch sui_grpc/pb/google/protobuf/__init__.py

# Copy proto files
cp -r ../protos .

# Generate Python code
python -m grpc_tools.protoc \
    --python_out=sui_grpc/pb \
    --pyi_out=sui_grpc/pb \
    --grpc_python_out=sui_grpc/pb \
    --proto_path=protos \
    protos/sui/rpc/v2beta2/*.proto \
    protos/google/rpc/*.proto \
    protos/google/protobuf/*.proto

# Fix imports in generated files (Python grpc generates absolute imports)
echo "Fixing imports..."
find sui_grpc/pb -name "*_pb2.py" -o -name "*_pb2_grpc.py" | while read file; do
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' 's/^import \(.*_pb2\)/from . import \1/g' "$file"
        sed -i '' 's/^from \(sui\|google\)/from sui_grpc.pb.\1/g' "$file"
    else
        # Linux
        sed -i 's/^import \(.*_pb2\)/from . import \1/g' "$file"
        sed -i 's/^from \(sui\|google\)/from sui_grpc.pb.\1/g' "$file"
    fi
done

# Clean up
rm -rf protos

echo "Python client generation complete!"
echo "Generated files are in sui_grpc/pb/"