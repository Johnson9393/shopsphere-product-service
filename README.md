# Product service



![Traffic from DNS to the pod](docs/traffic.svg)

![Infrastructure availability, scale, and failure](docs/platform.svg)

![DevSecOps pipeline](docs/pipeline.svg)


This service listens on port 8001. SQL migration `./main migrate` runs as an Argo CD PreSync job before the new pods. It changes `{env}_products`.

## How to verify this service

1. Open a pull request. Gitleaks, tests, Helm lint, SonarQube, the repository scan, and the image scan must be green. The image is not pushed.
2. Merge to `main`. The pipeline scans again, writes the SBOM, pushes `shopsphere-product-service`, signs it, and updates only `values/dev.yaml`.
3. In Argo CD at `https://argocd.dev.infralabx.space`, the dev application syncs. A column change is migrated, then the pods roll. Check the PreSync job is Complete and the Deployment is Ready.
4. QA, UAT, pre-prod, and prod move only by a pull request in shopsphere-gitops. Prod still needs a person to press Sync.

Account numbers in these pictures are masked. Non-prod ends in 7726. Prod ends in 6823. Management ends in 5105.

Every environment in both accounts has the same shape. ECR images and the private image bucket are copied to `us-west-1` as well as across accounts. The database password, the queue password, and the JWT are created by a Lambda in that account and stored in Secrets Manager. Terraform keeps the secret name. External Secrets mounts the value into the pod. Redis uses IAM authentication and has no stored password. The Lambda rotates those passwords every 7 days. The shop does not accept file uploads, so there is no virus-scanning function.

The product service is the catalog. It stores products, prices, stock, and the image URL. It is a Go service and listens on port 8001.


## Platform path

This is the path from DNS to the pod. The service below is one hop on it.

```mermaid
flowchart TD
  browser[Browser] --> dns[Route 53 shop.env.infralabx.space]
  dns --> cf[CloudFront]
  cf -->|/images/*| s3[Private S3]
  cf -->|/api/*| alb[ALB]
  alb --> ing[Ingress]
  ing --> gw[api-gateway]
  gw --> svc[This service]
  svc --> data[Aurora Redis or Amazon MQ]
```

The platform is highly available in two Availability Zones: two nodes, two pod replicas spread across zones, a PodDisruptionBudget, and a Horizontal Pod Autoscaler up to six replicas. Aurora has a writer and a reader behind RDS Proxy. Pre-prod and prod also replicate Aurora to `us-west-1`. Account numbers in docs are masked. Non-prod ends in `7726`. Prod ends in `6823`. Management ends in `5105`.


## Where it sits

```mermaid
flowchart LR
  browser[Browser] --> cf[CloudFront]
  cf --> alb[ALB]
  alb --> gw[api-gateway]
  gw -->|/api/products| product[product-service:8001]
  product --> proxy[RDS Proxy]
  proxy --> db["Aurora database env_products"]
```

1. The browser calls `https://shop.<env>.infralabx.space/api/products`.
2. CloudFront sends `/api/*` to the ALB. The Ingress sends it to `api-gateway`.
3. The gateway rewrites `/api/products` to `/api/v1/products` and proxies to `product-service` on port 8001.
4. The service reads and writes `{env}_products` through the RDS Proxy. The login is `shopsphere_<env>`.
5. Image files are not in this service. The product row stores an image URL. A URL under `/images/` is served by CloudFront from the private S3 bucket.

## How this service is released

The service repository holds the code, the Dockerfile, and the Helm chart. GitHub Actions is CI only.

