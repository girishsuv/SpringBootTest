package com.logixal.product.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.PositiveOrZero;
import java.math.BigDecimal;

public record ProductFetchRequest(
    String keyword,                 // Matches name, description, or SKU
    String brand,
    Integer categoryId,
    
    @PositiveOrZero(message = "Minimum price cannot be negative")
    BigDecimal minPrice,
    
    @PositiveOrZero(message = "Maximum price cannot be negative")
    BigDecimal maxPrice,
    
    Boolean inStockOnly,            // Filters stock_quantity > 0
    Boolean featuredOnly,           // Filters is_featured = true
    Boolean includeEmiOptions,      // Flags whether to attach eligible credit providers
    
    @Min(value = 0, message = "Page index must be 0 or greater")
    Integer page,
    
    @Min(value = 1, message = "Page size must be at least 1")
    @Max(value = 100, message = "Page size cannot exceed 100")
    Integer size,
    
    String sortBy,                  // e.g., "price", "createdAt", "name"
    String sortDirection            // "ASC" or "DESC"
) {
    // Compact constructor to apply safe defaults when fields are null
    public ProductFetchRequest {
        if (inStockOnly == null) inStockOnly = false;
        if (featuredOnly == null) featuredOnly = false;
        if (includeEmiOptions == null) includeEmiOptions = true;
        if (page == null) page = 0;
        if (size == null) size = 20;
        if (sortBy == null || sortBy.isBlank()) sortBy = "createdAt";
        if (sortDirection == null || sortDirection.isBlank()) sortDirection = "DESC";
    }
}
