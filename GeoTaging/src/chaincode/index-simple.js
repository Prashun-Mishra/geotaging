'use strict';

const { Contract } = require('fabric-contract-api');

class SimpleContract extends Contract {
    async initLedger(ctx) {
        console.log('Simple chaincode initialized');
        return 'OK';
    }

    async query(ctx) {
        console.log('Simple query executed');
        return JSON.stringify({ message: 'Hello from GeoTagging chaincode', timestamp: new Date().toISOString() });
    }
}

module.exports = SimpleContract;
