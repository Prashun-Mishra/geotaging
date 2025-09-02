const { expect } = require('chai');
const { Context } = require('fabric-contract-api');
const { ChaincodeStub, ClientIdentity } = require('fabric-shim');
const GeoTaggingContract = require('../lib/geotagging-contract');

describe('GeoTaggingContract', () => {
    let contract;
    let ctx;
    let stub;
    let clientIdentity;

    beforeEach(() => {
        contract = new GeoTaggingContract();
        ctx = new Context();
        stub = new ChaincodeStub();
        clientIdentity = new ClientIdentity();
        
        ctx.stub = stub;
        ctx.clientIdentity = clientIdentity;
        
        // Mock client identity
        clientIdentity.getID = () => 'test-user';
    });

    describe('CreateCollectionEvent', () => {
        it('should create a collection event successfully', async () => {
            const collectionEvent = {
                id: 'col-test-001',
                timestamp: '2023-05-15T09:30:00+05:30',
                location: {
                    latitude: 32.2432,
                    longitude: 77.1892,
                    accuracy: 5
                },
                collector: {
                    id: 'col-123',
                    name: 'Test Collector'
                },
                herb: {
                    type: 'Ashwagandha',
                    plantPart: 'root'
                },
                quantity: {
                    value: 10.5,
                    unit: 'kg'
                },
                batchId: 'batch-test-001'
            };

            stub.putState = async (key, value) => {
                expect(key).to.be.oneOf(['col-test-001', 'batch~event\u0000batch-test-001\u0000col-test-001\u0000']);
            };
            
            stub.createCompositeKey = (objectType, attributes) => {
                return `${objectType}\u0000${attributes.join('\u0000')}\u0000`;
            };

            const result = await contract.CreateCollectionEvent(ctx, JSON.stringify(collectionEvent));
            const resultObj = JSON.parse(result);
            
            expect(resultObj.id).to.equal('col-test-001');
            expect(resultObj.docType).to.equal('collectionEvent');
            expect(resultObj.createdBy).to.equal('test-user');
        });

        it('should reject collection event with poor GPS accuracy', async () => {
            const collectionEvent = {
                id: 'col-test-002',
                timestamp: '2023-05-15T09:30:00+05:30',
                location: {
                    latitude: 32.2432,
                    longitude: 77.1892,
                    accuracy: 15 // Poor accuracy
                },
                collector: {
                    id: 'col-123',
                    name: 'Test Collector'
                },
                herb: {
                    type: 'Ashwagandha',
                    plantPart: 'root'
                },
                quantity: {
                    value: 10.5,
                    unit: 'kg'
                },
                batchId: 'batch-test-001'
            };

            try {
                await contract.CreateCollectionEvent(ctx, JSON.stringify(collectionEvent));
                expect.fail('Should have thrown an error');
            } catch (error) {
                expect(error.message).to.include('GPS accuracy must be 10 meters or better');
            }
        });
    });

    describe('CreateProcessingStep', () => {
        it('should create a processing step successfully', async () => {
            const processingStep = {
                id: 'proc-test-001',
                timestamp: '2023-05-20T10:00:00+05:30',
                processorId: 'proc-001',
                inputBatchIds: ['batch-test-001'],
                outputBatchId: 'batch-proc-001',
                processType: 'drying'
            };

            // Mock batch exists check
            stub.getStateByPartialCompositeKey = async (objectType, attributes) => {
                return {
                    next: async () => ({ done: false, value: { key: 'test-key' } })
                };
            };

            stub.putState = async (key, value) => {
                expect(key).to.be.oneOf(['proc-test-001', 'batch~event\u0000batch-proc-001\u0000proc-test-001\u0000']);
            };
            
            stub.createCompositeKey = (objectType, attributes) => {
                return `${objectType}\u0000${attributes.join('\u0000')}\u0000`;
            };

            const result = await contract.CreateProcessingStep(ctx, JSON.stringify(processingStep));
            const resultObj = JSON.parse(result);
            
            expect(resultObj.id).to.equal('proc-test-001');
            expect(resultObj.docType).to.equal('processingStep');
        });
    });

    describe('GenerateBatchQR', () => {
        it('should generate QR code for existing batch', async () => {
            const batchId = 'batch-test-001';

            // Mock batch exists check
            stub.getStateByPartialCompositeKey = async (objectType, attributes) => {
                return {
                    next: async () => ({ done: false, value: { key: 'test-key' } })
                };
            };

            stub.putState = async (key, value) => {
                expect(key).to.equal(`qr-${batchId}`);
            };

            const result = await contract.GenerateBatchQR(ctx, batchId);
            const qrData = JSON.parse(result);
            
            expect(qrData.batchId).to.equal(batchId);
            expect(qrData.verificationUrl).to.include(batchId);
            expect(qrData.hash).to.be.a('string');
        });

        it('should reject QR generation for non-existent batch', async () => {
            const batchId = 'non-existent-batch';

            // Mock batch does not exist
            stub.getStateByPartialCompositeKey = async (objectType, attributes) => {
                return {
                    next: async () => ({ done: true })
                };
            };

            try {
                await contract.GenerateBatchQR(ctx, batchId);
                expect.fail('Should have thrown an error');
            } catch (error) {
                expect(error.message).to.include('does not exist');
            }
        });
    });

    describe('QueryBatchProvenance', () => {
        it('should return provenance for existing batch', async () => {
            const batchId = 'batch-test-001';
            const mockEvent = {
                id: 'col-test-001',
                timestamp: '2023-05-15T09:30:00+05:30',
                docType: 'collectionEvent'
            };

            // Mock composite key iterator
            stub.getStateByPartialCompositeKey = async (objectType, attributes) => {
                return {
                    next: async () => ({ 
                        done: false, 
                        value: { key: 'batch~event\u0000batch-test-001\u0000col-test-001\u0000' } 
                    })
                };
            };

            stub.splitCompositeKey = (compositeKey) => {
                return {
                    attributes: ['batch-test-001', 'col-test-001']
                };
            };

            stub.getState = async (key) => {
                if (key === 'col-test-001') {
                    return Buffer.from(JSON.stringify(mockEvent));
                }
                return null;
            };

            const result = await contract.QueryBatchProvenance(ctx, batchId);
            const provenance = JSON.parse(result);
            
            expect(provenance.batchId).to.equal(batchId);
            expect(provenance.events).to.be.an('array');
        });
    });
});
