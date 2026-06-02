package com.aicopilot.auth.controller;

import com.aicopilot.auth.dto.LoginRequest;
import com.aicopilot.auth.dto.LoginResponse;
import com.aicopilot.auth.dto.RegisterRequest;
import com.aicopilot.auth.entity.User;
import com.aicopilot.auth.service.AuthService;
import com.aicopilot.common.dto.ApiResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@Slf4j
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public ResponseEntity<ApiResponse<User>> register(@RequestBody RegisterRequest request) {
        log.info("Register request for username: {}", request.getUsername());
        try {
            User user = authService.register(request);
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(new ApiResponse<>(201, "User registered successfully", user));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                    .body(new ApiResponse<>(400, e.getMessage(), null));
        }
    }

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<LoginResponse>> login(@RequestBody LoginRequest request) {
        log.info("Login request for username: {}", request.getUsername());
        try {
            LoginResponse response = authService.login(request);
            return ResponseEntity.ok()
                    .body(new ApiResponse<>(200, "Login successful", response));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(new ApiResponse<>(401, e.getMessage(), null));
        }
    }
}
