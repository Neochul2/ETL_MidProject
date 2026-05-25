package com.kopo.remotework;

import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

@Service
public class DashboardService {

    private static final String FASTAPI_ETL_URL = "http://localhost:8000/etl";

    @Autowired
    @Qualifier("pgJdbcTemplate")
    private JdbcTemplate pgJdbcTemplate;

    @Autowired
    @Qualifier("mysqlJdbcTemplate")
    private JdbcTemplate mysqlJdbcTemplate;

    public String runEtl() {
        RestTemplate restTemplate = new RestTemplate();
        try {
            return restTemplate.getForObject(FASTAPI_ETL_URL, String.class);
        } catch (Exception e) {
            return "{\"message\": \"FastAPI \ud638\ucd9c \uc2e4\ud328: " + e.getMessage() + "\"}";
        }
    }

    public List<Map<String, Object>> getRawData() {
        return pgJdbcTemplate.queryForList("SELECT * FROM employee_raw");
    }

    public List<Map<String, Object>> getCleanData() {
        return mysqlJdbcTemplate.queryForList("SELECT * FROM employee_clean");
    }

    public List<Map<String, Object>> searchCleanData(String id) {
        String sql = "SELECT * FROM employee_clean WHERE `\uC0AC\uBC88` = ?";
        return mysqlJdbcTemplate.queryForList(sql, id);
    }

    public List<Map<String, Object>> getSummary() {
        return mysqlJdbcTemplate.queryForList("SELECT * FROM employee_department_summary");
    }
}
