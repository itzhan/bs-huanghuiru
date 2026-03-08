package com.camera.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.camera.entity.Payment;
import com.camera.entity.RentalOrder;
import com.camera.mapper.PaymentMapper;
import com.camera.mapper.RentalOrderMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PaymentService {

    private final PaymentMapper paymentMapper;
    private final RentalOrderMapper orderMapper;

    @Transactional
    public Payment pay(Long userId, Long orderId, Integer paymentMethod) {
        RentalOrder order = orderMapper.selectById(orderId);
        if (order == null || order.getStatus() != 0) {
            throw new com.camera.common.BusinessException("订单不存在或状态异常");
        }
        Payment payment = new Payment();
        payment.setOrderId(orderId);
        payment.setUserId(userId);
        payment.setPaymentNo("PAY" + UUID.randomUUID().toString().replace("-", "").substring(0, 16).toUpperCase());
        payment.setPaymentMethod(paymentMethod);
        payment.setPaymentType(1);
        payment.setAmount(order.getTotalAmount());
        payment.setStatus(1);
        payment.setPaidAt(LocalDateTime.now());
        paymentMapper.insert(payment);

        order.setStatus(1);
        orderMapper.updateById(order);
        return payment;
    }

    @Transactional
    public void refund(Long paymentId) {
        Payment payment = paymentMapper.selectById(paymentId);
        if (payment == null) throw new com.camera.common.BusinessException("支付记录不存在");
        payment.setStatus(2);
        paymentMapper.updateById(payment);
    }

    public Page<Payment> page(int page, int size, Long orderId, Long userId) {
        LambdaQueryWrapper<Payment> wrapper = new LambdaQueryWrapper<>();
        if (orderId != null) wrapper.eq(Payment::getOrderId, orderId);
        if (userId != null) wrapper.eq(Payment::getUserId, userId);
        wrapper.orderByDesc(Payment::getCreatedAt);
        return paymentMapper.selectPage(new Page<>(page, size), wrapper);
    }

    public Payment getById(Long id) {
        return paymentMapper.selectById(id);
    }
}
