package com.safari.tms.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ViewControllerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class FrontendRoutes implements WebMvcConfigurer {

    // BrowserRouter handles these public HTML entry points. API access is checked independently.
    static final String[] PATHS = {
            "/", "/login", "/register", "/safaris/**", "/my-trips/**", "/my-support",
            "/invoices/**", "/account", "/browse", "/packages/**", "/my-bookings/**", "/staff/**"
    };

    @Override
    public void addViewControllers(ViewControllerRegistry registry) {
        for (String path : PATHS) {
            registry.addViewController(path).setViewName("forward:/index.html");
        }
    }
}
