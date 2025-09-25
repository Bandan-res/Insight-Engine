# Insight Engine Smart Contract

A comprehensive real-time analytics and predictive modeling platform built on the Stacks blockchain using Clarity.

## Overview

The Insight Engine is a decentralized analytics platform that enables authorized data providers to submit real-time data, create predictive models, and generate actionable insights. The contract implements a reputation-based system to ensure data quality and provides comprehensive analytics capabilities on the blockchain.

## Features

### 🔍 Real-time Analytics
- Submit and store analytics data with timestamps and metadata
- Multi-type data support with flexible metadata structure
- Block-height tracking for complete audit trails
- Provider source tracking for data provenance

### 🤖 Predictive Modeling
- Create custom predictive models with algorithm parameters
- Make predictions with confidence levels
- Model accuracy scoring and validation
- Active/inactive model management

### 💡 Insight Generation
- Generate insights from data ranges
- Reliability scoring based on provider reputation
- Comprehensive insight metadata and descriptions
- Automated insight validation

### 🔐 Security & Authorization
- Owner-controlled authorization system
- Reputation-based data quality scoring
- Fee-based model creation to prevent spam
- Comprehensive error handling

## Contract Architecture

### Data Structures

#### Analytics Data
```clarity
{
  timestamp: uint,
  source: principal,
  data-type: string-ascii,
  value: int,
  metadata: string-ascii,
  block-height: uint
}
```

#### Predictive Models
```clarity
{
  creator: principal,
  model-name: string-ascii,
  algorithm-type: string-ascii,
  parameters: string-ascii,
  accuracy-score: uint,
  created-at: uint,
  is-active: bool
}
```

#### Predictions
```clarity
{
  predicted-value: int,
  confidence-level: uint,
  input-data-ids: list,
  timestamp: uint,
  predictor: principal
}
```

## Getting Started

### Prerequisites

- [Clarinet CLI](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd insight-engine
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

### Deployment

1. Configure your deployment settings in `Clarinet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Usage Guide

### 1. Contract Initialization

The contract owner must initialize the contract after deployment:

```clarity
(contract-call? .insight-engine initialize)
```

### 2. Authorize Data Providers

Only authorized providers can submit data and insights:

```clarity
(contract-call? .insight-engine authorize-provider 'SP1234...PROVIDER-ADDRESS)
```

### 3. Submit Analytics Data

Authorized providers can submit real-time data:

```clarity
(contract-call? .insight-engine submit-data 
  "temperature" 
  75 
  "sensor_id=001,location=room_a,unit=fahrenheit")
```

### 4. Create Predictive Models

Create models with a fee (default: 1 STX):

```clarity
(contract-call? .insight-engine create-model 
  "Temperature Predictor" 
  "linear-regression" 
  "features=humidity,pressure;window=24h" 
  u85)
```

### 5. Make Predictions

Use existing models to make predictions:

```clarity
(contract-call? .insight-engine make-prediction 
  u1 
  (list u1 u2 u3) 
  78 
  u92)
```

### 6. Generate Insights

Create insights from data ranges:

```clarity
(contract-call? .insight-engine generate-insight 
  "trend-analysis" 
  "Temperature trending upward over 24h period" 
  u1 
  u100 
  5)
```

## API Reference

### Public Functions

#### Administrative Functions

| Function | Description | Access |
|----------|-------------|---------|
| `initialize()` | Initialize the contract | Owner only |
| `authorize-provider(principal)` | Authorize a data provider | Owner only |
| `update-fee(uint)` | Update model creation fee | Owner only |

#### Data Functions

| Function | Description | Access |
|----------|-------------|---------|
| `submit-data(string, int, string)` | Submit analytics data | Authorized providers |
| `create-model(string, string, string, uint)` | Create predictive model | Anyone (with fee) |
| `make-prediction(uint, list, int, uint)` | Make a prediction | Anyone |
| `generate-insight(string, string, uint, uint, int)` | Generate insight | Authorized providers |
| `toggle-model-status(uint)` | Toggle model active status | Model creator |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-analytics-data(uint)` | Get analytics data by ID | Data object or none |
| `get-model(uint)` | Get model by ID | Model object or none |
| `get-prediction(uint, uint)` | Get prediction | Prediction object or none |
| `get-insight(uint)` | Get insight by ID | Insight object or none |
| `is-provider-authorized(principal)` | Check provider authorization | Boolean |
| `get-provider-reputation(principal)` | Get provider reputation score | Uint (0-100) |
| `get-next-data-id()` | Get next data ID | Uint |
| `get-next-model-id()` | Get next model ID | Uint |
| `get-analytics-fee()` | Get current model creation fee | Uint |
| `get-contract-info()` | Get contract information | Info object |

## Error Codes

| Code | Description |
|------|-------------|
| `u100` | Owner-only function called by non-owner |
| `u101` | Requested resource not found |
| `u102` | Invalid data provided |
| `u103` | Unauthorized access attempt |
| `u104` | Resource already exists |

## Reputation System

The contract implements a reputation system for data providers:

- **Initial Score**: New providers start with 50 reputation points
- **Contract Owner**: Starts with 100 reputation points
- **Score Updates**: Providers earn +1 point for each valid data submission
- **Maximum Score**: Capped at 100 points
- **Reputation Bonuses**: Higher reputation providers get reliability bonuses:
  - 80+ reputation: +10 bonus points for insights
  - 60-79 reputation: +5 bonus points for insights
  - Below 60: No bonus

## Fee Structure

- **Model Creation**: 1 STX (1,000,000 microSTX) - configurable by owner
- **Data Submission**: Free for authorized providers
- **Predictions**: Free
- **Insights**: Free for authorized providers

## Security Considerations

1. **Authorization**: Only authorized providers can submit data
2. **Input Validation**: All inputs are validated for type and length
3. **Owner Controls**: Critical functions restricted to contract owner
4. **Fee Protection**: Model creation fees prevent spam
5. **Reputation System**: Quality control through provider scoring

## Testing

The contract includes comprehensive tests covering:

- Contract initialization and setup
- Data provider authorization
- Analytics data submission
- Predictive model creation and management
- Prediction generation
- Insight creation and validation
- Error handling and edge cases

Run tests with:
```bash
npm test
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Roadmap

### Version 2.0 Features (Planned)
- Advanced ML algorithm integration
- Cross-chain data feeds
- Automated insight generation
- Dashboard and visualization tools
- API gateway for external systems
- Enhanced reputation algorithms

### Version 3.0 Features (Future)
- Real-time streaming analytics
- Decentralized oracle integration
- Advanced privacy features
- Multi-tenant support
- Enterprise analytics suite
