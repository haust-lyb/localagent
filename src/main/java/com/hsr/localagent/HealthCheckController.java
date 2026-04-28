package com.hsr.localagent;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;


@RestController
public class HealthCheckController {

    @GetMapping("/")
    @ResponseBody
    public String index() {
        return "OK";
    }
}
