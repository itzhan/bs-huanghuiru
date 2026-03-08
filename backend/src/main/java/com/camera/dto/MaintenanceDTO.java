package com.camera.dto;

import lombok.Data;
import javax.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class MaintenanceDTO {
    private Long id;
    @NotNull(message = "相机ID不能为空")
    private Long cameraId;
    @NotNull(message = "维护类型不能为空")
    private Integer maintenanceType;
    private String maintenanceContent;
    private String faultReason;
    private BigDecimal maintenanceCost;
    @NotNull(message = "维护日期不能为空")
    private LocalDate maintenanceDate;
    private LocalDate nextMaintenanceDate;
    private Integer status;
    private String remark;
}
