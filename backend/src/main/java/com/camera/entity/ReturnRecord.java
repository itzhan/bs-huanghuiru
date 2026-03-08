package com.camera.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("return_record")
public class ReturnRecord {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long orderId;
    private Long maintainerId;
    private String appearanceCheck;
    private String performanceCheck;
    private String accessoryCheck;
    private String damageDescription;
    private BigDecimal damageFee;
    private Integer checkResult;
    private String checkImages;
    private LocalDateTime returnTime;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updatedAt;
}
