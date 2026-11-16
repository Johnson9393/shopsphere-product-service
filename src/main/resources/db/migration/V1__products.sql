CREATE TABLE products (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description VARCHAR(2000),
    price DECIMAL(12, 2) NOT NULL,
    stock INTEGER NOT NULL,
    category VARCHAR(120),
    image_url VARCHAR(1000),
    sku VARCHAR(80),
    active BOOLEAN NOT NULL
);
