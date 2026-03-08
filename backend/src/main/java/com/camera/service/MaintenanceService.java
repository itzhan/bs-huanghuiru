package com.camera.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.camera.dto.MaintenanceDTO;
import com.camera.entity.MaintenanceRecord;
import com.camera.mapper.MaintenanceRecordMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class MaintenanceService {

    private final MaintenanceRecordMapper maintenanceMapper;

    public void create(Long maintainerId, MaintenanceDTO dto) {
        MaintenanceRecord record = new MaintenanceRecord();
        BeanUtils.copyProperties(dto, record);
        record.setMaintainerId(maintainerId);
        if (record.getStatus() == null) record.setStatus(0);
        maintenanceMapper.insert(record);
    }

    public void update(MaintenanceDTO dto) {
        MaintenanceRecord record = new MaintenanceRecord();
        BeanUtils.copyProperties(dto, record);
        maintenanceMapper.updateById(record);
    }

    public void delete(Long id) {
        maintenanceMapper.deleteById(id);
    }

    public MaintenanceRecord getById(Long id) {
        return maintenanceMapper.selectById(id);
    }

    public Page<MaintenanceRecord> page(int page, int size, Long cameraId, Integer status) {
        LambdaQueryWrapper<MaintenanceRecord> wrapper = new LambdaQueryWrapper<>();
        if (cameraId != null) wrapper.eq(MaintenanceRecord::getCameraId, cameraId);
        if (status != null) wrapper.eq(MaintenanceRecord::getStatus, status);
        wrapper.orderByDesc(MaintenanceRecord::getCreatedAt);
        return maintenanceMapper.selectPage(new Page<>(page, size), wrapper);
    }
}
