package com.iot.smarthome.device.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CommandLogResponse {
    private Long id;
    private String command;
    private String source;
    private LocalDateTime createdAt;
}
