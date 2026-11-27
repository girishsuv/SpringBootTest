package com.logixal.product.dto;

import java.util.List;

public record PagedProductResponse(
    List<ProductResponse> products,
    int currentPage,
    int pageSize,
    long totalElements,
    int totalPages,
    boolean hasNext
) {}

