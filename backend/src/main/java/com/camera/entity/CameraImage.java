package com.camera.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("camera_image")
public class CameraImage {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long cameraId;
    private String imageUrl;
    private Integer imageType;
    private Integer sortOrder;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;
}
