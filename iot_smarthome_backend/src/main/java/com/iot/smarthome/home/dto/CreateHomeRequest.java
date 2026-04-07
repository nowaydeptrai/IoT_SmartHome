package com.iot.smarthome.home.dto;

import lombok.Data;

@Data
public class CreateHomeRequest {
    private String name;
    private Long userId;
}
