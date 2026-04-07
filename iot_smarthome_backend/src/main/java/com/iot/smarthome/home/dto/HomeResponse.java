package com.iot.smarthome.home.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class HomeResponse {
    private Long id;
    private String name;
    private Long userId;
    private LocalDateTime createdAt;
}
