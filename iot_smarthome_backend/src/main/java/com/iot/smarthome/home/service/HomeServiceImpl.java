package com.iot.smarthome.home.service;

import com.iot.smarthome.common.exception.ResourceNotFoundException;
import com.iot.smarthome.home.dto.HomeResponse;
import com.iot.smarthome.home.dto.CreateHomeRequest;
import com.iot.smarthome.home.dto.UpdateHomeRequest;
import com.iot.smarthome.home.entity.Home;
import com.iot.smarthome.home.mapper.HomeMapper;
import com.iot.smarthome.home.repository.HomeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class HomeServiceImpl implements HomeService {

    private final HomeRepository repository;

    @Override
    public List<HomeResponse> getAll() {
        return repository.findAll().stream()
                .map(HomeMapper::toResponse)
                .collect(Collectors.toList());
    }

    @Override
    public HomeResponse getById(Long id) {
        Home entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Home not found with id: " + id));
        return HomeMapper.toResponse(entity);
    }

    @Override
    public HomeResponse create(CreateHomeRequest request) {
        Home entity = HomeMapper.toEntity(request);
        return HomeMapper.toResponse(repository.save(entity));
    }

    @Override
    public HomeResponse update(Long id, UpdateHomeRequest request) {
        Home entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Home not found with id: " + id));
        // Simple manual mapping logic here depending on the entity, ignored for simplicity
        return HomeMapper.toResponse(repository.save(entity));
    }

    @Override
    public void delete(Long id) {
        if (!repository.existsById(id)) {
            throw new ResourceNotFoundException("Home not found with id: " + id);
        }
        repository.deleteById(id);
    }
}
