package com.tuna.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class Config {
    
    @Value("${db.host:127.0.0.1}")
    private String dbHost;
    
    @Value("${db.port:6666}")
    private String dbPort;
    
    @Value("${db.user:agile}")
    private String dbUser;
    
    @Value("${db.password:agile}")
    private String dbPassword;
    
    @Value("${db.name:tuna}")
    private String dbName;
    
    @Value("${api.port:8912}")
    private String apiPort;
    
    @Value("${admin.port:8913}")
    private String adminPort;

    public String getDbHost() {
        return dbHost;
    }

    public String getDbPort() {
        return dbPort;
    }

    public String getDbUser() {
        return dbUser;
    }

    public String getDbPassword() {
        return dbPassword;
    }

    public String getDbName() {
        return dbName;
    }

    public String getApiPort() {
        return apiPort;
    }

    public String getAdminPort() {
        return adminPort;
    }

    public String getJdbcUrl() {
        return String.format("jdbc:mysql://%s:%s/%s?useUnicode=true&characterEncoding=UTF-8&useSSL=false&serverTimezone=Asia/Shanghai",
                dbHost, dbPort, dbName);
    }
}

