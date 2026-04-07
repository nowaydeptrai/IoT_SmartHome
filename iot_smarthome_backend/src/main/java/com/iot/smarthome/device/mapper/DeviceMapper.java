package com.iot.smarthome.device.mapper;

import com.iot.smarthome.device.dto.DeviceResponse;
import com.iot.smarthome.device.dto.CreateDeviceRequest;
import com.iot.smarthome.device.entity.Device;

public class DeviceMapper {
    public static DeviceResponse toResponse(Device entity) {
        if (entity == null) return null;
        DeviceResponse response = new DeviceResponse();
        response.setId(entity.getId());
        response.setCreatedAt(entity.getCreatedAt());
        response.setDeviceCode(entity.getDeviceCode());
        response.setName(entity.getName());
        response.setType(entity.getType());
        response.setRoom(entity.getRoom() != null ? entity.getRoom().getName() : "Unassigned");
        response.setConnectionType(entity.getConnectionType() != null ? entity.getConnectionType() : "Wi-Fi");
        response.setIsOn(entity.getIsOn() != null ? entity.getIsOn() : false);
        return response;
    }
    
    public static Device toEntity(CreateDeviceRequest request) {
        if (request == null) return null;
        Device entity = new Device();
        // Map fields
        return entity;
    }
}
