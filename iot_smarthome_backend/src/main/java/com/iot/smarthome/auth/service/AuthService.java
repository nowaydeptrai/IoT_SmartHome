package com.iot.smarthome.auth.service;

import com.iot.smarthome.auth.dto.AuthResponse;
import com.iot.smarthome.auth.dto.LoginRequest;
import com.iot.smarthome.auth.dto.RegisterRequest;

public interface AuthService {
    AuthResponse register(RegisterRequest request);
    AuthResponse login(LoginRequest request);
}
