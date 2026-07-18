package com.iqb.module.user.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.common.BusinessException;
import com.iqb.config.JwtUtil;
import com.iqb.module.user.dto.LoginRequest;
import com.iqb.module.user.dto.LoginResponse;
import com.iqb.module.user.dto.TokenRefreshRequest;
import com.iqb.module.user.dto.UserVO;
import com.iqb.module.user.entity.User;
import com.iqb.module.user.mapper.UserMapper;
import com.iqb.module.user.service.AuthService;
import io.jsonwebtoken.Claims;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final UserMapper userMapper;
    private final JwtUtil jwtUtil;
    private final PasswordEncoder passwordEncoder;

    @Override
    public LoginResponse login(LoginRequest request) {
        User user = userMapper.selectOne(
                new LambdaQueryWrapper<User>().eq(User::getUsername, request.getUsername())
        );
        if (user == null || !passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new BusinessException(401, "用户名或密码错误");
        }

        String token = jwtUtil.generateAccessToken(user.getId(), user.getUsername(), user.getRole());
        String refreshToken = jwtUtil.generateRefreshToken(user.getId());

        return LoginResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .expiresIn(7200L)
                .user(UserVO.from(user))
                .build();
    }

    @Override
    public LoginResponse refresh(TokenRefreshRequest request) {
        Claims claims;
        try {
            claims = jwtUtil.parseRefreshToken(request.getRefreshToken());
        } catch (Exception e) {
            throw new BusinessException(401, "refreshToken 无效或已过期");
        }

        Long userId = Long.valueOf(claims.getSubject());
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(401, "用户不存在");
        }

        String token = jwtUtil.generateAccessToken(user.getId(), user.getUsername(), user.getRole());
        String refreshToken = jwtUtil.generateRefreshToken(user.getId());

        return LoginResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .expiresIn(7200L)
                .user(UserVO.from(user))
                .build();
    }
}
