package com.iot.smarthome.device.dto;

import lombok.Data;

@Data
public class CreateDeviceRequest {
    private String deviceCode;
    private String name;
    private String type;
}
