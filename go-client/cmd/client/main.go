package main

import (
	"context"
	"flag"
	"fmt"
	"log"
	"math/big"
	"strings"

	"github.com/yourusername/sui-grpc-go/client"
)

func main() {
	// Parse command line flags
	var (
		network = flag.String("network", "mainnet", "Network to connect to (mainnet, testnet, devnet, localnet)")
		address = flag.String("address", "0x2c8921972f3ebcfff4e11c140d31fb349f5e92f9809ce3d11a29e34fd7cab9e3", "Wallet address to read")
	)
	flag.Parse()

	// Create wallet reader
	reader, err := client.NewSuiWalletReader(*network)
	if err != nil {
		log.Fatal("Failed to create wallet reader:", err)
	}
	defer reader.Close()

	// Create context
	ctx := context.Background()

	// Read wallet data
	fmt.Printf("Reading wallet: %s on %s\n\n", *address, *network)
	
	walletData, err := reader.ReadWallet(ctx, *address)
	if err != nil {
		log.Fatal("Failed to read wallet:", err)
	}

	// Display balances
	fmt.Println("BALANCES:")
	if len(walletData.Balances) == 0 {
		fmt.Println("  No balances found")
	} else {
		for _, balance := range walletData.Balances {
			coinName := formatCoinType(balance.CoinType)
			amount := formatBalance(balance.TotalBalance, balance.CoinType)
			fmt.Printf("  %s: %s\n", coinName, amount)
		}
	}

	// Display owned objects
	fmt.Println("\nOWNED OBJECTS:")
	if len(walletData.OwnedObjects) == 0 {
		fmt.Println("  No objects found")
	} else {
		fmt.Printf("  Total objects: %d\n", len(walletData.OwnedObjects))
		
		// Show first 5 objects
		limit := 5
		if len(walletData.OwnedObjects) < limit {
			limit = len(walletData.OwnedObjects)
		}
		
		for i := 0; i < limit; i++ {
			obj := walletData.OwnedObjects[i]
			fmt.Printf("  %d. %s\n", i+1, obj.ObjectID)
			if obj.Type != "" {
				fmt.Printf("     Type: %s\n", obj.Type)
			}
			fmt.Printf("     Version: %s\n", obj.Version)
		}
		
		if len(walletData.OwnedObjects) > 5 {
			fmt.Printf("  ... and %d more\n", len(walletData.OwnedObjects)-5)
		}
	}
}

// formatCoinType extracts a readable name from coin type
func formatCoinType(coinType string) string {
	if strings.Contains(coinType, "::sui::SUI") {
		return "SUI"
	}
	parts := strings.Split(coinType, "::")
	if len(parts) > 0 {
		return parts[len(parts)-1]
	}
	return coinType
}

// formatBalance formats balance with appropriate decimals
func formatBalance(balance string, coinType string) string {
	if strings.Contains(coinType, "::sui::SUI") {
		// SUI has 9 decimal places
		b := new(big.Int)
		b.SetString(balance, 10)
		
		divisor := new(big.Int).SetInt64(1000000000) // 10^9
		quotient := new(big.Int).Div(b, divisor)
		remainder := new(big.Int).Mod(b, divisor)
		
		return fmt.Sprintf("%d.%09d SUI", quotient.Int64(), remainder.Int64())
	}
	return fmt.Sprintf("%s units", balance)
}