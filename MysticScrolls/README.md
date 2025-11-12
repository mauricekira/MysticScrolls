# 📜 Mystic Scrolls

**An enchanted scroll library NFT system on the Stacks blockchain**

## Overview

Mystic Scrolls is a magical NFT smart contract that enables users to inscribe, collect, and trade ancient enchanted scrolls. Each scroll is a unique, non-fungible token representing powerful incantations and mystical knowledge from arcane circles across the realm.

## Key Features

### ✨ Scroll Inscription
- **Archmage Inscription**: Archmage can inscribe scrolls for any recipient
- **Public Inscription**: Mystical adepts can inscribe their own scrolls
- **Ritual Mode**: Batch inscribe up to 10 scrolls in a single ritual ceremony

### 🔮 Scroll Properties
Each enchanted scroll contains:
- **Rune**: Unique mystical identifier
- **Incantation**: The spell or knowledge contained within
- **Circle**: The magical circle or school of magic
- **Enchantments**: Additional magical properties and effects

### 🛡️ Protection Features
- **Scroll Ward**: Protect scrolls from unauthorized casting (transfer)
- **Keeper System**: Delegate scroll custody to trusted casters
- **Casting Permissions**: Grant blanket permissions to specific users

### 💎 Mystical Marketplace
- List scrolls for barter with custom pricing
- 5% tithe to the offering altar (configurable up to 20%)
- Automatic payment distribution
- Delist scrolls at any time

### 🎭 Advanced Functions
- **Cast Scrolls**: Transfer ownership between bearers
- **Safe Cast**: Include mystical notation for transaction tracking
- **Disenchant Scrolls**: Permanently destroy unwanted scrolls
- **Ward Management**: Enable/disable scroll protection

## Smart Contract Functions

### For Scroll Bearers

```clarity
;; Inscribe your own scroll (requires mystical adept status or zero mana cost)
(public-inscribe-scroll rune incantation circle enchantments)

;; Cast a scroll to another bearer
(cast-scroll scroll-id sender recipient)

;; List scroll on the marketplace
(list-scroll-for-barter scroll-id price)

;; Acquire a scroll from the marketplace
(acquire-scroll scroll-id)

;; Activate ward protection
(activate-ward scroll-id)

;; Disenchant a scroll
(disenchant-scroll scroll-id)
```

### For Archmage

```clarity
;; Inscribe scroll for any recipient
(inscribe-scroll recipient rune incantation circle enchantments)

;; Inscribe multiple scrolls (ritual)
(inscribe-ritual recipient count base-rune incantation circle)

;; Manage mystical adepts
(add-mystical-adept user)
(batch-add-mystical-adepts users)

;; Set mana cost for inscriptions
(set-mana-cost new-cost)

;; Configure tithe amount
(set-tithe-amount new-amount)

;; Sanctum controls
(close-sanctum)
(open-sanctum)
```

### Read-Only Functions

```clarity
;; Get scroll information
(get-scroll-archives scroll-id)
(get-scroll-bearer scroll-id)
(get-scroll-appraisal scroll-id)

;; Check balances and status
(scroll-balance-of bearer)
(total-scrolls-inscribed)
(is-scroll-ward-active scroll-id)

;; Get system configuration
(get-library-capacity)
(get-mana-cost)
(get-tithe-info)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-archmage-only | Action restricted to archmage |
| u101 | err-not-scroll-bearer | User doesn't bear the scroll |
| u102 | err-scroll-not-inscribed | Scroll doesn't exist |
| u103 | err-grimoire-sealed | Grimoire metadata is permanently locked |
| u104 | err-library-full | Maximum scrolls inscribed |
| u105 | err-ritual-overflow | Too many scrolls in ritual |
| u106 | err-sanctum-dormant | Sanctum is closed |
| u107 | err-invalid-tithe-amount | Tithe amount exceeds maximum |
| u108 | err-scroll-inscribed | Scroll already exists |
| u109 | err-insufficient-mana | Not enough STX for inscription |
| u110 | err-casting-forbidden | Scroll ward is active |

## Configuration

### Default Settings
- **Library Capacity**: 10,000 scrolls
- **Tithe Amount**: 5% (500 basis points)
- **Mana Cost**: 0 microSTX (free inscriptions)
- **Sanctum**: Active
- **Grimoire**: Unsealed (metadata can be updated)

### Tithe System
The contract implements a marketplace tithe system:
- Default: 5% of barter price
- Configurable: 0% to 20%
- Distributed to offering altar
- Remaining amount sent to scroll bearer

## Security Considerations

1. **Ward Protection**: Scrolls with active wards cannot be cast or disenchanted
2. **Sanctum Control**: Archmage can close all operations
3. **Grimoire Sealing**: Metadata can be permanently locked
4. **Keeper System**: Delegate custody without transferring ownership
5. **Emergency Withdrawal**: Archmage can extract contract balance

## Lore & Theme

Mystic Scrolls draws inspiration from ancient magical traditions:
- **Runes**: Mystical symbols of power
- **Incantations**: Spoken spells and enchantments
- **Circles**: Schools of magic (Evocation, Divination, etc.)
- **Wards**: Protective barriers
- **Sanctum**: Sacred magical space
- **Grimoire**: Book of spells and knowledge

## Use Cases

- **Digital Spell Books**: Collect magical-themed NFTs
- **Gaming Assets**: Use scrolls as in-game spells or items
- **Knowledge Tokens**: Represent educational content or courses
- **Access Control**: Grant permissions based on scroll ownership
- **Fantasy Art**: Magical artwork with embedded metadata

## Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Development

Built with Clarity smart contract language for the Stacks blockchain.

### Requirements
- Stacks blockchain node
- Clarity CLI
- Clarinet for testing

### Testing
```bash
clarinet test
clarinet check
```

## Mystical Ceremonies

### Inscription Ritual
1. Channel mana (if required)
2. Inscribe rune and incantation
3. Bind to magical circle
4. Seal with enchantments

### Casting Ceremony
1. Verify bearer ownership
2. Check ward status
3. Transfer scroll essence
4. Update bearer records

### Barter Ceremony
1. Appraise scroll value
2. Calculate tithe
3. Transfer payments
4. Complete casting
