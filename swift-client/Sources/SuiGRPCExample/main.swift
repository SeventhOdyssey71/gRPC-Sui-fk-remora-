import Foundation
import SuiGRPC

// Example wallet address
let walletAddress = "0x2c8921972f3ebcfff4e11c140d31fb349f5e92f9809ce3d11a29e34fd7cab9e3"

print("Sui gRPC Swift Client Example")
print("=" * 50)

// Create an async context
Task {
    do {
        print("Connecting to Sui mainnet...")
        
        // Create and connect wallet reader
        let reader = try await SuiWalletReader.connected(to: .mainnet)
        defer {
            Task {
                try? await reader.close()
            }
        }
        
        print("Reading wallet: \(walletAddress)\n")
        
        // Read wallet data
        let walletData = try await reader.readWallet(address: walletAddress)
        
        // Display balances
        print("BALANCES:")
        if walletData.balances.isEmpty {
            print("  No balances found")
        } else {
            for balance in walletData.balances {
                print("  \(balance.coinName): \(balance.formattedAmount)")
            }
        }
        
        // Display SUI balance specifically
        if let suiBalance = walletData.suiBalance {
            print("\nSUI Balance: \(suiBalance.formattedAmount)")
        }
        
        // Display owned objects
        print("\nOWNED OBJECTS:")
        print("  Total objects: \(walletData.totalObjects)")
        
        let objectsToShow = min(5, walletData.ownedObjects.count)
        for (index, object) in walletData.ownedObjects.prefix(objectsToShow).enumerated() {
            print("  \(index + 1). \(object.objectId)")
            if let type = object.objectType {
                print("     Type: \(type)")
            }
            print("     Version: \(object.version)")
        }
        
        if walletData.totalObjects > 5 {
            print("  ... and \(walletData.totalObjects - 5) more")
        }
        
        print("\n✅ Operation completed successfully!")
        
    } catch {
        print("❌ Error: \(error.localizedDescription)")
    }
    
    exit(0)
}

// Keep the program running
RunLoop.main.run()

// Helper extension for string multiplication
extension String {
    static func * (lhs: String, rhs: Int) -> String {
        String(repeating: lhs, count: rhs)
    }
}