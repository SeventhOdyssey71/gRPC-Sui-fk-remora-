import { SuiWalletReader } from './src/wallet';
import { SuiGrpcConfig } from './src/config';

/**
 * Test connection to local full node gRPC
 */
async function testLocalGrpc(): Promise<void> {
  // Configure for local node
  const localConfig: SuiGrpcConfig = {
    endpoint: 'localhost',
    port: 9000, // Default gRPC port
    useTls: false,
    maxReceiveMessageLength: 100 * 1024 * 1024,
    maxSendMessageLength: 100 * 1024 * 1024,
    keepaliveTimeMs: 30000,
    keepaliveTimeoutMs: 5000
  };

  const reader = new SuiWalletReader(localConfig);

  try {
    console.log('Testing connection to local Sui full node...');
    
    // Test with any address
    const testAddress = '0x2c8921972f3ebcfff4e11c140d31fb349f5e92f9809ce3d11a29e34fd7cab9e3';
    const walletData = await reader.readWallet(testAddress);
    
    console.log('✅ Local gRPC connection successful!');
    console.log(`Balances found: ${walletData.balances.length}`);
    console.log(`Objects found: ${walletData.ownedObjects.length}`);
    
  } catch (error) {
    console.error('❌ Local gRPC connection failed:', (error as Error).message);
  } finally {
    reader.close();
  }
}

if (require.main === module) {
  testLocalGrpc().catch(console.error);
}