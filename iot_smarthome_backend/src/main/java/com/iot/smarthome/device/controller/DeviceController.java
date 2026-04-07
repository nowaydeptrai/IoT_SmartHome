package com.iot.smarthome.device.controller;

import com.iot.smarthome.common.response.ApiResponse;
import com.iot.smarthome.device.dto.DeviceResponse;
import com.iot.smarthome.device.dto.CreateDeviceRequest;
import com.iot.smarthome.device.dto.UpdateDeviceRequest;
import com.iot.smarthome.device.service.DeviceService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/devices")
@RequiredArgsConstructor
public class DeviceController {

    private final DeviceService service;

    @GetMapping
    public ResponseEntity<ApiResponse<List<DeviceResponse>>> getAll() {
        return ResponseEntity.ok(ApiResponse.success(service.getAll()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<DeviceResponse>> getById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.success(service.getById(id)));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<DeviceResponse>> create(@RequestBody CreateDeviceRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.success(service.create(request)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<DeviceResponse>> update(@PathVariable Long id, @RequestBody UpdateDeviceRequest request) {
        return ResponseEntity.ok(ApiResponse.success(service.update(id, request)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> delete(@PathVariable Long id) {
        service.delete(id);
        return ResponseEntity.ok(ApiResponse.success("Deleted successfully", null));
    }

    @GetMapping("/my-devices")
    public ResponseEntity<ApiResponse<List<DeviceResponse>>> getMyDevices(@RequestHeader(value = "x-user-id", required = false) Long userId) {
        // Fallback for simplicity during transition
        if (userId == null) userId = 1L;
        return ResponseEntity.ok(ApiResponse.success(service.getMyDevices(userId)));
    }

    @PostMapping("/scan-register")
    public ResponseEntity<ApiResponse<DeviceResponse>> scanRegister(@RequestBody com.iot.smarthome.device.dto.ScanRegisterRequest request, @RequestHeader(value = "x-user-id", required = false) Long userId) {
        if (userId == null) userId = 1L;
        try {
            return ResponseEntity.ok(ApiResponse.success(service.scanRegister(request, userId)));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(ApiResponse.error(e.getMessage()));
        }
    }

    @PatchMapping("/{id}/toggle")
    public ResponseEntity<ApiResponse<DeviceResponse>> toggleDevice(@PathVariable Long id, @RequestBody com.iot.smarthome.device.dto.ToggleDeviceRequest request) {
        return ResponseEntity.ok(ApiResponse.success(service.toggleDevice(id, request)));
    }

    @PostMapping("/provision-register")
    public ResponseEntity<ApiResponse<DeviceResponse>> provisionRegister(@RequestBody com.iot.smarthome.device.dto.ProvisionRegisterRequest request, @RequestHeader(value = "x-user-id", required = false) Long userId) {
        if (userId == null) userId = 1L;
        return ResponseEntity.ok(ApiResponse.success(service.provisionRegister(request, userId)));
    }

    @GetMapping("/{id}/latest-power")
    public ResponseEntity<ApiResponse<Object>> getLatestPower(@PathVariable Long id) {
        System.out.println("[API] Fetching latest power for device id: " + id);
        return ResponseEntity.ok(ApiResponse.success(service.getLatestPower(id)));
    }

    @GetMapping("/{id}/schedules")
    public ResponseEntity<ApiResponse<Object>> getSchedules(@PathVariable Long id) {
        System.out.println("[API] Fetching schedules for device id: " + id);
        return ResponseEntity.ok(ApiResponse.success(service.getSchedules(id)));
    }

    @PostMapping("/{id}/schedules")
    public ResponseEntity<ApiResponse<Object>> addSchedule(@PathVariable Long id, @RequestBody java.util.Map<String, String> body) {
        System.out.println("[API] Adding schedule for device id: " + id + " time: " + body.get("time"));
        return ResponseEntity.ok(ApiResponse.success(service.addSchedule(id, body.get("time"), body.get("action"))));
    }

    @DeleteMapping("/schedules/{scheduleId}")
    public ResponseEntity<ApiResponse<Void>> deleteSchedule(@PathVariable Long scheduleId) {
        service.deleteSchedule(scheduleId);
        return ResponseEntity.ok(ApiResponse.success("Schedule deleted", null));
    }

    @GetMapping("/{id}/history")
    public ResponseEntity<ApiResponse<List<com.iot.smarthome.device.dto.CommandLogResponse>>> getHistory(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.success(service.getDeviceHistory(id)));
    }
}
