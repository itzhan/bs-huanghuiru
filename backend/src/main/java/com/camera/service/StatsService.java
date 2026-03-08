package com.camera.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.camera.entity.*;
import com.camera.mapper.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class StatsService {

    private final RentalOrderMapper orderMapper;
    private final CameraMapper cameraMapper;
    private final UserMapper userMapper;
    private final PaymentMapper paymentMapper;
    private final MaintenanceRecordMapper maintenanceMapper;

    public Map<String, Object> overview() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalCameras", cameraMapper.selectCount(new LambdaQueryWrapper<>()));
        stats.put("totalUsers", userMapper.selectCount(new LambdaQueryWrapper<User>().eq(User::getRole, "USER")));
        stats.put("totalOrders", orderMapper.selectCount(new LambdaQueryWrapper<>()));
        stats.put("activeOrders", orderMapper.selectCount(new LambdaQueryWrapper<RentalOrder>().in(RentalOrder::getStatus, 1, 2, 3)));

        // 计算总营收
        List<Payment> payments = paymentMapper.selectList(new LambdaQueryWrapper<Payment>().eq(Payment::getStatus, 1));
        BigDecimal totalRevenue = payments.stream().map(Payment::getAmount).reduce(BigDecimal.ZERO, BigDecimal::add);
        stats.put("totalRevenue", totalRevenue);

        // 本月订单数
        LocalDateTime monthStart = LocalDate.now().withDayOfMonth(1).atStartOfDay();
        stats.put("monthOrders", orderMapper.selectCount(new LambdaQueryWrapper<RentalOrder>().ge(RentalOrder::getCreatedAt, monthStart)));

        return stats;
    }

    public List<Map<String, Object>> rentalTrend() {
        List<RentalOrder> orders = orderMapper.selectList(new LambdaQueryWrapper<RentalOrder>()
                .ge(RentalOrder::getCreatedAt, LocalDate.now().minusMonths(6).atStartOfDay()));
        Map<String, Long> grouped = orders.stream()
                .collect(Collectors.groupingBy(o -> o.getCreatedAt().toLocalDate().withDayOfMonth(1).toString(), Collectors.counting()));
        List<Map<String, Object>> result = new ArrayList<>();
        for (int i = 5; i >= 0; i--) {
            String month = LocalDate.now().minusMonths(i).withDayOfMonth(1).toString();
            Map<String, Object> item = new HashMap<>();
            item.put("month", month);
            item.put("count", grouped.getOrDefault(month, 0L));
            result.add(item);
        }
        return result;
    }

    public List<Map<String, Object>> popularCameras() {
        List<RentalOrder> orders = orderMapper.selectList(new LambdaQueryWrapper<>());
        Map<Long, Long> grouped = orders.stream()
                .collect(Collectors.groupingBy(RentalOrder::getCameraId, Collectors.counting()));
        return grouped.entrySet().stream()
                .sorted(Map.Entry.<Long, Long>comparingByValue().reversed())
                .limit(10)
                .map(entry -> {
                    Camera camera = cameraMapper.selectById(entry.getKey());
                    Map<String, Object> item = new HashMap<>();
                    item.put("cameraId", entry.getKey());
                    item.put("cameraName", camera != null ? camera.getName() : "已删除");
                    item.put("rentalCount", entry.getValue());
                    return item;
                })
                .collect(Collectors.toList());
    }
}
