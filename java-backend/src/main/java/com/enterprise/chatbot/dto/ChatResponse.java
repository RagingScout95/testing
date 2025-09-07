package com.enterprise.chatbot.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.util.List;
import java.util.Map;

/**
 * Response DTO for chat interactions
 */
public class ChatResponse {
    
    private String response;
    private List<Map<String, Object>> data;
    private Map<String, Object> chart;
    
    @JsonProperty("sql_query")
    private String sqlQuery;
    
    @JsonProperty("chart_type")
    private String chartType;
    
    private Boolean success = true;
    
    public ChatResponse() {}
    
    public String getResponse() {
        return response;
    }
    
    public void setResponse(String response) {
        this.response = response;
    }
    
    public List<Map<String, Object>> getData() {
        return data;
    }
    
    public void setData(List<Map<String, Object>> data) {
        this.data = data;
    }
    
    public Map<String, Object> getChart() {
        return chart;
    }
    
    public void setChart(Map<String, Object> chart) {
        this.chart = chart;
    }
    
    public String getSqlQuery() {
        return sqlQuery;
    }
    
    public void setSqlQuery(String sqlQuery) {
        this.sqlQuery = sqlQuery;
    }
    
    public String getChartType() {
        return chartType;
    }
    
    public void setChartType(String chartType) {
        this.chartType = chartType;
    }
    
    public Boolean getSuccess() {
        return success;
    }
    
    public void setSuccess(Boolean success) {
        this.success = success;
    }
    
    @Override
    public String toString() {
        return "ChatResponse{" +
                "response='" + response + '\'' +
                ", dataSize=" + (data != null ? data.size() : 0) +
                ", hasChart=" + (chart != null) +
                ", chartType='" + chartType + '\'' +
                ", success=" + success +
                '}';
    }
}
