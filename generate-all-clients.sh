#!/bin/bash

# Generate gRPC clients for multiple languages

set -e

PROTO_PATH="./protos"
LANGUAGES=("go" "python" "java" "kotlin" "csharp" "swift" "ruby" "php" "rust")

echo "🚀 Multi-Language gRPC Client Generator for Sui"
echo "================================================"

# Function to generate for each language
generate_for_language() {
    local lang=$1
    echo "Generating $lang client..."
    
    case $lang in
        go)
            mkdir -p clients/go
            protoc \
                --go_out=clients/go --go_opt=paths=source_relative \
                --go-grpc_out=clients/go --go-grpc_opt=paths=source_relative \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        python)
            mkdir -p clients/python
            python -m grpc_tools.protoc \
                --python_out=clients/python \
                --grpc_python_out=clients/python \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        java)
            mkdir -p clients/java
            protoc \
                --java_out=clients/java \
                --grpc-java_out=clients/java \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        kotlin)
            mkdir -p clients/kotlin
            protoc \
                --kotlin_out=clients/kotlin \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        csharp)
            mkdir -p clients/csharp
            protoc \
                --csharp_out=clients/csharp \
                --grpc_out=clients/csharp \
                --plugin=protoc-gen-grpc=grpc_csharp_plugin \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        swift)
            mkdir -p clients/swift
            protoc \
                --swift_out=clients/swift \
                --grpc-swift_out=clients/swift \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        ruby)
            mkdir -p clients/ruby
            grpc_tools_ruby_protoc \
                --ruby_out=clients/ruby \
                --grpc_out=clients/ruby \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        php)
            mkdir -p clients/php
            protoc \
                --php_out=clients/php \
                --grpc_out=clients/php \
                --plugin=protoc-gen-grpc=grpc_php_plugin \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
        rust)
            mkdir -p clients/rust
            protoc \
                --rust_out=clients/rust \
                --grpc_out=clients/rust \
                --plugin=protoc-gen-grpc=`which grpc_rust_plugin` \
                --proto_path=$PROTO_PATH \
                $PROTO_PATH/sui/rpc/v2beta2/*.proto
            ;;
    esac
    
    echo "✅ $lang client generated successfully!"
}

# Check if specific language is requested
if [ $# -eq 1 ]; then
    generate_for_language $1
else
    # Generate for all languages
    for lang in "${LANGUAGES[@]}"; do
        generate_for_language $lang || echo "⚠️  Failed to generate $lang client"
    done
fi

echo "
================================================
Generation complete! 
Clients are available in the 'clients/' directory
"