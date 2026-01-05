package com.tuna.models;

import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Pattern;

public class UpdateStatusRequest {
    @NotBlank(message = "状态不能为空")
    @Pattern(regexp = "approved|rejected", message = "状态必须是approved或rejected")
    private String status;

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}

