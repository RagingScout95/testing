package com.enterprise.chatbot.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Size;

/**
 * Request DTO for chat interactions
 */
public class ChatRequest {
    
    @NotBlank(message = "Message cannot be empty")
    @Size(max = 500, message = "Message cannot exceed 500 characters")
    private String message;
    
    @JsonProperty("include_chart")
    private Boolean includeChart = true;
    
    @JsonProperty("chart_format")
    private String chartFormat = "both"; // png, chartjs, or both
    
    public ChatRequest() {}
    
    public ChatRequest(String message) {
        this.message = message;
    }
    
    public String getMessage() {
        return message;
    }
    
    public void setMessage(String message) {
        this.message = message;
    }
    
    public Boolean getIncludeChart() {
        return includeChart;
    }
    
    public void setIncludeChart(Boolean includeChart) {
        this.includeChart = includeChart;
    }
    
    public String getChartFormat() {
        return chartFormat;
    }
    
    public void setChartFormat(String chartFormat) {
        this.chartFormat = chartFormat;
    }
    
    @Override
    public String toString() {
        return "ChatRequest{" +
                "message='" + message + '\'' +
                ", includeChart=" + includeChart +
                ", chartFormat='" + chartFormat + '\'' +
                '}';
    }
}
