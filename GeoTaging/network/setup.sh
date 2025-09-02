#!/bin/bash

# GeoTagging Blockchain Network Setup Script
# This script sets up the complete Hyperledger Fabric network for Phase 1

# Prevent Git Bash from converting paths on Windows
export MSYS_NO_PATHCONV=1

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fabric version
FABRIC_VERSION="2.5.0"
FABRIC_CA_VERSION="1.5.2"

# Set the working directory for Docker volume mounts
DOCKER_WORK_DIR=$(pwd)


# Print functions
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "\n${BLUE}================================================${NC}"
    echo -e "${BLUE} $1${NC}"
    echo -e "${BLUE}================================================${NC}\n"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check if Docker is running
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
    print_success "Docker is running"
    
    # Check if docker-compose is available
    if ! command -v docker-compose &> /dev/null; then
        print_error "docker-compose is not installed. Please install docker-compose."
        exit 1
    fi
    print_success "docker-compose is available"
    
    # Check if we're in the correct directory
    if [ ! -f "docker-compose.yml" ]; then
        print_error "docker-compose.yml not found. Please run this script from the network directory."
        exit 1
    fi
    print_success "Running from correct directory"
    
    print_success "All prerequisites met - using Docker containers for Fabric tools"
}

# Clean up any existing network
cleanup_network() {
    print_header "Cleaning Up Existing Network"
    
    # Stop any running containers
    docker-compose down --volumes --remove-orphans 2>/dev/null || true
    
    # Remove generated artifacts
    rm -rf crypto-config/ channel-artifacts/*.tx channel-artifacts/*.block system-genesis-block/*.block log.txt *.tar.gz 2>/dev/null || true
    
    # Clean up Docker networks and containers
    docker network prune -f 2>/dev/null || true
    
    # Remove chaincode containers and images
    CONTAINER_IDS=$(docker ps -aq --filter "name=dev-peer")
    if [ -n "$CONTAINER_IDS" ]; then
        docker rm -f $CONTAINER_IDS 2>/dev/null || true
    fi
    
    IMAGE_IDS=$(docker images -q --filter "reference=dev-peer*")
    if [ -n "$IMAGE_IDS" ]; then
        docker rmi -f $IMAGE_IDS 2>/dev/null || true
    fi
    
    print_success "Network cleanup completed"
}

# Generate crypto material using Docker
generate_crypto() {
    print_header "Generating Crypto Material"
    
    # Create required directories
    mkdir -p crypto-config channel-artifacts system-genesis-block
    
    print_info "Generating certificates using cryptogen via Docker..."
    docker run --rm \
        -v "${DOCKER_WORK_DIR}:/workspace" \
        -w /workspace \
        hyperledger/fabric-tools:${FABRIC_VERSION} \
        cryptogen generate --config=./crypto-config.yaml
    
    if [ $? -eq 0 ]; then
        print_success "Crypto material generated successfully"
    else
        print_error "Failed to generate crypto material"
        exit 1
    fi
}

# Generate channel artifacts using Docker
generate_channel_artifacts() {
    print_header "Generating Channel Artifacts"
    
    # Generate genesis block
    print_info "Generating genesis block..."
    docker run --rm \
        -v "${DOCKER_WORK_DIR}:/workspace" \
        -w /workspace \
        -e FABRIC_CFG_PATH=/workspace/configtx \
        hyperledger/fabric-tools:${FABRIC_VERSION} \
        configtxgen -profile GeoTaggingOrdererGenesis -channelID system-channel -outputBlock ./system-genesis-block/genesis.block
    
    # Generate channel transaction
    print_info "Generating channel transaction..."
    docker run --rm \
        -v "${DOCKER_WORK_DIR}:/workspace" \
        -w /workspace \
        -e FABRIC_CFG_PATH=/workspace/configtx \
        hyperledger/fabric-tools:${FABRIC_VERSION} \
        configtxgen -profile GeoTaggingChannel -outputCreateChannelTx ./channel-artifacts/channel.tx -channelID geotaging
    
    # Generate anchor peer updates
    print_info "Generating anchor peer updates..."
    docker run --rm \
        -v "${DOCKER_WORK_DIR}:/workspace" \
        -w /workspace \
        -e FABRIC_CFG_PATH=/workspace/configtx \
        hyperledger/fabric-tools:${FABRIC_VERSION} \
        configtxgen -profile GeoTaggingChannel -outputAnchorPeersUpdate ./channel-artifacts/CollectorMSPanchors.tx -channelID geotaging -asOrg CollectorMSP
    
    docker run --rm \
        -v "${DOCKER_WORK_DIR}:/workspace" \
        -w /workspace \
        -e FABRIC_CFG_PATH=/workspace/configtx \
        hyperledger/fabric-tools:${FABRIC_VERSION} \
        configtxgen -profile GeoTaggingChannel -outputAnchorPeersUpdate ./channel-artifacts/ProcessorMSPanchors.tx -channelID geotaging -asOrg ProcessorMSP
    
    print_success "Channel artifacts generated successfully"
}

# Start the network
start_network() {
    print_header "Starting Hyperledger Fabric Network"
    
    print_info "Starting Docker containers..."
    IMAGE_TAG=${FABRIC_VERSION} docker-compose up -d
    
    # Wait for containers to start
    print_info "Waiting for containers to start..."
    sleep 15
    
    # Check if all containers are running
    print_info "Checking container status..."
    docker-compose ps
    
    # Verify orderer is ready
    print_info "Waiting for orderer to be ready..."
    sleep 10
    
    print_success "Network containers started successfully"
}

# Create and join channel
setup_channel() {
    print_header "Setting Up Channel"
    
    print_info "Converting channel transaction to genesis block..."
    docker run --rm \
        -v "${DOCKER_WORK_DIR}:/workspace" \
        -w /workspace \
        -e FABRIC_CFG_PATH=/workspace/configtx \
        hyperledger/fabric-tools:${FABRIC_VERSION} \
        configtxgen -profile GeoTaggingChannel -outputBlock ./channel-artifacts/geotaging.block -channelID geotaging
    
    print_info "Creating channel using osnadmin..."
    docker exec cli osnadmin channel join \
        --channelID geotaging \
        --config-block ./channel-artifacts/geotaging.block \
        -o orderer.geotaging.org:7053 \
        --ca-file /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        --client-cert /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/tls/server.crt \
        --client-key /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/tls/server.key
    
    print_info "Joining collector peer to channel..."
    docker exec \
        -e CORE_PEER_LOCALMSPID=CollectorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/users/Admin@collector.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.collector.geotaging.org:7051 \
        cli peer channel join -b ./channel-artifacts/geotaging.block
    
    print_info "Joining processor peer to channel..."
    docker exec \
        -e CORE_PEER_LOCALMSPID=ProcessorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/users/Admin@processor.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.processor.geotaging.org:9051 \
        cli peer channel join -b ./channel-artifacts/geotaging.block
    
    print_success "Channel setup completed"
}

# Deploy chaincode
deploy_chaincode() {
    print_header "Deploying Chaincode"
    
    # Check if chaincode directory exists
    if [ ! -d "../src/chaincode" ]; then
        print_warning "Chaincode directory not found. Skipping chaincode deployment."
        return 0
    fi
    
    print_info "Installing Node.js 18 and npm..."
    docker exec cli sh -c "apt-get update && \
        apt-get remove -y libnode-dev nodejs-doc npm nodejs --purge && \
        apt-get autoremove -y && \
        apt-get install -y curl && \
        curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
        apt-get install -y nodejs"
    
    print_info "Installing Node.js dependencies..."
    docker exec cli sh -c "cd /opt/gopath/src/github.com/chaincode && npm install"
    
    print_info "Removing existing chaincode packages..."
    docker exec cli rm -f *.tar.gz 2>/dev/null || true
    
    print_info "Packaging chaincode with new label..."
    docker exec cli peer lifecycle chaincode package geotagging_v5.tar.gz \
        --path /opt/gopath/src/github.com/chaincode \
        --lang node \
        --label geotagging_5.0
    
    print_info "Installing chaincode on collector peer..."
    docker exec \
        -e CORE_PEER_LOCALMSPID=CollectorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/users/Admin@collector.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.collector.geotaging.org:7051 \
        cli peer lifecycle chaincode install geotagging_v5.tar.gz 2>/dev/null || echo "Chaincode already installed on collector peer"
    
    print_info "Installing chaincode on processor peer..."
    docker exec \
        -e CORE_PEER_LOCALMSPID=ProcessorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/users/Admin@processor.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.processor.geotaging.org:9051 \
        cli peer lifecycle chaincode install geotagging_v5.tar.gz 2>/dev/null || echo "Chaincode already installed on processor peer"
    
    # Get package ID
    PACKAGE_ID=$(docker exec cli peer lifecycle chaincode queryinstalled | grep geotagging_5.0 | cut -d' ' -f3 | cut -d',' -f1)
    print_info "Package ID: $PACKAGE_ID"
    
    if [ -z "$PACKAGE_ID" ]; then
        print_error "Failed to get package ID"
        exit 1
    fi
    
    print_info "Approving chaincode for collector..."
    docker exec \
        -e CORE_PEER_LOCALMSPID=CollectorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/users/Admin@collector.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.collector.geotaging.org:7051 \
        cli peer lifecycle chaincode approveformyorg \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        --channelID geotaging \
        --name geotagging \
        --version 5.0 \
        --package-id $PACKAGE_ID \
        --sequence 7 \
        --signature-policy "OR('CollectorMSP.peer','ProcessorMSP.peer')"
    
    print_info "Approving chaincode for processor..."
    docker exec \
        -e CORE_PEER_LOCALMSPID=ProcessorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/users/Admin@processor.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.processor.geotaging.org:9051 \
        cli peer lifecycle chaincode approveformyorg \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        --channelID geotaging \
        --name geotagging \
        --version 5.0 \
        --package-id $PACKAGE_ID \
        --sequence 7 \
        --signature-policy "OR('CollectorMSP.peer','ProcessorMSP.peer')"
    
    print_info "Checking chaincode approval status..."
    docker exec cli peer lifecycle chaincode checkcommitreadiness \
        --channelID geotaging \
        --name geotagging \
        --version 5.0 \
        --sequence 7 \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        --signature-policy "OR('CollectorMSP.peer','ProcessorMSP.peer')"
    
    print_info "Committing chaincode definition..."
    docker exec cli peer lifecycle chaincode commit \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        --channelID geotaging \
        --name geotagging \
        --peerAddresses peer0.collector.geotaging.org:7051 \
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt \
        --peerAddresses peer0.processor.geotaging.org:9051 \
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt \
        --version 5.0 \
        --sequence 7 \
        --signature-policy "OR('CollectorMSP.peer','ProcessorMSP.peer')" \
        --waitForEvent
    
    print_success "Chaincode deployed successfully"
}

# Test chaincode
test_chaincode() {
    print_header "Testing Chaincode"
    
    print_info "Testing initLedger..."
    docker exec cli peer chaincode invoke \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        -C geotaging \
        -n geotagging \
        --peerAddresses peer0.collector.geotaging.org:7051 \
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt \
        --peerAddresses peer0.processor.geotaging.org:9051 \
        --tlsRootCertFiles /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt \
        -c '{"Args":["initLedger"]}'
    
    print_info "Testing QueryAllCollectionEvents..."
    docker exec cli peer chaincode query \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["QueryAllCollectionEvents"]}'
    
    print_success "Chaincode test completed"
}

# Main execution
main() {
    print_header "GeoTagging Blockchain Network Setup"
    
    case "${1:-full}" in
        "prereq")
            check_prerequisites
            ;;
        "clean")
            cleanup_network
            ;;
        "crypto")
            generate_crypto
            ;;
        "artifacts")
            generate_channel_artifacts
            ;;
        "start")
            start_network
            ;;
        "channel")
            setup_channel
            ;;
        "chaincode")
            deploy_chaincode
            ;;
        "test")
            test_chaincode
            ;;
        "full")
            check_prerequisites
            cleanup_network
            generate_crypto
            generate_channel_artifacts
            start_network
            setup_channel
            deploy_chaincode
            test_chaincode
            print_header "Network Setup Complete!"
            print_success "Your GeoTagging blockchain network is now running!"
            print_info "You can now:"
            print_info "  - Run chaincode tests: cd ../src/chaincode && npm test"
            print_info "  - Execute demo: cd ../src/chaincode && node demo/demo-collection-event.js"
            print_info "  - View containers: docker-compose ps"
            print_info "  - View logs: docker-compose logs -f"
            print_info "  - Stop network: docker-compose down"
            ;;
        *)
            echo "Usage: $0 [prereq|clean|crypto|artifacts|start|channel|chaincode|test|full]"
            echo "  prereq    - Check prerequisites"
            echo "  clean     - Clean up existing network"
            echo "  crypto    - Generate crypto material"
            echo "  artifacts - Generate channel artifacts"
            echo "  start     - Start Docker containers"
            echo "  channel   - Setup channel"
            echo "  chaincode - Deploy chaincode"
            echo "  test      - Test chaincode"
            echo "  full      - Run complete setup (default)"
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"
