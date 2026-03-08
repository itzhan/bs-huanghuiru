package com.camera.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@TableName("maintenance_record")
public class MaintenanceRecord {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long cameraId;
    private Long maintainerId;
    private Integer maintenanceType;
    private String maintenanceContent;
    private String faultReason;
    private BigDecimal maintenanceCost;
    private LocalDate maintenanceDate;
    private LocalDate nextMaintenanceDate;
    private Integer status;
    private String remark;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updatedAt;
}
