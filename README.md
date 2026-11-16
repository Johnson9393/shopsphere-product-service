# Product service

Spring Boot service for the ShopSphere catalog. It stores products in Aurora PostgreSQL through RDS Proxy. Flyway owns the schema. The pod reads the proxy host, database name, and password from Secrets Manager through the External Secrets Operator. The password is created by the Aurora login Lambda, so Terraform state does not contain it.

## API

The gateway exposes `/api/products` and rewrites it to these paths.

- `GET /health`
- `GET /api/v1/products` with optional `search` and `category`
- `GET /api/v1/products/{id}`
- `POST /api/v1/products`
- `PUT /api/v1/products/{id}`
- `DELETE /api/v1/products/{id}` deletes by marking the row inactive

## Run

```bash
mvn test
mvn spring-boot:run
```

`mvn test` uses an in-memory database and runs the same Flyway migration. A container listens on port 8001. The PreSync job runs `java -jar /app/app.jar --shopsphere.migrate-only=true` and exits after Flyway finishes.
