# FHIR-Style Resource Definitions

This document defines the core resources for the GeoTagging blockchain system, following FHIR-inspired design principles. These resources represent the key entities and events in the medicinal herb supply chain.

## Core Resources

### 1. CollectionEvent

Represents the harvesting or collection of raw materials (herbs) from a specific location.

**Key Attributes:**
- **id**: Unique identifier for the collection event
- **timestamp**: Date and time when collection occurred
- **location**: Geographic coordinates (latitude, longitude, altitude)
- **collector**: Information about the person who collected the material
- **herb**: Type of herb collected (e.g., Ashwagandha)
- **quantity**: Amount collected with unit of measurement
- **batchId**: Identifier for the batch of collected material
- **environmentalConditions**: Weather, soil conditions, etc.
- **images**: References to photos taken during collection
- **notes**: Additional information about the collection

### 2. ProcessingStep

Represents a transformation or handling step in the supply chain.

**Key Attributes:**
- **id**: Unique identifier for the processing step
- **timestamp**: Date and time when processing occurred
- **processorId**: Identifier for the processor/facility
- **inputBatchIds**: References to input batches used
- **outputBatchId**: Identifier for the resulting batch
- **processType**: Type of processing (e.g., drying, extraction, packaging)
- **parameters**: Specific processing parameters (temperature, duration, etc.)
- **location**: Geographic coordinates of the processing facility
- **operator**: Person responsible for the processing step
- **qualityChecks**: Any quality checks performed during processing
- **notes**: Additional information about the processing

### 3. QualityTest

Represents laboratory testing or quality assessment of a batch.

**Key Attributes:**
- **id**: Unique identifier for the quality test
- **timestamp**: Date and time when testing occurred
- **batchId**: Reference to the batch being tested
- **labId**: Identifier for the testing laboratory
- **testType**: Type of test performed (e.g., chemical analysis, microbial testing)
- **parameters**: Test parameters and methods used
- **results**: Test results with units and reference ranges
- **status**: Status of the test (e.g., passed, failed, pending)
- **certifications**: Any certifications or standards applied
- **analyst**: Person who performed the test
- **notes**: Additional information about the testing

### 4. Provenance

Represents the complete history and chain of custody for a batch.

**Key Attributes:**
- **id**: Unique identifier for the provenance record
- **batchId**: Reference to the batch being tracked
- **events**: Ordered list of events (collection, processing, testing) with timestamps
- **currentStatus**: Current status of the batch
- **currentLocation**: Current geographic location of the batch
- **custodian**: Current custodian of the batch
- **certifications**: Any certifications or standards met by the batch
- **verificationStatus**: Verification status of the provenance information

## Relationships Between Resources

- **CollectionEvent** → **ProcessingStep**: Raw materials from collection events are inputs to processing steps
- **ProcessingStep** → **ProcessingStep**: Output from one processing step can be input to another
- **ProcessingStep** → **QualityTest**: Processed batches undergo quality testing
- **Provenance** aggregates all events related to a specific batch

## Extensions

The resource definitions can be extended with additional attributes as needed for specific use cases or herb types. Extensions should follow the same structure and naming conventions as the core attributes.

## Versioning

All resources include versioning information to track changes over time. When a resource is updated, a new version is created while maintaining the history of previous versions.