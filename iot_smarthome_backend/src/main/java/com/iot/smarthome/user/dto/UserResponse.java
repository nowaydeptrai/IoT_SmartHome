package com.iot.smarthome.user.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class UserResponse {
    private Long id;
    private String fullName;
    private String email;
    private String avatarUrl;
    private LocalDateTime createdAt;
}
