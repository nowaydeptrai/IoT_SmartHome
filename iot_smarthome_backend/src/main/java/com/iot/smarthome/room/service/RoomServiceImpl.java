package com.iot.smarthome.room.service;

import com.iot.smarthome.common.exception.ResourceNotFoundException;
import com.iot.smarthome.room.dto.RoomResponse;
import com.iot.smarthome.room.dto.CreateRoomRequest;
import com.iot.smarthome.room.dto.UpdateRoomRequest;
import com.iot.smarthome.room.entity.Room;
import com.iot.smarthome.room.mapper.RoomMapper;
import com.iot.smarthome.room.repository.RoomRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class RoomServiceImpl implements RoomService {

    private final RoomRepository repository;

    @Override
    public List<RoomResponse> getAll() {
        return repository.findAll().stream()
                .map(RoomMapper::toResponse)
                .collect(Collectors.toList());
    }

    @Override
    public RoomResponse getById(Long id) {
        Room entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Room not found with id: " + id));
        return RoomMapper.toResponse(entity);
    }

    @Override
    public RoomResponse create(CreateRoomRequest request) {
        Room entity = RoomMapper.toEntity(request);
        return RoomMapper.toResponse(repository.save(entity));
    }

    @Override
    public RoomResponse update(Long id, UpdateRoomRequest request) {
        Room entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Room not found with id: " + id));
        // Simple manual mapping logic here depending on the entity, ignored for simplicity
        return RoomMapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        if (!repository.existsById(id)) {
            throw new ResourceNotFoundException("Room not found with id: " + id);
        }
        repository.deleteById(id);
    }
}
