"""Configuration for Sui gRPC connections"""

from dataclasses import dataclass
from typing import Optional


@dataclass
class NetworkConfig:
    """Network configuration for Sui gRPC"""
    endpoint: str
    port: int
    use_tls: bool = True
    timeout: int = 30
    
    @property
    def address(self) -> str:
        """Get the full address string"""
        return f"{self.endpoint}:{self.port}"


# Predefined network configurations
NETWORKS = {
    "mainnet": NetworkConfig(
        endpoint="fullnode.mainnet.sui.io",
        port=443,
        use_tls=True
    ),
    "testnet": NetworkConfig(
        endpoint="fullnode.testnet.sui.io",
        port=443,
        use_tls=True
    ),
    "devnet": NetworkConfig(
        endpoint="fullnode.devnet.sui.io",
        port=443,
        use_tls=True
    ),
    "localnet": NetworkConfig(
        endpoint="localhost",
        port=9000,
        use_tls=False
    ),
}