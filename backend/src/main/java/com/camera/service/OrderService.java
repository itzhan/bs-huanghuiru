package com.camera.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.camera.common.BusinessException;
import com.camera.dto.OrderDTO;
import com.camera.entity.Camera;
import com.camera.entity.RentalOrder;
import com.camera.mapper.CameraMapper;
import com.camera.mapper.RentalOrderMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.concurrent.atomic.AtomicLong;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final RentalOrderMapper orderMapper;
    private final CameraMapper cameraMapper;
    private static final AtomicLong SEQ = new AtomicLong(100);

    @Transactional
    public RentalOrder create(Long userId, OrderDTO dto) {
        Camera camera = cameraMapper.selectById(dto.getCameraId());
        if (camera == null) throw new BusinessException("相机不存在");
        if (camera.getAvailableStock() <= 0) throw new BusinessException("库存不足");
        if (dto.getStartDate().isBefore(LocalDate.now())) throw new BusinessException("开始日期不能早于今天");
        if (!dto.getEndDate().isAfter(dto.getStartDate())) throw new BusinessException("结束日期必须晚于开始日期");

        long days = ChronoUnit.DAYS.between(dto.getStartDate(), dto.getEndDate()) + 1;
        BigDecimal rentalFee;
        if (dto.getRentalType() == 3 && camera.getMonthlyPrice() != null) {
            rentalFee = camera.getMonthlyPrice().multiply(BigDecimal.valueOf(Math.ceil(days / 30.0)));
        } else if (dto.getRentalType() == 2 && camera.getWeeklyPrice() != null) {
            rentalFee = camera.getWeeklyPrice().multiply(BigDecimal.valueOf(Math.ceil(days / 7.0)));
        } else {
            rentalFee = camera.getDailyPrice().multiply(BigDecimal.valueOf(days));
        }
        BigDecimal deliveryFee = dto.getPickupMethod() == 2 ? new BigDecimal("30") : BigDecimal.ZERO;

        RentalOrder order = new RentalOrder();
        order.setOrderNo("ORD" + DateTimeFormatter.ofPattern("yyyyMMdd").format(LocalDate.now()) + String.format("%03d", SEQ.incrementAndGet()));
        order.setUserId(userId);
        order.setCameraId(dto.getCameraId());
        order.setCameraName(camera.getName());
        order.setRentalType(dto.getRentalType());
        order.setRentalDays((int) days);
        order.setStartDate(dto.getStartDate());
        order.setEndDate(dto.getEndDate());
        order.setPickupMethod(dto.getPickupMethod());
        order.setDeliveryAddress(dto.getDeliveryAddress());
        order.setRentalFee(rentalFee);
        order.setDeliveryFee(deliveryFee);
        order.setDeposit(camera.getDeposit());
        order.setDamageFee(BigDecimal.ZERO);
        order.setTotalAmount(rentalFee.add(deliveryFee).add(camera.getDeposit()));
        order.setRemark(dto.getRemark());
        order.setStatus(0);
        orderMapper.insert(order);

        // 减库存
        camera.setAvailableStock(camera.getAvailableStock() - 1);
        cameraMapper.updateById(camera);
        return order;
    }

    public Page<RentalOrder> page(int page, int size, Long userId, Integer status, String keyword) {
        LambdaQueryWrapper<RentalOrder> wrapper = new LambdaQueryWrapper<>();
        if (userId != null) wrapper.eq(RentalOrder::getUserId, userId);
        if (status != null) wrapper.eq(RentalOrder::getStatus, status);
        if (keyword != null && !keyword.isEmpty()) {
            wrapper.and(w -> w.like(RentalOrder::getOrderNo, keyword)
                    .or().like(RentalOrder::getCameraName, keyword));
        }
        wrapper.orderByDesc(RentalOrder::getCreatedAt);
        return orderMapper.selectPage(new Page<>(page, size), wrapper);
    }

    public RentalOrder getById(Long id) {
        return orderMapper.selectById(id);
    }

    @Transactional
    public void cancel(Long id, Long userId) {
        RentalOrder order = orderMapper.selectById(id);
        if (order == null) throw new BusinessException("订单不存在");
        if (!order.getUserId().equals(userId)) throw new BusinessException("无权操作");
        if (order.getStatus() > 1) throw new BusinessException("当前状态不可取消");
        order.setStatus(5);
        orderMapper.updateById(order);
        // 恢复库存
        Camera camera = cameraMapper.selectById(order.getCameraId());
        if (camera != null) {
            camera.setAvailableStock(camera.getAvailableStock() + 1);
            cameraMapper.updateById(camera);
        }
    }

    @Transactional
    public void updateStatus(Long id, Integer status) {
        RentalOrder order = orderMapper.selectById(id);
        if (order == null) throw new BusinessException("订单不存在");
        order.setStatus(status);
        orderMapper.updateById(order);
        // 完成时恢复库存
        if (status == 4) {
            Camera camera = cameraMapper.selectById(order.getCameraId());
            if (camera != null) {
                camera.setAvailableStock(camera.getAvailableStock() + 1);
                cameraMapper.updateById(camera);
            }
        }
    }
}
