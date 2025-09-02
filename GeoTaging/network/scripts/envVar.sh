#!/bin/bash

# This is a collection of bash functions used by different scripts

ORDERER_CA=${PWD}/crypto-config/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem
PEER0_COLLECTOR_CA=${PWD}/crypto-config/peerOrganizations/collector.geotaging.org/peers/peer0.collector.geotaging.org/tls/ca.crt
PEER0_PROCESSOR_CA=${PWD}/crypto-config/peerOrganizations/processor.geotaging.org/peers/peer0.processor.geotaging.org/tls/ca.crt

# Set OrdererOrg.Admin globals
setOrdererGlobals() {
  CORE_PEER_LOCALMSPID="OrdererMSP"
  CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/crypto-config/ordererOrganizations/geotaging.org/orderers/orderer.geotaging.org/msp/tlscacerts/tlsca.geotaging.org-cert.pem
  CORE_PEER_MSPCONFIGPATH=${PWD}/crypto-config/ordererOrganizations/geotaging.org/users/Admin@geotaging.org/msp
}

# Set environment variables for the peer org
setGlobals() {
  local USING_ORG=""
  if [ -z "$OVERRIDE_ORG" ]; then
    USING_ORG=$1
  else
    USING_ORG="${OVERRIDE_ORG}"
  fi
  echo "Using organization ${USING_ORG}"
  if [ $USING_ORG -eq 1 ]; then
    CORE_PEER_LOCALMSPID="CollectorMSP"
    CORE_PEER_TLS_ROOTCERT_FILE=$PEER0_COLLECTOR_CA
    CORE_PEER_MSPCONFIGPATH=${PWD}/crypto-config/peerOrganizations/collector.geotaging.org/users/Admin@collector.geotaging.org/msp
    CORE_PEER_ADDRESS=localhost:7051
  elif [ $USING_ORG -eq 2 ]; then
    CORE_PEER_LOCALMSPID="ProcessorMSP"
    CORE_PEER_TLS_ROOTCERT_FILE=$PEER0_PROCESSOR_CA
    CORE_PEER_MSPCONFIGPATH=${PWD}/crypto-config/peerOrganizations/processor.geotaging.org/users/Admin@processor.geotaging.org/msp
    CORE_PEER_ADDRESS=localhost:9051
  else
    echo "================== ERROR !!! ORG Unknown =================="
  fi

  if [ "$VERBOSE" == "true" ]; then
    env | grep CORE
  fi
}

# Set environment variables for use in the CLI container
setGlobalsCLI() {
  setGlobals $1

  local USING_ORG=""
  if [ -z "$OVERRIDE_ORG" ]; then
    USING_ORG=$1
  else
    USING_ORG="${OVERRIDE_ORG}"
  fi
  if [ $USING_ORG -eq 1 ]; then
    CORE_PEER_ADDRESS=peer0.collector.geotaging.org:7051
  elif [ $USING_ORG -eq 2 ]; then
    CORE_PEER_ADDRESS=peer0.processor.geotaging.org:9051
  else
    echo "================== ERROR !!! ORG Unknown =================="
  fi
}

# parsePeerConnectionParameters $@
# Helper function that sets the peer connection parameters for a chaincode
# operation
parsePeerConnectionParameters() {
  PEER_CONN_PARMS=()
  PEERS=""
  while [ "$#" -gt 0 ]; do
    setGlobals $1
    PEER="peer0.org$1"
    ## Set peer addresses
    if [ $1 -eq 1 ]; then
      PEERS="$PEERS $PEER"
      PEER_CONN_PARMS=("${PEER_CONN_PARMS[@]}" --peerAddresses $CORE_PEER_ADDRESS)
    elif [ $1 -eq 2 ]; then
      PEERS="$PEERS $PEER"
      PEER_CONN_PARMS=("${PEER_CONN_PARMS[@]}" --peerAddresses $CORE_PEER_ADDRESS)
    else
      echo "================== ERROR !!! ORG Unknown =================="
    fi
    ## Set path to TLS certificate
    CA=PEER0_ORG$1_CA
    TLSINFO=(--tlsRootCertFiles "${!CA}")
    PEER_CONN_PARMS=("${PEER_CONN_PARMS[@]}" "${TLSINFO[@]}")
    # shift by one to get to the next organization
    shift
  done
}

verifyResult() {
  if [ $1 -ne 0 ]; then
    fatalln "$2"
  fi
}
