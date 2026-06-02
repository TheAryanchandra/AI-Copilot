package com.aicopilot.common.event;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class DocumentChunkedEvent {
    private Integer documentId;
    private Integer chunkId;
    private Integer chunkSequence;
    private String chunkContent;
    private Integer totalChunks;
    private Long eventTimestamp;

    public DocumentChunkedEvent(Integer documentId, Integer chunkId, String chunkContent, Integer totalChunks) {
        this.documentId = documentId;
        this.chunkId = chunkId;
        this.chunkContent = chunkContent;
        this.totalChunks = totalChunks;
        this.eventTimestamp = System.currentTimeMillis();
    }
}
