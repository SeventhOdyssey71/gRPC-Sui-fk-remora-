import Foundation
import GRPC
import NIO
import NIOHPACK

/// Read wallet data from Sui blockchain via gRPC
public class SuiWalletReader {
    private let network: Network
    private let config: NetworkConfig
    private var channel: GRPCChannel?
    private var client: LiveDataServiceAsyncClient?
    private let group: MultiThreadedEventLoopGroup
    
    /// Initialize wallet reader with network
    public init(network: Network = .mainnet) {
        self.network = network
        self.config = network.config
        self.group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
    }
    
    /// Connect to gRPC server
    public func connect() async throws {
        let builder: GRPCChannelPool.Configuration.Builder
        
        if config.useTLS {
            builder = GRPCChannelPool.Configuration.with(
                target: .hostAndPort(config.endpoint, config.port),
                transportSecurity: .tls(
                    GRPCTLSConfiguration.makeClientConfigurationBackedByNIOSSL()
                ),
                eventLoopGroup: group
            )
        } else {
            builder = GRPCChannelPool.Configuration.with(
                target: .hostAndPort(config.endpoint, config.port),
                transportSecurity: .plaintext,
                eventLoopGroup: group
            )
        }
        
        let channel = try GRPCChannelPool.with(
            configuration: builder.build()
        )
        
        self.channel = channel
        // self.client = LiveDataServiceAsyncClient(channel: channel)
    }
    
    /// Read complete wallet data
    public func readWallet(address: String) async throws -> WalletData {
        try validateAddress(address)
        
        async let balances = getBalances(address: address)
        async let ownedObjects = getOwnedObjects(address: address)
        
        return try await WalletData(
            address: address,
            balances: balances,
            ownedObjects: ownedObjects
        )
    }
    
    /// Get all token balances for an address
    public func getBalances(address: String) async throws -> [Balance] {
        guard let client = client else {
            throw SuiGRPCError.notConnected
        }
        
        // Implementation after proto generation
        // let request = ListBalancesRequest.with {
        //     $0.owner = address
        // }
        // 
        // let response = try await client.listBalances(request)
        // 
        // return response.balances.map { balance in
        //     Balance(
        //         coinType: balance.coinType,
        //         totalBalance: String(balance.balance),
        //         lockedBalance: "0"
        //     )
        // }
        
        return []
    }
    
    /// Get balance for a specific coin type
    public func getBalance(address: String, coinType: String) async throws -> Balance? {
        guard let client = client else {
            throw SuiGRPCError.notConnected
        }
        
        // Implementation after proto generation
        // let request = GetBalanceRequest.with {
        //     $0.owner = address
        //     $0.coinType = coinType
        // }
        // 
        // let response = try await client.getBalance(request)
        // 
        // guard response.hasBalance else {
        //     return nil
        // }
        // 
        // return Balance(
        //     coinType: response.balance.coinType,
        //     totalBalance: String(response.balance.balance),
        //     lockedBalance: "0"
        // )
        
        return nil
    }
    
    /// Get objects owned by an address
    public func getOwnedObjects(address: String, limit: Int = 100) async throws -> [OwnedObject] {
        guard let client = client else {
            throw SuiGRPCError.notConnected
        }
        
        // Implementation after proto generation
        // let request = ListOwnedObjectsRequest.with {
        //     $0.owner = address
        //     $0.pageSize = UInt32(limit)
        // }
        // 
        // let response = try await client.listOwnedObjects(request)
        // 
        // return response.objects.map { object in
        //     OwnedObject(
        //         objectId: object.objectID,
        //         version: String(object.version),
        //         digest: object.digest,
        //         objectType: object.hasObjectType ? object.objectType : nil
        //     )
        // }
        
        return []
    }
    
    /// Validate Sui address format
    private func validateAddress(_ address: String) throws {
        guard !address.isEmpty else {
            throw SuiGRPCError.invalidAddress("Address cannot be empty")
        }
        
        guard address.hasPrefix("0x") && address.count == 66 else {
            throw SuiGRPCError.invalidAddress("Invalid Sui address format")
        }
    }
    
    /// Close the gRPC connection
    public func close() async throws {
        try await channel?.close()
        try group.syncShutdownGracefully()
    }
    
    deinit {
        try? group.syncShutdownGracefully()
    }
}

/// Async/await extension for convenience
public extension SuiWalletReader {
    /// Create a connected wallet reader
    static func connected(to network: Network = .mainnet) async throws -> SuiWalletReader {
        let reader = SuiWalletReader(network: network)
        try await reader.connect()
        return reader
    }
}