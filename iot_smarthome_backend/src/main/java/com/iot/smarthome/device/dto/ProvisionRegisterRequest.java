package com.iot.smarthome.device.dto;

import lombok.Data;

@Data
public class ProvisionRegisterRequest {
    private String deviceCode;
    private String deviceName;
    private String deviceType;
    private String room;
    private String pop;
}
