package com.iot.smarthome.user.service;

import com.iot.smarthome.user.dto.UserResponse;
import com.iot.smarthome.user.dto.CreateUserRequest;
import com.iot.smarthome.user.dto.UpdateUserRequest;

import java.util.List;

public interface UserService {
    List<UserResponse> getAll();
    UserResponse getById(Long id);
    UserResponse create(CreateUserRequest request);
    UserResponse update(Long id, UpdateUserRequest request);
    void delete(Long id);
}
