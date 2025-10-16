"""Sui Wallet Reader using gRPC"""

import grpc
from typing import List, Optional, Union
from dataclasses import dataclass
import asyncio

from .config import NetworkConfig, NETWORKS

# These imports will work after generation
# from .pb.sui.rpc.v2beta2 import live_data_service_pb2
# from .pb.sui.rpc.v2beta2 import live_data_service_pb2_grpc


@dataclass
class Balance:
    """Represents a token balance"""
    coin_type: str
    total_balance: str
    locked_balance: str = "0"
    
    def format_amount(self) -> str:
        """Format balance for display"""
        if "::sui::SUI" in self.coin_type:
            # SUI has 9 decimal places
            amount = int(self.total_balance) / 1e9
            return f"{amount:.4f} SUI"
        return f"{self.total_balance} units"
    
    @property
    def coin_name(self) -> str:
        """Extract coin name from type"""
        if "::sui::SUI" in self.coin_type:
            return "SUI"
        parts = self.coin_type.split("::")
        return parts[-1] if parts else self.coin_type


@dataclass
class OwnedObject:
    """Represents an object owned by a wallet"""
    object_id: str
    version: str
    digest: str
    object_type: Optional[str] = None


@dataclass
class WalletData:
    """Complete wallet data"""
    address: str
    balances: List[Balance]
    owned_objects: List[OwnedObject]
    
    @property
    def total_objects(self) -> int:
        """Get total number of owned objects"""
        return len(self.owned_objects)
    
    @property
    def sui_balance(self) -> Optional[Balance]:
        """Get SUI balance if available"""
        for balance in self.balances:
            if "::sui::SUI" in balance.coin_type:
                return balance
        return None


class SuiWalletReader:
    """Read wallet data from Sui blockchain via gRPC"""
    
    def __init__(self, network: Union[str, NetworkConfig] = "mainnet"):
        """
        Initialize wallet reader
        
        Args:
            network: Network name ('mainnet', 'testnet', 'devnet', 'localnet') or NetworkConfig
        """
        if isinstance(network, str):
            if network not in NETWORKS:
                raise ValueError(f"Unknown network: {network}")
            self.config = NETWORKS[network]
        else:
            self.config = network
        
        self.channel = None
        self.stub = None
        self._connect()
    
    def _connect(self):
        """Establish gRPC connection"""
        if self.config.use_tls:
            credentials = grpc.ssl_channel_credentials()
            self.channel = grpc.secure_channel(
                self.config.address,
                credentials,
                options=[
                    ('grpc.max_receive_message_length', 100 * 1024 * 1024),
                    ('grpc.max_send_message_length', 100 * 1024 * 1024),
                ]
            )
        else:
            self.channel = grpc.insecure_channel(
                self.config.address,
                options=[
                    ('grpc.max_receive_message_length', 100 * 1024 * 1024),
                    ('grpc.max_send_message_length', 100 * 1024 * 1024),
                ]
            )
        
        # Import will be available after generation
        # self.stub = live_data_service_pb2_grpc.LiveDataServiceStub(self.channel)
    
    def read_wallet(self, address: str) -> WalletData:
        """
        Read complete wallet data
        
        Args:
            address: Sui wallet address
            
        Returns:
            WalletData object containing balances and owned objects
        """
        self._validate_address(address)
        
        balances = self.get_balances(address)
        owned_objects = self.get_owned_objects(address)
        
        return WalletData(
            address=address,
            balances=balances,
            owned_objects=owned_objects
        )
    
    def get_balances(self, address: str) -> List[Balance]:
        """
        Get all token balances for an address
        
        Args:
            address: Sui wallet address
            
        Returns:
            List of Balance objects
        """
        # Implementation after proto generation
        # request = live_data_service_pb2.ListBalancesRequest(owner=address)
        # response = self.stub.ListBalances(request, timeout=self.config.timeout)
        
        # balances = []
        # for balance in response.balances:
        #     balances.append(Balance(
        #         coin_type=balance.coin_type,
        #         total_balance=str(balance.balance),
        #         locked_balance="0"
        #     ))
        # return balances
        
        # Placeholder return
        return []
    
    def get_balance(self, address: str, coin_type: str) -> Optional[Balance]:
        """
        Get balance for a specific coin type
        
        Args:
            address: Sui wallet address
            coin_type: Coin type identifier
            
        Returns:
            Balance object or None if not found
        """
        # Implementation after proto generation
        # request = live_data_service_pb2.GetBalanceRequest(
        #     owner=address,
        #     coin_type=coin_type
        # )
        # response = self.stub.GetBalance(request, timeout=self.config.timeout)
        
        # if response.HasField('balance'):
        #     return Balance(
        #         coin_type=response.balance.coin_type,
        #         total_balance=str(response.balance.balance),
        #         locked_balance="0"
        #     )
        # return None
        
        # Placeholder return
        return None
    
    def get_owned_objects(self, address: str, limit: int = 100) -> List[OwnedObject]:
        """
        Get objects owned by an address
        
        Args:
            address: Sui wallet address
            limit: Maximum number of objects to retrieve
            
        Returns:
            List of OwnedObject instances
        """
        # Implementation after proto generation
        # request = live_data_service_pb2.ListOwnedObjectsRequest(
        #     owner=address,
        #     page_size=limit
        # )
        # response = self.stub.ListOwnedObjects(request, timeout=self.config.timeout)
        
        # objects = []
        # for obj in response.objects:
        #     objects.append(OwnedObject(
        #         object_id=obj.object_id,
        #         version=str(obj.version),
        #         digest=obj.digest,
        #         object_type=obj.object_type if obj.HasField('object_type') else None
        #     ))
        # return objects
        
        # Placeholder return
        return []
    
    def _validate_address(self, address: str):
        """Validate Sui address format"""
        if not address or not isinstance(address, str):
            raise ValueError("Address must be a non-empty string")
        if not address.startswith("0x") or len(address) != 66:
            raise ValueError("Invalid Sui address format")
    
    def close(self):
        """Close the gRPC connection"""
        if self.channel:
            self.channel.close()
    
    def __enter__(self):
        """Context manager support"""
        return self
    
    def __exit__(self, exc_type, exc_val, exc_tb):
        """Context manager cleanup"""
        self.close()


class AsyncSuiWalletReader:
    """Asynchronous wallet reader for Sui blockchain"""
    
    def __init__(self, network: Union[str, NetworkConfig] = "mainnet"):
        """Initialize async wallet reader"""
        if isinstance(network, str):
            if network not in NETWORKS:
                raise ValueError(f"Unknown network: {network}")
            self.config = NETWORKS[network]
        else:
            self.config = network
        
        self.channel = None
        self.stub = None
    
    async def connect(self):
        """Establish async gRPC connection"""
        # Implementation with aio-grpc after proto generation
        pass
    
    async def read_wallet(self, address: str) -> WalletData:
        """Async read wallet data"""
        # Implementation after proto generation
        pass
    
    async def close(self):
        """Close async connection"""
        if self.channel:
            await self.channel.close()
    
    async def __aenter__(self):
        """Async context manager support"""
        await self.connect()
        return self
    
    async def __aexit__(self, exc_type, exc_val, exc_tb):
        """Async context manager cleanup"""
        await self.close()