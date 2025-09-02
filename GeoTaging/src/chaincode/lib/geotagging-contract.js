const { Contract, Context } = require('fabric-contract-api');
const crypto = require('crypto');

class GeoTaggingContract extends Contract {

    constructor() {
        super('GeoTaggingContract');
    }

    // Initialize the ledger
    async initLedger(ctx) {
        console.info('============= START : Initialize Ledger ===========');
        console.info('============= END : Initialize Ledger ===========');
    }

    // Create Collection Event
    async CreateCollectionEvent(ctx, collectionEventString) {
        console.info('============= START : Create Collection Event ===========');
        
        const collectionEvent = JSON.parse(collectionEventString);
        
        // Validate required fields
        if (!collectionEvent.id || !collectionEvent.timestamp || !collectionEvent.location || 
            !collectionEvent.collector || !collectionEvent.herb || !collectionEvent.quantity || 
            !collectionEvent.batchId) {
            throw new Error('Missing required fields for Collection Event');
        }

        // Validate GPS accuracy (must be <= 10 meters)
        if (collectionEvent.location.accuracy > 10) {
            throw new Error('GPS accuracy must be 10 meters or better');
        }

        // Add metadata
        collectionEvent.docType = 'collectionEvent';
        collectionEvent.createdBy = ctx.clientIdentity.getID();
        collectionEvent.createdAt = new Date().toISOString();
        collectionEvent.updatedAt = collectionEvent.createdAt;

        // Store on ledger
        await ctx.stub.putState(collectionEvent.id, Buffer.from(JSON.stringify(collectionEvent)));
        
        // Create composite key for batch queries
        const batchKey = ctx.stub.createCompositeKey('batch~event', [collectionEvent.batchId, collectionEvent.id]);
        await ctx.stub.putState(batchKey, Buffer.from('\u0000'));

        console.info('============= END : Create Collection Event ===========');
        return JSON.stringify(collectionEvent);
    }

    // Create Processing Step
    async CreateProcessingStep(ctx, processingStepString) {
        console.info('============= START : Create Processing Step ===========');
        
        const processingStep = JSON.parse(processingStepString);
        
        // Validate required fields
        if (!processingStep.id || !processingStep.timestamp || !processingStep.processorId || 
            !processingStep.inputBatchIds || !processingStep.outputBatchId || !processingStep.processType) {
            throw new Error('Missing required fields for Processing Step');
        }

        // Validate input batches exist
        for (const batchId of processingStep.inputBatchIds) {
            const batchExists = await this._batchExists(ctx, batchId);
            if (!batchExists) {
                throw new Error(`Input batch ${batchId} does not exist`);
            }
        }

        // Add metadata
        processingStep.docType = 'processingStep';
        processingStep.createdBy = ctx.clientIdentity.getID();
        processingStep.createdAt = new Date().toISOString();
        processingStep.updatedAt = processingStep.createdAt;

        // Store on ledger
        await ctx.stub.putState(processingStep.id, Buffer.from(JSON.stringify(processingStep)));
        
        // Create composite keys for batch queries
        const outputBatchKey = ctx.stub.createCompositeKey('batch~event', [processingStep.outputBatchId, processingStep.id]);
        await ctx.stub.putState(outputBatchKey, Buffer.from('\u0000'));

        console.info('============= END : Create Processing Step ===========');
        return JSON.stringify(processingStep);
    }

    // Add Processing Step (simplified version for collection events)
    async AddProcessingStep(ctx, addProcessingStepString) {
        console.info('============= START : Add Processing Step ===========');
        
        const addProcessingData = JSON.parse(addProcessingStepString);
        const { collectionEventId, step } = addProcessingData;
        
        // Validate required fields
        if (!collectionEventId || !step || !step.id || !step.type || !step.timestamp) {
            throw new Error('Missing required fields for AddProcessingStep');
        }

        // Check if collection event exists
        const eventBytes = await ctx.stub.getState(collectionEventId);
        if (!eventBytes || eventBytes.length === 0) {
            throw new Error(`Collection Event ${collectionEventId} does not exist`);
        }

        const collectionEvent = JSON.parse(eventBytes.toString());
        
        // Initialize processing steps array if it doesn't exist
        if (!collectionEvent.processingSteps) {
            collectionEvent.processingSteps = [];
        }

        // Add metadata to the step
        step.createdBy = ctx.clientIdentity.getID();
        step.createdAt = new Date().toISOString();

        // Add the processing step to the collection event
        collectionEvent.processingSteps.push(step);
        collectionEvent.updatedAt = new Date().toISOString();

        // Update the collection event on ledger
        await ctx.stub.putState(collectionEventId, Buffer.from(JSON.stringify(collectionEvent)));

        console.info('============= END : Add Processing Step ===========');
        return JSON.stringify({ message: 'Processing step added successfully', step: step });
    }

