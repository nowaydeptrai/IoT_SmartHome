package com.iot.smarthome.home.service;

import com.iot.smarthome.home.dto.HomeResponse;
import com.iot.smarthome.home.dto.CreateHomeRequest;
import com.iot.smarthome.home.dto.UpdateHomeRequest;

import java.util.List;

public interface HomeService {
    List<HomeResponse> getAll();
    HomeResponse getById(Long id);
    HomeResponse create(CreateHomeRequest request);
    HomeResponse update(Long id, UpdateHomeRequest request);
    void delete(Long id);
}
