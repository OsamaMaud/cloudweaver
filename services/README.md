# Services Directory

Application services deployed across AWS, GCP, and Azure cloud providers.

## Service Structure

Each service follows a standard structure:

```
services/{service-name}/
├── src/                    # Source code
├── tests/                  # Test suite
├── Dockerfile              # Container definition
├── package.json / requirements.txt / .csproj  # Dependencies
└── README.md              # Service documentation
```

## Available Services

### AWS Services
- **aws-api/** — REST API hosted on AWS Lambda/ECS

### GCP Services
- **gcp-functions/** — Serverless functions (data-processor, event-handler)
- **gcp-cloud-run/** — Containerized services (api-service, worker-service)

### Azure Services
- **azure-functions/** — HTTP and timer-triggered functions

### Shared Libraries
- **shared/auth/** — Authentication utilities (JWT, OAuth)
- **shared/database/** — Database connectors (PostgreSQL, Firestore, Cosmos DB)
- **shared/utils/** — Common utilities (logging, metrics, config)

## Development

```bash
# Install dependencies
npm install
# or
pip install -r requirements.txt

# Run locally
npm run dev
# or
python -m app

# Run tests
npm test
# or
pytest

# Build Docker image
docker build -t service-name:latest .

# Run container
docker run -p 3000:3000 service-name:latest
```

## Deployment

Services are deployed via:
- GitHub Actions CI/CD workflows
- Container registries (ECR, GCR, ACR)
- Cloud-specific orchestration (ECS, Cloud Run, App Service)
