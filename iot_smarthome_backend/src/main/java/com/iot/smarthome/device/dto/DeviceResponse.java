package com.iot.smarthome.device.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class DeviceResponse {
    private Long id;
    private String deviceCode;
    private String name;
    private String type;
    private String room;
    private String connectionType;
    private Boolean isOn;
    private LocalDateTime createdAt;
}
