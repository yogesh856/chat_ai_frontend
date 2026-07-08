package chat_ai.controller;

import chat_ai.dto.response.ChatMessageResponse;
import chat_ai.dto.response.ConversationResponse;
import chat_ai.entity.Conversation;
import chat_ai.entity.Message;
import chat_ai.repository.ConversationRepository;
import chat_ai.service.ChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/conversations")
@RequiredArgsConstructor
public class ConversationController {

    private final ChatService chatService;
    private final ConversationRepository conversationRepository;

    @GetMapping
    public ResponseEntity<List<ConversationResponse>> getUserConversations(Authentication authentication) {
        String email = authentication.getName();
        List<Conversation> conversations = chatService.getUserConversations(email);
        List<ConversationResponse> response = conversations.stream()
                .map(c -> new ConversationResponse(c.getId(), c.getTitle(), c.getCreatedAt()))
                .collect(Collectors.toList());
        return ResponseEntity.ok(response);
    }

    @GetMapping("/{id}/messages")
    public ResponseEntity<List<ChatMessageResponse>> getConversationMessages(
            @PathVariable Long id,
            Authentication authentication) {
        List<Message> messages = chatService.getConversationMessages(id);
        List<ChatMessageResponse> response = messages.stream()
                .map(m -> new ChatMessageResponse(
                        m.getConversation().getId(),
                        m.getId(),
                        m.getSender().name(),
                        m.getContent(),
                        m.getAttachments() != null
                                ? m.getAttachments().stream()
                                    .map(a -> "/api/attachments/download/" + a.getId())
                                    .collect(Collectors.toList())
                                : new ArrayList<>(),
                        m.getCreatedAt()
                ))
                .collect(Collectors.toList());
        return ResponseEntity.ok(response);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteConversation(
            @PathVariable Long id,
            Authentication authentication) {
        chatService.deleteConversation(id);
        return ResponseEntity.noContent().build();
    }
}
