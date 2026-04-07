package com.iot.smarthome.room.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class RoomResponse {
    private Long id;
    private String name;
    private Long homeId;
    private LocalDateTime createdAt;
}
