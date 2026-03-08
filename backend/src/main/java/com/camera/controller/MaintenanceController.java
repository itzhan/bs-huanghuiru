package com.camera.controller;

import com.camera.common.Result;
import com.camera.dto.MaintenanceDTO;
import com.camera.service.MaintenanceService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/maintenance")
@RequiredArgsConstructor
public class MaintenanceController {

    private final MaintenanceService maintenanceService;

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','MAINTAINER')")
    public Result<?> create(Authentication auth, @RequestBody @Validated MaintenanceDTO dto) {
        Long maintainerId = (Long) auth.getPrincipal();
        maintenanceService.create(maintainerId, dto);
        return Result.success();
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','MAINTAINER')")
    public Result<?> update(@PathVariable Long id, @RequestBody MaintenanceDTO dto) {
        dto.setId(id);
        maintenanceService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','MAINTAINER')")
    public Result<?> delete(@PathVariable Long id) {
        maintenanceService.delete(id);
        return Result.success();
    }

    @GetMapping("/{id}")
    public Result<?> get(@PathVariable Long id) {
        return Result.success(maintenanceService.getById(id));
    }

    @GetMapping
    public Result<?> list(@RequestParam(defaultValue = "1") int page,
                          @RequestParam(defaultValue = "10") int size,
                          @RequestParam(required = false) Long cameraId,
                          @RequestParam(required = false) Integer status) {
        return Result.success(maintenanceService.page(page, size, cameraId, status));
    }
}
