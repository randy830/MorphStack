# MorphStack 

**Dynamic NFTs that evolve with Bitcoin's heartbeat**

MorphStack is a revolutionary NFT collection on the Stacks blockchain where your digital collectibles morph and evolve based on Bitcoin block data. Each NFT goes through four distinct evolution stages, with attributes that dynamically change based on Bitcoin's block hashes.

##  Features

- **Dynamic Evolution**: NFTs evolve through 4 stages (Egg → Larva → Pupa → Butterfly)
- **Bitcoin-Driven Attributes**: Colors, patterns, and rarity determined by Bitcoin block hashes
- **Evolution Cooldown**: ~24 hour cooldown between evolutions (144 Bitcoin blocks)
- **Unique Genesis**: Each NFT anchored to its birth block hash
- **Provably Random**: Attributes generated deterministically from on-chain data

##  Evolution Stages

1. **Egg (Stage 0)** - Your MorphStack begins its journey
2. **Larva (Stage 1)** - First transformation unlocked
3. **Pupa (Stage 2)** - Approaching final form
4. **Butterfly (Stage 3)** - Fully evolved, final form achieved

##  Technical Details

### Attributes

Each MorphStack has three dynamic attributes:

- **Color**: Red, Blue, Green, or Gold
- **Pattern**: Solid, Striped, Spotted, or Gradient  
- **Rarity**: Common, Uncommon, Rare, or Legendary

These attributes recalculate with each evolution based on the Bitcoin block hash at the time of evolution.

### Smart Contract Functions

#### Minting
```clarity
(mint (name (string-ascii 50)))
```
Mint a new MorphStack NFT at Stage 0 (Egg).

#### Evolution
```clarity
(evolve (token-id uint))
```
Evolve your MorphStack to the next stage. Requires:
- You are the token owner
- Current stage < 3 (max stage)
- At least 144 blocks have passed since last evolution

#### Transfer
```clarity
(transfer (token-id uint) (sender principal) (recipient principal))
```
Transfer your MorphStack NFT to another address.

### Read-Only Functions

- `get-token-metadata` - Get full metadata for a token
- `get-token-attributes` - Get current attributes (color, pattern, rarity)
- `get-evolution-stage` - Get current evolution stage
- `can-evolve` - Check if token is ready to evolve
- `get-owner` - Get token owner address

##  Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)

### Installation

1. Clone the repository
```bash
git clone https://github.com/randy830/MorphStack.git
cd morphstack
```

2. Install dependencies
```bash
clarinet install
```

3. Run tests
```bash
clarinet test
```

4. Check the contract
```bash
clarinet check
```

### Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to testnet
```bash
clarinet deploy --testnet
```

3. Deploy to mainnet
```bash
clarinet deploy --mainnet
```

##  Usage Example

```clarity
;; Mint a new MorphStack
(contract-call? .morphstack mint "My First Morph")

;; Wait 144 blocks (~24 hours)

;; Evolve your MorphStack
(contract-call? .morphstack evolve u1)

;; Check if you can evolve again
(contract-call? .morphstack can-evolve u1)

;; Get current attributes
(contract-call? .morphstack get-token-attributes u1)
```

##  Roadmap

- [ ] Frontend dApp for minting and evolution
- [ ] IPFS metadata generation
- [ ] Evolution animation viewer
- [ ] Marketplace integration
- [ ] Breeding mechanics (Stage 3 + Stage 3 = new Egg?)
- [ ] Staking for evolution boosts
- [ ] Community governance