import Foundation

/// Represents a token balance
public struct Balance {
    public let coinType: String
    public let totalBalance: String
    public let lockedBalance: String
    
    /// Extract coin name from type
    public var coinName: String {
        if coinType.contains("::sui::SUI") {
            return "SUI"
        }
        let components = coinType.split(separator: ":")
        return String(components.last ?? "")
    }
    
    /// Format balance for display
    public var formattedAmount: String {
        if coinType.contains("::sui::SUI") {
            // SUI has 9 decimal places
            if let amount = Double(totalBalance) {
                let sui = amount / 1_000_000_000
                return String(format: "%.4f SUI", sui)
            }
        }
        return "\(totalBalance) units"
    }
}

/// Represents an object owned by a wallet
public struct OwnedObject {
    public let objectId: String
    public let version: String
    public let digest: String
    public let objectType: String?
}

/// Complete wallet data
public struct WalletData {
    public let address: String
    public let balances: [Balance]
    public let ownedObjects: [OwnedObject]
    
    /// Total number of owned objects
    public var totalObjects: Int {
        ownedObjects.count
    }
    
    /// Get SUI balance if available
    public var suiBalance: Balance? {
        balances.first { $0.coinType.contains("::sui::SUI") }
    }
}

/// Error types for Sui gRPC operations
public enum SuiGRPCError: Error, LocalizedError {
    case invalidAddress(String)
    case connectionFailed(String)
    case requestFailed(String)
    case invalidResponse
    case notConnected
    
    public var errorDescription: String? {
        switch self {
        case .invalidAddress(let message):
            return "Invalid address: \(message)"
        case .connectionFailed(let message):
            return "Connection failed: \(message)"
        case .requestFailed(let message):
            return "Request failed: \(message)"
        case .invalidResponse:
            return "Invalid response from server"
        case .notConnected:
            return "Not connected to gRPC server"
        }
    }
}