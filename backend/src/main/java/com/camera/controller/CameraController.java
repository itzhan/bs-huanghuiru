package com.camera.controller;

import com.camera.common.Result;
import com.camera.dto.CameraDTO;
import com.camera.service.CameraService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/cameras")
@RequiredArgsConstructor
public class CameraController {

    private final CameraService cameraService;

    @GetMapping
    public Result<?> list(@RequestParam(defaultValue = "1") int page,
                          @RequestParam(defaultValue = "10") int size,
                          @RequestParam(required = false) String keyword,
                          @RequestParam(required = false) Long categoryId,
                          @RequestParam(required = false) String brand,
                          @RequestParam(required = false) Integer status) {
        return Result.success(cameraService.page(page, size, keyword, categoryId, brand, status));
    }

    @GetMapping("/available")
    public Result<?> available(@RequestParam(defaultValue = "1") int page,
                               @RequestParam(defaultValue = "10") int size,
                               @RequestParam(required = false) String keyword,
                               @RequestParam(required = false) Long categoryId,
                               @RequestParam(required = false) String brand) {
        return Result.success(cameraService.availablePage(page, size, keyword, categoryId, brand));
    }

    @GetMapping("/{id}")
    public Result<?> get(@PathVariable Long id) {
        return Result.success(cameraService.getById(id));
    }

    @GetMapping("/{id}/images")
    public Result<?> images(@PathVariable Long id) {
        return Result.success(cameraService.getImages(id));
    }

    @GetMapping("/brands")
    public Result<?> brands() {
        return Result.success(cameraService.getBrands());
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> create(@RequestBody @Validated CameraDTO dto) {
        cameraService.create(dto);
        return Result.success();
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> update(@PathVariable Long id, @RequestBody @Validated CameraDTO dto) {
        dto.setId(id);
        cameraService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> delete(@PathVariable Long id) {
        cameraService.delete(id);
        return Result.success();
    }
}
