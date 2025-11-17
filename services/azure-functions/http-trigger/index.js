module.exports = async function (context, req) {
    context.log('HTTP trigger function invoked');

    try {
        // Get request data
        const { data } = req.body || {};
        
        if (!data && req.method === 'POST') {
            context.res = {
                status: 400,
                body: {
                    error: 'Missing data in request'
                }
            };
            return;
        }

        // Process based on method
        if (req.method === 'POST') {
            context.log(`Processing data: ${JSON.stringify(data)}`);
            
            context.res = {
                status: 200,
                body: {
                    status: 'processed',
                    data: data,
                    timestamp: new Date().toISOString()
                }
            };
        } else if (req.method === 'GET') {
            context.res = {
                status: 200,
                body: {
                    service: 'cloudweaver-http-trigger',
                    version: '1.0.0',
                    timestamp: new Date().toISOString()
                }
            };
        } else {
            context.res = {
                status: 405,
                body: {
                    error: 'Method not allowed'
                }
            };
        }
    } catch (error) {
        context.log.error(`Error: ${error.message}`);
        
        context.res = {
            status: 500,
            body: {
                error: 'Internal server error',
                message: error.message
            }
        };
    }
};
