package com.iot.smarthome.room.service;

import com.iot.smarthome.room.dto.RoomResponse;
import com.iot.smarthome.room.dto.CreateRoomRequest;
import com.iot.smarthome.room.dto.UpdateRoomRequest;

import java.util.List;

public interface RoomService {
    List<RoomResponse> getAll();
    RoomResponse getById(Long id);
    RoomResponse create(CreateRoomRequest request);
    RoomResponse update(Long id, UpdateRoomRequest request);
    void delete(Long id);
}
