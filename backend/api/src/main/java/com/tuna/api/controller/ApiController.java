package com.tuna.api.controller;

import com.tuna.models.CreateUserRequest;
import com.tuna.models.UserInfo;
import com.tuna.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.HashMap;
import java.util.Map;

@RestController
@CrossOrigin(origins = "*", maxAge = 3600)
public class ApiController {

    @Autowired
    private UserRepository userRepository;

    @PostMapping("/api/submit")
    public ResponseEntity<Map<String, Object>> submitUserInfo(@Valid @RequestBody CreateUserRequest request) {
        try {
            UserInfo user = new UserInfo();
            user.setName(request.getName());
            user.setEmail(request.getEmail());
            user.setPhone(request.getPhone());
            user.setHobby(request.getHobby());
            user.setAge(request.getAge());
            user.setAddress(request.getAddress());

            Long id = userRepository.createUserInfo(user);

            Map<String, Object> response = new HashMap<>();
            response.put("message", "User info submitted successfully");
            response.put("id", id);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("error", "Failed to save user info");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
        }
    }

    @GetMapping("/api/health")
    public ResponseEntity<Map<String, String>> healthCheck() {
        Map<String, String> response = new HashMap<>();
        response.put("status", "ok");
        return ResponseEntity.ok(response);
    }
}