    // Record Quality Test
    async RecordQualityTest(ctx, qualityTestString) {
        console.info('============= START : Record Quality Test ===========');
        
        const qualityTest = JSON.parse(qualityTestString);
        
        // Validate required fields
        if (!qualityTest.id || !qualityTest.timestamp || !qualityTest.batchId || 
            !qualityTest.labId || !qualityTest.testType || !qualityTest.results) {
            throw new Error('Missing required fields for Quality Test');
        }

        // Validate batch exists
        const batchExists = await this._batchExists(ctx, qualityTest.batchId);
        if (!batchExists) {
            throw new Error(`Batch ${qualityTest.batchId} does not exist`);
        }

        // Add metadata
        qualityTest.docType = 'qualityTest';
        qualityTest.createdBy = ctx.clientIdentity.getID();
        qualityTest.createdAt = new Date().toISOString();
        qualityTest.updatedAt = qualityTest.createdAt;

        // Store on ledger
        await ctx.stub.putState(qualityTest.id, Buffer.from(JSON.stringify(qualityTest)));
        
        // Create composite key for batch queries
        const batchKey = ctx.stub.createCompositeKey('batch~event', [qualityTest.batchId, qualityTest.id]);
        await ctx.stub.putState(batchKey, Buffer.from('\u0000'));

        console.info('============= END : Record Quality Test ===========');
        return JSON.stringify(qualityTest);
    }

    // Generate Batch QR Code
    async GenerateBatchQR(ctx, batchId) {
        console.info('============= START : Generate Batch QR ===========');
        
        if (!batchId) {
            throw new Error('Batch ID is required');
        }

        // Validate batch exists
        const batchExists = await this._batchExists(ctx, batchId);
        if (!batchExists) {
            throw new Error(`Batch ${batchId} does not exist`);
        }

        // Generate QR code data
        const qrData = {
            batchId: batchId,
            verificationUrl: `https://verify.geotaging.org/batch/${batchId}`,
            timestamp: new Date().toISOString(),
            hash: crypto.createHash('sha256').update(batchId + new Date().toISOString()).digest('hex')
        };

        // Store QR code record
        const qrId = `qr-${batchId}`;
        const qrRecord = {
            id: qrId,
            batchId: batchId,
            qrData: qrData,
            docType: 'qrCode',
            createdBy: ctx.clientIdentity.getID(),
            createdAt: new Date().toISOString()
        };

        await ctx.stub.putState(qrId, Buffer.from(JSON.stringify(qrRecord)));

        console.info('============= END : Generate Batch QR ===========');
        return JSON.stringify(qrData);
    }

    // Query batch provenance
    async QueryBatchProvenance(ctx, batchId) {
        console.info('============= START : Query Batch Provenance ===========');
        
        if (!batchId) {
            throw new Error('Batch ID is required');
        }

        const provenance = {
            batchId: batchId,
            events: [],
            timestamp: new Date().toISOString()
        };

        // Get all events for this batch
        const iterator = await ctx.stub.getStateByPartialCompositeKey('batch~event', [batchId]);
        let result = await iterator.next();

        while (!result.done) {
            const compositeKey = result.value.key;
            const splitKey = ctx.stub.splitCompositeKey(compositeKey);
            const eventId = splitKey.attributes[1];
            
            // Get the actual event data
            const eventBytes = await ctx.stub.getState(eventId);
            if (eventBytes && eventBytes.length > 0) {
                const event = JSON.parse(eventBytes.toString());
                provenance.events.push(event);
            }
            
            result = await iterator.next();
        }

        // Sort events by timestamp
        provenance.events.sort((a, b) => new Date(a.timestamp) - new Date(b.timestamp));

        console.info('============= END : Query Batch Provenance ===========');
        return JSON.stringify(provenance);
    }

    // Query all collection events
    async QueryAllCollectionEvents(ctx) {
        return await this._queryByDocType(ctx, 'collectionEvent');
    }

    // Query specific collection event by ID
    async QueryCollectionEvent(ctx, eventId) {
        console.info('============= START : Query Collection Event ===========');
        
        if (!eventId) {
            throw new Error('Event ID is required');
        }

        const eventBytes = await ctx.stub.getState(eventId);
        if (!eventBytes || eventBytes.length === 0) {
            throw new Error(`Collection Event ${eventId} does not exist`);
        }

        const event = JSON.parse(eventBytes.toString());
        
        // Verify it's a collection event
        if (event.docType !== 'collectionEvent') {
            throw new Error(`${eventId} is not a collection event`);
        }

        console.info('============= END : Query Collection Event ===========');
        return JSON.stringify(event);
    }

    // Query all processing steps
    async QueryAllProcessingSteps(ctx) {
        return await this._queryByDocType(ctx, 'processingStep');
    }

    // Query all quality tests
    async QueryAllQualityTests(ctx) {
        return await this._queryByDocType(ctx, 'qualityTest');
    }

    // Get event by ID
    async GetEvent(ctx, eventId) {
        const eventBytes = await ctx.stub.getState(eventId);
        if (!eventBytes || eventBytes.length === 0) {
            throw new Error(`Event ${eventId} does not exist`);
        }
        return eventBytes.toString();
    }

    // Helper function to check if batch exists
    async _batchExists(ctx, batchId) {
        const iterator = await ctx.stub.getStateByPartialCompositeKey('batch~event', [batchId]);
        const result = await iterator.next();
        return !result.done;
    }

    // Helper function to query by document type
    async _queryByDocType(ctx, docType) {
        const queryString = {
            selector: {
                docType: docType
            }
        };

        const iterator = await ctx.stub.getQueryResult(JSON.stringify(queryString));
        const results = [];

        let result = await iterator.next();
        while (!result.done) {
            const record = JSON.parse(result.value.value.toString());
            results.push(record);
            result = await iterator.next();
        }

        return JSON.stringify(results);
    }
}

module.exports = GeoTaggingContract;
