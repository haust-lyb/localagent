package com.hsr.localagent;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;

import java.awt.Desktop;
import java.awt.desktop.QuitEvent;
import java.awt.desktop.QuitResponse;

@SpringBootApplication
public class LocalagentApplication {

    public static void main(String[] args) {
        SpringApplication application = new SpringApplication(LocalagentApplication.class);

        // macOS 上需要禁用 headless 模式，以便 AWT 初始化，
        // 从而通知 macOS 应用已启动完成，避免 Dock 图标一直跳动
        if (System.getProperty("os.name").toLowerCase().contains("mac")) {
            application.setHeadless(false);
        }

        application.run(args);
    }

    @EventListener(ApplicationReadyEvent.class)
    public void onApplicationReady(ApplicationReadyEvent event) {
        // QuitHandler 仅在 macOS 上有实际效果，Windows 无需 AWT 初始化
        String osName = System.getProperty("os.name").toLowerCase();
        if (osName.contains("mac") && Desktop.isDesktopSupported()) {
            Desktop desktop = Desktop.getDesktop();
            desktop.setQuitHandler((QuitEvent e, QuitResponse response) -> {
                event.getApplicationContext().close();
                response.performQuit();
            });
        }
    }

}
