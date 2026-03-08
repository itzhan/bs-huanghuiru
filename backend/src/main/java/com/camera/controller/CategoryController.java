package com.camera.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.camera.common.Result;
import com.camera.entity.CameraCategory;
import com.camera.mapper.CameraCategoryMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/categories")
@RequiredArgsConstructor
public class CategoryController {

    private final CameraCategoryMapper categoryMapper;

    @GetMapping
    public Result<?> list(@RequestParam(required = false) Integer page,
                          @RequestParam(required = false) Integer size) {
        if (page != null && size != null) {
            return Result.success(categoryMapper.selectPage(new Page<>(page, size),
                    new LambdaQueryWrapper<CameraCategory>().orderByAsc(CameraCategory::getSortOrder)));
        }
        return Result.success(categoryMapper.selectList(
                new LambdaQueryWrapper<CameraCategory>().orderByAsc(CameraCategory::getSortOrder)));
    }

    @GetMapping("/{id}")
    public Result<?> get(@PathVariable Long id) {
        return Result.success(categoryMapper.selectById(id));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> create(@RequestBody CameraCategory category) {
        categoryMapper.insert(category);
        return Result.success();
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> update(@PathVariable Long id, @RequestBody CameraCategory category) {
        category.setId(id);
        categoryMapper.updateById(category);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<?> delete(@PathVariable Long id) {
        categoryMapper.deleteById(id);
        return Result.success();
    }
}
