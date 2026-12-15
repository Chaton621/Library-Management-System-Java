package com.library.server.util;

import com.library.server.dao.UserDao;
import com.library.server.model.User;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/** Creates the first local administrator on a fresh database. */
public class AdminInitializer {
    private static final Logger logger = LoggerFactory.getLogger(AdminInitializer.class);
    private static final String ADMIN_USERNAME = "admin";

    public static void initialize() {
        UserDao userDao = new UserDao();
        if (userDao.findByUsername(ADMIN_USERNAME) != null) {
            return;
        }

        String password = System.getenv("LIBRARY_ADMIN_PASSWORD");
        if (password == null || password.isBlank()) {
            throw new IllegalStateException("Set LIBRARY_ADMIN_PASSWORD before the first server startup.");
        }

        User admin = new User(ADMIN_USERNAME, PasswordUtil.hashPassword(password), "ADMIN", "ACTIVE");
        Long id = userDao.insertUser(admin);
        logger.info("Initial administrator created: id={}, username={}", id, ADMIN_USERNAME);
    }
}