1. A pull request runs Gitleaks, tests, Helm lint, a Trivy scan of the repository, and an image build. Trivy scans that image. The image is not pushed.
2. A merge to `main` repeats the image scan, writes a CycloneDX SBOM, pushes one tag, and signs it with Cosign to the dev ECR repository `dev-shopsphere-product-service`.
3. The same workflow updates only `product-service/values/dev.yaml` in [shopsphere-gitops](https://github.com/Johnson9393/shopsphere-gitops). The write uses a short-lived GitHub App token.
4. Argo CD in the dev cluster sees the new tag and syncs. QA, UAT, pre-prod, and prod do not change until a pull request in the GitOps repository copies that tag into the value file for that environment.
5. `@Johnson9393/qa-team` owns the QA and UAT value files. `@Johnson9393/release-team` owns pre-prod and prod. Prod does not sync itself. A person presses Sync in Argo CD.

The chart runs at least two replicas, spreads them across Availability Zones, keeps one pod available during a voluntary disruption, and scales up to six replicas when CPU stays above 70 percent.

Dev, QA, and UAT pull from the non-prod account registry. Pre-prod and prod value files name the registry in the prod account. The platform repository is [shopsphere-infra](https://github.com/Johnson9393/shopsphere-infra).

## Service reference

A RESTful API service for managing product catalog, inventory, and product search built with Go and the Gin framework.

## Features

- Complete CRUD operations for products
- Product search by name and description
- Category-based filtering
- Price range filtering
- Stock management (add, subtract, set)
- Stock availability checking
- Pagination and sorting
- Health check endpoint
- Structured JSON logging
- PostgreSQL database with GORM
- Docker support

## Technology Stack

- **Language**: Go 1.21+
- **Framework**: Gin
- **ORM**: GORM
- **Database**: PostgreSQL 15
- **Logging**: Logrus

## API Endpoints

### Health Check
- `GET /health` - Service health check

### Products

#### List Products
```
GET /api/v1/products
Query Parameters:
  - category: Filter by category
  - is_active: Filter by active status (true/false)
  - min_price: Minimum price filter
  - max_price: Maximum price filter
  - sort_by: Field to sort by (default: created_at)
  - sort_order: asc or desc (default: desc)
  - page: Page number (default: 1)
  - page_size: Items per page (default: 20)
```

#### Get Product by ID
```
GET /api/v1/products/:id
```

#### Create Product
```
POST /api/v1/products
Body:
{
  "name": "Product Name",
  "description": "Product description",
  "price": 99.99,
  "stock": 100,
  "category": "Electronics",
  "image_url": "https://example.com/image.jpg",
  "images": ["https://example.com/image1.jpg", "https://example.com/image2.jpg"],
  "sku": "PROD-001"
}
```

#### Update Product
```
PUT /api/v1/products/:id
Body: (all fields optional)
{
  "name": "Updated Name",
  "price": 89.99,
  "stock": 150,
  "is_active": true
}
```

#### Delete Product
```
DELETE /api/v1/products/:id
```

#### Search Products
```
GET /api/v1/products/search?q=keyword
```

#### Get Products by Category
```
GET /api/v1/products/category/:category
```

#### Get All Categories
```
GET /api/v1/products/categories
```

#### Update Stock
```
PUT /api/v1/products/:id/stock
Body:
{
  "quantity": 10,
  "action": "add|subtract|set"
}
```

#### Check Stock
```
GET /api/v1/products/:id/stock/check?quantity=5
```

## Environment Variables

Create a `.env` file in the service root:

```env
# Server
PORT=8001
GO_ENV=development

# Database
PRODUCT_DB_HOST=localhost
PRODUCT_DB_PORT=5432
PRODUCT_DB_USER=ecommerce_user
PRODUCT_DB_PASSWORD=secure_password_123
PRODUCT_DB_NAME=products

# Logging
LOG_LEVEL=info
```

## Local Development Setup

### Prerequisites
- Go 1.21 or higher
- PostgreSQL 15 or higher
- Make (optional)

### Installation

1. **Clone the repository**
```bash
cd services/product-service
```

2. **Install dependencies**
```bash
go mod download
```

3. **Setup PostgreSQL database**
```bash
createdb products
```

4. **Configure environment variables**
```bash
cp .env.example .env
# Edit .env with your database credentials
```

5. **Run the service**
```bash
go run main.go
```

The service will start on `http://localhost:8001`

### Running with Docker

```bash
# Build image
docker build -t product-service .

# Run container
docker run -p 8001:8001 \
  -e PRODUCT_DB_HOST=host.docker.internal \
  -e PRODUCT_DB_USER=ecommerce_user \
  -e PRODUCT_DB_PASSWORD=secure_password_123 \
  product-service
```

## Database Schema

### Products Table

| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL PRIMARY KEY | Auto-incrementing ID |
| name | VARCHAR(255) | Product name |
| description | TEXT | Product description |
| price | DECIMAL(10,2) | Product price |
| stock | INTEGER | Available quantity |
| category | VARCHAR(100) | Product category |
| image_url | VARCHAR(500) | Main product image |
| images | TEXT[] | Array of image URLs |
| sku | VARCHAR(100) UNIQUE | Stock keeping unit |
| is_active | BOOLEAN | Active status |
| created_at | TIMESTAMP | Creation timestamp |
| updated_at | TIMESTAMP | Last update timestamp |
| deleted_at | TIMESTAMP | Soft delete timestamp |

### Indexes
- `idx_products_category` on `category`
- `idx_products_price` on `price`
- `idx_products_name` on `name`
- `idx_products_is_active` on `is_active`
- `idx_products_sku` on `sku` (unique)

## Sample Data

Run the seed script to populate the database with sample products:

```bash
go run cmd/seed/main.go
```

This will create:
- 20+ sample products across different categories
- Various price ranges
- Different stock levels

## Testing

### Manual Testing with cURL

**Create a product:**
```bash
curl -X POST http://localhost:8001/api/v1/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Wireless Mouse",
    "description": "Ergonomic wireless mouse with 2.4GHz connectivity",
    "price": 29.99,
    "stock": 50,
    "category": "Electronics",
    "sku": "MOUSE-001"
  }'
```

**Get all products:**
```bash
curl http://localhost:8001/api/v1/products
```

**Search products:**
```bash
curl http://localhost:8001/api/v1/products/search?q=mouse
```

**Update stock:**
```bash
curl -X PUT http://localhost:8001/api/v1/products/1/stock \
  -H "Content-Type: application/json" \
  -d '{
    "quantity": 10,
    "action": "subtract"
  }'
```

## Error Handling

The service returns appropriate HTTP status codes:

- `200 OK` - Successful GET, PUT requests
- `201 Created` - Successful POST requests
- `400 Bad Request` - Invalid request data
- `404 Not Found` - Resource not found
- `409 Conflict` - Duplicate SKU
- `500 Internal Server Error` - Server errors

Error responses follow this format:
```json
{
  "error": "Error message here"
}
```

## Logging

The service uses structured JSON logging with the following fields:
- `level`: Log level (info, warn, error)
- `msg`: Log message
- `time`: Timestamp
- Additional contextual fields

Example log entry:
```json
{
  "level": "info",
  "msg": "Product created successfully",
  "product_id": 1,
  "time": "2024-01-15T10:30:00Z"
}
```

## Production Considerations

1. **Database Connection Pooling**: Configured with max 100 connections
2. **Retry Logic**: Database connection retries up to 5 times
3. **Soft Deletes**: Products are soft-deleted, not permanently removed
4. **Indexes**: Optimized queries with appropriate indexes
5. **Health Checks**: Docker health check configured
6. **Logging**: JSON structured logs for easy parsing
7. **Validation**: Input validation on all endpoints
8. **CORS**: Configurable CORS settings

## Future Enhancements

- [ ] Full-text search with PostgreSQL
- [ ] Product reviews and ratings
- [ ] Image upload functionality
- [ ] Product variants (size, color)
- [ ] Bulk import/export
- [ ] Advanced filtering with multiple criteria
- [ ] Caching layer with Redis
- [ ] GraphQL API
- [ ] Unit and integration tests
- [ ] API rate limiting
- [ ] Product recommendations

## Troubleshooting

### Database Connection Issues

If you see database connection errors:
1. Verify PostgreSQL is running
2. Check database credentials in `.env`
3. Ensure database exists
4. Check network connectivity

### Port Already in Use

If port 8001 is already in use:
```bash
# Change PORT in .env file
PORT=8002
```

## License

MIT
