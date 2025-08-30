# Privacy Rules and Access Control Policies

This document defines the privacy rules and access control policies for the GeoTagging blockchain network, ensuring data is shared appropriately while protecting sensitive information.

## Data Classification

Data within the system is classified into the following categories:

1. **Public Data** - Available to all network participants and consumers
   - Basic provenance information
   - Batch identifiers
   - Geographic regions of origin
   - Processing types
   - Quality certification status

2. **Organization-Specific Data** - Available only to specific organizations
   - Detailed collection information (Collector Organization)
   - Processing parameters (Processor Organization)
   - Test methodologies and detailed results (Testing Organization)
   - Compliance reports (Regulatory Organization)

3. **Sensitive Data** - Available only to the data owner and authorized parties
   - Exact collection coordinates
   - Collector personal information
   - Proprietary processing methods
   - Detailed financial information

## Access Control Mechanisms

### Channel Configuration

The network will use multiple channels to segregate data:

1. **Main Channel** - All organizations participate, contains public data
2. **Collection Channel** - Collector and Regulatory organizations
3. **Processing Channel** - Processor and Regulatory organizations
4. **Testing Channel** - Testing and Regulatory organizations

### Private Data Collections

Private data collections will be used for sensitive data:

1. **Collector-Private** - Visible only to specific collectors and authorized regulators
2. **Processor-Private** - Visible only to specific processors and authorized regulators
3. **Testing-Private** - Visible only to specific testing labs and authorized regulators

### Attribute-Based Access Control

Fine-grained access control will be implemented using:

1. **Organization MSP** - Base level access control by organization
2. **Role Attributes** - Attributes in certificates defining user roles
3. **Custom Logic** - Chaincode-level access control for specific operations

## Data Sharing Rules

### Collection Events

- **Public**: Herb type, batch ID, collection date (month/year), general region
- **Organization-Specific**: Precise collection date, specific location (district level)
- **Sensitive**: Exact coordinates, collector personal details, specific collection methods

### Processing Steps

- **Public**: Process type, input/output batch IDs, processing date, facility certifications
- **Organization-Specific**: Specific parameters used, quality checks performed
- **Sensitive**: Proprietary processing methods, detailed parameters, operator details

### Quality Tests

- **Public**: Test types performed, pass/fail status, certification status
- **Organization-Specific**: Specific test results, reference ranges
- **Sensitive**: Detailed methodologies, raw test data, analyst information

## Consent Management

1. **Data Owner Consent** - Data owners must consent to sharing sensitive data
2. **Purpose Limitation** - Data access is limited to specified purposes
3. **Access Revocation** - Ability to revoke access to previously shared data

## Regulatory Access

Regulatory authorities may be granted temporary access to sensitive data for:

1. Quality audits
2. Compliance verification
3. Investigation of reported issues
4. Certification processes

Such access will be:
- Time-limited
- Purpose-specific
- Logged in the blockchain
- Require multi-party approval

## Consumer Access

Consumers will have access to:

1. Basic provenance information via QR codes
2. Certification status and verification
3. General geographic origin information
4. Processing and testing summaries

## Audit and Compliance

1. All data access will be logged on the blockchain
2. Regular privacy audits will be conducted
3. Compliance with relevant data protection regulations will be maintained
4. Privacy impact assessments for major system changes