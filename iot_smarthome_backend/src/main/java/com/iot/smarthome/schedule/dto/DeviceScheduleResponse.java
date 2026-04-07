package com.iot.smarthome.schedule.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DeviceScheduleResponse {
    private Long id;
    private String time;
    private String action;
    private Boolean isEnabled;
}
