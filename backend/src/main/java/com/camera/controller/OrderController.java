package com.camera.controller;

import com.camera.common.Result;
import com.camera.dto.OrderDTO;
import com.camera.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    public Result<?> create(Authentication auth, @RequestBody @Validated OrderDTO dto) {
        Long userId = (Long) auth.getPrincipal();
        return Result.success(orderService.create(userId, dto));
    }

    @GetMapping
    public Result<?> list(Authentication auth,
                          @RequestParam(defaultValue = "1") int page,
                          @RequestParam(defaultValue = "10") int size,
                          @RequestParam(required = false) Integer status,
                          @RequestParam(required = false) String keyword,
                          @RequestParam(required = false) Long userId) {
        String role = auth.getAuthorities().iterator().next().getAuthority();
        Long currentUserId = (Long) auth.getPrincipal();
        // 普通用户只能看自己的订单
        if ("ROLE_USER".equals(role)) {
            userId = currentUserId;
        }
        return Result.success(orderService.page(page, size, userId, status, keyword));
    }

    @GetMapping("/{id}")
    public Result<?> get(@PathVariable Long id) {
        return Result.success(orderService.getById(id));
    }

    @PutMapping("/{id}/cancel")
    public Result<?> cancel(@PathVariable Long id, Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        orderService.cancel(id, userId);
        return Result.success();
    }

    @PutMapping("/{id}/status")
    @PreAuthorize("hasAnyRole('ADMIN','MAINTAINER')")
    public Result<?> updateStatus(@PathVariable Long id, @RequestParam Integer status) {
        orderService.updateStatus(id, status);
        return Result.success();
    }
}
