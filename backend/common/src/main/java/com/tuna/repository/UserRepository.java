package com.tuna.repository;

import com.tuna.models.UserInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.List;

@Repository
public class UserRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private final RowMapper<UserInfo> userRowMapper = (rs, rowNum) -> {
        UserInfo user = new UserInfo();
        user.setId(rs.getLong("id"));
        user.setName(rs.getString("name"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setHobby(rs.getString("hobby"));
        user.setAge(rs.getInt("age"));
        user.setAddress(rs.getString("address"));
        user.setStatus(rs.getString("status"));
        user.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        user.setUpdatedAt(rs.getTimestamp("updated_at").toLocalDateTime());
        return user;
    };

    public Long createUserInfo(UserInfo user) {
        String sql = "INSERT INTO user_info_tab (name, email, phone, hobby, age, address, status, created_at, updated_at) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        LocalDateTime now = LocalDateTime.now();
        KeyHolder keyHolder = new GeneratedKeyHolder();
        
        jdbcTemplate.update(connection -> {
            PreparedStatement ps = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPhone());
            ps.setString(4, user.getHobby());
            ps.setInt(5, user.getAge());
            ps.setString(6, user.getAddress());
            ps.setString(7, "pending");
            ps.setObject(8, now);
            ps.setObject(9, now);
            return ps;
        }, keyHolder);
        
        return keyHolder.getKey().longValue();
    }

    public List<UserInfo> getAllUsers() {
        String sql = "SELECT id, name, email, phone, hobby, age, address, status, created_at, updated_at " +
                     "FROM user_info_tab ORDER BY created_at DESC";
        return jdbcTemplate.query(sql, userRowMapper);
    }

    public UserInfo getUserById(Long id) {
        String sql = "SELECT id, name, email, phone, hobby, age, address, status, created_at, updated_at " +
                     "FROM user_info_tab WHERE id = ?";
        List<UserInfo> users = jdbcTemplate.query(sql, userRowMapper, id);
        return users.isEmpty() ? null : users.get(0);
    }

    public void updateUserStatus(Long id, String status) {
        String sql = "UPDATE user_info_tab SET status = ?, updated_at = ? WHERE id = ?";
        jdbcTemplate.update(sql, status, LocalDateTime.now(), id);
    }

    public void deleteUser(Long id) {
        String sql = "DELETE FROM user_info_tab WHERE id = ?";
        jdbcTemplate.update(sql, id);
    }
}

