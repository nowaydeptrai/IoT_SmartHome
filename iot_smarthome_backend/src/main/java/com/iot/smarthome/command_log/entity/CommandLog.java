package com.iot.smarthome.command_log.entity;

import com.iot.smarthome.common.base.BaseEntity;
import com.iot.smarthome.device.entity.Device;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "command_logs")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CommandLog extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String command;

    @Column(nullable = false)
    private String source;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "device_id")
    private Device device;
}
