import functions_framework
import logging
from datetime import datetime
from google.cloud import logging as cloud_logging

# Initialize Cloud Logging
log_client = cloud_logging.Client()
log_client.setup_logging()
logger = logging.getLogger(__name__)


@functions_framework.http
def process_data(request):
    """
    HTTP Cloud Function for data processing.
    
    Args:
        request (flask.Request): The request object.
    
    Returns:
        flask.Response: JSON response with processing status
    """
    try:
        # Get request data
        request_json = request.get_json(silent=True)
        request_args = request.args
        
        logger.info(f"Processing request: {request.method}")
        
        if request.method == 'POST':
            if request_json and 'data' in request_json:
                data = request_json['data']
                logger.info(f"Processing data: {data}")
                
                # Process data here
                result = {
                    'status': 'success',
                    'message': 'Data processed successfully',
                    'data': data,
                    'timestamp': datetime.utcnow().isoformat()
                }
                return result, 200
            else:
                return {'error': 'Missing data in request'}, 400
        
        elif request.method == 'GET':
            return {
                'status': 'ready',
                'service': 'data-processor',
                'timestamp': datetime.utcnow().isoformat()
            }, 200
        
        else:
            return {'error': 'Method not allowed'}, 405
    
    except Exception as e:
        logger.error(f"Error processing request: {str(e)}")
        return {'error': str(e)}, 500


@functions_framework.cloud_event
def process_pubsub_message(cloud_event):
    """
    Background Cloud Function triggered from a Pub/Sub topic.
    
    Args:
        cloud_event (google.cloud.functions.CloudEvent): Cloud Functions event.
    """
    import base64
    
    try:
        # Decode Pub/Sub message
        pubsub_message = base64.b64decode(cloud_event.data["message"]["data"]).decode()
        logger.info(f"Received Pub/Sub message: {pubsub_message}")
        
        # Process message
        process_message(pubsub_message)
        
    except Exception as e:
        logger.error(f"Error processing Pub/Sub message: {str(e)}")


def process_message(message):
    """
    Process a Pub/Sub message.
    
    Args:
        message (str): The message to process
    """
    logger.info(f"Processing message: {message}")
    # Implement your business logic here
    pass
