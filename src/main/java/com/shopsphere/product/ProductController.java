package com.shopsphere.product;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
class ProductController {
    private final ProductRepository products;

    ProductController(ProductRepository products) {
        this.products = products;
    }

    @GetMapping("/health")
    Map<String, String> health() {
        return Map.of("status", "healthy", "service", "product-service");
    }

    @GetMapping("/api/v1/products")
    List<Product> list(@RequestParam(required = false) String category, @RequestParam(required = false) String search) {
        if (search != null && !search.isBlank()) {
            return products.findByNameContainingIgnoreCaseAndActiveTrue(search);
        }
        if (category != null && !category.isBlank()) {
            return products.findByCategoryAndActiveTrue(category);
        }
        return products.findByActiveTrue();
    }

    @GetMapping("/api/v1/products/{id}")
    Product get(@PathVariable String id) {
        return products.findById(id).filter(Product::isActive)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    @PostMapping("/api/v1/products")
    @ResponseStatus(HttpStatus.CREATED)
    Product create(@RequestBody Product request) {
        request.setId(UUID.randomUUID().toString());
        request.setActive(true);
        return products.save(request);
    }

    @PutMapping("/api/v1/products/{id}")
    Product update(@PathVariable String id, @RequestBody Product request) {
        Product current = get(id);
        current.setName(request.getName());
        current.setDescription(request.getDescription());
        current.setPrice(request.getPrice());
        current.setStock(request.getStock());
        current.setCategory(request.getCategory());
        current.setImageUrl(request.getImageUrl());
        current.setSku(request.getSku());
        return products.save(current);
    }

    @DeleteMapping("/api/v1/products/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void delete(@PathVariable String id) {
        Product current = get(id);
        current.setActive(false);
        products.save(current);
    }
}
