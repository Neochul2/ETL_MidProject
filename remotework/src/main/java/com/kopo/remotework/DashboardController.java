package com.kopo.remotework;

import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;

@Controller
public class DashboardController {

    @Autowired
    private DashboardService dashboardService;

    @RequestMapping(value = "/dashboard", method = RequestMethod.GET)
    public String dashboard() {
        return "dashboard";
    }

    @RequestMapping(value = "/run-etl", method = RequestMethod.GET, produces = "application/json; charset=utf8")
    @ResponseBody
    public String runEtl() {
        return dashboardService.runEtl();
    }

    @RequestMapping(value = "/data/raw", method = RequestMethod.GET)
    @ResponseBody
    public List<Map<String, Object>> getRawData() {
        return dashboardService.getRawData();
    }

    @RequestMapping(value = "/data/clean", method = RequestMethod.GET)
    @ResponseBody
    public List<Map<String, Object>> getCleanData() {
        return dashboardService.getCleanData();
    }

    @RequestMapping(value = "/data/clean/search", method = RequestMethod.GET)
    @ResponseBody
    public List<Map<String, Object>> searchCleanData(String id) {
        return dashboardService.searchCleanData(id);
    }

    @RequestMapping(value = "/data/summary", method = RequestMethod.GET)
    @ResponseBody
    public List<Map<String, Object>> getSummary() {
        return dashboardService.getSummary();
    }
}
