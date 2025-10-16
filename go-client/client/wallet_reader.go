package client

import (
	"context"
	"crypto/tls"
	"fmt"
	"time"

	pb "github.com/yourusername/sui-grpc-go/pb/sui/rpc/v2beta2"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials"
	"google.golang.org/grpc/credentials/insecure"
)

// WalletData represents wallet information
type WalletData struct {
	Address       string
	Balances      []Balance
	OwnedObjects  []OwnedObject
}

// Balance represents a coin balance
type Balance struct {
	CoinType      string
	TotalBalance  string
	LockedBalance string
}

// OwnedObject represents an object owned by a wallet
type OwnedObject struct {
	ObjectID string
	Version  string
	Digest   string
	Type     string
}

// SuiWalletReader reads wallet data from Sui gRPC
type SuiWalletReader struct {
	conn   *grpc.ClientConn
	client pb.LiveDataServiceClient
	config *Config
}

// Config for Sui gRPC connection
type Config struct {
	Endpoint string
	Port     int
	UseTLS   bool
}

// NetworkConfigs provides preset configurations
var NetworkConfigs = map[string]*Config{
	"mainnet": {
		Endpoint: "fullnode.mainnet.sui.io",
		Port:     443,
		UseTLS:   true,
	},
	"testnet": {
		Endpoint: "fullnode.testnet.sui.io",
		Port:     443,
		UseTLS:   true,
	},
	"devnet": {
		Endpoint: "fullnode.devnet.sui.io",
		Port:     443,
		UseTLS:   true,
	},
	"localnet": {
		Endpoint: "localhost",
		Port:     9000,
		UseTLS:   false,
	},
}

// NewSuiWalletReader creates a new wallet reader
func NewSuiWalletReader(network string) (*SuiWalletReader, error) {
	config, ok := NetworkConfigs[network]
	if !ok {
		return nil, fmt.Errorf("unknown network: %s", network)
	}
	return NewSuiWalletReaderWithConfig(config)
}

// NewSuiWalletReaderWithConfig creates a wallet reader with custom config
func NewSuiWalletReaderWithConfig(config *Config) (*SuiWalletReader, error) {
	var opts []grpc.DialOption

	if config.UseTLS {
		tlsConfig := &tls.Config{}
		creds := credentials.NewTLS(tlsConfig)
		opts = append(opts, grpc.WithTransportCredentials(creds))
	} else {
		opts = append(opts, grpc.WithTransportCredentials(insecure.NewCredentials()))
	}

	// Add keepalive parameters
	opts = append(opts,
		grpc.WithKeepaliveParams(grpc.KeepaliveParams{
			Time:    30 * time.Second,
			Timeout: 5 * time.Second,
		}),
	)

	endpoint := fmt.Sprintf("%s:%d", config.Endpoint, config.Port)
	conn, err := grpc.Dial(endpoint, opts...)
	if err != nil {
		return nil, fmt.Errorf("failed to connect to %s: %w", endpoint, err)
	}

	return &SuiWalletReader{
		conn:   conn,
		client: pb.NewLiveDataServiceClient(conn),
		config: config,
	}, nil
}

// ReadWallet reads complete wallet data
func (r *SuiWalletReader) ReadWallet(ctx context.Context, address string) (*WalletData, error) {
	balances, err := r.GetBalances(ctx, address)
	if err != nil {
		return nil, fmt.Errorf("failed to get balances: %w", err)
	}

	objects, err := r.GetOwnedObjects(ctx, address)
	if err != nil {
		return nil, fmt.Errorf("failed to get owned objects: %w", err)
	}

	return &WalletData{
		Address:      address,
		Balances:     balances,
		OwnedObjects: objects,
	}, nil
}

// GetBalances retrieves all balances for an address
func (r *SuiWalletReader) GetBalances(ctx context.Context, address string) ([]Balance, error) {
	req := &pb.ListBalancesRequest{
		Owner: &address,
	}

	resp, err := r.client.ListBalances(ctx, req)
	if err != nil {
		return nil, err
	}

	var balances []Balance
	for _, b := range resp.Balances {
		balance := Balance{
			CoinType:     *b.CoinType,
			TotalBalance: fmt.Sprintf("%d", *b.Balance),
			LockedBalance: "0",
		}
		balances = append(balances, balance)
	}

	return balances, nil
}

// GetBalance retrieves balance for a specific coin type
func (r *SuiWalletReader) GetBalance(ctx context.Context, address, coinType string) (*Balance, error) {
	req := &pb.GetBalanceRequest{
		Owner:    &address,
		CoinType: &coinType,
	}

	resp, err := r.client.GetBalance(ctx, req)
	if err != nil {
		return nil, err
	}

	if resp.Balance == nil {
		return &Balance{
			CoinType:      coinType,
			TotalBalance:  "0",
			LockedBalance: "0",
		}, nil
	}

	return &Balance{
		CoinType:      *resp.Balance.CoinType,
		TotalBalance:  fmt.Sprintf("%d", *resp.Balance.Balance),
		LockedBalance: "0",
	}, nil
}

// GetOwnedObjects retrieves all objects owned by an address
func (r *SuiWalletReader) GetOwnedObjects(ctx context.Context, address string) ([]OwnedObject, error) {
	req := &pb.ListOwnedObjectsRequest{
		Owner: &address,
	}

	resp, err := r.client.ListOwnedObjects(ctx, req)
	if err != nil {
		return nil, err
	}

	var objects []OwnedObject
	for _, obj := range resp.Objects {
		object := OwnedObject{
			ObjectID: *obj.ObjectId,
			Version:  fmt.Sprintf("%d", *obj.Version),
			Digest:   *obj.Digest,
		}
		if obj.ObjectType != nil {
			object.Type = *obj.ObjectType
		}
		objects = append(objects, object)
	}

	return objects, nil
}

// Close closes the gRPC connection
func (r *SuiWalletReader) Close() error {
	return r.conn.Close()
}