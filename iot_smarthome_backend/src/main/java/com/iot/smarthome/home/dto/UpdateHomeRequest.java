package com.iot.smarthome.home.dto;

import lombok.Data;

@Data
public class UpdateHomeRequest {
    private String name;
    private Long userId;
}
