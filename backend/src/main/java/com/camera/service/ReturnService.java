package com.camera.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.camera.common.BusinessException;
import com.camera.dto.ReturnCheckDTO;
import com.camera.entity.RentalOrder;
import com.camera.entity.ReturnRecord;
import com.camera.mapper.RentalOrderMapper;
import com.camera.mapper.ReturnRecordMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class ReturnService {

    private final ReturnRecordMapper returnRecordMapper;
    private final RentalOrderMapper orderMapper;

    @Transactional
    public void checkReturn(Long maintainerId, ReturnCheckDTO dto) {
        RentalOrder order = orderMapper.selectById(dto.getOrderId());
        if (order == null) throw new BusinessException("订单不存在");

        ReturnRecord record = new ReturnRecord();
        record.setOrderId(dto.getOrderId());
        record.setMaintainerId(maintainerId);
        record.setAppearanceCheck(dto.getAppearanceCheck());
        record.setPerformanceCheck(dto.getPerformanceCheck());
        record.setAccessoryCheck(dto.getAccessoryCheck());
        record.setDamageDescription(dto.getDamageDescription());
        record.setDamageFee(dto.getDamageFee() != null ? dto.getDamageFee() : BigDecimal.ZERO);
        record.setCheckResult(dto.getCheckResult());
        record.setCheckImages(dto.getCheckImages());
        record.setReturnTime(LocalDateTime.now());
        returnRecordMapper.insert(record);

        // 更新订单状态为已完成，更新赔偿费
        order.setStatus(4);
        if (dto.getDamageFee() != null && dto.getDamageFee().compareTo(BigDecimal.ZERO) > 0) {
            order.setDamageFee(dto.getDamageFee());
            order.setTotalAmount(order.getTotalAmount().add(dto.getDamageFee()));
        }
        orderMapper.updateById(order);
    }

    public Page<ReturnRecord> page(int page, int size, Long orderId) {
        LambdaQueryWrapper<ReturnRecord> wrapper = new LambdaQueryWrapper<>();
        if (orderId != null) wrapper.eq(ReturnRecord::getOrderId, orderId);
        wrapper.orderByDesc(ReturnRecord::getCreatedAt);
        return returnRecordMapper.selectPage(new Page<>(page, size), wrapper);
    }

    public ReturnRecord getById(Long id) {
        return returnRecordMapper.selectById(id);
    }

    public ReturnRecord getByOrderId(Long orderId) {
        return returnRecordMapper.selectOne(new LambdaQueryWrapper<ReturnRecord>()
                .eq(ReturnRecord::getOrderId, orderId));
    }
}
