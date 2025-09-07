package com.enterprise.chatbot.service;

import com.enterprise.chatbot.dto.ChatRequest;
import com.enterprise.chatbot.dto.ChatResponse;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.HttpServerErrorException;
import org.springframework.web.client.RestTemplate;

/**
 * Service to handle communication with Python LLM backend
 */
@Service
public class ChatbotService {

    private static final Logger logger = LoggerFactory.getLogger(ChatbotService.class);
    
    @Value("${chatbot.python.backend.url:http://localhost:8001}")
    private String pythonBackendUrl;
    
    @Value("${chatbot.timeout.seconds:30}")
    private int timeoutSeconds;
    
    private final RestTemplate restTemplate;
    private final ObjectMapper objectMapper;
    
    public ChatbotService() {
        this.restTemplate = new RestTemplate();
        this.objectMapper = new ObjectMapper();
    }
    
    /**
     * Process chat request by forwarding to Python backend
     */
    public ChatResponse processChat(ChatRequest request) {
        try {
            logger.info("Processing chat request: {}", request.getMessage());
            
            // Prepare headers
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            
            // Create HTTP entity
            HttpEntity<ChatRequest> entity = new HttpEntity<>(request, headers);
            
            // Make request to Python backend
            String url = pythonBackendUrl + "/api/v1/chat";
            ResponseEntity<ChatResponse> response = restTemplate.exchange(
                url,
                HttpMethod.POST,
                entity,
                ChatResponse.class
            );
            
            ChatResponse chatResponse = response.getBody();
            if (chatResponse != null) {
                logger.info("Successfully processed chat request");
                return chatResponse;
            } else {
                throw new RuntimeException("Empty response from Python backend");
            }
            
        } catch (HttpClientErrorException e) {
            logger.error("Client error calling Python backend: {}", e.getMessage());
            return createErrorResponse("Invalid request format. Please check your message and try again.");
            
        } catch (HttpServerErrorException e) {
            logger.error("Server error from Python backend: {}", e.getMessage());
            return createErrorResponse("The chatbot service is temporarily unavailable. Please try again later.");
            
        } catch (Exception e) {
            logger.error("Unexpected error processing chat request", e);
            return createErrorResponse("An unexpected error occurred. Please try again.");
        }
    }
    
    /**
     * Check health of Python backend
     */
    public boolean checkHealth() {
        try {
            String url = pythonBackendUrl + "/api/v1/health";
            ResponseEntity<String> response = restTemplate.getForEntity(url, String.class);
            return response.getStatusCode().is2xxSuccessful();
        } catch (Exception e) {
            logger.error("Health check failed", e);
            return false;
        }
    }
    
    /**
     * Get supported chart types from Python backend
     */
    public Object getSupportedChartTypes() {
        try {
            String url = pythonBackendUrl + "/api/v1/charts/types";
            ResponseEntity<Object> response = restTemplate.getForEntity(url, Object.class);
            return response.getBody();
        } catch (Exception e) {
            logger.error("Failed to get chart types", e);
            throw new RuntimeException("Failed to retrieve chart types");
        }
    }
    
    /**
     * Create error response
     */
    private ChatResponse createErrorResponse(String message) {
        ChatResponse response = new ChatResponse();
        response.setResponse(message);
        response.setSuccess(false);
        return response;
    }
}
