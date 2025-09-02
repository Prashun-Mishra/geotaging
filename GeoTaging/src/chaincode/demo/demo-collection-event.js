/**
 * Demo script for creating a CollectionEvent
 * This simulates a farmer/collector recording a collection event
 */

const sampleCollectionEvent = {
    id: "col-2023-05-15-demo-001",
    timestamp: "2023-05-15T09:30:00+05:30",
    location: {
        latitude: 32.2432,
        longitude: 77.1892,
        altitude: 1850,
        accuracy: 5,
        locationName: "Kullu Valley, Himachal Pradesh"
    },
    collector: {
        id: "col-123",
        name: "Ramesh Kumar",
        organizationId: "org-hhc-001",
        contactInfo: "+91 9876543210"
    },
    herb: {
        type: "Ashwagandha",
        scientificName: "Withania somnifera",
        variety: "Nagori",
        plantPart: "root"
    },
    quantity: {
        value: 12.5,
        unit: "kg"
    },
    batchId: "batch-ash-demo-001",
    environmentalConditions: {
        weather: "Sunny",
        temperature: 25,
        humidity: 45,
        soilType: "Sandy loam",
        soilPH: 6.8
    },
    images: [
        {
            id: "img-demo-001",
            url: "https://storage.geotaging.org/images/collection/img-demo-001.jpg",
            timestamp: "2023-05-15T09:32:15+05:30",
            type: "plant",
            description: "Ashwagandha plants before harvesting"
        },
        {
            id: "img-demo-002",
            url: "https://storage.geotaging.org/images/collection/img-demo-002.jpg",
            timestamp: "2023-05-15T09:45:30+05:30",
            type: "harvested",
            description: "Harvested Ashwagandha roots"
        }
    ],
    notes: "Demo collection event - Healthy plants with good root development. Harvested from 3-year-old plants.",
    version: "1.0"
};

/**
 * Function to simulate creating a collection event via chaincode
 * In a real implementation, this would be called via Fabric SDK
 */
function simulateCreateCollectionEvent() {
    console.log('=== DEMO: Creating Collection Event ===');
    console.log('Collector:', sampleCollectionEvent.collector.name);
    console.log('Location:', sampleCollectionEvent.location.locationName);
    console.log('GPS Coordinates:', `${sampleCollectionEvent.location.latitude}, ${sampleCollectionEvent.location.longitude}`);
    console.log('GPS Accuracy:', `${sampleCollectionEvent.location.accuracy} meters`);
    console.log('Herb Type:', sampleCollectionEvent.herb.type);
    console.log('Scientific Name:', sampleCollectionEvent.herb.scientificName);
    console.log('Plant Part:', sampleCollectionEvent.herb.plantPart);
    console.log('Quantity:', `${sampleCollectionEvent.quantity.value} ${sampleCollectionEvent.quantity.unit}`);
    console.log('Batch ID:', sampleCollectionEvent.batchId);
    console.log('Weather:', sampleCollectionEvent.environmentalConditions.weather);
    console.log('Temperature:', `${sampleCollectionEvent.environmentalConditions.temperature}°C`);
    console.log('Soil Type:', sampleCollectionEvent.environmentalConditions.soilType);
    console.log('Images:', sampleCollectionEvent.images.length, 'photos attached');
    console.log('Notes:', sampleCollectionEvent.notes);
    
    console.log('\n=== Chaincode Function Call ===');
    console.log('Function: CreateCollectionEvent');
    console.log('Parameters:', JSON.stringify(sampleCollectionEvent, null, 2));
    
    console.log('\n=== Expected Result ===');
    console.log('✅ Collection event recorded on blockchain');
    console.log('✅ Batch tracking initiated');
    console.log('✅ GPS coordinates validated (accuracy ≤ 10m)');
    console.log('✅ Ready for next step: Processing');
    
    return sampleCollectionEvent;
}

/**
 * Function to demonstrate validation rules
 */
function demonstrateValidation() {
    console.log('\n=== DEMO: Validation Rules ===');
    
    // Test GPS accuracy validation
    const poorAccuracyEvent = { ...sampleCollectionEvent };
    poorAccuracyEvent.location.accuracy = 15;
    
    console.log('❌ Testing poor GPS accuracy (15m):');
    console.log('Expected: Error - "GPS accuracy must be 10 meters or better"');
    
    // Test missing required fields
    console.log('\n❌ Testing missing required fields:');
    console.log('Expected: Error - "Missing required fields for Collection Event"');
    
    // Test valid event
    console.log('\n✅ Testing valid collection event:');
    console.log('Expected: Success - Event stored on blockchain');
}

// Run the demo
if (require.main === module) {
    console.log('🌿 GeoTagging Blockchain - Collection Event Demo\n');
    
    const collectionEvent = simulateCreateCollectionEvent();
    demonstrateValidation();
    
    console.log('\n=== Next Steps ===');
    console.log('1. Deploy chaincode to Hyperledger Fabric network');
    console.log('2. Use Fabric SDK to invoke CreateCollectionEvent function');
    console.log('3. Verify transaction in blockchain explorer');
    console.log('4. Query batch provenance to see the collection event');
}

module.exports = {
    sampleCollectionEvent,
    simulateCreateCollectionEvent,
    demonstrateValidation
};
