package com.enterprise.chatbot.controller;

import com.enterprise.chatbot.dto.ChatRequest;
import com.enterprise.chatbot.dto.ChatResponse;
import com.enterprise.chatbot.service.ChatbotService;
import javax.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/**
 * REST Controller for chatbot interactions
 * Serves as a proxy between Angular frontend and Python LLM backend
 */
@RestController
@RequestMapping("/api/chatbot")
@CrossOrigin(origins = {"http://localhost:4200"})
public class ChatbotController {

    @Autowired
    private ChatbotService chatbotService;

    /**
     * Main chat endpoint that forwards requests to Python backend
     */
    @PostMapping("/chat")
    public ResponseEntity<ChatResponse> chat(@Valid @RequestBody ChatRequest request) {
        try {
            ChatResponse response = chatbotService.processChat(request);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            ChatResponse errorResponse = new ChatResponse();
            errorResponse.setResponse("Sorry, I encountered an error processing your request. Please try again.");
            errorResponse.setSuccess(false);
            return ResponseEntity.status(500).body(errorResponse);
        }
    }

    /**
     * Health check endpoint
     */
    @GetMapping("/health")
    public ResponseEntity<String> health() {
        try {
            boolean isHealthy = chatbotService.checkHealth();
            if (isHealthy) {
                return ResponseEntity.ok("Chatbot service is healthy");
            } else {
                return ResponseEntity.status(503).body("Chatbot service is unavailable");
            }
        } catch (Exception e) {
            return ResponseEntity.status(500).body("Health check failed");
        }
    }

    /**
     * Get available chart types
     */
    @GetMapping("/chart-types")
    public ResponseEntity<?> getChartTypes() {
        try {
            Object chartTypes = chatbotService.getSupportedChartTypes();
            return ResponseEntity.ok(chartTypes);
        } catch (Exception e) {
            return ResponseEntity.status(500).body("Failed to retrieve chart types");
        }
    }
}
