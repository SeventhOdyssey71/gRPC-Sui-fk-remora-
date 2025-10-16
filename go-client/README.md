# Sui gRPC Go Client

Go client for interacting with Sui blockchain via gRPC.

## Prerequisites

Install required tools:

```bash
# Install protoc compiler
brew install protobuf  # macOS
# or
apt-get install -y protobuf-compiler  # Linux

# Install Go protoc plugins
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
```

## Generate Go Client

```bash
# Using make
make generate

# Or using shell script
./generate.sh

# Or manually
protoc \
  --go_out=. --go_opt=paths=source_relative \
  --go-grpc_out=. --go-grpc_opt=paths=source_relative \
  --proto_path=../protos \
  ../protos/sui/rpc/v2beta2/*.proto
```

## Usage

### Basic Example

```go
package main

import (
    "context"
    "fmt"
    "log"
    
    "github.com/yourusername/sui-grpc-go/client"
)

func main() {
    // Create wallet reader for mainnet
    reader, err := client.NewSuiWalletReader("mainnet")
    if err != nil {
        log.Fatal(err)
    }
    defer reader.Close()
    
    // Read wallet data
    ctx := context.Background()
    address := "0x..."
    
    walletData, err := reader.ReadWallet(ctx, address)
    if err != nil {
        log.Fatal(err)
    }
    
    // Display balances
    for _, balance := range walletData.Balances {
        fmt.Printf("%s: %s\n", balance.CoinType, balance.TotalBalance)
    }
}
```

### Run the Example

```bash
# Download dependencies
go mod download

# Run with default wallet
go run cmd/client/main.go

# Run with specific address and network
go run cmd/client/main.go \
  -address="0x..." \
  -network="testnet"
```

## Custom Configuration

```go
config := &client.Config{
    Endpoint: "your-node.example.com",
    Port:     443,
    UseTLS:   true,
}

reader, err := client.NewSuiWalletReaderWithConfig(config)
```

## Available Networks

- `mainnet` - Sui Mainnet
- `testnet` - Sui Testnet
- `devnet` - Sui Devnet
- `localnet` - Local node (localhost:9000)

## Project Structure

```
go-client/
├── client/             # Client implementation
│   └── wallet_reader.go
├── cmd/               # Example applications
│   └── client/
│       └── main.go
├── pb/                # Generated protobuf code
│   └── sui/
│       └── rpc/
│           └── v2beta2/
│               ├── *.pb.go
│               └── *_grpc.pb.go
├── generate.sh        # Proto generation script
├── Makefile          # Build automation
├── go.mod            # Go module file
└── README.md         # This file
```

## API Methods

- `ReadWallet(ctx, address)` - Get complete wallet data
- `GetBalances(ctx, address)` - Get all token balances
- `GetBalance(ctx, address, coinType)` - Get specific token balance
- `GetOwnedObjects(ctx, address)` - Get all owned objects

## Build

```bash
# Build binary
make build

# Run binary
./bin/sui-client
```