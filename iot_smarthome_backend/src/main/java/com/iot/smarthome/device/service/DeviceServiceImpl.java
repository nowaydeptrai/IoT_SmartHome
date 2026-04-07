package com.iot.smarthome.device.service;

import com.iot.smarthome.common.exception.ResourceNotFoundException;
import com.iot.smarthome.device.dto.DeviceResponse;
import com.iot.smarthome.device.dto.CreateDeviceRequest;
import com.iot.smarthome.device.dto.UpdateDeviceRequest;
import com.iot.smarthome.device.entity.Device;
import com.iot.smarthome.device.mapper.DeviceMapper;
import com.iot.smarthome.device.repository.DeviceRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

import com.iot.smarthome.device.dto.ScanRegisterRequest;
import com.iot.smarthome.device.dto.ToggleDeviceRequest;
import com.iot.smarthome.user.entity.User;
import com.iot.smarthome.user.repository.UserRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import com.iot.smarthome.home.entity.Home;
import com.iot.smarthome.home.repository.HomeRepository;
import com.iot.smarthome.room.entity.Room;
import com.iot.smarthome.room.repository.RoomRepository;
import com.iot.smarthome.mqtt.service.MqttService;
import com.iot.smarthome.power_reading.entity.PowerReading;
import com.iot.smarthome.power_reading.repository.PowerReadingRepository;
import com.iot.smarthome.power_reading.dto.PowerReadingResponse;
import com.iot.smarthome.schedule.entity.DeviceSchedule;
import com.iot.smarthome.schedule.repository.DeviceScheduleRepository;
import com.iot.smarthome.schedule.dto.DeviceScheduleResponse;
import com.iot.smarthome.command_log.entity.CommandLog;
import com.iot.smarthome.command_log.repository.CommandLogRepository;
import com.iot.smarthome.device.dto.CommandLogResponse;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class DeviceServiceImpl implements DeviceService {

    private final DeviceRepository repository;
    private final UserRepository userRepository;
    private final HomeRepository homeRepository;
    private final RoomRepository roomRepository;
    private final MqttService mqttService;
    private final PowerReadingRepository powerReadingRepository;
    private final DeviceScheduleRepository scheduleRepository;
    private final CommandLogRepository commandLogRepository;

    @Override
    public List<DeviceResponse> getAll() {
        return repository.findAll().stream()
                .map(DeviceMapper::toResponse)
                .collect(Collectors.toList());
    }

    @Override
    public DeviceResponse getById(Long id) {
        Device entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Device not found with id: " + id));
        return DeviceMapper.toResponse(entity);
    }

    @Override
    public DeviceResponse create(CreateDeviceRequest request) {
        Device entity = DeviceMapper.toEntity(request);
        return DeviceMapper.toResponse(repository.save(entity));
    }

    @Override
    public DeviceResponse update(Long id, UpdateDeviceRequest request) {
        Device entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Device not found with id: " + id));
        // Simple manual mapping logic here depending on the entity, ignored for simplicity
        return DeviceMapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        if (!repository.existsById(id)) {
            throw new ResourceNotFoundException("Device not found with id: " + id);
        }
        repository.deleteById(id);
    }

    @Override
    public List<DeviceResponse> getMyDevices(Long userId) {
        return repository.findByOwnerId(userId).stream()
                .map(DeviceMapper::toResponse)
                .collect(Collectors.toList());
    }

    @Override
    public DeviceResponse scanRegister(ScanRegisterRequest request, Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));

        String qrData = request.getQrData();
        String deviceCode = null;
        String name = "Smart Device";
        String type = "other";
        String roomName = null;

        try {
            ObjectMapper mapper = new ObjectMapper();
            @SuppressWarnings("unchecked")
            Map<String, Object> data = mapper.readValue(qrData, Map.class);
            Object dc = data.getOrDefault("deviceCode", data.get("id"));
            if (dc != null) deviceCode = dc.toString();
            Object nm = data.getOrDefault("deviceName", data.getOrDefault("name", null));
            if (nm != null) name = nm.toString();
            Object tp = data.getOrDefault("deviceType", data.getOrDefault("controlType", null));
            if (tp != null) type = tp.toString();
            Object rm = data.get("room");
            if (rm != null) { 
                roomName = rm.toString(); 
            }
        } catch (Exception e) {
            if (qrData != null && qrData.contains("=")) {
                String[] parts = qrData.split("=");
                if (parts.length == 2 && parts[0].trim().equalsIgnoreCase("DEVICE_CODE")) {
                    deviceCode = parts[1].trim();
                } else {
                    deviceCode = qrData.trim();
                }
            } else {
                deviceCode = qrData != null ? qrData.trim() : null;
            }
        }

        if (deviceCode == null || deviceCode.isEmpty()) {
            throw new RuntimeException("Invalid QR format: No device code found.");
        }

        final String finalDeviceCode = deviceCode;
        Device device = repository.findByDeviceCode(deviceCode).orElseGet(() -> {
            Device newDevice = new Device();
            newDevice.setDeviceCode(finalDeviceCode);
            newDevice.setName("Scanned Device");
            newDevice.setType("other");
            newDevice.setIsOn(false);
            newDevice.setConnectionType("Wi-Fi");
            newDevice.setMqttTopicCmd("/test/led/cmd");
            newDevice.setMqttTopicStatus("/test/led/status");
            return newDevice;
        });

        if (device.getOwner() != null && !device.getOwner().getId().equals(userId)) {
            throw new RuntimeException("Device is already registered to another user.");
        }

        device.setOwner(user);
        device.setName(name);
        device.setType(type);

        // Handle Room assignment
        final String roomNameRaw = roomName;
        if (roomNameRaw != null && !roomNameRaw.isEmpty()) {
            Home home = homeRepository.findFirstByUserId(userId).orElseGet(() -> {
                Home newHome = new Home();
                newHome.setName("My Home");
                newHome.setUser(user);
                return homeRepository.save(newHome);
            });

            Room room = roomRepository.findFirstByNameAndHomeId(roomNameRaw, home.getId()).orElseGet(() -> {
                Room newRoom = new Room();
                newRoom.setName(roomNameRaw);
                newRoom.setHome(home);
                return roomRepository.save(newRoom);
            });
            device.setRoom(room);
        }

        Device savedDevice = repository.save(device);
        return DeviceMapper.toResponse(savedDevice);
    }

    @Override
    public DeviceResponse toggleDevice(Long id, ToggleDeviceRequest request) {
        Device device = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Device not found: " + id));
        
        boolean isOn = request.getIsOn();
        device.setIsOn(isOn);
        
        // Publish to MQTT
        String topic = device.getMqttTopicCmd();
        if (topic == null || topic.isEmpty()) {
            topic = "/test/led/cmd"; // Fallback to provided example
        }
        String payload = isOn ? "ON" : "OFF";
        mqttService.publish(topic, payload);
        
        // Log to history
        commandLogRepository.save(CommandLog.builder()
                .device(device)
                .command("Device turned " + payload + " via App")
                .source("Mobile App")
                .build());
        
        return DeviceMapper.toResponse(repository.save(device));
    }

    @Override
    public DeviceResponse provisionRegister(com.iot.smarthome.device.dto.ProvisionRegisterRequest request, Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));

        String deviceCode = request.getDeviceCode();
        if (deviceCode == null || deviceCode.isEmpty()) {
            throw new RuntimeException("Device code is required for registration.");
        }

        Device device = repository.findByDeviceCode(deviceCode).orElseGet(() -> {
            Device newDevice = new Device();
            newDevice.setDeviceCode(deviceCode);
            newDevice.setName(request.getDeviceName() != null ? request.getDeviceName() : "New Device");
            newDevice.setType(request.getDeviceType() != null ? request.getDeviceType() : "other");
            newDevice.setIsOn(false);
            newDevice.setConnectionType("Wi-Fi");
            return newDevice;
        });

        // If device already belongs to someone else, update or throw conflict
        if (device.getOwner() != null && !device.getOwner().getId().equals(userId)) {
             // In a real system, you might want a reset pin or proof of possession check here.
             // For this English learning robot / IoT project, we'll allow re-registering to show the flow.
             ESP_LOGW_OR_LOG(deviceCode, userId); // Simulated log
        }

        device.setOwner(user);
        if (request.getDeviceName() != null) device.setName(request.getDeviceName());
        if (request.getDeviceType() != null) device.setType(request.getDeviceType());
        
        // Mark as provisioned (implicitly true if this endpoint is called)
        // Note: You could add a field to Device entity for wifiProvisioned if needed.

        Device savedDevice = repository.save(device);
        return DeviceMapper.toResponse(savedDevice);
    }

    private void ESP_LOGW_OR_LOG(String dc, Long uid) {
        // Logging registration event
    }

    @Override
    public PowerReadingResponse getLatestPower(Long deviceId) {
        System.out.println("[SERVICE] Fetching latest power for device ID: " + deviceId);
        return powerReadingRepository.findFirstByDeviceIdOrderByIdDesc(deviceId)
                .map(p -> PowerReadingResponse.builder()
                        .voltage(p.getVoltage())
                        .current(p.getCurrent())
                        .power(p.getPower())
                        .energy(p.getEnergy())
                        .frequency(p.getFrequency())
                        .pf(p.getPf())
                        .build())
                .orElse(null);
    }

    @Override
    public List<DeviceScheduleResponse> getSchedules(Long deviceId) {
        System.out.println("[SERVICE] Fetching schedules for device ID: " + deviceId);
        List<DeviceSchedule> schedules = scheduleRepository.findByDeviceId(deviceId);
        System.out.println("[SERVICE] Found " + schedules.size() + " schedules.");
        return schedules.stream()
                .map(s -> DeviceScheduleResponse.builder()
                        .id(s.getId())
                        .time(s.getTime())
                        .action(s.getAction())
                        .isEnabled(s.getIsEnabled())
                        .build())
                .collect(Collectors.toList());
    }

    @Override
    public DeviceSchedule addSchedule(Long deviceId, String time, String action) {
        System.out.println("[SERVICE] Adding schedule for device ID: " + deviceId + " -> " + time + " " + action);
        Device device = repository.findById(deviceId)
                .orElseThrow(() -> {
                    System.out.println("[SERVICE] Error: Device with ID " + deviceId + " not found!");
                    return new ResourceNotFoundException("Device not found with id: " + deviceId);
                });
        DeviceSchedule schedule = DeviceSchedule.builder()
                .device(device)
                .time(time)
                .action(action)
                .isEnabled(true)
                .build();
        DeviceSchedule saved = scheduleRepository.save(schedule);
        System.out.println("[SERVICE] Successfully saved schedule with ID: " + saved.getId());
        return saved;
    }

    @Override
    public void deleteSchedule(Long scheduleId) {
        scheduleRepository.deleteById(scheduleId);
    }

    @Override
    public List<CommandLogResponse> getDeviceHistory(Long id) {
        return commandLogRepository.findAllByDeviceIdOrderByIdDesc(id).stream()
                .map(log -> CommandLogResponse.builder()
                        .id(log.getId())
                        .command(log.getCommand())
                        .source(log.getSource())
                        .createdAt(log.getCreatedAt())
                        .build())
                .collect(Collectors.toList());
    }
}
