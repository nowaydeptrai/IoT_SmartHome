package com.iot.smarthome.power_reading.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PowerReadingResponse {
    private Double voltage;
    private Double current;
    private Double power;
    private Double energy;
    private Double frequency;
    private Double pf;
}
