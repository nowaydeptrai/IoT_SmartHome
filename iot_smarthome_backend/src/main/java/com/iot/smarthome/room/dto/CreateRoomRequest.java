package com.iot.smarthome.room.dto;

import lombok.Data;

@Data
public class CreateRoomRequest {
    private String name;
    private Long homeId;
}
