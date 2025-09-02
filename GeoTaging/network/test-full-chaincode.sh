#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_header() {
    echo -e "\n${BLUE}================================================${NC}"
    echo -e "${BLUE} $1${NC}"
    echo -e "${BLUE}================================================${NC}\n"
}

print_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Test 1: Create Collection Event
test_create_collection_event() {
    print_header "Test 1: Creating Collection Event"
    
    print_info "Creating collection event for Ashwagandha..."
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
        -c '{"Args":["CreateCollectionEvent","{\"id\":\"CE001\",\"timestamp\":\"2025-09-01T06:32:00Z\",\"location\":{\"latitude\":28.6139,\"longitude\":77.2090,\"address\":\"Delhi, India\"},\"collector\":\"Farmer001\",\"herb\":{\"name\":\"Ashwagandha\",\"scientificName\":\"Withania somnifera\",\"part\":\"root\"},\"quantity\":{\"amount\":5.5,\"unit\":\"kg\"},\"batchId\":\"BATCH001\",\"qualityGrade\":\"A\",\"weatherConditions\":{\"temperature\":25,\"humidity\":60},\"certifications\":[\"organic\"]}"]}'
    
    if [ $? -eq 0 ]; then
        print_success "Collection event created successfully"
    else
        print_error "Failed to create collection event"
        return 1
    fi
}

# Test 2: Add Processing Step
test_add_processing_step() {
    print_header "Test 2: Adding Processing Step"
    
    print_info "Adding cleaning processing step..."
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
        -c '{"Args":["AddProcessingStep","{\"collectionEventId\":\"CE001\",\"step\":{\"id\":\"PS001\",\"type\":\"cleaning\",\"timestamp\":\"2025-09-01T07:00:00Z\",\"processor\":\"Processor001\",\"location\":\"Processing Plant A\",\"parameters\":{\"method\":\"water wash\",\"duration\":30}}}"]}'
    
    if [ $? -eq 0 ]; then
        print_success "Processing step added successfully"
    else
        print_error "Failed to add processing step"
        return 1
    fi
}

# Test 3: Record Quality Test
test_record_quality_test() {
    print_header "Test 3: Recording Quality Test"
    
    print_info "Recording purity quality test..."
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
        -c '{"Args":["RecordQualityTest","{\"collectionEventId\":\"CE001\",\"test\":{\"id\":\"QT001\",\"type\":\"purity\",\"timestamp\":\"2025-09-01T08:00:00Z\",\"tester\":\"Lab001\",\"results\":{\"purity\":95.5,\"moisture\":8.2},\"passed\":true,\"certificationNumber\":\"CERT001\"}}"]}'
    
    if [ $? -eq 0 ]; then
        print_success "Quality test recorded successfully"
    else
        print_error "Failed to record quality test"
        return 1
    fi
}

# Test 4: Generate QR Code
test_generate_qr_code() {
    print_header "Test 4: Generating QR Code"
    
    print_info "Generating QR code for collection event..."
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
        -c '{"Args":["GenerateQRCode","CE001"]}'
    
    if [ $? -eq 0 ]; then
        print_success "QR code generated successfully"
    else
        print_error "Failed to generate QR code"
        return 1
    fi
}

# Test 5: Query All Collection Events
test_query_all_events() {
    print_header "Test 5: Querying All Collection Events"
    
    print_info "Querying all collection events..."
    docker exec cli peer chaincode query \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["QueryAllCollectionEvents"]}'
    
    if [ $? -eq 0 ]; then
        print_success "Query all collection events completed"
    else
        print_error "Failed to query all collection events"
        return 1
    fi
}

# Test 6: Query Specific Collection Event
test_query_specific_event() {
    print_header "Test 6: Querying Specific Collection Event"
    
    print_info "Querying collection event CE001..."
    docker exec cli peer chaincode query \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["QueryCollectionEvent","CE001"]}'
    
    if [ $? -eq 0 ]; then
        print_success "Query specific collection event completed"
    else
        print_error "Failed to query specific collection event"
        return 1
    fi
}

# Test 7: Query Batch Provenance
test_query_batch_provenance() {
    print_header "Test 7: Querying Batch Provenance"
    
    print_info "Querying batch provenance for BATCH001..."
    docker exec cli peer chaincode query \
        -C geotaging \
        -n geotagging \
        -c '{"Args":["QueryBatchProvenance","BATCH001"]}'
    
    if [ $? -eq 0 ]; then
        print_success "Query batch provenance completed"
    else
        print_error "Failed to query batch provenance"
        return 1
    fi
}

# Main execution
main() {
    print_header "GeoTagging Chaincode Full Functionality Test"
    
    # Run all tests
    test_create_collection_event || exit 1
    sleep 2
    
    test_add_processing_step || exit 1
    sleep 2
    
    test_record_quality_test || exit 1
    sleep 2
    
    test_generate_qr_code || exit 1
    sleep 2
    
    test_query_all_events || exit 1
    sleep 2
    
    test_query_specific_event || exit 1
    sleep 2
    
    test_query_batch_provenance || exit 1
    
    print_header "All Tests Completed Successfully!"
    print_success "GeoTagging medicinal herb traceability system is fully functional"
}

# Execute main function
main "$@"
