package com.iqb.config;

import cn.hutool.json.JSONUtil;
import com.iqb.common.Result;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

@Slf4j
@Component
@RequiredArgsConstructor
public class JwtAuthFilter extends OncePerRequestFilter {

    private final JwtUtil jwtUtil;

    private static final List<String> PUBLIC_GET_PREFIXES = List.of(
            "/api/v1/problems",
            "/api/v1/solutions",
            "/api/v1/tags",
            "/api/v1/search",
            "/api/v1/source"
    );

    private static final List<String> PUBLIC_POST_PATHS = List.of(
            "/api/v1/auth/login",
            "/api/v1/auth/refresh"
    );

    private static final List<String> ADMIN_PATH_PREFIXES = List.of(
            "/api/v1/admin"
    );

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain)
            throws ServletException, IOException {

        String path = request.getRequestURI();
        String method = request.getMethod();

        // Public GET endpoints (browsing) don't require auth
        if ("GET".equalsIgnoreCase(method) && isPublicGetPath(path)) {
            filterChain.doFilter(request, response);
            return;
        }

        // Public POST endpoints (login/refresh) don't require auth
        if (isPublicPostPath(path)) {
            filterChain.doFilter(request, response);
            return;
        }

        // All other requests require authentication
        String token = extractToken(request);
        if (token == null) {
            sendError(response, 401, "未提供认证令牌");
            return;
        }

        try {
            Claims claims = jwtUtil.parseAccessToken(token);
            String role = claims.get("role", String.class);
            request.setAttribute("userId", Long.valueOf(claims.getSubject()));
            request.setAttribute("username", claims.get("username", String.class));
            request.setAttribute("role", role);

            // Admin API 角色校验
            if (isAdminPath(path) && !"admin".equalsIgnoreCase(role)) {
                sendError(response, 403, "需要管理员权限");
                return;
            }
        } catch (ExpiredJwtException e) {
            sendError(response, 401, "Token 已过期，请刷新");
            return;
        } catch (JwtException e) {
            sendError(response, 401, "Token 无效");
            return;
        }

        filterChain.doFilter(request, response);
    }

    private boolean isPublicGetPath(String path) {
        return PUBLIC_GET_PREFIXES.stream().anyMatch(prefix ->
                path.equals(prefix) || path.startsWith(prefix + "/"));
    }

    private boolean isPublicPostPath(String path) {
        return PUBLIC_POST_PATHS.contains(path);
    }

    private boolean isAdminPath(String path) {
        return ADMIN_PATH_PREFIXES.stream().anyMatch(path::startsWith);
    }

    private String extractToken(HttpServletRequest request) {
        String bearer = request.getHeader("Authorization");
        if (StringUtils.hasText(bearer) && bearer.startsWith("Bearer ")) {
            return bearer.substring(7);
        }
        return null;
    }

    private void sendError(HttpServletResponse response, int code, String message) throws IOException {
        response.setStatus(code);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write(JSONUtil.toJsonStr(Result.error(code, message)));
    }
}
