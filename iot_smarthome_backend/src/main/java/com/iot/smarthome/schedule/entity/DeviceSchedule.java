package com.iot.smarthome.schedule.entity;

import com.iot.smarthome.common.base.BaseEntity;
import com.iot.smarthome.device.entity.Device;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "device_schedules")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DeviceSchedule extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String time; // HH:mm format

    @Column(nullable = false)
    private String action; // ON or OFF

    @Column(name = "is_enabled")
    private Boolean isEnabled;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "device_id")
    private Device device;
}
