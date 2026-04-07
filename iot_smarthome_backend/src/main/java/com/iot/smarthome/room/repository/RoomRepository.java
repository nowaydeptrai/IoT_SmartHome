package com.iot.smarthome.room.repository;

import com.iot.smarthome.room.entity.Room;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface RoomRepository extends JpaRepository<Room, Long> {
    Optional<Room> findFirstByNameAndHomeId(String name, Long homeId);
}
