import Foundation

/// Network configuration for Sui gRPC connection
public struct NetworkConfig {
    public let endpoint: String
    public let port: Int
    public let useTLS: Bool
    public let timeout: TimeInterval
    
    public init(
        endpoint: String,
        port: Int,
        useTLS: Bool = true,
        timeout: TimeInterval = 30
    ) {
        self.endpoint = endpoint
        self.port = port
        self.useTLS = useTLS
        self.timeout = timeout
    }
    
    /// Full address string
    public var address: String {
        "\(endpoint):\(port)"
    }
}

/// Predefined network configurations
public enum Network {
    case mainnet
    case testnet
    case devnet
    case localnet
    case custom(NetworkConfig)
    
    public var config: NetworkConfig {
        switch self {
        case .mainnet:
            return NetworkConfig(
                endpoint: "fullnode.mainnet.sui.io",
                port: 443,
                useTLS: true
            )
        case .testnet:
            return NetworkConfig(
                endpoint: "fullnode.testnet.sui.io",
                port: 443,
                useTLS: true
            )
        case .devnet:
            return NetworkConfig(
                endpoint: "fullnode.devnet.sui.io",
                port: 443,
                useTLS: true
            )
        case .localnet:
            return NetworkConfig(
                endpoint: "localhost",
                port: 9000,
                useTLS: false
            )
        case .custom(let config):
            return config
        }
    }
}