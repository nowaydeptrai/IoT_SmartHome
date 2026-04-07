package com.iot.smarthome.user.dto;

import lombok.Data;

@Data
public class CreateUserRequest {
    private String fullName;
    private String email;
    private String avatarUrl;
}
