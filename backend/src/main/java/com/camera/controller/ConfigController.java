package com.camera.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.camera.common.Result;
import com.camera.entity.SystemConfig;
import com.camera.mapper.SystemConfigMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/configs")
@RequiredArgsConstructor
public class ConfigController {

    private final SystemConfigMapper configMapper;

    @GetMapping
    public Result<?> list() {
        List<SystemConfig> configs = configMapper.selectList(new LambdaQueryWrapper<>());
        return Result.success(configs);
    }

    @GetMapping("/{key}")
    public Result<?> get(@PathVariable String key) {
        SystemConfig config = configMapper.selectOne(
                new LambdaQueryWrapper<SystemConfig>().eq(SystemConfig::getConfigKey, key));
        return Result.success(config);
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> create(@RequestBody SystemConfig config) {
        configMapper.insert(config);
        return Result.success();
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> update(@PathVariable Long id, @RequestBody SystemConfig config) {
        config.setId(id);
        configMapper.updateById(config);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> delete(@PathVariable Long id) {
        configMapper.deleteById(id);
        return Result.success();
    }
}
