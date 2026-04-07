package com.iot.smarthome.home.mapper;

import com.iot.smarthome.home.dto.HomeResponse;
import com.iot.smarthome.home.dto.CreateHomeRequest;
import com.iot.smarthome.home.entity.Home;

public class HomeMapper {
    public static HomeResponse toResponse(Home entity) {
        if (entity == null) return null;
        HomeResponse response = new HomeResponse();
        response.setId(entity.getId());
        response.setCreatedAt(entity.getCreatedAt());
        // Map other fields logically here (boilerplate wrapper)
        return response;
    }
    
    public static Home toEntity(CreateHomeRequest request) {
        if (request == null) return null;
        Home entity = new Home();
        // Map fields
        return entity;
    }
}
