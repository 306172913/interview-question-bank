package com.iqb.module.user.service;

import com.iqb.module.user.dto.LoginRequest;
import com.iqb.module.user.dto.LoginResponse;
import com.iqb.module.user.dto.TokenRefreshRequest;

public interface AuthService {
    LoginResponse login(LoginRequest request);
    LoginResponse refresh(TokenRefreshRequest request);
}
