#!/bin/bash

function one_line_pem {
    echo "`awk 'NF {sub(/\\n/, ""); printf "%s\\\\\\\n",$0;}' $1`"
}

function json_ccp {
    local PP=$(one_line_pem $4)
    local CP=$(one_line_pem $5)
    sed -e "s/\${ORG}/$1/" \
        -e "s/\${P0PORT}/$2/" \
        -e "s/\${P1PORT}/$3/" \
        -e "s#\${PEERPEM}#$PP#" \
        -e "s#\${CAPEM}#$CP#" \
        ccp-template.json
}

function yaml_ccp {
    local PP=$(one_line_pem $4)
    local CP=$(one_line_pem $5)
    sed -e "s/\${ORG}/$1/" \
        -e "s/\${P0PORT}/$2/" \
        -e "s/\${P1PORT}/$3/" \
        -e "s#\${PEERPEM}#$PP#" \
        -e "s#\${CAPEM}#$CP#" \
        ccp-template.yaml | sed -e $'s/\\\\n/\\\n          /g'
}

ORG=collector
P0PORT=7051
P1PORT=7052
PEERPEM=crypto-config/peerOrganizations/collector.geotaging.org/tlsca/tlsca.collector.geotaging.org-cert.pem
CAPEM=crypto-config/peerOrganizations/collector.geotaging.org/ca/ca.collector.geotaging.org-cert.pem

echo "$(json_ccp $ORG $P0PORT $P1PORT $PEERPEM $CAPEM)" > crypto-config/peerOrganizations/collector.geotaging.org/connection-collector.json
echo "$(yaml_ccp $ORG $P0PORT $P1PORT $PEERPEM $CAPEM)" > crypto-config/peerOrganizations/collector.geotaging.org/connection-collector.yaml

ORG=processor
P0PORT=9051
P1PORT=9052
PEERPEM=crypto-config/peerOrganizations/processor.geotaging.org/tlsca/tlsca.processor.geotaging.org-cert.pem
CAPEM=crypto-config/peerOrganizations/processor.geotaging.org/ca/ca.processor.geotaging.org-cert.pem

echo "$(json_ccp $ORG $P0PORT $P1PORT $PEERPEM $CAPEM)" > crypto-config/peerOrganizations/processor.geotaging.org/connection-processor.json
echo "$(yaml_ccp $ORG $P0PORT $P1PORT $PEERPEM $CAPEM)" > crypto-config/peerOrganizations/processor.geotaging.org/connection-processor.yaml
