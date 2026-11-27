package com.logixal.product.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.logixal.product.entities.UserEntity;

public interface UserRepo extends JpaRepository<UserEntity, Long> {
    Optional<UserEntity> findByEmail(String email);

}
