package com.camera.dto;

import lombok.Data;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;
import java.math.BigDecimal;

@Data
public class CameraDTO {
    private Long id;
    @NotBlank(message = "相机名称不能为空")
    private String name;
    @NotBlank(message = "品牌不能为空")
    private String brand;
    @NotBlank(message = "型号不能为空")
    private String model;
    @NotNull(message = "分类不能为空")
    private Long categoryId;
    private String pixels;
    private String lensModel;
    private String storageCapacity;
    @NotNull(message = "日租金不能为空")
    private BigDecimal dailyPrice;
    private BigDecimal weeklyPrice;
    private BigDecimal monthlyPrice;
    @NotNull(message = "押金不能为空")
    private BigDecimal deposit;
    private String damageStandard;
    private Integer usageYears;
    private String location;
    private Integer totalStock;
    private String coverImage;
    private String description;
    private Integer status;
}
