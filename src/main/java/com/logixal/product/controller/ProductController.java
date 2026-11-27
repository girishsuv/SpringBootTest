package com.logixal.product.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.logixal.product.dto.ProductResponse;
import com.logixal.product.service.ProductService;

@Controller
@RequestMapping("/api/v1/products")
public class ProductController {
    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping("/category/{categoryId}")
    public String getProductsByCategory(Model model,@PathVariable("categoryId") Integer categoryId) {
        // "products" matches th:each="product : ${products}" in products.html
        List<ProductResponse> prod= productService.getProductsByCategory(categoryId);
        model.addAttribute("products", prod);
        
        // Looks for src/main/resources/templates/products.html
        return "product"; 
    } 
    @GetMapping("/show")
    public String getProductsByCategory(Model model) {
        // "products" matches th:each="product : ${products}" in products.html
        List<ProductResponse> prod= productService.findByIsActiveTrue();
        model.addAttribute("products", prod);
        
        // Looks for src/main/resources/templates/products.html
        return "product"; 
    } 
    @GetMapping
    public ResponseEntity<ProductResponse> getProductsById(@RequestParam ("productId") UUID productId) {
        return ResponseEntity.ok(productService.findByProductIdAndIsActiveTrue(productId));
    } 
}
