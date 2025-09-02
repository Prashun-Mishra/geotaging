#!/bin/bash

# Set path conversion for Windows
export MSYS_NO_PATHCONV=1

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Test 1: Create Collection Event (using single peer to avoid TLS issues)
test_create_collection_event() {
    print_info "Creating Ashwagandha collection event..."
    
    docker exec \
        -e CORE_PEER_LOCALMSPID=CollectorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/users/Admin@collector.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.collector.geotaging.org:7051 \
        cli peer chaincode invoke \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["CreateCollectionEvent","{\"id\":\"CE001\",\"timestamp\":\"2025-09-02T10:30:00Z\",\"location\":{\"latitude\":28.6139,\"longitude\":77.2090,\"address\":\"Delhi, India\",\"accuracy\":5},\"collector\":\"Farmer001\",\"herb\":{\"name\":\"Ashwagandha\",\"scientificName\":\"Withania somnifera\",\"part\":\"root\"},\"quantity\":{\"amount\":5.5,\"unit\":\"kg\"},\"batchId\":\"BATCH001\",\"qualityGrade\":\"A\",\"weatherConditions\":{\"temperature\":25,\"humidity\":60},\"certifications\":[\"organic\"]}"]}' \
        --waitForEvent
    
    if [ $? -eq 0 ]; then
        print_success "Collection event created successfully!"
    else
        print_error "Failed to create collection event"
        return 1
    fi
}

# Test 2: Query the created event
test_query_event() {
    print_info "Querying all collection events..."
    docker exec cli peer chaincode query -C geotaging -n geotagging -c '{"Args":["QueryAllCollectionEvents"]}'
    
    print_info "Querying specific collection event CE001..."
    docker exec cli peer chaincode query -C geotaging -n geotagging -c '{"Args":["QueryCollectionEvent","CE001"]}'
}

# Test 3: Add Processing Step
test_add_processing() {
    print_info "Adding processing step..."
    
    docker exec \
        -e CORE_PEER_LOCALMSPID=ProcessorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/users/Admin@processor.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.processor.geotaging.org:9051 \
        cli peer chaincode invoke \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["AddProcessingStep","{\"collectionEventId\":\"CE001\",\"step\":{\"id\":\"PS001\",\"type\":\"cleaning\",\"timestamp\":\"2025-09-02T11:00:00Z\",\"processor\":\"Processor001\",\"location\":\"Processing Plant A\",\"parameters\":{\"method\":\"water wash\",\"duration\":30}}}"]}' \
        --waitForEvent
    
    if [ $? -eq 0 ]; then
        print_success "Processing step added successfully!"
    else
        print_error "Failed to add processing step"
        return 1
    fi
}

# Test 4: Record Quality Test
test_record_quality() {
    print_info "Recording quality test results..."
    
    docker exec \
        -e CORE_PEER_LOCALMSPID=ProcessorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/processor.geotaging.org/users/Admin@processor.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.processor.geotaging.org:9051 \
        cli peer chaincode invoke \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["RecordQualityTest","{\"id\":\"QT001\",\"timestamp\":\"2025-09-02T11:00:00Z\",\"batchId\":\"BATCH001\",\"labId\":\"Lab001\",\"testType\":\"purity\",\"results\":{\"purity\":95.5,\"moisture\":8.2,\"heavyMetals\":\"<0.1ppm\"},\"passed\":true,\"certificationNumber\":\"CERT001\"}"]}' \
        --waitForEvent
    
    if [ $? -eq 0 ]; then
        print_success "Quality test recorded successfully!"
    else
        print_error "Failed to record quality test"
        return 1
    fi
}

# Test 5: Query Batch Provenance
test_batch_provenance() {
    print_info "Querying batch provenance for BATCH001..."
    docker exec cli peer chaincode query -C geotaging -n geotagging -c '{"Args":["QueryBatchProvenance","BATCH001"]}'
}

# Test 6: Generate QR Code
test_generate_qr() {
    print_info "Generating QR code for batch traceability..."
    
    docker exec \
        -e CORE_PEER_LOCALMSPID=CollectorMSP \
        -e CORE_PEER_TLS_ROOTCERT_FILE=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt \
        -e CORE_PEER_MSPCONFIGPATH=/opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/peerOrganizations/collector.geotaging.org/users/Admin@collector.geotaging.org/msp \
        -e CORE_PEER_ADDRESS=peer0.collector.geotaging.org:7051 \
        cli peer chaincode invoke \
        -o orderer.geotaging.org:7050 \
        --ordererTLSHostnameOverride orderer.geotaging.org \
        --tls \
        --cafile /opt/gopath/src/github.com/hyperledger/fabric/peer/crypto/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["GenerateBatchQR","BATCH001"]}' \
        --waitForEvent
    
    if [ $? -eq 0 ]; then
        print_success "QR code generated successfully!"
    else
        print_error "Failed to generate QR code"
        return 1
    fi
}

# Main execution
case "${1:-all}" in
    "create")
        test_create_collection_event
        ;;
    "query")
        test_query_event
        ;;
    "process")
        test_add_processing
        ;;
    "quality")
        test_record_quality
        ;;
    "qr")
        test_generate_qr
        ;;
    "provenance")
        test_batch_provenance
        ;;
    "all")
        test_create_collection_event && \
        sleep 2 && \
        test_query_event && \
        sleep 2 && \
        test_add_processing && \
        sleep 2 && \
        test_record_quality && \
        sleep 2 && \
        test_generate_qr && \
        sleep 2 && \
        test_batch_provenance
        ;;
    *)
        echo "Usage: $0 {create|query|process|quality|qr|provenance|all}"
        exit 1
        ;;
esac
