package com.logixal.product.repository;


import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import com.logixal.product.entities.CreditProviders;

@Repository
public interface CreditProviderRepo extends JpaRepository<CreditProviders, UUID>, JpaSpecificationExecutor<CreditProviders>{
@Query("""
        SELECT c FROM CreditProviders c
        WHERE c.isActive = true
          AND c.minOrderAmount <= :amount
          AND (c.maxOrderAmount IS NULL OR c.maxOrderAmount >= :amount)
        ORDER BY c.displayOrder ASC
    """)
    List<CreditProviders> findEligibleProviders(@Param("amount") BigDecimal orderAmount);
    @Override
    List<CreditProviders> findAll();
}
