package com.iot.smarthome.room.mapper;

import com.iot.smarthome.room.dto.RoomResponse;
import com.iot.smarthome.room.dto.CreateRoomRequest;
import com.iot.smarthome.room.entity.Room;

public class RoomMapper {
    public static RoomResponse toResponse(Room entity) {
        if (entity == null) return null;
        RoomResponse response = new RoomResponse();
        response.setId(entity.getId());
        response.setCreatedAt(entity.getCreatedAt());
        // Map other fields logically here (boilerplate wrapper)
        return response;
    }
    
    public static Room toEntity(CreateRoomRequest request) {
        if (request == null) return null;
        Room entity = new Room();
        // Map fields
        return entity;
    }
}
