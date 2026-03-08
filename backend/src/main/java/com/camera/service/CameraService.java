package com.camera.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.camera.common.BusinessException;
import com.camera.dto.CameraDTO;
import com.camera.entity.Camera;
import com.camera.entity.CameraImage;
import com.camera.mapper.CameraImageMapper;
import com.camera.mapper.CameraMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CameraService {

    private final CameraMapper cameraMapper;
    private final CameraImageMapper cameraImageMapper;

    public Page<Camera> page(int page, int size, String keyword, Long categoryId, String brand, Integer status) {
        LambdaQueryWrapper<Camera> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.and(w -> w.like(Camera::getName, keyword)
                    .or().like(Camera::getBrand, keyword)
                    .or().like(Camera::getModel, keyword));
        }
        if (categoryId != null) wrapper.eq(Camera::getCategoryId, categoryId);
        if (brand != null && !brand.isEmpty()) wrapper.eq(Camera::getBrand, brand);
        if (status != null) wrapper.eq(Camera::getStatus, status);
        wrapper.orderByDesc(Camera::getCreatedAt);
        return cameraMapper.selectPage(new Page<>(page, size), wrapper);
    }

    public Page<Camera> availablePage(int page, int size, String keyword, Long categoryId, String brand) {
        LambdaQueryWrapper<Camera> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Camera::getStatus, 1).gt(Camera::getAvailableStock, 0);
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.and(w -> w.like(Camera::getName, keyword)
                    .or().like(Camera::getBrand, keyword)
                    .or().like(Camera::getModel, keyword));
        }
        if (categoryId != null) wrapper.eq(Camera::getCategoryId, categoryId);
        if (brand != null && !brand.isEmpty()) wrapper.eq(Camera::getBrand, brand);
        wrapper.orderByDesc(Camera::getCreatedAt);
        return cameraMapper.selectPage(new Page<>(page, size), wrapper);
    }

    public Camera getById(Long id) {
        return cameraMapper.selectById(id);
    }

    public List<CameraImage> getImages(Long cameraId) {
        return cameraImageMapper.selectList(new LambdaQueryWrapper<CameraImage>()
                .eq(CameraImage::getCameraId, cameraId)
                .orderByAsc(CameraImage::getSortOrder));
    }

    @Transactional
    public void create(CameraDTO dto) {
        Camera camera = new Camera();
        BeanUtils.copyProperties(dto, camera);
        if (camera.getTotalStock() == null) camera.setTotalStock(1);
        camera.setAvailableStock(camera.getTotalStock());
        if (camera.getStatus() == null) camera.setStatus(1);
        cameraMapper.insert(camera);
    }

    @Transactional
    public void update(CameraDTO dto) {
        if (dto.getId() == null) throw new BusinessException("相机ID不能为空");
        Camera camera = new Camera();
        BeanUtils.copyProperties(dto, camera);
        cameraMapper.updateById(camera);
    }

    public void delete(Long id) {
        cameraMapper.deleteById(id);
    }

    public List<String> getBrands() {
        List<Camera> cameras = cameraMapper.selectList(
                new LambdaQueryWrapper<Camera>().select(Camera::getBrand).groupBy(Camera::getBrand));
        return cameras.stream().map(Camera::getBrand).collect(java.util.stream.Collectors.toList());
    }
}
