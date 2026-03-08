package com.camera.controller;

import com.camera.common.Result;
import com.camera.service.PaymentService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    @PostMapping
    public Result<?> pay(Authentication auth,
                         @RequestParam Long orderId,
                         @RequestParam(defaultValue = "1") Integer paymentMethod) {
        Long userId = (Long) auth.getPrincipal();
        return Result.success(paymentService.pay(userId, orderId, paymentMethod));
    }

    @PutMapping("/{id}/refund")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> refund(@PathVariable Long id) {
        paymentService.refund(id);
        return Result.success();
    }

    @GetMapping
    public Result<?> list(@RequestParam(defaultValue = "1") int page,
                          @RequestParam(defaultValue = "10") int size,
                          @RequestParam(required = false) Long orderId,
                          @RequestParam(required = false) Long userId) {
        return Result.success(paymentService.page(page, size, orderId, userId));
    }

    @GetMapping("/{id}")
    public Result<?> get(@PathVariable Long id) {
        return Result.success(paymentService.getById(id));
    }
}
