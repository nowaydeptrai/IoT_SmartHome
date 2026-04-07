package com.iot.smarthome.device.service;

import com.iot.smarthome.device.dto.DeviceResponse;
import com.iot.smarthome.device.dto.CreateDeviceRequest;
import com.iot.smarthome.device.dto.UpdateDeviceRequest;

import com.iot.smarthome.device.dto.ScanRegisterRequest;
import com.iot.smarthome.device.dto.ToggleDeviceRequest;
import java.util.List;

public interface DeviceService {
    List<DeviceResponse> getAll();
    DeviceResponse getById(Long id);
    DeviceResponse create(CreateDeviceRequest request);
    DeviceResponse update(Long id, UpdateDeviceRequest request);
    void delete(Long id);
    List<DeviceResponse> getMyDevices(Long userId);
    DeviceResponse scanRegister(ScanRegisterRequest request, Long userId);
    DeviceResponse toggleDevice(Long id, ToggleDeviceRequest request);
    DeviceResponse provisionRegister(com.iot.smarthome.device.dto.ProvisionRegisterRequest request, Long userId);
    
    // Power & Schedule
    com.iot.smarthome.power_reading.dto.PowerReadingResponse getLatestPower(Long deviceId);
    List<com.iot.smarthome.schedule.dto.DeviceScheduleResponse> getSchedules(Long deviceId);
    com.iot.smarthome.schedule.entity.DeviceSchedule addSchedule(Long deviceId, String time, String action);
    void deleteSchedule(Long scheduleId);
    List<com.iot.smarthome.device.dto.CommandLogResponse> getDeviceHistory(Long deviceId);
}
