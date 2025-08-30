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

## Project Structure

```
├── docs/                      # Documentation
│   ├── data-models/           # FHIR-style resource definitions
│   ├── governance/            # Network governance documentation
│   └── acceptance-criteria/   # Acceptance criteria and field definitions
├── models/                    # Data models
│   └── schemas/               # JSON schemas for resources
└── src/                       # Source code
    ├── chaincode/             # Hyperledger Fabric chaincode
    └── api/                   # REST API implementation
```

## Setup Instructions

*Detailed setup instructions will be provided after the initial development phase.*

## Technology Stack

- **Blockchain**: Hyperledger Fabric
- **World State DB**: CouchDB
- **Certificate Authority**: Fabric CA
- **Document Storage**: S3-compatible (MinIO)
- **Backend/APIs**: Node.js (Express)
- **Mobile DApp**: React Native
- **Web Portals**: React + Tailwind CSS
- **Mapping**: Leaflet/Mapbox
- **Containerization**: Docker Compose (dev), Kubernetes (prod)

## License

*License information to be determined*