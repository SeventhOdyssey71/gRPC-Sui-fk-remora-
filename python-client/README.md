# Sui gRPC Python Client

Python client for interacting with Sui blockchain via gRPC.

## Installation

### Prerequisites

```bash
# Install Python 3.8 or higher
python3 --version

# Install pip
pip install --upgrade pip
```

### Install Dependencies

```bash
pip install -r requirements.txt
```

### Generate gRPC Code

```bash
# Make script executable
chmod +x generate.sh

# Generate Python gRPC code
./generate.sh
```

## Usage

### Basic Example

```python
from sui_grpc import SuiWalletReader

# Create wallet reader for mainnet
with SuiWalletReader("mainnet") as reader:
    # Read wallet data
    wallet_data = reader.read_wallet("0x...")
    
    # Display balances
    for balance in wallet_data.balances:
        print(f"{balance.coin_name}: {balance.format_amount()}")
    
    # Get SUI balance specifically
    if wallet_data.sui_balance:
        print(f"SUI: {wallet_data.sui_balance.format_amount()}")
```

### Async Example

```python
import asyncio
from sui_grpc import AsyncSuiWalletReader

async def read_wallet_async():
    async with AsyncSuiWalletReader("mainnet") as reader:
        wallet_data = await reader.read_wallet("0x...")
        print(f"Found {len(wallet_data.balances)} balances")

asyncio.run(read_wallet_async())
```

### Custom Network Configuration

```python
from sui_grpc import SuiWalletReader, NetworkConfig

# Configure for local node
config = NetworkConfig(
    endpoint="localhost",
    port=9000,
    use_tls=False
)

with SuiWalletReader(config) as reader:
    wallet_data = reader.read_wallet("0x...")
```

## API Reference

### Classes

#### `SuiWalletReader`
Main class for reading wallet data synchronously.

**Methods:**
- `read_wallet(address: str) -> WalletData` - Read complete wallet data
- `get_balances(address: str) -> List[Balance]` - Get all token balances
- `get_balance(address: str, coin_type: str) -> Optional[Balance]` - Get specific token balance
- `get_owned_objects(address: str, limit: int = 100) -> List[OwnedObject]` - Get owned objects

#### `AsyncSuiWalletReader`
Asynchronous version of the wallet reader.

#### `WalletData`
Data class containing wallet information.

**Properties:**
- `address: str` - Wallet address
- `balances: List[Balance]` - List of token balances
- `owned_objects: List[OwnedObject]` - List of owned objects
- `total_objects: int` - Total number of owned objects
- `sui_balance: Optional[Balance]` - SUI balance if available

#### `Balance`
Data class representing a token balance.

**Properties:**
- `coin_type: str` - Full coin type identifier
- `total_balance: str` - Total balance amount
- `locked_balance: str` - Locked balance amount
- `coin_name: str` - Extracted coin name
- `format_amount() -> str` - Format balance for display

#### `OwnedObject`
Data class representing an owned object.

**Properties:**
- `object_id: str` - Object identifier
- `version: str` - Object version
- `digest: str` - Object digest
- `object_type: Optional[str]` - Object type if available

## Networks

Supported networks:
- `mainnet` - Sui Mainnet
- `testnet` - Sui Testnet
- `devnet` - Sui Devnet
- `localnet` - Local node (localhost:9000)

## Running Examples

```bash
# Run the example script
python example.py
```

## Development

### Install as Package

```bash
pip install -e .
```

### Run Tests

```bash
python -m pytest tests/
```

## Project Structure

```
python-client/
├── sui_grpc/              # Main package
│   ├── __init__.py
│   ├── config.py          # Network configurations
│   ├── wallet_reader.py   # Main client implementation
│   └── pb/                # Generated protobuf code
│       └── sui/
│           └── rpc/
│               └── v2beta2/
│                   ├── *_pb2.py
│                   └── *_pb2_grpc.py
├── example.py             # Usage examples
├── generate.sh            # Proto generation script
├── requirements.txt       # Dependencies
├── setup.py              # Package setup
└── README.md             # This file
```