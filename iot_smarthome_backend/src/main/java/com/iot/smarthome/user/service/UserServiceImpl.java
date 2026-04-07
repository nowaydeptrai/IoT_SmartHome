package com.iot.smarthome.user.service;

import com.iot.smarthome.common.exception.ResourceNotFoundException;
import com.iot.smarthome.user.dto.UserResponse;
import com.iot.smarthome.user.dto.CreateUserRequest;
import com.iot.smarthome.user.dto.UpdateUserRequest;
import com.iot.smarthome.user.entity.User;
import com.iot.smarthome.user.mapper.UserMapper;
import com.iot.smarthome.user.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private final UserRepository repository;

    @Override
    public List<UserResponse> getAll() {
        return repository.findAll().stream()
                .map(UserMapper::toResponse)
                .collect(Collectors.toList());
    }

    @Override
    public UserResponse getById(Long id) {
        User entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        return UserMapper.toResponse(entity);
    }

    @Override
    public UserResponse create(CreateUserRequest request) {
        User entity = UserMapper.toEntity(request);
        return UserMapper.toResponse(repository.save(entity));
    }

    @Override
    public UserResponse update(Long id, UpdateUserRequest request) {
        User entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        // Simple manual mapping logic here depending on the entity, ignored for simplicity
        return UserMapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        if (!repository.existsById(id)) {
            throw new ResourceNotFoundException("User not found with id: " + id);
        }
        repository.deleteById(id);
    }
}
