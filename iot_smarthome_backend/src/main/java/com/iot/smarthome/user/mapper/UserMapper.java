package com.iot.smarthome.user.mapper;

import com.iot.smarthome.user.dto.UserResponse;
import com.iot.smarthome.user.dto.CreateUserRequest;
import com.iot.smarthome.user.entity.User;

public class UserMapper {
    public static UserResponse toResponse(User entity) {
        if (entity == null) return null;
        UserResponse response = new UserResponse();
        response.setId(entity.getId());
        response.setFullName(entity.getFullName());
        response.setEmail(entity.getEmail());
        response.setAvatarUrl(entity.getAvatarUrl());
        response.setCreatedAt(entity.getCreatedAt());
        return response;
    }
    
    public static User toEntity(CreateUserRequest request) {
        if (request == null) return null;
        User entity = new User();
        entity.setFullName(request.getFullName());
        entity.setEmail(request.getEmail());
        entity.setAvatarUrl(request.getAvatarUrl());
        return entity;
    }
}
