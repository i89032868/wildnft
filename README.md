
## Overview

The Wildlife NFT Registry is a blockchain-based system designed to create verifiable proof-of-existence records for endangered species. This smart contract allows conservation organizations, researchers, and wildlife authorities to mint NFTs that represent documented sightings, conservation efforts, or breeding records of endangered animals.

## Features

### Core Functionality
- **Species Registration**: Register new endangered species with detailed metadata
- **NFT Minting**: Create proof-of-existence NFTs for wildlife sightings/documentation  
- **Ownership Transfer**: Transfer NFT ownership between authorized parties
- **Species Information**: Store and retrieve comprehensive species data
- **Conservation Status Tracking**: Track and update conservation status levels
- **Metadata Management**: Store location, date, photographer, and other relevant data

### Security Features
- **Access Control**: Only authorized minters can create NFTs
- **Owner Verification**: Secure ownership validation and transfer mechanisms
- **Data Integrity**: Immutable records of wildlife documentation
- **Conservation Authority**: Special privileges for conservation organizations

## Smart Contract Architecture

### Data Structures
- **Species Registry**: Maps species IDs to detailed information (name, conservation status, description)
- **NFT Registry**: Maps token IDs to comprehensive metadata (species, location, timestamp, photographer)
- **Ownership Mapping**: Tracks current owner of each NFT
- **Authorized Minters**: Registry of approved minters for quality control

### Key Functions
- `register-species`: Add new species to the registry
- `mint-wildlife-nft`: Create new proof-of-existence NFT
- `transfer-nft`: Transfer NFT ownership
- `update-conservation-status`: Modify species conservation level
- `get-species-info`: Retrieve species details
- `get-nft-info`: Get NFT metadata and ownership information

## Conservation Status Levels

The system supports standard IUCN conservation status categories:
- **Extinct (EX)**: No known individuals remaining
- **Extinct in Wild (EW)**: Only survives in captivity
- **Critically Endangered (CR)**: Extremely high risk of extinction
- **Endangered (EN)**: High risk of extinction
- **Vulnerable (VU)**: High risk of endangerment
- **Near Threatened (NT)**: Likely to become threatened
- **Least Concern (LC)**: Lowest risk category

## Usage

### For Conservation Organizations
1. Register as an authorized minter
2. Register endangered species in your region
3. Mint NFTs for documented wildlife encounters
4. Transfer ownership to researchers or partner organizations
5. Update conservation status as populations change

### For Researchers
1. Receive NFTs from conservation organizations
2. Verify authenticity of wildlife documentation
3. Use NFTs as proof for research publications
4. Transfer to museums or educational institutions

### For the Public
1. View registered species and their conservation status
2. Verify authenticity of wildlife documentation claims
3. Track conservation efforts through NFT records

## Technical Requirements

- **Platform**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Framework**: Clarinet development environment
- **Node Version**: 16+ recommended for testing

## Installation & Testing

```bash
# Clone the repository
git clone <repository-url>
cd wildnft

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

## Contract Deployment

The contract can be deployed to:
- **Devnet**: For local development and testing
- **Testnet**: For integration testing
- **Mainnet**: For production use

## Contributing

This project supports global wildlife conservation efforts. Contributions are welcome from:
- Conservation organizations
- Wildlife researchers  
- Blockchain developers
- Environmental advocates

## License

This project is open-source and designed to support wildlife conservation efforts worldwide.

## Contact

For questions about implementation or partnership opportunities with conservation organizations, please reach out to the development team.

---

*This smart contract is designed to support endangered species conservation through blockchain technology and verifiable proof-of-existence records.*