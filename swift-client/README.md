# Sui gRPC Swift Client

Swift client for interacting with Sui blockchain via gRPC. Supports iOS, macOS, tvOS, and watchOS.

## Requirements

- Swift 5.9 or higher
- Xcode 15 or higher
- iOS 14.0+ / macOS 11.0+ / tvOS 14.0+ / watchOS 7.0+

## Installation

### Swift Package Manager

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/sui-grpc-swift.git", from: "1.0.0")
]
```

Or in Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL
3. Click "Add Package"

## Generate gRPC Code

```bash
# Install required tools
brew install swift-protobuf grpc-swift

# Generate Swift code
./generate.sh
```

## Usage

### Basic Example

```swift
import SuiGRPC

// Create and connect wallet reader
let reader = try await SuiWalletReader.connected(to: .mainnet)

// Read wallet data
let walletData = try await reader.readWallet(address: "0x...")

// Display balances
for balance in walletData.balances {
    print("\(balance.coinName): \(balance.formattedAmount)")
}

// Close connection
try await reader.close()
```

### SwiftUI Example

```swift
import SwiftUI
import SuiGRPC

struct WalletView: View {
    @State private var walletData: WalletData?
    @State private var isLoading = false
    @State private var error: Error?
    
    let address = "0x..."
    
    var body: some View {
        List {
            if isLoading {
                ProgressView("Loading...")
            } else if let walletData = walletData {
                Section("Balances") {
                    ForEach(walletData.balances, id: \.coinType) { balance in
                        HStack {
                            Text(balance.coinName)
                            Spacer()
                            Text(balance.formattedAmount)
                        }
                    }
                }
                
                Section("Statistics") {
                    Label("Total Objects", systemImage: "cube.box")
                    Text("\(walletData.totalObjects)")
                }
            } else if let error = error {
                Text("Error: \(error.localizedDescription)")
                    .foregroundColor(.red)
            }
        }
        .navigationTitle("Wallet")
        .task {
            await loadWallet()
        }
    }
    
    func loadWallet() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let reader = try await SuiWalletReader.connected(to: .mainnet)
            walletData = try await reader.readWallet(address: address)
            try await reader.close()
        } catch {
            self.error = error
        }
    }
}
```

### UIKit Example

```swift
import UIKit
import SuiGRPC

class WalletViewController: UIViewController {
    private let reader = SuiWalletReader(network: .mainnet)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        Task {
            await loadWalletData()
        }
    }
    
    func loadWalletData() async {
        do {
            try await reader.connect()
            let walletData = try await reader.readWallet(address: "0x...")
            
            await MainActor.run {
                updateUI(with: walletData)
            }
            
            try await reader.close()
        } catch {
            print("Error: \(error)")
        }
    }
    
    func updateUI(with walletData: WalletData) {
        // Update your UI here
    }
}
```

## API Reference

### `SuiWalletReader`

Main class for reading wallet data.

#### Methods

- `connect() async throws` - Connect to gRPC server
- `readWallet(address: String) async throws -> WalletData` - Read complete wallet data
- `getBalances(address: String) async throws -> [Balance]` - Get all token balances
- `getBalance(address: String, coinType: String) async throws -> Balance?` - Get specific token balance
- `getOwnedObjects(address: String, limit: Int) async throws -> [OwnedObject]` - Get owned objects
- `close() async throws` - Close the connection

#### Static Methods

- `connected(to network: Network) async throws -> SuiWalletReader` - Create connected reader

### `Network`

Network enumeration with configurations.

```swift
public enum Network {
    case mainnet
    case testnet
    case devnet
    case localnet
    case custom(NetworkConfig)
}
```

### Models

#### `WalletData`
- `address: String` - Wallet address
- `balances: [Balance]` - Token balances
- `ownedObjects: [OwnedObject]` - Owned objects
- `totalObjects: Int` - Total object count
- `suiBalance: Balance?` - SUI balance if available

#### `Balance`
- `coinType: String` - Full coin type
- `totalBalance: String` - Total balance
- `lockedBalance: String` - Locked balance
- `coinName: String` - Extracted coin name
- `formattedAmount: String` - Formatted for display

#### `OwnedObject`
- `objectId: String` - Object ID
- `version: String` - Version
- `digest: String` - Digest
- `objectType: String?` - Optional type

## Custom Network Configuration

```swift
let config = NetworkConfig(
    endpoint: "your-node.example.com",
    port: 443,
    useTLS: true,
    timeout: 60
)

let reader = SuiWalletReader(network: .custom(config))
```

## Running the Example

```bash
# Build and run
swift run SuiGRPCExample

# Or open in Xcode
open Package.swift
# Then run the SuiGRPCExample target
```

## Testing

```bash
swift test
```

## Project Structure

```
swift-client/
├── Package.swift           # Swift Package Manager manifest
├── Sources/
│   ├── SuiGRPC/           # Main library
│   │   ├── NetworkConfig.swift
│   │   ├── Models.swift
│   │   ├── SuiWalletReader.swift
│   │   └── Generated/     # Generated proto files
│   └── SuiGRPCExample/    # Example executable
│       └── main.swift
├── Tests/
│   └── SuiGRPCTests/      # Unit tests
├── generate.sh            # Proto generation script
└── README.md             # This file
```

## Error Handling

The client provides typed errors through `SuiGRPCError`:

```swift
do {
    let walletData = try await reader.readWallet(address: address)
} catch let error as SuiGRPCError {
    switch error {
    case .invalidAddress(let message):
        print("Invalid address: \(message)")
    case .connectionFailed(let message):
        print("Connection failed: \(message)")
    case .requestFailed(let message):
        print("Request failed: \(message)")
    case .invalidResponse:
        print("Invalid server response")
    case .notConnected:
        print("Not connected to server")
    }
} catch {
    print("Unexpected error: \(error)")
}
```

## Performance Tips

1. Reuse connections for multiple requests
2. Use connection pooling for high-throughput apps
3. Implement retry logic for network failures
4. Cache frequently accessed data
5. Use async/await for concurrent operations

## License

MIT