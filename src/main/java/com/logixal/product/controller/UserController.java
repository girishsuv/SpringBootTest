package com.logixal.product.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.logixal.product.dto.AuthRequest;
import com.logixal.product.dto.AuthResponse;
import com.logixal.product.entities.UserEntity;
import com.logixal.product.repository.UserRepo;
import com.logixal.product.security.JwtService;

import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;


@Controller
@RequestMapping("/api/user")
@RequiredArgsConstructor
public class UserController {

    private final UserRepo userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    @PostMapping("/register")
    public ResponseEntity<String> register(@RequestBody AuthRequest request) {
        UserEntity user = new UserEntity();
        user.setEmail(request.email());
        // Always encode passwords before saving to the DB
        user.setPassword(passwordEncoder.encode(request.password()));
        user.setRole("ROLE_USER");
        
        userRepository.save(user);
        return ResponseEntity.ok("User registered successfully");
    }

    @PostMapping("/login")
    public String login(@RequestBody AuthRequest request,  @RequestParam(name = "productId", required = false) String productId,Model model) {
        // 1. Triggers CustomUserDetailsService + BCrypt password check
        System.out.println(request.email()+" - "+ request.password());
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.email(), request.password())
        );

        // 2. If authentication succeeds (no exception thrown), generate and return the JWT
        String token = jwtService.generateToken(request.email());
        System.out.println(token);
        model.addAttribute("token", token);
        model.addAttribute("productId", productId);
        model.addAttribute("targetUrl", "http://192.168.15.108:8080/products/"+productId+"/emi-options?token="+token);
        return "forward-token";
    }
     @GetMapping("/login")
    public String showLoginPage(@RequestParam(required = false) String productId, Model model) {
        model.addAttribute("productId", productId);
        return "login";
    }
    @GetMapping("/")
    public String index(Model model) {
        model.addAttribute("user", new UserEntity()); 
        return "login"; // Looks for src/main/resources/templates/login.html
    }

}

// Simple DTOs


