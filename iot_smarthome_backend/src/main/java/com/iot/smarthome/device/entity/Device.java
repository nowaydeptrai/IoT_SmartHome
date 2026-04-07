package com.iot.smarthome.device.entity;

import com.iot.smarthome.common.base.BaseEntity;
import com.iot.smarthome.room.entity.Room;
import com.iot.smarthome.device_state.entity.DeviceState;
import com.iot.smarthome.power_reading.entity.PowerReading;
import com.iot.smarthome.command_log.entity.CommandLog;
import jakarta.persistence.*;
import lombok.*;

import java.util.ArrayList;
import java.util.List;
import com.iot.smarthome.user.entity.User;

@Entity
@Table(name = "devices")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Device extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "device_code", unique = true, nullable = false)
    private String deviceCode;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String type;

    @Column(name = "mqtt_topic_cmd")
    private String mqttTopicCmd;

    @Column(name = "mqtt_topic_status")
    private String mqttTopicStatus;

    @Column(name = "mqtt_topic_power")
    private String mqttTopicPower;

    @Column(name = "is_online")
    private Boolean isOnline;

    @Column(name = "is_on")
    private Boolean isOn;

    @Column(name = "connection_type")
    private String connectionType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_id")
    private Room room;

    @OneToMany(mappedBy = "device", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<DeviceState> deviceStates = new ArrayList<>();

    @OneToMany(mappedBy = "device", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<PowerReading> powerReadings = new ArrayList<>();

    @OneToMany(mappedBy = "device", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<CommandLog> commandLogs = new ArrayList<>();

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User owner;
}
