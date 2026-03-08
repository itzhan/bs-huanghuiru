package com.camera.controller;

import com.camera.common.Result;
import com.camera.dto.ReturnCheckDTO;
import com.camera.service.ReturnService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/returns")
@RequiredArgsConstructor
public class ReturnController {

    private final ReturnService returnService;

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','MAINTAINER')")
    public Result<?> checkReturn(Authentication auth, @RequestBody @Validated ReturnCheckDTO dto) {
        Long maintainerId = (Long) auth.getPrincipal();
        returnService.checkReturn(maintainerId, dto);
        return Result.success();
    }

    @GetMapping
    public Result<?> list(@RequestParam(defaultValue = "1") int page,
                          @RequestParam(defaultValue = "10") int size,
                          @RequestParam(required = false) Long orderId) {
        return Result.success(returnService.page(page, size, orderId));
    }

    @GetMapping("/{id}")
    public Result<?> get(@PathVariable Long id) {
        return Result.success(returnService.getById(id));
    }

    @GetMapping("/order/{orderId}")
    public Result<?> getByOrder(@PathVariable Long orderId) {
        return Result.success(returnService.getByOrderId(orderId));
    }
}
