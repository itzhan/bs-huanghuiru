package com.camera.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@TableName("rental_order")
public class RentalOrder {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String orderNo;
    private Long userId;
    private Long cameraId;
    private String cameraName;
    private Integer rentalType;
    private Integer rentalDays;
    private LocalDate startDate;
    private LocalDate endDate;
    private Integer pickupMethod;
    private String deliveryAddress;
    private BigDecimal rentalFee;
    private BigDecimal deliveryFee;
    private BigDecimal deposit;
    private BigDecimal damageFee;
    private BigDecimal totalAmount;
    private Integer status;
    private String remark;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updatedAt;
    @TableLogic
    private Integer deleted;
}
