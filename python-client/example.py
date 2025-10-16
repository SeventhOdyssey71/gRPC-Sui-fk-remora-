#!/usr/bin/env python3
"""Example usage of Sui gRPC Python client"""

import asyncio
from sui_grpc import SuiWalletReader, AsyncSuiWalletReader


def sync_example():
    """Synchronous example"""
    print("Sui gRPC Python Client - Sync Example")
    print("=" * 50)
    
    # Example wallet address
    address = "0x2c8921972f3ebcfff4e11c140d31fb349f5e92f9809ce3d11a29e34fd7cab9e3"
    
    # Create wallet reader
    with SuiWalletReader("mainnet") as reader:
        print(f"Reading wallet: {address}\n")
        
        # Read complete wallet data
        wallet_data = reader.read_wallet(address)
        
        # Display balances
        print("BALANCES:")
        if not wallet_data.balances:
            print("  No balances found")
        else:
            for balance in wallet_data.balances:
                print(f"  {balance.coin_name}: {balance.format_amount()}")
        
        # Display SUI balance specifically
        if wallet_data.sui_balance:
            print(f"\nSUI Balance: {wallet_data.sui_balance.format_amount()}")
        
        # Display owned objects
        print(f"\nOWNED OBJECTS:")
        print(f"  Total objects: {wallet_data.total_objects}")
        
        # Show first 5 objects
        for i, obj in enumerate(wallet_data.owned_objects[:5], 1):
            print(f"  {i}. {obj.object_id}")
            if obj.object_type:
                print(f"     Type: {obj.object_type}")
            print(f"     Version: {obj.version}")
        
        if wallet_data.total_objects > 5:
            print(f"  ... and {wallet_data.total_objects - 5} more")


async def async_example():
    """Asynchronous example"""
    print("\nSui gRPC Python Client - Async Example")
    print("=" * 50)
    
    address = "0x2c8921972f3ebcfff4e11c140d31fb349f5e92f9809ce3d11a29e34fd7cab9e3"
    
    # Create async wallet reader
    async with AsyncSuiWalletReader("mainnet") as reader:
        print(f"Reading wallet (async): {address}\n")
        
        # Read wallet data asynchronously
        wallet_data = await reader.read_wallet(address)
        
        print(f"Found {len(wallet_data.balances)} balances")
        print(f"Found {wallet_data.total_objects} owned objects")


def custom_network_example():
    """Example with custom network configuration"""
    from sui_grpc import NetworkConfig
    
    print("\nCustom Network Configuration Example")
    print("=" * 50)
    
    # Custom configuration for local node
    custom_config = NetworkConfig(
        endpoint="localhost",
        port=9000,
        use_tls=False,
        timeout=60
    )
    
    with SuiWalletReader(custom_config) as reader:
        print(f"Connected to: {custom_config.address}")
        # Use the reader...


if __name__ == "__main__":
    # Run synchronous example
    sync_example()
    
    # Run async example
    # asyncio.run(async_example())
    
    # Run custom network example
    # custom_network_example()