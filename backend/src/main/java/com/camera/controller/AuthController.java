package com.camera.controller;

import com.camera.common.Result;
import com.camera.dto.LoginDTO;
import com.camera.dto.RegisterDTO;
import com.camera.entity.User;
import com.camera.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserService userService;

    @PostMapping("/login")
    public Result<?> login(@RequestBody @Validated LoginDTO dto) {
        return Result.success(userService.login(dto));
    }

    @PostMapping("/register")
    public Result<?> register(@RequestBody @Validated RegisterDTO dto) {
        userService.register(dto);
        return Result.success();
    }

    @GetMapping("/me")
    public Result<?> me(Authentication authentication) {
        Long userId = (Long) authentication.getPrincipal();
        User user = userService.getById(userId);
        // 返回 art-design-pro 框架期望的 UserInfo 格式
        Map<String, Object> info = new HashMap<>();
        info.put("userId", user.getId());
        info.put("userName", user.getUsername());
        info.put("realName", user.getRealName());
        info.put("email", user.getEmail());
        info.put("avatar", user.getAvatar());
        info.put("phone", user.getPhone());
        info.put("role", user.getRole());
        // 角色数组
        info.put("roles", Collections.singletonList("R_" + user.getRole()));
        // 按钮权限(简化处理：管理员拥有所有权限)
        List<String> buttons = new ArrayList<>();
        if ("ADMIN".equals(user.getRole())) {
            buttons.addAll(Arrays.asList("B_USER_MANAGE", "B_CAMERA_MANAGE", "B_ORDER_MANAGE",
                    "B_RETURN_MANAGE", "B_MAINTENANCE_MANAGE", "B_PAYMENT_MANAGE", "B_STATS", "B_CONFIG"));
        } else if ("MAINTAINER".equals(user.getRole())) {
            buttons.addAll(Arrays.asList("B_RETURN_MANAGE", "B_MAINTENANCE_MANAGE", "B_ORDER_MANAGE"));
        }
        info.put("buttons", buttons);
        return Result.success(info);
    }
}
