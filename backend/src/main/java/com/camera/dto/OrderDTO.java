package com.camera.dto;

import lombok.Data;
import javax.validation.constraints.NotNull;
import java.time.LocalDate;

@Data
public class OrderDTO {
    @NotNull(message = "相机ID不能为空")
    private Long cameraId;
    @NotNull(message = "租赁类型不能为空")
    private Integer rentalType;
    @NotNull(message = "开始日期不能为空")
    private LocalDate startDate;
    @NotNull(message = "结束日期不能为空")
    private LocalDate endDate;
    @NotNull(message = "取还方式不能为空")
    private Integer pickupMethod;
    private String deliveryAddress;
    private String remark;
}
