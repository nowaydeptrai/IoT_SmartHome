package com.iot.smarthome.room.dto;

import lombok.Data;

@Data
public class UpdateRoomRequest {
    private String name;
    private Long homeId;
}
