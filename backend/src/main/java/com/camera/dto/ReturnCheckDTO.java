package com.camera.dto;

import lombok.Data;
import javax.validation.constraints.NotNull;
import java.math.BigDecimal;

@Data
public class ReturnCheckDTO {
    @NotNull(message = "订单ID不能为空")
    private Long orderId;
    private String appearanceCheck;
    private String performanceCheck;
    private String accessoryCheck;
    private String damageDescription;
    private BigDecimal damageFee;
    @NotNull(message = "检查结果不能为空")
    private Integer checkResult;
    private String checkImages;
}
