package com.camera.controller;

import com.camera.common.Result;
import com.camera.service.StatsService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/stats")
@RequiredArgsConstructor
public class StatsController {

    private final StatsService statsService;

    @GetMapping("/overview")
    public Result<?> overview() {
        return Result.success(statsService.overview());
    }

    @GetMapping("/rental-trend")
    public Result<?> rentalTrend() {
        return Result.success(statsService.rentalTrend());
    }

    @GetMapping("/popular-cameras")
    public Result<?> popularCameras() {
        return Result.success(statsService.popularCameras());
    }
}
