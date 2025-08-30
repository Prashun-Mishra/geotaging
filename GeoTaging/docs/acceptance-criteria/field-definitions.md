# Acceptance Criteria and Field Definitions

This document defines the acceptance criteria for the GeoTagging blockchain system, including required fields for each resource type and validation rules.

## General Acceptance Criteria

1. All mandatory fields must be present and valid for each resource type
2. Geolocation data must be accurate within 10 meters
3. Timestamps must be in ISO 8601 format with timezone information
4. All IDs must be unique within their respective domains
5. Images must be properly geotagged and timestamped
6. All data must be validated before being committed to the blockchain
7. System must function in offline mode for collection events
8. Data synchronization must occur when connectivity is restored
9. QR codes must link to valid and accurate provenance information

## Resource-Specific Field Definitions

### 1. CollectionEvent

| Field | Type | Required | Description | Validation Rules |
|-------|------|----------|-------------|------------------|
| id | String | Yes | Unique identifier | UUID format |
| timestamp | DateTime | Yes | Collection date/time | ISO 8601 format, not future date |
| location.latitude | Number | Yes | Latitude coordinate | Between -90 and 90 |
| location.longitude | Number | Yes | Longitude coordinate | Between -180 and 180 |
| location.altitude | Number | No | Altitude in meters | Numeric value |
| location.accuracy | Number | Yes | GPS accuracy in meters | ≤ 10 meters for acceptance |
| location.locationName | String | No | Human-readable location | Text, max 100 chars |
| collector.id | String | Yes | Collector identifier | Registered in system |
| collector.name | String | Yes | Collector name | Text, max 100 chars |
| collector.organizationId | String | Yes | Organization identifier | Registered in system |
| herb.type | String | Yes | Herb type | From approved list |
| herb.scientificName | String | Yes | Scientific name | Valid botanical name |
| herb.plantPart | String | Yes | Plant part collected | From approved list |
| quantity.value | Number | Yes | Amount collected | Positive number |
| quantity.unit | String | Yes | Unit of measurement | From approved list |
| batchId | String | Yes | Batch identifier | Unique within organization |
| environmentalConditions | Object | No | Weather, soil conditions | At least one condition |
| images | Array | Yes | Photo references | At least one image |
| notes | String | No | Additional information | Text, max 500 chars |

### 2. ProcessingStep

| Field | Type | Required | Description | Validation Rules |
|-------|------|----------|-------------|------------------|
| id | String | Yes | Unique identifier | UUID format |
| timestamp | DateTime | Yes | Processing date/time | ISO 8601 format, not future date |
| processorId | String | Yes | Processor identifier | Registered in system |
| processorInfo.name | String | Yes | Facility name | Text, max 100 chars |
| processorInfo.location | Object | Yes | Facility location | Valid coordinates |
| processorInfo.certifications | Array | No | Certifications | From approved list |
| inputBatchIds | Array | Yes | Input batch IDs | At least one valid batch ID |
| outputBatchId | String | Yes | Output batch ID | Unique within organization |
| processType | String | Yes | Type of processing | From approved list |
| parameters | Object | Yes | Processing parameters | At least one parameter |
| operator.id | String | Yes | Operator identifier | Registered in system |
| operator.name | String | Yes | Operator name | Text, max 100 chars |
| qualityChecks | Array | No | In-process checks | Valid format if present |
| images | Array | No | Photo references | Valid format if present |
| notes | String | No | Additional information | Text, max 500 chars |

### 3. QualityTest

| Field | Type | Required | Description | Validation Rules |
|-------|------|----------|-------------|------------------|
| id | String | Yes | Unique identifier | UUID format |
| timestamp | DateTime | Yes | Testing date/time | ISO 8601 format, not future date |
| batchId | String | Yes | Batch identifier | Valid batch ID in system |
| labId | String | Yes | Laboratory identifier | Registered in system |
| labInfo.name | String | Yes | Laboratory name | Text, max 100 chars |
| labInfo.location | Object | Yes | Laboratory location | Valid coordinates |
| labInfo.certifications | Array | Yes | Lab certifications | At least one certification |
| testType | String | Yes | Type of test | From approved list |
| parameters | Object | Yes | Test parameters | At least one parameter |
| results | Array | Yes | Test results | At least one result |
| results[].parameter | String | Yes | Parameter tested | Text, max 100 chars |
| results[].value | Number/String | Yes | Measured value | Valid format for parameter |
| results[].unit | String | Yes | Unit of measurement | Valid for parameter |
| results[].referenceRange | Object | Yes | Reference range | Min/max or description |
| results[].status | String | Yes | Result status | Pass/Fail/Inconclusive |
| status | String | Yes | Overall test status | Pass/Fail/Pending |
| certifications | Array | No | Test certifications | From approved list |
| analyst.id | String | Yes | Analyst identifier | Registered in system |
| analyst.name | String | Yes | Analyst name | Text, max 100 chars |
| attachments | Array | No | Test reports, etc. | Valid format if present |
| notes | String | No | Additional information | Text, max 500 chars |

### 4. Provenance

| Field | Type | Required | Description | Validation Rules |
|-------|------|----------|-------------|------------------|
| id | String | Yes | Unique identifier | UUID format |
| batchId | String | Yes | Batch identifier | Valid batch ID in system |
| events | Array | Yes | Event history | At least one event |
| events[].eventId | String | Yes | Event identifier | Valid event ID in system |
| events[].eventType | String | Yes | Type of event | From approved list |
| events[].timestamp | DateTime | Yes | Event date/time | ISO 8601 format |
| events[].resourceId | String | Yes | Resource reference | Valid resource ID |
| currentStatus | String | Yes | Current batch status | From approved list |
| currentLocation | Object | No | Current location | Valid if present |
| custodian | Object | Yes | Current custodian | Valid organization |
| certifications | Array | No | Batch certifications | Valid if present |
| verificationStatus | String | Yes | Verification status | Verified/Unverified/Partial |

## Pilot Participant Acceptance

The following participants have signed off on these field definitions and acceptance criteria:

1. **Himalayan Herb Cooperative (HHC)** - Collector Organization
   - Acceptance Date: 2023-06-15
   - Representative: Rajesh Sharma, President

2. **Ayurvedic Extracts Ltd. (AEL)** - Processor Organization
   - Acceptance Date: 2023-06-18
   - Representative: Priya Patel, Operations Director

3. **Quality Assurance Laboratories (QAL)** - Testing Organization
   - Acceptance Date: 2023-06-20
   - Representative: Dr. Amit Singh, Laboratory Director

4. **Medicinal Plant Board (MPB)** - Regulatory Organization
   - Acceptance Date: 2023-06-22
   - Representative: Dr. Meena Gupta, Chief Regulatory Officer