package com.camera.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("camera")
public class Camera {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String name;
    private String brand;
    private String model;
    private Long categoryId;
    private String pixels;
    private String lensModel;
    private String storageCapacity;
    private BigDecimal dailyPrice;
    private BigDecimal weeklyPrice;
    private BigDecimal monthlyPrice;
    private BigDecimal deposit;
    private String damageStandard;
    private Integer usageYears;
    private String location;
    private Integer totalStock;
    private Integer availableStock;
    private String coverImage;
    private String description;
    private Integer status;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updatedAt;
    @TableLogic
    private Integer deleted;
}
