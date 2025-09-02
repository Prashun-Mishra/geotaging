# GeoTagging Blockchain System

## Project Overview

This project implements a permissioned blockchain traceability system that records geo-tagged events throughout the supply chain of medicinal herbs, specifically Ashwagandha for the initial pilot. The system tracks the complete lifecycle from collection to consumer, providing full provenance information.

### Key Components

- **Hyperledger Fabric Network**: Permissioned blockchain with 4 organizations
- **Mobile DApp**: For farmers to record collection events (offline + SMS sync)
- **Web Portals**: For processors, labs, and consumers
- **QR Code System**: For batch tracking and consumer verification

## Phase 0: Preparation & Discovery 

This initial phase focuses on defining the data models, governance structure, and acceptance criteria for the project. Key deliverables include:

1. FHIR-style resource definitions (CollectionEvent, ProcessingStep, QualityTest, Provenance)
2. Sample data schemas and message formats
3. Governance model for the Hyperledger Fabric network
4. Acceptance criteria with field definitions
5. Sample CSV templates for data collection

## Phase 1: Core Ledger Prototype (Fabric) 

**Deliverables Implemented:**

### Minimal Fabric Network
- 4 organizations: Collector, Processor, Testing, Regulatory
- Docker Compose setup with CouchDB world state
- Raft consensus orderer service
- TLS-enabled peer-to-peer communication

### Chaincode Implementation
Core functions implemented:
- `CreateCollectionEvent({gps, ts, collectorId, species, qty, photoHash, signature})`
- `CreateProcessingStep(inputBatchIds, outputBatchId, processType, parameters)`
- `RecordQualityTest(batchId, testType, results, labId)`
- `GenerateBatchQR(batchId)` - ties events to batch with verification URL
- `QueryBatchProvenance(batchId)` - complete traceability chain

### World State & Indexing
- CouchDB integration for rich queries
- Indexes for batchId, docType, and timestamp
- Composite keys for efficient batch-to-event mapping

### Fabric CA & MSP Setup
- Certificate generation for all 4 organizations
- MSP identity management
- TLS certificates for secure communication

### Testing & Demo
- Comprehensive unit tests for all chaincode functions
- Demo script showing CollectionEvent creation
- Validation of GPS accuracy (≤10m requirement)

## Project Structure

```
├── docs/                      # Documentation
│   ├── data-models/           # FHIR-style resource definitions
│   ├── governance/            # Network governance documentation
│   └── acceptance-criteria/   # Acceptance criteria and field definitions
├── models/                    # Data models
│   ├── schemas/               # JSON schemas for resources
│   └── sample-data/           # Sample JSON data
├── src/                       # Source code
│   └── chaincode/             # Hyperledger Fabric chaincode
│       ├── lib/               # Contract implementation
│       ├── test/              # Unit tests
│       ├── demo/              # Demo scripts
│       └── META-INF/          # CouchDB indexes
└── network/                   # Network configuration
    ├── configtx/              # Channel configuration
    ├── scripts/               # Network setup scripts
    ├── crypto-config.yaml     # Certificate configuration
    └── docker-compose.yml     # Container orchestration
```

## Quick Start

### Prerequisites
- Docker and Docker Compose
- Node.js 16+
- Hyperledger Fabric binaries (v2.5)

### 1. Start the Network
```bash
cd network
./scripts/network.sh up -s couchdb
```

### 2. Deploy Chaincode
```bash
./scripts/network.sh deployCC
```

### 3. Test Collection Event
```bash
cd ../src/chaincode
node demo/demo-collection-event.js
```

### 4. Run Unit Tests
```bash
cd src/chaincode
npm install
npm test
```

## Network Architecture

### Organizations
1. **Himalayan Herb Cooperative (HHC)** - Collector Organization
2. **Ayurvedic Extracts Ltd (AEL)** - Processor Organization  
3. **Quality Assurance Laboratories (QAL)** - Testing Organization
4. **Medicinal Plant Board (MPB)** - Regulatory Organization

### Channels
- **Main Channel**: All organizations, public data
- **Private Data Collections**: Organization-specific sensitive data

### Consensus
- **Raft** ordering service with single orderer
- **Endorsement policies**: Majority endorsement required
- **World State**: CouchDB for rich queries

## API Endpoints

### Chaincode Functions
- `CreateCollectionEvent(collectionEventJSON)`
- `CreateProcessingStep(processingStepJSON)`
- `RecordQualityTest(qualityTestJSON)`
- `GenerateBatchQR(batchId)`
- `QueryBatchProvenance(batchId)`
- `QueryAllCollectionEvents()`
- `QueryAllProcessingSteps()`
- `QueryAllQualityTests()`
- `GetEvent(eventId)`

### Acceptance Criteria Met
Transactions recorded and readable from world state  
Unit tests for chaincode functions  
Demo showing CollectionEvent creation from simulated collector  
GPS accuracy validation (≤10 meters)  
Batch tracking and QR code generation  
Complete provenance queries  

## Technology Stack

- **Blockchain**: Hyperledger Fabric v2.5
- **World State DB**: CouchDB
- **Certificate Authority**: Fabric CA
- **Document Storage**: S3-compatible (MinIO)
- **Backend/APIs**: Node.js (Express)
- **Mobile DApp**: React Native
- **Web Portals**: React + Tailwind CSS
- **Mapping**: Leaflet/Mapbox
- **Containerization**: Docker Compose (dev), Kubernetes (prod)

## Next Steps - Phase 2

1. **Mobile DApp Development**
   - Offline-first collection interface
   - GPS integration and photo capture
   - SMS sync for connectivity-limited areas

2. **Web Portals**
   - Processor dashboard for recording steps
   - Lab interface for quality test entry
   - Consumer verification portal

3. **API Layer**
   - REST API with Fabric SDK integration
   - Authentication and authorization
   - Real-time notifications

## License

*License information to be determined*