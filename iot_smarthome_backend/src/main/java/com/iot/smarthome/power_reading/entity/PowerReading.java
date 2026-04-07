package com.iot.smarthome.power_reading.entity;

import com.iot.smarthome.common.base.BaseEntity;
import com.iot.smarthome.device.entity.Device;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "power_readings")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PowerReading extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Double voltage;
    private Double current;
    private Double power;
    private Double energy;
    private Double frequency;
    private Double pf;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "device_id")
    private Device device;
}
